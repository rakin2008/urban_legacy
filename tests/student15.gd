extends Node
var g
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func tap(key:String):
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.hud.pieces.has(key),"HUD button "+key)
	if g.hud.pieces.has(key):
		var point:Vector2=g.hud.pieces[key].get_center()
		g.hud.press(0,point)
		g.hud.release(0)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.clock=12.
	g.coins=4999
	g.travel(5)
	g.enter(5)
	g.plus.open("hostel");g.plus.command("u_rent")
	check(g.coins==4999 and not g.plus.val("hostel"),"remote fee rejected")
	g.player.position=g.ROOM+Vector3(-5,0,-4.2)
	g.plus.command("u_rent")
	check(g.coins==4999 and not g.plus.val("hostel"),"insufficient funds")
	g.coins=15000
	var day:int=g.life.state.day
	await tap("u_rent")
	check(g.coins==10000 and g.plus.hostel_due()==day+30,"exact 5000 booking and 30 days")
	g.plus.open("hostel");g.plus.command("u_rent")
	check(g.coins==5000 and g.plus.hostel_due()==day+60,"advance payment extends due")
	var history:Array=g.plus.val("hostel_history",[])
	check(history.size()==2 and history.back().amount==5000,"receipt ledger")
	g.life.state.day=g.plus.hostel_due()-3
	check(g.plus.hostel_status().contains("3D"),"phone upcoming fee")
	g.life.state.day+=3
	check(g.plus.hostel_status().contains("TODAY"),"phone due date")
	g.life.state.day+=1
	check(g.plus.hostel_status().contains("OVERDUE"),"phone overdue")
	g.plus.open("hostel");g.plus.command("u_rent")
	check(g.coins==0 and g.plus.hostel_due()==int(g.life.state.day)+30,"overdue payment restarts period")
	g.player.position=g.ROOM+g.campus.PANEL
	check(g.campus.request(5),"lift to library")
	for i in 700:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	g.player.position=g.ROOM+Vector3(-5,21,-2)
	check(g.action_label()=="LIBRARY","physical library action")
	g.interact()
	check(g.plus.page=="library" and g.mode=="city10","library opens")
	await tap("u_subject0")
	check(g.mode=="scene94" and g.player.hero.read_book and g.player.hero.seated and is_instance_valid(g.life.turning_page),"reading animation and page mesh")
	g.life.tick(.4)
	check(g.life.turning_page.rotation.z>0.1 and g.life.turning_page.rotation.z<PI,"animated page hinge")
	check(g.life.state.skill==0,"no skill before completion")
	g.life.tick(6.)
	check(g.life.state.skill==2 and g.plus.val("subject_0_Science")==1 and g.plus.val("knowledge_0")==2,"subject and knowledge award")
	check(not g.player.hero.read_book and g.life.book==null and g.mode=="play","reading cleanup")
	g.life.finish()
	check(g.life.state.skill==2,"double completion prevented")
	g.interact();g.plus.command("u_subject1")
	check(g.mode!="scene94" and g.plus.val("subject_0_Literature")==0,"daily repeat blocked")
	g.plus.open("hostel");g.plus.command("u_floor_task")
	check(not g.plus.val("floor_task_0",{}).is_empty(),"floor task accepted")
	g.plus.finish_floor_task()
	check(g.coins==0,"remote reward rejected")
	g.player.position=g.ROOM+g.campus.TASK_POINT+Vector3.UP*21
	check(g.action_label()=="COMPLETE","physical task prompt")
	g.interact()
	g.life.tick(4.6)
	check(g.coins==120 and g.plus.val("floor_task_0",{}).is_empty(),"task completion reward")
	g.interact()
	check(g.coins==120,"no duplicate reward")
	g.player.position=g.ROOM+g.campus.PANEL+Vector3.UP*21
	check(g.campus.request(0),"lift returns to reception")
	for i in 700:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	g.outside()
	g.clock=12.5
	g.travel(1);g.enter(1)
	g.player.position=g.ROOM+g.campus.CLASS_POINT
	check(g.action_label()=="CLASS","physical classroom prompt")
	g.interact();g.plus.command("u_attend")
	check(g.mode!="scene94","class closed during lunch")
	g.clock=13.5
	await tap("u_attend")
	check(g.mode=="scene94" and g.life.clip=="Class" and g.player.hero.seated,"afternoon class scene")
	g.life.tick(8.1)
	check(g.plus.val("class_total_0")==1 and g.plus.val("knowledge_0")==3,"class knowledge credit")
	g.interact();g.plus.command("u_attend")
	check(g.mode!="scene94","no repeated attendance")
	g.plus.leave()
	g.set_player_identity(1)
	g.player.position=g.ROOM+Vector3(5.8,0,-4.09)
	check(g.action_label()=="LIBRARY","college physical library")
	g.interact();g.plus.command("u_subject1")
	check(g.mode=="scene94","second character can read same day")
	g.switch("play")
	check(g.plus.val("subject_1_Literature")==0 and g.life.study_subject=="General","cancelled study does not give skill")
	g.interact();g.plus.command("u_subject2")
	check(g.mode=="scene94","second character can restart study")
	g.life.tick(6.1)
	check(g.plus.val("subject_1_Computing")==1 and g.plus.val("knowledge_1")==2 and g.plus.val("knowledge_0")==3,"independent character knowledge")
	g.save()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.STORE)==OK,"save written")
	var saved:Dictionary=cfg.get_value("game","inventory9",{})
	check(saved.get("ul10_hostel_history",[]).size()==3 and saved.get("ul10_subject_0_Science",0)==1 and saved.get("ul10_floor_done_0_5",0)>0,"fee receipt subject task persisted")
	g.switch("pause")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
