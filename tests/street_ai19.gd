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
	g.clock=12.
	var ai=g.traffic.residents
	check(ai.pool.size()==20,"all twenty exterior pedestrian slots use resident controller")
	var layout=g.city.layout
	var coverage:=0
	var zones:Dictionary={}
	var keys:Dictionary={}
	for d in layout.DESTINATIONS:
		var cell:=Vector2i((Vector2(d[1])/100.).floor())
		var available:=0
		for x in range(-1,2):
			for z in range(-1,2):
				var c:=cell+Vector2i(x,z)
				for j in ai.density(c):
					var route:Dictionary=ai.make_route(c,j)
					if route.is_empty():continue
					available+=1
					zones[route.zone]=true
					keys[route.key]=true
		check(available>0,"walkable resident routes around "+str(d[0]))
		if available>0:coverage+=1
	print("Destination anchor coverage: ",coverage,"/20; sampled stable IDs: ",keys.size())
	check(zones.size()==5,"city village hills woodland coast represented")
	for spot in [Vector2(300,600),Vector2(5300,4000),Vector2(-4600,-5700),Vector2(-5300,4700),Vector2(-2300,7000)]:
		var sample:Vector3=layout.world(spot)
		ai.refresh(sample,true)
		check(ai.slots.size()>0,"real model pool assigned in zone "+str(layout.region(spot)))
	var a:Dictionary=ai.make_route(Vector2i(10,19),0)
	var b:Dictionary=ai.make_route(Vector2i(10,19),1)
	check(not a.is_empty() and not b.is_empty() and a.key!=b.key and a.seed!=b.seed,"independent stable identities")
	if a.is_empty():
		get_tree().quit(1);return
	var now:int=ai.now()
	var morning:Dictionary=ai.state_at(a,1440+480)
	var midnight:Dictionary=ai.state_at(a,1440+120)
	check(midnight.activity=="home" and morning.activity!="home","daily availability and offscreen home schedule")
	check(ai.state_at(a,now)==ai.state_at(a,now),"deterministic offscreen state")
	check(ai.state_at(a,now).target.distance_to(ai.state_at(a,now+255).target)>.1 or ai.state_at(a,now).activity!=ai.state_at(a,now+255).activity,"world time changes activity or destination")
	var p:Vector3=layout.world(Vector2(1050,1950))
	g.respawn(p)
	g.traffic.reset_at(p)
	ai.refresh(p,true)
	check(ai.slots.size()>0 and ai.slots.size()<=9 if g.city.lite else ai.slots.size()>0 and ai.slots.size()<=20,"bounded visible pedestrian pool")
	var visible_key:=""
	for key in ai.slots:
		var actor=ai.pool[ai.slots[key]]
		if actor.position.distance_to(p)<76.:
			visible_key=key;break
	check(not visible_key.is_empty(),"resident within active simulation radius")
	if not visible_key.is_empty():
		var idx:int=ai.slots[visible_key]
		var actor=ai.pool[idx]
		for i in 5:ai.step(.1,p,[])
		check(actor.visible and ai.tags[idx].text==ai.current[visible_key].name,"actual named 3D actor bound")
		var orig:Dictionary=ai.current[visible_key].duplicate()
		ai.refresh_timer=-100.
		ai.current[visible_key].target=actor.position
		ai.current[visible_key].activity="phone"
		ai.step(.1,p,[])
		check(actor.phone_mode==1 and actor.phone.visible,"phone use animation and visible prop")
		ai.current[visible_key].activity="read"
		ai.step(.1,p,[])
		check(actor.read_book and ai.props[idx][0].visible,"reading animation and visible book")
		ai.current[visible_key].activity="meal"
		ai.step(.1,p,[])
		check(actor.eat>0 and ai.props[idx][1].visible,"eating animation and visible food")
		ai.current[visible_key].activity="walk"
		var before:Vector3=actor.position
		ai.current[visible_key].target=before+Vector3(0,0,2.)
		ai.step(.1,p,[])
		check(actor.position.distance_to(before)>.05 and not ai.props[idx][1].visible,"walk toward destination and hide activity prop")
		ai.current[visible_key]=orig
		ai.refresh_timer=1.
		var face:int=actor.rig.profile
		g.player.position=actor.position+Vector3(.5,0,0)
		check(ai.near()==visible_key,"proximity selects actual resident")
		g.interact()
		check(g.mode=="street_chat19","world interaction opens street conversation")
		if g.mode=="street_chat19":
			ai.command("street_day")
			check(ai.memories[visible_key].bond==1,"reply increases individual relationship")
			ai.command("close")
			check(g.mode=="play","close returns to gameplay")
		var far:Vector3=layout.world(Vector2(-4600,-5700))
		g.traffic.reset_at(far)
		ai.refresh(far,true)
		check(not ai.slots.has(visible_key) and ai.routes.size()<=9,"old region unloaded and route cache bounded")
		g.traffic.reset_at(p)
		ai.refresh(p,true)
		check(ai.slots.has(visible_key),"same resident identity returns on revisit")
		if ai.slots.has(visible_key):
			check(ai.pool[ai.slots[visible_key]].rig.profile==face and ai.current[visible_key].name==orig.name,"appearance and name remain stable")
			check(ai.current[visible_key].bond==1,"relationship survives streaming")
		g.save()
		ai.initialized=false;ai.memories.clear();ai.initialize()
		check(ai.memories.get(visible_key,{}).get("bond",0)==1,"saved resident memory reloads")
		var cfg:=ConfigFile.new()
		check(cfg.load(g.STORE)==OK,"save valid")
		var inv:Dictionary=cfg.get_value("game","inventory9",{})
		check(inv.get("ul10_street_ai19_memory",{}).has(visible_key),"relationship saved in persistent inventory")
	g.switch("pause");g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
