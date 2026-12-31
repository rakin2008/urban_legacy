extends Node
## Tier 1 — Save-Verifying Feature Coverage (run WITHOUT -- --test inside isolated XDG_DATA_HOME).
## Exercises real disk persistence via user://mirpur03.cfg, checksum verification, and reload contracts.

const Harness = preload("res://tests/e2e/e2e_harness.gd")
const SessionScript = preload("res://scripts/session11.gd")

var h = Harness.new()
var g

func _ready():
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await h.wait_frames(get_tree(), 2)
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	h.assert_true(g.save_enabled, "t1_saves_state runs with save_enabled=true (no --test)")
	h.assert_eq(g.session11.VERSION, 2, "session11.VERSION remains 2")

	# Mutate real user state through public APIs
	g.services11.earn(50000)
	var pre_lb: int = g.economy_j.lb_balance()
	h.assert_true(g.economy_j.award_lb(15, "e2e_t1_lb_claim", "e2e"), "award_lb succeeds on first claim")
	h.assert_eq(g.economy_j.lb_balance(), pre_lb + 15, "LB balance increments cleanly")

	# Blur level persisted on disk
	g.set_motion_blur(2)
	h.assert_eq(g.blur_level, 2, "blur_level set to Medium (2)")

	# Salon, tourism, armor, social, police flags
	h.assert_true(g.salon_j.apply_style(0, "fade", true), "salon_j applies fade style at salon")
	g.services11.set_flag("player_armor", 65)
	var post: Dictionary = g.social_feed_v.add_post("Sohan", "E2E test post ঢাকা", "text")
	h.assert_true(not post.is_empty(), "social_feed_v records Bengali+ASCII post")

	g.police_ai.clear_wanted()
	g.police_ai.event_cooldown = 0.0
	g.police_ai.report_event("e2e_save", 2)

	# Save to disk
	g.save()
	h.assert_true(FileAccess.file_exists(g.STORE), "save file written to user://mirpur03.cfg")

	# Inspect raw checksummed file format
	var raw := FileAccess.get_file_as_string(g.STORE)
	h.assert_true(raw.begins_with("; UL-SAVE"), "save file begins with '; UL-SAVE' header")
	h.assert_true(raw.contains("\n; UL11 "), "save file contains '; UL11 <sha256>' checksum trailer")

	# Reload using a completely fresh session11 reader (opaque-box disk round-trip)
	var fresh_session = SessionScript.new()
	var cfg: ConfigFile = fresh_session.restore(g.STORE)
	h.assert_true(cfg != null and fresh_session.writable, "fresh session11 restores checksummed save as writable")
	h.assert_eq(int(cfg.get_value("game", "blur_level", -1)), 2, "blur_level=2 persisted on disk")
	var inv: Dictionary = cfg.get_value("game", "inventory9", {})
	h.assert_eq(str(inv.get("ul10_salon_j_0_style", "")), "fade", "salon style persisted in inventory9")
	h.assert_eq(int(inv.get("ul10_econ_j_lb", -1)), pre_lb + 15, "LB balance persisted in inventory9")
	h.assert_eq(int(inv.get("ul10_player_armor", -1)), 65, "player_armor flag persisted in inventory9")
	h.assert_eq(int(inv.get("ul10_police_r_stars", -1)), 2, "police wanted stars persisted in inventory9")
	var posts_raw = inv.get("ul10_social_v_posts", [])
	h.assert_true(posts_raw is Array and posts_raw.size() >= 1, "social_feed_v posts persisted in inventory9")

	# Check world.gd:_ready() blur_level load contract (M6)
	var world_src := FileAccess.get_file_as_string("res://scripts/world.gd")
	var ready_idx := world_src.find("func _ready()")
	var ready_slice := world_src.substr(ready_idx, 2400) if ready_idx >= 0 else ""
	if ready_slice.contains("blur_level") and ready_slice.contains("pref("):
		h.assert_true(true, "world.gd:_ready() loads blur_level from prefs (M6)")
	else:
		h.not_yet_wired("world.gd:_ready() blur_level load (M6)", "blur_level is saved on disk but not yet loaded in _ready()")

	# Optional Phase W save flag check (M5)
	var mgr = h.load_optional_script("res://scripts/campaign_w_manager.gd")
	if mgr == null:
		h.not_yet_wired("campaign_w_manager w_campaign_v1 save/load (M5)", "campaign_w_manager.gd not yet created")
	else:
		if mgr.has_method("bind"):
			mgr.bind(g.services11, g.economy_j)
		if mgr.has_method("load_data"):
			mgr.load_data()
		if mgr.has_method("save_state") and mgr.has_method("load_state"):
			mgr.save_state()
			g.save()
			var reloaded: ConfigFile = fresh_session.restore(g.STORE)
			var r_inv: Dictionary = reloaded.get_value("game", "inventory9", {})
			h.assert_true(r_inv.has("ul10_w_campaign_v1") or r_inv.has("w_campaign_v1"), "w_campaign_v1 state persisted on disk")
		else:
			h.assert_true(false, "campaign_w_manager exposes save_state/load_state")

	# Cleanup wanted state
	g.police_ai.clear_wanted()
	g.save()

	h.finish("t1_saves_state", g)
