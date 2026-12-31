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
	g.save_enabled=false
	g.inventory.clear()
	g.begin(false)
	g.complete_load()
	var h=g.hud
	var l=g.life
	for id in [20,21]:
		g.travel(id)
		g.enter(id)
		var cash:int=g.coins
		var passenger=l.guests[1]
		h.command("use")
		check(g.mode=="play" and g.coins==cash,"no remote purchase")
		g.player.position=g.ROOM+Vector3(-3,0,2.8)
		h.command("use")
		check(g.mode=="ticket98" and g.coins==cash,"counter dialogue before fare")
		g.local98.buy(41-id)
		h.command("use")
		h.command("use")
		check(g.ticket97() and g.coins==cash-30,"one fare only")
		g.player.position=g.ROOM+Vector3(0,0,3)
		h.stick=Vector2.UP
		for j in 185:await get_tree().physics_frame
		h.stick=Vector2.ZERO
		check(g.rail97()=="BOARD" and g.player.position.y>.85,"walk up six stairs")
		if g.rail97()!="BOARD":print(g.player.position);g.player.position=g.ROOM+Vector3(0,.9,-5.6)
		h.command("use")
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
	g.travel(12)
	check(g.inventory.get("signal97",0)==1,"secret unlocked")
	for i in 3:
		g.player.position=g.targets97[i].position+Vector3.BACK
		g.cooldown97=0
		h.command("pulse97" if i==0 else "fist97")
	check(g.inventory.get("signal97",0)==4,"targets cleared")
	for kind in ["goal","bat"]:
		g.launch(kind,true)
		await frames()
		check(h.sports.pitch97!=null and h.sports.players97.size()==4,kind+" 3D")
		h.sports.render97(.02)
		if kind=="goal":
			var before=g.coins
			h.sports.goals=1
			h.sports.owned=false
			h.sports.ball=Vector2(.995,.36)
			h.sports.tick(.01,"goal")
			check(g.coins==before+320,"secret payout")
		else:
			h.sports.delivery=.85
			h.sports.cricket_hit()
			check(h.sports.runs==6,"six")
			g.switch("play")
		check(h.sports.pitch97==null,"cleanup")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	g.queue_free()
	await frames()
	print("FAILURES ",fails)
	# Let the audio thread release pending playback in fixed-tick tests.
	OS.delay_msec(150)
	get_tree().quit(fails)
