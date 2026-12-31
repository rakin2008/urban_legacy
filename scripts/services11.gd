extends RefCounted
signal changed(domain:String,key:String,value:Variant)
var world:Node
func bind(node:Node):
	world=node
	changed.connect(_refresh)

func spend(price:int)->bool:
	if price<0 or world.coins<price:return false
	world.coins-=price
	changed.emit("economy","wallet",world.coins)
	return true

# Preserve the key names used by legacy saves and missions.
func read_flag(key:String,fallback=0):
	return world.inventory.get("ul10_"+key,fallback)
func set_flag(key:String,value):
	store("ul10_"+key,value,"world")

func recall(key:String)->int:
	return int(world.inventory.get(key,0))
func remember(key:String,value:int):
	world.inventory[key]=value
	changed.emit("npc",key,value)

func quantity(id:int,item:String)->int:
	if not world.session11.people.has(id):return 0
	return int(world.session11.people[id].items.get(item,0))
func adjust(id:int,item:String,delta:int)->bool:
	if not world.session11.people.has(id) or item.is_empty():return false
	var total:=quantity(id,item)+delta
	if total<0:return false
	world.session11.people[id].items[item]=total
	if id==active and item in PERSONAL:world.inventory[item]=total
	changed.emit("items",str(id)+"/"+item,total)
	return true

const PERSONAL=["fruit","ul10_snacks"]
var active:=-1
var revision:=0

func _refresh(_domain:String,_key:String,_value:Variant):
	revision+=1
	if is_instance_valid(world.hud) and world.hud.is_inside_tree():world.hud.queue_redraw()

func activate(id:int):
	if not world.session11.people.has(id):return
	active=id
	for key in PERSONAL:world.inventory[key]=quantity(id,key)
	changed.emit("character","active",id)

func store(key:String,value:Variant,domain:String="inventory"):
	if key in PERSONAL:
		if active<0 or not value is int or value<0:return
		world.session11.people[active].items[key]=value
	world.inventory[key]=value
	changed.emit(domain,key,value)

func remove_key(key:String):
	if key in PERSONAL:
		store(key,0)
	elif world.inventory.erase(key):
		changed.emit("inventory",key,null)

func earn(amount:int)->bool:
	if amount<0 or world.coins+amount<world.coins:return false
	world.coins+=amount
	changed.emit("economy","wallet",world.coins)
	return true

func charge_up_to(amount:int)->bool:
	return spend(mini(amount,world.coins))
