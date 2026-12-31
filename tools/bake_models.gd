extends SceneTree
const Model=preload("res://tools/models.gd")
func _init():
	var m:=Model.new()
	for key in ["bike","ninja","blue","classic","thunder650","suv","hill_explorer","pickup","bus","medic","van","truck","cycle","rickshaw","cng"]:
		m=Model.new()
		match key:
			"cycle","rickshaw":m.pedal(key=="rickshaw")
			"cng":m.cng()
			"bike","ninja","blue","classic","thunder650":m.bike(key)
			_:m.utility(key)
		m.save_as(key)
	var sport_keys:=["storm","rosso","eclipse","solaris","mirpur_gtr","bengal_legacy"]
	for i in sport_keys.size():
		m=Model.new()
		m.sports(i)
		m.save_as(sport_keys[i])
	for j in 4:
		m=Model.new()
		m.coupe(Color(["ff7428","2776ab","e8d6bc","b83b4e"][j]),j==0,false,j)
		m.save_as("car"+str(j))
	m=Model.new()
	m.coupe(Color("313d4a"),false,true,4)
	m.save_as("metro_exec")
	quit()
