# CraftRepo (`craft-repo`)

[Español](README.md) | **English** | [Português](README.pt.md)

Automated, cryptographically signed cross-platform repository for distributing the **Craft** open-source application suite (built in pure Rust on top of `egui`/`eframe`) with native support for both modern and legacy hardware via intelligent rendering auto-detection (**Wgpu** / **Glow**).

---

## Current Status & Testing Matrix

| Platform / Manager | Status | Reference Hardware / Environment Tested | Technical Notes |
| :--- | :--- | :--- | :--- |
| **Android (F-Droid)** | **Tested & operational (`arm64`)** | **Lenovo Tab M10 Plus** — Android 10.0 (MediaTek Helio P22 / PowerVR GE8320) | Signed index (`index-v1` + `index-v2`), direct `HTTP 200` download from GitLab, and automatic fallback to **Glow (OpenGL ES)**. |
| **Linux (APT / `.deb`)** | **Tested & operational (`x86_64`)** | **MacBook Pro A1279 (2012)** — Linux Mint 27 Cinnamon (Intel HD Graphics 4000) | GPG-signed installer package, `SHA256` checksum verification, `.desktop` entry and icons (`32–512px`), and GPU acceleration via **Wgpu** with **Glow** fallback (`arm64` published, pending testing). |
| **Linux (DNF / `.rpm`)** | **Tested & operational (`x86_64`)** | **QEMU VM on MacBook Pro A1279 (2012)** — Fedora Cinnamon 45 | GPG-signed `.rpm` packages and `repomd.xml.asc` metadata, direct `HTTP 200` delivery from GitLab (`aarch64` published, pending testing). |
| **macOS (MacPorts)** | **Tested & operational (`x86_64`)** | **MacBook Pro A1279 (2012)** — macOS Ventura (OCLP) | Cross-compiled with Zig (`x86_64` and `arm64`), **`signify`**-signed `ports.tar.gz` index, `NoteCraft.app` bundle with `.icns` icon in Launchpad, and **Glow** rendering. |

> **Note on Linux graphical software stores:** Terminal installation and updates (`apt` and `dnf`) are 100% stable. Visual integration in graphical software centers (GNOME Software / Ubuntu Software) via AppStream is currently experimental; using the terminal is recommended.

---

## Included Applications & Roadmap

* **Available now:**
  * **NoteCraft**: Open-source, *offline-first* OneNote alternative based on local folders and plain files (HTML and CommonMark).
* **Planned upcoming additions:**
  * **PubCraft** (desktop publishing and layout)
  * **MailCraft** (email client)
  * **WordCraft** (word processor)
  * **GridCraft** (spreadsheets)
  * **DeckCraft** (presentations)
  * **PdfCraft** (PDF document viewer and editor)
  * **FigCraft** (vector design and prototyping)

---

> 📋 **Development tracking:** You can follow real-time technical progress, upcoming packaging phases, and the roadmap toward **Suite Craft** on the public **[Gestión CraftRepo](https://github.com/users/Luiscas24/projects/1/views/1)** project board.

## Installation Instructions

### 1. Android (F-Droid) — *Fully tested on Lenovo Tab M10 Plus running Android 10.0*

1. Open the official **F-Droid** client on your Android device.
2. Go to **Settings** -> **Repositories** -> **`+`**.
3. Scan the QR code or manually add the repository address:
   ```text
   https://luiscas24.github.io/craft-repo/fdroid/repo
   ```
   <img src="https://luiscas24.github.io/craft-repo/fdroid/repo/index.png" width="30%" alt="CraftRepo QR Code">
4. Refresh the catalog, search for **NoteCraft**, and tap **Install**.

*(Note: Using gesture navigation on Android instead of the classic navigation button bar is currently recommended to prevent the navigation bar from overlapping the app's bottom status bar.)*

### 2. Debian / Ubuntu / Linux Mint (APT) — *Tested on `x86_64` on Linux Mint 27 Cinnamon on a 2012 A1279, awaiting ARM testing*

Import the repository's GPG public key, add the APT source, and install NoteCraft:

```bash
curl -fsSL https://luiscas24.github.io/craft-repo/KEY.gpg | sudo gpg --dearmor -o /usr/share/keyrings/craft-repo.gpg
echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/craft-repo.gpg] https://luiscas24.github.io/craft-repo/apt ./" | sudo tee /etc/apt/sources.list.d/craft-repo.list
sudo apt update
sudo apt install notecraft
```

### 3. Fedora / RHEL / openSUSE (DNF / YUM) — *Tested on `x86_64` on Fedora Cinnamon 45 (QEMU VM on a 2012 A1279), awaiting ARM testing*

```bash
REPO_HOST="luiscas24.github.io"
REPO_PATH="craft-repo"
sudo printf '%s\n' \
  '[craft-repo]' \
  'name=CraftRepo' \
  "baseurl=https://${REPO_HOST}/${REPO_PATH}/rpm" \
  'enabled=1' \
  'gpgcheck=1' \
  'repo_gpgcheck=1' \
  "gpgkey=https://${REPO_HOST}/${REPO_PATH}/apt/KEY.gpg" \
  | sudo tee /etc/yum.repos.d/craft-repo.repo > /dev/null
sudo dnf install -y notecraft
```

### 4. macOS (MacPorts) — *Tested on macOS Ventura with OCLP on a 2012 A1279*

1. Import the repository's public key and add the source to `/opt/local/etc/macports/sources.conf` (right before the `rsync://... [default]` line):

```bash
REPO_HOST="luiscas24.github.io"
REPO_PATH="craft-repo/macports"
BASE_URL="https://${REPO_HOST}/${REPO_PATH}"
PUB_PATH="/opt/local/share/macports/keys/ports/craft-repo.pub"
TAR_URL="${BASE_URL}/ports.tar.gz"

sudo mkdir -p /opt/local/share/macports/keys/ports
curl -fsSL "${BASE_URL}/craft-repo.pub" | sudo tee "$PUB_PATH" > /dev/null
grep -qxF "$TAR_URL" /opt/local/etc/macports/sources.conf || sudo sed -i '' "/^rsync:\/\/.*\[default\]/i\\
${TAR_URL}
" /opt/local/etc/macports/sources.conf
```

2. Sync the index and install NoteCraft:

```bash
sudo port sync
sudo port install notecraft
```

*(Note: On older Macs using OpenCore Legacy Patcher or GPUs without full Metal support, NoteCraft enables OpenGL automatically, though you can also force it by running `NOTECRAFT_RENDERER=glow notecraft`.)*

---

## Repository Architecture

* **GitHub Pages (`gh-pages`)**: Hosts the signed metadata (`InRelease`, `repomd.xml.asc`, `ports.tar.gz.sig`, `index-v1.jar`, `index-v2.json`) and the browsable Debian FTP-style directory index.
* **GitHub Releases**: Hosts desktop binary packages (full architecture-specific `.deb` packages and macOS `.tar.gz` archives). For APT, the repository serves a lightweight GPG-signed installer package (`_all.deb`) that downloads the matching binary, verifies its `SHA256` checksum, and handles backups and automatic cleanup.
* **GitLab Package Registry**: Serves `.rpm` and `.apk` packages via direct `HTTP/2 200 OK` downloads without `302` redirects for full compatibility with DNF and the F-Droid client.

---

## License

This project (packaging scripts, CI/CD automation, and repository configuration) is distributed under the **GNU General Public License v3.0 (GPL-3.0)**. Packaged applications retain their respective upstream licenses (`MIT` / `Apache-2.0`).

## Support

If you find these builds and installers useful, you can support the maintenance of this project with a voluntary contribution via [GitHub Sponsors](https://github.com/sponsors/Luiscas24).
