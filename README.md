# URBAN LEGACY – E.1.4 open-world civilian NPC checkpoint

Read PHASE_E114.md for actual map coverage, gameplay and test results. Open project.godot using Godot 4.8. Previous reports are historical.

# URBAN LEGACY — E.1.3 3D Recreation and Campus NPC AI checkpoint

Open project.godot with Godot 4.8. Read PHASE_E113.md for current changes, limits and 12 suite verification (311 checks). Earlier reports are historical.

# URBAN LEGACY — E.1.2 Student Life & Recreation checkpoint

See PHASE_E112.md for current changes and verification. Older reports are historical.

# URBAN LEGACY — E.1.1 Student Life checkpoint

Read PHASE_E11.md for current scope, test results and remaining work. E11_PLAN.md is the earlier draft plan, not current implementation.

# URBAN LEGACY — Phase E.1 college and hostel checkpoint

Read PHASE_E1.md for current features, verification and remaining limits. The previous standalone prototype is retained separately in prototypes/e1.

# URBAN LEGACY — Phase D.2 graphics checkpoint

Godot 4.8 source. Read PHASE_D2.md for current changes, verification and outstanding Android/device gate.

# URBAN LEGACY — Phase D visual source checkpoint

Open project.godot in Godot 4.8. Read PHASE_D.md for current visual changes, actual rendering checks and the outstanding Android verification. Older reports below refer to previous milestones.

# URBAN LEGACY — Phase C source checkpoint

Open project.godot in Godot 4.8. Read PHASE_C.md first for the current map changes, results and limitations. Current world is 15 km × 15 km. Phase B report and older README below describe previous milestones; older map dimensions and test counts are historical, not current.

# Urban Legacy 0.10.0 | Godot 4.8 | Android ARM64

See UPDATE10.md for new features, controls and limitations in Bengali. This unsigned export preset needs Godot 4.8 export templates and the Android SDK. The distributed APK was signed separately. Signing credentials are not included.

## Verification

The 16 headless test scenes in tests/results10 have 350 PASS lines plus 54 episode entry checks. The matching scene names are under tests. Run each in a separate temporary XDG_DATA_HOME with godot --headless --fixed-fps 60 tests/city10.tscn -- --test, substituting its name. Omit --test for save10, patch94, patch95, touch96 and patch96. These tests write simulated save files. Never run save10 against a real save. Tests patch96 and patch97 now sample arrival relative to the scheduled arrival time to accommodate intermediate stops. The touch96 run emitted a warning about two objects at shutdown. A verbose isolated rerun did not reproduce it. No Android device, live player save transfer, memory profile or FPS test was available. The real-time simulation checks use direct inputs, programmatic travel and staged objectives. They are not full manual playthroughs. Desktop screenshots come from tests/view10.tscn with scripted positioning and accelerated transitions.

## Earlier releases

# Urban Legacy 0.9.9 | Bangladesh journeys

Android ARM64, Godot 4.8, version code 19. This release extends 0.9.8. The existing Dhaka world, stories and activities remain. Four separate landscape scenes load from Free Roam. They are small original interpretations, with no GPS survey or continuous highways between cities.

## ভ্রমণের গাইড

Free Roam-এ গাড়ি থেকে নেমে বাইরে TRAVEL চাপো। চলতি কেস, কলের কাজ বা রাতের বিপদ থাকলে আগে সেটি শেষ করো। জয়স্টিক দিয়ে হাঁটো, খালি জায়গায় আঙুল টেনে ক্যামেরা ঘোরাও। DHAKA চাপলে শহরে ফিরবে।

- রাঙামাটিতে সেতু পেরিয়ে পরপর আটটি পতাকা ধরো। চট্টগ্রাম ও সিলেটে এগারোটি করে চেকপয়েন্ট। REST দিয়ে থামো। শক্তি ফিরে এলে আবার হাঁটো। RETURN সর্বশেষ চেকপয়েন্টে ফেরায়। প্রথমবার চূড়ায় পৌঁছালে ১৮০ টাকা পাবে।
- সিলেটে TEA লেখা চিহ্ন ধরে তিনটি সারিতে PICK TEA চাপলে ৮৫ টাকা মজুরি। পাতা তোলার অগ্রগতি বর্তমান ভ্রমণের জন্য থাকে।
- কক্সবাজারে হেঁটে গভীর পানিতে নামলে SWIM, SURF ও BOAT আসবে। সার্ফিংয়ে আড়াআড়ি চললে ঢেউ পার হওয়ার পয়েন্ট পাওয়া যায়। তিনটি সফল ঢেউয়ে ৪৫ টাকা।
- প্রবেশপথের বাঁ দিকে ডোরাকাটা ছাউনির দোকানে গিয়ে SHOP চাপো। সমুদ্রপাড়ে চিংড়ি, রূপচাঁদা ও কাঁকড়ার পদ আছে। পাহাড়ে চা, পিঠা আর ভাত পাওয়া যায়।
- WEATHER চাপলে ঝড়, STORM চাপলে বন্যা, FLOOD চাপলে আবার পরিষ্কার আকাশ। পানি ধীরে বাড়ে ও নামে। SHELTER শুকনো জায়গায় নিয়ে যায়। এই আবহাওয়া শুধু ভ্রমণের এলাকাগুলোতে চালু।
- স্থানীয়দের সঙ্গে TALK করলে পরেরবার চিনতে পারে। THREAT এক ধরনের প্রতিক্রিয়ার ইভেন্ট। ভয় পেলে স্থানীয়রা সরে যায়, অভিযোগ করে এবং পরে কথা বলতে চায় না। জরিমানা হয়। প্রতিক্রিয়া সবার জন্য এক নয়।

## Scope and checks

The four scenes share a stall, character rigs, some animations and materials. Residents have limited work, evacuation, conversation and memory states. The threat event is button-driven. There is no gun detection simulation. Surfing, boat travel and flooding use simple game rules. The water is a rising surface, with no fluid simulation. Weather is manually selected. No promise of photorealism, 30 FPS or on-device save migration. Keep your previous installer and back up important saves where possible.

Run tests/tour99.tscn with the --test user argument in Godot. The scripted checks combine injected movement, direct positioning near interactions and UI taps. tests/view99.tscn captures desktop OpenGL views to an existing final99 folder beside the project. Older notes below describe the base version.
# Urban Legacy 0.9.8 | Godot 4.8 | Android ARM64

Open project.godot in Godot 4.8 and let the editor import the assets before running. Android export uses the Android preset and needs matching templates and an Android SDK. It exports unsigned. Use your own signing setup for independent builds. Private keys are excluded.

## খেলার গাইড

- গল্পে ৬টি অধ্যায়। Commerce College, Class 5 to 10, Madhabdi Crew, Family Calls, Private Files এবং RAN and Rashmila। আলিফ ও মুমিন একই চরিত্র। মূল ৫৪টি মিশনের আইডি রাখা হয়েছে। অধ্যায় ও মিশনের শুরুতে ক্যামেরা, সংলাপ আর চরিত্র দিয়ে তৈরি দৃশ্য চলে। SKIP একবারে একটি দৃশ্য এড়ায়।
- Free Roam → CASES থেকে ছয়টি সংযুক্ত কেস খেলো। রাতে বাইরে বিপদে পড়লে সাহায্য চাইতে পারবে।
- City Mall → ENTER → VISIT থেকে পোশাকের রং আর খেলার সরঞ্জাম বাছাই করো। Arcade Gun Shop-এ গেমের কয়েন দিয়ে শুধু টার্গেট খেলার লাইট গান পাওয়া যায়।
- পাঁচটি মেট্রো স্টেশনের যেকোনো একটিতে কাউন্টারে গিয়ে গন্তব্য বেছে ৩০ টাকা দাও। প্ল্যাটফর্মে উঠে ট্রেনে চড়ো।
- ফুটবলে জয়স্টিকের দিক বদলে PASS আর SHOOT ব্যবহার করো। ক্রিকেটে শটের দিক আর টাইমিং দুটোই খেয়াল করো।
- সকালে ৭টা–১০টা, দুপুরে ১২টা–৩টা আর সন্ধ্যা ৬টা–রাত ১০টার মধ্যে বাড়িতে খাবারের সুযোগ আছে।

## Build notes

This package targets the 0.9.5 application ID. Keep the separate 0.9.7 installation if you need its save. No automatic transfer from that app. Back up important progress before changing installations. HISTORY97.md is archived.

The central 4 × 4 km district remains within the existing larger streamed world. Character rigs, faces, clothing variants and urban assets still share geometry and animations. Some original short tasks remain. Camera scenes share staging and are generated live. They are not separately filmed movies. The artwork is still stylized. A full photorealistic rebuild, individual human scans, complete cloth simulation, full traffic simulation and every requested cinematic effect are outside this build. See TEST_RESULTS.md for coverage.
