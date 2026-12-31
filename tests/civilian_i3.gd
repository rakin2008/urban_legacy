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
	g.free_play();g.caller=-1;g.set_physics_process(false)
	var routine=g.life.civilian_i3
	var census=preload("res://scripts/npc_census_i.gd").new()
	for site in routine.ROOMS:
		g.clock=12.1;g.travel(site);g.enter(site)
		g.player.position=g.ROOM+Vector3(0,0,7.)
		g.life.tick(.2)
		var valid:=true
		for j in g.life.guests.size():
			var n=g.life.guests[j]
			valid=valid and n.get_meta("civilian_i3_activity","")!="" and n.get_meta("civilian_i3_key","")=="legacy_%d_%d"%[site,j]
		check(valid and g.life.guests.size()>0,"live scheduled staff in room "+str(site))
		var stats:Dictionary=census.active_snapshot(g)
		check(stats.lifestyle<=stats.visible,"deduplicated actual actor count "+str(site))
		print("VISIBLE CENSUS ",site," ",JSON.stringify(stats))
		g.outside()
	g.clock=12.1;g.travel(7);g.enter(7)
	g.player.position=g.ROOM+Vector3(0,0,7.)
	var parent=g.life.guests[0]
	g.life.tick(.2)
	check(parent.get_meta("civilian_i3_activity")=="meal" and parent.get_meta("civilian_i3_food").visible,"home family meal visible prop")
	g.clock=14.0;g.life.tick(.2)
	check(parent.get_meta("civilian_i3_activity")=="read" and parent.read_book and parent.get_meta("civilian_i3_book").visible,"home family independently reads")
	g.clock=15.0;g.life.tick(.2)
	check(parent.get_meta("civilian_i3_activity")=="chat" and parent.speaking,"home conversation gesture")
	g.outside()
	g.travel(0);g.clock=12.1
	var vendor=g.local98.vendors[0]
	g.player.position=vendor.position+Vector3(0,0,8.)
	g.local98.tick(.2)
	check(vendor.visible and vendor.get_meta("civilian_i3_activity")=="meal" and vendor.get_meta("civilian_i3_food").visible,"outdoor vendor meal routine")
	g.player.position=vendor.position+Vector3(0,0,1.)
	g.local98.tick(.2)
	check(vendor.get_meta("civilian_i3_activity")=="serve","customer proximity prioritizes service")
	var ai=g.traffic.residents
	var cell:=Vector2i(0,0)
	var first:Dictionary={};var second:Dictionary={}
	for x in range(2,12):
		for z in range(2,12):
			var c:=Vector2i(x,z)
			var a:Dictionary=ai.make_route(c,0)
			var b:Dictionary=ai.make_route(c,4)
			if not a.is_empty() and not b.is_empty() and a.zone==0:
				cell=c;first=a;second=b;break
		if not first.is_empty():break
	check(not second.is_empty(),"independent same-sidewalk city residents generated")
	if not first.is_empty():
		g.clock=16.6
		var a:Dictionary=ai.state_at(first,ai.now())
		var b:Dictionary=ai.state_at(second,ai.now())
		check(a.activity=="social" and b.activity=="social" and a.target.distance_to(b.target)<2.9,"daily meeting at shared walkable sidewalk")
		var p:Vector3=a.target+Vector3(0,0,10.)
		g.respawn(p);g.traffic.reset_at(p);ai.refresh(p,true)
		check(ai.slots.has(a.key) and ai.slots.has(b.key),"both real pooled actors loaded at meeting")
		if ai.slots.has(a.key) and ai.slots.has(b.key):
			ai.refresh_timer=-100.
			ai.step(.6,p,[])
			var id:String=ai.pair_key(a.key,b.key)
			check(ai.peer_pairs.has(id),"reciprocal conversation started")
			var actor=ai.pool[ai.slots[a.key]]
			var other=ai.pool[ai.slots[b.key]]
			ai.step(.5,p,[])
			check(actor.speaking!=other.speaking,"alternate speaker and listener")
			for i in 20:ai.step(.5,p,[])
			check(ai.peer_memory.get(id,{}).get("meetings",0)==1,"completed peer conversation recorded")
			check(g.plus.val("street_peer_i3",{}).has(id),"peer memory included in save-backed service")
			var cfg:=ConfigFile.new()
			check(cfg.load(g.STORE)==OK and cfg.get_value("game","inventory9",{}).get("ul10_street_peer_i3",{}).has(id),"peer relationship actually saved to disk")
			check(not ai.peer_pairs.has(id),"conversation ends and returns to schedule")
			ai.peer_memory.clear();ai.initialized=false;ai.initialize()
			check(ai.peer_memory.has(id),"peer relationship restored by initialization")
			var stat:Dictionary=census.active_snapshot(g)
			check(stat.visible>0 and stat.lifestyle<=stat.visible,"outdoor real actors census")
			print("OUTDOOR CENSUS ",JSON.stringify(stat))
			ai.reset()
			check(ai.peer_of.is_empty() and ai.peer_pairs.is_empty(),"pool reset clears live conversation")
	g.sound.finish_audio()
	print("CIVILIAN I3 failures=",fails)
	get_tree().quit(1 if fails else 0)
