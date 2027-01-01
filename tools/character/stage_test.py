"""Run only in a disposable checkout. Never edit the source APK preset in the repo."""
from pathlib import Path
import shutil
import subprocess
import sys

source = Path(sys.argv[1]).resolve()
target = Path('assets/cast/modular/ran')
parts = dict(body='ran_body', tee='shirt_tee', jeans='pants_jeans',
             sneakers='shoes_sneaker', jacket='jacket_bomber')
assert not target.exists(), 'Refusing to replace an authored set'
subprocess.run(['git', 'apply', str(Path(__file__).with_name('playtest.patch'))], check=True)
target.mkdir()
for src, dest in parts.items():
    shutil.copyfile(source/(src+'.glb'), target/(dest+'.glb'))
with Path('LICENSES.txt').open('ab') as f:
    f.write(b'\n\n'+(source/'CREDITS.txt').read_bytes())
preset = Path('export_presets.cfg')
text = preset.read_text()
for old, new in [('com.hpx.urbanlegacy.mirpur','com.hpx.urbanlegacy.rantest'),
                 ('package/name="Urban Legacy 10"', 'package/name="Urban Legacy RAN Test"'),
                 ('exclude_filter="','exclude_filter="*.ogv,tools/character/*,')]:
    assert text.count(old)==1, old
    text=text.replace(old,new)
preset.write_text(text)
