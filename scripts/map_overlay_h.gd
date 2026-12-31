extends RefCounted
## Phase H — 15×15 km² Hierarchical Interactive Map Overlay (-7500..+7500 m).
## Zoom tiers reveal: AREA -> TOWN -> SECTOR -> VILLAGE / PARA -> ABASHON (real names, no raw numbers).
## Includes rich Red Team gang/boss dossiers (crimson highlight, power, henchmen, properties, factories),
## distinct POI icons (Hospital, Fire, Fuel Pump, College, Stadium, Garage, Showroom, Workshop, Police, Factory),
## player-owned MY HOME / MY BIZ badges, and live Sector/Town crossing banner helper.
## Preserves SPOT_CATEGORIES (0..27 = 28 landmarks) untouched.

const MIN_ZOOM := 0.80
const MAX_ZOOM := 6.0

# 15x15 km² Hierarchical Region Definitions (real names across 5 zoom tiers)
const ZONE_REGIONS := [
	{"id":"mirpur",    "area":"Mirpur Metro",       "town":"Mirpur-10 Town",     "sector":"Sector 01 • Mirpur Central", "village":"Kazipara Village",    "abashon":"Trust Abashon",      "center":Vector2(0, 0),          "radius":2100.0, "gang":"Blue Team Safe Zone"},
	{"id":"old_dhaka", "area":"Old Dhaka",          "town":"Sadarghat Town",     "sector":"Sector 02 • Heritage Arch",  "village":"Banglabazar Para",    "abashon":"Lalbagh Court",      "center":Vector2(1800, 1900),    "radius":1850.0, "gang":"Red Arch"},
	{"id":"gazipur",   "area":"Gazipur Industrial", "town":"Tongi Town",         "sector":"Sector 03 • Northline Hub",  "village":"Konabari Village",    "abashon":"Apex Mill Block",    "center":Vector2(-1500, -3400),  "radius":2200.0, "gang":"Northline"},
	{"id":"madhabdi",  "area":"Madhabdi Textile",   "town":"Madhabdi Town",      "sector":"Sector 04 • Loom District",  "village":"Shekherchar Gram",    "abashon":"Copper Block B",     "center":Vector2(5000, 3600),    "radius":2200.0, "gang":"Copper Thread"},
	{"id":"bogura",    "area":"Bogura Corridor",    "town":"Twin Field Town",    "sector":"Sector 05 • Twin Arena",     "village":"Sherpur Para",        "abashon":"Greenview Abashon",  "center":Vector2(-3900, 1200),   "radius":2100.0, "gang":"Twin Field"},
	{"id":"noakhali",  "area":"Noakhali Delta",     "town":"Maijdee Town",       "sector":"Sector 06 • Delta Strip",    "village":"Sonaimuri Gram",      "abashon":"Delta Riders Block", "center":Vector2(4600, -2400),   "radius":2200.0, "gang":"Delta Riders"},
	{"id":"skyline",   "area":"Dhaka Skyline",      "town":"Glass Crown Town",   "sector":"Sector 07 • High-Rise HQ",   "village":"Gulshan Para",        "abashon":"Legacy Heights",     "center":Vector2(2800, -3800),   "radius":1900.0, "gang":"Glass Crown"},
	{"id":"hills",     "area":"Bandarban Hills",    "town":"Hill Base Town",     "sector":"Sector 08 • Mountain Pass",  "village":"Nilgiri Gram",        "abashon":"Cloud Ridge Block",  "center":Vector2(-4600, -5600),  "radius":2500.0, "gang":"Hill Crest"},
	{"id":"forest",    "area":"Sundarban Forest",   "town":"Mangrove Outpost",   "sector":"Sector 09 • Deep Jungle",    "village":"Karamjal Gram",       "abashon":"Ranger Eco Camp",    "center":Vector2(-5600, 4600),   "radius":2400.0, "gang":"Forest Trail"},
	{"id":"coast",     "area":"Cox's Bazar & Sea",  "town":"Marine Drive Town",  "sector":"Sector 10 • Saint Martin",   "village":"Inani Beach Gram",    "abashon":"Blue Wave Abashon",  "center":Vector2(-2300, 6200),   "radius":2600.0, "gang":"Coastal Safe Zone"},
	{"id":"river",     "area":"Padma Riverfront",   "town":"Mawa Ferry Town",    "sector":"Sector 11 • River Bridge",   "village":"River Char Gram",     "abashon":"Padma Vista Block",  "center":Vector2(2400, 5800),    "radius":2200.0, "gang":"River Route"},
	{"id":"campus",    "area":"Campus District",    "town":"Commerce Town",      "sector":"Sector 12 • University Ave", "village":"Tolarbagh Para",      "abashon":"Rupnagar Abashon",   "center":Vector2(-1900, 1400),   "radius":1450.0, "gang":"Campus Rival"},
]

# Fictional Red Team Gang / Boss Territories with full dossier data
const TERRITORIES := [
	{
		"id":"red_arch","name":"Red Arch (Old Dhaka)","boss":"Fuad & Mahmud (ULC_01)","power":96,
		"henchmen":38,"properties":6,"factories":"2 Textile Mills • 1 Spice Plant",
		"story":"Heritage lane control & dockyard contracts.","center":Vector2(1800.0, 1900.0),"radius":760.0,
		"color":Color(0.88, 0.20, 0.22, 0.22),"border":Color(0.96, 0.34, 0.34, 0.80),"glyph":"R"
	},
	{
		"id":"northline","name":"Northline (Gazipur)","boss":"Mahfuj & Maruf (ULC_08)","power":96,
		"henchmen":44,"properties":8,"factories":"3 Garment Factories • 2 Depots",
		"story":"Industrial highway routes & cargo depots.","center":Vector2(-1500.0, -3400.0),"radius":820.0,
		"color":Color(0.88, 0.20, 0.22, 0.22),"border":Color(0.96, 0.34, 0.34, 0.80),"glyph":"N"
	},
	{
		"id":"glass_crown","name":"Glass Crown HQ","boss":"Muntasir & Elfan (ULC_09)","power":96,
		"henchmen":52,"properties":11,"factories":"2 Tech Towers • 2 Holdings • 1 Mall",
		"story":"Skyline headquarters — top-tier fictional rivals.","center":Vector2(2800.0, -3800.0),"radius":840.0,
		"color":Color(0.90, 0.16, 0.20, 0.26),"border":Color(1.0, 0.30, 0.30, 0.90),"glyph":"👑"
	},
	{
		"id":"copper_thread","name":"Copper Thread Yard","boss":"Akash (Madhabdi)","power":88,
		"henchmen":26,"properties":5,"factories":"3 Weaving Sheds • 1 Freight Yard",
		"story":"Regional textile hub & supply contracts.","center":Vector2(5000.0, 3600.0),"radius":760.0,
		"color":Color(0.88, 0.36, 0.22, 0.22),"border":Color(0.98, 0.50, 0.32, 0.82),"glyph":"C"
	},
	{
		"id":"delta_riders","name":"Delta Riders","boss":"Jihad & Tanjil (Noakhali)","power":90,
		"henchmen":31,"properties":4,"factories":"2 Bike Garages • 1 Fuel Depot",
		"story":"Fast highway rider crew & night sprints.","center":Vector2(4600.0, -2400.0),"radius":740.0,
		"color":Color(0.86, 0.24, 0.32, 0.22),"border":Color(0.96, 0.42, 0.46, 0.80),"glyph":"D"
	},
	{
		"id":"twin_field","name":"Twin Field Crew","boss":"Talha, Rakib, Tanvir, Abid","power":92,
		"henchmen":36,"properties":7,"factories":"1 Agro Plant • 2 Warehouses",
		"story":"Spans Bogura corridor & Mirpur outskirts.","center":Vector2(-3900.0, 1200.0),"radius":780.0,
		"color":Color(0.84, 0.22, 0.26, 0.22),"border":Color(0.95, 0.40, 0.42, 0.80),"glyph":"T"
	},
	{
		"id":"restricted_sector","name":"Restricted Sector 04","boss":"City Security Perimeter","power":98,
		"henchmen":40,"properties":2,"factories":"High-Security Command Base",
		"story":"Unauthorized entry escalates wanted alert level.","center":Vector2(-4200.0, -4200.0),"radius":360.0,
		"color":Color(0.55, 0.58, 0.62, 0.28),"border":Color(0.96, 0.32, 0.26, 0.88),"glyph":"!"
	},
]

# Complete categorized POI icons (Hospital, Fire, Fuel Pump, College, Stadium, Garage, Showroom, Workshop, Police, Shop, Factory)
const POI_STYLES := {
	"hospital":   {"glyph": "H", "label": "Hospital",         "color": Color("d94f4f")},
	"fire":       {"glyph": "F", "label": "Fire Station",     "color": Color("ea580c")},
	"fuel":       {"glyph": "⛽", "label": "Fuel Pump",        "color": Color("f59e0b")},
	"police":     {"glyph": "P", "label": "Police / Court",   "color": Color("3f7ad6")},
	"metro":      {"glyph": "M", "label": "Metro Station",    "color": Color("27a896")},
	"college":    {"glyph": "C", "label": "College / Campus", "color": Color("d49f35")},
	"shop":       {"glyph": "S", "label": "Market / Mall",    "color": Color("c7742e")},
	"garage":     {"glyph": "G", "label": "Garage / Auto",    "color": Color("8670d4")},
	"showroom":   {"glyph": "V", "label": "Car/Bike Showroom","color": Color("0ea5e9")},
	"workshop":   {"glyph": "W", "label": "Repair Workshop",  "color": Color("14b8a6")},
	"sports":     {"glyph": "E", "label": "Stadium / Sports", "color": Color("2eb872")},
	"food":       {"glyph": "R", "label": "Food / Tea",       "color": Color("e08543")},
	"tourism":    {"glyph": "T", "label": "Park / Landmark",  "color": Color("4aaed4")},
	"transport":  {"glyph": "B", "label": "Bus Terminal",     "color": Color("7490a3")},
	"residence":  {"glyph": "⌂", "label": "Residence / Home", "color": Color("b0ae98")},
	"factory":    {"glyph": "≡", "label": "Factory / Plant",  "color": Color("64748b")},
}

const SPOT_CATEGORIES := {
	0: "food", 1: "college", 2: "shop", 3: "tourism", 4: "shop",
	5: "college", 6: "residence", 7: "residence", 8: "food", 9: "shop",
	10: "sports", 11: "garage", 12: "sports", 13: "sports", 14: "tourism",
	15: "transport", 16: "college", 17: "hospital", 18: "police", 19: "police",
	20: "metro", 21: "metro", 22: "shop", 23: "tourism", 24: "metro",
	25: "metro", 26: "metro", 27: "food",
}

const EXTRA_CIVIC_POIS := [
	{"name":"Mirpur Fire Station",     "cat":"fire",     "pos":Vector2(-320, 480)},
	{"name":"Old Dhaka Fire HQ",       "cat":"fire",     "pos":Vector2(1540, 1720)},
	{"name":"Mirpur-10 Fuel Pump",     "cat":"fuel",     "pos":Vector2(340, -180)},
	{"name":"Gazipur Highway Fuel",    "cat":"fuel",     "pos":Vector2(-1200, -2950)},
	{"name":"Cox's Marine Fuel",       "cat":"fuel",     "pos":Vector2(-2150, 5880)},
	{"name":"Apex Auto Showroom",      "cat":"showroom", "pos":Vector2(620, 140)},
	{"name":"Legacy Bike Showroom",    "cat":"showroom", "pos":Vector2(-460, 260)},
	{"name":"Jarif Custom Workshop",   "cat":"workshop", "pos":Vector2(-210, -410)},
	{"name":"Delta Bike Workshop",     "cat":"workshop", "pos":Vector2(4320, -2180)},
	{"name":"Gazipur Knitwear Plant",  "cat":"factory",  "pos":Vector2(-1680, -3560)},
	{"name":"Madhabdi Loom Factory",   "cat":"factory",  "pos":Vector2(4840, 3440)},
]

var zoom_factor: float = 1.0
var selected_territory: Dictionary = {}
var selected_spot: int = -1
var selected_info: Dictionary = {}
var show_side_list: bool = false

func set_zoom(value: float) -> float:
	if not is_finite(value):
		return zoom_factor
	zoom_factor = clampf(value, MIN_ZOOM, MAX_ZOOM)
	return zoom_factor

func apply_pinch(ratio: float) -> float:
	if not is_finite(ratio) or ratio <= 0.0:
		return zoom_factor
	return set_zoom(zoom_factor * ratio)

func clear_selection():
	selected_spot = -1
	selected_territory = {}
	selected_info = {}

func zoom_tier_name() -> String:
	if zoom_factor < 1.15: return "AREA"
	if zoom_factor < 1.85: return "TOWN"
	if zoom_factor < 2.85: return "SECTOR"
	if zoom_factor < 4.00: return "VILLAGE"
	return "ABASHON"

func zone_at(world_pos: Vector2) -> Dictionary:
	var best: Dictionary = ZONE_REGIONS[0]
	var best_d := INF
	for r in ZONE_REGIONS:
		var d: float = world_pos.distance_to(r.center)
		if d < best_d:
			best_d = d
			best = r
	return best

func label_for_zoom(region: Dictionary) -> String:
	var tier := zoom_tier_name()
	match tier:
		"TOWN": return str(region.town)
		"SECTOR": return str(region.sector)
		"VILLAGE": return str(region.village)
		"ABASHON": return str(region.abashon)
		_: return str(region.area)

func spot_style(index: int) -> Dictionary:
	var cat: String = str(SPOT_CATEGORIES.get(index, "tourism"))
	var st: Dictionary = POI_STYLES.get(cat, POI_STYLES["tourism"]).duplicate()
	st["category"] = cat
	return st

func build_spot_info(index: int, place_name: String, origin_pos: Vector2, spot_pos: Vector2) -> Dictionary:
	var st := spot_style(index)
	return {
		"type": "spot",
		"index": index,
		"name": place_name,
		"category": st.label,
		"glyph": st.glyph,
		"color": st.color,
		"distance_m": roundi(origin_pos.distance_to(spot_pos)),
	}

func find_territory_at(world_pos: Vector2) -> Dictionary:
	for row in TERRITORIES:
		if world_pos.distance_to(row.center) <= float(row.radius):
			return row
	return {}

func select_at(world_pos: Vector2, spot_positions: Array, threshold: float = 65.0) -> Dictionary:
	clear_selection()
	var best_dist := threshold
	for i in spot_positions.size():
		var p: Vector3 = spot_positions[i]
		var d: float = world_pos.distance_to(Vector2(p.x, p.z))
		if d <= best_dist:
			best_dist = d
			selected_spot = i
	if selected_spot >= 0:
		return {"type": "spot", "index": selected_spot}
	var terr := find_territory_at(world_pos)
	if not terr.is_empty():
		selected_territory = terr
		selected_info = {
			"type": "territory",
			"name": str(terr.name),
			"category": "%s • PWR %d" % [str(terr.boss), int(terr.get("power", 90))],
			"story": "Members: %d • Props: %d • %s" % [int(terr.get("henchmen", 20)), int(terr.get("properties", 4)), str(terr.get("factories", ""))],
			"color": terr.border,
			"glyph": str(terr.get("glyph", "★")),
		}
		return {"type": "territory", "data": terr}
	return {"type": "point", "pos": world_pos}

func draw_poi_icon(h, pt: Vector2, index: int, selected: bool = false, compact: bool = false, label_text: String = ""):
	var st := spot_style(index)
	var rad: float = (5.8 if compact else (15.0 if selected else 12.0))
	h.draw_circle(pt, rad + (2.4 if selected else 1.5), h.SUN if selected else Color("0a131c"))
	h.draw_circle(pt, rad, st.color)
	if not compact:
		h.txt(str(st.glyph), pt.x, pt.y, 13 if selected else 11, Color("ffffff"), h.FONT, 1)
		if zoom_factor >= 1.5 and not label_text.is_empty():
			h.txt(label_text, pt.x, pt.y + rad + 10.0, 10, h.PAPER, h.bn, 1, 130)

func draw_territories(h, focus: Vector2, center: Vector2, scale_factor: float, area: Rect2):
	# 1. Draw hierarchical zoom-adaptive region names (AREA -> TOWN -> SECTOR -> VILLAGE -> ABASHON)
	for reg in ZONE_REGIONS:
		var rpt: Vector2 = center + (Vector2(reg.center.x, reg.center.y) - focus) * scale_factor
		if area.has_point(rpt):
			var lbl := label_for_zoom(reg)
			h.txt(lbl, rpt.x, rpt.y - 26.0, 12 if zoom_factor < 2.2 else 14, Color(0.95, 0.96, 1.0, 0.72), h.FONT, 1, 180)
	# 2. Draw Red Team Gang & Boss territories (highlight bright crimson when selected!)
	for row in TERRITORIES:
		var pt: Vector2 = center + (Vector2(row.center.x, row.center.y) - focus) * scale_factor
		var rad: float = float(row.radius) * scale_factor
		if rad < 3.0 or not area.grow(rad).has_point(pt):
			continue
		var clipped_r: float = minf(rad, minf(area.size.x, area.size.y) * 0.48)
		if area.has_point(pt):
			var is_sel: bool = str(selected_territory.get("id", "")) == str(row.id)
			var fill_col: Color = Color(0.92, 0.12, 0.16, 0.36) if is_sel else row.color
			h.draw_circle(pt, clipped_r, fill_col)
			h.draw_arc(pt, clipped_r, 0.0, TAU, 48, Color("ff3b30") if is_sel else row.border, 3.5 if is_sel else 2.0, true)
			h.draw_circle(pt, 11.0, Color("7f1d1d"))
			h.txt(str(row.get("glyph", "R")), pt.x, pt.y, 11, h.SUN, h.FONT, 1)
			h.txt(str(row.name), pt.x, pt.y + 18.0, 11, h.PAPER, h.FONT, 1, 160)
	# 3. Extra named civic icons (Fire Stations, Fuel Pumps, Showrooms, Workshops, Factories)
	for ex in EXTRA_CIVIC_POIS:
		var ept: Vector2 = center + (Vector2(ex.pos.x, ex.pos.y) - focus) * scale_factor
		if not area.has_point(ept): continue
		var est: Dictionary = POI_STYLES.get(str(ex.cat), POI_STYLES["tourism"])
		h.draw_circle(ept, 9.5, Color("0a131c"))
		h.draw_circle(ept, 8.0, est.color)
		h.txt(str(est.glyph), ept.x, ept.y, 9, Color("ffffff"), h.FONT, 1)
		if zoom_factor >= 1.35:
			h.txt(str(ex.name), ept.x, ept.y + 15.0, 9, h.PAPER, h.FONT, 1, 110)

func draw_owned_properties(h, world, focus: Vector2, center: Vector2, scale_factor: float, area: Rect2):
	if world == null: return
	# Highlight player's home/owned properties in glowing gold/emerald!
	var home_pos := Vector2(180.0, -240.0)
	var hpt: Vector2 = center + (home_pos - focus) * scale_factor
	if area.has_point(hpt):
		h.draw_circle(hpt, 13.0, Color("10b981"))
		h.draw_arc(hpt, 15.0, 0.0, TAU, 32, h.SUN, 2.2, true)
		h.txt("⌂", hpt.x, hpt.y, 12, Color("ffffff"), h.FONT, 1)
		h.txt("MY HOME", hpt.x, hpt.y + 20.0, 10, Color("6ee7b7"), h.FONT, 1)

func draw_popup_card(h, px: float, py: float, pw: float, ph: float, fallback_text: String):
	h.panel(px, py, pw, ph, Color("0d1c28"), 9, Color("ef444480") if str(selected_info.get("type", "")) == "territory" else Color("ffffff38"))
	if not selected_info.is_empty():
		var col: Color = selected_info.get("color", h.SUN)
		h.draw_circle(Vector2(px + 24.0, py + ph * 0.5), 15.0, col)
		if selected_info.has("glyph"):
			h.txt(str(selected_info.glyph), px + 24.0, py + ph * 0.5, 13, Color("ffffff"), h.FONT, 1)
		else:
			h.txt("★", px + 24.0, py + ph * 0.5, 13, Color("ffffff"), h.FONT, 1)
		var sub: String = str(selected_info.get("category", ""))
		if selected_info.has("distance_m"):
			sub += "  •  %d m" % int(selected_info.distance_m)
		elif selected_info.has("story"):
			sub += "  •  " + str(selected_info.story)
		h.txt(str(selected_info.get("name", "")), px + 48.0, py + 20.0, 16, h.SUN, h.FONT, 0, pw - 62.0)
		h.txt(sub, px + 48.0, py + 43.0, 12, h.PAPER, h.FONT, 0, pw - 62.0)
	else:
		h.txt(fallback_text, px + pw * 0.5, py + ph * 0.5, 15, h.SKY, h.FONT, 1, pw - 20.0)

func side_missions_for_spot(world, spot_id: int) -> Array:
	if world == null or world.get("red_vs_blue_w") == null:
		return []
	return world.red_vs_blue_w.side_missions_at_venue(spot_id)

func draw_side_mission_badges(h, world, spots: Array, focus: Vector2, center: Vector2, scale_factor: float, area: Rect2):
	if world == null or world.get("red_vs_blue_w") == null:
		return
	var rvb = world.red_vs_blue_w
	for i in spots.size():
		var sms: Array = rvb.side_missions_at_venue(i)
		if sms.is_empty(): continue
		var pending := 0
		for sm in sms:
			if not bool(rvb.cleared_side_missions.get(str(sm.get("id", "")), false)):
				pending += 1
		if pending <= 0: continue
		var p: Vector3 = spots[i]
		var pt: Vector2 = center + (Vector2(p.x, p.z) - focus) * scale_factor + Vector2(12.0, -12.0)
		if not area.has_point(pt): continue
		h.draw_circle(pt, 7.5, Color("0a131c"))
		h.draw_circle(pt, 6.0, Color("38bdf8"))
		h.txt(str(pending), pt.x, pt.y, 9, Color("06131c"), h.FONT, 1)

func draw_stadium_badges(h, world, focus: Vector2, center: Vector2, scale_factor: float, area: Rect2):
	if world == null or world.get("stadium_sports_t") == null:
		return
	var sys = world.stadium_sports_t
	var day: int = int(world.life.state.day) if (world.get("life") != null and world.life.state != null) else 1
	for st in sys.all_stadiums():
		var p: Vector3 = st.pos
		var pt: Vector2 = center + (Vector2(p.x, p.z) - focus) * scale_factor
		if not area.has_point(pt): continue
		var sid: String = str(st.id)
		var is_cric: bool = (sid == "sbn_cricket")
		var m: Dictionary = sys.schedule_for_day(sid, day)
		var is_nat: bool = bool(m.get("is_national", false))
		var col: Color = Color("16a34a") if is_cric else Color("2563eb")
		h.draw_circle(pt, 13.0 if is_nat else 11.0, Color("f8fafc") if is_nat else Color("0a131c"))
		h.draw_circle(pt, 10.5 if is_nat else 9.0, col)
		h.txt("CR" if is_cric else "FB", pt.x, pt.y, 9, Color("ffffff"), h.FONT, 1)
		h.txt("Mirpur SBNCS" if is_cric else "Gulistan NFS", pt.x, pt.y + 18.0, 9, Color("f8fafc"), h.FONT, 1)

# Physical Urban Metro Rail & Intercity Tour Train route polylines across 15x15 km²
const METRO_STATIONS := [
	{"name":"Uttara North",     "pos":Vector2(-1200, -3200)},
	{"name":"Mirpur-11 Metro",  "pos":Vector2(-600, -1400)},
	{"name":"Mirpur-10 Metro",  "pos":Vector2(0, 0)},
	{"name":"Kazipara Metro",   "pos":Vector2(300, 900)},
	{"name":"Agargaon Metro",   "pos":Vector2(650, 1750)},
	{"name":"Farmgate Metro",   "pos":Vector2(1150, 2600)},
	{"name":"Motijheel Metro",  "pos":Vector2(2150, 3200)},
]
const TRAIN_STATIONS := [
	{"name":"Bogura Rail",      "pos":Vector2(-3900, 1200)},
	{"name":"Gazipur Junction", "pos":Vector2(-1500, -3400)},
	{"name":"Dhaka Central",    "pos":Vector2(1800, 1900)},
	{"name":"Madhabdi Rail",    "pos":Vector2(5000, 3600)},
	{"name":"Noakhali Rail",    "pos":Vector2(4600, -2400)},
	{"name":"Mawa River Rail",  "pos":Vector2(2400, 5800)},
	{"name":"Cox's Bazar Pier", "pos":Vector2(-2300, 6200)},
]
const RAIL_CROSSINGS := [
	Vector2(-900, -2200), Vector2(450, 1300), Vector2(3100, 2600), Vector2(2100, 3900), Vector2(100, 6000)
]

func draw_bounty_icons(h, world, focus: Vector2, center: Vector2, scale_factor: float, area: Rect2):
	if world == null or world.get("bounty_system_v") == null:
		return
	var bs = world.bounty_system_v
	if bs.active_bounty.is_empty():
		return
	var bp: Vector3 = bs.active_bounty.get("pos", Vector3.ZERO)
	var pt := center + (Vector2(bp.x, bp.z) - focus) * scale_factor
	if not area.grow(-6).has_point(pt):
		return
	# Glowing red/gold pulsing target marker for moving boss/gang/villain
	h.draw_circle(pt, 13.0, Color("ef444455"))
	h.draw_circle(pt, 8.5, Color("dc2626"))
	h.draw_arc(pt, 10.5, 0.0, TAU, 20, Color("fbbf24"), 2.0, true)
	h.txt("!", pt.x, pt.y + 5.0, 13, Color("fef08a"), h.FONT, 1)
	if scale_factor >= 0.06:
		var lbl := "🎯 " + str(bs.active_bounty.get("tier", "BOSS"))
		h.panel(pt.x - 42.0, pt.y - 30.0, 84.0, 18.0, Color("1a0a0ae0"), 5, Color("ef4444"))
		h.txt(lbl, pt.x, pt.y - 17.0, 10, Color("fde047"), h.FONT, 1, 78)

func draw_transit_routes(h, focus: Vector2, center: Vector2, scale_factor: float, area: Rect2):
	# 1. Urban Metro Rail Line (emerald/teal)
	var mpts := PackedVector2Array()
	for st in METRO_STATIONS:
		mpts.append(center + (st.pos - focus) * scale_factor)
	if mpts.size() > 1:
		h.draw_polyline(mpts, Color("10b981"), 3.2, true)
	for st in METRO_STATIONS:
		var pt: Vector2 = center + (st.pos - focus) * scale_factor
		if area.has_point(pt):
			h.draw_circle(pt, 6.5, Color("064e3b"))
			h.draw_circle(pt, 4.8, Color("34d399"))
			if zoom_factor >= 1.3:
				h.txt(str(st.name), pt.x, pt.y - 10.0, 9, Color("a7f3d0"), h.FONT, 1)
	# 2. Tour Train Intercity Rail Line (amber/gold)
	var tpts := PackedVector2Array()
	for st in TRAIN_STATIONS:
		tpts.append(center + (st.pos - focus) * scale_factor)
	if tpts.size() > 1:
		h.draw_polyline(tpts, Color("f59e0b"), 2.6, true)
	for st in TRAIN_STATIONS:
		var pt: Vector2 = center + (st.pos - focus) * scale_factor
		if area.has_point(pt):
			h.draw_circle(pt, 7.0, Color("451a03"))
			h.draw_circle(pt, 5.0, Color("fbbf24"))
			if zoom_factor >= 1.1:
				h.txt(str(st.name), pt.x, pt.y + 13.0, 9, Color("fde68a"), h.FONT, 1)
	# 3. Rail Crossing markers (🚸)
	for cp in RAIL_CROSSINGS:
		var pt: Vector2 = center + (cp - focus) * scale_factor
		if area.has_point(pt):
			h.draw_circle(pt, 6.0, Color("fbbf24"))
			h.txt("X", pt.x, pt.y, 9, Color("0f172a"), h.FONT, 1)

