#!/usr/bin/env node
// Comprueba sintaxis de todo el JS del proyecto, incluidos los <script> embebidos en HTML
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');
const root = path.resolve(__dirname, '..');
const os = require('os');
let failed = 0;
function check(code, label) {
  const tmp = path.join(os.tmpdir(), `sg-check-${process.pid}-${Math.random().toString(36).slice(2)}.js`);
  fs.writeFileSync(tmp, code);
  const r = spawnSync(process.execPath, ['--check', tmp], { encoding: 'utf8' });
  fs.unlinkSync(tmp);
  if (r.status !== 0) { failed++; console.error(`FAIL ${label}\n${r.stderr}`); }
}
const jsFiles = ['_worker.js', 'sw.js', ...fs.readdirSync(path.join(root, 'engine')).filter(f => f.endsWith('.js')).map(f => path.join('engine', f))];
for (const f of jsFiles) check(fs.readFileSync(path.join(root, f), 'utf8'), f);
for (const f of fs.readdirSync(root).filter(f => f.endsWith('.html'))) {
  const html = fs.readFileSync(path.join(root, f), 'utf8');
  const re = /<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi;
  let m, i = 0;
  while ((m = re.exec(html))) check(m[1], `${f} script#${i++}`);
}
if (failed) { console.error(`\n${failed} error(es) de sintaxis`); process.exit(1); }
console.log('Sintaxis OK');
