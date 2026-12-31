extends Node
var fails:=0
func check(ok:bool,label_text:String):
 if ok:print("PASS ",label_text)
 else:fails+=1;printerr("FAIL ",label_text)
func _ready():
 var g=load("res://scenes/Main.tscn").instantiate()
 add_child(g)
 await get_tree().process_frame
 for key in ["asphalt","concrete","metal"]:
  for layer in ["albedo","normal","orm","detail"]:
   var t=load("res://assets/pbr/"+key+"_"+layer+".png")
   check(t is Texture2D and t.get_width()==1024 and t.get_height()==1024,key+" "+layer)
 check(g.city.asphalt.get_shader_parameter("pbr_normal")!=null,"road normal map bound")
 check(g.city.walls.get_shader_parameter("pbr_orm")!=null,"building AO roughness map bound")
 check(g.city.coat.get_shader_parameter("pbr_detail")!=null,"vehicle rust map bound")
 check(g.env.tonemap_mode==Environment.TONE_MAPPER_ACES,"ACES setting")
 g.quality_mode(2)
 check(g.env.ssao_enabled==g.forward_effects and g.env.glow_enabled,"Renderer-aware cinematic AO and bloom settings")
 check(g.city.asphalt.get_shader_parameter("detail_level")==1.,"high material detail setting")
 check(g.probe.visible,"local reflection probe enabled")
 g.weather=2
 g.lighting()
 check(g.city.asphalt.get_shader_parameter("wet")==1.,"rain puddle state")
 g.switch("play")
 await get_tree().process_frame
 check(g.blur_mat.shader!=null,"camera blur shader assigned")
 g.quality_mode(1)
 check(not g.env.ssao_enabled and not g.env.glow_enabled and not g.probe.visible,"lite expensive effects off")
 check(g.city.asphalt.get_shader_parameter("detail_level")<.2,"lite material setting")
 check(g.flag_mat.shader!=null,"translucent flag shader assigned")
 print("GRAPHICS CHECKS: failures=",fails," (headless resource and settings tests; GPU not rendered)")
 g.switch("pause")
 g.sound.finish_audio()
 await get_tree().create_timer(.22).timeout
 get_tree().quit(fails)
