extends Node
var g
var fails:=0
func tap(k:String):
	await get_tree().process_frame
	await get_tree().process_frame
	if not g.hud.pieces.has(k):
		print("FAIL missing ",k)
		fails+=1
		return
	var p:Vector2=g.hud.pieces[k].get_center()
	g.hud.press(0,p)
	g.hud.release(0)
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	var f=g.film
	var unique={}
	for k in 6:
		var valid:=true
		for id in f.chapters[k]:
			unique[id]=1
			for member in StoryManager.episodes[id].cast:
				if member not in f.GROUP[k]:valid=false
		check(valid and f.chapters[k].size()>0,"chapter "+str(k+1))
	check(unique.size()==54 and f.order.size()==54,"all missions once")
	g.choose(0)
	g.complete_load()
	check(g.mode=="cinema98" and f.intro,"chapter intro")
	await tap("skip98")
	check(g.mode=="cinema98" and not f.intro,"episode intro")
	await tap("skip98")
	check(g.mode=="play" and f.stage==null,"skip cleanup")
	g.free_play()
	g.clock=13.
	g.coins=800
	g.travel(22)
	g.enter(22)
	await tap("visit")
	await tap("arcade98")
	await tap("arc98_2")
	check(g.inventory.get("light98",0)==2 and g.coins==600,"arcade gear")
	await tap("arc98_2")
	check(g.coins==600,"no double payment")
	await tap("resume")
	g.outside()
	g.travel(12)
	g.launch("goal",true)
	var s=g.hud.sports
	check(s.fielders.size()==2 and s.players97.size()==4,"3 v 3")
	g.hud.stick=Vector2.DOWN
	s.kick(true)
	for i in 17:s.tick(.05,"goal")
	check(s.owned and s.player_pos.y>.65,"wing pass")
	g.switch("play")
	g.clock=22.
	g.travel(-2)
	g.local98.night_time=25.
	g.local98.tick(.05)
	check(g.local98.danger(),"night encounter")
	await tap("help98")
	check(not g.local98.danger(),"police")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",fails)
	get_tree().quit(fails)
