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
	g.free_play()
	g.clock=12.
	g.caller=-1
	var h=g.player.hero
	for key in h.interaction.CLIPS:
		check(h.begin_interaction(key,2.),"clip begin "+key)
		h.pose(1.,0)
		check(h.interaction.weights.x>0.,"sample applied "+key)
		h.pose(1.1,0)
		check(h.interaction.action=="" and h.interaction.weights==Vector2.ZERO,"returns to idle "+key)
	check(not h.begin_interaction("bad",2.),"reject invalid clip")
	g.drink()
	check(h.interaction.action=="drink" and h.sip>0,"drink hook")
	h.pose(1.,0)
	check(h.cup.visible and h.interaction.weights.x>.2,"cup and pose live")
	g.services11.store("fruit",1);g.eat_fruit()
	check(h.interaction.action=="eat" and h.eat>0 and g.inventory.fruit==0,"fruit hook")
	g.open_phone()
	check(g.mode=="profiles" and h.interaction.action=="phone","phone hook")
	g.switch("play")
	check(h.interaction.action=="","phone transition cancels")
	g.travel(0)
	check(h.interaction.action=="","respawn clears transient action")
	g.make_tea_stage()
	g.life.scene("tea",9.3)
	check(g.local98.server.interaction.action=="tea_prepare","tea vendor preparation hook")
	g.life.tick(1.)
	check(g.local98.server.interaction.weights.x>0 and is_instance_valid(g.local98.kettle),"kettle prop and animated preparation")
	g.life.tick(.8)
	check(g.local98.server.interaction.action=="serve","vendor serving hook")
	g.life.tick(2.7)
	check(h.interaction.action=="drink" and h.sip>0,"tea delivered to player")
	g.life.finish()
	check(g.mode=="play","tea scene restores gameplay")
	await get_tree().process_frame
	await get_tree().process_frame
	g.set_physics_process(false)
	g.sound.finish_audio()
	for frame in 5:await get_tree().process_frame
	print("INTERACTION G failures=",failures)
	get_tree().quit(1 if failures else 0)
