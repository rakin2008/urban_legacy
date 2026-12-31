extends Node
var g
var failures:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play();g.caller=-1
	g.set_physics_process(false)
	var r=g.city.shop_registry
	check(r.shops.size()==200,"200 total ordinary shops")
	check(r.anchors.size()==190 and r.by_cell.size()==190,"190 new physical sites, ten preserved counters")
	var regions:Dictionary={};var categories:Dictionary={};var workers:Dictionary={}
	var valid:=true;var duty:=true;var catalog_ok:=true
	for id in r.shops:
		var row:Dictionary=r.shops[id]
		regions[row.region]=int(regions.get(row.region,0))+1
		categories[row.category]=int(categories.get(row.category,0))+1
		for worker in row.workers:workers[worker]=true
		catalog_ok=catalog_ok and g.shop21.CATALOG[r.TITLES[row.category]].size()>=15
		if row.legacy.is_empty():valid=valid and r.valid_cell(row.cell,row.region) and r.anchors[id].is_finite() and r.by_cell[row.cell]==id
		for t in 1440:
			var worker:String=r.duty_worker(id,t)
			duty=duty and ((worker in row.workers) if t>=480 and t<1320 else worker.is_empty())
	check(regions==r.REGIONS,"exact five region quotas")
	check(categories==r.CATEGORIES,"exact ten category quotas")
	check(workers.size()==600,"600 distinct worker identities including former 30")
	check(valid,"all 190 lots pass terrain and exclusion rules")
	check(duty,"288000 daily shop-minute schedule checks")
	check(catalog_ok,"all categories have at least 15 products")
	var sample:="shop_011"
	var offset:=int(sample.substr(5))%4*10
	check(r.worker_state(sample,0,450).activity=="commute" and r.worker_state(sample,0,60).activity=="home","new worker commute and home schedule")
	check(r.worker_state(sample,0,725+offset).activity=="meal" and r.worker_state(sample,2,725+offset).on_duty,"new worker lunch relief")
	check(r.worker_state(sample,2,800).activity=="rest","new relief worker rest")
	var second=preload("res://scripts/shop_lifestyle_registry.gd").new()
	second.build(g.city.layout)
	check(second.anchors==r.anchors and second.shops==r.shops,"stable positions and identities across rebuild")
	var selected:Dictionary={}
	for id in r.anchors:
		var row:Dictionary=r.shops[id]
		if not selected.has(row.region):selected[row.region]=id
	var bought_id:=""
	var bought_category:=""
	var stock_key:=""
	for region in r.REGIONS:
		if not selected.has(region):continue
		var id:String=selected[region]
		var anchor:Vector3=r.anchors[id]
		var cell:Vector2i=r.shops[id].cell
		g.clock=9.
		g.city.stream(anchor,true);g.respawn(anchor)
		check(g.city.chunks.has(cell) and g.city.chunks[cell].get_meta("shop_id","")==id,"streamed physical storefront "+region)
		check(g.city.chunks[cell].get_meta("shop_facade","")==region,"regional storefront style "+region)
		check(g.action_label()=="ENTER SHOP","walk-up action "+region)
		g.interact()
		check(g.indoor==g.shop200.ROOM_ID and g.shop200.active_id==id and is_instance_valid(g.shop200.clerk),"actual interior and worker "+region)
		if g.indoor!=g.shop200.ROOM_ID:continue
		check(g.room.get_meta("fixture_style","")==r.shops[id].category and g.room.get_meta("regional_finish","")==region and g.room.get_shape_owners().size()>=5,"category furniture and physical fixtures "+region)
		g.player.position=g.ROOM+g.shop200.counter
		for minute in range(480,720):
			if r.worker_state(id,0,minute).activity=="serve":
				g.clock=(float(minute)+.5)/60.
				break
		g.shop200.update_worker(3.)
		g.shop200.update_worker(.1)
		check(g.shop200.greeting_count==1 and absf(g.shop200.clerk.rotation.y-PI)<.001,"staff faces customer and greets once "+region)
		g.shop200.update_worker(.1)
		check(g.shop200.greeting_count==1,"greeting does not trigger every frame "+region)
		g.player.position=g.ROOM+Vector3(0,0,4.93)
		g.clock=9.
		check(g.hud.nav_h.origin().distance_to(anchor)<.5,"map origin inside new shop "+region)
		g.hud.open_h_map()
		g.hud.map_area_h=Rect2(0,0,576,460);g.hud.map_focus_h=Vector2(anchor.x,anchor.z);g.hud.map_scale_h=1.
		g.hud.map_h_select(g.hud.map_area_h.get_center())
		check(g.hud.nav_h.waypoint.distance_to(Vector2(anchor.x,anchor.z))<.1,"shop map waypoint "+region)
		g.switch("play")
		g.player.position=g.ROOM+g.shop200.counter
		g.interact()
		check(g.mode=="shop21" and g.shop21.store_id==id,"shop menu opens from physical counter "+region)
		if g.mode=="shop21":
			if bought_id.is_empty():
				bought_id=id;bought_category=g.shop21.category;stock_key=g.shop21.stock_key(0)
				g.services11.earn(5000)
				var before:int=g.coins
				var qty:int=g.services11.quantity(g.player.identity,g.shop21.key(0))
				g.shop21.command("add_0");g.shop21.command("buy")
				check(g.mode=="shop21_pay","payment animation started")
				if g.mode=="shop21_pay":g.shop21.tick(5.)
				var receipts:Array=g.inventory.get("shop21_receipts",[])
				check(g.coins<before and g.services11.quantity(g.player.identity,g.shop21.key(0))==qty+1 and g.shop21.stock(0)==11,"actual payment inventory and stock commit")
				check(not receipts.is_empty() and receipts.back().store_id==id and receipts.back().worker==r.duty_worker(id,540),"receipt links correct store and worker")
				g.save()
				var session=preload("res://scripts/session11.gd").new()
				var cfg=session.restore(g.STORE)
				var persisted:Dictionary=cfg.get_value("game","inventory9",{})
				check(persisted.get(stock_key,[])==[int(g.life.state.day),11],"real save file contains shop-specific stock")
			g.switch("play")
		g.clock=12.8;g.shop200.tick(.5)
		check(g.shop200.last_worker==r.duty_worker(id,int(g.clock*60.)),"live worker schedule for "+region)
		g.outside()
		check(g.shop200.active_id.is_empty() and g.indoor<0 and g.player.position.distance_to(anchor)<.5,"physical exit and actor cleanup "+region)
		g.clock=23.;g.interact()
		check(g.indoor<0,"closed shop rejects entry "+region)
	# Purchase stock persisted after a revisit; another branch of same category doesn't share the stock.
	if not bought_id.is_empty():
		g.clock=9.;var anchor:Vector3=r.anchors[bought_id];g.city.stream(anchor,true);g.respawn(anchor);g.interact()
		g.player.position=g.ROOM+g.shop200.counter;g.interact()
		check(g.shop21.stock_key(0)==stock_key and g.shop21.stock(0)==11,"store-specific stock persists on revisit")
		g.switch("play");g.outside()
		for id in r.anchors:
			if id!=bought_id and r.TITLES[r.shops[id].category]==bought_category:
				g.city.stream(r.anchors[id],true);g.respawn(r.anchors[id]);g.interact()
				g.player.position=g.ROOM+g.shop200.counter;g.interact()
				check(g.shop21.stock_key(0)!=stock_key and g.shop21.stock(0)==12,"same-category branch independent stock")
				g.switch("play");g.outside();break
	# Verify the three newly introduced catalog types physically, not only their counts.
	for cat in ["tea","travel","supermarket"]:
		var id:=""
		for key in r.anchors:
			if r.shops[key].category==cat:id=key;break
		check(not id.is_empty(),"dedicated branch for "+cat)
		if id.is_empty():continue
		g.clock=9.;g.city.stream(r.anchors[id],true);g.respawn(r.anchors[id]);g.interact()
		g.player.position=g.ROOM+g.shop200.counter;g.interact()
		check(g.mode=="shop21" and g.shop21.category==r.TITLES[cat] and g.shop21.CATALOG[g.shop21.category].size()>=15,"actual new category menu "+cat)
		if g.mode=="shop21":
			var qty:int=g.services11.quantity(g.player.identity,g.shop21.key(0))
			g.shop21.command("add_0");g.shop21.command("buy")
			if g.mode=="shop21_pay":g.shop21.tick(5.)
			check(g.services11.quantity(g.player.identity,g.shop21.key(0))==qty+1,"purchase and item handover "+cat)
		g.switch("play");g.outside()
	# Low preset must still load the same site and produce the same shop action.
	g.clock=9.;g.quality_mode(1)
	var low_id:String=selected.dhaka
	g.city.stream(r.anchors[low_id],true);g.respawn(r.anchors[low_id])
	check(g.action_label()=="ENTER SHOP","low preset preserves physical shop entry")
	g.interact()
	check(g.shop200.active_id==low_id and is_instance_valid(g.shop200.clerk),"low preset preserves shop interior NPC")
	g.outside()
	g.sound.finish_audio()
	print("SHOP200 failures=",failures)
	get_tree().quit(1 if failures else 0)
