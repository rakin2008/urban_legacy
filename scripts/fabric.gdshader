shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
varying vec3 local_pos;
varying vec3 local_normal;
uniform float detail_level=0.65;
void vertex(){
 local_pos=VERTEX;
 local_normal=NORMAL;
}
void fragment(){
 vec3 dye=COLOR.rgb;
 float luma=dot(dye,vec3(.2126,.7152,.0722));
 float skin=step(dye.b*1.25,dye.r)*step(dye.g*1.06,dye.r)*step(.14,dye.r);
 vec2 cloth=vec2(dot(local_pos.xz,vec2(.77,.64)),local_pos.y);
 float d=length(VERTEX);
 float close_up=detail_level*(1.-smoothstep(2.,9.,d));
 float seam=sin(cloth.y*71.+sin(cloth.x*14.)*1.86+local_normal.y*3.1);
 float fold=smoothstep(.4,.98,seam);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 vec3 base=mix(vec3(luma),dye,.82+.12*skin);
 float shade=1.-.136*fold*close_up*(1.-skin);
 ALBEDO=base*shade*mix(.87,1.04,smoothstep(-.91,.28,local_normal.y));
 ROUGHNESS=mix(.84,.61,skin);
 SPECULAR=.21+.09*skin;
 RIM=.026*edge;
 float weave=sin(cloth.x*182.+fold)*sin(cloth.y*153.);
 ALBEDO*=1.+.052*weave*close_up*(1.-skin);
 ROUGHNESS+=.045*weave*close_up;
 RIM_TINT=.6;
}
