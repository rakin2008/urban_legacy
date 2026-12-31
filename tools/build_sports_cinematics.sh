#!/usr/bin/env bash
# URBAN LEGACY — Plug-and-Play Sports & Club Anime Video Converter (MP4 -> OGV)
# Converts any .mp4 placed inside handoff/sports_videos/ into Android-friendly
# Ogg Theora/Vorbis (.ogv) inside assets/cinematics/sports/ matching story/sports_anime_clips.json.
#
# Examples:
#   handoff/sports_videos/cricket_match_intro.mp4    -> assets/cinematics/sports/cricket_match_intro.ogv
#   handoff/sports_videos/cricket_boundary_01.mp4    -> assets/cinematics/sports/cricket_boundary_01.ogv
#   handoff/sports_videos/football_goal_01.mp4       -> assets/cinematics/sports/football_goal_01.ogv
#   handoff/sports_videos/club_cricket_join.mp4      -> assets/cinematics/sports/club_cricket_join.ogv
#   handoff/sports_videos/national_team_callup.mp4   -> assets/cinematics/sports/national_team_callup.ogv
#
# Usage:
#   bash tools/build_sports_cinematics.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${ROOT_DIR}/handoff/sports_videos"
OUT_DIR="${ROOT_DIR}/assets/cinematics/sports"

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ERROR: ffmpeg is not installed. Install ffmpeg with libtheora/libvorbis first."
  exit 1
fi

ENCODERS="$(ffmpeg -hide_banner -encoders 2>/dev/null || true)"
if ! echo "${ENCODERS}" | grep -q "libtheora"; then
  echo "ERROR: ffmpeg lacks libtheora encoder support."
  exit 1
fi
if ! echo "${ENCODERS}" | grep -q "libvorbis"; then
  echo "ERROR: ffmpeg lacks libvorbis encoder support."
  exit 1
fi

mkdir -p "${SRC_DIR}" "${OUT_DIR}"

shopt -s nullglob
MP4S=("${SRC_DIR}"/*.mp4)
shopt -u nullglob

if [[ ${#MP4S[@]} -eq 0 ]]; then
  echo "No .mp4 files found in ${SRC_DIR}."
  echo "Drop clips named after story/sports_anime_clips.json slots and re-run."
  exit 0
fi

for src in "${MP4S[@]}"; do
  base="$(basename "${src}" .mp4)"
  # Only allow safe lowercase alphanumeric/underscore filenames
  if [[ ! "${base}" =~ ^[a-z0-9_]+$ ]]; then
    echo "SKIP invalid filename '${base}.mp4' (use lowercase letters, numbers, underscores only)."
    continue
  fi
  dst="${OUT_DIR}/${base}.ogv"
  echo "Converting ${base}.mp4 -> assets/cinematics/sports/${base}.ogv ..."
  ffmpeg -y -i "${src}" \
    -vf "scale=960:540:force_original_aspect_ratio=decrease,pad=960:540:(ow-iw)/2:(oh-ih)/2" \
    -r 24 \
    -c:v libtheora -q:v 6 \
    -c:a libvorbis -q:a 4 -ac 2 \
    "${dst}"
done

echo "Done! Current .ogv clips in ${OUT_DIR}:"
ls -lh "${OUT_DIR}"/*.ogv 2>/dev/null || true
