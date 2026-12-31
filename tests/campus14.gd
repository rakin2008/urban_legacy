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
	g.travel(1)
	g.enter(1)
	check(g.indoor==1 and g.room.has_node("CampusInterior"),"new campus geometry installed")
	var mesh:MeshInstance3D=g.room.get_node("CampusInterior")
	check(mesh.mesh.get_meta("signs").size()>=5 and g.room.get_shape_owners().size()>25,"distinct classroom library canteen and real solid furniture")
	g.outside()
	g.travel(5)
	g.enter(5)
	check(g.indoor==5 and g.campus.floor_count==7,"seven-level hostel generated")
	check(g.room.has_node("ElevatorCabin") and g.campus.landings.size()==7,"actual elevator cabin and seven landing gates")
	check(g.room.get_shape_owners().size()>100,"collidable floor slabs and furniture")
	check(not g.campus.request(6),"cannot select lift outside panel range")
	g.player.position=g.ROOM+g.campus.PANEL
	check(g.action_label()=="LIFT","local lift prompt")
	check(not g.campus.request(6),"unbooked room cannot access residential lift")
	g.coins=6000
	g.player.position=g.ROOM+Vector3(-5,0,-4.2)
	g.plus.open("hostel");g.plus.command("u_rent")
	check(g.plus.val("hostel") and g.coins==1000,"reception booking")
	g.player.position=g.ROOM+g.campus.PANEL
	g.interact()
	check(g.mode=="lift14","local physical lift panel opens")
	g.hud.command("lift14_5")
	check(g.campus.travelling and g.mode=="play","select sixth floor starts animated lift")
	g.campus.tick(1.)
	check(g.player.hero.interaction.action=="lift" and g.player.hero.interaction.weights.x>0.,"lift gesture animates during cabin travel")
	check(g.player.position.y>0 and g.player.position.y<21 and is_equal_approx(g.player.position.y,g.campus.cabin.position.y),"player travels with physical lift")
	for i in 600:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	check(g.campus.current==5 and not g.campus.travelling and is_equal_approx(g.player.position.y,21.) and g.plus.val("floor")==5,"sixth floor reached and persisted")
	check(is_equal_approx(g.floor97(g.player.position),21.),"player ground height on actual floor")
	g.outside()
	check(g.indoor==5,"cannot exit directly from upper floor")
	g.player.position=g.ROOM+Vector3(-5,21,-2)
	g.plus.open("hostel");g.plus.command("u_activity")
	g.life.tick(6.1)
	check(g.life.state.skill==2,"library study works at sixth floor")
	g.player.position=g.ROOM+g.campus.PANEL+Vector3.UP*21.
	check(g.campus.request(0),"return elevator requested")
	for i in 600:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	check(g.campus.current==0 and is_zero_approx(g.player.position.y),"return to ground floor")
	for floor_id in [1,2,3,4,6,0]:
		g.player.position=g.ROOM+g.campus.PANEL+Vector3.UP*g.campus.current*g.campus.HEIGHT
		check(g.campus.request(floor_id),"request floor "+str(floor_id+1))
		for step_id in 600:
			if not g.campus.travelling:break
			g.campus.tick(1./60.)
		check(g.campus.current==floor_id and is_equal_approx(g.player.position.y,floor_id*g.campus.HEIGHT),"arrive floor "+str(floor_id+1))
		await get_tree().physics_frame
		var gate_ok:=true
		for i in 7:
			gate_ok=gate_ok and g.campus.plates[i].disabled==(i==floor_id)
		check(gate_ok,"only destination landing opens "+str(floor_id+1))
	g.outside()
	check(g.indoor==-1 and g.campus.floor_count==0 and g.player.position.distance_to(g.SPOTS[5])<8.,"exterior return and interior cleanup")
	g.switch("pause")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
