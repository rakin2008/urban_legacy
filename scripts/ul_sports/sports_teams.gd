extends RefCounted
## Original fictional Football & Cricket teams, jerseys, crests, and stadium sponsor brands
## for URBAN LEGACY (Phases T & U). Zero external copyrighted brands or assets.

const SPONSORS: Array[Dictionary] = [
	{"name": "HPX ESPORTS", "bg": Color("111318"), "fg": Color("f5c542"), "accent": Color("f5c542")},
	{"name": "MIRPUR BANK", "bg": Color("f4f6f9"), "fg": Color("102a52"), "accent": Color("1f5ca8")},
	{"name": "BENGAL MOTORS", "bg": Color("b81d24"), "fg": Color("ffffff"), "accent": Color("ffd166")},
	{"name": "PADMA ENERGY", "bg": Color("ef6c00"), "fg": Color("ffffff"), "accent": Color("fff3cd")},
	{"name": "DHAKA TECH", "bg": Color("1b5e20"), "fg": Color("ffffff"), "accent": Color("76ff03")},
	{"name": "SONAR TELECOM", "bg": Color("6a1b9a"), "fg": Color("ffffff"), "accent": Color("f48fb1")},
	{"name": "SHADHIN POWER", "bg": Color("fbc02d"), "fg": Color("151922"), "accent": Color("151922")},
	{"name": "URBAN LEGACY", "bg": Color("0d2342"), "fg": Color("f5c542"), "accent": Color("4fc3f7")},
]

const FOOTBALL_TEAMS: Array[Dictionary] = [
	{
		"id": "mirpur_royals",
		"code": "MIR",
		"name_en": "Mirpur Royals",
		"name_bn": "মিরপুর রয়্যালস",
		"primary": Color("1546a0"),
		"secondary": Color("f4c430"),
		"shorts": Color("f4c430"),
		"socks": Color("1546a0"),
		"gk_color": Color("ff6d00"),
		"rating": 84,
		"captain": "RAN",
		"jersey_num": 10,
	},
	{
		"id": "dhaka_mariners",
		"code": "DHK",
		"name_en": "Dhaka Mariners",
		"name_bn": "ঢাকা ম্যারিনার্স",
		"primary": Color("f2f4f8"),
		"secondary": Color("181c24"),
		"shorts": Color("181c24"),
		"socks": Color("f2f4f8"),
		"gk_color": Color("2e7d32"),
		"rating": 82,
		"captain": "ALIF",
		"jersey_num": 9,
	},
	{
		"id": "ctg_waves",
		"code": "CTG",
		"name_en": "Chattogram Waves",
		"name_bn": "চট্টগ্রাম ওয়েভস",
		"primary": Color("00796b"),
		"secondary": Color("ffca28"),
		"shorts": Color("004d40"),
		"socks": Color("00796b"),
		"gk_color": Color("d84315"),
		"rating": 79,
		"captain": "Tanvir",
		"jersey_num": 7,
	},
	{
		"id": "sylhet_strikers",
		"code": "SYL",
		"name_en": "Sylhet Strikers",
		"name_bn": "সিলেট স্ট্রাইকার্স",
		"primary": Color("2e7d32"),
		"secondary": Color("e8f5e9"),
		"shorts": Color("1b5e20"),
		"socks": Color("2e7d32"),
		"gk_color": Color("fbc02d"),
		"rating": 77,
		"captain": "Rafi",
		"jersey_num": 11,
	},
	{
		"id": "rajshahi_hawks",
		"code": "RAJ",
		"name_en": "Rajshahi Hawks",
		"name_bn": "রাজশাহী হকস",
		"primary": Color("c62828"),
		"secondary": Color("ffffff"),
		"shorts": Color("1f232b"),
		"socks": Color("c62828"),
		"gk_color": Color("0277bd"),
		"rating": 76,
		"captain": "Nabil",
		"jersey_num": 8,
	},
	{
		"id": "khulna_titans",
		"code": "KHL",
		"name_en": "Khulna Titans",
		"name_bn": "খুলনা টাইটানস",
		"primary": Color("4a148c"),
		"secondary": Color("ffd54f"),
		"shorts": Color("311b92"),
		"socks": Color("4a148c"),
		"gk_color": Color("00acc1"),
		"rating": 75,
		"captain": "Siam",
		"jersey_num": 17,
	},
	{
		"id": "barishal_riders",
		"code": "BAR",
		"name_en": "Barishal Riders",
		"name_bn": "বরিশাল রাইডার্স",
		"primary": Color("0277bd"),
		"secondary": Color("b3e5fc"),
		"shorts": Color("01579b"),
		"socks": Color("0277bd"),
		"gk_color": Color("ef6c00"),
		"rating": 74,
		"captain": "Imran",
		"jersey_num": 6,
	},
	{
		"id": "rangpur_united",
		"code": "RNG",
		"name_en": "Rangpur United",
		"name_bn": "রংপুর ইউনাইটেড",
		"primary": Color("e65100"),
		"secondary": Color("212121"),
		"shorts": Color("212121"),
		"socks": Color("e65100"),
		"gk_color": Color("1e88e5"),
		"rating": 73,
		"captain": "Farhan",
		"jersey_num": 14,
	},
]

const CRICKET_TEAMS: Array[Dictionary] = [
	{
		"id": "mirpur_kings_xi",
		"code": "MIR",
		"name_en": "Mirpur Kings XI",
		"name_bn": "মিরপুর কিংস একাদশ",
		"primary": Color("1046a0"),
		"secondary": Color("f4c430"),
		"shorts": Color("1046a0"),
		"socks": Color("f4c430"),
		"gk_color": Color("f4c430"),
		"rating": 85,
		"captain": "RAN",
		"jersey_num": 10,
	},
	{
		"id": "dhaka_thunder_xi",
		"code": "DHK",
		"name_en": "Dhaka Thunder XI",
		"name_bn": "ঢাকা থান্ডার একাদশ",
		"primary": Color("1c222d"),
		"secondary": Color("f5c542"),
		"shorts": Color("1c222d"),
		"socks": Color("f5c542"),
		"gk_color": Color("f5c542"),
		"rating": 83,
		"captain": "ALIF",
		"jersey_num": 7,
	},
	{
		"id": "ctg_challengers_xi",
		"code": "CTG",
		"name_en": "Chattogram Challengers",
		"name_bn": "চট্টগ্রাম চ্যালেঞ্জার্স",
		"primary": Color("00695c"),
		"secondary": Color("ffca28"),
		"shorts": Color("004d40"),
		"socks": Color("ffca28"),
		"gk_color": Color("ffca28"),
		"rating": 80,
		"captain": "Mahir",
		"jersey_num": 18,
	},
	{
		"id": "sylhet_tea_xi",
		"code": "SYL",
		"name_en": "Sylhet Tea Kings",
		"name_bn": "সিলেট টি কিংস",
		"primary": Color("2e7d32"),
		"secondary": Color("c5e1a5"),
		"shorts": Color("1b5e20"),
		"socks": Color("2e7d32"),
		"gk_color": Color("c5e1a5"),
		"rating": 78,
		"captain": "Arafat",
		"jersey_num": 23,
	},
	{
		"id": "rajshahi_royals_xi",
		"code": "RAJ",
		"name_en": "Rajshahi Silk XI",
		"name_bn": "রাজশাহী সিল্ক একাদশ",
		"primary": Color("b71c1c"),
		"secondary": Color("ffd54f"),
		"shorts": Color("8e0000"),
		"socks": Color("b71c1c"),
		"gk_color": Color("ffd54f"),
		"rating": 77,
		"captain": "Sohan",
		"jersey_num": 45,
	},
	{
		"id": "khulna_tigers_xi",
		"code": "KHL",
		"name_en": "Khulna Mangrove XI",
		"name_bn": "খুলনা ম্যানগ্রোভ একাদশ",
		"primary": Color("3949ab"),
		"secondary": Color("4fc3f7"),
		"shorts": Color("283593"),
		"socks": Color("3949ab"),
		"gk_color": Color("4fc3f7"),
		"rating": 76,
		"captain": "Tariq",
		"jersey_num": 12,
	},
	{
		"id": "barishal_bulls_xi",
		"code": "BAR",
		"name_en": "Barishal River XI",
		"name_bn": "বরিশাল রিভার একাদশ",
		"primary": Color("0288d1"),
		"secondary": Color("ffffff"),
		"shorts": Color("01579b"),
		"socks": Color("0288d1"),
		"gk_color": Color("ffffff"),
		"rating": 74,
		"captain": "Sakibul",
		"jersey_num": 33,
	},
	{
		"id": "rangpur_riders_xi",
		"code": "RNG",
		"name_en": "Rangpur Riders XI",
		"name_bn": "রংপুর রাইডার্স একাদশ",
		"primary": Color("d84315"),
		"secondary": Color("ffe082"),
		"shorts": Color("bf360c"),
		"socks": Color("d84315"),
		"gk_color": Color("ffe082"),
		"rating": 73,
		"captain": "Ashik",
		"jersey_num": 99,
	},
]

static func get_football_team(id_or_idx) -> Dictionary:
	if id_or_idx is int:
		return FOOTBALL_TEAMS[posmod(id_or_idx, FOOTBALL_TEAMS.size())].duplicate(true)
	var key := str(id_or_idx)
	for t in FOOTBALL_TEAMS:
		if t.id == key or t.code == key:
			return t.duplicate(true)
	return FOOTBALL_TEAMS[0].duplicate(true)

static func get_cricket_team(id_or_idx) -> Dictionary:
	if id_or_idx is int:
		return CRICKET_TEAMS[posmod(id_or_idx, CRICKET_TEAMS.size())].duplicate(true)
	var key := str(id_or_idx)
	for t in CRICKET_TEAMS:
		if t.id == key or t.code == key:
			return t.duplicate(true)
	return CRICKET_TEAMS[0].duplicate(true)

static func all_team_ids(sport: String) -> Array[String]:
	var out: Array[String] = []
	var src: Array[Dictionary] = CRICKET_TEAMS if sport == "cricket" else FOOTBALL_TEAMS
	for t in src:
		out.append(str(t.id))
	return out

const NATIONAL_TEAMS: Array[Dictionary] = [
	{
		"id": "bd_national_football",
		"sport": "football",
		"code": "BAN",
		"name_en": "Bengal Tigers Football",
		"name_bn": "বেঙ্গল টাইগার্স জাতীয় ফুটবল দল",
		"primary": Color("006a4e"),
		"secondary": Color("f42a41"),
		"shorts": Color("004d38"),
		"socks": Color("f42a41"),
		"gk_color": Color("fbc02d"),
		"rating": 88,
		"captain": "RAN",
		"jersey_num": 10,
	},
	{
		"id": "bd_national_cricket",
		"sport": "cricket",
		"code": "BAN",
		"name_en": "Bengal Tigers Cricket XI",
		"name_bn": "বেঙ্গল টাইগার্স জাতীয় ক্রিকেট দল",
		"primary": Color("006a4e"),
		"secondary": Color("f42a41"),
		"shorts": Color("004d38"),
		"socks": Color("f42a41"),
		"gk_color": Color("f42a41"),
		"rating": 89,
		"captain": "RAN",
		"jersey_num": 10,
	},
]

const STADIUMS: Array[Dictionary] = [
	{
		"id": "mirpur_shere_bangla",
		"sport": "cricket",
		"name_en": "Mirpur Sher-e-Bangla National Cricket Stadium",
		"name_bn": "মিরপুর শের-ই-বাংলা জাতীয় ক্রিকেট স্টেডিয়াম",
		"stand_primary": Color("0f6e4a"),
		"stand_secondary": Color("c62828"),
		"apron_color": Color("2a5930"),
		"roof": true,
		"sightscreens": true,
		"track_apron": false,
		"capacity_label": "25,400",
	},
	{
		"id": "gulistan_national_football",
		"sport": "football",
		"name_en": "Gulistan National Football Stadium",
		"name_bn": "গুলিস্তান জাতীয় ফুটবল স্টেডিয়াম",
		"stand_primary": Color("173d8e"),
		"stand_secondary": Color("f4c430"),
		"apron_color": Color("7d3c30"),
		"roof": true,
		"sightscreens": false,
		"track_apron": true,
		"capacity_label": "36,000",
	},
	{
		"id": "fifa_classic",
		"sport": "football",
		"name_en": "Urban Legacy Arena",
		"name_bn": "আরবান লিগ্যাসি এরিনা",
		"stand_primary": Color("173d8e"),
		"stand_secondary": Color("f4c430"),
		"apron_color": Color("2d5e2b"),
		"roof": true,
		"sightscreens": false,
		"track_apron": false,
		"capacity_label": "42,000",
	},
]

static func get_national_team(sport: String) -> Dictionary:
	for t in NATIONAL_TEAMS:
		if t.sport == sport:
			return t.duplicate(true)
	return NATIONAL_TEAMS[0].duplicate(true)

static func get_stadium(stadium_id: String) -> Dictionary:
	for st in STADIUMS:
		if st.id == stadium_id:
			return st.duplicate(true)
	return STADIUMS[0].duplicate(true)
