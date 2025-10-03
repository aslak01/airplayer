#!/usr/bin/env bash
set -euo pipefail

STREAM_DIR="./stream"
PLAYLIST="${STREAM_DIR}/playlist.m3u8"
SEGMENT_PATTERN="${STREAM_DIR}/segment%03d.ts"

HLS_TIME=4
HLS_LIST_SIZE=0
HLS_FLAGS="independent_segments"
HLS_PLAYLIST_TYPE="vod" # VOD mode - full scrubbing support

usage() {
    echo "Usage: $0 <URL>"
    echo "Example: $0 'https://www.youtube.com/watch?v=...'"
    exit 1
}

[ $# -eq 0 ] && usage

INPUT_URL="$1"

command -v ffmpeg >/dev/null 2>&1 || {
    echo "ERROR: ffmpeg not installed (brew install ffmpeg)"
    exit 1
}

command -v yt-dlp >/dev/null 2>&1 || {
    echo "ERROR: yt-dlp not installed (brew install yt-dlp)"
    exit 1
}

echo "==> Resolving URL..."

rm -rf "${STREAM_DIR:?}"/*
mkdir -p "$STREAM_DIR"

# Use temp file approach for full video with scrubbing support
# yt-dlp downloads and merges to temp, ffmpeg remuxes the complete file
TEMP_FILE=$(mktemp -t airplayer.XXXXXX).mp4
trap 'rm -f "$TEMP_FILE"' EXIT

echo "==> Downloading and merging with yt-dlp..."
echo "    (this ensures proper duration handling)"

yt-dlp -f 'bestvideo[ext=mp4][vcodec^=avc1]+bestaudio[ext=m4a]/best[ext=mp4]/best' \
    -o "$TEMP_FILE" \
    "$INPUT_URL"

echo ""
echo "==> Remuxing to HLS with full scrubbing support..."

ffmpeg \
    -i "$TEMP_FILE" \
    -c copy \
    -f hls \
    -hls_time "$HLS_TIME" \
    -hls_list_size "$HLS_LIST_SIZE" \
    -hls_flags "$HLS_FLAGS" \
    -hls_playlist_type "$HLS_PLAYLIST_TYPE" \
    -hls_segment_type mpegts \
    -hls_segment_filename "$SEGMENT_PATTERN" \
    "$PLAYLIST"

rm -f "$TEMP_FILE"

echo ""
echo "✅ Done"
