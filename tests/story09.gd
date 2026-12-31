extends Node
var g
var failed:=0
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	for i in StoryManager.episodes.size():
		g.choose(i);g.complete_load()
		if g.mode!="cinema98" or not g.film.stage:failed+=1
		if g.film.intro:g.film.advance()
		g.film.tick(.4)
		g.film.finish()
		if i==0:g.travel(g.goal_id())
		g.interact()
		if g.mode!="dialogue":
			printerr("FAIL OPEN ",i+1," ",g.mode," ",g.gap());failed+=1;continue
		g.next_line()
		if g.player.identity!=g.episode.owner:
			printerr("FAIL OWNER ",i+1);failed+=1
		if g.phase==2:
			if not g.player.ride or g.course.size()!=5:
				printerr("FAIL ROAD ",i+1);failed+=1
			g.player.dismount(true)
			g.phase=1
		else:
			g.travel(g.goal_id())
			g.interact()
			if g.mode=="loading":
				g.complete_load()
				g.respawn(g.ROOM+Vector3(0,0,-4.9))
				g.interact()
			if i in [0,1] and is_instance_valid(g.life.pickup):
				for j in (1 if i==0 else 3):
					g.player.position=g.life.pickup.global_position
					g.interact()
				if g.mode!="finish":failed+=1;printerr("FAIL PICKUP ",i)
			elif g.episode.task=="tea" and g.mode=="scene94":g.life.finish()
			elif g.mode not in ["task","camera"]:
				printerr("FAIL TASK ",i+1," ",g.mode," ",g.gap());failed+=1
			elif g.mode=="camera":g.close_camera()
		g.switch("play")
		if g.indoor>=0:g.outside()
		await get_tree().physics_frame
		print("CHECK EPISODE ",i+1)
	print("STORY ENTRY FAILURES ",failed)
	g.switch("pause")
	g.sound.finish_audio()
	g.switch("pause")
	g.sound.finish_audio()
	await get_tree().create_timer(.22).timeout
	get_tree().quit(failed)
