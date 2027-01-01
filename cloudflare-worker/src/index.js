const PAGE = `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#0000ff"><title>Matthew Cloud Desktop</title>
<style>
*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;font-family:Arial,sans-serif;background:#fff;color:#111}header{height:58px;background:#0000ff;color:white;display:flex;align-items:center;padding:0 18px;font-weight:700;font-size:18px}#stage{height:calc(100% - 58px);display:flex;align-items:center;justify-content:center}#status{text-align:center;padding:28px;max-width:520px}h1{font-size:25px;margin:0 0 10px}p{color:#555;line-height:1.5}button{background:#0000ff;color:#fff;border:0;border-radius:7px;padding:13px 24px;font-size:16px;font-weight:700;cursor:pointer}button:disabled{opacity:.55;cursor:wait}#viewer{display:none;width:100%;height:100%;border:0;background:#000}#detail{font-size:13px;color:#666;margin-top:15px}
</style></head><body><header>Matthew Cloud Desktop</header><main id="stage"><section id="status"><h1>Matthew Linux Cloud</h1><p id="message">Starting your Linux desktop. This can take a few minutes if the Codespace is stopped.</p><button id="start" disabled>Starting desktop…</button><div id="detail">Connecting to GitHub Codespaces</div></section><iframe id="viewer" allow="clipboard-read; clipboard-write; fullscreen"></iframe></main>
<script>
const btn=document.getElementById('start'),msg=document.getElementById('message'),detail=document.getElementById('detail'),viewer=document.getElementById('viewer');
async function connect(){
 btn.disabled=true;btn.textContent='Starting desktop…';msg.textContent='Checking GitHub Codespaces and starting Linux if needed.';detail.textContent='Please keep this page open.';
 try{
  const r=await fetch('/api/start',{method:'POST'});const d=await r.json();if(!r.ok)throw new Error(d.error||'Could not start Codespace');
  msg.textContent='Desktop is running. Connecting to XFCE…';detail.textContent='The desktop may take a few extra seconds to appear.';
  viewer.src='/vnc.html?autoconnect=true&resize=scale';
  document.getElementById('stage').style.display='block';document.getElementById('status').style.display='none';viewer.style.display='block';
 }catch(e){msg.textContent=e.message;detail.textContent='Check the Codespace setup, then retry.';btn.disabled=false;btn.textContent='Try again';}
}
btn.addEventListener('click',connect);connect();
</script></body></html>`;

async function github(env, path, init = {}) {
  const response = await fetch(`https://api.github.com${path}`, {
    ...init,
    headers: {
      "Accept": "application/vnd.github+json",
      "Authorization": `Bearer ${env.GITHUB_TOKEN}`,
      "X-GitHub-Api-Version": "2022-11-28",
      "Content-Type": "application/json",
      ...(init.headers || {})
    }
  });
  const body = await response.text();
  if (!response.ok) throw new Error(`GitHub API ${response.status}: ${body.slice(0, 450)}`);
  return body ? JSON.parse(body) : {};
}

async function startCodespace(env) {
  if (!env.GITHUB_TOKEN || !env.CODESPACE_NAME) throw new Error("Worker secret GITHUB_TOKEN or variable CODESPACE_NAME is missing.");
  const name = encodeURIComponent(env.CODESPACE_NAME);
  let info = await github(env, `/user/codespaces/${name}`);
  if (info.state !== "Available") {
    await github(env, `/user/codespaces/${name}/start`, { method: "POST", body: "{}" });
  }
  const deadline = Date.now() + 240000;
  while (Date.now() < deadline) {
    info = await github(env, `/user/codespaces/${name}`);
    if (info.state === "Available") return info;
    await new Promise(resolve => setTimeout(resolve, 5000));
  }
  throw new Error("Codespace did not reach Available state within 4 minutes. Try again.");
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/api/start" && request.method === "POST") {
      try {
        const info = await startCodespace(env);
        return Response.json({ state: info.state, message: "Codespace is running." }, { headers: { "Cache-Control": "no-store" } });
      } catch (error) {
        return Response.json({ error: error.message || "Could not start Codespace." }, { status: 502, headers: { "Cache-Control": "no-store" } });
      }
    }
    if (url.pathname === "/" || url.pathname === "/index.html") {
      return new Response(PAGE, { headers: { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store" } });
    }
    if (!env.DESKTOP_ORIGIN) return new Response("Set DESKTOP_ORIGIN in Worker variables.", { status: 503 });
    const origin = new URL(env.DESKTOP_ORIGIN);
    const target = new URL(url.pathname + url.search, origin);
    return fetch(new Request(target, request));
  }
};
