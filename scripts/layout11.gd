extends RefCounted
# World coordinates are metres. Logical intersections remain 100m apart before deformation.
const LIMIT:=7500.0
const CELLS:=75
const ROAD:=7.5
const OVER:=Vector2(1200,1200)
const ROUND:=Vector2(800,1000)
const HUBS:=[Vector2(-50,-50),Vector2(-150,-50),Vector2(150,-50),Vector2(350,-150),Vector2(-650,-250),Vector2(-350,-1050),Vector2(-350,550),Vector2(-350,1350),Vector2(-2450,-1750),Vector2(1550,-1850),Vector2(2450,-150),Vector2(5350,3950),Vector2(7250,5450),Vector2(7050,7050)]
const DESTINATIONS:=[
	["Dhaka",Vector2(0,0)],["Madhabdi",Vector2(5300,4000)],["Sonargaon",Vector2(3600,1800)],["Cumilla",Vector2(4500,-1000)],
	["Chattogram",Vector2(5800,-2600)],["Cox's Bazar",Vector2(-4000,6800)],["Teknaf",Vector2(-6000,7100)],["Saint Martin",Vector2(-7100,7200)],
	["Bandarban",Vector2(6200,-5300)],["Rangamati",Vector2(4500,-5800)],["Khagrachhari",Vector2(6200,-3500)],["Sajek",Vector2(7100,-6500)],
	["Sylhet",Vector2(-4600,-5700)],["Sreemangal",Vector2(-3400,-5100)],["Jaflong",Vector2(-6500,-6700)],["Sunamganj",Vector2(-7100,-4300)],
	["Sundarbans",Vector2(-5300,4700)],["Kuakata",Vector2(-2300,7000)],["Rajshahi",Vector2(-5200,-1500)],["Panchagarh",Vector2(-6500,-7100)]]

func inside(p:Vector2)->bool:
	return absf(p.x)<=LIMIT and absf(p.y)<=LIMIT

func legacy(k:Vector2i)->bool:
	var p:=Vector2(k)*100+Vector2(50,50)
	for hub in HUBS:
		if maxf(absf(p.x-hub.x),absf(p.y-hub.y))<=150:return true
	# Keep the local railway's existing station approaches intact.
	return absf(p.x+350)<=100 and p.y>=-1150 and p.y<=1550

func freedom(p:Vector2)->float:
	var edge:=minf(LIMIT-absf(p.x),LIMIT-absf(p.y))
	var f:=smoothstep(0.,180.,edge)
	for hub in HUBS:
		f=minf(f,smoothstep(200.,420.,maxf(absf(p.x-hub.x),absf(p.y-hub.y))))
	var longitudinal:=1.-smoothstep(0.,200.,maxf(-1200.-p.y,p.y-1600.))
	f=minf(f,1.-longitudinal*(1.-smoothstep(150.,370.,absf(p.x+350))))
	return f

func warp(p:Vector2)->Vector2:
	var f:=freedom(p)
	return p+f*Vector2(42.*sin(p.y*.0048)+10.*sin(p.y*.016+p.x*.003)+30.*sin(p.x*.0031+p.y*.0009),39.*sin(p.x*.0043+.7)+9.*sin(p.x*.014-p.y*.004)+28.*sin(p.y*.0038-p.x*.0007))

func logical(p:Vector2)->Vector2:
	var q:=p
	for i in 48:
		var error:=p-warp(q)
		if error.length_squared()<.000001:break
		q+=error*.85
	return q

func cell(p:Vector2)->Vector2i:
	return Vector2i((logical(p)/100.).floor())

func region(p:Vector2)->int:
	if p.y>6200 and p.x<1500:return 4 # coast
	if p.y>3000 and p.x< -2400:return 3 # mangrove woodland
	if p.y< -3600:return 2 # hills/tea
	if p.length()>3000:return 1 # villages and fields
	return 0

func height(p:Vector2)->float:
	var f:=freedom(p)
	# Blend broad hills independently of regional material boundaries.
	var hills:=smoothstep(2400.,4100.,-p.y)
	var rolling:=3.+2.8*sin(p.x*.0037)*cos(p.y*.0028)
	var ridge:=hills*(22.+18.*sin(p.x*.0017)*cos(p.y*.0024))
	var coast:=smoothstep(5600.,6800.,p.y)*(1.-smoothstep(800.,1800.,p.x))
	return f*(rolling*(1.-coast)+ridge+.8*coast)

func river(p:Vector2)->float:
	if absf(p.x)>7200:return 0.
	var center:=-2700.+180.*sin(p.x*.0019)
	return freedom(p)*(1.-smoothstep(26.,62.,absf(p.y-center)))*(1.-smoothstep(6800.,7200.,absf(p.x)))

func coast_water(p:Vector2)->float:
	var shore:=7140.+95.*sin(p.x*.0019)
	return freedom(p)*smoothstep(shore-55.,shore+50.,p.y)*(1.-smoothstep(500.,1450.,p.x))

func water_depth(p:Vector2)->float:
	return maxf(river(p),coast_water(p))*smoothstep(ROAD,13.,lane(p))

func water_level(p:Vector2)->float:
	return height(p)-2.8

func highway_distance(p:Vector2)->float:
	# Two continuous arterials with independently curved alignments.
	var east:=absf(p.y-(.53*p.x+1550.+165.*sin(p.x*.002)))
	var west:=absf(p.y-(-.67*p.x-1500.+150.*sin(p.x*.0018)))
	return minf(east,west)

func lane(p:Vector2)->float:
	var regular:=minf(absf(fposmod(p.x+50.,100.)-50.),absf(fposmod(p.y+50.,100.)-50.))
	return minf(regular,highway_distance(p)*.68) if freedom(p)>.98 else regular

func ground(p:Vector2)->float:
	var h:=height(p)
	# Road decks cross the river at the normal road height.
	return h-7.*water_depth(p)

func round_distance(p:Vector2)->float:
	return p.distance_to(ROUND)

func deck(p:Vector2)->float:
	var x:=absf(p.x-OVER.x)
	if absf(p.y-OVER.y)>6.7 or x>200.:return -1000.
	return height(p)+5.8*(1.-smoothstep(40.,200.,x))

func surface(p:Vector3)->float:
	var q:=logical(Vector2(p.x,p.z))
	var base:=ground(q)
	if water_depth(q)>.52:base=maxf(base,water_level(q)-.25)
	var d:=deck(q)
	if d>=base-.04 and p.y>=d-.85:return d
	return base

func world(p:Vector2,y:float=-999.0)->Vector3:
	var q:=warp(p)
	return Vector3(q.x,ground(p) if y==-999.0 else y,q.y)

func road_point(p:Vector3)->Vector3:
	var q:=logical(Vector2(p.x,p.z))
	var x:=roundf(q.x*.01)*100.
	var z:=roundf(q.y*.01)*100.
	return world(Vector2(x,q.y) if absf(q.x-x)<absf(q.y-z) else Vector2(q.x,z))

func map_route(from:Vector3,to:Vector3)->PackedVector3Array:
	var a:=logical(Vector2(from.x,from.z))
	var b:=logical(Vector2(to.x,to.z))
	var ca:= (a*.01).round()*100.
	var cb:= (b*.01).round()*100.
	var out:=PackedVector3Array([from])
	for dest in [ca,Vector2(cb.x,ca.y),cb,b]:
		var start:=logical(Vector2(out[-1].x,out[-1].z))
		var steps:=maxi(1,ceili(start.distance_to(dest)/20.))
		for i in range(1,steps+1):out.append(world(start.lerp(dest,float(i)/steps)))
	out[-1]=to
	return out
