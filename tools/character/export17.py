"""Write an indexed, self-contained glTF 2.0 skin, preserving non-depth-first joint order."""
from pathlib import Path
import struct, json
import numpy as np

def export(path,pieces,names,parents,rest):
    nodes=[]
    for j,parent in enumerate(parents):
        delta=rest[j]-rest[parent] if parent>=0 else rest[j]
        node=dict(name=names[j],translation=delta.tolist())
        children=[i for i,p in enumerate(parents) if p==j]
        if children:node['children']=children
        nodes.append(node)
    views,accessors,primitives,materials=[],[],[],[]
    blob=bytearray()
    def view(data):
        offset=len(blob)
        views.append(dict(buffer=0,byteOffset=offset,byteLength=len(data)))
        blob.extend(data)
        blob.extend(bytes(-len(blob)%4))
        return len(views)-1
    def field(values,kind,dtype='<f4',bounds=False):
        a=np.array(values,dtype=dtype)
        assert len(a)>0 and np.isfinite(a).all()
        component={'<f4':5126,'<u2':5123,'u1':5121}[dtype]
        entry=dict(bufferView=view(a.tobytes()),componentType=component,count=len(a),type=kind)
        if bounds:entry.update(min=a.min(0).tolist(),max=a.max(0).tolist())
        accessors.append(entry)
        return len(accessors)-1
    matrices=np.tile(np.eye(4),(len(names),1,1))
    matrices[:,3,:3]=-rest # column-major inverse bind transforms
    skin=dict(joints=list(range(17)),skeleton=0,inverseBindMatrices=field(matrices,'MAT4'))
    textures,images=[],[]
    for ob,im,color,alpha in pieces:
        mesh=ob.data
        mesh.calc_loop_triangles()
        pbr=dict(baseColorFactor=color,metallicFactor=0.0,roughnessFactor={'eyes':.36, 'skin':.55, 'hair':.64}.get(ob.name,.76))
        if im:
            images.append(dict(bufferView=view(Path(im.filepath_raw).read_bytes()),mimeType='image/png'))
            textures.append(dict(source=len(images)-1))
            pbr['baseColorTexture']=dict(index=len(textures)-1)
        mat=dict(name=ob.name,pbrMetallicRoughness=pbr,doubleSided=True)
        if alpha:mat.update(alphaMode='MASK',alphaCutoff=.40 if ob.name=='brows' else .32)
        materials.append(mat)
        ids,xyz,normals,uvs,joints,weights,indices={},[],[],[],[],[],[]
        layer=mesh.uv_layers.active.data
        for tri in mesh.loop_triangles:
            for vi,li in zip(tri.vertices,tri.loops):
                u,t=layer[li].uv
                key=(vi,u,t)
                if key not in ids:
                    ids[key]=len(xyz)
                    vertex=mesh.vertices[vi]
                    x,y,z=vertex.co
                    xyz.append((x,z,-y))
                    x,y,z=vertex.normal
                    normals.append((x,z,-y))
                    uvs.append((u,1-t))
                    top=sorted([(g.weight,g.group) for g in vertex.groups if g.weight>0],reverse=True)[:4]
                    total=sum(a for a,b in top)
                    assert total>0 and all(0<=b<17 for a,b in top)
                    top+=[(0,0)]*(4-len(top))
                    joints.append([b for a,b in top])
                    weights.append([a/total for a,b in top])
                indices.append(ids[key])
        assert len(ids)<65536
        attrs=dict(POSITION=field(xyz,'VEC3',bounds=True),NORMAL=field(normals,'VEC3'),
                   TEXCOORD_0=field(uvs,'VEC2'),JOINTS_0=field(joints,'VEC4','u1'),WEIGHTS_0=field(weights,'VEC4'))
        primitives.append(dict(attributes=attrs,indices=field(indices,'SCALAR','<u2'),material=len(materials)-1))
    nodes.append(dict(name=path.stem,mesh=0,skin=0))
    doc=dict(asset=dict(version='2.0',generator='Urban Legacy / MPFB + Blender',copyright='See CREDITS.txt, includes punkduck CC BY garments'),
             nodes=nodes,skins=[skin],meshes=[dict(primitives=primitives)],scene=0,scenes=[dict(nodes=[0,17])],
             materials=materials,buffers=[dict(byteLength=len(blob))],bufferViews=views,accessors=accessors)
    if images:doc.update(textures=textures,images=images)
    data=json.dumps(doc,separators=(',',':')).encode()
    data+=b' '*(-len(data)%4)
    path.write_bytes(struct.pack('<4sIIII',b'glTF',2,28+len(data)+len(blob),len(data),0x4E4F534A)+data+
                     struct.pack('<I4s',len(blob),b'BIN\0')+blob)

def verify(path,names,parents,rest):
    raw=path.read_bytes()
    magic,version,length,size=struct.unpack_from('<4sIII',raw)
    assert (magic,version,length)==(b'glTF',2,len(raw))
    d=json.loads(raw[20:20+size])
    def array(idx):
        a=d['accessors'][idx]
        v=d['bufferViews'][a['bufferView']]
        dtype={5126:'<f4',5123:'<u2',5121:'u1'}[a['componentType']]
        start=28+size+v['byteOffset']
        return np.frombuffer(raw[start:start+v['byteLength']],dtype=dtype).reshape(a['count'],-1)
    skin=d['skins'][0]
    assert [d['nodes'][j]['name'] for j in skin['joints']]==names
    positions=[]
    for i,node in enumerate(d['nodes'][:17]):
        assert node.get('children',[])==[j for j,p in enumerate(parents) if p==i]
        positions.append(np.array(node['translation'])+(positions[parents[i]] if i else 0))
    assert np.allclose(positions,rest)
    assert np.allclose(array(skin['inverseBindMatrices'])[:,12:15],-rest)
    count=0
    for p in d['meshes'][0]['primitives']:
        a=p['attributes']
        assert np.allclose(array(a['WEIGHTS_0']).sum(1),1)
        joints=array(a['JOINTS_0'])
        assert joints.max()<17
        if d['materials'][p['material']]['name'] in ('hair','cap'):
            assert (joints[array(a['WEIGHTS_0'])>0]==names.index('Head')).all()
        idx=array(p['indices'])
        assert len(idx)%3==0 and idx.max()<len(array(a['POSITION']))
        count+=len(idx)//3
    return count
