extends Node
var g
func _ready():
	seed(1144)
	g=load("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.begin(false)
	g.complete_load()
	g.respawn(Vector3(-5,0,-39))
	g.select_car(2)
	g.clock=16.3
	g.weather=0
	g.quality_mode(0)
	g.hud.hide()
	g.process_mode=Node.PROCESS_MODE_DISABLED
	var cam=g.player.camera
	cam.current=true
	var ride=g.player.ride
	ride.rotation=Vector3.ZERO
	ride.position=Vector3(-5,0,-39)
	for pair in [[Vector3(-3,2.1,-66),Vector3(13,5.,-51)],[Vector3(1,3.6,5),Vector3(16,8,28)],[Vector3(-2,2.2,-44),Vector3(-5,.95,-39)],[Vector3(-25,3.2,-3),Vector3(2,8,-23)],[Vector3(-49,4,3),Vector3(-50,6,-24)],[Vector3(-6,1.55,-35),Vector3(-5,1.2,-42)]]:
		cam.global_position=pair[0]
		cam.look_at(pair[1])
		cam.fov=54
		for i in 3:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var path="res://../comparisons/"+ProjectSettings.get_setting("application/config/version")+"_"+str(int(pair[0].x))+".png"
		print("saved ",path," ",get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(path)))
	g.sound.finish_audio()
	get_tree().quit()
