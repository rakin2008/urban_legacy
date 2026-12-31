extends RefCounted
## Commercial Empire, Factories, Garments & Weekly Supply Chain System.
## Adds 120 ownable/interactive venues (garments, factories, car & bike dealerships, restaurants, showrooms, shop hubs, logistics, corporate HQs & homes) (garment factories, manufacturing plants,
## food processors, car dealerships, restaurants, showrooms, retail hubs,
## logistics depots, and extra homes) WITHOUT altering the preserved 200 shops
## in shop_lifestyle_registry.gd or the 12/4 assets_lm.gd contract.
##
## Features:
## - Own & upgrade factories/garments (Lv 1..4) and hire crew upgrades.
## - Daily factory output builds wholesale crates for shop categories.
## - Weekly supply cycle (every 7 game days) refills sold-out & low-stock items
##   across shop categories and pays wholesale profits (+LB milestone bonuses).
## - Manual supply truck dispatch for immediate restock runs.

const SUPPLY_PERIOD_DAYS := 7
const SAVE_KEY := "empire_m_v1"
const MAX_UPGRADE_LV := 4

const SUPPLY_CATEGORIES := [
	"Clothing", "Travel Gear", "Grocery", "Fruit", "Fast Food",
	"Restaurant", "Tea Shop", "Books", "Electronics", "Sports",
]

# 60 fictional venues across Dhaka, Madhabdi, Village, Hill, Coast.
# Types: garment_factory(8), manufacturing_factory(6), food_factory(6),
#        car_dealership(6), restaurant(8), showroom(6), home(10),
#        shop_hub(6), logistics(4) => TOTAL = 60.
const VENUES := [
	{"id": "gf_mirpur_knit",     "name": "Mirpur Knitwear Ltd",      "type": "garment_factory",       "region": "Dhaka",    "price": 65000,  "daily_rev": 950,  "produces": "Clothing",    "daily_crates": 8},
	{"id": "gf_pallabi_denim",   "name": "Pallabi Denim Works",      "type": "garment_factory",       "region": "Dhaka",    "price": 78000,  "daily_rev": 1120, "produces": "Clothing",    "daily_crates": 10},
	{"id": "gf_gazipur_tex",     "name": "Gazipur Apparels Hub",     "type": "garment_factory",       "region": "Dhaka",    "price": 92000,  "daily_rev": 1350, "produces": "Clothing",    "daily_crates": 12},
	{"id": "gf_madhabdi_loom",   "name": "Madhabdi Heritage Loom",   "type": "garment_factory",       "region": "Madhabdi", "price": 58000,  "daily_rev": 860,  "produces": "Clothing",    "daily_crates": 9},
	{"id": "gf_narsingdi_print", "name": "Narsingdi Cotton Prints",  "type": "garment_factory",       "region": "Madhabdi", "price": 62000,  "daily_rev": 910,  "produces": "Travel Gear", "daily_crates": 8},
	{"id": "gf_narayangonj_st",  "name": "Delta Stitch Factory",     "type": "garment_factory",       "region": "Village",  "price": 54000,  "daily_rev": 780,  "produces": "Clothing",    "daily_crates": 7},
	{"id": "gf_sylhet_wool",     "name": "Highland Fleece Mill",     "type": "garment_factory",       "region": "Hill",     "price": 69000,  "daily_rev": 980,  "produces": "Travel Gear", "daily_crates": 9},
	{"id": "gf_ctg_export",      "name": "Bayfront Export Garments", "type": "garment_factory",       "region": "Coast",    "price": 115000, "daily_rev": 1680, "produces": "Clothing",    "daily_crates": 15},
	{"id": "mf_tech_assembly",   "name": "Dhaka Circuit Assembly",   "type": "manufacturing_factory", "region": "Dhaka",    "price": 110000, "daily_rev": 1600, "produces": "Electronics", "daily_crates": 7},
	{"id": "mf_sports_gear",     "name": "Mirpur Sports Works",      "type": "manufacturing_factory", "region": "Dhaka",    "price": 72000,  "daily_rev": 1050, "produces": "Sports",      "daily_crates": 8},
	{"id": "mf_book_press",      "name": "Bangla Press & Bindery",   "type": "manufacturing_factory", "region": "Dhaka",    "price": 48000,  "daily_rev": 710,  "produces": "Books",       "daily_crates": 10},
	{"id": "mf_madhabdi_parts",  "name": "Eastern Gadget Plant",     "type": "manufacturing_factory", "region": "Madhabdi", "price": 84000,  "daily_rev": 1240, "produces": "Electronics", "daily_crates": 6},
	{"id": "mf_village_bat",     "name": "Willow & Ball Workshop",   "type": "manufacturing_factory", "region": "Village",  "price": 42000,  "daily_rev": 620,  "produces": "Sports",      "daily_crates": 7},
	{"id": "mf_coast_pack",      "name": "Port Gear Manufacturing",  "type": "manufacturing_factory", "region": "Coast",    "price": 76000,  "daily_rev": 1100, "produces": "Travel Gear", "daily_crates": 8},
	{"id": "ff_grain_mill",      "name": "Golden Grain Rice Mill",   "type": "food_factory",          "region": "Village",  "price": 46000,  "daily_rev": 680,  "produces": "Grocery",     "daily_crates": 12},
	{"id": "ff_tea_processing",  "name": "Seven Valley Tea Plant",   "type": "food_factory",          "region": "Hill",     "price": 52000,  "daily_rev": 780,  "produces": "Tea Shop",    "daily_crates": 11},
	{"id": "ff_bakery_hub",      "name": "Mirpur Sunrise Bakery",    "type": "food_factory",          "region": "Dhaka",    "price": 38000,  "daily_rev": 560,  "produces": "Fast Food",   "daily_crates": 10},
	{"id": "ff_orchard_pack",    "name": "Padma Orchard Cold-Pack",  "type": "food_factory",          "region": "Village",  "price": 44000,  "daily_rev": 640,  "produces": "Fruit",       "daily_crates": 12},
	{"id": "ff_spice_kitchen",   "name": "Old Dhaka Spice Plant",    "type": "food_factory",          "region": "Dhaka",    "price": 49000,  "daily_rev": 730,  "produces": "Restaurant",  "daily_crates": 10},
	{"id": "ff_coast_seafood",   "name": "Bay Freeze Food Plant",    "type": "food_factory",          "region": "Coast",    "price": 61000,  "daily_rev": 890,  "produces": "Restaurant",  "daily_crates": 9},
	{"id": "cd_mirpur_apex",     "name": "Apex Auto Dealership",     "type": "car_dealership",        "region": "Dhaka",    "price": 95000,  "daily_rev": 1400, "produces": "",            "daily_crates": 0},
	{"id": "cd_agargaon_lux",    "name": "Capital Motors Elite",     "type": "car_dealership",        "region": "Dhaka",    "price": 145000, "daily_rev": 2100, "produces": "",            "daily_crates": 0},
	{"id": "cd_madhabdi_drive",  "name": "Madhabdi Wheels Dealer",   "type": "car_dealership",        "region": "Madhabdi", "price": 68000,  "daily_rev": 980,  "produces": "",            "daily_crates": 0},
	{"id": "cd_village_utility", "name": "Riverbank Auto Yard",      "type": "car_dealership",        "region": "Village",  "price": 56000,  "daily_rev": 820,  "produces": "",            "daily_crates": 0},
	{"id": "cd_hill_4x4",        "name": "Summit 4x4 Motors",        "type": "car_dealership",        "region": "Hill",     "price": 88000,  "daily_rev": 1280, "produces": "",            "daily_crates": 0},
	{"id": "cd_coast_cruiser",   "name": "Marine Drive Dealership",  "type": "car_dealership",        "region": "Coast",    "price": 120000, "daily_rev": 1750, "produces": "",            "daily_crates": 0},
	{"id": "rs_biryani_house",   "name": "Mirpur Royal Biryani",     "type": "restaurant",            "region": "Dhaka",    "price": 32000,  "daily_rev": 520,  "produces": "",            "daily_crates": 0},
	{"id": "rs_lake_bistro",     "name": "Lakeview Rooftop Bistro",  "type": "restaurant",            "region": "Dhaka",    "price": 46000,  "daily_rev": 720,  "produces": "",            "daily_crates": 0},
	{"id": "rs_old_kebab",       "name": "Heritage Kebab Courtyard", "type": "restaurant",            "region": "Dhaka",    "price": 29000,  "daily_rev": 460,  "produces": "",            "daily_crates": 0},
	{"id": "rs_madhabdi_adda",   "name": "Madhabdi Tea & Grill",     "type": "restaurant",            "region": "Madhabdi", "price": 22000,  "daily_rev": 360,  "produces": "",            "daily_crates": 0},
	{"id": "rs_village_pitha",   "name": "Riverside Pitha Kitchen",  "type": "restaurant",            "region": "Village",  "price": 19000,  "daily_rev": 310,  "produces": "",            "daily_crates": 0},
	{"id": "rs_hill_bamboo",     "name": "Cloud Terrace Kitchen",    "type": "restaurant",            "region": "Hill",     "price": 34000,  "daily_rev": 550,  "produces": "",            "daily_crates": 0},
	{"id": "rs_coast_crab",      "name": "Cox Sunset Seafood Deck",  "type": "restaurant",            "region": "Coast",    "price": 52000,  "daily_rev": 820,  "produces": "",            "daily_crates": 0},
	{"id": "rs_island_coral",    "name": "Coral Breeze Cafe",        "type": "restaurant",            "region": "Coast",    "price": 41000,  "daily_rev": 650,  "produces": "",            "daily_crates": 0},
	{"id": "sr_fashion_flag",    "name": "Urban Stitch Flagship",    "type": "showroom",              "region": "Dhaka",    "price": 54000,  "daily_rev": 820,  "produces": "",            "daily_crates": 0},
	{"id": "sr_tech_gallery",    "name": "Mirpur Tech Gallery",      "type": "showroom",              "region": "Dhaka",    "price": 62000,  "daily_rev": 940,  "produces": "",            "daily_crates": 0},
	{"id": "sr_bike_house",      "name": "Velocity Moto Showroom",   "type": "showroom",              "region": "Dhaka",    "price": 49000,  "daily_rev": 760,  "produces": "",            "daily_crates": 0},
	{"id": "sr_madhabdi_cloth",  "name": "Weavers Style Showroom",   "type": "showroom",              "region": "Madhabdi", "price": 36000,  "daily_rev": 580,  "produces": "",            "daily_crates": 0},
	{"id": "sr_hill_crafts",     "name": "Hill Loom & Gear Gallery", "type": "showroom",              "region": "Hill",     "price": 31000,  "daily_rev": 490,  "produces": "",            "daily_crates": 0},
	{"id": "sr_coast_resort",    "name": "Seafront Lifestyle Mall",  "type": "showroom",              "region": "Coast",    "price": 74000,  "daily_rev": 1120, "produces": "",            "daily_crates": 0},
	{"id": "sh_mirpur_mart",     "name": "Mirpur Mega Supermarket",  "type": "shop_hub",              "region": "Dhaka",    "price": 44000,  "daily_rev": 690,  "produces": "",            "daily_crates": 0},
	{"id": "sh_pallabi_plaza",   "name": "Pallabi Retail Plaza",     "type": "shop_hub",              "region": "Dhaka",    "price": 38000,  "daily_rev": 600,  "produces": "",            "daily_crates": 0},
	{"id": "sh_madhabdi_bazar",  "name": "Madhabdi Central Mart",    "type": "shop_hub",              "region": "Madhabdi", "price": 31000,  "daily_rev": 480,  "produces": "",            "daily_crates": 0},
	{"id": "sh_village_haat",    "name": "Green Valley Haat Hub",    "type": "shop_hub",              "region": "Village",  "price": 24000,  "daily_rev": 380,  "produces": "",            "daily_crates": 0},
	{"id": "sh_hill_bazar",      "name": "Srimangal Market Point",   "type": "shop_hub",              "region": "Hill",     "price": 28000,  "daily_rev": 440,  "produces": "",            "daily_crates": 0},
	{"id": "sh_coast_arc",       "name": "Beachside Trade Arcade",   "type": "shop_hub",              "region": "Coast",    "price": 42000,  "daily_rev": 660,  "produces": "",            "daily_crates": 0},
	{"id": "lg_dhaka_north",     "name": "Dhaka North Supply Depot", "type": "logistics",             "region": "Dhaka",    "price": 56000,  "daily_rev": 820,  "produces": "",            "daily_crates": 0},
	{"id": "lg_madhabdi_hub",    "name": "Madhabdi Freight Yard",    "type": "logistics",             "region": "Madhabdi", "price": 48000,  "daily_rev": 700,  "produces": "",            "daily_crates": 0},
	{"id": "lg_hill_transit",    "name": "Hill Route Transit Hub",   "type": "logistics",             "region": "Hill",     "price": 52000,  "daily_rev": 760,  "produces": "",            "daily_crates": 0},
	{"id": "lg_port_cargo",      "name": "Coastal Cargo Terminal",   "type": "logistics",             "region": "Coast",    "price": 68000,  "daily_rev": 980,  "produces": "",            "daily_crates": 0},
	{"id": "hm_mirpur_10_flat",  "name": "Mirpur 10 Corner Flat",    "type": "home",                  "region": "Dhaka",    "price": 27000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_uttara_duplex",   "name": "Uttara Garden Duplex",     "type": "home",                  "region": "Dhaka",    "price": 78000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_banani_loft",     "name": "Skyline Studio Loft",      "type": "home",                  "region": "Dhaka",    "price": 64000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_dhanmondi_lake",  "name": "Lakefront Family Villa",   "type": "home",                  "region": "Dhaka",    "price": 125000, "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_madhabdi_estate", "name": "Madhabdi Brick House",     "type": "home",                  "region": "Madhabdi", "price": 34000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_madhabdi_roof",   "name": "Weaver Terrace Home",      "type": "home",                  "region": "Madhabdi", "price": 42000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_village_bung",    "name": "Banyan Courtyard House",   "type": "home",                  "region": "Village",  "price": 23000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_village_pond",    "name": "Pondside Retreat Home",    "type": "home",                  "region": "Village",  "price": 31000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_hill_cabin",      "name": "Tea Ridge Wood Cabin",     "type": "home",                  "region": "Hill",     "price": 59000,  "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "hm_coast_villa",     "name": "Saint Martin Beach Villa", "type": "home",                  "region": "Coast",    "price": 135000, "daily_rev": 0,    "produces": "",            "daily_crates": 0},
	{"id": "gf_ashulia_knit",    "name": "Ashulia Knit Complex",     "type": "garment_factory",       "region": "Dhaka",    "price": 105000, "daily_rev": 1520, "produces": "Clothing",    "daily_crates": 14},
	{"id": "gf_savar_apparel",   "name": "Savar Garments Park",      "type": "garment_factory",       "region": "Dhaka",    "price": 98000,  "daily_rev": 1420, "produces": "Clothing",    "daily_crates": 13},
	{"id": "gf_tongi_textile",   "name": "Tongi Thread & Fabrics",   "type": "garment_factory",       "region": "Dhaka",    "price": 86000,  "daily_rev": 1260, "produces": "Clothing",    "daily_crates": 11},
	{"id": "gf_narayanganj_d",   "name": "Meghna Dyeing & Stitch",   "type": "garment_factory",       "region": "Madhabdi", "price": 79000,  "daily_rev": 1150, "produces": "Clothing",    "daily_crates": 10},
	{"id": "gf_bogura_wear",     "name": "North Cotton Apparels",    "type": "garment_factory",       "region": "Village",  "price": 66000,  "daily_rev": 960,  "produces": "Travel Gear", "daily_crates": 9},
	{"id": "gf_khulna_canvas",   "name": "Sundarban Canvas Works",   "type": "garment_factory",       "region": "Coast",    "price": 74000,  "daily_rev": 1080, "produces": "Travel Gear", "daily_crates": 10},
	{"id": "mf_auto_parts",      "name": "Capital Auto Parts Plant", "type": "manufacturing_factory", "region": "Dhaka",    "price": 96000,  "daily_rev": 1400, "produces": "Electronics", "daily_crates": 9},
	{"id": "mf_footwear_hub",    "name": "Metro Footwear Factory",   "type": "manufacturing_factory", "region": "Dhaka",    "price": 78000,  "daily_rev": 1130, "produces": "Clothing",    "daily_crates": 9},
	{"id": "mf_bike_assembly",   "name": "Velocity Bike Assembly",   "type": "manufacturing_factory", "region": "Madhabdi", "price": 118000, "daily_rev": 1700, "produces": "Sports",      "daily_crates": 10},
	{"id": "mf_paper_mill",      "name": "Padma Paper & Notebooks",  "type": "manufacturing_factory", "region": "Village",  "price": 59000,  "daily_rev": 860,  "produces": "Books",       "daily_crates": 11},
	{"id": "mf_solar_gear",      "name": "Highland Solar Devices",   "type": "manufacturing_factory", "region": "Hill",     "price": 88000,  "daily_rev": 1290, "produces": "Electronics", "daily_crates": 8},
	{"id": "mf_marine_equip",    "name": "Coral Marine Hardware",    "type": "manufacturing_factory", "region": "Coast",    "price": 82000,  "daily_rev": 1180, "produces": "Travel Gear", "daily_crates": 9},
	{"id": "ff_dairy_plant",     "name": "Green Meadow Dairy Plant", "type": "food_factory",          "region": "Village",  "price": 55000,  "daily_rev": 810,  "produces": "Grocery",     "daily_crates": 13},
	{"id": "ff_noodle_works",    "name": "Mirpur Noodle & Pasta Co", "type": "food_factory",          "region": "Dhaka",    "price": 51000,  "daily_rev": 760,  "produces": "Fast Food",   "daily_crates": 12},
	{"id": "ff_beverage_hub",   "name": "Delta Fresh Bottlers",     "type": "food_factory",          "region": "Madhabdi", "price": 64000,  "daily_rev": 930,  "produces": "Tea Shop",    "daily_crates": 13},
	{"id": "ff_confectionery",  "name": "Sweet Crust Biscuits Ltd", "type": "food_factory",          "region": "Dhaka",    "price": 47000,  "daily_rev": 690,  "produces": "Tea Shop",    "daily_crates": 11},
	{"id": "ff_hill_honey",     "name": "Cloud Honey & Jam Works",  "type": "food_factory",          "region": "Hill",     "price": 43000,  "daily_rev": 640,  "produces": "Fruit",       "daily_crates": 10},
	{"id": "ff_salt_refine",    "name": "Bay Pure Salt Refinery",   "type": "food_factory",          "region": "Coast",    "price": 49000,  "daily_rev": 720,  "produces": "Grocery",     "daily_crates": 12},
	{"id": "cd_uttara_ev",       "name": "Uttara EV Motors",         "type": "car_dealership",        "region": "Dhaka",    "price": 132000, "daily_rev": 1920, "produces": "",            "daily_crates": 0},
	{"id": "cd_banani_gt",       "name": "Banani GT Showroom",       "type": "car_dealership",        "region": "Dhaka",    "price": 165000, "daily_rev": 2380, "produces": "",            "daily_crates": 0},
	{"id": "cd_gazipur_fleet",   "name": "Northline Fleet Dealers",  "type": "car_dealership",        "region": "Dhaka",    "price": 89000,  "daily_rev": 1300, "produces": "",            "daily_crates": 0},
	{"id": "cd_sylhet_suv",      "name": "Valley SUV Gallery",       "type": "car_dealership",        "region": "Hill",     "price": 94000,  "daily_rev": 1360, "produces": "",            "daily_crates": 0},
	{"id": "bd_mirpur_moto",     "name": "Mirpur Moto House",        "type": "bike_dealership",       "region": "Dhaka",    "price": 48000,  "daily_rev": 720,  "produces": "",            "daily_crates": 0},
	{"id": "bd_pallabi_riders",  "name": "Pallabi Cruiser Bikes",    "type": "bike_dealership",       "region": "Dhaka",    "price": 44000,  "daily_rev": 660,  "produces": "",            "daily_crates": 0},
	{"id": "bd_dhanmondi_sport", "name": "Apex Superbike Dealer",    "type": "bike_dealership",       "region": "Dhaka",    "price": 62000,  "daily_rev": 920,  "produces": "",            "daily_crates": 0},
	{"id": "bd_uttara_ev_bike",  "name": "Spark EV Scooters",        "type": "bike_dealership",       "region": "Dhaka",    "price": 39000,  "daily_rev": 590,  "produces": "",            "daily_crates": 0},
	{"id": "bd_madhabdi_moto",   "name": "Madhabdi Bike Point",      "type": "bike_dealership",       "region": "Madhabdi", "price": 36000,  "daily_rev": 550,  "produces": "",            "daily_crates": 0},
	{"id": "bd_narsingdi_speed", "name": "Highway Bikes Center",     "type": "bike_dealership",       "region": "Madhabdi", "price": 38000,  "daily_rev": 570,  "produces": "",            "daily_crates": 0},
	{"id": "bd_village_commute", "name": "Delta Commuter Bikes",     "type": "bike_dealership",       "region": "Village",  "price": 31000,  "daily_rev": 470,  "produces": "",            "daily_crates": 0},
	{"id": "bd_hill_enduro",     "name": "Trail Enduro Motors",      "type": "bike_dealership",       "region": "Hill",     "price": 46000,  "daily_rev": 690,  "produces": "",            "daily_crates": 0},
	{"id": "bd_coast_cruise",    "name": "Marine Bike Rentals",      "type": "bike_dealership",       "region": "Coast",    "price": 42000,  "daily_rev": 640,  "produces": "",            "daily_crates": 0},
	{"id": "bd_ctg_turbo",       "name": "Port Turbo Motorcycles",   "type": "bike_dealership",       "region": "Coast",    "price": 54000,  "daily_rev": 810,  "produces": "",            "daily_crates": 0},
	{"id": "rs_banani_grill",    "name": "Skyline Steak & Grill",    "type": "restaurant",            "region": "Dhaka",    "price": 54000,  "daily_rev": 840,  "produces": "",            "daily_crates": 0},
	{"id": "rs_uttara_pasta",    "name": "North Urban Cafe & Pizza", "type": "restaurant",            "region": "Dhaka",    "price": 37000,  "daily_rev": 590,  "produces": "",            "daily_crates": 0},
	{"id": "rs_campus_burger",   "name": "College Gate Burger Hub",  "type": "restaurant",            "region": "Dhaka",    "price": 26000,  "daily_rev": 420,  "produces": "",            "daily_crates": 0},
	{"id": "rs_narsingdi_dine",  "name": "Padma Heritage Dine",      "type": "restaurant",            "region": "Madhabdi", "price": 25000,  "daily_rev": 400,  "produces": "",            "daily_crates": 0},
	{"id": "rs_sylhet_tea",      "name": "Seven Layer Tea House",    "type": "restaurant",            "region": "Hill",     "price": 29000,  "daily_rev": 470,  "produces": "",            "daily_crates": 0},
	{"id": "rs_inani_bay",       "name": "Inani Cliff Restaurant",   "type": "restaurant",            "region": "Coast",    "price": 48000,  "daily_rev": 760,  "produces": "",            "daily_crates": 0},
	{"id": "sr_dress_maison",    "name": "Mirpur Dress Maison",      "type": "showroom",              "region": "Dhaka",    "price": 46000,  "daily_rev": 710,  "produces": "",            "daily_crates": 0},
	{"id": "sr_panjabi_house",   "name": "Heritage Panjabi Studio",  "type": "showroom",              "region": "Dhaka",    "price": 42000,  "daily_rev": 650,  "produces": "",            "daily_crates": 0},
	{"id": "sr_sports_store",    "name": "HPX Pro Sports Gallery",   "type": "showroom",              "region": "Dhaka",    "price": 39000,  "daily_rev": 610,  "produces": "",            "daily_crates": 0},
	{"id": "sr_madhabdi_denim",  "name": "Thread & Denim Outlet",    "type": "showroom",              "region": "Madhabdi", "price": 33000,  "daily_rev": 520,  "produces": "",            "daily_crates": 0},
	{"id": "sr_village_saree",   "name": "Folk Handloom Gallery",    "type": "showroom",              "region": "Village",  "price": 28000,  "daily_rev": 450,  "produces": "",            "daily_crates": 0},
	{"id": "sr_coast_fashion",   "name": "Breeze Resort Wear",       "type": "showroom",              "region": "Coast",    "price": 44000,  "daily_rev": 680,  "produces": "",            "daily_crates": 0},
	{"id": "sh_dhanmondi_mart",  "name": "Lake City Mega Mart",      "type": "shop_hub",              "region": "Dhaka",    "price": 48000,  "daily_rev": 750,  "produces": "",            "daily_crates": 0},
	{"id": "sh_uttara_bazar",    "name": "Sector 7 Fresh Mart",      "type": "shop_hub",              "region": "Dhaka",    "price": 41000,  "daily_rev": 640,  "produces": "",            "daily_crates": 0},
	{"id": "sh_old_dhaka_trade", "name": "Arch Wholesale Market",    "type": "shop_hub",              "region": "Dhaka",    "price": 52000,  "daily_rev": 820,  "produces": "",            "daily_crates": 0},
	{"id": "sh_narsingdi_plaza", "name": "Meghna Retail Plaza",      "type": "shop_hub",              "region": "Madhabdi", "price": 33000,  "daily_rev": 520,  "produces": "",            "daily_crates": 0},
	{"id": "sh_bogura_market",   "name": "North Star Super Shop",    "type": "shop_hub",              "region": "Village",  "price": 29000,  "daily_rev": 460,  "produces": "",            "daily_crates": 0},
	{"id": "sh_teknaf_market",   "name": "Pier Supply Superstore",   "type": "shop_hub",              "region": "Coast",    "price": 36000,  "daily_rev": 570,  "produces": "",            "daily_crates": 0},
	{"id": "lg_gazipur_cold",    "name": "Gazipur Cold Storage Hub", "type": "logistics",             "region": "Dhaka",    "price": 62000,  "daily_rev": 910,  "produces": "",            "daily_crates": 0},
	{"id": "lg_village_silo",    "name": "Padma Grain Silo Depot",   "type": "logistics",             "region": "Village",  "price": 46000,  "daily_rev": 680,  "produces": "",            "daily_crates": 0},
	{"id": "lg_madhabdi_cloth",  "name": "Textile Express Yard",     "type": "logistics",             "region": "Madhabdi", "price": 54000,  "daily_rev": 790,  "produces": "",            "daily_crates": 0},
	{"id": "lg_cox_warehouse",   "name": "Marine Supply Warehouse",  "type": "logistics",             "region": "Coast",    "price": 58000,  "daily_rev": 850,  "produces": "",            "daily_crates": 0},
	{"id": "hq_urban_holdings",  "name": "Urban Legacy Holdings HQ", "type": "company_hq",            "region": "Dhaka",    "price": 180000, "daily_rev": 2600, "produces": "",            "daily_crates": 0},
	{"id": "hq_tech_solutions",  "name": "Mirpur CloudTech Corp",    "type": "company_hq",            "region": "Dhaka",    "price": 145000, "daily_rev": 2150, "produces": "",            "daily_crates": 0},
	{"id": "hq_apparel_export",  "name": "Bengal Apparel Group HQ",  "type": "company_hq",            "region": "Dhaka",    "price": 165000, "daily_rev": 2400, "produces": "",            "daily_crates": 0},
	{"id": "hq_media_network",   "name": "Pulse Digital Media Co",   "type": "company_hq",            "region": "Dhaka",    "price": 120000, "daily_rev": 1800, "produces": "",            "daily_crates": 0},
	{"id": "hq_madhabdi_mills",  "name": "Eastern Mills Corporate",  "type": "company_hq",            "region": "Madhabdi", "price": 135000, "daily_rev": 1950, "produces": "",            "daily_crates": 0},
	{"id": "hq_coast_tours",     "name": "Coral Tours & Resort Co",  "type": "company_hq",            "region": "Coast",    "price": 128000, "daily_rev": 1880, "produces": "",            "daily_crates": 0},
]

var services
var economy
var hr
var state: Dictionary = {}

func bind(services_adapter, economy_adapter = null, hr_adapter = null) -> void:
	services = services_adapter
	economy = economy_adapter
	hr = hr_adapter
	load_state()

func _default_state() -> Dictionary:
	var pool := {}
	var shop_stock := {}
	var sold_out := {}
	for cat in SUPPLY_CATEGORIES:
		pool[cat] = 0
		shop_stock[cat] = 12
		sold_out[cat] = false
	return {
		"version": 1,
		"owned": {},         # venue_id -> {"lv": 1, "last_collect_day": day, "crew": 1}
		"supply_pool": pool, # category -> manufactured crates ready to ship
		"shop_stock": shop_stock,
		"sold_out": sold_out,
		"last_supply_day": 0,
		"total_deliveries": 0,
		"total_wholesale_earned": 0,
	}

func load_state() -> void:
	state = _default_state()
	if services == null:
		return
	var raw = services.read_flag(SAVE_KEY, {})
	if raw is Dictionary and not raw.is_empty():
		var def := _default_state()
		for k in def.keys():
			if raw.has(k):
				state[k] = raw[k].duplicate(true) if (raw[k] is Dictionary or raw[k] is Array) else raw[k]

func save_state() -> void:
	if services == null:
		return
	services.set_flag(SAVE_KEY, state.duplicate(true))

func venue_count() -> int:
	return VENUES.size()

func venues_of_type(vtype: String) -> Array:
	var out: Array = []
	for v in VENUES:
		if str(v.type) == vtype:
			out.append(v.duplicate(true))
	return out

func get_venue(venue_id: String) -> Dictionary:
	for v in VENUES:
		if str(v.id) == venue_id:
			return v.duplicate(true)
	return {}

func owns(venue_id: String) -> bool:
	var owned: Dictionary = state.get("owned", {})
	return owned.has(venue_id)

func owned_count() -> int:
	return (state.get("owned", {}) as Dictionary).size()

func owned_factory_count() -> int:
	var cnt := 0
	for vid in (state.get("owned", {}) as Dictionary).keys():
		var v := get_venue(str(vid))
		if str(v.get("type", "")) in ["garment_factory", "manufacturing_factory", "food_factory"]:
			cnt += 1
	return cnt

func venue_level(venue_id: String) -> int:
	var owned: Dictionary = state.get("owned", {})
	if not owned.has(venue_id):
		return 0
	return clampi(int(owned[venue_id].get("lv", 1)), 1, MAX_UPGRADE_LV)

func buy_venue(venue_id: String, day: int) -> Dictionary:
	if services == null:
		return {"ok": false, "reason": "not_bound"}
	var v := get_venue(venue_id)
	if v.is_empty():
		return {"ok": false, "reason": "not_found"}
	if owns(venue_id):
		return {"ok": false, "reason": "already_owned"}
	var price := int(v.price)
	if not services.spend(price):
		return {"ok": false, "reason": "insufficient_funds", "price": price}
	var owned: Dictionary = state.get("owned", {})
	owned[venue_id] = {"lv": 1, "last_collect_day": maxi(0, day), "crew": 1}
	state["owned"] = owned
	if economy != null and str(v.type) in ["garment_factory", "manufacturing_factory", "food_factory"]:
		economy.award_lb(5, "factory_first_" + venue_id, "business_milestone")
	save_state()
	return {"ok": true, "venue_id": venue_id, "price": price, "name": str(v.name)}

func upgrade_venue(venue_id: String) -> Dictionary:
	if services == null or not owns(venue_id):
		return {"ok": false, "reason": "not_owned"}
	var v := get_venue(venue_id)
	var lv := venue_level(venue_id)
	if lv >= MAX_UPGRADE_LV:
		return {"ok": false, "reason": "max_level"}
	var cost := roundi(float(v.price) * 0.35 * float(lv))
	if not services.spend(cost):
		return {"ok": false, "reason": "insufficient_funds", "cost": cost}
	var owned: Dictionary = state["owned"]
	owned[venue_id]["lv"] = lv + 1
	owned[venue_id]["crew"] = int(owned[venue_id].get("crew", 1)) + 1
	save_state()
	return {"ok": true, "venue_id": venue_id, "new_level": lv + 1, "cost": cost}

func collect_revenue(venue_id: String, day: int) -> Dictionary:
	if services == null or not owns(venue_id):
		return {"ok": false, "reason": "not_owned"}
	var v := get_venue(venue_id)
	var daily := int(v.get("daily_rev", 0))
	if daily <= 0:
		return {"ok": false, "reason": "no_revenue"}
	var owned: Dictionary = state["owned"]
	var rec: Dictionary = owned[venue_id]
	var last_day := int(rec.get("last_collect_day", day))
	if day <= last_day:
		return {"ok": false, "reason": "not_ready"}
	var days_owed := mini(day - last_day, SUPPLY_PERIOD_DAYS)
	var lv := clampi(int(rec.get("lv", 1)), 1, MAX_UPGRADE_LV)
	var eff: float = float(hr.venue_efficiency_mult(venue_id)) if hr != null else 1.0
	var payout := roundi(float(days_owed * daily * lv) * eff)
	if not services.earn(payout):
		return {"ok": false, "reason": "earn_failed"}
	rec["last_collect_day"] = day
	save_state()
	return {"ok": true, "venue_id": venue_id, "days": days_owed, "payout": payout, "efficiency": snappedf(eff, 0.01)}

func record_shop_purchase(category: String, qty: int) -> void:
	if qty <= 0 or category not in SUPPLY_CATEGORIES:
		return
	var sdict: Dictionary = state["shop_stock"]
	var sold: Dictionary = state["sold_out"]
	var next_qty := maxi(0, int(sdict.get(category, 12)) - qty)
	sdict[category] = next_qty
	sold[category] = (next_qty <= 0)
	save_state()

func shop_stock_level(category: String) -> int:
	var sdict: Dictionary = state.get("shop_stock", {})
	return clampi(int(sdict.get(category, 12)), 0, 48)

func sold_out_categories() -> Array:
	var out: Array = []
	var sold: Dictionary = state.get("sold_out", {})
	for cat in SUPPLY_CATEGORIES:
		if bool(sold.get(cat, false)) or shop_stock_level(cat) <= 0:
			out.append(cat)
	return out

func days_until_weekly_supply(current_day: int) -> int:
	var last_d := int(state.get("last_supply_day", 0))
	var elapsed := maxi(0, current_day - last_d)
	return maxi(0, SUPPLY_PERIOD_DAYS - elapsed)

func advance_day(current_day: int) -> Dictionary:
	# 1. Every owned factory/garment produces crates daily into supply_pool.
	var produced_total := 0
	var pool: Dictionary = state["supply_pool"]
	var owned: Dictionary = state["owned"]
	for vid in owned.keys():
		var v := get_venue(str(vid))
		var prod_cat := str(v.get("produces", ""))
		var base_crates := int(v.get("daily_crates", 0))
		if prod_cat.is_empty() or base_crates <= 0:
			continue
		var lv := clampi(int(owned[vid].get("lv", 1)), 1, MAX_UPGRADE_LV)
		var eff: float = float(hr.venue_efficiency_mult(str(vid))) if hr != null else 1.0
		var made := roundi(float(base_crates * lv) * eff)
		pool[prod_cat] = mini(500, int(pool.get(prod_cat, 0)) + made)
		produced_total += made

	# 2. Automatic weekly supply delivery every 7 game days!
	var supply_res := {"triggered": false}
	if current_day - int(state.get("last_supply_day", 0)) >= SUPPLY_PERIOD_DAYS:
		supply_res = dispatch_weekly_supply(current_day, true)
		supply_res["triggered"] = true

	save_state()
	return {"produced_crates": produced_total, "weekly_supply": supply_res}

func dispatch_weekly_supply(current_day: int, auto_cycle: bool = false) -> Dictionary:
	var pool: Dictionary = state["supply_pool"]
	var sdict: Dictionary = state["shop_stock"]
	var sold: Dictionary = state["sold_out"]
	var crates_shipped := 0
	var wholesale_tk := 0
	var restocked_cats: Array = []

	for cat in SUPPLY_CATEGORIES:
		var available := int(pool.get(cat, 0))
		var cur_stock := int(sdict.get(cat, 12))
		var target_stock := 24
		var needed := maxi(0, target_stock - cur_stock)
		if available > 0 and needed > 0:
			var shipped := mini(available, needed)
			pool[cat] = available - shipped
			sdict[cat] = cur_stock + shipped
			sold[cat] = false
			crates_shipped += shipped
			wholesale_tk += shipped * 55
			restocked_cats.append(cat)
		elif auto_cycle and cur_stock < 12:
			# Regional wholesale distributor ensures shops never stay permanently empty.
			sdict[cat] = 12
			sold[cat] = false
			restocked_cats.append(cat)

	if wholesale_tk > 0 and services != null:
		services.earn(wholesale_tk)
	state["last_supply_day"] = maxi(0, current_day)
	state["total_deliveries"] = int(state.get("total_deliveries", 0)) + 1
	state["total_wholesale_earned"] = int(state.get("total_wholesale_earned", 0)) + wholesale_tk
	if economy != null and crates_shipped >= 20:
		economy.award_lb(4, "weekly_supply_" + str(state["total_deliveries"]), "supply_chain")
	save_state()
	return {
		"crates_shipped": crates_shipped,
		"wholesale_tk": wholesale_tk,
		"restocked_categories": restocked_cats,
		"delivery_count": int(state["total_deliveries"]),
	}

func summary(current_day: int) -> Dictionary:
	return {
		"total_venues": VENUES.size(),
		"owned_venues": owned_count(),
		"owned_factories": owned_factory_count(),
		"sold_out_count": sold_out_categories().size(),
		"days_to_supply": days_until_weekly_supply(current_day),
		"deliveries": int(state.get("total_deliveries", 0)),
		"wholesale_earned": int(state.get("total_wholesale_earned", 0)),
	}
