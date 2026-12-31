extends RefCounted
## Adapted Master G/H/I draft to existing touch HUD. All drawing clipped inside circle.
func project(p:Vector2,center_world:Vector2,yaw:float,r:float,radius_m:float)->Vector2:
	return (p-center_world).rotated(yaw)*r/maxf(radius_m,1.)
func clip_segment(p:Vector2,q:Vector2,r:float)->PackedVector2Array:
	var d:=q-p
	var aa:=d.length_squared()
	if aa<.00001:return PackedVector2Array()
	var bb:=2.*p.dot(d)
	var cc:=p.length_squared()-r*r
	var disc:=bb*bb-4.*aa*cc
	if disc<0.:return PackedVector2Array()
	var lo:=maxf(0.,(-bb-sqrt(disc))/(2.*aa))
	var hi:=minf(1.,(-bb+sqrt(disc))/(2.*aa))
	return PackedVector2Array([p+d*lo,p+d*hi]) if lo<=hi else PackedVector2Array()
func segment(h,c:Vector2,p:Vector2,q:Vector2,r:float,col:Color,width:float):
	var points:=clip_segment(p,q,r-width*.65)
	if points.size()==2:h.draw_line(c+points[0],c+points[1],col,width,true)
func draw(h,c:Vector2,r:float):
	var g=h.g
	var n=h.nav_h
	var world:Vector2=n.pos(g.player.position)
	var heading:float=g.player.ride.rotation.y if g.player.ride else g.player.yaw
	var yaw:float=heading if h.heading_h else 0.
	var meters:float=90. if g.player.ride==null else lerpf(100.,155.,clampf(absf(g.player.ride.speed)/32.,0.,1.))
	h.draw_circle(c,r+4,Color("080e16"),true,-1,true)
	h.draw_circle(c,r,Color("202e31"),true,-1,true)
	var roads:PackedVector3Array=n.local_roads(g.player.position)
	for i in range(0,roads.size()-1,2):
		var a:=project(n.pos(roads[i]),world,yaw,r,meters)
		var b:=project(n.pos(roads[i+1]),world,yaw,r,meters)
		segment(h,c,a,b,r,Color("566266"),6.)
		segment(h,c,a,b,r,Color("a0a9a4"),2.)
	n.refresh()
	# Iterate nearby route only; skip long offscreen segments before computing clips.
	for i in range(1,n.route.size()):
		var a:Vector2=n.pos(n.route[i-1])-world
		var b:Vector2=n.pos(n.route[i])-world
		if minf(a.length_squared(),b.length_squared())>pow(meters+34.,2.):continue
		segment(h,c,a.rotated(yaw)*r/meters,b.rotated(yaw)*r/meters,r,Color("ffc65a"),3.7)
	for i in g.SPOTS.size():
		var p:=project(n.pos(g.SPOTS[i]),world,yaw,r,meters)
		if p.length()>r-10.:continue
		h.draw_circle(c+p,6.2,Color("10242a"))
		h.txt("M" if i in g.local98.stations else str(i+1),c.x+p.x,c.y+p.y,11,Color("e5f5e6"),h.FONT,1)
	for row in g.city.shop_registry.nearby(g.player.position,meters+10.,16):
		var p:=project(n.pos(g.city.shop_registry.anchors[row.id]),world,yaw,r,meters)
		if p.length()<r-7.:
			h.draw_circle(c+p,5.5,Color("b47430"))
			h.txt("S",c.x+p.x,c.y+p.y,10,h.PAPER,h.FONT,1)
	for stop_pos in g.transport_bus_o.platforms.values():
		var pin:=project(n.pos(stop_pos),world,yaw,r,meters)
		if pin.length()<r-8.0:
			h.draw_circle(c+pin,7.0,Color("057888"))
			h.txt("B",c.x+pin.x,c.y+pin.y,11,h.PAPER,h.FONT,1)
	for npc in g.traffic.people:
		if not npc.visible:continue
		var p:=project(n.pos(npc.position),world,yaw,r,meters)
		if p.length()<r-4.:h.draw_circle(c+p,1.45,Color("a8bcb3"))
	for car in g.vehicles:
		if car==g.player.ride:continue
		var p:=project(n.pos(car.position),world,yaw,r,meters)
		if p.length()<r-5.:h.draw_circle(c+p,3.,Color("f0a66e"))
	if n.current_target!=n.INVALID:
		var p:=project(n.current_target,world,yaw,r,meters).limit_length(r-9.)
		h.diamond(c+p,6.,h.SUN)
	# Player forward is -Z in Godot. Heading-up arrow stays fixed; north rotates with map.
	h.arrow(c,0. if h.heading_h else -heading,12.,h.NIGHT)
	h.arrow(c,0. if h.heading_h else -heading,9.,h.SEA)
	h.draw_arc(c,r,0.,TAU,72,Color("e2e6db"),2.2,true)
	var north:=Vector2(0,-r+10).rotated(yaw)
	h.txt("N",c.x+north.x,c.y+north.y,13,h.PAPER,h.FONT,1)
