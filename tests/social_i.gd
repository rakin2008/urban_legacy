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
	g.clock=12.
	g.caller=-1
	var ai=g.traffic.residents
	var p:Vector3=g.city.layout.world(Vector2(1050,1950))
	g.respawn(p)
	g.traffic.reset_at(p)
	ai.refresh(p,true)
	ai.step(.016,p,[])
	var key:=""
	for k in ai.slots:
		if ai.pool[ai.slots[k]].visible:key=k;break
	check(key!="","resident available in real model pool")
	if key=="":
		get_tree().quit(1);return
	var actor=ai.pool[ai.slots[key]]
	g.player.position=actor.position+Vector3(.4,0,0)
	ai.begin_chat(key)
	check(g.mode=="street_chat19","nearby resident conversation")
	ai.command("street_day")
	check(ai.memories[key].trust==1,"first reply grants trust")
	ai.command("street_area")
	check(ai.memories[key].trust==1 and ai.memories[key].bond==2 and ai.memories[key].reply_count==2,"same-day spam cannot increase trust")
	ai.command("street_walk")
	check(not ai.active_meetup() and g.mode=="street_chat19","low trust rejects invitation")
	g.life.state.day+=1
	ai.command("street_area")
	check(ai.memories[key].trust==2 and ai.memories[key].bond==3,"next game day earns new trust")
	ai.current[key].activity="work"
	ai.command("street_walk")
	check(not ai.active_meetup(),"busy resident refuses")
	ai.current[key].activity="social"
	var original:Vector3=g.player.position
	ai.command("street_walk")
	check(ai.active_meetup() and ai.meetup.key==key and g.mode=="play","accepted invitation creates real walk activity")
	check(g.player.position.distance_to(original)<.001,"invitation does not teleport player")
	check(ai.current.has(key),"invited resident remains streamed")
	var dest:Vector3=ai.meetup_target(ai.current[key])
	check(dest.distance_to(actor.position)>5.,"meeting location is a separate point")
	check(ai.current[key].target.distance_to(dest)<.01,"resident daily schedule is redirected")
	ai.initialized=false
	ai.meetup.clear()
	ai.memories.clear()
	ai.initialize()
	check(ai.active_meetup() and ai.memories[key].trust==2,"invite and trust persist through saved-state reload")
	# Actual NPC controller walks over successive ticks; no teleport-based completion.
	ai.refresh_timer=-100.
	var before:Vector3=actor.position
	for n in 15:ai.step(.1,original,[])
	check(actor.position.distance_to(before)>.8 and actor.position.distance_to(dest)<before.distance_to(dest),"NPC walks toward meeting point via existing pose controller")
	check(ai.active_meetup() and not ai.memories[key].has("meetup_day"),"being away cannot complete")
	for n in 300:ai.step(.1,original,[])
	check(actor.position.distance_to(dest)<=1.1,"AI reaches the meeting point")
	check(ai.active_meetup(),"NPC arrival alone cannot complete")
	g.player.position=dest+Vector3(.4,0,0)
	ai.step(.1,g.player.position,[])
	check(not ai.active_meetup() and ai.memories[key].meetups==1 and ai.memories[key].trust==3 and ai.memories[key].bond==4,"player joins physically and earns persistent activity completion")
	check(not ai.can_start_meetup(ai.current[key]),"daily completion cap")
	var cfg:=ConfigFile.new()
	check(cfg.load(g.STORE)==OK,"valid saved game")
	var inv:Dictionary=cfg.get_value("game","inventory9",{})
	check(inv.get("ul10_street_ai19_memory",{}).get(key,{}).get("meetups",0)==1,"completed meetup saved")
	g.life.state.day+=1
	ai.current[key].trust=3
	ai.current[key].activity="social"
	var near_position:Vector3=g.player.position
	g.player.position+=Vector3(40,0,0)
	check(not ai.start_meetup(ai.current[key]),"remote invitation cannot start local walk")
	g.player.position=near_position
	check(ai.start_meetup(ai.current[key]),"new day enables new meetup")
	ai.cancel_meetup()
	check(not ai.active_meetup() and g.plus.val("street_meetup_i",{}).is_empty(),"cancel clears saved plan")
	ai.current[key].activity="social"
	check(ai.start_meetup(ai.current[key]),"new invite after cancellation")
	g.life.state.day+=1
	ai.resolve_meetup(g.player.position)
	check(ai.meetup.is_empty(),"expired meetup cleaned")
	var campus=g.campus.activity_ai
	if campus.people.is_empty():campus.init(g,g.campus)
	campus.talk_id=0
	var row:Dictionary=campus.people[0]
	var old:int=row.bond
	var old_trust:int=row.get("trust",row.bond)
	campus.command("chat_how")
	campus.command("chat_study")
	check(row.bond==old+2 and row.trust==old_trust+1 and row.last_reply=="chat_study","campus dialogue memory and daily trust cap")
	g.switch("pause")
	g.sound.finish_audio()
	g.set_physics_process(false)
	print("SOCIAL I failures=",failures)
	get_tree().quit(1 if failures else 0)
