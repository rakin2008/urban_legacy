extends Node
var g
var failures:=0
func check(ok:bool, label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func start(id:int):
	if g.indoor>=0:
		g.campus.current=0;g.campus.travelling=false;g.outside()
	g.jobs.cancel()
	g.player.dismount(true)
	g.caller=-1;g.story=false;g.phase=0
	g.switch("play")
	g.player.hero.seated=false;g.player.hero.lying=false
	g.set_player_identity(id)
	g.character_f.elapsed+=120.
	check(g.character_f.abilities.activate(g.character_f.seconds()),"activate "+str(id))
func enter(id:int):
	g.clock=12.
	g.travel(id);g.enter(id)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.coins=15000
	start(0)
	g.launch("memory",true)
	check(is_equal_approx(g.hud.memory_interval(),1.),"Focus slower memory display")
	g.switch("play")
	start(1)
	enter(5)
	g.campus.current=2
	g.player.position=g.ROOM+g.campus.TASK_POINT+Vector3.UP*2*g.campus.HEIGHT
	g.plus.put("floor_task_1",{"floor":2,"day":g.life.state.day,"person":1})
	var cash:int=g.coins
	g.plus.complete_floor_activity()
	check(g.coins==cash+140,"Team support bonus on completed floor task")
	start(2)
	var knowledge:int=g.life.state.skill
	g.life.scene("Study",1.0)
	g.life.tick(1.1)
	check(g.life.state.skill==knowledge+2,"Knowledge extra study point")
	for id in [3,4]:
		start(id)
		g.jobs.begin(g,0 if id==3 else 5)
		g.jobs.leg=g.jobs.ROUTES[g.jobs.id][7].size()-1
		g.player.position=g.jobs.goal()
		g.player.ride.speed=0.
		cash=g.coins
		var expected:int=g.jobs.ROUTES[g.jobs.id][6]+35+(25 if id==3 else 20)
		g.jobs.tick(.1)
		check(g.coins==cash+expected,"Completed route reward "+str(id))
	start(5)
	g.gallery_count=1
	g.life.command("post")
	check(g.plus.val("creative_points_5")==5,"Creativity bonus on new photo post")
	start(6)
	g.vehicles[0].hp=40
	g.plus.open("garage")
	cash=g.coins
	g.plus.command("u_fix")
	check(g.coins==cash-35 and g.vehicles[0].hp==100,"Repair discount at garage")
	start(7)
	enter(5)
	g.campus.current=4
	g.player.position=g.ROOM+g.campus.REC_POINT+Vector3.UP*4*g.campus.HEIGHT
	g.recreation.open(g)
	g.recreation.start("tennis")
	g.recreation.difficulty=2
	g.recreation.lane=g.recreation.ball_lane
	g.recreation.phase=.78
	g.recreation.hit()
	check(g.recreation.returned,"Sports wider return window")
	g.recreation.close()
	start(8)
	enter(5)
	g.campus.current=4
	g.player.position=g.ROOM+g.campus.REC_POINT+Vector3.UP*4*g.campus.HEIGHT
	g.recreation.open(g)
	g.recreation.start("chess")
	g.recreation.selected=52
	check(g.recreation.f_hint(44) and not g.recreation.f_hint(0),"Gaming shows legal destinations only")
	g.recreation.close()
	start(9)
	g.launch("beat",true)
	g.hud.task_t=.59/.86
	g.hud.score=0
	g.hud.attempt(0)
	check(g.hud.score==1,"Rhythm widened success window")
	g.switch("play")
	start(10)
	knowledge=g.life.state.skill
	g.life.scene("Study",1.)
	g.life.tick(1.1)
	check(g.life.state.skill==knowledge+2,"Study adds extra point")
	start(11)
	var ai=g.traffic.residents
	var route:Dictionary=ai.make_route(Vector2i(10,19),0)
	ai.talk_key=route.key
	ai.current[route.key]={"role":"Artist","activity":"walk","zone":0,"bond":0}
	ai.command("street_day")
	check(ai.memories[route.key].bond==2,"Social first conversation bonus")
	ai.command("street_area")
	check(ai.memories[route.key].bond==3,"Social bonus not repeated on same day")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",failures)
	OS.delay_msec(150)
	get_tree().quit(failures)
