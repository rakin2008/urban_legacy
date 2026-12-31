extends Node
var g
func shot(n:String):
	for i in 3:await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../final99/"+n+".png"))
	print("SHOT ",n)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	var t=g.trip
	for i in 4:
		t.open(g)
		t.start(i)
		await shot(str(i)+"_arrival")
		var z:float=[8.,-54.,11.,-12.][i]
		t.hero.position=t.land.point(0 if i==0 else t.land.path_x(z),z)
		if i==3:t.water_mode=2
		t.yaw=[.0,2.81,.22,2.48][i]
		t.tick(.05)
		await shot(str(i)+"_route")
		if i==3:
			t.command("storm99")
			await shot("4_storm")
			t.command("storm99")
			for j in 80:t.tick(.05)
			await shot("5_flood")
		t.close()
		await get_tree().process_frame
	g.sound.finish_audio()
	get_tree().quit()
