extends RefCounted
# Adapted from the supplied Shop200 draft; stable IDs/legacy aliases, deterministic lot placement.
const REGIONS={"dhaka":80,"madhabdi":40,"village":30,"hill":20,"coast":30}
const CATEGORIES={"grocery":40,"clothing":25,"restaurant":30,"produce":20,"electronics":20,"sports":15,"books":15,"tea":15,"travel":10,"supermarket":10}
const TITLES={"grocery":"Grocery","clothing":"Clothing","restaurant":"Restaurant","produce":"Fruit","electronics":"Electronics","sports":"Sports","books":"Books","tea":"Tea Shop","travel":"Travel Gear","supermarket":"Supermarket"}
const LEGACY=[
	[2,0,"dhaka","clothing"],[2,1,"dhaka","electronics"],[2,2,"dhaka","sports"],
	[9,0,"madhabdi","produce"],[9,1,"madhabdi","restaurant"],[9,2,"madhabdi","restaurant"],
	[22,0,"dhaka","books"],[22,1,"dhaka","grocery"],[22,2,"dhaka","restaurant"],[27,0,"dhaka","restaurant"]]
const HUBS={"dhaka":[Vector2(0,0)],"madhabdi":[Vector2(5400,4000)],"village":[Vector2(3600,1800),Vector2(-5200,-1500),Vector2(4500,-1000)],"hill":[Vector2(6200,-5300),Vector2(-4600,-5700),Vector2(4500,-5800)],"coast":[Vector2(-4000,6600),Vector2(-6000,6800),Vector2(-2300,6800)]}
const ZONES={"dhaka":0,"madhabdi":1,"village":1,"hill":2,"coast":4}
var shops:Dictionary={}
var anchors:Dictionary={}
var by_cell:Dictionary={}
var layout
var _worker_ai:=preload("res://scripts/worker_ai_i.gd").new()
func add_record(id:String,region:String,category:String,legacy:Array=[]):
	var workers:Array=[id+"_morning",id+"_evening",id+"_relief"]
	if not legacy.is_empty():
		workers=[]
		for j in 3:workers.append("worker_%d_%d_%d"%[legacy[0],legacy[1],j])
	shops[id]={"id":id,"region":region,"category":category,"workers":workers,"legacy":legacy,"open":480,"close":1320}
func build(map_layout):
	layout=map_layout
	shops.clear();anchors.clear();by_cell.clear()
	var remaining:Dictionary=CATEGORIES.duplicate()
	var counts:Dictionary=REGIONS.duplicate()
	var index:=0
	for entry in LEGACY:
		index+=1
		add_record("shop_%03d"%index,entry[2],entry[3],[entry[0],entry[1]])
		remaining[entry[3]]-=1;counts[entry[2]]-=1
	# Interleave remaining categories proportionally, rather than allocating all of one category to one region.
	for region in REGIONS:
		var cells:=candidate_cells(region)
		var need:int=counts[region]
		if cells.size()<need:
			push_error("Not enough verified shop parcels for "+region)
			return
		for n in need:
			var category:=""
			var best:=-1.0
			for key in remaining:
				if int(remaining[key])<=0:continue
				var score:float=float(remaining[key])/float(CATEGORIES[key])
				if score>best:best=score;category=key
			remaining[category]-=1
			index+=1
			var id:="shop_%03d"%index
			add_record(id,region,category)
			var cell:Vector2i=cells[n]
			var p:=Vector2(cell)*100.+Vector2(26,26)
			var center:Vector3=layout.world(p)
			var front:Vector3=layout.world(p-Vector2(0,10))
			var dir:=Vector3(front.x-center.x,0,front.z-center.z).normalized()
			var door:=center+dir*7.3
			door.y=layout.surface(door)
			shops[id]["cell"]=cell
			shops[id]["center"]=center
			shops[id]["logical"]=p
			shops[id]["angle"]=atan2(dir.x,dir.z)
			anchors[id]=door
			by_cell[cell]=id
func candidate_cells(region:String)->Array:
	var candidates:Array=[]
	var seen:Dictionary={}
	for hub in HUBS[region]:
		var origin:=Vector2i((hub/100.).floor())
		for x in range(origin.x-13,origin.x+14):
			for z in range(origin.y-13,origin.y+14):
				var k:=Vector2i(x,z)
				if seen.has(k) or by_cell.has(k) or not valid_cell(k,region):continue
				seen[k]=true
				var p:=Vector2(k)*100.+Vector2(26,26)
				candidates.append({"cell":k,"score":p.distance_squared_to(hub)})
	candidates.sort_custom(func(a,b): return a.score<b.score if a.score!=b.score else (a.cell.x<b.cell.x if a.cell.x!=b.cell.x else a.cell.y<b.cell.y))
	var out:Array=[]
	for c in candidates:out.append(c.cell)
	return out
func valid_cell(k:Vector2i,region:String)->bool:
	if k.x<-74 or k.x>73 or k.y<-74 or k.y>73 or layout.legacy(k):return false
	var o:=Vector2(k)*100.
	var p:=o+Vector2(26,26)
	if layout.region(p)!=ZONES[region] or layout.round_distance(p)<180. or p.distance_to(layout.OVER)<280.:return false
	# Avoid diagonal roads; match the terrain generator's eligibility rule conservatively.
	if posmod(k.x*11+k.y*7,7) in [1,2] and layout.region(p)<2:return false
	var min_h:=9999.;var max_h:=-9999.
	for x in [-10.,0.,10.]:
		for z in [-16.,-8.,0.,10.]:
			var q:=p+Vector2(x,z)
			if layout.water_depth(q)>.05 or layout.highway_distance(q)<32. or layout.lane(q)<9.5:return false
			var h:float=layout.ground(q);min_h=minf(min_h,h);max_h=maxf(max_h,h)
	return max_h-min_h<3.2
func duty_worker(id:String,minute:int)->String:
	if not shops.has(id):return ""
	var s:Dictionary=shops[id]
	var t:=posmod(minute,1440)
	if t<s.open or t>=s.close:return ""
	if not s.legacy.is_empty():
		var rows=_worker_ai.roster(s.legacy[0],s.legacy[1],minute)
		for row in rows:
			if row.on_duty:return row.key
		return ""
	var offset:=posmod(int(id.substr(5)),4)*10
	if (t>=720+offset and t<750+offset) or (t>=1140+offset and t<1170+offset):return s.workers[2]
	return s.workers[0] if t<900 else s.workers[1]
func worker_state(id:String,slot:int,minute:int)->Dictionary:
	if not shops.has(id) or slot<0 or slot>=3:return {}
	var row:Dictionary=shops[id]
	if not row.legacy.is_empty():return _worker_ai.roster(row.legacy[0],row.legacy[1],minute)[slot]
	var t:=posmod(minute,1440)
	var offset:=posmod(int(id.substr(5)),4)*10
	var key:String=row.workers[slot]
	var duty:=duty_worker(id,minute)
	var primary:=0 if t<900 else 1
	var activity:="home"
	if duty==key:
		var phase:=posmod(floori(float(minute)/12.)+int(id.substr(5)),6)
		activity="stock" if phase==3 else "write" if phase==4 else "serve"
	elif duty==row.workers[2] and slot==primary:activity="meal"
	elif (slot==0 and (t>=445 and t<480 or t>=900 and t<935)) or (slot==1 and (t>=865 and t<900 or t>=1320 and t<1355)) or (slot==2 and t>=685+offset and t<720+offset):activity="commute"
	elif slot==2 and t>=750+offset and t<1170+offset:activity="rest"
	return {"key":key,"activity":activity,"on_duty":duty==key}
func nearby(position:Vector3,radius:float=120.,limit:int=8)->Array:
	var candidates:Array=[]
	if layout==null:return candidates
	# Most interactions need only the nearby logical cells, not every storefront.
	var ids:Array=[]
	if radius<=200.:
		var cell:Vector2i=layout.cell(Vector2(position.x,position.z))
		var reach:=ceili(radius/100.)+1
		for x in range(cell.x-reach,cell.x+reach+1):
			for z in range(cell.y-reach,cell.y+reach+1):
				var k:=Vector2i(x,z)
				if by_cell.has(k):ids.append(by_cell[k])
	else:ids=anchors.keys()
	for id in ids:
		var d:float=position.distance_squared_to(anchors[id])
		if d<=radius*radius:candidates.append({"id":id,"distance":d})
	candidates.sort_custom(func(a,b):return a.distance<b.distance)
	return candidates.slice(0,maxi(0,limit))
func legacy_id(venue:int,slot:int)->String:
	for id in shops:
		if shops[id].legacy==[venue,slot]:return id
	return ""
func title(id:String)->String:
	return TITLES[shops[id].category]+" "+id.substr(5)
