extends RefCounted
# Stable, offscreen-computable venue residents. Only actors in the entered room are rendered.
const NAMES=["Safa","Rafi","Tariq","Maliha","Anik","Nadia","Imran","Bithi","Mizan","Sumi","Rasel","Nishi"]
const VENUES=[2,9,22,27]
const ACTIVITIES=["browse","queue","phone","rest","meal","read"]
var g
var venue:=-1
var customers:Array=[]
var clerks:Array=[]
var books:Array=[]
var worker_ai:=preload("res://scripts/worker_ai_i.gd").new()
var worker_rows:Dictionary={}
var worker_minute:=-1
var rows:Dictionary={}
var talk_index:=-1
var reply:=""
var greeting:Dictionary={}
var update_timer:=1.
var last_minute:=-1
var steering:=preload("res://scripts/npc_steering.gd").new()
var active_events:Array=[]
var queue_timer:=0.
var queue_offset:=0
func notify_event(kind:String,pos:Vector3,radius:float):
	var k:=kind.to_lower()
	if k in ["alarm","storm","disturbance","crime","fight","crash","police_siren"]:
		steering.push_event(active_events,k,pos,radius,10.0)
	worker_ai.notify_event(kind,pos,radius)
func name_for(id:int,slot:int)->String:
	var idx:=VENUES.find(id)
	return NAMES[clampi(idx*3+slot,0,NAMES.size()-1)]
func key_for(id:int,slot:int)->String:return "venue_%d_%d"%[id,slot]
func minute()->int:return int(g.life.state.day)*1440+int(g.clock*60.)
func customer_state(id:int,slot:int,time:int)->Dictionary:
	var seed:=id*37+slot*101
	var local:=posmod(time+seed%41-20,1440)
	var hour:=float(local)/60.
	var phase:=posmod(floori(float(local)/35.)+slot+id,5)
	var hunger:=clampf(float(posmod(local-420,360))*.25,0.,100.)
	var activity:="browse"
	if hour<8. or hour>=21.:activity="away"
	elif id==27 and (hour>=11.5 and hour<14. or hour>=18. and hour<20. or hunger>75.):activity="meal"
	else:
		activity=["browse","queue","phone","rest","read"][phase]
	# Restaurant guests use a different aisle in front of the counter.
	var x:=-8.+float(slot)*8.+2.1
	var target:=Vector3(x,0,-3.8 if activity in ["browse","queue"] else .8 if activity in ["phone","read"] else 6.2)
	if id==27:
		x=-3.4+float(slot)*3.4
		target=Vector3(x,0,-3.0 if activity=="queue" else .9 if activity=="meal" else 3.2)
	return {"key":key_for(id,slot),"name":name_for(id,slot),"activity":activity,"target":target,"hunger":hunger,"available":activity!="away","minute":time}
func clerk_state(id:int,slot:int,time:int)->Dictionary:
	return worker_ai.active_worker(id,slot,time)
func refresh_workers():
	var t:=minute()
	if t==worker_minute:return
	worker_minute=t
	for j in clerks.size():
		var n=clerks[j]
		if not is_instance_valid(n):continue
		var data:=clerk_state(venue,j,t)
		if data.is_empty():continue
		var prior:Dictionary=worker_rows.get(j,{})
		if prior.get("key","")!=data.key:
			for child in n.get_children():
				if child is Label3D:child.text=data.name+" / Shopkeeper"
			n.change_kit(data.kit)
			n.set_meta("worker_key",data.key)
			n.set_meta("worker_name",data.name)
		worker_rows[j]=data
func enter(world,id:int,people:Array,staff:Array):
	g=world;venue=id;customers=people;clerks=staff
	talk_index=-1;greeting.clear();rows.clear();books.clear();last_minute=-1;update_timer=1.
	for j in customers.size():
		var n=customers[j]
		for child in n.get_children():
			if child is Label3D:child.text=name_for(id,j)+" / Visitor"
		n.provide_phone()
		var mesh:=BoxMesh.new();mesh.size=Vector3(.18,.025,.24)
		var book=g.prop(n.rig.wrist,mesh,Vector3(0,-.09,-.10),Color("a7b7c5"))
		book.visible=false;books.append(book)
		n.change_kit((id+j*5)%15)
	refresh()
	worker_minute=-1;worker_rows.clear();refresh_workers()
func leave():
	venue=-1;customers=[];clerks=[];worker_rows.clear();worker_minute=-1;books.clear();rows.clear();greeting.clear();talk_index=-1;reply=""
func refresh():
	if venue not in VENUES:return
	var t:=minute()
	if t==last_minute:return
	last_minute=t
	for j in customers.size():rows[j]=customer_state(venue,j,t)
func tick(dt:float):
	if venue not in VENUES or not is_instance_valid(g) or g.indoor!=venue or g.mode!="play":return
	steering.tick_events(active_events,dt)
	worker_ai.tick_events(dt)
	queue_timer+=dt
	if queue_timer>=9.0:
		queue_timer=0.
		queue_offset=(queue_offset+1)%maxi(1,customers.size())
	update_timer+=dt
	if update_timer>=.65:update_timer=0.;refresh()
	refresh_workers()
	var queue_slots:Array=[]
	for j in customers.size():
		if rows.has(j) and rows[j].available and rows[j].activity=="queue":
			queue_slots.append(j)
	for j in clerks.size():
		var n=clerks[j]
		if not is_instance_valid(n) or not worker_rows.has(j):continue
		var data:Dictionary=worker_rows[j]
		var base_dest:Vector3=data.target
		var reaction:String=worker_ai.reaction_for(str(data.activity),n.global_position)
		var dest:Vector3=base_dest+Vector3(0,0,-0.8) if reaction=="step_back" else base_dest
		var distance:float=n.position.distance_to(dest)
		n.position=n.position.move_toward(dest,dt*(1.1 if reaction=="step_back" else .8))
		n.lifestyle_pose="dodge" if reaction=="step_back" else ("write" if data.activity=="write" and distance<.15 else "handover" if data.activity=="stock" and distance<.15 else "")
		n.pose(dt,(1.1 if reaction=="step_back" else .8) if distance>.15 else 0.)
	for j in customers.size():
		var n=customers[j]
		if not is_instance_valid(n) or not rows.has(j):continue
		var data:Dictionary=rows[j]
		n.visible=data.available
		if not data.available:continue
		var dest:Vector3=data.target
		var ev:Dictionary=steering.strongest_event(active_events,n.global_position,["alarm","storm","disturbance","crime","fight","crash","police_siren"])
		var alarmed:bool=not ev.is_empty()
		n.set_meta("has_look_target",false)
		if data.activity=="queue" and queue_slots.size()>1:
			var q_idx:int=posmod(queue_slots.find(j)+queue_offset,queue_slots.size())
			var qx:float=-3.2+float(q_idx)*1.65 if venue==27 else -6.0+float(q_idx)*2.4
			dest=Vector3(qx,0,-3.0-float(q_idx)*0.45 if venue==27 else -3.6-float(q_idx)*0.42)
		if alarmed:
			var ev_pos:Vector3=ev.get("pos",g.ROOM)
			var away:Vector3=n.global_position-ev_pos
			away.y=0.
			if away.length_squared()>.04:
				dest=dest+away.normalized()*0.9
			dest.x=clampf(dest.x,-9.5,9.5)
			dest.z=clampf(dest.z,-6.5,7.2)
			n.set_meta("look_target",ev_pos)
			n.set_meta("has_look_target",true)
		elif g.player.position.distance_to(g.ROOM+dest)<1.15:
			dest.z+=1.4
		var diff:Vector3=dest-n.position
		var walk:=diff.length()>.14
		if walk:
			var sep:Vector3=steering.separation_force(n.global_position,customers,0.9,n)
			var move_dir:Vector3=(diff.normalized()+sep*0.4).normalized()
			n.rotation.y=lerp_angle(n.rotation.y,atan2(-move_dir.x,-move_dir.z),minf(1.,dt*6.))
			n.position=n.position+move_dir*minf(diff.length(),dt*(1.25 if alarmed else .95))
		elif g.player.position.distance_to(n.global_position)<4.5:
			n.set_meta("look_target",g.player.position+Vector3.UP*1.5)
			n.set_meta("has_look_target",true)
		n.phone_mode=1 if not walk and not alarmed and data.activity=="phone" else 0
		n.read_book=not walk and not alarmed and data.activity=="read"
		if j<books.size() and is_instance_valid(books[j]):books[j].visible=n.read_book
		n.lifestyle_pose="dodge" if alarmed else ("chat" if not walk and data.activity=="queue" else "stretch" if not walk and data.activity=="rest" else "")
		if not walk and not alarmed and data.activity=="meal":
			if n.eat<=0.:n.eat=1.4
		else:n.eat=0.
		n.pose(dt,(1.25 if alarmed else .95) if walk else 0.)
	var nearby:=near()
	if nearby>=0 and not greeting.has(nearby):
		greeting[nearby]=true
		g.toast(str(rows[nearby].name)+" • Hello! CHAT to reply.")
func near()->int:
	if not is_instance_valid(g) or g.indoor!=venue or venue not in VENUES:return -1
	var selected:=-1;var best:=1.75*1.75
	for j in customers.size():
		var n=customers[j]
		if not is_instance_valid(n) or not n.visible:continue
		var d:float=n.global_position.distance_squared_to(g.player.position)
		if d<best:selected=j;best=d
	return selected
func begin_chat(slot:int)->bool:
	if g.mode!="play" or slot<0 or slot!=near() or not rows.has(slot):return false
	talk_index=slot
	var row:Dictionary=rows[slot]
	var memories:Dictionary=g.plus.val("venue_ai_i_memory",{})
	var memory:Dictionary=memories.get(row.key,{})
	reply="Good to see you again." if int(memory.get("trust",0))>0 else "Hello! I come here often."
	g.switch("venue_chat_i")
	g.player.hero.begin_interaction("greet",1.5)
	if g.sound!=null:
		var bn_v:String="আবার দেখা হয়ে ভালো লাগল!" if int(memory.get("trust",0))>0 else "স্বাগতম! আমি এখানে প্রায়ই আসি।"
		g.sound.say_npc("shop" if venue in [2,9,22,27] else "commuter",bn_v,absi(str(row.key).hash()))
	return true
func command(k:String):
	if k in ["close","venue_bye"]:
		talk_index=-1;g.switch("play");return
	if talk_index<0 or not rows.has(talk_index):return
	var row:Dictionary=rows[talk_index]
	if k=="venue_day":
		reply="Today I am "+str(row.activity)+"."
	elif k=="venue_area":
		reply={2:"This market has clothes and electronics.",9:"The local market has fresh fruit and food.",22:"The mall has books, groceries and food.",27:"I like meeting friends at this restaurant."}.get(venue,"Nice to meet you.")
	else:return
	var memories:Dictionary=g.plus.val("venue_ai_i_memory",{})
	var old:Dictionary=memories.get(row.key,{}).duplicate()
	var today:=floori(float(minute())/1440.)
	if int(old.get("day",-1))!=today:
		old["trust"]=mini(100,int(old.get("trust",0))+1)
		old["day"]=today
		g.character_f.finish_activity("social","venue_"+str(row.key)+"_"+str(today),20)
	old["last_reply"]=k
	old["reply_count"]=int(old.get("reply_count",0))+1
	memories[row.key]=old
	g.plus.put("venue_ai_i_memory",memories)
	g.save()
func draw(h):
	if talk_index<0 or not rows.has(talk_index):return
	var row:Dictionary=rows[talk_index]
	var memories:Dictionary=g.plus.val("venue_ai_i_memory",{})
	var trust:int=memories.get(row.key,{}).get("trust",0)
	h.header(row.name,"VENUE VISITOR / TRUST "+str(trust),750,410)
	h.txt(reply,h.C.x,h.C.y-43,24,h.PAPER,h.FONT,1,650)
	h.btn("venue_day","How is your day?",h.C.x-310,h.C.y+2,300,58,true)
	h.btn("venue_area","Tell me about this place",h.C.x+10,h.C.y+2,300,58)
	h.btn("venue_bye","See you",h.C.x-150,h.C.y+84,300,58)
