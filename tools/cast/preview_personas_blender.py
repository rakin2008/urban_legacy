"""Offline asset inspection of exact generated skinned mesh vertices, in rest pose.
This is a Blender preview, NOT Godot/Android gameplay footage.
Run after sculpt_personas.py; uses Blender's Python + NumPy.
"""
import bpy, numpy as np, struct, math
from pathlib import Path
from mathutils import Vector
root=Path(__file__).resolve().parents[2]
dest=root/'evidence/DFArt/preview';dest.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene
scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=12;scene.cycles.use_denoising=False
scene.render.resolution_x=1500;scene.render.resolution_y=710;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.world.color=(.13,.13,.13)
scene.view_settings.view_transform='AgX'
scene.render.film_transparent=False
scene.render.threads_mode='FIXED';scene.render.threads=6
shirt=['223648','757e74','547359','e2dac9','cbbb9d','9f6955','718294','47799a','21554f','963848','5d91a3','493854']
pants=['192334','222732','bda887','454346','c3b49e','212734','29364a','9a8566','4b4238','30283a','354759','46424a']
skins=['b27b58','b27b55','9c6546','ac7450','a2694c','b37a56','965e43','956344','a86a47','c58f6e','c38764','c88768']
def linear(a):return np.where(a<.04045,a/12.92,((a+.055)/1.055)**2.4)
def col(hex):return linear(np.array([int(hex[i:i+2],16)/255 for i in (0,2,4)]))
img=bpy.data.images.load(str(root/'assets/cast/faces.png'))
pix=np.array(img.pixels[:],dtype=np.float32).reshape(img.size[1],img.size[0],4)
# Vertex colors sample the original portrait atlas. The real Godot shader
# samples per fragment and adds fabric and hair shading; this is an approximation.
material=bpy.data.materials.new('Original mesh colors');material.use_nodes=True
nodes=material.node_tree.nodes;bs=nodes.get('Principled BSDF')
attr=nodes.new('ShaderNodeVertexColor');attr.layer_name='SurfaceColor'
material.node_tree.links.new(attr.outputs['Color'],bs.inputs['Base Color'])
bs.inputs['Roughness'].default_value=.67
def actor(i,x):
 f=root/'assets/cast/personas'/f'persona{i}_0.dat'
 with open(f,'rb') as handle:
  nv,ni=struct.unpack('<II',handle.read(8));a=np.frombuffer(handle.read(nv*18*4),dtype='<f4').reshape(nv,18);faces=np.frombuffer(handle.read(),dtype='<i4').reshape(ni//3,3)
 # Godot coordinates: -Z forward; Blender: facing -Y, Z up.
 coords=np.stack([a[:,0]+x,a[:,2],a[:,1]],1)
 mesh=bpy.data.meshes.new(f'Persona {i+1:02}');mesh.from_pydata(coords.tolist(),[],faces[:,::-1].tolist());mesh.update()
 ob=bpy.data.objects.new(mesh.name,mesh);bpy.context.collection.objects.link(ob);ob.data.materials.append(material)
 mesh.polygons.foreach_set('use_smooth',np.ones(len(mesh.polygons),dtype=np.bool_))
 k=np.round(a[:,8]).astype(int);shade=a[:,9,None]
 c=np.broadcast_to(col(skins[i]),(nv,3)).copy()*shade
 m=k==1;uv=a[m,6:8];xs=np.clip(((i%4+uv[:,0])/4*img.size[0]).astype(int),0,img.size[0]-1);ys=np.clip(((1-(i//4+uv[:,1])/4)*img.size[1]).astype(int),0,img.size[1]-1)
 c[m]=col(skins[i])*(1-shade[m])+pix[ys,xs,:3]*shade[m]
 c[k==2]=col('211b17')*shade[k==2]
 c[k==3]=col(shirt[i])*shade[k==3]
 c[k==4]=col(shirt[i])*.68*shade[k==4]
 c[k==5]=col(pants[i])*shade[k==5]
 c[k==6]=col('222629');c[k==7]=col('9f9785')
 rgba=np.c_[np.clip(c,0,1),np.ones(nv)].astype(np.float32)
 mesh.color_attributes.new(name='SurfaceColor',type='FLOAT_COLOR',domain='POINT').data.foreach_set('color',rgba.ravel())
 return ob
def aim(o,point):o.rotation_euler=(Vector(point)-o.location).to_track_quat('-Z','Y').to_euler()
def light(name,loc,power,size,color):
 d=bpy.data.lights.new(name,'AREA');d.energy=power;d.shape='DISK';d.size=size;d.color=color
 o=bpy.data.objects.new(name,d);bpy.context.collection.objects.link(o);o.location=loc;aim(o,(0,0,.9))
light('Key',(-4,-5,6),950,5,(1,.88,.75))
light('Fill',(4,-3,3),600,4,(.75,.85,1))
light('Rim',(0,3,5),800,4,(1,.95,.85))
bpy.ops.mesh.primitive_plane_add(size=200);floor=bpy.context.object
mat=bpy.data.materials.new('Neutral studio floor');mat.diffuse_color=(.055,.075,.10,1);mat.use_nodes=True
mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.055,.075,.10,1)
floor.data.materials.append(mat)
cam=bpy.data.cameras.new('Asset inspection');cam.type='ORTHO';cam.ortho_scale=5.8
camera=bpy.data.objects.new('Camera',cam);bpy.context.collection.objects.link(camera);camera.location=(0,-9,2.05);aim(camera,(0,0,.93));scene.camera=camera
for group in range(2):
 objs=[actor(group*6+j,(j-2.5)*.88) for j in range(6)]
 scene.render.filepath=str(dest/f'personas_{group+1}.png');bpy.ops.render.render(write_still=True)
 for o in objs:bpy.data.objects.remove(o,do_unlink=True)
print('Asset preview complete')
