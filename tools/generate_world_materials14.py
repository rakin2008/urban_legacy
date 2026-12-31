"""Original 12-slot terrain PBR atlas, source textures generated locally.
Copies 8 existing slots and adds masonry, paving, corrugated sheet, timber.
All 240x240 interiors are periodic padded 8 px at each edge.
"""
from pathlib import Path
import numpy as np
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
out=ROOT/'assets/world14';out.mkdir(exist_ok=True)
N=240;Y,X=np.mgrid[:N,:N];u=X/N;v=Y/N
rng=np.random.default_rng(125973)
def noise(k):
 a=rng.normal(size=(k,k));xx=u*k;yy=v*k
 i=xx.astype(int);j=yy.astype(int);s=xx-i;t=yy-j;s=s*s*(3-2*s);t=t*t*(3-2*t)
 return (a[j%k,i%k]*(1-s)+a[j%k,(i+1)%k]*s)*(1-t)+(a[(j+1)%k,i%k]*(1-s)+a[(j+1)%k,(i+1)%k]*s)*t
def smooth(a,b,x):
 x=np.clip((x-a)/(b-a),0,1);return x*x*(3-2*x)
def rgb(a):return np.clip(a,0,255).astype('uint8')
atlas=[np.zeros((768,1024,3),np.uint8) for _ in range(3)]
for dst,name in zip(atlas,['albedo','normal','orm']):dst[:512]=np.asarray(Image.open(ROOT/'assets/world12'/f'{name}.png').convert('RGB'))
for k in range(8,12):
 rough=.88;metal=0.
 fine=noise(96);med=noise(18);large=noise(5)
 if k==8:
  # Staggered brick courses: physical mortar height + per-brick pigment.
  row=np.floor(v*12).astype(int);xx=(u*5+.5*(row%2));col=np.floor(xx).astype(int)%5
  gap=np.minimum(np.minimum(xx%1,1-xx%1)*2,np.minimum(v*12%1,1-v*12%1)*2)
  face=smooth(.045,.15,gap+.035*med)
  tones=rng.uniform(.80,1.15,(12,5))[row,col]
  h=face*(.73+.08*med+.035*fine)
  brick=np.array([210,143,109])[None,None,:]*tones[...,None]*(1+.055*fine[...,None])
  mortar=np.array([155,151,141])[None,None,:]*(1+.045*fine[...,None])
  colr=mortar*(1-face[...,None])+brick*face[...,None];ao=.62+.36*face;rough=.91
 elif k==9:
  # Staggered concrete sidewalk units, softly beveled.
  row=(v*4).astype(int);xx=u*4+.5*(row%2);col=np.floor(xx).astype(int)%4
  gap=np.minimum(np.minimum(xx%1,1-xx%1),np.minimum(v*4%1,1-v*4%1))
  face=smooth(.017,.055,gap)
  tones=rng.uniform(.83,1.10,(4,4))[row,col]
  h=face*(.4+.043*med+.035*fine);base=np.array([197,194,181])[None,None,:]*tones[...,None]
  colr=(1-face[...,None])*np.array([105,101,92])+face[...,None]*base*(1+.055*fine[...,None]);ao=.64+.34*face;rough=.91
 elif k==10:
  # Mill-finished painted corrugated sheet with small oxide speckles.
  ribs=(.5+.5*np.cos(2*np.pi*u*12))**2.5
  h=.28*ribs+.025*fine+.028*med
  oxidation=smooth(.7,1.4,large+.42*med)
  steel=np.array([202,205,204])[None,None,:]*(.91+.10*ribs[...,None]+.025*fine[...,None])
  colr=steel*(1-oxidation[...,None]*.20)+np.array([146,95,66])*oxidation[...,None]*.20
  ao=.80+.18*ribs;rough=.48;metal=.43
 else:
  # Fine-grained wood with narrow joints and irregular grain.
  planks=4*u;seam=smooth(.008,.035,np.minimum(planks%1,1-planks%1))
  grain=np.sin(2*np.pi*(25*u+.095*np.sin(2*np.pi*v)+.03*med))
  h=.31*seam+.055*grain+.035*fine
  colr=np.array([197,167,131])[None,None,:]*(.68+.25*seam[...,None]+.06*grain[...,None]+.04*fine[...,None])
  ao=.72+.26*seam;rough=.81
 dx=(np.roll(h,-1,1)-np.roll(h,1,1))*.9
 dy=(np.roll(h,-1,0)-np.roll(h,1,0))*.9
 normal=np.stack([-dx,-dy,np.ones_like(h)],2);normal/=np.linalg.norm(normal,axis=2)[...,None]
 orm=np.stack([ao*255,np.clip(rough+.03*med,.12,.99)*255,np.full_like(h,metal*255)],2)
 for at,img in zip(atlas,[rgb(colr),rgb((normal*.5+.5)*255),rgb(orm)]):
  yy=(k//4)*256;xx=(k%4)*256
  at[yy:yy+256,xx:xx+256]=np.pad(img,((8,8),(8,8),(0,0)),mode='wrap')
for name,img in zip(['albedo','normal','orm'],atlas):Image.fromarray(img).save(out/f'{name}.png',optimize=True)
print('Wrote 12-slot 1024x768 PBR atlases')
