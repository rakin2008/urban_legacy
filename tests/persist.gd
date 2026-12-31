extends Node

# Only run against a new, isolated local data directory.
func _ready():
	var args:=OS.get_cmdline_user_args()
	if not args.has("--isolated") or FileAccess.file_exists("user://mirpur03.cfg"):
		get_tree().quit(2)
		return
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	g.save_enabled=true
	g.choose(12)
	g.complete_load()
	g.next_line()
	var c:=ConfigFile.new()
	var progress:bool=c.load(g.STORE)==OK and c.get_value("game","chapter9")==12 and c.get_value("game","phase9")==1
	g.win()
	var done:bool=c.load(g.STORE)==OK and c.get_value("game","chapter9")==g.film.next(12) and c.get_value("game","phase9")==0 and c.get_value("game","cleared9").has(12) and c.get_value("game","wallet")==g.coins
	print("Resume checks • objective ",progress," • episode ",done)
	g.save_enabled=false
	g.sound.finish_audio()
	for _k in 10:await get_tree().process_frame
	get_tree().quit(0 if done and progress else 1)
