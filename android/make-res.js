// Generates Android launcher icons + splash screens from icon.svg / fg.svg
const sharp = require('sharp'), fs = require('fs'), path = require('path');
const R = path.join(__dirname, 'android/app/src/main/res/');
const d = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };
(async () => {
  for (const [k, f] of Object.entries(d)) {
    const dir = R + 'mipmap-' + k; fs.mkdirSync(dir, { recursive: true });
    await sharp(path.join(__dirname, 'fg.svg')).resize(Math.round(108 * f), Math.round(108 * f)).png().toFile(dir + '/ic_launcher_foreground.png');
    const r = Math.round(48 * f);
    const full = await sharp(path.join(__dirname, 'icon.svg')).resize(r, r).png().toBuffer();
    fs.writeFileSync(dir + '/ic_launcher.png', full);
    const mask = Buffer.from(`<svg width="${r}" height="${r}"><circle cx="${r / 2}" cy="${r / 2}" r="${r / 2}"/></svg>`);
    await sharp(full).composite([{ input: mask, blend: 'dest-in' }]).png().toFile(dir + '/ic_launcher_round.png');
  }
  const spl = [['drawable', 480, 320], ['drawable-land-mdpi', 480, 320], ['drawable-land-hdpi', 800, 480], ['drawable-land-xhdpi', 1280, 720], ['drawable-land-xxhdpi', 1600, 960], ['drawable-land-xxxhdpi', 1920, 1280], ['drawable-port-mdpi', 320, 480], ['drawable-port-hdpi', 480, 800], ['drawable-port-xhdpi', 720, 1280], ['drawable-port-xxhdpi', 960, 1600], ['drawable-port-xxxhdpi', 1280, 1920]];
  for (const [dn, w, h] of spl) {
    fs.mkdirSync(R + dn, { recursive: true }); const s = Math.round(Math.min(w, h) * 0.45);
    const ic = await sharp(path.join(__dirname, 'fg.svg')).resize(s, s).png().toBuffer();
    await sharp({ create: { width: w, height: h, channels: 4, background: '#1F3A68' } }).composite([{ input: ic, gravity: 'center' }]).png().toFile(R + dn + '/splash.png');
  }
  fs.writeFileSync(R + 'values/ic_launcher_background.xml', '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#1F3A68</color>\n</resources>\n');
  console.log('Android icons and splash generated');
})().catch(e => { console.error(e); process.exit(1); });
