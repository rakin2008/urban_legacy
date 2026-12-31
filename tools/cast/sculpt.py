"""Original skinned character meshes for Urban Legacy. Units: metres, -Z forward.
Run python tools/cast/sculpt.py followed by godot --headless -s tools/cast/bake.gd."""
import numpy as np, math, struct
from pathlib import Path
from math import pi, sin,cos,exp,sqrt
from scipy.interpolate import PchipInterpolator
from PIL import Image
base=Path(__file__).resolve().parents[2]
out=base/'assets/cast'
# Runtime shares one indexed surface per body type/LOD. UV2 = material, occlusion.
def sat(t):return min(1.,max(0.,t))
def smooth(t):
 t=sat(t);return t*t*(3-2*t)
def mix(a,b,t):
 t=smooth(t);return [(a,1-t),(b,t)]
def torso(y):
 if y<1.155:return mix(0,1,(y-.95)/.205)
 if y<1.49:return mix(1,2,(y-1.155)/.18)
 return mix(2,3,(y-1.49)/.055)
def vert(p,uv,kind,shade,weights):
 if isinstance(weights,int):weights=[(weights,1)]
 weights=weights+[(0,0.)]*(4-len(weights))
 v.append([*p,*uv,kind,shade,*[i for i,w in weights],*[w for i,w in weights]])
def grid(n,m,f,reverse=False,seal=True):
 first=len(v)
 for j in range(m):
  for i in range(n+1):f(i/n,j/(m-1),j)
  if seal:twins.append((first+j*(n+1),first+j*(n+1)+n))
  if j:
   for i in range(n):
    a=first+(j-1)*(n+1)+i;b=a+n+1
    faces.extend([(a,b,a+1),(b,b+1,a+1)] if reverse else [(a,a+1,b),(b,a+1,b+1)])
def loft(rows,kind,w,n=16,detail=1,warp=None):
 # rows in ascending Y: y, rx, rz, cx, cz
 r=np.array(rows); h=r[:,0]
 yy=np.sort(np.unique(np.concatenate([h,np.linspace(h[0],h[-1],max(2,int(detail*len(h))))]))) if detail>1 and lod==0 else h
 if lod==2 and len(yy)>7:yy=np.r_[yy[:-1:2],yy[-1]]
 vals=PchipInterpolator(h,r[:,1:],axis=0)(yy)
 def pt(u,t,j):
  a=2*pi*(u-.5);y=yy[j];rx,rz,x,z=vals[j]
  b=1.
  if warp:rx,rz,x,z,b=warp(a,y,rx,rz,x,z)
  vert((x+rx*sin(a),y,z-rz*cos(a)),(u,t),kind,b,w(y) if callable(w) else w)
 grid(max(6,int(n*factor)),len(yy),pt)
def tube(points,radii,kind,w,n=7,shade=1.):
 p=np.array(points);d=np.gradient(p,axis=0);d/=np.linalg.norm(d,axis=1)[:,None]+1e-10
 ref=np.eye(3)[np.argmin(abs(d).max(axis=0))]
 a=np.cross(d,ref);a/=np.linalg.norm(a,axis=1)[:,None]+1e-10;b=np.cross(d,a)
 def pt(u,t,j):
  ang=2*pi*u
  vert(p[j]+(a[j]*cos(ang)+b[j]*sin(ang))*radii[j],(u,t),kind,shade,w(p[j,1]) if callable(w) else w)
 grid(max(4,int(n*factor)),len(p),pt,True)
def gauss(a,b):return exp(-a*a-b*b)
def sculpt_head():
 # Sections derived from cranial, mandible and cheek landmarks
 rows=np.array([[1.545,.003,.01,-.068],[1.55,.026,.035,-.05],[1.566,.049,.060,-.031],[1.593,.069,.075,-.015],[1.616,.076,.088,-.006],[1.649,.082,.099,.002],[1.676,.082,.104,.006],[1.705,.083,.105,.009],[1.739,.078,.097,.011],[1.763,.062,.081,.015],[1.783,.031,.042,.015],[1.787,.002,.002,.015]])
 m=[53,26,13][lod];ys=np.linspace(1.545,1.787,m)
 spans=PchipInterpolator(rows[:,0],rows[:,1:],axis=0)(ys)
 def pt(u,t,j):
  a=(u-.5)*pi*2;y=ys[j];rx,rz,cz=spans[j]
  x=sin(a)*rx*(.944 if female else 1.)*width;z=cz-rz*cos(a)
  X=abs(x)/width/(.944 if female else 1.)
  if cos(a)>0:
   # mid-face flattening, orbital recess, brow, cheeks and temples
   z-=.017*sin(a)**2*cos(a)*2.2
   z+=.008*gauss((X-.031)/.021,(y-1.675)/.011)
   z-=.005*gauss((X-.03)/.03,(y-1.695)/.009)
   z-=.006*gauss((X-.046)/.021,(y-1.642)/.02)
   z-=.015*gauss(X/.010,(y-1.654)/.024)+.022*gauss(X/.011,(y-1.637)/.010)
   z-=.010*gauss((X-.012)/.006,(y-1.633)/.006)
   z+=.003*gauss(X/.014,(y-1.623)/.004)
   z-=.005*gauss(X/.025,(y-1.607)/.017)
   z-=.004*gauss(X/.019,(y-1.609)/.004)+.005*gauss(X/.019,(y-1.6)/.004)
   z-=.005*gauss(X/.024,(y-1.569)/.012)
  # Facial landmarks on the 4x4 portrait atlas: eyes .445, nose .64, lips .804
  fu=.5+x/(width*(.187 if female else .192))
  fv=.447+(1.675-y)*5.04
  mask=smooth((cos(a)-.19)/.47)*smooth((1.01-fv)*16)
  vert((x,y,z),(max(.07,min(.93,fu)),max(.012,min(.986,fv))),1,mask,4)
 grid([64,36,16][lod],m,pt)
 for s in [-1,1]:
  x=s*.081*width*(.95 if female else 1.)
  loft([(1.615,.002,.002,x,.002),(1.623,.008,.009,x,0),(1.642,.011,.016,x+s*.003,.001),(1.662,.01,.014,x+s*.006,.002),(1.671,.002,.002,x+s*.003,.005)],0,4,12,2)
  if not lod:
   tube([(x+s*.009,1.624,0),(x+s*.014,1.645,-.008),(x+s*.015,1.658,-.006),(x+s*.012,1.663,.004),(x+s*.01,1.64,.012)],[.001,.0025,.003,.003,.001],0,4,7,.88)
 # Scalp and directional swept locks
 def scalp(u,t,j):
  a=2*pi*(u-.5)
  low=1.599+.144*smooth((cos(a)+.57)/1.54)-.007*sin(3*a+variant)*max(0,cos(a))+.002*sin(19*a)
  theta=(1-t)*math.acos(max(-1,min(1,(low-1.691)/.109)))
  x=.087*width*sin(theta)*sin(a);z=.111*(-cos(a))*sin(theta)+.012
  y=1.691+.109*cos(theta)+.0018*sin(a*15+t*8)*sin(theta)
  if cos(a)>.28 and t<.25:z-=.002*(1-t*4)
  vert((x,y,z),(u,t),2,.81+.12*sin(a*15+t*3),4)
 grid([42,20,12][lod],[13,8,5][lod],scalp)
 if lod==0:
  for i in range(52):
   a=-1.58+3.16*i/51;path=[]
   sweep=[-.049,.031,-.026,.018][variant]
   for t in np.linspace(0,1,10):
    q=a+sweep*10*sin(t*pi)
    theta=(1-t)*(1.07+.32*abs(a)+.04*sin(i*17))-.18*t
    x=.084*width*sin(theta)*sin(q)+sweep*sin(t*pi)*.47
    y=1.691+.109*cos(theta)+(.008 if female else .014)*sin(t*pi)+.004*sin(3*a+4*t)+.002*sin(i)
    z=.01-.11*cos(q)*sin(theta)
    path.append((x,y,z))
   tube(path,[.0004,.003,.006,.008,.009,.009,.008,.007,.004,.0005],2,4,6,.76+.18*sin(i*2.5))
 if female:
  loft([(1.253,.005,.004,0,.156),(1.29,.052,.021,.007,.166),(1.395,.077,.035,0,.16),(1.484,.082,.039,0,.128),(1.61,.09,.076,0,.073),(1.71,.084,.088,0,.044),(1.768,.051,.055,0,.041)],2,4,26,2)
def clothing():
 def creases(a,y,rx,rz,x,z):
  c=sin(92*y+sin(2*a)*3+sin(5*a))*.004*(.33+.67*gauss((y-1.03)/.12,0))+.002*sin(11*a+7*y)
  return rx+c,rz+c,x,z,1+12*c
 neck=[(1.424,.083,.073,0,.015),(1.486,.068,.064,0,.014),(1.52,.055,.052,0,.014),(1.557,.051,.054,0,.013),(1.619,.055,.062,0,.014)]
 loft(neck,0,lambda y:mix(3,4,(y-1.51)/.09),20,2)
 shirt=[(.862,.16,.128,0,.008),(.876,.181,.138,0,.006),(.9,.18,.136,0,.005),(.946,.166,.129,0,0),(.983,.174,.128,0,0),(1.025,.163,.117,0,.003),(1.079,.159,.116,0,.006),(1.152,.164,.113,0,.008),(1.231,.181,.124,0,.005),(1.309,.199,.132,0,0),(1.368,.205,.126,0,0),(1.407,.221,.11,0,0),(1.43,.212,.096,0,0),(1.454,.168,.078,0,0),(1.479,.091,.072,0,.007),(1.487,.058,.054,0,.013)]
 shirt=[(y,rx*(1.08 if y<.96 else (.91 if female else 1.)),rz*(1.16 if y<.97 else (.96 if female else 1.)),x,z) for y,rx,rz,x,z in shirt]
 loft(shirt,3,torso,32,3,creases)
 loft([(1.45,.092,.09,0,.003),(1.479,.084,.076,0,.006),(1.502,.075,.068,0,.008),(1.506,.061,.059,0,.008)],4,torso,26,2)
 if lod<2:
  for s in [-1,1]:
   tube([(s*.068,1.497,-.012),(s*.071,1.472,-.06),(s*.048,1.42,-.112),(s*.027,1.383,-.128)],[.012,.017,.013,.001],4,torso,9)
  ys=np.array([r[0] for r in shirt])
  path=[(0,y,z-rz-.004) for y,rx,rz,x,z in shirt if y<1.454]
  tube(path,[.006]*len(path),4,torso,6)
  for i in range(6):
   y=.94+.087*i;z=np.interp(y,ys,[r[-1]-r[2] for r in shirt])
   tube([(0,y,z-.013),(0,y,z-.017)],[.005,.004],7,torso,8)
 loft([(.777,.048,.065,0,.011),(.817,.158,.12,0,.017),(.871,.16,.123,0,.008),(.928,.16,.124,0,.006)],5,0,26,2)
def limbs(s):
 upper=5 if s<0 else 11
 fore,hand,thigh,calf,foot=range(upper+1,upper+6)
 def aw(y):
  if y>1.374:return mix(upper,2,(y-1.374)/.11)
  if y>1:return mix(fore,upper,(y-1.015)/.135)
  return mix(hand,fore,(y-.786)/.072)
 def lw(y):
  if y>.8:return mix(thigh,0,(y-.80)/.153)
  if y>.26:return mix(calf,thigh,(y-.39)/.155)
  return mix(foot,calf,(y-.07)/.077)
 def wrinkle(a,y,r,d,x,z):
  f=sin(y*108+2*sin(a*2)+sin(6*a+y*7))*(.0012+.0026*(gauss((y-.2)/.1,0)+gauss((y-.46)/.067,0)+gauss((y-1.12)/.1,0)))
  return r+f,d+f,x,z,1+f*15
 # Deltoid, sleeve, rolled cuff and forearm
 def profile(rows,kind,w,n=18,fold=False):
  loft([(y,r,d,s*x*(.89 if kind==3 or kind==4 or kind==0 else 1.),z) for y,r,d,x,z in rows],kind,w,n,2.3,wrinkle if fold else None)
 profile([(1.024,.049,.055,.25,.004),(1.053,.064,.065,.249,.006),(1.095,.063,.067,.248,.006),(1.136,.069,.074,.246,.004),(1.203,.069,.077,.242,0),(1.278,.074,.076,.236,-.002),(1.345,.078,.085,.225,0),(1.39,.076,.084,.214,0),(1.423,.057,.061,.205,0),(1.449,.012,.014,.186,0)],3,aw,20,True)
 profile([(1.016,.054,.055,.25,.003),(1.022,.063,.064,.25,.002),(1.051,.068,.069,.25,.004),(1.059,.06,.062,.25,.004)],4,aw)
 profile([(.79,.026,.025,.261,-.037),(.826,.03,.032,.261,-.033),(.881,.034,.039,.258,-.027),(.955,.046,.052,.255,-.012),(1.006,.053,.055,.251,-.004),(1.065,.05,.05,.248,.004)],0,aw)
 profile([(.721,.014,.031,.262,-.057),(.744,.023,.044,.264,-.049),(.785,.026,.038,.264,-.04),(.81,.025,.029,.261,-.037),(.836,.023,.025,.261,-.031)],0,hand,14)
 if lod<2:
  for k,L in enumerate([.077,.085,.078,.064]):
   z=-.081+.018*k
   tube([(s*.236,.746,z),(s*.235,.72,z-.004),(s*.228,.74-L*.72,z-.009),(s*.216,.74-L,z-.009),(s*.211,.744-L,z-.009)],[.011,.010,.009,.007,.001],0,hand,8,.95)
  tube([(s*.225,.79,-.061),(s*.22,.765,-.085),(s*.207,.738,-.095),(s*.19,.728,-.094)],[.016,.014,.011,.002],0,hand,8)
 else:profile([(.67,.013,.027,.244,-.06),(.7,.019,.039,.26,-.059),(.746,.02,.042,.262,-.05)],0,hand,8)
 profile([(.098,.052,.066,.105,.008),(.12,.06,.068,.106,.008),(.148,.056,.065,.106,.006),(.18,.061,.064,.106,.008),(.231,.058,.065,.106,.01),(.312,.072,.079,.105,.014),(.361,.074,.077,.105,.012),(.408,.067,.072,.104,.002),(.454,.068,.078,.103,-.009),(.493,.071,.08,.104,-.009),(.546,.076,.088,.104,-.006),(.646,.086,.096,.101,.004),(.746,.094,.108,.098,.009),(.823,.094,.114,.092,.011),(.892,.075,.101,.084,.009),(.917,.045,.061,.08,.008)],5,lw,22,True)
 if not lod:
  tube([(s*x,y,z) for x,y,z in [(.166,.131,.005),(.163,.23,.014),(.179,.34,.01),(.173,.453,0),(.187,.65,.009),(.193,.814,.015),(.179,.862,.011)]],[.0025]*7,6,lw,5)
 # Shoe silhouettes: tapered toe, heel counter, layered outsole, tongue and laces.
 profile([(.01,.053,.134,.106,-.058),(.018,.061,.148,.106,-.061),(.041,.064,.149,.106,-.062),(.048,.061,.145,.106,-.06)],7,foot,22)
 profile([(.04,.062,.145,.106,-.061),(.066,.062,.138,.106,-.061),(.079,.058,.121,.106,-.049),(.108,.054,.094,.106,-.018),(.131,.049,.069,.106,.002),(.144,.046,.059,.106,.008)],6,foot,20)
 if lod==0:
  for j in range(5):
   z=-.136+.013*j;y=.087+j*.009
   tube([(s*.076,y-.006,z),(s*.106,y+.003,z),(s*.136,y-.006,z)],[.0025]*3,7,foot,5)
def save(name):
 a=np.array(v,dtype=np.float64); f=np.array(faces,dtype=np.int32);p=a[:,:3]
 n=np.zeros_like(p);cross=np.cross(p[f[:,2]]-p[f[:,0]],p[f[:,1]]-p[f[:,0]])
 for i in range(3):np.add.at(n,f[:,i],cross)
 for i,j in twins:n[i]=n[j]=n[i]+n[j]
 n/=np.maximum(1e-12,np.linalg.norm(n,axis=1)[:,None])
 packed=np.c_[p,n,a[:,3:]].astype('<f4')
 with open(out/(name+'.dat'),'wb') as file:
  file.write(struct.pack('<II',len(v),f.size));file.write(packed.tobytes());file.write(f.tobytes())
 print(name,len(v),len(f))
if __name__=='__main__':
 for variant in range(4):
  female=variant>=2;width=[.992,1.043,.99,1.02][variant]
  for lod in range(3):
   factor=[1,.64,.39][lod];v=[];faces=[];twins=[]
   sculpt_head();clothing();limbs(-1);limbs(1);save('body%d_%d'%(variant,lod))
 # Tileable fabric microrelief and roughness, generated from a warp/weft pattern.
 y,x=np.mgrid[:256,:256];rnd=np.random.default_rng(400)
 w=np.sin(2*pi*x/4)*np.sin(2*pi*y/4);noise=rnd.normal(0,1,w.shape)
 knit=np.stack([128+14*w+noise*6,130+10*np.sin(2*pi*(x+y)/8)+noise*5,201+13*w+noise*7],axis=-1)
 Image.fromarray(np.uint8(knit.clip(0,255))).save(out/'weave.png')
