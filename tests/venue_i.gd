extends Node
var g
var failures:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func enter(id:int):
	g.clock=12.
	g.travel(id)
	g.enter(id)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play();g.caller=-1
	var ai=g.interiors20.venue_ai
	var keys:Dictionary={}
	for id in [2,9,22,27]:
		enter(id)
		check(ai.venue==id and ai.customers.size()==3,"venue visitor actors "+str(id))
		check(ai.clerks.size()==(1 if id==27 else 3),"physical clerk coverage "+str(id))
		for j in 3:
			var row:Dictionary=ai.customer_state(id,j,ai.minute())
			keys[row.key]=true
			check(row.available and not row.name.is_empty(),"stable active venue resident "+row.key)
	check(keys.size()==12,"12 unique resident keys across venues")
	var morning:Dictionary=ai.customer_state(27,0,10*60)
	var night:Dictionary=ai.customer_state(27,0,23*60)
	check(morning.available and not night.available and night.activity=="away","clock-driven arrivals and departures")
	check(ai.customer_state(27,0,12*60).activity=="meal","restaurant lunch schedule")
	check(ai.customer_state(2,0,ai.minute())==ai.customer_state(2,0,ai.minute()),"deterministic offscreen schedule")
	enter(22)
	var n=ai.customers[0]
	var start:Vector3=n.position
	ai.tick(1.)
	check(start.distance_to(n.position)>.1,"autonomous movement in loaded room")
	ai.update_timer=-100.
	ai.rows[0].target=n.position
	ai.rows[0].activity="phone"
	ai.tick(.1)
	check(n.phone_mode==1 and n.phone.visible,"visible phone use")
	ai.rows[0].activity="read"
	ai.tick(.1)
	check(n.read_book and ai.books[0].visible,"reading animation and book prop")
	ai.rows[0].activity="meal"
	ai.tick(.1)
	check(n.eat>0. and not ai.books[0].visible,"meal animation and book hidden")
	ai.rows[0].activity="rest"
	ai.tick(.1)
	# Actual action opens dialogue when a visitor is nearby, not the shop counter.
	n.position=Vector3(-5.9,0,5.8)
	g.player.position=n.global_position+Vector3(.5,0,0)
	check(g.action_label()=="CHAT","contextual venue chat action")
	g.interact()
	check(g.mode=="venue_chat_i","world interaction opens visitor dialogue")
	if g.mode=="venue_chat_i":
		g.hud.command("venue_day")
		g.hud.command("venue_area")
		var m:Dictionary=g.plus.val("venue_ai_i_memory",{})
		check(m.get("venue_22_0",{}).get("trust",0)==1 and m["venue_22_0"].reply_count==2,"daily trust and meaningful responses saved")
		g.hud.command("venue_bye")
		check(g.mode=="play","leave conversation restores control")
	g.outside()
	check(ai.venue==-1 and ai.customers.is_empty(),"venue unload clears actor refs")
	enter(22)
	check(ai.rows[0].key=="venue_22_0" and g.plus.val("venue_ai_i_memory",{}).has("venue_22_0"),"identity and memory survive venue revisit")
	g.clock=23.
	ai.update_timer=1.
	ai.tick(.1)
	check(not ai.customers[0].visible,"night schedule removes visitor from visible room")
	g.clock=12.
	ai.update_timer=1.
	ai.tick(.1)
	check(ai.customers[0].visible,"day schedule returns visitor")
	g.player.position=g.ROOM+Vector3(0,0,-3.8)
	g.interact()
	check(g.mode=="shop21","existing physical shop service retains priority")
	g.switch("play")
	g.set_physics_process(false)
	g.sound.finish_audio()
	print("VENUE I failures=",failures)
	get_tree().quit(1 if failures else 0)
