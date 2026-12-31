extends Node
var g
var frame:=0
func record(n:int):
	for i in n:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../finalshots/%04d.png"%frame))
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
	g.free_play()
	g.travel(12)
	g.launch("goal",true)
	g.hud.stick=Vector2.RIGHT
	await record(11)
	press("pass_ball")
	await record(16)
	g.hud.stick=Vector2.ZERO
	press("shoot_ball")
	await record(23)
	print("SCORE ",g.hud.sports.goals)
	g.switch("play")
	g.launch("bat",true)
	await record(30)
	press("bat_hit")
	await record(17)
	g.switch("play")
	g.travel(20)
	g.enter(20)
	g.player.position=g.ROOM+Vector3(-3,0,2.8)
	await record(4)
	press("use")
	await record(5)
	press("stop98_25")
	g.player.position=g.ROOM+Vector3(0,.9,-5.6)
	await record(3)
	press("use")
	await record(17)
	g.life.tick(6.3)
	await record(15)
	g.life.finish()
	g.outside()
	g.travel(0)
	g.hud.command("drink")
	await record(10)
	g.life.tick(2.52)
	await record(27)
	g.life.finish()
	g.switch("pause")
	g.sound.finish_audio()
	print("CAPTURED ",frame)
	get_tree().quit()
