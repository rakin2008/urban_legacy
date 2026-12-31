extends Node
var g
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1
func tap(k:String):
	await get_tree().process_frame
	await get_tree().process_frame
	check(g.hud.pieces.has(k),"HUD "+k)
	if g.hud.pieces.has(k):
		var p:Vector2=g.hud.pieces[k].get_center()
		g.hud.press(0,p);g.hud.release(0)
func _ready():
	g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.clock=9.
	g.travel(1);g.enter(1)
	g.coins=2499
	g.plus.open("office");g.plus.command("u_college_pay")
	check(g.coins==2499,"remote college payment blocked")
	g.player.position=g.ROOM+g.campus.OFFICE_POINT
	check(g.action_label()=="FEE OFFICE","physical college fee office")
	g.plus.command("u_college_pay")
	check(g.coins==2499,"insufficient funds blocked")
	g.coins=7500
	var day:int=g.life.state.day
	await tap("u_college_pay")
	check(g.coins==5000 and g.plus.college_due()==day+30,"2500 college fee / thirty days")
	check(g.plus.val("college_history",[]).size()==1,"first college receipt")
	g.interact();await tap("u_college_pay")
	check(g.coins==2500 and g.plus.college_due()==day+60,"prepayment extends")
	check(not g.plus.val("hostel") and g.plus.hostel_due()==0,"independent hostel account")
	g.life.state.day=g.plus.college_due()
	check(g.plus.college_status().contains("TODAY"),"college due reminder")
	g.life.state.day+=1
	check(g.plus.college_status().contains("OVERDUE"),"college overdue reminder")
	g.interact();await tap("u_college_pay")
	check(g.coins==0 and g.plus.college_due()==int(g.life.state.day)+30,"late college payment")
	g.campus.tick_routine(.1)
	check(g.campus.college_students.size()==2,"college students instantiated")
	var student:Node3D=g.campus.college_students[0]
	var original:=student.position
	g.clock=15.
	g.campus.tick_routine(.5)
	check(student.position.distance_to(original)>.01,"student scheduled movement")
	for i in 1800:g.campus.tick_routine(1./60.)
	check(student.position.distance_to(g.campus.college_destination(4,0))<.2 and student.read_book,"afternoon classroom arrival")
	g.clock=12.5
	for i in 1800:g.campus.tick_routine(1./60.)
	check(student.position.distance_to(g.campus.college_destination(3,0))<.2 and not student.read_book,"lunch canteen arrival")
	g.outside()
	g.travel(5);g.enter(5)
	g.coins=5000
	g.player.position=g.ROOM+Vector3(-5,0,-4.2)
	g.plus.open("hostel");g.plus.command("u_rent")
	check(g.coins==0 and g.plus.val("hostel"),"hostel still 5000")
	g.player.position=g.ROOM+g.campus.PANEL
	check(g.campus.request(4),"lift to fifth floor")
	for i in 700:
		if not g.campus.travelling:break
		g.campus.tick(1./60.)
	check(g.campus.current==4,"arrive recreation floor")
	g.player.position=g.ROOM+Vector3(-5,16.8,-2)
	g.plus.open("hostel");g.plus.command("u_floor_task")
	g.player.position=g.ROOM+g.campus.TASK_POINT+Vector3.UP*16.8
	g.interact()
	check(g.mode=="scene94" and is_instance_valid(g.life.activity_prop) and g.player.hero.activity_pose==4,"task prop and animation")
	g.life.tick(.7);g.life.finish()
	check(g.coins==0 and not g.plus.val("floor_task_0",{}).is_empty() and g.player.hero.activity_pose==0,"cancel activity no reward")
	g.interact();g.life.tick(4.6)
	check(g.coins==120 and g.plus.val("floor_task_0",{}).is_empty(),"activity completion reward")
	g.player.position=g.ROOM+g.campus.REC_POINT+Vector3.UP*16.8
	check(g.action_label()=="PLAY GAMES","local recreation prompt")
	g.interact()
	check(g.mode=="recreation16" and g.recreation.game=="menu","game menu opens")
	var r=g.recreation
	var old_opponent:int=r.opponent
	await tap("rec_opponent")
	check(r.opponent!=old_opponent and r.opponent!=g.player.identity,"invite different NPC")
	await tap("rec_difficulty")
	check(r.difficulty==2,"hard difficulty")
	await tap("rec_difficulty");await tap("rec_difficulty")
	check(r.difficulty==1,"normal difficulty restored")
	await tap("rec_tennis")
	check(r.game=="tennis","tennis selected")
	check(is_instance_valid(r.view3d) and r.view3d.get_parent()==g.room and r.view3d.camera.current,"in-world table camera")
	check(r.view3d.actors.size()==2 and r.view3d.actors[0].style==g.player.identity and r.view3d.actors[1].style==r.opponent,"two actual 3D avatars")
	check(not g.player.hero.visible and r.view3d.tokens[0].mesh is SphereMesh,"3D ball and no duplicate original avatar")
	r.tick(1.2)
	check(r.rival==1,"miss scores opponent")
	for i in 20:
		if not r.result.is_empty():break
		r.lane=r.ball_lane;r.phase=.90;r.hit();r.tick(1.)
	check(r.result=="YOU WIN" and r.score==5,"tennis match scored")
	await tap("rec_menu");await tap("rec_chess")
	check(r.board.size()==64 and r.board[60]==6,"chess board")
	check(r.view3d.tokens.size()==64 and r.view3d.squares.size()==64 and r.view3d.tokens[60].get_child_count()>2,"3D chess geometry")
	check(not r.legal(r.board,52,20,1) and r.legal(r.board,52,36,1),"pawn legal movement")
	await tap("sq_52");await tap("sq_36")
	check(r.board[36]==1 and r.board[52]==0,"chess touch and opponent move")
	var custom:Array=[]
	custom.resize(64);custom.fill(0)
	custom[60]=6;custom[4]=-4;custom[0]=-6;custom[52]=4
	check(not r.legal(custom,52,51,1),"king safety prevents pinned move")
	var castle:Array=[]
	castle.resize(64);castle.fill(0)
	castle[60]=6;castle[63]=4;castle[4]=-6
	check(r.legal(castle,60,62,1),"legal kingside castling")
	var castled:Array=r.applied(castle,60,62,1)
	check(castled[62]==6 and castled[61]==4 and castled[63]==0,"castle moves king and rook")
	castle[5]=-4
	check(not r.legal(castle,60,62,1),"castling through check rejected")
	var ep:Array=[]
	ep.resize(64);ep.fill(0);ep[60]=6;ep[4]=-6;ep[28]=1;ep[27]=-1
	r.ep_square=19
	check(r.legal(ep,28,19,1),"en passant legal")
	check(r.applied(ep,28,19,1)[27]==0,"en passant captured pawn removed")
	r.ep_square=-1
	await tap("rec_menu");await tap("rec_carrom")
	check(r.discs.size()==8,"carrom rack")
	check(r.view3d.tokens.size()==8 and r.view3d.tokens[0].mesh is CylinderMesh,"3D carrom tokens")
	await tap("rec_hit")
	check(r.in_motion,"carrom strike")
	for i in 900:
		r.tick(1./60.)
		if not r.in_motion and r.carrom_turn==1:break
	check(r.carrom_turn==1 or not r.result.is_empty(),"carrom turns")
	r.discs[1]=Vector2(-.91,-.91)
	r.velocities[1]=Vector2.ZERO
	r.in_motion=true
	var before:int=r.rival
	r.carrom_tick(.01)
	check(r.rival==before+1,"pocket scored")
	r.close()
	check(g.mode=="play" and r.view3d==null and g.player.hero.visible and g.player.camera.current,"return to physical hostel / camera restored")
	g.save()
	var cfg:=ConfigFile.new()
	check(cfg.load(g.STORE)==OK,"save persisted")
	var saved:Dictionary=cfg.get_value("game","inventory9",{})
	check(saved.get("ul10_college_history",[]).size()==3 and saved.get("ul10_rec_tennis_0_wins",0)==1,"college ledger and game record saved")
	g.switch("pause");g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
