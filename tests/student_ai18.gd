extends Node
var g
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	var ai=g.campus.activity_ai
	ai.init(g,g.campus)
	check(ai.people.size()==8,"eight independent campus records")
	var p:Dictionary=ai.people[0]
	p.hunger=99.;p.fatigue=10.;p.until=0.
	g.clock=10.
	ai.last_time=ai.now()-10.
	ai.advance_to(ai.now())
	check(p.action=="meal" and p.floor==1,"hunger chooses dining floor")
	var previous:float=p.hunger
	g.clock=10.5
	ai.background_tick(g,1.1)
	check(float(p.hunger)<previous,"offscreen meal reduces hunger")
	var q:Dictionary=ai.people[1]
	q.hunger=0.;q.fatigue=99.;q.until=0.
	ai.advance_to(ai.now())
	check(q.action=="rest" and q.floor==q.home,"fatigue chooses home floor")
	check(ai.choose({"hunger":0.,"fatigue":0.,"study":99.,"social":0.,"fitness":0.,"id":2,"minutes":0.},18.)=="study","knowledge need selects study")
	check(ai.choose({"hunger":0.,"fatigue":0.,"study":0.,"social":95.,"fitness":0.,"id":2,"minutes":0.},18.)=="social","social need selects friends")
	check(ai.choose({"hunger":0.,"fatigue":0.,"study":0.,"social":0.,"fitness":95.,"id":2,"minutes":0.},18.)=="exercise","activity need selects roof")
	g.travel(5);g.enter(5)
	g.coins=5000
	g.player.position=g.ROOM+Vector3(-5,0,-4.2)
	g.plus.open("hostel");g.plus.command("u_rent")
	g.player.position=g.ROOM+g.campus.PANEL
	check(g.campus.request(1),"lift to dining")
	for i in 600:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	# Make a deterministic arrived resident, while preserving the same production route.
	p.action="meal";p.place=5;p.floor=1;p.arrive=ai.now()-1.;p.until=ai.now()+50.
	ai.refresh_visible()
	check(ai.actors.has(0),"visible resident spawned in actual dining floor")
	if ai.actors.has(0):
		var n=ai.actors[0]
		for i in 180:ai.tick(1./60.)
		check(n.seated and is_instance_valid(ai.actor_props[0]) and ai.actor_props[0].visible,"seated eating animation with prop")
		g.player.position=n.global_position+Vector3(.65,0,0)
		var old_bond:int=p.bond
		ai.begin_chat(0)
		check(g.mode=="campus_chat18","friendly talk interaction")
		ai.command("chat_how")
		check(p.bond==old_bond+1,"player response changes relationship")
		ai.command("close")
		check(g.mode=="play","return to floor")
	g.save()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.STORE)==OK,"save valid")
	var saved:Dictionary=cfg.get_value("game","inventory9",{})
	check(saved.get("ul10_campus_ai18_people",[]).size()==8,"individual lifestyle state persisted")
	g.switch("pause");g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
