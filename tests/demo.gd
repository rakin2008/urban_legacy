extends Node
# Reproducible gameplay trailer camera. Run in --write-movie mode at 20 fps.
var g
var h
var frame:=0

func _ready():
	if not OS.get_cmdline_user_args().has("--test"):
		get_tree().quit(2)
		return
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	h=g.hud
	g.quality_mode(2)
	g.switch("title")

func _process(_dt):
	frame+=1
	match frame:
		32:g.begin(true)
		53:
			g.complete_load()
			g.player.sprint=true
			h.stick=Vector2(0,-1)
		85:
			g.travel(0)
			h.stick=Vector2.ZERO
			g.hint_left=0
		94:g.interact()
		207:
			g.next_line()
			g.travel(1)
			g.respawn(Vector3(-50,0,-8.95))
			h.stick=Vector2(0,-1)
			g.hint_left=0
		245:
			g.enter(1)
			h.stick=Vector2(0,-1)
		299:g.launch("focus",false)
		311:h.attempt(h.answer)
		326:
			g.choose(2)
			g.complete_load()
			g.next_line()
			h.keys["gas"]=true
		353:h.command("horn")
		402:
			g.free_play()
			g.travel(-2)
			g.clock=17.63
			g.lighting()
			g.select_car(1)
			h.keys["gas"]=true
			g.player.yaw=.49
			g.player.steer_delay=.6
			g.player.view(0,true)
		465:
			g.jobs.begin(g,3)
			h.keys["gas"]=true
		517:
			g.clock=15.41
			g.lighting()
			g.choose(18)
			g.complete_load()
			g.hint_left=0
		530:g.interact()
		635:
			g.next_line()
			g.travel(8)
			g.hint_left=0
			g.drink()
		683:g.sound.finish_audio()
		688:get_tree().quit()
	if frame%45==0:print("recording ",frame," / ",g.mode," ",g.player.position)

