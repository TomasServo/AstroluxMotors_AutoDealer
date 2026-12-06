from pathlib import Path
import hashlib,json,subprocess
archive=Path(__file__).resolve().parent
root=archive.parents[1]
manifest=json.loads((archive/'manifest.json').read_text())
actual={p.relative_to(archive/'files').as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in (archive/'files').rglob('*') if p.is_file()}
assert actual=={n:v['sha256'] for n,v in manifest.items()}
for name,record in manifest.items():
    path=(archive/'files'/name).relative_to(root).as_posix()
    blob=subprocess.check_output(['git','-c','safe.directory='+root.as_posix(),'-C',str(root),'show','HEAD:'+path])
    assert hashlib.sha256(blob).hexdigest()==record['sha256'],name
print('PASS',len(manifest),'exact archived and committed files')
