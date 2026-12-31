"""Original skinned character meshes for Urban Legacy. Units: metres, -Z forward.
Run python tools/cast/sculpt_personas.py followed by godot --headless -s tools/cast/bake_personas.gd."""
import numpy as np, math, struct
from pathlib import Path
from math import pi, sin,cos,exp,sqrt
from scipy.interpolate import PchipInterpolator
from PIL import Image
base=Path(__file__).resolve().parents[2]
out=base/'assets/cast/personas'
out.mkdir(parents=True,exist_ok=True)
# Original fictional, rig-compatible model designs. (head width, jaw, nose, brow, hairstyle, top cut)
PROFILES=[
 (.995,.96,1.03,1.0,0,0),
 (1.035,1.06,.94,.85,1,1),
 (.975,.92,1.12,1.08,2,2),
 (1.02,1.01,.89,.92,3,3),
 (1.05,1.03,1.06,.92,4,0),
 (.955,.94,.98,1.08,5,2),
 (1.012,1.08,.93,1.05,6,1),
 (.985,1.02,1.09,.88,7,3),
 (1.035,.99,1.02,.96,8,2),
 (.98,.93,1.0,1.04,9,3),
 (1.018,1.01,.95,.90,10,0),
 (.965,.97,1.07,1.02,11,1),
]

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
  jaw_curve=1+(jaw-1)*gauss((y-1.595)/.048,0)
  x=sin(a)*rx*(.944 if female else 1.)*width*jaw_curve;z=cz-rz*cos(a)
  X=abs(x)/width/(.944 if female else 1.)
  if cos(a)>0:
   # mid-face flattening, orbital recess, brow, cheeks and temples
   z-=.017*sin(a)**2*cos(a)*2.2
   z+=.008*gauss((X-.031)/.021,(y-1.675)/.011)
   z-=.005*brow*gauss((X-.03)/.03,(y-1.695)/.009)
   z-=.006*gauss((X-.046)/.021,(y-1.642)/.02)
   z-=(.015*gauss(X/.010,(y-1.654)/.024)+.022*gauss(X/.011,(y-1.637)/.010))*nose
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
  hairline=[.004,.009,-.004,.012,-.003,.001,.008,-.005,.006,-.005,.003,-.008][variant]
  low=1.599+.144*smooth((cos(a)+.57)/1.54)-.007*sin(3*a+variant*.74)*max(0,cos(a))+.002*sin(19*a)+hairline*max(0,cos(a))
  theta=(1-t)*math.acos(max(-1,min(1,(low-1.691)/.109)))
  x=.087*width*sin(theta)*sin(a);z=.111*(-cos(a))*sin(theta)+.012
  lift=[.008,.014,.003,.009,.018,.002,.012,.005,.010,.003,.006,.008][variant]
  y=1.691+(.109+lift*.55)*cos(theta)+.0018*sin(a*15+t*8)*sin(theta)
  if cos(a)>.28 and t<.25:z-=.002*(1-t*4)
  vert((x,y,z),(u,t),2,.81+.12*sin(a*15+t*3),4)
 grid([42,20,12][lod],[13,8,5][lod],scalp)
 if lod==0:
  locks=[46,42,26,38,50,22,44,32,36,36,32,34][variant]
  for i in range(locks):
   a=-1.58+3.16*i/max(1,locks-1);path=[]
   sweep=[-.049,.031,-.018,.044,-.058,.009,-.035,.014,.024,-.035,.034,.018][variant]
   for t in np.linspace(0,1,10):
    q=a+sweep*10*sin(t*pi)
    theta=(1-t)*(1.07+.32*abs(a)+.04*sin(i*17))-.18*t
    x=.084*width*sin(theta)*sin(q)+sweep*sin(t*pi)*.47
    y=1.691+.109*cos(theta)+([.010,.016,.003,.011,.020,.004,.015,.007,.012,.009,.008,.012][variant])*sin(t*pi)+.004*sin(3*a+4*t)+.002*sin(i)
    z=.01-.11*cos(q)*sin(theta)
    path.append((x,y,z))
   tube(path,[.0004,.003,.006,.008,.009,.009,.008,.007,.004,.0005],2,4,6,.76+.18*sin(i*2.5))
 if female:
  if variant==9: # medium bob at nape
   loft([(1.465,.025,.014,0,.111),(1.49,.083,.034,0,.102),(1.58,.089,.062,0,.066),(1.68,.087,.087,0,.035),(1.755,.055,.06,0,.041)],2,4,26,2)
  elif variant==10: # gathered, distinct rear silhouette
   loft([(1.49,.006,.009,0,.162),(1.54,.037,.03,0,.174),(1.62,.041,.04,0,.166),(1.69,.029,.027,0,.145),(1.72,.009,.01,0,.128)],2,4,22,2)
   loft([(1.66,.012,.012,0,.145),(1.685,.041,.039,0,.149),(1.725,.044,.045,0,.145),(1.755,.005,.008,0,.137)],2,4,24,2)
  else: # longer swept hair
   loft([(1.253,.005,.004,0,.156),(1.29,.045,.021,.014,.166),(1.395,.062,.035,.014,.16),(1.484,.082,.039,.005,.128),(1.61,.09,.076,0,.073),(1.71,.084,.088,0,.044),(1.768,.051,.055,0,.041)],2,4,26,2)
def clothing():
 def creases(a,y,rx,rz,x,z):
  c=sin(92*y+sin(2*a)*3+sin(5*a))*.004*(.33+.67*gauss((y-1.03)/.12,0))+.002*sin(11*a+7*y)
  return rx+c,rz+c,x,z,1+12*c
 neck=[(1.424,.083,.073,0,.015),(1.486,.068,.064,0,.014),(1.52,.055,.052,0,.014),(1.557,.051,.054,0,.013),(1.619,.055,.062,0,.014)]
 loft(neck,0,lambda y:mix(3,4,(y-1.51)/.09),20,2)
 shirt=[(.862,.16,.128,0,.008),(.876,.181,.138,0,.006),(.9,.18,.136,0,.005),(.946,.166,.129,0,0),(.983,.174,.128,0,0),(1.025,.163,.117,0,.003),(1.079,.159,.116,0,.006),(1.152,.164,.113,0,.008),(1.231,.181,.124,0,.005),(1.309,.199,.132,0,0),(1.368,.205,.126,0,0),(1.407,.221,.11,0,0),(1.43,.212,.096,0,0),(1.454,.168,.078,0,0),(1.479,.091,.072,0,.007),(1.487,.058,.054,0,.013)]
 shirt=[(y,rx*(1.08 if y<.96 else (.91 if female else 1.)),rz*(1.16 if y<.97 else (.96 if female else 1.)),x,z) for y,rx,rz,x,z in shirt]
 if cut==3:shirt=[(y,rx+.007,rz+.009,x,z) for y,rx,rz,x,z in shirt]
 loft(shirt,3,torso,32,3,creases)
 if cut in [0,2]:
  loft([(1.45,.092,.09,0,.003),(1.479,.084,.076,0,.006),(1.502,.075,.068,0,.008),(1.506,.061,.059,0,.008)],4,torso,26,2)
 else:
  loft([(1.46,.088,.080,0,.005),(1.474,.084,.075,0,.009),(1.49,.069,.062,0,.012)],4,torso,26,2)
 # Draped hood on two fictional streetwear designs; no new bones required.
 if variant in [3,7]:
  loft([(1.305,.012,.008,0,.137),(1.337,.074,.031,0,.139),(1.39,.105,.046,0,.128),(1.46,.097,.037,0,.086),(1.492,.052,.025,0,.047)],4,torso,24,2,creases)
 # Structured stitched hem; thin shell with same deformation as cloth.
 hem=shirt[1]
 loft([(.863,hem[1]-.007,hem[2]-.006,0,.006),(.878,hem[1]+.002,hem[2]+.002,0,.006),(.892,hem[1]-.002,hem[2]-.002,0,.006)],4,torso,24)

 if lod<2:
  ys=np.array([r[0] for r in shirt])
  def front(x,y,off=.005):
   rx=np.interp(y,ys,[r[1] for r in shirt]);rz=np.interp(y,ys,[r[2] for r in shirt]);cz=np.interp(y,ys,[r[4] for r in shirt])
   return (x,y,cz-rz*sqrt(max(.04,1-(x/rx)**2))-off)
  if cut in [0,2,3]:
   if cut!=3:
    for s in [-1,1]:
     tube([(s*.068,1.497,-.012),front(s*.071,1.472,.009),front(s*.048,1.42,.009),front(s*.027,1.383,.007)],[.012,.014,.010,.001],4,torso,9)
   path=[front(0,y,.009) for y in ([.9,1.02,1.16,1.30,1.41,1.46] if cut!=2 else [1.29,1.36,1.43,1.46])]
   tube(path,[.004 if cut==3 else .006]*len(path),4,torso,7)
   for y in ([.95,1.05,1.15,1.25,1.35] if cut==0 else ([1.33,1.39] if cut==2 else [])):
    p=front(0,y,.015);tube([p,(p[0],p[1],p[2]-.005)],[.004,.004],7,torso,8)
  # Mesh seams outline pockets on jacket, polo chest, or shirt hem.
  pockets=[(-.085,1.235,.075,.088)] if cut in [0,2] else ([(-.10,1.03,.080,.10),(.10,1.03,.080,.10)] if cut==3 else [])
  for x,y,w,h in pockets:
   pts=[front(x-w/2,y+h/2),front(x-w/2,y-h/2),front(x+w/2,y-h/2),front(x+w/2,y+h/2)]
   tube(pts,[.0023]*4,4,torso,5)
   tube([front(x-w/2,y+h/2,.008),front(x+w/2,y+h/2,.008)],[.003,.003],4,torso,6)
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
 # Three sleeve silhouettes use the same skeleton and blend weights.
 sleeve_rows=[(1.024,.049,.055,.25,.004),(1.053,.064,.065,.249,.006),(1.095,.063,.067,.248,.006),(1.136,.069,.074,.246,.004),(1.203,.069,.077,.242,0),(1.278,.074,.076,.236,-.002),(1.345,.078,.085,.225,0),(1.39,.076,.084,.214,0),(1.423,.057,.061,.205,0),(1.449,.012,.014,.186,0)]
 skin_rows=[(.79,.026,.025,.261,-.037),(.826,.03,.032,.261,-.033),(.881,.034,.039,.258,-.027),(.955,.046,.052,.255,-.012),(1.006,.053,.055,.251,-.004),(1.065,.05,.05,.248,.004)]
 if variant in [3,4,7,9,11]:
  # Full-length sleeve and wrist cuff, hidden arm covered by garment mesh.
  sleeve_rows=[(.808,.035,.035,.261,-.036),(.84,.038,.041,.261,-.032),(.90,.045,.051,.258,-.024),(.955,.056,.062,.255,-.012),(1.006,.061,.068,.251,-.004)]+sleeve_rows
  profile(sleeve_rows,3,aw,20,True)
  profile([(.799,.036,.036,.261,-.037),(.815,.039,.039,.261,-.036),(.84,.039,.041,.261,-.032)],4,aw)
  profile([(.79,.026,.025,.261,-.037),(.82,.03,.031,.261,-.034),(.841,.031,.032,.261,-.032)],0,aw)
 elif variant in [1,5,6,8]:
  # Short sleeves: visible elbow and forearm with a hem around the upper arm.
  profile(sleeve_rows[4:],3,aw,20,True)
  profile([(1.185,.064,.072,.243,0),(1.203,.071,.078,.242,0),(1.228,.069,.078,.24,-.001)],4,aw)
  profile(skin_rows+[(1.136,.063,.065,.246,.004),(1.205,.064,.069,.242,0),(1.235,.064,.069,.24,0)],0,aw)
 else:
  profile(sleeve_rows,3,aw,20,True)
  profile([(1.016,.054,.055,.25,.003),(1.022,.063,.064,.25,.002),(1.051,.068,.069,.25,.004),(1.059,.06,.062,.25,.004)],4,aw)
  profile(skin_rows,0,aw)
 profile([(.721,.014,.031,.262,-.057),(.744,.023,.044,.264,-.049),(.785,.026,.038,.264,-.04),(.81,.025,.029,.261,-.037),(.836,.023,.025,.261,-.031)],0,hand,14)
 if lod<2:
  for k,L in enumerate([.077,.085,.078,.064]):
   z=-.081+.018*k
   tube([(s*.236,.746,z),(s*.235,.72,z-.004),(s*.228,.74-L*.72,z-.009),(s*.216,.74-L,z-.009),(s*.211,.744-L,z-.009)],[.011,.010,.009,.007,.001],0,hand,8,.95)
  tube([(s*.225,.79,-.061),(s*.22,.765,-.085),(s*.207,.738,-.095),(s*.19,.728,-.094)],[.016,.014,.011,.002],0,hand,8)
 else:profile([(.67,.013,.027,.244,-.06),(.7,.019,.039,.26,-.059),(.746,.02,.042,.262,-.05)],0,hand,8)
 pant_rows=[(.098,.052,.066,.105,.008),(.12,.06,.068,.106,.008),(.148,.056,.065,.106,.006),(.18,.061,.064,.106,.008),(.231,.058,.065,.106,.01),(.312,.072,.079,.105,.014),(.361,.074,.077,.105,.012),(.408,.067,.072,.104,.002),(.454,.068,.078,.103,-.009),(.493,.071,.08,.104,-.009),(.546,.076,.088,.104,-.006),(.646,.086,.096,.101,.004),(.746,.094,.108,.098,.009),(.823,.094,.114,.092,.011),(.892,.075,.101,.084,.009),(.917,.045,.061,.08,.008)]
 fit=[1.00,1.06,.97,1.015,1.045,1.00,.99,1.035,.98,1.025,1.015,.99][variant]
 pant_rows=[(y,r*(1+(fit-1)*min(1,(.8-y)/.4 if y<.8 else 0)),d*(1+(fit-1)*min(1,(.8-y)/.4 if y<.8 else 0)),x,z) for y,r,d,x,z in pant_rows]
 profile(pant_rows,5,lw,22,True)
 if lod<2 and variant in [3,7,9]:
  # cargo pocket flaps, weighted to upper leg, outside existing trouser silhouette
  xx=s*.178
  tube([(xx,.692,-.063),(xx,.692,.045),(xx,.596,.048),(xx,.596,-.059)],[.0035]*4,4,lw,5)
  tube([(xx,.702,-.065),(xx,.702,.05)],[.005,.005],4,lw,6)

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
 for variant in range(12):
  female=variant>=9
  width,jaw,nose,brow,hair,cut=PROFILES[variant]
  for lod in range(3):
   factor=[1,.64,.39][lod];v=[];faces=[];twins=[]
   sculpt_head();clothing();limbs(-1);limbs(1);save('persona%d_%d'%(variant,lod))
