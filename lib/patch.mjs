// Fits an unpacked Immich to macOS: node patch.mjs <folder with server/ and ml/>
//
// Each change replaces a text that must be in the file exactly once. If a new Immich version changed that place, this stops with an
// error, and the old version stays in use. The checks for a disk that goes away during a scan are in walk.mjs.
import { copyFileSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = process.argv[2];
const here = dirname(fileURLToPath(import.meta.url));

const changes = [
  {
    why: 'read subfolders of a library',
    file: 'server/dist/repositories/storage.repository.js',
    from: `import { Matcher, walk, walkOrdered } from '@immich/walkrs';`,
    to: `import { Matcher, walk } from '@immich/walkrs';\nimport { walkOrdered } from '../immich-on-mac/walk.mjs';`,
  },
  {
    why: 'a disk that is not connected must not send its photos to the trash',
    file: 'server/dist/services/library.service.js',
    from: `        if (validImportPaths.length === 0) {\n`,
    to:
      `        if (validImportPaths.length < library.importPaths.length) {\n` +
      `            this.logger.warn(\`Library scan stopped, nothing was changed: a folder of the library \${library.name} is not there. Is its disk connected?\`);\n` +
      `            return JobStatus.Skipped;\n` +
      `        }\n` +
      `        if (validImportPaths.length === 0) {\n`,
  },
  {
    why: 'find file names that macOS stored with separated letters (Korean, accents)',
    file: 'server/dist/services/library.service.js',
    from: `originalFileName: parse(assetPath).base,`,
    to: `originalFileName: parse(assetPath).base.normalize('NFC'),`,
  },
  {
    why: 'database backup: the PostgreSQL programs are not in /usr/lib',
    file: 'server/dist/services/database-backup.service.js',
    from: '`/usr/lib/postgresql/${databaseMajorVersion}/bin/${bin}`',
    to: '`${process.env.IMMICH_ON_MAC_PG_BIN}/${bin}`',
  },
  {
    why: 'no change, only a check: service.sh opens this port, without it the restore of a database fails',
    file: 'server/dist/maintenance/maintenance-health.repository.js',
    from: `const HEALTH_CHECK_PORT = '33001';`,
    to: `const HEALTH_CHECK_PORT = '33001';`,
  },
  {
    why: 'the GPU path of Core ML crashes in a background service; the Neural Engine is faster and gives the same results',
    file: 'ml/immich_ml/sessions/ort.py',
    from: `"MLComputeUnits": "ALL"`,
    to: `"MLComputeUnits": "CPUAndNeuralEngine"`,
  },
];

const texts = new Map();
for (const { why, file, from, to } of changes) {
  const path = join(root, file);
  const text = texts.get(path) ?? readFileSync(path, 'utf8');
  const count = text.split(from).length - 1;
  if (count !== 1) {
    console.error(`This Immich version does not fit: "${why}" (${file}) was found ${count} times, expected 1.`);
    process.exit(1);
  }
  texts.set(path, text.replace(from, () => to));
}
for (const [path, text] of texts) {
  writeFileSync(path, text);
}
mkdirSync(join(root, 'server/dist/immich-on-mac'), { recursive: true });
copyFileSync(join(here, 'walk.mjs'), join(root, 'server/dist/immich-on-mac/walk.mjs'));
console.log('Changed for macOS');
