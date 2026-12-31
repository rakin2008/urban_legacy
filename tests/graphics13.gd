extends Node
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.begin(false)
	g.complete_load()
	g.switch("pause")
	var t=g.city.terrain11
	var tex:Texture2D=t.surface_mat.get_shader_parameter("weathering")
	check(tex!=null and tex.get_size()==Vector2(512,512),"original tileable RGBA weathering map loaded")
	check(t.surface_mat.get_shader_parameter("reflection_sky")!=null and t.water_mat.get_shader_parameter("reflection_sky")!=null,"road and water reflection panoramas assigned")
	var pos:Vector3=g.city.layout.world(Vector2(1650,1450))
	g.respawn(pos)
	for q in [1,0,2,3]:
		g.quality_mode(q)
		check(g.quality==q and t.detail_quality==q,"preset "+str(q)+" applied")
		check(is_equal_approx(float(t.surface_mat.get_shader_parameter("detail_level")),[.65,.0,1.,1.25][q]),"material detail "+str(q))
		check(g.env.ssr_enabled==(q>=2 and g.forward_effects) and g.env.ssao_enabled==(q>=2 and g.forward_effects) and g.env.volumetric_fog_enabled==(q>=2 and g.forward_effects),"renderer-aware effects preset "+str(q))
		check(g.env.glow_enabled==(q!=1) and Engine.max_fps==(60 if q>=2 else 30),"bloom and frame cap "+str(q))
	check(g.env.tonemap_mode==Environment.TONE_MAPPER_ACES,"ACES tone mapping retained")
	check(g.city.chunks.size()<=49,"ultra streaming remains bounded")
	var contact:=false
	for root in g.city.chunks.values():
		var mesh:MeshInstance3D=root.get_node_or_null("BuildingsAndLandmarks")
		if mesh:
			for uv in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]:
				if int(uv.x)==2 and uv.y>9000.:contact=true
	check(contact,"building walls encode actual base height for contact shading")
	g.clock=12.;g.weather=0;g.lighting()
	var noon:float=absf(g.sun.rotation_degrees.x)
	var noon_color:Color=g.sun.light_color
	g.clock=17.6;g.lighting()
	check(absf(g.sun.rotation_degrees.x)<noon*.4 and g.sun.light_color.b<noon_color.b,"warm low golden-hour sun")
	check(t.surface_mat.get_shader_parameter("sunset")>.8,"golden hour linked to surface")
	g.clock=6.3;g.lighting()
	check(t.surface_mat.get_shader_parameter("sunset")>.8,"dawn golden hour also linked")
	check(g.city.foliage.get_shader_parameter("sun_dir").is_normalized() and g.flag_mat.get_shader_parameter("sun_dir").is_normalized(),"backlight direction passed to thin foliage and flags")
	g.clock=12.;g.weather=0;g.lighting()
	check(t.surface_mat.get_shader_parameter("wet")==0.,"dry surface")
	g.weather=2;g.lighting()
	check(t.surface_mat.get_shader_parameter("wet")==1. and t.surface_mat.get_shader_parameter("cloud")==1.,"rain activates weathered wet surface")
	check(not g.blur_rect.visible,"no motion blur while paused")
	g.quality_mode(1)
	check(not g.blur_rect.visible and not g.sun.shadow_enabled,"low excludes blur and dynamic directional shadows")
	g.quality_mode(3)
	g.switch("play")
	g.previous_valid=true
	g.previous_camera=g.player.camera.global_position
	g.previous_direction=-g.player.camera.global_basis.z+g.player.camera.global_basis.x*.1
	g._process(1./60.)
	check(g.blur_rect.visible and g.blur_shift.length()<=.00451,"bounded camera motion blur on ultra")
	g.previous_camera+=Vector3(100.,0.,0.)
	g._process(1./60.)
	check(not g.blur_rect.visible and g.blur_shift==Vector2.ZERO,"teleport clears blur")
	g.switch("pause")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
