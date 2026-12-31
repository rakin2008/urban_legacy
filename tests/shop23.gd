extends Node
var g
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func at(id:int,p:Vector3):
	g.clock=12.
	g.travel(id)
	g.enter(id)
	g.player.position=g.ROOM+p
	g.player.view(0,true)
func tap(k:String):
	await get_tree().process_frame
	await get_tree().process_frame
	if not g.hud.pieces.has(k):
		check(false,"HUD missing "+k)
		return
	var pos:Vector2=g.hud.pieces[k].get_center()
	g.hud.press(0,pos)
	g.hud.release(0)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.coins=15000
	at(22,Vector3(0,0,-3.8))
	check(g.action_label()=="Grocery","proximity grocery")
	g.interact()
	check(g.mode=="shop21","grocery opens")
	var shop=g.shop21
	var n:=0
	for cat in shop.CATALOG:n+=shop.CATALOG[cat].size()
	var original:=0
	for cat in ["Grocery","Fruit","Fast Food","Restaurant","Clothing","Books","Electronics","Sports"]:original+=shop.CATALOG[cat].size()
	check(original==145,"all 145 original catalog products preserved")
	check(n==198,"198 catalog entries including 53 additional branch catalog entries")
	check(g.room.get_node_or_null("Display_Rice")!=null,"3D product present")
	var item:MeshInstance3D=g.room.get_node("Display_Rice").get_child(0)
	check(item.visibility_range_end==19. and item.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"small product draw range and shadows optimized")
	g.quality_mode(1)
	check(g.action_label()=="Grocery" and shop.CATALOG["Grocery"].size()==20,"low visuals preserve commerce gameplay")
	g.quality_mode(0)
	await tap("add_0")
	await tap("add_0")
	var amount:int=shop.cost()
	var before:int=g.coins
	await tap("buy")
	check(g.mode=="shop21_pay" and is_instance_valid(shop.clerk.rig.wrist),"cash handover and valid clerk attachment")
	shop.tick(1.)
	check(g.player.hero.interaction.action=="serve" and shop.clerk.interaction.weights.x>0.,"buyer and clerk G gesture active")
	check(g.coins==before and g.services11.quantity(0,shop.key(0))==0,"no debit during animation")
	shop.tick(2.)
	check(is_instance_valid(shop.merchandise),"visible product at delivery")
	shop.tick(2.)
	check(g.mode=="play" and g.coins==before-amount and g.services11.quantity(0,shop.key(0))==2,"purchase committed exactly once")
	check(shop.stock(0)==10,"regional inventory stock debited")
	var receipts:Array=g.inventory.get("shop21_receipts",[])
	check(receipts.size()==1 and receipts[0].total==amount and receipts[0].tender-receipts[0].change==amount,"receipt and correct change")
	g.interact()
	shop.command("add_1");shop.command("buy");shop.tick(.3);g.switch("play")
	check(g.coins==before-amount and g.services11.quantity(0,shop.key(1))==0,"cancelled payment no charge")
	check(g.player.hero.interaction.action=="" and shop.clerk.interaction.action=="","cancel clears both G gestures")
	var old:Vector3=g.interiors20.customers[0].position
	g.interiors20.tick(1.)
	check(g.interiors20.customers[0].position.distance_to(old)>.1,"customer autonomous motion")
	at(7,Vector3(0,0,-5.8))
	g.life.state.food=40
	var cash:int=g.coins
	g.interact()
	check(g.coins==cash and g.services11.quantity(0,"shop21_grocery_0")==1 and g.life.state.food>40,"cooking uses owned ingredient")
	at(22,Vector3(-8,0,-3.8))
	g.interact()
	g.services11.adjust(0,shop.key(0),1)
	var skill:int=g.life.state.skill
	shop.command("use_0")
	check(g.mode=="scene94" and is_instance_valid(g.life.book),"book use animated")
	g.life.tick(6.)
	check(g.life.state.skill>skill,"study increases skill")
	at(2,Vector3(-8,0,-3.8))
	g.interact()
	g.services11.adjust(0,shop.key(0),1);shop.command("use_0")
	check(g.kit==6 and g.wardrobes[0]==6,"clothing equips and persists")
	g.switch("quick")
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.hud.pieces.has("kit"),"purchased outfit renders in quick HUD")
	g.switch("play")
	at(9,Vector3(-8,0,-3.8))
	g.interact()
	check(shop.region==1,"rural pricing region")
	g.services11.adjust(0,shop.key(0),1);g.life.state.food=40
	shop.command("use_0")
	check(g.life.state.food>40 and g.services11.quantity(0,shop.key(0))==0,"fruit consumes")
	at(2,Vector3(0,0,-3.8))
	g.interact()
	g.services11.adjust(0,shop.key(0),1)
	shop.command("use_0")
	check(g.mode=="scene94" and is_instance_valid(g.life.activity_prop),"owned electronics visible inspection")
	g.life.tick(4.)
	check(g.mode=="play" and g.inventory.has("equipped_Electronics_0"),"equipment inspection completes")
	g.travel(27)
	check(g.closest()==27 and g.city.chunks.has(Vector2i(4,-2)),"standalone restaurant exterior and map entry")
	g.switch("place")
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.hud.pieces.has("inside"),"standalone restaurant entry HUD renders")
	g.enter(27)
	g.player.position=g.ROOM+Vector3(7,0,-5.4)
	g.interact()
	check(g.mode=="property23","owner physically approachable")
	var p=g.property23
	var price:int=p.offer()
	var wallet:int=g.coins
	p.command("offer");p.command("accept")
	check(p.owned(0) and g.coins==wallet-price,"negotiation and deed")
	p.command("accept")
	check(g.coins==wallet-price,"no duplicate deed charge")
	p.command("close")
	at(6,Vector3(7,0,3))
	g.interact()
	check(g.mode=="property23","property reception")
	p.command("visit")
	check(g.indoor==6 and p.viewing and p.unit==0 and g.mode=="play","owned unit entry")
	g.outside()
	check(g.indoor<0 and not p.viewing and g.player.position.distance_to(g.SPOTS[6])<8.,"unit exit restores exterior")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",fails)
	OS.delay_msec(150)
	get_tree().quit(fails)
