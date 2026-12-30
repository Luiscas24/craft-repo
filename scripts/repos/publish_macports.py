#!/usr/bin/env python3
import base64
import hashlib
import os
import shutil
import struct
import subprocess
import tarfile
import urllib.request


def get_file_metrics(filepath: str) -> dict:
  """Calcula rmd160, sha256 y tamaño en bytes de un archivo de forma nativa."""
  rmd160 = hashlib.new("ripemd160")
  sha256 = hashlib.sha256()

  with open(filepath, "rb") as f:
    while chunk := f.read(8192):
      rmd160.update(chunk)
      sha256.update(chunk)

  return {
      "rmd160": rmd160.hexdigest(),
      "sha256": sha256.hexdigest(),
      "size": os.path.getsize(filepath),
  }


def generate_icns(icon_url: str, output_path: str) -> None:
  """Descarga un PNG de 512x512 y lo envuelve en el formato binario ICNS (ic09) de Apple."""
  os.makedirs(os.path.dirname(output_path), exist_ok=True)
  png_data = urllib.request.urlopen(icon_url).read()

  block = b"ic09" + struct.pack(">I", len(png_data) + 8) + png_data
  icns_data = b"icns" + struct.pack(">I", len(block) + 8) + block

  with open(output_path, "wb") as f:
    f.write(icns_data)


def sign_and_verify_macports(tar_path: str, sig_path: str, pub_path: str, sec_key: str) -> None:
  """Firma ports.tar.gz con signify, deriva craft-repo.pub y verifica la firma."""
  sec_tmp = "/tmp/macports.sec"
  signify_bin = shutil.which("signify-openbsd") or shutil.which("signify")
  if not signify_bin:
    raise RuntimeError("No se encontró signify-openbsd ni signify en el PATH.")

  try:
    with open(sec_tmp, "w", encoding="utf-8") as f:
      f.write(sec_key.strip() + "\n")

    subprocess.run(
        [signify_bin, "-S", "-s", sec_tmp, "-m", tar_path, "-x", sig_path],
        check=True,
    )

    sec_lines = [
        l.strip()
        for l in open(sec_tmp, encoding="utf-8")
        if l.strip() and not l.startswith("untrusted comment:")
    ]
    sig_lines = [
        l.strip()
        for l in open(sig_path, encoding="utf-8")
        if l.strip() and not l.startswith("untrusted comment:")
    ]

    sec_raw = base64.b64decode(sec_lines[0])
    sig_raw = base64.b64decode(sig_lines[0])
    pub_raw = sig_raw[0:10] + sec_raw[-32:]

    with open(pub_path, "w", encoding="utf-8") as f:
      f.write("untrusted comment: craft-repo macports public key\n")
      f.write(base64.b64encode(pub_raw).decode() + "\n")

    subprocess.run(
        [signify_bin, "-V", "-p", pub_path, "-m", tar_path, "-x", sig_path],
        check=True,
    )
  finally:
    if os.path.exists(sec_tmp):
      os.remove(sec_tmp)


def main():
  # Variables de entorno inyectadas desde GitHub Actions
  host = os.environ["RAW_GH_HOST"]
  upstream_repo = os.environ["UPSTREAM_REPO"]
  brand_path = os.environ["BRAND_PATH"]
  version = os.environ["VERSION"]
  rel_base = os.environ["REL_BASE"]
  repo_url = os.environ["REPO_URL"]
  gh_server = os.environ["GH_SERVER"]
  signify_sec = os.environ["MACPORTS_SIGNIFY_SEC"]

  # Variables parametrizables para futuras aplicaciones de la suite Craft
  app_name = os.environ.get("APP_NAME", "notecraft")
  app_display_name = os.environ.get("APP_DISPLAY_NAME", "NoteCraft")
  app_category = os.environ.get("APP_CATEGORY", "editors")
  app_desc = os.environ.get(
      "APP_DESC", "Clean-room OneNote alternative built in Rust"
  )
  app_long_desc = os.environ.get(
      "APP_LONG_DESC",
      (
          "Offline-first notebook and note-taking application packaged by"
          " Luiscas24/craft-repo with automatic Wgpu/Glow rendering for legacy"
          " and modern Macs."
      ),
  )
  bundle_id = os.environ.get(
      "APP_BUNDLE_ID", f"com.alientechsoftware.{app_name}"
  )

  tar_x64 = os.environ["TAR_X64"]
  tar_arm = os.environ["TAR_ARM"]

  # 1. Generar icono .icns
  icon_url = f"{host}/{upstream_repo}/{brand_path}/{app_name}-512.png"
  icns_path = f"macports/{app_name}.icns"
  generate_icns(icon_url, icns_path)

  # 2. Calcular métricas criptográficas
  metrics_x64 = get_file_metrics(f"staging/{tar_x64}")
  metrics_arm = get_file_metrics(f"staging/{tar_arm}")
  metrics_icns = get_file_metrics(icns_path)

  # 3. Construir el Portfile directamente dentro de macports/ports/
  ports_dir = "macports/ports"
  portfile_path = f"{ports_dir}/{app_category}/{app_name}/Portfile"
  os.makedirs(os.path.dirname(portfile_path), exist_ok=True)

  portfile_content = f"""# -*- coding: utf-8; mode: tcl; tab-width: 4; indent-tabs-mode: nil; c-basic-offset: 4 -*-

PortSystem          1.0

name                {app_name}
version             {version}
categories          {app_category}
platforms           darwin
supported_archs     x86_64 arm64
license             {{MIT Apache-2}}
maintainers         Luiscas24

description         {app_desc}
long_description    {app_long_desc}
homepage            {gh_server}/{upstream_repo}

master_sites        {rel_base}/:bin \\
                    {repo_url}/macports/:icon

if {{${{configure.build_arch}} eq "arm64"}} {{
    set bin_dist    {app_name}-${{version}}-macos-aarch64
    checksums       ${{bin_dist}}.tar.gz \\
                    rmd160  {metrics_arm['rmd160']} \\
                    sha256  {metrics_arm['sha256']} \\
                    size    {metrics_arm['size']}
}} else {{
    set bin_dist    {app_name}-${{version}}-macos-x86_64
    checksums       ${{bin_dist}}.tar.gz \\
                    rmd160  {metrics_x64['rmd160']} \\
                    sha256  {metrics_x64['sha256']} \\
                    size    {metrics_x64['size']}
}}

distfiles           ${{bin_dist}}.tar.gz:bin \\
                    {app_name}.icns:icon

checksums-append    {app_name}.icns \\
                    rmd160  {metrics_icns['rmd160']} \\
                    sha256  {metrics_icns['sha256']} \\
                    size    {metrics_icns['size']}

extract.only        ${{bin_dist}}.tar.gz
extract.mkdir       yes
use_configure       no
build               {{}}

destroot {{
    xinstall -m 0755 ${{worksrcpath}}/{app_name} ${{destroot}}${{prefix}}/bin/{app_name}

    set app_dir ${{destroot}}${{applications_dir}}/{app_display_name}.app
    xinstall -d ${{app_dir}}/Contents/MacOS
    xinstall -d ${{app_dir}}/Contents/Resources
    ln -s ${{prefix}}/bin/{app_name} ${{app_dir}}/Contents/MacOS/{app_display_name}
    xinstall -m 0644 ${{distpath}}/{app_name}.icns ${{app_dir}}/Contents/Resources/{app_display_name}.icns

    set plist [open "${{app_dir}}/Contents/Info.plist" w]
    puts ${{plist}} "<?xml version=\\"1.0\\" encoding=\\"UTF-8\\"?>"
    puts ${{plist}} "<!DOCTYPE plist PUBLIC \\"-//Apple//DTD PLIST 1.0//EN\\" \\"http://apple.com\\">"
    puts ${{plist}} "<plist version=\\"1.0\\"><dict>"
    puts ${{plist}} "<key>CFBundleExecutable</key><string>{app_display_name}</string>"
    puts ${{plist}} "<key>CFBundleIconFile</key><string>{app_display_name}.icns</string>"
    puts ${{plist}} "<key>CFBundleIdentifier</key><string>{bundle_id}</string>"
    puts ${{plist}} "<key>CFBundleName</key><string>{app_display_name}</string>"
    puts ${{plist}} "<key>CFBundlePackageType</key><string>APPL</string>"
    puts ${{plist}} "<key>CFBundleShortVersionString</key><string>${{version}}</string>"
    puts ${{plist}} "</dict></plist>"
    close ${{plist}}
}}
"""
  with open(portfile_path, "w", encoding="utf-8") as f:
    f.write(portfile_content)

  # 4. Generar PortIndex y PortIndex.quick
  entry = (
      f"portdir {app_category}/{app_name} name {app_name} version {version} "
      f"categories {app_category} platforms darwin maintainers Luiscas24 "
      f"license {{MIT Apache-2}} "
      f"description {{{app_desc}}} "
      f"homepage {gh_server}/{upstream_repo}"
  )
  header = f"{app_name} {len(entry) + 1}\n"

  with open(f"{ports_dir}/PortIndex", "w", encoding="utf-8") as f:
    f.write(header + entry + "\n")

  with open(f"{ports_dir}/PortIndex.quick", "w", encoding="utf-8") as f:
    f.write(f"{app_name} {len(header)}\n")

  # 5. Empaquetar ports.tar.gz (con raíz ports/) y limpiar el árbol temporal
  tar_path = "macports/ports.tar.gz"
  with tarfile.open(tar_path, "w:gz") as tar:
    tar.add(ports_dir, arcname="ports")

  shutil.rmtree(ports_dir)

  # 6. Firmar con signify, derivar clave pública y verificar
  sign_and_verify_macports(
      tar_path=tar_path,
      sig_path="macports/ports.tar.gz.sig",
      pub_path="macports/craft-repo.pub",
      sec_key=signify_sec,
  )

  print("✅ Repositorio MacPorts generado, empaquetado y verificado con signify.")


if __name__ == "__main__":
  main()
