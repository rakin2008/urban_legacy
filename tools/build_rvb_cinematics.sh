#!/usr/bin/env bash
# URBAN LEGACY — Red vs Blue Cinematic Conversion Pipeline (MP4 -> OGV)
# Converts user-supplied MP4 intros into Godot-compatible Ogg Theora/Vorbis (.ogv)
# files under res://assets/cinematics/rvb/ so director.gd plays them automatically
# instead of falling back to chapter_0.ogv.
#
# Requirements (NOT preinstalled in headless remote VM):
#   ffmpeg compiled with --enable-libtheora and --enable-libvorbis
#
# Usage:
#   chmod +x tools/build_rvb_cinematics.sh
#   bash tools/build_rvb_cinematics.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${ROOT_DIR}/assets/cinematics/rvb"
OPENING_IN="${ROOT_DIR}/handoff/rvb_opening_intro.mp4"
M1_IN="${ROOT_DIR}/handoff/rvb_mission1_intro.mp4"
OPENING_OUT="${OUT_DIR}/rvb_opening_intro.ogv"
M1_OUT="${OUT_DIR}/rvb_mission1_intro.ogv"

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ERROR: ffmpeg is not installed. Install ffmpeg with libtheora/libvorbis first."
  echo "  Ubuntu/Debian: sudo apt-get install -y ffmpeg"
  exit 1
fi

ENCODERS="$(ffmpeg -hide_banner -encoders 2>/dev/null || true)"
if ! echo "${ENCODERS}" | grep -q "libtheora"; then
  echo "ERROR: ffmpeg lacks libtheora encoder support (required for Godot VideoStreamTheora .ogv)."
  exit 1
fi
if ! echo "${ENCODERS}" | grep -q "libvorbis"; then
  echo "ERROR: ffmpeg lacks libvorbis encoder support (required for Godot .ogv audio)."
  exit 1
fi

mkdir -p "${OUT_DIR}"

if [[ -f "${OPENING_IN}" ]]; then
  echo "[1/2] Converting rvb_opening_intro.mp4 (155s) -> ${OPENING_OUT} (960x540, q=5)..."
  ffmpeg -y -i "${OPENING_IN}" \
    -vf "scale=960:540:force_original_aspect_ratio=decrease,pad=960:540:(ow-iw)/2:(oh-ih)/2" \
    -r 24 \
    -c:v libtheora -q:v 5 \
    -c:a libvorbis -q:a 4 -ac 2 \
    "${OPENING_OUT}"
else
  echo "WARN: Missing ${OPENING_IN}; skipping opening intro."
fi

if [[ -f "${M1_IN}" ]]; then
  echo "[2/2] Converting rvb_mission1_intro.mp4 (64s) -> ${M1_OUT} (1280x720 -> 960x540, q=7)..."
  ffmpeg -y -i "${M1_IN}" \
    -vf "scale=960:540:force_original_aspect_ratio=decrease,pad=960:540:(ow-iw)/2:(oh-ih)/2" \
    -r 24 \
    -c:v libtheora -q:v 7 \
    -c:a libvorbis -q:a 5 -ac 2 \
    "${M1_OUT}"
else
  echo "WARN: Missing ${M1_IN}; skipping mission 1 intro."
fi

echo "Done! Verify output sizes:"
ls -lh "${OUT_DIR}"/*.ogv 2>/dev/null || true
echo "Note: Open the project in Godot 4.8 once so .ogv.uid/import metadata is generated."
