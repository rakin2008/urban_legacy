extends Node
var g
var fails := 0

func check(cond: bool, label: String):
	if cond:
		print("PASS ", label)
	else:
		fails += 1
		print("FAIL ", label)

func _ready():
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	# --- Phase K: Adjustable Motion Blur ---
	check(g.BLUR_NAMES == ["Off", "Low", "Medium", "High"], "motion blur labels Off/Low/Medium/High")
	g.set_motion_blur(0)
	check(g.blur_level == 0 and g.blur_shift == Vector2.ZERO and not g.blur_rect.visible, "blur Off clears shift and hides rect")
	g.set_motion_blur(99)
	check(g.blur_level == 3, "blur level clamped to High (3)")
	g.set_motion_blur(-5)
	check(g.blur_level == 0, "blur level clamped to Off (0)")
	g.set_motion_blur(2)
	check(g.blur_level == 2, "blur level set to Medium (2)")

	# Disk persistence check
	g.save()
	var cfg := ConfigFile.new()
	check(cfg.load(g.STORE) == OK and int(cfg.get_value("game", "blur_level", -1)) == 2, "blur_level persisted on disk")

	# --- Phase J.2: Fictional Currency Artwork & UI Commands ---
	for fname in ["ul_note_100.svg", "ul_note_500.svg", "ul_note_1000.svg", "ul_legacy_bond.svg"]:
		var fpath: String = "res://assets/currency/" + str(fname)
		check(FileAccess.file_exists(fpath), "currency artwork exists: " + str(fname))
		var tex = load(fpath)
		check(tex is Texture2D, "currency SVG loads as Texture2D: " + str(fname))

	# --- Phase K: Settings HUD Motion Blur toggle ---
	g.set_motion_blur(0)
	g.hud.command("blur")
	check(g.blur_level == 1, "HUD blur toggle 0->1 (Low)")
	g.hud.command("blur")
	check(g.blur_level == 2, "HUD blur toggle 1->2 (Medium)")
	g.hud.command("blur")
	check(g.blur_level == 3, "HUD blur toggle 2->3 (High)")
	g.hud.command("blur")
	check(g.blur_level == 0, "HUD blur toggle 3->0 (Off)")

	g.services11.earn(10000)
	g.economy_j.award_lb(25, "ui_test_crest", "achievement")
	g.plus.open("bank")
	check(g.plus.page == "bank", "city10 opens bank page")
	var pre_bank: int = g.economy_j.bank_balance()
	g.plus.command("u_dep500")
	check(g.economy_j.bank_balance() == pre_bank + 500, "UI u_dep500 deposits TK 500")
	g.plus.command("u_wit500")
	check(g.economy_j.bank_balance() == pre_bank, "UI u_wit500 withdraws TK 500")

	g.plus.open("jewellery")
	check(g.plus.page == "jewellery", "city10 opens jewellery page")
	g.plus.command("u_buy_gold_ring")
	check(g.economy_j.valuable_count("gold_ring") == 1, "UI u_buy_gold_ring buys ring")
	g.plus.command("u_sell_gold_ring")
	check(g.economy_j.valuable_count("gold_ring") == 0, "UI u_sell_gold_ring sells ring")
	g.plus.command("u_buy_legacy_emblem")
	check(g.economy_j.valuable_count("legacy_emblem") == 1, "UI u_buy_legacy_emblem buys crest with LB")

	g.plus.open("notes")
	check(g.plus.page == "notes", "city10 opens wallet notes page")

	print("MOTION_BLUR_K_J2 failures=", fails)
	g.sound.finish_audio()
	get_tree().quit(fails)
