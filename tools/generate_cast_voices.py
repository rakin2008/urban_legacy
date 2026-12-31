#!/usr/bin/env python3
"""
URBAN LEGACY — Studio Neural Bengali Voice Pack Generator (29 Characters)
Generates DISTINCT, natural-sounding Bengali neural .ogg voice lines for:
  - 9 Blue Team boys (CORE_RAN..CORE_SINHA) using male neural voices
  - 3 Blue Team girls (CORE_BRISHTY, CORE_RASHMILA, CORE_UMMAMMA) using female neural voices
  - 17 Villain / Gang / Boss / Ally characters (ULC_01..ULC_17) with distinct boss/rival prosody

Requirements (run on any machine with internet + ffmpeg):
  pip install edge-tts
  # Ensure ffmpeg with libvorbis or libopus is installed

Usage:
  python3 tools/generate_cast_voices.py

Output:
  assets/lines/cast/<CHAR_ID>/intro.ogg
  (Automatically detected and played by scripts/sfx.gd -> say_cast() / say()!)
"""
import asyncio
import json
import os
import subprocess
import sys

try:
    import edge_tts
except ImportError:
    print("ERROR: edge-tts not installed. Run: pip install edge-tts")
    sys.exit(1)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "lines", "cast")

CAST = [
    # 9 Blue Boys
    ("CORE_RAN",      "bn-BD-PradeepNeural",  "+0Hz",  "+4%",  "আমি র‍্যান। বন্ধুদের পাশে থাকব, অন্যায়ের বিরুদ্ধে লড়ব!"),
    ("CORE_ALIF",     "bn-IN-BashkarNeural",  "-18Hz", "-10%", "আমি আলিফ। মাথা ঠান্ডা রাখো, কৌশলে এগোব।"),
    ("CORE_TAMIM",    "bn-BD-PradeepNeural",  "-10Hz", "-7%",  "আমি তামিম। যেকোনো দরকারে ভাইয়ের মতো পাশে আছি।"),
    ("CORE_FARABI",   "bn-BD-PradeepNeural",  "+6Hz",  "+8%",  "আমি ফারাবি! বিপদ যেখানেই হোক, আমি আগে পৌঁছাব।"),
    ("CORE_HYPER",    "bn-BD-PradeepNeural",  "+20Hz", "+16%", "ইয়ো! আমি হাইপার সোহান! ক্যামেরা অন করো, শুরু হোক ধামাকা!"),
    ("CORE_ARNOB",    "bn-IN-BashkarNeural",  "-4Hz",  "-2%",  "আমি অর্ণব। শান্ত আছি মানে দুর্বল না, খেপালে কিন্তু বিপদ।"),
    ("CORE_JARIF",    "bn-IN-BashkarNeural",  "-22Hz", "-8%",  "আমি জারিফ। বাইক, গাড়ি বা গ্যারেজ—কোনো কিছু নষ্ট থাকলে বলো।"),
    ("CORE_HANIF",    "bn-BD-PradeepNeural",  "-8Hz",  "+2%",  "আমি হানিফ। মাঠে নামলে সব চিন্তা ভুলে যাই!"),
    ("CORE_SINHA",    "bn-IN-BashkarNeural",  "-12Hz", "-12%", "আমি সিনহা। আস্তে ধীরে চলি, সব খবর রাখি।"),
    # 3 Blue Girls (Female Bengali Neural Voices!)
    ("CORE_BRISHTY",  "bn-BD-NabanitaNeural", "+0Hz",  "-6%",  "আমি বৃষ্টি। কঠিন পরিস্থিতিতেও আমরা শান্ত থেকে জিতব।"),
    ("CORE_RASHMILA", "bn-IN-TanishaaNeural", "+6Hz",  "-1%",  "আমি রাশমিলা। শহরের মানুষ নিরাপদ থাকলেই আমাদের আসল জয়।"),
    ("CORE_UMMAMMA",  "bn-BD-NabanitaNeural", "+18Hz", "+8%",  "আমি উমাম্মা! সব তথ্য আর নথি আমি রেডি রেখেছি।"),
    # 17 Villain Pack / Gang / Boss / Ally Characters
    ("ULC_01", "bn-IN-BashkarNeural", "-30Hz", "-16%", "পুরান ঢাকার এই এলাকা কার কথায় চলে, আজ তা বুঝে নে!"),
    ("ULC_02", "bn-BD-PradeepNeural", "-20Hz", "+2%",  "হাইওয়েতে আমার রাইডারদের টপকে যাওয়া এত সহজ না!"),
    ("ULC_03", "bn-BD-PradeepNeural", "+4Hz",  "+18%", "গতি আর রাস্তার দখল—দুটোই নর্থলাইনের!"),
    ("ULC_04", "bn-IN-BashkarNeural", "-24Hz", "-5%",  "বসের আদেশ মানেই শেষ কথা!"),
    ("ULC_05", "bn-IN-BashkarNeural", "-26Hz", "-10%", "মাঠের বাইরেও খেলা চলে—দেখি কতদূর টিকিস!"),
    ("ULC_06", "bn-BD-PradeepNeural", "-6Hz",  "+9%",  "মাঠে নামলে বোঝা যাবে আসল স্ট্রাইকার কে!"),
    ("ULC_07", "bn-IN-BashkarNeural", "-16Hz", "-6%",  "আমার গ্যারেজের ইঞ্জিনের গর্জন থামাতে পারবি না।"),
    ("ULC_08", "bn-IN-BashkarNeural", "-34Hz", "-18%", "এই শহরের আসল নিয়ন্ত্রণ কার হাতে, এখন দেখ!"),
    ("ULC_09", "bn-IN-BashkarNeural", "-28Hz", "-20%", "বন্ধুত্ব দুর্বলদের গল্প। ক্ষমতা ছাড়া কিছুই টিকে না।"),
    ("ULC_10", "bn-BD-PradeepNeural", "-2Hz",  "+12%", "স্টিয়ারিং ধরলেই রাস্তা আমার হয়ে যায়।"),
    ("ULC_11", "bn-BD-PradeepNeural", "+8Hz",  "+4%",  "ক্লাবের সব হিসাব আর চুক্তি আমার হাত দিয়েই যায়।"),
    ("ULC_12", "bn-BD-PradeepNeural", "+12Hz", "+5%",  "আমি রুমমেট! কোনো খবর পেলেই তোকে জানাব।"),
    ("ULC_13", "bn-BD-PradeepNeural", "+7Hz",  "+11%", "ক্যাম্পাসের সেরা টিম কার, আজ ফয়সালা হবে!"),
    ("ULC_14", "bn-IN-BashkarNeural", "-20Hz", "-11%", "এই গ্রামের প্রতিটি বাঁক আমি চোখ বন্ধ করে চিনি।"),
    ("ULC_15", "bn-IN-BashkarNeural", "-12Hz", "-9%",  "কথায় কাজ হলে সংঘাতের দরকার পড়ে না।"),
    ("ULC_16", "bn-IN-BashkarNeural", "-15Hz", "-13%", "চুপচাপ থাকো—আমি ভেতর থেকে সব প্রমাণ জোগাড় করছি।"),
    ("ULC_17", "bn-BD-PradeepNeural", "+22Hz", "+14%", "ভাই, আমি আর ওদের পাশে নাই—শেষ পর্যন্ত ব্লু টিমের সাথে আছি!"),
]

def load_custom_intros():
    p = os.path.join(ROOT, "story", "rvb_cast_profiles.json")
    if not os.path.isfile(p):
        return {}
    data = json.load(open(p, encoding="utf-8"))
    out = {}
    for ch in data.get("characters", []):
        cid = ch.get("id", "")
        intro = ch.get("intro_bn", "").strip()
        if cid and intro:
            out[cid] = intro
    return out

async def gen_one(cid, voice, pitch, rate, text):
    folder = os.path.join(OUT_DIR, cid)
    os.makedirs(folder, exist_ok=True)
    mp3_path = os.path.join(folder, "intro.mp3")
    ogg_path = os.path.join(folder, "intro.ogg")
    comm = edge_tts.Communicate(text=text, voice=voice, rate=rate, pitch=pitch)
    await comm.save(mp3_path)
    subprocess.run(
        ["ffmpeg", "-y", "-i", mp3_path, "-vn", "-c:a", "libvorbis", "-q:a", "4", "-ar", "22050", "-ac", "1", ogg_path],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    os.remove(mp3_path)
    print(f"OK {cid} ({voice} pitch={pitch} rate={rate}) -> {ogg_path}")

NARRATORS = [
    ("NARRATOR_A", "bn-BD-PradeepNeural",  "-12Hz", "-7%", "শহরের বাতাসে নতুন গল্পের সূচনা—রেড বনাম ব্লু!"),
    ("NARRATOR_B", "bn-BD-NabanitaNeural", "-4Hz",  "+0%", "চলুন দেখে নেওয়া যাক শহরের এই সুন্দর মুহূর্তটি!"),
]

NPC_ARCHETYPES = [
    ("npc_shop_m",       "bn-IN-BashkarNeural",  "-22Hz", "+6%",  "আসুন ভাই, কী লাগবে বলুন—সব ভালো মাল আছে!"),
    ("npc_shop_f",       "bn-IN-TanishaaNeural", "+4Hz",  "+4%",  "স্বাগতম! দেখে নিন, আপনার পছন্দের জিনিস পাবেন।"),
    ("npc_factory_boss", "bn-IN-BashkarNeural",  "-26Hz", "-4%",  "আজকের প্রোডাকশন ঠিক সময়েই শিপমেন্টে যাবে!"),
    ("npc_worker_m",     "bn-BD-PradeepNeural",  "-3Hz",  "+7%",  "কাজ ভালোই চলছে ভাই, একটু পর টিফিন।"),
    ("npc_worker_f",     "bn-BD-NabanitaNeural", "+10Hz", "+2%",  "সব সেলাই একদম ঠিকমতো হচ্ছে।"),
    ("npc_vendor",       "bn-BD-PradeepNeural",  "+14Hz", "+15%", "টাটকা জিনিস নিয়ে যান ভাই, দাম একদম কম!"),
    ("npc_commuter_m",   "bn-IN-BashkarNeural",  "-9Hz",  "-3%",  "এই এলাকায় সারাদিনই বেশ জমজমাট থাকে।"),
    ("npc_commuter_f",   "bn-IN-TanishaaNeural", "+5Hz",  "-4%",  "এখানে হাঁটতে আর বন্ধুদের সাথে আড্ডা দিতে ভালো লাগে।"),
]

async def gen_to(folder, fname, voice, pitch, rate, text):
    os.makedirs(folder, exist_ok=True)
    mp3_path = os.path.join(folder, f"{fname}.mp3")
    ogg_path = os.path.join(folder, f"{fname}.ogg")
    comm = edge_tts.Communicate(text=text, voice=voice, rate=rate, pitch=pitch)
    await comm.save(mp3_path)
    subprocess.run(
        ["ffmpeg", "-y", "-i", mp3_path, "-vn", "-c:a", "libvorbis", "-q:a", "4", "-ar", "22050", "-ac", "1", ogg_path],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    os.remove(mp3_path)
    print(f"OK {ogg_path}")

async def main():
    intros = load_custom_intros()
    for cid, voice, pitch, rate, fallback_text in CAST:
        text = intros.get(cid, fallback_text)
        await gen_one(cid, voice, pitch, rate, text)
    narr_dir = os.path.join(ROOT, "assets", "lines", "narrators")
    for nid, voice, pitch, rate, text in NARRATORS:
        await gen_to(narr_dir, nid, voice, pitch, rate, text)
    npc_dir = os.path.join(ROOT, "assets", "lines", "npc")
    for nid, voice, pitch, rate, text in NPC_ARCHETYPES:
        await gen_to(npc_dir, nid, voice, pitch, rate, text)
    print(f"\nDONE! Generated {len(CAST)} cast + {len(NARRATORS)} narrators + {len(NPC_ARCHETYPES)} NPC neural Bengali .ogg packs.")

if __name__ == "__main__":
    asyncio.run(main())
