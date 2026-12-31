extends Node
# Short software/desktop-renderer smoke measurement, not a device benchmark.
func _ready():
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.begin(false)
	g.complete_load()
	g.switch("pause")
	var p:Vector3=g.city.layout.world(Vector2(1600,1420))
	g.respawn(p)
	g.traffic.reset_at(p)
	g.player.yaw=PI
	g.player.hero.rotation.y=PI
	g.player.view(0.,true)
	g.clock=14.
	g.weather=0
	for preset in [1,0,2]:
		g.quality_mode(preset)
		Engine.max_fps=0
		g.lighting()
		for i in 3:await RenderingServer.frame_post_draw
		var start:=Time.get_ticks_usec()
		for i in 8:await RenderingServer.frame_post_draw
		var total:=float(Time.get_ticks_usec()-start)/1000.
		print("RENDER preset=",preset," size=",get_viewport().size," frames=8 avg_ms=",snappedf(total/8.,.1)," approx_fps=",snappedf(8000./maxf(.1,total),.1))
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	get_tree().quit()
