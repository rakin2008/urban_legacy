"""Deterministic tileable procedural material maps. Original generated pixels, no external assets."""
from pathlib import Path
from PIL import Image
import numpy as np
N=1024
OUT=Path(__file__).resolve().parents[1]/"assets/pbr"
OUT.mkdir(exist_ok=True)
rng=np.random.default_rng(74018)
Y,X=np.mgrid[0:N,0:N].astype(np.float32)
def periodic_noise(grid):
 scale=N/grid
 v=rng.random((grid,grid)).astype(np.float32)
 gx=X/scale;gy=Y/scale
 ix=gx.astype(int);iy=gy.astype(int)
 fx=gx-ix;fy=gy-iy
 fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy)
 return v[iy%grid,ix%grid]*(1-fx)*(1-fy)+v[iy%grid,(ix+1)%grid]*fx*(1-fy)+v[(iy+1)%grid,ix%grid]*(1-fx)*fy+v[(iy+1)%grid,(ix+1)%grid]*fx*fy
def save(name,a):
 Image.fromarray(np.uint8(np.clip(a,0,1)*255+.5)).save(OUT/name,optimize=True)
def cracks():
 g=12
 px=X/N*g+.43*(periodic_noise(25)-.5)
 py=Y/N*g+.43*(periodic_noise(23)-.5)
 ix=np.floor(px).astype(int);iy=np.floor(py).astype(int)
 seeds=rng.random((g,g,2))*.72+.14
 d1=np.full((N,N),99.);d2=d1.copy()
 for ox in [-1,0,1]:
  for oy in [-1,0,1]:
   cx=ix+ox;cy=iy+oy
   d=(px-cx-seeds[cy%g,cx%g,0])**2+(py-cy-seeds[cy%g,cx%g,1])**2
   d2=np.minimum(d2,np.maximum(d1,d));d1=np.minimum(d1,d)
 edge=np.sqrt(d2)-np.sqrt(d1)
 noise=periodic_noise(34)
 return np.clip((.043-edge)/.043,0,1)*np.clip((noise-.31)*3.8,0,1)
def normal(height,power):
 dx=(np.roll(height,-1,axis=1)-np.roll(height,1,axis=1))*power
 dy=(np.roll(height,-1,axis=0)-np.roll(height,1,axis=0))*power
 a=np.stack([-dx,-dy,np.ones_like(dx)],axis=2);a/=np.maximum(np.linalg.norm(a,axis=2,keepdims=True),.00001)
 return a*.5+.5
def rgb(base,amount,offset=0):
 return amount[:,:,None]*np.array(base)[None,None,:]+offset
def material(name,base,roughness,height,ao,metal,wet,d):
 save(name+"_albedo.png",base)
 save(name+"_normal.png",normal(height,d))
 save(name+"_orm.png",np.stack([ao,roughness,metal],axis=2))
 save(name+"_detail.png",np.stack([height,wet,np.clip(1-ao,0,1)],axis=2))
grain=periodic_noise(320);mid=periodic_noise(85);low=periodic_noise(12);dust=periodic_noise(6)
cr=cracks()
aggregate=np.clip(.48+.54*(grain-.5)+.28*(mid-.5)+.15*(low-.5),0,1)
pits=np.clip((mid-.67)*2.4,0,.7)
height=.48+.23*(grain-.5)+.16*(mid-.5)-.24*cr-.09*pits
tar=rgb([.36,.375,.39],.70+.53*aggregate)*(1-.46*cr[:,:,None])
tar=tar*(1-.15*dust[:,:,None])+rgb([.44,.36,.26],.12*dust)
rough=np.clip(.79+.15*grain+.05*dust-.24*pits,0,1)
wet=np.clip((low+periodic_noise(18)*.15-.40)*2.2,0,1)
material("asphalt",tar,rough,height,np.clip(1-.67*cr-.25*pits,0,1),np.zeros_like(height),wet,2.9)
flake=periodic_noise(190);coarse=periodic_noise(32);dirt=periodic_noise(8);cr2=cracks()*.65
plaster=rgb([.69,.665,.61],.82+.27*flake+.12*coarse)*(1-.35*cr2[:,:,None])
plaster*=1-.22*dirt[:,:,None]
height=.51+.11*(flake-.5)+.14*(coarse-.5)-.2*cr2
material("concrete",plaster,np.clip(.81+.13*coarse,0,1),height,1-.55*cr2-.13*dirt,np.zeros_like(height),dirt,2.5)
rust=periodic_noise(17)*.67+periodic_noise(58)*.33
rust=np.clip((rust-.48)*4.2,0,1)
speck=periodic_noise(270);wear=periodic_noise(73)
base=rgb([.57,.60,.61],.85+.19*speck)
brown=rgb([.55,.25,.105],.68+.44*wear)
base=base*(1-rust[:,:,None]*.82)+brown*rust[:,:,None]*.82
height=.48+.085*(speck-.5)+.19*rust*(wear-.18)
material("metal",base,.28+.58*rust,height,1-.31*rust,.8*(1-rust),rust,3.2)
print("Generated 12 deterministic 1024x1024 tiled PBR maps",OUT)
