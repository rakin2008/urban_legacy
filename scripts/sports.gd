extends RefCounted
# Two small playable sports events, with shared touch controls and different mechanics.
var hud
var player_pos:=Vector2(.35,.55)
var mate:=Vector2(.50,.24)
var rival:=Vector2(.64,.63)
var keeper:=Vector2(.94,.5)
var ball:=Vector2(.35,.55)
var ball_v:=Vector2.ZERO
var owned:=true
var wing:=Vector2(.48,.78)
var marker98:=Vector2(.69,.2)
var wing_pass:=false
var dive_delay:=0.
var strike:=0.
var fans98:=[]
var fielders:=[]
var last_hit:=0
var cast_age:=0.
var catch_name:=""
var catch_kg:=0.
var fish_index:=0
var shot_to:=.36
var chance:=0.

var clock:=0.
var goals:=0
var opponent:=0
var runs:=0
var balls:=0
var wickets:=0
var phase:=0
var delivery:=0.
var aim:=.5
var note:=""
var goal_delay:=0.
var cooldown:=0.

var action_delay:=0.
var burst:=0.
var alternative:=false

func skill_move():
	if hud.timed_out or goal_delay>0 or action_delay>0:return
	if owned:
		burst=.65
		action_delay=2.4
		note="SPRINT"
	else:
		action_delay=.85
		if player_pos.distance_to(ball)<.10:
			owned=true
			cooldown=.45
			ball_v=Vector2.ZERO
			note="TACKLE WON"
		else:note="TOO FAR"

func start(h):
	burst=0.
	action_delay=0.
	alternative=false
	hud=h
	cast_age=0.
	catch_name=""
	strike=0.
	dive_delay=0.
	last_hit=0
	clear97()
	if h.g.challenge in ["goal","bat"]:build97(h.g.challenge=="goal")
	player_pos=Vector2(.32,.55)
	mate=Vector2(.43,.24)
	wing=Vector2(.48,.78)
	marker98=Vector2(.69,.2)
	rival=Vector2(.62,.6)
	keeper=Vector2(.94,.5)
	ball=player_pos
	ball_v=Vector2.ZERO
	owned=true
	clock=50.
	goals=0
	opponent=0
	runs=0
	balls=0
	wickets=0
	phase=0
	delivery=0.
	aim=.5
	note=""
	goal_delay=0.
	cooldown=0.

func tick(dt:float,kind:String):
	dt=minf(dt,.05)
	cooldown=maxf(0,cooldown-dt)
	if kind=="goal":
		if goal_delay>0:
			goal_delay-=dt
			return
		clock=maxf(0,clock-dt)
		action_delay=maxf(0.,action_delay-dt)
		burst=maxf(0.,burst-dt)
		var input:Vector2=hud.axis()
		player_pos=(player_pos+Vector2(input.x*.26,input.y*.43)*dt*(1.65 if burst>0. else 1.)).clamp(Vector2(.04,.09),Vector2(.96,.91))
		if owned or note!="PASS":mate=mate.move_toward(Vector2(clampf(player_pos.x+.13,.1,.86),clampf(player_pos.y-.28,.13,.87)),dt*.16)
		if owned or note!="PASS":wing=wing.move_toward(Vector2(clampf(player_pos.x+.18,.1,.89),clampf(player_pos.y+.27,.16,.86)),dt*.18)
		marker98=marker98.move_toward(Vector2(maxf(.56,ball.x+.04),clampf(ball.y,.14,.86)),dt*.115)
		rival=rival.move_toward(ball,dt*.10)
		dive_delay=maxf(0.,dive_delay-dt)
		strike=maxf(0.,strike-dt)
		if owned:
			shot_to=.36 if input.y<-.18 else (.64 if input.y>.18 else (.36 if keeper.y>=.5 else .64))
			keeper.y=move_toward(keeper.y,clampf(.5+(player_pos.y-.5)*.24,.417,.583),dt*.21)
		elif dive_delay<=0.:
			keeper.y=move_toward(keeper.y,clampf(ball.y,.35,.65),dt*.19)
		if owned:
			ball=player_pos+Vector2(.018,0)
			if minf(rival.distance_to(player_pos),marker98.distance_to(player_pos))<.026 and cooldown<=0:
				ball_v=Vector2(-.33,0)
				owned=false
				cooldown=1.6
				note="DEFENDER TOOK THE BALL"
		else:
			ball+=ball_v*dt
			ball_v=ball_v.move_toward(Vector2.ZERO,dt*.20)
			if ball.x>=.99:
				if absf(ball.y-.5)<.17 and absf(ball.y-keeper.y)>.058:
					goals+=1
					note="GOAL!"
					hud.g.sound.play("goal")
					if goals>=2 and goals>opponent:hud.g.win();return
				else:note="SAVED / WIDE"
				reset_pitch()
			elif ball.x<=.01:
				opponent+=1
				note="OPPONENT SCORES"
				reset_pitch()
			else:
				if ball.y<.04 or ball.y>.96:ball_v.y*=-.65;ball.y=clampf(ball.y,.04,.96)
				if (wing if wing_pass else mate).distance_to(ball)<.052 and cooldown<.2 and note=="PASS":
					# A successful pass switches control to the receiving teammate.
					var old:=player_pos
					player_pos=wing if wing_pass else mate
					if wing_pass:wing=old
					else:mate=old
					owned=true
					note="PASS COMPLETE"
				elif player_pos.distance_to(ball)<.04 and cooldown<=0:
					owned=true
				elif rival.distance_to(ball)<.035 and ball_v.length()<.19 and cooldown<=0:
					ball_v=Vector2(-.35,0)
					cooldown=1.1
		if clock<=0:
			if goals>opponent:
				hud.g.win()
				return
			note="TIME UP • TRY AGAIN"
			hud.timed_out=true
	elif kind=="bat":
		if cooldown>0:return
		delivery+=dt*.57
		aim=clampf(aim+hud.axis().x*dt*.75,.08,.92)
		if delivery>=1.07 and not hud.timed_out:
			flight97=0
			if phase==0:
				wickets+=1
				note="MISSED • WICKET"
			else:note="NO BALL • TRY AGAIN"
			end_ball()
	elif kind=="fish":
		if cast_age>0:
			cast_age=maxf(0.,cast_age-dt)
			if cast_age<=0 and hud.score>=2:hud.g.win()
			return
		delivery+=dt
		if delivery>8.:
			delivery=0.
			note="WAIT FOR THE BITE"

func reset_pitch():
	player_pos=Vector2(.34,.52)
	mate=Vector2(.46,.22)
	wing=Vector2(.48,.78)
	marker98=Vector2(.69,.2)
	rival=Vector2(.63,.60)
	ball=player_pos
	owned=true
	ball_v=Vector2.ZERO
	goal_delay=.8
	cooldown=.8

func kick(pass_to_mate:bool):
	if not owned or goal_delay>0 or hud.timed_out:return
	owned=false
	ball=player_pos+Vector2(.024,0)
	var direction:Vector2
	if pass_to_mate:
		wing_pass=hud.axis().y>.12
		var receiver:=wing if wing_pass else mate
		direction=(receiver-ball).normalized()
		ball_v=direction*maxf(.62,receiver.distance_to(ball)*1.4)
		note="PASS"
		cooldown=.25
	else:
		var target_y:float=shot_to
		dive_delay=.23
		strike=.34
		direction=Vector2(.997,target_y)-ball
		ball_v=direction.normalized()*(1.59 if hud.g.inventory.has("ball") else 1.47)
		note="SHOT"
		cooldown=.65

func cricket_hit():
	if cooldown>0 or hud.timed_out:return
	if phase==0:
		var accuracy:=absf(delivery-.85)
		var gap:=minf(absf(aim-.28),absf(aim-.75))
		var gain:int=0
		if alternative:
			if accuracy<.22:gain=2 if gap>.12 else 1
			elif accuracy>.34:wickets+=1
		elif accuracy<(.108 if hud.g.inventory.has("bat") else .08):gain=6 if gap>.13 else 2
		elif accuracy<.18:gain=4 if gap>.09 else 1
		elif accuracy<.29:gain=1
		else:wickets+=1
		last_hit=gain
		flight97=gain
		runs+=gain
		note=("+%d RUNS"%gain) if gain>0 else ("DOT BALL" if alternative and accuracy<=.34 else "WICKET")
	else:
		var accuracy:=absf(delivery-.76)
		var wicket:float=[.5,.4,.61,.46,.53,.38][balls%6]
		if accuracy<(.16 if alternative else .11) and absf(aim-wicket)<(.08 if alternative else .14):
			opponent+=1
			note="WICKET • WELL BOWLED"
		else:note="BATTER SCORES"
	end_ball()

func end_ball():
	balls+=1
	delivery=0.
	cooldown=1.05
	if phase==0 and (balls>=6 or wickets>=3):
		if runs<8:
			hud.timed_out=true
			note="NEED 8 RUNS • TRY AGAIN"
			return
		phase=1
		alternative=false
		balls=0
		note="NOW BOWL • TAKE TWO WICKETS"
	elif phase==1:
		if opponent>=2:
			hud.g.win()
		elif balls>=6:
			hud.timed_out=true
			note="NEED TWO WICKETS • TRY AGAIN"

func draw(kind:String):
	var h=hud
	var x:float=h.W*.12
	var w:float=h.W*.68
	var y:=116.
	var ht:float=h.H-215.
	h.panel(h.C.x-275,16,550,77,Color("091e28e7"),12)
	if kind=="goal":
		h.txt("FOOTBALL   %d : %d  •  %02ds"%[goals,opponent,ceili(clock)],h.C.x,53,36,h.SUN,h.ITALIC,1)
		h.txt(("AIM   /   TOP" if shot_to<.5 else "AIM   /   BOTTOM") if owned else note,h.C.x,111,21,h.PAPER,h.FONT,1)
		h.txt("PASS   /   "+("LOWER WING" if hud.axis().y>.12 else "UPPER WING"),h.C.x,h.H-35,18,h.SEA,h.FONT,1)
		h.btn("sport_move",("SPRINT" if owned else "TACKLE") if action_delay<=0 else "%.1fs"%action_delay,h.W-318,h.H-118,132,54,action_delay<=0,19)
		h.orb("pass_ball",Vector2(h.W-108,h.H-202),47,"PASS")
		h.orb("shoot_ball",Vector2(h.W-108,h.H-91),52,"SHOOT",false,h.SUN)
		var base:Vector2=h.place("stick",Vector2(100,h.H-105),67)
		h.draw_circle(base,67,h.SHADE)
		h.draw_circle(base+h.stick*44,28,h.SEA)
	else:
		h.rect(x+w*.08,y+ht*.83,w*.84,9,h.NIGHT)
		h.draw_circle(Vector2(x+w*(.08+.84*aim),y+ht*.83+4),10,h.SUN)
		h.rect(h.C.x-130,h.H-123,260,10,h.NIGHT)
		h.rect(h.C.x-130+260*(.77 if phase==0 else .66),h.H-123,42,10,h.SEA)
		h.draw_circle(Vector2(h.C.x-130+260*delivery,h.H-118),8,h.PAPER)
		# Glowing Batting Sweet-Spot Timing Ring / Bowling Aim Cue
		var sweet_target:=0.85 if phase==0 else 0.76
		var err:=absf(delivery-sweet_target)
		var ring_col:Color=Color("22c55e") if err<0.11 else (Color("facc15") if err<0.22 else Color("38bdf8"))
		var ring_r:float=clampf(14.0+err*58.0,14.0,46.0)
		var ring_pos:=Vector2(h.C.x,h.H-174.0)
		h.draw_arc(ring_pos,18.0,0,TAU,32,Color("facc15aa"),2.5,true)
		h.draw_arc(ring_pos,ring_r,0,TAU,32,ring_col,3.5,true)
		h.txt("PERFECT!" if err<0.11 else ("ঠিক সময়ে শট!" if phase==0 else "টার্গেটে বল করো!"),ring_pos.x,ring_pos.y-28.0,13,ring_col,h.bn,1)
		h.txt("CRICKET   %d RUNS   |   %d/6   |   %d WICKETS"%[runs,balls,wickets],h.C.x,48,32,h.SUN,h.ITALIC,1)
		h.txt("BATTING • 8 RUNS TO QUALIFY" if phase==0 else "BOWLING • %d/2 WICKETS"%opponent,h.C.x,82,21,h.PAPER,h.FONT,1)
		if phase==1:
			var lane:float=[.5,.4,.61,.46,.53,.38][balls%6]
			h.draw_arc(Vector2(x+w*(.08+.84*lane),y+ht*.83+4),18,0,TAU,24,Color("facc15"),3.5)
		h.btn("sport_style",("GROUND" if alternative else "LOFT") if phase==0 else ("YORKER" if alternative else "PACE"),h.W-322,h.H-159,132,52,alternative,18)
		h.orb("bat_hit",Vector2(h.W-110,h.H-133),52,"BAT" if phase==0 else "BOWL",false,h.SUN)
		var base:Vector2=h.place("stick",Vector2(100,h.H-105),66)
		h.draw_circle(base,66,h.SHADE)
		h.draw_circle(base+Vector2(h.stick.x*45,0),27,h.SEA)
	h.txt(note,h.C.x,h.H-69,22,h.PAPER,h.FONT,1)
	if hud.timed_out:h.btn("resetgame","TRY AGAIN",h.C.x-100,h.H-57,200,45,true)
	h.btn("close","BACK",h.W-114,24,89,44)

var pitch97:Node3D
var players97:=[]
var orb97:MeshInstance3D
var bat97:Node3D
var bowl_ring97:MeshInstance3D
var bowl_line97:MeshInstance3D
var flight97:=0
var football97:=false
var previous_fov97:=61.
var key97:OmniLight3D

func clear97():
	if pitch97:
		pitch97.queue_free()
		pitch97=null
		bowl_ring97=null
		bowl_line97=null
		players97.clear()
		fans98.clear()
		fielders.clear()
		hud.g.player.camera.fov=previous_fov97
		hud.g.player.view(0,true)

func slab97(pos:Vector3,size:Vector3,col:String):
	return hud.g.life.block(pitch97,pos,size,col)

func build97(football:bool):
	var g=hud.g
	football97=football
	flight97=0
	pitch97=Node3D.new()
	g.add_child(pitch97)
	pitch97.position=Vector3(0,350,0)
	var cam:Camera3D=g.player.camera
	previous_fov97=cam.fov
	cam.fov=56
	key97=OmniLight3D.new()
	pitch97.add_child(key97)
	key97.position=Vector3(0,14,0)
	key97.omni_range=49
	key97.light_energy=2.2
	key97.omni_attenuation=.45
	slab97(Vector3(0,-.18,0),Vector3(96,.32,90),"345639")
	for i in 14:slab97(Vector3(i*2.5-16.25,-.04,0),Vector3(2.5,.08,26),"47754a" if i%2 else "417046")
	for i in 5:
		slab97(Vector3(0,.35+i*.62,-14-i),Vector3(48,.72,1.12),"3b4953")
		for j in 8:slab97(Vector3(j*5.7-20,1.+i*.62,-14-i),Vector3(5.2,.52,.64),"9f4b34" if (j+i)%3==0 else "16586a")
	for j in (9 if g.city.lite else 23):
		var spectator=g.life.person(pitch97,12+j%10,"",Vector3(-18.+(j*7%19)*2.,.24+(j%5)*.62,-14.-j%5))
		spectator.seated=true
		spectator.pose(.55,0.)
		spectator.rig.set_detail(2)
		fans98.append(spectator)
	for i in 9:
		g.label97(pitch97,Vector3(i*4.-16,.63,-12.82),"HPX    /    MIRPUR")
	slab97(Vector3(0,.52,-13),Vector3(38,1.08,.18),"102635")
	if football:
		for x in [-15.,0.,15.]:slab97(Vector3(x,.012,0),Vector3(.087,.02,18),"dee4cc")
		for i in 32:
			var a:=i*TAU/32.
			slab97(Vector3(sin(a)*2.42,.014,cos(a)*2.42),Vector3(.49,.02,.075),"eee5ce").rotation.y=a
		for s in [-1,1]:
			slab97(Vector3(0,.012,s*9),Vector3(30,.02,.1),"eaeeda")
			slab97(Vector3(s*10.8,.012,0),Vector3(.09,.02,10),"eee5ce")
			for k in [-1,1]:
				slab97(Vector3(s*12.9,.012,k*5),Vector3(4.2,.02,.1),"eee5ce")
				slab97(Vector3(s*15,1.15,k*3.06),Vector3(.12,2.3,.12),"f5f5f0")
			slab97(Vector3(s*15,2.3,0),Vector3(.13,.13,6.24),"f5f5f0")
			for k in 13:slab97(Vector3(s*15.85,1.14,k*.5-3),Vector3(.022,2.3,.026),"c8d1c2")
			for k in 6:slab97(Vector3(s*15.85,k*.45,0),Vector3(.024,.024,6.1),"c8d1c2")
	else:
		slab97(Vector3(0,.008,0),Vector3(3.5,.02,17),"b49965")
		for s in [-1,1]:
			slab97(Vector3(0,.024,s*5.95),Vector3(3.5,.02,.07),"fff6df")
			for k in [-1,0,1]:slab97(Vector3(k*.135,.46,s*7.2),Vector3(.058,.92,.058),"efdfa3")
			slab97(Vector3(0,.94,s*7.2),Vector3(.39,.042,.053),"fff4d5")
	if football:
		for j in 2:
			var side_actor=g.life.person(pitch97,6+j,"",Vector3.ZERO)
			side_actor.rig.mat.set_shader_parameter("shirt",Color("0f6993" if j==0 else "ab3326"))
			fielders.append(side_actor)
	if not football:
		for j in 4:
			var defender=g.life.person(pitch97,13+j,"",Vector3((1 if j%2==0 else -1)*(8.+j),0,4.5 if j<2 else -8.))
			defender.rig.mat.set_shader_parameter("shirt",Color("a92f26"))
			fielders.append(defender)
	for i in 4:
		var human=g.life.person(pitch97,[0,1,3,4][i],"",Vector3.ZERO)
		players97.append(human)
		human.rig.mat.set_shader_parameter("shirt",Color("0f6993" if i<2 and football or i==0 else "ab3326"))
		if i==0:
			g.label97(human,Vector3.UP*2.18,"YOU" if football else "BAT").billboard=BaseMaterial3D.BILLBOARD_ENABLED
	if not football:
		bat97=g.life.block(players97[0],Vector3(.44,.71,-.22),Vector3(.17,1.15,.09),"f1ce89")
		# Glowing 3D pitch bounce target ring & bowling trajectory strip
		var rmesh:=TorusMesh.new()
		rmesh.inner_radius=0.38
		rmesh.outer_radius=0.52
		bowl_ring97=MeshInstance3D.new()
		bowl_ring97.mesh=rmesh
		var rmat:=StandardMaterial3D.new()
		rmat.albedo_color=Color("facc15")
		rmat.emission_enabled=true
		rmat.emission=Color("facc15")
		rmat.emission_energy_multiplier=1.8
		bowl_ring97.material_override=rmat
		bowl_ring97.position=Vector3(0.0,0.06,2.2)
		pitch97.add_child(bowl_ring97)
		var lmesh:=BoxMesh.new()
		lmesh.size=Vector3(0.10,0.03,12.5)
		bowl_line97=MeshInstance3D.new()
		bowl_line97.mesh=lmesh
		var lmat:=StandardMaterial3D.new()
		lmat.albedo_color=Color(0.98,0.82,0.18,0.65)
		lmat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		lmat.emission_enabled=true
		lmat.emission=Color("fde047")
		lmat.emission_energy_multiplier=1.2
		bowl_line97.material_override=lmat
		bowl_line97.position=Vector3(0.0,0.04,0.0)
		pitch97.add_child(bowl_line97)
	var mesh:=SphereMesh.new()
	mesh.radius=.236 if football else .166
	mesh.height=mesh.radius*2
	orb97=g.prop(pitch97,mesh,Vector3.ZERO,Color("fff9dd" if football else "e23326"))
	if football:
		for k in 6:
			var patch:=SphereMesh.new()
			patch.radius=.076
			patch.height=.152
			g.prop(orb97,patch,[Vector3.UP,Vector3.DOWN,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK][k]*.178,Color("222831"))
	cam.position=pitch97.position+(Vector3(0,17,18) if football else Vector3(0,7.4,15))
	cam.look_at(pitch97.position)
	render97(.01)

func render97(dt:float):
	var cam:Camera3D=hud.g.player.camera
	chance+=dt
	for j in fans98.size():
		var fan=fans98[j]
		if goal_delay>.04 or (not football97 and cooldown>.13 and last_hit>=4):
			fan.position.y=.24+(j%5)*.62+.16*absf(sin(chance*7.+j))
			fan.rig.rotate_joint(5,2.58,0.,-.4)
			fan.rig.rotate_joint(11,2.58,0.,.4)
		else:
			fan.position.y=.24+(j%5)*.62
			fan.pose(dt,0.)
	if football97:
		for j in 2:
			var support=fielders[j]
			var where:=wing if j==0 else marker98
			var at:=Vector3((where.x-.5)*30,0,(where.y-.5)*18)
			var change:Vector3=at-support.position
			support.position=at
			if change.length()>.001:support.rotation.y=atan2(-change.x,-change.z)
			support.pose(dt,minf(6.,change.length()/maxf(dt,.001)))
		var positions:=[player_pos,mate,rival,keeper]
		for i in 4:
			var actor=players97[i]
			var pos:Vector2=positions[i]
			var dest:=Vector3((pos.x-.5)*30,0,(pos.y-.5)*18)
			var delta:Vector3=dest-actor.position
			actor.position=dest
			if delta.length()>.001:actor.rotation.y=atan2(-delta.x,-delta.z)
			else:actor.rotation.y=-PI/2 if i<2 else PI/2
			actor.pose(dt,minf(6,delta.length()/maxf(dt,.001)))
		if strike>0.:
			players97[0].rig.rotate_joint(14,1.35*sin(PI*strike/.34),0.,.08)
			players97[0].rig.rotate_joint(15,-.22,0.,0.)
		if not owned and ball.x>.81:
			players97[3].rig.rotate_joint(5,1.36,0.,-.62)
			players97[3].rig.rotate_joint(11,1.36,0.,.62)
		orb97.position=Vector3((ball.x-.5)*30,.25+.62*sin(PI*strike/.34),(ball.y-.5)*18)
		orb97.rotation.z-=dt*ball_v.x*18.
		cam.position.x=lerpf(cam.position.x,orb97.position.x*.54,minf(1,dt*4))
		cam.look_at(pitch97.position+Vector3(cam.position.x*.8,0,0))
	else:
		var t:=clampf(1.-cooldown/1.05,0,1)
		players97[0].position=Vector3(-.46,0,6.23)
		players97[1].position=Vector3(.48,0,-9+minf(delivery*8,2.7))
		players97[1].rotation.y=PI
		for i in 2:
			players97[i+2].position=Vector3(-6 if i==0 else 6,0,-3.4)
			players97[i+2].rotation.y=PI
		for i in 4:players97[i].pose(dt,4. if i==1 and delivery<.32 else 0.)
		players97[0].rotation.y=(aim-.5)*1.5
		players97[1].arms[1].rotation.x=3.*sin(minf(1,delivery*3)*PI)
		bat97.rotation.x=.47+2.4*sin(minf(1,t*2.)*PI)
		players97[0].arms[1].rotation.x=bat97.rotation.x
		for j in 2:
			var actor=players97[j]
			actor.rig.animate(actor,0.,0.,false,false)
		for j in fielders.size():
			var runner=fielders[j]
			var base:=Vector3((1 if j%2==0 else -1)*(8.+j),0,4.5 if j<2 else -8.)
			var target:=Vector3((aim-.5)*22.,0,-7.5) if cooldown>0 and last_hit>0 else base
			runner.position=runner.position.move_toward(target,dt*4.5)
			runner.rotation.y=atan2(runner.position.x-target.x,runner.position.z-target.z)
			runner.pose(dt,4.3 if runner.position.distance_to(target)>.15 else 0.)
		var f:=delivery/.85
		orb97.position=Vector3((aim-.5)*.5,.21+absf(f-.67)*2.18,-6.2+12.28*f)
		if is_instance_valid(bowl_ring97):
			var tx:float=(aim-.5)*2.0
			bowl_ring97.position=Vector3(tx,0.06,2.2 if phase==1 else 4.2)
			var sweet:bool=absf(delivery-(0.85 if phase==0 else 0.76))<0.12
			var sc:float=1.0+0.25*sin(chance*12.0) if sweet else 1.0
			bowl_ring97.scale=Vector3(sc,1.0,sc)
			var rm:=bowl_ring97.material_override as StandardMaterial3D
			if rm!=null:
				rm.emission=Color("22c55e") if sweet else Color("facc15")
				rm.albedo_color=rm.emission
		if is_instance_valid(bowl_line97):
			bowl_line97.position=Vector3((aim-.5)*1.0,0.04,0.1)
			bowl_line97.visible=(cooldown<=0.0)
		if cooldown>0:
			orb97.position=Vector3((aim-.5)*t*26,.76+sin(PI*t)*flight97,6.-t*float(flight97)*3.1) if flight97>0 else Vector3(0,.3,7.12)

func reel98():
	if cast_age>0.:return
	if delivery<=5. or delivery>=6.3:
		note="WAIT FOR THE BITE"
	else:
		hud.score+=1
		fish_index=(int(delivery*100)+hud.score+hud.g.life.state.day)%5
		catch_name=hud.g.local98.fish[fish_index]
		catch_kg=snappedf([1.7,2.3,.53,.28,.14][fish_index]+absf(sin(delivery*34.))*.37,.01)
		cast_age=3.
		note="CAUGHT"
		var key:="fish98_"+str(fish_index)
		hud.g.services11.store(key,hud.g.inventory.get(key,0)+1)
		hud.g.save()
	delivery=0.
