extends Node
var fails:=0
func check(ok:bool,msg:String):
	if ok:print("PASS ",msg)
	else:
		printerr("FAIL ",msg)
		fails+=1
func _ready():
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	var done={}
	for id in 22:
		var h=preload("res://scripts/human.gd").new()
		add_child(h)
		h.setup(g.city,id)
		var r=h.rig
		check(r.get_bone_count()==17 and r.body.skin.get_bind_count()==17 and r.body.get_node(r.body.skeleton)==r,"rig "+str(id))
		if not done.has(r.family):
			done[r.family]=true
			var last:=100000
			for k in 3:
				r.set_detail(k)
				var a=r.body.mesh.surface_get_arrays(0)
				var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
				var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
				var n:int=a[Mesh.ARRAY_VERTEX].size()
				var valid:bool=n<last and n>500 and w.size()==n*4 and b.size()==n*4
				var blended:=0
				for p in range(0,w.size(),4):
					if w[p+1]>.01:blended+=1
					if absf(w[p]+w[p+1]+w[p+2]+w[p+3]-1.)>.001:valid=false
					for q in 4:
						if b[p+q]<0 or b[p+q]>=17:valid=false
				check(valid and blended>10,"body %d LOD %d vertices %d blended %d"%[r.family,k,n,blended])
				last=n
		r.set_detail(0)
		h.change_kit(2)
		h.hair_length(2)
		var start:Vector3=r.get_bone_global_pose(13).origin
		h.pose(.17,5.)
		var run:Vector3=r.get_bone_global_pose(13).origin
		h.pose(.15,5.,false,true)
		h.punch=.36
		h.pose(.17,0.)
		check(start.distance_to(run)>.03 and r.air_blend<.1 and r.fight_blend>.9 and r.get_bone_global_pose(13).is_finite(),"run jump strike "+str(id))
		if id<12:
			h.phone_mode=2
			h.pose(.15,0.)
			check(h.phone.visible and h.phone.get_parent()==r.wrist and r.wrist.bone_idx==13,"phone "+str(id))
		h.queue_free()
	g.begin(false)
	g.complete_load()
	g.select_car(7)
	var hero=g.player.hero
	hero.pose(.25,0.)
	check(hero.rig.driver and hero.rig.drive_blend>.99 and hero.seated,"drive")
	g.player.dismount(true)
	check(not hero.seated and not hero.rig.driver and hero.position==Vector3.ZERO,"exit")
	g.switch("pause")
	g.sound.finish_audio()
	print("CAST FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
