extends Node
var g
var frame:=0
func record(n:int):
	for i in n:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../take2/%04d.png"%frame))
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
	g.begin(false)
	g.complete_load()
	g.quality_mode(0)
	g.clock=15.7
	g.weather=0
	g.lighting()
	g.respawn(Vector3(-5.1,0,-12.))
	g.player.yaw=0.
	g.player.pitch=-.19
	g.player.sprint=true
	for i in 4:await get_tree().process_frame
	await record(14)
	g.player.sprint=false
	press("fist97")
	await record(9)
	press("pulse97")
	await record(7)
	g.select_car(2)
	g.hud.keys["gas"]=true
	await record(28)
	g.hud.keys.clear()
	g.player.dismount(true)
	g.launch("goal",true)
	g.hud.stick=Vector2.RIGHT
	await record(12)
	press("pass_ball")
	await record(16)
	g.hud.stick=Vector2.ZERO
	press("shoot_ball")
	await record(16)
	g.switch("play")
	g.launch("bat",true)
	await record(30)
	press("bat_hit")
	await record(16)
	g.switch("play")
	g.travel(0)
	g.hud.command("drink")
	await record(12)
	g.life.tick(2.4)
	await record(35)
	g.life.finish()
	g.switch("pause")
	g.sound.finish_audio()
	print("CAPTURED ",frame)
	get_tree().quit()
