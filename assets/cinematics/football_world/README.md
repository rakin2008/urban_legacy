# World Football Anime Clips Drop-In Folder

Registry: `res://story/world_football_anime_clips.json` (**132 plug-and-play slots**)

- `players/` — 3 flagship superstar archetypes × 10 clips (`legend_m10_01..10.ogv`, `legend_n10_01..10.ogv`, `legend_r7_01..10.ogv`) + 24 world star archetypes × 3 clips (`world_p01_01..03.ogv` .. `world_p24_01..03.ogv`).
- `matches/` — 12 International Exhibition Match clips at Gulistan National Stadium (`match_bra_arg.ogv`, `match_por_esp.ogv`, `match_fra_ger.ogv`, `match_eng_ita.ogv`, `match_ban_world.ogv`, etc.).
- `reels/` — 18 short IG/FB-style Football Highlight Reels (goals, defense tackles, keeper saves, skills/dribbles) playable inside the in-game Social Feed with Like, Comment & Share.

Drop `.mp4` files into `handoff/world_football_videos/{players,matches,reels}/` and run:

```bash
bash tools/build_world_football_cinematics.sh
```

No GDScript edits needed — `director.gd` detects `.ogv` clips automatically and falls back silently if a clip is not yet present.
