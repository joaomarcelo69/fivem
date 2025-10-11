#!/usr/bin/env bash
set -euo pipefail

# Quick concat teaser renderer using ffmpeg.
# Put your input mp4 clips into marketing/trailer/clips/
# Optional: provide music at marketing/trailer/music.mp3

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLIPS_DIR="$ROOT_DIR/clips"
OUT_DIR="$ROOT_DIR/output"
LIST_FILE="$ROOT_DIR/concat_list.txt"
MUSIC_FILE="$ROOT_DIR/music.mp3"
OUT_FILE="$OUT_DIR/trailer_teaser.mp4"

mkdir -p "$OUT_DIR"

if [ ! -d "$CLIPS_DIR" ]; then
  echo "Coloque clipes .mp4 em $CLIPS_DIR" >&2
  exit 1
fi

# Build concat list
: > "$LIST_FILE"
shopt -s nullglob
for f in "$CLIPS_DIR"/*.mp4; do
  echo "file '$f'" >> "$LIST_FILE"
  echo "duration 2.0" >> "$LIST_FILE"
done

if [ ! -s "$LIST_FILE" ]; then
  echo "Sem clipes para juntar em $CLIPS_DIR" >&2
  exit 1
fi

# Render concat with simple fade in/out and optional music ducking
FILTERS=""
if [ -f "$MUSIC_FILE" ]; then
  ffmpeg -y -f concat -safe 0 -i "$LIST_FILE" -i "$MUSIC_FILE" \
    -filter_complex "[0:v]settb=AVTB,format=yuv420p,fps=60,scale=1920:-2,fade=t=in:st=0:d=0.5,fade=t=out:st=25:d=0.7[v]; [0:a]anull[a0]; [1:a]volume=0.25[a1]; [a0][a1]amix=inputs=2:duration=first:dropout_transition=2[a]" \
    -map "[v]" -map "[a]" -c:v libx264 -preset medium -crf 19 -c:a aac -b:a 192k -shortest "$OUT_FILE"
else
  ffmpeg -y -f concat -safe 0 -i "$LIST_FILE" \
    -vf "settb=AVTB,format=yuv420p,fps=60,scale=1920:-2,fade=t=in:st=0:d=0.5,fade=t=out:st=25:d=0.7" \
    -c:v libx264 -preset medium -crf 19 -an "$OUT_FILE"
fi

echo "Render concluído: $OUT_FILE"
