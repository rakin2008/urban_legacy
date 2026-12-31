extends RefCounted
# Street stories in Free Roam. Each step is playable on the existing street grid.
const TITLES=["শেষ বাসের ব্যাগ","হারানো ক্যামেরা","রাতের সাক্ষী","উধাও রিকশাচালক","নকল পরিচয়পত্র","সাত নম্বর ফাইল"]
const DATA=[
[[0,"talk","চায়ের দোকানি বলল, কলেজের সামনে ব্যাগ ছিনতাই হয়েছে।"],[1,"chase","লাল জামার ছিনতাইকারীকে ধরে ব্যাগ খুঁজে বের করো।"],[3,"find","ব্যাগের ভেতর বাসের টিকিট। পার্কে হারানো খামটা খোঁজো।"],[15,"duel","বাস টার্মিনালে পথ আটকে দাঁড়িয়েছে একজন।"],[18,"talk","থানায় ব্যাগ ফেরত দাও। টিকিটে হাইপারের ক্যামেরার নম্বর!"]],
[[4,"talk","হাইপারের ক্যামেরা চুরি গেছে। দোকানের কর্মীকে জিজ্ঞেস করো।"],[2,"find","বাজারে ক্যামেরার খাপটা খুঁজে নাও।"],[11,"duel","গ্যারেজে চোরের সঙ্গী পথ আটকে রেখেছে।"],[12,"sport","মাঠের সাক্ষী কথা বলবে ম্যাচ জিতলে।"],[4,"talk","হাইপারকে খাপটা দেখাও। লেকের ধারে শেষ ছবি উঠেছিল।"]],
[[14,"find","রাতে লেকের ধারে মেমোরি কার্ড পড়ে আছে।"],[24,"talk","পল্লবীর যাত্রী শেষ ট্রেনে একজনকে দেখেছিলেন।"],[25,"chase","কাজীপাড়ায় সন্দেহভাজনকে অনুসরণ করো।"],[26,"duel","আগারগাঁও স্টেশনে সাক্ষীকে নিরাপদ করো।"],[18,"talk","জবানবন্দি দাও। এক রিকশাচালক এখনও নিখোঁজ।"]],
[[15,"talk","নিখোঁজ চালকের ভাই শেষ ভাড়ার ঠিকানা জানেন।"],[6,"find","আবাসনের কাছে চালকের পরিচয়পত্র খুঁজে নাও।"],[11,"chase","গ্যারেজের সামনে দালালকে থামাও।"],[17,"duel","হাসপাতালের গেট থেকে হুমকিদাতাকে সরাও।"],[17,"talk","হাসপাতালে চালককে খুঁজে পেয়েছ। পরিবারকে খবর দাও।"]],
[[22,"talk","মলে ডাকাতির সময় নকল পরিচয়পত্র ব্যবহার হয়েছে।"],[2,"chase","বাজারে নকল কার্ডের বাহককে থামাও।"],[3,"duel","পার্কে সাক্ষীর পাশে দাঁড়াও।"],[10,"bat","ক্রিকেট ম্যাচটা শেষ করো। স্কোরারের কাছে আসল ছবি আছে।"],[19,"talk","আদালতে ছবিটা জমা দাও। এবার শেষ ফাইল খুঁজতে হবে।"]],
[[20,"talk","শেষ ট্রেনের যাত্রী বললেন, খামটা পূর্ব স্টেশনে গেছে।"],[21,"find","পূর্ব মেট্রোর বাইরে আসল খামটা খুঁজে নাও।"],[9,"duel","বাজারে প্রথম বাধা পেরোও।"],[8,"chase","দোকানের সামনে পালিয়ে যাওয়া লোকটাকে থামাও।"],[13,"duel","এরিনায় শেষ বাধা পেরিয়ে সাক্ষীকে রক্ষা করো।"],[19,"talk","আদালতে শেষ ফাইল জমা দাও। নিখোঁজ চালক এখন সাক্ষী।"]]]
var g
var actor
var clue
var point:=Vector3.ZERO
var base:=Vector3.ZERO
var wait:=0.
var time:=0.
var combo:=0
var pattern:=0.
var strike_cd:=0.
var counter10:=0.
var challenge:=""
func current()->int:return int(g.inventory.get("case98",-1))
func progress()->int:return int(g.inventory.get("leg98",0))
func row()->Array:return DATA[current()][progress()]
func active()->bool:
	return g!=null and current()>=0 and not g.story and not g.jobs.active() and not g.tracking() and g.indoor<0
func available()->int:return mini(int(g.inventory.get("solved98",0)),5)
func ready(world):
	g=world
	if current()>=0:load_leg()
func clear():
	if is_instance_valid(actor):actor.queue_free()
	if is_instance_valid(clue):clue.queue_free()
	actor=null
	clue=null
	challenge=""
func begin(id:int):
	if id<0 or id>available() or g.jobs.active() or g.tracking() or g.story:return
	if g.indoor>=0:g.outside()
	g.player.dismount(true)
	g.friend=-1
	g.arrange()
	g.services11.store("case98",id)
	g.services11.store("leg98",0)
	if id==2 or id==5:
		g.clock=21.5
		g.lighting()
	load_leg()
	g.switch("play")
	g.save()
func load_leg():
	counter10=0.
	clear()
	var task:=row()
	var kind:String=task[1]
	base=g.SPOTS[task[0]]
	point=base
	# Keep chases on pavements alongside roads instead of through buildings.
	var z:float=roundf(base.z/100.)*100.
	var x:float=roundf(base.x/100.)*100.
	if kind in ["duel","chase","find"]:
		if absf(base.x-x)<absf(base.z-z):
			base.x=x+9.31*signf(base.x-x+.001)
		else:base.z=z+9.31*signf(base.z-z+.001)
		point=base
		if kind=="find":point+=lane()*4.
	if kind in ["talk","chase","duel"]:
		actor=g.life.person(g,12+(progress()+current())%10,"",point)
		actor.rig.mat.set_shader_parameter("shirt",Color("943e30" if kind!="talk" else "28615a"))
		actor.visible=false
	elif kind=="find":
		clue=Node3D.new()
		g.add_child(clue)
		clue.position=point+Vector3.UP*.27
		g.life.block(clue,Vector3.ZERO,Vector3(.47,.316,.065),"dbac55")
		g.life.block(clue,Vector3(0,.04,-.037),Vector3(.31,.147,.01),"f4e4b9")
		clue.visible=false
	wait=0.
	time=0.
	combo=0
	strike_cd=0.
	pattern=0.
	g.refresh_marker()
func lane()->Vector3:
	return Vector3.FORWARD if absf(base.x-roundf(base.x/100.)*100.)<10. else Vector3.RIGHT
func end():
	clear()
	g.services11.remove_key("case98")
	g.services11.remove_key("leg98")
	g.refresh_marker()
	g.save()
func next():
	var id:=current()
	if id<0:return
	g.services11.store("leg98",progress()+1)
	if progress()>=DATA[id].size():
		var reward:=85 if int(g.inventory.get("solved98",0))>id else 340+id*45
		g.services11.store("solved98",maxi(id+1,g.inventory.get("solved98",0)))
		g.services11.earn(reward)
		g.loved+=2
		end()
		g.toast(TITLES[id]+" • শেষ • "+str(reward)+" টাকা")
	else:
		load_leg()
		g.save()
		g.toast(row()[2])
func tick(dt:float):
	if is_instance_valid(actor):actor.visible=false
	if is_instance_valid(clue):clue.visible=false
	if not active() or g.mode!="play":return
	var pos:Vector3=g.player.position
	var d:=pos.distance_to(point)
	if d>74.:return
	var kind:String=row()[1]
	time+=dt
	if is_instance_valid(clue):
		clue.visible=true
		clue.rotation.y=time*2.5
	if not actor:return
	actor.visible=true
	var velocity:=0.
	var delta:Vector3=pos-point
	if kind=="chase" and d<24.:
		pattern+=dt
		var prev:=point
		point=base+lane()*sin(pattern*.49)*8.25
		velocity=prev.distance_to(point)/maxf(.001,dt)
		if velocity>.02:actor.rotation.y=atan2(prev.x-point.x,prev.z-point.z)
		g.refresh_marker()
	elif kind=="duel" and d<9. and not g.player.ride:
		strike_cd=maxf(0.,strike_cd-dt)
		counter10=maxf(0,counter10-dt)
		wait+=dt*(1.22 if current()>=4 and combo>=3 else 1.)
		if d>1.5:
			point=point.move_toward(pos,1.9*dt)
			point=base+(point-base).limit_length(6.)
			point.y=0.
			velocity=1.9
		if wait>2.45:
			wait=0.
			actor.punch=.38
			if d<2.12 and g.player.crouch:
				counter10=.84
				g.toast("COUNTER • PUNCH")
			if d<2.12 and not g.player.crouch:
				g.player.health=maxf(1.,g.player.health-8.)
				combo=maxi(0,combo-1)
				g.toast("DUCK চাপলে আঘাত এড়ানো যাবে")
		g.refresh_marker()
	if kind!="chase" and d>.05:actor.rotation.y=atan2(-delta.x,-delta.z)
	actor.position=point
	actor.speaking=kind=="talk" and d<4.
	actor.pose(dt,velocity)
func near()->bool:
	return active() and not g.player.ride and g.player.position.distance_to(point)<(2.45 if row()[1]=="chase" else 3.3)
func use()->bool:
	if not near():return false
	match row()[1]:
		"duel":g.toast("কাছে গিয়ে PUNCH চাপো • আঘাতের আগে DUCK")
		"sport","bat":
			challenge="goal" if row()[1]=="sport" else "bat"
			g.launch(challenge,true)
		_:
			g.sound.say("",row()[2],1)
			next()
	return true
func hit():
	if not near() or row()[1]!="duel" or g.player.position.distance_to(point)>2.28 or strike_cd>0:return
	if wait>1.68:
		g.toast("ওর পালা • DUCK")
		return
	strike_cd=.51
	actor.strain=.75
	combo+=2 if counter10>0 else 1
	counter10=0.
	if combo>=4+current()/2:next()
func overlay(h):
	if not active():return
	var task:=row()
	var x:float=h.C.x-270
	h.panel(x,92,540,115,h.NIGHT,12,h.SEA)
	h.txt(TITLES[current()]+"   •   "+str(progress()+1)+"/"+str(DATA[current()].size()),h.C.x,112,21,h.SUN,h.bn,1)
	h.txt(task[2],h.C.x,144,19,h.PAPER,h.bn,1,520)
	var action:String={"talk":"TALK","chase":"CATCH","find":"TAKE","sport":"MATCH","bat":"MATCH","duel":("DUCK!" if wait>1.68 else "PUNCH")+"  "+str(combo)+"/"+str(4+current()/2)}[task[1]]
	h.txt(g.DB.PLACES[task[0]]+"    /    "+h.meters(g.gap())+"    /    "+action,h.C.x,181,19,h.SEA,h.FONT,1)
func menu(h):
	h.header("MIRPUR   /   CASE FILES","FREE ROAM    •    "+str(g.inventory.get("solved98",0))+" / 6",810,575)
	for i in 6:
		var x:float=h.C.x-355+360*(i%2)
		var y:float=h.C.y-130+73*floori(i/2.)
		h.bn_btn("case98_"+str(i),("× " if i>available() else "")+TITLES[i],x,y,350,59,i<=available(),21)
	if current()>=0:
		h.btn("resume","CONTINUE",h.C.x-355,h.C.y+109,346,56,true)
		h.btn("drop98","LEAVE CASE",h.C.x+6,h.C.y+109,346,56)
	else:h.txt("ম্যাপে গন্তব্য দেখো • ঘটনাস্থলে গিয়ে USE চাপো",h.C.x,h.C.y+122,21,h.SEA,h.bn,1)
	h.btn("resume","BACK",h.C.x-355,h.C.y+183,710,53)
