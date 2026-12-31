extends Node3D
const Human=preload("res://scripts/human.gd")
const Vehicle=preload("res://scripts/vehicle.gd")
var people:=[]
var drivers:=[]
var occupants:=[]
var world
var city
var elapsed:=0.0
var path:=[]
var reset:=true
var conversations:={}
const COMMUTER_ROLES=["Office commuter","Delivery rider","Shopkeeper","Student traveler","Local driver"]
var commuter_state:Array=[]
var residents:=preload("res://scripts/street_ai19.gd").new()
var steering:=preload("res://scripts/npc_steering.gd").new()
var active_events:Array=[]
var turn_state:Array=[]
var turn_cooldown:Array=[]
var turned_cell:Array=[]
var lane_override:Array=[]

func notify_event(kind:String,pos:Vector3,radius:float):
	var k:=kind.to_lower()
	if k in ["storm","rain","crime","police_siren","fight","crash","crossing_close"]:
		var dur:=14.0 if k in ["storm","rain"] else 9.0
		steering.push_event(active_events,k,pos,radius,dur)
	if residents!=null and residents.has_method("notify_event"):
		residents.notify_event(kind,pos,radius)

func setup(game):
	world=game
	city=world.city
	for i in 20:
		var npc=Human.new()
		add_child(npc)
		npc.setup(city,[12,13,14,15,16,17,18,19,20,21,14][i%11])
		npc.scale*=.89+.021*(i%6)
		people.append(npc)
	residents.setup(world,people)
	for i in 16:
		var driver:=Vehicle.new()
		add_child(driver)
		driver.setup(world,[12,9,7,10,13,5,14,8,16,2,6,11,1,9,7,12][i],Vector3(12000+i*10,0,-140),true)
		drivers.append(driver)
		var worker=Human.new()
		driver.add_child(worker)
		worker.setup(city,12+i%10)
		worker.rig.driver=not driver.bike
		worker.seated=not driver.bike
		worker.position=driver.seat98()
		worker.pose(.5,0.,false,false,driver.bike)
		worker.shade.visible=false
		worker.rig.set_detail(2)
		var role:String=COMMUTER_ROLES[i%COMMUTER_ROLES.size()]
		worker.set_meta("civilian_i3_key","commuter_%d"%i)
		worker.set_meta("civilian_i3_role",role)
		commuter_state.append({"key":"commuter_%d"%i,"role":role,"activity":"commute"})
		occupants.append(worker)
		path.append(Basis(Vector3.UP,(i%4)*PI*.5))
		turn_state.append(0)
		turn_cooldown.append(0.0)
		turned_cell.append(Vector2i(9999,9999))
		lane_override.append(-1)

func suspend():
	residents.reset()
	visible=false
	for car in drivers:
		car.collision_layer=0
		car.collision_mask=0
		car.visible=false
	reset=true

func reset_at(p:Vector3):
	suspend()
	visible=true
	step(0,p,world.vehicles)

func _base_lane(i:int)->float:
	var lane:float=-5.32 if (i%3==0 or i%4==1) else -2.13
	if i<lane_override.size() and int(lane_override[i])>=0:
		lane=-5.32 if int(lane_override[i])==0 else -2.13
	if i>=8:lane+=(-100 if i<12 else 100)
	return lane

func populate(i:int,center:Vector3,p:Vector3,cars:Array):
	var car=drivers[i]
	var frame:Basis=path[i]
	if i<turn_state.size():
		turn_state[i]=0
		turn_cooldown[i]=0.0
		turned_cell[i]=Vector2i(9999,9999)
		lane_override[i]=-1
	var lane:float=_base_lane(i)
	car.park()
	car.rotation.y=frame.get_euler().y
	car.set_meta("blinker","")
	car.set_meta("yielding_siren",false)
	for attempt in 6:
		var z:float=fposmod(23+i*47+37*attempt,211)-101 if reset else 91+11*attempt
		var logical:=center+frame*Vector3(lane,0,z)
		var pt:Vector3=city.layout.world(Vector2(logical.x,logical.z))
		if absf(pt.x)>7492 or absf(pt.z)>7492 or p.distance_squared_to(pt)<625:continue
		var clear:=true
		for other in drivers+cars:
			if other!=car and other.visible and other.position.distance_squared_to(pt)<95:
				clear=false
				break
		if not clear:continue
		car.position=pt
		car.repair()
		car.collision_layer=2
		car.collision_mask=7
		car.visible=true
		car.idle=0
		return
	car.visible=false
	car.collision_layer=0
	car.collision_mask=0

func _near_closing_rail(pos:Vector3)->bool:
	if world.rail_crossing_o==null:return false
	for row in world.rail_crossing_o.crossings:
		if int(row.state) in [world.rail_crossing_o.State.CLOSING,world.rail_crossing_o.State.CLOSED,world.rail_crossing_o.State.TRAIN_PASSING]:
			if pos.distance_to(row.pos)<=28.0:return true
	return false

func step(dt:float,p:Vector3,vehicles:Array):
	if not visible:return
	elapsed+=dt
	steering.tick_events(active_events,dt)
	var q:Vector2=city.layout.logical(Vector2(p.x,p.z))
	var center:=Vector3(100*roundi(q.x/100),0,100*roundi(q.y/100))
	residents.step(dt,p,vehicles+drivers)
	var others:=drivers+vehicles+[world.player]
	# Matches city.gd:277 (fmod(seconds, 20)/20) and streets.gdshader:96.
	var sig_phase:float=fmod(elapsed,20.0)/20.0
	var is_storm:bool=(world.weather_recovery_q!=null and bool(world.weather_recovery_q.npc_sheltering)) or not steering.strongest_event(active_events,p,["storm"]).is_empty()
	var is_rain:bool=(world.weather==2) or not steering.strongest_event(active_events,p,["rain"]).is_empty()
	var weather_mult:float=0.58 if is_storm else (0.78 if is_rain else 1.0)
	var police_active:bool=world.police_ai!=null and bool(world.police_ai.siren_active) and is_instance_valid(world.police_ai.patrol_car) and world.police_ai.patrol_car.visible
	var police_pos:Vector3=world.police_ai.patrol_car.position if police_active else Vector3.ZERO
	for i in drivers.size():
		var car=drivers[i]
		var frame:Basis=path[i]
		if i<turn_cooldown.size():
			turn_cooldown[i]=maxf(0.0,float(turn_cooldown[i])-dt)
		if city.lite and i>=9:
			car.visible=false
			car.collision_layer=0
			car.collision_mask=0
			continue
		var cq:Vector2=city.layout.logical(Vector2(car.position.x,car.position.z))
		var loc:Vector3=frame.inverse()*(Vector3(cq.x,0,cq.y)-center)
		if reset or not car.visible or absf(loc.x)>145 or loc.z< -126 or loc.z>171 or (car.idle>12 and car.position.distance_to(p)>45):
			populate(i,center,p,vehicles)
			if not car.visible:continue
			cq=city.layout.logical(Vector2(car.position.x,car.position.z))
			loc=frame.inverse()*(Vector3(cq.x,0,cq.y)-center)
		var dz:=fposmod(loc.z+50,100.)-50.
		var axis_ns:bool=absf(frame.z.z)>0.5
		var red:bool=(sig_phase<0.5)==axis_ns
		var amber:bool=(sig_phase>=0.43 and sig_phase<0.5) if axis_ns else (sig_phase>=0.93)
		var want:float=minf(car.spec[6]*.61,6.41+1.41*(i%5))*weather_mult
		if (red or amber) and dz>10 and dz<33:
			want=minf(want,maxf(0,(dz-12-car.spec[3]*.5)*(1.19 if red else 0.95)))
		var rail_stop:bool=world.rail_crossing_o.should_stop_vehicle(car.position)
		if rail_stop:
			want=0.
		elif _near_closing_rail(car.position):
			want=minf(want,2.1)
		# Yield/slow for nearby active police siren
		var siren_ev:Dictionary=steering.strongest_event(active_events,car.position,["police_siren"])
		var yielding_siren:bool=(police_active and car.position.distance_to(police_pos)<34.0) or not siren_ev.is_empty()
		var yield_shift:float=0.0
		if yielding_siren:
			want=minf(want,2.2)
			yield_shift=1.05
		# Randomized intersection turns with blinkers
		var blinker:String=""
		var icell:=Vector2i((cq/100.0).floor())
		if not rail_stop and not yielding_siren and dz>12.0 and dz<28.0 and float(turn_cooldown[i])<=0.0 and turned_cell[i]!=icell:
			var roll:int=posmod(i*17+icell.x*13+icell.y*29+int(elapsed/18.0),10)
			if roll==0:turn_state[i]=-1
			elif roll==1:turn_state[i]=1
			else:turn_state[i]=0
			turned_cell[i]=icell
		if yielding_siren:
			blinker="right"
		elif int(turn_state[i])<0 and dz>-8.0 and dz<28.0:
			blinker="left"
		elif int(turn_state[i])>0 and dz>-8.0 and dz<28.0:
			blinker="right"
		if int(turn_state[i])!=0 and dz>=-4.0 and dz<=8.0 and not rail_stop and not red:
			var turn_dir:float=float(turn_state[i])
			frame=frame.rotated(Vector3.UP,-turn_dir*PI*0.5)
			path[i]=frame
			turn_state[i]=0
			turn_cooldown[i]=7.5
		car.set_meta("blinker",blinker)
		car.set_meta("yielding_siren",yielding_siren)
		for item in others:
			if item==car or not item.visible:continue
			if item==world.player and item.ride:continue
			var rel:Vector3=frame.inverse()*(item.position-car.position)
			if rel.z< -26 or rel.z>-.04 or absf(rel.x)>5.5:continue
			var size_x:=.44
			var size_z:=.44
			if item!=world.player:
				var axes:Basis=frame.inverse()*item.basis
				size_x=(absf(axes.x.x)*item.spec[2]+absf(axes.z.x)*item.spec[3])*.5
				size_z=(absf(axes.x.z)*item.spec[2]+absf(axes.z.z)*item.spec[3])*.5
			if absf(rel.x)<car.spec[2]*.5+size_x+.2:
				want=minf(want,maxf(0,(-rel.z-car.spec[3]*.5-size_z-1.36)*1.3))
		if car.cooldown>0 or car.hp<=0:want=0
		var stopping:bool=car.speed>want+.2
		car.speed=move_toward(car.speed,want,dt*(15 if stopping else 4.63))
		car.idle=car.idle+dt if car.speed<.2 else 0
		# Blockage timeout recovery: shift lanes after stalling when not held by signal/rail/siren.
		if car.idle>6.5 and not red and not rail_stop and not yielding_siren and car.cooldown<=0 and car.hp>0:
			var cur_lane_idx:int=int(lane_override[i]) if int(lane_override[i])>=0 else (0 if (i%3==0 or i%4==1) else 1)
			lane_override[i]=1-cur_lane_idx
			car.idle=1.5
		var lane:float=_base_lane(i)+yield_shift
		var target:=center+frame*Vector3(lane,0,loc.z-10.)
		var ahead:Vector3=city.layout.world(Vector2(target.x,target.z))
		var direction:float=atan2(car.position.x-ahead.x,car.position.z-ahead.z)
		car.rotation.y=lerp_angle(car.rotation.y,direction,minf(1,dt*2.4))
		car.velocity=-car.basis.z*car.speed
		if dt>0:car.integrate(dt)
		car.lamps=world.clock>18 or world.clock<6 or world.weather==2 or is_storm
		car.update_lamps(dt,stopping or want<.2 or yielding_siren)
		var worker=occupants[i]
		var minute:int=posmod(int(roundf(world.clock*60.))+i*9,1440)
		var c_act:String="yield_siren" if yielding_siren else ("yield_signal" if (red and dz>10 and dz<33 and car.speed<.5) else ("yield_traffic" if (stopping and car.speed<.5) else ("commute" if (minute>=420 and minute<600) else ("return_home" if (minute>=1020 and minute<1260) else ("deliver" if i%3==1 else "errand")))))
		worker.set_meta("civilian_i3_activity",c_act)
		if i<commuter_state.size():commuter_state[i]["activity"]=c_act
		var distance:float=car.position.distance_squared_to(p)
		worker.visible=distance<(1600. if city.lite else 4100.) or car.bike
		if worker.visible and (distance<810. or car.bike):
			worker.pedalling=car.motor==0 and car.speed>.3
			worker.pose(dt,0.,false,false,car.bike)
			worker.shade.visible=false
	reset=false
