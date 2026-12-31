extends RefCounted
const NAMES=["River Studio","Garden Studio","Corner Studio","Sunrise Flat","Courtyard Flat","Family Flat","Lake Suite","Terrace Suite","Parkside Suite","Sky Residence","Premium Residence","Grand Residence"]
const PRICES=[900,1150,1400,1900,2200,2600,3300,3800,4300,5200,6000,7200]
const Kit=preload("res://tools/mesh_kit.gd")
var g
var selected:=0
var stage:=0
var result:=""
var unit:=-1
var viewing:=false
func owned(i:int)->bool:return bool(g.inventory.get("property23_"+str(i),false))
func open(world,at_owner:bool):
	g=world;stage=0 if at_owner else 2;result=""
	g.switch("property23")
func command(k:String):
	if k=="close":g.switch("play");return
	if k=="prev":selected=posmod(selected-1,NAMES.size());result="";return
	if k=="next":selected=(selected+1)%NAMES.size();result="";return
	if k=="offer" and stage==0 and not owned(selected):
		stage=1;result="Owner: I can accept TK "+str(offer());return
	if k=="decline":stage=0;result="Offer declined.";return
	if k=="accept" and stage==1 and not owned(selected) and g.indoor==27:
		if not g.services11.spend(offer()):result="Not enough money";return
		g.services11.store("property23_"+str(selected),true)
		g.save();stage=0;result="Deed registered. Visit Trust Abashon.";return
	if k=="visit" and stage==2 and owned(selected) and g.indoor==6:
		unit=selected;viewing=true
		var previous:Vector3=g.entry_pos
		g.enter(6)
		g.entry_pos=previous
func offer()->int:return roundi(PRICES[selected]*.92)
func draw(h):
	h.header("PROPERTY OWNER" if stage!=2 else "TRUST ABASHON","Wallet TK %d  /  Residence %d of 12"%[g.coins,selected+1],872,530)
	var x:float=h.C.x;var y:float=h.C.y
	h.txt(NAMES[selected],x,y-71,35,h.PAPER,h.FONT,1)
	h.txt(["Studio   /   compact","Family flat   /   two bedrooms","Suite   /   premium furnishings","Residence   /   executive"][int(selected/3)],x,y-27,22,h.SEA,h.FONT,1)
	h.txt("OWNED" if owned(selected) else "Asking price TK "+str(PRICES[selected]),x,y+14,28,h.SUN,h.FONT,1)
	h.btn("prev","PREV",x-370,y+50,155,51)
	h.btn("next","NEXT",x+215,y+50,155,51)
	if stage==2:
		if owned(selected):h.btn("visit","ENTER YOUR UNIT",x-180,y+50,360,51,true)
	elif not owned(selected):
		if stage==0:h.btn("offer","NEGOTIATE",x-180,y+50,360,51,true)
		else:
			h.btn("accept","ACCEPT TK "+str(offer()),x-180,y+50,360,51,true)
			h.btn("decline","DECLINE",x-100,y+115,200,50)
	if result:h.txt(result,x,y+188,25,h.PAPER,h.FONT,1)
static func exterior(city,root):
	var k=Kit.new()
	k.box(50,.15,55,42,.3,49,Color("aaa298"))
	k.box(50,2.8,52,31,5.6,34,Color("e0cbb1"))
	k.box(50,5.85,52,32,.55,35,Color("3b5b52"))
	k.box(50,2.1,69.1,5,4.2,.2,Color("324c55"),false)
	for x in [38.,43.,57.,62.]:
		k.box(x,2.75,69.15,3.8,2.8,.18,Color("487984"),false)
	k.box(50,4.3,71.4,30,.28,4.5,Color("8f5839"))
	k.signboard(50,4.85,71.6,"RIVER LEAF RESTAURANT",.68)
	k.box(50,.12,77,9,.24,16,Color("c2b8a3"))
	var geo:=MeshInstance3D.new()
	geo.mesh=k.mesh();geo.material_override=city.walls;root.add_child(geo);city.signs(geo)
	for entry in geo.mesh.get_meta("solids",[]):
		var owner:int=root.create_shape_owner(root)
		var shape:=BoxShape3D.new();shape.size=entry[1]
		root.shape_owner_set_transform(owner,Transform3D(Basis.IDENTITY,entry[0]))
		root.shape_owner_add_shape(owner,shape)
