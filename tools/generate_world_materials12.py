"""Original deterministic tileable PBR atlases for the streamed world.
Requires numpy and Pillow; all textures generated locally, no downloaded assets.
"""
from pathlib import Path
from PIL import Image
import numpy as np
ROOT=Path(__file__).resolve().parents[1]
out=ROOT/'assets'/'world12';out.mkdir(parents=True,exist_ok=True)
rng=np.random.default_rng(124807)
N=240;tile=256;pad=8
Y,X=np.mgrid[0:N,0:N]
def noise(k):
    src=rng.normal(0,1,(k,k))
    x=X*k/N;y=Y*k/N
    a=x.astype(int);b=y.astype(int);u=x-a;v=y-b
    u=u*u*(3-2*u);v=v*v*(3-2*v)
    return (src[b%k,a%k]*(1-u)+src[b%k,(a+1)%k]*u)*(1-v)+(src[(b+1)%k,a%k]*(1-u)+src[(b+1)%k,(a+1)%k]*u)*v
def normalize(a):return (a-a.mean())/(a.std()+1e-6)
def rgb(a):return np.clip(a,0,255).astype(np.uint8)
atlas=[np.zeros((512,1024,3),np.uint8) for _ in range(3)]
for k in range(8):
    fine=noise(120);medium=noise(25);coarse=noise(5)
    if k==0: # textured terrain
        h=.36*medium+.28*fine+.22*coarse
        base=np.array([205,211,187]);rough=.91;metal=0
        flecks=np.maximum(0,medium-.45)*7
    elif k==1: # asphalt aggregate and worn patches
        h=.12*coarse+.25*medium+.48*fine
        base=np.array([187,187,183]);rough=.88;metal=0;flecks=np.maximum(0,fine-.38)*12
    elif k==2: # concrete / masonry
        h=.22*coarse+.17*medium+.14*fine
        base=np.array([212,207,197]);rough=.83;metal=0;flecks=np.maximum(0,-medium-.7)*6
    elif k==3: # sand
        h=.18*coarse+.19*medium+.24*fine
        base=np.array([218,212,192]);rough=.95;metal=0;flecks=np.maximum(0,fine-.65)*6
    elif k==4: # bark
        striation=np.sin(X*2*np.pi/30+medium*.9)+.45*np.sin(X*2*np.pi/12+coarse)
        h=.32*striation+.23*fine+.2*coarse
        base=np.array([193,168,139]);rough=.95;metal=0;flecks=np.maximum(0,striation-.6)*8
    elif k==5: # clustered leaf texture
        h=.24*coarse+.39*medium+.24*fine
        base=np.array([197,212,180]);rough=.84;metal=0;flecks=np.maximum(0,medium-.5)*12
    elif k==6: # glazing
        h=.04*medium+.018*fine
        base=np.array([205,222,230]);rough=.24;metal=.10;flecks=0
    else: # metal / painted details
        h=.08*coarse+.05*medium+.04*fine
        base=np.array([231,231,226]);rough=.58;metal=.22;flecks=0
    shade=np.clip(1+h*.095, .65,1.30)
    albedo=rgb(base[None,None,:]*shade[...,None]+np.asarray(flecks)[...,None])
    dx=(np.roll(h,-1,axis=1)-np.roll(h,1,axis=1))*.31
    dy=(np.roll(h,-1,axis=0)-np.roll(h,1,axis=0))*.31
    normal=np.stack([-dx,-dy,np.ones_like(h)],axis=2)
    normal/=np.linalg.norm(normal,axis=2)[...,None]
    normal=rgb((normal*.5+.5)*255)
    orm=rgb(np.stack([np.clip(.94+h*.04,.68,1)*255,np.clip(rough+.025*medium,.08,1)*255,np.full_like(h,metal*255)],axis=2))
    for at,img in zip(atlas,[albedo,normal,orm]):
        y=(k//4)*tile;x=(k%4)*tile
        at[y:y+tile,x:x+tile]=np.pad(img,((pad,pad),(pad,pad),(0,0)),mode='wrap')
for name,img in zip(['albedo','normal','orm'],atlas):Image.fromarray(img).save(out/(name+'.png'),optimize=True)
print("Generated three 1024x512 eight-material atlases.")
