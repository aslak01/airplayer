import express, { static as stc } from 'express';
import cors from 'cors';
import { networkInterfaces } from 'os';

const app = express();
const PORT = process.env.PORT || 8080;

app.use(cors());
app.use(stc('public'));

app.use('/stream', stc('stream', {
  setHeaders: (res, filepath) => {
    if (filepath.endsWith('.m3u8')) {
      res.setHeader('Content-Type', 'application/vnd.apple.mpegurl');
    } else if (filepath.endsWith('.ts')) {
      res.setHeader('Content-Type', 'video/mp2t');
    }
  }
}));

function getLanIp() {
  const interfaces = networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      if (iface.family === 'IPv4' && !iface.internal) {
        return iface.address;
      }
    }
  }
  return 'localhost';
}

app.listen(PORT, '0.0.0.0', () => {
  const lanIp = getLanIp();
  console.log('\n🎵 AirPlay HLS Server Running\n');
  console.log(`   Local:   http://localhost:${PORT}`);
  console.log(`   LAN:     http://${lanIp}:${PORT}`);
  console.log('\n📺 Open the LAN URL in Safari to use AirPlay\n');
  console.log(`   Make sure your Apple TV can reach ${lanIp}\n`);
});
