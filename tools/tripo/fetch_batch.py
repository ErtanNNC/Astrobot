"""Tripo modellerini toplu indirir.

    python tools/tripo/fetch_batch.py <liste.tsv> <önizleme_klasörü>

liste.tsv satırı: anahtar<TAB>klasör<TAB>model_url<TAB>image_url
Model assets/models/tripo/<klasör>/<anahtar>.glb olarak (meshopt açılmış, 1K doku) yazılır,
önizleme <önizleme_klasörü>/<anahtar>.png olur. İmzalı URL'ler kısa ömürlüdür ve gizlidir:
liste dosyasını depoya koyma.
"""
import os
import subprocess
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def main() -> None:
    lst, prev = sys.argv[1], sys.argv[2]
    os.makedirs(prev, exist_ok=True)
    for line in open(lst, encoding="utf-8"):
        parts = line.rstrip("\n").split("\t")
        if len(parts) < 3 or not parts[2].startswith("http"):
            continue
        key, folder, murl = parts[0], parts[1], parts[2]
        out = os.path.join(ROOT, "assets", "models", "tripo", folder, key + ".glb")
        r = subprocess.run(["bash", os.path.join(ROOT, "tools", "tripo", "fetch.sh"), out, murl],
                           capture_output=True, text=True)
        print(key, "OK" if r.returncode == 0 else "HATA " + r.stderr[-300:])
        if len(parts) > 3 and parts[3].startswith("http"):
            webp = os.path.join(prev, key + ".webp")
            subprocess.run(["curl", "-sSL", "-o", webp, parts[3]], check=True)
            Image.open(webp).convert("RGB").resize((300, 380)).save(os.path.join(prev, key + ".png"))
            os.remove(webp)


if __name__ == "__main__":
    main()
