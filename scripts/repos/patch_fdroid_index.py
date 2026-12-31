#!/usr/bin/env python3
import hashlib
import json
import os
import subprocess
import zipfile

def main() -> None:
  version = os.environ["VERSION"]
  proj_id = os.environ["GL_PROJ_ID"]
  app_name = os.environ.get("APP_NAME", "notecraft")
  fdroid_dir = os.environ.get("FDROID_DIR", "fdroid")

  host = "https://gitlab.com"
  path = f"/api/v4/projects/{proj_id}/packages/generic/{app_name}/{version}"
  release_url = f"{host}{path}"

  repo_dir = os.path.join(fdroid_dir, "repo")
  v1_jar = os.path.join(repo_dir, "index-v1.jar")
  v1_json = os.path.join(repo_dir, "index-v1.json")
  v2_json = os.path.join(repo_dir, "index-v2.json")
  entry_jar = os.path.join(repo_dir, "entry.jar")
  keystore = os.path.join(fdroid_dir, "keystore.p12")

  # 1. Actualizar index-v1.json dentro de repo/index-v1.jar
  with zipfile.ZipFile(v1_jar, "r") as zin:
    v1 = json.loads(zin.read("index-v1.json").decode("utf-8"))

  v1["repo"]["mirrors"] = [release_url]

  with open(v1_json, "w", encoding="utf-8") as f:
    json.dump(v1, f, separators=(",", ":"))

  with zipfile.ZipFile(v1_jar, "w", zipfile.ZIP_DEFLATED) as zout:
    zout.write(v1_json, "index-v1.json")

  # 2. Actualizar repo/index-v2.json y recalcular sha256/size en repo/entry.jar
  if os.path.exists(v2_json):
    with open(v2_json, encoding="utf-8") as f:
      v2 = json.load(f)

    v2["repo"]["mirrors"] = [{"url": release_url, "isPrimary": True}]
    raw_v2 = json.dumps(v2, separators=(",", ":")).encode("utf-8")

    with open(v2_json, "wb") as f:
      f.write(raw_v2)

    with zipfile.ZipFile(entry_jar, "r") as zin:
      entry = json.loads(zin.read("entry.json").decode("utf-8"))

    entry["index"]["sha256"] = hashlib.sha256(raw_v2).hexdigest()
    entry["index"]["size"] = len(raw_v2)

    with zipfile.ZipFile(entry_jar, "w", zipfile.ZIP_DEFLATED) as zout:
      zout.writestr("entry.json", json.dumps(entry, separators=(",", ":")))

  # 3. Firmar los archivos JAR con jarsigner y el keystore PKCS12
  for jar in [v1_jar, entry_jar]:
    if os.path.exists(jar):
      subprocess.run(
          [
              "jarsigner",
              "-keystore",
              keystore,
              "-storetype",
              "PKCS12",
              "-storepass",
              "",
              "-keypass",
              "",
              jar,
              "craftrepo",
          ],
          check=True,
      )

if __name__ == "__main__":
  main()
