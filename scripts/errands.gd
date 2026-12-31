extends RefCounted
# These are optional local trips. They never advance a story episode.
const Human=preload("res://scripts/human.gd")
const ROUTES=[
	["Akif",12,1,"কলেজ গেটে চা","দুই কাপ চা নিয়ে কলেজের গেটে আয়। ক্লাস শুরুর আগে একটু আড্ডা দিই।","সময়মতো এসেছিস! ক্যান্টিনের চেয়েও এই চা ভালো।",80,[Vector2(-3,81),Vector2(-3,-3),Vector2(-50,5)]],
	["Hasan",13,10,"গ্যারেজের মাল","জারিফের গ্যারেজে চারটা চাকা পাঠিয়েছি। নামানোর সময় আস্তে থামিস।","এই চাকা লাগালেই বাসটা আবার চলবে।",140,[Vector2(-3,164),Vector2(-3,-106),Vector2(50,-105)]],
	["Nila",20,16,"মাধবদীর বাজার","বাড়ি থেকে বাজারে যাব। বড় রাস্তার মোড় থেকে আমাকে রিকশায় নিয়ে চলো।","বাজারে পৌঁছে গেছি। ব্যাগটা নিতেও ভুলিনি!",90,[Vector2(5350,3997),Vector2(5403,3997),Vector2(5405,3976)]],
	["Rafi",15,9,"মিরপুরের বাস","খেলার মাঠ থেকে টার্মিনাল পর্যন্ত বাসটা নিয়ে চলো। যাত্রীদের খেয়াল রেখো।","শেষ যাত্রীও নেমে গেছে। আরেকদিন আবার দেখা হবে।",220,[Vector2(-152,3),Vector2(-304,3),Vector2(-303,-204),Vector2(-650,-205)]],
	["Maya",21,14,"হাসপাতালের ডাক","হাসপাতালের জন্য বাক্সগুলো নিয়ে এসো। ভেতরে যন্ত্রপাতি আছে।","সবকিছু অক্ষত আছে। এখন কাজটা শুরু করতে পারব।",125,[Vector2(97,168),Vector2(97,-6),Vector2(150,-5)]],
	["Imran",16,15,"মাঠের চিঠি","সাইকেলে করে মাঠে আমন্ত্রণপত্রটা নিয়ে আসবি? সবাই অপেক্ষা করছে।","আমাদের নামটাও দেখছি পোস্টারে আছে! দারুণ!",100,[Vector2(5297,4160),Vector2(5297,3997),Vector2(5250,4005)]]]
var id:=-1
var leg:=1
var npc
var earned:=0
var clean:=true
var win_counts:={}
var g
var clock:=0.
var best:={}
var lowest:=100.
var peak:=100.

func active()->bool:
	return id>=0
func goal()->Vector3:
	return coord(leg)
func coord(n:int)->Vector3:
	var point:Vector2=ROUTES[id][7][n]
	return Vector3(point.x,0,point.y)
func cancel():
	if is_instance_valid(npc):npc.queue_free()
	npc=null
	id=-1
func begin(game,index:int):
	cancel()
	g=game
	g.player.dismount(true)
	if g.indoor>=0:g.clear_room()
	g.story=false
	id=index
	leg=1
	clock=0.
	var item:Array=ROUTES[id]
	var from:=coord(0)
	var d:=goal()-from
	var rot:=atan2(-d.x,-d.z)
	g.picked=item[2]
	g.city.stream(from,true)
	g.respawn(from,rot)
	g.park_cars(from)
	var car=g.vehicles[0]
	car.position=from
	car.rotation.y=rot
	g.vehicles[1].position=from+Basis(Vector3.UP,rot).z*11.
	g.vehicles[1].rotation.y=rot
	if car.hp<28:car.repair(70)
	lowest=car.hp
	peak=car.hp
	g.player.mount(car)
	g.arrange()
	g.traffic.reset_at(from)
	npc=Human.new()
	g.add_child(npc)
	npc.setup(g.city,item[1])
	npc.badge(item[0])
	var end:=coord(-1)
	var street:=end-coord(-2)
	if absf(street.x)>absf(street.z):
		npc.position=Vector3(end.x,0,roundf(end.z/100)*100+signf(end.z-roundf(end.z/100)*100)*9.78)
	else:
		npc.position=Vector3(roundf(end.x/100)*100+signf(end.x-roundf(end.x/100)*100)*9.78,0,end.z)
	if npc.position.distance_squared_to(end)>0.001:npc.look_at(end)
	g.switch("play")
	g.toast(item[0]+"  •  "+item[4])
	g.hint_left=5.25
	g.sound.say("errand_in_"+str(id),item[4])
	g.save()

func final_leg()->bool:
	return leg==ROUTES[id][7].size()-1
func tip()->String:
	if not g.player.ride:return "গাড়িতে ফিরে যাও"
	if final_leg():return "হলুদ বৃত্তে ব্রেক করে থামো"
	var a:Vector3=coord(leg)-coord(leg-1)
	var b:Vector3=coord(leg+1)-coord(leg)
	return "মোড়ে ডানে ঘোরো" if a.cross(b).y<0 else "মোড়ে বাঁয়ে ঘোরো"

func tick(dt:float):
	clock+=dt
	npc.visible=g.player.position.distance_squared_to(npc.position)<3100
	if npc.visible:npc.pose(dt,0.)
	if not g.player.ride:return
	var car=g.player.ride
	if car.slot!=ROUTES[id][2]:return
	lowest=minf(car.hp,lowest)
	if g.gap()>=6.15:return
	if not final_leg():
		leg+=1
		g.refresh_marker()
		g.sound.play("goal")
	elif absf(car.speed)<.75:
		car.park()
		clean=lowest>=peak-.01
		earned=ROUTES[id][6]+(35 if clean else 0)
		if car.spec[10]=="CYCLE" and g.character_f.boosted("cycling"):earned+=20
		elif car.spec[10]!="CYCLE" and g.character_f.boosted("driving"):earned+=25
		g.services11.earn(earned)
		win_counts[id]=win_counts.get(id,0)+1
		g.character_f.finish_activity("cycling" if car.spec[10]=="CYCLE" else "driving","job_%d_%d"%[id,win_counts[id]],35)
		best[id]=minf(best.get(id,clock),clock)
		g.sound.play("goal")
		g.switch("thanks")
		g.sound.say("errand_out_"+str(id),ROUTES[id][5])
		g.save()

