extends Node
var g
var failures:=0
func verify(ok:bool,name_text:String):
	if ok:print("PASS ",name_text)
	else:failures+=1;printerr("FAIL ",name_text)
func ticks(n:int):
	for i in n:await get_tree().physics_frame
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await ticks(3)
	g.switch("title")
	verify(g.title_cast.size()==3,"main menu crew")
	g.begin(false)
	g.complete_load();g.film.finish()
	g.traffic.suspend()
	var p=g.player
	g.hud.command("sprint")
	var start:Vector3=p.position
	await ticks(45)
	verify(p.sprint and start.distance_to(p.position)>2.,"auto run with no joystick")
	g.hud.command("sprint")
	verify(not p.sprint,"auto run release")
	g.select_car(0)
	g.traffic.suspend()
	await ticks(5)
	var before:float=p.ride.rotation.y
	g.hud.keys["gas"]=true
	g.hud.keys["steer_left"]=true
	await ticks(90)
	verify(g.hud.axis().x<-.9 and absf(angle_difference(before,p.ride.rotation.y))>.2,"steer left button while accelerating")
	g.hud.keys.clear()
	verify(absf(g.hud.axis().x)<.01,"steer releases")
	g.travel(-2)
	g.free_play()
	var valid:=true
	var groups:Array=[[0,8,9],[0,1,2,3],[0,4,5,6,7],[0,10,11]]
	for q in StoryManager.episodes:
		var matched:=false
		for group in groups:
			var fit:bool=q.owner in group and q.speaker in group
			for id in q.cast:fit=fit and id in group
			matched=matched or fit
		valid=valid and matched
	verify(valid and StoryManager.episodes.size()==54,"54 correctly grouped mission records")
	g.choose(12);g.complete_load();g.film.finish();g.interact();g.next_line()
	verify(g.player.identity==2,"Tamim owns his exam")
	verify(not g.friends.has(2),"no duplicate active character")
	g.choose(50);g.complete_load();g.film.finish();g.interact();g.next_line()
	verify(g.player.identity==0 and g.friends.is_empty(),"private mission")
	g.choose(18);g.complete_load();g.film.finish();g.interact();g.next_line();g.travel(8)
	g.launch("tea",false)
	verify(g.stage!=null and g.friends.size()==4 and g.player.hero.cup!=null,"five tea actors and props")
	g.switch("play")
	g.free_play()
	g.open_phone()
	g.call_pal(4)
	await ticks(155)
	verify(g.call_state=="talk" and g.call_text.length()>8,"call rings then conversation")
	g.reply_call(true)
	verify(g.social_task=="camera" and g.call_history.get(4,0)==1,"call reply creates task")
	g.end_call()
	g.open_camera(false)
	verify(g.mode=="camera" and g.camera_subject!=null,"phone camera mission")
	g.close_camera()
	g.travel(22);g.enter(22)
	var cash:int=g.coins
	g.purchase("fruit",25)
	verify(g.inventory.get("fruit",0)==1 and g.coins==cash-25,"wallet purchase")
	g.eat_fruit()
	verify(g.inventory.get("fruit",0)==0 and g.player.hero.eat>0.,"fruit consumption")
	g.travel(20);g.enter(20)
	g.player.position=g.ROOM+Vector3(-3,0,2.8)
	g.metro()
	g.local98.buy(41-g.indoor)
	g.player.position=g.ROOM+Vector3(0,.9,-5.6)
	g.metro();g.life.finish()
	verify(g.place==21 and g.indoor==21,"metro transport")
	g.travel(14)
	var water:=Vector3(2450,0,-150)
	verify(g.city.is_water(water),"pond water region")
	g.respawn(water)
	await ticks(6)
	verify(g.player.hero.swimming,"swimming state")
	g.respawn(Vector3(7480,0,7480))
	g.city.stream(p.position,true)
	await ticks(5)
	verify(p.position.x>7400 and g.city.chunks.has(Vector2i(74,74)),"15 km chunk boundary")
	verify(g.city.map_footprints(0).size()>2,"actual map building footprints")
	g.travel(12)
	g.launch("goal",true)
	await ticks(3)
	await get_tree().process_frame
	await get_tree().process_frame
	verify(g.hud.sports.owned and g.hud.pieces.has("shoot_ball"),"football playable controls")
	g.hud.sports.kick(false)
	verify(not g.hud.sports.owned and g.hud.sports.ball_v.length()>.5,"football ball velocity")
	g.switch("play")
	g.launch("bat",true)
	await ticks(3)
	g.hud.sports.delivery=.85
	g.hud.sports.aim=.51
	g.hud.sports.cricket_hit()
	verify(g.hud.sports.runs>=4,"cricket timed batting")
	g.switch("play")
	g.free_play()
	for i in 3:g.incident_timer=0.;g.register_incident(7.)
	await ticks(4)
	verify(g.civic_case,"arcade traffic consequences")
	g.complete_load();g.film.finish()
	verify(g.place==18,"police station destination")
	g.switch("pause")
	g.sound.finish_audio()
	print("MAJOR TEST FAILURES ",failures)
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.22).timeout
	g.sound.finish_audio()
	# Let the audio thread release pending playback in fixed-tick tests.
	OS.delay_msec(150)
	get_tree().quit(failures)
