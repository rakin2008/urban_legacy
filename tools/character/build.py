"""Run at repo root with Blender -b --factory-startup --python-exit-code 1 -P tools/character/build.py"""
import bpy, json, re, struct, zipfile, math, os, sys
from pathlib import Path
import numpy as np
from mathutils import Vector

OUT=Path("out").resolve()
OUT.mkdir(exist_ok=True)
rig=Path("scripts/cast_rig.gd").read_text()
def read_array(k):
    return re.search(r'const\s+'+k+r'\s*=\s*(\[.*?\])',rig,re.S)[1]
names, parents = map(lambda k:json.loads(read_array(k)),('JOINTS','PARENTS'))
rest=np.array([list(map(float,v.split(','))) for v in re.findall(r'Vector3\((.*?)\)',read_array('REST'))])
assert len(rest)==len(names)==len(parents)==17
assert names == 'Pelvis Spine Chest Neck Head Arm.L Forearm.L Hand.L Thigh.L Shin.L Foot.L Arm.R Forearm.R Hand.R Thigh.R Shin.R Foot.R'.split()
assert parents == [-1,0,1,2,3,2,5,6,0,8,9,2,11,12,0,14,15]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene

def obj(data,base=False):
    verts,uv,faces,groups=[],[],[],{}
    group=''
    for line in data.splitlines():
        if line.startswith('v '): verts.append(line.split()[1:4])
        elif line.startswith('vt '): uv.append(line.split()[1:3])
        elif line.startswith('g '): group=line.split()[1]
        elif line.startswith('f '):
            f=[tuple(int(x)-1 for x in a.split('/')[:2]) for a in line.split()[1:]]
            if base and group!='body':
                groups.setdefault(group,set()).update(i for i,t in f)
            else: faces.append(f)
    return np.array(verts,float),np.array(uv,float),faces,groups

v,bodyuv,bodyfaces,groups=obj(Path('raw/base.obj').read_text(),True)
for ethnicity,ratio in [('asian',.65),('caucasian',.35)]:
    t=np.loadtxt('raw/'+ethnicity+'-male-young.target.gz')
    v[t[:,0].astype(int)]+=ratio*t[:,1:]
def joint(n): return v[list(groups['joint-'+n])].mean(axis=0)

# Merge MPFB game-engine influences into the project's exact joint indices.
weightdata=json.loads(Path('raw/weights.game_engine.json').read_text())
assert weightdata['license']=='CC0'
w=np.zeros((len(v),17))
for k,items in weightdata['weights'].items():
    if not items: continue
    if k.endswith(('_l','_r')):
        j={'clavicle':2,'upperarm':5,'lowerarm':6,'thigh':8,'calf':9,'foot':10,'ball':10}.get(k[:-2],7)
        if k.endswith('_r') and j!=2:j+=6
    else:j={'pelvis':0,'spine_01':1,'spine_02':2,'spine_03':2,'neck_01':3,'head':4}[k]
    for i,x in items:w[i,j]+=x

# MakeHuman faces +Z, game faces -Z. Rotate each limb chain out of the bent A-pose.
def rotate(a,b):
    return np.array(Vector(a).rotation_difference(Vector(b)).to_matrix())
def basis(p):return np.asarray(p)*[-.1,.1,-.1]
transforms=[]
for i,key in enumerate(['pelvis','spine-4','spine-2','neck','head']): 
    src=basis(joint(key))
    dest=rest[i].copy()
    dest[1]=src[1]+.86
    dest[2]=0.
    if i==4:dest[2]=src[2]+.012
    transforms.append((src,dest,np.eye(3)))
for side,start in [('l',5),('r',11)]:
    pts=[basis(joint(side+'-'+j)) for j in ('shoulder','elbow','hand','upper-leg','knee','ankle')]
    for i,p in enumerate(pts):
        idx=start+i
        if i==2:rot=transforms[-1][2]
        elif i==5:rot=np.eye(3)
        else:rot=rotate(pts[i+1]-p,rest[idx+1]-rest[idx])
        transforms.append((p,rest[idx],rot))

def fit(points,weights):
    points=basis(points)
    weights=weights.clip(0)
    weights/=np.maximum(weights.sum(1,keepdims=True),1e-9)
    result=np.zeros_like(points)
    for i,(src,dst,rot) in enumerate(transforms):
        result+=((points-src)@rot.T+dst)*weights[:,i,None]
    return result,weights

packs={p.stem:zipfile.ZipFile(p) for p in Path('raw').glob('*.zip')}
system=packs['makehuman_system_assets']
hidden=set()
def garment(pack,folder,mask=False):
    z=packs[pack]
    file=next(k for k in z.namelist() if '/'+folder+'/' in k and k.endswith('.mhclo'))
    prefix=file.rsplit('/',1)[0]+'/'
    text=z.read(file).decode('utf8',errors='replace')
    data=text.split('delete_verts')
    if mask and len(data)>1:
        for a,b in re.findall(r'(\d+)(?:\s*-\s*(\d+))?',data[1]):
            hidden.update(range(int(a),int(b or a)+1))
    mesh=re.search(r'(?m)^obj_file\s+(\S+)',text)[1]
    original,uv,faces,_=obj(z.read(prefix+mesh).decode('utf8',errors='replace'))
    scale=np.ones(3)
    for axis,a,b,dist in re.findall(r'([xyz])_scale\s+(\d+)\s+(\d+)\s+([.\d]+)',text):
        j='xyz'.index(axis)
        scale[j]=abs(v[int(a),j]-v[int(b),j])/float(dist)
    rows=re.split(r'(?m)^verts(?: +0)?\s*\n',data[0])[1].splitlines()
    positions,weights=[],[]
    for row in rows:
        f=row.split()
        if not f or not f[0].isdigit(): continue
        ids=[int(x) for x in f[:3]]
        mix=np.array(f[3:6],float) if len(f)>1 else np.ones(1)
        off=np.array(f[6:9],float)*scale if len(f)>=9 else 0
        positions.append(mix@v[ids]+off)
        weights.append(mix@w[ids])
    assert len(positions)==len(original),(folder,len(positions),len(original))
    weights=np.array(weights)
    if folder in ('low-poly','eyebrow001','toigo_maga_hat','short01'):
        weights[:]=0
        weights[:,4]=1
    pos,weights=fit(positions,weights)
    return pos,weights,uv,faces

def texture(z,path,size,alpha=False):
    tmp=Path('raw')/Path(path).name
    tmp.write_bytes(z.read(path))
    im=bpy.data.images.load(str(tmp.resolve()))
    if max(im.size)>size:
        im.scale(*[round(size*n/max(im.size)) for n in im.size])
    im.filepath_raw=str(tmp.with_suffix('.png').resolve())
    im.file_format='PNG'
    im.save()
    return im

pieces={}
def piece(slot,label,data,limit,im=None,color=(1,1,1,1),alpha=False):
    p,weights,uv,faces=data
    ids=sorted({i for f in faces for i,t in f})
    ix={i:j for j,i in enumerate(ids)}
    assert np.all(weights[ids].sum(1)>.99),label
    mesh=bpy.data.meshes.new(label)
    mesh.from_pydata((p[ids][:,[0,2,1]]*[1,-1,1]).tolist(),[],[[ix[i] for i,t in f] for f in faces])
    mesh.update()
    layer=mesh.uv_layers.new()
    layer.data.foreach_set('uv',np.array([uv[t] for f in faces for i,t in f],dtype='f').ravel())
    ob=bpy.data.objects.new(label,mesh)
    scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active=ob
    for j,n in enumerate(names):
        vg=ob.vertex_groups.new(name=n)
        for i in np.where(weights[ids,j]>.0001)[0]:
            vg.add([int(i)],float(weights[ids[i],j]),'REPLACE')
    count=sum(len(f)-2 for f in faces)
    if count>limit:
        mod=ob.modifiers.new('Mobile','DECIMATE')
        mod.ratio=(limit-5)/count
        mod.use_collapse_triangulate=True
        bpy.ops.object.modifier_apply(modifier=mod.name)
    mesh=ob.data
    for f in mesh.polygons:f.use_smooth=True
    mat=bpy.data.materials.new(label)
    mat.use_nodes=True
    shader=mat.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value=color
    shader.inputs['Roughness'].default_value=.76
    if im:
        tex=mat.node_tree.nodes.new('ShaderNodeTexImage')
        tex.image=im
        mat.node_tree.links.new(tex.outputs['Color'],shader.inputs['Base Color'])
        if alpha:mat.node_tree.links.new(tex.outputs['Alpha'],shader.inputs['Alpha'])
    mesh.materials.append(mat)
    pieces.setdefault(slot,[]).append((ob,im,color,alpha))
    print(label,len(mesh.loop_triangles),p[ids].min(0),p[ids].max(0),flush=True)

for slot,pack,folder,tex,limit in [
 ('tee','shirts01','elvs_crude_t-shirt_male','crude_male_tex.png',1970),
 ('jeans','pants02','punkduck_male_classic_jeans','male-classic-jeans.png',2650),
 ('sneakers','shoes02','punkduck_comfortable_sneakers','sneakers.png',1530)]:
    data=garment(pack,folder,True)
    if slot=="tee":
        hem=np.clip((1.21-data[0][:,1])/.22,0,1)
        data[0][:,1]-=.045*hem
        data[0][:,2]*=1-.09*hem
    if slot=="sneakers":data[0][:,1]-=data[0][:,1].min()*np.clip((.106-data[0][:,1])/.075,0,1)
    piece(slot,slot,data,limit,texture(packs[pack],f'clothes/{folder}/{tex}',1024))
cap=garment("hats01","toigo_maga_hat")
c=cap[0]
c[:,1]+=.014-.15*c[:,2]
c[:,0]*=1.06
piece("cap","cap",cap,1050,color=(.016,.032,.065,1))
piece('body','eyes',garment('makehuman_system_assets','low-poly'),180,texture(system,'eyes/materials/brown_eye.png',512))
piece('body','brows',garment('makehuman_system_assets','eyebrow001'),200,texture(system,'eyebrows/eyebrow001/eyebrow001.png',512),alpha=True)
p,weights=fit(v,w)
p[:,0]+=np.sign(p[:,0])*.023*(weights[:,7]+weights[:,13])*np.clip((.85-p[:,1])/.15,0,1)
# Permanently omit covered body regions in this dressed character export.
bodyfaces=[f for f in bodyfaces if not all(i in hidden for i,t in f) and
           all(p[i,1]>1.22 or (abs(p[i,0])>.16 and p[i,1]>.49 and weights[i,[5,6,7,11,12,13]].sum()>.35) for i,t in f)]
piece('body','skin',(p,weights,bodyuv,bodyfaces),6900,texture(system,'skins/young_asian_male/young_lightskinned_male_diffuse3.png',2048))

def render():
    scene.render.engine='CYCLES'
    scene.cycles.samples=int(os.getenv("SAMPLES","48"))
    scene.cycles.max_bounces=3
    scene.cycles.use_denoising=False
    scene.render.resolution_x=720
    scene.render.resolution_y=1080
    scene.render.resolution_percentage=int(os.getenv('PERCENT','100'))
    scene.render.image_settings.file_format='PNG'
    scene.world=bpy.data.worlds.new('Studio')
    scene.world.color=(.16,.19,.24)
    center=Vector((0,0,.91))
    def aim(o,loc):
        o.location=loc
        o.rotation_euler=(center-Vector(loc)).to_track_quat('-Z','Y').to_euler()
    for loc,power,size in [((2,3,3.7),245,2.5),((-2,2,1.5),95,3),((-1,-2,3),330,2)]:
        bpy.ops.object.light_add(type='AREA')
        light=bpy.context.object
        light.data.energy=power
        light.data.size=size
        aim(light,loc)
    bpy.ops.object.camera_add()
    cam=scene.camera=bpy.context.object
    cam.data.type='ORTHO'
    cam.data.ortho_scale=2.05
    for side,loc in [('front',(0,5,.91)),('side',(5,0,.91))]:
        aim(cam,loc)
        scene.render.filepath=str(OUT/(side+'.png'))
        bpy.ops.render.render(write_still=True)

sys.path.insert(0,str(Path(__file__).parent))
from export17 import export,verify
counts={}
for slot,parts in pieces.items():
    path=OUT/(slot+'.glb')
    export(path,parts,names,parents,rest)
    counts[slot]=verify(path,names,parents,rest)
assert set(counts)=={'body','tee','jeans','cap','sneakers'}
assert 0<sum(counts.values())<15000
report=dict(triangles=counts,total=sum(counts.values()),joints=names,parents=parents,rest=rest.tolist())
print(report,flush=True)
(OUT/'validation.json').write_text(json.dumps(report,indent=2))
(OUT/'CREDITS.txt').write_bytes(Path(__file__).with_name('CREDITS.txt').read_bytes())
# Render the assembled GLBs after Blender's own importer decodes the skins.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()
for slot in counts:
    assert 'FINISHED' in bpy.ops.import_scene.gltf(filepath=str(OUT/(slot+'.glb')))
assert len([o for o in scene.objects if o.type=='ARMATURE' and len(o.data.bones)==17])==5
render()
