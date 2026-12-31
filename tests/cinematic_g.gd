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
	var f=g.film
	check(f.order.size()==54 and f.chapters.size()==6,"all 54 existing missions assigned")
	for i in 6:
		var entry:Dictionary=f.Catalog.chapter_entry(i)
		check(entry.cues.size()==3 and entry.seconds>=9.,"chapter cue "+str(i))
	for i in 22:
		var entry:Dictionary=f.Catalog.tour_entry(i)
		check(entry.key=="tour_intro_"+str(i) and entry.cues.size()==3 and not entry.title.is_empty(),"future tour entry "+str(i))
	check(f.Catalog.tour_entry(-1).is_empty() and f.Catalog.tour_entry(22).is_empty(),"invalid tour ids rejected")
	var island:Dictionary=f.Catalog.island_entry()
	check(island.key=="island_intro_saint_martin" and island.cues.size()==3,"boat-only island intro record, distinct from railway stops")
	g.inventory.erase("cinematic_g_seen")
	var before:int=g.index
	var phase_before:int=g.phase
	var chapter:int=f.chapter_for(before)
	f.play()
	check(g.mode=="cinema98" and f.intro and is_instance_valid(f.stage),"actual chapter stage")
	check(not g.player.hero.visible and f.actors.size()>=2,"real character actors, hero hidden")
	f.tick(4.1)
	check(f.cue_index==1 and f.text==f.entry.cues[1],"timed Bengali subtitle advances")
	f.advance()
	check(f.seen("chapter_"+str(chapter)) and not f.intro and g.mode=="cinema98","skip chapter marks seen and enters mission opening")
	f.advance()
	check(g.mode=="play" and g.player.hero.visible and not is_instance_valid(f.stage),"skip episode restores play")
	check(g.index==before and g.phase==phase_before,"cinematics preserve mission")
	g.switch("book")
	check(f.replay_chapter(chapter),"seen chapter replays")
	f.tick(12.1)
	check(g.mode=="book" and g.index==before and g.phase==phase_before,"replay returns to journal without selecting mission")
	check(not f.replay_chapter((chapter+1)%6),"unseen chapter replay prevented")
	g.switch("play")
	g.travel(20);g.enter(20)
	g.outside()
	check(g.mode=="play" and not f.seen("metro_intro_20"),"ordinary station visit does not trigger arrival intro")
	g.travel(24);g.enter(24)
	g.coins=200
	g.player.position=g.ROOM+Vector3(-3,0,2.6)
	g.metro()
	g.local98.buy(20)
	check(g.coins==170 and g.ticket97(),"physical ticket purchased")
	g.player.position=g.ROOM+Vector3(0,.75,-6.)
	g.metro()
	check(g.mode=="scene94" and g.life.clip=="Metro","existing physical boarding path")
	g.life.tick(g.life.duration+.1)
	check(g.indoor==20 and f.arrived_station==20 and g.mode=="play" and not f.seen("metro_intro_20"),"genuine metro arrival awaits exit")
	g.player.position=g.ROOM+Vector3(0,0,8.)
	g.metro()
	check(g.mode=="loading","physical door triggers loading transition")
	g.complete_load()
	check(g.mode=="cinema98" and f.entry.key=="metro_intro_20","intro only on station exit")
	f.advance()
	check(g.mode=="play" and f.seen("metro_intro_20"),"arrival skip saved in inventory")
	g.travel(20);g.enter(20);f.mark_arrival(20);g.outside()
	check(g.mode=="play","seen destination not forced again")
	g.travel(24);g.enter(24);f.mark_arrival(24);g.travel(0)
	check(f.arrived_station==-1,"leaving station by unrelated travel cancels pending arrival")
	print("CINEMATIC G failures=",failures)
	get_tree().quit(1 if failures else 0)
