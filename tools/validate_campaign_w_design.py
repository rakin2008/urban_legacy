"""Authoring integrity only. This does not run any gameplay or mark W complete."""
import json
from pathlib import Path
p=Path(__file__).resolve().parents[1]
d=json.loads((p/"story/planning/campaign_w_design.json").read_text())
old={line.split("|")[0] for line in (p/"story/episodes.txt").read_text().splitlines()}
mission=[m for c in d["chapters"] for m in c["missions"]]
roster={"RAN","ALIF","Tamim","Farabi","Hyper","Arnob","Jarif","Hanif","Sinha","Brishty","Rashmila","Ummamma"}
checks={
 "design_not_gameplay":d["status"]=="design_only_not_playable",
 "six_chapters":len(d["chapters"])==6,
 "54_unique_ids":len(mission)==len({m["id"] for m in mission})==54,
 "54_unique_new_titles":len({m["title_bn"] for m in mission})==54 and not old.intersection(m["title_bn"] for m in mission),
 "all_12_leads":{m["lead"] for m in mission}==roster,
 "support_roster":all(set(m["support"])<=roster for m in mission),
 "four_or_more_objectives":all(len(m["objectives_bn"])>=4 for m in mission),
 "unique_bengali_ending":len({m["ending_bn"] for m in mission})==54,
 "unique_bengali_intro":len({m["intro_bn"] for m in mission})==54,
 "chapter_cinematic_cues":all(len(c["chapter_intro_cues_bn"])==3 and c["chapter_ending_bn"] for c in d["chapters"]),
 "not_old_puzzle_tasks":not any(any(term in s.lower() for term in ("puzzle","quiz","পাজল","কুইজ")) for m in mission for s in m["objectives_bn"]),
 "boat_after_rail":next(m for m in mission if m["id"]=="w06_02")["venue"]=="কক্সবাজার জাহাজ টার্মিনাল" and "আলাদা ship ticket কেনা" in next(m for m in mission if m["id"]=="w06_02")["objectives_bn"],
 "island_return_boat":"আলাদা ফেরার ship ticket" in next(m for m in mission if m["id"]=="w06_08")["objectives_bn"],
}
for name,ok in checks.items():print("PASS" if ok else "FAIL",name)
print("Authored missions:",len(mission),"Ordered objective descriptions:",sum(len(m["objectives_bn"]) for m in mission))
assert all(checks.values())
