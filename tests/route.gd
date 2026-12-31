extends Node
# Feed steering, gas and brake to the player's controller on an empty course.
# This test does not move the driver or change car transforms.
var failed:=0
var g
func _ready():
	if not OS.get_cmdline_user_args().has("--test"):
		get_tree().quit(2)
		return
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	g.quality_mode(1)
	for id in ([] if OS.get_cmdline_user_args().has("--jobs-only") else [2,8,13,17,36,47,51]):
		g.picked=0
		g.choose(id)
		g.complete_load()
		g.interact()
		g.next_line()
		g.traffic.suspend()
		var car=g.player.ride
		var passed:=0
		for i in 6300:
			if g.mode=="finish":break
			var local:Vector3=car.to_local(g.objective())
			var dist:float=local.length()
			var steering:=clampf(atan2(local.x,-local.z)*1.86,-1,1)
			var desired:=minf(12.,3.1+maxf(dist-6.9,0.)*.64)
			if absf(steering)>.53:desired=3.52
			g.hud.keys.clear()
			if car.speed<desired:g.hud.keys["gas"]=true
			elif car.speed>desired+1:g.hud.keys["brake"]=true
			g.hud.stick=Vector2(steering,0)
			await get_tree().physics_frame
			if g.check!=passed:
				passed=g.check
				print("CP ",passed," ",car.position if is_instance_valid(car) else g.player.position)
		var valid:bool=g.mode=="finish" and g.cleared.has(id)
		print("ROAD TEST ",id+1," ",valid," ",g.race_time," at ",g.player.position," ",g.mode)
		if not valid:failed+=1
	g.free_play()
	for index in 6:
		g.hud.command("jobs")
		g.hud.command("startjob"+str(index))
		g.traffic.suspend()
		var car=g.player.ride
		for i in 6400:
			if g.mode=="thanks":break
			var local:Vector3=car.to_local(g.objective())
			var dist:float=local.length()
			var steering:=clampf(atan2(local.x,-local.z)*1.86,-1,1)
			var desired:=minf(14.,3.1+maxf(dist-6.9,0.)*.59)
			if absf(steering)>.53:desired=3.52
			if g.jobs.final_leg() and dist<5.5:desired=0
			g.hud.keys.clear()
			if car.speed<desired:g.hud.keys["gas"]=true
			elif car.speed>desired+.1:g.hud.keys["brake"]=true
			g.hud.stick=Vector2(steering,0)
			await get_tree().physics_frame
		var win:bool=g.mode=="thanks" and g.jobs.win_counts.has(index)
		print("JOB TEST ",index+1," ",win," at ",g.player.position," ",g.mode,"  ",g.jobs.clock)
		if not win:failed+=1
		g.hud.command("donejob")
	g.switch("pause")
	g.sound.finish_audio()
	for _i in 12:
		OS.delay_msec(8)
		await get_tree().process_frame
	get_tree().quit(failed)
