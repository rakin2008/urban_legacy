extends Node
var g
var fails:=0
func tap(k:String):
	await get_tree().process_frame
	await get_tree().process_frame
	if not g.hud.pieces.has(k):
		print("FAIL missing ",k)
		fails+=1
		return
	var p:Vector2=g.hud.pieces[k].get_center()
	g.hud.press(0,p)
	g.hud.release(0)
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.coins=1200
	await tap("services10")
	await tap("u_cars")
	await tap("u_next")
	await tap("u_next")
	await tap("u_buy")
	check(g.player.ride!=null and g.picked==4 and g.coins==1034,"showroom")
	await tap("services10")
	await tap("u_garage")
	g.vehicles[0].hp=44
	await tap("u_fix")
	await tap("u_paint")
	await tap("u_tune")
	check(g.vehicles[0].tuned and g.vehicles[0].hp==100 and g.coins==864 and g.plus.val("color4")==1,"repair paint tune")
	await tap("close")
	await tap("u_flat")
	await tap("u_deed")
	check(g.indoor==6 and g.coins==564,"apartment")
	g.travel(5)
	g.enter(5)
	g.coins=6000
	g.player.position=g.ROOM+Vector3(-5,0,-4.2)
	await tap("services10")
	await tap("u_hostel")
	await tap("u_rent")
	g.player.position=g.ROOM+g.campus.PANEL
	g.interact()
	await tap("lift14_5")
	for i in 600:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	check(g.indoor==5 and g.plus.val("floor")==5,"hostel floor six")
	g.player.position=g.ROOM+Vector3(-5,21,-2)
	await tap("services10")
	await tap("u_hostel")
	await tap("u_library")
	await tap("u_subject0")
	g.life.tick(6.1)
	check(g.life.state.skill==2,"read in library")
	g.plus.arrest()
	await tap("u_hear")
	await tap("u_serve")
	check(g.player.identity==1 and g.plus.days()==7,"automatic switch")
	g.plus.open("friends")
	for j in 7:await tap("u_pass")
	await tap("u_switch")
	check(not g.plus.locked() and g.player.identity==0,"release")
	g.plus.arrest()
	await tap("u_hear")
	await tap("u_bail")
	check(g.mode=="play" and not g.civic_case,"bail")
	g.plus.checkin()
	await tap("u_care")
	check(g.player.health==100 and not g.plus.val("sick"),"clinic")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",fails)
	g.sound.finish_audio()
	# Let the audio thread release pending playback in fixed-tick tests.
	OS.delay_msec(150)
	get_tree().quit(fails)
