extends RefCounted
const CATALOG={
	"Tea Shop":["Milk tea","Black tea","Lemon tea","Ginger tea","Green tea","Masala tea","Coffee","Water","Biscuit","Toast","Cake","Singara","Samosa","Pitha","Banana"],
	"Travel Gear":["Backpack","Raincoat","Umbrella","Water bottle","Flashlight","Map","Notebook","Sunglasses","Cap","Travel pillow","Blanket","Tent","Sleeping mat","Compass","Binoculars","Camera bag","Towel","Travel pouch"],
	"Supermarket":["Rice","Lentils","Oil","Eggs","Milk","Salt","Sugar","Flour","Onion","Potato","Tomato","Carrot","Beans","Tea","Bread","Butter","Yogurt","Cheese","Spices","Water"],
	"Grocery":["Rice","Lentils","Oil","Eggs","Milk","Salt","Sugar","Flour","Onion","Potato","Tomato","Carrot","Beans","Tea","Bread","Butter","Yogurt","Cheese","Spices","Water"],
	"Fruit":["Apple","Banana","Mango","Orange","Guava","Papaya","Pineapple","Watermelon","Grapes","Lychee","Jackfruit","Pear","Peach","Plum","Lemon"],
	"Fast Food":["Burger","Pizza","Sandwich","Fries","Roll","Wrap","Noodles","Pasta","Soup","Salad","Toast","Samosa","Singara","Cake","Juice"],
	"Restaurant":["Rice plate","Biryani","Khichuri","Fish curry","Chicken curry","Beef curry","Dal","Mixed vegetables","Paratha","Roti","Egg curry","Fried rice","Pulao","Kebab","Salad","Payesh","Doi","Tea","Lassi","Water"],
	"Clothing":["Shirt","T-shirt","Polo","Jeans","Chinos","Jacket","Hoodie","Sweater","Panjabi","Kurta","Scarf","Cap","Socks","Shoes","Sandals","Belt","Raincoat","Track pants","Shorts","Jersey"],
	"Books":["Bangla","English","Math","Physics","Chemistry","Biology","History","Geography","ICT","Economics","Accounting","Novel","Dictionary","Atlas","Notebook","Pen","Pencil","Eraser","Ruler","Folder"],
	"Electronics":["Phone","Headphones","Charger","USB cable","Mouse","Keyboard","Monitor","Speaker","Power bank","Earbuds","Webcam","USB drive","Memory card","Router","Calculator","Desk lamp","Phone case","Screen protector","Adapter","Clock"],
	"Sports":["Cricket bat","Cricket ball","Football","Jersey","Racket","Shuttlecock","Table tennis paddle","Table tennis ball","Chess set","Carrom set","Skipping rope","Sports shoes","Water bottle","Gym mat","Sports bag"]}
var g
var category:=""
var store_id:=""
var legacy_stock:=true
var page:=0
var cart:Dictionary={}
var clerk
var timer:=0.
var prop:MeshInstance3D
var origin:Vector3
var note:=""
var buyer:=0
var day:=0
var total:=0
var tender:=0
var region:=0
var browsing_owned:=false
var old_rot:=0.
var saved_clerk_rot:=0.
var posed:=false
var merchandise:Node3D
const Products=preload("res://scripts/products23.gd")
func key(i:int)->String:return "shop21_"+("Grocery" if category=="Supermarket" else category).to_lower().replace(" ","_")+"_"+str(i)
func price(i:int)->int:
	var base:int={"Grocery":30,"Fruit":20,"Fast Food":65,"Restaurant":90,"Clothing":250,"Books":45,"Electronics":180,"Sports":100,"Tea Shop":20,"Travel Gear":150,"Supermarket":32}[category]
	return roundi((base+i*int(maxi(5,base/8)))*[1.0,.9,1.12,1.15,1.2][region])
func stock_key(i:int)->String:
	return key(i)+"_stock_"+str(region) if legacy_stock else key(i)+"_stock_"+store_id
func stock(i:int)->int:
	var record=g.inventory.get(stock_key(i),g.inventory.get(key(i)+"_stock",[day,12]) if legacy_stock and region==0 else [day,12])
	return 12 if int(record[0])!=day else int(record[1])
func open(world,kind:String,actor,location_id:String="",scoped_stock:bool=false):
	g=world;category=kind;clerk=actor;store_id=location_id;legacy_stock=not scoped_stock;page=0;cart.clear();note="";day=int(g.life.state.day)
	region=g.city.layout.region(g.city.layout.logical(Vector2(g.entry_pos.x,g.entry_pos.z)))
	browsing_owned=false
	g.switch("shop21")
	if g.sound!=null:
		g.sound.say_npc("shop_"+kind,"স্বাগতম! আমাদের দোকানে কী লাগবে বলুন?",absi(location_id.hash()))
func cost()->int:
	var sum:=0
	for i in cart:sum+=price(i)*int(cart[i])
	return sum
func command(k:String):
	if k=="close":g.switch("play");return
	if k=="owned":browsing_owned=not browsing_owned;return
	if k.begins_with("use_"):
		var i:=int(k.substr(4))
		if i<0 or i>=CATALOG[category].size():return
		if g.services11.quantity(g.player.identity,key(i))<=0:return
		var title:String=CATALOG[category][i]
		if category in ["Fruit","Fast Food","Restaurant","Tea Shop"] or (category in ["Grocery","Supermarket"] and title in ["Milk","Bread","Yogurt","Cheese","Water"]):
			if g.services11.adjust(g.player.identity,key(i),-1):
				g.life.state.food=mini(100,g.life.state.food+15)
				g.player.hero.eat=3.
				g.player.hero.begin_interaction("eat",3.)
				g.save();g.switch("play")
		elif category in ["Grocery","Supermarket"]:note="Ingredient: use at a home kitchen"
		elif category=="Clothing":
			g.kit=6+i;g.wardrobes[g.player.identity]=g.kit;g.player.hero.change_kit(g.kit);g.save();g.switch("play")
		elif category=="Books":
			var flag:="shop_study_%d_%d"%[g.player.identity,i]
			if int(g.inventory.get(flag,0))==int(g.life.state.day):note="Already studied today";return
			g.life.scene("Study",5.)
			g.life.study_subject=title
			g.life.shop_study_flag=flag
			g.life.make_study_book()
			g.player.hero.read_book=true
			g.save()
		else:
			g.services11.store("equipped_"+category+"_"+str(g.player.identity),key(i))
			g.life.scene("Inspect item",3.5)
			g.life.activity_prop=Products.new().display(g,g.player.hero.torso,Vector3(0,1.1,-.4),category,i,title)
			g.player.hero.activity_pose=2
			g.toast("Equipped: "+title)
			g.save()
		return
	if k=="next":page=mini(page+1,int((CATALOG[category].size()-1)/5));return
	if k=="prev":page=maxi(0,page-1);return
	if k.begins_with("add_") or k.begins_with("sub_"):
		var i:=int(k.substr(4))
		if i<0 or i>=CATALOG[category].size():return
		cart[i]=clampi(int(cart.get(i,0))+(1 if k.begins_with("add_") else -1),0,stock(i));return
	if k=="buy":
		total=cost()
		if total<=0 or total>g.coins:note="Select items / check wallet";return
		if not is_instance_valid(clerk):return
		if not is_instance_valid(clerk.rig.wrist):clerk.provide_phone()
		old_rot=g.player.hero.rotation.y;saved_clerk_rot=clerk.rotation.y;posed=true
		var facing:Vector3=clerk.global_position-g.player.hero.global_position
		g.player.hero.rotation.y=atan2(-facing.x,-facing.z)
		clerk.rotation.y=atan2(facing.x,facing.z)
		tender=mini(g.coins,ceili(total/100.0)*100)
		buyer=g.player.identity;origin=g.player.position;timer=0.
		g.switch("shop21_pay")
		g.player.hero.begin_interaction("serve",4.6)
		clerk.begin_interaction("serve",4.6)
		var center:Vector3=(g.player.hero.global_position+clerk.global_position)*.5+Vector3.UP*1.25
		g.player.camera.position=center+Vector3(3.1,1.1,1.1)
		g.player.camera.look_at(center,Vector3.UP)
		var mesh:=BoxMesh.new();mesh.size=Vector3(.14,.025,.08)
		prop=g.prop(g.room,mesh,Vector3.ZERO,Color("78a96b"))
func tick(dt:float):
	if not is_instance_valid(clerk) or not is_instance_valid(prop) or g.player.identity!=buyer:
		cancel();g.switch("play");return
	timer+=dt
	g.player.hero.lifestyle_pose="handover";clerk.lifestyle_pose="handover"
	g.player.hero.pose(dt,0);clerk.pose(dt,0)
	var a:Vector3=g.player.hero.rig.wrist.global_position
	var b:Vector3=clerk.rig.wrist.global_position
	if timer<1.8:prop.global_position=a.lerp(b,clampf(timer/1.8,0,1))
	elif timer<2.8:
		prop.visible=tender>total
		prop.global_position=b.lerp(a,clampf((timer-1.8),0,1))
	else:
		prop.visible=true
		var mesh:=prop.mesh as BoxMesh
		mesh.size=Vector3(.25,.24,.18);prop.material_override.albedo_color=Color("c5a47d")
		prop.global_position=b.lerp(a,clampf((timer-2.8)/1.8,0,1))
		if not is_instance_valid(merchandise):
			var chosen:int=0
			for i in cart:
				if int(cart[i])>0:chosen=i;break
			merchandise=Products.new().display(g,g.room,Vector3.ZERO,category,chosen,CATALOG[category][chosen])
		merchandise.global_position=prop.global_position+Vector3.UP*.12
	if timer>=4.6:
		var valid:=true
		for i in cart:
			if int(cart[i])>stock(i):valid=false
		if valid and g.services11.spend(total):
			for i in cart:
				var qty:int=cart[i]
				if qty<=0:continue
				g.services11.adjust(buyer,key(i),qty)
				g.services11.store(stock_key(i),[day,stock(i)-qty])
				if g.get("commerce_empire_m")!=null:
					g.commerce_empire_m.record_shop_purchase(category,qty)
			var receipts:Array=g.inventory.get("shop21_receipts",[])
			receipts.append({"day":day,"shop":category,"store_id":store_id,"buyer":buyer,"total":total,"tender":tender,"change":tender-total,"items":cart.duplicate(),"worker":str(clerk.get_meta("worker_key",""))})
			if receipts.size()>100:receipts.pop_front()
			if g.sound!=null:
				g.sound.say_npc("shop_"+category,"ধন্যবাদ ভাই! আবার আসবেন!",absi(store_id.hash()))
			g.services11.store("shop21_receipts",receipts);g.save();g.toast("Payment received / items delivered: TK "+str(total))
		cancel();g.switch("play")
func cancel():
	if is_instance_valid(prop):prop.queue_free()
	if is_instance_valid(merchandise):merchandise.queue_free()
	merchandise=null
	if posed:
		if is_instance_valid(clerk):clerk.rotation.y=saved_clerk_rot
		if is_instance_valid(g):
			g.player.hero.rotation.y=old_rot
			g.player.view(0,true)
	posed=false
	if is_instance_valid(clerk):
		clerk.lifestyle_pose=""
		if clerk.interaction.action=="serve":clerk.interaction.cancel()
	if is_instance_valid(g):
		g.player.hero.lifestyle_pose=""
		if g.player.hero.interaction.action=="serve":g.player.hero.interaction.cancel()
	prop=null
func draw(h):
	if g.mode=="shop21_pay":
		h.txt("PAYMENT TK "+str(tender) if timer<1.8 else ("CHANGE TK "+str(tender-total) if timer<2.8 else "ITEM HANDOVER"),h.C.x,65,28,h.PAPER,h.FONT,1);return
	var supply_note:=""
	if g.get("commerce_empire_m")!=null:
		supply_note=" / Restock in %dd"%g.commerce_empire_m.days_until_weekly_supply(day)
	h.header(category.to_upper(),"Wallet TK %d / Basket TK %d%s"%[g.coins,cost(),supply_note],872,546)
	var x:float=h.C.x;var y:float=h.C.y
	for j in 5:
		var i:=page*5+j
		if i>=CATALOG[category].size():break
		var row:float=y-140+j*62
		var st_n:int=stock(i)
		var st_txt:String=("SOLD OUT" if st_n<=0 else ("Stock "+str(st_n)))
		h.txt(CATALOG[category][i]+" / TK "+str(price(i))+" / "+st_txt,x-380,row+22,20,h.SUN if st_n<=0 else h.PAPER)
		if browsing_owned:
			h.btn("use_"+str(i),"USE / "+str(g.services11.quantity(g.player.identity,key(i))),x+140,row,155,48)
			continue
		h.btn("sub_"+str(i),"-",x+140,row,50,48)
		h.txt(str(cart.get(i,0)),x+210,row+24,22,h.PAPER)
		h.btn("add_"+str(i),"+",x+245,row,50,48)
	h.btn("prev","PREV",x-380,y+180,120,48);h.btn("next","NEXT",x-245,y+180,120,48)
	h.btn("owned","OWNED" if not browsing_owned else "SHOP",x-110,y+180,125,48)
	if not browsing_owned:h.btn("buy","PAY TK "+str(cost()),x+30,y+180,310,48,true)
	if note:h.txt(note,x,y+240,18,h.SUN,h.FONT,1)
