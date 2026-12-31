extends Node
var g
var frame:=0
func record(n:int):
	for i in n:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../intro/%04d.png"%frame))
		frame+=1
		if frame%10==0:print("frame ",frame)
func press(key:String):
	var h=g.hud
	if not h.pieces.has(key):
		print("MISSING ",key)
		return
	var pt:Vector2=h.pieces[key].get_center()
	h.press(0,pt)
	h.release(0)
	print("TOUCH ",key," in ",g.mode)
func _ready():
	seed(132)
	g=load("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.clock=15.5
	g.weather=0
	g.quality_mode(0)
	g.choose(0)
	g.complete_load()
	await record(27)
	press("skip98")
	await record(35)
	press("skip98")
	g.sound.finish_audio()
	get_tree().quit()
