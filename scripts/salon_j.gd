extends RefCounted
## Phase J — Salon, Hairstyles & Hair Growth System.
## Persisted per character via services11 flags. Zero real-money or random draws.

const STYLES := [
	{"id": "crop",    "name": "Mirpur Crop",    "price": 60,  "length": 15},
	{"id": "fade",    "name": "Urban Fade",     "price": 90,  "length": 10},
	{"id": "classic", "name": "Classic Part",   "price": 80,  "length": 35},
	{"id": "medium",  "name": "Studio Medium",  "price": 110, "length": 50},
	{"id": "slick",   "name": "Heritage Slick", "price": 140, "length": 40},
	{"id": "long",    "name": "Wave Long",      "price": 160, "length": 75},
]

const DAILY_GROWTH := 4.5
const MAX_LENGTH := 100.0

var services

func bind(adapter):
	services = adapter

func ready() -> bool:
	return services != null and is_instance_valid(services.world)

func _key(actor: int, field: String) -> String:
	return "salon_j_%d_%s" % [actor, field]

func hair_length(actor: int) -> float:
	if not ready() or actor < 0 or actor >= 12:
		return 25.0
	return clampf(float(services.read_flag(_key(actor, "len"), 25.0)), 0.0, MAX_LENGTH)

func hair_style(actor: int) -> String:
	if not ready() or actor < 0 or actor >= 12:
		return "classic"
	return str(services.read_flag(_key(actor, "style"), "classic"))

func advance_day(actor: int, days: int = 1):
	if not ready() or actor < 0 or actor >= 12 or days <= 0:
		return
	var next_len := clampf(hair_length(actor) + float(days) * DAILY_GROWTH, 0.0, MAX_LENGTH)
	services.set_flag(_key(actor, "len"), next_len)

func style_spec(style_id: String) -> Dictionary:
	for row in STYLES:
		if str(row.id) == style_id:
			return row
	return {}

func apply_style(actor: int, style_id: String, at_salon: bool) -> bool:
	if not ready() or not at_salon or actor < 0 or actor >= 12:
		return false
	var spec := style_spec(style_id)
	if spec.is_empty():
		return false
	if not services.spend(int(spec.price)):
		return false
	services.set_flag(_key(actor, "style"), style_id)
	services.set_flag(_key(actor, "len"), float(spec.length))
	return true
