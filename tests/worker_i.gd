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
	g.free_play();g.caller=-1
	var ai=g.interiors20.venue_ai
	var model=ai.worker_ai
	var keys:Dictionary={}
	var coverage:=true
	var closed:=true
	for id in model.COUNTERS:
		for j in model.COUNTERS[id]:
			for row in model.roster(id,j,540):keys[row.key]=true
			for t in range(0,1440):
				var rows:Array=model.roster(id,j,t)
				var count:=0
				for row in rows:
					if row.on_duty:count+=1
				if t>=480 and t<1320:coverage=coverage and count==1
				else:closed=closed and count==0
	check(keys.size()==30,"30 unique worker identities across ten counters")
	check(coverage,"every open minute has exactly one worker on every counter")
	check(closed,"all workers off duty outside opening hours")
	check(model.roster(2,0,465)[0].activity=="commute","morning commute")
	check(model.roster(2,0,725)[0].activity=="meal","morning worker takes lunch")
	check(model.active_worker(2,0,725).shift==2,"relief worker covers lunch")
	check(model.active_worker(2,0,940).shift==1,"evening shift handover")
	check(model.active_worker(2,0,1120).shift==2,"relief worker covers dinner")
	check(model.roster(2,0,60)[0].activity=="home","night rest")
	check(model.active_worker(2,0,1380).closing_service,"closing fallback protects active visit")
	g.clock=9.;g.travel(22);g.enter(22)
	check(ai.worker_rows.size()==3,"live mall workers initialized")
	var actor=ai.clerks[0]
	var original:String=actor.get_meta("worker_key")
	check(original=="worker_22_0_0","visible morning identity")
	g.clock=12.12;ai.tick(.2)
	check(actor.get_meta("worker_key")=="worker_22_0_2","visible break relief identity")
	check(actor.visible,"counter remains staffed")
	g.clock=16.;ai.tick(.2)
	check(actor.get_meta("worker_key")=="worker_22_0_1","live evening identity")
	g.player.position=g.ROOM+Vector3(-8,0,-3.8)
	g.interact()
	check(g.mode=="shop21","commerce still accessible with replacement staff")
	if g.mode=="shop21":
		g.hud.command("add_0")
		g.hud.command("buy")
		if g.mode=="shop21_pay":g.shop21.tick(5.)
		var receipts:Array=g.inventory.get("shop21_receipts",[])
		check(not receipts.is_empty() and receipts.back().get("worker","")=="worker_22_0_1","completed transaction records worker identity")
		g.switch("play")
	var census=preload("res://scripts/npc_census_i.gd").new()
	var counts:Dictionary=census.snapshot(g)
	print("CENSUS ",JSON.stringify(counts))
	check(counts.street.slots==20 and counts.traffic.slots==16,"street and traffic pools counted separately")
	check(counts.venue_workers.lifestyle==3 and counts.venue_visitors.lifestyle==3,"venue lifestyle slots counted separately")
	check(counts.campus.roster_capacity==8 and counts.venue_visitors.roster_capacity==12 and counts.venue_workers.roster_capacity==30,"persistent identity capacities separated from loaded slots")
	check(counts.platform_passengers.slots==25 and counts.platform_passengers.lifestyle==0,"legacy transit not misclassified")
	g.outside()
	check(ai.worker_rows.is_empty(),"worker references clear on venue exit")
	g.clock=9.;g.travel(22);g.enter(22)
	check(ai.clerks[0].get_meta("worker_key")==original,"stable day worker identity after revisit")
	g.set_physics_process(false);g.sound.finish_audio()
	print("WORKER I failures=",failures)
	get_tree().quit(1 if failures else 0)
