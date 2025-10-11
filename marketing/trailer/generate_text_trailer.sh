#!/usr/bin/env bash
set -euo pipefail

# Generates a full 1080p60 textual trailer using ffmpeg only.
# Uses narration text and captions to create motion-graphics slides with background gradient and optional music.

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="$ROOT_DIR/output"
OUT_FILE="$OUT_DIR/full_trailer.mp4"
MUSIC_FILE="$ROOT_DIR/music.mp3"
NARRATION_FILE="$ROOT_DIR/narration_pt.txt"
CAPTIONS_FILE="$ROOT_DIR/captions_pt.srt"
ONSCREEN_FILE="$ROOT_DIR/on_screen_text.md"

mkdir -p "$OUT_DIR"

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ffmpeg não encontrado. Tente instalar: sudo apt-get update && sudo apt-get install -y ffmpeg" >&2
  exit 2
fi

# Build a slideshow input based on narration lines
mapfile -t LINES < <(sed -e 's/\r$//' "$NARRATION_FILE" | sed '/^\s*$/d')

# Create a drawtext file for each slide and concat them
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

SLIDE_LIST="$TMP_DIR/slides.txt"
: > "$SLIDE_LIST"

i=0
for line in "${LINES[@]}"; do
  i=$((i+1))
  DUR=3.0
  # Generate slide i
  # Simple black background at 1080p60 with fade in/out and text centered
  FONTFILE="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
  if [ -f "$FONTFILE" ]; then
    DRAWTEXT="drawtext=fontfile='$FONTFILE':text='${line//:/\:}':fontcolor=white:fontsize=54:borderw=2:bordercolor=black@0.6:box=1:boxcolor=black@0.35:boxborderw=12:x=(w-text_w)/2:y=(h-text_h)/2"
  else
    DRAWTEXT="drawtext=font='DejaVu Sans':text='${line//:/\:}':fontcolor=white:fontsize=54:borderw=2:bordercolor=black@0.6:box=1:boxcolor=black@0.35:boxborderw=12:x=(w-text_w)/2:y=(h-text_h)/2"
  fi
  ffmpeg -y -f lavfi -i "color=black:s=1920x1080:d=$DUR:r=60" -vf "fade=t=in:st=0:d=0.3,fade=t=out:st=$(awk -v d=$DUR 'BEGIN{printf "%.2f", d-0.4}') :d=0.4,$DRAWTEXT" -c:v libx264 -preset medium -crf 19 "$TMP_DIR/slide_${i}.mp4"
  echo "file '$TMP_DIR/slide_${i}.mp4'" >> "$SLIDE_LIST"
  echo "duration $DUR" >> "$SLIDE_LIST"
done

# Concat slides
CONCAT_OUT="$TMP_DIR/concat.mp4"
ffmpeg -y -f concat -safe 0 -i "$SLIDE_LIST" -c copy "$CONCAT_OUT"

# Add simple music if present and burn captions
if [ -f "$MUSIC_FILE" ]; then
  # If source has no audio, mix music only
  ffmpeg -y -i "$CONCAT_OUT" -i "$MUSIC_FILE" -filter_complex "[1:a]volume=0.25[a]" -map 0:v -map "[a]" -c:v libx264 -crf 19 -preset medium -c:a aac -b:a 192k "$TMP_DIR/with_audio.mp4"
  VIDEO_IN="$TMP_DIR/with_audio.mp4"
else
  VIDEO_IN="$CONCAT_OUT"
fi

# Burn SRT if available
if [ -f "$CAPTIONS_FILE" ]; then
  ffmpeg -y -i "$VIDEO_IN" -vf "subtitles='$CAPTIONS_FILE':force_style='FontName=DejaVu Sans,FontSize=20,Outline=1,Shadow=1'" -c:v libx264 -crf 19 -preset medium -c:a copy "$OUT_FILE"
else
  ffmpeg -y -i "$VIDEO_IN" -c:v libx264 -crf 19 -preset medium -c:a copy "$OUT_FILE"
fi

echo "Trailer gerado: $OUT_FILE"
