// Usage: node cap.js <outdir> <profileDir|-> <name=query[;action]> ...
// action: search:<text> | tap:<x>,<y> | scroll:<dy> | wait:<ms>
const { chromium } = require('playwright');
(async () => {
  const [,, out, profile, ...shots] = process.argv;
  const opts = { viewport: { width: 430, height: 932 }, deviceScaleFactor: 3,
    args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] };
  const browser = profile === '-' ? await chromium.launch(opts) : null;
  const ctx = browser ? await browser.newContext(opts)
                      : await chromium.launchPersistentContext(profile, opts);
  const fs = require('fs');
  // Optional: cached-photos/map.json maps a photo URL to a local copy the
  // browser had already downloaded ({ url: { file, type } }). Not committed.
  const mapFile = __dirname + '/cached-photos/map.json';
  const photos = fs.existsSync(mapFile) ? JSON.parse(fs.readFileSync(mapFile)) : {};
  // No request reaches Wikimedia: photos already loaded are served from local
  // copies; anything else fails and the app shows its designed fallback.
  await ctx.route(/upload\.wikimedia\.org/, route => {
    const hit = photos[route.request().url()];
    if (!hit) return route.abort();
    return route.fulfill({ status: 200, body: fs.readFileSync(__dirname + '/' + hit.file),
      headers: { 'content-type': hit.type || 'image/jpeg', 'access-control-allow-origin': '*' } });
  });
  for (const s of shots) {
    const i = s.indexOf('='); const name = s.slice(0, i), rest = s.slice(i + 1);
    const [query, ...actions] = rest.split(';');
    const p = await ctx.newPage();
    const errors = [];
    p.on('console', m => { if (m.type() === 'error') errors.push(m.text()); });
    const failed = [];
    p.on('response', r => { if (r.status() >= 400) failed.push(r.status() + ' ' + r.url().slice(0, 90)); });
    await p.goto('http://127.0.0.1:8765/?' + query);
    await p.waitForTimeout(9000);
    for (const a of actions) {
      const [k, v] = a.split(':');
      if (k === 'tap') { const [x, y] = v.split(',').map(Number); await p.mouse.click(x, y); await p.waitForTimeout(300); await p.mouse.move(2, 2); }
      if (k === 'search') { await p.mouse.click(200, 192); await p.waitForTimeout(500); await p.keyboard.type(v, { delay: 80 }); }
      if (k === 'scroll') { await p.mouse.move(215, 600); await p.mouse.wheel(0, Number(v)); }
      if (k === 'wait') { await p.waitForTimeout(Number(v)); }
      await p.waitForTimeout(2500);
    }
    await p.waitForTimeout(3000);
    await p.screenshot({ path: `${out}/${name}.png` });
    console.log(name, errors.length ? 'console errors: ' + errors.slice(0, 2).join(' | ') : 'ok', failed.length ? 'http failures: ' + failed.join(', ') : '');
    await p.close();
  }
  await ctx.close();
  if (browser) await browser.close();
})();
