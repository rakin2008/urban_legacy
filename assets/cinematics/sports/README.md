# Sports & Club Anime Clips Drop-In Folder

Place Godot-ready `.ogv` (Ogg Theora + Vorbis, `960x540`, `24fps`) clips in this folder using the exact slot IDs defined in `res://story/sports_anime_clips.json`:

- **Cricket (Mirpur SBNCS):** `cricket_match_intro.ogv`, `cricket_national_intro.ogv`, `cricket_boundary.ogv`, `cricket_wicket.ogv`, `cricket_match_end.ogv`
- **Football (Gulistan NFS):** `football_match_intro.ogv`, `football_national_intro.ogv`, `football_goal.ogv`, `football_save.ogv`, `football_match_end.ogv`
- **Clubs & National Career:** `club_cricket_join.ogv`, `club_football_join.ogv`, `club_cricket_train.ogv`, `club_football_train.ogv`, `club_cricket_match.ogv`, `club_football_match.ogv`, `national_team_callup.ogv`, `national_match_debut.ogv`

Multiple clips per slot are supported using `_01.ogv`, `_02.ogv`, etc. (e.g., `cricket_boundary_01.ogv`, `cricket_boundary_02.ogv`).

To convert `.mp4` files automatically, put them in `handoff/sports_videos/` and run:

```bash
bash tools/build_sports_cinematics.sh
```

No GDScript changes are required — `scripts/director.gd` detects and plays newly added `.ogv` files automatically!
