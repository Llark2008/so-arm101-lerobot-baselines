#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT_DIR/media/generated/v0_1_summary_demo.mp4}"
THUMBNAIL="${THUMBNAIL:-$ROOT_DIR/media/generated/v0_1_summary_thumbnail.jpg}"

WORKSPACE_IMAGE="$ROOT_DIR/media/workspace_setup.jpg"
RESULT_IMAGE="$ROOT_DIR/media/generated/result_comparison.png"
DATA_DEMO="$ROOT_DIR/media/generated/act50_varied_demonstration_ep01.mp4"
ACT20_FAILURE="$ROOT_DIR/media/generated/act20_missed_grasp_trial01.mp4"
SIDE_BY_SIDE="$ROOT_DIR/media/generated/act20_vs_act50_side_by_side.mp4"
ACT50_SUCCESS="$ROOT_DIR/media/generated/act50_success_trial01.mp4"

LEROBOT_DATA_HOME="${HF_LEROBOT_HOME:-${HOME}/.cache/huggingface/lerobot}"
DEFAULT_ACT50_EVAL="${LEROBOT_DATA_HOME}/Llark/eval_act_50_eval/videos/observation.images.front/chunk-000/file-000.mp4"
ACT50_EVAL_VIDEO="${ACT50_EVAL_VIDEO:-$DEFAULT_ACT50_EVAL}"

FONT="${FONT:-/System/Library/Fonts/Supplemental/Arial.ttf}"
if [[ ! -f "$FONT" ]]; then
  FONT="/System/Library/Fonts/SFNS.ttf"
fi
SLIDE_FONT_SIZE="${SLIDE_FONT_SIZE:-40}"
SLIDE_LINE_SPACING="${SLIDE_LINE_SPACING:-16}"

mkdir -p "$(dirname "$OUT")"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/soarm-summary.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

require_file() {
  local path="$1"
  if [[ ! -f "$path" ]]; then
    echo "Missing required file: $path" >&2
    exit 1
  fi
}

write_text() {
  local path="$1"
  local text="$2"
  printf "%s\n" "$text" > "$path"
}

make_slide() {
  local name="$1"
  local duration="$2"
  local text_file="$3"
  local out="$TMP_DIR/$name.mp4"

  ffmpeg -hide_banner -loglevel warning -y \
    -f lavfi -i "color=c=0x111827:s=1280x720:r=30:d=$duration" \
    -vf "drawtext=fontfile=$FONT:textfile=$text_file:fontcolor=white:fontsize=$SLIDE_FONT_SIZE:x=(w-text_w)/2:y=(h-text_h)/2:line_spacing=$SLIDE_LINE_SPACING,format=yuv420p" \
    -an -c:v libx264 -pix_fmt yuv420p "$out"

  printf "%s\n" "$out"
}

make_image_clip() {
  local name="$1"
  local image="$2"
  local duration="$3"
  local out="$TMP_DIR/$name.mp4"

  ffmpeg -hide_banner -loglevel warning -y \
    -loop 1 -t "$duration" -i "$image" \
    -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,fps=30,format=yuv420p" \
    -an -c:v libx264 -pix_fmt yuv420p "$out"

  printf "%s\n" "$out"
}

make_video_clip() {
  local name="$1"
  local video="$2"
  local start="$3"
  local duration="$4"
  local out="$TMP_DIR/$name.mp4"

  ffmpeg -hide_banner -loglevel warning -y \
    -ss "$start" -t "$duration" -i "$video" \
    -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,fps=30,format=yuv420p" \
    -an -c:v libx264 -pix_fmt yuv420p "$out"

  printf "%s\n" "$out"
}

require_file "$WORKSPACE_IMAGE"
require_file "$RESULT_IMAGE"
require_file "$DATA_DEMO"
require_file "$ACT20_FAILURE"
require_file "$SIDE_BY_SIDE"
require_file "$ACT50_SUCCESS"

write_text "$TMP_DIR/01_title.txt" "SO-ARM101 LeRobot Baselines
Version 0.1 reproduction and baseline study"
write_text "$TMP_DIR/03_pipeline.txt" "Closed-loop real robot pipeline
calibration -> teleoperation -> dataset
ACT training -> real evaluation"
write_text "$TMP_DIR/05_act20.txt" "ACT-20 baseline
20 narrow demonstrations
real robot success: 7/20"
write_text "$TMP_DIR/08_act50.txt" "ACT-50 varied-data baseline
50 position-varied demonstrations
real robot success: 20/20"
write_text "$TMP_DIR/12_takeaway.txt" "Main takeaway
dataset coverage fixed the first bottleneck
reproduction and baseline study
not a new algorithm"
write_text "$TMP_DIR/13_limits.txt" "Limits
single task, single camera
small real robot dataset
separate OOD shifted-position benchmark
not run"

SEGMENTS=()
SEGMENTS+=("$(make_slide 01_title 8 "$TMP_DIR/01_title.txt")")
SEGMENTS+=("$(make_image_clip 02_workspace "$WORKSPACE_IMAGE" 12)")
SEGMENTS+=("$(make_slide 03_pipeline 8 "$TMP_DIR/03_pipeline.txt")")
SEGMENTS+=("$(make_video_clip 04_data_demo "$DATA_DEMO" 0 15)")
SEGMENTS+=("$(make_slide 05_act20 7 "$TMP_DIR/05_act20.txt")")
SEGMENTS+=("$(make_video_clip 06_act20_failure "$ACT20_FAILURE" 0 11.8)")
SEGMENTS+=("$(make_video_clip 07_side_by_side "$SIDE_BY_SIDE" 0 11.7)")
SEGMENTS+=("$(make_slide 08_act50 7 "$TMP_DIR/08_act50.txt")")
SEGMENTS+=("$(make_video_clip 09_act50_success_1 "$ACT50_SUCCESS" 0 14.8)")

if [[ -f "$ACT50_EVAL_VIDEO" ]]; then
  SEGMENTS+=("$(make_video_clip 10_act50_success_2 "$ACT50_EVAL_VIDEO" 59.8 14.8)")
  SEGMENTS+=("$(make_video_clip 10_act50_success_3 "$ACT50_EVAL_VIDEO" 119.6 14.8)")
  SEGMENTS+=("$(make_video_clip 10_act50_success_4 "$ACT50_EVAL_VIDEO" 179.4 14.8)")
else
  echo "ACT50_EVAL_VIDEO not found; reusing the existing ACT-50 success clip." >&2
  SEGMENTS+=("$(make_video_clip 10_act50_success_2 "$ACT50_SUCCESS" 0 14.8)")
  SEGMENTS+=("$(make_video_clip 10_act50_success_3 "$ACT50_SUCCESS" 0 14.8)")
  SEGMENTS+=("$(make_video_clip 10_act50_success_4 "$ACT50_SUCCESS" 0 14.8)")
fi

SEGMENTS+=("$(make_image_clip 11_results "$RESULT_IMAGE" 12)")
SEGMENTS+=("$(make_slide 12_takeaway 12 "$TMP_DIR/12_takeaway.txt")")
SEGMENTS+=("$(make_slide 13_limits 8 "$TMP_DIR/13_limits.txt")")

CONCAT_LIST="$TMP_DIR/concat.txt"
for segment in "${SEGMENTS[@]}"; do
  printf "file '%s'\n" "$segment" >> "$CONCAT_LIST"
done

ffmpeg -hide_banner -loglevel warning -y \
  -f concat -safe 0 -i "$CONCAT_LIST" \
  -c copy "$OUT"

ffmpeg -hide_banner -loglevel warning -y \
  -ss 2 -i "$OUT" -frames:v 1 \
  -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,format=yuv420p" \
  -update 1 \
  "$THUMBNAIL"

chmod 644 "$OUT" "$THUMBNAIL"

echo "Wrote summary demo: $OUT"
echo "Wrote thumbnail: $THUMBNAIL"
