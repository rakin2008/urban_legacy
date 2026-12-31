extends RefCounted
## Phase P — Bangladesh Tourism Destinations, Foods, Wildlife & Station-Exit Intro Cinematics.
## Triggers a unique intro cinematic ONLY after physical arrival & station exit (with replay support).
## Clip keys match assets/cinematics/catalog.json exactly.

const DESTINATIONS := {
	"coxs_bazar": {
		"name": "Cox's Bazar Sea Beach",
		"biome": "beach",
		"foods": ["Rupchanda fry", "Crab masala", "Coconut water"],
		"wildlife": ["Sea gull", "Shore crab", "Sea turtle"],
		"hospital": "Coastal Medical Post",
		"clip": "res://assets/cinematics/area_intro_3.ogv",
	},
	"rangamati": {
		"name": "Rangamati Lake & Hills",
		"biome": "hills",
		"foods": ["Bamboo chicken", "Hill tea", "Pitha"],
		"wildlife": ["Hill myna", "Butterfly", "Spotted deer"],
		"hospital": "Hill Clinic",
		"clip": "res://assets/cinematics/area_intro_0.ogv",
	},
	"sylhet": {
		"name": "Sylhet Tea Valleys",
		"biome": "hills",
		"foods": ["Seven-layer tea", "Duck curry", "Rice cakes"],
		"wildlife": ["Kingfisher", "Monkey", "Heron"],
		"hospital": "Valley Hospital",
		"clip": "res://assets/cinematics/area_intro_2.ogv",
	},
	"chattogram": {
		"name": "Chattogram Port City",
		"biome": "coast",
		"foods": ["Mezban beef", "Kala bhuna", "Sea fish"],
		"wildlife": ["Harbor gull", "River dolphin", "Egret"],
		"hospital": "Port General Hospital",
		"clip": "res://assets/cinematics/area_intro_1.ogv",
	},
	"saint_martin_island": {
		"name": "Saint Martin Coral Island",
		"biome": "island",
		"foods": ["Grilled lobster", "Coral fish", "Fresh tender coconut"],
		"wildlife": ["Reef fish", "Sea turtle", "Seagull"],
		"hospital": "Island Health Centre",
		"clip": "res://assets/cinematics/area_intro_22.ogv",
	},
	"rajshahi": {
		"name": "Rajshahi Padma & Mango Groves",
		"biome": "river",
		"foods": ["Kalai ruti", "Himsagar mango", "Padma hilsa"],
		"wildlife": ["River tern", "Kingfisher", "Spotted dove"],
		"hospital": "Padma City Clinic",
		"clip": "res://assets/cinematics/area_intro_4.ogv",
	},
	"khulna": {
		"name": "Khulna Mangrove Gateway",
		"biome": "forest",
		"foods": ["Chui jhal beef", "Golda chingri", "Honey pitha"],
		"wildlife": ["Spotted deer", "Estuarine heron", "Mudskipper"],
		"hospital": "Sundarban Gateway Hospital",
		"clip": "res://assets/cinematics/area_intro_5.ogv",
	},
	"barishal": {
		"name": "Barishal Floating Markets",
		"biome": "river",
		"foods": ["Hilsa polao", "Amra chutney", "Narkel naru"],
		"wildlife": ["River egret", "Cormorant", "Freshwater otter"],
		"hospital": "Delta Care Hospital",
		"clip": "res://assets/cinematics/area_intro_6.ogv",
	},
	"rangpur": {
		"name": "Rangpur Northern Plains",
		"biome": "fields",
		"foods": ["Shatranji tea snack", "Haribhanga mango", "Bhapa pitha"],
		"wildlife": ["Black drongo", "Field lapwing", "Barn owl"],
		"hospital": "North Plains Clinic",
		"clip": "res://assets/cinematics/area_intro_7.ogv",
	},
	"dinajpur": {
		"name": "Dinajpur Kantajew Heritage",
		"biome": "heritage",
		"foods": ["Kataribhog rice", "Litchi basket", "Papad"],
		"wildlife": ["Rose-ringed parakeet", "Golden oriole", "Myna"],
		"hospital": "Heritage Health Post",
		"clip": "res://assets/cinematics/area_intro_8.ogv",
	},
	"bogura": {
		"name": "Bogura Mahasthangarh Ruins",
		"biome": "heritage",
		"foods": ["Bogura doi", "Alu ghati", "Kheer"],
		"wildlife": ["Rock pigeon", "Bulbul", "Palm squirrel"],
		"hospital": "Ancient City Medical",
		"clip": "res://assets/cinematics/area_intro_9.ogv",
	},
	"pabna": {
		"name": "Pabna Hardinge Riverfront",
		"biome": "river",
		"foods": ["Pabna ghee sweets", "Pabda curry", "Roshogolla"],
		"wildlife": ["Sandpiper", "White wagtail", "River gull"],
		"hospital": "Riverfront Clinic",
		"clip": "res://assets/cinematics/area_intro_10.ogv",
	},
	"kushtia": {
		"name": "Kushtia Lalon Folk Valley",
		"biome": "fields",
		"foods": ["Tiler khaja", "Kulfi malai", "Koi machh"],
		"wildlife": ["Magpie robin", "Weaver bird", "Butterfly"],
		"hospital": "Folk Valley Clinic",
		"clip": "res://assets/cinematics/area_intro_11.ogv",
	},
	"jashore": {
		"name": "Jashore Gadkhali Flower Fields",
		"biome": "fields",
		"foods": ["Date palm jaggery", "Jamtala sweets", "Patishapta"],
		"wildlife": ["Sunbird", "Honeybee", "Monarch butterfly"],
		"hospital": "Bloom Medical Centre",
		"clip": "res://assets/cinematics/area_intro_12.ogv",
	},
	"satkhira": {
		"name": "Satkhira Tidal Wetlands",
		"biome": "wetland",
		"foods": ["Bagda prawn", "Sandesh", "Forest honey"],
		"wildlife": ["Fiddler crab", "Kingfisher", "White-bellied sea eagle"],
		"hospital": "Wetland Aid Clinic",
		"clip": "res://assets/cinematics/area_intro_13.ogv",
	},
	"bagerhat": {
		"name": "Bagerhat Sixty Dome Heritage",
		"biome": "heritage",
		"foods": ["Coconut prawn curry", "Chingri malai", "Naru"],
		"wildlife": ["Pond heron", "Marsh turtle", "Drongo"],
		"hospital": "Historic Town Clinic",
		"clip": "res://assets/cinematics/area_intro_14.ogv",
	},
	"mymensingh": {
		"name": "Mymensingh Brahmaputra Bank",
		"biome": "river",
		"foods": ["Muktagachha monda", "Chepa bharta", "Boal curry"],
		"wildlife": ["Openbill stork", "River martin", "Kingfisher"],
		"hospital": "Brahmaputra Hospital",
		"clip": "res://assets/cinematics/area_intro_15.ogv",
	},
	"tangail": {
		"name": "Tangail Loom & Madhupur Trails",
		"biome": "fields",
		"foods": ["Porabari chomchom", "Pineapple slice", "Khichuri"],
		"wildlife": ["Capped langur", "Jungle myna", "Spotted dove"],
		"hospital": "Tangail Town Clinic",
		"clip": "res://assets/cinematics/area_intro_16.ogv",
	},
	"cumilla": {
		"name": "Cumilla Mainamati Ridge",
		"biome": "heritage",
		"foods": ["Matri Bhandar rasmalai", "Khadi tea snack", "Pitha"],
		"wildlife": ["Hill bulbul", "Emerald dove", "Squirrel"],
		"hospital": "Mainamati Medical Post",
		"clip": "res://assets/cinematics/area_intro_17.ogv",
	},
	"feni": {
		"name": "Feni Muhuri River Plains",
		"biome": "fields",
		"foods": ["Khandani sweets", "Hilsa fry", "Panta platter"],
		"wildlife": ["Cattle egret", "Pond heron", "Myna"],
		"hospital": "Muhuri Health Centre",
		"clip": "res://assets/cinematics/area_intro_18.ogv",
	},
	"noakhali": {
		"name": "Noakhali Coastal Charlands",
		"biome": "coast",
		"foods": ["Narikeli duck", "Khola ja pitha", "Sea fish fry"],
		"wildlife": ["Shore plover", "Coastal gull", "Mud crab"],
		"hospital": "Charland Clinic",
		"clip": "res://assets/cinematics/area_intro_19.ogv",
	},
	"sunamganj": {
		"name": "Sunamganj Tanguar Haor",
		"biome": "wetland",
		"foods": ["Haor duck roast", "Ayer fish curry", "Binnidhan rice"],
		"wildlife": ["Migratory teal", "Purple swamphen", "Water lily frog"],
		"hospital": "Haor Floating Clinic",
		"clip": "res://assets/cinematics/area_intro_20.ogv",
	},
	"habiganj": {
		"name": "Habiganj Satchari Tea Ridge",
		"biome": "hills",
		"foods": ["Lemon tea", "Bamboo shoot curry", "Jhalmuri"],
		"wildlife": ["Hoolock gibbon", "Hornbill", "Forest butterfly"],
		"hospital": "Tea Ridge Clinic",
		"clip": "res://assets/cinematics/area_intro_21.ogv",
	},
}

var services

func bind(adapter):
	services = adapter

func ready() -> bool:
	return services != null and is_instance_valid(services.world)

func has_seen_intro(dest_id: String) -> bool:
	if not ready() or dest_id.is_empty():
		return false
	return bool(services.read_flag("tourism_p_seen_" + dest_id, false))

func on_station_exit(dest_id: String) -> Dictionary:
	# Returns intro metadata ONLY if destination exists and intro has not played yet.
	if not DESTINATIONS.has(dest_id):
		return {}
	if has_seen_intro(dest_id):
		return {}
	services.set_flag("tourism_p_seen_" + dest_id, true)
	return DESTINATIONS[dest_id].duplicate(true)

func replay_intro(dest_id: String) -> Dictionary:
	if not DESTINATIONS.has(dest_id):
		return {}
	return DESTINATIONS[dest_id].duplicate(true)
