extends RefCounted
# A counter is a pooled avatar, not a permanently present individual.
# Each counter has morning, evening and relief workers with deterministic daily schedules.
const COUNTERS={2:3,9:3,22:3,27:1}
const NAMES=["Arif","Shirin","Joya","Hasan","Mita","Kabir","Rumana","Salim","Rina","Faria","Shahid","Nusrat","Bashir","Lopa","Rony"]
const OPEN:=480
const CLOSE:=1320
const Steering = preload("res://scripts/npc_steering.gd")
var _steering := Steering.new()
var active_events: Array = []
var disturbed: bool = false
var last_event: String = ""

func notify_event(kind: String, pos: Vector3, radius: float):
	var k := kind.to_lower()
	if k in ["alarm", "disturbance", "crime", "fight", "crash", "police_siren", "storm"]:
		_steering.push_event(active_events, k, pos, radius, 10.0)
		disturbed = true
		last_event = k

func tick_events(dt: float):
	if dt <= 0.0:
		return
	_steering.tick_events(active_events, dt)
	if active_events.is_empty():
		disturbed = false
		last_event = ""

func reaction_for(base_activity: String, world_pos: Vector3 = Vector3.ZERO) -> String:
	if active_events.is_empty():
		return base_activity
	var ev := _steering.strongest_event(active_events, world_pos, ["alarm", "disturbance", "crime", "fight", "crash", "police_siren"])
	if not ev.is_empty():
		return "step_back"
	return base_activity

func roster(id:int,slot:int,minute:int)->Array:
	var out:Array=[]
	if slot<0 or slot>=int(COUNTERS.get(id,0)):return out
	var t:=posmod(minute,1440)
	var split:=900+slot*10
	var lunch:=720+slot*15
	var dinner:=1110+slot*15
	var primary:=0 if t<split else 1
	var relief:bool=(t>=lunch and t<lunch+30) or (t>=dinner and t<dinner+30)
	var active:=2 if relief else primary
	for j in 3:
		var start:=OPEN if j==0 else split if j==1 else lunch
		var end:=split if j==0 else CLOSE if j==1 else dinner+30
		var on_duty:bool=t>=OPEN and t<CLOSE and j==active
		var activity:="home"
		if on_duty:
			var phase:=posmod(floori(float(minute)/12.)+id+slot*3,6)
			activity="stock" if phase==3 else "write" if phase==4 else "serve"
		elif t>=start-35 and t<start:activity="commute"
		elif t>=end and t<end+35:activity="commute"
		elif j==primary and relief and t>=OPEN and t<CLOSE:activity="meal"
		elif j==2 and t>=lunch and t<dinner+30:activity="rest"
		elif t>=1080 and t<1140:activity="meal"
		var key:="worker_%d_%d_%d"%[id,slot,j]
		var name:String=NAMES[posmod(id*3+slot*5+j,NAMES.size())]+" "+str(id*10+slot)
		out.append({"key":key,"name":name,"role":"Shopkeeper","shift":j,"activity":activity,"on_duty":on_duty,
			"target":Vector3(-8.+slot*8.,0,-7.35 if activity=="stock" else -6.2),"kit":(id+slot*3+j*5)%15})
	return out
func active_worker(id:int,slot:int,minute:int)->Dictionary:
	var rows:=roster(id,slot,minute)
	for row in rows:
		if row.on_duty:return row
	# A player already in a venue at closing can finish their visit;
	# keep the final worker on service instead of breaking existing transactions.
	if not rows.is_empty():
		var row:Dictionary=rows[1].duplicate()
		row["activity"]="serve";row["closing_service"]=true
		row["target"]=Vector3(-8.+slot*8.,0,-6.2)
		return row
	return {}
