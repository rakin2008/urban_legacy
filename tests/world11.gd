extends Node
var g
var layout:=preload("res://scripts/layout11.gd").new()
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1

func _ready():
	check(layout.LIMIT==7500. and layout.CELLS*2==150,"15,000m x 15,000m / 22,500 addressable 100m cells")
	var maxerr:=0.
	var within:=true
	var max_slope:=0.
	for x in range(-7500,7501,137):
		for z in range(-7500,7501,141):
			var q:=Vector2(x,z)
			var w:=layout.warp(q)
			within=within and layout.inside(w)
			maxerr=maxf(maxerr,layout.logical(w).distance_to(q))
			max_slope=maxf(max_slope,absf(layout.ground(q)-layout.ground(q+Vector2(0,1))))
	print("Warp inverse maximum error m: ",maxerr)
	check(within and maxerr<.08,"sampled bounded invertible road coordinates")
	var exact:=true
	for k in layout.HUBS:
		exact=exact and layout.warp(k)==k and layout.height(k)==0.
	check(exact,"authored landmark origins preserved")
	var seen:={}
	for d in layout.DESTINATIONS:
		seen[d[1]]=layout.inside(d[1])
	check(seen.size()==20 and not seen.values().has(false),"20 unique in-bound reserved location anchors")
	var curved:=layout.warp(Vector2(1000,1700)).distance_to(layout.warp(Vector2(1000,1500)).lerp(layout.warp(Vector2(1000,1900)),.5))
	check(curved>1.,"road curvature measurably non-linear")
	check(layout.height(Vector2(4000,-6000))>12.,"hill height above city")
	var route:=layout.map_route(layout.world(Vector2(-7400,-7200)),layout.world(Vector2(7400,7200)))
	var valid:=true
	var longest:=0.
	for i in range(1,route.size()):
		valid=valid and layout.inside(Vector2(route[i].x,route[i].z))
		longest=maxf(longest,route[i].distance_to(route[i-1]))
	check(valid and longest<45. and route.size()>1000,"continuous cross-world route follows sampled road curves")
	var q:=Vector2(1200,1200)
	var lower:=layout.world(q)
	var upper:=layout.world(Vector2(1000,1200))
	for x in range(1001,1201):
		var next:=layout.world(Vector2(x,1200),upper.y)
		next.y=layout.surface(next)
		upper=next
	print("Overpass deck clearance m: ",upper.y-lower.y)
	check(upper.y-lower.y>5.7,"ascending ramp reaches elevated deck")
	check(absf(layout.surface(lower)-lower.y)<.01,"crossing road remains at ground level")
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.begin(false)
	g.complete_load()
	var all_local:=true
	for spot in g.SPOTS:
		all_local=all_local and layout.inside(Vector2(spot.x,spot.z))
	check(all_local,"all 27 existing landmarks remain in map")
	var oldkeys:Array=g.city.chunks.keys()
	for sample in [[Vector2(1650,1450),0,"city"],[Vector2(4000,2300),1,"village"],[Vector2(4500,-5850),2,"hill"],[Vector2(-5300,4750),3,"woodland"],[Vector2(-4750,6950),4,"coast"]]:
		var pos:Vector3=layout.world(sample[0])
		g.respawn(pos)
		g.city.stream(pos,true)
		await get_tree().process_frame
		var cell:Vector2i=layout.cell(Vector2(pos.x,pos.z))
		var root:Node3D=g.city.chunks.get(cell)
		var count:int=g.city.chunks.size()
		check(root!=null and root.has_node("Terrain") and root.has_node("BuildingsAndLandmarks") and layout.region(sample[0])==sample[1],sample[2]+" actual streamed terrain and props")
		check(count>0 and count<=49 and not g.city.chunks.has(oldkeys[0]),sample[2]+" bounded chunk count / old district unloaded")
		if root:
			var terrain:MeshInstance3D=root.get_node("Terrain")
			check(terrain.mesh.get_aabb().size.x>65 and terrain.mesh.get_aabb().size.z>65,sample[2]+" mesh spans real world cell")
		var h:float=g.floor97(pos)
		check(absf(g.player.position.y-h)<.05,sample[2]+" player grounded at local elevation")
	var river:=Vector2(3150,-2700.+180.*sin(3150.*.0019))
	if layout.lane(river)<20.:river.x+=20
	var actual_water:=layout.world(river)
	g.respawn(actual_water)
	g.city.stream(actual_water,true)
	check(g.city.is_water(actual_water) and g.city.chunks[layout.cell(Vector2(actual_water.x,actual_water.z))].has_node("Water"),"river surface and swim zone")
	var bridge:=layout.world(Vector2(3100,river.y))
	check(not g.city.is_water(bridge) and absf(bridge.y-layout.height(Vector2(3100,river.y)))<.01,"river road deck exposed")
	var beach:=layout.world(Vector2(-4850,7250))
	g.respawn(beach);g.city.stream(beach,true)
	check(g.city.is_water(beach) and g.city.chunks[layout.cell(Vector2(beach.x,beach.z))].has_node("Water"),"coastal water mesh and swim zone")
	var plaza:=layout.world(Vector2(808,1010))
	g.respawn(plaza);g.city.stream(plaza,true)
	check(g.city.chunks.has(Vector2i(8,10)) and g.city.chunks[Vector2i(8,10)].get_shape_owners().size()>0,"roundabout island physical collision")
	var over:=layout.world(Vector2(1200,1200))
	g.respawn(over);g.city.stream(over,true)
	check(g.city.chunks[Vector2i(12,12)].has_node("BuildingsAndLandmarks"),"flyover geometry streamed")
	var rail_root:StaticBody3D=g.city.chunks[Vector2i(12,12)]
	var rails:=0
	for owner in rail_root.get_shape_owners():
		var shape=rail_root.shape_owner_get_shape(owner,0)
		if shape is BoxShape3D and absf(shape.size.z-.16)<.001 and absf(shape.size.y-.7)<.001:rails+=1
	check(rails>0 and rails==rail_root.get_meta("flyover_rail_segments",0),"actual elevated guardrail physics shapes")
	# Movement uses the same controller, floor and collision objects as normal play.
	g.switch("pause")
	var walk_start:=layout.world(Vector2(4400,-5700))
	g.respawn(walk_start)
	g.city.stream(walk_start,true)
	await get_tree().physics_frame
	g.hud.stick=Vector2.UP
	for i in 60:
		await get_tree().physics_frame
		g.player.step(1./60.,g.hud)
	g.hud.stick=Vector2.ZERO
	check(g.player.position.distance_to(walk_start)>2. and absf(g.player.position.y-g.floor97(g.player.position))<.2,"real walking controller follows hill surface")
	g.player.jump_button=true
	await get_tree().physics_frame
	g.player.step(1./60.,g.hud)
	check(g.player.position.y>g.floor97(g.player.position)+.04,"jump leaves elevated terrain")
	var drive_start:=layout.world(Vector2(1005,1200))
	g.respawn(layout.world(Vector2(1000,1160)))
	g.city.stream(drive_start,true)
	g.traffic.suspend()
	var car=g.vehicles[0]
	car.position=drive_start
	car.rotation.y=-PI*.5
	car.park()
	for x in range(1006,1201):
		var dest:=layout.world(Vector2(x,1200),car.position.y)
		car.velocity=(dest-car.position)*60.
		car.velocity.y=0.
		await get_tree().physics_frame
		car.integrate(1./60.)
	check(car.position.y-layout.ground(Vector2(1200,1200))>5.2 and car.position.distance_to(upper)<4.,"actual vehicle follows flyover ramp")
	car.park()
	car.position=Vector3(7493,0,7493)
	car.velocity=Vector3(20,0,20)
	await get_tree().physics_frame
	car.integrate(.2)
	check(absf(car.position.x)<=7494 and absf(car.position.z)<=7494,"vehicle controller stops at map boundary")
	g.respawn(Vector3(9990,0,9990))
	check(g.player.position.x<=7498 and g.player.position.z<=7498,"outdated position clamped on respawn")
	var far:=Vector3(7497,0,7497)
	g.respawn(far);g.city.stream(far,true)
	check(g.city.chunks.has(Vector2i(74,74)) and not g.city.chunks.has(Vector2i(75,75)),"positive outer edge streams last legal cell")
	g.respawn(Vector3(-7497,0,-7497));g.city.stream(g.player.position,true)
	check(g.city.chunks.has(Vector2i(-75,-75)) and not g.city.chunks.has(Vector2i(-76,-76)),"negative outer edge streams last legal cell")
	g.switch("pause")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
