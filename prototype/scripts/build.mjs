import { cp, mkdir, readdir, rm } from 'node:fs/promises';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = new URL('../', import.meta.url);
const output = new URL('dist/', root);
const entries = await readdir(root, { withFileTypes: true });
const assets = [
  'index.html',
  'config/',
  'src/',
  ...entries
    .filter((entry) => entry.isFile() && /\.(?:css|webmanifest)$/u.test(entry.name))
    .map((entry) => entry.name),
  ...entries
    .filter((entry) => entry.isFile() && ['sw.js', 'service-worker.js'].includes(entry.name))
    .map((entry) => entry.name),
];

await rm(output, { recursive: true, force: true });
await mkdir(output, { recursive: true });
for (const asset of assets) {
  await cp(new URL(asset, root), new URL(asset, output), { recursive: true });
}
for (const path of await readdir(output, { recursive: true })) {
  if (!path.endsWith('.js')) continue;
  const check = spawnSync(process.execPath, ['--check', fileURLToPath(new URL(path, output))], {
    stdio: 'inherit',
  });
  if (check.error) throw check.error;
  if (check.status !== 0) process.exit(check.status ?? 1);
}
console.log('Built and checked the static application in dist/.');
