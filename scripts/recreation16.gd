extends RefCounted
var g
var view3d:Node3D
var opponent:=1
var difficulty:=1
const LEVEL_NAMES=["EASY","NORMAL","HARD"]
var original_hero_visible:=true
var game:="menu"
var score:=0
var rival:=0
var result:=""
var phase:=0.
var lane:=1
var ball_lane:=1
var round_id:=0
var returned:=false
var board:Array=[]
var selected:=-1
var turn:=1
var rook_rights:Dictionary={}
var ep_square:=-1
var halfmoves:=0
var positions:Dictionary={}
var discs:Array=[]
var velocities:Array=[]
var shot_angle:=0.
var in_motion:=false
var shots:=0
var carrom_turn:=0
var carrom_wait:=0.
const POCKETS=[Vector2(-.91,-.91),Vector2(.91,-.91),Vector2(-.91,.91),Vector2(.91,.91)]
func open(world):
	g=world
	if not g.campus.near_recreation():return
	if opponent==g.player.identity:opponent=posmod(opponent+1,12)
	game="menu"
	g.switch("recreation16")
func release_stage():
	if is_instance_valid(view3d):
		view3d.queue_free()
		view3d=null
		if is_instance_valid(g.player.hero):g.player.hero.visible=original_hero_visible
		g.player.camera.make_current()
func close():
	release_stage()
	game="menu"
	g.switch("play")
func start(kind:String):
	if not g.campus.near_recreation() or kind not in ["tennis","chess","carrom"]:return
	release_stage()
	if opponent==g.player.identity:opponent=posmod(opponent+1,12)
	game=kind;score=0;rival=0;result="";phase=0.;lane=1;ball_lane=1;round_id=0;returned=false
	selected=-1;turn=1
	rook_rights={0:true,7:true,56:true,63:true};ep_square=-1;halfmoves=0;positions.clear()
	if kind=="chess":
		board=[-4,-2,-3,-5,-6,-3,-2,-4,-1,-1,-1,-1,-1,-1,-1,-1]
		for i in 32:board.append(0)
		board.append_array([1,1,1,1,1,1,1,1,4,2,3,5,6,3,2,4])
		positions[position_key(1)]=1
	if kind=="carrom":
		discs=[Vector2(0,.78),Vector2.ZERO]
		for i in 6:discs.append(Vector2.from_angle(i*TAU/6.)*.17)
		velocities=[]
		for i in discs.size():velocities.append(Vector2.ZERO)
		shot_angle=0.;in_motion=false;shots=0;carrom_turn=0;carrom_wait=0.
	original_hero_visible=g.player.hero.visible
	g.player.hero.visible=false
	view3d=preload("res://scripts/recreation_view17.gd").new()
	g.room.add_child(view3d)
	view3d.setup(g,self)
func end_match(message:String):
	if not result.is_empty():return
	result=message
	var key:="rec_"+game+"_"+str(g.player.identity)
	g.plus.put(key,int(g.plus.val(key))+1)
	if message=="YOU WIN":
		g.plus.put(key+"_wins",int(g.plus.val(key+"_wins"))+1)
		g.character_f.finish_activity("sports" if game=="tennis" else "gaming",key+"_"+str(g.plus.val(key+"_wins")),30)
	g.save()
func tennis_point(won:bool):
	if won:score+=1
	else:rival+=1
	if score>=5 or rival>=5:
		end_match("YOU WIN" if score>rival else "OPPONENT WINS")
		return
	phase=0.;returned=false;round_id+=1;ball_lane=posmod(round_id*2+1,3)
func hit():
	if game!="tennis" or not result.is_empty() or returned:return
	var assist:=.10 if g.character_f.boosted("sports") else 0.
	if phase>=[.58,.72,.84][difficulty]-assist and phase<=[1.24,1.16,1.08][difficulty]+assist and lane==ball_lane:
		returned=true
		if is_instance_valid(view3d):view3d.pulse(0)
	else:tennis_point(false)
func tick(dt:float):
	if is_instance_valid(view3d):view3d.sync(self,dt)
	if not result.is_empty():return
	if game=="tennis":
		phase+=dt
		if not returned and phase>[1.26,1.18,1.10][difficulty]:tennis_point(false)
		elif returned and phase>=1.85:
			# Every third successful return is rallied back by the rival.
			if round_id%[4,3,2][difficulty]==[3,2,1][difficulty]:
				phase=0.;returned=false;round_id+=1;ball_lane=posmod(round_id*2+1,3)
			else:tennis_point(true)
	elif game=="carrom":
		if in_motion:
			carrom_tick(dt)
		elif carrom_turn==1:
			carrom_wait+=dt
			if carrom_wait>=.6:
				var goal:=Vector2.ZERO
				for i in range(1,discs.size()):
					if discs[i]!=Vector2(9,9):goal=discs[i];break
				var direction:Vector2=(goal-discs[0]).normalized()
				if difficulty==2:
					var pocket:Vector2=POCKETS[0]
					for q in POCKETS:
						if goal.distance_to(q)<goal.distance_to(pocket):pocket=q
					var contact:Vector2=goal-(pocket-goal).normalized()*.14
					direction=(contact-discs[0]).normalized()
				elif difficulty==0:direction=direction.rotated(.18*sin(shots+carrom_wait))
				velocities[0]=direction*[2.0,2.4,2.95][difficulty]
				if is_instance_valid(view3d):view3d.pulse(1)
				in_motion=true;carrom_wait=0.
# Carrom practice: both players pocket any coin, first four wins. No wagers.
func shoot():
	if game!="carrom" or in_motion or carrom_turn!=0 or not result.is_empty():return
	velocities[0]=Vector2(sin(shot_angle),-cos(shot_angle))*2.8
	in_motion=true;shots+=1
	if is_instance_valid(view3d):view3d.pulse(0)
func carrom_tick(dt:float):
	var steps:=maxi(1,ceili(dt/.012))
	var step:=dt/steps
	for sub in steps:
		for i in discs.size():
			if discs[i]==Vector2(9,9):continue
			var pos:Vector2=discs[i]+velocities[i]*step
			var vel:Vector2=velocities[i]*exp(-1.7*step)
			for pocket in POCKETS:
				if pos.distance_to(pocket)<.12:
					pos=Vector2(9,9);vel=Vector2.ZERO
					if i!=0:
						if carrom_turn==0:score+=1
						else:rival+=1
					break
			if pos!=Vector2(9,9):
				if absf(pos.x)>.94:pos.x=clampf(pos.x,-.94,.94);vel.x*=-.73
				if absf(pos.y)>.94:pos.y=clampf(pos.y,-.94,.94);vel.y*=-.73
			discs[i]=pos;velocities[i]=vel
		for i in discs.size():
			for j in range(i+1,discs.size()):
				if discs[i]==Vector2(9,9) or discs[j]==Vector2(9,9):continue
				var d:Vector2=discs[j]-discs[i]
				var length:=d.length()
				if length<.14:
					var n:=d/length if length>.0001 else Vector2.RIGHT
					var overlap:float=(.14-length)*.5
					discs[i]-=n*overlap;discs[j]+=n*overlap
					var impulse:float=(velocities[i]-velocities[j]).dot(n)
					if impulse>0:
						velocities[i]-=n*impulse*.95;velocities[j]+=n*impulse*.95
	if score>=4 or rival>=4:
		in_motion=false;end_match("YOU WIN" if score>rival else "OPPONENT WINS");return
	for v in velocities:
		if v.length()>.045:return
	in_motion=false
	carrom_turn=1-carrom_turn
	discs[0]=Vector2(0,.78 if carrom_turn==0 else -.78)
	for i in velocities.size():velocities[i]=Vector2.ZERO
# Chess: regular moves, check, castling, en passant, mate, stalemate, auto-queen promotion.
func pseudo(b:Array,src:int,dst:int,attack:bool=false)->bool:
	if src==dst or src<0 or dst<0 or src>=64 or dst>=64:return false
	var p:int=b[src]
	if p==0 or p*b[dst]>0:return false
	var dx:=dst%8-src%8
	var dy:=floori(dst/8.)-floori(src/8.)
	var ax:=absi(dx);var ay:=absi(dy)
	match absi(p):
		1:
			var dir:=-1 if p>0 else 1
			if ax==1 and dy==dir:return attack or b[dst]!=0
			if attack or dx!=0 or b[dst]!=0:return false
			if dy==dir:return true
			return dy==dir*2 and floori(src/8.)==(6 if p>0 else 1) and b[src+dir*8]==0
		2:return ax*ay==2
		6:return maxi(ax,ay)==1
		3:
			if ax!=ay:return false
		4:
			if dx!=0 and dy!=0:return false
		5:
			if ax!=ay and dx!=0 and dy!=0:return false
		_:return false
	var step:=signi(dx)+signi(dy)*8
	var i:=src+step
	while i!=dst:
		if b[i]!=0:return false
		i+=step
	return true
func checked(b:Array,side:int)->bool:
	var king:=b.find(6*side)
	if king<0:return true
	for i in 64:
		if b[i]*side<0 and pseudo(b,i,king,true):return true
	return false
func is_castle(b:Array,src:int,dst:int,side:int)->bool:
	if b[src]!=6*side or absi(dst-src)!=2 or src!=(60 if side==1 else 4):return false
	var step:=signi(dst-src)
	var rook:=src+(3 if step>0 else -4)
	if not rook_rights.get(rook,false) or b[rook]!=4*side or checked(b,side):return false
	for i in range(src+step,rook,step):
		if b[i]!=0:return false
	var mid:=b.duplicate()
	mid[src+step]=mid[src];mid[src]=0
	return not checked(mid,side)
func is_ep(b:Array,src:int,dst:int,side:int)->bool:
	if b[src]!=side or dst!=ep_square or b[dst]!=0:return false
	var dir:=-1 if side==1 else 1
	return absi(dst%8-src%8)==1 and floori(dst/8.)-floori(src/8.)==dir and b[dst-dir*8]==-side
func applied(b:Array,src:int,dst:int,side:int)->Array:
	var next:=b.duplicate()
	if is_ep(b,src,dst,side):next[dst+8*side]=0
	if is_castle(b,src,dst,side):
		var d:=signi(dst-src)
		var rook:=src+(3 if d>0 else -4)
		next[src+d]=next[rook];next[rook]=0
	next[dst]=next[src];next[src]=0
	if absi(next[dst])==1 and floori(dst/8.) in [0,7]:next[dst]=5*side
	return next
func legal(b:Array,src:int,dst:int,side:int)->bool:
	if src<0 or dst<0 or src>=64 or dst>=64:return false
	if b[src]*side<=0 or absi(b[dst])==6:return false
	if not (pseudo(b,src,dst) or is_ep(b,src,dst,side) or is_castle(b,src,dst,side)):return false
	return not checked(applied(b,src,dst,side),side)
func moves(side:int)->Array:
	var out:Array=[]
	for i in 64:
		if board[i]*side<=0:continue
		for j in 64:
			if legal(board,i,j,side):out.append(Vector2i(i,j))
	return out
func move_chess(src:int,dst:int):
	var p:int=board[src]
	var side:=signi(p)
	var capture:bool=board[dst]!=0 or is_ep(board,src,dst,side)
	board=applied(board,src,dst,side)
	if absi(p)==6:
		rook_rights[0 if side<0 else 56]=false
		rook_rights[7 if side<0 else 63]=false
	if rook_rights.has(src):rook_rights[src]=false
	if rook_rights.has(dst):rook_rights[dst]=false
	ep_square=floori((src+dst)/2.) if absi(p)==1 and absi(dst-src)==16 else -1
	halfmoves=0 if absi(p)==1 or capture else halfmoves+1
func position_key(side:int)->String:
	return str(board)+str(rook_rights)+str(ep_square)+str(side)
func check_draw(side:int)->bool:
	var key:=position_key(side)
	positions[key]=int(positions.get(key,0))+1
	if halfmoves>=100 or positions[key]>=3:
		end_match("DRAW");return true
	var material:Array=[]
	for p in board:
		if p!=0 and absi(p)!=6:material.append(absi(p))
	if material.is_empty() or (material.size()==1 and material[0] in [2,3]):
		end_match("DRAW");return true
	return false
func chess_square(i:int):
	if game!="chess" or turn!=1 or not result.is_empty() or i<0 or i>63:return
	if board[i]>0:selected=i;return
	if selected<0 or not legal(board,selected,i,1):return
	move_chess(selected,i);selected=-1
	if is_instance_valid(view3d):view3d.pulse(0)
	var options:=moves(-1)
	if options.is_empty():end_match("YOU WIN" if checked(board,-1) else "DRAW");return
	if check_draw(-1):return
	var pick:Vector2i=options[0]
	var best:=-999
	for m in options:
		var mscore:int=absi(board[m.y])*10-absi(board[m.x])
		if difficulty==0:mscore=-int(m.x+m.y)
		elif difficulty==2:
			var next:Array=applied(board,m.x,m.y,-1)
			mscore+=8 if checked(next,1) else 0
			mscore+=int(7-absf(m.y%8-3.5)-absf(floori(m.y/8.)-3.5))
			for j in 64:
				if next[j]>0 and legal(next,j,m.y,1):mscore-=absi(next[m.y])*8;break
		if mscore>best:best=mscore;pick=m
	move_chess(pick.x,pick.y)
	if is_instance_valid(view3d):view3d.pulse(1)
	if moves(1).is_empty():end_match("OPPONENT WINS" if checked(board,1) else "DRAW")
	else:check_draw(1)
func command(k:String):
	if k=="close":close();return
	if k=="rec_menu":release_stage();game="menu";return
	if k=="rec_difficulty" and game=="menu":difficulty=(difficulty+1)%3;return
	if k=="rec_opponent" and game=="menu":
		opponent=(opponent+1)%12
		if opponent==g.player.identity:opponent=(opponent+1)%12
		return
	if k in ["rec_tennis","rec_chess","rec_carrom"]:start(k.substr(4));return
	if not result.is_empty():return
	if game=="tennis":
		if k=="rec_left":lane=maxi(0,lane-1)
		elif k=="rec_right":lane=mini(2,lane+1)
		elif k=="rec_hit":hit()
	elif game=="carrom":
		if not in_motion and carrom_turn==0:
			if k=="rec_left":shot_angle=maxf(-1.1,shot_angle-.12)
			elif k=="rec_right":shot_angle=minf(1.1,shot_angle+.12)
			elif k=="rec_hit":shoot()
	elif game=="chess" and k.begins_with("sq_"):chess_square(int(k.substr(3)))
func f_hint(i:int)->bool:
	return game=="chess" and selected>=0 and g.character_f.boosted("gaming") and legal(board,selected,i,1)
func draw(h):
	var x:float=h.C.x
	var y:float=h.C.y
	if game=="menu":
		h.header("RECREATION","INVITE A FRIEND / 1 VS 1 / FREE PLAY",960,640)
		h.btn("rec_opponent","INVITE: "+g.CP.NAMES[opponent],x-300,y-154,285,60,true,22)
		h.btn("rec_difficulty",LEVEL_NAMES[difficulty],x+15,y-154,285,60,false,22)
		for i in 3:
			h.btn(["rec_tennis","rec_chess","rec_carrom"][i],["TABLE TENNIS","CHESS","CARROM"][i],x-300,y-72+i*83,600,66,true)
		return
	# In-world camera shows the actual room, table, pieces and avatars.
	h.panel(24,18,h.W-48,83,Color(.03,.08,.13,.86),12)
	h.txt(game.to_upper()+" / "+LEVEL_NAMES[difficulty],45,43,24,h.PAPER)
	h.txt(g.CP.NAMES[g.player.identity]+" vs "+g.CP.NAMES[opponent],45,75,21,h.SEA)
	var status:=result if not result.is_empty() else ("CHECK / WHITE TO MOVE" if checked(board,1) else "WHITE TO MOVE") if game=="chess" else "%d  –  %d"%[score,rival]
	h.txt(status,x,y-h.H*.5+49,30,h.SUN,h.FONT,1)
	h.btn("rec_menu","GAMES",h.W-225,34,104,48,false,19)
	h.btn("close","EXIT",h.W-111,34,80,48,false,19)
	if not is_instance_valid(view3d):return
	if game=="chess":
		for i in 64:
			var rect:Rect2=view3d.chess_rect(i,h)
			h.pieces["sq_"+str(i)]=rect
			if i==selected:h.rect(rect.position.x,rect.position.y,rect.size.x,rect.size.y,Color(1,.8,.2,.20))
			elif f_hint(i):h.rect(rect.position.x,rect.position.y,rect.size.x,rect.size.y,Color(.1,.9,.5,.27))
		h.panel(34,h.H-66,h.W-68,42,Color(.03,.08,.13,.8))
		h.txt("Tap a white piece, then a destination",x,h.H-45,21,h.PAPER,h.FONT,1)
	else:
		h.panel(x-315,h.H-110,630,96,Color(.03,.08,.13,.8))
		h.btn("rec_left","LEFT",x-286,h.H-72,150,54)
		h.btn("rec_hit","RETURN" if game=="tennis" else "STRIKE",x-115,h.H-72,230,54,true)
		h.btn("rec_right","RIGHT",x+136,h.H-72,150,54)
		var hint:String="Return when ball reaches your lane" if game=="tennis" else ("Aim and strike" if carrom_turn==0 else g.CP.NAMES[opponent]+" is playing")
		h.txt(hint,x,h.H-90,20,h.PAPER,h.FONT,1)
