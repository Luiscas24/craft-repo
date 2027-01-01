# CraftRepo (`craft-repo`)

**Español** | [English](README.en.md) | [Português](README.pt.md)

Repositorio multiplataforma automatizado y firmado criptográficamente para distribuir la suite de aplicaciones libres **Craft** (construidas en Rust puro sobre `egui`/`eframe`) con soporte nativo para hardware moderno y legado mediante autodetección inteligente de renderizado (**Wgpu** / **Glow**).

---

## Estado actual y matriz de pruebas

| Plataforma / Gestor | Estado | Hardware / entorno de referencia probado | Notas técnicas |
| :--- | :--- | :--- | :--- |
| **Android (F-Droid)** | **Probado y operativo (`arm64`)** | **Lenovo Tab M10 Plus** — Android 10.0 (MediaTek Helio P22 / PowerVR GE8320) | Índice firmado (`index-v1` + `index-v2`), descarga directa `HTTP 200` desde GitLab y cambio automático a **Glow (OpenGL ES)**. |
| **Linux (APT / `.deb`)** | **Probado y operativo (`x86_64`)** | **MacBook Pro A1279 (2012)** — Linux Mint 27 Cinnamon (Intel HD Graphics 4000) | Paquete instalador firmado con GPG, verificación `SHA256`, `.desktop` e íconos (`32–512px`) y aceleración por GPU vía **Wgpu** con respaldo **Glow** (`arm64` publicado, pendiente de prueba). |
| **Linux (DNF / `.rpm`)** | **Probado y operativo (`x86_64`)** | **VM QEMU sobre MacBook Pro A1279 (2012)** — Fedora Cinnamon 45 | Paquetes `.rpm` y metadatos `repomd.xml.asc` firmados con GPG, entrega directa `HTTP 200` desde GitLab (`aarch64` publicado, pendiente de prueba). |
| **macOS (MacPorts)** | **Probado y operativo (`x86_64`)** | **MacBook Pro A1279 (2012)** — macOS Ventura (OCLP) | Compilación cruzada con Zig (`x86_64` y `arm64`), índice `ports.tar.gz` firmado con **`signify`**, bundle `NoteCraft.app` con ícono `.icns` en Launchpad y renderizado **Glow**. |

> **Nota sobre tiendas gráficas en Linux:** La instalación y actualización mediante terminal (`apt` y `dnf`) son 100 % estables. La integración visual en tiendas gráficas (GNOME Software / Ubuntu Software) vía AppStream se encuentra actualmente en fase experimental; se recomienda utilizar la terminal.

---

## Aplicaciones incluidas y hoja de ruta

* **Disponible ahora:**
  * **NoteCraft**: Alternativa libre y *offline-first* a OneNote, basada en carpetas y archivos locales (HTML y CommonMark).
* **Próximas incorporaciones planificadas:**
  * **PubCraft** (maquetación y publicaciones)
  * **MailCraft** (cliente de correo)
  * **WordCraft** (procesador de textos)
  * **GridCraft** (hojas de cálculo)
  * **DeckCraft** (presentaciones)
  * **PdfCraft** (visor y editor de documentos PDF)
  * **FigCraft** (diseño vectorial y prototipado)

---

> 📋 **Seguimiento del desarrollo:** Puedes consultar el avance técnico en tiempo real, las próximas fases de empaquetado y la hoja de ruta hacia **Suite Craft** en el tablero público **[Gestión CraftRepo](https://github.com/users/Luiscas24/projects/1)**.

## Instrucciones de instalación

### 1. Android (F-Droid) — *Plenamente probado en Lenovo Tab M10 Plus con Android 10.0*

1. Abre el cliente oficial **F-Droid** en tu dispositivo Android.
2. Ve a **Ajustes** -> **Repositorios** -> **`+`**.
3. Escanea el código QR o añade manualmente la dirección del repositorio:
   ```text
   https://luiscas24.github.io/craft-repo/fdroid/repo
   ```
   <img src="https://luiscas24.github.io/craft-repo/fdroid/repo/index.png" width="30%" alt="QR de CraftRepo">
4. Sincroniza el catálogo, busca **NoteCraft** y pulsa **Instalar**.

*(Nota: De momento se recomienda utilizar la navegación por gestos en Android en lugar de la barra clásica de botones de navegación, para evitar que esta última cubra la barra de estado inferior de la aplicación.)*

### 2. Debian / Ubuntu / Linux Mint (APT) — *Probado en `x86_64` en Linux Mint 27 Cinnamon en un A1279 de 2012, a la espera de pruebas en ARM*

Importa la llave pública GPG del repositorio, añade la fuente APT e instala NoteCraft:

```bash
curl -fsSL https://luiscas24.github.io/craft-repo/KEY.gpg | sudo gpg --dearmor -o /usr/share/keyrings/craft-repo.gpg
echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/craft-repo.gpg] https://luiscas24.github.io/craft-repo/apt ./" | sudo tee /etc/apt/sources.list.d/craft-repo.list
sudo apt update
sudo apt install notecraft
```

### 3. Fedora / RHEL / openSUSE (DNF / YUM) — *Probado en `x86_64` en Fedora Cinnamon 45 (VM QEMU sobre un A1279 de 2012), a la espera de pruebas en ARM*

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

### 4. macOS (MacPorts) — *Probado en macOS Ventura con OCLP en un A1279 de 2012*

1. Importa la llave pública del repositorio y añade la fuente a `/opt/local/etc/macports/sources.conf` (justo antes de la línea `rsync://... [default]`):

```bash
REPO_HOST="luiscas24.github.io"
REPO_PATH="craft-repo/macports"
BASE_URL="https://\({REPO_HOST}/\){REPO_PATH}"
PUB_PATH="/opt/local/share/macports/keys/ports/craft-repo.pub"
TAR_URL="\${BASE_URL}/ports.tar.gz"

sudo mkdir -p /opt/local/share/macports/keys/ports
curl -fsSL "\${BASE_URL}/craft-repo.pub" | sudo tee "\$PUB_PATH" > /dev/null
grep -qxF "\$TAR_URL" /opt/local/etc/macports/sources.conf || sudo sed -i '' "/^rsync:\/\/.*\[default\]/i\\
\${TAR_URL}
" /opt/local/etc/macports/sources.conf
```

2. Actualiza el índice e instala NoteCraft:

```bash
sudo port sync
sudo port install notecraft
```

*(Nota: En Macs antiguos con OpenCore Legacy Patcher o GPUs sin soporte completo de Metal, NoteCraft activa OpenGL automáticamente, pero también puedes forzarlo ejecutando `NOTECRAFT_RENDERER=glow notecraft`.)*

---

## Arquitectura del repositorio

* **GitHub Pages (`gh-pages`)**: Aloja los metadatos firmados (`InRelease`, `repomd.xml.asc`, `ports.tar.gz.sig`, `index-v1.jar`, `index-v2.json`) y el índice navegable estilo Debian FTP.
* **GitHub Releases**: Aloja los paquetes binarios de escritorio (`.deb` completos por arquitectura y `.tar.gz` para macOS). En APT, el repositorio sirve un paquete instalador ligero (`_all.deb`) firmado con GPG que descarga el binario correspondiente, verifica su suma `SHA256` y gestiona respaldos y limpieza automática.
* **GitLab Package Registry**: Sirve los paquetes `.rpm` y `.apk` mediante descarga directa `HTTP/2 200 OK` sin redirecciones `302` para total compatibilidad con DNF y el cliente F-Droid.

---

## Licencia

Este proyecto (scripts de empaquetado, automatización CI/CD y configuración de repositorios) se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Las aplicaciones empaquetadas conservan sus respectivas licencias originales (`MIT` / `Apache-2.0`).

## Apoyo

Si estas compilaciones e instaladores te resultan útiles, puedes apoyar el mantenimiento del proyecto de forma libre en [GitHub Sponsors](https://github.com/sponsors/Luiscas24).

