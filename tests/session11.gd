extends Node
const Session=preload("res://scripts/session11.gd")
const P="user://isolated11.cfg"
var failed:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failed+=1
func _ready():
	var cfg:=ConfigFile.new()
	cfg.set_value("game","wallet",700)
	cfg.save(P)
	var s=Session.new()
	cfg=s.restore(P)
	for i in 12:s.people[i].items["score"]=i
	s.selected=1
	check(s.commit(cfg),"legacy migration")
	s=Session.new()
	cfg=s.restore(P)
	check(s.selected==1 and cfg.get_value("game","wallet")==700,"selection and wallet")
	for i in 12:check(s.people[i].items.score==i,"profile "+str(i))
	check(s.commit(cfg),"backup")
	var file:=FileAccess.open(P,FileAccess.WRITE)
	file.close()
	s=Session.new()
	cfg=s.restore(P)
	check(s.selected==1 and cfg.get_value("game","wallet")==700,"fallback")
	cfg.set_value("session","version",900)
	cfg.save(P)
	s=Session.new()
	cfg=s.restore(P)
	check(not s.commit(cfg),"future version protected")
	if FileAccess.file_exists("user://mirpur03.cfg"):
		get_tree().quit(1)
		return
	var main=preload("res://scenes/Main.tscn")
	var g=main.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	var cash:int=g.coins
	check(not g.services11.spend(-1) and not g.services11.spend(cash+1) and g.coins==cash,"wallet guard")
	check(g.services11.adjust(0,"badge",2) and not g.services11.adjust(0,"badge",-3),"item guard")
	g.services11.remember("trip99_2_3",4)
	g.plus.open()
	g.plus.command("u_switch")
	check(g.player.identity==1,"ALIF selected")
	g.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	g=main.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	check(g.player.identity==1,"ALIF restored")
	check(g.services11.quantity(0,"badge")==2 and g.services11.quantity(1,"badge")==0,"separate items")
	check(g.services11.recall("trip99_2_3")==4,"NPC persisted")
	print("FAILURES ",failed)
	get_tree().quit(failed)
