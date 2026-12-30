# Matthew Linux Cloud — Codespaces edition

A temporary Ubuntu XFCE desktop streamed to a browser through noVNC.

## Included
- Ubuntu 24.04 base with XFCE
- VLC, LibreOffice, Firefox and Chromium (installed as a standalone browser binary)
- XFCE Terminal and Thunar file manager
- Matthew Cloud Desktop wallpaper
- Private forwarded browser desktop on port 6080

## Start
1. Push this folder to a GitHub repository.
2. Open the repository and choose **Code → Codespaces → Create codespace on main**.
3. Wait for the container build.
4. Open the **Ports** tab and visit port `6080` if the browser does not open automatically.
5. In noVNC, click **Connect** if prompted.

## Fresh session behavior
Desktop home files use `/tmp/matthew-session`, which is cleared when the Codespace container starts. The repository workspace is separate and can persist. Stopping a Codespace does not delete it. For a guaranteed completely fresh environment, delete the Codespace and create a new one.

Set **Settings → Codespaces → Default idle timeout** to 30 minutes. The account-level setting controls automatic stopping.

## Limitations
This is a personal Codespaces workflow, not a public anonymous multi-user hosting service. Each user needs GitHub authorization and their own Codespaces access/quota. The forwarded port is private and should remain private. This package has not yet been tested in a live Codespace; the first build has not been tested in a live Codespace; the Chromium browser is downloaded during the image build and increases initial build time.