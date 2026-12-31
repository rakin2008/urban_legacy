extends RefCounted
## Physical Public Bus Transport, Live Schedules & Online Mobile Ticketing (Realistic BDT Fares).
## 4 Route Classes:
##   LOCAL  - Urban local bus (frequent stops, occasional Dhaka traffic jams, never force-drops!)
##   TOWN   - Inter-town counter express
##   SECTOR - Cross-sector highway coach (online mobile ticket booking)
##   AREA   - Long-distance area/district AC coach (live departure schedule + online booking)
## Also provides Tour Train live timetable & online mobile ticket booking.

const SAVE_KEY := "transport_tickets_v1"

const BUS_ROUTES := [
	{"id":"bus_loc_01","kind":"LOCAL","name":"Mirpur Local #10","fare_tk":20,"stops":["Mirpur-10","Kazipara","Shewrapara","Agargaon","Farmgate"],"departs_min":[0,12,24,36,48],"jam_chance":0.45},
	{"id":"bus_loc_02","kind":"LOCAL","name":"Ring Road Local #4","fare_tk":25,"stops":["Gabtoli","Technical","Kallayanpur","Shyamoli","Mirpur-1"],"departs_min":[5,18,32,46],"jam_chance":0.40},
	{"id":"bus_twn_01","kind":"TOWN","name":"Mirpur ↔ Old Dhaka","fare_tk":70,"stops":["Mirpur-10","Shahbagh","Gulistan","Sadarghat"],"departs_min":[0,20,40],"jam_chance":0.25},
	{"id":"bus_twn_02","kind":"TOWN","name":"Mirpur ↔ Tongi Town","fare_tk":85,"stops":["Mirpur-10","Uttara","Airport","Tongi"],"departs_min":[10,30,50],"jam_chance":0.22},
	{"id":"bus_sec_01","kind":"SECTOR","name":"Gazipur Industrial Coach","fare_tk":220,"stops":["Sector 01 Mirpur","Sector 03 Northline","Konabari"],"departs_min":[0,30],"jam_chance":0.14},
	{"id":"bus_sec_02","kind":"SECTOR","name":"Madhabdi Loom Express","fare_tk":280,"stops":["Sector 01 Mirpur","Sector 04 Madhabdi","Shekherchar"],"departs_min":[15,45],"jam_chance":0.12},
	{"id":"bus_area_01","kind":"AREA","name":"Cox's Bazar AC Sleeper","fare_tk":950,"stops":["Dhaka Central","Chittagong","Cox's Bazar Marine"],"departs_min":[0,45],"jam_chance":0.06},
	{"id":"bus_area_02","kind":"AREA","name":"Bandarban Hill Coach","fare_tk":820,"stops":["Dhaka Central","Keranihat","Bandarban Base"],"departs_min":[20],"jam_chance":0.08},
	{"id":"bus_area_03","kind":"AREA","name":"Noakhali Delta Express","fare_tk":540,"stops":["Dhaka Central","Comilla","Maijdee Town"],"departs_min":[10,40],"jam_chance":0.10},
	{"id":"bus_area_04","kind":"AREA","name":"Bogura North AC","fare_tk":650,"stops":["Dhaka Central","Tangail","Bogura Twin Field"],"departs_min":[5,35],"jam_chance":0.10},
]

const TRAIN_SCHEDULE := [
	{"id":"trn_cox","name":"Cox's Bazar Express","from":"Dhaka Central","to":"Cox's Bazar","fare_tk":695,"depart":"06:30","platform":2},
	{"id":"trn_hill","name":"Bandarban Scenic","from":"Dhaka Central","to":"Hill Base","fare_tk":520,"depart":"09:15","platform":4},
	{"id":"trn_north","name":"Bogura Twin Rail","from":"Dhaka Central","to":"Bogura","fare_tk":440,"depart":"13:00","platform":1},
	{"id":"trn_river","name":"Padma Intercity","from":"Dhaka Central","to":"Mawa Riverfront","fare_tk":280,"depart":"16:45","platform":3},
	{"id":"trn_night","name":"Sylhet/Delta Mail","from":"Dhaka Central","to":"Noakhali","fare_tk":380,"depart":"21:20","platform":5},
]

var world = null
var services = null
var riding_bus: Dictionary = {} # {} when not on bus; otherwise {"route_id", "stop_idx", "in_jam", "jam_timer"}


func bind(w, svc) -> void:
	world = w; services = svc

func bus_schedule() -> Array:
	return BUS_ROUTES

func train_schedule() -> Array:
	return TRAIN_SCHEDULE

func _tickets() -> Array:
	if services == null: return []
	var raw = services.read_flag(SAVE_KEY, [])
	return raw if typeof(raw) == TYPE_ARRAY else []

func booked_tickets() -> Array:
	return _tickets()

func book_bus_ticket(route_id: String, online_mobile: bool = true) -> Dictionary:
	var r: Dictionary = {}
	for row in BUS_ROUTES:
		if str(row.id) == route_id: r = row; break
	if r.is_empty(): return {"ok": false, "reason": "Route not found"}
	if services==null:return {"ok":false,"reason":"Service unavailable"}
	if ticket_index(route_id)>=0:return {"ok":false,"reason":"Ticket already booked"}
	if not online_mobile and (not at_stop() or not r.stops.has(nearest_name)):
		return {"ok":false,"reason":"Use a counter on this route"}
	var fare := int(r.fare_tk)
	if services != null and not services.spend(fare):
		return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % fare}
	var tk := {"id": "BT_%s_%d" % [route_id, _tickets().size() + 1], "mode": "BUS", "route_id": route_id, "name": str(r.name), "fare_tk": fare, "online": online_mobile}
	var arr := _tickets()
	arr.append(tk)
	if services != null: services.set_flag(SAVE_KEY, arr)
	if world != null and world.has_method("toast"):
		world.toast("🎫 Bus Ticket Booked: %s (TK %d)" % [str(r.name), fare])
	return {"ok": true, "ticket": tk}

func book_train_ticket(train_id: String, online_mobile: bool = true) -> Dictionary:
	var tr: Dictionary = {}
	for row in TRAIN_SCHEDULE:
		if str(row.id) == train_id: tr = row; break
	if tr.is_empty(): return {"ok": false, "reason": "Train not found"}
	var fare := int(tr.fare_tk)
	if services != null and not services.spend(fare):
		return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % fare}
	var tk := {"id": "TT_%s_%d" % [train_id, _tickets().size() + 1], "mode": "TRAIN", "train_id": train_id, "name": str(tr.name), "fare_tk": fare, "depart": str(tr.depart), "platform": int(tr.platform), "online": online_mobile}
	var arr := _tickets()
	arr.append(tk)
	if services != null: services.set_flag(SAVE_KEY, arr)
	if world != null and world.has_method("toast"):
		world.toast("🚆 Train Ticket: %s • Dep %s (TK %d)" % [str(tr.name), str(tr.depart), fare])
	return {"ok": true, "ticket": tk}

# Road grid coordinates before Layout11.warp. Each platform is by a vertical road.
const STOPS = {
	"Mirpur-10":Vector2(0,40),"Kazipara":Vector2(0,240),"Shewrapara":Vector2(0,440),
	"Agargaon":Vector2(0,740),"Farmgate":Vector2(0,1040),
	"Gabtoli":Vector2(-1200,240),"Technical":Vector2(-900,240),"Kallayanpur":Vector2(-700,240),
	"Shyamoli":Vector2(-500,240),"Mirpur-1":Vector2(-500,-60),
	"Shahbagh":Vector2(0,1340),"Gulistan":Vector2(300,1640),"Sadarghat":Vector2(300,1940),
	"Uttara":Vector2(0,-760),"Airport":Vector2(0,-1260),"Tongi":Vector2(0,-2060),
	"Sector 01 Mirpur":Vector2(-100,40),"Sector 03 Northline":Vector2(-100,-1860),
	"Konabari":Vector2(-100,-3160),"Sector 04 Madhabdi":Vector2(5300,3940),
	"Shekherchar":Vector2(5300,4340),"Dhaka Central":Vector2(-300,-160),
	"Chittagong":Vector2(5800,-2560),"Cox's Bazar Marine":Vector2(-4000,6840),
	"Keranihat":Vector2(6200,-3360),"Bandarban Base":Vector2(6200,-5260),
	"Comilla":Vector2(4500,-960),"Maijdee Town":Vector2(4500,1240),
	"Tangail":Vector2(-1800,-1860),"Bogura Twin Field":Vector2(-3400,-3060)
}
var platforms:Dictionary={}
var selected:=0
var stop_index:=0
var back_mode:="play"
var status:=""
var counter:=false
var direction:=1
var bus:Node3D
var sign_node:Label3D
var path:=PackedVector3Array()
var cursor:=0
var exit_requested:=false
var dwell:=0.0
var saved_layer:=0
var saved_mask:=0
var waiting:Dictionary={}
var wait_seconds:=0.0
var nearest_name:=""
var refresh_time:=0.0
var heading:=Vector3.FORWARD
var speed:=0.0

func setup_stops()->void:
	for key in STOPS:
		platforms[key]=world.city.layout.world(STOPS[key]+Vector2(-6.1,0))

func closest_stop(pos:Vector3,limit:float=INF)->String:
	var best:=""
	var d:=limit*limit
	for key in platforms:
		var dd:=pos.distance_squared_to(platforms[key])
		if dd<d:
			d=dd
			best=key
	return best

func on_foot()->bool:
	return world.indoor<0 and world.player.ride==null and not world.player.hero.seated and not world.player.hero.lying and world.phase!=2 and not world.encounter_w.active and not world.campus.travelling and not world.jobs.active()

func at_stop()->bool:
	return not nearest_name.is_empty() and on_foot() and world.player.position.distance_to(platforms[nearest_name])<=4.5

func ticket_index(id:String)->int:
	var arr:=_tickets()
	for i in arr.size():
		if arr[i] is Dictionary and arr[i].get("mode","")=="BUS" and arr[i].get("route_id","")==id:return i
	return -1

func minutes_to_departure(row:Dictionary,idx:int)->float:
	var now:=fposmod(float(world.clock)*60.0,60.0)
	var m:=60.0
	for dep in row.departs_min:
		var delta:=fposmod(float(dep)+idx*3.0-now,60.0)
		m=minf(m,0.0 if delta>=59.0 else delta)
	return m

func open_menu(origin:String,key:String="")->void:
	back_mode=origin
	counter=origin=="play"
	status=""
	if key.is_empty():key=closest_stop(world.player.position)
	if not BUS_ROUTES[selected].stops.has(key):
		for i in BUS_ROUTES.size():
			if BUS_ROUTES[i].stops.has(key):
				selected=i
				break
	stop_index=maxi(0,BUS_ROUTES[selected].stops.find(key))
	direction=-1 if stop_index==BUS_ROUTES[selected].stops.size()-1 else 1
	world.switch("bus_o")

func board_bus(route_id:String)->Dictionary:
	if not waiting.is_empty() or not riding_bus.is_empty() or not at_stop():return {"ok":false,"reason":"Stand at the bus stop"}
	if world.mode!="bus_o":return {"ok":false,"reason":"Open the bus counter"}
	var row:Dictionary=BUS_ROUTES[selected]
	if row.id!=route_id or row.stops[stop_index]!=nearest_name:return {"ok":false,"reason":"Go to selected stop"}
	if ticket_index(route_id)<0:return {"ok":false,"reason":"Buy a ticket first"}
	waiting={"route":selected,"stop":stop_index,"dir":direction}
	wait_seconds=maxf(3.0,minutes_to_departure(row,stop_index)/0.54)
	return {"ok":true}

func remove_bus()->void:
	if is_instance_valid(bus):bus.queue_free()
	bus=null
	waiting={}
	wait_seconds=0.0

func create_bus()->void:
	bus=Node3D.new()
	world.add_child(bus)
	world.city.model(bus,"bus",Vector3.ZERO,false)
	world.city.shadow(bus,3.1,10.0)

func stop_tick(dt:float)->void:
	refresh_time-=dt
	if refresh_time<=0.0:
		refresh_time=0.22
		nearest_name=closest_stop(world.player.position,85.0) if world.indoor<0 else ""
		if not nearest_name.is_empty():
			if not is_instance_valid(sign_node):
				sign_node=Label3D.new()
				sign_node.billboard=BaseMaterial3D.BILLBOARD_ENABLED
				sign_node.pixel_size=0.006
				sign_node.font_size=40
				sign_node.outline_size=10
				sign_node.modulate=Color("68e6ff")
				world.add_child(sign_node)
			sign_node.text="BUS  /  "+nearest_name
			sign_node.position=platforms[nearest_name]+Vector3.UP*2.8
		if is_instance_valid(sign_node):sign_node.visible=not nearest_name.is_empty()
	if waiting.is_empty():return
	var row:Dictionary=BUS_ROUTES[waiting.route]
	var key:String=row.stops[waiting.stop]
	if not at_stop() or nearest_name!=key or ticket_index(row.id)<0:
		remove_bus()
		return
	wait_seconds-=dt
	if wait_seconds>3.0:return
	if not is_instance_valid(bus):create_bus()
	var q:Vector2=STOPS[key]
	var dest:Vector2=STOPS[row.stops[waiting.stop+waiting.dir]]
	var dz:float=signf(dest.y-q.y) if dest.x==q.x else -1.0
	var here:Vector2=q+Vector2(-2.5,-dz*maxf(0.0,wait_seconds)*9.0)
	bus.position=world.city.layout.world(here)
	heading=bus.position.direction_to(world.city.layout.world(here+Vector2(0,dz)))
	bus.rotation.y=atan2(-heading.x,-heading.z)
	if wait_seconds>0.0:return
	var arr:=_tickets().duplicate(true)
	arr.remove_at(ticket_index(row.id))
	services.set_flag(SAVE_KEY,arr)
	direction=waiting.dir
	riding_bus={"route_id":row.id,"name":row.name,"stops":row.stops,"stop_idx":waiting.stop,"in_jam":false,"jam_timer":0.0,"route":waiting.route}
	waiting={}
	exit_requested=false
	dwell=1.5
	speed=0.0
	var p=world.player
	saved_layer=p.collision_layer
	saved_mask=p.collision_mask
	p.collision_layer=0
	p.collision_mask=0
	p.velocity=Vector3.ZERO
	p.sprint=false
	world.hud.reset_touches()
	if is_instance_valid(sign_node):sign_node.visible=false
	passenger(0.0,true)
	world.save()

func passenger(dt:float,instant:bool=false)->void:
	var p=world.player
	p.hero.visible=false
	p.position=bus.position
	p.yaw=bus.rotation.y
	var target:=bus.position+Vector3.UP*1.8
	var follow:=target+Vector3.UP*4.2+bus.basis.z*11.5
	p.camera.position=follow if instant else p.camera.position.lerp(follow,1.0-exp(-dt*7.0))
	p.camera.look_at(target,Vector3.UP)

func leg(a:String,b:String)->PackedVector3Array:
	var q:Vector2=STOPS[a]+Vector2(-2.5,0)
	var t:Vector2=STOPS[b]+Vector2(-2.5,0)
	var corners:Array[Vector2]=[]
	if q.x!=t.x:
		var cross_z:=roundf(q.y/100.0)*100.0
		corners.append(Vector2(q.x,cross_z))
		corners.append(Vector2(t.x,cross_z))
	corners.append(t)
	var out:=PackedVector3Array()
	for dest in corners:
		var count:=maxi(1,ceili(q.distance_to(dest)/10.0))
		for i in range(1,count+1):
			var sample_pos:=q.lerp(dest,float(i)/count)
			var y:float=maxf(world.city.layout.height(sample_pos),world.city.layout.deck(sample_pos)) if is_equal_approx(q.y,dest.y) else world.city.layout.height(sample_pos)
			out.append(world.city.layout.world(sample_pos,y))
		q=dest
	return out

func next_index()->int:
	var idx:int=riding_bus.stop_idx
	if idx+direction<0 or idx+direction>=riding_bus.stops.size():direction=-direction
	return idx+direction

func depart()->void:
	var r:=riding_bus
	path=leg(r.stops[r.stop_idx],r.stops[next_index()])
	cursor=0
	var route:Dictionary=BUS_ROUTES[r.route]
	r.in_jam=randf()<float(route.jam_chance)
	r.jam_timer=randf_range(2.0,4.5) if r.in_jam else 0.0

func get_off_bus()->Dictionary:
	if riding_bus.is_empty():return {"ok":false,"reason":"Not riding"}
	exit_requested=not exit_requested
	return {"ok":true,"pending":exit_requested}

func unload()->bool:
	var key:String=riding_bus.stops[riding_bus.stop_idx]
	var p=world.player
	for offset in [0.0,1.5,-1.5,3.0,-3.0,4.5,-4.5,6.0,-6.0,7.5,-7.5]:
		var pt:Vector3=world.city.layout.world(STOPS[key]+Vector2(-6.1,offset))
		if not p.free_spot(pt):continue
		p.position=pt
		p.collision_layer=saved_layer
		p.collision_mask=saved_mask
		p.hero.visible=true
		p.velocity=Vector3.ZERO
		p.view(0.0,true)
		riding_bus={}
		exit_requested=false
		path.clear()
		remove_bus()
		world.toast("Bus stop: "+key)
		world.save()
		return true
	return false

func tick(dt:float)->void:
	if riding_bus.is_empty():
		stop_tick(dt)
		return
	var r:=riding_bus
	if dwell>0.0:
		if exit_requested:
			if unload():return
			dwell=maxf(dwell,0.3)
			return
		dwell=maxf(0.0,dwell-dt)
		if dwell<=0.0:depart()
	elif r.in_jam:
		r.jam_timer-=dt
		if r.jam_timer<=0.0:r.in_jam=false
	else:
		var distance:=bus.position.distance_to(path[-1])
		var vmax:=13.0 if BUS_ROUTES[r.route].kind=="LOCAL" else 23.0
		speed=move_toward(speed,minf(vmax,sqrt(9.0*distance)+1.0),dt*4.5)
		var remaining:=dt*speed
		while remaining>0.0 and cursor<path.size():
			var target:=path[cursor]
			var gap:=bus.position.distance_to(target)
			if gap>0.001:heading=bus.position.direction_to(target)
			bus.position=bus.position.move_toward(target,remaining)
			if remaining<gap:break
			remaining-=gap
			cursor+=1
		bus.rotation.y=lerp_angle(bus.rotation.y,atan2(-heading.x,-heading.z),minf(1.0,dt*5.0))
		if cursor>=path.size():
			r.stop_idx=next_index()
			speed=0.0
			dwell=5.0
	passenger(dt)

func choose_route(step:int)->void:
	var key:String=BUS_ROUTES[selected].stops[stop_index]
	for i in BUS_ROUTES.size():
		selected=posmod(selected+step,BUS_ROUTES.size())
		if not counter or BUS_ROUTES[selected].stops.has(nearest_name):break
	var stops:Array=BUS_ROUTES[selected].stops
	stop_index=maxi(0,stops.find(key))
	direction=-1 if stop_index==stops.size()-1 else 1

func handle(k:String,h)->void:
	if k=="close":
		world.switch(back_mode)
		return
	var row:Dictionary=BUS_ROUTES[selected]
	var key:String=row.stops[stop_index]
	status=""
	match k:
		"bus_prev","bus_next":choose_route(1 if k=="bus_next" else -1)
		"bus_stop":
			stop_index=(stop_index+1)%row.stops.size()
			direction=-1 if stop_index==row.stops.size()-1 else 1
		"bus_dir":
			if stop_index>0 and stop_index<row.stops.size()-1:direction=-direction
		"bus_gps":
			if h.nav_h.set_waypoint(h.coord(platforms[key]),"BUS / "+key):
				world.switch("map" if back_mode=="map" else "play")
				world.toast("GPS: "+key)
		"bus_buy":
			var result:=book_bus_ticket(row.id,not counter)
			status="Ticket saved" if result.ok else str(result.reason)
			if result.ok:world.save()
		"bus_board":
			var result:=board_bus(row.id)
			if result.ok:world.switch("play")
			else:status=str(result.reason)

func draw_menu(h)->void:
	var row:Dictionary=BUS_ROUTES[selected]
	var key:String=row.stops[stop_index]
	var x:float=h.C.x-380.0
	var y:float=h.C.y-250.0
	var paid:=ticket_index(row.id)>=0
	var target:String=row.stops[-1] if direction>0 else row.stops[0]
	var delta:=minutes_to_departure(row,stop_index)
	var minute:=int(roundf(float(world.clock)*60.0+delta))%1440
	h.header("BUS COUNTER" if counter else "BUS TICKETS","%s   /   %d TK    •    Wallet %d TK"%[row.kind,row.fare_tk,world.coins],830,500)
	h.btn("bus_prev","<",x,y+134,60,50)
	h.btn("bus_next",">",x+700,y+134,60,50)
	h.txt(row.name,x+380,y+158,24,h.PAPER,h.FONT,1,620)
	h.txt("  /  ".join(row.stops),x+380,y+211,16,h.SKY,h.FONT,1,754)
	h.txt("FROM   "+key,x,y+255,21,h.PAPER,h.FONT,0,355)
	h.txt("TO   "+target,x+380,y+255,21,h.PAPER,h.FONT,0,370)
	if not counter:h.btn("bus_stop","CHANGE STOP",x,y+282,202,46,false,17)
	if stop_index>0 and stop_index<row.stops.size()-1:h.btn("bus_dir","REVERSE",x+383,y+282,155,46,false,17)
	h.txt("Next %02d:%02d    /    %d m to stop    /    %s"%[floori(minute/60.0),minute%60,roundi(world.player.position.distance_to(platforms[key])),"Ticket ready" if paid else "Single ride"],x,y+354,19,h.SEA)
	h.btn("bus_gps","GPS TO STOP",x,y+389,216,54,false,18)
	if not paid:h.btn("bus_buy","BUY  %d TK"%row.fare_tk,x+232,y+389,244,54,true,19)
	if paid and at_stop() and nearest_name==key:h.btn("bus_board","WAIT & BOARD",x+490,y+389,270,54,true,19)
	h.txt(status if status!="" else "Walk to the stop and tap BUS. Exit at any stop.",x,y+469,17,h.SUN)
