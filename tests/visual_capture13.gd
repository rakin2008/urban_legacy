extends Node
var g
var out:=""
func shot(name:String):
	for i in 3:await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	if img==null or img.is_empty():
		printerr("FAIL no frame ",name)
		get_tree().quit(1)
		return
	var err:=img.save_png(out+"/"+name+".png")
	print("SHOT ",name," ",img.get_width(),"x",img.get_height()," result ",err)
func position_camera(pos:Vector2,target:Vector2,height:float=2.7):
	var l=g.city.layout
	var p:Vector3=l.world(pos)
	var q:Vector3=l.world(target)
	g.respawn(p)
	g.city.stream(p,true)
	g.traffic.reset_at(p)
	g.player.camera.position=p+Vector3.UP*height
	g.player.camera.look_at(q+Vector3.UP*2.3,Vector3.UP)
	g.player.camera.fov=68.
func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	if out.is_empty():out=ProjectSettings.globalize_path("user://visual_capture13")
	DirAccess.make_dir_recursive_absolute(out)
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.begin(false)
	g.complete_load()
	g.switch("pause")
	# Capture real scene meshes through same game camera and shaders; hide overlay for visual inspection.
	g.hud.hide()
	g.blur_rect.hide()
	g.quality_mode(3)
	g.blur_rect.hide()
	g.clock=14.5
	g.weather=0
	position_camera(Vector2(1600,1420),Vector2(1600,1500))
	g.lighting()
	await shot("city_day")
	g.clock=17.6
	g.lighting()
	await shot("golden_hour")
	g.clock=12.
	g.weather=2
	g.lighting()
	await shot("wet_road")
	g.clock=23.
	g.weather=2
	g.lighting()
	await shot("city_rain_night")
	g.clock=9.5
	g.weather=0
	position_camera(Vector2(-5300,4750),Vector2(-5250,4800),3.8)
	g.lighting()
	await shot("woodland")
	position_camera(Vector2(4200,-5800),Vector2(4250,-5900),5.2)
	g.lighting()
	await shot("hills")
	position_camera(Vector2(-4800,7175),Vector2(-4840,7250),7.4)
	g.lighting()
	await shot("coast")
	# Actual in-game third-person view with HUD.
	g.quality_mode(0)
	g.clock=14.
	position_camera(Vector2(1600,1420),Vector2(1600,1500))
	g.player.yaw=PI
	g.player.hero.rotation.y=PI
	g.player.view(0.,true)
	g.switch("play")
	g.hud.show()
	g.lighting()
	await shot("gameplay")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	get_tree().quit()
