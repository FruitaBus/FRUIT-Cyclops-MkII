#!/usr/bin/env python3
"""Reproducible runtime SDZ and source archive; no network required."""
from pathlib import Path
import hashlib
import re
import zipfile

ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / 'mod'
OUT = ROOT / 'dist'
version = re.search(r"version='(\d+)\.(\d+)\.(\d+)'", (MOD/'modinfo.lua').read_text())
if not version:
    raise SystemExit('Unexpected version format in modinfo.lua')
stem = 'fruit_cyclops_mkii_v' + ''.join(version.groups())
files = sorted(p for p in MOD.rglob('*') if p.is_file())
assert (MOD/'modinfo.lua') in files
OUT.mkdir(exist_ok=True)
archive = OUT/(stem+'.sdz')
with zipfile.ZipFile(archive, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for p in files:
        info = zipfile.ZipInfo(p.relative_to(MOD).as_posix(), (2026, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o100644 << 16
        z.writestr(info, p.read_bytes(), compresslevel=9)
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist()) == {p.relative_to(MOD).as_posix() for p in files}
source = OUT/(stem+'_mod-files.zip')
source.write_bytes(archive.read_bytes())
for p in (archive, source):
    digest = hashlib.sha256(p.read_bytes()).hexdigest()
    p.with_name(p.name+'.sha256').write_text(f'{digest}  {p.name}\n')
    print(p.name, digest)
