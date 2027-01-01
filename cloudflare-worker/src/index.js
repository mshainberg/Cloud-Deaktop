const cors = { "Access-Control-Allow-Origin": "*", "Cache-Control": "no-store" };

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...cors, "Content-Type": "application/json; charset=utf-8" }
  });
}

async function github(path, init = {}) {
  const response = await fetch(`https://api.github.com${path}`, {
    ...init,
    headers: {
      "Accept": "application/vnd.github+json",
      "Authorization": `Bearer ${GITHUB_TOKEN}`,
      "X-GitHub-Api-Version": "2022-11-28",
      "Content-Type": "application/json",
      ...(init.headers || {})
    }
  });
  const body = await response.text();
  if (!response.ok) throw new Error(`GitHub API ${response.status}: ${body.slice(0, 500)}`);
  return body ? JSON.parse(body) : {};
}

async function startCodespace() {
  const name = encodeURIComponent(CODESPACE_NAME);
  let info = await github(`/user/codespaces/${name}`);
  if (info.state !== "Available") {
    await github(`/user/codespaces/${name}/start`, { method: "POST", body: "{}" });
  }

  const deadline = Date.now() + 180000;
  while (Date.now() < deadline) {
    info = await github(`/user/codespaces/${name}`);
    if (info.state === "Available") return info;
    await new Promise(resolve => setTimeout(resolve, 5000));
  }
  throw new Error("Codespace did not reach Available state within 3 minutes. Try again shortly.");
}

const PAGE = `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#0000ff"><title>Matthew Cloud Desktop</title>
<style>
*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;font-family:Arial,sans-serif;background:#fff;color:#111}header{height:58px;background:#0000ff;color:white;display:flex;align-items:center;padding:0 18px;gap:12px;font-weight:700}header span{font-size:18px}#stage{height:calc(100% - 58px);display:flex;align-items:center;justify-content:center}#status{text-align:center;padding:28px;max-width:520px}h1{font-size:25px;margin:0 0 10px}p{color:#555;line-height:1.5}button{background:#0000ff;color:#fff;border:0;border-radius:7px;padding:13px 24px;font-size:16px;font-weight:700;cursor:pointer}button:disabled{opacity:.55;cursor:wait}#viewer{display:none;width:100%;height:100%;border:0;background:#000}#detail{font-size:13px;color:#666;margin-top:15px}
</style></head><body><header><span>Matthew Cloud Desktop</span></header><main id="stage"><section id="status"><h1>Matthew Linux Cloud</h1><p id="message">Starting your Linux desktop. This can take a few minutes if the Codespace is stopped.</p><button id="start" disabled>Starting desktop…</button><div id="detail">Connecting securely through Cloudflare Tunnel</div></section><iframe id="viewer" allow="clipboard-read; clipboard-write; fullscreen"></iframe></main>
<script>
const btn=document.getElementById('start'),msg=document.getElementById('message'),detail=document.getElementById('detail'),viewer=document.getElementById('viewer');
async function connect(){
 btn.disabled=true;btn.textContent='Starting desktop…';msg.textContent='Checking GitHub Codespaces and starting the Linux desktop if needed.';detail.textContent='Please keep this page open.';
 try{
  const r=await fetch('/api/start',{method:'POST'});const d=await r.json();if(!r.ok)throw new Error(d.error||'Could not start Codespace');
  msg.textContent='Desktop is running. Connecting to XFCE…';detail.textContent='If the screen stays black, wait a little and reload.';
  viewer.src='/vnc.html?autoconnect=true&resize=scale&show_dot=true';
  document.getElementById('stage').style.display='block';document.getElementById('status').style.display='none';viewer.style.display='block';
 }catch(e){msg.textContent=e.message;detail.textContent='Check the Codespace and Cloudflare Tunnel setup, then retry.';btn.disabled=false;btn.textContent='Try again';}
}
btn.addEventListener('click',connect);connect();
</script></body></html>`;

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/api/start" && request.method === "POST") {
      try {
        if (!env.GITHUB_TOKEN || !env.CODESPACE_NAME) return json({ error: "Worker secrets GITHUB_TOKEN and CODESPACE_NAME are not configured." }, 503);
        const info = await startCodespaceWithEnv(env);
        return json({ state: info.state, message: "Codespace is running." });
      } catch (error) {
        return json({ error: error.message || "Could not start Codespace." }, 502);
      }
    }
    if (url.pathname === "/" || url.pathname === "/index.html") {
      return new Response(PAGE, { headers: { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store" } });
    }
    if (!env.DESKTOP_ORIGIN) return new Response("Set the DESKTOP_ORIGIN Worker variable to your Cloudflare Tunnel hostname.", { status: 503 });
    const origin = new URL(env.DESKTOP_ORIGIN);
    const target = new URL(url.pathname + url.search, origin);
    const headers = new Headers(request.headers);
    headers.set("Host", origin.host);
    return fetch(new Request(target, { method: request.method, headers, body: ["GET","HEAD"].includes(request.method) ? undefined : request.body, redirect: "manual" }));
  }
};

async function startCodespaceWithEnv(env) {
  const name = encodeURIComponent(env.CODESPACE_NAME);
  const call = async (path, init = {}) => {
    const r = await fetch(`https://api.github.com${path}`, {
      ...init,
      headers: { "Accept":"application/vnd.github+json", "Authorization":`Bearer ${env.GITHUB_TOKEN}`, "X-GitHub-Api-Version":"2022-11-28", ...(init.headers||{}) }
    });
    const t = await r.text();
    if (!r.ok) throw new Error(`GitHub API ${r.status}: ${t.slice(0,350)}`);
    return t ? JSON.parse(t) : {};
  };
  let info = await call(`/user/codespaces/${name}`);
  if (info.state !== "Available") await call(`/user/codespaces/${name}/start`, { method:"POST", body:"{}" });
  const end = Date.now() + 180000;
  while (Date.now() < end) {
    info = await call(`/user/codespaces/${name}`);
    if (info.state === "Available") return info;
    await new Promise(resolve => setTimeout(resolve, 5000));
  }
  throw new Error("Codespace did not start within 3 minutes. Try again.");
}
