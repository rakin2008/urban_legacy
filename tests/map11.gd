extends SceneTree
# Exports exact generated layout coordinates for a reproducible technical map.
func _initialize():
	var l:=preload("res://scripts/layout11.gd").new()
	var t:=preload("res://scripts/terrain11.gd").new()
	t.setup(l)
	var data:Dictionary={"cells":[],"roads":[],"arterials":[],"diagonals":[],"destinations":[]}
	for x in range(-7500,7500,100):
		for z in range(-7500,7500,100):
			var mid:=Vector2(x+50,z+50)
			var w:=l.warp(mid)
			data.cells.append([w.x,w.y,l.region(mid),l.height(mid),l.water_depth(mid),l.legacy(Vector2i(x/100,z/100))])
			if abs(x)<2300 and abs(z)<2300 and t.diagonal(Vector2i(x/100,z/100)) and not l.legacy(Vector2i(x/100,z/100)):
				var line:Array=[]
				var ends:=t.diagonal_ends(Vector2i(x/100,z/100))
				for u in range(0,101,10):
					var p:=l.warp(ends[0].lerp(ends[1],u*.01));line.append([p.x,p.y])
				data.diagonals.append(line)
	for i in range(-7500,7501,100):
		for a in [false,true]:
			var line:Array=[]
			for j in range(-7500,7501,25):
				var p:=l.warp(Vector2(i,j) if a else Vector2(j,i))
				line.append([p.x,p.y])
			data.roads.append(line)
	for a in [false,true]:
		var line:Array=[]
		for i in range(-7500,7501,25):
			var z:=.53*i+1550.+165.*sin(i*.002) if a else -.67*i-1500.+150.*sin(i*.0018)
			var q:=Vector2(i,z)
			if not l.inside(q) or l.freedom(q)<=.98:
				if line.size()>1:data.arterials.append(line)
				line=[]
				continue
			var p:=l.warp(q);line.append([p.x,p.y])
		if line.size()>1:data.arterials.append(line)
	for d in l.DESTINATIONS:
		var p:=l.warp(d[1]);data.destinations.append([d[0],p.x,p.y])
	var round:=l.warp(l.ROUND)
	var over:=l.warp(l.OVER)
	data.roundabout=[round.x,round.y]
	data.flyover=[over.x,over.y]
	var f:=FileAccess.open("user://layout11.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	print(ProjectSettings.globalize_path("user://layout11.json"))
	quit()
