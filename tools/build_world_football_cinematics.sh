#!/usr/bin/env bash
# URBAN LEGACY — World Football Anime Video Batch Converter (MP4 -> OGV)
# Converts .mp4 clips placed in handoff/world_football_videos/{players,matches,reels}/
# into Godot-native Ogg Theora/Vorbis (.ogv) under assets/cinematics/football_world/.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_BASE="${ROOT_DIR}/handoff/world_football_videos"
OUT_BASE="${ROOT_DIR}/assets/cinematics/football_world"

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ERROR: ffmpeg is not installed (libtheora + libvorbis required)."
  exit 1
fi
ENCODERS="$(ffmpeg -hide_banner -encoders 2>/dev/null || true)"
if ! echo "${ENCODERS}" | grep -q "libtheora" || ! echo "${ENCODERS}" | grep -q "libvorbis"; then
  echo "ERROR: ffmpeg lacks libtheora/libvorbis encoder support."
  exit 1
fi

for grp in players matches reels; do
  mkdir -p "${SRC_BASE}/${grp}" "${OUT_BASE}/${grp}"
  shopt -s nullglob
  files=("${SRC_BASE}/${grp}"/*.mp4)
  shopt -u nullglob
  for src in "${files[@]}"; do
    base="$(basename "${src}" .mp4)"
    if [[ ! "${base}" =~ ^[a-z0-9_]+$ ]]; then
      echo "SKIP invalid filename: ${grp}/${base}.mp4"
      continue
    fi
    dst="${OUT_BASE}/${grp}/${base}.ogv"
    echo "[${grp}] ${base}.mp4 -> ${dst}"
    ffmpeg -y -i "${src}" \
      -vf "scale=960:540:force_original_aspect_ratio=decrease,pad=960:540:(ow-iw)/2:(oh-ih)/2" \
      -r 24 -c:v libtheora -q:v 6 -c:a libvorbis -q:a 4 -ac 2 "${dst}"
  done
done

echo "Done! Current .ogv counts:"
for grp in players matches reels; do
  cnt="$(find "${OUT_BASE}/${grp}" -maxdepth 1 -name '*.ogv' | wc -l)"
  echo "  ${grp}: ${cnt} .ogv"
done
