# CraftRepo (`craft-repo`)

[Español](README.md) | [English](README.en.md) | **Português**

Repositório multiplataforma automatizado e assinado criptograficamente para distribuir a suíte de aplicativos livres **Craft** (construídos em Rust puro sobre `egui`/`eframe`) com suporte nativo para hardware moderno e legado por meio de detecção automática inteligente de renderização (**Wgpu** / **Glow**).

---

## Status atual e matriz de testes

| Plataforma / Gerenciador | Status | Hardware / ambiente de referência testado | Notas técnicas |
| :--- | :--- | :--- | :--- |
| **Android (F-Droid)** | **Testado e operacional (`arm64`)** | **Lenovo Tab M10 Plus** — Android 10.0 (MediaTek Helio P22 / PowerVR GE8320) | Índice assinado (`index-v1` + `index-v2`), download direto `HTTP 200` a partir do GitLab e alternância automática para **Glow (OpenGL ES)**. |
| **Linux (APT / `.deb`)** | **Testado e operacional (`x86_64`)** | **MacBook Pro A1279 (2012)** — Linux Mint 27 Cinnamon (Intel HD Graphics 4000) | Pacote instalador assinado com GPG, verificação `SHA256`, `.desktop` e ícones (`32–512px`) e aceleração por GPU via **Wgpu** com fallback **Glow** (`arm64` publicado, aguardando testes). |
| **Linux (DNF / `.rpm`)** | **Testado e operacional (`x86_64`)** | **VM QEMU no MacBook Pro A1279 (2012)** — Fedora Cinnamon 45 | Pacotes `.rpm` e metadados `repomd.xml.asc` assinados com GPG, entrega direta `HTTP 200` pelo GitLab (`aarch64` publicado, aguardando testes). |
| **macOS (MacPorts)** | **Testado e operacional (`x86_64`)** | **MacBook Pro A1279 (2012)** — macOS Ventura (OCLP) | Compilação cruzada com Zig (`x86_64` e `arm64`), índice `ports.tar.gz` assinado com **`signify`**, bundle `NoteCraft.app` com ícone `.icns` no Launchpad e renderização **Glow**. |

> **Nota sobre lojas gráficas no Linux:** A instalação e atualização via terminal (`apt` e `dnf`) são 100% estáveis. A integração visual em lojas gráficas (GNOME Software / Ubuntu Software) via AppStream encontra-se atualmente em fase experimental; recomenda-se o uso do terminal.

---

## Aplicativos incluídos e roteiro

* **Disponível agora:**
  * **NoteCraft**: Alternativa livre e *offline-first* ao OneNote, baseada em pastas e arquivos locais (HTML e CommonMark).
* **Próximas incorporações planejadas:**
  * **PubCraft** (editoração eletrônica e diagramação)
  * **MailCraft** (cliente de e-mail)
  * **WordCraft** (processador de texto)
  * **GridCraft** (planilhas)
  * **DeckCraft** (apresentações)
  * **PdfCraft** (visualizador e editor de documentos PDF)
  * **FigCraft** (design vetorial e prototipagem)

---

> 📋 **Acompanhamento do desenvolvimento:** Você pode acompanhar o progresso técnico em tempo real, as próximas fases de empacotamento e o roteiro para a **Suite Craft** no quadro público **[Gestión CraftRepo](https://github.com/users/Luiscas24/projects/1/views/1)**.

## Instruções de instalação

### 1. Android (F-Droid) — *Totalmente testado no Lenovo Tab M10 Plus com Android 10.0*

1. Abra o cliente oficial **F-Droid** no seu dispositivo Android.
2. Vá para **Configurações** -> **Repositórios** -> **`+`**.
3. Escaneie o código QR ou adicione manualmente o endereço do repositório:
   ```text
   https://luiscas24.github.io/craft-repo/fdroid/repo
   ```
   <img src="https://luiscas24.github.io/craft-repo/fdroid/repo/index.png" width="30%" alt="QR Code do CraftRepo">
4. Sincronize o catálogo, procure por **NoteCraft** e toque em **Instalar**.

*(Nota: No momento, recomenda-se usar a navegação por gestos no Android em vez da barra clássica de botões de navegação, para evitar que ela cubra a barra de status inferior do aplicativo.)*

### 2. Debian / Ubuntu / Linux Mint (APT) — *Testado em `x86_64` no Linux Mint 27 Cinnamon em um A1279 de 2012, aguardando testes em ARM*

Importe a chave pública GPG do repositório, adicione a fonte APT e instale o NoteCraft:

```bash
curl -fsSL https://luiscas24.github.io/craft-repo/KEY.gpg | sudo gpg --dearmor -o /usr/share/keyrings/craft-repo.gpg
echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/craft-repo.gpg] https://luiscas24.github.io/craft-repo/apt ./" | sudo tee /etc/apt/sources.list.d/craft-repo.list
sudo apt update
sudo apt install notecraft
```

### 3. Fedora / RHEL / openSUSE (DNF / YUM) — *Testado em `x86_64` no Fedora Cinnamon 45 (VM QEMU em um A1279 de 2012), aguardando testes em ARM*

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

### 4. macOS (MacPorts) — *Testado no macOS Ventura com OCLP em um A1279 de 2012*

1. Importe a chave pública do repositório e adicione a fonte a `/opt/local/etc/macports/sources.conf` (logo antes da linha `rsync://... [default]`):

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

2. Atualize o índice e instale o NoteCraft:

```bash
sudo port sync
sudo port install notecraft
```

*(Nota: Em Macs antigos com OpenCore Legacy Patcher ou GPUs sem suporte completo ao Metal, o NoteCraft ativa o OpenGL automaticamente, mas você também pode forçá-lo executando `NOTECRAFT_RENDERER=glow notecraft`.)*

---

## Arquitetura do repositório

* **GitHub Pages (`gh-pages`)**: Hospeda os metadados assinados (`InRelease`, `repomd.xml.asc`, `ports.tar.gz.sig`, `index-v1.jar`, `index-v2.json`) e o índice navegável no estilo Debian FTP.
* **GitHub Releases**: Hospeda os pacotes binários de desktop (`.deb` completos por arquitetura e `.tar.gz` para macOS). No APT, o repositório fornece um pacote instalador leve (`_all.deb`) assinado com GPG que baixa o binário correspondente, verifica sua soma `SHA256` e gerencia backups e limpeza automática.
* **GitLab Package Registry**: Serve os pacotes `.rpm` e `.apk` por meio de download direto `HTTP/2 200 OK` sem redirecionamentos `302` para total compatibilidade com o DNF e o cliente F-Droid.

---

## Licença

Este projeto (scripts de empacotamento, automação CI/CD e configuração de repositórios) é distribuído sob a licença **GNU General Public License v3.0 (GPL-3.0)**. Os aplicativos empacotados mantêm suas respectivas licenças originais (`MIT` / `Apache-2.0`).

## Apoio

Se estas compilações e instaladores forem úteis para você, considere apoiar a manutenção do projeto com uma contribuição livre pelo [GitHub Sponsors](https://github.com/sponsors/Luiscas24).
