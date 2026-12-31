extends Node
# Play without touching the user's progress. Run with -- --test.
var g
var p
var h
var fails:=0
func verify(condition:bool,caption:String):
	if condition:print("PASS   ",caption)
	else:
		fails+=1
		printerr("FAILED   ",caption,"  at ",p.position,"  mode ",g.mode,"  stage ",g.phase)

func ticks(count:int):
	for i in count:await get_tree().physics_frame

func tap_point(point:Vector2,pressed:bool,finger:int):
	var event:=InputEventScreenTouch.new()
	event.position=point
	event.pressed=pressed
	event.index=finger
	get_viewport().push_input(event,true)

func tap(k:String):
	await ticks(2)
	if h.pieces.has(k):
		var point:Vector2=h.pieces[k].get_center()
		tap_point(point,true,0)
		tap_point(point,false,0)
	else:verify(false,"missing control "+k)
	await ticks(2)

func walk(target:Vector3,margin:float=0.72):
	var count:=0
	while p.position.distance_to(target)>margin and count<1400 and g.mode=="play":
		var d:Vector3=(target-p.position).rotated(Vector3.UP,-p.yaw)
		h.stick=Vector2(d.x,d.z).normalized()
		count+=1
		await get_tree().physics_frame
	h.stick=Vector2.ZERO
	await ticks(12)
	verify(count<1400,"walk to "+str(target))

func solve():
	for i in 14:
		if g.mode!="task":return
		var n:=0
		h.flash=0.
		match g.challenge:
			"focus","quiz":n=h.answer
			"memory","tea":
				h.task_t=10.
				n=h.memory[h.score]
			"reel","basket":n=h.words.find(h.deck[h.score])
			"tune":h.task_t=(TAU+asin((h.aim_gate()-.5)*2)-.28)/(2.15+h.score*.41)
			"bat":h.task_t=.78/(.592+h.score*.095)
			"beat":h.task_t=.75/.86
			"goal":h.task_t=.816
		var key:="hit" if g.challenge in ["aim","tune","bat","beat","goal"] else "ans"+str(n)
		await tap(key)
		if fails>8:return
	verify(false,"stuck task "+g.challenge)

func episode_test(i:int):
	h.command("book")
	h.book_page=floori(i/9.)
	await tap("story_"+str(i))
	if g.mode=="loading":await tap("skip")
	if i==0:await go_to_goal()
	if g.mode!="play" or g.index!=i or g.gap()>3.65:
		verify(false,"mission start "+str(i))
		return
	await tap("use")
	if g.mode!="dialogue":
		verify(false,"dialogue "+str(i))
		return
	await tap("next")
	if g.phase==2:
		verify(p.ride!=null and g.course.size()==5,"course ready "+str(i))
		for cp in g.course:
			p.ride.position=cp
			p.position=cp
			await ticks(2)
	else:
		await go_to_goal()
		await tap("use")
		if g.mode=="loading":
			await tap("skip")
			if g.indoor!=g.episode.dest:
				verify(false,"room "+str(i))
				return
			if i==0:await walk(g.objective(),1.2)
			else:
				g.respawn(g.ROOM+Vector3(0,0,-4.67))
				await ticks(3)
			await tap("use")
		if g.mode!="task":
			verify(false,"launch "+str(i))
			return
		await solve()
	verify(g.mode=="finish" and g.cleared.has(i),"episode %02d "%(i+1)+g.episode.task)
	if g.mode=="finish":
		await tap("advance")
		if g.mode=="loading":await tap("skip")
		verify(g.mode=="play" and (g.index==i+1 if i<53 else not g.story),"continue "+str(i+1))

func go_to_goal():
	await tap("map")
	await tap("track")
	if g.mode=="loading":await tap("skip")

func test_cars():
	g.travel(-2)
	g.free_play()
	for id in 18:
		await tap("fleet")
		h.fleet_page=floori(id/6.)
		await tap("auto"+str(id))
		if not p.ride:
			verify(false,"mount "+str(id))
			return
		h.keys["gas"]=true
		await ticks(18)
		verify(p.ride.slot==id and p.ride.speed>.15,"drive "+p.ride.spec[0])
		h.keys.clear()
	await tap("light")
	await tap("left")
	await tap("horn")
	verify(p.ride.lamps and p.ride.indicator==-1,"headlight and indicator")
	g.select_car(0)
	g.traffic.suspend()
	var car=p.ride
	car.position=Vector3(-3,0,48)
	car.rotation.y=0
	car.park()
	p.position=car.position
	g.vehicles[1].position=Vector3(-6.5,0,52)
	var bus=g.traffic.drivers[1]
	bus.position=Vector3(-3,0,24)
	bus.rotation.y=0.
	bus.park()
	bus.visible=true
	bus.collision_layer=2
	bus.collision_mask=7
	bus.repair()
	car.repair()
	await ticks(5)
	var pos:Vector2=h.pieces["gas"].get_center()
	tap_point(pos,true,2)
	for frame in 175:
		await ticks(1)
		if car.hp<100:break
	tap_point(pos,false,2)
	print("impact hp ",car.hp," / ",bus.hp," distance ",car.position.z-bus.position.z)
	verify(car.hp<100 and bus.hp<100 and car.position.z-bus.position.z>6.65,"sports car vs bus contact and damage")
	verify(car.model.mesh!=g.city.get_model(car.spec[1]),"dent unique to car")
	g.repair()
	verify(car.hp==100 and car.model.mesh==g.city.get_model(car.spec[1]),"repair")
	bus.collision_layer=0
	bus.collision_mask=0
	car.park()
	await tap("exit")
	verify(p.ride==null,"exit after braking")
	g.travel(-2)

func _ready():
	if not OS.get_cmdline_user_args().has("--test"):
		get_tree().quit(2)
		return
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	p=g.player
	h=g.hud
	await ticks(5)
	verify(not g.save_enabled and g.mode=="splash","protected test session")
	await tap("skip")
	await tap("story")
	await tap("skip")
	verify(g.mode=="play" and g.story,"enter story")
	if g.mode!="play":
		print("buttons ",h.pieces.keys())
		get_tree().quit(1)
		return
	await tap("jump")
	await ticks(12)
	verify(p.position.y>.3,"jump")
	await ticks(46)
	var start:Vector2=h.button_places["stick"]
	tap_point(start+Vector2(0,-67),true,1)
	tap_point(Vector2(702,302),true,2)
	var swipe:=InputEventScreenDrag.new()
	swipe.position=Vector2(742,302)
	swipe.index=2
	swipe.relative=Vector2(40,0)
	get_viewport().push_input(swipe,true)
	await ticks(5)
	verify(p.yaw<-.14 and h.stick.y<-.76,"camera drag and joystick")
	tap_point(start,false,1)
	tap_point(swipe.position,false,2)
	p.yaw=0.
	await tap("low")
	verify(p.crouch,"duck")
	await tap("sprint")
	verify(p.sprint and not p.crouch,"run")
	await walk(Vector3(-5,0,14.5))
	await walk(g.SPOTS[0],2.6)
	await tap("use")
	verify(g.mode=="dialogue","meet ALIF on foot")
	g.travel(-2)
	await test_cars()
	await tap("phone")
	for contact in range(1,12):
		await tap("face"+str(contact))
		await tap("call")
		verify(g.friend==contact and g.friends.has(contact),"contact "+str(contact))
	await tap("solo")
	await tap("pause")
	await tap("settings")
	await tap("quality")
	verify(g.city.lite and g.quality==1,"lite mode")
	await tap("edit")
	await tap("flip")
	await tap("done")
	await tap("resume")
	for place in 18:
		g.travel(place)
		await ticks(6)
		verify(g.closest()==place,"map spawn "+str(place))
		if g.DB.ROOMS.has(place):
			await tap("use")
			if g.mode=="place":await tap("inside")
			if g.mode=="loading":await tap("skip")
			verify(g.indoor==place and p.camera.position.z<9.1,"indoors "+str(place))
			await tap("door")
			await tap("skip")
			verify(g.indoor==-1,"outside")
		if fails>8:break
	g.travel(0)
	p.stamina=25
	await tap("use")
	await tap("drink")
	verify(p.stamina>90 and p.hero.sip>0,"drink tea")
	g.launch("tune",true)
	await solve()
	verify(g.cleared.is_empty() and g.mode=="play","practice separate")
	for i in 54:
		await episode_test(i)
		if fails>8:break
	verify(g.cleared.size()==54,"54 completions")
	print("SUMMARY failed ",fails,"  completed ",g.cleared.size()," crew ",StoryManager.counts)
	g.switch("pause")
	g.sound.finish_audio()
	for _i in 12:
		OS.delay_msec(8)
		await get_tree().process_frame
	get_tree().quit(1 if fails else 0)
