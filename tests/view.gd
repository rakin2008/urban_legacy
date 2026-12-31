extends Node
var g
var folder:String=ProjectSettings.globalize_path("res://../snapshots/")
func _ready():
	g=load("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await shot("boot")
	g.switch("title")
	await shot("main")
	g.begin(true)
	await shot("starting")
	g.complete_load()
	await shot("playing")
	g.travel(0)
	await shot("friends")
	g.interact()
	await shot("talk")
	g.next_line()
	g.travel(1)
	g.enter(1)
	await shot("class")
	g.respawn(g.ROOM+Vector3(0,0,-5.4))
	g.interact()
	await shot("focus")
	g.outside()
	for mode in ["book","profiles","fleet","map","pause","quick","settings"]:
		g.switch(mode)
		await shot("ui"+mode)
	g.choose(18)
	g.complete_load()
	await shot("home")
	g.next_line()
	g.travel(8)
	await shot("chai")
	g.launch("tea",false)
	await shot("tea")
	g.win()
	await shot("won")
	g.choose(2)
	g.complete_load()
	g.next_line()
	await shot("drive")
	g.select_car(9)
	await shot("bus")
	g.select_car(1)
	await shot("cycle")
	g.clock=17.56
	g.lighting()
	await shot("sunset")
	g.clock=21
	g.weather=2
	g.lighting()
	await shot("rain")
	g.launch("goal",true)
	await shot("soccer")
	g.travel(-2)
	g.weather=0
	g.clock=12
	g.lighting()
	g.free_play()
	await shot("freeplay")
	g.hud.command("jobs")
	await shot("jobmenu")
	g.hud.command("startjob0")
	await shot("job")
	g.jobs.leg=2
	g.player.ride.position=g.jobs.goal()
	await shot("delivered")
	g.switch("pause")
	g.sound.finish_audio()
	for _i in 12:
		OS.delay_msec(8)
		await get_tree().process_frame
	get_tree().quit()
func shot(label:String):
	for i in 4:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder+"v8_"+label+".png")
	print("captured ",label," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
