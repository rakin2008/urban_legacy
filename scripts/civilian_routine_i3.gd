extends RefCounted
## Civilian staff at pre-existing authored service points.
## No relocation of mission actors, no closure of previously accessible services.
const ROOMS=[1,2,4,5,6,7,11,13,16,17]
const NAMES={
	1:["Teacher","Student","Student"],2:["Barber","Books","Shopkeeper"],
	4:["Studio staff"],5:["Reception"],6:["Resident","Resident"],
	7:["Father","Mother"],11:["Mechanic"],13:["Arena staff"],
	16:["Admissions staff"],17:["Doctor","Nurse","Patient"]}
func state_at(site:int,slot:int,minute:int)->Dictionary:
	var role:String=NAMES.get(site,["Staff"])[mini(slot,NAMES.get(site,["Staff"]).size()-1)]
	var t:=posmod(minute,1440)
	var off:=slot*11
	var activity:="serve"
	if site in [6,7]:
		activity="rest" if t<360 or t>=1320 else ("meal" if (t>=420+off and t<450+off) or (t>=720+off and t<750+off) or (t>=1140+off and t<1170+off) else ("read" if (floori(float(t)/60.)+slot)%2==0 else "chat"))
	elif role in ["Student","Patient"]:
		activity="read" if (floori(float(t)/30.)+slot)%2==0 else "phone"
	else:
		if t<480 or t>=1200:activity="rest"
		elif t>=720+off and t<740+off:activity="meal"
		else:activity=["serve","write","phone","serve"][posmod(floori(float(t+off)/25.),4)]
	return {"key":"legacy_%d_%d"%[site,slot],"role":role,"activity":activity,"minute":minute}
func vendor_state(slot:int,minute:int)->Dictionary:
	var t:=posmod(minute+slot*13,1440)
	var act:="prepare"
	if t<360 or t>=1320:act="rest"
	elif (t>=720 and t<745) or (t>=1130 and t<1150):act="meal"
	else:act=["prepare","serve","write","prepare","phone"][posmod(floori(float(t)/14.),5)]
	return {"key":"tea_vendor_%d"%slot,"role":"Tea vendor","activity":act,"minute":minute}
func attach(n,key:String):
	n.set_meta("civilian_i3_key",key)
	n.provide_phone()
	var b:=BoxMesh.new()
	b.size=Vector3(.16,.023,.21)
	var book:=MeshInstance3D.new()
	book.mesh=b
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("788e98")
	book.material_override=mat
	n.rig.wrist.add_child(book)
	book.position=Vector3(0,-.09,-.1)
	book.visible=false
	n.set_meta("civilian_i3_book",book)
	var food:=MeshInstance3D.new()
	var mesh:=SphereMesh.new()
	mesh.radius=.042;mesh.height=.084
	food.mesh=mesh
	var foodmat:=StandardMaterial3D.new()
	foodmat.albedo_color=Color("c69c64")
	food.material_override=foodmat
	n.rig.wrist.add_child(food)
	food.position=Vector3(0,-.085,-.06)
	food.visible=false
	n.set_meta("civilian_i3_food",food)
func apply(n,row:Dictionary,dt:float,serving:bool=false):
	if not n.has_meta("civilian_i3_key"):attach(n,row.key)
	var act:String="serve" if serving else row.activity
	n.set_meta("civilian_i3_activity",act)
	n.phone_mode=1 if act=="phone" else 0
	n.read_book=act=="read"
	n.speaking=act=="chat" or (serving and act=="serve")
	n.lifestyle_pose="write" if act in ["write","prepare"] else ("handover" if act=="serve" else ("chat" if act=="chat" else ""))
	if act=="meal":
		if n.eat<=0.:n.eat=1.5
	else:n.eat=0.
	n.get_meta("civilian_i3_book").visible=act=="read" or act=="write"
	n.get_meta("civilian_i3_food").visible=act=="meal"
	n.pose(dt,0.)
