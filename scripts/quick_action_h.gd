extends RefCounted
## Recompute eligible civilian/contextual actions when opened and again on command.
func actions(g)->Dictionary:
	var result={"nav":"ROUTE / MAP","camera":"CAMERA VIEW","life":"CITY LIFE"}
	if not g.player.ride:
		result["phone"]="PHONE"
		if g.indoor>=0 or g.can_talk():result["interact"]="NEARBY INTERACTION"
		if not g.story and not g.jobs.active() and g.indoor<0:result["crew"]="CHARACTERS"
	return result
func valid(g,id:String)->bool:return actions(g).has(id)
