# Urban Legacy • Phase B • 29 December 2026

Godot 4.8 headless • 15 suites • 332 checks. Clean import and separate HOME for each test. Fixed ticks do not measure frame rate. No APK or device performance claim. Project keeps baseline version 0.10.0 for comparison. Development milestone B is recorded here. Earlier documents inside the project describe historical builds.

## Decisions and boundaries

- All current gameplay wallet debits, capped penalties, earnings and inventory writes now go through services11. Existing reads remain compatible. World flags use ul10_ keys and region NPC history keeps trip99_ keys. Change events increment the revision and refresh the HUD. StoryManager and CharacterProfiles still load on startup.
- All twelve IDs have independent fruit and snack counts. Legacy consumables migrate once to the saved free-roam selection, default RAN. Clothing stays keyed by actor. Cash, bat, ball, progression, property, vehicles and transit tickets remain shared. Separate item records also support additional items. Existing free-roam picker remains RAN and ALIF. Expanded character UI and abilities belong to F.
- Schema 2 writes mirpur03.cfg.writing, verifies the checksum, stages .tmp and rotates the last readable primary through .next to .bak. Restore order is primary, temporary, backup, then .next. Unknown future schemas and an unreadable sole primary block writes. Keep backup copies before downgrading. Older builds cannot maintain these checks. Validation covers tested malformed records and types, not arbitrary corruption in legacy content.
- Both HUD and gameplay save with the same path. The historical persist test now follows chapter9, phase9, cleared9 and the actual chapter order. Three tests allow audio shutdown time before exit. Prior runs showed WAV playback warnings at exit.
- Tests exercise gameplay logic, not Android installation, rendered graphics or device audio. The original local railway, story and sports content stay in place at this milestone. Phase C not started.

## Results

| Scene under tests/ | Checks |
|---|---:|
| boundary11 | 22 |
| cast95 | 70 |
| chapter98 | 16 |
| city10 | 9 |
| field10 | 14 |
| major09 | 25 |
| mirpur98 | 41 |
| patch94 | 18 |
| patch97 | 28 |
| persist | 2 |
| ride94 | 11 |
| save10 | 7 |
| session11 | 23 |
| touch96 | 8 |
| tour99 | 38 |

Run godot --headless --import once inside a clean copy. For each scene use a fresh temporary HOME with XDG_DATA_HOME, XDG_CONFIG_HOME and XDG_CACHE_HOME unset. Never run persistence tests on a live player profile. Example for Linux in a disposable directory

```sh
env -u XDG_DATA_HOME -u XDG_CONFIG_HOME -u XDG_CACHE_HOME HOME="$(mktemp -d)" godot --headless --fixed-fps 60 res://tests/boundary11.tscn -- --isolated
```

The archive includes raw test logs in evidence/B. The two persist checks are objective resume and episode advance.
