extends Node3D
const City=preload("res://scripts/city.gd")
const Vehicle=preload("res://scripts/vehicle.gd")
const Hero=preload("res://scripts/player.gd")
const Human=preload("res://scripts/human.gd")
const Traffic=preload("res://scripts/street_life.gd")
const Effects=preload("res://scripts/sfx.gd")
const SPAWN=Vector3(-5.16,0,24.5)
const Fleet=preload("res://scripts/fleet.gd")
const CP=preload("res://scripts/character_profiles.gd")
const DB=preload("res://scripts/story_manager.gd")
const SPOTS=DB.SPOTS
const STORE="user://mirpur03.cfg"
const ROOM=Vector3(12000,0,0)
var character_f:=preload("res://scripts/character_controller_f.gd").new()
var property23:=preload("res://scripts/property23.gd").new()
var shop200:=preload("res://scripts/shop200_room.gd").new()
var shop21:=preload("res://scripts/shop21.gd").new()
var interiors20:=preload("res://scripts/interiors20.gd").new()
var campus:=preload("res://scripts/campus14.gd").new()
var recreation:=preload("res://scripts/recreation16.gd").new()
var plus:=preload("res://scripts/city10.gd").new()
var trip:=preload("res://scripts/journey99.gd").new()
var film:=preload("res://scripts/director.gd").new()
var cases:=preload("res://scripts/cases.gd").new()
var local98:=preload("res://scripts/neighbourhood.gd").new()
var life:=preload("res://scripts/life.gd").new()
var jobs:=preload("res://scripts/errands.gd").new()
var city:=City.new()
var player:=Hero.new()
var traffic:=Traffic.new()
var vehicles:=[]
var friends:={}
var crowd:=[]
var sound:=Effects.new()
var sun:=DirectionalLight3D.new()
var env:=Environment.new()
var probe:=ReflectionProbe.new()
var flag_mat:=ShaderMaterial.new()
var blur_rect:=ColorRect.new()
var blur_mat:=ShaderMaterial.new()
var previous_camera:=Vector3.ZERO
var previous_direction:=Vector3.ZERO
var previous_valid:=false
var blur_shift:=Vector2.ZERO
var blur_level:=1
const BLUR_NAMES=["Off","Low","Medium","High"]
var forward_effects:=false
var sky_mat:=ShaderMaterial.new()
var marker:=Node3D.new()
var ring:=MeshInstance3D.new()
var mode:="splash"
var story:=true
var index:=0
var phase:=0
var best:=0.0
var clock:=17.08
var elapsed:=0.0
var weather:=0
var quality:=0
var sensitivity:=1.0
var hint:=""
var hint_left:=0.0
var lighting_tick:=0.0
var services11:=preload("res://scripts/services11.gd").new()
var economy_j:=preload("res://scripts/economy_j.gd").new()
var police_ai:=preload("res://scripts/police_ai_r.gd").new()
var rail_crossing_o:=preload("res://scripts/rail_crossing_o.gd").new()
var rail_crossing_view_o:=preload("res://scripts/rail_crossing_view_o.gd").new()
var rail_bell_timer:=0.0
var social_feed_v:=preload("res://scripts/social_feed_v.gd").new()
var assets_lm:=preload("res://scripts/assets_lm.gd").new()
var salon_j:=preload("res://scripts/salon_j.gd").new()
var tour_rail_o:=preload("res://scripts/tour_rail_o.gd").new()
var tourism_p:=preload("res://scripts/tourism_p.gd").new()
var weather_recovery_q:=preload("res://scripts/weather_recovery_q.gd").new()
var red_vs_blue_w:=preload("res://scripts/red_vs_blue_w.gd").new()
var campaign_w_manager:=preload("res://scripts/campaign_w_manager.gd").new()
var encounter_w:=preload("res://scripts/encounter_arcade_w.gd").new()
var commerce_empire_m:=preload("res://scripts/commerce_empire_m.gd").new()
var npc_relationship_s:=preload("res://scripts/npc_relationship_s.gd").new()
var hr_payroll_m:=preload("res://scripts/hr_payroll_m.gd").new()
var esports_league:=preload("res://scripts/esports_league.gd").new()
var arcade_runner:=preload("res://scripts/arcade_runner.gd").new()
var cricket_match:=preload("res://scripts/cricket_match.gd").new()
var football_match:=preload("res://scripts/football_match.gd").new()
var rvb_cast_view:=preload("res://scripts/rvb_cast_view.gd").new()
var empire_venues_view:=preload("res://scripts/empire_venues_view.gd").new()
var stadium_sports_t:=preload("res://scripts/stadium_sports_t.gd").new()
var stadium_view_t:=preload("res://scripts/stadium_view_t.gd").new()
var events_login_v:=preload("res://scripts/events_login_v.gd").new()
var civic_tv_v:=preload("res://scripts/civic_tv_influencer_v.gd").new()
var arsenal_w:=preload("res://scripts/arsenal_w.gd").new()
var modular_rig_v:=preload("res://scripts/modular_rig_v.gd").new()
var vehicle_rig_v:=preload("res://scripts/vehicle_rig_v.gd").new()
var transport_bus_o:=preload("res://scripts/transport_bus_o.gd").new()
var underground_market_x:=preload("res://scripts/underground_market_x.gd").new()
var device_media_v:=preload("res://scripts/device_media_v.gd").new()
var car_radio_v:=preload("res://scripts/car_radio_v.gd").new()
var bounty_system_v:=preload("res://scripts/bounty_system_v.gd").new()
var ambient_dialogue_v:=preload("res://scripts/ambient_dialogue_v.gd").new()
var sports_pack:=preload("res://scripts/ul_sports/sports_pack_adapter.gd").new()
var graphics_env_v:=preload("res://scripts/graphics_env_v.gd").new()
var last_sector_id:=""
var sector_banner_text:=""
var sector_banner_sub:=""
var sector_banner_timer:=0.0
var physical_travel_only:=true
var session11:=preload("res://scripts/session11.gd").new()
var prefs:=ConfigFile.new()
var save_enabled:=true
var auto_hud:={}
var shock:=0.0
var loved:=0
var coins:=350
var kit:=0
var wardrobes:Dictionary={}
var inventory:Dictionary={}
var incidents:=0
var incident_timer:=0.
var civic_case:=false
var teacher:Node3D
var officer:Node3D
var teacher_timer:=0.
var event_timer:=65.0
var caller:=-1
var call_state:=""
var call_text:=""
var call_tick:=0.0
var call_round:=0
var call_history:Dictionary={}
var call_task:=-1
const STOPS=[0,1,6,12,14,8,11,10,4,2,7,13]
const ITEMS=["","নোট","পরীক্ষার ফাইল","জার্সি","ভিডিও","ছবি","যন্ত্রপাতি","ব্যাট","পোস্টার","ফর্দ","চিঠি","ক্লাবের কার্ড"]
var patrols:=[]
func tracking()->bool:
	return not story and not jobs.active() and social_task!="" and social_target>=0
func nearby_task()->bool:
	return tracking() and indoor<0 and not player.ride and player.position.distance_to(SPOTS[social_target])<5.
func delivered98():
	services11.store("deliveries98_"+str(call_task),inventory.get("deliveries98_"+str(call_task),0)+1)
	services11.store("last98_"+str(call_task),social_target)
	clear_contact()
func clear_contact():
	if friend==call_task and friend>=0:
		friend=-1
		arrange()
	services11.remove_key("contact_place98")
	social_task=""
	social_target=-1
	call_task=-1
	refresh_marker()
	save()
func go_contact():
	if not tracking():return
	switch("play")
	if not nearby_task():
		hud.nav_h.set_waypoint(hud.coord(SPOTS[social_target]),DB.BN[social_target])
		toast("GPS দেখে গন্তব্যে গিয়ে USE চাপো")
		return
	friend=call_task
	arrange()
	if social_task=="camera":open_camera(false)
	else:toast(CP.NAMES[friend]+" সঙ্গে আছে • দিতে USE চাপো")

var gallery_count:=0
var camera_return:="play"
var camera_recording:=false
var camera_progress:=0.
var record_frames:Array[Image]=[]
var record_tick:=0.
var frame_busy:=false
var replay_id:=0
var replay_frame:=0
var dance_yaw:=0.
var dance_origin:=Vector3.ZERO
var camera_subject:Node3D
var tea_origin:=Vector3.ZERO
var stage:Node3D
var title_cast:Array=[]
var social_task:=""
var social_target:=-1
var choices:Dictionary={}
var cleared:={}
var healths:={}
var episode:Dictionary
var place:=0
var indoor:=-1
var room
var picked:=0
var friend:=-1
var chatting:=-1
var race_time:=0.0
var road_start:=Vector3.ZERO
var check:=0
var course:=[]
var done_intro:=false
var loading:=0.0
var landing:=0
var destination:=0
var challenge:=""
var side:=false
var prize:=0
var scores:={}
var task_seed:=0
var scene_light:=OmniLight3D.new()
var portal:=Node3D.new()
var entry_pos:=Vector3.ZERO
var was_mode:="play"
var reward:=""
var access:=false
var paused_at_title:=false
@onready var hud=$HUD

func _ready():
	services11.bind(self)
	economy_j.bind(services11)
	police_ai.bind(self,services11)
	social_feed_v.bind(services11)
	assets_lm.bind(services11)
	salon_j.bind(services11)
	tour_rail_o.bind(services11)
	tourism_p.bind(services11)
	weather_recovery_q.bind(self,services11)
	red_vs_blue_w.load_data()
	campaign_w_manager.load_data()
	campaign_w_manager.bind(services11,economy_j)
	commerce_empire_m.bind(services11,economy_j,hr_payroll_m)
	hr_payroll_m.bind(services11,economy_j,commerce_empire_m)
	npc_relationship_s.bind(services11,economy_j)
	stadium_sports_t.bind(services11,economy_j,social_feed_v)
	events_login_v.bind(self,services11,economy_j)
	civic_tv_v.bind(self,services11,social_feed_v,economy_j)
	arsenal_w.bind(self,services11)
	modular_rig_v.bind(self,services11,economy_j)
	vehicle_rig_v.bind(self,services11,economy_j)
	transport_bus_o.bind(self,services11)
	transport_bus_o.setup_stops()
	underground_market_x.bind(self,services11,economy_j,vehicle_rig_v)
	device_media_v.bind(self,services11)
	car_radio_v.bind(self,device_media_v)
	bounty_system_v.bind(self)
	ambient_dialogue_v.bind(self)
	sports_pack.attach_to_world(self,hud)
	sports_pack.load_from_services(services11)
	if stadium_sports_t!=null:stadium_sports_t.sports_pack=sports_pack
	plus.init(self)
	save_enabled=not OS.get_cmdline_user_args().has("--test")
	prefs=session11.restore(STORE if save_enabled else "")
	quality=clampi(int(pref("quality",0)),0,3)
	blur_level=clampi(int(pref("blur_level",1)),0,3)
	sensitivity=clampf(float(pref("sensitivity",1)),.55,1.85)
	auto_hud=pref("layout",{})
	index=clampi(int(pref("chapter9",0)),0,53)
	phase=clampi(int(pref("phase9",0)),0,1)
	coins=int(pref("wallet",350))
	cleared=pref("cleared9",{})
	scores=pref("scores",{})
	jobs.win_counts=pref("errand_count",{})
	jobs.best=pref("errand_best",{})
	kit=clampi(int(pref("kit",0)),0,25)
	wardrobes=pref("wardrobes",{})
	choices=pref("choices9",{})
	inventory=pref("inventory9",{})
	# read_flag uses inventory, which is only available after restore.
	red_vs_blue_w.bind(services11,economy_j)
	services11.activate(player.identity)
	call_task=int(pref("contact96",-1))
	if call_task==player.identity:call_task=-1
	if call_task>0 and call_task<12:
		social_target=int(inventory.get("contact_place98",STOPS[call_task]))
		social_task="camera" if call_task==4 else "delivery"
	call_history=pref("call_history9",{})
	gallery_count=int(pref("gallery_count9",0))
	loved=int(pref("bond",0))
	healths=pref("hp8",{})
	picked=clampi(int(pref("vehicle8",0)),0,Fleet.STOCK.size()-1)
	episode=StoryManager.episodes[index]
	hud.setup(self)
	environment_setup()
	add_child(city)
	quality_mode(quality)
	add_child(player)
	player.setup(self)
	hud.settings_h()
	setup_cinematic_layer()
	set_motion_blur(blur_level)
	setup_paper_flags()
	add_child(sound)
	sound.volume(pref("sound",true))
	sound.voice_level=int(pref("voice",2))
	sound.fx_level=int(pref("fx",2))
	player.hero.change_kit(kit)
	make_marker()
	add_child(scene_light)
	scene_light.light_color=Color("ffe7c5")
	scene_light.light_energy=2.8
	scene_light.omni_range=19
	scene_light.position=ROOM+Vector3(0,4.35,-1)
	scene_light.visible=false
	add_child(portal)
	add_child(rail_crossing_view_o)
	rail_crossing_view_o.setup(self)
	encounter_w.bind(self,campaign_w_manager,services11)
	encounter_w.encounter_ended.connect(_mission_result)
	add_child(rvb_cast_view)
	rvb_cast_view.setup(self)
	add_child(empire_venues_view)
	empire_venues_view.setup(self)
	add_child(stadium_view_t)
	stadium_view_t.setup(self)
	add_child(esports_league)
	add_child(traffic)
	traffic.setup(self)
	park_cars(SPAWN)
	traffic.reset_at(SPAWN)
	make_title_cast()
	film.setup(self)
	local98.g=self
	life.setup(self)
	local98.setup(self)
	plus.roadworks()
	cases.ready(self)
	make_civic_npcs()
	trial97()
	title_camera()
	loading=0.
	character_f.setup(self)
	refresh_marker()

func pref(k:String,v):
	var value=prefs.get_value("game",k,v)
	if typeof(value)==typeof(v):return value
	if v is float and value is int:return float(value)
	return v

func save():
	if not save_enabled:return
	for v in vehicles:healths[v.slot]=v.hp
	var resume_at:=film.next(index) if mode=="finish" or (mode=="book" and hud.notebook=="finish") else index
	var data:={"contact96":call_task,"life94":life.state,"clock94":clock,"chapter9":resume_at,"phase9":mini(phase,1) if phase!=2 else 0,"wallet":coins,"errand_count":jobs.win_counts,"errand_best":jobs.best,"cleared9":cleared,"wardrobes":wardrobes,"choices9":choices,"inventory9":inventory,"call_history9":call_history,"gallery_count9":gallery_count,"scores":scores,"bond":loved,"kit":kit,"quality":quality,"blur_level":blur_level,"layout":auto_hud,"sound":sound.sound_on,"voice":sound.voice_level,"fx":sound.fx_level,"sensitivity":sensitivity,"vehicle8":picked,"hp8":healths}
	for key in data:prefs.set_value("game",key,data[key])
	if not story:session11.selected=player.identity
	prefs.set_value("game","f_elapsed",character_f.elapsed)
	if not session11.commit(prefs):toast("সেভ করা যায়নি")

func environment_setup():
	var world:=WorldEnvironment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky_mat.shader=preload("res://scripts/sky.gdshader")
	sky_mat.set_shader_parameter("panorama",City.SKY)
	env.sky.sky_material=sky_mat
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c2d6f4")
	env.ambient_light_energy=0.81
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled=true
	env.fog_sun_scatter=[.12,.04,.25,.36][quality]
	env.fog_light_color=Color("fed9ab")
	env.fog_density=0.0043
	env.fog_sky_affect=0.0
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=.88
	env.adjustment_enabled=true
	env.adjustment_saturation=1.04
	env.adjustment_contrast=1.06
	env.tonemap_white=2.6
	env.ssao_radius=1.3
	env.ssao_intensity=1.32
	env.ssao_power=1.15
	env.ssao_detail=.65
	env.ssao_light_affect=.18
	env.glow_intensity=.18
	env.glow_strength=.78
	env.glow_bloom=.03
	env.glow_hdr_threshold=1.18
	env.fog_sun_scatter=.38
	env.fog_height=1.5
	env.fog_height_density=.018
	forward_effects=RenderingServer.get_current_rendering_method()=="forward_plus"
	env.volumetric_fog_density=.014
	env.volumetric_fog_albedo=Color("e2d6c2")
	env.volumetric_fog_anisotropy=.36
	env.volumetric_fog_length=90.
	env.ssr_max_steps=32
	env.ssr_fade_in=.18
	env.ssr_depth_tolerance=.34
	probe.size=Vector3(105,22,105)
	probe.position=Vector3(-9,5,17)
	probe.update_mode=ReflectionProbe.UPDATE_ONCE
	probe.intensity=.76
	probe.enable_shadows=false
	add_child(probe)
	world.environment=env
	add_child(world)
	add_child(sun)
	add_child(graphics_env_v)
	graphics_env_v.setup(self,env)
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=88
	sun.shadow_normal_bias=.42
	sun.shadow_bias=.045
	sun.light_angular_distance=0.0
	sun.shadow_blur=1.55
	sun.light_color=Color("ffdfad")
	lighting()

func lighting():
	var day:=smoothstep(5.22,7.22,clock)*(1.-smoothstep(17.56,19.18,clock))
	var sunset:=maxf(smoothstep(15.33,17.85,clock)*(1.-smoothstep(17.83,19.16,clock)),smoothstep(5.2,6.1,clock)*(1.-smoothstep(6.6,8.,clock)))
	var cloud:float=[.035,.708,1.][weather]
	var elevation:=clampf(sin(PI*(clock-6.)/12.)*55.,4.,55.)
	sun.rotation_degrees=Vector3(-snappedf(elevation,.5),-144.+snappedf((clock-15)*6.6,.5),0)
	var sun_dir:Vector3=sun.basis.z.normalized()
	sun.light_energy=(.19+day*(.855+.06*sunset))*(1.-cloud*.83)
	sun.light_color=Color("b2c6e4").lerp(Color("ffeacb").lerp(Color("ffbc84"),sunset).lerp(Color("eef3f8"),cloud),day)
	env.ambient_light_color=Color("b6c8e1").lerp(Color("c1d1e5").lerp(Color("cad3dc"),cloud),day)
	env.ambient_light_energy=lerpf(.72,.47+cloud*.15+.025*sunset,day)
	env.fog_sun_scatter=[.12,.04,.25,.36][quality]
	env.fog_light_color=Color("131e33").lerp(Color("cfdce8").lerp(Color("f4b87c"),sunset).lerp(Color("8297ac"),cloud),day)
	env.fog_density=[.00235,.00405,.00148,.00135][quality]+cloud*.0034
	sky_mat.set_shader_parameter("lightness",.027+day*.973)
	sky_mat.set_shader_parameter("clouds",cloud)
	sky_mat.set_shader_parameter("sunset",sunset)
	sky_mat.set_shader_parameter("sun_dir",sun_dir)
	if is_instance_valid(player) and player.is_inside_tree() and indoor<0:
		var logical:Vector2=city.layout.logical(Vector2(player.position.x,player.position.z))
		sky_mat.set_shader_parameter("rural_mix",smoothstep(2600.,3500.,logical.length()))
	if city.is_inside_tree():
		city.time_of_day(day,cloud,clock,traffic.elapsed)
		city.foliage.set_shader_parameter("sun_dir",sun_dir)
		city.walls.set_shader_parameter("sun_dir",sun_dir)
		city.asphalt.set_shader_parameter("sun_dir",sun_dir)
		city.terrain11.surface_mat.set_shader_parameter("sun_dir",sun_dir)
		city.terrain11.surface_mat.set_shader_parameter("daylight",day)
		city.terrain11.water_mat.set_shader_parameter("sun_dir",sun_dir)
		city.terrain11.water_mat.set_shader_parameter("daylight",day)
		city.grass_mat.set_shader_parameter("sun_dir",sun_dir)
	if flag_mat.shader:
		flag_mat.set_shader_parameter("sun_dir",sun_dir)
		flag_mat.set_shader_parameter("daylight",day)
	for vehicle in vehicles+traffic.drivers:
		vehicle.finish.set_shader_parameter("wet",1. if cloud>.94 else .0)
		vehicle.finish.set_shader_parameter("detail_level",[.65,.16,1.,1.][quality])
		vehicle.finish.set_shader_parameter("night",1.-day)
		vehicle.finish.set_shader_parameter("sunset",sunset)
	if indoor>=0:
		env.ambient_light_color=Color("ede5dc")
		env.ambient_light_energy=.756
		sun.light_energy=.17
		env.fog_density=.0002
	sun.shadow_enabled=indoor<0 and quality!=1 and day>.16 and weather!=2
	if graphics_env_v.is_inside_tree():
		graphics_env_v.update_environment(day,sunset,cloud,weather,indoor>=0,sun_dir)

# Avoid switching render targets on single streaming spikes.
var _aa_elapsed:=0.0
var _aa_frames:=0
var _aa_reduced:=false

func _android_edges(reduced:bool):
	_aa_elapsed=0.0
	_aa_frames=0
	_aa_reduced=reduced
	var vp:=get_viewport()
	vp.msaa_3d=Viewport.MSAA_DISABLED if reduced or quality==1 else Viewport.MSAA_2X
	vp.scaling_3d_scale=[0.72,0.62,0.85,0.95][quality] if reduced else [0.76,0.62,0.88,0.95][quality]

func _watch_android_edges(dt:float):
	if quality==1 or _aa_reduced or mode!="play":return
	_aa_elapsed+=minf(dt,0.1)
	_aa_frames+=1
	if _aa_elapsed>=4.0:
		if _aa_frames<31.0*_aa_elapsed:
			# Stay at the baseline until the next quality selection.
			_android_edges(true)
		else:
			_aa_elapsed=0.0
			_aa_frames=0

func quality_mode(value:int):
	quality=clampi(value,0,3)
	get_viewport().use_occlusion_culling=value!=1
	city.high=quality>=2
	city.lite=quality==1
	city.apply_graphics(quality)
	var on_android:=OS.get_name()=="Android"
	env.ssao_enabled=quality>=2 and forward_effects
	env.glow_enabled=(quality>=2) if on_android else (quality!=1)
	env.glow_intensity=[.18,.0,.24,.28][quality]
	env.ssr_max_steps=48 if quality==3 else 32
	env.volumetric_fog_length=105. if quality==3 else 90.
	env.volumetric_fog_enabled=false
	env.ssr_enabled=false
	env.fog_sun_scatter=.38 if quality!=1 else .08
	probe.visible=quality>=2
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if quality==3 else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if quality==2 else DirectionalLight3D.SHADOW_ORTHOGONAL)
	sun.directional_shadow_max_distance=([72.,42.,115.,138.][quality] if on_android else [88.,45.,132.,150.][quality])
	sun.shadow_blur=[1.55,.85,1.7,1.85][quality]
	graphics_env_v.apply_quality(quality)
	blur_rect.visible=false
	if on_android:
		_android_edges(false)
	else:
		get_viewport().scaling_3d_scale=[0.84,0.68,1.0,1.0][quality]
	Engine.max_fps=60 if (quality!=1) else 45
	lighting()
	if indoor<0:city.stream(player.position if player.is_inside_tree() else SPAWN,true)

func setup_cinematic_layer():
	var layer:=CanvasLayer.new()
	layer.layer=-1
	add_child(layer)
	blur_rect.material=blur_mat
	blur_mat.shader=preload("res://scripts/cinematic_blur.gdshader")
	blur_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blur_rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(blur_rect)
	blur_rect.visible=false

func set_motion_blur(level:int):
	blur_level=clampi(level,0,3)
	if blur_level==0:
		blur_shift=Vector2.ZERO
		blur_rect.visible=false
		blur_mat.set_shader_parameter("shift",Vector2.ZERO)
	save()

func _process(dt:float):
	if OS.get_name()=="Android":_watch_android_edges(dt)
	var cam:=player.camera
	if not cam.is_inside_tree():return
	var current_pos:=cam.global_position
	var direction:Vector3=-cam.global_basis.z
	if graphics_env_v.is_inside_tree():
		graphics_env_v.update_frame(dt,current_pos,[.035,.708,1.][clampi(weather,0,2)])
	var active:=blur_level>0 and mode=="play"
	blur_rect.visible=false
	if previous_valid and active and dt>0.:
		var movement:=current_pos-previous_camera
		var turn:=direction-previous_direction
		var max_shift:float=[0.0,0.0016,0.0030,0.0046][blur_level]
		var strength:float=[0.0,0.45,0.78,1.0][blur_level]
		if movement.length()<5.:
			var riding:=is_instance_valid(player.ride)
			var speed_factor:float=clampf(absf(player.ride.speed)/24.0,0.0,1.0) if riding else 0.0
			var shift:=Vector2(turn.dot(cam.global_basis.x),-turn.dot(cam.global_basis.y))*(0.09 if riding else 0.16)*strength
			if riding and speed_factor>0.18:
				var forward_vec:=Vector2(0.0,-0.0018*speed_factor*speed_factor*strength)
				shift+=forward_vec
			shift+=Vector2(movement.dot(cam.global_basis.x),-movement.dot(cam.global_basis.y))*0.006*strength
			blur_shift=blur_shift.lerp((shift*clampf(1./(dt*60.),.35,2.)).limit_length(max_shift),clampf(dt*12.,0.,1.))
		else:blur_shift=Vector2.ZERO
		blur_mat.set_shader_parameter("shift",blur_shift)
		blur_rect.visible=blur_shift.length()>.00018
	else:blur_shift=Vector2.ZERO
	previous_camera=current_pos
	previous_direction=direction
	previous_valid=true

func setup_paper_flags():
	flag_mat.shader=preload("res://scripts/paper_flag.gdshader")
	for i in 6:
		var flag:=MeshInstance3D.new()
		var mesh:=PlaneMesh.new()
		mesh.orientation=PlaneMesh.FACE_Z
		mesh.size=Vector2(.93,.56)
		mesh.subdivide_width=9
		mesh.subdivide_depth=4
		flag.mesh=mesh
		flag.material_override=flag_mat
		flag.position=Vector3(-9.3+float(i)*1.04,3.65,18.4)
		flag.rotation.z=.09*sin(i)
		flag.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(flag)
	lighting()

func make_marker():
	add_child(marker)
	var mesh:=TorusMesh.new()
	mesh.inner_radius=0.93
	mesh.outer_radius=1.0
	mesh.rings=48
	mesh.ring_segments=6
	ring.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("ffca44")
	ring.material_override=mat
	ring.position.y=0.089
	marker.add_child(ring)
	marker.visible=false

const LOBBY_SPOT:=Vector3(-12.4,0.0,21.2)

func title_camera():
	var dress_open:bool=hud!=null and hud.get("lobby_ui_v")!=null and hud.lobby_ui_v.drawer=="dress"
	var yaw_off:float=float(hud.lobby_ui_v.hero_yaw_offset) if (hud!=null and hud.get("lobby_ui_v")!=null) else 0.0
	if player!=null:
		player.position=LOBBY_SPOT
		if player.hero!=null:
			player.hero.rotation.y=PI+0.18+yaw_off
	if dress_open:
		var focus:=LOBBY_SPOT+Vector3(0.45,1.02,0.0)
		var cam_pos:=LOBBY_SPOT+Vector3(0.85+sin(elapsed*0.28)*0.10,1.38,3.25)
		player.camera.position=player.camera.position.lerp(cam_pos,0.12)
		player.camera.fov=lerpf(player.camera.fov,42.0,0.12)
		player.camera.look_at(focus,Vector3.UP)
	else:
		var orbit_x:float=LOBBY_SPOT.x-0.6+sin(elapsed*0.22)*0.85
		var orbit_y:float=1.82+sin(elapsed*0.31)*0.12
		var orbit_z:float=LOBBY_SPOT.z+4.4+cos(elapsed*0.18)*0.45
		player.camera.position=Vector3(orbit_x,orbit_y,orbit_z)
		player.camera.fov=46.0+sin(elapsed*0.24)*1.2
		player.camera.look_at(LOBBY_SPOT+Vector3(0.1,1.12,0.0),Vector3.UP)

func toast(txt:String):
	hint=txt
	hint_left=2.9
	if not txt.is_empty() and mode not in ["splash","loading"] and sound!=null:
		sound.play_notif()


func switch(value:String):
	if mode=="vehicle_g" and value!="vehicle_g":player.entry_g.finish()
	if mode in ["street_chat19","campus_chat18","venue_chat_i","profiles","call"] and mode!=value:player.hero.interaction.cancel()
	if mode=="shop21_pay" and value!="shop21_pay":shop21.cancel()
	if mode=="recreation16" and value!="recreation16":recreation.release_stage()
	if mode=="cinema98" and value!="cinema98":film.cleanup()
	if mode=="task" and value!="task":
		cases.challenge=""
		hud.sports.clear97()
	if mode=="scene94" and value!="scene94":life.cleanup()
	if value=="title":life.clear_hunt()
	if value!="title" and value!="splash":
		for actor in title_cast:actor.queue_free()
		title_cast.clear()
	elif value=="title" and title_cast.is_empty():
		make_title_cast()
	if value not in ["splash","loading","title"] and hud!=null and hud.get("lobby_ui_v")!=null:
		hud.lobby_ui_v.hide_video()
	if value not in ["profiles","call","camera","gallery","replay"]:player.hero.phone_mode=0
	if value not in ["task","scene94"] and stage:
		stage.queue_free()
		stage=null
		player.position=tea_origin
		player.hero.seated=false
		player.hero.sip=0.
		for actor in friends.values():
			actor.seated=false
			actor.sip=0.
			if actor.cup:actor.cup.visible=false
		if player.hero.cup:player.hero.cup.visible=false
		player.view(0,true)
	hud.reset_touches()
	hud.pieces.clear()
	mode=value
	if mode!="play":
		sound.stop_motors()
	if sound!=null and sound.has_method("set_lobby_bgm"):
		sound.set_lobby_bgm(mode in ["splash","loading","title"])
	if mode not in ["phone","profiles","call","camera","gallery","dialogue","finish"]:sound.stop_talk()
	marker.visible=mode=="play" and (story or indoor>=0 or jobs.active() or tracking() or cases.active())
	refresh_marker()

func begin(with_story:bool):
	if hud!=null and hud.get("lobby_ui_v")!=null:
		hud.lobby_ui_v.drawer=""
		hud.lobby_ui_v.return_to_title=false
	jobs.cancel()
	friend=-1
	set_player_identity(0)
	if arsenal_w!=null:arsenal_w.sync_hand_weapon()
	story=with_story
	film.pending=story and phase==0
	if not story:film.last=-1
	episode=StoryManager.episodes[index]
	if story and phase==2:phase=0
	if story and phase==1:set_player_identity(episode.owner)
	destination=episode.start if phase==0 else episode.dest
	if not queued_mission.is_empty() or not story:
		transition(-2)
	elif physical_travel_only and hud!=null and hud.get("nav_h")!=null and destination>=0 and destination<SPOTS.size():
		hud.nav_h.set_waypoint(Vector2(SPOTS[destination].x,SPOTS[destination].z),StoryManager.PLACES[destination])
		transition(-2)
	else:
		transition(-2 if not story or (index==0 and phase==0) else destination)

func transition(i:int):
	landing=i
	loading=0
	done_intro=false
	switch("loading")

func complete_load():
	if landing==-3:
		enter(place)
	elif landing==-4:
		outside()
		if mode=="cinema98":return
	else:
		travel(landing)
		if not queued_mission.is_empty():
			var request:=queued_mission
			queued_mission={}
			launch_campaign(str(request.id),bool(request.side),false)
			return
		if story:toast("হলুদ চিহ্নের কাছে যাও  •  ম্যাপে GOAL চাপলেও পৌঁছাবে")
		else:toast("ম্যাপ থেকে ঘুরে দেখো • FLEET থেকে গাড়ি বেছে নাও")
	switch("play")

	if film.pending and story and phase==0 and mode=="play":film.play()

func goal_id()->int:
	if cases.active():return cases.row()[0]
	if tracking():return social_target
	return episode.start if phase==0 else episode.dest

func objective()->Vector3:
	if cases.active():return cases.point
	if is_instance_valid(life.pickup):return life.pickup.global_position-Vector3.UP
	if jobs.active():return jobs.goal()
	if indoor>=0:
		if story and phase==1 and indoor==goal_id():return ROOM+Vector3(0,0,-5.9)
		return ROOM+Vector3(0,campus.ground() if indoor==5 else 0,8.3)
	if tracking():return SPOTS[social_target]
	if phase==2 and story and course.size()>check:return course[check]
	return SPOTS[goal_id()]

func gap()->float:
	var t:Vector3=objective()-player.position
	return Vector2(t.x,t.z).length()

func refresh_marker():
	if not marker.is_inside_tree():return
	marker.position=objective()
	var r:=5.3 if phase==2 or jobs.active() else 1.43
	ring.scale=Vector3(r,1.,r)
	marker.visible=mode=="play" and (story or indoor>=0 or jobs.active() or tracking() or cases.active())

func park_cars(where:Vector3):
	for car in vehicles:
		healths[car.slot]=car.hp
		car.free()
	vehicles.clear()
	var logical:Vector2=city.layout.logical(Vector2(where.x,where.z))
	var local:=Vector3(logical.x,0,logical.y)
	var ew:=absf(local.x-roundf(local.x/100)*100)>absf(local.z-roundf(local.z/100)*100)
	var road:=Vector3(local.x,0,roundf(local.z/100)*100) if ew else Vector3(roundf(local.x/100)*100,0,local.z)
	var basis_road:=Basis(Vector3.UP,PI*.5 if ew else 0.)
	var sd:float=signf((basis_road.inverse()*(local-road)).x)
	if sd==0:sd=-1
	var alt:=0 if Fleet.STOCK[picked][10] in ["BIKE","RICKSHAW","CYCLE"] else 1
	for id in [picked,alt]:
		var car=Vehicle.new()
		add_child(car)
		var two_wheels:bool=Fleet.STOCK[id][10] in ["BIKE","RICKSHAW","CYCLE"]
		var lane:=6.54 if two_wheels else 2.61
		var offset:float=-2.42 if two_wheels else -3.93
		var pos:=road+basis_road*Vector3(sd*lane,0,offset)
		if pos.distance_to(local)<2.1 or (Fleet.STOCK[id][3]>6 and absf(local.x-pos.x)<2.05):pos-=basis_road.z*4.7
		pos.x=clampf(pos.x,-7492,7492)
		pos.z=clampf(pos.z,-7492,7492)
		var q:=Vector2(pos.x,pos.z)
		pos=city.layout.world(q)
		car.setup(self,id,pos)
		plus.paint(car)
		var ahead:Vector3=city.layout.world(q-Vector2(basis_road.z.x,basis_road.z.z)*2.)
		car.rotation.y=atan2(pos.x-ahead.x,pos.z-ahead.z)
		car.repair(float(healths.get(id,100.)))
		vehicles.append(car)

func select_car(id:int):
	jobs.cancel()
	if indoor>=0:outside()
	var pos:=player.position
	if player.ride:player.dismount(true)
	picked=id
	var q:Vector2=city.layout.logical(Vector2(pos.x,pos.z))
	var ew:=absf(q.x-roundf(q.x/100)*100)>absf(q.y-roundf(q.y/100)*100)
	if ew:q.y=clampf(roundf(q.y/100)*100,-7400.,7400.)-5
	else:q.x=clampf(roundf(q.x/100)*100,-7400.,7400.)-5
	q=q.clamp(Vector2(-7487,-7487),Vector2(7487,7487))
	pos=city.layout.world(q)
	park_cars(pos)
	player.mount(vehicles[0])
	city.stream(player.position,true)
	traffic.reset_at(player.position)
	switch("play")
	toast(Fleet.STOCK[id][0])
	save()

func respawn(pt:Vector3,angle:float=0.):
	player.hero.interaction.cancel()
	player.position=pt
	if indoor<0:
		player.position.x=clampf(pt.x,-7498.,7498.)
		player.position.z=clampf(pt.z,-7498.,7498.)
		player.position.y=city.layout.surface(player.position)
	player.rotation=Vector3.ZERO
	player.velocity=Vector3.ZERO
	player.yaw=angle
	player.pitch=-.185
	player.hero.rotation=Vector3(0,angle,0)
	player.hero.visible=true
	player.hero.seated=false
	player.hero.lying=false
	player.hero.phone_mode=0
	player.sprint=false
	player.crouch=false
	player.view(0,true)

func travel(i:int):
	film.arrived_station=-1
	property23.viewing=false
	jobs.cancel()
	if indoor>=0:clear_room()
	player.dismount(true)
	if phase==2:phase=0
	var spot:Vector3=SPAWN if i<0 else SPOTS[i]
	place=maxi(i,0)
	var yaw:=0.
	if i in [0,8]:yaw=PI/2
	if i in [2,4,9]:yaw=-PI/2
	if i in [3,10,12]:yaw=PI
	if i>=0:spot+=Basis(Vector3.UP,yaw).z*2.25
	city.stream(spot,true)
	respawn(spot,yaw)
	park_cars(spot)
	traffic.reset_at(spot)
	player.view(0,true)
	arrange()
	switch("play")

func travel_or_waypoint(i:int)->bool:
	# X.2: When physical_travel_only is enabled during free roam, set a GPS waypoint
	# instead of teleporting; legacy callers/tests calling travel(i) remain unaffected.
	if physical_travel_only and i>=0 and i<SPOTS.size():
		if hud!=null and hud.get("nav_h")!=null:
			hud.nav_h.set_waypoint(Vector2(SPOTS[i].x,SPOTS[i].z),DB.PLACES[i])
			toast("GPS সেট করা হয়েছে: "+DB.PLACES[i])
		return false
	travel(i)
	return true

func closest()->int:
	if indoor>=0:return indoor
	var best_id:=-1
	var d:=4.24
	for i in SPOTS.size():
		var distance:=player.position.distance_to(SPOTS[i])
		if distance<d:
			d=distance
			best_id=i
	# The college front hall is also accessible by walking straight from the gate.
	if absf(player.position.x+50)<5.1 and player.position.z< -9.6 and player.position.z> -17:return 1
	return best_id

func enter(id:int):
	if not id in DB.ROOMS:return
	if life.closed(id):
		switch("play")
		toast("বন্ধ আছে • সকাল ৮টায় খুলবে")
		return
	if room:clear_room()
	jobs.cancel()
	place=id
	entry_pos=player.position
	indoor=id
	traffic.suspend()
	room=StaticBody3D.new()
	room.position=ROOM
	add_child(room)
	var geo:MeshInstance3D
	if id in [1,5]:
		campus.install(self,id)
		if id==5:plus.put("floor",0)
	elif id in interiors20.IDS:interiors20.install(self,id)
	else:geo=city.model(room,"room"+str(20 if id>=24 else id))
	if id not in [9,22,27]:life.staff(20 if id in local98.stations else id)
	else:life.guests.clear()
	if id==5 and not life.guests.is_empty():life.guests[0].position=Vector3(-5,0,-6.8)
	if id in local98.stations:platform97()
	if id==22:
		label97(room,Vector3(3.04,2.38,-1.63),"ARCADE   /   LIGHT GUNS")
		for i in 3:
			life.block(room,Vector3(2.4+i*.61,1.46,-1.63),Vector3(.37,.105,.136),local98.beams[i])
			life.block(room,Vector3(2.31+i*.61,1.37,-1.63),Vector3(.092,.195,.09),"273349")
	for entry in (geo.mesh.get_meta("solids",[]) if geo else []):
		var own=room.create_shape_owner(room)
		var shape:=BoxShape3D.new()
		shape.size=entry[1]
		room.shape_owner_set_transform(own,Transform3D(Basis.IDENTITY,entry[0]))
		room.shape_owner_add_shape(own,shape)
	scene_light.position=ROOM+Vector3(0,4.35,-1)
	scene_light.visible=true
	lighting()
	respawn(ROOM+Vector3(0,0,4.93))
	arrange()
	if id==1:sound.play("bell")
	switch("play")
	toast("সামনে এগিয়ে USE চাপো  •  ফেরার জন্য DOOR")

func clear_room():
	shop200.leave()
	interiors20.venue_ai.leave()
	shop21.cancel()
	campus.reset()
	life.clear_hunt()
	if room!=null:
		room.free()
		room=null
	indoor=-1
	scene_light.visible=false
	lighting()

func outside():
	var exited:=indoor
	property23.viewing=false
	if indoor==5 and (campus.travelling or campus.current!=0):
		toast("লিফটে নিচতলায় এসে বের হও")
		switch("play")
		return
	clear_room()
	respawn(entry_pos,PI)
	traffic.reset_at(player.position)
	arrange()
	switch("play")
	film.station_exit(exited)

# The physical context resolver is shared by the USE label and handler.
func physical_access()->Dictionary:
	if indoor>=0 or player.ride or phase==2 or player.hero.seated or player.hero.lying:return {}
	if jobs.active() or cases.active() or nearby_task() or life.near_item():return {}
	if story and gap()<3.65:return {}
	var shop_id:=shop200.nearby(self)
	if not story and not shop_id.is_empty():return {"kind":"shop","id":shop_id}
	var loc:=closest()
	var car=player.parked_access()
	if car!=null:
		var local:Vector3=car.to_local(player.global_position)
		var edge:=Vector2(maxf(absf(local.x)-float(car.spec[2])*.5,0.),maxf(absf(local.z)-float(car.spec[3])*.5,0.)).length()
		if loc not in DB.ROOMS or edge<=1.35:return {"kind":"vehicle","car":car}
	if loc in DB.ROOMS:return {"kind":"building","id":loc}
	if car!=null:return {"kind":"vehicle","car":car}
	return {}

func at_room_exit()->bool:
	return indoor>=0 and indoor!=shop200.ROOM_ID and indoor not in local98.stations and (indoor!=5 or campus.current==0) and player.position.z>7.38 and absf(player.position.x-ROOM.x)<2.45

func board_parked(car):
	if not is_instance_valid(car) or car not in vehicles or car.ai or absf(car.speed)>=.8:return
	var walk:=PackedVector3Array()
	if car.supports_door_g():
		var target:Vector3=car.approach_g()
		if player.position.distance_to(target)>1.6 or not player.path_clear_access(player.position,target):
			walk=player.boarding_path(car)
			if walk.is_empty():
				toast("চারপাশে জায়গা নেই • গাড়ির দরজার কাছে যাও")
				return
	player.mount(car,car.bike or car.supports_door_g(),walk)
	hud.reset_touches()

func can_talk()->bool:
	if transport_bus_o.at_stop():return true
	if not physical_access().is_empty():return true
	if not shop200.nearby(self).is_empty():return true
	if player.ride or phase==2:return false
	if indoor>=0:return true
	return traffic.residents.near()!="" or cases.near() or player.hero.seated or nearby_task() or life.bench(false) or (story and gap()<3.65) or closest()!=-1

func action_label()->String:
	if transport_bus_o.at_stop():return "BUS"
	if hud.side_near():return "SIDE"
	if local98.can_meet():return "TALK"
	if player.ride:return "EXIT"
	var access:=physical_access()
	match access.get("kind",""):
		"shop":return "ENTER SHOP"
		"building":return "ENTER"
		"vehicle":return "RIDE" if access.car.bike else "DRIVE"
	if at_room_exit():return "EXIT"
	if indoor==shop200.ROOM_ID:return "SHOP" if shop200.at_counter() else ("EXIT" if player.position.z>7.38 else "USE")
	if interiors20.near()>=0:return interiors20.label()
	if interiors20.venue_ai.near()>=0:return "CHAT"
	if indoor==5 and campus.near_panel():return "LIFT"
	if plus.task_ready():return "COMPLETE"
	if campus.near_office():return "FEE OFFICE"
	if campus.near_recreation():return "PLAY GAMES"
	if campus.activity_ai.study_ready():return "LIBRARY"
	if campus.activity_ai.near()>=0:return "CHAT"
	if campus.near_library():return "LIBRARY"
	if campus.near_class():return "CLASS"
	if indoor==5 and campus.near_activity():return "RECEPTION" if campus.current==0 else "USE"
	if indoor in local98.stations:return rail97()
	if not player.ride and (player.hero.seated or player.hero.lying):return "STAND"
	if cases.near():return "USE"
	if nearby_task():return "FILM" if social_task=="camera" else "GIVE"
	if life.near_item():return "TAKE"
	if life.bench(false):return "USE"
	if indoor>=0:
		if story and phase==1 and indoor==goal_id() and gap()<3.6:return "PLAY"
		if player.position.z>7.38 and (indoor!=5 or campus.current==0):return "EXIT"
		return "USE"
	if story and phase!=2 and gap()<3.65:
		if phase==0:return "TALK"
		return "ENTER" if goal_id() in DB.ROOMS else "PLAY"
	if closest()>=0 and phase!=2:return "VISIT"
	if traffic.residents.near()!="":return "CHAT"
	var c=player.near_vehicle()
	if c and (c.ai or player.parked_access()==c):return "RIDE" if c.bike else "DRIVE"
	return "USE"

func get_in():
	if mode=="vehicle_g":return
	var parked=player.parked_access()
	if parked!=null and not player.ride:
		board_parked(parked)
		return
	var car=player.near_vehicle()
	if car and not player.ride:
		if car in vehicles and not car.ai:
			toast("গাড়ি থামিয়ে দরজার কাছাকাছি যাও")
			return
		var civil_entry:bool=not car.ai and mode=="play" and absf(car.speed)<.8 and (car.bike or car.supports_door_g())
		if civil_entry and car.supports_door_g() and player.position.distance_to(car.approach_g())>1.6:
			toast("ড্রাইভারের দরজার কাছে যাও")
			return
		if car.ai:
			if mode!="take98":
				switch("take98")
				return
			var other:=Vehicle.new()
			add_child(other)
			other.setup(self,car.slot,car.position)
			other.rotation=car.rotation
			car.visible=false
			car.collision_layer=0
			car.collision_mask=0
			car.position=Vector3(12000,0,0)
			vehicles.append(other)
			car=other
			switch("play")
			incident_timer=0.
			register_incident(6.)
		player.mount(car,civil_entry)
		hud.reset_touches()
	else:toast("ম্যাপে গন্তব্য বেছে নাও  •  গাড়ির কাছে গিয়ে DRIVE চাপো")

func interact():
	if mode!="play" or campus.travelling:return
	if transport_bus_o.at_stop():
		transport_bus_o.open_menu("play",transport_bus_o.nearest_name)
		return
	if hud.side_near():
		hud.start_marked_side()
		return
	if local98.can_meet():
		hud.contact=local98.previous
		switch("meet_friend")
		return
	if indoor==shop200.ROOM_ID:
		shop200.interact();return
	if player.ride:
		if jobs.active():
			toast("কাজ শেষ করতে বৃত্তে থামো  •  ছাড়তে JOBS")
			return
		if player.dismount(false,true):sound.play("door")
		hud.reset_touches()
		return
	var access:=physical_access()
	match access.get("kind",""):
		"shop":
			shop200.enter(self,access.id)
			return
		"building":
			enter(access.id)
			return
		"vehicle":
			board_parked(access.car)
			return
	if at_room_exit():
		transition(-4)
		return
	if interiors20.use():return
	var visitor:=interiors20.venue_ai.near()
	if visitor>=0 and interiors20.venue_ai.begin_chat(visitor):return
	if indoor==5 and campus.near_panel():
		switch("lift14")
		return
	if plus.task_ready():
		plus.finish_floor_task()
		return
	if campus.near_office():
		plus.open("office")
		return
	if campus.near_recreation():
		recreation.open(self)
		return
	if campus.activity_ai.study_ready():
		plus.open("library")
		return
	var campus_contact:=campus.activity_ai.near()
	if campus_contact>=0:
		campus.activity_ai.begin_chat(campus_contact)
		return
	if campus.near_library():
		plus.open("library")
		return
	if campus.near_class():
		plus.open("class")
		return
	if indoor==5 and campus.near_activity():
		plus.open("hostel")
		return
	if indoor in local98.stations:
		metro()
		return
	if not player.ride and (player.hero.seated or player.hero.lying):
		life.stand()
		return
	if cases.use():return
	if nearby_task():
		if social_task=="camera":open_camera(false)
		else:
			services11.earn(95)
			loved+=1
			toast(CP.NAMES[call_task]+" • "+ITEMS[call_task]+" পৌঁছে দিয়েছো • ৯৫ টাকা")
			delivered98()
		return
	if life.collect():return
	if life.bench():return
	if not story and not player.ride and teacher and teacher.visible and player.position.distance_to(teacher.position)<3.:
		teacher_timer=90.
		toast("স্যার: পড়াশোনা ঠিকমতো করছ তো? সময়মতো ক্লাসে আসবে।")
		sound.say("","সময়মতো ক্লাসে আসবে, পড়াশোনা ঠিকমতো করবে।",1)
		return
	if civic_case and indoor==18:
		transition(19)
		toast("আদালতে শুনানি হবে")
		return
	if indoor>=0:
		if story and phase==1 and indoor==goal_id() and gap()<3.6:launch(episode.task,false)
		elif player.position.z>7.38 and (indoor!=5 or campus.current==0):transition(-4)
		else:switch("place")
		return
	if story and phase!=2 and gap()<3.65:
		if phase==0:
			var words:String=episode.opening
			if index==46 and choices.has(29):words+= " আগেরবার "+("সঙ্গে সঙ্গে পোস্ট করার" if choices[29]==0 else "সবার মত নেওয়ার")+" সিদ্ধান্ত নিয়েছিলাম।"
			speak(episode.cast[0],words,episode.open_clip if words==episode.opening else "","dialogue")
			return
		if goal_id() in DB.ROOMS:
			place=goal_id()
			transition(-3)
		else:launch(episode.task,false)
		return
	var loc:=closest()
	if loc>=0 and phase!=2:
		place=loc
		switch("place")
		return
	var resident_key:=traffic.residents.near()
	if not resident_key.is_empty():
		traffic.residents.begin_chat(resident_key)
		return
	get_in()

func speak(id:int,words:String,clip:String,next:String):
	chatting=id
	switch(next)
	sound.say(clip,words,id)
	if friends.has(id):friends[id].speaking=true
	player.hero.speaking=id==player.identity

func next_line():
	stop_talk()
	phase=1
	set_player_identity(episode.owner)
	arrange()
	if episode.task in ["ride","race"]:start_course()
	else:
		switch("play")
		arrange()
		toast(DB.BN[goal_id()]+"  •  "+DB.ACTIONS[episode.task])
	if index==25:
		weather=2
		lighting()
	save()

func stop_talk():
	player.hero.speaking=false
	for person in friends.values():person.speaking=false
	chatting=-1
	sound.stop_talk()

func start_course():
	var racing:bool=episode.task=="race"
	var end:Vector3=SPOTS[episode.dest]
	var corner:=Vector3(roundf(end.x/100)*100,0,roundf(end.z/100)*100)
	if racing:corner=Vector3.ZERO if index==2 else (Vector3(-200,0,-200) if index==36 else Vector3(5200,0,3900))
	corner.x=roundf((corner.x+20)/100)*100
	if indoor>=0:clear_room()
	player.dismount(true)
	switch("play")
	var delta:Vector3=corner+Vector3(-3,0,31 if racing else 246)
	var start_car:=picked
	if not racing and index==8:start_car=9
	if not racing and index==47:start_car=13
	picked=start_car
	var logical_start:=Vector2(delta.x,delta.z)
	delta=city.layout.world(logical_start)
	respawn(delta)
	park_cars(delta)
	if vehicles[0].hp<28:vehicles[0].repair(70)
	vehicles[0].position=delta
	vehicles[0].rotation.y=0
	vehicles[1].position=city.layout.world(logical_start+Vector2(-3.47,11))
	player.mount(vehicles[0])
	if racing:
		course=[corner+Vector3(-3,0,-106),corner+Vector3(98,0,-103),corner+Vector3(103,0,-3),corner+Vector3(1,0,3.5),corner+Vector3(-50,0,3.5)]
	else:
		course=[corner+Vector3(-3,0,180),corner+Vector3(-3,0,119),corner+Vector3(-3,0,68),corner+Vector3(-3,0,-2.65),corner+Vector3(46 if end.x>=corner.x else -46,0,-3.1 if end.x>=corner.x else 3.1)]
	for i in course.size():course[i]=city.layout.world(Vector2(course[i].x,course[i].z))
	road_start=player.position
	phase=2
	check=0
	race_time=0
	city.stream(player.position,true)
	traffic.reset_at(player.position)
	player.view(0,true)
	arrange()
	refresh_marker()
	toast("শেষ পাঁচটি মোড়  •  হলুদ বৃত্ত পার করো")

func turn_hint()->String:
	if check+1>=course.size():return "শেষ চেকপয়েন্ট"
	var prior:Vector3=course[check-1] if check>0 else road_start
	var a:Vector3=(course[check]-prior).normalized()
	var b:Vector3=(course[check+1]-course[check]).normalized()
	if a.dot(b)>.72:return "সোজা যাও"
	return "মোড়ে ডানে" if a.cross(b).y<0 else "মোড়ে বাঁয়ে"

func advance():
	if not story or phase!=2:return
	if gap()<7 and player.ride:
		check+=1
		sound.play("goal")
		if check>=course.size():
			player.ride.park()
			best=float(scores.get(index,race_time))
			scores[index]=minf(best,race_time)
			if episode.task=="ride":travel(episode.dest)
			phase=1
			win()
		else:refresh_marker()


func launch(kind:String,practice:bool):
	challenge=kind
	side=practice
	if not side:set_player_identity(episode.owner)
	task_seed=(index if not side else 3+place)
	if kind=="camera" or (kind=="reel" and not practice):
		open_camera(true)
		return
	if kind=="tea":
		make_tea_stage()
		life.scene("tea",9.3)
		return
	if not practice and index in [0,1]:
		life.hunt(index)
		return
	if kind=="mystery":
		clock=22.0
		lighting()
	hud.game_start()
	switch("task")

func drink():
	player.hero.sip=2.64
	player.hero.begin_interaction("drink",2.64)
	player.stamina=100
	player.health=minf(100,player.health+12)
	sound.play("cup")
	if not player.ride:
		player.hero.rotation.y=player.yaw+PI-.4
	toast("এক কাপ গরম চা  •  শক্তি ফিরে পেয়েছো")

func win():
	if side and cases.active() and challenge!="" and cases.challenge==challenge:
		side=false
		challenge=""
		switch("play")
		cases.next()
		return
	var secret:bool=challenge in ["goal","bat"] and place==12 and inventory.get("signal97",0)==4
	if secret:
		services11.store("signal97",5)
		services11.earn(300)
		loved+=2
	if challenge=="tea":player.stamina=100
	if side:
		side=false
		var channels:Dictionary={"focus":"focus","memory":"focus","quiz":"knowledge","tea":"teamwork","reel":"creativity","tune":"repair","goal":"sports","bat":"sports","beat":"music","basket":"teamwork"}
		if channels.has(challenge):character_f.finish_counted(channels[challenge],"practice_"+challenge)
		if challenge=="tune":repair()
		services11.earn(20)
		save()
		switch("play")
		toast("SIGNAL 07  •  +320 TK  /  BOND +2" if secret else "দারুণ খেলেছো • ২০ টাকা পেলে")
		challenge=""
		return
	challenge=""
	prize=30 if cleared.has(index) else 100+10*(index%9)
	services11.earn(prize)
	cleared[index]=true
	phase=0
	sound.play("goal")
	if index==53 and choices.has(53):
		episode.ending="শুক্রবার অনলাইনে প্রথম ক্লাস। মাঠে আলিফ থাকবে, স্ক্রিনে আমি।" if choices[53]==0 else "ছুটির টিকিট কাটা শেষ। এবার সাত নম্বর জার্সিটা ছোটদের কাউকে দেব।"
	speak(episode.speaker,episode.ending,episode.end_clip,"finish")
	save()

func choose(i:int):
	jobs.cancel()
	stop_talk()
	side=false
	challenge=""
	index=clampi(i,0,53)
	episode=StoryManager.episodes[index]
	phase=0
	story=true
	race_time=0
	begin(true)
	save()

func next_episode():
	stop_talk()
	set_player_identity(0)
	friend=-1
	if index==53:
		free_play()
		return
	var here:=closest()
	index=film.next(index)
	episode=StoryManager.episodes[index]
	phase=0
	race_time=0
	if indoor>=0:outside()
	if here==episode.start or gap()<235:
		switch("play")
		arrange()
		film.play()
	else:begin(true)
	save()

func free_play():
	life.clear_hunt()
	var chosen:int=session11.selected
	if plus.locked() and chosen==plus.val("inmate"):chosen=plus.available()
	set_player_identity(chosen)
	friend=-1
	if mode=="finish" and index<53:
		index=film.next(index)
		episode=StoryManager.episodes[index]
		phase=0
	if phase==2:phase=0
	stop_talk()
	story=false
	arrange()
	switch("play")
	save()

func repair():
	for c in vehicles:c.repair()
	healths.clear()
	sound.play("tune")
	toast("মেরামত শেষ  •  সব গাড়ি প্রস্তুত")
	save()

func call_pal(i:int):
	if i==player.identity:return
	if jobs.active() or phase==2:
		toast("আগে চলতি রাইড শেষ করো")
		return
	if social_task!="" and call_task!=i:
		toast("আগের কাজ শেষ করো অথবা FREE ROAM থেকে বাতিল করো")
		return
	caller=i
	call_state="ringing"
	call_tick=0.
	call_round=0
	player.hero.phone_mode=2
	switch("call")
	sound.play("ring")

func arrange():
	var ids:Array=[]
	if story and (phase==0 or episode.task=="tea" or index in [8,13,17,47]):
		for id in episode.cast:
			if id!=player.identity and id not in ids:ids.append(id)
		if player.identity!=0 and episode.owner!=0 and phase>0 and 0 not in ids:ids.append(0)
	elif not story and friend>=1 and friend!=player.identity:ids.append(friend)
	for id in friends.keys():
		if id not in ids:
			friends[id].free()
			friends.erase(id)
	for j in ids.size():
		var id:int=ids[j]
		if not friends.has(id):
			var npc:=Human.new()
			add_child(npc)
			npc.setup(city,id)
			npc.badge(CP.NAMES[id])
			friends[id]=npc
		var actor=friends[id]
		actor.speaking=false
		var meeting:bool=story and phase==0 and id!=friend and indoor<0
		var anchor:Vector3=objective() if meeting else player.position
		var dir:=Basis(Vector3.UP,player.yaw)
		var offset:=follow_offset(j)
		if meeting:offset=Vector3((1 if j%2 else -1)*(.72+floorf((j%6)*.5)*.98),0,-.31+.17*floorf((j%6)*.5)+1.16*floorf(j/6.))
		actor.position=anchor+dir*offset
		actor.position.y=campus.ground() if indoor==5 else 0
		actor.rotation.y=player.yaw+PI
		actor.visible=not player.ride and actor.position.distance_to(player.position)<80

func follow_offset(j:int)->Vector3:
	return Vector3((1 if j%2 else -1)*(1.12+.91*floorf((j%6)*.5)),0,.62+.19*floorf((j%6)*.5)+1.04*floorf(j/6.))

func companion(dt:float):
	var j:=-1
	for id in friends:
		j+=1
		var pal=friends[id]
		if player.ride and not (story and phase==0):
			var car=player.ride
			var seats:int=1 if car.bike else (9 if car.spec[10]=="BUS" else (2 if car.spec[10] in ["CNG","RICKSHAW"] else 3))
			if car.spec[1]=="cycle":seats=0
			pal.visible=j<seats
			if not pal.visible:continue
			var local:=Vector3(.44 if j!=1 else -.44,.0,-.29 if j==0 else .66)
			if car.bike:local=Vector3(0,.035,.59)
			elif car.spec[10]=="BUS":local=Vector3(.56 if j%2 else -.56,.39,-2.4+floorf(j*.5)*1.12)
			elif car.spec[10] in ["CNG","RICKSHAW"]:local=Vector3(.27 if j==0 else -.27,.08,.54)
			else:local.y=clampf(car.spec[4]-.153-1.46,-.25,.18)
			pal.position=car.position+car.basis*local
			pal.rotation.y=car.rotation.y
			pal.seated=not car.bike
			pal.pose(dt,0,false,false,car.bike)
			pal.shade.visible=false
			continue
		pal.seated=false
		var wait:bool=(story and phase==0 and id!=friend and indoor<0)
		var d:Vector3=player.position-pal.position
		pal.visible=player.ride==null and (not wait or d.length_squared()<6800)
		if not pal.visible:continue
		var speed:=0.
		if not wait and mode=="play" and not life.hold(id):
			var target:Vector3=player.position+player.hero.basis*follow_offset(j)
			target.y=campus.ground() if indoor==5 else 0
			if indoor>=0:target.z=clampf(target.z,-8.8,9.)
			var dir:Vector3=target-pal.position
			if dir.length()>.43:
				speed=minf(8.48,dir.length()*3.07)
				var dest:Vector3=pal.position.move_toward(target,speed*dt)
				if dir.length()>12:dest=target
				if player.free_spot(dest):pal.position=dest
				elif dir.length()>3 and player.free_spot(target):pal.position=target
				else:speed=0.
				d=dir
		if d.length_squared()>.01:pal.rotation.y=lerp_angle(pal.rotation.y,atan2(-d.x,-d.z),minf(1,dt*8))
		pal.pose(dt,speed)

func _physics_process(dt:float):
	if mode=="vehicle_g":player.entry_g.tick(dt);return
	character_f.tick(dt)
	if mode=="character_f":return
	if mode=="shop21_pay":shop21.tick(dt);return
	if mode in ["shop21","property23"]:return
	interiors20.tick(dt)
	shop200.tick(dt)
	if mode=="journey99":trip.tick(dt);return
	elapsed+=dt
	plus.tick(dt)
	if mode=="city10":return
	if mode=="recreation16":recreation.tick(dt);return
	if mode=="cinema98":
		film.tick(dt)
		return
	cooldown97=maxf(0,cooldown97-dt)
	if flash97 and cooldown97<.27:
		flash97.queue_free()
		flash97=null
	local98.tick(dt)
	cases.tick(dt)
	if life.tick(dt):return
	if mode=="splash":
		loading+=dt
		if loading>=4.2:switch("title")
		return
	if mode=="loading":
		loading+=dt
		if loading>1.8:complete_load()
		return
	if mode=="title":
		for actor in title_cast:actor.pose(dt,0)
		title_camera()
		traffic.step(dt,SPAWN,vehicles)
		player.hero.pose(dt,0)
		return
	if mode in ["dialogue","finish"]:
		companion(dt)
		if not player.ride:player.hero.pose(dt,0)
		return
	if mode=="call":
		tick_call(dt)
		player.hero.pose(dt,0)
		return
	if mode in ["profiles","gallery"]:
		player.hero.pose(dt,0)
		return
	if mode=="camera":
		if camera_subject!=player.hero:player.hero.pose(dt,0)
		if camera_subject:
			var beat:=elapsed*TAU
			camera_subject.position=dance_origin+Basis(Vector3.UP,player.yaw).x*(.37*sin(beat))+Vector3.UP*.075*absf(sin(beat*2.))
			camera_subject.rotation.y=player.yaw+PI+.42*sin(beat+.4)
			camera_subject.dance_beat=beat
			camera_subject.pose(dt,0)
		if camera_recording:
			record_tick+=dt
			if record_tick>=.18 and record_frames.size()<70 and not frame_busy:
				record_tick=0.
				capture_video_frame()
			var front:Vector3=-player.camera.global_basis.z
			var target_dir:Vector3=(camera_subject.global_position+Vector3.UP*1.1-player.camera.global_position).normalized() if camera_subject else front
			if front.dot(target_dir)>.965:camera_progress+=dt
			else:camera_progress=maxf(0,camera_progress-dt*.35)
			if camera_progress>=(6.0 if int(choices.get(29,0))==0 else 8.0):
				finish_recording()
		return
	if mode=="task" and stage:
		player.hero.pose(dt,0)
		for actor in friends.values():actor.pose(dt,0)
		return
	if mode in ["street_chat19","campus_chat18","venue_chat_i"]:
		player.hero.pose(dt,0)
		return
	if mode!="play":return
	if not transport_bus_o.riding_bus.is_empty():
		life.advance(dt*.009)
		hint_left-=dt
		lighting_tick+=dt
		if lighting_tick>.28:
			lighting_tick=0.0
			lighting()
		transport_bus_o.tick(dt)
		city.stream(player.position)
		traffic.step(dt,player.position,vehicles)
		return
	transport_bus_o.tick(dt)
	if not transport_bus_o.riding_bus.is_empty():return
	if campus.travelling:
		campus.tick(dt)
		return
	campus.activity_ai.background_tick(self,dt)
	campus.tick_routine(dt)
	if transport_bus_o.waiting.is_empty() and not local98.danger() and not cases.active() and not story and not jobs.active() and social_task=="" and indoor<0 and not player.ride:
		event_timer-=dt
		if event_timer<=0.0 and caller<0:
			var turns:int=inventory.get("incoming98",0)
			var contacts:=[4,2,9,6,1,11,3,5,8,7,10]
			contacts.erase(player.identity)
			caller=contacts[posmod(turns,contacts.size())]
			services11.store("incoming98",turns+1)
			call_tick=0.
			call_state="incoming"
			sound.start_ringtone()
			event_timer=95.0
	if call_state=="incoming" and caller>=0:
		call_tick+=dt
		if call_tick>16.0:
			caller=-1
			call_state=""
			call_tick=0.
			sound.stop_ringtone()
		elif not sound.ringtone_active:
			sound.start_ringtone()
	shock=maxf(0,shock-dt*2.76)
	hint_left-=dt
	life.advance(dt*.009)
	lighting_tick+=dt
	var slow_tick:bool=lighting_tick>.28
	if slow_tick:
		lighting_tick=0
		lighting()
	player.step(dt,hud)
	update_civic(dt)
	if indoor<0:
		city.stream(player.position)
		traffic.step(dt,player.position,vehicles)
		for car in vehicles:
			if car!=player.ride:car.integrate(dt)
	companion(dt)
	if slow_tick:
		var f_lvl:=0.0
		var s_lvl:=0.0
		if indoor<0:
			if stadium_sports_t!=null:
				for st in stadium_sports_t.all_stadiums():
					var d_s:float=player.position.distance_to(st.pos)
					if d_s<220.0:s_lvl=maxf(s_lvl,1.0-d_s/220.0)
			if empire_venues_view!=null:
				for ev in empire_venues_view.entries:
					var vt:=str(ev.get("type",""))
					if vt in ["garment_factory","manufacturing_factory","food_factory","logistics","company_hq"]:
						var d_f:float=player.position.distance_to(ev.pos)
						if d_f<110.0:f_lvl=maxf(f_lvl,1.0-d_f/110.0)
		sound.set_ambient_zone(f_lvl,s_lvl)
		if mode=="play" and hud!=null and hud.get("map_overlay_h")!=null:
			var zinfo:Dictionary=hud.map_overlay_h.zone_at(Vector2(player.position.x,player.position.z))
			var zid:String=str(zinfo.get("id",""))
			if not zid.is_empty() and zid!=last_sector_id:
				var first_boot:bool=last_sector_id.is_empty()
				last_sector_id=zid
				if not first_boot:
					sector_banner_text=str(zinfo.get("sector",zinfo.get("town","")))
					sector_banner_sub=str(zinfo.get("town",""))+"  •  "+str(zinfo.get("gang",""))
					sector_banner_timer=3.6
	sound.update(player,dt,weather==2 and indoor<0,player.ride!=null)
	if civic_tv_v!=null:civic_tv_v.tick(dt,int(life.state.day))
	if arsenal_w!=null:arsenal_w.tick(dt)
	if vehicle_rig_v!=null:vehicle_rig_v.tick(dt)
	if car_radio_v!=null:car_radio_v.tick_vehicle(player.ride!=null)
	if bounty_system_v!=null:bounty_system_v.tick(dt)
	if ambient_dialogue_v!=null:ambient_dialogue_v.tick(dt)
	if sports_pack!=null and not sports_pack.active_sport.is_empty():
		sports_pack.tick(dt,hud.axis() if hud!=null else Vector2.ZERO,player.sprint if player!=null else false)
	if sector_banner_timer>0.0:sector_banner_timer=maxf(0.0,sector_banner_timer-dt)
	if jobs.active():jobs.tick(dt)
	if story and phase==2:race_time+=dt
	if player.health<=0:
		if not story and not cases.active() and not jobs.active():
			plus.checkin()
			return
		player.health=100
		travel(17)
		toast("হাসপাতালে বিশ্রাম নিয়ে সুস্থ হয়েছো")
	advance()

func _notification(what:int):
	if not is_node_ready():return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:hud.back()
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if mode=="play":switch("pause")
		save()

func set_player_identity(id:int):
	if player.identity==id:return
	if id<0 or id>=12:return
	character_f.abilities.active_id=-1
	if caller==id:
		sound.stop_ringtone()
		caller=-1
		call_state=""
		call_tick=0.
	if friend==id:friend=-1
	if call_task==id:
		call_task=-1
		social_task=""
		social_target=-1
		services11.remove_key("contact_place98")
	player.change_character(id)
	services11.activate(id)
	kit=int(wardrobes.get(id,0))
	player.hero.change_kit(kit)
	life.refresh()
	toast(CP.NAMES[id]+" • PLAYABLE")
func set_choice(n:int):
	choices[index]=n
	save()

func prop(parent:Node3D,mesh:Mesh,pos:Vector3,color:Color)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.87
	item.material_override=mat
	parent.add_child(item)
	item.position=pos
	return item

func make_title_cast():
	for i in [4,1,9]:
		var actor:=Human.new()
		add_child(actor)
		actor.setup(city,i)
		actor.position=SPAWN+Vector3(1.2+title_cast.size()*1.05,0,-1.5-title_cast.size()*.46)
		actor.rotation.y=PI+.12
		title_cast.append(actor)
	player.hero.rotation.y=PI+.15

func open_phone():
	if hud!=null and hud.get("phone_ui_v")!=null:hud.phone_ui_v.on_open()
	player.hero.phone_mode=1
	player.sprint=false
	switch("profiles")
	player.hero.phone_mode=1
	player.hero.begin_interaction("phone",1.5)

func receive_call():
	if caller<0:return
	sound.stop_ringtone()
	call_state="talk"
	call_tick=0.
	call_round=0
	player.hero.phone_mode=2
	switch("call")
	player.hero.begin_interaction("phone",1.5)
	call_dialogue()

var proposal98:=-1
func call_dialogue():
	if call_round==0:
		var done:int=inventory.get("deliveries98_"+str(caller),0)
		proposal98=STOPS[caller] if done==0 else [3,12,14,0,1,11,23,2][(done+caller)%8]
		if done>0 and proposal98==inventory.get("last98_"+str(caller),-1):proposal98=13 if proposal98!=13 else 3

	var n:int=int(call_history.get(caller,0))
	var lines:Array=[
		"কী খবর? একটু সময় আছে?",
		"আজকের দিনটা কেমন যাচ্ছে? দেখা করতে পারবি?",
		"আজ বিকেলে একটু কাজে সাহায্য লাগবে।",
		"আগের কাজটার কথা মনে আছে? নতুন পরিকল্পনা করেছি।",
		"সময় হলে একটু কথা বলিস।",
		"শহরে একটা নতুন জায়গা দেখেছি। পরে যাবি?",
		"আজকে একটা ছোট কাজ আছে, তুই পারবি?",
		"ক্লাস বা কাজ শেষ হলে জানাস, একসাথে বসব।"]
	if caller==4:
		lines=["আমার ফোনে একটা ভিডিও করে দিবি?","নতুন কনটেন্টের জন্য আলোটা ঠিক করতে হবে।","আজকে লেকের কাছে শুট করি চল।","আগের ভিডিওর মতো আরেকটা বানাবি?","একটু সময় হলে ক্যামেরা হাতে নে।","নতুন ভিডিওতে অন্য অ্যাঙ্গেল দরকার।","শুট করার আগে প্ল্যানটা দেখে নে।","পরের ভিডিওর জন্য একটা লোকেশন পেয়েছি।"]
	call_text=lines[n%8]+" "+DB.BN[proposal98]+" যেতে হবে।"
	if caller!=4:call_text=ITEMS[caller]+" নিয়ে "+DB.BN[proposal98]+" যাবি? আমি সঙ্গে যাব।"
	if caller!=4 and n>0:call_text=lines[n%8]+" "+ITEMS[caller]+" নিয়ে "+DB.BN[proposal98]+" যাবি?"
	if call_round==1:
		call_text="চল, একসঙ্গে যাই। ম্যাপে জায়গাটা দেখিয়ে দিয়েছি।" if reward=="accepted" else "ঠিক আছে, পরে কথা হবে।"
	sound.say("",call_text,caller)

func tick_call(dt:float):
	call_tick+=dt
	if call_state=="ringing" and call_tick>=2.3:
		call_state="talk"
		call_tick=0.
		call_dialogue()

func reply_call(accept:bool):
	if call_state!="talk":return
	call_history[caller]=int(call_history.get(caller,0))+1
	if accept:
		if story:free_play()
		social_task="camera" if caller==4 else "delivery"
		social_target=proposal98 if proposal98>=0 else STOPS[caller]
		services11.store("contact_place98",social_target)
		call_task=caller
		reward="accepted"
		life.eta=0.
		friend=caller
		arrange()
		refresh_marker()
	else:reward="later"
	call_round=1
	call_state="reply"
	player.hero.phone_mode=2
	switch("call")
	player.hero.begin_interaction("phone",1.5)
	call_dialogue()
	save()

func end_call():
	var joined:=call_state=="reply" and reward=="accepted"
	caller=-1
	call_tick=0.
	call_round=0
	call_state=""
	sound.stop_ringtone()
	sound.stop_talk()
	player.hero.phone_mode=0
	switch("play")
	if joined:toast(CP.NAMES[friend]+" সঙ্গে আছে • গন্তব্যে যেতে GO চাপো")

func open_camera(mission:bool=false,feed:bool=false):
	camera_return="feed" if feed else ("mission" if mission else "play")
	camera_progress=0.
	camera_recording=false
	record_frames.clear()
	record_tick=0.
	player.sprint=false
	player.hero.phone_mode=1
	if (feed and player.identity!=4) or mission or (tracking() and social_task=="camera"):
		var sid:=4
		if not friends.has(sid):
			var subject:=Human.new()
			add_child(subject)
			subject.setup(city,sid)
			subject.badge("Hyper")
			friends[sid]=subject
		camera_subject=friends[sid]
		camera_subject.visible=true
		camera_subject.position=player.position-Basis(Vector3.UP,player.yaw).z*3.2
		dance_origin=camera_subject.position
		camera_subject.rotation.y=player.yaw+PI
	else:camera_subject=null
	switch("camera")
	player.hero.phone_mode=1
	if feed:
		if player.identity==4:toggle_self_reel()
		camera_recording=true
	if camera_subject:
		player.pitch=-.15
	update_phone_camera()

func toggle_self_reel():
	if mode!="camera" or camera_recording or camera_return=="mission" or player.ride or player.identity!=4:return
	if camera_subject==null:
		camera_subject=player.hero
		dance_origin=player.hero.position
		dance_yaw=player.hero.rotation.y
		player.hero.phone_mode=0
		player.hero.visible=true
	elif camera_subject==player.hero:
		reset_self_reel()
		player.hero.phone_mode=1
	update_phone_camera()

func reset_self_reel():
	player.hero.position=dance_origin
	player.hero.rotation.y=dance_yaw
	player.hero.dance_beat=-1.
	camera_subject=null

func update_phone_camera():
	if camera_subject==player.hero:
		player.camera.position=player.position+Vector3.UP*1.32+Basis(Vector3.UP,player.yaw).z*3.2
		player.camera.look_at(player.position+Vector3.UP*1.02)
		player.camera.fov=52.
		return
	var base:Vector3=player.position+Vector3.UP*1.52
	var basis:=Basis.from_euler(Vector3(player.pitch,player.yaw,0))
	player.camera.position=base-basis.z*.25
	player.camera.rotation=Vector3(player.pitch,player.yaw,0)
	player.camera.fov=65
	player.hero.visible=false

func capture_photo():
	if DisplayServer.get_name()=="headless":return
	if not is_inside_tree():return
	hud.visible=false
	await RenderingServer.frame_post_draw
	if not is_inside_tree():return
	var vp:=get_viewport()
	if vp==null:
		if is_instance_valid(hud):hud.visible=true
		return
	var photo:=vp.get_texture().get_image()
	if is_instance_valid(hud):hud.visible=true
	if photo and not photo.is_empty():
		photo.resize(640,360,Image.INTERPOLATE_LANCZOS)
		gallery_count+=1
		photo.save_png("user://photo_"+str(gallery_count)+".png")
		save()
		toast("ছবি গ্যালারিতে রাখা হয়েছে")

func finish_recording():
	camera_recording=false
	if camera_return=="feed" and record_frames.is_empty():
		toast("একটু সময় নিয়ে রেকর্ড করো")
		return
	store_video()
	var mission:=camera_return=="mission"
	if camera_return=="feed":
		camera_return="play"
		close_camera()
		plus.open("social")
		plus.note="Clip saved • Tap Post to Feed"
		return
	close_camera()
	if mission:switch("handoff")
	elif nearby_task() and social_task=="camera" and camera_progress>=5.99:
		services11.earn(130)
		loved+=1
		delivered98()
		toast("ভিডিও শুট শেষ • ১৩০ টাকা")
		save()

func close_camera():
	camera_recording=false
	if camera_return=="feed":social_feed_v.cancel_recording()
	if camera_subject==player.hero:reset_self_reel()
	if camera_subject:
		camera_subject.dance_beat=-1.
		camera_subject.position=dance_origin
	if camera_subject and not story and friend!=4:
		camera_subject.queue_free()
		friends.erase(4)
	camera_subject=null
	player.hero.visible=true
	player.hero.phone_mode=0
	player.view(0,true)
	switch("play")

func make_tea_stage():
	# A small in-engine group scene with seats, separate cups and character animation.
	tea_origin=player.position
	stage=Node3D.new()
	add_child(stage)
	var anchor:Vector3=player.position-Basis(Vector3.UP,player.yaw).z*2.2
	stage.position=anchor
	var top:=CylinderMesh.new()
	top.top_radius=.75;top.bottom_radius=.75;top.height=.08
	prop(stage,top,Vector3(0,.82,0),Color("855135"))
	var pole:=CylinderMesh.new()
	pole.top_radius=.095;pole.bottom_radius=.095;pole.height=.84
	prop(stage,pole,Vector3(0,.41,0),Color("33444a"))
	var actors:Array=[player.hero]
	for i in friends:
		actors.append(friends[i])
	for i in actors.size():
		var angle:float=TAU*i/actors.size()
		var pos:=anchor+Vector3(cos(angle)*1.2,0,sin(angle)*1.2)
		var chair:=BoxMesh.new()
		chair.size=Vector3(.45,.44,.45)
		prop(stage,chair,pos-anchor+Vector3.UP*.22,Color("654731"))
		var actor=actors[i]
		actor.seated=true
		actor.sip=4.3
		if i==0:
			player.position=pos
			actor.rotation.y=atan2(pos.x-anchor.x,pos.z-anchor.z)
		else:
			actor.position=pos
			actor.rotation.y=atan2(pos.x-anchor.x,pos.z-anchor.z)
	player.camera.position=anchor+Vector3(3.5,2.7,4.1)
	player.camera.look_at(anchor+Vector3.UP*.7)
	player.camera.fov=57
	local98.tea_setup()

func purchase(item:String,price:int):
	if coins<price:
		toast("টাকা যথেষ্ট নেই")
		return
	services11.spend(price)
	if item=="fruit":services11.store("fruit",int(inventory.get("fruit",0))+1)
	elif item=="outfit":
		kit=(kit+1)%3
		wardrobes[player.identity]=kit
		player.hero.change_kit(kit)
	elif item=="repair":repair()
	elif item=="hospital":
		player.health=100.
		player.hero.lying=true
		player.position=ROOM+Vector3(-7,.75,1) if indoor==17 else player.position
	save()
	toast("কেনাকাটা সম্পন্ন")

func eat_fruit():
	if int(inventory.get("fruit",0))<=0:
		toast("আগে দোকান থেকে ফল কিনে নাও")
		return
	services11.store("fruit",inventory.fruit-1)
	life.state.food=mini(100,life.state.food+35)
	player.hero.eat=3.
	player.hero.begin_interaction("eat",3.)
	player.health=minf(player.health+8,100)
	save()
	switch("play")

func metro():
	if indoor not in local98.stations:return
	if mode=="place":switch("play")
	match rail97():
		"BUY":local98.counter()
		"BOARD":
			var dest:=local98.destination()
			services11.remove_key("fare97")
			services11.remove_key("dest98")
			life.journey("Metro",dest)
			save()
		"EXIT":transition(-4)
		_:toast(rail_hint97())

func make_civic_npcs():
	teacher=Human.new()
	add_child(teacher)
	teacher.setup(city,13)
	teacher.badge("Teacher")
	teacher.position=Vector3(-48,0,-12)
	officer=Human.new()
	add_child(officer)
	officer.setup(city,15)
	officer.badge("Traffic officer")
	officer.position=Vector3(9.4,0,5)
	patrols.append(officer)
	for i in 3:patrols.append(life.person(self,15,"Police patrol",Vector3.ZERO))
	for unit in patrols:
		unit.visible=false
		unit.rig.mat.set_shader_parameter("uniformed",true)
		unit.rig.mat.set_shader_parameter("shirt",Color("14665d"))
		unit.rig.mat.set_shader_parameter("denim",Color("192a42"))
	police_ai.setup_patrol_vehicle()

func register_incident(strength:float):
	if story or jobs.active() or civic_case or strength<5.0 or incident_timer>0.:return
	incidents=mini(3,incidents+1)
	incident_timer=3.
	police_ai.report_event("traffic_collision",1 if strength<10.0 else 2)
	toast("ট্রাফিক ঘটনা • "+str(incidents)+" সতর্কতা")
	if incidents>=3:
		call_deferred("station_case")

func station_case():
	if civic_case:return
	civic_case=true
	incidents=0
	transition(18)

func trigger_storm_event()->bool:
	if weather_recovery_q==null:return false
	if weather_recovery_q.state!=weather_recovery_q.State.CLEAR:return false
	weather_recovery_q.start_storm()
	return true

const _RVB_BOSS_MAP:={1:"boss_mahir",2:"boss_mahir",3:"boss_rifat",4:"boss_nabil",5:"boss_tanvir",6:"boss_nabil",7:"boss_sayem",8:"boss_nil"}

var queued_mission:Dictionary={}
var encounter_owner:Dictionary={}

func launch_campaign(id:String,is_side:bool,from_title:bool)->void:
	if encounter_w.active or not queued_mission.is_empty():
		toast("Finish the current encounter first")
		return
	if from_title:
		queued_mission={"id":id,"side":is_side}
		begin(false)
		return
	var result:Dictionary=start_side_mission(id) if is_side else start_rvb_mission(id)
	if not result.get("ok",false):
		toast("Mission unavailable")
		return
	story=false
	film.pending=false
	if hud.nav_h!=null:hud.nav_h.clear_waypoint()
	hud.lobby_ui_v.return_to_title=false
	switch("play")
	save()

func _mission_result(result:Dictionary)->void:
	if encounter_owner.is_empty():return
	var owner_data:=encounter_owner
	encounter_owner={}
	if not result.get("victory",false):return
	if owner_data.side:
		red_vs_blue_w.complete_side_mission(str(owner_data.id))
	elif red_vs_blue_w.active_mission_id==str(owner_data.id):
		_record_rvb_clear(str(owner_data.id))
		return
	save()

func start_rvb_mission(mission_id:String)->Dictionary:
	if red_vs_blue_w==null:return {"ok":false,"reason":"missing_rvb"}
	if encounter_w.active:return {"ok":false,"reason":"busy"}
	var m:Dictionary=red_vs_blue_w.get_mission(mission_id)
	if m.is_empty() or red_vs_blue_w.cleared_missions.get(mission_id,false):return {"ok":false,"reason":"unavailable"}
	var ch:int=clampi(int(m.get("chapter",1)),1,8)
	var waves_n:int=clampi(int(m.get("enemy_waves",2)),1,6)
	var wave_defs:Array=[]
	for wi in waves_n:
		wave_defs.append(["rival_striker","shield_captain"] if wi%2==0 else ["rival_striker","mist_flanker","echo_support"])
	var boss_key:String=str(_RVB_BOSS_MAP.get(ch,"boss_mahir"))
	var rivals:Array=[]
	var contacts:Array=[]
	for key in m.get("rival_ids",[]):
		var profile:Dictionary=red_vs_blue_w.get_profile(str(key))
		if profile.is_empty():continue
		var team:String=str(profile.get("final_team" if ch==8 else "team","red"))
		if team=="blue" or key=="ULC_16":contacts.append(key)
		else:rivals.append(key)
	var enc_ok:bool=encounter_w.start_encounter(boss_key,m.get("support",[]),player.position,wave_defs,rivals,contacts)
	if not enc_ok:return {"ok":false,"reason":"encounter_failed"}
	red_vs_blue_w.start_mission(mission_id)
	encounter_owner={"id":mission_id,"side":false}
	var boss_ulc:String=encounter_w._boss_ulc_id()
	if film!=null:
		film.play_mission_clip(mission_id,str(m.get("title_bn",mission_id)),"mission")
	if sound!=null:
		var vline:String=str(sound.VoiceCast.profile_for_id(boss_ulc).get("sample_bn",str(m.get("title_bn",""))))
		sound.say_cast(boss_ulc,"intro",vline)
	toast("মিশন শুরু: "+str(m.get("title_bn",mission_id)))
	return {"ok":true,"mission_id":mission_id,"encounter_started":enc_ok,"boss_key":boss_key,"waves":waves_n}

func start_side_mission(side_id:String)->Dictionary:
	if red_vs_blue_w==null:return {"ok":false,"reason":"missing_rvb"}
	if encounter_w.active:return {"ok":false,"reason":"busy"}
	for sm in red_vs_blue_w.side_missions():
		if str(sm.get("id",""))==side_id:
			var ch:int=clampi(int(sm.get("original_chapter",1)),1,6)
			var boss_key:String=str(_RVB_BOSS_MAP.get(ch,"boss_mahir"))
			var enc_ok:bool=encounter_w.start_encounter(boss_key,sm.get("support",[]).slice(0,3),player.position,[["rival_striker","echo_support"]])
			if not enc_ok:return {"ok":false,"reason":"encounter_failed"}
			encounter_owner={"id":side_id,"side":true}
			if film!=null:
				film.play_mission_clip(side_id,str(sm.get("title_bn",side_id)),"side")
			toast("সাইড মিশন: "+str(sm.get("title_bn",side_id)))
			return {"ok":true,"side_id":side_id,"encounter_started":enc_ok}
	return {"ok":false,"reason":"not_found"}

func complete_active_rvb_mission()->Dictionary:
	if red_vs_blue_w==null:return {"ok":false,"reason":"missing_rvb"}
	var mid:String=str(red_vs_blue_w.active_mission_id)
	if mid.is_empty():return {"ok":false,"reason":"no_active_mission"}
	if encounter_w!=null and encounter_w.active:
		if encounter_owner.get("id","")!=mid or encounter_owner.get("side",false):
			return {"ok":false,"reason":"different_encounter"}
		encounter_owner={}
		encounter_w.end_encounter(true)
	else:
		return {"ok":false,"reason":"no_live_encounter"}
	return _record_rvb_clear(mid)

func _record_rvb_clear(mid:String)->Dictionary:
	var res:Dictionary=red_vs_blue_w.complete_mission(mid)
	save()
	if bool(res.get("ok",false)):
		if film!=null and mid.ends_with("_12") and mid.begins_with("rvb"):
			var ch_tag:String="rvb_ch"+mid.substr(3,2)+"_outro"
			film.play_mission_clip(ch_tag,"অধ্যায় সম্পন্ন!","mission","outro")
		toast("মিশন সম্পন্ন! +%d TK, +%d LB"%[int(res.get("tk_awarded",0)),int(res.get("lb_awarded",0))])
	return res

func visit_stadium(stadium_id:String)->bool:
	if stadium_sports_t==null or player==null:return false
	var st:Dictionary=stadium_sports_t.stadium_info(stadium_id)
	if st.is_empty():return false
	if indoor>=0:indoor=-1
	player.position=stadium_sports_t.stadium_gate_pos(stadium_id)
	player.velocity=Vector3.ZERO
	if stadium_view_t!=null:stadium_view_t.sync()
	toast("স্টেডিয়ামে পৌঁছেছ: "+str(st.get("name_bn",stadium_id)))
	return true

func _spawn_ul_sports_character(team_dict:Dictionary={}, slot_idx:int=0, pos:Vector3=Vector3.ZERO)->Node3D:
	# Reuses URBAN LEGACY's upgraded articulated 17-bone Human rig without overwriting any character meshes.
	var actor:Node3D=preload("res://scripts/human.gd").new()
	actor.name="ULSportsActor_%d"%slot_idx
	actor.position=pos
	actor.set_meta("team_id",str(team_dict.get("id","")))
	return actor

func launch_ul_football(home_id="mirpur_royals", away_id="dhaka_mariners", half_sec:float=180.0, is_night:bool=false, stadium_id:String="gulistan_national_football")->bool:
	if sports_pack==null:return false
	var spawn_cb:=Callable(self,"_spawn_ul_sports_character")
	sports_pack.launch_football_match(home_id,away_id,half_sec,is_night,spawn_cb,stadium_id)
	if sports_pack.stadium!=null and sports_pack.stadium.has_method("configure_broadcast_environment"):
		sports_pack.stadium.configure_broadcast_environment(env,sun,is_night)
	return true

func launch_ul_cricket(home_id="mirpur_kings_xi", away_id="dhaka_thunder_xi", overs:int=2, is_night:bool=false, stadium_id:String="mirpur_shere_bangla")->bool:
	if sports_pack==null:return false
	var spawn_cb:=Callable(self,"_spawn_ul_sports_character")
	sports_pack.launch_cricket_match(home_id,away_id,overs,is_night,spawn_cb,stadium_id)
	if sports_pack.stadium!=null and sports_pack.stadium.has_method("configure_broadcast_environment"):
		sports_pack.stadium.configure_broadcast_environment(env,sun,is_night)
	return true

func close_ul_sports_match()->void:
	if sports_pack==null:return
	sports_pack.close_match()
	sports_pack.save_to_services(services11)

func enter_stadium_ground(stadium_id:String)->bool:
	if stadium_sports_t==null or player==null:return false
	var st:Dictionary=stadium_sports_t.stadium_info(stadium_id)
	if st.is_empty():return false
	if indoor>=0:indoor=-1
	player.position=stadium_sports_t.stadium_inside_pos(stadium_id)
	player.velocity=Vector3.ZERO
	if stadium_view_t!=null:stadium_view_t.sync()
	if film!=null:
		film.play_sports_clip("stadium_enter_gate","স্টেডিয়ামের ভেতরে স্বাগতম! ঘুরে দেখো: "+str(st.get("name_bn",stadium_id)),0)
	else:
		toast("স্টেডিয়ামের ভেতরে স্বাগতম! ঘুরে দেখো: "+str(st.get("name_bn",stadium_id)))
	return true

func update_civic(dt:float):
	incident_timer=maxf(0,incident_timer-dt)
	teacher_timer=maxf(0,teacher_timer-dt)
	police_ai.step(dt)
	var rc_info:Dictionary=rail_crossing_o.tick_virtual_trains(dt,player.position)
	rail_crossing_o.step(dt)
	rail_crossing_view_o.sync(dt)
	rail_bell_timer=maxf(0.0,rail_bell_timer-dt)
	if indoor<0 and bool(rc_info.get("bell_active",false)) and float(rc_info.get("distance",9999.0))<=140.0 and rail_bell_timer<=0.0:
		sound.play("bell")
		rail_bell_timer=1.35
	weather_recovery_q.step(dt)
	tour_rail_o.tick_trip(dt)
	assets_lm.tick_test_drive(dt)
	if player!=null and player.ride!=null and npc_relationship_s!=null:
		npc_relationship_s.tick_car_ride(dt,absf(player.ride.speed)*3.6)
	if encounter_w!=null and encounter_w.active and player!=null:
		encounter_w.tick(dt,player.position,player.crouch)
	if arcade_runner!=null and arcade_runner.running:
		arcade_runner.advance(dt)
	if football_match!=null and football_match.phase=="playing":
		football_match.tick(dt)
	if rvb_cast_view!=null:rvb_cast_view.sync(dt)
	if empire_venues_view!=null:empire_venues_view.sync()
	if stadium_view_t!=null:stadium_view_t.sync()
	if not teacher or not officer:return
	var near:bool=indoor<0
	teacher.visible=near and player.position.distance_to(teacher.position)<100.
	var center:=Vector3(roundf(player.position.x/100.)*100.,0,roundf(player.position.z/100.)*100.)
	if police_ai.state!=police_ai.State.PURSUIT:
		for j in patrols.size():
			var unit=patrols[j]
			var anchor:=center+Vector3(9.4,0,9.4)
			if j==0:
				unit.position=anchor+Vector3(0,0,2.3+2.*sin(elapsed*.54))
				unit.rotation.y=PI*.5
			else:
				var segment:=Vector3(floorf(player.position.x/100.)*100.,0,floorf(player.position.z/100.)*100.)
				var offset:=fposmod(elapsed*1.56+float(j)*31.,152.)
				var along:=12.+minf(offset,152.-offset)
				unit.position=Vector3(center.x-9.65,0,segment.z+along) if j==1 else Vector3(segment.x+along,0,center.z+(-9.65 if j==2 else 9.65))
				unit.rotation.y=(PI if j==1 else -PI*.5)+(PI if offset>76. else 0.)
			unit.visible=near and player.position.distance_to(unit.position)<86.
			if unit.visible:
				unit.pose(dt,1.5 if j else absf(cos(elapsed*.54)))
				if j==0:
					unit.arms[0].rotation.x=1.91+.54*sin(elapsed*2.2)
					unit.arms[1].rotation.z=1.24
	if teacher.visible:
		teacher.position.z=-12.-sin(elapsed*.08)*3.
		teacher.pose(dt,.45)
		if not story and teacher_timer<=0 and player.position.distance_to(teacher.position)<3.:
			teacher_timer=90.
			toast("স্যার: ক্লাসের সময় ভুলে যেও না।")
	if civic_case and indoor<0 and closest()==18:toast("স্টেশনে ঢুকে শুনানির জন্য প্রস্তুত হও")

func close_case(accept:bool):
	if not civic_case:return
	var cost:int=120 if accept else 40
	services11.charge_up_to(cost)
	civic_case=false
	incidents=0
	police_ai.clear_wanted()
	toast("শুনানি শেষ • "+str(cost)+" টাকা")
	save()
	if indoor>=0:transition(-4)

func sit_here():
	if indoor<0:
		switch("play")
		if not life.bench(true,47.):toast("বেঞ্চের কাছে গিয়ে USE চাপো")
		return
	player.sprint=false
	player.hero.rotation.y=0
	if indoor==1:player.position=ROOM+Vector3(-8,.05,1.90)
	elif indoor<0 and place==3:
		player.position=Vector3(-68,.10,79.59)
		player.hero.rotation.y=PI
	elif indoor<0 and place==14:
		player.position=Vector3(2439,0,-118.7)
	player.hero.seated=true
	switch("play")

func capture_video_frame():
	if DisplayServer.get_name()=="headless":return
	if not is_inside_tree():return
	frame_busy=true
	hud.visible=false
	await RenderingServer.frame_post_draw
	if not is_inside_tree():
		frame_busy=false
		return
	var vp:=get_viewport()
	if vp==null:
		if is_instance_valid(hud):hud.visible=true
		frame_busy=false
		return
	var image:=vp.get_texture().get_image()
	if is_instance_valid(hud):hud.visible=true
	if camera_recording and image and not image.is_empty():
		var new_height:=maxi(1,roundi(320.*image.get_height()/image.get_width()))
		image.resize(320,new_height,Image.INTERPOLATE_BILINEAR)
		record_frames.append(image)
	frame_busy=false

func store_video():
	if record_frames.is_empty():return
	gallery_count+=1
	record_frames[0].save_png("user://photo_"+str(gallery_count)+".png")
	var directory:="user://clip_"+str(gallery_count)
	DirAccess.make_dir_recursive_absolute(directory)
	for i in record_frames.size():
		record_frames[i].save_jpg(directory+"/%03d.jpg"%i,.78)
	record_frames.clear()
	save()

var cooldown97:=0.
var targets97:=[]
var flash97:Node3D
var booth97:=Vector3(-3,0,1.6)

func label97(parent,at:Vector3,words:String):
	var tag:=Label3D.new()
	parent.add_child(tag)
	tag.position=at
	tag.text=words
	tag.font_size=46
	tag.pixel_size=.005
	tag.modulate=Color("ffe59a")
	tag.outline_size=10
	return tag

func platform97():
	life.guests[0].position=Vector3(-3,0,.35)
	life.block(room,booth97+Vector3.UP*.51,Vector3(3,.99,.68),"165454")
	life.block(room,booth97+Vector3.UP*1.05,Vector3(3.16,.1,.83),"beb5a0")
	for x in [-4.4,-1.6]:
		life.block(room,Vector3(x,1.7,1.6),Vector3(.1,1.35,.1),"314254")
	life.block(room,Vector3(-3,2.42,1.6),Vector3(3.12,.52,.18),"122c39")
	label97(room,Vector3(-3,2.42,1.71),"TICKETS   /   30 TK")
	var col:=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(3,1.1,.68)
	room.add_child(col)
	col.position=booth97+Vector3.UP*.55
	for j in 6:
		var y:float=(j+1)*.15
		life.block(room,Vector3(0,y*.5,-1.25-j*.5),Vector3(3.8,y,.5),"696f72")
		life.block(room,Vector3(0,y+.005,-1.04-j*.5),Vector3(3.8,.015,.07),"e9b645")
	life.block(room,Vector3(0,.45,-5.7),Vector3(3.8,.9,3.4),"808589")
	life.block(room,Vector3(0,2.33,-7.5),Vector3(4.6,2.95,.26),"b1b9bc")
	for s in [-1,1]:
		life.block(room,Vector3(s*.54,2.17,-7.32),Vector3(1.04,2.5,.12),"244e46")
		life.block(room,Vector3(s*.54,2.55,-7.24),Vector3(.83,1.04,.06),"162a39")
	local98.route_name=label97(room,Vector3(0,3.57,-7.2),"BOARD   /   "+(DB.PLACES[local98.destination()] if ticket97() else "METRO"))

func floor97(p:Vector3)->float:
	if indoor==5:return campus.ground()
	if indoor<0 and absf(p.x)<=7500 and absf(p.z)<=7500:return city.layout.surface(p)
	if indoor not in local98.stations or absf(p.x-ROOM.x)>1.9 or p.z> -1 or p.z< -7.4:return 0.
	return .15*clampf(floorf((-p.z-1.)*2.)+1.,1.,6.)

func ticket97()->bool:
	return inventory.get("fare97",-1)==indoor and indoor in local98.stations

func rail97()->String:
	var p:Vector3=player.position-ROOM
	if p.z>7.38:return "EXIT"
	if absf(p.x+3)<1.79 and p.z>1.78 and p.z<3.63:return "PAID" if ticket97() else "BUY"
	if absf(p.x)<1.85 and p.z< -4.4 and p.z> -7.4 and ticket97():return "BOARD"
	return "GUIDE"

func rail_hint97()->String:
	return "সিঁড়ি বেয়ে ট্রেনের দরজায় গিয়ে BOARD চাপো" if ticket97() else "বাঁ দিকের কাউন্টারে গিয়ে BUY চাপো • ৩০ টাকা"

func trial97():
	for i in 3:
		var unit:=Node3D.new()
		add_child(unit)
		unit.position=SPOTS[12]+[Vector3(-3,0,3),Vector3(0,0,4),Vector3(3,0,3)][i]
		targets97.append(unit)
		life.block(unit,Vector3.UP*.63,Vector3(.1,1.26,.1),"525961")
		for j in 3:
			var disk:=CylinderMesh.new()
			disk.top_radius=.46-j*.15
			disk.bottom_radius=disk.top_radius
			disk.height=.11+j*.025
			prop(unit,disk,Vector3.UP*1.34,Color("e29236" if j%2==0 else "202830")).rotation.x=PI/2
		label97(unit,Vector3.UP*2.13,"07  /  "+str(i+1)).billboard=BaseMaterial3D.BILLBOARD_ENABLED
	update_targets97()

func update_targets97():
	for i in targets97.size():
		targets97[i].visible=int(inventory.get("signal97",0))==i+1

func action97(fire:bool):
	if mode!="play" or cooldown97>0 or player.ride or player.hero.seated or player.hero.lying:return
	cooldown97=.36 if fire else .48
	player.hero.punch=.28
	if sound!=null:sound.play("pulse" if fire else "punch")
	if not fire:
		cases.hit()
		local98.defend()
	var origin:Vector3=player.position+Vector3.UP*1.34
	var dir:Vector3=-player.camera.global_basis.z
	var reach:=23. if fire else 1.85
	if fire:
		# Shoot toward whatever is under the crosshair (screen centre).
		var eye:Vector3=player.camera.global_position
		var far:Vector3=eye+dir*60.0
		var sight:=PhysicsRayQueryParameters3D.create(eye+dir*maxf(0.0,(origin-eye).dot(dir)),far,1,[player.get_rid()])
		var seen:=get_world_3d().direct_space_state.intersect_ray(sight)
		var aim_point:Vector3=seen.position if seen else far
		dir=aim_point-origin
	else:
		dir.y=0
	dir=dir.normalized() if dir.length_squared()>0.0001 else Vector3.FORWARD
	player.hero.rotation.y=atan2(-dir.x,-dir.z)
	var step97:=int(inventory.get("signal97",0))
	var hit:=false
	if indoor<0 and step97 in [1,2,3]:
		var delta:Vector3=targets97[step97-1].position+Vector3.UP*1.34-origin
		if delta.length()<=reach and (delta.length()<1.4 or dir.dot(delta.normalized())>.88):
			hit=true
			reach=delta.length()
			dir=delta.normalized()
			services11.store("signal97",step97+1)
			update_targets97()
			sound.play("goal")
			toast("Signal 07  •  "+str(step97)+"/3")
			save()
	if fire:
		var query:=PhysicsRayQueryParameters3D.create(origin,origin+dir*reach,1,[player.get_rid()])
		var wall:=get_world_3d().direct_space_state.intersect_ray(query)
		if wall:reach=origin.distance_to(wall.position)
		if is_instance_valid(flash97):
			flash97.queue_free()
			flash97=null
		flash97=life.block(self,origin+dir*reach*.5,Vector3(.028,.028,maxf(reach,.01)),local98.beams[inventory.get("light98",0)])
		if reach>.01:flash97.look_at(origin+dir*reach)
	if not hit and encounter_w.active:
		if not fire:
			var block:=PhysicsRayQueryParameters3D.create(origin,origin+dir*reach,1,[player.get_rid()])
			var obstacle:=get_world_3d().direct_space_state.intersect_ray(block)
			if obstacle:reach=origin.distance_to(obstacle.position)
		hit=bool(encounter_w.player_attack(fire,dir,player.position,reach).get("hit",false))
	if not hit and indoor<0:
		for unit in patrols:
			if unit.visible and unit.position.distance_to(player.position)<12:
				register_incident(6.)
				break

func clue97()->String:
	if indoor in local98.stations:return rail_hint97()
	match int(inventory.get("signal97",0)):
		1,2,3:return "SIGNAL 07   /   Sports Park   •   TARGET "+str(inventory.signal97)+" of 3"
		4:return "SIGNAL 07   /   Win football or cricket at Sports Park"
	return ""

func record_replay_clip(clip_id:String, title_text:String, kind:String="cinematic")->void:
	if services11==null or clip_id.is_empty():return
	var raw=services11.read_flag("replay_archive_v1",[])
	var arr:Array=raw if typeof(raw)==TYPE_ARRAY else []
	for row in arr:
		if typeof(row)==TYPE_DICTIONARY and str(row.get("id",""))==clip_id:
			return
	arr.append({"id":clip_id,"title":title_text,"kind":kind})
	services11.set_flag("replay_archive_v1",arr)

func watched_replays()->Array:
	if services11==null:return []
	var raw=services11.read_flag("replay_archive_v1",[])
	return raw if typeof(raw)==TYPE_ARRAY else []

func _exit_tree():
	if is_instance_valid(flash97):
		flash97.queue_free()
	flash97=null
	if civic_tv_v!=null:
		civic_tv_v._clear_fan_node()
	if film!=null:
		film.cleanup()
	if car_radio_v!=null:
		car_radio_v.cleanup()
