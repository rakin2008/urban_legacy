#!/usr/bin/env bash
# URBAN LEGACY — Mission / Side-Mission / Task Anime Video Converter (MP4 -> OGV)
# Usage:
#   bash tools/build_mission_cinematics.sh <input_folder_or_zip> [missions|side_missions|tasks]
#
# Converts all .mp4 files into mobile-friendly 854x480 24fps Ogg Theora/Vorbis (.ogv)
# under res://assets/cinematics/<bucket>/ so director.gd:play_mission_clip() plays them
# automatically with synchronized dual-narrator Bengali voice narration.

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <input_dir_or_zip> [missions|side_missions|tasks]"
  exit 1
fi

SRC="$1"
BUCKET="${2:-missions}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${ROOT_DIR}/assets/cinematics/${BUCKET}"
TMP_DIR=""

cleanup() {
  if [[ -n "${TMP_DIR}" && -d "${TMP_DIR}" ]]; then
    rm -rf "${TMP_DIR}"
  fi
}
trap cleanup EXIT

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ERROR: ffmpeg is required."
  exit 1
fi

if [[ -f "${SRC}" && "${SRC}" == *.zip ]]; then
  TMP_DIR="$(mktemp -d)"
  unzip -q -o "${SRC}" -d "${TMP_DIR}"
  SRC="${TMP_DIR}"
fi

if [[ ! -d "${SRC}" ]]; then
  echo "ERROR: Input directory not found: ${SRC}"
  exit 1
fi

mkdir -p "${OUT_DIR}"
COUNT=0
while IFS= read -r -d '' mp4; do
  base="$(basename "${mp4}" .mp4)"
  safe="$(echo "${base}" | tr '[:upper:] ' '[:lower:]_' | tr -cd 'a-z0-9_-')"
  out="${OUT_DIR}/${safe}.ogv"
  echo "Converting ${base}.mp4 -> ${out}..."
  ffmpeg -y -i "${mp4}" \
    -vf "scale=854:480:force_original_aspect_ratio=decrease,pad=854:480:(ow-iw)/2:(oh-ih)/2" \
    -r 24 -c:v libtheora -q:v 5 -c:a libvorbis -q:a 4 -ac 2 \
    "${out}" >/dev/null 2>&1
  COUNT=$((COUNT + 1))
done < <(find "${SRC}" -type f -iname "*.mp4" -print0)

echo "Converted ${COUNT} clip(s) into ${OUT_DIR}."
