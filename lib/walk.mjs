// The ordered library scan of Immich 4, for macOS.
//
// walkOrdered() of @immich/walkrs lists a subfolder through /dev/fd/<n>. macOS refuses that, so Immich sees no file in any
// subfolder and moves all of them to the trash (https://github.com/immich-app/walkrs/issues/104). walk() of the same module works.
// This gives its result in the form of walkOrdered(): batches of { files, modified, errors }, each path once, in the byte order of
// UTF-8. Immich steps through this list and through its database together, so the order matters.
//
// One difference on purpose: a folder that cannot be read stops the scan. Immich goes on and takes the files in it for missing.
import { walk } from '@immich/walkrs';
import { lstat } from 'node:fs/promises';

const BATCH = 1000;

export async function* walkOrdered(options) {
  const found = new Set();
  for await (const { files, errors } of walk(options)) {
    if (errors.length > 0) {
      const { path, message } = errors[0];
      throw new Error(`Library scan stopped, nothing was changed: cannot read ${path ?? 'a folder'}: ${message}`);
    }
    for (const file of files) {
      found.add(file);
    }
  }

  const sorted = Array.from(found, (file) => Buffer.from(file)).sort(Buffer.compare);
  found.clear();

  for (let start = 0; start < sorted.length; start += BATCH) {
    const files = [];
    const modified = [];
    const paths = sorted.slice(start, start + BATCH).map(String);
    const stats = await Promise.all(
      paths.map((path) =>
        lstat(path).catch((error) => {
          if (error.code === 'ENOENT') {
            return; // deleted since the walk
          }
          throw error;
        }),
      ),
    );
    for (const [index, stat] of stats.entries()) {
      if (stat) {
        files.push(paths[index]);
        modified.push(stat.mtime.getTime());
      }
    }
    if (files.length > 0) {
      yield { files, modified, errors: [] };
    }
  }
}
