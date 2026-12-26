import { readFile, readdir } from 'node:fs/promises';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const allowedDevelopmentLicenses = new Set([
  'Apache-2.0',
  'BlueOak-1.0.0',
  'BSD-2-Clause',
  'BSD-3-Clause',
  'ISC',
  'MIT',
  'MPL-2.0',
]);
const root = dirname(fileURLToPath(new URL('../package.json', import.meta.url)));
const codeExtensions = /\.(?:[cm]?[jt]sx?|css|html)$/u;

async function filesIn(directory) {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = await Promise.all(
    entries.map((entry) => {
      const path = join(directory, entry.name);
      return entry.isDirectory() ? filesIn(path) : path;
    }),
  );
  return files.flat();
}

const topLevelFiles = await readdir(root, { withFileTypes: true });
const code = [
  ...topLevelFiles.filter((entry) => entry.isFile()).map((entry) => join(root, entry.name)),
  ...(
    await Promise.all(
      ['src', 'config', 'tests', 'scripts'].map((name) => filesIn(join(root, name))),
    )
  ).flat(),
].filter((path) => codeExtensions.test(path));

const problems = [];
for (const path of code) {
  const source = await readFile(path, 'utf8');
  const lines = source.split(/\r?\n/u).length - Number(source.endsWith('\n'));
  if (lines > 1000) problems.push(`${relative(root, path)} contains ${lines} lines (limit: 1000)`);
}

const lock = JSON.parse(await readFile(join(root, 'package-lock.json'), 'utf8'));
for (const [path, dependency] of Object.entries(lock.packages)) {
  if (!path) continue;
  if (!dependency.dev) problems.push(`${path} is a runtime dependency and needs a review`);
  if (!allowedDevelopmentLicenses.has(dependency.license)) {
    problems.push(`${path} has an unreviewed license: ${dependency.license ?? 'unspecified'}`);
  }
}
if (problems.length) {
  console.error(problems.join('\n'));
  process.exitCode = 1;
} else {
  console.log(
    `Validated ${code.length} source files and ${Object.keys(lock.packages).length - 1} development licenses.`,
  );
}
