"""Import a fresh Godot project and check the integration test's result."""
import argparse
from pathlib import Path
import subprocess
import sys

parser = argparse.ArgumentParser()
parser.add_argument('--godot', default='godot', help='Godot 4 executable or full path')
args = parser.parse_args()
repo = Path(__file__).resolve().parents[1]
project = repo / 'on-the-wall'
output = project / '.test-output'
output.mkdir(exist_ok=True)

commands = [
    [args.godot, '--headless', '--path', str(project), '--editor', '--import',
     '--log-file', str(output / 'import.log')],
    [args.godot, '--headless', '--path', str(project),
     '--script', str(repo / 'tests' / 'integration_test.gd'), '--quit-after', '1400',
     '--log-file', str(output / 'integration.log')],
]

for index, command in enumerate(commands):
    try:
        result = subprocess.run(command, capture_output=True, text=True,
                                encoding='utf-8', errors='replace', timeout=120)
    except (OSError, subprocess.TimeoutExpired) as error:
        print(f'Could not run Godot: {error}', file=sys.stderr)
        sys.exit(1)
    text = result.stdout + result.stderr
    print(text)
    if result.returncode != 0 or 'SCRIPT ERROR:' in text or 'Parse Error:' in text:
        sys.exit(1)
    # A failed GDScript assertion does not always make the engine exit nonzero.
    if index == 1 and 'PASS: remap, disk save/load' not in text:
        print('The integration test did not complete.', file=sys.stderr)
        sys.exit(1)

print('All integration checks passed.')
