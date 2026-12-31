extends RefCounted
## Company Staffing, 12-Role Hierarchy, Salary Bargaining & Monthly Payroll System.
## Supports 120 ownable venues (garments, factories, car/bike dealerships, restaurants,
## showrooms, shops, logistics depots & corporate HQs) with realistic headcounts:
##   - Garment / Manufacturing / Food Factory / HQ: 44–52 staff (GM, Mgr, Jr Mgr, Sup, Acct, HR, Eng, Workers, Driver, Security)
##   - Logistics Depot: 28 staff
##   - Car Dealership: 18 staff | Bike Dealership: 14 staff
##   - Restaurant: 12 staff | Showroom: 10 staff
##   - Shop Hub: 6 staff (1 Manager + 5 Staff)
##
## Uses lightweight aggregate role rosters (`venue_rosters`) so even 3,000+ employees
## stay fast & tiny in Android ARM64 saves (`hr_payroll_v1`).
## Dual Monthly Payroll (30-day cycle):
##   1) pay_payroll_cash()  — hand cash at office (+8 morale bonus)
##   2) pay_payroll_bank()  — remote mobile banking transfer (+4 morale bonus)

const SAVE_KEY := "hr_payroll_v1"
const MONTH_DAYS := 30

const ROLES := {
	"general_manager": {"name": "General Manager", "base_salary": 12500, "efficiency": 0.25},
	"manager":         {"name": "Manager",         "base_salary": 6800,  "efficiency": 0.18},
	"jr_manager":      {"name": "Jr Manager",      "base_salary": 4600,  "efficiency": 0.10},
	"supervisor":      {"name": "Supervisor",      "base_salary": 3900,  "efficiency": 0.08},
	"accountant":      {"name": "Accountant",      "base_salary": 5100,  "efficiency": 0.07},
	"hr_officer":      {"name": "HR Officer",      "base_salary": 4800,  "efficiency": 0.06},
	"engineer":        {"name": "Engineer",        "base_salary": 5800,  "efficiency": 0.11},
	"sales_lead":      {"name": "Sales Executive", "base_salary": 4200,  "efficiency": 0.09},
	"chef":            {"name": "Chef",            "base_salary": 4500,  "efficiency": 0.10},
	"staff":           {"name": "Staff / Worker",  "base_salary": 2800,  "efficiency": 0.015},
	"driver":          {"name": "Driver",          "base_salary": 3300,  "efficiency": 0.04},
	"security":        {"name": "Security Guard",  "base_salary": 2600,  "efficiency": 0.025},
}

# Realistic org-chart headcounts per venue type (total staff per site).
const STAFFING_BLUEPRINTS := {
	"garment_factory":       {"general_manager": 1, "manager": 2, "jr_manager": 3, "supervisor": 4, "accountant": 2, "hr_officer": 2, "engineer": 2, "staff": 30, "driver": 3, "security": 3}, # 52
	"manufacturing_factory": {"general_manager": 1, "manager": 2, "jr_manager": 2, "supervisor": 4, "accountant": 2, "hr_officer": 1, "engineer": 4, "staff": 26, "driver": 3, "security": 3}, # 48
	"food_factory":          {"general_manager": 1, "manager": 2, "jr_manager": 2, "supervisor": 3, "accountant": 1, "hr_officer": 1, "engineer": 2, "staff": 26, "driver": 4, "security": 2}, # 44
	"company_hq":            {"general_manager": 1, "manager": 3, "jr_manager": 4, "supervisor": 4, "accountant": 4, "hr_officer": 3, "engineer": 6, "staff": 15, "driver": 2, "security": 4}, # 46
	"logistics":             {"manager": 1, "jr_manager": 2, "supervisor": 3, "accountant": 1, "staff": 12, "driver": 6, "security": 3},                                                        # 28
	"car_dealership":        {"manager": 1, "jr_manager": 2, "accountant": 1, "sales_lead": 4, "engineer": 3, "staff": 4, "driver": 1, "security": 2},                                         # 18
	"bike_dealership":       {"manager": 1, "jr_manager": 1, "accountant": 1, "sales_lead": 3, "engineer": 2, "staff": 4, "driver": 1, "security": 1},                                         # 14
	"restaurant":            {"manager": 1, "jr_manager": 1, "accountant": 1, "chef": 3, "staff": 5, "security": 1},                                                                            # 12
	"showroom":              {"manager": 1, "jr_manager": 1, "sales_lead": 2, "staff": 5, "security": 1},                                                                                       # 10
	"shop_hub":              {"manager": 1, "staff": 5},                                                                                                                                        # 6 (1 Manager + 5 Staff)
}

# 120 deterministic fictional job candidates across all 12 roles & 5 regions.
const CANDIDATES := [
	{"id": "cand_001", "name": "Mahmudul", "role": "general_manager", "region": "Dhaka", "asking": 12500, "min_pct": 88, "skill": 74},
	{"id": "cand_002", "name": "Sadia", "role": "manager", "region": "Madhabdi", "asking": 6950, "min_pct": 86, "skill": 81},
	{"id": "cand_003", "name": "Kamrul", "role": "jr_manager", "region": "Village", "asking": 4900, "min_pct": 86, "skill": 88},
	{"id": "cand_004", "name": "Rehana", "role": "supervisor", "region": "Hill", "asking": 4350, "min_pct": 82, "skill": 95},
	{"id": "cand_005", "name": "Sohel", "role": "accountant", "region": "Coast", "asking": 5700, "min_pct": 87, "skill": 78},
	{"id": "cand_006", "name": "Nusrat", "role": "hr_officer", "region": "Dhaka", "asking": 5550, "min_pct": 87, "skill": 85},
	{"id": "cand_007", "name": "Babul", "role": "engineer", "region": "Madhabdi", "asking": 6700, "min_pct": 86, "skill": 92},
	{"id": "cand_008", "name": "Rony", "role": "sales_lead", "region": "Village", "asking": 4200, "min_pct": 83, "skill": 75},
	{"id": "cand_009", "name": "Shirin", "role": "chef", "region": "Hill", "asking": 4650, "min_pct": 85, "skill": 82},
	{"id": "cand_010", "name": "Delowar", "role": "staff", "region": "Coast", "asking": 3100, "min_pct": 80, "skill": 89},
	{"id": "cand_011", "name": "Masud", "role": "driver", "region": "Dhaka", "asking": 3750, "min_pct": 83, "skill": 96},
	{"id": "cand_012", "name": "Jamil", "role": "security", "region": "Madhabdi", "asking": 3200, "min_pct": 82, "skill": 79},
	{"id": "cand_013", "name": "Tariq", "role": "general_manager", "region": "Village", "asking": 13250, "min_pct": 88, "skill": 86},
	{"id": "cand_014", "name": "Farjana", "role": "manager", "region": "Hill", "asking": 7700, "min_pct": 86, "skill": 93},
	{"id": "cand_015", "name": "Nayeem", "role": "jr_manager", "region": "Coast", "asking": 4600, "min_pct": 86, "skill": 76},
	{"id": "cand_016", "name": "Mim", "role": "supervisor", "region": "Dhaka", "asking": 4050, "min_pct": 82, "skill": 83},
	{"id": "cand_017", "name": "Rashed", "role": "accountant", "region": "Madhabdi", "asking": 5400, "min_pct": 87, "skill": 90},
	{"id": "cand_018", "name": "Tasnim", "role": "hr_officer", "region": "Village", "asking": 5250, "min_pct": 87, "skill": 97},
	{"id": "cand_019", "name": "Shuvo", "role": "engineer", "region": "Hill", "asking": 6400, "min_pct": 86, "skill": 80},
	{"id": "cand_020", "name": "Mitu", "role": "sales_lead", "region": "Coast", "asking": 4950, "min_pct": 83, "skill": 87},
	{"id": "cand_021", "name": "Ashraful", "role": "chef", "region": "Dhaka", "asking": 5400, "min_pct": 85, "skill": 94},
	{"id": "cand_022", "name": "Lamia", "role": "staff", "region": "Madhabdi", "asking": 2800, "min_pct": 80, "skill": 77},
	{"id": "cand_023", "name": "Jahid", "role": "driver", "region": "Village", "asking": 3450, "min_pct": 83, "skill": 84},
	{"id": "cand_024", "name": "Sumon", "role": "security", "region": "Hill", "asking": 2900, "min_pct": 82, "skill": 91},
	{"id": "cand_025", "name": "Tania", "role": "general_manager", "region": "Coast", "asking": 12950, "min_pct": 88, "skill": 74},
	{"id": "cand_026", "name": "Sabbir", "role": "manager", "region": "Dhaka", "asking": 7400, "min_pct": 86, "skill": 81},
	{"id": "cand_027", "name": "Nadia", "role": "jr_manager", "region": "Madhabdi", "asking": 5350, "min_pct": 86, "skill": 88},
	{"id": "cand_028", "name": "Arif", "role": "supervisor", "region": "Village", "asking": 4800, "min_pct": 82, "skill": 95},
	{"id": "cand_029", "name": "Ruma", "role": "accountant", "region": "Hill", "asking": 5100, "min_pct": 87, "skill": 78},
	{"id": "cand_030", "name": "Imran", "role": "hr_officer", "region": "Coast", "asking": 4950, "min_pct": 87, "skill": 85},
	{"id": "cand_031", "name": "Shakil", "role": "engineer", "region": "Dhaka", "asking": 6100, "min_pct": 86, "skill": 92},
	{"id": "cand_032", "name": "Riya", "role": "sales_lead", "region": "Madhabdi", "asking": 4650, "min_pct": 83, "skill": 75},
	{"id": "cand_033", "name": "Biplob", "role": "chef", "region": "Village", "asking": 5100, "min_pct": 85, "skill": 82},
	{"id": "cand_034", "name": "Morshed", "role": "staff", "region": "Hill", "asking": 3550, "min_pct": 80, "skill": 89},
	{"id": "cand_035", "name": "Sharmin", "role": "driver", "region": "Coast", "asking": 4200, "min_pct": 83, "skill": 96},
	{"id": "cand_036", "name": "Hasan", "role": "security", "region": "Dhaka", "asking": 2600, "min_pct": 82, "skill": 79},
	{"id": "cand_037", "name": "Tumpa", "role": "general_manager", "region": "Madhabdi", "asking": 12650, "min_pct": 88, "skill": 86},
	{"id": "cand_038", "name": "Anis", "role": "manager", "region": "Village", "asking": 7100, "min_pct": 86, "skill": 93},
	{"id": "cand_039", "name": "Mahi", "role": "jr_manager", "region": "Hill", "asking": 5050, "min_pct": 86, "skill": 76},
	{"id": "cand_040", "name": "Rubel", "role": "supervisor", "region": "Coast", "asking": 4500, "min_pct": 82, "skill": 83},
	{"id": "cand_041", "name": "Mahmudul 2", "role": "accountant", "region": "Dhaka", "asking": 5850, "min_pct": 87, "skill": 90},
	{"id": "cand_042", "name": "Sadia 2", "role": "hr_officer", "region": "Madhabdi", "asking": 5700, "min_pct": 87, "skill": 97},
	{"id": "cand_043", "name": "Kamrul 2", "role": "engineer", "region": "Village", "asking": 5800, "min_pct": 86, "skill": 80},
	{"id": "cand_044", "name": "Rehana 2", "role": "sales_lead", "region": "Hill", "asking": 4350, "min_pct": 83, "skill": 87},
	{"id": "cand_045", "name": "Sohel 2", "role": "chef", "region": "Coast", "asking": 4800, "min_pct": 85, "skill": 94},
	{"id": "cand_046", "name": "Nusrat 2", "role": "staff", "region": "Dhaka", "asking": 3250, "min_pct": 80, "skill": 77},
	{"id": "cand_047", "name": "Babul 2", "role": "driver", "region": "Madhabdi", "asking": 3900, "min_pct": 83, "skill": 84},
	{"id": "cand_048", "name": "Rony 2", "role": "security", "region": "Village", "asking": 3350, "min_pct": 82, "skill": 91},
	{"id": "cand_049", "name": "Shirin 2", "role": "general_manager", "region": "Hill", "asking": 13400, "min_pct": 88, "skill": 74},
	{"id": "cand_050", "name": "Delowar 2", "role": "manager", "region": "Coast", "asking": 6800, "min_pct": 86, "skill": 81},
	{"id": "cand_051", "name": "Masud 2", "role": "jr_manager", "region": "Dhaka", "asking": 4750, "min_pct": 86, "skill": 88},
	{"id": "cand_052", "name": "Jamil 2", "role": "supervisor", "region": "Madhabdi", "asking": 4200, "min_pct": 82, "skill": 95},
	{"id": "cand_053", "name": "Tariq 2", "role": "accountant", "region": "Village", "asking": 5550, "min_pct": 87, "skill": 78},
	{"id": "cand_054", "name": "Farjana 2", "role": "hr_officer", "region": "Hill", "asking": 5400, "min_pct": 87, "skill": 85},
	{"id": "cand_055", "name": "Nayeem 2", "role": "engineer", "region": "Coast", "asking": 6550, "min_pct": 86, "skill": 92},
	{"id": "cand_056", "name": "Mim 2", "role": "sales_lead", "region": "Dhaka", "asking": 5100, "min_pct": 83, "skill": 75},
	{"id": "cand_057", "name": "Rashed 2", "role": "chef", "region": "Madhabdi", "asking": 4500, "min_pct": 85, "skill": 82},
	{"id": "cand_058", "name": "Tasnim 2", "role": "staff", "region": "Village", "asking": 2950, "min_pct": 80, "skill": 89},
	{"id": "cand_059", "name": "Shuvo 2", "role": "driver", "region": "Hill", "asking": 3600, "min_pct": 83, "skill": 96},
	{"id": "cand_060", "name": "Mitu 2", "role": "security", "region": "Coast", "asking": 3050, "min_pct": 82, "skill": 79},
	{"id": "cand_061", "name": "Ashraful 2", "role": "general_manager", "region": "Dhaka", "asking": 13100, "min_pct": 88, "skill": 86},
	{"id": "cand_062", "name": "Lamia 2", "role": "manager", "region": "Madhabdi", "asking": 7550, "min_pct": 86, "skill": 93},
	{"id": "cand_063", "name": "Jahid 2", "role": "jr_manager", "region": "Village", "asking": 5500, "min_pct": 86, "skill": 76},
	{"id": "cand_064", "name": "Sumon 2", "role": "supervisor", "region": "Hill", "asking": 3900, "min_pct": 82, "skill": 83},
	{"id": "cand_065", "name": "Tania 2", "role": "accountant", "region": "Coast", "asking": 5250, "min_pct": 87, "skill": 90},
	{"id": "cand_066", "name": "Sabbir 2", "role": "hr_officer", "region": "Dhaka", "asking": 5100, "min_pct": 87, "skill": 97},
	{"id": "cand_067", "name": "Nadia 2", "role": "engineer", "region": "Madhabdi", "asking": 6250, "min_pct": 86, "skill": 80},
	{"id": "cand_068", "name": "Arif 2", "role": "sales_lead", "region": "Village", "asking": 4800, "min_pct": 83, "skill": 87},
	{"id": "cand_069", "name": "Ruma 2", "role": "chef", "region": "Hill", "asking": 5250, "min_pct": 85, "skill": 94},
	{"id": "cand_070", "name": "Imran 2", "role": "staff", "region": "Coast", "asking": 3700, "min_pct": 80, "skill": 77},
	{"id": "cand_071", "name": "Shakil 2", "role": "driver", "region": "Dhaka", "asking": 3300, "min_pct": 83, "skill": 84},
	{"id": "cand_072", "name": "Riya 2", "role": "security", "region": "Madhabdi", "asking": 2750, "min_pct": 82, "skill": 91},
	{"id": "cand_073", "name": "Biplob 2", "role": "general_manager", "region": "Village", "asking": 12800, "min_pct": 88, "skill": 74},
	{"id": "cand_074", "name": "Morshed 2", "role": "manager", "region": "Hill", "asking": 7250, "min_pct": 86, "skill": 81},
	{"id": "cand_075", "name": "Sharmin 2", "role": "jr_manager", "region": "Coast", "asking": 5200, "min_pct": 86, "skill": 88},
	{"id": "cand_076", "name": "Hasan 2", "role": "supervisor", "region": "Dhaka", "asking": 4650, "min_pct": 82, "skill": 95},
	{"id": "cand_077", "name": "Tumpa 2", "role": "accountant", "region": "Madhabdi", "asking": 6000, "min_pct": 87, "skill": 78},
	{"id": "cand_078", "name": "Anis 2", "role": "hr_officer", "region": "Village", "asking": 4800, "min_pct": 87, "skill": 85},
	{"id": "cand_079", "name": "Mahi 2", "role": "engineer", "region": "Hill", "asking": 5950, "min_pct": 86, "skill": 92},
	{"id": "cand_080", "name": "Rubel 2", "role": "sales_lead", "region": "Coast", "asking": 4500, "min_pct": 83, "skill": 75},
	{"id": "cand_081", "name": "Mahmudul 3", "role": "chef", "region": "Dhaka", "asking": 4950, "min_pct": 85, "skill": 82},
	{"id": "cand_082", "name": "Sadia 3", "role": "staff", "region": "Madhabdi", "asking": 3400, "min_pct": 80, "skill": 89},
	{"id": "cand_083", "name": "Kamrul 3", "role": "driver", "region": "Village", "asking": 4050, "min_pct": 83, "skill": 96},
	{"id": "cand_084", "name": "Rehana 3", "role": "security", "region": "Hill", "asking": 3500, "min_pct": 82, "skill": 79},
	{"id": "cand_085", "name": "Sohel 3", "role": "general_manager", "region": "Coast", "asking": 12500, "min_pct": 88, "skill": 86},
	{"id": "cand_086", "name": "Nusrat 3", "role": "manager", "region": "Dhaka", "asking": 6950, "min_pct": 86, "skill": 93},
	{"id": "cand_087", "name": "Babul 3", "role": "jr_manager", "region": "Madhabdi", "asking": 4900, "min_pct": 86, "skill": 76},
	{"id": "cand_088", "name": "Rony 3", "role": "supervisor", "region": "Village", "asking": 4350, "min_pct": 82, "skill": 83},
	{"id": "cand_089", "name": "Shirin 3", "role": "accountant", "region": "Hill", "asking": 5700, "min_pct": 87, "skill": 90},
	{"id": "cand_090", "name": "Delowar 3", "role": "hr_officer", "region": "Coast", "asking": 5550, "min_pct": 87, "skill": 97},
	{"id": "cand_091", "name": "Masud 3", "role": "engineer", "region": "Dhaka", "asking": 6700, "min_pct": 86, "skill": 80},
	{"id": "cand_092", "name": "Jamil 3", "role": "sales_lead", "region": "Madhabdi", "asking": 4200, "min_pct": 83, "skill": 87},
	{"id": "cand_093", "name": "Tariq 3", "role": "chef", "region": "Village", "asking": 4650, "min_pct": 85, "skill": 94},
	{"id": "cand_094", "name": "Farjana 3", "role": "staff", "region": "Hill", "asking": 3100, "min_pct": 80, "skill": 77},
	{"id": "cand_095", "name": "Nayeem 3", "role": "driver", "region": "Coast", "asking": 3750, "min_pct": 83, "skill": 84},
	{"id": "cand_096", "name": "Mim 3", "role": "security", "region": "Dhaka", "asking": 3200, "min_pct": 82, "skill": 91},
	{"id": "cand_097", "name": "Rashed 3", "role": "general_manager", "region": "Madhabdi", "asking": 13250, "min_pct": 88, "skill": 74},
	{"id": "cand_098", "name": "Tasnim 3", "role": "manager", "region": "Village", "asking": 7700, "min_pct": 86, "skill": 81},
	{"id": "cand_099", "name": "Shuvo 3", "role": "jr_manager", "region": "Hill", "asking": 4600, "min_pct": 86, "skill": 88},
	{"id": "cand_100", "name": "Mitu 3", "role": "supervisor", "region": "Coast", "asking": 4050, "min_pct": 82, "skill": 95},
	{"id": "cand_101", "name": "Ashraful 3", "role": "accountant", "region": "Dhaka", "asking": 5400, "min_pct": 87, "skill": 78},
	{"id": "cand_102", "name": "Lamia 3", "role": "hr_officer", "region": "Madhabdi", "asking": 5250, "min_pct": 87, "skill": 85},
	{"id": "cand_103", "name": "Jahid 3", "role": "engineer", "region": "Village", "asking": 6400, "min_pct": 86, "skill": 92},
	{"id": "cand_104", "name": "Sumon 3", "role": "sales_lead", "region": "Hill", "asking": 4950, "min_pct": 83, "skill": 75},
	{"id": "cand_105", "name": "Tania 3", "role": "chef", "region": "Coast", "asking": 5400, "min_pct": 85, "skill": 82},
	{"id": "cand_106", "name": "Sabbir 3", "role": "staff", "region": "Dhaka", "asking": 2800, "min_pct": 80, "skill": 89},
	{"id": "cand_107", "name": "Nadia 3", "role": "driver", "region": "Madhabdi", "asking": 3450, "min_pct": 83, "skill": 96},
	{"id": "cand_108", "name": "Arif 3", "role": "security", "region": "Village", "asking": 2900, "min_pct": 82, "skill": 79},
	{"id": "cand_109", "name": "Ruma 3", "role": "general_manager", "region": "Hill", "asking": 12950, "min_pct": 88, "skill": 86},
	{"id": "cand_110", "name": "Imran 3", "role": "manager", "region": "Coast", "asking": 7400, "min_pct": 86, "skill": 93},
	{"id": "cand_111", "name": "Shakil 3", "role": "jr_manager", "region": "Dhaka", "asking": 5350, "min_pct": 86, "skill": 76},
	{"id": "cand_112", "name": "Riya 3", "role": "supervisor", "region": "Madhabdi", "asking": 4800, "min_pct": 82, "skill": 83},
	{"id": "cand_113", "name": "Biplob 3", "role": "accountant", "region": "Village", "asking": 5100, "min_pct": 87, "skill": 90},
	{"id": "cand_114", "name": "Morshed 3", "role": "hr_officer", "region": "Hill", "asking": 4950, "min_pct": 87, "skill": 97},
	{"id": "cand_115", "name": "Sharmin 3", "role": "engineer", "region": "Coast", "asking": 6100, "min_pct": 86, "skill": 80},
	{"id": "cand_116", "name": "Hasan 3", "role": "sales_lead", "region": "Dhaka", "asking": 4650, "min_pct": 83, "skill": 87},
	{"id": "cand_117", "name": "Tumpa 3", "role": "chef", "region": "Madhabdi", "asking": 5100, "min_pct": 85, "skill": 94},
	{"id": "cand_118", "name": "Anis 3", "role": "staff", "region": "Village", "asking": 3550, "min_pct": 80, "skill": 77},
	{"id": "cand_119", "name": "Mahi 3", "role": "driver", "region": "Hill", "asking": 4200, "min_pct": 83, "skill": 84},
	{"id": "cand_120", "name": "Rubel 3", "role": "security", "region": "Coast", "asking": 2600, "min_pct": 82, "skill": 91},
]

var services
var economy
var empire
var state: Dictionary = {}

func bind(services_adapter, economy_adapter = null, empire_adapter = null) -> void:
	services = services_adapter
	economy = economy_adapter
	empire = empire_adapter
	load_state()

func _default_state() -> Dictionary:
	return {
		"version": 2,
		"employees": {},     # cand_id -> {name, role, venue_id, salary, morale, hired_day, paid_month_day}
		"venue_rosters": {}, # venue_id -> role_id -> {count, salary_each, morale}
		"last_payroll_day": 0,
		"payroll_due": false,
		"overdue_days": 0,
		"history": [],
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

func get_candidate(cand_id: String) -> Dictionary:
	for c in CANDIDATES:
		if str(c.id) == cand_id:
			return c.duplicate(true)
	return {}

func is_hired(cand_id: String) -> bool:
	return (state.get("employees", {}) as Dictionary).has(cand_id)

func blueprint_for_type(vtype: String) -> Dictionary:
	return (STAFFING_BLUEPRINTS.get(vtype, {}) as Dictionary).duplicate(true)

func blueprint_headcount(vtype: String) -> int:
	var bp: Dictionary = STAFFING_BLUEPRINTS.get(vtype, {})
	var total := 0
	for k in bp.keys():
		total += int(bp[k])
	return total

func named_count() -> int:
	return (state.get("employees", {}) as Dictionary).size()

func bulk_count() -> int:
	var total := 0
	var vr: Dictionary = state.get("venue_rosters", {})
	for vid in vr.keys():
		var roles: Dictionary = vr[vid]
		for r in roles.keys():
			total += maxi(0, int(roles[r].get("count", 0)))
	return total

func hired_count() -> int:
	return named_count() + bulk_count()

func headcount_for_venue(venue_id: String) -> int:
	var total := employees_for_venue(venue_id).size()
	var vr: Dictionary = state.get("venue_rosters", {})
	if vr.has(venue_id):
		var roles: Dictionary = vr[venue_id]
		for r in roles.keys():
			total += maxi(0, int(roles[r].get("count", 0)))
	return total

func employees_for_venue(venue_id: String) -> Array:
	var out: Array = []
	var emps: Dictionary = state.get("employees", {})
	for cid in emps.keys():
		var rec: Dictionary = emps[cid]
		if str(rec.get("venue_id", "")) == venue_id:
			var copy := rec.duplicate(true)
			copy["id"] = cid
			out.append(copy)
	return out

func has_manager(venue_id: String) -> bool:
	for emp in employees_for_venue(venue_id):
		if str(emp.get("role", "")) in ["manager", "general_manager"]:
			return true
	var vr: Dictionary = state.get("venue_rosters", {})
	if vr.has(venue_id):
		var roles: Dictionary = vr[venue_id]
		if int(roles.get("manager", {}).get("count", 0)) > 0 or int(roles.get("general_manager", {}).get("count", 0)) > 0:
			return true
	return false

func venue_efficiency_mult(venue_id: String) -> float:
	var mult := 1.0
	for emp in employees_for_venue(venue_id):
		var role := str(emp.get("role", "staff"))
		var base_eff := float(ROLES.get(role, {}).get("efficiency", 0.015))
		var morale_f := clampf(float(emp.get("morale", 80)) / 100.0, 0.4, 1.1)
		mult += base_eff * morale_f
	var vr: Dictionary = state.get("venue_rosters", {})
	if vr.has(venue_id):
		var roles: Dictionary = vr[venue_id]
		for role in roles.keys():
			var rec: Dictionary = roles[role]
			var cnt := maxi(0, int(rec.get("count", 0)))
			var base_eff := float(ROLES.get(str(role), {}).get("efficiency", 0.015))
			var morale_f := clampf(float(rec.get("morale", 80)) / 100.0, 0.4, 1.1)
			mult += base_eff * float(mini(cnt, 35)) * morale_f
	return minf(3.0, mult)

func negotiate_and_hire(cand_id: String, venue_id: String, offered_salary: int, day: int) -> Dictionary:
	var cand := get_candidate(cand_id)
	if cand.is_empty():
		return {"ok": false, "reason": "candidate_not_found"}
	if is_hired(cand_id):
		return {"ok": false, "reason": "already_hired"}
	if venue_id.is_empty():
		return {"ok": false, "reason": "invalid_venue"}
	if empire != null and not empire.owns(venue_id):
		return {"ok": false, "reason": "venue_not_owned"}
	var asking := int(cand.asking)
	var min_pct := int(cand.min_pct)
	var min_salary := ceili(float(asking) * float(min_pct) / 100.0)
	if offered_salary <= 0:
		return {"ok": false, "reason": "invalid_salary"}
	if offered_salary < min_salary:
		var counter := ceili(float(asking) * float(min_pct + 4) / 100.0)
		return {
			"ok": false,
			"reason": "offer_too_low",
			"counter_salary": mini(asking, counter),
			"min_hint": min_salary,
		}
	var morale := 94 if offered_salary >= asking else (82 if offered_salary >= ceili(float(asking) * 0.92) else 74)
	var emps: Dictionary = state["employees"]
	emps[cand_id] = {
		"name": str(cand.name),
		"role": str(cand.role),
		"venue_id": venue_id,
		"salary": offered_salary,
		"morale": morale,
		"hired_day": maxi(0, day),
		"paid_month_day": maxi(0, day),
	}
	save_state()
	return {"ok": true, "cand_id": cand_id, "name": str(cand.name), "role": str(cand.role), "salary": offered_salary, "morale": morale}

# Hire bulk workers/managers/junior managers for any owned factory, company, dealership, or shop.
func hire_bulk_role(venue_id: String, role_id: String, count: int, offer_pct: int = 90) -> Dictionary:
	if venue_id.is_empty() or not ROLES.has(role_id) or count <= 0:
		return {"ok": false, "reason": "invalid_params"}
	if empire != null and not empire.owns(venue_id):
		return {"ok": false, "reason": "venue_not_owned"}
	if offer_pct < 82:
		return {"ok": false, "reason": "offer_too_low", "min_pct": 82}
	var base_sal := int(ROLES[role_id].base_salary)
	var sal_each := ceili(float(base_sal) * float(clampi(offer_pct, 82, 115)) / 100.0)
	var morale := 94 if offer_pct >= 100 else (84 if offer_pct >= 90 else 76)
	var vr: Dictionary = state["venue_rosters"]
	if not vr.has(venue_id):
		vr[venue_id] = {}
	var roles: Dictionary = vr[venue_id]
	var prev_cnt := int(roles.get(role_id, {}).get("count", 0))
	var prev_sal := int(roles.get(role_id, {}).get("salary_each", sal_each))
	var new_cnt := prev_cnt + count
	var avg_sal := roundi(float(prev_cnt * prev_sal + count * sal_each) / float(maxi(1, new_cnt)))
	roles[role_id] = {"count": new_cnt, "salary_each": avg_sal, "morale": morale}
	save_state()
	return {"ok": true, "venue_id": venue_id, "role": role_id, "added": count, "total_in_role": new_cnt, "salary_each": sal_each}

# Staff an entire factory (44-52), dealership (14-18), restaurant (12), or shop hub (1 Mgr + 5 Staff) in one call!
func hire_blueprint_team(venue_id: String, offer_pct: int = 90) -> Dictionary:
	if empire == null:
		return {"ok": false, "reason": "empire_unavailable"}
	if not empire.owns(venue_id):
		return {"ok": false, "reason": "venue_not_owned"}
	var v: Dictionary = empire.get_venue(venue_id)
	var vtype := str(v.get("type", ""))
	if not STAFFING_BLUEPRINTS.has(vtype):
		return {"ok": false, "reason": "no_blueprint_for_type"}
	if offer_pct < 82:
		return {"ok": false, "reason": "offer_too_low", "min_pct": 82}
	var bp: Dictionary = STAFFING_BLUEPRINTS[vtype]
	var vr: Dictionary = state["venue_rosters"]
	if not vr.has(venue_id):
		vr[venue_id] = {}
	var roles: Dictionary = vr[venue_id]
	var added_total := 0
	var monthly_added := 0
	var morale := 94 if offer_pct >= 100 else (84 if offer_pct >= 90 else 76)
	for role_id in bp.keys():
		var target := int(bp[role_id])
		var have := int(roles.get(role_id, {}).get("count", 0))
		if have >= target:
			continue
		var need := target - have
		var sal_each := ceili(float(ROLES[role_id].base_salary) * float(clampi(offer_pct, 82, 115)) / 100.0)
		roles[role_id] = {"count": target, "salary_each": sal_each, "morale": morale}
		added_total += need
		monthly_added += need * sal_each
	save_state()
	return {
		"ok": true,
		"venue_id": venue_id,
		"venue_type": vtype,
		"added": added_total,
		"venue_headcount": headcount_for_venue(venue_id),
		"monthly_added": monthly_added,
	}

func dismiss_employee(cand_id: String) -> Dictionary:
	var emps: Dictionary = state.get("employees", {})
	if not emps.has(cand_id):
		return {"ok": false, "reason": "not_hired"}
	var nm := str(emps[cand_id].get("name", cand_id))
	emps.erase(cand_id)
	save_state()
	return {"ok": true, "name": nm}

func total_monthly_payroll() -> int:
	var total := 0
	for rec in (state.get("employees", {}) as Dictionary).values():
		total += maxi(0, int(rec.get("salary", 0)))
	var vr: Dictionary = state.get("venue_rosters", {})
	for vid in vr.keys():
		var roles: Dictionary = vr[vid]
		for r in roles.keys():
			var rec: Dictionary = roles[r]
			total += maxi(0, int(rec.get("count", 0))) * maxi(0, int(rec.get("salary_each", 0)))
	return total

func days_until_payroll(current_day: int) -> int:
	var last_p := int(state.get("last_payroll_day", 0))
	return maxi(0, MONTH_DAYS - maxi(0, current_day - last_p))

func _finalize_payroll(method: String, amount: int, staff_paid: int, current_day: int, morale_boost: int) -> void:
	var emps: Dictionary = state["employees"]
	for cid in emps.keys():
		emps[cid]["paid_month_day"] = maxi(0, current_day)
		emps[cid]["morale"] = clampi(int(emps[cid].get("morale", 80)) + morale_boost, 10, 100)
	var vr: Dictionary = state["venue_rosters"]
	for vid in vr.keys():
		var roles: Dictionary = vr[vid]
		for r in roles.keys():
			roles[r]["morale"] = clampi(int(roles[r].get("morale", 80)) + morale_boost, 10, 100)
	state["last_payroll_day"] = maxi(0, current_day)
	state["payroll_due"] = false
	state["overdue_days"] = 0
	var hist: Array = state.get("history", [])
	hist.append({"day": current_day, "method": method, "amount": amount, "staff": staff_paid})
	while hist.size() > 24:
		hist.pop_front()
	state["history"] = hist
	save_state()

# Option 1: Pay salaries in cash directly at the office (+8 personal morale boost).
func pay_payroll_cash(current_day: int, at_office: bool = true) -> Dictionary:
	if not at_office:
		return {"ok": false, "reason": "go_to_office"}
	var staff_n := hired_count()
	if staff_n <= 0:
		return {"ok": false, "reason": "no_staff"}
	var total := total_monthly_payroll()
	if services == null or not services.spend(total):
		return {"ok": false, "reason": "insufficient_wallet", "required": total}
	if economy != null and economy.has_method("log_transaction"):
		economy.log_transaction("payroll_cash", total, "tk")
	_finalize_payroll("office_cash", total, staff_n, current_day, 8)
	return {"ok": true, "method": "office_cash", "amount": total, "staff": staff_n, "morale_bonus": 8}

# Option 2: Pay salaries remotely via mobile banking from the player's bank balance.
func pay_payroll_bank(current_day: int, use_mobile_bank: bool = true) -> Dictionary:
	if not use_mobile_bank:
		return {"ok": false, "reason": "mobile_bank_required"}
	var staff_n := hired_count()
	if staff_n <= 0:
		return {"ok": false, "reason": "no_staff"}
	var total := total_monthly_payroll()
	if economy == null or services == null:
		return {"ok": false, "reason": "bank_unavailable"}
	var bal := int(economy.bank_balance())
	if bal < total:
		return {"ok": false, "reason": "insufficient_bank", "required": total, "bank_balance": bal}
	services.set_flag("jkl_bank", bal - total)
	if economy.has_method("log_transaction"):
		economy.log_transaction("payroll_mobile_bank", total, "tk")
	_finalize_payroll("mobile_bank", total, staff_n, current_day, 4)
	return {"ok": true, "method": "mobile_bank", "amount": total, "staff": staff_n, "morale_bonus": 4}

func advance_day(current_day: int) -> Dictionary:
	var alert := ""
	if hired_count() <= 0:
		return {"due": false, "overdue_days": 0, "alert": ""}
	var elapsed := maxi(0, current_day - int(state.get("last_payroll_day", 0)))
	if elapsed >= MONTH_DAYS:
		state["payroll_due"] = true
		state["overdue_days"] = elapsed - MONTH_DAYS
		if int(state["overdue_days"]) > 0:
			var emps: Dictionary = state["employees"]
			for cid in emps.keys():
				emps[cid]["morale"] = maxi(20, int(emps[cid].get("morale", 80)) - 2)
			var vr: Dictionary = state["venue_rosters"]
			for vid in vr.keys():
				var roles: Dictionary = vr[vid]
				for r in roles.keys():
					roles[r]["morale"] = maxi(20, int(roles[r].get("morale", 80)) - 2)
		alert = "মাসিক বেতন বাকি: TK %d (অফিসে ক্যাশ বা মোবাইল ব্যাংকে পাঠাও)" % total_monthly_payroll()
		save_state()
	elif MONTH_DAYS - elapsed == 3:
		alert = "৩ দিন পর মাসিক বেতনের দিন: TK %d" % total_monthly_payroll()
	return {"due": bool(state.get("payroll_due", false)), "overdue_days": int(state.get("overdue_days", 0)), "alert": alert}

func summary(current_day: int) -> Dictionary:
	return {
		"staff_count": hired_count(),
		"named_count": named_count(),
		"bulk_count": bulk_count(),
		"candidate_pool": CANDIDATES.size(),
		"monthly_payroll": total_monthly_payroll(),
		"days_to_payroll": days_until_payroll(current_day),
		"payroll_due": bool(state.get("payroll_due", false)),
		"overdue_days": int(state.get("overdue_days", 0)),
		"history_count": (state.get("history", []) as Array).size(),
	}
