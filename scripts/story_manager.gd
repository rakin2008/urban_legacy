extends Node
const ARC=["THE  ENVELOPE","TRUST  ABASHON","BACK  HOME","TWO  CITIES","SECOND  CHANCE","BEYOND  BANGLADESH"]
const PLACES=["TEA  STALL","COMMERCE  COLLEGE","MIRPUR  MARKET","CENTRAL  PARK","MIRPUR  PLAZA","COLLEGE  HOSTEL","TRUST  ABASHON","RAN'S  HOME","TEA  •  MADHABDI","MADHABDI  BAZAR","HOME  GROUND","JARIF  GARAGE","SPORTS  PARK","HPX  ARENA","LAKE  WALK","BUS  TERMINAL","ADMISSION  CENTRE","CITY  HOSPITAL","POLICE  STATION","CITY  COURT","MIRPUR  METRO","EAST  METRO","CITY  MALL","RIVERSIDE  PARK","PALLABI METRO","KAZIPARA METRO","AGARGAON METRO","RIVER LEAF RESTAURANT"]
const BN=["চায়ের দোকান","ঢাকা কমার্স কলেজ","মিরপুর বাজার","উদ্যান","প্লাজা স্টুডিও","কলেজ হোস্টেল","ট্রাস্ট আবাসন","মাধবদীর বাড়ি","মাধবদীর চায়ের দোকান","মাধবদী বাজার","পাড়ার মাঠ","জারিফের গ্যারেজ","খেলার মাঠ","এইচপিএক্স এরিনা","লেকের পাড়","বাস টার্মিনাল","পরীক্ষা কেন্দ্র","হাসপাতাল","পুলিশ স্টেশন","নগর আদালত","মিরপুর মেট্রো","পূর্ব মেট্রো","শপিং মল","নদীর উদ্যান","পল্লবী মেট্রো","কাজীপাড়া মেট্রো","আগারগাঁও মেট্রো","রিভার লিফ রেস্টুরেন্ট"]
const SPOTS=[Vector3(-12,0,14),Vector3(-50,0,-49),Vector3(10,0,-24),Vector3(-50,0,16),Vector3(11,0,50),Vector3(-150,0,-17),Vector3(-2450,0,-1717),Vector3(5350,0,3983),Vector3(5388,0,4014),Vector3(5410,0,3976),Vector3(5250,0,4014),Vector3(50,0,-117),Vector3(-150,0,14),Vector3(-50,0,-117),Vector3(2450,0,-114),Vector3(-650,0,-217),Vector3(1550,0,-1817),Vector3(150,0,-17),Vector3(-250,0,-17),Vector3(350,0,-117),Vector3(-350,0,-217),Vector3(7250,0,5483),Vector3(250,0,-17),Vector3(7050,0,7083),Vector3(-350,0,-1017),Vector3(-350,0,583),Vector3(-350,0,1383),Vector3(450,0,-117)]
const ROOMS=[1,2,4,5,6,7,9,11,13,16,17,18,19,20,21,22,24,25,26,27]
const ACTIONS={"aim":"টার্গেট ট্যাপ করো","memory":"সংকেত মনে রাখো","quiz":"প্রশ্নের উত্তর দাও","ride":"গাড়ি চালিয়ে পৌঁছাও","race":"পাঁচটি চেকপয়েন্ট পার হও","tune":"যন্ত্র মেরামত করো","focus":"সূত্র খুঁজে বের করো","beat":"তাল মেলাও","basket":"ফর্দ মিলিয়ে নাও","reel":"ভিডিওর দৃশ্য সাজাও","choice":"তোমার সিদ্ধান্ত জানাও","tea":"বন্ধুদের চা দাও","goal":"পেনাল্টি নাও","bat":"বল দেখে শট খেলো","camera":"ক্যামেরা দিয়ে দৃশ্য ধারণ করো","mystery":"রহস্যের সূত্র খুঁজে বের করো"}
var notebook:PackedStringArray
var episodes:=[]
var calls:PackedStringArray
var counts:=[]
func _ready():
	notebook=FileAccess.get_file_as_string("res://story/notebook.txt").strip_edges().split("\n")
	calls=FileAccess.get_file_as_string("res://story/calls.txt").strip_edges().split("\n")
	counts.resize(12)
	counts.fill(0)
	var owners:=FileAccess.get_file_as_string("res://story/mission_owners.txt").strip_edges().split("\n")
	for line in FileAccess.get_file_as_string("res://story/episodes.txt").strip_edges().split("\n"):
		var a:=line.strip_edges().split("|")
		var team:=[]
		for t in a[3]:
			var id:=CharacterProfiles.CODES.find(t)
			team.append(id)
			counts[id]+=1
		var meta:=owners[episodes.size()].split("|")
		episodes.append({"owner":CharacterProfiles.CODES.find(meta[0]),"open_clip":meta[1],"end_clip":meta[2],"title":a[0],"start":int(a[1]),"dest":int(a[2]),"cast":team,"task":a[4],"opening":a[5],"speaker":CharacterProfiles.CODES.find(a[6]),"ending":a[7]})
	counts[0]=episodes.size()
