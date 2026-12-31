extends RefCounted
# E.2: furnished local interiors with proximity-gated services.
const Kit=preload("res://tools/mesh_kit.gd")
const WALL=Color("ded9cc")
const WOOD=Color("9d7354")
const TRIM=Color("345d64")
const FABRIC=Color("a6b8b0")
const IDS=[2,6,7,9,22,27]
const SHOPS={2:["Clothing","Electronics","Sports"],9:["Fruit","Fast Food","Restaurant"],22:["Books","Grocery","Restaurant"],27:["Restaurant"]}
var clerks:Array=[]
var g
var points:Array=[]
var cache:Dictionary={}
var routine_time:=0.
var customers:Array=[]
var venue_ai:=preload("res://scripts/venue_ai_i.gd").new()
var products:=preload("res://scripts/products23.gd").new()
const Catalog=preload("res://scripts/shop21.gd")
func box(k,p:Vector3,s:Vector3,c:Color,solid:bool=true):
	k.box(p.x,p.y,p.z,s.x,s.y,s.z,c,solid)
func table(k,x:float,z:float):
	box(k,Vector3(x,.78,z),Vector3(2,.12,1.1),WOOD)
	for a in [-.85,.85]:
		for b in [-.42,.42]:box(k,Vector3(x+a,.36,z+b),Vector3(.12,.72,.12),TRIM)
func counter(k,x:float,z:float,title:String):
	box(k,Vector3(x,.6,z),Vector3(3,1.2,.9),WOOD)
	k.signboard(x,2.5,z-.5,title,.38)
func shelf(k,x:float,z:float):
	box(k,Vector3(x,1.2,z),Vector3(3,2.4,.45),WOOD)
	for i in 4:
		box(k,Vector3(x,.12+i*.55,z+.25),Vector3(3,.07,.55),WOOD,false)
func build(id:int,unit:int=-1)->ArrayMesh:
	var k=Kit.new()
	box(k,Vector3(0,-.12,0),Vector3(24,.24,20),FABRIC)
	for s in [-1,1]:
		box(k,Vector3(s*12,2.2,0),Vector3(.24,4.4,20),WALL)
		box(k,Vector3(0,2.2,s*10),Vector3(24,4.4,.24),WALL)
	box(k,Vector3(0,4.5,0),Vector3(24,.2,20),WALL)
	k.signboard(0,3.4,9.65,"EXIT",.45)
	if id==27:
		shelf(k,-8,-9);counter(k,-8,-5,"ORDER FOOD")
		for x in [-7.,0.,7.]:
			for z in [0.,5.]:
				table(k,x,z)
				for side in [-1.,1.]:box(k,Vector3(x+side*1.35,.4,z),Vector3(.6,.8,.7),TRIM)
		table(k,7,-6.9)
		k.signboard(7,2.8,-9.6,"OWNER TABLE",.4)
	elif SHOPS.has(id):
		for x in [-8.,0.,8.]:
			shelf(k,x,-9.)
			counter(k,x,-5.,SHOPS[id][int((x+8)/8)].to_upper())
		for x in [-8.,8.]:
			for z in [1.,5.]:table(k,x,z)
	else:
		var studio:=unit>=0 and unit<3
		for x in ([-4.] if studio else [-4.,4.]):
			box(k,Vector3(x,2.2,-6),Vector3(.2,4.4,8),WALL)
		for x in ([-8.] if studio else [-8.,8.]):
			box(k,Vector3(x,.35,-6),Vector3(2.2,.7,3),WOOD)
			box(k,Vector3(x,.8,-6),Vector3(2.1,.2,2.9),FABRIC if unit<0 else Color.from_hsv(unit/12.,.35,.8))
			box(k,Vector3(x,.96,-7),Vector3(1.8,.16,.65),WALL,false)
			k.signboard(x,2.8,-9.6,"BEDROOM",.4)
		counter(k,0,-7.,"KITCHEN")
		table(k,0,-2.)
		box(k,Vector3(-7,.45,3),Vector3(3,.9,1.1),TRIM)
		box(k,Vector3(-7,1.05,2.55),Vector3(3,.9,.22),TRIM)
		box(k,Vector3(-7,1.2,6),Vector3(2.5,1.4,.18),Color("232a32"))
		k.signboard(7,2.8,9.6,"LIVING ROOM",.4)
		if unit>=0:
			k.signboard(0,3.3,9.6,"UNIT "+str(unit+1),.45)
			for i in 1+int(unit/3):
				box(k,Vector3(7,.65,1.+i*1.5),Vector3(1.4,1.3,.65),Color.from_hsv(unit/12.,.33,.64))
		elif id==6:k.signboard(7,2.8,5.,"UNIT RECEPTION",.4)
	return k.mesh()
func install(world,id:int):
	g=world
	venue_ai.leave()
	var unit:int=g.property23.unit if id==6 and g.property23.viewing else -1
	var cache_key:=str(id)+"_"+str(unit)
	if not cache.has(cache_key):cache[cache_key]=build(id,unit)
	var geo=MeshInstance3D.new()
	geo.name="FurnishedInterior20"
	geo.mesh=cache[cache_key]
	geo.material_override=g.city.room_material
	g.room.add_child(geo)
	g.city.signs(geo)
	g.campus.add_shapes(g.room,geo.mesh)
	points=[]
	if SHOPS.has(id):
		clerks.clear()
		for j in SHOPS[id].size():
			var x:float=-8.+j*8.
			points.append([Vector3(x,0,-3.8),SHOPS[id][j],"shop"])
			clerks.append(g.life.person(g.room,13+j,"Shopkeeper",Vector3(x,0,-6.2)))
			var kind:String=SHOPS[id][j]
			for i in Catalog.CATALOG[kind].size():
				products.display(g,g.room,Vector3(x-1.2+(i%7)*.4,.19+floori(i/7.0)*.55,-8.55),kind,i,Catalog.CATALOG[kind][i])
		customers.clear()
		if id==27:
			points.append([Vector3(7,0,-5.4), "PROPERTY OWNER","owner"])
			var owner=g.life.person(g.room,14,"Property owner",Vector3(7,0,-7.5))
			owner.seated=true;owner.pose(.1,0.)
		routine_time=0.
		for j in 3:
			customers.append(g.life.person(g.room,16+j,"Customer",Vector3(-5.9+j*8.,0,3.5)))
		venue_ai.enter(g,id,customers,clerks)

	else:
		points=[[Vector3(-8,0,-3.8),"REST","rest"],[Vector3(0,0,-5.8),"COOK MEAL / INGREDIENTS","cook"]]
	if id==6 and not g.property23.viewing:points.append([Vector3(7,0,3),"UNIT RECEPTION","units"])
	for p in points:g.label97(g.room,p[0]+Vector3.UP*1.8,p[1])
func near()->int:
	if not is_instance_valid(g) or g.indoor not in IDS:return -1
	for i in points.size():
		if g.player.position.distance_to(g.ROOM+points[i][0])<1.8:return i
	return -1
func label()->String:
	var i=near()
	return points[i][1] if i>=0 else ""
func use()->bool:
	var i=near()
	if i<0:return false
	var action:String=points[i][2]
	if action=="owner":g.property23.open(g,true);return true
	if action=="units":g.property23.open(g,false);return true
	if g.indoor==6 and not g.plus.val("flat") and not g.property23.viewing:
		g.toast("Purchase the apartment first")
		return true
	if action=="shop":
		g.shop21.open(g,points[i][1],clerks[i],g.city.shop_registry.legacy_id(g.indoor,i));return true
	match action:
		"rest":g.life.sleep_in()
		"book":
			if g.inventory.get("book",false):return true
			if not g.services11.spend(60):return true
			g.services11.store("book",true)
		"fruit":
			if not g.services11.spend(25):return true
			g.services11.adjust(g.player.identity,"fruit",1)
		"meal","cook":
			if action=="cook":
				var ingredient:=""
				for j in [0,1,3,7,8,9,10,11,12]:
					var k:="shop21_grocery_"+str(j)
					if g.services11.quantity(g.player.identity,k)>0:ingredient=k;break
				if ingredient!="":g.services11.adjust(g.player.identity,ingredient,-1)
				elif not g.services11.spend(40):g.toast("Need groceries or TK 40");return true
			elif not g.services11.spend(120):return true
			g.life.state.food=mini(100,g.life.state.food+40)
			g.player.hero.eat=3.
			g.player.hero.begin_interaction("eat",3.)
	g.save()
	g.toast("Completed: "+points[i][1])
	return true

func tick(dt:float):
	venue_ai.tick(dt)
