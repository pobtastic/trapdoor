#!/usr/bin/env python3
# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
"""Compress PNG files under the given directories.

Uses optipng, and does nothing when it is not on PATH: SkoolKit already
writes its PNGs at zlib level 9. A file is left as it is when the result
is not smaller.

Deep Zoom tile trees (village-map_files, station-map_files,
usa-map_files, town-map_files, world-map_files, planet-map_files)
are skipped: those PNGs are already written compressed, and there are
thousands of them.
"""
import os
import shutil
import subprocess
import sys


PROGRESS_EVERY = 100

SKIP_DIRS = frozenset(('village-map_files', 'station-map_files',
                       'castle-map_files', 'usa-map_files',
                       'town-map_files', 'world-map_files',
                       'planet-map_files'))


def png_files(roots):
    for root in roots:
        for dirpath, dirnames, filenames in os.walk(root):
            dirnames[:] = [name for name in dirnames
                           if name not in SKIP_DIRS]
            for name in filenames:
                if name.endswith('.png'):
                    yield os.path.join(dirpath, name)


def main(argv):
    roots = argv[1:]
    if not roots:
        sys.exit('Usage: compress_pngs.py DIR...')
    if not shutil.which('optipng'):
        print('Compressing PNGs: optipng not found, skipping', flush=True)
        return
    paths = list(png_files(roots))
    total = len(paths)
    print('Compressing {} PNGs in {}'.format(total, ' '.join(roots)),
          flush=True)
    before = after = 0
    for count, path in enumerate(paths, 1):
        before += os.path.getsize(path)
        subprocess.check_call(['optipng', '-o2', '-quiet', path])
        after += os.path.getsize(path)
        if count % PROGRESS_EVERY == 0 and count < total:
            print('  {}/{}'.format(count, total), flush=True)
    saved = before - after
    print('Compressed {} PNGs: saved {:.1f} KB of {:.1f} KB ({:.1f}%)'.format(
        total, saved / 1024, before / 1024,
        100 * saved / before if before else 0), flush=True)


if __name__ == '__main__':
    main(sys.argv)
