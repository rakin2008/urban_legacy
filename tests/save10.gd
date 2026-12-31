extends Node
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func _ready():
	if FileAccess.file_exists("user://mirpur03.cfg"):
		push_error("Use an empty, temporary user directory for the save test.")
		get_tree().quit(1)
		return
	var main=preload("res://scenes/Main.tscn")
	var cfg:=ConfigFile.new()
	cfg.set_value("game","chapter9",8)
	cfg.set_value("game","wallet",3000)
	cfg.set_value("game","inventory9",{"ball":1,"bat":1,"summit99_1":true,"solved98":2})
	cfg.save("user://mirpur03.cfg")
	var g=main.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	check(g.index==8 and g.coins==3000 and g.inventory.summit99_1,"99 progress")
	g.plus.open("pack")
	g.plus.command("u_ball")
	check(g.plus.prop.get_child_count()==11,"held football")
	g.plus.open("pack")
	g.plus.command("u_bat")
	check(g.plus.prop.get_child_count()==5,"held bat")
	g.plus.open("cars")
	g.plus.slot=5
	g.plus.command("u_buy")
	g.plus.open("garage")
	g.plus.command("u_tune")
	g.plus.command("u_paint")
	g.plus.leave()
	var car=g.player.ride
	car.position=g.plus.barriers[0][0].position
	car.speed=11.
	car.velocity=Vector3.FORWARD*11.
	g.plus.debris(.03)
	check(g.plus.barriers[0][3]>0,"road impact")
	g.plus.arrest()
	g.plus.command("u_hear")
	g.plus.command("u_serve")
	g.save()
	var cash:int=g.coins
	g.switch("pause")
	g.sound.finish_audio()
	g.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	g=main.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.plus.tick(.01)
	check(g.coins==cash and g.plus.days()==7 and g.player.identity==1,"custody reload")
	check(g.plus.owned(5) and g.plus.val("color5")==1 and g.plus.val("tune5"),"garage reload")
	check(g.inventory.summit99_1 and g.inventory.solved98==2 and g.inventory.ball==1,"old inventory retained")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",fails)
	get_tree().quit(fails)
