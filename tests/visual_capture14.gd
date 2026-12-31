extends Node
var g
var out:=""
func shot(name:String,from:Vector3,to:Vector3):
	g.player.camera.global_position=g.ROOM+from
	g.player.camera.look_at(g.ROOM+to,Vector3.UP)
	for i in 3:await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	var result=img.save_png(out+"/"+name+".png")
	print("SHOT ",name," ",result)
func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	DirAccess.make_dir_recursive_absolute(out)
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.clock=12.
	g.quality_mode(2)
	g.travel(1);g.enter(1);g.switch("pause");g.hud.hide()
	await shot("college_corridor",Vector3(0,1.8,7.5),Vector3(0,1.55,-8))
	await shot("classroom",Vector3(-5.0,2.0,8.9),Vector3(-8,1.5,.5))
	await shot("college_library",Vector3(5.5,1.9,-1.),Vector3(8,1.4,-8.))
	g.outside();g.travel(5);g.enter(5);g.switch("pause")
	await shot("hostel_reception",Vector3(0,1.8,7.5),Vector3(-4.8,1.4,-6))
	await shot("lift_lobby",Vector3(3.8,1.9,1.5),Vector3(9.4,1.4,-6.))
	g.plus.put("hostel",true)
	g.player.position=g.ROOM+g.campus.PANEL
	g.campus.request(5)
	for i in 600:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	g.switch("pause");g.hud.hide()
	await shot("sixth_floor_library",Vector3(4.7,22.9,8.5),Vector3(-6,22.3,-7.8))
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	get_tree().quit()
