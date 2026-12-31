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
	var car=g.vehicles[0]
	check(not car.ai and car.supports_door_g(),"parked player vehicle with baked door")
	var original:Mesh=car.model.mesh
	var closed_vertices:int=original.surface_get_array_len(0)
	check(car.open_door_g(),"physical separated panel")
	check(car.model.mesh!=original and car.model.mesh.surface_get_array_len(0)>0 and closed_vertices>0,"body opening uses separate baked geometry")
	car.pose_door_g(1.)
	check(car.door_g.rotation.y<-.8,"hinged rotation")
	car.close_door_g()
	check(car.model.mesh==original and not is_instance_valid(car.door_g),"restore original mesh")
	# Actual proximity and get-in path, not standalone pose sampler.
	g.player.position=car.approach_g()
	g.get_in()
	check(g.mode=="vehicle_g" and g.player.ride==car and g.player.entry_g.active,"actual entry transition")
	check(is_instance_valid(car.door_g),"visible door instance")
	var origin:Vector3=g.player.hero.global_position
	g.player.entry_g.tick(.6)
	check(car.door_g.rotation.y<-.8 and g.player.hero.global_position.distance_to(origin)>.001,"door opens while body moves")
	check(is_zero_approx(car.speed),"driving locked during entry")
	g.player.entry_g.tick(1.3)
	check(g.mode=="play" and g.player.ride==car and not g.player.entry_g.active,"entry returns to drive")
	check(g.player.hero.position==car.seat98() and g.player.hero.rig.driver and car.model.mesh==original,"driver pose and original mesh restored")
	# Real exit with clear road location.
	g.interact()
	check(g.mode=="vehicle_g" and g.player.ride==null,"actual exit transition")
	if g.mode=="vehicle_g":
		g.player.entry_g.tick(.4)
		check(g.player.hero.position.length()>.01,"character travels from seat toward exterior")
		g.hud.command("vehicle_g_done")
		check(g.mode=="play" and not g.player.entry_g.active and g.player.hero.position==Vector3.ZERO,"skip restores on-foot state")
	check(not is_instance_valid(car.door_g) and car.model.mesh==original,"exit cleans door")
	# No extra scene when logical/forced travel is used.
	g.player.mount(car)
	check(g.mode=="play" and not g.player.entry_g.active,"programmatic mount unchanged")
	g.player.dismount(true)
	check(g.mode=="play" and not g.player.entry_g.active,"forced transition immediate")
	# Mesh variants are readable; body/door split adds no idle live nodes.
	for key in ["car0","car1","car2","car3","storm","rosso","eclipse","suv","pickup","van","medic","truck","bus"]:
		var body:Mesh=load("res://models/"+key+"_g_body.res")
		var panel:Mesh=load("res://models/"+key+"_g_door.res")
		check(body!=null and panel!=null and panel.has_meta("hinge") and panel.surface_get_array_len(0)>12,"baked geometry "+key)
	# The normal bike mount path also animates, without creating a door.
	g.select_car(1)
	var bike=g.player.ride
	g.player.dismount(true)
	g.player.position=bike.position+bike.basis.x*1.05
	g.get_in()
	check(g.mode=="vehicle_g" and g.player.ride==bike and not g.player.entry_g.door,"bike entry animation with no car door")
	if g.mode=="vehicle_g":g.hud.command("vehicle_g_done")
	check(g.player.ride==bike and g.mode=="play","bike skip returns to ride")
	g.player.dismount(true)
	# Advance several frames for asynchronous rendering/audio resource cleanup.
	for frame in 8:await get_tree().process_frame
	g.set_physics_process(false)
	g.sound.finish_audio()
	for frame in 5:await get_tree().process_frame
	print("VEHICLE G failures=",failures)
	get_tree().quit(1 if failures else 0)
