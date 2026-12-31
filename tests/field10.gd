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
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	var t=g.trip
	await tap("services10")
	await tap("u_base")
	check(g.mode=="journey99" and t.region==4,"base entry")
	var cash:int=g.coins
	for j in 6:
		t.hero.position=t.field.route[j]
		await tap("rescue10")
		check(t.field.phase==j+1,"objective "+str(j))
	check(g.coins==cash+420,"relief payout")
	await tap("back99")
	await tap("tour99")
	await tap("go99_1")
	t.hero.position=t.field.hazards[0][0].position
	t.tick(.01)
	check(g.mode=="city10" and g.plus.page=="ward","wildlife injury")
	await tap("u_care")
	check(g.place==17 and g.player.health==100,"hospital discharge")
	g.travel(20)
	g.enter(20)
	g.life.journey("Metro",26)
	check(g.life.line10==[20,24,25,26],"rail order")
	for j in 2:
		g.life.time=6.2+2.7*(j+1)
		g.life.tick(.01)
		check(g.life.cabin.position.distance_to(g.life.station_point(24+j))<1.,"intermediate "+str(j))
	g.life.finish()
	check(g.indoor==26,"exit at final stop")
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.25).timeout
	print("FAILURES ",fails)
	get_tree().quit(fails)
