#!/usr/bin/env python3
"""Run local Godot checks and collect evidence. No network or repository writes."""
import argparse
import os
from pathlib import Path
import re
import struct
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parent
ERROR = re.compile(r'(?im)^\s*(?:SCRIPT ERROR|ERROR|Parse Error|ERROR:).*')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--godot', default=os.environ.get('GODOT', '/Applications/Godot.app/Contents/MacOS/Godot'))
    parser.add_argument('--virtual-display', action='store_true', help='Use real renderer on an existing virtual display')
    parser.add_argument('--headless-only', action='store_true', help='Skip graphical capture and wide-window touch check')
    args = parser.parse_args()
    godot = Path(args.godot).expanduser()
    if not godot.is_file() or not os.access(godot, os.X_OK):
        print(f'BLOCKED: Godot executable not found: {godot}', file=sys.stderr)
        return 2
    log_dir = ROOT / 'captures' / ('qa-' + time.strftime('%Y%m%d-%H%M%S') + f'-{os.getpid()}')
    log_dir.mkdir(parents=True, exist_ok=False)

    def run(name, options, expected=None, timeout=90):
        if args.virtual_display and name not in ('version', 'import'):
            options = ['--audio-driver', 'Dummy', *[option for option in options if option != '--headless']]
        command = [str(godot), '--path', str(ROOT), *options]
        log = log_dir / (name + '.log')
        try:
            proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout, text=True, errors='replace')
            output = proc.stdout
            log.write_text(output, encoding='utf-8')
            if proc.returncode or ERROR.search(output) or (expected and expected not in output):
                print(output, flush=True)
                raise RuntimeError(f'{name} failed (exit {proc.returncode}); inspect {log}')
        except subprocess.TimeoutExpired as exc:
            output = exc.stdout or b''
            log.write_bytes(output if isinstance(output, bytes) else output.encode())
            raise RuntimeError(f'{name} timed out; inspect {log}') from exc
        print(f'PASS: {name}', flush=True)

    try:
        run('version', ['--version'], expected='4.')
        run('import', ['--headless', '--editor', '--import'], timeout=120)
        run('smoke', ['--headless', '--resolution', '1280x720', '--', '--smoke'], 'PASS: hearth, breakfast, exit')
        run('touch-smoke', ['--headless', '--resolution', '1280x720', '--', '--touch-smoke'], 'PASS: synthetic touch')
        run('life-smoke', ['--headless', '--', '--life-smoke'], 'PASS: life clock')
        run('save-smoke', ['--headless', '--', '--save-smoke'], 'PASS: market trades')
        run('village-smoke', ['--headless', '--', '--village-smoke'], 'PASS: village travel')
        run('work-smoke', ['--headless', '--', '--work-smoke'], 'PASS: work wages')
        run('crime-smoke', ['--headless', '--', '--crime-smoke'], 'PASS: crime witnesses')
        run('estate-smoke', ['--headless', '--', '--estate-smoke'], 'PASS: estate rent')
        run('family-smoke', ['--headless', '--', '--family-smoke'], 'PASS: family courtship')
        run('identity-smoke', ['--headless', '--', '--identity-smoke'], 'PASS: character identity')
        if not args.headless_only:
            run('touch-wide', ['--resolution', '1600x740', '--', '--touch-smoke'], 'PASS: synthetic touch')
            started = time.time_ns()
            run('capture', ['--resolution', '1280x720', '--', '--capture'])
            for name in ('01-cold-hearth.png', '02-lit-hearth.png'):
                path = ROOT / 'captures' / name
                if not path.is_file() or path.stat().st_mtime_ns < started:
                    raise RuntimeError(f'Missing fresh screenshot: {path}')
                with path.open('rb') as stream:
                    header = stream.read(24)
                if len(header) != 24 or header[:8] != b'\x89PNG\r\n\x1a\n' or header[12:16] != b'IHDR':
                    raise RuntimeError(f'Invalid PNG header: {path}')
                width, height = struct.unpack('>II', header[16:24])
                if width <= height or height < 360:
                    raise RuntimeError(f'Unexpected capture dimensions: {width}x{height}')
                print(f'CAPTURE: {path} ({width}x{height})')
        print(f'Logs: {log_dir}')
        print('Desktop automation passed. Physical iPhone / iOS simulator and visual quality remain unverified.')
        return 0
    except (RuntimeError, OSError) as exc:
        print(f'FAIL: {exc}\nLogs: {log_dir}', file=sys.stderr)
        return 1


if __name__ == '__main__':
    sys.exit(main())
