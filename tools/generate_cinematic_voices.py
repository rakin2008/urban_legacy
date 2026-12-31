#!/usr/bin/env python3
"""
URBAN LEGACY — Full 379-Clip Bengali Story Narration & Neural Voice Generator
Reads extracted ZIP1/ZIP2/ZIP3 catalogs + SRTs + campaign/side-mission metadata,
writes upgraded Bengali story narrations to story/cinematics_narration_bn.json,
and generates neural Bengali .ogg voiceovers into assets/lines/cinematics/<stem>.ogg.
"""
import asyncio
import glob
import json
import os
import re
import subprocess
import sys

import edge_tts

ROOT = "/home/antigravity/urban_legacy"
META_ROOT = os.path.join(ROOT, "handoff/mission_videos/extracted_meta")
OUT_AUDIO = os.path.join(ROOT, "assets/lines/cinematics")
OUT_JSON = os.path.join(ROOT, "story/cinematics_narration_bn.json")

os.makedirs(OUT_AUDIO, exist_ok=True)


def parse_srt_text(path: str) -> str:
    if not path or not os.path.isfile(path):
        return ""
    raw = open(path, encoding="utf-8", errors="ignore").read()
    lines = []
    for ln in raw.splitlines():
        s = ln.strip()
        if not s or s.isdigit() or "-->" in s:
            continue
        lines.append(s)
    return " ".join(lines).strip()


def load_mission_titles():
    titles = {}
    p1 = os.path.join(ROOT, "story/campaign_rvb_runtime.json")
    if os.path.isfile(p1):
        d = json.load(open(p1, encoding="utf-8"))
        for ch in d.get("chapters", []):
            ch_id = ch.get("id", "")
            ch_title = ch.get("title_bn", ch.get("title", ""))
            if ch_id:
                titles[ch_id] = ch_title
            for m in ch.get("missions", []):
                mid = m.get("id", "")
                if mid:
                    titles[mid] = (m.get("title_bn", m.get("title", mid)), ch_title)
    p2 = os.path.join(ROOT, "story/side_missions_map.json")
    if os.path.isfile(p2):
        d2 = json.load(open(p2, encoding="utf-8"))
        sms = d2.get("side_missions", d2.get("missions", [])) if isinstance(d2, dict) else d2
        for sm in sms:
            sid = sm.get("id", "")
            if sid:
                titles["side_" + sid] = (sm.get("title_bn", sm.get("title", sid)), sm.get("venue_name_bn", "ঢাকা শহর"))
    return titles


def pick_voice(stem: str, bucket: str, text: str):
    low = (stem + " " + text).lower()
    # Female character lines
    if any(k in text for k in ["বৃষ্টি", "রাশমিলা", "উমাম্মা", "Brishty", "Rashmila", "Ummamma"]):
        return ("NARRATOR_B", "bn-BD-NabanitaNeural", "+4Hz", "+0%")
    # Boss / Villain lines
    if any(k in text for k in ["ফুয়াদ", "জিহাদ", "মাহফুজ", "আকাশ", "মুনতাসির", "Fuad", "Akash", "Muntasir"]):
        return ("BOSS_VO", "bn-IN-BashkarNeural", "-22Hz", "-10%")
    # Main story / fight / boss -> male dramatic narrator
    if bucket == "rvb" or stem.endswith("_fight") or "boss" in low or "police" in low or "storm" in low:
        return ("NARRATOR_A", "bn-BD-PradeepNeural", "-10Hz", "-3%")
    # Side missions / tasks / sports -> warm female narrator
    return ("NARRATOR_B", "bn-BD-NabanitaNeural", "-2Hz", "+2%")


def build_rich_narration(stem: str, bucket: str, srt_text: str, titles: dict) -> str:
    clean_srt = re.sub(r"\s+", " ", srt_text).strip()
    # Strip speaker prefixes like "RAN:" for smoother spoken narration while keeping meaning
    spoken_srt = re.sub(r"^[A-Za-z0-9_ ]{2,16}:\s*", "", clean_srt)

    if stem == "rvb_opening_intro":
        return "ঢাকার আকাশে নতুন ঝড়ের আভাস! একসময়ের বন্ধুত্ব ভেঙে শুরু হয়েছে রেড বনাম ব্লু-এর লড়াই—র‍্যান আর তার দল কি পারবে শহরকে রক্ষা করতে?"
    if stem == "rvb_mission1_intro":
        return "প্রথম অধ্যায়ের শুরু! পুরান ঢাকা ও মিরপুরের রাস্তায় প্রতিদ্বন্দ্বী গ্যাংয়ের চ্যালেঞ্জ নিতে প্রস্তুত ব্লু টিম।"

    # Main story mission intros / fights / chapter outros
    m_rvb = re.match(r"^(rvb\d+_\d+)_(intro|fight)$", stem)
    if m_rvb:
        mid, phase = m_rvb.group(1), m_rvb.group(2)
        m_title, ch_title = titles.get(mid, (mid, "রেড বনাম ব্লু"))
        if phase == "intro":
            base = f"অধ্যায় {ch_title}—মিশন শুরু: {m_title}।"
            if spoken_srt and len(spoken_srt) >= 12:
                return f"{base} {spoken_srt} ব্লু টিম মাঠে নামছে!"
            return f"{base} সামনে বড় চ্যালেঞ্জ, বন্ধুদের সাথে কৌশল সাজিয়ে এগোতে হবে।"
        else:
            base = f"{m_title}-এর মূল লড়াই শুরু!"
            if spoken_srt and len(spoken_srt) >= 12:
                return f"{base} {spoken_srt} শেষ পর্যন্ত লড়ে জয় ছিনিয়ে নাও!"
            return f"{base} শত্রুদের শিল্ড ভেঙে ব্লু টিমের শক্তি প্রমাণ করো!"

    m_outro = re.match(r"^rvb_ch(\d+)_outro$", stem)
    if m_outro:
        ch_num = int(m_outro.group(1))
        ch_title = titles.get(f"rvb_ch{ch_num:02d}", f"অধ্যায় {ch_num}")
        extra = f" {spoken_srt}" if spoken_srt else ""
        return f"অধ্যায় {ch_num}, {ch_title} সফলভাবে সম্পন্ন হলো!{extra} সামনে অপেক্ষা করছে আরও বড় অভিযান।"

    # Side missions
    m_side = re.match(r"^(side_w\d+_\d+)_(intro|fight)$", stem)
    if m_side:
        sid, phase = m_side.group(1), m_side.group(2)
        s_title, venue = titles.get(sid, (sid, "শহরের এলাকা"))
        if phase == "intro":
            extra = f" {spoken_srt}" if spoken_srt else ""
            return f"সাইড মিশন: {s_title}।{extra} চলো দ্রুত ঘটনাস্থলে পৌঁছে সাহায্য করি।"
        else:
            extra = f" {spoken_srt}" if spoken_srt else ""
            return f"{s_title}-এর চূড়ান্ত ধাপ!{extra} চমৎকার কাজ, এলাকার মানুষ খুশি হয়েছে!"

    # Sports / Clubs / Tasks
    if bucket == "sports":
        extra = f" {spoken_srt}" if spoken_srt else ""
        return f"মাঠে উত্তেজনা তুঙ্গে!{extra} দর্শকদের করতালিতে মুখরিত পুরো স্টেডিয়াম!"

    # Tasks / errands / jobs / events
    if spoken_srt and len(spoken_srt) >= 24:
        return spoken_srt
    if spoken_srt:
        return f"{spoken_srt} ঢাকার ব্যস্ত রাস্তায় নতুন অভিজ্ঞতা ও পুরস্কারের সুযোগ!"
    return "ঢাকার পথে নতুন অভিযান শুরু হলো—কাজটি নিখুঁতভাবে শেষ করে পুরস্কার জিতে নাও!"


async def gen_one(sem, stem, voice, pitch, rate, text):
    ogg_path = os.path.join(OUT_AUDIO, f"{stem}.ogg")
    if os.path.isfile(ogg_path) and os.path.getsize(ogg_path) > 1024:
        return True
    mp3_path = os.path.join(OUT_AUDIO, f"{stem}.tmp.mp3")
    async with sem:
        for attempt in range(3):
            try:
                comm = edge_tts.Communicate(text=text, voice=voice, rate=rate, pitch=pitch)
                await comm.save(mp3_path)
                subprocess.run(
                    ["ffmpeg", "-y", "-i", mp3_path, "-vn", "-c:a", "libvorbis", "-q:a", "3", "-ar", "22050", "-ac", "1", ogg_path],
                    check=True,
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
                if os.path.exists(mp3_path):
                    os.remove(mp3_path)
                return True
            except Exception as e:
                if attempt == 2:
                    print(f"WARN failed {stem}: {e}", file=sys.stderr)
                    if os.path.exists(mp3_path):
                        os.remove(mp3_path)
                    return False
                await asyncio.sleep(1.0 + attempt)
    return False


async def main():
    titles = load_mission_titles()
    # Map stem -> srt path
    srt_map = {}
    for p in glob.glob(os.path.join(META_ROOT, "**", "*.srt"), recursive=True):
        stem = os.path.splitext(os.path.basename(p))[0]
        srt_map[stem] = p

    buckets = [
        ("rvb", os.path.join(ROOT, "assets/cinematics/rvb")),
        ("side", os.path.join(ROOT, "assets/cinematics/side")),
        ("tasks", os.path.join(ROOT, "assets/cinematics/tasks")),
        ("sports", os.path.join(ROOT, "assets/cinematics/sports")),
    ]

    entries = {}
    jobs = []
    for bucket, folder in buckets:
        if not os.path.isdir(folder):
            continue
        for fname in sorted(os.listdir(folder)):
            if not fname.endswith(".ogv"):
                continue
            stem = os.path.splitext(fname)[0]
            srt_txt = parse_srt_text(srt_map.get(stem, ""))
            narration = build_rich_narration(stem, bucket, srt_txt, titles)
            speaker, voice, pitch, rate = pick_voice(stem, bucket, narration)
            entries[stem] = {
                "bucket": bucket,
                "video": f"res://assets/cinematics/{bucket}/{fname}",
                "audio": f"res://assets/lines/cinematics/{stem}.ogg",
                "speaker": speaker,
                "subtitle_bn": narration,
            }
            jobs.append((stem, voice, pitch, rate, narration))

    with open(OUT_JSON, "w", encoding="utf-8") as f:
        json.dump({"schema_version": 1, "total_clips": len(entries), "clips": entries}, f, ensure_ascii=False, indent=2)
    print(f"Wrote {len(entries)} enriched Bengali narrations -> {OUT_JSON}")

    sem = asyncio.Semaphore(12)
    tasks = [gen_one(sem, stem, voice, pitch, rate, text) for stem, voice, pitch, rate, text in jobs]
    results = await asyncio.gather(*tasks)
    ok = sum(1 for r in results if r)
    print(f"Generated neural Bengali OGG voiceovers: {ok}/{len(jobs)} OK")


if __name__ == "__main__":
    asyncio.run(main())
