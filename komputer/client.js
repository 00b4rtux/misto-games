// Misto – aplikacja na komputer: pokazuje gre w osobnym oknie. Sama gra laczy sie z serwerem Misto.
const http = require('http'), fs = require('fs'), path = require('path');
const { spawn, exec } = require('child_process');
let PAGE = null;
try { const sea = require('node:sea'); if (sea.isSea()) PAGE = Buffer.from(sea.getAsset('index.html')); } catch (e) {}
if (!PAGE) PAGE = fs.readFileSync(path.join(__dirname, 'index.html'));
const PORT = 47615, URL_ = 'http://127.0.0.1:' + PORT + '/';
let last = Date.now(), seen = false;
function openWindow() {
  if (process.env.MISTO_NO_OPEN) return;
  const args = ['--app=' + URL_, '--window-size=470,880'];
  const tryRun = (list, fallback) => {
    const exe = list.find(f => { try { return fs.existsSync(f); } catch (e) { return false; } });
    if (!exe) return fallback();
    try { const c = spawn(exe, args, { detached: true, stdio: 'ignore' }); c.on('error', fallback); c.unref(); } catch (e) { fallback(); }
  };
  if (process.platform === 'win32') {
    const pf = [process.env['ProgramFiles(x86)'], process.env.ProgramFiles, process.env.LOCALAPPDATA].filter(Boolean);
    const list = []; for (const d of pf) list.push(path.join(d, 'Microsoft', 'Edge', 'Application', 'msedge.exe'), path.join(d, 'Google', 'Chrome', 'Application', 'chrome.exe'));
    tryRun(list, () => exec('start "" "' + URL_ + '"'));
  } else {
    const list = ['/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/usr/bin/chromium', '/usr/bin/chromium-browser', '/snap/bin/chromium', '/usr/bin/microsoft-edge', '/usr/bin/brave-browser'];
    tryRun(list, () => exec((process.platform === 'darwin' ? 'open "' : 'xdg-open "') + URL_ + '"'));
  }
}
const server = http.createServer((req, res) => {
  if (req.url === '/alive') { last = Date.now(); seen = true; res.writeHead(204); return res.end(); }
  if (req.url === '/health') { res.writeHead(200); return res.end('misto-client'); }
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-cache' }); res.end(PAGE);
});
server.on('error', e => {
  if (e.code === 'EADDRINUSE') { openWindow(); setTimeout(() => process.exit(0), 1500); }   // Misto juz dziala: pokaz okno jeszcze raz
  else { console.log('Blad: ' + e.message); setTimeout(() => process.exit(1), 5000); }
});
server.on('listening', () => {
  console.log('\n  MISTO dziala. Gra otwiera sie w osobnym oknie.\n  To okno zamknie sie samo po zamknieciu gry.\n');
  openWindow();
  setInterval(() => { if (Date.now() - last > (seen ? 180000 : 600000)) process.exit(0); }, 10000);
});
server.listen(PORT, '127.0.0.1');
