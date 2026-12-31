extends RefCounted
# Count instantiated slots separately from potential deterministic identity records.
# A slot is not a person, and static actors cannot be called independent lifestyle AI.
func snapshot(g)->Dictionary:
	var result:Dictionary={}
	var ai=g.interiors20.venue_ai
	var campus=g.campus.activity_ai
	result["street"]={"slots":g.traffic.people.size(),"lifestyle":g.traffic.people.size()}
	result["traffic"]={"slots":g.traffic.occupants.size(),"lifestyle":0}
	result["campus"]={"roster_capacity":campus.NAMES.size(),"records":campus.people.size(),"slots":campus.actors.size(),"lifestyle":campus.actors.size()}
	result["venue_visitors"]={"roster_capacity":ai.VENUES.size()*3,"slots":ai.customers.size(),"lifestyle":ai.customers.size()}
	var worker_capacity:=0
	for count in ai.worker_ai.COUNTERS.values():worker_capacity+=int(count)*3
	result["venue_workers"]={"roster_capacity":worker_capacity,"slots":ai.clerks.size(),"lifestyle":ai.worker_rows.size()}
	result["expanded_shop_workers"]={"roster_capacity":g.city.shop_registry.anchors.size()*3,"slots":int(is_instance_valid(g.shop200.clerk)),"lifestyle":int(is_instance_valid(g.shop200.clerk))}
	result["legacy_room_staff"]={"slots":valid_count(g.life.guests),"lifestyle":routine_count(g.life.guests) if not g.story else 0}
	result["tea_vendors"]={"slots":valid_count(g.local98.vendors),"lifestyle":routine_count(g.local98.vendors)}
	result["civic"]={"slots":valid_count(g.patrols)+int(is_instance_valid(g.teacher)),"lifestyle":0}
	result["companions"]={"slots":valid_count(g.friends.values()),"lifestyle":0}
	result["legacy_campus"]={"slots":valid_count(g.campus.college_students)+int(is_instance_valid(g.campus.resident)),"lifestyle":0}
	result["platform_passengers"]={"slots":g.life.stations.size()*5,"lifestyle":0}
	result["local_spectators"]={"slots":g.life.fans.get_child_count() if is_instance_valid(g.life.fans) else 0,"lifestyle":0}
	# Transient cutscene cast, sports teams, passengers and mission actors are deliberately
	# not rolled into a whole-game percentage; they can overlap these pools or represent the player.
	return result
func valid_count(items:Array)->int:
	var n:=0
	for item in items:
		if is_instance_valid(item):n+=1
	return n

# Actual nearby visible civilian actors, rather than map cells or potential rosters.
# Scene-specific, not a whole-game percentage. Deduplicate overlapping pools.
func active_snapshot(g,radius:float=76.)->Dictionary:
	var rows:Dictionary={}
	var seen:Dictionary={}
	var ai=g.traffic.residents
	var street:Array=[]
	for key in ai.slots:
		if ai.current.has(key):street.append(ai.pool[ai.slots[key]])
	add_visible(rows,seen,"street",street,true,g.player.position,radius)
	var live_traffic:Array=[]
	var static_traffic:Array=[]
	for occ in g.traffic.occupants:
		if is_instance_valid(occ) and occ.has_meta("civilian_i3_activity"):live_traffic.append(occ)
		else:static_traffic.append(occ)
	add_visible(rows,seen,"traffic_lifestyle",live_traffic,true,g.player.position,radius)
	add_visible(rows,seen,"traffic",static_traffic,false,g.player.position,radius)
	var campus=g.campus.activity_ai
	add_visible(rows,seen,"campus",campus.actors.values(),true,g.player.position,radius)
	var venue=g.interiors20.venue_ai
	add_visible(rows,seen,"venue_visitors",venue.customers,true,g.player.position,radius)
	var staffed:Array=[]
	for j in venue.worker_rows:
		if j>=0 and j<venue.clerks.size():staffed.append(venue.clerks[j])
	add_visible(rows,seen,"venue_workers",staffed,true,g.player.position,radius)
	add_visible(rows,seen,"venue_unbound",venue.clerks,false,g.player.position,radius)
	add_visible(rows,seen,"expanded_worker",[g.shop200.clerk],not g.shop200.active_id.is_empty(),g.player.position,radius)
	var bound:Array=[]
	for n in g.life.guests:
		if is_instance_valid(n) and n.has_meta("civilian_i3_activity") and not g.story:bound.append(n)
	add_visible(rows,seen,"legacy_lifestyle",bound,true,g.player.position,radius)
	add_visible(rows,seen,"legacy_static",g.life.guests,false,g.player.position,radius)
	bound=[]
	for n in g.local98.vendors:
		if is_instance_valid(n) and n.has_meta("civilian_i3_activity"):bound.append(n)
	add_visible(rows,seen,"vendor_lifestyle",bound,true,g.player.position,radius)
	add_visible(rows,seen,"vendor_static",g.local98.vendors,false,g.player.position,radius)
	add_visible(rows,seen,"civic",g.patrols+[g.teacher,g.officer],false,g.player.position,radius)
	add_visible(rows,seen,"companions",g.friends.values()+[g.local98.greeting],false,g.player.position,radius)
	var legacy_live:Array=[]
	var legacy_idle:Array=[]
	for lc in g.campus.college_students+[g.campus.resident]:
		if is_instance_valid(lc) and lc.has_meta("civilian_i3_activity"):legacy_live.append(lc)
		else:legacy_idle.append(lc)
	add_visible(rows,seen,"legacy_campus_lifestyle",legacy_live,true,g.player.position,radius)
	add_visible(rows,seen,"legacy_campus",legacy_idle,false,g.player.position,radius)
	var passengers_live:Array=[]
	var passengers_static:Array=[]
	for platform in g.life.stations.values():
		if not is_instance_valid(platform):continue
		for n in platform.get_children():
			if n.has_method("pose"):
				if n.has_meta("civilian_i3_activity"):passengers_live.append(n)
				else:passengers_static.append(n)
	add_visible(rows,seen,"platform_lifestyle",passengers_live,true,g.player.position,radius)
	add_visible(rows,seen,"platform_passengers",passengers_static,false,g.player.position,radius)
	if is_instance_valid(g.life.fans):
		var fans_live:Array=[]
		var fans_static:Array=[]
		for f in g.life.fans.get_children():
			if is_instance_valid(f) and f.has_meta("civilian_i3_activity"):fans_live.append(f)
			else:fans_static.append(f)
		add_visible(rows,seen,"spectators_lifestyle",fans_live,true,g.player.position,radius)
		add_visible(rows,seen,"spectators",fans_static,false,g.player.position,radius)
	var total:=0;var active:=0
	for row in rows.values():
		total+=int(row.count);active+=int(row.lifestyle)
	return {"categories":rows,"visible":total,"lifestyle":active,"percent":100.*float(active)/total if total>0 else 0.}
func add_visible(rows:Dictionary,seen:Dictionary,label:String,actors:Array,lifestyle:bool,at:Vector3,radius:float):
	var count:=0
	for n in actors:
		if not is_instance_valid(n) or not n is Node3D or not n.is_visible_in_tree() or not n.is_inside_tree():continue
		if n.global_position.distance_squared_to(at)>radius*radius or seen.has(n.get_instance_id()):continue
		seen[n.get_instance_id()]=true
		count+=1
	rows[label]={"count":count,"lifestyle":count if lifestyle else 0}
func routine_count(items:Array)->int:
	var n:=0
	for item in items:
		if is_instance_valid(item) and item.has_meta("civilian_i3_activity"):n+=1
	return n
