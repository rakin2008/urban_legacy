extends Node
var g
func shot(n:String):
	for i in 3:await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../shots10/"+n+".png"))
	print("SHOT ",n)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.clock=15.
	g.lighting()
	await shot("01_mirpur")
	g.plus.open()
	await shot("02_city")
	g.plus.open("cars")
	g.plus.command("u_next")
	await shot("03_showroom")
	g.plus.open("hostel")
	await shot("04_hostel")
	g.plus.leave()
	g.plus.arrest()
	g.plus.command("u_hear")
	await shot("05_court")
	g.plus.command("u_bail")
	g.plus.open()
	g.plus.command("u_base")
	var t=g.trip
	await shot("06_relief")
	t.hero.position=t.land.point(-4.,16.)
	t.yaw=.49
	t.tick(.04)
	await shot("07_camp")
	t.close()
	g.travel(20)
	g.enter(20)
	g.life.journey("Metro",26)
	for j in 166:g.life.tick(.05)
	g.life.time=8.85
	await shot("08_metro")
	g.life.finish()
	g.sound.finish_audio()
	get_tree().quit()
