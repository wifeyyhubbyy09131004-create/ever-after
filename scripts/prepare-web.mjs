import { cp, mkdir, rm } from 'node:fs/promises';
import { resolve } from 'node:path';

const root = process.cwd();
const webDir = resolve(root, 'www');

await rm(webDir, { recursive: true, force: true });
await mkdir(resolve(webDir, 'icons'), { recursive: true });

for (const file of ['index.html', 'manifest.webmanifest', 'service-worker.js']) {
  await cp(resolve(root, file), resolve(webDir, file));
}

await cp(resolve(root, 'icons/ever-after.svg'), resolve(webDir, 'icons/ever-after.svg'));

console.log('Prepared Ever After web assets in ./www');
