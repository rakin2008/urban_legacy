extends RefCounted
# F5's roster, skills, ability modules, adapting its panel to the existing touch-routed HUD.
const Roster=preload("res://scripts/character_roster_f.gd")
const Skills=preload("res://scripts/character_skills_f.gd")
const Abilities=preload("res://scripts/character_abilities_f.gd")
const EFFECTS=["Slower memory sequence","Floor help reward +20 TK","Class or study +1 knowledge","Completed delivery +25 TK","Completed cycle trip +20 TK","Photo post +5 creative points","Workshop repair -10 TK","Tennis return window +0.10s","Chess legal moves highlight","Rhythm timing +0.05s","Reading +1 knowledge","Friendly conversation +1 bond"]
const LABELS=["Focus","Team support","Knowledge","Driving","Cycling","Creativity","Repair","Sports","Gaming","Rhythm","Study","Social"]
var world
var roster=Roster.new()
var skills=Skills.new()
var abilities=Abilities.new()
var elapsed:=0.
var page:=0
var note:=""
func setup(w):
	world=w;roster.bind(w);skills.bind(w);abilities.bind(w,roster,skills)
	elapsed=maxf(0.,float(w.pref("f_elapsed",0.)))
func seconds()->int:return int(elapsed)
func eligible()->bool:
	return not world.story and not world.plus.locked() and world.phase!=2 and not world.campus.travelling and not world.cases.active() and not world.tracking() and world.caller<0
func can_switch()->bool:
	return eligible() and not world.encounter_w.active and world.indoor<0 and not world.jobs.active() and world.player.ride==null and not world.player.hero.seated and not world.player.hero.lying
func tick(dt:float):
	if not is_instance_valid(world):return
	if eligible() and world.mode in ["play","scene94","task","recreation16","street_chat19","city10","camera"]:
		elapsed+=dt
	if not eligible():abilities.active_id=-1
	abilities.tick(seconds())
func open():
	if world.mode!="play" or not eligible():return
	page=int(world.player.identity/6)
	note=""
	world.switch("character_f")
func command(k:String):
	var to_title:bool=world.hud!=null and world.hud.get("lobby_ui_v")!=null and bool(world.hud.lobby_ui_v.return_to_title)
	if k=="close":
		if to_title:
			world.hud.lobby_ui_v.return_to_title=false
			world.switch("title")
		else:
			world.switch("play")
		return
	if k=="f_next":page=1-page;return
	if k=="f_activate":
		if to_title:
			world.hud.lobby_ui_v.return_to_title=false
		world.switch("play")
		if eligible() and abilities.activate(seconds()):world.toast("Ability active: "+LABELS[world.player.identity])
		else:world.toast("Ability unavailable")
		return
	if k.begins_with("f_select_"):
		var id:=int(k.substr(9))
		if not to_title and not can_switch():note="Switch outdoors when not in an activity.";return
		if to_title:
			world.set_player_identity(id)
			world.save()
			world.hud.lobby_ui_v.return_to_title=false
			world.switch("title")
		else:
			world.switch("play")
			if roster.select_character(id):
				abilities.tick(seconds())
				world.arrange()
		return
func boosted(channel:String)->bool:
	return not world.story and abilities.active_id==world.player.identity and abilities.seconds_left(seconds())>0 and roster.ABILITIES[world.player.identity]==channel
func finish_activity(channel:String,key:String,base_xp:int=20)->bool:
	if world.story or world.plus.locked():return false
	return abilities.finish_activity(channel,key,base_xp,seconds())
func finish_counted(channel:String,source:String,base_xp:int=20)->bool:
	var id:int=world.player.identity
	if world.story or world.plus.locked() or id<0 or id>=12 or roster.ABILITIES[id]!=channel:return false
	var key:="f_count_"+source
	var record:Dictionary=world.session11.people[id]
	var count:int=int(record.get(key,0))+1
	record[key]=count
	return finish_activity(channel,source+"_"+str(count),base_xp)
func draw(h):
	var id:int=world.player.identity
	var remain:int=roster.remaining(id,seconds())
	var active:int=abilities.seconds_left(seconds())
	h.header("CHARACTERS","%s   /   LV %d   /   %d XP"%[world.CP.NAMES[id],skills.level(id),skills.xp(id)],1000,600)
	var x:float=h.C.x-455.;var y:float=h.C.y-155.
	for j in 6:
		var i:=page*6+j
		var col:=j%2
		var row:=int(j/2)
		var a:=x+col*460.;var b:=y+row*95.
		h.panel(a,b,448,82,Color("20384a") if i==id else Color("122634"),9,h.SUN if i==id else Color("ffffff30"))
		h.portrait(i,Rect2(a+9,b+7,65,68))
		h.txt(world.CP.NAMES[i],a+86,b+24,24,h.PAPER)
		h.txt(LABELS[i]+" / LV "+str(skills.level(i)),a+86,b+56,20,h.SEA)
		if i!=id and can_switch():h.btn("f_select_"+str(i),"SELECT",a+318,b+19,119,45,false,19)
		elif i==id:h.txt("ACTIVE",a+382,b+41,19,h.SUN,h.FONT,1)
	h.btn("f_next","PAGE %d / 2"%(page+1),x,y+300,205,52)
	var status:String="ACTIVE %ds"%active if active>0 else ("READY IN %ds"%remain if remain>0 else "ACTIVATE "+LABELS[id].to_upper())
	if active==0 and remain==0 and eligible():h.btn("f_activate",status,x+220,y+300,450,52,true,22)
	else:h.txt(status,x+445,y+326,25,h.SEA,h.FONT,1)
	h.txt(EFFECTS[id],x+455,y+366,20,h.SUN,h.FONT,1)
	if not can_switch():h.txt("Switch characters outdoors while free",x+455,y+395,19,h.PAPER,h.FONT,1)
	if note:h.txt(note,x+455,y+407,18,h.SUN,h.FONT,1)
