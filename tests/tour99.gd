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
	g.coins=650
	var t=g.trip
	var orig:Vector3=g.player.position
	for i in 4:
		await tap("tour99")
		await tap("go99_"+str(i))
		check(g.mode=="journey99" and t.region==i and t.actors.size()==6,"destination "+str(i))
		t.hero.position=t.land.point(-5,24)
		t.tick(.05)
		await tap("talk99")
		var money:int=g.coins
		await tap("buy99_1")
		check(g.coins==money-60,"food purchase "+str(i))
		t.hero.position=t.actors[1].position
		t.tick(.05)
		t.command("talk99")
		t.command("talk99")
		check(t.info.contains("আবার"),"local memory")
		if i==0:
			t.command("fear99")
			check(t.alerted>0 and g.coins==money-30,"reaction")
			for j in 130:t.tick(.05)
			check(g.coins==money-120,"penalty")
			t.hero.position=t.land.point(0,13)
			g.hud.stick=Vector2.UP
			for j in 229:t.tick(.05)
			g.hud.stick=Vector2.ZERO
			check(t.hero.position.z< -32.,"crossed deck")
		if i==2:
			money=g.coins
			for p in t.haul:
				t.hero.position=p
				t.command("pick99")
			check(g.coins==money+85,"tea haul")
		if i==3:
			t.hero.position=t.land.point(0,-15)
			t.tick(.05)
			check(t.hero.swimming,"ocean swimming")
			await tap("surf99")
			g.hud.stick=Vector2.RIGHT
			for j in 160:t.tick(.05)
			g.hud.stick=Vector2.ZERO
			check(t.surf>=3,"surf reward")
			await tap("boat99")
			t.tick(.05)
			check(t.hero.seated and t.water_mode==2,"boat")
		else:
			t.hero.position=t.land.point(0,-32 if i==0 else 14)
			for j in 3500:
				if t.step>=t.land.trail.size():break
				var pos:Vector3=t.hero.position
				var z:float=minf(pos.z-1.2,14.)
				var target:Vector3=t.land.trail[t.step]
				if t.rest:g.hud.stick=Vector2.ZERO
				else:g.hud.stick=Vector2(t.land.path_x(z)-pos.x,-1.2).normalized()
				t.tick(.05)
			g.hud.stick=Vector2.ZERO
			print("TRAIL ",i," ",t.step," ",t.hero.position)
			check(t.step==t.land.trail.size(),"hiked "+str(i))
		t.hero.position=t.land.point(0,22)
		t.water_mode=0
		await tap("storm99")
		check(g.weather==2,"storm")
		await tap("storm99")
		for j in 180:t.tick(.05)
		check(t.level>2 and t.land.water.visible,"flood")
		await tap("shelter99")
		check(t.hero.position.y>t.level,"dry shelter")
		await tap("back99")
		check(g.mode=="play" and g.player.camera.current and orig.distance_to(g.player.position)<.5,"return")
	g.sound.finish_audio()
	g.switch("pause")
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",fails)
	get_tree().quit(fails)
