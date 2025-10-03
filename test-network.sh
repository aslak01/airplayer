#!/usr/bin/env bash
set -euo pipefail

get_lan_ip() {
    if command -v ipconfig >/dev/null 2>&1; then
        ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "localhost"
    else
        hostname -I | awk '{print $1}'
    fi
}

LAN_IP=$(get_lan_ip)
PORT=${PORT:-8080}

echo "🌐 Network Diagnostics"
echo ""
echo "LAN IP:     $LAN_IP"
echo "Server URL: http://$LAN_IP:$PORT"
echo ""

if curl -s "http://localhost:$PORT" > /dev/null 2>&1; then
    echo "✅ Server running"
else
    echo "❌ Server not running (npm start)"
    exit 1
fi

if [ -f "./stream/playlist.m3u8" ]; then
    echo "✅ Playlist exists"

    if curl -s "http://$LAN_IP:$PORT/stream/playlist.m3u8" > /dev/null 2>&1; then
        echo "✅ Stream accessible via LAN"
        echo ""
        echo "Test URL: http://$LAN_IP:$PORT"
    else
        echo "⚠️  Not accessible via LAN (firewall?)"
    fi

    SEGMENT_COUNT=$(ls -1 ./stream/segment*.ts 2>/dev/null | wc -l | tr -d ' ')
    echo ""
    echo "Segments: $SEGMENT_COUNT"
else
    echo "⚠️  No stream (run ./play.sh <URL>)"
fi
