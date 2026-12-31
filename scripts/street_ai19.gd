extends RefCounted
# Stable local residents across the 15 km map. Only the closest pooled avatars render.
const NAMES=["Amin","Rupa","Mithun","Sadia","Imran","Nusrat","Shuvo","Mina","Asif","Rima","Nayeem","Farzana","Rasel","Tania","Jamal","Lamia","Habib","Sumi","Rafiq","Nila"]
const ROLES=[["Office worker","Student","Shop assistant","Local resident"],["Farmer","Shop assistant","Student","Local resident"],["Guide","Tea grower","Local resident","Student"],["Nature guide","Local resident","Visitor","Shop assistant"],["Fisher","Visitor","Shop assistant","Local resident"]]
const MAX_MEMORIES=2048
const FAMILY_MAP:=[3,1,4,5,6,2,7,8,9,11]
var steering:=preload("res://scripts/npc_steering.gd").new()
var active_events:Array=[]
var g
var pool:Array=[]
var tags:Array=[]
var props:Array=[]
var slots:Dictionary={}
var current:Dictionary={}
var routes:Dictionary={}
var memories:Dictionary={}
var refresh_timer:=1.0
var last_center:=Vector2i(9999,9999)
var last_player:=Vector3(99999,0,0)
var last_minute:=-1
var initialized:=false
var talk_key:=""
var reply:=""
var greeted:Dictionary={}
var greeting_cooldown:=0.
var meetup:Dictionary={}
# Short reciprocal civilian conversations; at most one partner per actor.
var peer_pairs:Dictionary={}
var peer_of:Dictionary={}
var peer_cooldown:Dictionary={}
var peer_memory:Dictionary={}
var peer_timer:=0.
var bump_cooldown:Dictionary={}
const PEER_LIMIT:=256
const MEETUP_MINUTES:=90
const MEETUP_TRUST:=2
func notify_event(kind:String,pos:Vector3,radius:float):
	var k:=kind.to_lower()
	if k in ["storm","rain","crime","police_siren","fight","crash","crossing_close"]:
		var dur:=14.0 if k in ["storm","rain"] else 9.0
		steering.push_event(active_events,k,pos,radius,dur)
func date_index(minute:int)->int:return floori(float(minute)/1440.)
func save_meetup():
	g.plus.put("street_meetup_i",meetup.duplicate(true))
	g.save()
func active_meetup()->bool:
	return not meetup.is_empty() and int(meetup.get("until",-1))>now()
func can_start_meetup(data:Dictionary)->bool:
	return not active_meetup() and int(data.get("trust",data.get("bond",0)))>=MEETUP_TRUST and data.activity not in ["work","home","meal"] and int(memories.get(data.key,{}).get("meetup_day",-1))!=date_index(now())
func start_meetup(data:Dictionary)->bool:
	if not can_start_meetup(data):return false
	if not slots.has(data.key):return false
	var actor=pool[slots[data.key]]
	if not actor.visible or actor.position.distance_to(g.player.position)>3.0:return false
	# Choose a nearby point on this resident's already-validated sidewalk segment.
	var a:Vector2=data.a
	var b:Vector2=data.b
	var pos:Vector2=g.city.layout.logical(Vector2(actor.position.x,actor.position.z))
	var factor:=clampf((pos-a).dot(b-a)/maxf(.01,a.distance_squared_to(b)),0.,1.)
	var end:=clampf(factor+(.40 if factor<.5 else -.40),.05,.95)
	meetup={"key":data.key,"name":data.name,"factor":end,"until":now()+MEETUP_MINUTES,"day":date_index(now())}
	save_meetup()
	talk_key=""
	g.switch("play")
	# Force the local controller to use the invitation destination immediately.
	refresh(g.player.position,true)
	g.toast("Walk with "+str(data.name)+" to the meeting point.")
	return true
func cancel_meetup():
	if meetup.is_empty():return
	meetup.clear()
	save_meetup()
	refresh_timer=1.
func meetup_target(data:Dictionary)->Vector3:
	var a:Vector2=data.a
	var b:Vector2=data.b
	return g.city.layout.world(a.lerp(b,clampf(float(meetup.get("factor",.5)),.05,.95)))
func resolve_meetup(p:Vector3):
	if meetup.is_empty():return
	if not active_meetup():
		cancel_meetup()
		if g.mode=="play":g.toast("Your neighbour had to leave. Try another day.")
		return
	if g.mode!="play" or g.player.ride or g.story or g.jobs.active() or g.indoor>=0:return
	var key:String=meetup.key
	if not slots.has(key) or not current.has(key):return
	var n=pool[slots[key]]
	var dest:=meetup_target(current[key])
	if not n.visible or n.position.distance_to(dest)>1.1 or p.distance_to(dest)>2.8:return
	var old:Dictionary=memories.get(key,{}).duplicate()
	old["meetup_day"]=date_index(now())
	old["meetups"]=int(old.get("meetups",0))+1
	old["trust"]=mini(100,int(old.get("trust",old.get("bond",0)))+1)
	old["bond"]=mini(100,int(old.get("bond",0))+1)
	old["last"]=now()
	memories[key]=old
	g.plus.put("street_ai19_memory",memories.duplicate(true))
	g.character_f.finish_activity("social","walk_"+key+"_"+str(date_index(now())),30)
	var name:String=meetup.name
	cancel_meetup()
	g.toast("Neighbourhood walk complete • "+name)

func setup(world,people:Array):
	g=world;pool=people
	for n in pool:
		n.badge("")
		tags.append(n.get_child(n.get_child_count()-1))
		n.provide_phone()
		var m:=BoxMesh.new();m.size=Vector3(.18,.025,.24)
		var book=g.prop(n.rig.wrist,m,Vector3(0,-.09,-.10),Color("a7b7c5"))
		var food_mesh:=SphereMesh.new();food_mesh.radius=.04;food_mesh.height=.08
		var food=g.prop(n.rig.wrist,food_mesh,Vector3(0,-.08,-.06),Color("b18b59"))
		book.visible=false;food.visible=false
		props.append([book,food])
func initialize():
	if initialized:return
	var saved=g.plus.val("street_ai19_memory",{})
	if saved is Dictionary:
		for k in saved:
			if memories.size()>=MAX_MEMORIES:break
			if saved[k] is Dictionary:memories[str(k)]=saved[k]
	var stored=g.plus.val("street_meetup_i",{})
	if stored is Dictionary and stored.has("key") and stored.has("until") and stored.has("factor") and stored.has("name"):
		meetup=stored.duplicate(true)
	var peers=g.plus.val("street_peer_i3",{})
	if peers is Dictionary:
		for key in peers:
			if peer_memory.size()>=PEER_LIMIT:break
			if peers[key] is Dictionary:peer_memory[str(key)]=peers[key]
	initialized=true
func now()->int:
	return int(g.life.state.day)*1440+int(g.clock*60.)
func seed_for(cell:Vector2i,slot:int)->int:
	return posmod((cell.x+75)*73856093+(cell.y+75)*19349663+slot*83492791,2147483647)
func density(cell:Vector2i)->int:
	var zone:int=g.city.layout.region(Vector2(cell)*100.+Vector2(50,50))
	return [5,3,3,2,3][zone]
func make_route(cell:Vector2i,j:int)->Dictionary:
	var layout=g.city.layout
	var seed:=seed_for(cell,j)
	var o:=Vector2(cell)*100.
	# Use one of four separate sidewalk/shoulder strips, not the road center.
	for attempt in 2:
		var side:=j%4
		# Coastal roads have exposed curb edges even where the outer shoulder is submerged.
		var edge:=9.45 if attempt==0 else 7.7
		if attempt==1 and layout.region(o+Vector2(50,50)) not in [3,4]:continue
		var lo:=18.+float(seed%9)
		var hi:=76.+float(seed%7)
		var a:=o+Vector2(edge,lo) if side==0 else (o+Vector2(100.-edge,lo) if side==1 else (o+Vector2(lo,edge) if side==2 else o+Vector2(lo,100.-edge)))
		var b:=o+Vector2(edge,hi) if side==0 else (o+Vector2(100.-edge,hi) if side==1 else (o+Vector2(hi,edge) if side==2 else o+Vector2(hi,100.-edge)))
		var safe:=true
		for k in 7:
			var p:=a.lerp(b,float(k)/6.)
			if not layout.inside(p) or layout.water_depth(p)>.10 or layout.round_distance(p)<32. or (layout.freedom(p)>.98 and layout.highway_distance(p)<15.):
				safe=false;break
		if not safe:continue
		var zone:int=layout.region(o+Vector2(50,50))
		var key:="%d:%d:%d"%[cell.x,cell.y,j]
		return {"key":key,"seed":seed,"zone":zone,"role":ROLES[zone][seed%4],"name":NAMES[seed%NAMES.size()]+" "+str(100+seed%900),"a":a,"b":b,"slot":j,"cell":cell}
	return {}
func cell_routes(cell:Vector2i)->Array:
	if not routes.has(cell):
		var records:Array=[]
		if cell.x>=-75 and cell.y>=-75 and cell.x<75 and cell.y<75:
			for j in density(cell):
				var route:=make_route(cell,j)
				if not route.is_empty():records.append(route)
		routes[cell]=records
	return routes[cell]
func state_at(route:Dictionary,minute:int)->Dictionary:
	var seed:int=route.seed
	var t:=posmod(minute+seed%65-32,1440)
	var day:=floori(float(minute)/1440.)
	var breakfast:=450+seed%40
	var lunch:=720+seed%45
	var dinner:=1080+seed%40
	var last_meal:=dinner-1440 if t<breakfast else (breakfast if t<lunch else (lunch if t<dinner else dinner))
	var hunger:=clampf(float(t-last_meal)*.20,0.,100.)
	var fatigue:=clampf(float(t-360)*.13,0.,100.)
	var social:=float(posmod(t+seed%180,200))*.44
	var memory:Dictionary=memories.get(route.key,{})
	if minute-int(memory.get("last",-5000))<120:social=maxf(0.,social-35.)
	var action:="walk"
	var phase:=posmod(int(floorf(float(t)/35.))+seed%11+day,6)
	if t<360 or t>=1340:action="home"
	elif (t>=breakfast and t<breakfast+22) or (t>=lunch and t<lunch+24) or (t>=dinner and t<dinner+24) or hunger>=88.:action="meal"
	elif fatigue>86.:action="rest"
	elif social>72.:action="social"
	elif t>=510 and t<1030 and phase in [0,1,2]:action="work"
	elif phase==3:action="phone"
	elif phase==4:action="read" if route.role=="Student" else "stretch"
	elif phase==5:action="social"
	var f:=.12+float(seed%67)*.01
	if action=="walk":f=.5+.40*sin(float(t)*.032+seed%41)
	elif action=="work":f=.82
	elif action in ["meal","rest","home"]:f=.08
	elif action=="social":f=.55
	var p:Vector2=route.a.lerp(route.b,f)
	# One additional city resident shares the original safe sidewalk. Both
	# independent residents visit the same meeting spot after work.
	if route.zone==0 and int(route.get("slot",-1)) in [0,4] and posmod(minute,1440)>=990 and posmod(minute,1440)<1020:
		action="social"
		p=Vector2(route.cell)*100.+Vector2(9.45,49.25 if route.slot==0 else 50.75)
	var out:=route.duplicate()
	if active_meetup() and meetup.key==route.key:
		action="walk"
		p=route.a.lerp(route.b,clampf(float(meetup.factor),.05,.95))
	out.merge({"activity":action,"hunger":hunger,"fatigue":fatigue,"social":social,"target":g.city.layout.world(p),"bond":int(memory.get("bond",0)),"trust":int(memory.get("trust",memory.get("bond",0))),"minute":minute},true)
	return out
func reset():
	last_center=Vector2i(9999,9999);last_player=Vector3(99999,0,0);refresh_timer=1.0
	for n in pool:n.visible=false
	slots.clear();current.clear();greeted.clear();peer_pairs.clear();peer_of.clear();peer_cooldown.clear();peer_timer=0.
func refresh(p:Vector3,force:bool=false):
	initialize()
	var c:Vector2i=g.city.layout.cell(Vector2(p.x,p.z))
	var minute:=now()
	if not force and c==last_center and minute==last_minute and p.distance_squared_to(last_player)<100.:return
	last_center=c;last_minute=minute;last_player=p
	# Limit cache and compute distant daily state on demand, without loading distant scene nodes.
	for key in routes.keys():
		if maxi(absi(key.x-c.x),absi(key.y-c.y))>1:routes.erase(key)
	var candidates:Array=[]
	for dx in range(-1,2):
		for dz in range(-1,2):
			for r in cell_routes(c+Vector2i(dx,dz)):
				var data:=state_at(r,minute)
				if data.activity=="home":continue
				var dist:float=p.distance_squared_to(data.target)
				if dist>105.*105.:continue
				data["distance"]=dist-(80. if slots.has(data.key) else 0.)
				candidates.append(data)
	candidates.sort_custom(func(a,b):return a.distance<b.distance)
	var limit:=mini(9 if g.city.lite else pool.size(),candidates.size())
	var next:Dictionary={}
	for i in limit:next[candidates[i].key]=candidates[i]
	for key in slots.keys():
		if not next.has(key):
			var idx:int=slots[key]
			pool[idx].visible=false
			slots.erase(key)
	var occupied:=slots.values()
	for key in next:
		if not slots.has(key):
			var idx:=-1
			for k in pool.size():
				if not occupied.has(k):idx=k;break
			if idx<0:continue
			slots[key]=idx;occupied.append(idx)
			var actor=pool[idx]
			actor.position=next[key].target
			actor.rotation.y=0.
			tags[idx].text=next[key].name
			var seed:int=next[key].seed
			# Stable face, outfit and scale even when a different pool slot is assigned.
			var profile:=12+seed%10
			var rig=actor.rig
			rig.profile=profile
			var face:int=rig.FACES[profile]
			rig.mat.set_shader_parameter("tile",Vector2(face%4,floori(face/4.)))
			rig.mat.set_shader_parameter("complexion",Color(rig.SKINS[face]))
			rig.mat.set_shader_parameter("warmth",.98 if face in [1,9,10,11] else 1.)
			rig.family=FAMILY_MAP[clampi(profile-12,0,FAMILY_MAP.size()-1)]
			rig.detail=-1
			rig.set_detail(1)
			actor.style=profile
			actor.scale=Vector3.ONE*(.89+.021*(seed%6))
			actor.change_kit(seed%6)
		current[key]=next[key]
		tags[slots[key]].text=next[key].name+(" • WALK" if active_meetup() and meetup.key==key else "")
	for key in current.keys():
		if not next.has(key):current.erase(key)
	for key in greeted.keys():
		if not next.has(key):greeted.erase(key)
func pair_key(a:String,b:String)->String:
	return a+"|"+b if a<b else b+"|"+a
func peer_eligible(key:String,p:Vector3)->bool:
	if g.mode!="play":return false
	if not slots.has(key) or not current.has(key):return false
	var n=pool[slots[key]]
	return n.visible and current[key].activity=="social" and n.position.distance_squared_to(p)>9. and not (active_meetup() and meetup.key==key)
func finish_peer(id:String,completed:bool):
	if not peer_pairs.has(id):return
	var pair:Dictionary=peer_pairs[id]
	for key in [pair.a,pair.b]:
		peer_of.erase(key)
		peer_cooldown[key]=35.
		if slots.has(key):
			var n=pool[slots[key]]
			n.speaking=false
			n.lifestyle_pose=""
	if completed:
		var old:Dictionary=peer_memory.get(id,{})
		if int(old.get("day",-1))!=date_index(now()):
			if not peer_memory.has(id) and peer_memory.size()>=PEER_LIMIT:
				var oldest:Variant=peer_memory.keys()[0]
				for k in peer_memory:
					if int(peer_memory[k].get("day",0))<int(peer_memory[oldest].get("day",0)):oldest=k
				peer_memory.erase(oldest)
			peer_memory[id]={"day":date_index(now()),"meetings":int(old.get("meetings",0))+1}
			g.plus.put("street_peer_i3",peer_memory.duplicate(true))
			g.save()
	peer_pairs.erase(id)
func tick_peers(dt:float,p:Vector3):
	for key in peer_cooldown.keys():
		peer_cooldown[key]=float(peer_cooldown[key])-dt
		if peer_cooldown[key]<=0.:peer_cooldown.erase(key)
	for id in peer_pairs.keys():
		var pair:Dictionary=peer_pairs[id]
		if not peer_eligible(pair.a,p) or not peer_eligible(pair.b,p):
			finish_peer(id,false);continue
		var a=pool[slots[pair.a]]
		var b=pool[slots[pair.b]]
		if a.position.distance_to(b.position)>3.2:
			finish_peer(id,false);continue
		pair.left=float(pair.left)-dt
		if pair.left<=0.:finish_peer(id,true)
	peer_timer+=dt
	if peer_timer<.5:return
	peer_timer=0.
	var keys:=slots.keys()
	keys.sort()
	for i in keys.size():
		var a:String=keys[i]
		if peer_of.has(a) or peer_cooldown.has(a) or not peer_eligible(a,p):continue
		var n=pool[slots[a]]
		for j in range(i+1,keys.size()):
			var b:String=keys[j]
			if peer_of.has(b) or peer_cooldown.has(b) or not peer_eligible(b,p):continue
			var other=pool[slots[b]]
			var distance:float=n.position.distance_to(other.position)
			if distance<.65 or distance>2.9:continue
			var ray:=PhysicsRayQueryParameters3D.create(n.position+Vector3.UP*1.2,other.position+Vector3.UP*1.2,1)
			if not n.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():continue
			var id:=pair_key(a,b)
			peer_pairs[id]={"a":a,"b":b,"left":8.}
			peer_of[a]=id;peer_of[b]=id
			break

func step(dt:float,p:Vector3,cars:Array):
	greeting_cooldown=maxf(0.,greeting_cooldown-dt)
	steering.advance_tick()
	steering.tick_events(active_events,dt)
	refresh_timer+=dt
	if refresh_timer>=.65:
		refresh_timer=0.;refresh(p)
	tick_peers(dt,p)
	var is_storm:bool=(g.weather_recovery_q!=null and bool(g.weather_recovery_q.npc_sheltering)) or not steering.strongest_event(active_events,p,["storm"]).is_empty()
	var is_rain:bool=(g.weather==2) or not steering.strongest_event(active_events,p,["rain"]).is_empty()
	for key in slots:
		if not current.has(key):continue
		var idx:int=slots[key]
		var data:Dictionary=current[key]
		var n=pool[idx]
		var pos:Vector3=n.position
		n.visible=pos.distance_squared_to(p)<76.*76.
		if not n.visible:continue
		var dest:Vector3=data.target
		var dodging:=false
		var watching:=false
		var sheltering:=false
		var look_active:=false
		var look_pos:=Vector3.ZERO
		var cd:float=maxf(0.,float(bump_cooldown.get(key,0.))-dt)
		bump_cooldown[key]=cd
		# 1. Event bus reactions (fight, crime, crash, police_siren, crossing_close)
		var danger_ev:Dictionary=steering.strongest_event(active_events,pos,["fight","crime","crash","police_siren"])
		if not danger_ev.is_empty():
			var ev_kind:String=str(danger_ev.get("kind",""))
			var ev_pos:Vector3=danger_ev.get("pos",pos)
			var ev_r:float=maxf(1.0,float(danger_ev.get("radius",18.0)))
			var ev_d:float=pos.distance_to(ev_pos)
			var away:=Vector3(pos.x-ev_pos.x,0,pos.z-ev_pos.z)
			if ev_d<ev_r*0.72:
				if away.length_squared()>.01:
					dest=pos+away.normalized()*3.2
					dodging=true
				look_pos=ev_pos+Vector3.UP*1.4
				look_active=true
			elif ev_kind in ["fight","crash"]:
				watching=true
				dest=pos
				look_pos=ev_pos+Vector3.UP*1.4
				look_active=true
		var rail_ev:Dictionary=steering.strongest_event(active_events,pos,["crossing_close"])
		if not dodging and not rail_ev.is_empty():
			var r_pos:Vector3=rail_ev.get("pos",pos)
			var away_r:=Vector3(pos.x-r_pos.x,0,pos.z-r_pos.z)
			if away_r.length_squared()>.01 and pos.distance_to(r_pos)<16.0:
				dest=pos+away_r.normalized()*2.4
				dodging=true
				look_pos=r_pos+Vector3.UP*1.5
				look_active=true
		# 2. Storm sheltering (weather_recovery_q.npc_sheltering or storm event)
		if not dodging and not watching and is_storm:
			var shelter_pt:Vector3=steering.shelter_edge_target(pos,g.city.layout)
			if shelter_pt.distance_to(pos)<18.0:
				dest=shelter_pt
				sheltering=true
		# 3. Vehicle & sprinting-player dodge
		if not dodging:
			for car in cars:
				if not car.visible:continue
				var future:Vector3=car.position+car.velocity*.42
				if future.distance_squared_to(pos)<8. and car.velocity.length_squared()>4.:
					var away:=Vector3(pos.x-future.x,0,pos.z-future.z)
					if away.length_squared()>.01:
						dest=pos+away.normalized()*1.25
						dodging=true
						watching=false
						look_pos=car.position+Vector3.UP*1.1
						look_active=true
						if cd<=0. and car.position.distance_squared_to(pos)<5.3:
							bump_cooldown[key]=1.6
		if not dodging and not g.player.ride and g.player.velocity.length_squared()>14. and pos.distance_squared_to(p)<1.4:
			var step_away:=Vector3(pos.x-p.x,0,pos.z-p.z)
			if step_away.length_squared()>.01:
				dest=pos+step_away.normalized()*1.05
				dodging=true
				watching=false
				look_pos=p+Vector3.UP*1.5
				look_active=true
				if cd<=0.:bump_cooldown[key]=1.2
		var chatting:bool=peer_of.has(key) and not dodging and not watching and not sheltering and dest==data.target
		if chatting:
			var pair:Dictionary=peer_pairs[peer_of[key]]
			var other:String=pair.b if pair.a==key else pair.a
			var partner=pool[slots[other]]
			var facing:Vector3=partner.position-pos
			n.rotation.y=lerp_angle(n.rotation.y,atan2(-facing.x,-facing.z),minf(1.,dt*6.))
			dest=pos
			look_pos=partner.position+Vector3.UP*1.5
			look_active=true
		elif not look_active and pos.distance_squared_to(p)<5.5*5.5:
			look_pos=p+Vector3.UP*1.5
			look_active=true
		if watching:
			var face_ev:=Vector3(look_pos.x-pos.x,0,look_pos.z-pos.z)
			if face_ev.length_squared()>.04:
				n.rotation.y=lerp_angle(n.rotation.y,atan2(-face_ev.x,-face_ev.z),minf(1.,dt*5.))
		var nav_dest:Vector3=dest
		if not dodging and not watching and not sheltering and dest.distance_squared_to(pos)>36.:
			nav_dest=steering.sidewalk_corner_steer(pos,dest,g.city.layout)
		var horizontal:=Vector3(dest.x-pos.x,0,dest.z-pos.z)
		var walking:=horizontal.length()>.18 and not watching
		if walking:
			var base_spd:float=1.15+float(int(data.seed)%5)*.16
			var move_spd:float=2.4 if dodging else (2.05 if sheltering else (base_spd*1.35 if is_rain else base_spd))
			var sample_rays:bool=steering.should_sample(idx,3)
			var steer_dir:Vector3=steering.steer_direction(n,nav_dest,pool,2.2,1.1,1,1.0,[],sample_rays)
			if steer_dir.length_squared()<.0001:
				steer_dir=Vector3(nav_dest.x-pos.x,0,nav_dest.z-pos.z).normalized()
			var step_dist:float=minf(horizontal.length(),dt*move_spd)
			var next_pos:Vector3=pos+steer_dir*step_dist
			next_pos.y=g.city.layout.surface(next_pos)
			n.position=next_pos
			n.rotation.y=lerp_angle(n.rotation.y,atan2(-steer_dir.x,-steer_dir.z),minf(1.,dt*6.))
		n.set_meta("look_target",look_pos if look_active else n.position+Vector3.UP*1.5)
		n.set_meta("has_look_target",look_active)
		n.set_meta("sheltering",sheltering)
		n.phone_mode=1 if not walking and not dodging and not watching and not sheltering and data.activity=="phone" else 0
		n.read_book=not walking and not dodging and not watching and not sheltering and data.activity=="read"
		n.lifestyle_pose="dodge" if (dodging or sheltering) else ("stretch" if not walking and not watching and data.activity=="stretch" else ("chat" if not walking and not watching and data.activity=="social" else ""))
		n.speaking=chatting and (int(float(peer_pairs[peer_of[key]].left)*.5)%2==0)==(peer_pairs[peer_of[key]].a==key)
		if chatting:n.lifestyle_pose="chat" if n.speaking else ""
		if not walking and not dodging and not watching and not sheltering and data.activity=="meal" and n.eat<=0.:n.eat=1.4
		elif walking or dodging or watching or sheltering or data.activity!="meal":n.eat=0.
		props[idx][0].visible=n.read_book
		props[idx][1].visible=not walking and not dodging and not watching and not sheltering and data.activity=="meal"
		n.pose(dt,minf(2.,pos.distance_to(n.position)/maxf(dt,.001)))
	resolve_meetup(p)
	if greeting_cooldown<=0. and g.mode=="play" and g.caller<0 and g.closest()<0:
		var key:=near()
		if not key.is_empty() and not greeted.has(key):
			greeted[key]=true;greeting_cooldown=20.
			g.toast(current[key].name+" • Hello! CHAT to reply.")
func near()->String:
	if not initialized or not g or not g.traffic.visible or g.indoor>=0 or g.player.ride or g.story or g.jobs.active() or g.cases.active() or g.tracking() or g.local98.danger():return ""
	var best:=2.4*2.4
	var found:=""
	for key in slots:
		var actor=pool[slots[key]]
		var dist:float=actor.position.distance_squared_to(g.player.position)
		if actor.visible and dist<best:best=dist;found=key
	return found
func begin_chat(key:String):
	if key.is_empty() or key!=near():return
	talk_key=key
	var data:Dictionary=current[key]
	reply="Hello! "+("Good to see you again." if data.bond>0 else "I live near here.")
	g.switch("street_chat19")
	g.player.hero.begin_interaction("greet",1.5)
	if g.sound!=null:
		var bn_greet:String="আরে আবার দেখা হলো! কেমন আছেন?" if data.bond>0 else "হ্যালো! আমি এই এলাকাতেই থাকি।"
		g.sound.say_npc("commuter",bn_greet,absi(key.hash()))
func command(k:String):
	if k in ["close","street_bye"]:
		talk_key="";g.switch("play");return
	if talk_key.is_empty() or not current.has(talk_key):return
	var data:Dictionary=current[talk_key]
	if k=="street_day":reply="I'm "+str(data.role).to_lower()+". Today: "+str(data.activity)+"."
	elif k=="street_walk":
		if not start_meetup(data):reply="Maybe after we know each other better, when I am free."
		return
	elif k=="street_cancel_walk":
		cancel_meetup()
		reply="No problem. See you another day."
		return
	elif k=="street_area":reply=["City streets and local shops.","Fields and village markets.","Hill paths and tea gardens.","Woodland trails and nearby settlements.","Coastal walks and local markets."][int(data.zone)]
	else:return
	var old:Dictionary=memories.get(talk_key,{"bond":0})
	if not memories.has(talk_key) and memories.size()>=MAX_MEMORIES:
		var oldest:Variant=memories.keys()[0]
		for key in memories:
			if int(memories[key].get("last",0))<int(memories[oldest].get("last",0)):oldest=key
		memories.erase(oldest)
	var today:=date_index(now())
	# Daily caps prevent repeatedly tapping the same NPC to grind trust.
	var first_today:=int(old.get("reply_day",date_index(int(old.get("last",-1440)))))!=today
	var extra:=1 if first_today and g.character_f.boosted("social") else 0
	data["trust"]=mini(100,int(old.get("trust",old.get("bond",0)))+(1+extra if first_today else 0))
	data.bond=mini(100,int(old.get("bond",0))+1+extra)
	old["trust"]=data.trust
	old["bond"]=data.bond
	old["last"]=now()
	old["reply_day"]=today
	old["reply_count"]=int(old.get("reply_count",0))+1
	memories[talk_key]=old
	g.plus.put("street_ai19_memory",memories.duplicate(true))
	if first_today:g.character_f.finish_activity("social","chat_"+talk_key+"_"+str(today),20)
	g.save()

func draw(h):
	if talk_key.is_empty() or not current.has(talk_key):return
	var data:Dictionary=current[talk_key]
	var x:float=h.C.x;var y:float=h.C.y
	h.header(data.name,"NEIGHBOURHOOD / "+data.role+" / TRUST "+str(data.get("trust",data.bond)),750,465)
	h.txt(reply,x,y-43,24,h.PAPER,h.FONT,1,650)
	h.btn("street_day","How is your day?",x-310,y+2,300,58,true)
	h.btn("street_area","Tell me about this area",x+10,y+2,300,58)
	if active_meetup() and meetup.key==talk_key:
		h.btn("street_cancel_walk","Cancel walk",x-310,y+84,300,58)
	elif can_start_meetup(data):
		h.btn("street_walk","Walk together",x-310,y+84,300,58,true)
	else:
		h.txt("Walk together / trust "+str(MEETUP_TRUST)+" and free time",x-160,y+113,20,h.SKY,h.FONT,1,300)
	h.btn("street_bye","See you",x+10,y+84,300,58)
func draw_meetup(h):
	if not active_meetup() or g.story or g.jobs.active() or g.indoor>=0 or g.player.ride:return
	var distance:=""
	if current.has(meetup.key):
		distance="  •  "+str(roundi(g.player.position.distance_to(meetup_target(current[meetup.key]))))+" m"
	h.panel(h.C.x-248,155,496,48,h.GLASS)
	h.txt("WALK WITH "+str(meetup.name)+distance,h.C.x-50,179,22,h.SEA,h.FONT,1,365)
	h.btn("cancel_meetup_i","CANCEL",h.C.x+144,158,100,42,false,18)

