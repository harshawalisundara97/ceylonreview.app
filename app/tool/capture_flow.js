// Scripted review captures of the developer gallery (lib/main_gallery.dart).
// See docs/redesign/phase-2/README.md → "Capturing".
//
// usage: node tool/capture_flow.js <webDir> <outDir> <spec.json>
// spec: [{name, q, w?, h?, dpr?, steps: [step, ...]}]
//   q:     the gallery query string, e.g. "screen=saved&user=1&saved=6"
//   steps: ["tap", x, y] | ["type", "text"] | ["key", "Tab"] | ["wait", ms]
//          | ["scroll", dy, x?] | ["shot", "file-name"]
//   (scroll from column x, default the middle; keep it off embedded maps)
// Taps are in CSS pixels of the w × h viewport (default 390 × 844).
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const [webDir, outDir, specFile] = process.argv.slice(2);
const spec = JSON.parse(fs.readFileSync(specFile, 'utf8'));
const types = {'.js':'text/javascript','.html':'text/html','.json':'application/json','.wasm':'application/wasm','.css':'text/css','.png':'image/png','.ttf':'font/ttf','.otf':'font/otf','.svg':'image/svg+xml'};
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(req.url.split('?')[0]); if (p === '/') p = '/index.html';
  const f = path.join(webDir, p);
  if (!f.startsWith(webDir) || !fs.existsSync(f)) { res.writeHead(404); return res.end(); }
  res.writeHead(200, {'Content-Type': types[path.extname(f)] || 'application/octet-stream'});
  fs.createReadStream(f).pipe(res);
}).listen(0);
(async () => {
  const port = server.address().port;
  const browser = await chromium.launch();
  fs.mkdirSync(outDir, { recursive: true });
  for (const s of spec) {
    const ctx = await browser.newContext({ viewport: { width: s.w || 390, height: s.h || 844 }, deviceScaleFactor: s.dpr || 1,
      geolocation: { latitude: 6.9271, longitude: 79.8612 }, permissions: ['geolocation'] });
    const page = await ctx.newPage();
    const errs = [];
    page.on('console', m => { if (m.type() === 'error' && !m.text().includes('Failed to load resource')) errs.push(m.text()); });
    page.on('pageerror', e => errs.push(String(e)));
    await page.goto(`http://localhost:${port}/?${s.q}`);
    await page.waitForTimeout(9000);
    for (const st of s.steps) {
      const [op, a, b] = st;
      if (op === 'tap') { await page.mouse.click(a, b); await page.waitForTimeout(1200); }
      else if (op === 'type') { await page.keyboard.type(a, { delay: 40 }); await page.waitForTimeout(800); }
      else if (op === 'key') { await page.keyboard.press(a); await page.waitForTimeout(800); }
      else if (op === 'wait') await page.waitForTimeout(a);
      else if (op === 'scroll') { await page.mouse.move(b ?? (s.w||390)/2, (s.h||844)*0.5); for (let i=0;i<Math.abs(a)/100;i++){await page.mouse.wheel(0, Math.sign(a)*100); await page.waitForTimeout(40);} await page.waitForTimeout(1500); }
      else if (op === 'shot') { await page.mouse.move(1, 1); await page.screenshot({ path: path.join(outDir, a + '.png') }); }
    }
    if (errs.length) console.log(s.name, 'errors:', errs.slice(0, 3).join(' | ').slice(0, 400));
    await ctx.close();
  }
  await browser.close(); server.close();
})();
