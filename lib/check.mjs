// Runs in the server folder of a new Immich version, before it is used: do the parts for macOS load, and does the scan see subfolders?
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const require = createRequire(join(process.cwd(), 'package.json'));
const native = await import(pathToFileURL(join(process.cwd(), 'node_modules/@immich/native-core/dist/index.js')));
if (typeof native.decodeImage !== 'function') {
  throw new Error('the image library does not have decodeImage');
}
require('bcrypt');

const folder = mkdtempSync(join(tmpdir(), 'immich-on-mac-'));
try {
  mkdirSync(join(folder, 'a/b'), { recursive: true });
  writeFileSync(join(folder, 'a/b/photo.jpg'), '');
  const { walkOrdered } = await import(pathToFileURL(join(process.cwd(), 'dist/immich-on-mac/walk.mjs')));
  let files = 0;
  for await (const batch of walkOrdered({ paths: [folder], extensions: ['.jpg'] })) {
    files += batch.files.length;
  }
  if (files !== 1) {
    throw new Error('the library scan does not see subfolders');
  }
  const missing = walkOrdered({ paths: [folder, join(folder, 'not there')], extensions: ['.jpg'] });
  if (await missing.next().then(() => true, () => false)) {
    throw new Error('the library scan goes on without a folder that is not there');
  }
} finally {
  rmSync(folder, { recursive: true });
}
