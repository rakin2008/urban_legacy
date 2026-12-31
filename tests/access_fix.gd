extends Node
const DB=preload("res://scripts/story_manager.gd")
var g
var failures:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func frames():
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().process_frame
func tap(id:String):
	await frames()
	if not g.hud.pieces.has(id):
		check(false,"missing touch control "+id)
		return
	var p:Vector2=g.hud.pieces[id].get_center()
	g.hud.press(0,p)
	g.hud.release(0)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await frames()
	g.free_play()
	g.caller=-1
	g.set_physics_process(false)
	for id in DB.ROOMS:
		g.clock=12.
		g.travel(id)
		await frames()
		var pt:Vector3=g.player.position
		print("APPROACH ",id," ",pt," anchor ",DB.SPOTS[id]," clear=",g.player.free_spot(pt)," action=",g.action_label()," access=",g.physical_access())
		check(g.action_label()=="ENTER","building prompt "+str(id))
		await tap("use")
		check(g.indoor==id and g.mode=="play","one touch enters room "+str(id))
		if g.indoor!=id:continue
		g.player.position=g.ROOM+Vector3(0,0,8.3)
		check(g.action_label()=="EXIT","door prompt "+str(id))
		await tap("use")
		if g.mode=="loading":g.complete_load()
		if g.mode=="cinema98":g.film.cleanup();g.switch("play")
		check(g.indoor<0,"one touch exits room "+str(id))
		check(g.player.position.distance_to(pt)<.2,"return to exterior "+str(id))
	g.travel(1)
	g.clock=2.
	await tap("use")
	check(g.indoor<0 and g.mode=="play","closed venue does not enter")
	g.clock=12.
	g.travel(1)
	g.respawn(Vector3(-50,0,-13.3))
	await frames()
	check(g.action_label()=="ENTER","college gate prompt wins over nearby teacher")
	await tap("use")
	check(g.indoor==1,"college gate touch enters college")
	if g.indoor>=0:g.outside()
	g.travel(-1)
	await frames()
	var car=g.vehicles[0]
	for pos in [Vector3(-float(car.spec[2])*.5-.72,0,car.seat98().z),Vector3(float(car.spec[2])*.5+.92,0,car.seat98().z),Vector3(0,0,-float(car.spec[3])*.5-.94),Vector3(0,0,float(car.spec[3])*.5+.94)]:
		car.speed=0.
		g.respawn(car.to_global(pos))
		await frames()
		print("CAR ",pos," position ",g.player.position," clear ",g.player.free_spot(g.player.position)," path ",g.player.boarding_path(car))
		check(g.action_label()=="DRIVE","parked vehicle prompt "+str(pos))
		await tap("use")
		check(g.mode=="vehicle_g" and g.player.ride==car,"parked vehicle touch "+str(pos))
		if g.mode!="vehicle_g":continue
		for i in 180:
			if g.mode!="vehicle_g":break
			g.player.entry_g.tick(.05)
		check(g.mode=="play" and g.player.ride==car,"entry animation completed "+str(pos))
		await tap("exit")
		if g.mode=="vehicle_g":g.hud.command("vehicle_g_done")
		check(g.player.ride==null,"vehicle exit "+str(pos))
	g.respawn(car.approach_g())
	car.speed=4.
	check(g.player.parked_access()!=car,"moving player vehicle is not a parked access target")
	car.speed=0.
	# A real solid obstacle beside the driver door must prevent walking through it.
	var blocker:=StaticBody3D.new()
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(1.12,2.2,1.12)
	shape.shape=box
	blocker.add_child(shape)
	g.add_child(blocker)
	blocker.position=car.approach_g()+Vector3.UP
	g.respawn(car.to_global(Vector3(float(car.spec[2])*.5+1.1,0,car.seat98().z)))
	await frames()
	check(g.player.boarding_path(car).is_empty(),"blocked door walk path rejected")
	await tap("use")
	check(g.player.ride==null and g.mode=="play","no mount through blocked doorway")
	blocker.free()
	g.travel(5)
	await frames()
	var use:Vector2=g.hud.pieces["use"].get_center()
	var jump:Rect2=g.hud.pieces["jump"]
	g.hud.pieces["jump"]=Rect2(use-Vector2(5,0)-jump.size*.5,jump.size)
	g.hud.button_places["jump"]=use-Vector2(5,0)
	g.hud.press(0,use)
	g.hud.release(0)
	check(g.indoor==5,"USE center wins even with overlapping jump control")
	g.sound.finish_audio()
	print("ACCESS FIX failures=",failures)
	get_tree().quit(1 if failures else 0)
