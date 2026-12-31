extends SceneTree
func _init():
	for low in [false,true]:
		var t=preload("res://tools/district.gd").new()
		t.bake(11,low)
	quit()
