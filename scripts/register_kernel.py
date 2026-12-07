"""Register the Conda-provided Windows C++20 kernel in Jupyter's user data."""
import argparse
import json
import os
import sys
from pathlib import Path

from jupyter_core.paths import jupyter_data_dir, jupyter_runtime_dir


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--prefix', type=Path, default=Path(sys.prefix))
    parser.add_argument('--check', action='store_true', help='read back only; do not write')
    args = parser.parse_args()
    lib = args.prefix.resolve() / 'Library'
    source = lib / 'share/jupyter/kernels/xcpp20/kernel.json'
    exe = lib / 'bin/xcpp.exe'
    if not exe.is_file() or not source.is_file():
        parser.error(f'expected the win-64 xeus-cpp package under {lib.parent}')
    spec = json.loads(source.read_text(encoding='utf-8'))
    spec['argv'][0] = str(exe)
    spec.setdefault('env', {})['PATH'] = str(exe.parent) + os.pathsep + '${PATH}'
    target = Path(jupyter_data_dir()) / 'kernels/xcpp20/kernel.json'
    if not args.check and not target.exists():
        target.parent.mkdir(parents=True, exist_ok=True)
        with target.open('x', encoding='utf-8') as out:
            json.dump(spec, out, indent=2)
            out.write('\n')
    if not target.is_file() or json.loads(target.read_text(encoding='utf-8')) != spec:
        parser.error(f'{target} is missing or differs; back up any existing spec before replacement')
    if not args.check:
        Path(jupyter_runtime_dir()).mkdir(parents=True, exist_ok=True)
    print(target)


if __name__ == '__main__':
    main()
