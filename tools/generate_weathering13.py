"""Original deterministic periodic weathering texture. RGBA: cracks, dust, puddles, oxidation."""
from pathlib import Path
import numpy as np
from PIL import Image
N=512
rng=np.random.default_rng(1314)
y,x=np.mgrid[0:N,0:N].astype(np.float32)/N
def periodic_noise(m):
    g=rng.random((m,m)).astype(np.float32)
    X=x*m; Y=y*m
    i=X.astype(int); j=Y.astype(int); u=X-i; v=Y-j
    u=u*u*(3-2*u); v=v*v*(3-2*v)
    return (g[j,i]*(1-u)+g[j,(i+1)%m]*u)*(1-v)+(g[(j+1)%m,i]*(1-u)+g[(j+1)%m,(i+1)%m]*u)*v
n=periodic_noise(8); fine=periodic_noise(48); broad=periodic_noise(4)
wx=x+(periodic_noise(13)-.5)*.035; wy=y+(periodic_noise(15)-.5)*.035
d1=np.full_like(x,10); d2=d1.copy()
for px,py in rng.random((49,2)):
    dx=(wx-px+.5)%1-.5; dy=(wy-py+.5)%1-.5
    d=np.hypot(dx,dy); d2=np.minimum(d2,np.maximum(d,d1)); d1=np.minimum(d1,d)
crack=np.clip(1-(d2-d1)/.0038,0,1)*np.clip((n-.23)*2.2,0,1)
dust=np.clip(.47*n+.38*broad+.15*fine,0,1)
puddle=np.clip((.72*broad+.20*n+.08*fine-.47)*5,0,1)
rust=np.clip((.55*n+.33*fine+.12*broad-.50)*4,0,1)
im=Image.fromarray(np.uint8(np.stack([crack,dust,puddle,rust],axis=-1)*255),'RGBA')
path=Path(__file__).resolve().parent.parent/'assets/world13/weathering.png'
path.parent.mkdir(parents=True,exist_ok=True); im.save(path)
