"""Offline Blender inspection of actual generated world geometry. Not Godot gameplay."""
from pathlib import Path
import bpy,numpy as np,struct,json
from mathutils import Vector
base=Path(__file__).resolve().parents[1]
directory=base/'evidence/DFArt/preview';work=directory/'world_geometry'
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=12;scene.cycles.use_denoising=False
scene.cycles.device='CPU';scene.render.threads_mode='FIXED';scene.render.threads=6
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.view_settings.view_transform='AgX'
def linear(a):return np.where(a<.04045,a/12.92,((a+.055)/1.055)**2.4)
atlas={}
for k in ['albedo','normal','orm']:
 im=bpy.data.images.load(str(base/'assets/world14'/f'{k}.png'))
 if k!='albedo':im.colorspace_settings.name='Non-Color'
 atlas[k]=np.array(im.pixels[:],dtype=np.float32).reshape(768,1024,4)
materials=[]
for i in range(12):
 m=bpy.data.materials.new('PBR slot %02d'%i);m.use_nodes=True;n=m.node_tree.nodes;ln=m.node_tree.links;bs=n.get('Principled BSDF')
 attr=n.new('ShaderNodeVertexColor');attr.layer_name='Tint'
 uv=n.new('ShaderNodeTexCoord')
 tex={}
 for name,pix in atlas.items():
  crop=pix[768-(i//4+1)*256+8:768-(i//4)*256-8,(i%4)*256+8:(i%4+1)*256-8,:].copy()
  tile=bpy.data.images.new(f'{name}_{i}',width=240,height=240,alpha=False,float_buffer=True)
  if name!='albedo':tile.colorspace_settings.name='Non-Color'
  tile.pixels.foreach_set(crop.ravel())
  node=n.new('ShaderNodeTexImage');node.image=tile;node.extension='REPEAT';ln.new(uv.outputs['UV'],node.inputs['Vector']);tex[name]=node
 mix=n.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=.63;ln.new(attr.outputs['Color'],mix.inputs[1]);ln.new(tex['albedo'].outputs['Color'],mix.inputs[2]);ln.new(mix.outputs[0],bs.inputs['Base Color'])
 split=n.new('ShaderNodeSeparateColor');ln.new(tex['orm'].outputs['Color'],split.inputs[0]);ln.new(split.outputs['Green'],bs.inputs['Roughness']);ln.new(split.outputs['Blue'],bs.inputs['Metallic'])
 normal=n.new('ShaderNodeNormalMap');normal.inputs['Strength'].default_value=.5;ln.new(tex['normal'].outputs['Color'],normal.inputs['Color']);ln.new(normal.outputs['Normal'],bs.inputs['Normal'])
 materials.append(m)
for filename in json.loads((work/'manifest.json').read_text())['files']:
 with open(work/filename,'rb') as f:
  nv,ni=struct.unpack('<II',f.read(8));a=np.frombuffer(f.read(nv*10*4),'<f4').reshape(nv,10);idx=np.frombuffer(f.read(),'<i4').reshape(ni//3,3)
 mesh=bpy.data.meshes.new(filename);mesh.from_pydata(a[:,[0,2,1]].tolist(),[],idx[:,::-1].tolist());mesh.update()
 o=bpy.data.objects.new(filename,mesh);bpy.context.collection.objects.link(o)
 for m in materials:mesh.materials.append(m)
 k=np.clip(np.rint(a[:,9]).astype(int),0,11)
 face_k=k[idx[:,0]]
 mesh.polygons.foreach_set('material_index',face_k.astype(np.int32))
 colors=np.c_[linear(np.clip(a[:,6:9],0,1)),np.ones(nv)].astype(np.float32)
 mesh.color_attributes.new(name='Tint',type='FLOAT_COLOR',domain='POINT').data.foreach_set('color',colors.ravel())
 normal=a[:,3:6]
 horiz=np.abs(normal[:,1])>.65
 side=np.abs(normal[:,2])>.53
 q=np.stack([np.where(horiz,a[:,0],np.where(side,a[:,0],a[:,2])),np.where(horiz,a[:,2],a[:,1])],1)
 scale=np.array([.58,.5,.58,.58,.9,.58,.35,.58,.38,.71,.23,.58])[k]
 q=(q*scale[:,None]).astype(np.float32)
 loopids=np.array([loop.vertex_index for loop in mesh.loops],dtype=np.int32)
 mesh.uv_layers.new(name='World UV').data.foreach_set('uv',q[loopids].ravel())
# Use a warm sun and a sky environment. The Godot runtime uses its own lighting.
world=scene.world;world.use_nodes=True
n=world.node_tree.nodes;sky=n.new('ShaderNodeTexSky');sky.sky_type='NISHITA';sky.sun_elevation=.48;sky.sun_rotation=-.7
world.node_tree.links.new(sky.outputs['Color'],n['Background'].inputs['Color']);n['Background'].inputs['Strength'].default_value=.25
sun=bpy.data.lights.new('Afternoon light','SUN');sun.energy=2.0;sun.angle=.06;sun.color=(1,.86,.68)
o=bpy.data.objects.new('Afternoon light',sun);bpy.context.collection.objects.link(o);o.rotation_euler=(.58,-.50,-.45)
camera=bpy.data.cameras.new('Street inspection');camera.lens=27
o=bpy.data.objects.new('Street inspection',camera);bpy.context.collection.objects.link(o);o.location=(-4,-9,24);o.rotation_euler=(Vector((-57,48,8))-o.location).to_track_quat('-Z','Y').to_euler();scene.camera=o
scene.render.filepath=str(directory/'world_asset_preview.png');bpy.ops.render.render(write_still=True)
print('Rendered offline actual world geometry asset inspection')
