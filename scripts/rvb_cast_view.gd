extends Node3D
## Single presentation layer for named street actors and active encounters.
const Human = preload("res://scripts/human.gd")
const Encounter = preload("res://scripts/encounter_arcade_w.gd")
const CULL_DIST := 120.0

const OUTFIT_COLORS := {
	"ULC_01": {"top": Color("7f1d1d"), "trim": Color("d97706"), "pants": Color("1f2937")},
	"ULC_02": {"top": Color("4b5563"), "trim": Color("dc2626"), "pants": Color("111827")},
	"ULC_03": {"top": Color("881337"), "trim": Color("0f172a"), "pants": Color("1e293b")},
	"ULC_04": {"top": Color("18181b"), "trim": Color("b91c1c"), "pants": Color("27272a")},
	"ULC_05": {"top": Color("78350f"), "trim": Color("84cc16"), "pants": Color("1e293b")},
	"ULC_06": {"top": Color("f5f0e1"), "trim": Color("b91c1c"), "pants": Color("1f2937")},
	"ULC_07": {"top": Color("60a5fa"), "trim": Color("334155"), "pants": Color("1e293b")},
	"ULC_08": {"top": Color("111827"), "trim": Color("d97706"), "pants": Color("1f2937")},
	"ULC_09": {"top": Color("1e3a5f"), "trim": Color("cbd5e1"), "pants": Color("0f172a")},
	"ULC_10": {"top": Color("1d4ed8"), "trim": Color("e2e8f0"), "pants": Color("1e293b")},
	"ULC_11": {"top": Color("f3f4f6"), "trim": Color("16a34a"), "pants": Color("1f2937")},
	"ULC_12": {"top": Color("0d9488"), "trim": Color("0f172a"), "pants": Color("1e293b")},
	"ULC_13": {"top": Color("111827"), "trim": Color("94a3b8"), "pants": Color("09090b")},
	"ULC_14": {"top": Color("2563eb"), "trim": Color("38bdf8"), "pants": Color("111827")},
	"ULC_15": {"top": Color("f8fafc"), "trim": Color("a78bfa"), "pants": Color("334155")},
	"ULC_16": {"top": Color("18181b"), "trim": Color("e2e8f0"), "pants": Color("1f2937")},
	"ULC_17": {"top": Color("7dd3fc"), "trim": Color("1e3a8a"), "pants": Color("1e293b")},
}

var world
var entries: Array = []
var slots := {}
var street_timer := 0.0

func build_avatar(ulc_id: String, display_alias: String = "") -> Node3D:
	var actor := Human.new()
	var number := ulc_id.trim_prefix("ULC_").to_int() if ulc_id.begins_with("ULC_") else 1 + posmod(ulc_id.hash(),8)
	actor.name = "Avatar_" + ulc_id
	actor.set_meta("ulc_id", ulc_id)
	actor.set_meta("alias", display_alias)
	# Reuse existing rigged NPC meshes, not the playable hero's custom wardrobe.
	actor.setup(world.city, 12 + posmod(number-1, 8))
	var spec: Dictionary = OUTFIT_COLORS.get(ulc_id, OUTFIT_COLORS.ULC_04)
	actor.rig.mat.set_shader_parameter("shirt",spec.top)
	actor.rig.mat.set_shader_parameter("denim",spec.pants)
	actor.rig.mat.set_shader_parameter("trim",spec.trim)
	actor.rig.mat.set_shader_parameter("style_seed",float(number))
	actor.badge(display_alias)
	return actor

func setup(game) -> void:
	slots.clear()
	world = game
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	entries.clear()
	if world == null or world.get("red_vs_blue_w") == null:
		return
	var rvb = world.red_vs_blue_w
	var ulc_list: Array = rvb.cast_db.all_characters()
	# Preserve the existing regional meeting points.
	var region_anchors := {
		"old_dhaka": Vector3(-320.0, 0.0, 260.0),
		"dhaka": Vector3(160.0, 0.0, -180.0),
		"mirpur": Vector3(-110.0, 0.0, 95.0),
		"fictional_hostel": Vector3(-62.0, 0.0, -14.0),
		"gazipur": Vector3(260.0, 0.0, -420.0),
		"madhabdi": Vector3(5220.0, 0.0, 3910.0),
		"bogura": Vector3(-480.0, 0.0, -340.0),
		"bogura_mirpur": Vector3(-240.0, 0.0, -210.0),
		"mirpur_bogura": Vector3(-210.0, 0.0, -195.0),
		"noakhali_rural": Vector3(-2320.0, 0.0, 6820.0),
	}
	for i in ulc_list.size():
		var c: Dictionary = ulc_list[i]
		var cid := str(c.get("id", ""))
		var alias := str(c.get("display_alias", cid))
		var rhint := str(c.get("region_hint", "mirpur"))
		var base_p: Vector3 = region_anchors.get(rhint, Vector3(-110.0, 0.0, 95.0))
		var pos := base_p + Vector3(float(i % 4) * 3.8, 0.0, float(i / 4) * 3.4)
		entries.append({"id":cid, "alias":Encounter.cast_name(cid) if Encounter.cast_name(cid)!="" else alias, "node":null, "pos":pos})

func avatar_count() -> int:
	return entries.size()

func _release(enc, key: String) -> void:
	enc.bind_actor_node(key,null)
	var actor = slots[key]
	actor.hide()
	actor.queue_free()
	slots.erase(key)

func _show_slot(enc, key:String, uid:String, label:String, pos:Vector3, target:Vector3, dt:float, core:int=-1):
	var actor = slots.get(key)
	if actor != null and actor.get_meta("slot_uid") != uid:
		_release(enc,key)
		actor = null
	if actor == null:
		if core >= 0:
			actor = Human.new()
			actor.setup(world.city,core,true)
			actor.badge(label)
		else:
			actor = build_avatar(uid,label)
		actor.set_meta("slot_uid",uid)
		actor.position = pos
		add_child(actor)
		slots[key] = actor
		enc.bind_actor_node(key,actor)
		actor.set_combat_state("guard",0.8)
	var speed:float = actor.position.distance_to(pos)/maxf(dt,0.001)
	actor.position = pos
	var d := target-pos
	if d.x*d.x+d.z*d.z > 0.001: actor.rotation.y = atan2(-d.x,-d.z)
	if actor.combat_timer<=0: actor.set_combat_state("guard",0.8)
	actor.pose(dt,minf(speed,6.0))

func sync(dt:float=0.016) -> void:
	if world == null or world.player == null:return
	var p:Vector3 = world.player.position
	var enc = world.encounter_w
	if enc.active:
		var keep := {}
		if enc.boss_hp>0:
			_show_slot(enc,"boss",enc._boss_ulc_id(),enc.boss_name_bn,enc.boss_pos,p,dt)
			keep["boss"]=true
		for i in enc.enemies.size():
			var e:Dictionary = enc.enemies[i]
			if e.ko:continue
			var key := "enemy_%d"%i
			var named:bool = e.cast_id!=""
			_show_slot(enc,key,e.cast_id if named else e.id,Encounter.cast_name(e.cast_id) if named else "Crew",e.pos,p,dt)
			keep[key]=true
		for i in enc.allies.size():
			var a:Dictionary = enc.allies[i]
			if a.ko:continue
			var key := "ally_%d"%i
			_show_slot(enc,key,a.cast_id if a.cast_id!="" else "core_%d"%a.char_id,a.name,a.pos,a.get("look_target",enc.boss_pos),dt,a.char_id)
			keep[key]=true
		for key in slots.keys():
			if not keep.has(key):_release(enc,key)
	elif not slots.is_empty():
		for key in slots.keys():_release(enc,key)
		street_timer=0.0
	street_timer-=dt
	var refresh := street_timer<=0
	var spawned := false
	if refresh:street_timer=0.18
	for e in entries:
		var actor = e.node
		if enc.active or world.indoor>=0:
			if actor!=null:actor.hide()
			continue
		if refresh:
			var dist := p.distance_to(e.pos)
			if dist>CULL_DIST+12 and actor!=null:
				actor.queue_free()
				e.node=null
				continue
			if actor==null and dist<CULL_DIST and not spawned:
				actor=build_avatar(e.id,e.alias)
				actor.position=e.pos
				add_child(actor)
				e.node=actor
				spawned=true
			if actor!=null:
				actor.visible=dist<CULL_DIST
				if dist<8:
					var d:Vector3=p-e.pos
					actor.rotation.y=atan2(-d.x,-d.z)
		if actor!=null and actor.visible and p.distance_squared_to(e.pos)<900:
			actor.pose(dt,0.0)
