shader_type spatial;
render_mode cull_disabled,diffuse_lambert;
uniform vec3 sun_dir=vec3(.5,.5,.5);
uniform float daylight=1.;
uniform vec4 paper : source_color=vec4(.88,.49,.13,1.);
varying vec3 world_n;
varying vec3 world_p;
void vertex(){
 float u=UV.x;
 VERTEX.z+=sin(u*7.5-TIME*3.)*.07*u;
 world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 world_p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
 float thread=sin(UV.x*220.)*sin(UV.y*180.)*.025;
 ALBEDO=paper.rgb*(.92+thread);
 ROUGHNESS=.92;
 vec3 toward_eye=normalize(CAMERA_POSITION_WORLD-world_p);
 vec3 face=normalize(world_n)*sign(dot(world_n,toward_eye));
 float transmitted=max(0.0,-dot(face,normalize(sun_dir)));
 EMISSION=paper.rgb*transmitted*daylight*.48;
}
