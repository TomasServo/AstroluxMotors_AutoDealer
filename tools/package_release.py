"""Build public and TSB integration archives without changing source files."""
from pathlib import Path
import argparse
import hashlib
import json
import zipfile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('destination', type=Path)
args = parser.parse_args()
destination = args.destination.resolve()
assert 'onedrive' not in str(destination).lower()
destination.mkdir(parents=True, exist_ok=True)
mod = root / 'mods'
public = {p.relative_to(root).as_posix(): p.read_bytes()
          for p in mod.rglob('*') if p.is_file()}
integration = dict(public)
remaps = {'TSBAstroluxGroundPillar': (7994, 8010),
          'TSBAstroluxDiagonalPillar': (7995, 8011),
          'TSBAstroluxOctagonFloor': (7996, 8012)}
for path, data in public.items():
    if not path.endswith('/mod.info'):
        continue
    for name, (old, new) in remaps.items():
        data = data.replace(f'tiledef={name} {old}'.encode(),
                            f'tiledef={name} {new}'.encode())
    integration[path] = data
differences = [p for p in public if public[p] != integration[p]]
assert sorted(differences) == ['mods/PZ_TSB_AstroluxStructure/42/mod.info',
                              'mods/PZ_TSB_AstroluxStructure/mod.info']
receipt = {'version': '1.0.0', 'variantsNotInterchangeable': True,
           'runtimeDifferences': differences, 'artifacts': {}}
for name, files in [('public', public), ('tsb-integration', integration)]:
    archive = destination / f'Astrolux-AutoVendor-1.0.0-{name}.zip'
    assert not archive.exists(), f'Refusing to overwrite {archive}'
    with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as z:
        for path, data in sorted(files.items()):
            z.writestr(path, data)
        z.writestr('RELEASE-1.0.txt', (root / 'docs/RELEASE-1.0.txt').read_bytes())
        z.writestr('VARIANT.txt', name + '\nDo not swap variants in an existing save.\n')
    receipt['artifacts'][name] = {
        'archive': archive.name,
        'sha256': hashlib.sha256(archive.read_bytes()).hexdigest(),
        'files': {p: hashlib.sha256(data).hexdigest() for p, data in sorted(files.items())}}
(destination / 'release-manifest.json').write_text(json.dumps(receipt, indent=2) + '\n', encoding='utf-8')
print(json.dumps({'filesPerVariant': len(public), 'differences': differences,
                  'destination': str(destination)}, indent=2))
