extends Node
var fails:=0
func check(ok:bool,msg:String):
	if ok:print("PASS ",msg)
	else:
		printerr("FAIL ",msg)
		fails+=1
func _ready():
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.switch("title")
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.hud.pieces.has("look94"),"menu style choice")
	g.hud.command("look94")
	check(g.hud.classic,"classic layout")
	g.hud.command("look94")
	g.begin(false)
	g.complete_load()
	g.friend=1
	g.arrange()
	g.select_car(7)
	g.companion(.1)
	check(g.friends[1].seated and g.friends[1].visible,"friend seated")
	var local:Vector3=g.player.ride.to_local(g.friends[1].position)
	g.player.ride.position.z+=3
	g.companion(.1)
	check(local.distance_to(g.player.ride.to_local(g.friends[1].position))<.01,"seat follows car")
	g.player.dismount(true)
	g.companion(.1)
	check(not g.friends[1].seated,"friend exits")
	g.travel(21)
	g.enter(21)
	var before:int=g.coins
	g.player.position=g.ROOM+Vector3(-3,0,2.8)
	g.metro()
	g.local98.buy(41-g.indoor)
	g.player.position=g.ROOM+Vector3(0,.9,-5.6)
	g.metro()
	check(g.life.cabin.position==g.life.station_point(21),"east departure")
	g.life.tick(17.5)
	check(g.life.cabin.position==g.life.station_point(20),"west arrival")
	g.life.finish()
	check(g.indoor==20 and g.coins==before-30,"one fare for reverse trip")
	g.outside()
	g.life.journey("CNG",17)
	g.life.tick(g.life.duration*.95)
	check(g.life.cabin.position.distance_to(g.life.road_point(g.SPOTS[17]))<.1,"CNG correct end road")
	g.life.finish()
	check(g.place==17,"hospital destination")
	g.travel(0)
	var origin:Vector3=g.player.position
	g.hud.command("drink")
	g.life.tick(.3)
	g.life.finish()
	check(g.player.position.distance_to(origin)<.01 and not g.player.hero.cup.visible,"skip returns cup immediately")
	g.switch("pause")
	g.sound.finish_audio()
	print("RIDE FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
