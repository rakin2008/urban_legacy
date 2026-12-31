extends Node
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	var scene=preload("res://scenes/Main.tscn")
	var cfg:=ConfigFile.new()
	cfg.set_value("game","life94",{"day":5,"skill":2})
	cfg.set_value("game","wallet",431)
	cfg.save("user://mirpur03.cfg")
	var g=scene.instantiate()
	add_child(g)
	await get_tree().process_frame
	check(g.life.state.day==5 and g.coins==431 and g.life.state.family==0,"94 defaults")
	check(StoryManager.notebook.size()==54,"notes")
	g.hud.command("skip")
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.mode=="title" and g.hud.pieces.has("story"),"lobby")
	g.begin(false)
	g.complete_load()
	var l=g.life
	l.open()
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.hud.pieces.has("l_path"),"family entry")
	l.command("path")
	l.command("callhome")
	l.command("callhome")
	check(l.state.family==5,"one call per day")
	g.clock=10.
	g.travel(11)
	l.command("shift")
	l.command("shift")
	check(l.state.xp[0]==10 and g.coins==515,"shift and pay cap")
	g.travel(7)
	g.clock=19.
	l.command("dinner")
	check(l.state.family==20 and l.state.food==100,"meal")
	l.cats_tick(.1)
	check(l.cats[1][0].visible and not l.cats[0][0].visible,"cats culled")
	g.save()
	g.sound.finish_audio()
	g.free()
	await get_tree().process_frame
	g=scene.instantiate()
	add_child(g)
	check(g.life.state.xp[0]==10 and g.life.state.family==20,"reload")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
