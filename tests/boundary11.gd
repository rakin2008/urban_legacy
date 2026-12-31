extends Node
const Save=preload("res://scripts/session11.gd")
const P="user://edge.cfg"
var fails:=0
func verify(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	if FileAccess.file_exists(P) or FileAccess.file_exists("user://mirpur03.cfg"):
		get_tree().quit(2)
		return
	var cfg:=ConfigFile.new()
	cfg.set_value("game","wallet",550)
	cfg.set_value("game","inventory9",{"fruit":3,"ul10_snacks":2,"bat":1})
	cfg.set_value("session","version",1)
	cfg.set_value("session","selected",1)
	cfg.set_value("session","people",{0:{"items":{"a":-1,"b":"bad","ok":1}},2:false})
	cfg.save(P)
	var s=Save.new()
	cfg=s.restore(P)
	verify(s.people[1].items.fruit==3 and s.people[0].items=={"ok":1},"B1 migration once and malformed quantities removed")
	verify(s.commit(cfg),"write schema 2")
	var raw:=FileAccess.get_file_as_string(P)
	DirAccess.rename_absolute(P,P+".tmp")
	cfg=s.restore(P)
	verify(cfg.get_value("game","wallet")==550 and s.people[1].items.fruit==3,"recover verified temporary file")
	verify(s.commit(cfg) and s.commit(cfg),"repeated commits")
	var file:=FileAccess.open(P,FileAccess.WRITE)
	file.store_string(raw.left(raw.find("[session]")))
	file.close()
	verify(s.read_file(P)==null and s.restore(P).get_value("game","wallet")==550,"truncated primary falls back")
	file=FileAccess.open(P,FileAccess.WRITE)
	file.store_string(raw.replace("550","999"))
	file.close()
	verify(s.read_file(P)==null,"changed payload rejected")
	cfg=ConfigFile.new()
	cfg.set_value("game","wallet","bad")
	cfg.save(P)
	DirAccess.remove_absolute(P+".bak")
	cfg=s.restore(P)
	verify(not s.commit(cfg),"protect unreadable only copy")
	cfg=ConfigFile.new()
	cfg.set_value("game","wallet",500)
	cfg.set_value("game","life94",{"xp":[],"food":"invalid"})
	cfg.set_value("game","inventory9",{"fruit":2,"bat":1})
	cfg.save("user://mirpur03.cfg")
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	var svc=g.services11
	verify(g.life.state.xp.size()==3 and g.life.state.food is int,"invalid life values repaired")
	for id in 12:
		g.set_player_identity(id)
		g.purchase("fruit",1)
		g.plus.put("snacks",id)
		svc.remember("trip99_0_"+str(id),id+1)
	var rev:int=svc.revision
	svc.earn(5)
	verify(svc.revision==rev+1 and g.coins==493,"economy event")
	g.set_player_identity(1)
	g.save()
	var old:bool=g.hud.classic
	g.hud.command("look94")
	var saved=s.restore(g.STORE)
	verify(saved.get_value("game","classic94")==(not old),"HUD uses verified save")
	for id in 12:
		var items=s.people[id].items
		verify(items.fruit==(3 if id==0 else 1) and items.ul10_snacks==id and saved.get_value("game","inventory9").bat==1 and svc.recall("trip99_0_"+str(id))==id+1,"personal and shared "+str(id))
	g.switch("pause")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	get_tree().quit(fails)
