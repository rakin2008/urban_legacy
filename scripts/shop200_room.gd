extends RefCounted
const ROOM_ID:=1000
const Kit=preload("res://tools/mesh_kit.gd")
var g
var active_id:=""
var clerk
var last_worker:=""
var activity:=""
var greeted:=false
var greeting_count:=0
var counter:=Vector3(0,0,-3.8)
var product_models:=preload("res://scripts/products23.gd").new()
func nearby(world)->String:
	if world.indoor>=0 or world.player.ride:return ""
	var candidates:Array=world.city.shop_registry.nearby(world.player.position,3.2,1)
	if candidates.is_empty():return ""
	var id:String=candidates[0].id
	var cell:Vector2i=world.city.shop_registry.shops[id].cell
	return id if world.city.chunks.has(cell) and world.city.chunks[cell].get_meta("shop_id","")==id else ""
func minute()->int:return int(g.life.state.day)*1440+int(g.clock*60.)
func enter(world,id:String)->bool:
	if nearby(world)!=id or world.mode!="play":return false
	g=world
	if g.city.shop_registry.duty_worker(id,minute()).is_empty():
		g.toast("Closed / Open 08:00–22:00");return true
	g.jobs.cancel()
	g.entry_pos=g.player.position
	g.indoor=ROOM_ID
	active_id=id
	g.traffic.suspend()
	g.life.guests.clear()
	g.room=StaticBody3D.new()
	g.room.position=g.ROOM
	g.add_child(g.room)
	var row:Dictionary=g.city.shop_registry.shops[id]
	var category:String=g.city.shop_registry.TITLES[row.category]
	var k=Kit.new()
	var tint:=Color.from_hsv(float(posmod(int(id.substr(5))*17,100))/100.,.28,.76)
	var floor_tint:Color={"dhaka":Color("bec8c8"),"madhabdi":Color("afa18a"),"village":Color("ae9274"),"hill":Color("a9ae99"),"coast":Color("c3d6ce")}[row.region]
	g.room.set_meta("regional_finish",row.region)
	# Furnished 24 x 20 interior matches existing ROOM coordinate bounds and camera.
	k.box(0,-.12,0,24,.24,20,floor_tint)
	for side in [-1.,1.]:
		k.box(side*12,2.2,0,.24,4.4,20,tint.lightened(.3))
		k.box(0,2.2,side*10,24,4.4,.24,tint.lightened(.3))
	k.box(0,4.5,0,24,.2,20,tint)
	k.signboard(0,3.4,9.65,"EXIT",.45)
	k.signboard(0,2.9,-9.65,g.city.shop_registry.title(id).to_upper(),.42)
	k.box(0,.6,-5,3.6,1.2,.85,tint.darkened(.25))
	k.box(0,1.24,-5,3.8,.1,1.05,Color("c9c1ae"))
	for x in [-7.,0.,7.]:
		k.box(x,1.25,-8.8,3.1,2.5,.44,tint.darkened(.23))
		for j in 4:k.box(x,.2+j*.55,-8.35,3.1,.08,.65,Color("a49b86"))
	# Two side display zones leave the center aisle and exit open.
	var fixture: String=row.category
	g.room.set_meta("fixture_style",fixture)
	for x in [-7.,7.]:
		match fixture:
			"restaurant","tea":
				for z in [1.,5.]:
					g.interiors20.table(k,x,z)
					for side in [-1.,1.]:k.box(x+side*1.35,.4,z,.6,.8,.7,tint.darkened(.24))
			"grocery","supermarket","books":
				for z in [-1.,3.]:
					k.box(x,1.05,z,.16,2.1,2.7,tint.darkened(.22))
					for level in 4:k.box(x,.25+level*.5,z,1.8,.10,2.7,Color("c9c1ae"))
			"clothing":
				for z in [-1.,3.]:
					for side in [-1.,1.]:k.box(x,1.,z+side*1.15,.09,2.,.09,Color("757c7b"))
					k.box(x,1.93,z,.12,.12,2.45,Color("757c7b"))
					for i in 5:k.box(x,1.45,z-1.+i*.5,.52,.74,.13,tint.lightened(float(i)*.05))
			"produce":
				for z in [-1.,3.]:
					k.box(x,.43,z,2.5,.86,1.6,tint.darkened(.2))
					for edge in [-1.,1.]:k.box(x,.97,z+edge*.75,2.5,.22,.12,Color("98744f"))
			"electronics":
				for z in [-1.,3.]:
					k.box(x,.55,z,2.9,1.1,1.45,Color("414e55"))
					k.box(x,1.13,z,3.0,.08,1.55,Color("d3dbda"))
			"sports","travel":
				for z in [-1.,3.]:
					k.box(x,.32,z,2.6,.64,1.65,tint.darkened(.22))
					k.box(x,1.55,z,2.7,.12,1.55,Color("c9c1ae"))
					for edge in [-1.,1.]:k.box(x+edge*1.2,.92,z,.12,1.6,1.5,tint.darkened(.28))
	# Coarse fixture colliders, separate from shelves and decorative pieces.
	for x in [-7.,7.]:
		for z in ([1.,5.] if fixture in ["restaurant","tea"] else [-1.,3.]):
			k.solid(x,.7,z,2.6,1.4,1.55)
	k.solid(0,.6,-5,3.6,1.2,.85)
	var geo:=MeshInstance3D.new()
	geo.mesh=k.mesh();geo.material_override=g.city.room_material
	g.room.add_child(geo);g.city.signs(geo);g.campus.add_shapes(g.room,geo.mesh)
	var titles:Array=g.shop21.CATALOG[category]
	for i in titles.size():
		var bay:=floori(float(i)/8.)
		var slot:=i%8
		product_models.display(g,g.room,Vector3(-8.15+bay*7.+(slot%4)*.68,.25+floori(float(slot)/4.)*.55,-8.1),category,i,titles[i])
	clerk=g.life.person(g.room,13,"Shopkeeper",Vector3(0,0,-6.2))
	last_worker="";greeted=false;greeting_count=0
	update_worker(0.)
	g.label97(g.room,counter+Vector3.UP*1.8,"SHOP")
	g.scene_light.position=g.ROOM+Vector3(0,4.35,-1)
	g.scene_light.visible=true
	g.lighting()
	g.respawn(g.ROOM+Vector3(0,0,4.93))
	g.arrange()
	g.switch("play")
	g.toast("Approach the counter / USE")
	return true
func update_worker(dt:float):
	if active_id.is_empty() or not is_instance_valid(clerk):return
	var row:Dictionary=g.city.shop_registry.shops[active_id]
	var worker:String=g.city.shop_registry.duty_worker(active_id,minute())
	if worker.is_empty():worker=row.workers[1] # finish an active visit at closing
	if worker!=last_worker:
		last_worker=worker
		var slot:int=row.workers.find(worker)
		clerk.change_kit(posmod(int(active_id.substr(5))+slot*5,15))
		clerk.set_meta("worker_key",worker)
		for child in clerk.get_children():
			if child is Label3D:child.text="Staff "+active_id.substr(5)+" / "+["Morning","Evening","Relief"][slot]
	var state:Dictionary=g.city.shop_registry.worker_state(active_id,row.workers.find(worker),minute())
	activity=state.activity if state.on_duty else "serve"
	var target:=Vector3(0,0,-7.35 if activity=="stock" else -6.2)
	var walk:bool=target.distance_to(clerk.position)>.14
	if walk:
		var delta:Vector3=target-clerk.position
		clerk.rotation.y=atan2(-delta.x,-delta.z)
	else:
		clerk.rotation.y=0. if activity=="stock" else PI
	clerk.position=clerk.position.move_toward(target,dt*.85)
	var close:bool=g.player.position.distance_to(g.ROOM+counter)<2.5
	if not close:greeted=false
	if close and not walk and activity=="serve" and not greeted:
		greeted=true;greeting_count+=1
		clerk.begin_interaction("greet",1.0)
	clerk.lifestyle_pose="" if walk else ("handover" if activity=="stock" else "write" if activity=="write" else "")
	clerk.pose(dt,.85 if walk else 0.)
func tick(dt:float):
	if not active_id.is_empty() and g.mode=="play":update_worker(dt)
func at_counter()->bool:return not active_id.is_empty() and g.player.position.distance_to(g.ROOM+counter)<1.85
func interact()->bool:
	if active_id.is_empty():return false
	if at_counter():
		var row:Dictionary=g.city.shop_registry.shops[active_id]
		g.shop21.open(g,g.city.shop_registry.TITLES[row.category],clerk,active_id,true)
	elif g.player.position.z>7.38:g.transition(-4)
	else:g.toast("Approach the counter or exit")
	return true
func leave():
	active_id="";clerk=null;last_worker="";activity="";greeted=false
