// Render the captured SQL*Plus text, preserving every line of each result.
const fs = require("node:fs");
const path = require("node:path");
const { chromium } = require("../../app/node_modules/playwright");
const screens = require("./screens.json");
const root = path.resolve(__dirname, "../..");

async function render() {
  const browser = await chromium.launch({ channel: "chrome", headless: true });
  try {
    const page = await browser.newPage({ viewport: { width: 1620, height: 2000 } });
    await page.setContent(`<meta charset="utf-8"><style>
      body {margin: 0; background: #101d2f; color: #edf5ff; font: 17px/1.48 Menlo,monospace}
      main {width: max-content; min-width: 1000px; padding: 25px 33px}
      header {color: #72dfc8; border-bottom: 1px solid #455871; padding-bottom: 14px}
      pre {margin: 19px 0 0; font: inherit; white-space: pre-wrap; max-width: 1500px; overflow-wrap:anywhere}
    </style><main><header>Oracle AI Database 26ai Free 23.26.3.0.0 · FREEPDB1 · SQL*Plus transcript</header><pre></pre></main>`);
    for (const [file, output] of Object.entries(screens)) {
      const dest = path.resolve(root, file);
      if (!dest.startsWith(root + path.sep) || !file.endsWith(".png")) throw Error(file);
      fs.mkdirSync(path.dirname(dest), { recursive: true });
      await page.locator("pre").evaluate((pre, text) => { pre.textContent = text; }, output);
      const viewport = await page.locator("main").boundingBox();
      // Keep the viewport stable between cases so Chrome cannot reuse a stale frame after resizing.
      await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
      const clip = { x: 0, y: 0, width: Math.ceil(viewport.width), height: Math.ceil(viewport.height) };
      await page.screenshot({ path: dest, clip, captureBeyondViewport: true });
    }
    console.log(Object.keys(screens).length, "images rendered");
  } finally {
    await browser.close();
  }
}
render().catch(error => { console.error(error); process.exitCode = 1; });
