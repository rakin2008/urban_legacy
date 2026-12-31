extends Node
# Non-musical effects follow motor speed, steps and controls.
var speech:=AudioStreamPlayer.new()
var skid:=AudioStreamPlayer.new()
var fx_level:=2
var voice_level:=2
var voice_over:=false
var engine:=AudioStreamPlayer.new()
var effects:=AudioStreamPlayer.new()
var steps:=AudioStreamPlayer.new()
var ambience:=AudioStreamPlayer.new()
var rain:=AudioStreamPlayer.new()
var ringtone:=AudioStreamPlayer.new()
var notif:=AudioStreamPlayer.new()
var factory_amb:=AudioStreamPlayer.new()
var stadium_amb:=AudioStreamPlayer.new()
var bgm:=AudioStreamPlayer.new()
var bgm_active:=false
var factory_level:=0.0
var stadium_level:=0.0
var ringtone_active:=false
var ringtone_src:="builtin:funny_synth"
var notif_src:="builtin:funny_synth"
var notif_cooldown:=0.0
var clips:={}
var stride:=0.0
var sound_on:=true
var seed_source:=RandomNumberGenerator.new()

const CUSTOM_RINGTONE_PATHS:=[
	"res://assets/audio/custom/call_ringtone.ogg",
	"res://assets/audio/custom/call_ringtone.wav",
	"res://assets/audio/custom/call_ringtone.mp3",
]
const CUSTOM_NOTIF_PATHS:=[
	"res://assets/audio/custom/notif_funny.ogg",
	"res://assets/audio/custom/notif_funny.wav",
	"res://assets/audio/custom/notif_funny.mp3",
]
const CUSTOM_BGM_PATHS:=[
	"res://assets/audio/custom/lobby_bgm.ogg",
	"res://assets/audio/custom/lobby_bgm.mp3",
	"res://assets/audio/custom/lobby_bgm.wav",
]

func _load_custom_audio(paths:Array,loop_it:bool)->Dictionary:
	for path in paths:
		if ResourceLoader.exists(str(path)):
			var st=load(str(path))
			if st is AudioStream:
				if loop_it:
					if st is AudioStreamOggVorbis:
						st.loop=true
					elif st is AudioStreamMP3:
						st.loop=true
					elif st is AudioStreamWAV:
						st.loop_mode=AudioStreamWAV.LOOP_FORWARD
						st.loop_end=roundi(st.get_length()*st.mix_rate)
				return {"stream":st,"source":"custom:"+str(path)}
	return {}

func wave(kind:String,seconds:float,loop:bool)->AudioStreamWAV:
	var w:=AudioStreamWAV.new()
	w.format=AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate=22050
	var n:=roundi(seconds*22050)
	var arr:=PackedByteArray()
	arr.resize(n*2)
	var last:=0.0
	for i in n:
		var x:=i/22050.0
		var z:=x/seconds
		var sample:=0.0
		var noise:=seed_source.randf_range(-1,1)
		last=last*0.8+noise*0.2
		match kind:
			"engine":sample=(sin(TAU*52*x)*0.27+sin(TAU*104*x)*0.3+sin(TAU*156*x)*0.22+sin(TAU*261*x)*0.11+last*0.49)*(0.85+0.15*sin(TAU*16*x))
			"ring":sample=(sin(TAU*425*x)+sin(TAU*490*x))*.28*(1. if fmod(x,.38)<.24 else 0.)
			"ringtone_fun":
				# Playful upbeat comedic loop: bouncy cheeky melody + vibrato wobble + double-chirp break
				var notes:=[523.25,659.25,783.99,659.25,698.46,783.99,880.0,659.25,587.33,739.99,659.25,523.25]
				var step_len:=seconds/float(notes.size())
				var idx:=clampi(int(x/step_len),0,notes.size()-1)
				var lt:=fmod(x,step_len)/step_len
				var freq:float=float(notes[idx])
				var vib:=1.0+0.028*sin(TAU*11.0*x)
				var slide:=1.0+(0.14*(1.0-lt) if idx in [2,6,9] else 0.0)
				var env:=sin(PI*clampf(lt,0.0,1.0))*exp(-1.1*lt)
				if idx in [3,7,11] and lt>0.68:env*=0.0
				sample=(sin(TAU*freq*vib*slide*x)*0.56+sin(TAU*freq*2.0*x)*0.18)*env*0.82
			"notif_funny":
				# Snappy comic "boink-pop-ding!" notification chime
				if x<0.16:
					var u:=x/0.16
					var f:=340.0+620.0*u*u
					sample=sin(TAU*f*x)*sin(PI*u)*0.72
				elif x<0.24:
					sample=0.0
				else:
					var u2:=(x-0.24)/maxf(0.01,seconds-0.24)
					var f2:=1046.5 if u2<0.45 else 1318.5
					sample=(sin(TAU*f2*x)*0.58+sin(TAU*f2*2.0*x)*0.16)*exp(-5.0*u2)*0.82
			"horn":sample=(sin(TAU*386*x)+sin(TAU*492*x)+0.33*sin(TAU*772*x))*0.34
			"bike_horn":
				var on_tone:bool=(x<0.11 or (x>0.16 and x<0.29))
				sample=((sin(TAU*680*x)+0.4*sin(TAU*1020*x))*0.42) if on_tone else 0.0
			"pulse":
				# Crisp fictional arcade blaster pulse
				sample=(sin(TAU*(1320.0-1080.0*z)*x)*0.6+noise*0.25)*exp(-7.5*z)
			"punch":
				# Meaty non-graphic comic impact thump
				sample=(sin(TAU*(175.0-115.0*z)*x)*0.75+last*0.55)*exp(-10.5*z)
			"whistle":
				# Referee stadium pea-whistle with rapid warble
				var w_env:=sin(PI*clampf(z,0.0,1.0))
				sample=sin(TAU*(2720.0+95.0*sin(TAU*32.0*x))*x)*0.52*w_env
			"crowd_cheer":
				# Warm swelling stadium cheer roar
				var c_env:=pow(sin(PI*clampf(z,0.0,1.0)),0.7)
				sample=(last*0.95+noise*0.32)*(0.7+0.3*sin(TAU*4.2*x))*c_env*0.78
			"crowd_gasp":
				# Falling disappointed crowd "ohh!"
				var g_env:=exp(-2.1*z)*sin(PI*clampf(z,0.0,1.0))
				sample=(last*0.9+sin(TAU*(310.0-130.0*z)*x)*0.18)*g_env*0.75
			"crowd_shout":
				# Short lively street/market crowd buzz burst
				sample=(last*0.78+noise*0.35)*(0.5+0.5*absf(sin(TAU*6.5*x)))*sin(PI*clampf(z,0.0,1.0))*0.62
			"cricket_four":
				# Wooden bat crack + short rising cheer
				var crack:=(sin(TAU*980.0*x)+noise*0.65)*exp(-48.0*x) if x<0.12 else 0.0
				var roar:=last*0.85*clampf((x-0.06)*3.0,0.0,1.0)*exp(-1.5*maxf(0.0,x-0.2))
				sample=clampf(crack*0.8+roar*0.65,-1.0,1.0)
			"cricket_six":
				# Booming bat thwack + massive soaring stadium eruption
				var thwack:=(sin(TAU*820.0*x)*0.6+sin(TAU*190.0*x)*0.5+noise*0.7)*exp(-30.0*x) if x<0.15 else 0.0
				var surge:=(last*1.05+noise*0.38)*clampf((x-0.05)*2.5,0.0,1.0)*(0.75+0.25*sin(TAU*5.0*x))*exp(-0.9*maxf(0.0,x-0.4))
				sample=clampf(thwack*0.85+surge*0.75,-1.0,1.0)
			"cricket_out":
				# Wooden stump clatter + crowd gasp
				var stump:=(sin(TAU*1480.0*x)+sin(TAU*640.0*x)*0.6+noise*0.5)*exp(-34.0*fmod(x,0.07)) if x<0.22 else 0.0
				var gasp:=(last*0.95+sin(TAU*(290.0-110.0*z)*x)*0.16)*clampf((x-0.1)*4.0,0.0,1.0)*exp(-1.8*maxf(0.0,x-0.2))
				sample=clampf(stump*0.65+gasp*0.68,-1.0,1.0)
			"fanfare_win":
				# Uplifting victory chord progression (C-E-G-C)
				var freqs:=[523.25,659.25,783.99,1046.5]
				var fi:=clampi(int(z*4.0),0,3)
				var lf:=float(freqs[fi])
				sample=(sin(TAU*lf*x)*0.45+sin(TAU*lf*1.5*x)*0.15+sin(TAU*lf*2.0*x)*0.12)*exp(-1.8*fmod(z*4.0,1.0))*0.82
			"sad_horn":
				# Gentle descending losing cadence
				var sfreqs:=[392.0,349.23,311.13,261.63]
				var si:=clampi(int(z*4.0),0,3)
				var sf:=float(sfreqs[si])
				sample=(sin(TAU*sf*x)*0.48+sin(TAU*sf*0.5*x)*0.18)*exp(-1.2*fmod(z*4.0,1.0))*0.70
			"factory_hum":
				# Looping garment sewing-machine click-clack + rhythmic factory machinery hum
				var motor:=sin(TAU*60.0*x)*0.24+sin(TAU*120.0*x)*0.16+sin(TAU*180.0*x)*0.08
				var stitch:=pow(absf(sin(TAU*6.0*x)),14.0)*(noise*0.42+sin(TAU*1120.0*x)*0.22)
				sample=clampf(motor+stitch*0.58+last*0.18,-1.0,1.0)*0.65
			"stadium_roar":
				# Looping warm distant stadium crowd murmur
				sample=(last*0.85+noise*0.14)*(0.72+0.28*sin(TAU*0.85*x))*0.52
			"siren":
				# Alternating emergency ambulance / fire service two-tone siren
				var sf_s:float=920.0 if fmod(x,0.64)<0.32 else 660.0
				sample=(sin(TAU*sf_s*x)*0.55+sin(TAU*sf_s*2.0*x)*0.12)*0.78
			"water_spray":
				# Pressurized fire-hose spray whoosh
				sample=(noise*0.52+last*0.58)*sin(PI*clampf(z,0.0,1.0))*0.72
			"camera_shutter":
				# Crisp smartphone selfie camera click-snap
				sample=(noise*0.75+sin(TAU*2100.0*x)*0.35)*exp(-46.0*fmod(x,0.09)) if x<0.18 else 0.0
			"step":sample=(last*1.1+0.32*sin(384*x))*exp(-6*z)
			"rain":sample=noise*0.29+last*0.67
			"click":sample=sin(TAU*(1200-900*z)*x)*exp(-8*z)*0.75
			"crash":sample=(last*2.4+noise*.37+sin(408*x)*.43)*exp(-5.1*z)+(.21*sin(4331*x)+noise*.28)*exp(-24*absf(z-.27))
			"skid":sample=last*.8+sin(4523*x+4*sin(x*56))*noise*.21
			"bell":sample=exp(-3.47*z)*(.33*sin(5379*x)+.31*sin(7759*x)+.18*sin(12447*x))
			"door":sample=(last*.86+.47*sin((690-275*z)*x))*exp(-19*absf(z-.47))
			"cup":sample=exp(-13*absf(z-.23))*(.52*sin(9032*x)+.26*sin(11877*x))+exp(-12*absf(z-.66))*last*.62
			"tune":sample=(last+sin(2014*x)*.28)*pow(sin(26*x),8.)*exp(-1.5*z)
			"goal":sample=sin(TAU*(513+269*z)*x)*exp(-4*z)*0.72
			"lobby_bgm":
				# Warm cinematic urban lo-fi / South Asian lounge melody (4s seamless loop)
				var ch_roots:=[261.63,220.00,174.61,196.00]
				var lead_n:=[523.25,659.25,587.33,523.25,440.00,523.25,659.25,587.33]
				var ci:=clampi(int(x),0,3)
				var li:=clampi(int(x*2.0),0,7)
				var rf:=float(ch_roots[ci])
				var lf2:=float(lead_n[li])
				var pad_s:=(sin(TAU*rf*x)*0.30+sin(TAU*rf*1.25*x)*0.18+sin(TAU*rf*1.5*x)*0.15)*0.55
				var lt2:=fmod(x*2.0,1.0)
				var l_env:=sin(PI*clampf(lt2,0.0,1.0))*exp(-1.5*lt2)
				var lead_s:=(sin(TAU*lf2*x)*0.34+sin(TAU*lf2*2.0*x)*0.08)*l_env
				var beat_t:=fmod(x*2.0,1.0)
				var soft_kick:=sin(TAU*(105.0-65.0*beat_t)*x)*exp(-14.0*beat_t)*0.22
				sample=clampf(pad_s+lead_s+soft_kick,-1.0,1.0)*0.72
		if not loop:sample*=clampf(minf(x,seconds-x)*160,0,1)
		arr.encode_s16(i*2,int(clampf(sample,-1,1)*30000))
	w.data=arr
	if loop:
		w.loop_mode=AudioStreamWAV.LOOP_FORWARD
		w.loop_end=n
	return w

func _ready():
	seed_source.seed=728
	for node in [speech,skid,ambience,engine,effects,steps,rain,ringtone,notif,factory_amb,stadium_amb,bgm]:add_child(node)
	var street:AudioStreamWAV=preload("res://assets/fx/avenue.wav")
	street.loop_mode=AudioStreamWAV.LOOP_FORWARD
	street.loop_end=roundi(street.get_length()*street.mix_rate)
	ambience.stream=street
	ambience.volume_db=-3
	if DisplayServer.get_name()!="headless":ambience.play()
	engine.stream=wave("engine",1,true)
	rain.stream=wave("rain",1,true)
	rain.volume_db=-23
	factory_amb.stream=wave("factory_hum",2.0,true)
	factory_amb.volume_db=-60
	stadium_amb.stream=wave("stadium_roar",2.5,true)
	stadium_amb.volume_db=-60
	steps.stream=wave("step",0.145,false)
	steps.volume_db=-14
	clips={"horn":wave("horn",0.39,false),"bike_horn":wave("bike_horn",0.32,false),"goal":wave("goal",0.31,false),"click":wave("click",0.055,false)}
	for fx in ["crash","door","bell","cup","tune"]:clips[fx]=wave(fx,1.19 if fx=="bell" else .55,false)
	clips["pulse"]=wave("pulse",0.18,false)
	clips["punch"]=wave("punch",0.17,false)
	clips["whistle"]=wave("whistle",0.48,false)
	clips["crowd_cheer"]=wave("crowd_cheer",1.45,false)
	clips["crowd_gasp"]=wave("crowd_gasp",1.10,false)
	clips["crowd_shout"]=wave("crowd_shout",0.85,false)
	clips["cricket_four"]=wave("cricket_four",1.15,false)
	clips["cricket_six"]=wave("cricket_six",1.65,false)
	clips["cricket_out"]=wave("cricket_out",1.25,false)
	clips["fanfare_win"]=wave("fanfare_win",1.25,false)
	clips["sad_horn"]=wave("sad_horn",1.20,false)
	clips["siren"]=wave("siren",1.28,false)
	clips["water_spray"]=wave("water_spray",1.10,false)
	clips["camera_shutter"]=wave("camera_shutter",0.20,false)
	clips["factory_hum"]=factory_amb.stream
	clips["stadium_roar"]=stadium_amb.stream
	clips["step"]=steps.stream
	clips["ring"]=wave("ring",1.6,false)
	clips["ringtone_fun"]=wave("ringtone_fun",2.2,true)
	clips["notif_funny"]=wave("notif_funny",0.42,false)
	# Auto-load user's authorized custom ringtone / funny notification audio if present.
	var custom_ring:=_load_custom_audio(CUSTOM_RINGTONE_PATHS,true)
	if not custom_ring.is_empty():
		ringtone.stream=custom_ring.stream
		ringtone_src=str(custom_ring.source)
	else:
		ringtone.stream=clips["ringtone_fun"]
		ringtone_src="builtin:funny_synth"
	var custom_ntf:=_load_custom_audio(CUSTOM_NOTIF_PATHS,false)
	if not custom_ntf.is_empty():
		notif.stream=custom_ntf.stream
		notif_src=str(custom_ntf.source)
	else:
		notif.stream=clips["notif_funny"]
		notif_src="builtin:funny_synth"
	skid.stream=wave("skid",1,true)
	skid.volume_db=-21
	bgm.volume_db=-11.0
	effects.max_polyphony=5
	call_deferred("set_lobby_bgm",true)

func _ensure_lobby_bgm()->void:
	if bgm.stream!=null:return
	var custom_bgm:=_load_custom_audio(CUSTOM_BGM_PATHS,true)
	if not custom_bgm.is_empty():
		bgm.stream=custom_bgm.stream
		return
	# Fast 8kHz 2.0s seamless loop (~40ms even on mobile Helio G85 — never triggers Android ANR!)
	var w:=AudioStreamWAV.new()
	w.format=AudioStreamWAV.FORMAT_16_BITS
	var rate:=8000
	w.mix_rate=rate
	var seconds:=2.0
	var n:=int(seconds*rate)
	var arr:=PackedByteArray()
	arr.resize(n*2)
	var ch_roots:=[261.63,220.00,174.61,196.00]
	var lead_n:=[523.25,659.25,587.33,523.25,440.00,523.25,659.25,587.33]
	for i in n:
		var x:=float(i)/float(rate)
		var ci:=clampi(int(x*2.0),0,3)
		var li:=clampi(int(x*4.0),0,7)
		var rf:=float(ch_roots[ci])
		var lf2:=float(lead_n[li])
		var pad_s:=(sin(TAU*rf*x)*0.30+sin(TAU*rf*1.5*x)*0.16)*0.55
		var lt2:=fmod(x*4.0,1.0)
		var l_env:=sin(PI*clampf(lt2,0.0,1.0))*exp(-1.5*lt2)
		var lead_s:=(sin(TAU*lf2*x)*0.34+sin(TAU*lf2*2.0*x)*0.08)*l_env
		var soft_kick:=sin(TAU*(105.0-65.0*lt2)*x)*exp(-14.0*lt2)*0.22
		arr.encode_s16(i*2,int(clampf((pad_s+lead_s+soft_kick)*0.72,-1.0,1.0)*28000.0))
	w.data=arr
	w.loop_mode=AudioStreamWAV.LOOP_FORWARD
	w.loop_end=n
	clips["lobby_bgm"]=w
	bgm.stream=w

func ringtone_source()->String:
	return ringtone_src

func notif_source()->String:
	return notif_src

func start_ringtone():
	if fx_level==0 or not sound_on:
		ringtone_active=false
		return
	ringtone.volume_db=-5-(2-fx_level)*6
	ringtone_active=true
	if DisplayServer.get_name()!="headless" and not ringtone.playing:
		ringtone.play()

func stop_ringtone():
	ringtone_active=false
	if ringtone.playing:
		ringtone.stop()

func play_notif(force:bool=false):
	if fx_level==0 or not sound_on:return
	if not force and notif_cooldown>0.0:return
	notif_cooldown=1.2
	notif.volume_db=-7-(2-fx_level)*6
	if DisplayServer.get_name()!="headless":
		notif.play()

const VoiceCast:=preload("res://scripts/voice_cast_f.gd")

func _clean_bn_words(words:String)->String:
	return words.replace("ALIF","আলিফ").replace("HYPER","হাইপার").replace("Hyper","হাইপার").replace("RAN","র‍্যান").replace("HPX","এইচ পি এক্স").replace("Pixel","পিক্সেল").replace("Anchor","অ্যাঙ্কর").replace("Arch","আর্চ").replace("Tide","টাইড").replace("Apex","অ্যাপেক্স")

func _speak_with_profile(profile:Dictionary,words:String):
	if OS.has_feature("android") and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		var meta:Array=DisplayServer.tts_get_voices()
		var bn_meta:Array=[]
		for item in meta:
			if item is Dictionary and str(item.get("language","")).to_lower().begins_with("bn"):
				bn_meta.append(item)
		var voice_id:String=VoiceCast.pick_tts_voice_id(bn_meta,profile)
		if voice_id.is_empty():
			var fallback_ids:=DisplayServer.tts_get_voices_for_language("bn")
			if not fallback_ids.is_empty():
				voice_id=str(fallback_ids[posmod(int(profile.get("index",0)),fallback_ids.size())])
		if not voice_id.is_empty():
			var pitch:float=clampf(float(profile.get("pitch",1.0)),0.55,1.65)
			var rate:float=clampf(float(profile.get("rate",1.0)),0.70,1.45)
			var base_vol:int=91 if voice_level==2 else 55
			var vol:int=clampi(base_vol+int(profile.get("vol_offset",0)),35,100)
			DisplayServer.tts_speak(_clean_bn_words(words),voice_id,vol,pitch,rate,1,true)
			voice_over=true

func say_cast(char_id:String,clip_id:String,words:String):
	stop_talk()
	if voice_level<=0 or not sound_on:return
	var profile:Dictionary=VoiceCast.profile_for_id(char_id)
	var cid:String=str(profile.get("id","CORE_RAN"))
	if not clip_id.is_empty():
		var cast_path:="res://assets/lines/cast/"+cid+"/"+clip_id+".ogg"
		if ResourceLoader.exists(cast_path):
			var st = load(cast_path)
			if st is AudioStream:
				speech.stream=st
				speech.volume_db=1 if voice_level==2 else -7
				speech.play()
				return
		var legacy_path:="res://assets/lines/"+clip_id+".ogg"
		if ResourceLoader.exists(legacy_path):
			var st = load(legacy_path)
			if st is AudioStream:
				speech.stream=st
				speech.volume_db=1 if voice_level==2 else -7
				speech.play()
				return
	_speak_with_profile(profile,words)

func say(id:String,words:String,person:int=0):
	stop_talk()
	if voice_level<=0 or not sound_on:return
	var profile:Dictionary=VoiceCast.profile_for_index(person)
	var cid:String=str(profile.get("id","CORE_RAN"))
	if not id.is_empty():
		var cast_path:="res://assets/lines/cast/"+cid+"/"+id+".ogg"
		if ResourceLoader.exists(cast_path):
			var st = load(cast_path)
			if st is AudioStream:
				speech.stream=st
				speech.volume_db=1 if voice_level==2 else -7
				speech.play()
				return
		var path:="res://assets/lines/"+id+".ogg"
		if ResourceLoader.exists(path):
			var st = load(path)
			if st is AudioStream:
				speech.stream=st
				speech.volume_db=1 if voice_level==2 else -7
				speech.play()
				return
	_speak_with_profile(profile,words)

func say_narrator(clip_key:String,words:String,alt_female:bool=false):
	stop_talk()
	if voice_level<=0 or not sound_on:return
	var profile:Dictionary=VoiceCast.narrator_profile(alt_female)
	var nid:String=str(profile.get("id","NARRATOR_A"))
	if not clip_key.is_empty():
		var safe_k:=clip_key.replace(":","_").replace("/","_")
		var narr_path:="res://assets/lines/narrators/"+nid+"_"+safe_k+".ogg"
		if ResourceLoader.exists(narr_path):
			var st = load(narr_path)
			if st is AudioStream:
				speech.stream=st
				speech.volume_db=1 if voice_level==2 else -7
				speech.play()
				return
	var txt_out:=words if not words.is_empty() else VoiceCast.auto_narration_bn(clip_key)
	_speak_with_profile(profile,txt_out)
	if not voice_over:
		var base_narr:="res://assets/lines/narrators/"+nid+".ogg"
		if ResourceLoader.exists(base_narr):
			var st2 = load(base_narr)
			if st2 is AudioStream:
				speech.stream=st2
				speech.volume_db=0 if voice_level==2 else -8
				if DisplayServer.get_name()!="headless":
					speech.play()

func play_cinematic_voice(audio_path:String)->bool:
	stop_talk()
	if voice_level<=0 or not sound_on or audio_path.is_empty():return false
	if not ResourceLoader.exists(audio_path):return false
	var st = load(audio_path)
	if not (st is AudioStream):return false
	speech.stream=st
	speech.volume_db=2 if voice_level==2 else -6
	if DisplayServer.get_name()!="headless":
		speech.play()
	return true

func say_npc(role_hint:String,words:String,seed_int:int=0):
	stop_talk()
	if voice_level<=0 or not sound_on or words.is_empty():return
	var profile:Dictionary=VoiceCast.npc_profile(role_hint,seed_int)
	var nid:String=str(profile.get("id","npc_commuter_m"))
	var npc_path:="res://assets/lines/npc/"+nid+".ogg"
	if ResourceLoader.exists(npc_path) and seed_int==-1:
		var st = load(npc_path)
		if st is AudioStream:
			speech.stream=st
			speech.volume_db=0 if voice_level==2 else -8
			speech.play()
			return
	_speak_with_profile(profile,words)

func play_stadium_event(event_kind:String,commentary:String=""):
	var ev:=event_kind.to_lower()
	match ev:
		"four":
			play("cricket_four")
			say_narrator("st_four",commentary if not commentary.is_empty() else "দুর্দান্ত চার! বল সীমানা পেরিয়ে গেল!",false)
		"six":
			play("cricket_six")
			say_narrator("st_six",commentary if not commentary.is_empty() else "বিশাল ছক্কা! গ্যালারিতে তুমুল উল্লাস!",false)
		"out","wicket":
			play("cricket_out")
			say_narrator("st_out",commentary if not commentary.is_empty() else "আউট! স্টাম্প উড়ে গেল, গ্যালারিতে গর্জন!",true)
		"goal":
			play("whistle")
			play("crowd_cheer")
			say_narrator("st_goal",commentary if not commentary.is_empty() else "গোল! স্টেডিয়াম জুড়ে অবিশ্বাস্য উল্লাস!",false)
		"save":
			play("crowd_shout")
			say_narrator("st_save",commentary if not commentary.is_empty() else "অসাধারণ সেভ গোলকিপারের!",true)
		"win":
			play("fanfare_win")
			play("crowd_cheer")
			say_narrator("st_win",commentary if not commentary.is_empty() else "অভিনন্দন! দারুণ জয়! সবাই খুশি মনে বের হচ্ছে!",false)
		"lose":
			play("sad_horn")
			play("crowd_gasp")
			say_narrator("st_lose",commentary if not commentary.is_empty() else "কঠিন হার... সবাই মন খারাপ করে বের হচ্ছে।",true)
		"draw":
			play("whistle")
			play("crowd_shout")
			say_narrator("st_draw",commentary if not commentary.is_empty() else "ম্যাচ ড্র! দুই দলকেই দর্শকদের করতালি!",true)
		"kickoff":
			play("whistle")
			play("crowd_cheer")
			say_narrator("st_kickoff",commentary if not commentary.is_empty() else "ম্যাচ শুরু হলো! গ্যালারি ভর্তি দর্শক!",false)

func set_ambient_zone(factory_lvl:float,stadium_lvl:float):
	factory_level=clampf(factory_lvl,0.0,1.0)
	stadium_level=clampf(stadium_lvl,0.0,1.0)

func stop_talk():
	speech.stop()
	if voice_over:
		DisplayServer.tts_stop()
		voice_over=false

func set_lobby_bgm(active:bool):
	bgm_active=active
	if not is_instance_valid(bgm):return
	if active and sound_on and fx_level>0 and DisplayServer.get_name()!="headless":
		_ensure_lobby_bgm()
		if not bgm.playing and bgm.stream!=null:
			bgm.play()
	else:
		if bgm.playing:
			bgm.stop()

func finish_audio():
	stop_talk()
	stop_ringtone()
	bgm_active=false
	for node in [speech,skid,ambience,engine,effects,steps,rain,ringtone,notif,factory_amb,stadium_amb,bgm]:
		if is_instance_valid(node):
			node.stop()
			node.stream=null
	clips.clear()

func _exit_tree():
	finish_audio()
	
func stop_motors():
	engine.stop()
	rain.stop()
	skid.stop()
	factory_amb.stop()
	stadium_amb.stop()

func play(key:String):
	if not clips.has(key) or fx_level==0:return
	effects.stream=clips[key]
	effects.pitch_scale=1
	if key=="horn" and get_parent().player.ride:
		var car=get_parent().player.ride
		if car.motor==0:effects.stream=clips["bell"]
		elif car.bike:effects.stream=clips["bike_horn"]
		else:effects.pitch_scale=clampf(car.motor,.61,1.43)
	effects.volume_db=(-17 if key=="click" else (-6 if key in ["crash","cricket_six","fanfare_win"] else (-9 if key in ["pulse","punch","cricket_four","cricket_out","whistle","crowd_cheer"] else -11)))-(2-fx_level)*7
	effects.play()

func _process(dt):
	notif_cooldown=maxf(0.0,notif_cooldown-dt)
	var duck:float=9.0 if (speech.playing or ringtone_active) else 0.0
	var fx_atten:float=float([72,8,0][fx_level])
	ambience.volume_db=(-20 if get_parent().indoor>=0 or speech.playing or ringtone_active or bgm_active else -7)-fx_atten
	if is_instance_valid(bgm):
		bgm.volume_db=(-11.0-duck-fx_atten)
		if bgm_active and fx_level>0 and sound_on and DisplayServer.get_name()!="headless":
			if not bgm.playing and bgm.stream!=null:bgm.play()
		elif bgm.playing:
			bgm.stop()
	if fx_level>0 and sound_on and DisplayServer.get_name()!="headless":
		if factory_level>0.02:
			if not factory_amb.playing:factory_amb.play()
			factory_amb.volume_db=lerpf(-36.0,-10.0,factory_level)-duck-fx_atten
		elif factory_amb.playing:
			factory_amb.stop()
		if stadium_level>0.02:
			if not stadium_amb.playing:stadium_amb.play()
			stadium_amb.volume_db=lerpf(-38.0,-9.0,stadium_level)-duck-fx_atten
		elif stadium_amb.playing:
			stadium_amb.stop()

func update(player,dt:float,raining:bool,driving:bool):
	if fx_level==0:
		stop_motors()
		stop_ringtone()
		return
	var loud:float=-7 if fx_level==1 else 0
	if raining!=rain.playing:rain.playing=raining
	rain.volume_db=-23+loud
	var motor:bool=driving and player.ride.motor>0. and player.ride.hp>0
	if motor!=engine.playing:engine.playing=motor
	var slide:bool=driving and player.ride.drift>4
	if slide!=skid.playing:skid.playing=slide
	if motor:
		engine.pitch_scale=player.ride.motor*(.89+fmod(absf(player.ride.speed)*.125,1.17))
		engine.volume_db=-23+clampf(absf(player.ride.speed)*.7,0,9)+loud
	elif not driving and player.position.y<.01:
		stride+=player.velocity.length()*dt
		if stride>(1.57 if player.sprint else 1.04):
			stride=0
			steps.volume_db=-16+loud
			steps.pitch_scale=seed_source.randf_range(.87,1.1)
			steps.play()

func volume(enabled:bool):
	sound_on=enabled
	if not enabled:
		stop_talk()
		stop_ringtone()
		if is_instance_valid(bgm) and bgm.playing:bgm.stop()
	elif bgm_active:
		set_lobby_bgm(true)
	AudioServer.set_bus_mute(0,not enabled)
