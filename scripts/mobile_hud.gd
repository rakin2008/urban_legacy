extends Control
const FONT=preload("res://assets/fonts/BarlowCondensed_700Bold.ttf")
const ITALIC=preload("res://assets/fonts/BarlowCondensed_700Bold_Italic.ttf")
const BANGLA=preload("res://assets/fonts/bn.ttf")
const PAPER=Color("fff7e4")
const SUN=Color("ffbb43")
const SEA=Color("52ead6")
const RED=Color("ff7255")
const NIGHT=Color("081523")
const SKY=Color("93b4c4")
const GLASS=Color(0.023,0.070,0.115,0.84)
const SHADE=Color(0.025,0.062,0.11,0.56)
const CP=preload("res://scripts/character_profiles.gd")
const DB=preload("res://scripts/story_manager.gd")
const Fleet=preload("res://scripts/fleet.gd")
const LOBBY=preload("res://assets/art/lobby.webp")
const LOAD=preload("res://assets/art/splash.webp")
const OVERVIEW_H=preload("res://assets/navigation/overview_h.png")
var sports=preload("res://scripts/sports.gd").new()
var map_page:=0
var book_page:=0
var fleet_page:=0
var contact:=1
var notebook:="play"
var task_t:=0.0
var score:=0
var target:=3
var mistakes:=0
var memory:=[]
var picked:=[]
var words:=[]
var tip:=""
var flash:=0.0
var answer:=0
var question:=""
var marker_x:=0.0
var challenge_pos:=Vector2.ZERO
var cursor_pos:=Vector2.ZERO
var countdown:=0.0
var wagon:=0
var exit_to:="play"
var anim:=0.
var choice:=0
var outcome:=""
var was_story:=false
var active_tab:=0
var hold:=0.0
var fresh_draw:=false
var free_faces:=[]
const KEYMAP={KEY_E:"use",KEY_SPACE:"jump",KEY_C:"low",KEY_H:"horn",KEY_L:"light",KEY_Q:"left",KEY_R:"right",KEY_M:"map",KEY_TAB:"quick",KEY_ESCAPE:"pause",KEY_P:"pause",KEY_N:"time",KEY_T:"weather",KEY_F:"sprint"}
var g
var pieces:={}
var keys:={}
var owners:={}
var stick:=Vector2.ZERO
var W:=1280.0
var H:=720.0
var C:=Vector2(640,360)
var bn:=FontVariation.new()
var layout_drive:=false
var moving:=""
var edit_selected_btn:="use"
var edit_slider_rect:=Rect2()
var nav_refresh_t:=0.0
var weapon_wheel_open:=false
var heal_tray_open:=false
var old_layout:={}
var drag_start:=Vector2.ZERO
var background:=GradientTexture2D.new()
var verbose_map:=false
var portraits:={}
var ui_t:=0.0
var button_places:={}
var styles:={}
var previous_menu:="play"

var classic:=false
var nav_h=preload("res://scripts/navigation_h.gd").new()
var minimap_h=preload("res://scripts/minimap_h.gd").new()
var quick_h=preload("res://scripts/quick_action_h.gd").new()
var heading_h:=true
var camera_mode_h:=1
var wheel_h:=true
var control_scale_h:=1.
var map_focus_h:=Vector2.ZERO
var map_overlay_h:=preload("res://scripts/map_overlay_h.gd").new()
var map_area_h:=Rect2()
var map_scale_h:=1.
var map_touch_start_h:=Vector2.ZERO
var map_touch_last_h:=Vector2.ZERO
var map_touch_moved_h:=false
var map_touches_h:={}
var map_pinch_dist_h:=0.0
var map_pinch_active_h:=false
var map_pinch_mid_h:=Vector2.ZERO
var phone_ui_v:=preload("res://scripts/phone_ui_v.gd").new()
var lobby_ui_v:=preload("res://scripts/lobby_ui_v.gd").new()
var phone_swipe_key_h:=""
var phone_swipe_start_h:=Vector2.ZERO
var phone_swipe_moved_h:=false
func settings_h():
	heading_h=bool(g.inventory.get("hud_h_heading",true))
	camera_mode_h=clampi(int(g.inventory.get("hud_h_camera",1)),0,2)
	wheel_h=bool(g.inventory.get("hud_h_wheel",true))
	control_scale_h=clampf(float(g.inventory.get("hud_h_scale",1.)),.85,1.15)
	nav_h.setup(g)
func save_h(key:String,value:Variant):
	g.services11.store("hud_h_"+key,value)
	g.save()
var marked_side:Dictionary={}
func side_near()->bool:
	return not marked_side.is_empty() and nav_h!=null and nav_h.waypoint==g.red_vs_blue_w.side_point(marked_side) and g.indoor<0 and not g.player.ride and not g.story and not g.jobs.active() and not g.tracking() and not g.encounter_w.active and coord(g.player.position).distance_to(g.red_vs_blue_w.side_point(marked_side))<=12.

func start_marked_side():
	if not side_near():return
	var id:=str(marked_side.id)
	g.launch_campaign(id,true,false)
	if g.encounter_w.active:marked_side={}

func mark_side(sm:Dictionary):
	var point:Vector2=g.red_vs_blue_w.side_point(sm)
	if nav_h.set_waypoint(point,"SIDE • "+str(sm.title_bn)):
		marked_side=sm
		g.toast("GPS দেখে কাছে গিয়ে SIDE চাপো")
		return true
	g.toast("এই লোকেশন ম্যাপের বাইরে")
	return false

func map_h_select(p:Vector2):
	if g.mode!="map" or not map_area_h.has_point(p):return
	for sm in g.red_vs_blue_w.side_data.get("missions",[]):
		if g.red_vs_blue_w.cleared_side_missions.get(str(sm.id),false):continue
		var badge:Vector2=map_area_h.get_center()+(g.red_vs_blue_w.side_point(sm)-map_focus_h)*map_scale_h+Vector2(12,-12)
		if badge.distance_to(p)<10.:
			mark_side(sm)
			return
	var q:=map_focus_h+(p-map_area_h.get_center())/map_scale_h
	if not g.city.layout.inside(q):return
	var closest:=-1
	var distance:=18./map_scale_h
	for i in g.SPOTS.size():
		var d:=q.distance_to(coord(g.SPOTS[i]))
		if d<distance:closest=i;distance=d
	var shop_id:=""
	for id in g.city.shop_registry.anchors:
		var d:=q.distance_to(coord(g.city.shop_registry.anchors[id]))
		if d<distance:shop_id=id;distance=d
	var origin_pos:=nav_h.pos(nav_h.origin())
	if not shop_id.is_empty():
		var sp:=coord(g.city.shop_registry.anchors[shop_id])
		nav_h.set_waypoint(sp,g.city.shop_registry.title(shop_id))
		map_overlay_h.selected_spot=-1
		map_overlay_h.selected_territory={}
		map_overlay_h.selected_info={"type":"shop","name":g.city.shop_registry.title(shop_id),"category":"Shop","glyph":"S","color":Color("b47430"),"distance_m":roundi(origin_pos.distance_to(sp))}
	elif closest>=0:
		var sp:=coord(g.SPOTS[closest])
		nav_h.set_waypoint(sp,DB.PLACES[closest])
		map_overlay_h.selected_spot=closest
		map_overlay_h.selected_territory={}
		map_overlay_h.selected_info=map_overlay_h.build_spot_info(closest,DB.PLACES[closest],origin_pos,sp)
	else:
		var terr:Dictionary=map_overlay_h.find_territory_at(q)
		if not terr.is_empty():
			map_overlay_h.selected_spot=-1
			map_overlay_h.selected_territory=terr
			map_overlay_h.selected_info={"type":"territory","name":str(terr.name),"category":str(terr.boss),"story":str(terr.story),"color":terr.border}
			nav_h.set_waypoint(q,str(terr.name))
		else:
			map_overlay_h.clear_selection()
			nav_h.set_waypoint(q)
func open_h_map():
	previous_menu=g.mode
	map_page=floori((g.goal_id() if g.story or g.tracking() else g.place)/6.)
	map_focus_h=Vector2.ZERO if verbose_map else nav_h.pos(nav_h.origin())
	g.switch("map")
func camera_h_cycle():
	camera_mode_h=(camera_mode_h+1)%3
	save_h("camera",camera_mode_h)
func recenter_h():
	var pl=g.player
	pl.yaw=pl.ride.rotation.y if pl.ride else pl.hero.rotation.y
	pl.pitch=-.239 if pl.ride else -.19
	pl.steer_delay=0.
	pl.view(0,true)

func setup(world):
	g=world
	classic=bool(g.pref("classic94",false))
	bn.base_font=BANGLA
	bn.fallbacks=[FONT]
	var gradient:=Gradient.new()
	gradient.colors=PackedColorArray([Color("061221fa"),Color("07182bdd"),Color("08152a00")])
	gradient.offsets=PackedFloat32Array([0,0.46,1.0])
	background.gradient=gradient
	background.fill_to=Vector2(1,0)
	background.width=256
	background.height=2
	queue_redraw()

func reset_touches():
	owners.clear()
	keys.clear()
	stick=Vector2.ZERO
	moving=""
	map_touches_h.clear()
	map_pinch_dist_h=0.0
	map_pinch_active_h=false
	map_pinch_mid_h=Vector2.ZERO
	phone_swipe_key_h=""
	phone_swipe_moved_h=false

func down(key:String)->bool:
	if keys.has(key):return true
	match key:
		"gas":return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
		"rev":return Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
		"brake":return Input.is_key_pressed(KEY_SPACE)
		"hand":return Input.is_key_pressed(KEY_SHIFT)
	return false

func axis()->Vector2:
	var x:=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var y:=float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	if g and g.player.ride:
		x+=float(down("steer_right"))-float(down("steer_left"))
	return (Vector2(x,y)+stick).limit_length(1.0)

func _to_local_hud(pos:Vector2)->Vector2:
	return get_global_transform_with_canvas().affine_inverse()*pos

func _input(e):
	if is_instance_valid(lobby_ui_v.name_edit) and lobby_ui_v.name_edit.visible:
		if e is InputEventKey and lobby_ui_v.name_edit.has_focus():return
		if (e is InputEventScreenTouch or e is InputEventMouseButton) and lobby_ui_v.name_edit.get_rect().has_point(_to_local_hud(e.position)):return
	if g==null:return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			back()
			return
		if g.mode in ["splash","loading"]:return
		elif g.mode=="title" and e.keycode==KEY_ENTER:command("story")
		elif g.mode=="dialogue" and e.keycode in [KEY_SPACE,KEY_E,KEY_ENTER]:command("next")
		elif g.mode=="play" and KEYMAP.has(e.keycode):command(KEYMAP[e.keycode])
		elif g.mode!="play" and e.keycode in [KEY_M,KEY_P,KEY_TAB]:back()
		return
	if g.mode=="map":
		if e is InputEventMagnifyGesture:
			map_overlay_h.apply_pinch(e.factor)
			queue_redraw()
			return
		if e is InputEventMouseButton and e.pressed and map_area_h.has_point(_to_local_hud(e.position)):
			if e.button_index==MOUSE_BUTTON_WHEEL_UP:
				map_overlay_h.apply_pinch(1.18);queue_redraw();return
			elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:
				map_overlay_h.apply_pinch(1.0/1.18);queue_redraw();return
	if e is InputEventScreenTouch:
		var lp:=_to_local_hud(e.position)
		if e.pressed:press(e.index,lp)
		else:release(e.index)
	elif e is InputEventScreenDrag and (owners.has(e.index) or map_touches_h.has(e.index)):
		var inv:=get_global_transform_with_canvas().affine_inverse()
		drag(e.index,inv*e.position,inv.basis_xform(e.relative))

func press(index:int,p:Vector2):
	var k:=""
	var order:=pieces.keys()
	order.reverse()
	for id in order:
		var rect:Rect2=pieces[id]
		if not rect.has_point(p):continue
		if button_places.has(id) and rect.get_center().distance_to(p)>rect.size.x*0.55:continue
		k=id
		break
	# Enlarged/custom control circles can overlap. Resolve the closest visible
	# control center, not whichever circle was drawn last.
	if button_places.has(k):
		var nearest:float=button_places[k].distance_to(p)
		for id in button_places:
			var hit:Rect2=pieces[id]
			var distance:float=button_places[id].distance_to(p)
			if hit.has_point(p) and distance<=hit.size.x*.5 and distance<nearest:
				k=id
				nearest=distance
	# Two-finger pinch zoom on map: accept finger 1 on canvas, and allow finger 2 anywhere inside
	# the expanded map area (even if a thumb lands over the bottom toolbar while pinching).
	if g.mode=="map" and (k=="map_canvas_h" or (map_touches_h.size()>=1 and map_area_h.grow(28.0).has_point(p))):
		map_touches_h[index]=p
		if map_touches_h.size()>=2:
			var pts:Array=map_touches_h.values()
			map_pinch_dist_h=maxf(1.0,pts[0].distance_to(pts[1]))
			map_pinch_mid_h=(pts[0]+pts[1])*0.5
			map_pinch_active_h=true
			map_touch_moved_h=true
			owners[index]="map_pinch_h"
		elif not owners.values().has("map_pan_h"):
			owners[index]="map_pan_h"
			map_touch_start_h=p;map_touch_last_h=p;map_touch_moved_h=false
		return
	if g.mode=="profiles" and phone_ui_v.screen=="home" and phone_ui_v.screen_rect.has_point(p):
		owners[index]="phone_swipe_h"
		phone_swipe_key_h=k
		phone_swipe_start_h=p
		phone_swipe_moved_h=false
		phone_ui_v.begin_swipe(p)
		return
	if g.mode=="edit" and edit_slider_rect.grow(10.0).has_point(p):
		_apply_edit_slider(p.x)
		owners[index]="edit_slider"
		return
	if g.mode=="edit" and button_places.has(k):
		moving=k
		edit_selected_btn=k
		drag_start=p-button_places[k]
		owners[index]="drag"
		return
	if k=="":
		if g.mode=="dialogue":
			command("next")
			return
		if g.mode=="camera":
			owners[index]="look"
			return
		if g.mode not in ["play","journey99"]:return
		var wheel:String="wheel" if g.player.ride and wheel_h else "stick"
		if button_places.has(wheel) and p.distance_to(button_places[wheel])<138:k=wheel
		else:k="look"
	if k in ["stick","wheel","look","gas","rev","brake","hand","steer_left","steer_right"]:
		if owners.values().has(k):return
		owners[index]=k
		keys[k]=true
		if k in ["stick","wheel"]:drag(index,p,Vector2.ZERO)
	else:
		command(k)

func release(index:int):
	var was_map_touch:=map_touches_h.has(index)
	if was_map_touch:map_touches_h.erase(index)
	if not owners.has(index):
		if was_map_touch and map_touches_h.size()<2:
			map_pinch_active_h=false
			map_pinch_dist_h=0.0
		return
	var k:String=owners[index]
	owners.erase(index)
	keys.erase(k)
	if k=="phone_swipe_h":
		var tapped:=phone_swipe_key_h
		var moved:=phone_swipe_moved_h
		phone_swipe_key_h=""
		phone_swipe_moved_h=false
		phone_ui_v.swipe_active=false
		if not moved and tapped!="":
			command(tapped)
		return
	if k in ["map_pan_h","map_pinch_h"]:
		if map_touches_h.size()<2:
			var was_pinch:=map_pinch_active_h
			map_pinch_active_h=false
			map_pinch_dist_h=0.0
			if map_touches_h.size()==1:
				var rem_id=map_touches_h.keys()[0]
				var rem_pos:Vector2=map_touches_h[rem_id]
				owners[rem_id]="map_pan_h"
				map_touch_start_h=rem_pos
				map_touch_last_h=rem_pos
				map_touch_moved_h=true
			elif k=="map_pan_h" and not was_pinch and not map_touch_moved_h:
				map_h_select(map_touch_last_h)
		return
	if k in ["stick","wheel"]:stick=Vector2.ZERO
	if k=="drag":moving=""

func drag(index:int,p:Vector2,rel:Vector2):
	var k:String=owners.get(index,"")
	if k=="phone_swipe_h" and g.mode=="profiles":
		var dx:=p.x-phone_swipe_start_h.x
		if absf(dx)>18.0:phone_swipe_moved_h=true
		if absf(dx)>46.0 and phone_ui_v.end_swipe(p):
			phone_swipe_key_h=""
			phone_swipe_moved_h=true
			phone_ui_v.swipe_active=false
			queue_redraw()
		return
	if (k in ["map_pan_h","map_pinch_h"] or map_touches_h.has(index)) and g.mode=="map":
		map_touches_h[index]=p
		if map_touches_h.size()>=2:
			var pts:Array=map_touches_h.values()
			var cur_dist:float=maxf(1.0,pts[0].distance_to(pts[1]))
			var cur_mid:Vector2=(pts[0]+pts[1])*0.5
			if map_pinch_dist_h>4.0 and cur_dist>4.0:
				var old_scale:float=maxf(0.001,map_scale_h)
				var center:Vector2=map_area_h.get_center()
				var anchor_world:Vector2=map_focus_h+(map_pinch_mid_h-center)/old_scale
				var old_zoom:float=map_overlay_h.zoom_factor
				var new_zoom:float=map_overlay_h.apply_pinch(cur_dist/map_pinch_dist_h)
				if old_zoom>0.001:
					var new_scale:float=old_scale*(new_zoom/old_zoom)
					map_scale_h=new_scale
					map_focus_h=(anchor_world-(cur_mid-center)/new_scale).clamp(Vector2(-7500,-7500),Vector2(7500,7500))
			map_pinch_dist_h=cur_dist
			map_pinch_mid_h=cur_mid
			map_pinch_active_h=true
			map_touch_moved_h=true
			queue_redraw()
			return
		map_touch_last_h=p
		if p.distance_to(map_touch_start_h)>8.:map_touch_moved_h=true
		if map_touch_moved_h and not map_pinch_active_h:
			map_focus_h=(map_focus_h-rel/maxf(0.001,map_scale_h)).clamp(Vector2(-7500,-7500),Vector2(7500,7500))
		return
	if k=="look" and g.mode=="journey99":g.trip.look(rel);return
	if k=="look" and g.mode in ["play","camera"]:
		g.player.look(rel)
		if g.mode=="camera":g.update_phone_camera()
	elif k=="edit_slider":
		_apply_edit_slider(p.x)
	elif k=="drag" and moving!="" and button_places.has(moving):
		var rad:float=pieces[moving].size.x*0.5
		var center:Vector2=(p-drag_start).clamp(Vector2(rad+16,rad+109),Vector2(W-rad-16,H-rad-13))
		g.auto_hud[moving]=center/Vector2(W,H)
	elif k in ["stick","wheel"] and button_places.has(k):
		var d:Vector2=(p-button_places[k])/(69*control_scale_h)
		stick=Vector2(clampf(d.x*1.25,-1,1),0) if k=="wheel" else d.limit_length(1)
		if stick.length()<0.095:stick=Vector2.ZERO

func period()->int:
	if g.clock<6 or g.clock>=20:return 3
	if g.clock<12:return 0
	if g.clock<17:return 1
	return 2

func _process(dt):
	ui_t+=dt
	if is_instance_valid(lobby_ui_v.name_edit) and (not g or g.mode!="title" or lobby_ui_v.drawer!="profile"):
		lobby_ui_v.name_edit.hide()
	if g and g.mode=="replay":replay_t+=dt
	if g:
		phone_ui_v.tick(dt,g)
		if g.mode=="task":
			task_t+=dt
			if g.challenge in ["goal","bat","fish"] and not timed_out:sports.tick(dt,g.challenge)
			if sports.pitch97:sports.render97(dt)
		flash=maxf(0,flash-dt)
		queue_redraw()

func txt(t:String,x:float,y:float,px:int,col:Color=PAPER,font:Font=FONT,align:int=0,width:float=-1):
	var fsize:=px
	if width>0:
		var length:=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		if length>width:fsize=maxi(12,floori(px*width/length))
	var a:float=font.get_ascent(fsize)
	var b:float=font.get_descent(fsize)
	var wide:float=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize).x
	var left:float=x-(wide*0.5 if align==1 else (wide if align==2 else 0.0))
	draw_string(font,Vector2(roundf(left),roundf(y+(a-b)*0.5)),t,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize,col)

func rect(x:float,y:float,w:float,h:float,color:Color):
	draw_rect(Rect2(x,y,w,h),color)

func panel(x:float,y:float,w:float,h:float,col:Color=GLASS,r:int=12,edge:Color=Color.TRANSPARENT):
	var id:=str(col.to_rgba32())+"."+str(r)+"."+str(edge.to_rgba32())
	if not styles.has(id):
		var s:=StyleBoxFlat.new()
		s.bg_color=col
		s.set_corner_radius_all(r)
		if edge.a>0:
			s.set_border_width_all(1)
			s.border_color=edge
		styles[id]=s
	draw_style_box(styles[id],Rect2(x,y,w,h))

func poly(pts:Array,ink:Color):
	draw_colored_polygon(PackedVector2Array(pts),ink)

func path(pts:Array,ink:Color,w:float=3):
	draw_polyline(PackedVector2Array(pts),ink,w,true)

func diamond(p:Vector2,r:float,col:Color):
	poly([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)],col)

func arrow(p:Vector2,rot:float,r:float,color:Color):
	poly([p+Vector2(0,-r).rotated(rot),p+Vector2(0.8*r,0.8*r).rotated(rot),p+Vector2(0,0.5*r).rotated(rot),p+Vector2(-0.8*r,0.8*r).rotated(rot)],color)

func btn(key:String,name_text:String,x:float,y:float,w:float,h:float,active:bool=false,sz:int=25):
	var col:Color=SUN if active else Color("182e41")
	panel(x,y,w,h,col,10,Color("ffffff26"))
	txt(name_text,x+w*0.5,y+h*0.5-1,sz,NIGHT if active else PAPER,FONT,1,w-18)
	pieces[key]=Rect2(x,y,w,h)

func timer(s:float)->String:
	return "%02d:%05.2f"%[int(s/60.0),fmod(s,60)]

func coord(pos:Vector3)->Vector2:
	return Vector2(pos.x,pos.z)

func draw_curved_vitals(cent:Vector2,r:float):
	var hp_ratio:float=clampf(g.player.health/100.0,0.0,1.0)
	var armor_ratio:float=clampf(float(g.services11.read_flag("player_armor",0.0))/100.0,0.0,1.0)
	var rim:float=r+8.0
	# Left curved arc: HP (bottom-left up toward top-left)
	draw_arc(cent,rim,PI*0.62,PI*1.38,28,Color("0a1720cc"),6.0,true)
	if hp_ratio>0.01:
		var hp_col:Color=RED if hp_ratio<0.35 else SEA
		draw_arc(cent,rim,PI*1.38-PI*0.76*hp_ratio,PI*1.38,28,hp_col,4.5,true)
	# Right curved arc: Armor (bottom-right up toward top-right)
	draw_arc(cent,rim,-PI*0.38,PI*0.38,28,Color("0a1720cc"),6.0,true)
	if armor_ratio>0.01:
		draw_arc(cent,rim,PI*0.38-PI*0.76*armor_ratio,PI*0.38,28,Color("5ec8ff"),4.5,true)

func draw_minimap():
	var p:=coord(g.player.position)
	if g.indoor>=0:
		panel(32,26,162,132,GLASS,16)
		txt("INDOORS",113,52,20,SEA,FONT,1)
		txt(g.city.shop_registry.title(g.shop200.active_id) if g.indoor==g.shop200.ROOM_ID else DB.PLACES[g.indoor],113,82,21,PAPER,FONT,1,144)
		if g.indoor==5:
			if g.campus.current==0 and not g.campus.travelling:btn("door","DOOR",49,101,128,43)
			else:txt("LEVEL "+str(g.campus.current+1),113,122,21,SEA,FONT,1)
		else:btn("door","DOOR",49,101,128,43)
		return
	var cent:=Vector2(113,107)
	minimap_h.draw(self,cent,77.)
	draw_curved_vitals(cent,77.)
	var value:="MAP"
	if nav_h.current_target!=nav_h.INVALID:
		value="MAP  /  "+meters(nav_h.route_distance)
		if nav_h.pos(g.player.position).distance_to(nav_h.current_target)<12.:value="MAP  /  ARRIVED"
	panel(32,183,162,24,NIGHT,8)
	txt(value,113,195,17,SEA,FONT,1,151)
	pieces["map"]=Rect2(28,20,172,190)
	if g.police_ai.wanted_stars>0:
		var stars:String="★".repeat(g.police_ai.wanted_stars)+"☆".repeat(maxi(0,5-g.police_ai.wanted_stars))
		panel(32,306,162,36,Color("3b1218"),8,Color("ff6a55aa"))
		txt(stars,113,318,16,SUN,FONT,1,152)
		txt(g.police_ai.state_name(),113,334,11,PAPER,FONT,1,152)

func point_to_waypoint_h():
	if not nav_h.has_waypoint() or g.indoor>=0:return
	var dest:Vector2=nav_h.waypoint
	var gap:=nav_h.pos(g.player.position).distance_to(dest)
	if gap<12.:return
	var target:=Vector3(dest.x,g.city.layout.surface(Vector3(dest.x,0,dest.y))+1.8,dest.y)
	var cam:Camera3D=g.player.camera
	var p:=cam.unproject_position(target)
	if cam.is_position_behind(target):
		var local:=cam.to_local(target)
		p=Vector2(65 if local.x<0 else W-65,C.y)
	p=p.clamp(Vector2(52,226),Vector2(W-52,H-220))
	diamond(p,11,Color("0a2438"))
	diamond(p,8,Color("78dbe8"))
	panel(p.x-49,p.y-43,98,26,NIGHT,7)
	txt(meters(gap),p.x,p.y-30,18,SEA,FONT,1)
func point_to_goal():
	var cam:Camera3D=g.player.camera
	var pt:Vector3=g.objective()+Vector3(0,2.48+0.091*sin(ui_t*3),0)
	if g.gap()<2.3:return
	var pos:=cam.unproject_position(pt)
	if cam.is_position_behind(pt):
		var dir:Vector3=cam.to_local(pt)
		pos=Vector2(65 if dir.x<0 else W-65,C.y)
	pos=pos.clamp(Vector2(52,174),Vector2(W-52,H-223))
	var label:String=meters(g.gap())
	panel(pos.x-37,pos.y-55,74,32,NIGHT,7)
	txt(label,pos.x,pos.y-39,20,SUN,FONT,1)
	diamond(pos,18,NIGHT)
	diamond(pos,15,SUN)
	diamond(pos,6,NIGHT)
	poly([pos+Vector2(-6,20),pos+Vector2(6,20),pos+Vector2(0,27)],SUN)

func place(k:String,pos:Vector2,r:float)->Vector2:
	var p:Vector2=g.auto_hud.get(k,pos/Vector2(W,H))*Vector2(W,H)
	p=p.clamp(Vector2(r+15,107+r),Vector2(W-r-15,H-r-11))
	button_places[k]=p
	pieces[k]=Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r)
	return p

func btn_scale_h(k:String)->float:
	var sizes:Dictionary=g.auto_hud.get("sizes",{})
	return clampf(float(sizes.get(k,1.0)),0.25,2.00)

func _apply_edit_slider(px:float)->void:
	if edit_slider_rect.size.x<=1.0:return
	var t:float=clampf((px-edit_slider_rect.position.x)/edit_slider_rect.size.x,0.0,1.0)
	var sizes:Dictionary=g.auto_hud.get("sizes",{})
	sizes[edit_selected_btn]=snappedf(lerpf(0.25,2.00,t),0.01)
	g.auto_hud["sizes"]=sizes

func orb(k:String,pos:Vector2,r:float,word:String,on:bool=false,col:Color=SEA):
	r*=control_scale_h*btn_scale_h(k)
	var p:=place(k,pos,r)
	var active:bool=on or keys.has(k) or moving==k
	draw_circle(p,r+2,Color(0.02,0.05,0.09,0.32),true,-1,true)
	draw_circle(p,r,col if active else Color(0.013,0.046,0.098,0.63),true,-1,true)
	draw_arc(p,r-0.7,0,TAU,55,PAPER if active else Color("e0f8ff99"),1.6,true)
	if k=="fist97" and g.cases.counter10>0:draw_arc(p,r+6,-PI*.5,-PI*.5+TAU*g.cases.counter10/.84,36,SUN,4,true)
	var fg:Color=NIGHT if active else PAPER
	if k=="jump":
		path([p+Vector2(-12,-5),p+Vector2(0,-17),p+Vector2(12,-5)],fg,3)
		path([p+Vector2(0,-16),p+Vector2(0,2)],fg,3)
		txt("JUMP",p.x,p.y+16,17,fg,FONT,1)
	elif k=="gas" or k=="brake":
		for i in 3:
			path([p+Vector2(-12+i*12,-18),p+Vector2(-12+i*12,2)],fg,4)
		txt(word,p.x,p.y+20,19,fg,FONT,1)
	elif k in ["left","right","steer_left","steer_right"]:
		var s:float=1.0 if k in ["right","steer_right"] else -1.0
		path([p+Vector2(-s*13,0),p+Vector2(s*12,0)],fg,3)
		path([p+Vector2(1*s,-11),p+Vector2(s*12,0),p+Vector2(1*s,11)],fg,3)
	else:txt(word,p.x,p.y-1,22 if r>40 else 16,fg,FONT,1,1.64*r)

func controls(driving:bool,edit:bool):
	var car=g.player.ride
	var base:=Vector2(163,H-149)
	if not driving:base=place("stick",base,89*control_scale_h)
	if driving:
		if wheel_h:
			var wr:=84.*control_scale_h
			var wp:=place("wheel",Vector2(157,H-144),wr)
			draw_circle(wp,wr,SHADE,true,-1,true)
			draw_arc(wp,wr-3.,0,TAU,64,PAPER,6.,true)
			var rotation_angle:=stick.x*1.35
			for a in [0.,TAU/3.,TAU*2./3.]:
				var v:=Vector2(0,-wr+14).rotated(a+rotation_angle)
				draw_line(wp,wp+v,PAPER,6.,true)
			draw_circle(wp,21.,Color("1b2f40"),true,-1,true)
		else:
			orb("steer_left",Vector2(89,H-138),58,"",down("steer_left"))
			orb("steer_right",Vector2(226,H-138),58,"",down("steer_right"))
		orb("gas",Vector2(W-99,H-119),61,"GAS",false,SEA)
		orb("brake",Vector2(W-225,H-110),50,"BRAKE",false,RED)
		orb("rev",Vector2(W-333,H-91),39,"REV")
		orb("hand",Vector2(W-201,H-220),41,"DRIFT",false,SUN)
		if edit or (g.vehicle_rig_v!=null and g.vehicle_rig_v.has_boost()):
			orb("boost_h",Vector2(W-96,H-356),36,"BOOST",g.vehicle_rig_v!=null and g.vehicle_rig_v.boost_timer>0.0,SUN)
		orb("exit",Vector2(W-96,H-265),39,"JOBS" if g.jobs.active() else "EXIT")
		orb("left",Vector2(86,H-302),32,"",car!=null and car.indicator==-1,SUN)
		orb("right",Vector2(239,H-302),32,"",car!=null and car.indicator==1,SUN)
		orb("light",Vector2(163,H-323),34,"LIGHT",car!=null and car.lamps,SUN)
		orb("horn",Vector2(321,H-163),36,"HORN")
	else:
		draw_circle(base,89*control_scale_h,SHADE,true,-1,true)
		draw_arc(base,88*control_scale_h,0,TAU,70,Color("f5fcffc4"),1.9,true)
		draw_arc(base,65*control_scale_h,0,TAU,70,Color("f5fcff48"),1.5,true)
		for i in 4:
			var a:float=i*PI/2
			arrow(base+Vector2(0,-76*control_scale_h).rotated(a),a,5,PAPER)
		draw_circle(base+stick*60*control_scale_h,36*control_scale_h,Color("ebfbffbb"),true,-1,true)
		draw_circle(base+stick*60*control_scale_h,28*control_scale_h,Color("ffffff70"),false,2,true)
		var talk:bool=g.can_talk()
		var near_car=g.player.near_vehicle()
		var action:String=g.action_label()
		orb("use",Vector2(W-205,H-145),53,action,talk or near_car!=null,SUN)
		orb("pulse97",Vector2(W-202,H-263),42,"FIRE",false,RED)
		orb("fist97",Vector2(W-311,H-188),40,"ACTION")
		orb("jump",Vector2(W-91,H-207),44,"JUMP")
		orb("low",Vector2(W-95,H-87),36,"DUCK",g.player.crouch)
		orb("sprint",Vector2(W-302,H-75),39,"RUN",g.player.sprint)
		# On-foot quick buttons: AIM/SCOPE, GUN WHEEL, SKILL, and THROWABLES (Grenade / Flashbang / Smoke)
		var scope_lbl:String="SCOPE" if (g.arsenal_w!=null and g.arsenal_w.has_scope()) else "AIM"
		var scope_on:bool=g.arsenal_w!=null and (g.arsenal_w.scope_active or g.arsenal_w.ads_active)
		orb("scope_toggle_h",Vector2(W-302,H-296),33,scope_lbl,scope_on,SEA)
		orb("weapon_wheel_h",Vector2(W-402,H-102),33,"GUN",weapon_wheel_open,SUN)
		orb("skill_quick_h",Vector2(W-402,H-188),33,"SKILL",false,SUN)
		if g.get("arsenal_w")!=null:
			var tid:String=g.arsenal_w.selected_throwable_id()
			var tcnt:int=int(g.arsenal_w.throwable_count(tid))
			var tlbl:String=("GREN" if tid=="grenade_arc" else ("FLASH" if tid=="flashbang_arc" else "SMOKE"))+"×"+str(tcnt)
			orb("throw_use_h",Vector2(W-402,H-276),34,tlbl,tcnt>0,Color("f97316"))
			orb("throw_cyc_h",Vector2(W-468,H-276),22,"↻",false,SEA)
			# GTA-5 Style Center Aim Crosshair when holding a firearm on foot (not in full sniper scope)
			var acat:String=g.arsenal_w.active_category()
			if acat in ["PISTOL","SMG","AR","SHOTGUN","SNIPER","MARKSMAN"] and not g.arsenal_w.scope_active and not weapon_wheel_open:
				var aim_col:Color=Color("38bdf8") if g.arsenal_w.ads_active else Color("ffffff")
				var gap:float=5.0 if g.arsenal_w.ads_active else 9.0
				for d in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
					draw_line(C+d*gap,C+d*(gap+8.0),Color(0,0,0,0.70),3.4,true)
					draw_line(C+d*gap,C+d*(gap+8.0),aim_col,1.6,true)
				draw_circle(C,2.6,Color(0.0,0.0,0.0,0.75))
				draw_circle(C,1.5,aim_col)
	if g.get("arsenal_w")!=null:
		if float(g.arsenal_w.flash_stun_timer)>0.0:
			var fa:float=clampf(float(g.arsenal_w.flash_stun_timer)/1.6,0.0,0.85)
			rect(0,0,W,H,Color(1.0,1.0,0.96,fa))
		if float(g.arsenal_w.smoke_cloud_timer)>0.0:
			var sa:float=clampf(float(g.arsenal_w.smoke_cloud_timer)/6.0,0.12,0.42)
			rect(0,0,W,H,Color(0.74,0.80,0.86,sa))
			panel(C.x-105,H-128,210,30,Color("0f172ad9"),8,Color("94a3b8"))
			txt("💨 SMOKE COVER  %.1fs"%float(g.arsenal_w.smoke_cloud_timer),C.x,H-109,12,Color("e2e8f0"),FONT,1)
		if float(g.arsenal_w.grenade_blast_timer)>0.0:
			var ga:float=clampf(float(g.arsenal_w.grenade_blast_timer)/0.55,0.0,1.0)
			draw_arc(C,minf(W,H)*(0.52-ga*0.38),0,TAU,48,Color(1.0,0.62,0.15,ga),6.0,true)
	if edit:
		for key in button_places:
			var bc:Vector2=button_places[key]
			draw_arc(bc,pieces[key].size.x*0.5+5,0,TAU,67,SUN if key==edit_selected_btn else SEA,2.5 if key==edit_selected_btn else 1.8,true)

func veil():
	rect(0,0,W,H,Color("040e1ac9"))

func header(title_text:String,sub:String,w:float=820,h:float=510):
	veil()
	var x:=C.x-w/2
	var y:=C.y-h/2
	panel(x,y,w,h,NIGHT,22,Color("ffffff2a"))
	txt(title_text,x+37,y+48,45,PAPER,ITALIC)
	txt(sub,x+38,y+91,19,SEA)
	btn("close","BACK",x+w-133,y+29,99,46,false,21)
	rect(x+37,y+118,w-74,1,Color("ffffff30"))

func customize():
	rect(0,0,W,H,Color("06122188"))
	panel(20,18,W-40,92,GLASS)
	txt("CUSTOM HUD",42,46,24,SUN,ITALIC)
	txt("বোতাম সিলেক্ট করে স্লাইডার টেনে সাইজ বদলাও (25%-200%) • "+edit_selected_btn.to_upper(),42,80,13,PAPER,bn)
	var cur_sz:float=btn_scale_h(edit_selected_btn)
	var sx:float=W-885.0
	var sy:float=56.0
	var sw:float=240.0
	edit_slider_rect=Rect2(sx,sy-16.0,sw,32.0)
	var frac:float=clampf((cur_sz-0.25)/1.75,0.0,1.0)
	txt("SIZE  %d%%"%roundi(cur_sz*100.0),sx+sw*0.5,33,15,SEA,FONT,1)
	panel(sx,sy-5.0,sw,10.0,Color("0f172a"),5,Color("ffffff33"))
	panel(sx,sy-5.0,maxf(10.0,sw*frac),10.0,SUN,5)
	draw_circle(Vector2(sx+sw*frac,sy),13.0,PAPER,true,-1,true)
	draw_arc(Vector2(sx+sw*frac,sy),13.0,0,TAU,24,SUN,2.5,true)
	txt("25%",sx-6.0,sy+22.0,11,SKY,FONT,0)
	txt("200%",sx+sw+4.0,sy+22.0,11,SKY,FONT,2)
	btn("edit_sens_dn","SENS -",W-612,34,82,48,false,15)
	txt("%.2f"%float(g.sensitivity),W-496,58,15,SUN,FONT,1)
	btn("edit_sens_up","SENS +",W-462,34,82,48,false,15)
	btn("flip","DRIVE" if layout_drive else "FOOT",W-370,34,102,48,false,17)
	btn("reset","RESET",W-260,34,106,48,false,18)
	btn("done","SAVE",W-146,34,118,48,true,19)
	controls(layout_drive,true)


func back():
	if g.mode=="meet_friend":g.switch("play");return
	if g.mode=="bus_o":
		g.transport_bus_o.handle("close",self)
		return
	if not g.transport_bus_o.riding_bus.is_empty():
		g.switch("play" if g.mode=="pause" else "pause")
		return
	if g.mode!="cinema98" and g.film!=null and g.film.is_video_playing():
		g.film.stop_video();return
	if g.mode=="vehicle_g":g.switch("play");return
	if g.mode=="controls_h":g.switch("settings");return
	if g.mode=="quick_h":g.switch("play");return
	if g.mode in ["shop21","shop21_pay","property23","character_f"]:g.switch("play");return
	if g.mode=="street_chat19":g.traffic.residents.command("close");return
	if g.mode=="campus_chat18":g.campus.activity_ai.command("close");return
	if g.mode=="venue_chat_i":g.interiors20.venue_ai.command("close");return
	if g.mode=="recreation16":g.recreation.close();return
	if g.mode=="profiles":
		if phone_ui_v.screen!="home":phone_ui_v.screen="home"
		elif lobby_ui_v.return_to_title:
			lobby_ui_v.return_to_title=false
			g.switch("title")
		else:g.switch("play")
		return
	if g.mode=="city10":g.plus.back();return
	if g.mode=="journey99":g.trip.back();return
	if g.mode=="cinema98":g.film.finish();return
	if g.mode=="scene94":g.life.finish();return
	if g.mode=="handoff":g.life.command("redo");return
	match g.mode:
		"thanks":command("donejob")
		"title":
			if lobby_ui_v.drawer!="":lobby_ui_v.drawer=""
			elif is_inside_tree():get_tree().quit()
		"splash","loading":return
		"play":g.switch("pause")
		"finish":g.free_play()
		"edit":
			g.auto_hud=old_layout.duplicate(true)
			g.switch("settings")
		"map":g.switch(previous_menu)
		"call":g.end_call()
		"camera":g.close_camera()
		"gallery":g.open_phone()
		"replay":g.switch("gallery")
		"cinema_archive_h":g.switch("book")
		"book":g.switch(notebook)
		"settings":
			if lobby_ui_v.return_to_title:
				lobby_ui_v.return_to_title=false
				g.switch("title")
			else:
				g.switch("pause")
		"dialogue":g.next_line()
		"task":
			g.side=false
			g.challenge=""
			g.switch("play")
		_:g.switch("play")

func command(k:String):
	if k=="friend_job" and g.mode=="meet_friend":
		g.switch("play")
		if contact!=g.player.identity and g.local98.can_meet():
			g.caller=contact
			g.receive_call()
		return
	var bus_service=g.transport_bus_o
	if g.mode=="bus_o":
		bus_service.handle(k,self)
		return
	if not bus_service.riding_bus.is_empty():
		if k=="bus_off_h":bus_service.get_off_bus()
		elif k in ["pause","resume","close"]:back()
		return
	if k=="bus_cancel":
		bus_service.remove_bus()
		return
	if k=="bus_open" or k.begins_with("bus_pin_"):
		if not bus_service.waiting.is_empty():
			g.toast("Cancel your wait first")
			return
		var key:String=k.trim_prefix("bus_pin_") if k!="bus_open" else ""
		bus_service.open_menu(g.mode,key)
		return
	if k.begins_with("ph_") and phone_ui_v.handle_command(self,k):return
	if (k.begins_with("lobby_") or k.begins_with("guide_")) and lobby_ui_v.handle_command(self,k):return
	if k=="scope_zoom_h" and g.get("arsenal_w")!=null:g.arsenal_w.cycle_scope_zoom();return
	if k=="scope_exit_h" and g.get("arsenal_w")!=null:g.arsenal_w.toggle_scope(false);return
	if k=="scope_toggle_h" and g.get("arsenal_w")!=null:g.arsenal_w.toggle_scope(false);return
	if k=="throw_use_h" and g.get("arsenal_w")!=null:g.arsenal_w.use_throwable(g.arsenal_w.selected_throwable_id());return
	if k=="throw_cyc_h" and g.get("arsenal_w")!=null:g.arsenal_w.cycle_throwable();return
	if k=="boost_h" and g.get("vehicle_rig_v")!=null:g.vehicle_rig_v.trigger_boost();return
	if k=="radio_pwr_h" and g.get("car_radio_v")!=null:g.car_radio_v.toggle_power();return
	if k=="radio_ch_h" and g.get("car_radio_v")!=null:g.car_radio_v.next_channel();return
	if k=="radio_prev_h" and g.get("car_radio_v")!=null:g.car_radio_v.prev_track();return
	if k=="radio_next_h" and g.get("car_radio_v")!=null:g.car_radio_v.next_track();return
	if k=="bounty_engage_h" and g.get("bounty_system_v")!=null:g.bounty_system_v.engage_active_bounty();return
	if k=="stop_video_h":
		if g.film!=null:g.film.stop_video()
		return
	if k=="edit_sz_dn" or k=="edit_sz_up":
		var sizes:Dictionary=g.auto_hud.get("sizes",{})
		var delta:float=0.10 if k=="edit_sz_up" else -0.10
		sizes[edit_selected_btn]=clampf(float(sizes.get(edit_selected_btn,1.0))+delta,0.25,2.00)
		g.auto_hud["sizes"]=sizes
		return
	if k=="edit_sens_dn" or k=="edit_sens_up":
		var sdelta:float=0.10 if k=="edit_sens_up" else -0.10
		g.sensitivity=clampf(float(g.sensitivity)+sdelta,0.50,2.20)
		return
	if k=="weapon_wheel_h":
		weapon_wheel_open=not weapon_wheel_open
		return
	if k.begins_with("wheel_eq_") and g.get("arsenal_w")!=null:
		var slot_cat:=k.substr(9)
		if slot_cat=="UNARMED":
			g.arsenal_w.set_unarmed()
			g.toast("খালি হাত (Unarmed)")
		elif slot_cat=="TACTICAL":
			g.arsenal_w.cycle_throwable()
		else:
			var eid:String=g.arsenal_w.equipped_id(slot_cat)
			if not eid.is_empty():
				g.arsenal_w.equip(eid)
		weapon_wheel_open=false
		return
	if k=="heal_tray_h":
		heal_tray_open=not heal_tray_open
		return
	if k=="heal_med_h" and g.events_login_v!=null:
		g.events_login_v.use_item("medicine",g.player); heal_tray_open=false; return
	if k=="heal_vac_h" and g.events_login_v!=null:
		g.events_login_v.use_item("vaccine",g.player); heal_tray_open=false; return
	if k=="heal_inj_h" and g.events_login_v!=null:
		g.events_login_v.use_item("injection",g.player); heal_tray_open=false; return
	if k=="events_quick_h":g.plus.open("events");return
	if k=="fan_accept_h" and g.civic_tv_v!=null:
		if g.player!=null and g.player.ride!=null:
			g.player.ride.speed=0.0
		g.civic_tv_v.fulfill_fan_request(); return
	if k=="fan_decline_h" and g.civic_tv_v!=null:
		g.civic_tv_v.decline_fan_request(); return
	if k=="civic_open_h":g.plus.open("services");return
	if k=="cancel_study_i" and g.mode=="play":g.campus.activity_ai.clear_plan();g.toast("Study meetup cancelled.");return
	if k=="cancel_meetup_i" and g.mode=="play":g.traffic.residents.cancel_meetup();g.toast("Neighbourhood walk cancelled.");return
	if k.begins_with("nav_h_") and g.mode=="map":
		var action:=k.substr(6)
		if action=="clear":marked_side={};nav_h.clear_waypoint();map_overlay_h.clear_selection()
		elif action=="zin":map_overlay_h.set_zoom(map_overlay_h.zoom_factor*1.28)
		elif action=="zout":map_overlay_h.set_zoom(map_overlay_h.zoom_factor/1.28)
		elif action=="list":map_overlay_h.show_side_list=not map_overlay_h.show_side_list
		elif action=="here":
			verbose_map=false
			map_overlay_h.set_zoom(1.)
			map_focus_h=nav_h.pos(nav_h.origin())
		elif action.is_valid_int():
			var i:=int(action)
			if i>=0 and i<g.SPOTS.size():
				var sp:=coord(g.SPOTS[i])
				nav_h.set_waypoint(sp,DB.PLACES[i])
				map_overlay_h.selected_spot=i
				map_overlay_h.selected_territory={}
				map_overlay_h.selected_info=map_overlay_h.build_spot_info(i,DB.PLACES[i],nav_h.pos(nav_h.origin()),sp)
				if not verbose_map:map_focus_h=sp
		return
	if g.mode=="controls_h":
		match k:
			"close":g.switch("settings")
			"h_heading":heading_h=not heading_h;save_h("heading",heading_h)
			"h_steer":wheel_h=not wheel_h;save_h("wheel",wheel_h)
			"h_size":control_scale_h=.85 if control_scale_h>1.1 else (1. if control_scale_h<.9 else 1.15);save_h("scale",control_scale_h)
			"h_camera":camera_h_cycle()
			_:pass
		return
	if g.mode=="quick_h":
		if k=="close":g.switch("play");return
		if k=="legacy_quick_h":g.switch("quick");return
		if k=="services_quick_h":g.plus.open("home");return
		if not k.begins_with("qa_h_"):return
		var action:=k.substr(5)
		if not quick_h.valid(g,action):return
		g.switch("play")
		match action:
			"nav":open_h_map()
			"camera":camera_h_cycle();recenter_h()
			"life":g.life.open()
			"phone":g.open_phone()
			"interact":g.interact()
			"crew":
				if g.character_f.eligible():g.character_f.open()
			_:pass
		return
	if k=="camera_reset_h" and g.mode=="play":recenter_h();return
	if k=="controls_h" and g.mode=="settings":g.switch("controls_h");return
	if g.mode=="vehicle_g":
		if k=="vehicle_g_done":g.switch("play")
		return
	if g.mode=="character_f":g.character_f.command(k);return
	if k=="characters_f":g.character_f.open();return
	if k=="skill_quick_h":
		if g.character_f.eligible() and g.character_f.abilities.activate(g.character_f.seconds()):
			g.toast("Skill active: "+g.character_f.LABELS[g.player.identity])
		else:
			g.toast("Skill cooling down / unavailable")
		return
	if g.mode=="property23":g.property23.command(k);return
	if g.mode=="shop21":g.shop21.command(k);return
	if g.mode=="shop21_pay":return
	if g.campus.travelling:return
	if g.mode=="lift14":
		if k=="close":g.switch("play")
		elif k.begins_with("lift14_"):g.campus.request(int(k.substr(7)))
		return
	if g.mode=="campus_chat18":g.campus.activity_ai.command(k);return
	if g.mode=="venue_chat_i":g.interiors20.venue_ai.command(k);return
	if g.mode=="street_chat19":g.traffic.residents.command(k);return
	if g.mode=="recreation16":g.recreation.command(k);return
	if g.mode=="city10":g.plus.command(k);return
	if k=="services10":g.plus.open();return
	if g.mode=="journey99":g.trip.command(k);return
	if k=="tour99":g.trip.open(g);return
	if k=="arcade98" and g.indoor==22:g.switch("arcade98");return
	if k.begins_with("arc98_"):g.local98.equip(int(k.substr(6)));return
	if k=="range98":g.launch("aim",true);return
	if k=="replay_chapter_g" and g.mode=="book":g.film.replay_chapter(g.film.pages[book_page][0]);return
	if k=="arrival_archive_h" and g.mode=="book":g.switch("cinema_archive_h");return
	if k.begins_with("arrival_replay_h_") and g.mode=="cinema_archive_h":
		g.film.replay_metro(int(k.substr(17)));return
	if k=="skip98" and g.mode=="cinema98":g.film.advance();return
	if k=="take98":g.get_in();return
	if k=="help98" and g.local98.danger():
		g.local98.end_night()
		g.toast("পুলিশে খবর দিয়েছো • ছিনতাইকারী পালিয়েছে")
		return
	if k=="files98":g.switch("files98");return
	if k=="drop98":g.cases.end();g.switch("play");return
	if k.begins_with("case98_"):
		var chosen:=int(k.substr(7))
		if g.cases.current()<0:g.cases.begin(chosen)
		else:g.toast("আগের কাজ শেষ করো অথবা LEAVE CASE চাপো")
		return
	if g.local98.command(k):return
	if k=="look94":
		classic=not classic
		g.prefs.set_value("game","classic94",classic)
		if g.save_enabled:g.save()
		return
	if k=="life":g.life.open();return
	if k.begins_with("l_"):g.life.command(k.substr(2));return
	var pl=g.player
	var car=pl.ride
	if k not in ["horn","next","hit"]:g.sound.play("click")
	if k=="fire":
		if g.mode=="task" and g.challenge=="aim" and cursor_pos.distance_to(challenge_pos)<55.+4.*int(g.inventory.get("light98",0)):attempt(0)
		else:g.sound.play("click")
		return
	if k=="target":
		cursor_pos=challenge_pos
		return
	if k.begins_with("clip_"):
		g.replay_id=int(k.substr(5));g.replay_frame=0;replay_t=0.;replay_loaded=-1;replay_texture=null;g.switch("replay");return
	if k.begins_with("startjob"):
		g.jobs.begin(g,int(k.substr(8)))
		return
	if k.begins_with("warp"):return
	if k.begins_with("auto"):
		g.select_car(int(k.substr(4)))
		return
	if k.begins_with("story_"):
		g.choose(int(k.substr(6)))
		return
	if k.begins_with("face"):
		contact=int(k.substr(4))
		g.sound.stop_talk()
		return
	if k.begins_with("ans") and k.substr(3).is_valid_int() and g.mode=="task":
		attempt(int(k.substr(3)))
		return
	if k.begins_with("fun_"):
		g.launch(k.substr(4),true)
		return
	match k:
		"jobs":g.switch("jobs")
		"donejob":
			g.jobs.cancel()
			g.switch("play")
			g.hint_left=0
		"story":
			var current:Dictionary=g.red_vs_blue_w.current_main_mission()
			if current.is_empty():
				lobby_ui_v.return_to_title=true
				g.plus.open("missions")
			else:
				g.launch_campaign(str(current.id),false,true)
		"free":g.begin(false)
		"skip":return
		"pause":g.switch("pause")
		"side_map":
			open_h_map()
			verbose_map=true
			map_focus_h=Vector2.ZERO
			map_overlay_h.set_zoom(1.)
		"quick":g.switch("quick_h")
		"resume":g.switch("play")
		"close":back()
		"exit":
			if g.jobs.active():g.switch("jobs")
			else:g.interact()
		"pulse97","fist97":g.action97(k=="pulse97")
		"use":g.interact()
		"board":g.get_in()
		"visit":g.switch("place")
		"next":g.next_line()
		"advance":g.next_episode()
		"explore":g.free_play()
		"book":
			if g.mode!="finish":
				g.plus.open("missions")
				return
			notebook=g.mode
			book_page=g.film.page(g.index)
			g.switch("book")
		"bprev","bnext":book_page=posmod(book_page+(1 if k=="bnext" else -1),g.film.pages.size())
		"mnext","mprev":map_page=posmod(map_page+(1 if k=="mnext" else -1),5)
		"fnext","fprev":fleet_page=posmod(fleet_page+(1 if k=="fnext" else -1),3)
		"map":open_h_map()
		"zoom":
			verbose_map=not verbose_map
			map_overlay_h.set_zoom(1.)
			map_focus_h=Vector2.ZERO if verbose_map else (nav_h.waypoint if nav_h.has_waypoint() else nav_h.pos(nav_h.origin()))
		"track":
			var goal:int=g.goal_id()
			if goal>=0 and goal<g.SPOTS.size():
				nav_h.set_waypoint(coord(g.SPOTS[goal]),DB.PLACES[goal])
				g.switch("play")
		"phone":g.open_phone()
		"call":g.call_pal(contact)
		"answercall":g.receive_call()
		"hangup":g.end_call()
		"reply_yes":g.reply_call(true)
		"reply_later":g.reply_call(false)
		"self_reel":g.toggle_self_reel()
		"camera":g.open_camera(false)
		"photo":g.capture_photo()
		"record":
			if g.camera_recording:
				if g.camera_return=="mission":g.camera_recording=false;g.camera_progress=0.
				else:g.finish_recording()
			else:
				g.camera_recording=true
				g.record_frames.clear()
		"gallery":g.switch("gallery")
		"eat":g.eat_fruit()
		"fruit":g.purchase("fruit",25)
		"buyoutfit":g.purchase("outfit",120)
		"hospital":
			g.purchase("hospital",65)
			g.switch("play")
		"metro":g.metro()
		"sit":g.sit_here()
		"hearing":g.transition(19)
		"verdict_accept":g.close_case(true)
		"verdict_explain":g.close_case(false)
		"sleep":
			g.player.hero.lying=true
			g.life.sleep_in()
			g.player.health=100
			g.player.stamina=100
			if g.indoor>=0:g.player.position=g.ROOM+Vector3(-7,.75,1)
			g.lighting()
			g.switch("play")
		"fish":g.launch("fish",true)
		"ig":g.life.open(7)
		"fb":g.life.open(8)
		"social":g.go_contact()
		"cancel_contact":g.clear_contact()
		"call_go":
			g.end_call()
			g.go_contact()
		"meet":
			if g.story:
				g.toast("গল্পের চরিত্র এই মিশনে নির্ধারিত")
				return
			if contact==g.player.identity:return
			g.friend=contact
			g.arrange()
			g.switch("play")
			g.toast(CP.NAMES[contact]+" এখন তোমার সাথে")
		"solo":
			g.friend=-1
			g.arrange()
			g.switch("play")
		"kit":
			for j in range(1,27):
				var next_look:int=(g.kit+j)%26
				if next_look<3 or (next_look<6 and g.local98.owned(next_look)) or (next_look>=6 and g.services11.quantity(pl.identity,"shop21_clothing_"+str(next_look-6))>0):
					g.kit=next_look
					break
			g.wardrobes[pl.identity]=g.kit
			pl.hero.change_kit(g.kit)
			g.save()
		"fleet":
			fleet_page=floori(g.picked/6.)
			g.switch("fleet")
		"fix":
			g.repair()
			g.switch("play")
		"restart":
			if g.story:g.choose(g.index)
			else:g.plus.open("missions")
		"return":g.transition(-2)
		"toggle":
			if g.story:g.free_play()
			else:g.begin(true)
		"door":g.transition(-4)
		"inside":g.transition(-3)
		"drink":
			if g.coins<10:g.switch("play");g.toast("চায়ের দাম ১০ টাকা");return
			g.services11.spend(10)
			g.life.state.visits+=1
			g.challenge=""
			g.make_tea_stage()
			g.life.scene("tea",9.3)
			g.sound.say("","আজও আগের মতো চা দেব?" if g.life.state.visits>1 else "এই নাও গরম চা।",1)
			g.save()
		"rest":
			g.life.sleep_in()
			pl.health=100
			pl.stamina=100
			g.lighting()
			g.switch("play")
			g.toast("সকাল হয়েছে • শরীর এখন চাঙ্গা")
		"task":
			g.launch(g.episode.task,false)
		"voices":
			g.sound.voice_level=(g.sound.voice_level+1)%3
			g.save()
		"effects":
			g.sound.fx_level=(g.sound.fx_level+1)%3
			g.save()
		"hit":attempt(0)
		"sport_move":sports.skill_move()
		"sport_style":sports.alternative=not sports.alternative
		"pass_ball":sports.kick(true)
		"shoot_ball":sports.kick(false)
		"bat_hit":sports.cricket_hit()
		"fish_hit":sports.reel98()
		"resetgame":game_start()
		"quit":
			g.save()
			if is_inside_tree():get_tree().quit()
		"jump":
			if not car:pl.jump_button=true
		"low":
			pl.crouch=not pl.crouch
			pl.sprint=false
		"sprint":
			pl.sprint=not pl.sprint
			pl.crouch=false
		"light":
			if car:car.lamps=not car.lamps
		"left","right":
			if car:
				var choice:=1 if k=="right" else -1
				car.indicator=0 if car.indicator==choice else choice
				car.blink=0.0
		"horn":
			if car:g.sound.play("horn")
		"weather":
			g.weather=(g.weather+1)%3
			g.lighting()
		"time":
			g.life.advance(fposmod([8.0,15.42,18.5,22.0][(period()+1)%4]-g.clock,24.))
			g.lighting()
		"settings":g.switch("settings")
		"profiles":g.open_phone()
		"edit":
			old_layout=g.auto_hud.duplicate(true)
			layout_drive=car!=null
			g.switch("edit")
		"flip":layout_drive=not layout_drive
		"done":
			g.save()
			g.switch("settings")
		"reset":g.auto_hud.clear()
		"quality":
			g.quality_mode((g.quality+1)%4)
			g.save()
		"blur":
			g.set_motion_blur((g.blur_level+1)%4)
		"audio":
			g.sound.volume(not g.sound.sound_on)
			g.save()
		"sens":
			g.sensitivity=1.30 if g.sensitivity==1.0 else (1.65 if g.sensitivity==1.30 else (0.7 if g.sensitivity>1.4 else 1.0))
			g.save()

func meters(dist:float)->String:
	return "%.1f km"%(dist*.001) if dist>=1000 else "%d m"%roundi(dist)

func bn_btn(key:String,label:String,x:float,y:float,w:float,h:float,on:bool=false,px:int=21):
	panel(x,y,w,h,SUN if on else Color("182e41"),10,Color("ffffff28"))
	txt(label,x+w*.5,y+h*.5-1,px,NIGHT if on else PAPER,bn,1,w-18)
	pieces[key]=Rect2(x,y,w,h)

func para(t:String,x:float,y:float,w:float,px:int=22,lines:int=3,col:Color=PAPER):
	draw_multiline_string(bn,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,w,px,lines,col,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)

func choose_cast_photo(slot:int):
	if slot<12 or slot>28:return
	var picker:=FileDialog.new()
	picker.access=FileDialog.ACCESS_FILESYSTEM
	picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	picker.use_native_dialog=true
	picker.filters=PackedStringArray(["*.jpg, *.jpeg, *.webp, *.png ; Portraits ; image/jpeg, image/webp, image/png"])
	add_child(picker)
	picker.canceled.connect(picker.queue_free)
	picker.file_selected.connect(func(source:String):
		picker.queue_free()
		var photo:=Image.load_from_file(source)
		if photo==null or photo.is_empty():
			g.toast("ছবি খোলা যায়নি")
			return
		var scale_factor:=minf(1.,512./maxi(photo.get_width(),photo.get_height()))
		if scale_factor<1.:photo.resize(maxi(1,roundi(photo.get_width()*scale_factor)),maxi(1,roundi(photo.get_height()*scale_factor)))
		if photo.save_png("user://ULC_%02d.png"%(slot-11))!=OK:
			g.toast("ছবি সেভ হয়নি")
			return
		portraits.erase(slot)
		queue_redraw()
	)
	picker.popup_centered_ratio(.8)

func portrait(i:int,area:Rect2):
	if i>=12 and i<29:
		var code:="ULC_%02d"%(i-11)
		if not portraits.has(i):
			var local_path:="user://"+code+".png"
			var resource_path:="res://assets/"+code+".webp"
			portraits[i]=null
			if FileAccess.file_exists(local_path):
				var photo:=Image.load_from_file(local_path)
				if photo!=null and not photo.is_empty():portraits[i]=ImageTexture.create_from_image(photo)
			elif ResourceLoader.exists(resource_path):
				portraits[i]=load(resource_path)
		var face:Texture2D=portraits[i]
		if face==null:
			txt("#%02d"%(i-11),area.get_center().x,area.get_center().y-5,17,SUN,FONT,1)
		else:
			var extent:=face.get_size()
			var crop:=area.size*minf(extent.x/area.size.x,extent.y/area.size.y)
			draw_texture_rect_region(face,area,Rect2((extent-crop)*Vector2(.5,.24),crop))
		return
	if i==0:
		draw_texture_rect_region(preload("res://assets/art/app.webp"),area,Rect2(598,395,322,383))
		return
	if not portraits.has(i):portraits[i]=load(CharacterProfiles.photo(i))
	var tex:Texture2D=portraits[i]
	var anchors:=[Vector2(.51,.456),Vector2(.51,.411),Vector2(.451,.41),Vector2(.516,.35),Vector2(.698,.296),Vector2(.582,.315),Vector2(.614,.502),Vector2(.46,.325),Vector2(.599,.383),Vector2(.522,.667),Vector2(.56,.35),Vector2(.506,.376)]
	var dim:=tex.get_size()
	var proportion:float=[.57,.79,.591,.492,.493,.46,.561,.445,.699,.697,.964,.924][i]
	var sub:Vector2=area.size*minf(dim.x/area.size.x,dim.y/area.size.y)*proportion
	var from:Vector2=(dim*anchors[i]-sub*.5).clamp(Vector2.ZERO,dim-sub)
	draw_texture_rect_region(tex,area,Rect2(from,sub))

func _draw():
	if not g:return
	# Close the scope when another menu or screen opens.
	if g.get("arsenal_w")!=null and g.arsenal_w.scope_active and g.mode!=g.arsenal_w.scope_mode:g.arsenal_w.toggle_scope(false)
	if g.get("arsenal_w")!=null and g.mode!="play" and g.mode!=g.arsenal_w.scope_mode:g.arsenal_w.ads_active=false
	W=size.x
	H=size.y
	C=size*.5
	pieces.clear()
	button_places.clear()
	if g.mode=="meet_friend":
		header(CP.NAMES[contact],"NEARBY FRIEND",640,320)
		btn("meet","EXPLORE TOGETHER",C.x-280,C.y-38,268,64,true,20)
		btn("friend_job","MAKE A REEL" if contact==4 else "HELP WITH DELIVERY",C.x+12,C.y-38,268,64,false,20)
		txt("Walk together or start a task",C.x,C.y+78,19,SEA,FONT,1)
		return
	if g.mode=="bus_o":
		g.transport_bus_o.draw_menu(self)
		return
	if g.mode=="pause" and not g.transport_bus_o.riding_bus.is_empty():
		header("BUS PAUSED","Resume to continue your journey",680,300)
		btn("resume","RESUME",C.x-130,C.y+12,260,65,true)
		return
	if g.mode=="controls_h":
		header("HUD / CAMERA","TOUCH SETTINGS")
		var x:=C.x-370;var y:=C.y-130
		btn("h_heading","MINIMAP  /  "+("HEADING UP" if heading_h else "NORTH UP"),x,y,740,56)
		btn("h_steer","STEERING  /  "+("WHEEL" if wheel_h else "ARROWS"),x,y+70,740,56)
		btn("h_size","BUTTON SIZE  /  %d%%"%roundi(control_scale_h*100),x,y+140,740,56)
		btn("h_camera","CAMERA  /  "+["NEAR","NORMAL","WIDE"][camera_mode_h],x,y+210,740,56,true)
		return
	if g.mode=="quick_h":
		header("QUICK ACTIONS","AVAILABLE HERE")
		var x:=C.x-370;var y:=C.y-130
		var items:Dictionary=quick_h.actions(g)
		var i:=0
		for key in items:
			btn("qa_h_"+key,items[key],x+(i%2)*380,y+floorf(i/2.)*70,360,58)
			i+=1
		btn("legacy_quick_h","CITY OPTIONS",x,y+216,360,54)
		btn("services_quick_h","CITY SERVICES",x+380,y+216,360,54)
		return
	if g.mode=="character_f":g.character_f.draw(self);return
	if g.mode=="property23":g.property23.draw(self);return
	if g.mode in ["shop21","shop21_pay"]:g.shop21.draw(self);return
	if g.mode=="campus_chat18":g.campus.activity_ai.draw(self);return
	if g.mode=="venue_chat_i":g.interiors20.venue_ai.draw(self);return
	if g.mode=="street_chat19":g.traffic.residents.draw(self);return
	if g.mode!="cinema98" and g.film!=null and g.film.is_video_playing():
		_draw_video_overlay()
		return
	if g.mode=="recreation16":g.recreation.draw(self);return
	if g.mode=="city10":g.plus.draw(self);return
	if g.mode=="journey99":g.trip.draw(self);return
	if g.weather==2 and g.indoor<0 and g.mode=="play":
		for i in 120:
			var v:=Vector2(fposmod(1931.4*i-ui_t*110,W),fposmod(73.62*i+ui_t*(714+4*i),H))
			draw_line(v,v+Vector2(-3,20),Color(.7,.81,.92,.44),1.1)
	match g.mode:
		"take98":
			header("TRAFFIC","MIRPUR   /   FREE ROAM",760,390)
			txt("এটা অন্যের গাড়ি। নিলে পুলিশে অভিযোগ হবে।",C.x,C.y-24,26,PAPER,bn,1)
			btn("resume","CANCEL",C.x-320,C.y+58,310,68,true)
			btn("take98","TAKE VEHICLE",C.x+10,C.y+58,310,68)
		"vehicle_g":
			txt("ENTERING VEHICLE" if g.player.entry_g.entering else "EXITING VEHICLE",C.x,52,25,PAPER,FONT,1)
			btn("vehicle_g_done","SKIP",W-148,15,115,48,false,21)
		"cinema98":g.film.draw(self)
		"arcade98":g.local98.arcade_menu(self)
		"files98":g.cases.menu(self)
		"ticket98","shop98":g.local98.menu(self)
		"title":title()
		"splash","loading":splash()
		"play":play()
		"dialogue":dialogue(false)
		"finish":dialogue(true)
		"map":map_view()
		"edit":customize()
		"book":journal()
		"cinema_archive_h":arrival_archive_h()
		"profiles":phone()
		"call":call_screen()
		"camera":camera_screen()
		"gallery":gallery_screen()
		"replay":replay_screen()
		"fleet":fleet()
		"jobs":order_book()
		"thanks":thanks()
		"task":activity()
		"life","scene94","handoff":g.life.draw(self)
		"place":venue()
		"lift14":lift14()
		_:overlay()
	if g.get("arsenal_w")!=null:
		if float(g.arsenal_w.flash_stun_timer)>0.02:
			draw_rect(Rect2(0,0,W,H),Color(1.0,1.0,0.95,clampf(float(g.arsenal_w.flash_stun_timer)*1.1,0.0,0.78)))
		if bool(g.arsenal_w.scope_active):
			# Only the scope controls stay touchable; FIRE is drawn on top of the dark mask.
			pieces.clear()
			button_places.clear()
			lobby_ui_v.draw_sniper_scope(self)
			if g.mode=="play":
				orb("pulse97",Vector2(W-170,H-170),56,"FIRE",false,RED)

func _draw_video_overlay():
	if str(g.film.video_key).begins_with("fsocial:"):
		var ph:=minf(624.,H-56.)
		var sr:Rect2=phone_ui_v._draw_phone_chassis(self,clampf(W-500.,24.,W-352.),(H-ph)*.5,336.,ph)
		phone_ui_v._draw_status_bar(self,sr,g)
		var bounds:=sr.grow_individual(-3,-30,-3,-94)
		rect(bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y,Color.BLACK)
		var video:VideoStreamPlayer=g.film.video
		var texture:=video.get_video_texture()
		if texture!=null and texture.get_width()>0 and texture.get_height()>0:
			var dims:Vector2=texture.get_size()
			video.size=dims*minf(bounds.size.x/dims.x,bounds.size.y/dims.y)
			video.position=bounds.get_center()-video.size*.5
			video.show()
		txt(str(g.film.video_subtitle).left(32),sr.get_center().x,sr.end.y-70,14,PAPER,bn,1,sr.size.x-20)
		btn("stop_video_h","BACK TO REELS",sr.position.x+16,sr.end.y-51,sr.size.x-32,42,true,17)
		return
	rect(0,0,W,58,Color(0.02,0.04,0.07,0.72))
	btn("stop_video_h","SKIP  ✕",W-154,10,134,40,true,17)
	var sub:String=str(g.film.video_subtitle) if (g.film!=null and not str(g.film.video_subtitle).is_empty()) else g.hint
	if not sub.is_empty():
		rect(0,H-78,W,78,Color(0.02,0.04,0.07,0.82))
		txt(sub,C.x,H-39,20,PAPER,bn,1,W-80)

func _draw_weapon_wheel():
	if g.get("arsenal_w")==null:return
	var aw=g.arsenal_w
	var active_cat:String=aw.active_category()
	rect(0,0,W,H,Color(0.02,0.05,0.09,0.58))
	var R_OUT:=196.0
	var R_IN:=90.0
	var slots:=[
		["PISTOL","PISTOL","🔫"],
		["UNARMED","UNARMED","✊"],
		["TACTICAL","GRENADE","💣"],
		["SHOTGUN","SHOTGUN","💥"],
		["SNIPER","SNIPER","◎"],
		["MARKSMAN","DMR","🎯"],
		["AR","RIFLE","⚡"],
		["SMG","SMG","🔥"],
	]
	draw_circle(C,R_OUT+8.0,Color(0.04,0.08,0.14,0.78),true,-1,true)
	draw_arc(C,R_OUT+8.0,0,TAU,64,Color("38bdf888"),2.0,true)
	draw_circle(C,R_IN,Color(0.03,0.06,0.10,0.92),true,-1,true)
	draw_arc(C,R_IN,0,TAU,48,SUN,2.2,true)
	for i in slots.size():
		var sl:Array=slots[i]
		var cat:String=str(sl[0])
		var ang:float=-PI*0.5+float(i)*(TAU/8.0)
		var pt:Vector2=C+Vector2(cos(ang),sin(ang))*((R_IN+R_OUT)*0.5)
		var sel:bool=(active_cat==cat)
		draw_circle(pt,40.0,Color("f59e0be6") if sel else Color("0f1d2ce6"),true,-1,true)
		draw_arc(pt,40.0,0,TAU,32,Color("fef08a") if sel else Color("ffffff44"),2.2 if sel else 1.4,true)
		txt(str(sl[2]),pt.x,pt.y-9.0,19,NIGHT if sel else PAPER,FONT,1)
		txt(str(sl[1]),pt.x,pt.y+15.0,11,NIGHT if sel else SKY,FONT,1)
		pieces["wheel_eq_"+cat]=Rect2(pt-Vector2(40,40),Vector2(80,80))
	var cur_wp:Dictionary=aw.equipped_spec() if active_cat!="UNARMED" else {}
	var cname:String="UNARMED" if active_cat=="UNARMED" else str(cur_wp.get("name",active_cat))
	txt(cname,C.x,C.y-10.0,15,SUN,FONT,1,160)
	txt(active_cat,C.x,C.y+14.0,12,SEA,FONT,1)
	btn("weapon_wheel_h","CLOSE",C.x-54,C.y+R_OUT+20.0,108,36,true,13)

func art_frame(pic:Texture2D)->Rect2:
	rect(0,0,W,H,Color("07121e"))
	var size:=pic.get_size()*minf(W/pic.get_width(),H/pic.get_height())
	return Rect2(C-size*.5,size)

func splash():
	lobby_ui_v.draw_splash(self)

func title():
	lobby_ui_v.draw_title(self)

func draw_rvb_and_boss_hud():
	if g==null:return
	var rvb=g.get("red_vs_blue_w")
	if rvb!=null:
		var prog:Dictionary=rvb.progress_summary()
		var mc:int=int(prog.get("main_cleared",0))
		var mt:int=int(prog.get("main_total",96))
		var sc:int=int(prog.get("side_cleared",0))
		var st:int=int(prog.get("side_total",54))
		if not g.player.ride:
			panel(W-254,152,226,34,Color("0a1826cc"),7,Color("38bdf866"))
			txt("MAIN %d/%d  •  SIDE %d/%d"%[mc,mt,sc,st],W-141,169,12,Color("e8f4ff"),FONT,1,214)
	var bsys=g.get("bounty_system_v")
	var enc=g.get("encounter_w")
	var enc_active:bool=(enc!=null and bool(enc.get("active")))
	if not enc_active and bsys!=null and not bsys.active_bounty.is_empty() and not bool(bsys.active_bounty.get("engaged",false)):
		var binfo:Dictionary=bsys.active_bounty
		var bpos:Vector3=binfo.get("pos",Vector3.ZERO)
		var bdist:int=roundi(g.player.position.distance_to(bpos)) if g.get("player")!=null else 0
		var bw0:float=minf(520.0,W*0.46)
		var bx0:float=C.x-bw0*0.5
		panel(bx0,18,bw0,58,Color("1c0a0af0"),9,Color("f59e0b"))
		txt("🎯 %s (%s) • %dm"%[str(binfo.get("name_bn","বস")),str(binfo.get("vehicle","")),bdist],bx0+14,38,16,Color("fef08a"),bn,0,bw0-116)
		txt("৳ +%d TK   •   ♛ +%d LB"%[int(binfo.get("tk",0)),int(binfo.get("lb",0))],bx0+14,61,13,Color("fbbf24"),FONT,0,bw0-116)
		if bdist<=45:
			btn("bounty_engage_h","FIGHT",bx0+bw0-100,26,92,42,true,15)
	if not enc_active and g.get("ambient_dialogue_v")!=null:
		var amb:Dictionary=g.ambient_dialogue_v.get_hud_state()
		if bool(amb.get("active",false)):
			var aw0:float=minf(540.0,W*0.48)
			var ax0:float=C.x-aw0*0.5
			var ay0:float=84.0 if (bsys!=null and not bsys.active_bounty.is_empty()) else 20.0
			var aenemy:bool=bool(amb.get("is_enemy",false))
			var acol:Color=Color("ef4444") if aenemy else Color("38bdf8")
			panel(ax0,ay0,aw0,52,Color("09111cf0"),9,acol)
			txt("%s: %s"%[str(amb.get("speaker","")),str(amb.get("text",""))],ax0+14,ay0+28,16,Color("f8fafc"),bn,0,aw0-28)
	if enc_active:
		var snap:Dictionary=enc.get_hud_state() if enc.has_method("get_hud_state") else {}
		if not snap.is_empty():
			var bname:String=str(snap.get("boss_name_bn","বস"))
			var bhp:float=float(snap.get("boss_hp",0.0))
			var bmhp:float=maxf(1.0,float(snap.get("boss_max_hp",1.0)))
			var bsh:float=float(snap.get("boss_shield",0.0))
			var bmsh:float=maxf(1.0,float(snap.get("boss_max_shield",1.0)))
			var combo:int=int(snap.get("combo",0))
			var wi:int=int(snap.get("wave_index",0))+1
			var wt:int=maxi(1,int(snap.get("wave_total",1)))
			var bw:float=minf(460.0,W*0.42)
			var bx:float=C.x-bw*0.5
			panel(bx,22,bw,62,Color("0c1622e0"),8,Color("ef444499"))
			txt("%s  (W%d/%d)"%[bname,wi,wt],bx+14,38,15,SUN,bn,0,bw-110)
			if combo>1:
				txt("COMBO ×%d"%combo,bx+bw-12,38,13,Color("38bdf8"),FONT,2)
			rect(bx+14,50,bw-28,8,Color("1e293b"))
			rect(bx+14,50,(bw-28)*clampf(bhp/bmhp,0.0,1.0),8,Color("ef4444"))
			var btxt:String=str(snap.get("banter_text",""))
			var btim:float=float(snap.get("banter_timer",0.0))
			if not btxt.is_empty() and btim>0.0:
				var bsp:String=str(snap.get("banter_speaker",""))
				var benemy:bool=bool(snap.get("banter_is_enemy",false))
				var bcol:Color=Color("ef4444") if benemy else Color("38bdf8")
				panel(bx,90,bw,44,Color("09111ce8"),8,bcol)
				txt(("%s: "%bsp if not bsp.is_empty() else "")+btxt,bx+12,115,13,Color("f8fafc"),bn,0,bw-24)
			rect(bx+14,61,bw-28,5,Color("1e293b"))
			rect(bx+14,61,(bw-28)*clampf(bsh/bmsh,0.0,1.0),5,Color("38bdf8"))
			if bool(snap.get("telegraph_active",false)):
				txt("⚠ "+str(snap.get("telegraph_ability_bn","সতর্ক থাকো!")),bx+bw*0.5,75,11,Color("fde047"),bn,1,bw-20)

func play():
	var p=g.player
	var car=p.ride
	if g.shock>.07:draw_rect(Rect2(0,0,W,H),Color(.99,.17,.07,g.shock*.22))
	if g.civic_tv_v!=null and float(g.civic_tv_v.selfie_flash)>0.02:
		draw_rect(Rect2(0,0,W,H),Color(1.0,1.0,0.96,clampf(float(g.civic_tv_v.selfie_flash)*0.85,0.0,0.85)))
	draw_minimap()
	draw_rvb_and_boss_hud()
	if float(g.get("sector_banner_timer"))>0.02 and not str(g.get("sector_banner_text")).is_empty():
		var ba:float=clampf(float(g.sector_banner_timer)*0.85,0.0,1.0)
		var bbw:=minf(520.0,W*0.48)
		panel(C.x-bbw*0.5,92,bbw,56,Color(0.03,0.07,0.13,0.90*ba),10,Color(1.0,0.73,0.26,0.85*ba))
		txt(str(g.sector_banner_text),C.x,111,19,Color(1.0,0.82,0.36,ba),FONT,1,bbw-24)
		txt(str(g.sector_banner_sub),C.x,134,12,Color(0.75,0.93,1.0,ba),FONT,1,bbw-24)
	if car!=null and g.get("car_radio_v")!=null:
		var rad=g.car_radio_v
		var rx:=C.x-172.0;var ry:=H-162.0
		panel(rx,ry,344,38,Color(0.03,0.08,0.14,0.88),8,Color("38bdf866"))
		btn("radio_pwr_h","ON" if rad.enabled else "OFF",rx+6,ry+5,46,28,rad.enabled,11)
		btn("radio_ch_h",rad.current_channel(),rx+58,ry+5,146,28,false,11)
		btn("radio_prev_h","‹",rx+210,ry+5,28,28,false,14)
		btn("radio_next_h","›",rx+244,ry+5,28,28,false,14)
		txt("FM",rx+310,ry+19,12,SUN,FONT,1)
	var transit=g.transport_bus_o
	if not transit.riding_bus.is_empty():
		var rb:Dictionary=transit.riding_bus
		var stopped:bool=transit.dwell>0.0
		var info:String=("STOP  /  " if stopped else ("JAM  /  " if rb.in_jam else "NEXT  /  "))+str(rb.stops[rb.stop_idx if stopped else transit.next_index()])
		panel(C.x-344,H-124,688,92,NIGHT,16)
		txt(rb.name,C.x-315,H-96,18,SKY)
		txt(info,C.x-315,H-61,20,PAPER)
		btn("bus_off_h","CANCEL EXIT" if transit.exit_requested else ("GET OFF" if stopped else "NEXT STOP: EXIT"),C.x+94,H-109,230,61,true,17)
		btn("pause","PAUSE",W-160,26,132,54)
		return
	if not transit.waiting.is_empty():
		btn("bus_cancel","BUS  %ds   /   CANCEL"%ceili(transit.wait_seconds),C.x-122,H-83,244,50,true,17)
	if not g.story and not g.jobs.active() and not g.tracking() and not g.cases.active():point_to_waypoint_h()
	if g.story:
		var mission:String=g.episode.title
		var text:String=DB.BN[g.goal_id()]+"  •  "+("দেখা করো" if g.phase==0 else DB.ACTIONS.get(g.episode.task,"কাজ শেষ করো"))
		if g.indoor>=0 and (g.phase!=1 or g.indoor!=g.goal_id()):text="বের হতে DOOR চাপো"
		elif g.phase==2:text="চেকপয়েন্ট  %d / 5   •   "%(g.check+1)+g.turn_hint()
		elif g.indoor==g.goal_id() and g.gap()>=3.6:text="সামনের হলুদ বৃত্তে গিয়ে PLAY চাপো"
		elif g.gap()<3.65:text="থেমে EXIT চাপো" if car else g.action_label()+" চাপো  •  "+("কথা বলো" if g.phase==0 else DB.ACTIONS.get(g.episode.task,"কাজ শেষ করো"))
		if g.indoor<0 and g.phase!=2 and g.gap()>260:text="ম্যাপে GOAL চাপো  •  "+DB.BN[g.goal_id()]
		panel(207,27,393,86,GLASS)
		rect(207,41,4,57,SUN)
		txt("%02d"%int(g.index+1),226,53,24,SUN)
		txt(mission,266,53,22,SUN,bn,0,220)
		txt(CP.NAMES[p.identity],226,111,15,SEA)
		txt(meters(g.gap()),581,53,20,SEA,FONT,2)
		txt(text,226,87,20,PAPER,bn,0,355)
		pieces["book"]=Rect2(208,26,390,86)
		point_to_goal()
		if g.phase==2:
			panel(C.x-28,29,157,58,GLASS)
			txt(timer(g.race_time),C.x+50,57,32,PAPER,ITALIC,1)
	else:
		if g.jobs.active():
			var job:Array=g.jobs.ROUTES[g.jobs.id]
			panel(207,27,393,86,GLASS)
			txt(job[0],225,52,22,SEA,ITALIC)
			txt(job[3],304,52,22,SUN,bn,0,195)
			txt(meters(g.gap()),581,52,20,SEA,FONT,2)
			txt(g.jobs.tip(),225,88,20,PAPER,bn,0,348)
			pieces["jobs"]=Rect2(207,27,393,86)
			point_to_goal()
		else:
			panel(208,28,210,55,GLASS)
			txt("FREE ROAM",225,55,24,SEA,ITALIC)
			txt("%d TK"%g.coins,403,55,19,SUN,FONT,2)
			if g.character_f.eligible():
				var active:int=g.character_f.abilities.seconds_left(g.character_f.seconds())
				btn("characters_f",CP.NAMES[p.identity]+("  %ds"%active if active>0 else ""),208,91,148,47,active>0,18)
	var light_x:=W-431
	panel(light_x,28,150,55,GLASS)
	txt("%02d:%02d"%[int(g.clock),int(fmod(g.clock*60,60))],light_x+14,55,26)
	txt(["SUN","HAZE","RAIN"][g.weather],light_x+133,55,17,SUN,FONT,2)
	btn("phone","PHONE",W-271,28,80,55,false,21)
	btn("quick","•••",W-181,28,66,55,false,22)
	btn("pause","",W-105,28,64,55)
	btn("camera_reset_h","CAM ↻",W-252,98,88,48,false,18)
	for i in 2:rect(W-82+12*i,44,6,22,PAPER)
	if g.jobs.active():
		btn("jobs","JOBS",W-152,98,110,48,true,20)
	elif not g.story and not g.tracking() and not g.cases.active() and not g.local98.danger() and g.caller<0:
		btn("services10","CITY",W-152,98,110,48,true,21)
	if g.indoor>=0 and g.indoor!=g.shop200.ROOM_ID:
		btn("visit","VISIT",W-152,155,110,48,false,20)
	if car:
		panel(C.x-106,H-112,212,85,GLASS)
		txt("%03d"%int(absf(car.speed)*3.6),C.x-51,H-80,47,PAPER,ITALIC,1)
		txt("KM/H",C.x,H-73,18,SEA)
		txt("R" if car.speed<-.1 else ("D" if car.speed>.1 else "N"),C.x,H-94,17,SUN)
		txt("%d%%"%car.hp,C.x+89,H-78,23,RED if car.hp<40 else PAPER,FONT,2)
		rect(C.x-88,H-47,176,6,Color("46576e"))
		rect(C.x-88,H-47,1.76*car.hp,6,RED if car.hp<40 else SEA)
	else:
		for i in 2:
			var x:=47.
			var y:=176. if g.indoor>=0 else 214.
			rect(x,y+i*10,131,7,NIGHT)
			rect(x+1,y+i*10+1,1.29*(p.health if i==0 else p.stamina),5,SEA if i==0 else SUN)
	if g.events_login_v!=null:
		var med_n:int=g.events_login_v.item_count("medicine")
		var vac_n:int=g.events_login_v.item_count("vaccine")
		var inj_n:int=g.events_login_v.item_count("injection")
		var hy:float=256.0 if (g.indoor<0 and g.police_ai.wanted_stars>0) else (204.0 if g.indoor>=0 else 240.0)
		var arm_v:int=roundi(float(g.services11.read_flag("player_armor",0.0))) if g.get("services11")!=null else 0
		# Medkit Icon Button (expands Medicine / Vaccine / Injection 3-icon tray) + Armor Shield Icon
		panel(32,hy,56,42,Color("166534") if heal_tray_open else Color("0f1e2de6"),9,Color("4ade80") if heal_tray_open else Color("ef4444"))
		txt("✚",60,hy+17,19,Color("f87171"),FONT,1)
		txt("%d"%(med_n+vac_n+inj_n),60,hy+33,11,PAPER,FONT,1)
		pieces["heal_tray_h"]=Rect2(32,hy,56,42)
		panel(96,hy,68,42,Color("0f1e2de6"),9,Color("38bdf8"))
		txt("🛡",114,hy+22,16,SEA,FONT,1)
		txt("%d%%"%arm_v,144,hy+22,12,PAPER,FONT,1)
		if heal_tray_open:
			panel(32,hy+48,296,54,Color("081421f2"),10,Color("38bdf888"))
			btn("heal_med_h","💊 MED ×%d (50%%)"%med_n,38,hy+54,90,42,med_n>0,10)
			btn("heal_vac_h","🧪 VAC ×%d (75%%)"%vac_n,134,hy+54,92,42,vac_n>0,10)
			btn("heal_inj_h","💉 INJ ×%d (100%%)"%inj_n,232,hy+54,90,42,inj_n>0,10)
	if g.civic_tv_v!=null:
		if not g.civic_tv_v.pending_fan_req.is_empty():
			var fr:Dictionary=g.civic_tv_v.pending_fan_req
			var f_lbl:String=("★ SHY FAN: "+str(fr.fan_name)+" (ACCEPT)") if bool(fr.get("is_shy",false)) else ("★ FAN "+str(fr.kind).to_upper()+": "+str(fr.fan_name))
			btn("fan_accept_h",f_lbl,C.x-235,H-186,336,52,true,16)
			btn("fan_decline_h","NO THANKS",C.x+108,H-186,128,52,false,15)
		elif not g.civic_tv_v.active_incident.is_empty():
			var ai:Dictionary=g.civic_tv_v.active_incident
			btn("civic_open_h",str(ai.kind).to_upper()+" • "+str(ai.location),208,145,220,38,false,13)
	controls(car!=null,false)
	if weapon_wheel_open and car==null:
		_draw_weapon_wheel()
	if not g.story and g.indoor<0 and not g.jobs.active() and not g.tracking() and not car and g.caller<0:
		g.cases.overlay(self)
		if g.local98.danger():
			panel(C.x-266,155,532,69,NIGHT)
			txt("ছিনতাইকারী • দৌড়ে সরে যাও বা পুলিশ ডাকো",C.x-57,190,19,SUN,bn,1,390)
			btn("help98","POLICE",C.x+153,165,99,48,true,19)
	if not g.cases.active() and g.clue97()!="" and not g.story and not g.tracking() and g.caller<0:
		panel(C.x-245,100,490,43,GLASS)
		txt(g.clue97(),C.x,121,20,SUN,bn,1,470)
	if g.call_state!="incoming":
		g.traffic.residents.draw_meetup(self)
		if g.campus.activity_ai.g!=null:g.campus.activity_ai.draw_plan(self)
	if g.call_state=="incoming" and g.caller>=0:
		panel(C.x-165,125,330,112,NIGHT,12,SEA)
		txt("INCOMING  •  "+CP.NAMES[g.caller],C.x,149,23,PAPER,FONT,1)
		btn("answercall","ANSWER",C.x-151,175,145,46,true,20)
		btn("hangup","DECLINE",C.x+6,175,145,46,false,20)
	elif g.tracking():
		panel(C.x-245,122,490,70,NIGHT,12,SEA)
		txt(CP.NAMES[g.call_task]+"   /   "+DB.PLACES[g.social_target],C.x-230,142,19,SUN,FONT,0,290)
		txt(g.ITEMS[g.call_task]+"  •  "+("FILM" if g.call_task==4 else "GIVE")+"   "+meters(g.gap()),C.x-230,171,18,PAPER,bn,0,296)
		btn("social","GO",C.x+78,133,90,47,true,21)
		btn("cancel_contact","X",C.x+176,133,54,47,false,19)
		if g.indoor<0:point_to_goal()
	if g.life.bench(false):txt("USE  /  SIT",W-205,H-216,20,SUN,FONT,1)
	if g.incidents>0:txt("TRAFFIC  "+"★".repeat(g.incidents),W-234,172,21,SUN,FONT,1)
	if g.indoor<0 and g.city.is_water(p.position):txt("SWIMMING",C.x,127,23,SEA,FONT,1)
	if g.hint_left>0 and g.hint!="":
		var y:=H-(148. if car else 58.)
		var tw:=minf(511,bn.get_string_size(g.hint,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+50)
		panel(C.x-tw*.5,y-24,tw,49,GLASS,23)
		txt(g.hint,C.x,y,20,PAPER,bn,1,tw-25)


func overlay():
	var x:=C.x-370
	var y:=C.y-113
	match g.mode:
		"pause":
			header("PAUSED","URBAN LEGACY    /    %d TK    •    BOND  %d"%[g.coins,g.loved])
			btn("resume","RESUME",x,y,740,59,true,27)
			btn("map","CITY MAP",x,y+71,361,54)
			btn("settings","SETTINGS",x+379,y+71,361,54)
			btn("book","MISSIONS",x,y+137,361,54)
			btn("toggle" if g.story else "side_map","FREE ROAM" if g.story else "SIDE MAP",x+379,y+137,361,54)
			btn("profiles","THE CREW",x,y+203,361,54)
			btn("fleet","VEHICLES",x+379,y+203,361,54)
			btn("restart","RESTART MISSION" if g.story else "MAIN / SIDE",x,y+269,361,53)
			btn("quit","SAVE & QUIT",x+379,y+269,361,53)
		"quick":
			header("QUICK ACTIONS","TIME    /    WEATHER    /    CITY")
			btn("weather","WEATHER    /    "+["CLEAR","CLOUDY","RAIN"][g.weather],x,y,360,61)
			btn("time","TIME    /    "+["MORNING","AFTERNOON","SUNSET","NIGHT"][period()],x+380,y,360,61)
			btn("map","ROUTE / MAP",x,y+76,360,61)
			btn("bus_open","BUS ROUTES",x+380,y+76,360,61)
			btn("kit","OUTFIT   /   "+(g.local98.looks[g.kit] if g.kit<6 else g.shop21.CATALOG["Clothing"][g.kit-6]),x,y+152,360,61)
			btn("fix","REPAIR VEHICLES",x+380,y+152,360,61)
			btn("life","CITY LIFE",x,y+244,360,65,true)
			btn("resume","RESUME",x+380,y+244,360,65)
		"settings":
			header("SETTINGS","GAMEPLAY    /    SOUND    /    TOUCH")
			btn("quality","GRAPHICS     /     "+["BALANCED","LOW","HIGH","ULTRA"][g.quality],x,y,360,61)
			btn("sens","CAMERA      /      %d%%"%roundi(g.sensitivity*100),x+380,y,360,61)
			btn("audio","SOUND     /     "+("ON" if g.sound.sound_on else "OFF"),x,y+77,360,61)
			btn("edit","CUSTOM HUD",x+380,y+77,360,61)
			btn("voices","VOICE    /    "+["OFF","SOFT","FULL"][g.sound.voice_level],x,y+154,360,61)
			btn("effects","EFFECTS    /    "+["OFF","SOFT","FULL"][g.sound.fx_level],x+380,y+154,360,61)
			btn("controls_h","HUD / CAMERA OPTIONS",x,y+224,360,41,false,19)
			btn("blur","MOTION BLUR / "+g.BLUR_NAMES[g.blur_level].to_upper(),x+380,y+224,360,41,false,19)
			btn("resume","SAVE & RESUME",x,y+271,740,55,true)

func order_book():
	var jobs=g.jobs
	header("CITY  JOBS","FREE  ROAM    /    "+str(jobs.win_counts.size())+"  OF  6     •     "+str(g.coins)+"  TK",1060,634)
	var x:=C.x-490
	var y:=C.y-177
	for i in 6:
		var item:Array=jobs.ROUTES[i]
		var a:=x+497*(i%2)
		var b:=y+113*floorf(i/2.)
		panel(a,b,482,101,Color("142d40"),11,SUN if jobs.id==i else Color("ffffff1f"))
		txt(item[0],a+21,b+25,24,SEA,ITALIC)
		txt(item[3],a+115,b+25,20,PAPER,bn,0,254)
		txt("+%d TK"%item[6],a+456,b+25,20,SUN,FONT,2)
		txt(Fleet.STOCK[item[2]][0],a+22,b+68,22,SKY)
		txt(("BEST   "+timer(jobs.best[i])) if jobs.best.has(i) else "DRIVE    ›",a+454,b+68,21,SEA,FONT,2)
		pieces["startjob"+str(i)]=Rect2(a,b,482,101)
	if jobs.active():
		btn("resume","RESUME",x,y+366,217,57,true)
		txt("অন্য কাজ নিলে এই ট্রিপটি বাতিল হবে",C.x,y+394,21,SKY,bn,1)
		btn("donejob","CANCEL  JOB",x+758,y+366,217,57)
	else:
		txt("কাজ বেছে নাও। শেষ বৃত্তে গাড়ি থামাবে। ক্ষতি না হলে আরও ৩৫ টাকা!",C.x,y+391,23,SEA,bn,1,968)

func thanks():
	var j=g.jobs
	var info:Array=j.ROUTES[j.id]
	panel(C.x-454,C.y-173,908,346,NIGHT,20,Color("ffcb616d"))
	txt("DELIVERED",C.x-409,C.y-117,49,SUN,ITALIC)
	txt("+%d TK"%j.earned,C.x+403,C.y-117,34,SEA,FONT,2)
	txt(info[0],C.x-409,C.y-52,33,SEA,ITALIC)
	txt(info[5],C.x-409,C.y-6,25,PAPER,bn,0,810)
	txt(timer(j.clock)+("     /     CLEAN  TRIP     +35" if j.clean else "     /     TRIP  COMPLETE"),C.x-410,C.y+95,24,SKY)
	btn("donejob","CONTINUE",C.x+185,C.y+64,225,65,true,25)

func journal():
	var chapter:int=g.film.pages[book_page][0]
	var list:Array=g.film.pages[book_page][1]
	header("CHAPTER   %02d"%(chapter+1),g.film.NAMES[chapter]+"     •     %d / 54     •     PAGE %d/%d"%[g.cleared.size(),book_page+1,g.film.pages.size()],1090,630)
	var x:=C.x-507
	var y:=C.y-171
	for n in list.size():
		var i:int=list[n]
		var q:Dictionary=StoryManager.episodes[i]
		var c:=x+(n%3)*342
		var r:=y+floorf(n/3.)*119
		var active:bool=g.index==i
		panel(c,r,327,105,Color("20384a") if active else Color("122634"),11,SUN if active else Color("ffffff1a"))
		txt("%02d   /   "%(i+1)+q.task.to_upper(),c+17,r+21,18,SEA)
		if g.cleared.has(i):txt("DONE",c+309,r+21,16,SUN,FONT,2)
		txt(q.title,c+17,r+54,23,PAPER,bn,0,290)
		txt(DB.PLACES[q.start]+"   •   "+CP.NAMES[q.cast[0]],c+17,r+83,17,SKY,FONT,0,292)
		pieces["story_"+str(i)]=Rect2(c,r,327,105)
	btn("bprev","‹    PREV",x,y+373,139,54)
	btn("bnext","NEXT    ›",x+871,y+373,139,54)
	if g.film.seen("chapter_"+str(chapter)):btn("replay_chapter_g","REPLAY INTRO",C.x-238,y+373,230,54)
	btn("arrival_archive_h","ARRIVAL FILMS",C.x+7,y+373,230,54)
	for i in 6:rect(C.x-86+30*i,y+426,23,4,SUN if chapter==i else SKY)

func arrival_archive_h():
	header("ARRIVAL FILMS","CITY METRO / DISCOVERED STATIONS",830,560)
	var y:=C.y-175
	for id in g.local98.stations:
		var available:bool=g.film.seen("metro_intro_"+str(id))
		if available:btn("arrival_replay_h_"+str(id),g.DB.PLACES[id]+"     /     REPLAY",C.x-345,y,690,55,true,24)
		else:
			panel(C.x-345,y,690,55,Color("152b3a"),9)
			txt(g.DB.PLACES[id]+"     /     NOT YET DISCOVERED",C.x,y+31,24,SKY,FONT,1)
		y+=68

func phone():
	phone_ui_v.draw(self)

func fleet():
	header("FLEET","18 VEHICLES    /    TAP A VEHICLE TO DRIVE",1060,630)
	var x:=C.x-489
	var y:=C.y-173
	for n in 6:
		var id:=fleet_page*6+n
		var spec:Array=Fleet.STOCK[id]
		var a:=x+497*(n%2)
		var b:=y+floorf(n/2.)*114
		panel(a,b,480,101,Color("142d40"),12,SUN if id==g.picked else Color("ffffff1e"))
		txt("%02d"%(id+1),a+19,b+41,42,SUN if g.picked==id else SKY,ITALIC)
		txt(spec[0],a+83,b+31,28,PAPER,ITALIC)
		txt(spec[10]+"    •    "+str(spec[5])+" KG",a+84,b+65,17,SKY)
		txt("%d KM/H"%roundi(spec[6]*3.6),a+459,b+31,21,SEA,FONT,2)
		var health:float=g.healths.get(id,100.)
		for vehicle in g.vehicles:
			if vehicle.slot==id:health=vehicle.hp
		txt("%d%% BODY"%int(health),a+459,b+66,19,RED if health<41 else PAPER,FONT,2)
		rect(a+83,b+85,144,4,NIGHT)
		rect(a+83,b+85,spec[6]*2.25,4,SUN)
		pieces["auto"+str(id)]=Rect2(a,b,480,101)
	btn("fprev","‹    PREV",x,y+366,144,60)
	btn("fix","REPAIR  ALL",C.x-117,y+366,234,60,true)
	btn("fnext","NEXT    ›",x+833,y+366,144,60)
	txt("0%d   /   03"%(fleet_page+1),x+203,y+394,20,SEA)

func venue():
	if g.indoor==g.shop200.ROOM_ID:
		header(g.city.shop_registry.title(g.shop200.active_id),"SHOP",818,420)
		btn("door","LEAVE BUILDING",C.x-220,C.y,440,60)
		btn("resume","RESUME",C.x-220,C.y+75,440,60)
		return
	var id:int=g.place
	var inside:bool=g.indoor>=0
	header(DB.PLACES[id],"EXPLORE    /    "+("INDOORS" if inside else "OUTDOORS"),818,552)
	var x:=C.x-370
	var y:=C.y-131
	if inside:
		if id==5 and g.campus.current>0:txt("LIFT TO LEVEL 1 TO EXIT",C.x,y+25,23,SEA,FONT,1)
		else:btn("door","LEAVE BUILDING",x,y,740,58)
	elif id in DB.ROOMS:btn("inside","ENTER BUILDING",x,y,740,58,true)
	else:txt(DB.BN[id],C.x,y+25,26,SEA,bn,1)
	if g.story and inside and id==g.goal_id() and g.phase==1:
		bn_btn("task","মিশন  •  "+DB.ACTIONS.get(g.episode.task,"কাজ শেষ করো"),x,y+73,740,58,true)
	else:
		if id in [0,1,2,4,8,9]:bn_btn("drink","গরম চা খাও",x,y+73,740,58,true)
		elif id in [5,6,7,17]:bn_btn("rest","বিশ্রাম নাও",x,y+73,740,58,true)
		elif id==11:btn("fix","REPAIR  ALL",x,y+73,740,58,true)
		else:btn("phone","CALL FRIENDS",x,y+73,740,58)
	if id==2 and inside:btn("l_salon","SALON",x,y+73,740,58,true)
	if inside and id==7:
		btn("meal98","EAT   /   07–10     12–15     18–22",x,y+224,740,53,true,21)
	if id in [2,4,9,22]:
		btn("fruit","FRUIT  •  25 TK",x,y+147,362,67,true,21)
		btn("shop98","BAT • BALL • OUTFITS",x+377,y+147,362,67,false,21)
		if inside and id==22:btn("arcade98","ARCADE GUN SHOP",x+377,y+220,362,53,true,20)
		btn("eat","EAT FRUIT   /   "+str(g.inventory.get("fruit",0)),x,y+220,362 if inside and id==22 else 740,53,false,21)
		btn("resume","RESUME",x,y+289,740,57)
		return
	if id==27:
		txt("Restaurant / owner table" if inside else "Restaurant open 08:00–22:00",C.x,y+176,23,SEA,FONT,1)
		btn("resume","RESUME",x,y+289,740,57)
		return
	if id in g.local98.stations:
		txt(g.rail_hint97() if inside else "টিকিট কাটতে স্টেশনে ঢোকো",C.x,y+176,23,PAPER,bn,1)
		btn("resume","RESUME",x,y+289,740,57)
		return
	if inside and id in [5,6,7,17]:
		btn("hospital" if id==17 else "sleep","TREATMENT  •  65 TK" if id==17 else "SLEEP",x,y+147,740,67,true)
		btn("resume","RESUME",x,y+289,740,57)
		return
	if id in [1,3,14,23]:
		btn("sit","SIT",x,y+147,362,67,true)
		btn("fish" if id==14 else "fun_goal","FISH" if id==14 else "FOOTBALL",x+377,y+147,362,67,false)
		btn("resume","RESUME",x,y+289,740,57)
		return
	if inside and id==18 and g.civic_case:
		btn("hearing","ATTEND HEARING",x,y+147,740,67,true)
		btn("resume","RESUME",x,y+289,740,57)
		return
	if inside and id==19 and g.civic_case:
		bn_btn("verdict_accept","দায় স্বীকার করি",x,y+147,362,67,true)
		bn_btn("verdict_explain","ঘটনার ব্যাখ্যা দিই",x+377,y+147,362,67)
		btn("resume","RESUME",x,y+289,740,57)
		return
	var stuff:Array={0:["tea","reel"],1:["quiz","basket"],2:["basket","focus"],3:["goal","bat"],4:["beat","reel"],5:["aim","memory"],6:["focus","quiz"],7:["memory","reel"],8:["tea","beat"],9:["basket","tune"],10:["goal","bat"],11:["tune","memory"],12:["goal","bat"],13:["aim","memory"],14:["reel","beat"],15:["memory","focus"],16:["quiz","memory"],17:["focus","tune"],18:["quiz","focus"],19:["choice","focus"],20:["memory","focus"],21:["memory","focus"],22:["basket","reel"],23:["goal","bat"]}[id]
	for j in 2:bn_btn("fun_"+stuff[j],DB.ACTIONS[stuff[j]],x+j*377,y+147,362,67)
	txt("অবসরে অনুশীলন করলেও পুরস্কার পাবে",C.x,y+254,20,SKY,bn,1)
	btn("resume","RESUME",x,y+289,740,57)

func dialogue(end:bool):
	var q:Dictionary=g.episode
	var id:int=q.speaker if end else q.cast[0]
	var x:=C.x-501
	var y:=H-217
	draw_texture_rect(background,Rect2(0,0,W*.7,H),false)
	panel(x,y,1002,173,Color("081725fa"),18,Color("ffffff3e"))
	portrait(id,Rect2(x+18,y+17,126,139))
	txt(CP.NAMES[id],x+171,y+40,31,SUN,ITALIC)
	para(q.ending if end else q.opening,x+171,y+89,622,23,3)
	if end:
		panel(C.x-401,54,802,175,GLASS,14,Color("fbbb4840"))
		txt("MISSION COMPLETE" if g.index!=53 else "BEYOND  BANGLADESH",C.x,100,46,SUN,ITALIC,1)
		txt(q.title,C.x,155,24,PAPER,bn,1)
		txt("+%d TK    •    "%g.prize+("TIME  "+timer(g.race_time)+"    /    BEST  "+timer(g.scores.get(g.index,g.race_time)) if q.task in ["ride","race"] else "TEAM  BOND   "+str(g.loved)),C.x,199,21,SEA,FONT,1)
		btn("advance","NEXT  ›" if g.index<53 else "ROAM",x+821,y+24,159,57,true,23)
		btn("book","MISSIONS",x+821,y+92,159,53,false,21)
	else:
		panel(38,38,470,133,GLASS)
		panel(38,181,470,152,GLASS)
		txt("RAN    /    FIELD NOTES",60,205,17,SEA)
		para(StoryManager.notebook[g.index],60,241,426,20,4)
		txt("EPISODE   %02d     /    "%(g.index+1)+g.film.NAMES[g.film.chapter_for(g.index)],61,63,19,SEA)
		txt(q.title,60,104,28,SUN,bn)
		txt(DB.BN[q.dest]+"   •   "+DB.ACTIONS[q.task],61,145,19,PAPER,bn,0,421)
		btn("next","LET'S  GO    ›",x+817,y+56,162,62,true,23)
	var team_x:=x+8
	for c in q.cast:
		portrait(c,Rect2(team_x,y-61,44,49))
		team_x+=51
	if g.sound.speech.playing:
		for j in 9:
			var h:=3+absf(sin(j*3.16+ui_t*8+j*j))*15
			rect(x+735+j*5,y+39-h*.5,2,h,SEA)


func map_view():
	header("CITY   MAP","15 KM  ×  15 KM    /    GPS     •     "+str(map_page+1)+"  OF  5",1100,654)
	var x:=C.x-510
	var y:=C.y-194
	var map_w:float=576. if map_overlay_h.show_side_list else 1018.
	var area:=Rect2(x,y,map_w,460)
	var center:=area.get_center()
	var p:=coord(g.player.position) if g.indoor<0 else coord(g.entry_pos if g.indoor==g.shop200.ROOM_ID else DB.SPOTS[g.indoor])
	var focus:=map_focus_h
	var full_base:float=minf(map_w,460.0)/14800.0
	var scale_factor:=(full_base if verbose_map else 1.11)*map_overlay_h.zoom_factor
	map_area_h=area;map_scale_h=scale_factor;map_focus_h=focus
	pieces["map_canvas_h"]=area
	panel(x,y,map_w,460,Color("0b151e"),12)
	if verbose_map or scale_factor<.65:
		var ts:Vector2=OVERVIEW_H.get_size()
		var half_world_x:float=(map_w*0.5)/maxf(0.0001,scale_factor)
		var half_world_y:float=230.0/maxf(0.0001,scale_factor)
		var u0:float=clampf((focus.x-half_world_x+7500.0)/15000.0,0.0,1.0)
		var u1:float=clampf((focus.x+half_world_x+7500.0)/15000.0,0.0,1.0)
		var v0:float=clampf((focus.y-half_world_y+7500.0)/15000.0,0.0,1.0)
		var v1:float=clampf((focus.y+half_world_y+7500.0)/15000.0,0.0,1.0)
		var dst_x0:float=center.x+((u0*15000.0-7500.0)-focus.x)*scale_factor
		var dst_x1:float=center.x+((u1*15000.0-7500.0)-focus.x)*scale_factor
		var dst_y0:float=center.y+((v0*15000.0-7500.0)-focus.y)*scale_factor
		var dst_y1:float=center.y+((v1*15000.0-7500.0)-focus.y)*scale_factor
		var dst_r:=Rect2(Vector2(dst_x0,dst_y0),Vector2(maxf(2.0,dst_x1-dst_x0),maxf(2.0,dst_y1-dst_y0)))
		var src_r:=Rect2(Vector2(u0*ts.x,v0*ts.y),Vector2(maxf(1.0,(u1-u0)*ts.x),maxf(1.0,(v1-v0)*ts.y)))
		draw_texture_rect_region(OVERVIEW_H,dst_r,src_r)
	else:
		draw_local_map(focus,center,scale_factor,area)
	map_overlay_h.draw_territories(self,focus,center,scale_factor,area)
	if verbose_map:
		var plotted:=[]
		for a in DB.SPOTS.size():
			var pt:=center+coord(DB.SPOTS[a])*scale_factor
			if not area.grow(-10).has_point(pt):continue
			var overlap:=false
			for other in plotted:
				if pt.distance_to(other)<14.:overlap=true;break
			if overlap:continue
			plotted.append(pt)
			map_overlay_h.draw_poi_icon(self,pt,a,map_overlay_h.selected_spot==a,true)
		for a in [0,6,7,16]:
			var pt:=center+coord(DB.SPOTS[a])*scale_factor
			if a==0:pt+=Vector2(-14,34)
			if area.grow(-10).has_point(pt):
				txt({0:"MIRPUR",6:"TRUST",7:"MADHABDI",16:"CAMPUS"}[a],pt.x,pt.y-11,15,PAPER,FONT,1)
	else:
		for i in DB.SPOTS.size():
			var spot:=center+(coord(DB.SPOTS[i])-focus)*scale_factor
			if area.grow(-18).has_point(spot):
				map_overlay_h.draw_poi_icon(self,spot,i,map_overlay_h.selected_spot==i,false,DB.PLACES[i])
	map_overlay_h.draw_transit_routes(self,focus,center,scale_factor,area)
	map_overlay_h.draw_owned_properties(self,g,focus,center,scale_factor,area)
	map_overlay_h.draw_side_mission_badges(self,g,DB.SPOTS,focus,center,scale_factor,area)
	map_overlay_h.draw_stadium_badges(self,g,focus,center,scale_factor,area)
	map_overlay_h.draw_bounty_icons(self,g,focus,center,scale_factor,area)
	panel(area.position.x+10,area.position.y+44,116,24,Color("07131ecc"),6,Color("38bdf866"))
	txt(map_overlay_h.zoom_tier_name(),area.position.x+68,area.position.y+56,11,SEA,FONT,1)
	if not verbose_map:
		for id in g.city.shop_registry.anchors:
			var pt:=center+(coord(g.city.shop_registry.anchors[id])-focus)*scale_factor
			if area.grow(-8).has_point(pt):
				draw_circle(pt,8.,Color("b47430"))
				txt("S",pt.x,pt.y,13,PAPER,FONT,1)
	if ui_t-nav_refresh_t>0.35:
		nav_refresh_t=ui_t
		nav_h.refresh()
	if nav_h.current_target!=nav_h.INVALID:
		var offset:Vector2=(nav_h.current_target-focus)*scale_factor
		var end:=center+offset/clampf(maxf(absf(offset.x)/(map_w*.46),absf(offset.y)/212),1,10000)
		draw_h_route(focus,center,scale_factor,area)
		diamond(end,11,SUN)
	var player_marker:=center+(p-focus)*scale_factor
	if area.grow(-13).has_point(player_marker):
		arrow(player_marker,-g.player.yaw,12,NIGHT)
		arrow(player_marker,-g.player.yaw,9,SEA)
	for key in g.transport_bus_o.platforms:
		var pin:Vector2=center+(coord(g.transport_bus_o.platforms[key])-focus)*scale_factor
		if area.grow(-16).has_point(pin) and pin.y<y+378:
			draw_circle(pin,12,Color("057888"))
			txt("B",pin.x,pin.y,15,PAPER,FONT,1)
			pieces["bus_pin_"+str(key)]=Rect2(pin-Vector2(15,15),Vector2(30,30))
	btn("bus_open","BUS",x+map_w-120,y+12,76,42,true,17)
	btn("zoom","LOCAL" if verbose_map else "FULL MAP",x+12,y+397,118,48,false,18)
	btn("nav_h_here","HERE",x+138,y+397,76,48,false,18)
	btn("nav_h_clear","CLEAR",x+222,y+397,84,48,false,18)
	btn("nav_h_zin","+",x+314,y+397,46,48,false,22)
	btn("nav_h_zout","−",x+366,y+397,46,48,false,22)
	btn("nav_h_list","HIDE LIST" if map_overlay_h.show_side_list else "LIST",x+420,y+397,108,48,false,17)
	txt("N",x+map_w-32,y+24,21,SEA)
	panel(x+12,y+12,116,30,Color(0.03,0.08,0.14,0.82),10,Color("ffffff28"))
	txt("ZOOM  %d%%"%roundi(map_overlay_h.zoom_factor*100.),x+70,y+27,13,SUN if map_pinch_active_h else SEA,FONT,1)
	if map_overlay_h.show_side_list:
		var sx:=x+596
		for j in 6:
			var i:=map_page*6+j
			if i>=DB.SPOTS.size():break
			btn("nav_h_"+str(i),"%02d    /    "%(i+1)+DB.PLACES[i],sx,y+59*j,424,51,nav_h.has_waypoint() and nav_h.waypoint==coord(DB.SPOTS[i]),21)
		btn("mprev","‹",sx,y+360,76,51)
		btn("mnext","›",sx+348,y+360,76,51)
		if g.story:btn("track","GOAL GPS  /  "+meters(g.gap()),sx+87,y+360,249,51,true,21)
		else:txt("0%d    /    05"%(map_page+1),sx+209,y+385,20,SEA,FONT,1)
		txt(nav_h.label()+"  /  "+meters(nav_h.route_distance) if nav_h.current_target!=nav_h.INVALID else "জায়গা বা ম্যাপে চাপ দিয়ে Route সেট করো",sx+212,y+443,18,SKY,bn,1,421)
	else:
		var fallback:String=(nav_h.label()+"  /  "+meters(nav_h.route_distance)) if nav_h.current_target!=nav_h.INVALID else ("Zoom %d%%  •  Pinch/Drag • Tap icon or territory"%roundi(map_overlay_h.zoom_factor*100.))
		map_overlay_h.draw_popup_card(self,x+538,y+384,468,62,fallback)


const QUESTIONS=[
["পৃথিবীর একমাত্র প্রাকৃতিক উপগ্রহ কোনটি?","চাঁদ","সূর্য","মঙ্গল",0],
["এক ঘণ্টায় কত সেকেন্ড?","৩৬০","৩৬০০","৬০০০",1],
["১১ জনের দলে ৩ জন বদলি হলে মাঠে কতজন থাকে?","৮","১৪","১১",2],
["বাংলাদেশের জাতীয় ফুল কোনটি?","জবা","শাপলা","বেলি",1],
["বৃত্তের সবচেয়ে বড় জ্যাকে কী বলে?","ব্যাসার্ধ","বাহু","ব্যাস",2],
["পরমাণুর নিউক্লিয়াসে ধনাত্মক চার্জ কার?","প্রোটন","ইলেকট্রন","নিউট্রন",0],
["আমি যত শুকাই, নিজে তত ভিজি। আমি কে?","কাচ","তোয়ালে","মোমবাতি",1],
["আলো লাগলে সঙ্গী হই, অন্ধকারে হারাই। আমি কে?","ছায়া","হাওয়া","আয়না",0],
["ডানা নেই, তবু আকাশ পাড়ি দিই। বৃষ্টি বয়ে আনি।","প্রদীপ","নদী","মেঘ",2],
["কোন গ্রহকে লাল গ্রহ বলা হয়?","মঙ্গল","শুক্র","শনি",0],
["আলোকবর্ষ দিয়ে কী মাপা হয়?","সময়","দূরত্ব","তাপ",1],
["সৌরজগতের সবচেয়ে বড় গ্রহ কোনটি?","নেপচুন","মঙ্গল","বৃহস্পতি",2]]
const DECISIONS={
16:["Sinha-কে কী বলবে?","আমরা একসঙ্গে প্র্যাকটিস করব।","আগে দলটা গুছিয়ে নিই।"],
26:["Rashmila-কে মনের কথা বলবে?","হ্যাঁ, আমার স্বপ্নটা জানাব।","আগে ওর গল্পটা শুনি।"],
29:["ভিডিওটা নিয়ে কী করবে?","অর্ণবের কথামতো মুছে ফেলি।","ফোন সরিয়ে সবাই মিলে চা খাই।"],
37:["রাগের পর প্রথম কাজ কী?","আগে সরি বলি।","সবাইকে এক জায়গায় ডাকি।"],
42:["পরাজয়ের পর কী করবে?","রিপ্লে দেখে ভুলগুলো লিখব।","একটু বিশ্রাম নিয়ে কাল শুরু করি।"],
53:["বৃত্তি পেলে কীভাবে পাশে থাকবে?","দূর থেকেও ক্লাবের প্রশিক্ষণ দেব।","ছুটিতে ফিরে ছোটদের সঙ্গে খেলব।"]}
const REELS={
23:["কেটলি","চায়ের কাপ","অর্ণবের হাসি"],
27:["নদী","ফেরার পথ","বাড়ি"],
32:["মাঠ","ক্লাস","আমরা"],
46:["হার","দ্বিতীয় সুযোগ","চমক"]}
const LISTS={
1:["কালো কাপড়","সোনালি রং","দড়ি","সাবান","ফুল","ডিম"],
19:["চাল","আলু","লেবু","মাইক","জার্সি","খাতা"],
38:["সমুচা","চা","কেক","কেবল","চাকা","ব্যাট"],
44:["মনিটর","কিবোর্ড","মাউস","দুধ","আয়না","চা"]}
var deck:=[]
var timed_out:=false
var charge:=0.
func game_start():
	task_t=0
	score=0
	target=3
	tip=""
	flash=0
	mistakes=0
	memory.clear()
	picked.clear()
	words.clear()
	deck.clear()
	timed_out=false
	outcome=""
	charge=0
	choice=-1
	question=""
	var ix:int=g.task_seed
	if g.challenge in ["goal","bat","fish"]:sports.start(self)
	match g.challenge:
		"quiz":prepare_q()
		"choice":
			words={26:["আজকের সিদ্ধান্ত কী?","কাজ শেষ করব","ক্লাবের পরিকল্পনা করব"],29:["ভিডিওটা কখন দেব?","এখন পোস্ট করব","আগে মতামত নেব"],42:["এবার কী করব?","অনুশীলন করব","নতুন কৌশল শিখব"]}.get(ix,DECISIONS.get(ix,DECISIONS[16])).duplicate()
			question=words.pop_front()
			target=1
		"basket":
			words=LISTS.get(ix,LISTS[19]).duplicate()
			deck=words.slice(0,3)
			words.shuffle()
			question="ফর্দ  •  "+"   /   ".join(deck)
		"reel":
			deck=REELS.get(ix,REELS[27]).duplicate()
			words=deck.duplicate()
			words.shuffle()
			if words==deck:words.reverse()
			question="সঠিক ক্রম  •  "+"   ›   ".join(deck)
		"memory","tea":
			memory_speed_f=1.0 if g.challenge=="memory" and g.character_f.boosted("focus") else .79
			words=["বাঁয়ে","সামনে","ডানে","পেছনে"] if g.challenge=="memory" else ["RAN","Hyper","Arnob","Jarif","Hanif"]
			target=5 if g.challenge=="tea" else 4+ix%3
			if g.challenge=="tea":memory=[0,1,2,3,4];task_t=10.
			else:
				for j in target:memory.append(randi()%4)
			question="চায়ের অর্ডার মনে রাখো" if g.challenge=="tea" else "আলো জ্বলার ক্রম মনে রাখো"
		"focus","mystery":
			target=4 if g.challenge=="mystery" else 2
			prepare_focus()
		"aim":
			target=6+floori(ix/13.)
			countdown=10.0 if ix==52 else 13.0
			question="সময় শেষ হওয়ার আগে সব হলুদ টার্গেটে চাপো"
			new_point()
		"goal":
			question="কিপারের হাত এড়িয়ে জালের ভেতরে শট নাও"
		"bat":
			question="বল হলুদ দাগে এলেই ব্যাট চালাও"
		"tune":
			question="কাঁটা সবুজ অংশে এলে লক করো"
		"beat":
			target=5
			question="দুই বৃত্ত মিললেই ট্যাপ করো"

func prepare_q():
	var group:int={3:0,12:1,33:2,50:3}.get(g.task_seed,g.task_seed%4)
	var a:Array=QUESTIONS[group*3+score]
	question=a[0]
	answer=a[4]
	words=a.slice(1,4)

func prepare_focus():
	var token:String=["HPX","DCC","UL","RAN"][g.task_seed%4]
	var n:int=10+randi()%78
	answer=randi()%6
	words.clear()
	for i in 6:
		words.append(token+"   "+str(n if i==answer else (n+1+i)))
	question="খুঁজে বের করো  •  "+token+"   "+str(n)

func new_point():
	challenge_pos=Vector2(randf_range(-345,345),randf_range(-74,148))
	cursor_pos=Vector2(999.,999.)

func gauge()->float:
	return sin(task_t*(2.15+score*.41)+.28)*.5+.5

func aim_gate()->float:
	return .21+fposmod(.31*score+.071*g.task_seed,.58)

func keeper()->float:
	return .5+.397*sin(task_t*1.77+2.1)

func attempt(n:int):
	if flash>.22 or timed_out:return
	if g.challenge=="tea":
		if picked.has(n):return
		picked.append(n)
		score=picked.size()
		g.sound.play("cup")
		if score>=5:
			if not is_inside_tree():return
			await get_tree().create_timer(2.2).timeout
			if not is_inside_tree() or not is_instance_valid(g):return
			if g.mode=="task" and g.challenge=="tea":g.win()
		return
	var good:=true
	match g.challenge:
		"choice":
			choice=n
			if not g.cleared.has(g.index):g.loved+=2 if n==0 else 1
			g.reward=words[n]
			g.set_choice(n)
		"quiz","focus","mystery":good=n==answer
		"memory","tea":
			if task_t<memory.size()*memory_interval()+.4:return
			good=n==memory[score]
			if not good:
				score=0
				task_t=0
			if g.challenge=="tea":g.sound.play("cup")
		"basket":
			if picked.has(n):return
			good=deck.has(words[n])
			if good:picked.append(n)
		"reel":
			if picked.has(n):return
			good=deck[score]==words[n]
			if good:picked.append(n)
		"goal":
			good=absf(gauge()-keeper())>.189 and gauge()>.039 and gauge()<.961
			task_t=0
		"bat":good=absf(fposmod(task_t*(.592+score*.095),1.)-.78)<.134
		"beat":good=absf(fposmod(task_t*.86,1.)-.75)<(.187 if g.character_f.boosted("music") else .137)
		"tune":good=absf(gauge()-aim_gate())<.131
	if not good:
		tip="আবার চেষ্টা করো"
		mistakes+=1
		flash=.56
		g.sound.play("door")
		return
	score+=1
	tip="ঠিক হয়েছে!"
	flash=.39
	g.sound.play("tune" if g.challenge=="tune" else "goal")
	if score>=target:
		g.win()
		return
	match g.challenge:
		"aim":new_point()
		"quiz":prepare_q()
		"focus","mystery":prepare_focus()

var memory_speed_f:=.79
func memory_interval()->float:return memory_speed_f

func activity():
	if g.challenge in ["goal","bat"]:
		sports.draw(g.challenge)
		return
	if g.challenge=="fish":
		fishing_screen()
		return
	if g.challenge=="tea":
		tea_screen()
		return
	header(g.challenge.to_upper(),("PRACTICE" if g.side else "MISSION   %02d"%(g.index+1))+"    /    "+str(score)+" OF "+str(target),1008,600)
	var x:=C.x-461
	var y:=C.y-142
	var mid:=C.y+29
	var t:String=g.challenge
	var col:Color=SEA if tip=="ঠিক হয়েছে!" else RED
	if t in ["tea","memory"] and task_t>=memory.size()*memory_interval()+.4:
		question="এবার একই ক্রমে চাপো"
	elif t in ["tea","memory"]:question="অর্ডার মনে রাখো" if t=="tea" else "আলো জ্বলার ক্রম মনে রাখো"
	txt(question,C.x,y,27,PAPER,bn,1,893)
	for i in target:
		var w:=408./target
		rect(C.x-204+w*i,C.y-264,w-8,6,SEA if i<score else Color("224456"))
	if flash>0 and t!="aim":txt(tip,C.x,C.y+239,21,col,bn,1)
	match t:
		"choice","quiz","reel","focus","basket","mystery":
			var columns:=2 if words.size()==2 else 3
			var w:=918./columns
			for i in words.size():
				var a:=x+w*(i%columns)
				var b:=mid+(floorf(i/float(columns))-1)*114 if words.size()>3 else mid-67
				bn_btn("ans"+str(i),words[i],a,b,w-12,96,picked.has(i),23)
			if t=="reel":
				var order:=[]
				for n in picked:order.append(words[n])
				txt("   ›   ".join(order),C.x,mid+92,23,SEA,bn,1)
		"memory","tea":
			var interval:=memory_interval()
			var i:=floori(task_t/interval)
			var w:=911./words.size()
			for a in words.size():
				var on:bool=i<memory.size() and memory[i]==a and fposmod(task_t,interval)<interval*.78
				bn_btn("ans"+str(a),words[a],x+a*w+6,mid-42,w-12,113,on,24)
			if i<memory.size():txt("%d  /  %d"%[i+1,target],C.x,mid-78,25,SEA,FONT,1)
		"aim":
			var time:=maxf(0,countdown-task_t)
			if time<=0:timed_out=true
			txt("%.1f S"%time,C.x+343,C.y-250,27,SEA,FONT,2)
			panel(x,C.y-102,922,311,Color("0d2637"),11)
			for i in 14:rect(x+i*68,C.y-101,1,309,Color("ffffff0c"))
			for i in 5:rect(x,C.y-99+i*72,919,1,Color("ffffff0c"))
			if timed_out:
				txt("সময় শেষ",C.x,mid-36,29,RED,bn,1)
				btn("resetgame","TRY AGAIN",C.x-103,mid+3,206,66,true)
			else:
				var pos:=C+challenge_pos
				for r in [39,24,12]:draw_circle(pos,r,NIGHT if r==24 else SUN,true,-1,true)
				pieces["target"]=Rect2(pos-Vector2.ONE*44,Vector2.ONE*88)
				if cursor_pos.distance_to(challenge_pos)<55.+4.*int(g.inventory.get("light98",0)):draw_arc(pos,47,0,TAU,32,SEA,3,true)
				btn("fire","FIRE",W-126,H-115,100,66,true,23)
		"goal":
			panel(x+48,mid-82,827,184,Color("195442"),6)
			for i in 17:rect(C.x-355+i*44,mid-84,2,153,Color("f3fff16e"))
			for i in 5:rect(C.x-356,mid-82+i*33,712,2,Color("f3fff16e"))
			path([Vector2(C.x-356,mid+71),Vector2(C.x-356,mid-84),Vector2(C.x+356,mid-84),Vector2(C.x+356,mid+71)],PAPER,7)
			var a:=C.x-372+744*keeper()
			draw_circle(Vector2(a,mid-44),19,Color("df9963"))
			panel(a-27,mid-24,54,57,RED,10)
			path([Vector2(a-66,mid-31),Vector2(a,mid-3),Vector2(a+66,mid-31)],RED,17)
			path([Vector2(a-24,mid+67),Vector2(a,mid+25),Vector2(a+24,mid+67)],NIGHT,15)
			var b:=C.x-372+744*gauge()
			draw_circle(Vector2(b,mid+55),19,PAPER)
			diamond(Vector2(b,mid+55),10,NIGHT)
			btn("hit","SHOOT",C.x-140,mid+127,280,64,true,28)
		"beat":
			var f:=fposmod(task_t*.86,1.)
			var a:=Vector2(C.x,mid-8)
			draw_circle(a,47,SEA if absf(f-.75)<.137 else Color("16425b"))
			draw_arc(a,144-128*f,0,TAU,73,SUN,6,true)
			btn("hit","TAP",C.x-122,mid+131,244,61,true)
		"bat","tune":
			var pos:float=fposmod(task_t*(.592+score*.095),1.) if t=="bat" else gauge()
			var center:float=.78 if t=="bat" else aim_gate()
			var a:=C.x-360
			panel(a-29,mid-35,778,70,Color("194454"),11)
			panel(a+(center-.13)*720,mid-30,187,60,SUN if t=="bat" else SEA,8)
			for i in 36:rect(a+i*20,mid+40,2,14 if i%3==0 else 8,SKY)
			if t=="bat":
				draw_circle(Vector2(a+pos*720,mid),24,RED)
				draw_arc(Vector2(a+pos*720-19,mid),22,-1.1,1.1,15,PAPER,2)
			else:rect(a+pos*720-5,mid-52,10,104,PAPER)
			btn("hit","SWING" if t=="bat" else "LOCK",C.x-140,mid+118,280,71,true,28)

func arterial11(x:float,side:int)->Vector2:
	return Vector2(x,.53*x+1550.+165.*sin(x*.002) if side==0 else -.67*x-1500.+150.*sin(x*.0018))

var gps11_key:=Vector4(-99999,-99999,-99999,-99999)
var gps11_route:=PackedVector3Array()

func draw_gps11(from:Vector3,to:Vector3,focus:Vector2,center:Vector2,s:float,area:Rect2):
	if not g.city.layout.inside(coord(from)) or not g.city.layout.inside(coord(to)):return
	var key:=Vector4(roundf(from.x/25.),roundf(from.z/25.),roundf(to.x/25.),roundf(to.z/25.))
	if key!=gps11_key:
		gps11_key=key
		gps11_route=g.city.layout.map_route(from,to)
	var clip:=PackedVector2Array([area.position,Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y)])
	var pts:=PackedVector2Array()
	for v in gps11_route:pts.append(center+(coord(v)-focus)*s)
	if pts.size()<2:return
	for line in Geometry2D.intersect_polyline_with_polygon(pts,clip):
		if line.size()>1:draw_polyline(line,SUN,3.,true)

func map_road(a:Vector2,b:Vector2,focus:Vector2,center:Vector2,s:float,area:Rect2,width:float):
	var p:Vector2=center+(g.city.layout.warp(a)-focus)*s
	var q:Vector2=center+(g.city.layout.warp(b)-focus)*s
	var clip:=PackedVector2Array([area.position,Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y)])
	for seg in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([p,q]),clip):
		if seg.size()>1:draw_polyline(seg,Color("727b7f"),width,true)

func draw_local_map(focus:Vector2,center:Vector2,s:float,area:Rect2):
	draw_rect(area,[Color("506060"),Color("677f50"),Color("476854"),Color("30574a"),Color("aaa17c")][g.city.layout.region(g.city.layout.logical(focus))])
	var extent:=area.size*.5/s
	var start:Vector2i=Vector2i(((focus-extent)/100.).floor())-Vector2i.ONE
	var end:Vector2i=Vector2i(((focus+extent)/100.).ceil())+Vector2i.ONE
	for x in range(start.x,end.x):
		for z in range(start.y,end.y):
			var cell:=Vector2i(x,z)
			if not g.city.layout.inside(Vector2(cell)*100+Vector2(50,50)):continue
			if not g.city.layout.legacy(cell):
				var base:=Vector2(cell)*100
				for j in range(0,100,10):
					map_road(base+Vector2(j,0),base+Vector2(j+10,0),focus,center,s,area,14.*s)
					map_road(base+Vector2(0,j),base+Vector2(0,j+10),focus,center,s,area,14.*s)
				if g.city.terrain11.diagonal(cell):
					var ends:PackedVector2Array=g.city.terrain11.diagonal_ends(cell)
					for j in 10:map_road(ends[0].lerp(ends[1],j*.1),ends[0].lerp(ends[1],(j+1)*.1),focus,center,s,area,6.*s)
				for item in g.city.parcel_map.get(cell,[]):
					var mid:Vector2=center+(g.city.layout.warp(item[0])-focus)*s
					var r:=Rect2(mid-item[1]*s*.5,item[1]*s).intersection(area)
					if r.has_area():draw_rect(r,Color("b4aca0"))
				continue
			var origin:=center+(Vector2(cell)*100-focus)*s
			var id:int=g.city.district(cell)
			var land:=Rect2(origin+Vector2.ONE*7*s,Vector2.ONE*86*s).intersection(area)
			if land.has_area():
				draw_rect(land,Color("536b55") if id in [1,14,20,21,22,23] else (Color("317e96") if id==19 else Color("273c46")))
			for footprint in g.city.map_footprints(id):
				var r:=Rect2(origin+footprint[0]*s,footprint[1]*s).intersection(area)
				if not r.has_area():continue
				draw_rect(r,Color("b4aca0").darkened(clampf(1.-footprint[2]/28.,.0,.25)))
				if r.size.x>4 and r.size.y>4:
					draw_rect(r,Color("192d38"),false,1)
					var inner:=r.grow(-1.7)
					if inner.size.x>7 and inner.size.y>7:
						draw_rect(Rect2(inner.position,inner.size*Vector2(.44,.54)),Color("82796c"))
						draw_circle(inner.position+inner.size*Vector2(.74,.34),minf(inner.size.x,inner.size.y)*.12,Color("37474b"))
						draw_line(inner.position+inner.size*Vector2(.18,.87),inner.position+inner.size*Vector2(.8,.87),Color("e4d1a6"),1.)
	for sid in g.local98.stations:
		var stop:Vector2=center+(coord(DB.SPOTS[sid])-focus)*s
		if area.grow(-13).has_point(stop):
			draw_circle(stop,11,Color("007968"))
			txt("M",stop.x,stop.y,15,PAPER,FONT,1)

func call_screen():
	header("PHONE","URBAN  OS  /  VOICE CALL",730,490)
	var id:int=maxi(g.caller,0)
	portrait(id,Rect2(C.x-53,C.y-159,106,114))
	txt(CP.NAMES[id],C.x,C.y-11,35,SUN,ITALIC,1)
	if g.call_state=="ringing":
		txt("RINGING   • • •",C.x,C.y+47,27,SEA,FONT,1)
	else:
		para(g.call_text,C.x-300,C.y+22,600,23,3)
		if g.call_state=="talk":
			bn_btn("reply_yes","ফ্রি রোমে কাজ নাও" if g.story else "হ্যাঁ, করব",C.x-310,C.y+104,300,58,true)
			bn_btn("reply_later","পরে কথা বলি",C.x+10,C.y+104,300,58)
		elif g.call_state=="reply" and g.reward=="accepted":
			btn("call_go","GO   /   "+DB.PLACES[g.social_target],C.x-253,C.y+104,506,58,true,23)
	btn("hangup","END CALL",C.x-100,C.y+182,200,53,false,23)

func camera_screen():
	var frame:=Rect2(80,72,W-160,H-176)
	draw_rect(frame,Color("eff4f4"),false,2)
	for a in [1.,2.]:
		draw_line(Vector2(frame.position.x+frame.size.x*a/3,frame.position.y),Vector2(frame.position.x+frame.size.x*a/3,frame.end.y),Color("ffffff52"),1)
		draw_line(Vector2(frame.position.x,frame.position.y+frame.size.y*a/3),Vector2(frame.end.x,frame.position.y+frame.size.y*a/3),Color("ffffff52"),1)
	txt("CAMERA  /  "+("REC" if g.camera_recording else "READY"),105,40,26,RED if g.camera_recording else PAPER)
	if g.camera_subject:txt("Keep Hyper inside the centre frame",C.x,40,22,SUN,FONT,1)
	if g.camera_recording:
		panel(C.x-150,H-88,300,9,NIGHT)
		rect(C.x-150,H-88,300*clampf(g.camera_progress/(6. if int(g.choices.get(29,0))==0 else 8.),0.,1.),9,RED)
	if g.player.identity==4 and not g.player.ride and not g.camera_recording and g.camera_return!="mission":
		btn("self_reel","NORMAL" if g.camera_subject else "DANCE",C.x+136,H-67,140,51,false,18)
	btn("photo","PHOTO",C.x-206,H-67,158,51)
	btn("record","STOP" if g.camera_recording else "RECORD",C.x-38,H-67,158,51,true)
	btn("close","BACK",W-125,22,99,45)

var gallery_cache:Dictionary={}
var replay_t:=0.
var replay_texture:ImageTexture
var replay_loaded:=-1
func gallery_screen():
	header("GALLERY","LOCAL  GAME  PHOTOS   /   "+str(g.gallery_count),870,540)
	var shown:=mini(g.gallery_count,6)
	if shown==0:txt("No photos yet",C.x,C.y,32,SKY,FONT,1)
	for i in shown:
		var id:int=g.gallery_count-i
		if not gallery_cache.has(id):
			var img:=Image.load_from_file("user://photo_"+str(id)+".png")
			if img and not img.is_empty():gallery_cache[id]=ImageTexture.create_from_image(img)
		if gallery_cache.has(id):
			var a:=Rect2(C.x-387+(i%3)*260,C.y-142+floori(i/3.)*156,248,140)
			draw_texture_rect(gallery_cache[id],a,false)
			if DirAccess.dir_exists_absolute("user://clip_"+str(id)):
				btn("clip_"+str(id),"▶ PLAY",a.position.x+73,a.end.y-45,102,38,true,18)

func fishing_screen():
	header("FISHING","LAKESIDE   /   2 FISH",760,470)
	var center:=Vector2(C.x,C.y-8)
	if sports.cast_age>0.:
		var hook:=center+Vector2(14*sin(ui_t*4.),-51)
		draw_line(center+Vector2(149,-140),hook,Color("c1d2da"),2.)
		draw_arc(hook+Vector2(0,5),6,0,PI,12,PAPER,2.)
		var ink:Color=[Color("9caa9e"),Color("929ba4"),Color("80acb1"),Color("7a8580"),Color("b0afa5")][sports.fish_index]
		var ax:=Vector2(sin(ui_t*5.)*.18,1.).normalized()
		var tangent:=Vector2(ax.y,-ax.x)
		for i in 22:
			var rad:=sqrt(maxf(0,1.-pow((i-10.5)/11.,2.)))*31.
			var at:=hook+ax*(i*5.+6.)
			draw_line(at-tangent*rad,at+tangent*rad,ink.lightened(.17*sin(i*.16)),6.)
			draw_line(at-tangent*rad,at-tangent*rad*.59,ink.darkened(.36),5.)
		var tip:=hook+ax*110.
		draw_colored_polygon(PackedVector2Array([tip,tip+ax*32.+tangent*27.,tip+ax*24.,tip+ax*32.-tangent*27.]),ink.darkened(.24))
		draw_circle(hook+ax*21.+tangent*7.,5,PAPER)
		draw_circle(hook+ax*21.+tangent*7.,3,NIGHT)
		txt(sports.catch_name+"   /   %.2f কেজি"%sports.catch_kg,C.x,C.y+127,27,SUN,bn,1)
		txt("%d / 2"%score,C.x,C.y-183,24,SEA,FONT,1)
		return
	for a in 7:draw_arc(center,25+a*18,0,TAU,50,Color(.3,.7,.8,.53-a*.06),2,true)
	var on:bool=sports.delivery>5. and sports.delivery<6.3
	draw_circle(center,15,RED if on else PAPER,true,-1,true)
	txt("BITE! REEL IN" if on else "WAIT FOR THE FLOAT",C.x,C.y+135,25,SUN if on else SKY,FONT,1)
	txt("%d / 2     "%score+sports.note,C.x,C.y-186,23,SEA,FONT,1)
	btn("fish_hit","REEL IN",C.x-116,C.y+181,232,56,true)
func tea_screen():
	panel(C.x-455,H-182,910,151,NIGHT,15,Color("ffffff42"))
	txt("FIVE CUPS • SHARE THE TEA",C.x,H-155,27,SUN,ITALIC,1)
	var labels:=["RAN","Hyper","Arnob","Jarif","Hanif"]
	for i in 5:
		btn("ans"+str(i),labels[i]+(" ✓" if picked.has(i) else ""),C.x-433+i*174,H-120,166,58,picked.has(i),20)
	txt("চা দেওয়া হয়েছে  "+str(score)+"/5",C.x,H-49,20,PAPER,bn,1)
	btn("close","BACK",W-120,23,90,45)

func replay_screen():
	var ph:=minf(624.,H-56.)
	var sr:Rect2=phone_ui_v._draw_phone_chassis(self,clampf(W-500.,24.,W-352.),(H-ph)*.5,336.,ph)
	phone_ui_v._draw_status_bar(self,sr,g)
	var bounds:=sr.grow_individual(-3,-30,-3,-70)
	rect(bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y,Color.BLACK)
	btn("close","BACK TO GALLERY",sr.position.x+16,sr.end.y-54,sr.size.x-32,42,true,17)
	var dir:="user://clip_"+str(g.replay_id)
	var files:=DirAccess.get_files_at(dir)
	if files.size()==0:return
	var idx:=floori(replay_t/.18)%files.size()
	if idx!=replay_loaded or replay_texture==null:
		var frame:=Image.load_from_file(dir+"/%03d.jpg"%idx)
		if frame and not frame.is_empty():replay_texture=ImageTexture.create_from_image(frame)
		replay_loaded=idx
	if replay_texture:
		var dims:=replay_texture.get_size()
		var fitted:=dims*minf(bounds.size.x/dims.x,bounds.size.y/dims.y)
		draw_texture_rect(replay_texture,Rect2(bounds.get_center()-fitted*.5,fitted),false)

func lift14():
	header("HOSTEL LIFT","LEVEL "+str(g.campus.current+1),810,570)
	var x:=C.x-365.
	var y:=C.y-175.
	for i in 7:
		btn("lift14_"+str(i),str(i+1)+"   "+g.campus.LEVELS[i],x+(i%2)*370,y+floori(i/2.)*75,355,65,i==g.campus.current,22)
	btn("close","BACK",x+370,y+225,355,65)

func draw_h_route(focus:Vector2,center:Vector2,s:float,area:Rect2):
	var clip:=PackedVector2Array([area.position,Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y)])
	var pts:=PackedVector2Array()
	for v in nav_h.route:pts.append(center+(coord(v)-focus)*s)
	if pts.size()>1:
		for line in Geometry2D.intersect_polyline_with_polygon(pts,clip):
			if line.size()>1:draw_polyline(line,SUN,3.,true)
