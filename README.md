# airplayer

Stream any URL to Apple TV via AirPlay. Uses yt-dlp to resolve URLs, ffmpeg to create HLS segments (stream copy—no transcoding), and serves via Node/Express to Safari for AirPlay casting.

## Install

```bash
npm install
brew install ffmpeg yt-dlp
```

## Run

```bash
# Terminal 1: start server
npm start

# Terminal 2: start stream
./play.sh "https://www.youtube.com/watch?v=..."
```

Open Safari at LAN URL (shown in terminal), play video, click AirPlay icon.

## Files

- `server-hls.js` — Express server (serves `/public` and `/stream`)
- `play.sh` — Resolves URL with yt-dlp, remuxes to HLS with ffmpeg
- `public/index.html` — HTML5 video player
- `test-network.sh` — Network diagnostics

## Notes

- Must use Safari (Chrome/Firefox lack AirPlay support)
- Server binds to `0.0.0.0` so Apple TV can reach it
- Uses stream copy (no transcoding) for minimal CPU usage
- Requires Mac and Apple TV on same LAN

## License

MIT
