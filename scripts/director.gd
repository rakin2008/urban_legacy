extends RefCounted
const NAMES=["COMMERCE COLLEGE","CLASS 5 TO 10","MADHABDI CREW","FAMILY CALLS","PRIVATE FILES","RAN AND RASHMILA"]
const GROUP=[[0,8,9],[0,1,2,3],[0,4,5,6,7],[0,10,11],[0],[0,10]]
const LINE=[
"কলেজের গেটে খামটা কে রেখে গেল? সিনহা আর বৃষ্টি মিলে প্রথম সূত্রটা খুঁজবে।",
"পঞ্চম থেকে দশম শ্রেণির গল্প। আলিফ, তামিম আর ফারাবির সঙ্গে আবার পথে নামল র‍্যান।",
"মাধবদীতে পাঁচ কাপ চা। হাইপার, অর্ণব, জারিফ আর হানিফের এবার নিজেদের মাঠ বাঁচানোর পালা।",
"একটা ভিডিও আর দূর থেকে আসা ফোন। রাশমিলা আর উম্মামার বার্তা পৌঁছে দিতে হবে।",
"পুরোনো চিঠিতে তারার সংকেত। এই রাতে কাউকে সঙ্গে নেওয়া যাবে না।",
"রাশমিলার সঙ্গে নদীর ধারে শেষ বিকেল। দূরে গেলেও কি পুরোনো প্রতিশ্রুতি রাখা যাবে?"
]
const Catalog=preload("res://scripts/cinematic_g.gd")
var entry:Dictionary={}
var video:VideoStreamPlayer
var video_key:=""
var video_test_disabled:=false

const SPORTS_REGISTRY_PATH:="res://story/sports_anime_clips.json"
var sports_registry:Dictionary={}
var last_sports_slot:=""

func _ensure_sports_registry()->Dictionary:
	if sports_registry.is_empty() and FileAccess.file_exists(SPORTS_REGISTRY_PATH):
		var parsed=JSON.parse_string(FileAccess.get_file_as_string(SPORTS_REGISTRY_PATH))
		if parsed is Dictionary:
			sports_registry=parsed
	return sports_registry.get("slots",{})

func sports_slot_keys()->Array:
	return _ensure_sports_registry().keys()

func sports_clip_path(slot:String, variant_seed:int=0, depth:int=0)->String:
	# Strictly allowlisted against story/sports_anime_clips.json (no arbitrary paths).
	if depth>3 or slot.is_empty():return ""
	var slots:Dictionary=_ensure_sports_registry()
	if not slots.has(slot):return ""
	var spec:Dictionary=slots[slot]
	var max_v:int=clampi(int(spec.get("max_variants",1)),1,12)
	var base_dir:String="res://assets/cinematics/sports"
	var found:Array[String]=[]
	for i in range(1,max_v+1):
		var vp:String="%s/%s_%02d.ogv"%[base_dir,slot,i]
		if FileAccess.file_exists(vp):found.append(vp)
	var single:String="%s/%s.ogv"%[base_dir,slot]
	if FileAccess.file_exists(single):found.append(single)
	if not found.is_empty():
		return found[posmod(variant_seed,found.size())]
	var fb:String=str(spec.get("fallback_slot",""))
	if not fb.is_empty():
		return sports_clip_path(fb,variant_seed,depth+1)
	return ""

const NARRATION_DB_PATH:="res://story/cinematics_narration_bn.json"
var narration_db:Dictionary={}

func _ensure_narration_db()->Dictionary:
	if narration_db.is_empty() and FileAccess.file_exists(NARRATION_DB_PATH):
		var parsed=JSON.parse_string(FileAccess.get_file_as_string(NARRATION_DB_PATH))
		if parsed is Dictionary:
			narration_db=parsed.get("clips",{})
	return narration_db

func narration_for_stem(stem:String)->Dictionary:
	var db:Dictionary=_ensure_narration_db()
	if db.has(stem):
		return db[stem]
	return {}

func _narrate_clip(key:String, subtitle:String=""):
	if g==null or g.sound==null:return
	var stem:String=key
	if stem.contains(":"):stem=stem.get_slice(":",1)
	stem=stem.get_file().get_basename()
	var ninfo:Dictionary=narration_for_stem(stem)
	var rich_sub:String=str(ninfo.get("subtitle_bn",""))
	var final_sub:String=rich_sub if not rich_sub.is_empty() else subtitle
	if not final_sub.is_empty() and g!=null:
		g.toast(final_sub)
	var audio_p:String=str(ninfo.get("audio",""))
	if not audio_p.is_empty() and g.sound.has_method("play_cinematic_voice") and g.sound.play_cinematic_voice(audio_p):
		return
	var k:=key.to_lower()
	var use_female:bool=(k.contains("travel_") or k.contains("clubcin:") or k.contains("fstar:") or k.contains("fsocial:") or k.contains("reel") or k.contains("exit_draw") or k.contains("exit_sad") or k.begins_with("side:") or k.begins_with("task:"))
	g.sound.say_narrator(key,final_sub,use_female)

func mission_clip_path(mission_id:String, kind:String="mission", phase:String="intro")->String:
	var safe_id:=mission_id.strip_edges().replace("..","").replace("/","").replace("\\","")
	if safe_id.is_empty():return ""
	var candidates:Array[String]=[]
	if kind=="side":
		var sid_base:=safe_id if safe_id.begins_with("side_") else ("side_"+safe_id)
		candidates=[
			"res://assets/cinematics/side/%s_%s.ogv"%[sid_base,phase],
			"res://assets/cinematics/side/%s_intro.ogv"%sid_base,
			"res://assets/cinematics/side/%s.ogv"%safe_id,
		]
	elif kind=="task":
		candidates=[
			"res://assets/cinematics/tasks/%s.ogv"%safe_id,
			"res://assets/cinematics/sports/%s.ogv"%safe_id,
		]
	else:
		candidates=[
			"res://assets/cinematics/rvb/%s_%s.ogv"%[safe_id,phase],
			"res://assets/cinematics/rvb/%s_intro.ogv"%safe_id,
			"res://assets/cinematics/rvb/%s.ogv"%safe_id,
			"res://assets/cinematics/missions/%s.ogv"%safe_id,
		]
	for p in candidates:
		if FileAccess.file_exists(p):return p
	return ""

func play_mission_clip(mission_id:String, subtitle:String="", kind:String="mission", phase:String="intro")->bool:
	var prefix:String=("side:" if kind=="side" else ("task:" if kind=="task" else "mission:"))
	var path:String=mission_clip_path(mission_id,kind,phase)
	var stem:String=path.get_file().get_basename() if not path.is_empty() else mission_id
	var clip_key:String=prefix+stem
	if path.is_empty():
		if not subtitle.is_empty() and g!=null:g.toast(subtitle)
		if not video_muted:_narrate_clip(clip_key,subtitle)
		return false
	return _play_verified_ogv(clip_key,path,subtitle,"MissionAnimeVideo")

func play_sports_clip(slot:String, subtitle:String="", variant_seed:int=0)->bool:
	last_sports_slot=slot
	stop_video()
	if video_test_disabled:return false
	var path:String=sports_clip_path(slot,variant_seed)
	if path.is_empty() or not ResourceLoader.exists(path,"VideoStream"):
		if not subtitle.is_empty() and g!=null:g.toast(subtitle)
		_narrate_clip("sports:"+slot,subtitle)
		return false
	var media:=load(path) as VideoStream
	if media==null:return false
	video=VideoStreamPlayer.new()
	video.name="SportsAnimeVideo"
	video.stream=media
	video.expand=true
	video.mouse_filter=Control.MOUSE_FILTER_IGNORE
	video.show_behind_parent=true
	g.hud.add_child(video)
	video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	video.play()
	video_key="sports:"+slot
	if not subtitle.is_empty() and g!=null:g.toast(subtitle)
	_narrate_clip(video_key,subtitle)
	return true

const TravelScenic=preload("res://scripts/travel_scenic_pack.gd")
var travel_scenic:=TravelScenic.new()
const StadiumMatchMedia=preload("res://scripts/stadium_match_media.gd")
const WorldMatchesMedia=preload("res://scripts/world_matches_media.gd")
const ClubCinematicsMedia=preload("res://scripts/club_cinematics_media.gd")
const FootballStarsMedia=preload("res://scripts/football_stars_media.gd")
const FootballSocialMedia=preload("res://scripts/football_social_media.gd")
var video_muted:=false
var video_subtitle:=""

func is_video_playing()->bool:
	return video!=null and is_instance_valid(video) and video.is_playing()

func _play_verified_ogv(key:String, path:String, subtitle:String="", node_name:String="PackAnimeVideo")->bool:
	# Always stop previous video first so only one stream decodes at a time (Vivo Y17s friendly).
	stop_video()
	if video_test_disabled:return false
	if path.is_empty() or not path.begins_with("res://assets/") or not path.ends_with(".ogv"):return false
	if not ResourceLoader.exists(path,"VideoStream") and not FileAccess.file_exists(path):
		if not subtitle.is_empty() and g!=null:g.toast(subtitle)
		return false
	video_subtitle=subtitle
	var media:=load(path) as VideoStream
	if media==null:return false
	video=VideoStreamPlayer.new()
	video.name=node_name
	video.stream=media
	video.expand=true
	video.mouse_filter=Control.MOUSE_FILTER_IGNORE
	video.show_behind_parent=true
	video.volume_db=(-80.0 if video_muted else 0.0)
	g.hud.add_child(video)
	if key.begins_with("fsocial:"):
		video.show_behind_parent=false
		video.hide()
		video.finished.connect(stop_video)
	else:
		video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	video.play()
	video_key=key
	if not subtitle.is_empty() and g!=null:g.toast(subtitle)
	if not video_muted:_narrate_clip(key,subtitle)
	return true

func toggle_video_mute()->bool:
	video_muted=not video_muted
	if is_instance_valid(video):
		video.volume_db=(-80.0 if video_muted else 0.0)
	return video_muted

func set_video_paused(p:bool)->void:
	if is_instance_valid(video):
		video.paused=p

func video_progress()->float:
	if is_instance_valid(video):
		return maxf(0.0,video.stream_position)
	return 0.0

func play_stadium_match_clip(venue_alias:String, sport:String, away_code:String, subtitle:String="")->bool:
	var row:Dictionary=StadiumMatchMedia.by_fixture(venue_alias,sport,away_code)
	if row.is_empty():return false
	return _play_verified_ogv("smatch:"+str(row.key),str(row.resource),subtitle,"StadiumMatchVideo")

func play_world_match_clip(venue_alias:String, home_code:String, away_code:String, subtitle:String="")->bool:
	var row:Dictionary=WorldMatchesMedia.by_fixture(venue_alias,home_code,away_code)
	if row.is_empty():return false
	return _play_verified_ogv("wmatch:"+str(row.key),str(row.resource),subtitle,"WorldMatchVideo")

func play_club_cinematic(sport:String, event_name:String, subtitle:String="")->bool:
	var path:String=ClubCinematicsMedia.video_path(sport,event_name)
	if path.is_empty():return false
	return _play_verified_ogv("clubcin:"+sport+"_"+event_name,path,subtitle,"ClubCinematicVideo")

func play_football_star_clip(star_key:String, subtitle:String="")->bool:
	var row:Dictionary=FootballStarsMedia.by_key(star_key)
	if row.is_empty():return false
	return _play_verified_ogv("fstar:"+star_key,str(row.resource),subtitle,"FootballStarVideo")

func play_social_reel_clip(social_key:String, subtitle:String="")->bool:
	var row:Dictionary=FootballSocialMedia.by_key(social_key)
	if row.is_empty():return false
	return _play_verified_ogv("fsocial:"+social_key,str(row.resource),subtitle,"LegacyReelVideo")

const CIVIC_CLIP_ALLOWLIST:=[
	"service_ambulance_rescue","service_fire_extinguish","service_waste_truck",
	"factory_garments_work","factory_manufacturing_work","factory_food_work",
	"factory_logistics_work","factory_office_work","tv_breaking_news_intro",
	"fan_selfie_moment","fan_autograph_moment",
]
func play_civic_clip(slot:String, subtitle:String="")->bool:
	if not (slot in CIVIC_CLIP_ALLOWLIST):return false
	if is_video_playing() and not video_key.begins_with("civic:"):return false
	var path:="res://assets/cinematics/civic/"+slot+".ogv"
	if ResourceLoader.exists(path,"VideoStream") or FileAccess.file_exists(path):
		return _play_verified_ogv("civic:"+slot,path,subtitle,"CivicAnimeVideo")
	_narrate_clip("civic:"+slot,subtitle)
	return false

const WORLD_FB_REGISTRY_PATH:="res://story/world_football_anime_clips.json"
var world_fb_registry:Dictionary={}
var last_world_fb_slot:=""

func _ensure_world_fb_registry()->Dictionary:
	if world_fb_registry.is_empty() and FileAccess.file_exists(WORLD_FB_REGISTRY_PATH):
		var parsed=JSON.parse_string(FileAccess.get_file_as_string(WORLD_FB_REGISTRY_PATH))
		if parsed is Dictionary:
			world_fb_registry=parsed
	return world_fb_registry

func world_fb_slot_keys()->Array:
	return _ensure_world_fb_registry().get("slots",{}).keys()

func world_fb_clip_path(slot:String)->String:
	if slot.is_empty():return ""
	var slots:Dictionary=_ensure_world_fb_registry().get("slots",{})
	if not slots.has(slot):return ""
	var p:String=str(slots[slot].get("path",""))
	if not p.begins_with("res://assets/cinematics/football_world/") or not p.ends_with(".ogv"):return ""
	return p

func play_world_fb_clip(slot:String, subtitle:String="")->bool:
	last_world_fb_slot=slot
	stop_video()
	if video_test_disabled:return false
	var path:String=world_fb_clip_path(slot)
	if path.is_empty() or not FileAccess.file_exists(path) or not ResourceLoader.exists(path,"VideoStream"):
		if not subtitle.is_empty() and g!=null:g.toast(subtitle)
		return false
	var media:=load(path) as VideoStream
	if media==null:return false
	video=VideoStreamPlayer.new()
	video.name="WorldFootballAnimeVideo"
	video.stream=media
	video.expand=true
	video.mouse_filter=Control.MOUSE_FILTER_IGNORE
	video.show_behind_parent=true
	g.hud.add_child(video)
	video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	video.play()
	video_key="fb_world:"+slot
	if not subtitle.is_empty() and g!=null:g.toast(subtitle)
	return true

func video_path(key:String)->String:
	# Only known authored intro keys can select an on-disk asset.
	if key.begins_with("travel_"):
		return travel_scenic.path_for_key(key)
	if key.begins_with("smatch:"):
		var sk:=key.substr(7)
		for row in StadiumMatchMedia.CLIPS:
			if str(row.key)==sk:return str(row.resource)
		return ""
	if key.begins_with("wmatch:"):
		return str(WorldMatchesMedia.by_key(key.substr(7)).get("resource",""))
	if key.begins_with("clubcin:"):
		var parts:=key.substr(8).split("_",false,1)
		if parts.size()==2:return ClubCinematicsMedia.video_path(parts[0],parts[1])
		return ""
	if key.begins_with("fstar:"):
		return str(FootballStarsMedia.by_key(key.substr(6)).get("resource",""))
	if key.begins_with("fsocial:"):
		return str(FootballSocialMedia.by_key(key.substr(8)).get("resource",""))
	if key.begins_with("fb_world:"):
		return world_fb_clip_path(key.substr(9))
	if key.begins_with("mission:"):
		return mission_clip_path(key.substr(8),"mission")
	if key.begins_with("side:"):
		return mission_clip_path(key.substr(5),"side")
	if key.begins_with("task:"):
		return mission_clip_path(key.substr(5),"task")
	if key.begins_with("sports:"):
		return sports_clip_path(key.substr(7),0)
	if key.begins_with("chapter_") and key.substr(8).is_valid_int():
		var n:=int(key.substr(8))
		if n>=0 and n<6:return "res://assets/cinematics/chapter_%d.ogv"%n
	if key.begins_with("metro_intro_") and key.substr(12).is_valid_int():
		var station:=int(key.substr(12))
		if station in [20,24,25,26,21]:return "res://assets/cinematics/metro_intro_%d.ogv"%station
	if key.begins_with("area_intro_") and key.substr(11).is_valid_int():
		var idx:=int(key.substr(11))
		if idx>=0 and idx<23:return "res://assets/cinematics/area_intro_%d.ogv"%idx
	if key.begins_with("w_ch") and key.length()==6 and key.substr(4).is_valid_int():
		var wn:=int(key.substr(4))
		if wn>=1 and wn<=6 and key=="w_ch%02d"%wn:return "res://assets/cinematics/w_ch%02d.ogv"%wn
	if key=="rvb_opening_intro":
		var rvb_open:="res://assets/cinematics/rvb/rvb_opening_intro.ogv"
		return rvb_open if FileAccess.file_exists(rvb_open) else "res://assets/cinematics/chapter_0.ogv"
	if key=="rvb_mission1_intro":
		var rvb_p:="res://assets/cinematics/rvb/rvb_mission1_intro.ogv"
		return rvb_p if FileAccess.file_exists(rvb_p) else "res://assets/cinematics/chapter_0.ogv"
	return ""

func play_scenic_clip(clip_key:String, subtitle:String="")->bool:
	stop_video()
	if video_test_disabled:return false
	var path:=video_path(clip_key)
	if path.is_empty() or not ResourceLoader.exists(path,"VideoStream"):return false
	var media:=load(path) as VideoStream
	if media==null:return false
	video=VideoStreamPlayer.new()
	video.name="ScenicTransitionVideo"
	video.stream=media
	video.expand=true
	video.mouse_filter=Control.MOUSE_FILTER_IGNORE
	video.show_behind_parent=true
	video.volume_db=-80.0 if video_muted else 0.0
	if not video.finished.is_connected(stop_video):
		video.finished.connect(stop_video)
	g.hud.add_child(video)
	video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	video.play()
	video_key=clip_key
	if not subtitle.is_empty():g.toast(subtitle)
	return true

func stop_video():
	if is_instance_valid(video):
		video.stop()
		video.hide()
		video.queue_free()
	video=null
	video_key=""

func start_video()->bool:
	stop_video()
	if not intro or video_test_disabled:return false
	var path:=video_path(str(entry.get("key","")))
	if path.is_empty() or not ResourceLoader.exists(path,"VideoStream"):return false
	var media:=load(path) as VideoStream
	if media==null:return false
	video=VideoStreamPlayer.new()
	video.name="CinematicVideo"
	video.stream=media
	video.expand=true
	video.mouse_filter=Control.MOUSE_FILTER_IGNORE
	video.show_behind_parent=true
	g.hud.add_child(video)
	video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	video.play()
	video_key=entry.key
	return true

func replay_metro(id:int)->bool:
	if g.mode!="cinema_archive_h" or id not in g.local98.stations:return false
	entry=Catalog.metro_entry(id,g.DB.PLACES[id])
	if not seen(entry.key):return false
	intro=true
	replay_only=true
	return_mode="cinema_archive_h"
	start_stage()
	return true
var replay_only:=false
var return_mode:="play"
var arrived_station:=-1
var cue_index:=-1
var chapters:=[[],[],[],[],[],[]]
var order:=[]
var g
var pending:=false
var last:=-1
var chapter:=0
var time:=0.
var intro:=false
var actors:=[]
var stage
var center:=Vector3.ZERO
var axis:=Basis.IDENTITY
var text:=""
var pages:=[]
func setup(world):
	g=world
	for i in StoryManager.episodes.size():
		var cast:Array=StoryManager.episodes[i].cast
		var k:=4
		if 8 in cast or 9 in cast:k=0
		elif 1 in cast or 2 in cast or 3 in cast:k=1
		elif 4 in cast or 5 in cast or 6 in cast or 7 in cast:k=2
		elif 11 in cast:k=3
		elif 10 in cast:k=5
		chapters[k].append(i)
	for k in chapters.size():
		order.append_array(chapters[k])
		for start in range(0,chapters[k].size(),9):
			pages.append([k,chapters[k].slice(start,start+9)])
func chapter_for(id:int)->int:
	for k in 6:
		if id in chapters[k]:return k
	return 4
func page(id:int)->int:
	for j in pages.size():
		if id in pages[j][1]:return j
	return 0
func next(id:int)->int:
	return order[mini(order.size()-1,order.find(id)+1)]
func play():
	pending=false
	chapter=chapter_for(g.index)
	entry=Catalog.chapter_entry(chapter)
	intro=not seen(entry.key)
	replay_only=false
	return_mode="play"
	last=chapter
	start_stage()

func seen(key:String)->bool:
	return g.inventory.get("cinematic_g_seen",{}).get(key,false)==true
func mark_seen():
	if entry.is_empty():return
	var data:Dictionary=g.inventory.get("cinematic_g_seen",{}).duplicate()
	data[entry.key]=true
	g.services11.store("cinematic_g_seen",data)
	if g.has_method("record_replay_clip"):
		var label_t:String=str(entry.get("title", entry.get("key", "Scene")))
		g.record_replay_clip(str(entry.key), label_t, "cinematic")
	g.save()
func replay_chapter(id:int)->bool:
	if g.mode!="book" or id<0 or id>=6 or not seen("chapter_"+str(id)):return false
	chapter=id
	entry=Catalog.chapter_entry(id)
	intro=true
	replay_only=true
	return_mode="book"
	start_stage()
	return true
func play_w_chapter(ch:int)->bool:
	if ch<1 or ch>6:return false
	var w_entry:=Catalog.w_chapter_entry(ch)
	if w_entry.is_empty():return false
	chapter=ch-1
	entry=w_entry
	intro=true
	replay_only=true
	return_mode="play"
	start_stage()
	return true
func replay_w_chapter(ch:int)->bool:
	if g.mode not in ["book","cinema_archive_h"] or ch<1 or ch>6:return false
	var key:="w_ch%02d"%ch
	if not seen(key) and video_path(key).is_empty():return false
	var w_entry:=Catalog.w_chapter_entry(ch)
	if w_entry.is_empty():return false
	chapter=ch-1
	entry=w_entry
	intro=true
	replay_only=true
	return_mode=g.mode
	start_stage()
	return true
func mark_arrival(id:int):
	arrived_station=id if id in g.local98.stations else -1
func station_exit(id:int)->bool:
	var arrived:=arrived_station
	arrived_station=-1
	if id!=arrived or id not in g.local98.stations or g.mode!="play":return false
	entry=Catalog.metro_entry(id,g.DB.PLACES[id])
	if seen(entry.key):return false
	intro=true
	replay_only=true
	return_mode="play"
	start_stage()
	return true
func start_stage():
	g.switch("cinema98")
	stage=Node3D.new()
	g.add_child(stage)
	g.player.hero.hide()
	for friend in g.friends.values():friend.hide()
	g.marker.hide()
	center=g.player.position
	axis=Basis(Vector3.UP,g.player.yaw)
	# Face the open road at curbside venues.
	var dx:=roundf(center.x/100.)*100.-center.x
	var dz:=roundf(center.z/100.)*100.-center.z
	if absf(dx)<13. and absf(dx)>6.:axis=Basis(Vector3.UP,signf(dx)*PI*.5)
	elif absf(dz)<13. and absf(dz)>6.:axis=Basis(Vector3.UP,0. if dz>0. else PI)
	stage.position=center
	stage.basis=axis
	var fill:=OmniLight3D.new()
	fill.position=Vector3(-1.14,2.1,2.12)
	fill.light_color=Color("fff1d8")
	fill.omni_range=5.1
	fill.light_energy=1.22
	fill.omni_attenuation=.75
	stage.add_child(fill)
	cast_scene()
func cast_scene():
	stop_video()
	time=0.
	cue_index=-1
	for a in actors:a.free()
	actors.clear()
	var ids:Array=([g.player.identity,15] if entry.has("title") else GROUP[chapter].duplicate()) if intro else [g.episode.cast[0]]
	if intro and not entry.has("title") and ids.size()<5:ids.append(14)
	if not intro:
		for id in [g.episode.owner,0]+g.episode.cast:
			if not id in ids:ids.append(id)
	text=entry.cues[0] if intro else g.episode.opening
	for id in ids:
		var role:=""
		if intro and id==14:role=["Council lead","Team captain","League captain","Community lead","Club researcher","Event lead"][chapter]
		var actor=g.life.person(stage,id,role,Vector3.ZERO)
		if id<12:actor.change_kit(g.wardrobes.get(id,0))
		actors.append(actor)
	if not intro:g.sound.say(g.episode.open_clip,text,ids[0])
	start_video()
	tick(0.)
func tick(dt:float):
	time+=dt
	var duration:float=entry.seconds if intro else 5.5
	if intro:
		var cue:=mini(entry.cues.size()-1,int(time/duration*entry.cues.size()))
		if cue!=cue_index:
			cue_index=cue
			text=entry.cues[cue]
			g.sound.say("",text,g.player.identity)
	var t:=minf(1.,time/duration)
	var cam=g.player.camera
	for i in actors.size():
		var a=actors[i]
		var x:=0. if i==0 else (1. if i%2 else -1.)*ceilf(i*.5)*.86
		var walk:=1.-smoothstep(.04,.55,t)
		a.position=Vector3(x,0,-.45*absf(x)-walk*(.81+i*.12))
		a.rotation.y=PI-.21*x
		a.speaking=(i==0 and t>.23)
		if not intro:
			a.phone_mode=1 if g.episode.task in ["camera","reel"] and i==0 else 0
			a.read_book=g.episode.task in ["focus","quiz"] and i==0
			if g.episode.task in ["goal","bat","race"] and i==1:
				a.rotation.y+=sin(t*PI)*.63
		a.pose(dt,walk*1.24)
	if intro and t>=.66:
		cam.position=center+axis*Vector3(-1.5+1.1*(t-.66),2.05,3.4)
		cam.fov=45.
		cam.look_at(center+axis*Vector3(0,1.1,-.45))
	elif t<.4:
		cam.position=center+axis*Vector3(-1.93+3.2*t,2.32-1.15*t,5.37-2.9*t)
		cam.fov=50.
		cam.look_at(center+axis*Vector3(0,1.13,-.68))
	else:
		cam.position=center+axis*Vector3(.61-.93*(t-.4),1.63,2.05-.76*(t-.4))
		cam.fov=38.
		cam.look_at(center+axis*Vector3(.04,1.43,-.03))
	if t>=1.:advance()
func advance():
	if intro:
		stop_video()
		mark_seen()
		if replay_only:finish();return
		intro=false
		g.sound.stop_talk()
		cast_scene()
	else:finish()
func cleanup():
	stop_video()
	if is_instance_valid(stage):stage.queue_free()
	stage=null
	actors.clear()
	if g==null or not is_instance_valid(g):return
	if g.sound!=null:g.sound.stop_talk()
	if is_instance_valid(g.player):
		if is_instance_valid(g.player.hero):g.player.hero.show()
		if g.player.is_inside_tree():g.player.view(0,true)
	for a in g.friends.values():
		if is_instance_valid(a):a.show()
func finish():
	if g.mode=="cinema98":
		var destination:=return_mode
		g.switch(destination)
		if destination=="play":g.arrange()
func draw(h):
	h.rect(0,0,h.W,79,h.NIGHT)
	h.rect(0,h.H-134,h.W,134,h.NIGHT)
	h.txt(str(entry.title) if intro and entry.has("title") else "CHAPTER   %02d     /     "%(chapter+1)+NAMES[chapter],35,39,27,h.SUN,h.ITALIC)
	h.btn("skip98","SKIP",h.W-147,15,115,48,false,21)
	h.txt(("ARRIVAL / CITY METRO" if entry.has("title") else "CHAPTER INTRODUCTION") if intro else g.episode.title,h.C.x,h.H-109,22,h.SEA,h.bn,1,h.W-90)
	h.para(text,94,h.H-60,h.W-188,23,2)
