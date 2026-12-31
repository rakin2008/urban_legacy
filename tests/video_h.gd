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
	var f=g.film
	for n in 6:
		var path:String=f.video_path("chapter_"+str(n))
		check(ResourceLoader.exists(path,"VideoStream") and load(path) is VideoStreamTheora,"chapter clip "+str(n))
	for id in g.local98.stations:
		check(load(f.video_path("metro_intro_"+str(id))) is VideoStreamTheora,"metro clip "+str(id))
	check(f.video_path("../bad").is_empty() and f.video_path("chapter_99").is_empty(),"unknown keys refused")
	g.inventory.erase("cinematic_g_seen")
	var original:int=g.index
	var chapter:int=f.chapter_for(original)
	f.play()
	check(f.video_key=="chapter_"+str(chapter) and is_instance_valid(f.video),"actual chapter starts video")
	if is_instance_valid(f.video):
		check(f.video.stream is VideoStreamTheora and f.video.is_playing(),"Theora playback active")
		check(f.video.mouse_filter==Control.MOUSE_FILTER_IGNORE and f.video.show_behind_parent,"HUD receives skip input above video")
		check(f.video.size==g.hud.size,"video fits screen")
	f.tick(4.1)
	check(f.cue_index==1,"Bengali cue clock")
	f.advance()
	check(not is_instance_valid(f.video) and not f.intro and is_instance_valid(f.stage),"skip stops video; preserves live mission opening")
	f.advance()
	check(g.mode=="play" and g.index==original and g.player.hero.visible,"mission state preserved")
	g.switch("book")
	check(f.replay_chapter(chapter) and is_instance_valid(f.video),"chapter replay loads video")
	f.advance()
	check(g.mode=="book" and f.video==null,"replay cleans up")
	g.switch("cinema_archive_h")
	check(not f.replay_metro(20),"undiscovered arrival not replayable")
	g.switch("play")
	f.mark_arrival(20)
	check(f.station_exit(20) and f.video_key=="metro_intro_20","verified station-exit starts arrival video")
	f.advance()
	g.switch("cinema_archive_h")
	check(f.replay_metro(20) and f.video_key=="metro_intro_20","seen station supports replay")
	f.advance()
	check(g.mode=="cinema_archive_h" and f.video==null,"arrival replay returns to archive")
	g.switch("book")
	f.video_test_disabled=true
	check(f.replay_chapter(chapter) and f.video==null and f.actors.size()>=2,"3D fallback if video disabled")
	f.advance()
	check(g.mode=="book" and g.player.hero.visible,"fallback restores game")
	f.video_test_disabled=false
	g.switch("play")
	g.inventory.erase("cinematic_g_seen")
	f.play()
	g.switch("pause")
	check(f.video==null and g.player.hero.visible,"external mode switch cleans video")
	g.set_physics_process(false)
	g.sound.stop_talk()
	print("VIDEO H failures=",failures)
	get_tree().quit(1 if failures else 0)
