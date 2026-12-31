shader_type spatial;
render_mode diffuse_lambert,specular_schlick_ggx;
uniform sampler2D pbr_albedo : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D pbr_normal : filter_linear_mipmap,repeat_enable;
uniform sampler2D pbr_orm : filter_linear_mipmap,repeat_enable;
uniform sampler2D pbr_detail : filter_linear_mipmap,repeat_enable;
uniform float detail_level=0.65;
uniform float wet=0.;
uniform float night=0.;
uniform float sunset=0.;
uniform float phase=0.;
uniform vec4 respray : source_color;
uniform bool custom_coat=false;
uniform float paint=0.;
uniform vec2 axle_lift=vec2(0.);
uniform sampler2D horizon_tex : source_color,filter_linear_mipmap,repeat_enable;
uniform float rolling=0.;
uniform float steer=0.;
varying vec3 local_pt;
varying vec3 local_n;
varying vec3 wp;
varying vec3 wn;
void vertex(){
 if (paint>.5 && UV2.y>.02) {
    vec3 hub=vec3(UV2.x,UV.x,UV.y);
    float angle=-rolling/UV2.y;
    float turn=UV.y<-.1 ? steer:0.;
    mat2 roll=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
    mat2 corner=mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)));
    vec3 local=VERTEX-hub;
    local.yz=roll*local.yz;
    local.xz=corner*local.xz;
    NORMAL.yz=roll*NORMAL.yz;
    NORMAL.xz=corner*NORMAL.xz;
    VERTEX=hub+local;
    VERTEX.y+=UV.y<0.?axle_lift.x:axle_lift.y;
 }
 local_pt=VERTEX;
 local_n=NORMAL;
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 if(COLOR.g>COLOR.r*1.28 && COLOR.g>COLOR.b*1.23 && wp.y>2.9 && paint==0.){
    VERTEX.x+=sin(wp.z*.31+TIME*1.6)*.075;
 }
}
vec3 env_sky(vec3 dir, float night_amt, float sunset_amt){
 float az=(abs(dir.x)+abs(dir.z))>0.0001?atan(dir.x,dir.z):0.0;
 vec2 suv=vec2(.5+az*.15915,.5-asin(clamp(dir.y,-1.,1.))*.31831);
 vec3 tex=texture(horizon_tex,suv).rgb;
 vec3 zenith=mix(vec3(.24,.46,.76),vec3(.04,.06,.13),night_amt);
 vec3 horizon=mix(vec3(.78,.86,.95),vec3(1.,.54,.26),sunset_amt);
 horizon=mix(horizon,vec3(.12,.14,.22),night_amt);
 vec3 ground=mix(vec3(.16,.15,.14),vec3(.04,.04,.05),night_amt);
 vec3 dome=dir.y>=0.?mix(horizon,zenith,pow(max(clamp(dir.y,0.,1.),0.0001),.65)):mix(horizon,ground,clamp(-dir.y*3.2,0.,1.));
 return mix(dome,tex,.62);
}
void fragment(){
 vec3 c=COLOR.rgb;
 float mid=COLOR.a;
 vec3 n_world=normalize(wn);
 vec3 eye=normalize(CAMERA_POSITION_WORLD-wp);
 float ndotv=clamp(dot(eye,n_world),0.,1.);
 float one_m=max(1.-ndotv,0.0001);
 float fresnel5=pow(one_m,5.);
 float fresnel3=pow(one_m,3.);
 vec3 spec_tint=mix(vec3(.74,.84,.94),vec3(1.,.61,.31),sunset);
 float dist_cam=length(VERTEX);

 // World / non-vehicle legacy path (paint == 0.0)
 if(paint<=.5){
  bool w_glass=c.b>c.r*1.49 && c.g>c.r*1.31 && c.b>.23 && c.b<.69 && c.r<.32;
  ALBEDO=c*(.83+.17*smoothstep(.02,1.4,wp.y));
  ROUGHNESS=.9;
  SPECULAR=.29;
  EMISSION=vec3(0.);
  if(w_glass){
   vec3 refl=reflect(-eye,n_world);
   vec2 cells=floor(vec2((wp.x+wp.z)*.32,wp.y*.31));
   float interior=fract(sin(dot(cells,vec2(15.43,79.1)))*23331.);
   EMISSION+=spec_tint*(.05+fresnel3*.38)*(.6+.4*refl.y)*(1.-night*.82);
   EMISSION+=vec3(1.,.616,.253)*night*step(.53,interior)*.76;
   ROUGHNESS=.23;
  }
  if(wp.y>7.7 && wp.y<8.1 && c.r>.92 && c.g>.87 && c.b<.82){EMISSION+=night*vec3(1.,.64,.25);}
  if(wp.y>3.31 && wp.y<4.5 && (abs(c.r-.98)<.015&&abs(c.g-.28)<.03||abs(c.g-.929)<.015&&abs(c.r-.27)<.02)){
   bool red=c.r>.8;
   bool lit=(phase<.5)==(abs(n_world.z)>.5);
   float light=(red==lit)?1.:.08;
   ALBEDO=c*light;
   EMISSION=c*light*.74;
  }
 } else {
  // Vehicle PBR path: COLOR.a material-ID bands, fallback to legacy RGB when COLOR.a > 0.96
  bool legacy=mid>.96;
  bool is_taillight=false;
  bool is_headlight=false;
  bool is_leather=false;
  bool is_rubber=false;
  bool is_trim=false;
  bool is_metal=false;
  bool is_glass=false;
  bool is_body_paint=false;
  if(legacy){
   is_glass=c.b>c.r*1.49 && c.g>c.r*1.31 && c.b>.23 && c.b<.69 && c.r<.32;
   is_rubber=UV2.y>.02 && !is_glass && max(c.r,max(c.g,c.b))<.16;
   is_body_paint=!is_glass && !is_rubber;
  } else {
   is_taillight=mid<=.10;
   is_headlight=mid>.10 && mid<=.20;
   is_leather=mid>.20 && mid<=.32;
   is_rubber=mid>.32 && mid<=.47;
   is_trim=mid>.47 && mid<=.62;
   is_metal=mid>.62 && mid<=.77;
   is_glass=mid>.77 && mid<=.90;
   is_body_paint=mid>.90;
  }

  if(custom_coat && is_body_paint){
   if(legacy){
    if(max(c.r,max(c.g,c.b))>.13 && max(c.r,max(c.g,c.b))<.97 && abs(c.r-c.b)+abs(c.g-c.b)>.084){
     c=mix(c,respray.rgb,.88);
    }
   } else {
    c=mix(c,respray.rgb,.88);
   }
  }

  float body_grad=.88+.12*smoothstep(.04,1.35,local_pt.y);
  ALBEDO=c*body_grad;
  METALLIC=0.;
  ROUGHNESS=.5;
  SPECULAR=.5;
  AO=1.;
  EMISSION=vec3(0.);

  bool sample_env=detail_level>.15 && dist_cam<60.;
  vec3 sky_refl=sample_env?env_sky(reflect(-eye,n_world),night,sunset):spec_tint*(1.-night*.78);

  if(is_body_paint){
   // Automotive dual-lobe clearcoat metallic paint
   float base_rough=.31;
   float rust=0.;
   if(detail_level>.05){
    vec2 co=abs(local_n.x)>.65?local_pt.zy:local_pt.xy;
    if(abs(local_n.y)>.65){co=local_pt.xz;}
    vec2 uv=co*.75;
    vec3 worn=texture(pbr_albedo,uv).rgb;
    vec3 orm=texture(pbr_orm,uv).rgb;
    float corrosion=texture(pbr_detail,uv).g;
    float lower=1.-smoothstep(.18,.58,local_pt.y);
    rust=corrosion*lower*.14*detail_level;
    ALBEDO=mix(ALBEDO,worn,rust);
    ALBEDO=mix(ALBEDO,ALBEDO*vec3(.82,.76,.69),lower*.18*detail_level);
    base_rough=mix(.29,orm.g,clamp(lower*.55+rust*2.5,0.,1.));
    AO=mix(1.,orm.r,lower*.48*detail_level);
    vec2 dent=texture(pbr_normal,uv).xy*2.-1.;
    vec3 n=n_world;
    vec3 t=abs(n.y)>.8?vec3(1.,0.,0.):normalize(cross(vec3(0.,1.,0.),n));
    n=normalize(n+(t*dent.x+cross(n,t)*dent.y)*detail_level*.09);
    NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
    n_world=n;
    sky_refl=sample_env?env_sky(reflect(-eye,n_world),night,sunset):sky_refl;
   }
   // Wet rain sheen darkens base slightly and makes clearcoat mirror-like
   ALBEDO*=mix(1.,.86,wet);
   METALLIC=mix(.44,.22,rust)*(1.-.15*wet);
   float clearcoat_f=.04+.96*fresnel5;
   ROUGHNESS=mix(base_rough,.06,clearcoat_f*.65)*mix(1.,.42,wet);
   SPECULAR=.72;
   float coat_gain=(.11+clearcoat_f*.62)*(1.+.48*wet)*(1.-.78*night);
   float night_sheen=night*(.05+clearcoat_f*.22);
   vec3 flake_tint=mix(vec3(1.),c,.38);
   EMISSION=sky_refl*(coat_gain+night_sheen)*mix(flake_tint,vec3(1.),clearcoat_f);
  } else if(is_metal){
   // Chrome / anodized alloy / rims / brake rotors / exhausts
   METALLIC=.92;
   ROUGHNESS=mix(.14,.08,wet);
   SPECULAR=.88;
   float metal_f=.35+.65*fresnel3;
   ALBEDO=c*(.92+.08*ndotv);
   EMISSION=sky_refl*mix(c,vec3(1.),.45)*metal_f*(.34+.22*wet)*(1.-.72*night);
   if(detail_level>.05){
    AO=.90+.10*smoothstep(.1,.7,local_pt.y);
   }
  } else if(is_glass){
   // Tinted glossy Fresnel automotive glass with sky/horizon reflection
   vec3 tint=mix(c*.48,vec3(.05,.09,.14),.52);
   ALBEDO=tint;
   METALLIC=.18;
   ROUGHNESS=mix(.05,.03,wet);
   SPECULAR=.94;
   float gf=.08+.92*fresnel5;
   EMISSION=sky_refl*(.16+gf*.82)*(1.-.72*night)+spec_tint*night*.08*gf;
  } else if(is_trim){
   // Dark satin plastic trim, grilles, splitters, wheel-well liners, wipers
   ALBEDO=c*(.85+.15*smoothstep(.02,.8,local_pt.y))*mix(1.,.82,wet);
   METALLIC=.08;
   ROUGHNESS=mix(.62,.32,wet);
   SPECULAR=.38;
   EMISSION=sky_refl*(.02+.12*fresnel5)*wet*(1.-.7*night);
  } else if(is_rubber){
   // Matte tire rubber with subtle procedural tread darkening
   float tread=1.;
   if(UV2.y>.02){
    float ay=UV.y<0.?axle_lift.x:axle_lift.y;
    float rad=length(local_pt.yz-vec2(UV.x+ay,UV.y));
    float groove=smoothstep(UV2.y*.86,UV2.y*.94,rad);
    float ribs=.90+.10*sin(local_pt.x*95.);
    tread=mix(1.,ribs,groove);
   }
   ALBEDO=c*tread*mix(1.,.78,wet);
   METALLIC=0.;
   ROUGHNESS=mix(.88,.45,wet);
   SPECULAR=.16;
   EMISSION=sky_refl*.03*(1.+wet*1.8)*(1.-.85*night);
  } else if(is_leather){
   // Contoured interior leather seats, bolsters, steering wheel grip
   ALBEDO=c;
   METALLIC=.04;
   ROUGHNESS=.52;
   SPECULAR=.42;
   EMISSION=spec_tint*fresnel3*.05*(1.-.8*night);
  } else if(is_headlight){
   // Recessed projector lens / chrome reflector optics
   ALBEDO=c;
   METALLIC=.35;
   ROUGHNESS=.06;
   SPECULAR=.92;
   float drl=.22+.95*night;
   EMISSION=mix(sky_refl*.35,vec3(1.,.96,.86)*drl,clamp(.35+night*.65,0.,1.));
  } else if(is_taillight){
   // Deep ruby taillight lens with subtle night running glow
   ALBEDO=c;
   METALLIC=.25;
   ROUGHNESS=.08;
   SPECULAR=.86;
   float run=.16+.82*night;
   EMISSION=vec3(1.,.12,.09)*run+sky_refl*.08*(1.-night);
  }
 }
}
