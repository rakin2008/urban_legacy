extends Node
var g
var fails:=0
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play();g.caller=-1;g.set_physics_process(false)
	var census=preload("res://scripts/npc_census_i.gd").new()
	var layout=g.city.layout
	var samples=[Vector2(300,600),Vector2(5300,4000),Vector2(-4600,-5700),Vector2(-5300,4700),Vector2(-2300,7000)]
	var aggregate:=0;var covered:=0;var zones:Dictionary={}
	for preset in [0,1]:
		g.quality_mode(preset)
		var total:=0;var live:=0
		for pos in samples:
			var p:Vector3=layout.world(pos)
			zones[layout.region(pos)]=true
			for hour in [8.,12.,16.6,20.]:
				g.clock=hour
				g.city.stream(p,true);g.respawn(p)
				g.traffic.reset_at(p)
				for i in 6:g.traffic.step(.1,p,g.vehicles)
				g.local98.tick(.1)
				var row:Dictionary=census.active_snapshot(g)
				total+=int(row.visible);live+=int(row.lifestyle)
				print("SAMPLE preset=",preset," region=",layout.region(pos)," hour=",hour," ",row.lifestyle,"/",row.visible)
				if row.lifestyle>row.visible or row.visible<0:fails+=1
		print("PRESET ",preset," sampled ",live,"/",total," = ",100.*float(live)/maxi(total,1),"%")
		aggregate+=total;covered+=live
	print("AGGREGATE outdoor actor-observations ",covered,"/",aggregate," = ",100.*float(covered)/maxi(aggregate,1),"%")
	if zones.size()!=5 or aggregate<=0:fails+=1
	print("PASS sampled all five regions at four times and two presets" if fails==0 else "FAIL invalid sample coverage")
	g.sound.finish_audio()
	get_tree().quit(fails)
