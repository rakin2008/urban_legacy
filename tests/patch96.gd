extends Node
var fails:=0
var g
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func frames():
	await get_tree().process_frame
	await get_tree().process_frame
func _ready():
	var scene=preload("res://scenes/Main.tscn")
	g=scene.instantiate()
	add_child(g)
	await frames()
	g.begin(false)
	g.complete_load();g.film.finish()
	var h=g.hud
	var l=g.life
	for id in [20,21]:
		g.travel(id)
		g.enter(id)
		var cash:int=g.coins
		var passenger=l.guests[1]
		g.player.position=g.ROOM+Vector3(-3,0,2.8)
		h.command("metro")
		g.local98.buy(41-id)
		g.player.position=g.ROOM+Vector3(0,.9,-5.6)
		h.command("metro")
		check(passenger.get_parent()==l.cabin and passenger.position.x>2. and not passenger.seated,"passenger on platform")
		l.tick(1.3)
		check(passenger.position.x<1.65 and not passenger.seated,"crosses open door")
		l.tick(5.)
		check(passenger.seated and l.cast.back().seated,"passenger and player sit")
		l.tick(l.arrival10+.4-l.time) # wait until 0.4 s after the last stop
		check(l.cabin.position==l.station_point(41-id),"arrival")
		l.tick(5.65)
		check(passenger.position.x>3 and not passenger.seated,"leaves train")
		l.tick(.2)
		check(g.indoor==41-id and g.coins==cash-30,"terminal and fare")
		g.outside()
	g.travel(-2)
	g.update_civic(.1)
	var start:Vector3=g.patrols[1].position
	g.elapsed+=1
	g.update_civic(.1)
	check(g.officer.visible and g.patrols[1].visible and start.distance_to(g.patrols[1].position)>1.,"street patrol and traffic")
	for pair in [[3,Vector3(-68,0,79.5)],[2,Vector3(60,0,-11)],[14,Vector3(2439,0,-118)]]:
		g.travel(pair[0])
		g.respawn(pair[1]+Vector3.BACK)
		check(l.bench(false) and g.action_label()=="USE","USE at "+str(pair[0]))
		h.command("use")
		check(g.player.hero.seated and g.action_label()=="STAND","seat")
		h.command("use")
		check(not g.player.hero.seated,"stand")
	g.choose(0)
	g.complete_load();g.film.finish()
	g.call_pal(1)
	g.tick_call(3.)
	h.command("reply_yes")
	await frames()
	check(h.pieces.has("call_go") and not g.story and g.friends.has(1),"accept from story")
	h.command("call_go")
	var coins:int=g.coins
	check(g.nearby_task() and g.action_label()=="GIVE","delivery destination")
	h.command("use")
	check(not g.tracking() and g.coins==coins+95,"delivery reward")
	g.call_pal(4)
	g.tick_call(3.)
	h.command("reply_yes")
	h.command("call_go")
	check(g.mode=="camera" and g.place==14 and g.camera_subject!=null,"Hyper at lake")
	g.camera_progress=6.
	g.finish_recording()
	check(not g.tracking() and g.coins==coins+225,"video reward")
	g.open_phone()
	await frames()
	check(h.pieces.has("fb") and h.pieces.has("ig"),"phone apps")
	h.command("fb")
	await frames()
	h.command("l_net_status")
	h.command("l_net_like")
	check(l.state.fb.size()==1 and l.state.fb[0].liked,"status like")
	h.command("l_net_back")
	h.command("ig")
	await frames()
	h.command("l_net_photo")
	check(l.state.ig.is_empty() and l.tip!="","photo guard")
	g.gallery_count=1
	var img=Image.create(64,36,false,Image.FORMAT_RGB8)
	img.save_png("user://photo_1.png")
	h.command("l_net_photo")
	await frames()
	check(l.state.ig.size()==1 and h.gallery_cache.has(1),"gallery photo")
	g.save()
	g.sound.finish_audio()
	g.free()
	await frames()
	g=scene.instantiate()
	add_child(g)
	check(g.life.state.ig.size()==1 and g.life.state.fb[0].liked,"feeds saved")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	get_tree().quit(fails)
