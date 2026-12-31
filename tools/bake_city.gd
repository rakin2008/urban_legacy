extends SceneTree
func _init():
	for index in 30:
		for low in [false,true]:
			var t=preload("res://tools/district.gd").new()
			t.bake(index,low)
			print("district ",index," far ",low," vertices ",t.v.size())
	quit()
