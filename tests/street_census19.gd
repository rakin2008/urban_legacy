extends SceneTree
class CityStub:
	var layout=preload("res://scripts/layout11.gd").new()
class WorldStub:
	var city=CityStub.new()
func _initialize():
	var ai=preload("res://scripts/street_ai19.gd").new()
	ai.g=WorldStub.new()
	var counts=[0,0,0,0,0]
	var cells=[0,0,0,0,0]
	var coverage=[0,0,0,0,0]
	var keys=0
	var errors=0
	for x in range(-75,75):
		for y in range(-75,75):
			var c:=Vector2i(x,y)
			var zone:int=ai.g.city.layout.region(Vector2(c)*100.+Vector2(50,50))
			cells[zone]+=1
			var found:=0
			for slot in ai.density(c):
				var r:Dictionary=ai.make_route(c,slot)
				if r.is_empty():continue
				found+=1
				if r.zone!=zone:errors+=1
			counts[zone]+=found
			keys+=found
			if found>0:coverage[zone]+=1
	for z in 5:
		print("ZONE ",z," | covered cells ",coverage[z],"/",cells[z]," | resident identities ",counts[z])
	var total:int=0
	for n in coverage:total+=n
	print("TOTAL ",total,"/22500 cells; procedural resident identities ",keys)
	print("PASS all five regions have street AI routes" if coverage.min()>0 else "FAIL missing region")
	print("PASS 65% map-cell route coverage" if total>=14625 else "FAIL map-cell route coverage")
	print("PASS route classification consistent" if errors==0 else "FAIL route classification")
	quit(0 if total>=14625 and coverage.min()>0 and errors==0 else 1)
