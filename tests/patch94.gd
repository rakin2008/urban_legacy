extends Node
var fails:=0
var g
func verify(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.begin(false)
	g.complete_load();g.film.finish()
	var l=g.life
	g.save_enabled=true
	g.travel(2)
	g.enter(2)
	g.hud.command("l_salon")
	await get_tree().process_frame
	verify(g.mode=="life" and g.hud.pieces.has("l_short"),"Salon menu")
	var cash:int=g.coins
	l.command("short")
	verify(g.mode=="scene94" and g.coins==cash-40 and l.length_now()==0,"Haircut and payment")
	l.finish()
	l.sleep_in()
	l.sleep_in()
	verify(l.length_now()==1 and g.player.hero.hair_extra!=null,"Two days of growth")
	g.hud.command("kit")
	verify(l.length_now()==1,"Outfit keeps length")
	var cfg:=ConfigFile.new()
	verify(cfg.load(g.STORE)==OK and cfg.get_value("game","life94").day==3,"Save written")
	g.save_enabled=false
	g.travel(1)
	g.enter(1)
	g.player.position=g.ROOM+Vector3(5.8,0,-4.09)
	l.command("study")
	l.tick(1.)
	l.finish()
	verify(l.state.skill==2 and not g.player.hero.read_book,"Study")
	g.travel(0)
	g.hud.command("drink")
	l.tick(4.5)
	l.finish()
	verify(g.player.hero.sip==0 and not g.player.hero.cup.visible and not g.player.hero.seated,"Tea cleanup")
	g.travel(3)
	g.player.position=Vector3(-68,0,78.5)
	verify(l.bench() and g.player.hero.seated,"Park bench")
	g.travel(3)
	l.command("garden")
	l.advance(72.)
	l.command("garden")
	verify(g.inventory.get("fruit",0)==2,"Tree harvest")
	g.clock=22.
	g.enter(1)
	verify(g.indoor<0,"College closed")
	g.clock=10.
	g.travel(20)
	g.enter(20)
	g.player.position=g.ROOM+Vector3(-3,0,2.8)
	g.metro()
	g.local98.buy(41-g.indoor)
	g.player.position=g.ROOM+Vector3(0,.9,-5.6)
	g.metro()
	l.tick(4.)
	verify(g.mode=="scene94" and l.cast.size()>=7,"Train passengers")
	l.finish()
	verify(g.indoor==21,"Arrival inside opposite station")
	g.outside()
	l.command("Taxi")
	l.tick(3.)
	l.finish()
	verify(g.indoor<0 and g.place==0,"Taxi arrival")
	g.travel(12)
	g.clock=16.
	l.state.day=6
	l.crowd_timer=0.
	l.tick(.2)
	verify(l.fans and l.fans.get_child(5).visible,"Friday crowd")
	g.travel(2)
	g.enter(2)
	l.command("medium")
	verify(l.length_now()==1,"Medium trim")
	l.finish()
	g.outside()
	g.choose(0)
	g.complete_load();g.film.finish()
	g.next_line()
	verify(g.friends.is_empty(),"Solo mission")
	g.travel(1)
	g.enter(1)
	g.launch("focus",false)
	g.player.position=l.pickup.global_position
	g.interact()
	verify(g.mode=="finish","Collect envelope")
	g.sound.finish_audio()
	g.free()
	await get_tree().process_frame
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	verify(g.life.length_now()==1 and g.life.state.day==3 and g.kit==1,"Reload actual save")
	g.save_enabled=false
	g.sound.finish_audio()
	print("Failures ",fails)
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.22).timeout
	get_tree().quit(fails)
