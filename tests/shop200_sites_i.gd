extends Node
func _ready():
	var city=preload("res://scripts/city.gd").new()
	add_child(city)
	var r=city.shop_registry
	var bad:Array=[]
	var count:=0
	var root:=StaticBody3D.new()
	add_child(root)
	for id in r.anchors:
		var row:Dictionary=r.shops[id]
		city.terrain11.make(root,row.cell,true)
		if root.get_meta("shop_id","")!=id or root.get_shape_owners().size()<1 or city.terrain11.parcels.size()!=1:bad.append(id)
		else:count+=1
		for owner in root.get_shape_owners():root.remove_shape_owner(owner)
		for node in root.get_children():node.free()
		root.remove_meta("shop_id")
		if count%25==0:await get_tree().process_frame
	print("PASS " if count==190 and bad.is_empty() else "FAIL ","all ",count," physical storefront meshes and collision shapes generated ",bad)
	get_tree().quit(0 if count==190 and bad.is_empty() else 1)
