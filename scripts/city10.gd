extends RefCounted
const PAINT=["Factory","Oxide red","Ocean blue","Forest","Pearl","Graphite"]
const RGB=["ffffff","a22c22","226396","267054","dad7c9","393c47"]
const STOCK=[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23]
const ARMOR_TIERS:={
	"vest_light":{"name":"Light Vest (+50)","price":180,"armor":50},
	"vest_heavy":{"name":"Tactical Vest (+100)","price":360,"armor":100},
}
const COLLEGE_FEE=2500
const HOSTEL_FEE=5000
const HOSTEL_PERIOD=30
const SUBJECTS=["Science","Literature","Computing"]
const FLOOR_TASKS=["","Return dining trays","Deliver study notes","Return a notebook","Check room supplies","Sort library books","Water roof plants"]
const FLOORS=["Reception","Dining hall","Study lounge","Residence A","Residence B","Library","Roof garden"]
var g
var page:="home"
var slot:=0
var prop_idx:=0
var empire_idx:=0
var rel_idx:=0
var cand_idx:=0
var offer_pct_idx:=2 # 0=80%, 1=85%, 2=90%, 3=95%, 4=100%
var rvb_ch_idx:=0
var rvb_m_idx:=0
var side_idx:=0
var social_preset_idx:=0
var stadium_idx:=0
var ticket_tier_idx:=0
var support_side_idx:=0
var club_sport_idx:=0
var club_idx:=0
var drill_idx:=0
var reel_idx:=0
var reel_comment_idx:=0
var star_idx:=0
var vid_paused:=false
var note:=""
var preview
var angle:=0.
var segment:=0
var _note_tex_cache:Dictionary={}
var track_pool:=[]
var last:=Vector3(9999,0,0)
var prop
var gear:=""
func carry(item:String):
	if is_instance_valid(prop):prop.queue_free()
	prop=null
	gear=item
	if item=="":return
	var wrist=g.player.hero.rig.wrist
	prop=Node3D.new()
	wrist.add_child(prop)
	if item=="ball":
		var m:=SphereMesh.new()
		m.radius=.121
		m.height=.242
		g.prop(prop,m,Vector3(0,-.16,-.07),Color("e5e5dd"))
		for j in 10:
			var n:=Vector3(cos(j*2.4),j*.2-.9,sin(j*2.4)).normalized()
			var patch:=CylinderMesh.new()
			patch.radial_segments=5
			patch.height=.012
			patch.top_radius=.034
			patch.bottom_radius=.038
			var tile=g.prop(prop,patch,Vector3(0,-.16,-.07)+n*.116,Color("19252b"))
			tile.quaternion=Quaternion(Vector3.UP,n)
	else:
		var grip:=CylinderMesh.new()
		grip.top_radius=.017
		grip.bottom_radius=.019
		grip.height=.28
		g.prop(prop,grip,Vector3(0,-.075,0),Color("264750"))
		g.life.block(prop,Vector3(0,-.49,0),Vector3(.11,.56,.047),"c2925a")
		for k in 3:g.life.block(prop,Vector3(0,-.32-k*.038,-.024),Vector3(.107,.025,.004),"254458")
		prop.rotation.x=.38
func init(game):
	g=game
func val(k:String,default_value=0):
	return g.services11.read_flag(k,default_value)
func put(k:String,v):
	g.services11.set_flag(k,v)
func college_due()->int:
	return int(val("college_due",0))
func refresh_college_due():
	if college_due()<=0:
		put("college_due",int(g.life.state.day)+30)
func college_status()->String:
	var due:=college_due()
	if due<=0:return "COLLEGE / FEE SETUP"
	var days_left:=due-int(g.life.state.day)
	return "COLLEGE / OVERDUE" if days_left<0 else ("COLLEGE / DUE TODAY" if days_left==0 else "COLLEGE / "+str(days_left)+"D")
func fees_day_changed():
	refresh_college_due()
	refresh_hostel_due()
	var day:int=g.life.state.day
	var messages:Array[String]=[]
	if val("hostel") and day in [hostel_due()-3,hostel_due()]:messages.append("Hostel 5000 TK")
	if day in [college_due()-3,college_due()]:messages.append("College 2500 TK")
	if not messages.is_empty():g.toast("Fees: "+" / ".join(messages))
func college_day_changed():
	refresh_college_due()
	if int(g.life.state.day) in [college_due()-3,college_due()]:
		g.toast("College fee: 2500 TK at office")
func pay_college():
	if not g.campus.near_office():
		note="Go to the college office.";return
	if not pay(COLLEGE_FEE):return
	var day:int=g.life.state.day
	var due:=maxi(day,college_due())+30 if bool(val("college_paid",false)) else day+30
	put("college_paid",true)
	put("college_due",due)
	var receipts:Array=val("college_history",[])
	receipts.append({"day":day,"amount":COLLEGE_FEE,"due":due})
	if receipts.size()>24:receipts.pop_front()
	put("college_history",receipts)
	g.toast("College receipt: 2500 TK / due day "+str(due))
	leave()
func hostel_due()->int:
	return int(val("hostel_due",0))
func refresh_hostel_due():
	if val("hostel") and hostel_due()<=0:
		put("hostel_due",int(g.life.state.day)+HOSTEL_PERIOD)
func hostel_status()->String:
	if not val("hostel"):return ""
	var due:=hostel_due()
	if due<=0:return "HOSTEL / FEE SETUP AT RECEPTION"
	var left:=due-int(g.life.state.day)
	return "HOSTEL / FEE OVERDUE" if left<0 else ("HOSTEL / FEE DUE TODAY" if left==0 else "HOSTEL / FEE IN "+str(left)+"D")
func hostel_day_changed():
	refresh_hostel_due()
	if val("hostel") and int(g.life.state.day) in [hostel_due()-3,hostel_due()]:
		g.toast("Hostel fee: 5000 TK at reception")
func start_floor_task():
	var i:int=g.campus.current
	var key:="floor_done_"+str(g.player.identity)+"_"+str(i)
	if g.indoor!=5 or i<1 or not g.campus.near_activity() or not val("hostel"):return
	if int(val(key))==int(g.life.state.day):note="Already completed today.";return
	var active:Dictionary=val("floor_task_"+str(g.player.identity),{})
	if int(active.get("day",0))==int(g.life.state.day):
		note="Finish your current task first.";return
	put("floor_task_"+str(g.player.identity),{"floor":i,"day":int(g.life.state.day),"person":g.player.identity})
	g.toast(FLOOR_TASKS[i]+" • go to the activity point")
	leave()
func task_ready()->bool:
	if g.indoor!=5 or not g.campus.near_task():return false
	var a:Dictionary=val("floor_task_"+str(g.player.identity),{})
	return int(a.get("floor",-1))==g.campus.current and int(a.get("day",0))==int(g.life.state.day) and int(a.get("person",-1))==g.player.identity
func finish_floor_task():
	if not task_ready() or g.mode!="play":return
	g.life.begin_floor_activity(g.campus.current)
func complete_floor_activity():
	if not task_ready():return
	var i:int=g.campus.current
	var key:="floor_done_"+str(g.player.identity)+"_"+str(i)
	if int(val(key))==int(g.life.state.day):return
	put(key,int(g.life.state.day))
	put("floor_task_"+str(g.player.identity),{})
	var earned:=140 if g.character_f.boosted("teamwork") else 120
	g.services11.earn(earned)
	g.character_f.finish_activity("teamwork","floor_%d_%d"%[i,g.life.state.day],25)
	g.toast(FLOOR_TASKS[i]+" done • +"+str(earned)+" TK")
	g.save()
func locked()->bool:
	return int(val("until"))>int(g.life.state.day)
func available()->int:
	if not locked():return 0
	return 1 if val("inmate")==0 else 0
func days()->int:return maxi(0,int(val("until"))-int(g.life.state.day))
func card()->String:
	return g.CP.NAMES[int(val("inmate"))]+"   /   "+str(days())+" DAYS LEFT"
func pay(price:int)->bool:
	if not g.services11.spend(price):
		note="পর্যাপ্ত টাকা নেই। JOBS থেকে আয় করো।"
		return false
	return true
func owned(id:int)->bool:
	if g!=null and g.assets_lm!=null and g.assets_lm.owns_vehicle(id):return true
	return bool(val("own"+str(id),id in [0,1]))
func buy_armor(tier_id:String="vest_light",at_shop:bool=true)->bool:
	if g==null or g.services11==null or not at_shop or not ARMOR_TIERS.has(tier_id):return false
	var spec:Dictionary=ARMOR_TIERS[tier_id]
	var cur:int=clampi(int(val("player_armor",0)),0,100)
	var target:int=clampi(int(spec.get("armor",50)),0,100)
	if cur>=target:
		note="আর্মার ইতিমধ্যেই পূর্ণ।"
		return false
	if not pay(int(spec.get("price",180))):return false
	put("player_armor",target)
	note=str(spec.get("name","Armor"))+" সজ্জিত!"
	return true
func equip_armor(amount:int)->bool:
	if g==null or g.services11==null or amount<=0:return false
	put("player_armor",clampi(amount,0,100))
	return true
func pickup_armor(amount:int=25)->int:
	if g==null or g.services11==null or amount<=0:return 0
	var next_v:int=clampi(int(val("player_armor",0))+amount,0,100)
	put("player_armor",next_v)
	return next_v
func paint(car):
	var tint:int=val("color"+str(car.slot))
	car.finish.set_shader_parameter("respray",Color(RGB[tint]))
	car.finish.set_shader_parameter("custom_coat",tint>0)
	car.tuned=bool(val("tune"+str(car.slot)))
func stop_preview():
	if is_instance_valid(preview):
		preview.queue_free()
		preview=null
		g.player.camera.current=true
func show_car():
	stop_preview()
	preview=Node3D.new()
	g.add_child(preview)
	preview.position=Vector3(13200,100,0)
	var car=g.city.model(preview,g.Fleet.STOCK[slot][1])
	car.material_override=g.city.coat.duplicate()
	var tint:int=val("color"+str(slot))
	car.material_override.set_shader_parameter("respray",Color(RGB[tint]))
	car.material_override.set_shader_parameter("custom_coat",tint>0)
	g.life.block(preview,Vector3(0,-.14,0),Vector3(80,.25,80),"202833")
	var sun:=OmniLight3D.new()
	preview.add_child(sun)
	sun.position=Vector3(1,4,1)
	sun.omni_range=11.
	sun.light_energy=3.
	var cam:=Camera3D.new()
	preview.add_child(cam)
	cam.current=true
	cam.fov=48
	cam.position=Vector3(1,2.46,clampf(float(g.Fleet.STOCK[slot][3])*1.58,4.6,17.))
	cam.look_at(preview.position+Vector3.UP*.77)
	angle=.61
	car.rotation.y=angle
func open(p:String="home"):
	stop_preview()
	page=p
	note=""
	if p=="hostel":refresh_hostel_due()
	if p=="office":refresh_college_due()
	g.switch("city10")
	if p in ["cars","garage"]:
		slot=g.picked if p=="garage" or g.picked in STOCK else 0
		show_car()
func leave():
	stop_preview()
	if g.film!=null:
		var vk:=str(g.film.video_key)
		for pfx in ["sports:","fb_world:","smatch:","wmatch:","clubcin:","fstar:","fsocial:","civic:"]:
			if vk.begins_with(pfx):
				g.film.stop_video()
				break
	vid_paused=false
	if g.hud!=null and g.hud.get("lobby_ui_v")!=null and bool(g.hud.lobby_ui_v.return_to_title):
		g.hud.lobby_ui_v.return_to_title=false
		g.switch("title")
	else:
		g.switch("play")
	g.save()
func back():
	if page in ["custody","court","ward"]:return
	if g.hud!=null and g.hud.get("lobby_ui_v")!=null and bool(g.hud.lobby_ui_v.return_to_title):
		leave();return
	if page=="home":leave()
	else:open()
func arrest():
	g.civic_case=true
	g.incidents=0
	put("detained",true)
	g.travel(18)
	g.enter(18)
	open("custody")
	g.save()
func checkin():
	g.travel(17)
	g.enter(17)
	g.player.health=maxf(g.player.health,1.)
	put("sick",true)
	open("ward")
	g.save()
func sentence():
	if locked():return
	put("inmate",g.player.identity)
	put("until",g.life.state.day+7)
	put("detained",false)
	g.civic_case=false
	g.set_player_identity(available())
	g.travel(5)
	g.toast(card())
	g.save()
func visit_floor(i:int):
	if g.indoor!=5:
		note="হোস্টেলে গিয়ে লিফট ব্যবহার করো।"
		return
	if i==g.campus.current:return
	if not g.campus.near_panel():
		note="লিফটের পাশে গিয়ে USE চাপো।"
		return
	if g.campus.request(i):leave()
func activity():
	var i:int=g.campus.current
	if g.indoor!=5 or not g.campus.near_activity():note="এই তলার সার্ভিসের পাশে যাও।";return
	match i:
		1:
			if not pay(20):return
			g.life.state.food=100
			g.player.hero.eat=2.
		2,5:
			g.life.command("study")
			if g.mode!="scene94":note=g.life.tip
			return
		3,4:g.life.sleep_in()
		6:g.player.stamina=100.
		_:note="লিফট থেকে তলা বেছে নাও।";return
	leave()
func command(k:String):
	if k=="close":back();return
	if not k.begins_with("u_"):return
	var a:=k.substr(2)
	if a in ["cars","garage","flat","hostel","friends","pack","library","bank","jewellery","notes","properties","social","reels","stars","salon","armor","lb_store","empire","supply","relations","staff","missions","sports","stadiums","clubs","events","services","tv","influencers"]:
		if a in ["social","reels"] and g.social_feed_v!=null:
			g.social_feed_v.seed_ambient_feed()
			g.social_feed_v.seed_football_reels()
		open(a);return
	match a:
		"rvb_ch_next":
			var chs:Array=g.red_vs_blue_w.chapters()
			if not chs.is_empty():
				rvb_ch_idx=(rvb_ch_idx+1)%chs.size()
				rvb_m_idx=0
				note=""
		"rvb_m_prev","rvb_m_next":
			var chs:Array=g.red_vs_blue_w.chapters()
			if not chs.is_empty():
				var ms:Array=chs[rvb_ch_idx % chs.size()].get("missions",[])
				if not ms.is_empty():
					rvb_m_idx=posmod(rvb_m_idx+(1 if a=="rvb_m_next" else -1),ms.size())
					note=""
		"rvb_start":
			var chs:Array=g.red_vs_blue_w.chapters()
			var started:=false
			if not chs.is_empty():
				var ms:Array=chs[rvb_ch_idx % chs.size()].get("missions",[])
				if not ms.is_empty():
					var m:Dictionary=ms[rvb_m_idx % ms.size()]
					var sr:Dictionary=g.start_rvb_mission(str(m.id))
					if bool(sr.get("ok",false)):
						note="Started "+str(m.title_bn)
						started=true
			if not started:
				var cur_m:Dictionary=g.red_vs_blue_w.current_main_mission() if g.red_vs_blue_w.has_method("current_main_mission") else {}
				if not cur_m.is_empty():
					var sr2:Dictionary=g.start_rvb_mission(str(cur_m.id))
					if bool(sr2.get("ok",false)):
						note="Started "+str(cur_m.get("title_bn",cur_m.id))
						started=true
			if started:
				leave();return
			note="আগে বর্তমান অধ্যায়ের মিশন শেষ করো!"
		"rvb_complete":
			var cr:Dictionary=g.complete_active_rvb_mission()
			note=("Completed! +%d TK / +%d LB"%[int(cr.get("tk_awarded",0)),int(cr.get("lb_awarded",0))]) if bool(cr.get("ok",false)) else "No active mission"
		"rvb_intro":
			if g.film!=null and g.film.play_scenic_clip("rvb_opening_intro","Red vs Blue — Opening Intro"):
				leave();return
			note="Opening intro unavailable."
		"rvb_m1_intro":
			if g.film!=null and g.film.play_scenic_clip("rvb_mission1_intro","Mission 1 — শেষ আড্ডার ঝড়"):
				leave();return
			note="Mission 1 intro unavailable."
		"side_next":
			var sm_all:Array=g.red_vs_blue_w.side_missions()
			if not sm_all.is_empty():
				side_idx=(side_idx+1)%sm_all.size()
				note=""
		"side_start":
			var sm_all:Array=g.red_vs_blue_w.side_missions()
			if not sm_all.is_empty():
				var sm:Dictionary=sm_all[side_idx % sm_all.size()]
				var sr:Dictionary=g.start_side_mission(str(sm.id))
				if bool(sr.get("ok",false)):leave();return
				note="Side mission unavailable."
		"stu_esports_start":
			var lg=g.esports_league
			if lg.teams.is_empty():
				lg.register_team("Blue Squad")
				lg.register_team("HPX Stars")
				lg.register_team("Glass Crown")
				lg.register_team("Red Arch")
			if not lg.closed:
				lg.start_league()
				note="Esports league started (%d fixtures)!"%lg.fixtures.size()
			else:
				var played:=false
				for fi in lg.fixtures.size():
					if not bool(lg.fixtures[fi].done):
						lg.record_result(fi,12,8)
						note="Fixture %d done: Blue/Home 12–8!"%(fi+1)
						played=true
						break
				if not played:note="League complete! Top: "+str(lg.ranking()[0])
		"stu_runner":
			g.arcade_runner.start(int(g.life.state.day)*17+1)
			note="Arcade Runner started! (3 lanes, 60s)"
		"stu_runner_left":
			g.arcade_runner.move_lane(-1)
			note="Runner lane: %d/3"%(g.arcade_runner.lane+1)
		"stu_runner_right":
			g.arcade_runner.move_lane(1)
			note="Runner lane: %d/3"%(g.arcade_runner.lane+1)
		"stu_cricket":
			if g.cricket_match.totals.is_empty() or g.cricket_match.finished:
				g.cricket_match.start(2,0)
				note="Cricket started! 2 overs per side."
			else:
				g.cricket_match.delivery(4,"legal")
				note="FOUR! Score: %d/%d (%s)"%[int(g.cricket_match.totals[g.cricket_match.batting].runs),int(g.cricket_match.totals[g.cricket_match.batting].wickets),g.cricket_match.over_label(g.cricket_match.batting)]
		"stu_football":
			if g.football_match.phase in ["idle","finished"]:
				g.football_match.start(60.0)
				note="Football kickoff! 60s halves."
			elif g.football_match.phase=="half_time":
				g.football_match.resume_second_half()
				note="Second half started!"
			else:
				g.football_match.goal(0,"ui_goal_%d"%Time.get_ticks_msec())
				note="GOAL! Score %d – %d"%[int(g.football_match.score[0]),int(g.football_match.score[1])]
		"st_switch":
			stadium_idx=(stadium_idx+1)%2
			support_side_idx=0
			g.stadium_sports_t.leave_spectator()
			if g.film!=null:g.film.stop_video()
			note=""
		"st_support":
			var sid:String=["sbn_cricket","dhaka_national_football"][stadium_idx%2]
			var fx:Dictionary=g.stadium_sports_t.schedule_for_day(sid,int(g.life.state.day))
			if g.stadium_sports_t.is_bangladesh_match(fx):
				support_side_idx=0
				note="বাংলাদেশের ম্যাচ — আমরা Bangladesh XI সমর্থন করছি!"
			else:
				support_side_idx=(support_side_idx+1)%2
				var sname:String=str(fx.get("home" if support_side_idx==0 else "away","Team"))
				note="সমর্থিত দল নির্বাচিত: "+sname
		"st_walk":
			var sid:String=["sbn_cricket","dhaka_national_football"][stadium_idx%2]
			if g.enter_stadium_ground(sid):leave();return
		"st_tier":
			ticket_tier_idx=(ticket_tier_idx+1)%3
			note=""
		"st_buy":
			var sid:String=["sbn_cricket","dhaka_national_football"][stadium_idx%2]
			var tid:String=["gallery","club_house","vip_box"][ticket_tier_idx%3]
			var tres:Dictionary=g.stadium_sports_t.buy_ticket(sid,tid,int(g.life.state.day))
			note=("টিকিট কেনা সম্পন্ন! (%s)"%tid.to_upper()) if bool(tres.get("ok",false)) else ("Failed: "+str(tres.get("reason","")))
		"st_watch":
			var sid:String=["sbn_cricket","dhaka_national_football"][stadium_idx%2]
			var sys=g.stadium_sports_t
			if not sys.spectator.is_empty() and bool(sys.spectator.get("active",false)) and str(sys.spectator.get("stadium_id",""))==sid and not bool(sys.spectator.get("finished",false)):
				var step_n:int=2 if sid=="sbn_cricket" else 15
				var tk_res:Dictionary=sys.tick_spectator(step_n)
				note=str(tk_res.get("spectator",{}).get("commentary",""))
				var ev_s:String=str(tk_res.get("sound_event",""))
				if not ev_s.is_empty() and g.sound!=null:
					g.sound.play_stadium_event(ev_s,note)
				var ex_slot:String=str(tk_res.get("exit_clip_slot",""))
				var cslot:String=str(tk_res.get("clip_slot",""))
				if not ex_slot.is_empty() and g.film!=null:
					g.film.play_sports_clip(ex_slot,note,int(g.life.state.day))
				elif not cslot.is_empty() and g.film!=null:
					g.film.play_sports_clip(cslot,note,int(tk_res.get("spectator",{}).get("progress",0)))
			else:
				var sup_s:String="home" if support_side_idx==0 else "away"
				var er:Dictionary=sys.enter_watch_match(sid,int(g.life.state.day),sup_s)
				if bool(er.get("ok",false)):
					note=str(er.get("spectator",{}).get("commentary",""))
					if g.sound!=null:g.sound.play_stadium_event("kickoff",note)
					var islot:String=str(er.get("clip_slot",""))
					if not islot.is_empty() and g.film!=null:
						if islot.begins_with("wmatch:"):
							var sp_d:Dictionary=er.get("spectator",{})
							if not g.film.play_world_match_clip(str(sp_d.get("venue_alias","")),str(sp_d.get("home_code","")),str(sp_d.get("away_code","")),note):
								g.toast(note)
						elif islot.begins_with("smatch:"):
							var sp_d:Dictionary=er.get("spectator",{})
							if not g.film.play_stadium_match_clip(str(sp_d.get("venue_alias","")),str(sp_d.get("sport","")),str(sp_d.get("away_code","")),note):
								g.toast(note)
						elif islot.begins_with("fb_world:"):
							g.film.play_world_fb_clip(islot.substr(9),note)
						else:
							g.film.play_sports_clip(islot,note,int(g.life.state.day))
				else:
					note="আগে ম্যাচের টিকিট কেনো!"
		"reel_prev","reel_next":
			var rls:Array=g.social_feed_v.legacy_reels()
			if not rls.is_empty():
				reel_idx=posmod(reel_idx+(1 if a=="reel_next" else -1),rls.size())
			if g.film!=null:g.film.stop_video()
			vid_paused=false
			note=""
		"reel_watch":
			var rls:Array=g.social_feed_v.legacy_reels()
			if not rls.is_empty():
				var rl:Dictionary=rls[reel_idx%rls.size()]
				vid_paused=false
				var ok_v:bool=(g.film!=null and g.film.play_social_reel_clip(str(rl.key),str(rl.caption)))
				if g.sound!=null and (g.film==null or not g.film.video_muted):
					var cat_l:String=str(rl.get("category","")).to_lower()
					if cat_l.contains("goal"):
						g.sound.play("whistle")
						g.sound.play("crowd_cheer")
					else:
						g.sound.play("crowd_shout")
					var bn_cap:String=str(rl.get("player","স্টার"))+" — "+str(rl.get("caption","অসাধারণ ফুটবল মুহূর্ত!"))
					g.sound.say_narrator("fsocial:"+str(rl.key),bn_cap,true)
				note="Legacy Reel চলছে! (8s)" if ok_v else "রিল রেডি: "+str(rl.caption)
		"reel_mute":
			if g.film!=null:
				var m:bool=g.film.toggle_video_mute()
				note="সাউন্ড বন্ধ (Muted)" if m else "সাউন্ড চালু (Unmuted)"
		"reel_pause":
			vid_paused=not vid_paused
			if g.film!=null:g.film.set_video_paused(vid_paused)
			note="ভিডিও পজ করা হয়েছে" if vid_paused else "ভিডিও আবার চলছে"
		"reel_like":
			var rls:Array=g.social_feed_v.legacy_reels()
			if not rls.is_empty():
				var rl:Dictionary=rls[reel_idx%rls.size()]
				var liked:bool=g.social_feed_v.toggle_reel_like(str(rl.post_id))
				note="লাইক করা হয়েছে! ♥" if liked else "লাইক সরানো হয়েছে"
		"reel_save":
			var rls:Array=g.social_feed_v.legacy_reels()
			if not rls.is_empty():
				var rl:Dictionary=rls[reel_idx%rls.size()]
				var sv:bool=g.social_feed_v.toggle_reel_save(str(rl.post_id))
				note="রিল সেভ করা হয়েছে! ★" if sv else "সেভ থেকে সরানো হয়েছে"
		"reel_follow":
			var rls:Array=g.social_feed_v.legacy_reels()
			if not rls.is_empty():
				var rl:Dictionary=rls[reel_idx%rls.size()]
				var aid:String=str(rl.get("author_id","legacy_sports"))
				var fl:bool=g.social_feed_v.toggle_follow_npc(aid)
				note="ফলো করা হলো: "+aid if fl else "আনফলো করা হলো: "+aid
		"reel_comment":
			var rls:Array=g.social_feed_v.legacy_reels()
			if not rls.is_empty():
				var rl:Dictionary=rls[reel_idx%rls.size()]
				var presets_c:=["কী অসাধারণ গোল!", "দারুণ স্কিল ও ড্রিবল!", "অবিশ্বাস্য ডিফেন্স!", "সেরা ফুটবল মোমেন্ট!"]
				g.social_feed_v.add_reel_comment(str(rl.post_id),"RAN",str(presets_c[reel_comment_idx%presets_c.size()]))
				reel_comment_idx=(reel_comment_idx+1)%presets_c.size()
				note="কমেন্ট পোস্ট হয়েছে!"
		"reel_share":
			var rls:Array=g.social_feed_v.legacy_reels()
			if not rls.is_empty():
				var rl:Dictionary=rls[reel_idx%rls.size()]
				var cnt:int=g.social_feed_v.share_reel(str(rl.post_id))
				note="ইন-গেম শেয়ার সম্পন্ন! (%d)"%cnt
		"star_prev","star_next":
			var sts_arr:Array=g.social_feed_v.football_stars_catalog()
			if not sts_arr.is_empty():
				star_idx=posmod(star_idx+(1 if a=="star_next" else -1),sts_arr.size())
			if g.film!=null:g.film.stop_video()
			vid_paused=false
			note=""
		"star_watch":
			var sts_arr:Array=g.social_feed_v.football_stars_catalog()
			if not sts_arr.is_empty():
				var st_row:Dictionary=sts_arr[star_idx%sts_arr.size()]
				vid_paused=false
				var ok_s:bool=(g.film!=null and g.film.play_football_star_clip(str(st_row.key),str(st_row.player)+" • "+str(st_row.action)))
				if g.sound!=null and (g.film==null or not g.film.video_muted):
					g.sound.play("crowd_cheer")
					var s_line:String="%s! অসাধারণ %s!"%[str(st_row.player),str(st_row.action).replace("_"," ")]
					g.sound.say_narrator("fstar:"+str(st_row.key),s_line,false)
				note=("Playing: %s (%s)"%[str(st_row.player),str(st_row.action)]) if ok_s else "Clip unavailable"
		"st_visit":
			var sid:String=["sbn_cricket","dhaka_national_football"][stadium_idx%2]
			if g.film!=null:g.film.stop_video()
			if g.visit_stadium(sid):leave();return
		"cl_sport":
			club_sport_idx=(club_sport_idx+1)%2
			club_idx=0
			drill_idx=0
			note=""
		"cl_next":
			var sp:String=["cricket","football"][club_sport_idx%2]
			var cl_list:Array=g.stadium_sports_t.clubs_for_sport(sp)
			if cl_list.size()>0:
				club_idx=(club_idx+1)%cl_list.size()
			note=""
		"cl_join":
			var sp:String=["cricket","football"][club_sport_idx%2]
			var cl_list:Array=g.stadium_sports_t.clubs_for_sport(sp)
			if cl_list.size()>0:
				var cid:String=str(cl_list[club_idx%cl_list.size()].id)
				var jr:Dictionary=g.stadium_sports_t.join_club(sp,cid,int(g.life.state.day))
				if bool(jr.get("ok",false)):
					note="ক্লাবে ভর্তি সম্পন্ন!"
					if g.film!=null:g.film.play_sports_clip(str(jr.get("clip_slot","")),note,club_idx)
				else:
					note="Failed: "+str(jr.get("reason",""))
		"cl_drill_next":
			var sp:String=["cricket","football"][club_sport_idx%2]
			var dr_list:Array=g.stadium_sports_t.DRILLS[sp]
			drill_idx=(drill_idx+1)%dr_list.size()
			note=""
		"cl_train":
			var sp:String=["cricket","football"][club_sport_idx%2]
			var dr_list:Array=g.stadium_sports_t.DRILLS[sp]
			var dr:Dictionary=dr_list[drill_idx%dr_list.size()]
			var tr:Dictionary=g.stadium_sports_t.train(sp,str(dr.id),int(g.life.state.day))
			if bool(tr.get("ok",false)):
				var promo:String=str(tr.get("promotion",""))
				note=("প্রোমোশন: %s! (OVR %d)"%[promo,int(tr.overall)]) if not promo.is_empty() else ("ট্রেনিং সম্পন্ন! %s -> %d (OVR %d)"%[str(tr.stat).to_upper(),int(tr.new_stat),int(tr.overall)])
				if g.film!=null:
					if not g.film.play_club_cinematic(sp,"practice",note):
						g.film.play_sports_clip(str(tr.get("clip_slot","")),note,drill_idx)
			else:
				note="Failed: "+str(tr.get("reason",""))
		"cl_match":
			var sp:String=["cricket","football"][club_sport_idx%2]
			var mr:Dictionary=g.stadium_sports_t.play_club_match(sp,int(g.life.state.day))
			if bool(mr.get("ok",false)):
				var tag:String="জয়!" if bool(mr.won) else "ভালো লড়াই!"
				var callup:String=" • জাতীয় দলে ডাক!!" if str(mr.get("promotion",""))=="NATIONAL_SQUAD" else ""
				note="%s %s (+%d TK)%s"%[tag,str(mr.performance),int(mr.reward_tk),callup]
				if g.film!=null:
					if str(mr.get("promotion",""))=="NATIONAL_SQUAD":
						g.film.play_sports_clip("national_team_callup",note,int(g.life.state.day))
					elif not g.film.play_club_cinematic(sp,"match",note):
						g.film.play_sports_clip(str(mr.get("clip_slot","")),note,int(g.life.state.day))
			else:
				note="আগে একটি ক্লাবে ভর্তি হও!"
		"cl_national":
			var sp:String=["cricket","football"][club_sport_idx%2]
			var nr:Dictionary=g.stadium_sports_t.play_national_match(sp,int(g.life.state.day))
			if bool(nr.get("ok",false)):
				note="%s ম্যাচ ফি +%d TK (Caps: %d)"%["জাতীয় দলের জয়!" if bool(nr.won) else "দারুণ ম্যাচ!",int(nr.fee_tk),int(nr.caps)]
				if g.film!=null:g.film.play_sports_clip(str(nr.get("clip_slot","")),note,int(nr.caps))
			else:
				note="ক্লাবে ভালো পারফর্ম করে জাতীয় দলে জায়গা করে নাও!"
		"hr_prev","hr_next":
			var cc:int=g.hr_payroll_m.CANDIDATES.size()
			if cc>0:
				cand_idx=posmod(cand_idx+(1 if a=="hr_next" else -1),cc)
				note=""
		"hr_pct":
			offer_pct_idx=(offer_pct_idx+1)%5
			var pct:int=[80,85,90,95,100][offer_pct_idx]
			note="Salary offer set to %d%% of asking."%pct
		"hr_hire":
			var c:Dictionary=g.hr_payroll_m.CANDIDATES[cand_idx % g.hr_payroll_m.CANDIDATES.size()]
			var ev:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var pct:int=[80,85,90,95,100][offer_pct_idx]
			var offer_sal:int=ceili(float(c.asking)*float(pct)/100.0)
			var hr_res:Dictionary=g.hr_payroll_m.negotiate_and_hire(str(c.id),str(ev.id),offer_sal,int(g.life.state.day))
			if bool(hr_res.get("ok",false)):
				note="Hired %s (%s) @ TK %d/mo!"%[str(c.name),str(c.role),offer_sal]
			elif str(hr_res.get("reason",""))=="offer_too_low":
				note="Too low! Counter: TK %d/mo"%int(hr_res.get("counter_salary",c.asking))
			else:
				note=str(hr_res.get("reason","Buy selected venue first"))
		"hr_fire":
			var c:Dictionary=g.hr_payroll_m.CANDIDATES[cand_idx % g.hr_payroll_m.CANDIDATES.size()]
			var dr:Dictionary=g.hr_payroll_m.dismiss_employee(str(c.id))
			note=("Released: "+str(dr.get("name",""))) if bool(dr.get("ok",false)) else "Candidate is not hired."
		"hr_pay_cash":
			var pc:Dictionary=g.hr_payroll_m.pay_payroll_cash(int(g.life.state.day),true)
			note=("Paid TK %d cash at office (+8 morale)!"%int(pc.get("amount",0))) if bool(pc.get("ok",false)) else str(pc.get("reason","Cannot pay cash"))
		"hr_pay_bank":
			var pb:Dictionary=g.hr_payroll_m.pay_payroll_bank(int(g.life.state.day),true)
			note=("Paid TK %d via mobile bank (+4 morale)!"%int(pb.get("amount",0))) if bool(pb.get("ok",false)) else str(pb.get("reason","Check bank balance"))
		"hr_blueprint":
			var ev:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var pct:int=[80,85,90,95,100][offer_pct_idx]
			var br:Dictionary=g.hr_payroll_m.hire_blueprint_team(str(ev.id),pct)
			if bool(br.get("ok",false)):
				note="Hired +%d team (Total %d @ %s)!"%[int(br.get("added",0)),int(br.get("venue_headcount",0)),str(ev.name).left(14)]
			elif str(br.get("reason",""))=="offer_too_low":
				note="Offer too low (min 82% for full team)."
			else:
				note=str(br.get("reason","Buy selected venue first"))
		"hr_add_staff":
			var ev:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var pct:int=[80,85,90,95,100][offer_pct_idx]
			var ar:Dictionary=g.hr_payroll_m.hire_bulk_role(str(ev.id),"staff",5,pct)
			note=("Added +5 staff (Total %d)!"%g.hr_payroll_m.headcount_for_venue(str(ev.id))) if bool(ar.get("ok",false)) else str(ar.get("reason","Buy venue & offer >=82%"))
		"emp_prev","emp_next":
			var vc:int=g.commerce_empire_m.venue_count()
			if vc>0:
				empire_idx=posmod(empire_idx+(1 if a=="emp_next" else -1),vc)
				note=""
		"emp_buy":
			var v:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var r:Dictionary=g.commerce_empire_m.buy_venue(str(v.id),int(g.life.state.day))
			note=("Purchased: "+str(v.name)) if bool(r.get("ok",false)) else str(r.get("reason","Cannot buy"))
		"emp_upg":
			var v:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var r:Dictionary=g.commerce_empire_m.upgrade_venue(str(v.id))
			note=("Upgraded Lv %d!"%int(r.get("new_level",1))) if bool(r.get("ok",false)) else str(r.get("reason","Cannot upgrade"))
		"emp_collect":
			var v:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var r:Dictionary=g.commerce_empire_m.collect_revenue(str(v.id),int(g.life.state.day))
			note=("Collected +TK %d!"%int(r.get("payout",0))) if bool(r.get("ok",false)) else str(r.get("reason","Wait 1 day"))
		"sup_dispatch":
			var sr:Dictionary=g.commerce_empire_m.dispatch_weekly_supply(int(g.life.state.day),false)
			note="Shipped %d crates • +TK %d"%[int(sr.get("crates_shipped",0)),int(sr.get("wholesale_tk",0))]
		"rel_prev","rel_next":
			var nc:int=g.npc_relationship_s.NPCS.size()
			if nc>0:
				rel_idx=posmod(rel_idx+(1 if a=="rel_next" else -1),nc)
				note=""
		"rel_chat":
			var n:Dictionary=g.npc_relationship_s.NPCS[rel_idx % g.npc_relationship_s.NPCS.size()]
			var rr:Dictionary=g.npc_relationship_s.chat(str(n.id),int(g.life.state.day))
			note="%s • Aff %d • %s"%[str(n.name),int(rr.get("affinity",0)),str(rr.get("stage",""))]
		"rel_gift":
			var n:Dictionary=g.npc_relationship_s.NPCS[rel_idx % g.npc_relationship_s.NPCS.size()]
			var rr:Dictionary=g.npc_relationship_s.give_gift(str(n.id),str(n.fav_gift),int(g.life.state.day))
			note=("Gift loved! Aff %d"%int(rr.get("affinity",0))) if bool(rr.get("ok",false)) else str(rr.get("reason","Cannot gift"))
		"rel_date":
			var n:Dictionary=g.npc_relationship_s.NPCS[rel_idx % g.npc_relationship_s.NPCS.size()]
			var rr:Dictionary=g.npc_relationship_s.go_on_date(str(n.id),str(n.fav_venue),int(g.life.state.day))
			note=("Great outing! Aff %d"%int(rr.get("affinity",0))) if bool(rr.get("ok",false)) else str(rr.get("reason","Build friendship first"))
		"rel_ride":
			var n:Dictionary=g.npc_relationship_s.NPCS[rel_idx % g.npc_relationship_s.NPCS.size()]
			if g.npc_relationship_s.riding_npc_id==str(n.id):
				var fr:Dictionary=g.npc_relationship_s.finish_car_ride("City Tour",int(g.life.state.day))
				note="Ride ended (+%d Aff, %.1f km)"%[int(fr.get("affinity_gain",0)),float(fr.get("distance_km",0.0))]
			else:
				var sr:Dictionary=g.npc_relationship_s.start_car_ride(str(n.id),g.player.ride!=null)
				note=str(sr.get("line","Drive started!")) if bool(sr.get("ok",false)) else str(sr.get("reason","Get in a vehicle first"))
		"rel_date_ask":
			var n:Dictionary=g.npc_relationship_s.NPCS[rel_idx % g.npc_relationship_s.NPCS.size()]
			var cur_s:String=g.npc_relationship_s.stage_for(str(n.id))
			var tgt:String="PARTNER" if cur_s=="DATING" else "DATING"
			var pr:Dictionary=g.npc_relationship_s.propose_relationship(str(n.id),tgt)
			note=("Now "+tgt+"!") if bool(pr.get("ok",false)) else str(pr.get("reason","Need more bond"))
		"rel_break":
			var n:Dictionary=g.npc_relationship_s.NPCS[rel_idx % g.npc_relationship_s.NPCS.size()]
			var er:Dictionary=g.npc_relationship_s.end_relationship(str(n.id))
			note="Status updated: "+str(er.get("stage","FRIEND"))
		"test_drive":
			if g.assets_lm!=null and g.assets_lm.start_test_drive(slot,true,90.0):
				note="Test-drive started: "+str(g.Fleet.STOCK[slot][0])+" (90s)"
		"armor_light":
			buy_armor("vest_light",true)
		"armor_heavy":
			buy_armor("vest_heavy",true)
		"armor_kit":
			var nv:=pickup_armor(25)
			note="Field armor kit used • Armor: %d%%"%nv
		"ev_new_year":
			var ny_res:Dictionary=g.events_login_v.claim_new_year()
			note="🎉 +50,000 TK & +500 LB Claimed!" if bool(ny_res.get("ok",false)) else "ইতিমধ্যেই নেওয়া হয়ে গেছে!"
		"ev_daily":
			var dl_res:Dictionary=g.events_login_v.claim_daily()
			if bool(dl_res.get("ok",false)):
				var rw:Dictionary=dl_res.get("reward",{})
				note="Day %d [%s] Claimed! +%d TK"%[int(rw.get("day",1)),str(rw.get("tier","COMMON")),int(rw.get("tk",0))]
			else:
				note="আজকের ডেইলি রিওয়ার্ড নেওয়া হয়ে গেছে। কাল আবার এসো!"
		"heal_buy_med":
			var bm:Dictionary=g.events_login_v.buy_item("medicine",1)
			note=("Medicine কেনা হয়েছে (×%d)"%int(bm.get("qty",0))) if bool(bm.get("ok",false)) else "পর্যাপ্ত টাকা নেই (TK 120 লাগবে)।"
		"heal_buy_vac":
			var bv:Dictionary=g.events_login_v.buy_item("vaccine",1)
			note=("Vaccine কেনা হয়েছে (×%d)"%int(bv.get("qty",0))) if bool(bv.get("ok",false)) else "পর্যাপ্ত টাকা নেই (TK 320 লাগবে)।"
		"heal_use_med":
			var um:Dictionary=g.events_login_v.use_item("medicine",g.player)
			note=("HP: %d%%"%roundi(float(um.get("hp",g.player.health)))) if bool(um.get("ok",false)) else str(um.get("reason",""))
		"heal_use_vac":
			var uv:Dictionary=g.events_login_v.use_item("vaccine",g.player)
			note=("HP %d%% • Armor %d%%"%[roundi(float(uv.get("hp",g.player.health))),roundi(float(uv.get("armor",0)))]) if bool(uv.get("ok",false)) else str(uv.get("reason",""))
		"svc_amb":
			var ar:Dictionary=g.civic_tv_v.dispatch_ambulance("Mirpur Main Road")
			note=str(ar.get("summary_bn","Ambulance dispatched!"))
		"svc_fire":
			var fr:Dictionary=g.civic_tv_v.dispatch_fire_service("Madhabdi Market")
			note=str(fr.get("summary_bn","Fire Service dispatched!"))
		"svc_waste":
			var wr:Dictionary=g.civic_tv_v.run_waste_collection(int(g.life.state.day))
			note="ময়লা সংগ্রহ সম্পন্ন! (+%d TK, +%d LB)"%[int(wr.get("bonus_tk",0)),int(wr.get("bonus_lb",0))]
		"emp_watch":
			var ev_w:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var wo:Dictionary=g.civic_tv_v.watch_factory_ops(str(ev_w.type),str(ev_w.name))
			note=str(wo.get("line",""))
		"tv_report":
			var tr:Dictionary=g.civic_tv_v.generate_random_tv_report()
			note="[TV -> FB/IG] "+str(tr.get("headline_bn",""))
		"tv_intro":
			if g.film!=null:g.film.play_civic_clip("tv_breaking_news_intro","লেগ্যাসি টিভি — শহরের তাজা খবর!")
			note="LEGACY TV LIVE"
		"inf_next":
			reel_comment_idx+=1
			note=""
		"inf_sohan_vlog":
			var sv_r:Dictionary=g.civic_tv_v.trigger_sohan_vlog()
			note="🔥 সোহান (হাইপার)-এর ভ্লগ: "+str(sv_r.get("spot",{}).get("loc",""))
		"inf_npc_post":
			var nc_r:Dictionary=g.civic_tv_v.trigger_npc_creator_post()
			var cr_d:Dictionary=nc_r.get("creator",{})
			note="%s (%s) -> Idol: %s"%[str(cr_d.get("name","")),str(cr_d.get("platform","")),str(cr_d.get("idol",""))]
		"inf_fan_spawn":
			var fs:Dictionary=g.civic_tv_v.spawn_fan_request()
			note=str(fs.get("prompt_bn",""))
		"inf_fan_fulfill":
			var ff:Dictionary=g.civic_tv_v.fulfill_fan_request()
			note="সেলফি/অটোগ্রাফ সম্পন্ন! ফ্যান সংখ্যা বাড়ল।" if bool(ff.get("ok",false)) else "এখন কোনো ফ্যান রিকোয়েস্ট নেই।"
		"storm_start":
			if g.weather_recovery_q!=null:
				g.weather_recovery_q.start_storm()
				note="Storm active! Complete recovery mission."
		"storm_recover":
			if g.weather_recovery_q!=null:
				var mid:="rec_d"+str(g.life.state.day)
				note="Recovery complete (+350 TK, +5 LB)!" if g.weather_recovery_q.complete_recovery_mission(mid) else "No active storm or already claimed today."
		"salon_crop","salon_fade","salon_classic","salon_medium","salon_slick","salon_long":
			var sid:=a.substr(6)
			note="Applied hairstyle: "+sid if g.salon_j.apply_style(g.player.identity,sid,true) else "Insufficient TAKA for haircut."
		"lb_legacy_jacket","lb_legacy_armor_pack","lb_legacy_garage_kit","lb_legacy_tour_pass":
			var lbid:=a.substr(3)
			note="Unlocked LB exclusive: "+lbid if g.economy_j.buy_lb_exclusive(lbid) else "Already owned or need more LB."
		"prop_prev","prop_next":
			var hkeys:Array=g.assets_lm.HOMES.keys()
			if not hkeys.is_empty():
				prop_idx=posmod(prop_idx+(1 if a=="prop_next" else -1),hkeys.size())
				note=""
		"prop_view":
			var hkeys:Array=g.assets_lm.HOMES.keys()
			var hid:=str(hkeys[prop_idx % hkeys.size()])
			g.assets_lm.mark_home_viewed(hid)
			note="Viewed: "+str(g.assets_lm.HOMES[hid].name)
		"prop_bargain":
			var hkeys:Array=g.assets_lm.HOMES.keys()
			var hid:=str(hkeys[prop_idx % hkeys.size()])
			note="Bargained 10% off!" if g.assets_lm.negotiate_home(hid,90,true) else "Cannot bargain right now."
		"prop_buy":
			var hkeys:Array=g.assets_lm.HOMES.keys()
			var hid:=str(hkeys[prop_idx % hkeys.size()])
			note="Purchased home!" if g.assets_lm.buy_home(hid,true) else "View first & check wallet."
		"prop_upg":
			var hkeys:Array=g.assets_lm.HOMES.keys()
			var hid:=str(hkeys[prop_idx % hkeys.size()])
			note="Home upgraded (Lv %d/3)!"%g.assets_lm.home_upgrade_level(hid) if g.assets_lm.upgrade_home(hid,true) else "Buy home first or max level."
		"biz_cafe","biz_bookshop","biz_garden_shop","biz_esports_lounge":
			var bid:=a.substr(4)
			if g.assets_lm.owns_asset("business",bid):
				note="Collected 7-day capped income." if g.assets_lm.collect_business_income(bid,int(g.life.state.day),true) else "Income not ready yet (wait 1 day)."
			else:
				note="Purchased business: "+bid if g.assets_lm.buy_business(bid,true,int(g.life.state.day)) else "Insufficient TAKA."
		"view_studio","view_flat","view_village_home","view_townhouse","view_hill_villa","view_coast_resort":
			var hid:=a.substr(5)
			g.assets_lm.mark_home_viewed(hid)
			note="Viewed property: "+hid+" (ready to buy)."
		"buy_studio","buy_flat","buy_village_home","buy_townhouse","buy_hill_villa","buy_coast_resort":
			var hid:=a.substr(4)
			note="Bought home: "+hid if g.assets_lm.buy_home(hid,true) else "View first & check wallet."
		"sohan_preset":
			var presets:Array=g.social_feed_v.ANIM_PRESETS
			social_preset_idx=(social_preset_idx+1)%presets.size()
			note="Preset: "+str(presets[social_preset_idx])
		"sohan_frame":
			var presets:Array=g.social_feed_v.ANIM_PRESETS
			var pr:=str(presets[social_preset_idx % presets.size()])
			g.social_feed_v.start_framing(pr)
			note="Sohan framing ready ("+pr+")."
		"sohan_rec":
			note="Recording Sohan video..." if g.social_feed_v.start_recording() else "Tap FRAME first."
		"sohan_post":
			var presets:Array=g.social_feed_v.ANIM_PRESETS
			var pr:=str(presets[social_preset_idx % presets.size()])
			var p:Dictionary=g.social_feed_v.finish_and_post("Mirpur reel • "+pr+" • Sohan")
			note="Video posted to feed!" if not p.is_empty() else "Start RECORD first."
		"social_like":
			var lst:Array=g.social_feed_v.posts()
			if not lst.is_empty():
				g.social_feed_v.like_post(str(lst.back().id))
				note="Liked latest post."
		"social_share":
			var lst:Array=g.social_feed_v.posts()
			if not lst.is_empty():
				g.social_feed_v.share_post(str(lst.back().id))
				note="Shared latest post."
		"social_vote0","social_vote1","social_vote2":
			var vi:=int(a.right(1))
			note="Poll vote saved!" if g.social_feed_v.vote_poll("poll_weekend_tour",vi) else "Vote failed."
		"dep500","dep2000":
			var amt:=500 if a=="dep500" else 2000
			note="Deposited TK %d."%amt if g.economy_j.deposit(amt,true) else "Insufficient wallet TAKA."
		"wit500","wit2000":
			var amt:=500 if a=="wit500" else 2000
			note="Withdrew TK %d."%amt if g.economy_j.withdraw(amt,true) else "Insufficient bank balance."
		"buy_gold_ring","buy_gold_chain","buy_diamond_pendant","buy_legacy_watch","buy_legacy_emblem":
			var id:=a.substr(4)
			var spec:Dictionary=g.economy_j.VALUABLES[id]
			note=("Purchased "+str(spec.name)) if g.economy_j.buy_valuable(id,true) else "Insufficient funds."
		"sell_gold_ring","sell_gold_chain","sell_diamond_pendant","sell_legacy_watch":
			var id:=a.substr(5)
			var spec:Dictionary=g.economy_j.VALUABLES[id]
			note=("Sold "+str(spec.name)+" (+TK %d)"%int(spec.resell)) if g.economy_j.sell_valuable(id,true) else "None owned to sell."
		"base":
			if g.indoor>=0 or g.player.ride:note="বাইরে হেঁটে এসে বেছে নাও।";return
			leave()
			g.trip.open(g)
			if g.mode=="journey99":g.trip.start(4)
		"next","prev":
			slot=STOCK[posmod(STOCK.find(slot)+(1 if a=="next" else -1),STOCK.size())]
			note=""
			show_car()
		"buy":
			if not owned(slot):
				if not pay(price()):return
				put("own"+str(slot),true)
			stop_preview()
			g.select_car(slot)
		"fix":
			if g.vehicles.is_empty():return
			if g.vehicles[0].hp>=100:note="গাড়ি ঠিক আছে।";return
			if not pay(35 if g.character_f.boosted("repair") else 45):return
			g.vehicles[0].repair()
			g.character_f.finish_counted("repair","workshop",20)
			note="মেরামত শেষ।"
		"paint","tune":
			if not owned(slot):note="শোরুম থেকে আগে কিনে নাও।";return
			if a=="paint":
				if not pay(25):return
				put("color"+str(slot),(int(val("color"+str(slot)))+1)%PAINT.size())
			else:
				if val("tune"+str(slot)):return
				if not pay(100):return
				put("tune"+str(slot),true)
			for car in g.vehicles:paint(car)
			show_car()
		"deed":
			if not val("flat"):
				if not pay(300):return
				put("flat",true)
			g.travel(6)
			g.enter(6)
		"sleep":
			if val("flat"):
				g.travel(6);g.enter(6);g.life.sleep_in()
		"rent":
			if g.indoor!=5 or g.campus.current!=0 or g.player.position.distance_to(g.ROOM+Vector3(-5,0,-4.2))>3.2:
				note="হোস্টেলের রিসেপশনে আসো।";return
			if not pay(HOSTEL_FEE):return
			var day:int=g.life.state.day
			var due:=maxi(hostel_due(),day)+HOSTEL_PERIOD
			put("hostel",true)
			put("hostel_due",due)
			put("hostel_receipt",day)
			var receipts:Array=val("hostel_history",[])
			receipts.append({"day":day,"amount":HOSTEL_FEE,"due":due})
			if receipts.size()>24:receipts.pop_front()
			put("hostel_history",receipts)
			g.toast("Receipt: 5000 TK / next due day "+str(due))
			put("floor",0)
			leave()
		"college_pay":pay_college()
		"activity":activity()
		"attend":
			g.life.attend_class()
			if g.mode!="scene94":note=g.life.tip
		"floor_task":start_floor_task()
		"task_cancel":
			var task:Dictionary=val("floor_task_"+str(g.player.identity),{})
			if int(task.get("person",-1))==g.player.identity:
				put("floor_task_"+str(g.player.identity),{});g.save();note="Task cancelled."
		"subject0","subject1","subject2":
			var idx:=int(a.right(1))
			g.life.start_subject(SUBJECTS[idx])
			if g.mode!="scene94":note=g.life.tip
		"switch":
			if locked():note="বন্ধু জেলে আছে। মুক্তির পর বদলাতে পারবে।";return
			g.set_player_identity(1 if g.player.identity==0 else 0)
			g.save()
			leave()
		"hear":
			g.travel(19)
			g.enter(19)
			open("court")
		"bail":
			if not pay(160):return
			put("detained",false)
			g.civic_case=false
			g.travel(19)
		"serve":sentence()
		"pass":
			if not locked():return
			g.life.sleep_in()
			if not locked():note="মেয়াদ শেষ। বন্ধুটি এখন মুক্ত।"
		"clinic":
			if g.player.health>=100.:note="এখন চিকিৎসা লাগবে না।";return
			checkin()
		"care":
			g.services11.charge_up_to(35)
			g.life.advance(4.)
			g.player.health=100.
			g.player.stamina=100.
			put("sick",false)
			g.travel(17)
		"bat","ball","empty":
			if a!="empty" and not g.inventory.has(a):note="সিটি মলের দোকান থেকে আগে কিনে নাও।";return
			carry("" if a=="empty" else a)
			leave()
		"snack":
			if not pay(15):return
			put("snacks",int(val("snacks"))+1)
		"eat":
			if val("snacks")<1:return
			put("snacks",int(val("snacks"))-1)
			g.life.state.food=mini(100,g.life.state.food+26)
			g.player.hero.eat=2.8
			leave()
		_:
			if a.begins_with("lift"):visit_floor(int(a.substr(4)))
	g.save()
func price()->int:return 110+slot*14
func tick(dt:float):
	if is_instance_valid(prop):
		prop.visible=g.mode=="play" and not g.player.ride and not g.player.hero.swimming and g.player.hero.eat<=0 and g.player.hero.punch<=0
		g.player.hero.carrying10=prop.visible
	if g.mode=="city10":
		if is_instance_valid(preview):
			angle+=dt*.46
			preview.get_child(0).rotation.y=angle
		return
	if g.mode!="play":return
	debris(dt)
	if not g.story and locked() and g.player.identity==val("inmate"):g.set_player_identity(available())
	if g.story or g.jobs.active() or g.cases.active():return
	if val("sick"):checkin();return
	if val("detained") or (g.civic_case and g.indoor<0 and g.closest()==18):arrest();return
	if g.player.ride:
		var car=g.player.ride
		if absf(car.speed)>5 and (g.hud.down("hand") or car.drift>4.) and last.distance_to(car.position)>.48:
			last=car.position
			for s in [-1.,1.]:
				var m
				if track_pool.size()<56:
					m=g.life.block(g,Vector3.ZERO,Vector3(.12,.009,.75),"262626")
					track_pool.append(m)
				else:
					m=track_pool[segment]
					segment=(segment+1)%56
				m.position=car.position+car.basis*Vector3(s*(.08 if car.bike else .76),.036,.65)
				m.rotation.y=car.rotation.y
func draw(h):
	var x:float=h.C.x
	var y:float=h.C.y
	var w:float=h.W
	var ht:float=h.H
	var money:="DAY %02d     /     TK %d     /     LB %d     /     %s"%[g.life.state.day,g.coins,g.economy_j.lb_balance(),g.CP.NAMES[g.player.identity]]
	if page in ["cars","garage"]:
		h.panel(28,24,w-56,102,h.NIGHT)
		h.txt("SHOWROOM" if page=="cars" else "WORKSHOP",56,58,31,h.SUN,h.ITALIC)
		h.txt(money,57,95,19,h.PAPER)
		h.txt(g.Fleet.STOCK[slot][0]+"   (%d/%d)"%[STOCK.find(slot)+1,STOCK.size()],x,60,30,h.PAPER,h.ITALIC,1)
		h.txt(PAINT[int(val("color"+str(slot)))]+"   /   "+("TUNED" if val("tune"+str(slot)) else "STANDARD"),x,95,20,h.SEA,h.FONT,1)
		h.btn("close","BACK",w-180,44,122,58)
		if page=="cars":
			h.btn("u_prev","PREV",x-462,ht-100,140,66)
			h.btn("u_buy","DRIVE" if owned(slot) else "BUY / TK "+str(price()),x-308,ht-100,320,66,true)
			h.btn("u_test_drive","TEST 90s",x+26,ht-100,174,66)
			h.btn("u_next","NEXT",x+214,ht-100,140,66)
		else:
			for j in 3:h.btn(["u_fix","u_paint","u_tune"][j],["REPAIR   45","PAINT   25","TUNE   100"][j],x-384+j*260,ht-100,246,66,true,22)
		if note:h.txt(note,x,ht-138,25,h.SUN,h.bn,1)
		return
	var title:String={"home":"CITY SERVICES","flat":"TRUST ABASHON","friends":"FRIENDS","pack":"INVENTORY","hostel":"COLLEGE HOSTEL","library":"LIBRARY","class":"CLASSROOM","office":"COLLEGE OFFICE","custody":"POLICE STATION","court":"CITY COURT","ward":"CITY HOSPITAL","bank":"BANK & ATM","jewellery":"JEWELLERY & GEMS","notes":"WALLET NOTES","properties":"PROPERTIES & BIZ","social":"LEGACY FEED & SOHAN","reels":"LEGACY REELS (24)","stars":"FOOTBALL STARS (90)","salon":"URBAN SALON","armor":"ARMOR & PHARMACY","lb_store":"LEGACY BOND STORE","empire":"FACTORIES & 120 VENUES","supply":"WEEKLY SUPPLY CHAIN","relations":"FRIENDS & DATES","staff":"STAFF & PAYROLL","missions":"RED VS BLUE MISSIONS","sports":"SPORTS & ESPORTS","stadiums":"NATIONAL STADIUMS","clubs":"CLUBS & NATIONAL CAREER","events":"EVENTS & DAILY LOGIN","services":"EMERGENCY & CIVIC OPS","tv":"LEGACY TV NEWS","influencers":"INFLUENCERS & FANS"}[page]
	h.header(title,money,872,546)
	if page in ["custody","court","ward"]:h.pieces.erase("close");h.panel(x+292,y-250,132,80,h.NIGHT)
	var rows:=[]
	var hint:=""
	match page:
		"home":
			rows=[["cars","Showroom (24)"],["missions","Red vs Blue (96)"],["sports","Sports & Esports"],["empire","Factories & 120 Biz"],["supply","Weekly Supply"],["relations","NPC Dates / Rides"],["armor","Armor Shop"],["salon","Salon (6 Cuts)"],["properties","Homes / 4 Biz"],["lb_store","LB Store"],["bank","Bank / ATM"],["social","Sohan / Social"]]
			hint=card() if locked() else "MAIN %d/96  •  OWNED %d/120  •  STAFF %d"%[g.red_vs_blue_w.cleared_missions.size(),g.commerce_empire_m.owned_count(),g.hr_payroll_m.hired_count()]
		"missions":
			var chs:Array=g.red_vs_blue_w.chapters()
			var ch:Dictionary=chs[rvb_ch_idx % chs.size()] if not chs.is_empty() else {}
			var ms:Array=ch.get("missions",[])
			var m:Dictionary=ms[rvb_m_idx % ms.size()] if not ms.is_empty() else {}
			var sm_all:Array=g.red_vs_blue_w.side_missions()
			var sm:Dictionary=sm_all[side_idx % sm_all.size()] if not sm_all.is_empty() else {}
			var prog:Dictionary=g.red_vs_blue_w.progress_summary()
			rows=[
				["rvb_ch_next","Chapter %d/%d"%[rvb_ch_idx+1,maxi(1,chs.size())]],
				["rvb_m_next","Next Mission (%d/%d)"%[rvb_m_idx+1,maxi(1,ms.size())]],
				["rvb_start","START MAIN FIGHT"],
				["rvb_complete","Complete Active Mission"],
				["rvb_intro","Play Opening Intro"],
				["rvb_m1_intro","Play Mission 1 Video"],
				["side_next","Next Side (%d/%d)"%[side_idx+1,maxi(1,sm_all.size())]],
				["side_start","Start Side Mission"],
			]
			h.txt("%s  •  %s"%[str(ch.get("title_bn","")),str(m.get("title_bn",""))],x,y+96,19,h.SUN,h.bn,1,780)
			h.txt("TYPE: %s  •  WAVES %d  •  SIDE: %s"%[str(m.get("mission_type","")).replace("_"," ").to_upper(),int(m.get("enemy_waves",1)),str(sm.get("id",""))],x,y+130,17,h.SEA,h.FONT,1,780)
			hint="MAIN %d/96  •  SIDE %d/54  •  0 PUZZLES"%[int(prog.get("main_cleared",0)),int(prog.get("side_cleared",0))]
		"sports":
			var lg=g.esports_league
			var cr=g.cricket_match
			var fb=g.football_match
			var rn=g.arcade_runner
			rows=[
				["stadiums","Stadiums & Tickets (2)"],
				["clubs","Clubs & National Career"],
				["stu_esports_start","Esports League / Match"],
				["stu_runner","Arcade Runner (Start)"],
				["stu_cricket","Cricket (Start / Hit 4)"],
				["stu_football","Football (Kick / Goal)"],
			]
			var cr_sc:String=("Cric: %d/%d (%s)"%[int(cr.totals[cr.batting].runs),int(cr.totals[cr.batting].wickets),cr.over_label(cr.batting)]) if cr.totals.size()==2 else "Cric: Idle"
			h.txt("ESPORTS TEAMS: %d  •  %s  •  FB: %d-%d (%d')"%[lg.teams.size(),cr_sc,int(fb.score[0]),int(fb.score[1]),fb.displayed_minute()],x,y+96,18,h.SUN,h.FONT,1,780)
			h.txt("CRICKET OVR %d (%s)  •  FOOTBALL OVR %d (%s)"%[g.stadium_sports_t.overall_rating("cricket"),str(g.stadium_sports_t.career("cricket").tier),g.stadium_sports_t.overall_rating("football"),str(g.stadium_sports_t.career("football").tier)],x,y+130,17,h.SEA,h.FONT,1,780)
			hint="SBNCS MIRPUR • GULISTAN NATIONAL STADIUM • RUNNER %d PTS"%rn.points
		"stadiums":
			var sys=g.stadium_sports_t
			var sid:String=["sbn_cricket","dhaka_national_football"][stadium_idx%2]
			var st:Dictionary=sys.stadium_info(sid)
			var day:int=int(g.life.state.day)
			var fix:Dictionary=sys.schedule_for_day(sid,day)
			var tid:String=["gallery","club_house","vip_box"][ticket_tier_idx%3]
			var tinfo:Dictionary=sys.TICKET_TIERS[tid]
			var has_tk:bool=sys.has_ticket(sid,day)
			var watching:bool=(not sys.spectator.is_empty() and bool(sys.spectator.get("active",false)) and str(sys.spectator.get("stadium_id",""))==sid)
			var is_bd:bool=sys.is_bangladesh_match(fix)
			var sup_label:String="Bangladesh XI" if is_bd else str(fix.get("home" if support_side_idx==0 else "away","Team"))
			rows=[
				["st_switch","Switch Stadium (%d/2)"%[stadium_idx+1]],
				["st_walk","Walk Inside Stadium"],
				["st_support","Support: "+sup_label],
				["st_tier","Seat: %s (TK %d)"%[str(tinfo.name),int(tinfo.price)]],
				["st_buy","TICKET READY" if has_tk else ("Buy Ticket  TK %d"%int(tinfo.price))],
				["st_watch","Next Moment / Live" if watching else "Enter & Watch Match"],
				["st_visit","Outside Gate Plaza"],
				["clubs","Join Club / Train"],
			]
			h.txt("%s  (%d Seats)"%[str(st.name),int(st.capacity)],x,y+96,19,h.SUN,h.FONT,1,780)
			if watching:
				var sp_d:Dictionary=sys.spectator
				var unit:String=("Over %d/20  •  %d/%d"%[int(sp_d.progress),int(sp_d.home_score),int(sp_d.home_wkts)]) if sid=="sbn_cricket" else ("Min %d'/90  •  %d - %d"%[int(sp_d.progress),int(sp_d.home_score),int(sp_d.away_score)])
				var mood_txt:String=("  •  "+str(sp_d.get("exit_mood","")).to_upper()) if bool(sp_d.get("finished",false)) else ""
				h.txt("LIVE: %s  •  %s%s"%[str(sp_d.title),unit,mood_txt],x,y+130,17,h.SEA,h.FONT,1,780)
			else:
				h.txt("TODAY [%s]: %s  (%s)"%[str(fix.badge),str(fix.title),str(fix.format)],x,y+130,17,h.SEA,h.FONT,1,780)
			hint="WATCHED %d  •  NATIONAL %d  •  LUCKY +%d LB"%[int(sys.state.get("watched_count",0)),int(sys.state.get("national_watched",0)),int(sys.state.get("lucky_lb_total",0))]
		"clubs":
			var sys=g.stadium_sports_t
			var sp:String=["cricket","football"][club_sport_idx%2]
			var car:Dictionary=sys.career(sp)
			var cl_list:Array=sys.clubs_for_sport(sp)
			var cl:Dictionary=cl_list[club_idx%cl_list.size()]
			var dr_list:Array=sys.DRILLS[sp]
			var dr:Dictionary=dr_list[drill_idx%dr_list.size()]
			var enrolled:bool=(not str(car.get("club_id","")).is_empty())
			var called_up:bool=bool(car.get("national_called_up",false))
			rows=[
				["cl_sport","Sport: "+sp.to_upper()],
				["cl_next","Club: "+str(cl.name)],
				["cl_join","JOINED" if str(car.get("club_id",""))==str(cl.id) else ("Join  TK %d"%int(cl.fee))],
				["cl_drill_next","Drill: "+str(dr.name)],
				["cl_train","Train  TK %d (%d/2)"%[int(dr.cost),int(car.get("drills_today",0))]],
				["cl_match","Play Club Match"],
				["cl_national","Play NATIONAL MATCH" if called_up else "National Team (OVR 72+)"],
				["stadiums","Stadium Tickets"],
			]
			h.txt("%s  •  OVR %d  •  FORM %d  •  %s"%[sp.to_upper(),sys.overall_rating(sp),int(car.get("form",50)),str(car.get("tier","NONE"))],x,y+96,18,h.SUN,h.FONT,1,780)
			var stats_line:String=("Matches %d  •  Runs %d  •  Wkts %d  •  Caps %d"%[int(car.club_matches),int(car.runs),int(car.wickets),int(car.national_caps)]) if sp=="cricket" else ("Matches %d  •  Goals %d  •  Ast %d  •  Caps %d"%[int(car.club_matches),int(car.goals),int(car.assists),int(car.national_caps)])
			h.txt(stats_line,x,y+130,17,h.SEA,h.FONT,1,780)
			hint=sys.tier_label_bn(sp) if enrolled else "ACADEMY -> CLUB XI -> CAPTAIN -> NATIONAL TEAM"
		"empire":
			var vc:int=g.commerce_empire_m.venue_count()
			var ev:Dictionary=g.commerce_empire_m.VENUES[empire_idx % vc]
			var eid:String=str(ev.id)
			var eown:bool=g.commerce_empire_m.owns(eid)
			var elv:int=g.commerce_empire_m.venue_level(eid)
			var vhc:int=g.hr_payroll_m.headcount_for_venue(eid)
			var bp_hc:int=g.hr_payroll_m.blueprint_headcount(str(ev.type))
			rows=[
				["emp_prev","Prev (%d/%d)"%[empire_idx+1,vc]],
				["emp_next","Next Venue"],
				["emp_buy","OWNED (Lv %d)"%elv if eown else ("Buy  TK %d"%int(ev.price))],
				["emp_upg","Upgrade Factory/Biz"],
				["emp_collect","Collect Revenue"],
				["staff","Staff %d/%d & Payroll"%[vhc,bp_hc]],
				["supply","Weekly Supply Truck"],
				["emp_watch","Watch Work Anime"],
			]
			var prod:String=str(ev.produces)
			var ptxt:String=("Produces: %s (%d/day)"%[prod,int(ev.daily_crates)*maxi(1,elv)]) if not prod.is_empty() else ("Daily Rev: TK %d"%int(ev.daily_rev))
			h.txt("%s  [%s]"%[str(ev.name),str(ev.type).replace("_"," ").to_upper()],x,y+96,20,h.SUN,h.FONT,1,780)
			h.txt("%s  •  %s"%[str(ev.region),ptxt],x,y+130,18,h.SEA,h.FONT,1,780)
			hint="OWNED %d/120  •  EFF %.0f%%  •  MGR: %s"%[g.commerce_empire_m.owned_count(),g.hr_payroll_m.venue_efficiency_mult(eid)*100.0,"YES" if g.hr_payroll_m.has_manager(eid) else "NO"]
		"staff":
			var cc:int=g.hr_payroll_m.CANDIDATES.size()
			var cand:Dictionary=g.hr_payroll_m.CANDIDATES[cand_idx % cc]
			var cid:String=str(cand.id)
			var pct:int=[80,85,90,95,100][offer_pct_idx]
			var offer_sal:int=ceili(float(cand.asking)*float(pct)/100.0)
			var hsum:Dictionary=g.hr_payroll_m.summary(int(g.life.state.day))
			var sel_v:Dictionary=g.commerce_empire_m.VENUES[empire_idx % g.commerce_empire_m.venue_count()]
			var bp_n:int=g.hr_payroll_m.blueprint_headcount(str(sel_v.type))
			rows=[
				["hr_prev","Prev (%d/%d)"%[cand_idx+1,cc]],
				["hr_next","Next Candidate"],
				["hr_pct","Offer: %d%% (TK %d)"%[pct,offer_sal]],
				["hr_hire","HIRED" if g.hr_payroll_m.is_hired(cid) else ("Hire -> "+str(sel_v.name).left(14))],
				["hr_blueprint","Hire Full Team (%d)"%bp_n],
				["hr_add_staff","+5 Bulk Staff"],
				["hr_pay_cash","Pay Cash (Office)"],
				["hr_pay_bank","Pay Mobile Bank"],
				["hr_fire","Dismiss Selected"],
				["empire","Back to Factories"],
			]
			h.txt("%s  [%s]  •  ASK: TK %d/mo  •  SKILL %d"%[str(cand.name),str(cand.role).replace("_"," ").to_upper(),int(cand.asking),int(cand.skill)],x,y+96,19,h.SUN,h.FONT,1,780)
			h.txt("STAFF %d  •  PAYROLL TK %d/mo  •  DUE IN %dD  •  BANK TK %d"%[int(hsum.staff_count),int(hsum.monthly_payroll),int(hsum.days_to_payroll),g.economy_j.bank_balance()],x,y+130,17,h.SEA,h.FONT,1,780)
			hint="FACTORY=44-52 STAFF  •  DEALER=14-18  •  SHOP=1 MGR + 5 STAFF"
		"supply":
			var esum:Dictionary=g.commerce_empire_m.summary(int(g.life.state.day))
			var sout:Array=g.commerce_empire_m.sold_out_categories()
			rows=[
				["sup_dispatch","Dispatch Supply Now"],
				["empire","Buy Factories / Garments"],
				["staff","Staff & Payroll"],
				["storm_start","Storm Event"],
				["storm_recover","Storm Recovery"],
			]
			var stext:String=("SOLD OUT: "+", ".join(sout)) if not sout.is_empty() else "ALL SHOP CATEGORIES STOCKED"
			h.txt("NEXT AUTO-RESTOCK: %d DAY(S)  •  DELIVERIES: %d"%[int(esum.days_to_supply),int(esum.deliveries)],x,y+96,20,h.PAPER,h.FONT,1,780)
			h.txt(stext+"  •  WHOLESALE: TK %d"%int(esum.wholesale_earned),x,y+130,18,h.SEA,h.FONT,1,780)
			hint="FACTORIES PRODUCE DAILY  •  SHOPS RESTOCK EVERY 7 DAYS"
		"relations":
			var nc:int=g.npc_relationship_s.NPCS.size()
			var rn:Dictionary=g.npc_relationship_s.NPCS[rel_idx % nc]
			var rid:String=str(rn.id)
			var bi:Dictionary=g.npc_relationship_s.bond_info(rid)
			var riding:bool=(g.npc_relationship_s.riding_npc_id==rid)
			rows=[
				["rel_prev","Prev (%d/%d)"%[rel_idx+1,nc]],
				["rel_next","Next Person"],
				["rel_chat","Chat (+Aff/+Trust)"],
				["rel_gift","Gift: "+str(rn.fav_gift).replace("_"," ").capitalize()],
				["rel_date","Date: "+str(rn.fav_venue).capitalize()],
				["rel_ride","Finish Car Ride" if riding else "Take for Car Ride"],
				["rel_date_ask","Propose Dating/Partner"],
				["rel_break","Part Ways / Reset"],
			]
			h.txt("%s  (%s, %s)  •  %s"%[str(rn.name),str(rn.job),str(rn.region),str(bi.get("stage","STRANGER"))],x,y+96,19,h.SUN,h.FONT,1,780)
			h.txt("AFFINITY %d/100  •  TRUST %d/100  •  DATES %d  •  RIDES %d"%[int(bi.get("affinity",0)),int(bi.get("trust",0)),int(bi.get("dates_done",0)),int(bi.get("rides_done",0))],x,y+130,17,h.SEA,h.FONT,1,780)
			hint="WHOLESOME FRIEND/DATE BONDING  •  SAFE DRIVING = +TRUST"
		"armor":
			var cur_a:int=clampi(int(val("player_armor",0)),0,100)
			var med_c:int=g.events_login_v.item_count("medicine")
			var vac_c:int=g.events_login_v.item_count("vaccine")
			rows=[
				["armor_light","Light Vest (+50)  TK 180"],
				["armor_heavy","Tactical Vest (+100)  TK 360"],
				["armor_kit","Field Armor Kit (+25)"],
				["lb_store","Legacy Bond Store"],
				["heal_buy_med","Buy Medicine  TK 120 (%d)"%med_c],
				["heal_use_med","Use Medicine (+45 HP)"],
				["heal_buy_vac","Buy Vaccine  TK 320 (%d)"%vac_c],
				["heal_use_vac","Use Vaccine (Full+25A)"],
			]
			h.txt("HP %d%%   •   ARMOR %d%%   •   MED ×%d   •   VAC ×%d"%[roundi(g.player.health),cur_a,med_c,vac_c],x,y+162,19,h.SEA,h.FONT,1,780)
			h.txt("ARMOR ABSORBS 70% IMPACT  •  QUICK HEAL BUTTONS BESIDE MINIMAP",x,y+194,15,h.PAPER,h.FONT,1,780)
			hint="MEDICINE +45 HP  •  VACCINE FULL HP + STAMINA + 25 ARMOR"
		"events":
			var esum:Dictionary=g.events_login_v.summary()
			var pr:Dictionary=esum.get("preview",{})
			var ny_ready:bool=bool(esum.get("new_year_ready",false))
			var dl_ready:bool=bool(esum.get("daily_ready",false))
			var tier:String=str(pr.get("tier","COMMON"))
			rows=[
				["ev_new_year","CLAIM 50K TK + 500 LB!" if ny_ready else "NEW YEAR GIFT CLAIMED ✓"],
				["ev_daily",("CLAIM DAY %d [%s]"%[int(esum.cycle_day),tier]) if dl_ready else "DAILY CLAIMED TODAY ✓"],
				["armor","Pharmacy / Heal & Armor"],
				["bank","Bank & Wallet Notes"],
			]
			h.txt("EVENT #1: "+g.events_login_v.NEW_YEAR_TITLE_BN,x,y+96,21,h.SUN,h.bn,1,780)
			h.txt("DAY %d/30 [%s]  •  +%d TK  •  +%d LB  •  MED ×%d  •  VAC ×%d"%[int(esum.cycle_day),tier,int(pr.get("tk",0)),int(pr.get("lb",0)),int(pr.get("medicine",0)),int(pr.get("vaccine",0))],x,y+132,17,h.SEA,h.FONT,1,780)
			h.txt("TIERS: DAILY = COMMON  •  MID = NORMAL  •  DAY 7/14/21/28 = RARE  •  DAY 30 = GREAT",x,y+168,14,h.PAPER,h.FONT,1,780)
			hint="TOTAL DAILY CLAIMS: %d  •  LAST TIER: %s"%[int(esum.total_claims),str(esum.last_tier if not str(esum.last_tier).is_empty() else "NONE")]
		"salon":
			var cur_st:String=g.salon_j.hair_style(g.player.identity)
			var cur_ln:float=g.salon_j.hair_length(g.player.identity)
			for st in g.salon_j.STYLES:
				rows.append(["salon_"+str(st.id),"%s  TK %d"%[str(st.name),int(st.price)]])
			h.txt("STYLE: %s   •   LENGTH: %.1f / 100"%[cur_st.to_upper(),cur_ln],x,y+98,21,h.SEA,h.FONT,1)
			hint="HAIR GROWS +4.5 PER GAME DAY AUTOMATICALLY"
		"lb_store":
			for lbid in g.economy_j.LB_EXCLUSIVE_STORE.keys():
				var lspec:Dictionary=g.economy_j.LB_EXCLUSIVE_STORE[lbid]
				var own_lbl:String="OWNED" if g.economy_j.owns_lb_exclusive(lbid) else ("LB %d"%int(lspec.lb))
				rows.append(["lb_"+str(lbid),"%s  (%s)"%[str(lspec.name),own_lbl]])
			rows.append(["armor","Armor Shop"])
			rows.append(["bank","Bank / ATM"])
			h.txt("LEGACY BOND BALANCE   LB %d"%g.economy_j.lb_balance(),x,y+98,22,h.SUN,h.FONT,1)
			hint="EARNED VIA MISSIONS & RECOVERY  •  ZERO REAL MONEY"
		"properties":
			var hkeys:Array=g.assets_lm.HOMES.keys()
			var hid:String=str(hkeys[prop_idx % hkeys.size()])
			var hspec:Dictionary=g.assets_lm.HOMES[hid]
			var owned_h:bool=g.assets_lm.owns_asset("home",hid)
			rows=[
				["prop_prev","Prev Home (%d/%d)"%[prop_idx+1,hkeys.size()]],
				["prop_next","Next Home"],
				["prop_view","View: "+str(hspec.name)],
				["prop_bargain","Bargain (-10%)"],
				["prop_buy","OWNED" if owned_h else ("Buy  TK %d"%g.assets_lm.agreed_home_price(hid))],
				["prop_upg","Upgrade (Lv %d/3)"%g.assets_lm.home_upgrade_level(hid)],
				["biz_cafe","Cafe  ("+("COLLECT" if g.assets_lm.owns_asset("business","cafe") else "TK 18000")+")"],
				["biz_bookshop","Bookshop  ("+("COLLECT" if g.assets_lm.owns_asset("business","bookshop") else "TK 24000")+")"],
				["biz_garden_shop","Nursery  ("+("COLLECT" if g.assets_lm.owns_asset("business","garden_shop") else "TK 12000")+")"],
				["biz_esports_lounge","HPX Hub  ("+("COLLECT" if g.assets_lm.owns_asset("business","esports_lounge") else "TK 42000")+")"],
			]
			hint="%s (%s)  •  12 HOMES & 4 BUSINESSES"%[str(hspec.name),str(hspec.region)]
		"social":
			var lst:Array=g.social_feed_v.posts()
			var presets:Array=g.social_feed_v.ANIM_PRESETS
			var cur_pr:String=str(presets[social_preset_idx % presets.size()])
			rows=[
				["reels","Legacy Reels (%d)"%g.social_feed_v.legacy_reels().size()],
				["stars","Football Stars (%d)"%g.social_feed_v.football_stars_catalog().size()],
				["tv","Legacy TV News"],
				["influencers","Influencers & Fans"],
				["services","Ambulance / Fire / Waste"],
				["sohan_frame","1. Frame ("+cur_pr+")"],
				["sohan_rec","2. Record Video"],
				["sohan_post","3. Post to Feed"],
			]
			var summary:="NO POSTS YET"
			if not lst.is_empty():
				var lp:Dictionary=lst.back()
				summary="%s: %s  (♥%d  ↗%d)"%[str(lp.get("author","Sohan")),str(lp.get("caption","")).left(34),int(lp.get("likes",0)),int(lp.get("shares",0))]
			h.txt("REC: %s   •   POSTS: %d   •   SAVED: %d"%[g.social_feed_v.rec_state,lst.size(),g.social_feed_v.saved_reel_ids().size()],x,y+162,18,h.PAPER,h.FONT,1)
			h.txt(summary,x,y+192,16,h.SEA,h.FONT,1,760)
			hint="LEGACY FEED  •  TV NEWS, REELS, SOHAN VLOGS & FANS"
		"services":
			var csum:Dictionary=g.civic_tv_v.civic_summary()
			var ai:Dictionary=csum.get("active_incident",{})
			rows=[
				["svc_amb","Dispatch Ambulance"],
				["svc_fire","Dispatch Fire Service"],
				["svc_waste","Weekly Waste Truck"],
				["tv","Legacy TV Breaking News"],
				["empire","Watch Factory Work Anime"],
				["armor","Hospital / Med / Vaccine"],
			]
			var act_line:String=("ACTIVE: "+str(ai.kind).to_upper()+" @ "+str(ai.location)) if not ai.is_empty() else "ALL CITY SERVICES ON STANDBY"
			h.txt(act_line,x,y+102,20,h.SUN if not ai.is_empty() else h.SEA,h.FONT,1,780)
			h.txt("AMBULANCE %d  •  FIRE %d  •  WASTE %d  •  TV REPORTS %d"%[int(csum.ambulance_runs),int(csum.fire_runs),int(csum.waste_runs),int(csum.reports_count)],x,y+138,16,h.PAPER,h.FONT,1,780)
			hint="ACCIDENTS, FIRES & WEEKLY WASTE TRUCK WITH ANIME SLOTS"
		"tv":
			var reps:Array=g.civic_tv_v.reports()
			rows=[
				["tv_report","Live Field Report -> FB/IG"],
				["tv_intro","Play TV News Intro"],
				["services","Ambulance / Fire Service"],
				["social","View on Legacy Feed"],
			]
			if not reps.is_empty():
				var lr:Dictionary=reps.back()
				h.txt("LEGACY TV  •  %s  [%s]"%[str(lr.reporter),str(lr.kind).to_upper()],x,y+96,19,h.SUN,h.FONT,1,780)
				h.txt(str(lr.headline_bn),x,y+134,17,h.PAPER,h.bn,1,780)
			else:
				h.txt("LEGACY TV NEWS DESK READY",x,y+110,20,h.SEA,h.FONT,1)
			hint="TOTAL BULLETINS: %d  •  AUTO-POSTED TO FB & IG"%reps.size()
		"influencers":
			var infs:Array=g.civic_tv_v.all_influencers()
			var inf:Dictionary=infs[reel_comment_idx % maxi(1,infs.size())] if not infs.is_empty() else {}
			var ctv_f=g.civic_tv_v
			var f_ready:bool=(not ctv_f.pending_fan_req.is_empty())
			rows=[
				["inf_next","Creator: "+str(inf.get("name","Sohan"))],
				["inf_sohan_vlog","Hyper Viral Vlog (Voice)"],
				["inf_npc_post","NPC Idol Post (10 Creators)"],
				["inf_fan_spawn","Spawn Fan Selfie / Sign"],
				["inf_fan_fulfill","GIVE SELFIE/SIGN!" if f_ready else "No Pending Fan"],
				["social","Legacy Feed"],
			]
			var tk_s:String=ctv_f.fmt_followers(int(inf.get("tiktok",0)))
			var ig_s:String=ctv_f.fmt_followers(int(inf.get("ig",0)))
			var fb_s:String=ctv_f.fmt_followers(int(inf.get("fb",0)))
			h.txt("%s  [%s]"%[str(inf.get("name","")),str(inf.get("title",""))],x,y+96,20,h.SUN,h.FONT,1,780)
			h.txt("TIKTOK %s  •  IG %s  •  FB %s  •  SELFIES %d  •  SIGNS %d"%[tk_s,ig_s,fb_s,int(inf.get("selfies",0)),int(inf.get("autographs",0))],x,y+134,16,h.SEA,h.FONT,1,780)
			hint="NPC IDOL RANK: #1 SOHAN/HYPER (20M) • #2 JARIF • #3 FARABI • RAN (SHY FANS)"
		"reels":
			var rls:Array=g.social_feed_v.legacy_reels()
			if rls.is_empty():
				rows=[["social","Back to Legacy Feed"]]
				h.txt("NO LEGACY REELS AVAILABLE",x,y+110,21,h.SUN,h.FONT,1)
				hint="GOAL • SKILL • DEFENSE HIGHLIGHTS"
			else:
				var rl:Dictionary=rls[reel_idx%rls.size()]
				var pid:String=str(rl.get("post_id",rl.get("key","")))
				var aid:String=str(rl.get("author_id","legacy_sports"))
				var liked:bool=g.social_feed_v.is_reel_liked(pid)
				var saved:bool=g.social_feed_v.is_reel_saved(pid)
				var flw:bool=g.social_feed_v.is_following_npc(aid)
				var comms:Array=g.social_feed_v.reel_comments(pid)
				var sh:int=g.social_feed_v.reel_share_count(pid)
				rows=[
					["reel_prev","Prev (%d/%d)"%[(reel_idx%rls.size())+1,rls.size()]],
					["reel_next","Next Reel"],
					["reel_watch","Play Reel (8s)"],
					["reel_mute","Unmute" if (g.film!=null and g.film.video_muted) else "Mute"],
					["reel_like","LIKED ♥" if liked else "Like ♡"],
					["reel_save","SAVED ★" if saved else "Save ☆"],
					["reel_comment","Comment (%d)"%comms.size()],
					["reel_follow","Following" if flw else "Follow "+aid],
				]
				h.txt("%s  [%s]  •  SHARES %d"%[str(rl.get("player","")),str(rl.get("category","")).to_upper(),sh],x,y+162,18,h.SUN,h.FONT,1,780)
				h.txt(str(rl.get("caption","")),x,y+192,16,h.SEA,h.FONT,1,780)
				var last_c:String=("Latest: %s — %s"%[str(comms.back().get("author","")),str(comms.back().get("text",""))]) if not comms.is_empty() else "OFFLINE LEGACY REELS • LIKE, SAVE, COMMENT & FOLLOW"
				hint=last_c
		"stars":
			var sts_arr:Array=g.social_feed_v.football_stars_catalog()
			if sts_arr.is_empty():
				rows=[["social","Back to Legacy Feed"]]
				h.txt("NO STAR CLIPS AVAILABLE",x,y+110,21,h.SUN,h.FONT,1)
				hint="FOOTBALL STARS ARCHIVE"
			else:
				var sr:Dictionary=sts_arr[star_idx%sts_arr.size()]
				rows=[
					["star_prev","Prev (%d/%d)"%[(star_idx%sts_arr.size())+1,sts_arr.size()]],
					["star_next","Next Clip"],
					["star_watch","Watch Clip (10s)"],
					["reel_pause","Resume" if vid_paused else "Pause"],
					["reel_mute","Unmute" if (g.film!=null and g.film.video_muted) else "Mute"],
					["reels","Legacy Reels (24)"],
				]
				h.txt("%s  [%s]"%[str(sr.get("player","")),str(sr.get("action","")).replace("_"," ").to_upper()],x,y+96,20,h.SUN,h.FONT,1,780)
				h.txt("Fictional anime showcase • Spectator collection only (no player stats changed)",x,y+130,16,h.SEA,h.FONT,1,780)
				hint="CLIP KEY: "+str(sr.get("key",""))
		"bank":
			rows=[["dep500","Deposit   TK 500"],["wit500","Withdraw   TK 500"],["dep2000","Deposit   TK 2000"],["wit2000","Withdraw   TK 2000"],["notes","View Cash Notes"],["jewellery","Jewellery Shop"]]
			var hist:Array=g.economy_j.history()
			var recent:="NO TRANSACTIONS YET"
			if not hist.is_empty():
				var last_tx:Dictionary=hist.back()
				recent="LAST: %s  /  %s %d"%[str(last_tx.get("kind","tx")).to_upper(),str(last_tx.get("currency","tk")).to_upper(),int(last_tx.get("amount",0))]
			h.txt("BANK BALANCE   TK %d   /   LEDGER %d"%[g.economy_j.bank_balance(),hist.size()],x,y+98,23,h.PAPER,h.FONT,1)
			h.txt(recent,x,y+134,19,h.SEA,h.FONT,1,760)
			hint="WALLET TK %d  /  BANK TK %d  /  LB %d"%[g.coins,g.economy_j.bank_balance(),g.economy_j.lb_balance()]
		"jewellery":
			rows=[
				["buy_gold_ring","Gold Ring  TK 4500 (%d)"%g.economy_j.valuable_count("gold_ring")],
				["sell_gold_ring","Sell Ring  +TK 3600"],
				["buy_gold_chain","Gold Chain  TK 12000 (%d)"%g.economy_j.valuable_count("gold_chain")],
				["sell_gold_chain","Sell Chain  +TK 9600"],
				["buy_diamond_pendant","Diamond  TK 45000 (%d)"%g.economy_j.valuable_count("diamond_pendant")],
				["sell_diamond_pendant","Sell Diamond  +TK 36000"],
				["buy_legacy_watch","Watch  TK 28000 (%d)"%g.economy_j.valuable_count("legacy_watch")],
				["buy_legacy_emblem","Legacy Crest  LB 25 (%d)"%g.economy_j.valuable_count("legacy_emblem")],
			]
			hint="TAKA buys gold/gems  •  LB unlocks Legacy Crest"
		"notes":
			var bd:Dictionary=g.economy_j.denomination_breakdown(g.coins)
			rows=[["bank","Back to Bank / ATM"],["jewellery","Jewellery Shop"]]
			var art_specs:=[
				[100,"res://assets/currency/ul_note_100.svg"],
				[500,"res://assets/currency/ul_note_500.svg"],
				[1000,"res://assets/currency/ul_note_1000.svg"],
				[-1,"res://assets/currency/ul_legacy_bond.svg"],
			]
			for idx in art_specs.size():
				var denom:int=art_specs[idx][0]
				var path:String=art_specs[idx][1]
				var bx:float=x-388+float(idx)*198.
				var by:float=y-4.
				var tex:Texture2D=null
				if _note_tex_cache.has(path):
					tex=_note_tex_cache[path]
				elif ResourceLoader.exists(path):
					tex=load(path) as Texture2D
					_note_tex_cache[path]=tex
				else:
					_note_tex_cache[path]=null
				if tex!=null:
					h.draw_texture_rect(tex,Rect2(bx,by,184,80),false)
				else:
					h.panel(bx,by,184,80,Color("232018") if denom<0 else Color("1d5662"))
				var qty:int=g.economy_j.lb_balance() if denom<0 else int(bd.get(denom,0))
				h.panel(bx+8,by+86,168,36,Color("0f2230"),7,Color("ffffff25"))
				h.txt(("LB  ×  %d"%qty) if denom<0 else ("TK %d  ×  %d"%[denom,qty]),bx+92,by+104,19,h.SUN if denom<0 else h.PAPER,h.FONT,1)
			var small_line:="SMALL:  TK 200×%d  •  TK 50×%d  •  TK 20×%d  •  TK 10×%d  •  COINS %d"%[int(bd.get(200,0)),int(bd.get(50,0)),int(bd.get(20,0)),int(bd.get(10,0)),int(bd.get(5,0))*5+int(bd.get(2,0))*2+int(bd.get(1,0))]
			h.txt(small_line,x,y+154,18,h.SEA,h.FONT,1,780)
			hint="FICTIONAL IN-GAME CURRENCY BREAKDOWN"
		"friends":
			hint=card() if locked() else "RAN   /   ALIF"
			rows=[["switch","Switch player"]]
			if locked():rows.append(["pass","Sleep until tomorrow"])
		"hostel":
			if g.indoor==5 and g.campus.near_activity():
				if g.campus.current==0:
					rows.append(["rent","Pay monthly fee 5000" if val("hostel") else "Book room 5000"])
					var receipts:Array=val("hostel_history",[])
					if not receipts.is_empty():
						var receipt:Dictionary=receipts.back()
						h.txt("LAST RECEIPT  /  TK %d  /  DAY %d"%[receipt.amount,receipt.day],x,y+95,23,h.PAPER,h.FONT,1)
				else:
					var i:int=g.campus.current
					rows.append(["library" if i in [2,5] else "activity",["Lobby","Meal   20","Choose book","Sleep","Sleep","Choose book","Rest"][i]])
					rows.append(["floor_task",FLOOR_TASKS[i]])
					rows.append(["task_cancel","Cancel activity"])
			hint=("LEVEL "+str(g.campus.current+1)+" / "+FLOORS[g.campus.current]) if g.indoor==5 else "WALK TO THE HOSTEL"
			if val("hostel"):hint+=" / DUE DAY "+str(hostel_due())
		"office":
			if g.campus.near_office():
				rows=[["college_pay","Pay monthly fee 2500"]]
				var receipts:Array=val("college_history",[])
				if not receipts.is_empty():
					var receipt:Dictionary=receipts.back()
					h.txt("LAST RECEIPT / TK %d / DAY %d"%[receipt.amount,receipt.day],x,y+95,23,h.PAPER,h.FONT,1)
			hint=college_status()+" / DUE DAY "+str(college_due())
		"class":
			var session:String=g.campus.class_session()
			if g.campus.near_class() and not session.is_empty():
				rows=[["attend","Attend "+session]]
			hint="CLASSES 08:00–12:00 / 13:00–17:00"
			h.txt("ATTENDANCE  /  "+str(val("class_total_"+str(g.player.identity))),x,y+95,23,h.PAPER,h.FONT,1)
		"library":
			if g.campus.near_library():
				for i in SUBJECTS.size():
					rows.append(["subject"+str(i),SUBJECTS[i]+"  /  LV "+str(val("subject_"+str(g.player.identity)+"_"+SUBJECTS[i]))])
				if g.indoor==5:rows.append(["hostel","Floor activities"])
				hint="READ  /  KNOWLEDGE "+str(val("knowledge_"+str(g.player.identity)))+" / ONCE PER DAY"
			else:hint="GO TO A LIBRARY DESK"
		"flat":
			rows=[["deed","Go home" if val("flat") else "Buy apartment   300"]]
			if val("flat"):rows.append(["sleep","Return home & sleep"])
			hint="TRUST ABASHON    /    MIRPUR REGION"
		"pack":
			rows=[["snack","Buy snack   15"],["eat","Eat snack"],["bat","Hold bat"],["ball","Hold football"],["empty","Empty hands"]]
			hint="FOOD   %d     /     SNACKS   %d"%[g.life.state.food,val("snacks")]
		"custody":
			hint="TRAFFIC CASE    /    IN CUSTODY"
			rows=[["hear","Attend court"]]
		"court":
			hint="VERDICT   /   BAIL OR SEVEN DAYS"
			rows=[["bail","Post bail   160"],["serve","Serve seven days"]]
		"ward":
			hint="4 HOURS   /   REDUCED FEE IF NEEDED"
			rows=[["care","Treatment   35"]]
	for j in rows.size():
		h.btn("u_"+rows[j][0],rows[j][1],x-396+402*(j%2),y-129+69*floori(j*.5),388,58,j==0,23)
	h.txt(note if note else hint,x,y+232,20,h.SUN,h.bn if note else h.FONT,1,796)
var barriers:=[]
func roadworks():
	for i in 6:
		var item:=Node3D.new()
		g.add_child(item)
		item.position=Vector3(-5.82+i*.32,0,-25.-i*3.6)
		g.life.block(item,Vector3(0,.035,0),Vector3(.48,.07,.48),"302f30")
		for j in 4:
			var m:=CylinderMesh.new()
			m.height=.165
			m.bottom_radius=.211-.044*j
			m.top_radius=m.bottom_radius-.044
			m.radial_segments=10
			g.prop(item,m,Vector3(0,.15+j*.165,0),Color("e55524" if j!=2 else "ffe9c3"))
		barriers.append([item,item.position,Vector3.ZERO,0.])
func debris(dt:float):
	if g.indoor>=0 or g.player.position.length_squared()>16000.:return
	var car=g.player.ride
	for b in barriers:
		var o=b[0]
		if b[3]>0:
			b[3]-=dt
			o.position+=b[2]*dt
			b[2].y-=dt*14.
			if o.position.y<.17:
				o.position.y=.17
				b[2]*=Vector3(.83,-.17,.83)
			o.rotation.z=move_toward(o.rotation.z,1.57,dt*5.)
			if b[3]<=0:o.position=b[1];o.rotation=Vector3.ZERO
		elif car and absf(car.speed)>2.:
			var q:Vector3=car.to_local(o.position)
			if absf(q.z)<car.spec[3]*.52 and absf(q.x)<car.spec[2]*.56+.17:
				b[2]=car.velocity.limit_length(13.)*.51+Vector3.UP*2.3
				b[3]=24.
				g.sound.play("door")
