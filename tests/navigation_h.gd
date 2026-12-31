extends Node
var g
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func tap(key:String):
	await get_tree().process_frame
	await get_tree().process_frame
	if not g.hud.pieces.has(key):check(false,"missing touch piece "+key);return
	g.hud.press(0,g.hud.pieces[key].get_center())
	g.hud.release(0)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.clock=12.
	g.caller=-1
	var h=g.hud
	var nav=h.nav_h
	var mini=h.minimap_h
	check(not nav.has_waypoint(),"no waypoint initially")
	var clip:PackedVector2Array=mini.clip_segment(Vector2(-150,0),Vector2(150,0),76.)
	check(clip.size()==2 and absf(clip[0].length()-76.)<.02 and absf(clip[1].length()-76.)<.02,"circle clipping both edges")
	check(mini.clip_segment(Vector2(-150,100),Vector2(150,100),76.).is_empty(),"outside segment rejected")
	var facing:=Vector2(-1.,0.)
	check(mini.project(facing,Vector2.ZERO,PI/2,100.,100.).distance_to(Vector2(0,-1))<.001,"correct heading-up rotation")
	var route_start:Vector3=g.player.position
	await tap("map")
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.mode=="map" and h.pieces.has("map_canvas_h"),"circular minimap opens actual full map")
	await tap("nav_h_list")
	await tap("nav_h_2")
	check(nav.has_waypoint() and nav.waypoint==Vector2(g.SPOTS[2].x,g.SPOTS[2].z),"destination selection creates actual saved waypoint")
	check(g.player.position.distance_to(route_start)<.1 and g.mode=="map","route selection never teleports")
	nav.refresh()
	check(nav.route.size()>1 and nav.route_distance>0.,"route follows host road planner")
	var builds:int=nav.route_builds
	for i in 30:nav.refresh()
	check(nav.route_builds==builds,"route cached between updates")
	var saved_route:PackedVector3Array=nav.route
	var saved_distance:float=nav.route_distance
	for i in range(1,saved_route.size()):
		if nav.pos(saved_route[i]).distance_to(nav.pos(saved_route[0]))>2.:
			var point:Vector2=nav.pos(saved_route[0]).lerp(nav.pos(saved_route[i]),.25)
			nav.update_distance(point)
			check(nav.route_distance<saved_distance and nav.route_builds==builds,"live GPS distance advances without rebuilding route")
			break
	nav.refresh()
	h.nav_h.local_roads(g.player.position)
	var rb:int=nav.road_builds
	check(nav.road_pairs.size()>0 and nav.road_pairs.size()<=nav.ROAD_CACHE_LIMIT,"bounded cached local road geometry")
	for i in 10:nav.local_roads(g.player.position)
	check(nav.road_builds==rb,"cached by logical cell")
	var old:Vector2=nav.waypoint
	var canvas:Rect2=h.map_area_h
	var original_focus:Vector2=h.map_focus_h
	var point:=canvas.get_center()+Vector2(0,-25)
	h.press(7,point)
	h.drag(7,point+Vector2(70,38),Vector2(70,38))
	h.release(7)
	check(h.map_focus_h.distance_to(original_focus)>10. and nav.waypoint==old,"pan does not change selected waypoint")
	var next:=canvas.get_center()+Vector2(60,-40)
	h.press(8,next);h.release(8)
	check(nav.waypoint!=old and g.player.position.distance_to(route_start)<.1,"map canvas tap sets new waypoint without teleport")
	await tap("zoom")
	await get_tree().process_frame
	await get_tree().process_frame
	check(h.verbose_map and is_equal_approx(h.map_scale_h,.028),"full world overview")
	check(h.OVERVIEW_H.get_width()==1024 and h.OVERVIEW_H.get_height()==1024,"actual cached original map texture")
	await tap("nav_h_here")
	check(not h.verbose_map and h.map_focus_h.distance_to(nav.pos(nav.origin()))<.01,"recenter local view")
	var snap:Vector2=nav.waypoint
	var copy=preload("res://scripts/navigation_h.gd").new()
	copy.setup(g)
	check(copy.waypoint==snap and g.inventory.has("nav_h_waypoint"),"waypoint state round-trip via inventory service")
	var saved:ConfigFile=g.session11.read_file(g.session11.path)
	check(saved!=null and saved.get_value("game","inventory9",{}).get("nav_h_waypoint")==snap,"actual saved file contains waypoint")
	check(not nav.set_waypoint(Vector2(99999,99999)),"out-of-world waypoint rejected")
	await tap("nav_h_clear")
	check(not nav.has_waypoint() and not g.inventory.has("nav_h_waypoint"),"clear route state")
	g.story=true
	nav.refresh()
	check(nav.current_target!=nav.INVALID and nav.route.size()>1,"mission route resumes with no manual pin")
	g.story=false
	g.hud.back()
	check(g.mode=="play","map returns to previous mode")
	await tap("quick")
	check(g.mode=="quick_h" and h.quick_h.valid(g,"phone"),"context quick actions")
	await tap("qa_h_camera")
	check(g.mode=="play" and h.camera_mode_h==2 and g.inventory.get("hud_h_camera")==2,"camera preset saved via quick action")
	g.player.yaw=.8;h.command("camera_reset_h")
	check(absf(g.player.yaw-g.player.hero.rotation.y)<.001,"camera recenter")
	g.switch("settings")
	await tap("controls_h")
	check(g.mode=="controls_h","HUD settings open")
	await tap("h_heading")
	check(not h.heading_h and not g.inventory.hud_h_heading,"north-up setting persisted")
	await tap("h_size")
	check(h.control_scale_h>1. and g.inventory.hud_h_scale>1.,"button scale stored")
	await tap("h_camera")
	check(h.camera_mode_h==0,"cycle wide to near")
	h.back();h.back();g.switch("play")
	g.select_car(0)
	await get_tree().process_frame
	await get_tree().process_frame
	check(h.pieces.has("wheel"),"actual driving HUD wheel")
	var wp:Vector2=h.button_places.wheel
	h.press(4,wp)
	h.drag(4,wp+Vector2(50,0),Vector2(50,0))
	check(h.axis().x>.4,"wheel touch steering input")
	var gas:Vector2=h.button_places.gas
	h.press(5,gas)
	check(h.down("gas") and h.axis().x>.4,"independent gas/steering multitouch")
	h.release(4)
	check(is_zero_approx(h.stick.x) and h.down("gas"),"release steering retains other touch")
	h.release(5)
	check(not h.down("gas"),"release gas")
	check(not h.quick_h.valid(g,"phone") and not h.quick_h.valid(g,"crew"),"driving context hides phone and roster")
	g.switch("settings");h.command("controls_h");h.command("h_steer")
	check(not h.wheel_h,"arrow preference saved")
	g.switch("play")
	await get_tree().process_frame
	await get_tree().process_frame
	check(h.pieces.has("steer_left") and not h.pieces.has("wheel"),"alternative steering buttons preserved")
	g.player.dismount(true)
	# Actual custom HUD dragging and save, not just setting a scalar.
	g.switch("settings");h.command("edit")
	await get_tree().process_frame
	await get_tree().process_frame
	var button:Vector2=h.button_places.jump
	h.press(3,button);h.drag(3,button+Vector2(-65,-28),Vector2(-65,-28));h.release(3)
	check(g.auto_hud.has("jump"),"custom HUD drag records normalized position")
	h.command("done")
	check(g.mode=="settings" and g.prefs.get_value("game","layout",{}).has("jump"),"custom HUD layout saved")
	g.switch("play")
	# Check long-distance geometry and cache behaviour in remote region.
	g.travel(7)
	nav.set_waypoint(Vector2(-6500.,-6500.),"LONG ROUTE TEST")
	nav.refresh()
	check(nav.route_distance>15000. and nav.route.size()>500,"long route spans 15km world")
	var long_builds:int=nav.route_builds
	for i in 20:nav.refresh()
	check(nav.route_builds==long_builds,"long route not rebuilt on every frame")
	var remote_pairs:PackedVector3Array=nav.local_roads(g.player.position)
	check(remote_pairs.size()>0 and remote_pairs.size()<=nav.ROAD_CACHE_LIMIT,"regional road cache rebuilt within budget")
	check(nav.route[-1]==Vector3(-6500.,0.,-6500.),"exact world target endpoint")
	nav.clear_waypoint()
	g.set_physics_process(false)
	await get_tree().process_frame
	g.sound.finish_audio()
	for frame in 5:await get_tree().process_frame
	print("NAV H failures=",fails)
	get_tree().quit(1 if fails else 0)
