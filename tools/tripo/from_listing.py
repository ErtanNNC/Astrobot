"""tripo_list_model_assets çıktısından (JSON dosyası) indirme listesi üretir.

    python tools/tripo/from_listing.py <listeleme.json> [<listeleme2.json> ...] > batch.tsv

Yalnızca tools/tripo/library.tsv içinde görev kimliği olan ve projede henüz .glb'si
bulunmayan modelleri yazar. Hesapta başka yollarla üretilmiş modellere dokunmaz.
Çıktı satırı: anahtar<TAB>klasör<TAB>model_url<TAB>image_url (fetch_batch.py girdisi).
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def main() -> None:
    lib = {}
    for line in open(os.path.join(ROOT, "tools", "tripo", "library.tsv"), encoding="utf-8"):
        p = line.rstrip("\n").split("\t")
        if len(p) >= 3 and p[0] != "key":
            lib[p[2]] = (p[0], p[1])
    for path in sys.argv[1:]:
        data = json.load(open(path, encoding="utf-8"))
        for m in data.get("models", []):
            tid = m.get("source_task_id")
            if tid not in lib or not m.get("model_url"):
                continue
            key, folder = lib[tid]
            if os.path.exists(os.path.join(ROOT, "assets", "models", "tripo", folder, key + ".glb")):
                continue
            print("\t".join([key, folder, m["model_url"], m.get("image_url", "")]))


if __name__ == "__main__":
    main()
