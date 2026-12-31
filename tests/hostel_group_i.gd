extends Node
var g
var failures:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play();g.clock=12.;g.coins=5500
	g.travel(5);g.enter(5)
	g.player.position=g.ROOM+Vector3(-5,0,-4.2)
	g.plus.open("hostel");g.plus.command("u_rent")
	check(g.plus.val("hostel"),"actual hostel membership")
	var ai=g.campus.activity_ai
	ai.init(g,g.campus)
	var p:Dictionary=ai.people[0]
	p.action="social";p.place=5;p.floor=0;p.arrive=ai.now()-1.;p.until=ai.now()+120.;p.hunger=20.;p.fatigue=10.;p["trust"]=2
	ai.last_time=ai.now()
	ai.refresh_visible()
	check(ai.actors.has(0),"actual hostel resident")
	if not ai.actors.has(0):get_tree().quit(1);return
	var actor=ai.actors[0]
	g.player.position=actor.global_position+Vector3(.35,0,0)
	ai.begin_chat(0);ai.command("chat_invite")
	check(ai.active_plan() and ai.study_plan.place==5 and ai.study_plan.floor==5,"invite targets sixth-floor library")
	check(p.arrive>ai.now() and not ai.study_ready(),"NPC must travel between floors")
	check(not ai.study_ready(),"wrong floor cannot start")
	g.player.position=g.ROOM+g.campus.PANEL
	check(g.campus.request(5),"use real lift")
	for i in 700:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	check(g.campus.current==5 and not g.campus.travelling,"actual lift reaches library")
	g.clock+=.2
	ai.advance_to(ai.now());ai.refresh_visible()
	check(ai.actors.has(0),"student arrives on correct floor after simulated travel")
	for i in 1000:
		ai.tick(1./30.)
		if ai.actor_paths.get(0,[]).is_empty():break
	check(ai.actors.has(0) and ai.actor_paths.get(0,[]).is_empty(),"resident walks to library meetup")
	g.player.position=g.ROOM+Vector3(-5,21,-2)
	check(ai.study_ready(),"physical meeting ready")
	g.set_player_identity(1)
	check(not ai.study_ready(),"other playable character cannot claim this appointment")
	g.set_player_identity(0)
	check(ai.study_ready(),"owner can claim")
	g.interact();g.plus.command("u_subject0");g.life.tick(6.1)
	check(g.plus.val("campus_group_study_0")==1 and not ai.active_plan(),"hostel group study completed")
	g.switch("pause");g.set_physics_process(false);g.sound.finish_audio()
	print("HOSTEL GROUP I failures=",failures)
	get_tree().quit(1 if failures else 0)
