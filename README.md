# CraftRepo (`craft-repo`)

**Español** | [English](README.en.md) | [Português](README.pt.md)

Repositorio multiplataforma automatizado y firmado criptográficamente para distribuir la suite de aplicaciones libres **Craft** (construidas en Rust puro sobre `egui`/`eframe`) con soporte nativo para hardware moderno y legado mediante autodetección inteligente de renderizado (**Wgpu** / **Glow**).

---

## Estado actual y matriz de pruebas

| Plataforma / Gestor | Estado | Hardware de referencia probado | Notas técnicas |
| :--- | :--- | :--- | :--- |
| **Android (F-Droid)** | **Probado y operativo** | **Lenovo Tab M10 Plus** (MediaTek Helio P22 / PowerVR GE8320) | Índice firmado (`index-v1` + `index-v2`), descarga directa `HTTP 200` y cambio automático a **Glow (OpenGL ES)**. |
| **Linux (APT / `.deb`)** | **Probado y operativo (`x86_64`)** | **MacBook Pro A1278 (Mid 2012)** — Linux Mint (Intel HD Graphics 4000) | Paquete instalador firmado con GPG, verificación `SHA256`, `.desktop` e íconos (`32–512px`) y aceleración por GPU vía **Wgpu (OpenGL)** con respaldo **Glow** (`arm64` publicado, pendiente de prueba). |
| **macOS (MacPorts)** | **En pruebas** | **MacBook Pro A1278 (Mid 2012)** — macOS Ventura (OCLP) | Compilación cruzada con Zig (`x86_64` y `arm64`), `PortIndex` firmado con GPG y soporte **Glow**. |
| **Linux (DNF / `.rpm`)** | **Publicado (sin prueba física)** | Pendiente de validación en Fedora / RHEL / openSUSE | Metadatos `repomd.xml.asc` firmados con GPG. |

---

## Aplicaciones incluidas y hoja de ruta

* **Disponible ahora:**
  * **NoteCraft**: Alternativa libre y *offline-first* a OneNote, basada en carpetas y archivos locales (HTML y CommonMark).
* **Próximas incorporaciones planificadas:**
  * **MailCraft** (cliente de correo)
  * **WordCraft** (procesador de textos)
  * **GridCraft** (hojas de cálculo)
  * **DeckCraft** (presentaciones)
  * **PdfCraft** (visor y editor de documentos PDF)
  * **FigCraft** (diseño vectorial y prototipado)

---

## Instrucciones de instalación

### 1. Android (F-Droid) — *Plenamente probado*

1. Abre el cliente oficial **F-Droid** en tu dispositivo Android.
2. Ve a **Ajustes** -> **Repositorios** -> **`+`**.
3. Escanea el código QR o añade manualmente la dirección del repositorio:
   ```text
   https://luiscas24.github.io/craft-repo/fdroid/repo
   ```
<img src="https://luiscas24.github.io/craft-repo/fdroid/repo/index.png" width="30%" alt="QR de CraftRepo">
4. Sincroniza el catálogo, busca <strong>NoteCraft</strong> y pulsa <strong>Instalar</strong>.

### 2. Debian / Ubuntu / Linux Mint (APT) — *Probado en `x86_64, a la espera de pruebas en ARM`*

Importa la llave pública GPG del repositorio, añade la fuente APT e instala NoteCraft:

```bash
curl -fsSL https://luiscas24.github.io/craft-repo/KEY.gpg | sudo gpg --dearmor -o /usr/share/keyrings/craft-repo.gpg
echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/craft-repo.gpg] https://luiscas24.github.io/craft-repo/apt ./" | sudo tee /etc/apt/sources.list.d/craft-repo.list
sudo apt update
sudo apt install notecraft
```

### 3. Fedora / RHEL / openSUSE (DNF / YUM) — *En pruebas*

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

### 4. macOS (MacPorts) — *En pruebas*

1. Importa y registra la clave GPG pública del repositorio en MacPorts:

```bash
sudo mkdir -p /opt/local/share/macports/keys/craft-repo
sudo curl -fsSL https://luiscas24.github.io/craft-repo/apt/KEY.gpg -o /opt/local/share/macports/keys/craft-repo/craft-repo.pub
grep -qxF '/opt/local/share/macports/keys/craft-repo/craft-repo.pub' /opt/local/etc/macports/pubkeys.conf || echo '/opt/local/share/macports/keys/craft-repo/craft-repo.pub' | sudo tee -a /opt/local/etc/macports/pubkeys.conf > /dev/null
```

2. Añade el repositorio a `/opt/local/etc/macports/sources.conf` (justo antes de la línea `rsync://... [default]`):

```bash
grep -qxF 'https://luiscas24.github.io/craft-repo/macports/ports.tar.gz' /opt/local/etc/macports/sources.conf || sudo sed -i '' '/\[default\]/i\
https://luiscas24.github.io/craft-repo/macports/ports.tar.gz\
' /opt/local/etc/macports/sources.conf
```

3. Actualiza el índice e instala NoteCraft:

```bash
sudo port sync
sudo port install notecraft
```

*(Nota: En Macs antiguos con OpenCore Legacy Patcher o GPUs sin soporte completo de Metal, NoteCraft activa OpenGL automáticamente, pero también puedes forzarlo ejecutando `NOTECRAFT_RENDERER=glow notecraft`).*

---

## Arquitectura del repositorio

* **GitHub Pages (`gh-pages`)**: Aloja los metadatos firmados (`InRelease`, `repomd.xml.asc`, `PortIndex.asc`, `index-v1.jar`, `index-v2.json`) y el índice navegable estilo Debian FTP.
* **GitHub Releases**: Aloja los paquetes binarios de escritorio (`.deb` completos por arquitectura, `.rpm`, `.tar.gz`). En APT, el repositorio sirve un paquete instalador ligero (`_all.deb`) firmado con GPG que descarga el binario correspondiente, verifica su suma `SHA256` y gestiona respaldos y limpieza automática.
* **GitLab Package Registry**: Sirve los paquetes `.apk` mediante descarga directa `HTTP/2 200 OK` sin redirecciones `302` para total compatibilidad con el cliente F-Droid.


---

## Licencia

Este proyecto (scripts de empaquetado, automatización CI/CD y configuración de repositorios) se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Las aplicaciones empaquetadas conservan sus respectivas licencias originales (`MIT` / `Apache-2.0`).
