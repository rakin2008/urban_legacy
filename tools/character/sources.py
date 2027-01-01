"""Fetch data only. Never execute downloaded scripts or extract arbitrary paths."""
import concurrent.futures
import hashlib
from pathlib import Path
import subprocess

MPFB = 'https://raw.githubusercontent.com/makehumancommunity/mpfb2/113dd36d0fc07068651ce4a9b12e9afd437e0f8e/src/mpfb/data/'
MORPHS = {
    'macrodetails/asian-male-young': .48,
    'macrodetails/caucasian-male-young': .52,
    'macrodetails/universal-male-young-averagemuscle-minweight': .32,
    'chin/chin-width-decr': .13,
    'chin/chin-height-decr': .12,
    'nose/nose-scale-depth-incr': .13,
    'nose/nose-flaring-incr': .27,
    'eyes/l-eye-height2-incr': .37,
    'eyes/r-eye-height2-incr': .37,
    'mouth/mouth-lowerlip-height-incr': .32,
    'mouth/mouth-upperlip-height-incr': .26,
    'mouth/mouth-angles-up': .28,
    'mouth/mouth-scale-horiz-incr': .09,
    'head/head-oval': .29,
}
urls = [MPFB + p for p in ('3dobjs/base.obj', 'rigs/standard/weights.game_engine.json')]
urls += [MPFB+'targets/'+k+'.target.gz' for k in MORPHS]
files = {url.split('/')[-1]: url for url in urls}
for pack in ['makehuman_system_assets','shirts01','pants02','shoes02']:
    tag = 'ccby' if pack in ('pants02','shoes02') else 'cc0'
    files[pack+'.zip'] = f'https://files.makehumancommunity.org/asset_packs/{pack}/{pack}_{tag}.zip'

def fetch(name):
    dest = Path('raw') / name
    digest = hashes[name]
    url = files[name]
    for link in dict.fromkeys([url,url.replace('files.makehumancommunity','files1.makehumancommunity')]):
        if not dest.exists() or hashlib.sha256(dest.read_bytes()).hexdigest()!=digest:
            r = subprocess.run(['curl','-fsSL','--retry','2','--max-time','360',link,'-o',str(dest)])
            if r.returncode: continue
        if hashlib.sha256(dest.read_bytes()).hexdigest()==digest:
            print('Verified',name, flush=True)
            return
    raise RuntimeError('Download failed or upstream content changed: '+name)

if __name__=='__main__':
    Path('raw').mkdir(exist_ok=True)
    hashes = {line.split()[1]:line.split()[0] for line in Path(__file__).with_name('sources.sha256').read_text().splitlines()}
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        list(pool.map(fetch,files))
