shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene_tex : hint_screen_texture,filter_linear;
uniform vec2 shift=vec2(0.);
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 sample_shift=clamp(shift,vec2(-.007),vec2(.007));
 vec3 c=texture(scene_tex,uv).rgb*.50;
 c+=texture(scene_tex,clamp(uv-sample_shift*.5,vec2(.001),vec2(.999))).rgb*.20;
 c+=texture(scene_tex,clamp(uv+sample_shift*.5,vec2(.001),vec2(.999))).rgb*.20;
 c+=texture(scene_tex,clamp(uv-sample_shift,vec2(.001),vec2(.999))).rgb*.05;
 c+=texture(scene_tex,clamp(uv+sample_shift,vec2(.001),vec2(.999))).rgb*.05;
 COLOR=vec4(c,1.);
}
