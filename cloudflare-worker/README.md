# Matthew Cloud Desktop Worker

This Worker gives Matthew Linux Cloud a `workers.dev` address, starts the existing Codespace when it is stopped, waits for port 6080 to answer, and proxies noVNC (including its WebSocket connection).

## 1. Make the Codespaces port public

The repository's `.devcontainer/devcontainer.json` sets port 6080 to `visibility: public`. Rebuild the Codespace once after this setting is committed. The public port is required because the Worker proxies the public forwarded-port URL.

## 2. Create a GitHub token

Create a fine-grained personal access token with **Codespaces lifecycle admin: Read and write** permission for the repository/account that owns the Codespace. The token is stored only as a Cloudflare Worker secret; never put it in this repository or browser HTML.

## 3. Create the Worker

In Cloudflare Dashboard:
1. Open **Workers & Pages** and create a Worker named `matthew-cloud-desktop`.
2. Open **Edit code**.
3. Replace the starter code with the complete contents of `src/index.js` in this folder.
4. Deploy it.

## 4. Add Worker settings

In the Worker settings, add:

**Secret**
- `GITHUB_TOKEN`: the fine-grained GitHub token from step 2.

**Variables**
- `CODESPACE_NAME`: `humble-parakeet-69qqgx7q7q5gf4g7j`
- `DESKTOP_ORIGIN`: `https://humble-parakeet-69qqgx7q7q5gf4g7j-6080.app.github.dev`

Enable the Worker's `workers.dev` subdomain. Open the resulting `https://matthew-cloud-desktop.<account-subdomain>.workers.dev` URL.

## Security and behavior

This intentionally has no password, as requested. Anyone who discovers the Worker URL can use the desktop. The Codespaces port itself is also public, so the original `app.github.dev` URL is public too. A visitor can control the desktop, access files in the session, and use your Codespace resources. Do not store private credentials or sensitive files in this desktop.

Closing the VS Code/Codespaces editor tab does not itself stop the Codespace. If GitHub later stops it, the Worker starts it again on the next visit. GitHub billing/quota and idle-stop rules still apply.
