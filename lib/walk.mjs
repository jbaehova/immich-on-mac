// The ordered library scan of Immich 4, for macOS.
//
// walkOrdered() of @immich/walkrs lists a subfolder through /dev/fd/<n>. macOS refuses that, so Immich sees no file in any
// subfolder and moves all of them to the trash (https://github.com/immich-app/walkrs/issues/104). walk() of the same module works.
// This gives its result in the form of walkOrdered(): batches of { files, modified, errors }, each path once, in the byte order of
// UTF-8. Immich steps through this list and through its database together, so the order matters.
//
// One difference on purpose: Immich takes each file that is not in the list for deleted. So when a folder cannot be read, or a disk
// is not connected or goes away in the middle, this gives no list at all, and the scan stops with an error.
import { walk } from '@immich/walkrs';
import { lstat, stat } from 'node:fs/promises';

const BATCH = 1000;

const stopped = (reason) => new Error(`Library scan stopped, nothing was changed: ${reason}`);

async function requireConnected(folders) {
  for (const folder of folders) {
    const disk = /^\/Volumes\/[^/]+/.exec(folder)?.[0];
    try {
      await stat(folder);
      // A disk that went away can leave an empty folder in /Volumes. It is then on the same disk as /Volumes itself.
      if (disk && !(await lstat(disk)).isSymbolicLink() && (await stat(disk)).dev === (await stat('/Volumes')).dev) {
        throw new Error('not connected');
      }
    } catch {
      throw stopped(`${folder} is not there. Is its disk connected?`);
    }
  }
}

export async function* walkOrdered(options) {
  await requireConnected(options.paths);

  const found = new Set();
  for await (const { files, errors } of walk(options)) {
    if (errors.length > 0) {
      const { path, message } = errors[0];
      throw stopped(`cannot read ${path ?? 'a folder'}: ${message}`);
    }
    for (const file of files) {
      found.add(file);
    }
  }
  const paths = Array.from(found, (file) => Buffer.from(file))
    .sort(Buffer.compare)
    .map(String);
  found.clear();

  // All files are looked at before the first batch goes out, so that a disk that goes away is noticed in time.
  const batches = [];
  for (let start = 0; start < paths.length; start += BATCH) {
    const batch = { files: [], modified: [], errors: [] };
    const some = paths.slice(start, start + BATCH);
    const stats = await Promise.all(
      some.map((path) =>
        lstat(path).catch((error) => {
          if (error.code !== 'ENOENT') {
            throw stopped(error.message);
          } // else it was deleted since the walk
        }),
      ),
    );
    for (const [index, file] of stats.entries()) {
      if (file) {
        batch.files.push(some[index]);
        batch.modified.push(file.mtime.getTime());
      }
    }
    if (batch.files.length > 0) {
      batches.push(batch);
    }
  }
  await requireConnected(options.paths);
  yield* batches;
}
