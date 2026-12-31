extends Node
var g
var failures:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func tap(k:String):
	await get_tree().process_frame
	await get_tree().process_frame
	if not g.hud.pieces.has(k):check(false,"HUD missing "+k);return
	var v:Vector2=g.hud.pieces[k].get_center()
	g.hud.press(0,v)
	g.hud.release(0)
func _ready():
	var main=preload("res://scenes/Main.tscn")
	g=main.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.clock=12.
	g.caller=-1
	var f=g.character_f
	check(f.roster.roster().size()==12,"12 roster records")
	await tap("characters_f")
	check(g.mode=="character_f","original touch routing opens F menu")
	await tap("f_next")
	check(f.page==1,"second roster page")
	await tap("f_select_11")
	check(g.mode=="play" and g.player.identity==11 and g.player.hero.style==11,"actual character mesh changed")
	var patterns:Dictionary={}
	for id in 12:
		check(f.roster.select_character(id) and g.player.identity==id and g.player.hero.style==id,"playable "+str(id))
		patterns[g.player.hero.rig.mat.get_shader_parameter("garment_pattern")]=true
		f.elapsed=100.+id*100.
		var now:int=f.seconds()
		check(f.abilities.activate(now),"ability activation "+str(id))
		check(f.abilities.reward_multiplier(f.roster.ABILITIES[id],now)>1.15,"matching reward channel "+str(id))
		check(is_equal_approx(f.abilities.reward_multiplier("invalid",now),1.),"other channel unchanged "+str(id))
		check(f.finish_activity(f.roster.ABILITIES[id],"test_"+str(id),20) and f.skills.xp(id)>20,"earning boosted XP "+str(id))
		check(not f.finish_activity(f.roster.ABILITIES[id],"test_"+str(id),20),"duplicate reward rejected "+str(id))
		check(not f.abilities.activate(now+1),"cooldown blocked "+str(id))
		check(f.abilities.seconds_left(now+20)==0 and f.roster.remaining(id,now+20)==70,"expiration and remaining cooldown "+str(id))
	check(patterns.size()==6,"six original garment patterns across playable roster")
	check(not f.roster.select_character(-1) and not f.roster.select_character(12),"invalid ids blocked")
	g.story=true
	check(not f.roster.select_character(0) and not f.abilities.activate(f.seconds()),"story locks")
	g.story=false
	g.travel(1);g.enter(1)
	check(not f.roster.select_character(0),"indoor selection locked")
	g.outside()
	g.player.mount(g.vehicles[0])
	check(not f.roster.select_character(0),"ride selection locked")
	g.player.dismount(true)
	g.jobs.begin(g,0)
	check(not f.roster.select_character(0),"job selection locked")
	g.jobs.cancel()
	g.player.dismount(true)
	g.caller=-1
	g.switch("play")
	check(f.roster.select_character(0),"switch available again")
	f.elapsed=2200.
	g.clock=23.99
	g.life.advance(.05)
	f.tick(1.0)
	check(f.seconds()>=2201,"monotonic across midnight")
	var xp:int=f.skills.xp(0)
	g.side=true;g.challenge="focus";g.win()
	check(f.skills.xp(0)>xp,"real successful focus practice hook")
	# Test activation from touch interface and persistence of clock / character XP.
	g.caller=-1
	await tap("characters_f")
	await tap("f_activate")
	check(g.mode=="play" and f.abilities.active_id==0,"ability via mobile HUD")
	var ready:int=f.roster.remaining(0,f.seconds())
	var old_clock:int=f.seconds()
	xp=f.skills.xp(0)
	g.save()
	g.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	g=main.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	f=g.character_f
	check(f.seconds()>=old_clock and f.skills.xp(0)==xp,"saved clock and XP restored")
	check(f.roster.remaining(0,f.seconds())>=ready-1 and f.abilities.active_id==-1,"cooldown restored and active boost not restored")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",failures)
	OS.delay_msec(150)
	get_tree().quit(failures)
