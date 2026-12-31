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
	g.begin(false)
	g.complete_load()
	var h=g.hud
	var l=g.local98
	var c=g.cases
	g.inventory.clear()
	g.coins=3200
	var old_index:int=g.index
	var old_phase:int=g.phase
	for i in 2:
		g.caller=1
		g.call_state="incoming"
		g.call_tick=0.
		await tap("answercall")
		check(g.mode=="call" and not g.tracking(),"incoming opens call only")
		await tap("reply_yes")
		check(g.social_target==g.goal_id() and g.objective()==g.SPOTS[g.social_target],"map follows contact")
		if i==1:check(g.social_target!=1,"new destination after completed call")
		await tap("call_go")
		await tap("use")
		check(not g.tracking() and g.index==old_index and g.phase==old_phase,"no story jump")
	g.clock=10.
	g.travel(22)
	g.enter(22)
	await tap("visit")
	await tap("shop98")
	await tap("gear98_bat")
	await tap("gear98_ball")
	await tap("wear98_4")
	var cash:int=g.coins
	await tap("wear98_4")
	check(g.kit==4 and g.inventory.has("bat") and g.inventory.has("ball") and g.coins==cash,"own gear and wear again for free")
	await tap("resume")
	g.outside()
	g.travel(7)
	g.enter(7)
	for hour in [8.,13.,19.]:
		g.clock=hour
		g.life.state.food=45
		await tap("visit")
		await tap("meal98")
		check(g.life.state.food==100,"family food "+str(hour))
	g.outside()
	g.travel(14)
	g.respawn(Vector3(2439,0,-118.7))
	check(g.life.bench() and (-g.player.hero.global_basis.z).z<-.9,"bench faces lake")
	g.life.stand()
	g.launch("fish",true)
	for j in 2:
		h.sports.delivery=5.4
		await tap("fish_hit")
		check(h.sports.cast_age>0 and h.sports.catch_name!="","species visible before next cast")
		h.sports.cast_age=.01
		h.sports.tick(.03,"fish")
	check(g.mode=="play","reel two fish")
	g.travel(0)
	h.command("drink")
	g.life.tick(2.)
	check(is_instance_valid(l.server) and not g.player.hero.cup.visible,"tea carried to table")
	g.life.tick(2.6)
	g.life.tick(.08)
	check(g.player.hero.cup.visible and l.called,"served tea")
	g.life.finish()
	check(not g.player.hero.cup.visible and g.stage==null,"return cup")
	g.travel(6)
	l.greeting_cd=0.
	l.tick(.1)
	check(l.previous==1 and l.greeting.visible and l.goodbye>g.elapsed,"ALIF calls RAN")
	g.travel(20)
	for id in [24,25,26,21,20]:
		g.enter(g.place)
		var start:int=g.coins
		g.player.position=g.ROOM+Vector3(-3,0,2.8)
		await tap("use")
		await tap("stop98_"+str(id))
		check(g.ticket97() and l.destination()==id and g.coins==start-30,"ticket to "+str(id))
		g.player.position=g.ROOM+Vector3(0,.9,-5.6)
		await tap("use")
		g.life.tick(7.)
		g.life.finish()
		check(g.indoor==id and g.life.guests.size()==4,"station arrival "+str(id))
		g.outside()
		g.travel(id)
	g.travel(12)
	g.launch("goal",true)
	h.stick=Vector2.UP
	h.sports.tick(.016,"goal")
	h.stick=Vector2.ZERO
	await tap("shoot_ball")
	for i in 16:h.sports.tick(.05,"goal")
	check(h.sports.goals==1,"goal via real shoot button")
	g.switch("play")
	g.travel(0)
	await tap("files98")
	await tap("case98_0")
	check(c.active(),"start case")
	for case_id in 6:
		if case_id>0:c.begin(case_id)
		for part in c.DATA[case_id].size():
			g.travel(c.row()[0])
			g.player.position=c.point+Vector3.BACK
			var kind:String=c.row()[1]
			if kind=="duel":
				for k in 8:
					if c.progress()!=part:break
					g.cooldown97=0.
					c.strike_cd=0.
					c.wait=.4
					g.action97(false)
			else:
				g.interact()
				if kind in ["sport","bat"]:
					check(g.mode=="task" and h.sports.players97.size()==4,"case opens 3D match")
					g.win()
		check(g.inventory.get("solved98",0)==case_id+1,"case "+str(case_id+1)+" payout")
	g.travel(0)
	var car=g.vehicles[0]
	car.position=Vector3(5,0,50.-car.spec[3]*.301)
	car.rotation=Vector3.ZERO
	car.suspension(.03)
	check(car.heave>0.,"axle responds to hump")
	check(g.city.grass.instance_count==160,"instanced foliage")
	g.switch("pause")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
