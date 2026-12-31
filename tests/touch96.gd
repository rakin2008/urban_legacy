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
	var cfg:=ConfigFile.new()
	cfg.set_value("game","life94",{"family":65,"xp":[10,20,40],"day":8,"job":2})
	cfg.set_value("game","chapter9",7)
	cfg.set_value("game","wallet",925)
	cfg.save("user://mirpur03.cfg")
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	check(g.life.state.family==65 and g.life.state.xp[2]==40 and g.index==7 and g.coins==925 and g.life.state.fb.is_empty(),"95 save fields retained")
	await tap("skip")
	await tap("free")
	await tap("skip")
	await tap("phone")
	await tap("fb")
	await tap("l_net_status")
	check(g.life.state.fb.size()==1,"Facebook status by touch")
	await tap("l_net_back")
	await tap("ig")
	check(g.life.page==7,"Instagram by touch")
	await tap("l_net_back")
	await tap("face1")
	await tap("call")
	g.tick_call(3.)
	await tap("reply_yes")
	await tap("call_go")
	await tap("use")
	check(g.coins==1020 and not g.tracking(),"call through delivery by touch")
	g.travel(3)
	g.respawn(Vector3(-68,0,78.5))
	await tap("use")
	check(g.player.hero.seated,"bench touch")
	await tap("use")
	check(not g.player.hero.seated,"stand touch")
	g.travel(20)
	g.enter(20)
	g.player.position=g.ROOM+Vector3(-3,0,2.8)
	await tap("use")
	await tap("stop98_21")
	g.player.position=g.ROOM+Vector3(0,.9,-5.6)
	await tap("use")
	check(g.mode=="scene94" and g.life.clip=="Metro","metro touch")
	await tap("l_skip")
	check(g.indoor==21 and g.coins==990,"metro exit")
	g.sound.finish_audio()
	await get_tree().create_timer(.30).timeout
	print("FAILURES ",fails)
	get_tree().quit(fails)
