extends RefCounted
## Single GPS/waypoint source shared by local and overview maps.
const INVALID=Vector2(99999,99999)
const ROAD_CACHE_LIMIT=1800
var g
var waypoint:=INVALID
var waypoint_name:=""
var route:=PackedVector3Array()
var route_key:=Vector4(-99999,-99999,-99999,-99999)
var route_builds:=0
var route_distance:=0.
var route_total:=0.
var local_center:=Vector2i(99999,99999)
var road_pairs:=PackedVector3Array()
var road_builds:=0
var current_target:=INVALID
func setup(world):
	g=world
	var saved:Variant=g.inventory.get("nav_h_waypoint",INVALID)
	if saved is Vector2 and g.city.layout.inside(saved):
		waypoint=saved
		waypoint_name=str(g.inventory.get("nav_h_name","WAYPOINT"))
func pos(p:Vector3)->Vector2:return Vector2(p.x,p.z)
func origin()->Vector3:return g.player.position if g.indoor<0 else (g.entry_pos if g.indoor==g.shop200.ROOM_ID else g.SPOTS[g.indoor])
func objective_active()->bool:return g.story or g.jobs.active() or g.tracking() # existing legacy case hints remain independent
func has_waypoint()->bool:return waypoint!=INVALID
func set_waypoint(p:Vector2,label:String="WAYPOINT")->bool:
	if not g.city.layout.inside(p) or not p.is_finite():return false
	waypoint=p;waypoint_name=label
	g.services11.store("nav_h_waypoint",p)
	g.services11.store("nav_h_name",label)
	route_key=Vector4(-99999,-99999,-99999,-99999)
	g.save()
	return true
func clear_waypoint():
	waypoint=INVALID;waypoint_name=""
	g.services11.remove_key("nav_h_waypoint")
	g.services11.remove_key("nav_h_name")
	route_key=Vector4(-99999,-99999,-99999,-99999)
	g.save()
func target()->Vector2:
	if has_waypoint():return waypoint
	if objective_active():
		var p:Vector3=g.SPOTS[g.goal_id()] if g.indoor>=0 else g.objective()
		return pos(p)
	return INVALID
func label()->String:
	if has_waypoint():return waypoint_name
	return "MISSION ROUTE" if objective_active() else ""
func refresh():
	var from:=origin()
	var a:=pos(from)
	var to:=target()
	current_target=to
	if to==INVALID or not g.city.layout.inside(a):
		route=PackedVector3Array();route_distance=0.;route_key=Vector4(-99999,-99999,-99999,-99999);return
	# Rebuild only after meaningful movement or target change; not at render frequency.
	var k:=Vector4(roundf(a.x/24.),roundf(a.y/24.),to.x,to.y)
	if k==route_key:
		if not route.is_empty():update_distance(a)
		return
	route_key=k
	route_builds+=1
	var goal:=Vector3(to.x,0,to.y)
	route=g.city.layout.map_route(from,goal)
	route_total=0.
	for i in range(1,route.size()):route_total+=pos(route[i]).distance_to(pos(route[i-1]))
	update_distance(a)
func update_distance(a:Vector2):
	# Project onto the initial section while the current 24m cache cell is valid.
	var best:=INF
	var remaining:=route_total
	var walked:=0.
	for i in range(1,mini(route.size(),7)):
		var start:=pos(route[i-1])
		var end:=pos(route[i])
		var length:=start.distance_to(end)
		if length<.001:continue
		var point:=Geometry2D.get_closest_point_to_segment(a,start,end)
		var gap:=a.distance_to(point)
		if gap<best:
			best=gap
			remaining=route_total-walked-start.distance_to(point)+gap
		walked+=length
	route_distance=maxf(0.,remaining)
func add_pair(a:Vector2,b:Vector2):
	if road_pairs.size()>=ROAD_CACHE_LIMIT:return
	var lay=g.city.layout
	if not lay.inside(a) or not lay.inside(b):return
	var x:Vector2=lay.warp(a)
	var y:Vector2=lay.warp(b)
	road_pairs.append(Vector3(x.x,0,x.y));road_pairs.append(Vector3(y.x,0,y.y))
func local_roads(at:Vector3)->PackedVector3Array:
	var lay=g.city.layout
	var cell:Vector2i=lay.cell(pos(at))
	if cell==local_center:return road_pairs
	local_center=cell;road_builds+=1
	road_pairs=PackedVector3Array()
	# At maximum zoom the circle covers ~155 m; use 2 neighboring cells each way.
	for x in range(cell.x-2,cell.x+3):
		for z in range(cell.y-2,cell.y+3):
			var k:=Vector2i(x,z)
			var p:=Vector2(k)*100.
			if not lay.inside(p+Vector2(50,50)):continue
			var step:=100 if lay.legacy(k) else 20
			for u in range(0,100,step):
				add_pair(p+Vector2(u,0),p+Vector2(u+step,0))
				add_pair(p+Vector2(0,u),p+Vector2(0,u+step))
			if not lay.legacy(k) and g.city.terrain11.diagonal(k):
				var ends:PackedVector2Array=g.city.terrain11.diagonal_ends(k)
				for j in 5:add_pair(ends[0].lerp(ends[1],j*.2),ends[0].lerp(ends[1],(j+1)*.2))
	# Authoritative local diagonal arterial samples near player (same layout formula).
	for side in 2:
		for x in range(cell.x*100-300,cell.x*100+301,20):
			var a:=arterial(x,side);var b:=arterial(x+20,side)
			if absf(a.y-cell.y*100)<330 and lay.freedom(a)>.98 and lay.freedom(b)>.98:add_pair(a,b)
	return road_pairs
func arterial(x:float,side:int)->Vector2:
	return Vector2(x,.53*x+1550.+165.*sin(x*.002) if side==0 else -.67*x-1500.+150.*sin(x*.0018))
