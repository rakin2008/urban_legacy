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
	g.free_play()
	g.clock=12.1
	g.travel(1);g.enter(1)
	var ai=g.campus.activity_ai
	ai.init(g,g.campus)
	var p:Dictionary=ai.people[0]
	p.action="social";p.place=1;p.floor=0;p.arrive=ai.now()-1.;p.until=ai.now()+120.;p.hunger=20.;p.fatigue=10.
	ai.last_time=ai.now()
	ai.refresh_visible()
	check(ai.actors.has(0),"resident loaded in real college")
	if not ai.actors.has(0):
		get_tree().quit(1);return
	var actor=ai.actors[0]
	g.player.position=actor.global_position+Vector3(.35,0,0)
	ai.begin_chat(0)
	check(g.mode=="campus_chat18","proximity opens conversation")
	ai.command("chat_invite")
	check(not ai.active_plan(),"invitation needs trust")
	ai.command("chat_how")
	check(p.trust==1 and ai.can_offer(0),"familiar available student offers study")
	p.action="class"
	check(not ai.can_offer(0),"busy class refuses invitation")
	p.action="social"
	var before:Vector3=actor.position
	g.hud.command("chat_invite")
	check(ai.active_plan() and ai.study_plan.student==0 and g.mode=="play","accepted separate study appointment")
	check(ai.actors[0]==actor and actor.position==before,"same-room NPC walks from actual position")
	check(not ai.study_ready(),"cannot start meetup before arriving")
	check(g.plus.val("campus_study_plan_i",{}).get("student",-1)==0,"appointment persisted")
	var original_plan:Dictionary=ai.study_plan.duplicate(true)
	ai.study_plan.clear()
	ai.init(g,g.campus)
	check(ai.study_plan==original_plan,"appointment restored on load")
	p=ai.people[0]
	for i in 700:
		ai.tick(1./30.)
		if ai.actor_paths.get(0,[]).is_empty():break
	check(ai.actor_paths.get(0,[]).is_empty() and actor.position.distance_to(Vector3(4.3,0,-3.8))<.2,"resident physically walks to real college library")
	check(actor.read_book and ai.actor_props[0].visible,"study animation with book")
	g.player.position=g.ROOM+Vector3(5.8,0,-4.09)
	check(ai.study_ready() and g.action_label()=="LIBRARY","library action prioritized when partner ready")
	g.interact()
	check(g.mode=="city10" and g.plus.page=="library","real library menu")
	var skill:int=g.life.state.skill
	g.plus.command("u_subject0")
	check(g.mode=="scene94" and not ai.study_run.is_empty() and g.player.hero.read_book,"actual shared study animation starts")
	g.life.tick(.8);g.life.finish()
	check(g.mode=="play" and ai.active_plan() and g.life.state.skill==skill and int(p.get("group_studies",0))==0,"cancelled study no normal or group reward")
	g.interact();g.plus.command("u_subject0")
	g.life.tick(6.2)
	check(int(p.get("group_studies",0))==1 and not ai.active_plan(),"full study completes invitation")
	check(g.life.state.skill>skill and g.plus.val("campus_group_study_0")==1,"skill and persistent completion")
	check(not ai.can_offer(0),"same day repeat blocked")
	g.life.finish()
	check(g.plus.val("campus_group_study_0")==1,"duplicate reward prevented")
	# Expiration clears the record without reward.
	ai.study_plan=original_plan.duplicate(true)
	ai.study_plan.until=ai.now()-1.
	ai.advance_to(ai.now())
	check(ai.study_plan.is_empty() and g.plus.val("campus_study_plan_i",{}).is_empty(),"expired plan clears saved state")
	g.switch("pause")
	g.sound.finish_audio()
	g.set_physics_process(false)
	print("GROUP STUDY I failures=",failures)
	get_tree().quit(1 if failures else 0)
