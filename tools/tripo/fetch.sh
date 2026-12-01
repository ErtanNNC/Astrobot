#!/usr/bin/env bash
# Tripo Studio'dan gelen GLB'yi Godot'un okuyabileceği hale getirir.
#   tools/tripo/fetch.sh <hedef.glb> '<model_url>' [doku_px]
# Tripo GLB'leri EXT_meshopt_compression + KHR_mesh_quantization kullanır; Godot bunları
# okuyamaz. gltf-transform ile açılır, dokular küçültülür (varsayılan 1024 px, telefon için).
# Gerekli: Node.js ve gltf-transform (npm i -g @gltf-transform/cli ya da GLTFT değişkeni).
set -euo pipefail
out="$1"; url="$2"; px="${3:-1024}"
GLTFT="${GLTFT:-gltf-transform}"
raw="$(mktemp -d)"
curl -sSL -o "$raw/in.glb" "$url"
"$GLTFT" dequantize "$raw/in.glb" "$raw/dq.glb" >/dev/null
mkdir -p "$(dirname "$out")"
"$GLTFT" resize --width "$px" --height "$px" "$raw/dq.glb" "$out" >/dev/null
rm -r "${raw:?}"
echo "$out: $(du -h "$out" | cut -f1)"
