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

	var econ = g.economy_j
	check(econ != null and econ.ready(), "economy_j bound to services11")

	# Seed predictable balances
	var start_tk: int = g.coins
	var start_lb: int = econ.lb_balance()
	g.services11.earn(50000)
	check(econ.taka_balance() == start_tk + 50000, "TAKA earn updates authoritative wallet")

	# Bank / ATM deposit & withdraw guards
	check(not econ.deposit(500, false), "remote bank deposit rejected")
	check(not econ.deposit(0, true), "zero deposit rejected")
	check(not econ.deposit(-100, true), "negative deposit rejected")
	check(not econ.deposit(999999, true), "over-balance deposit rejected")
	check(econ.deposit(10000, true), "valid bank deposit succeeds")
	check(econ.bank_balance() == 10000, "bank balance matches deposit")
	check(not econ.withdraw(500, false), "remote withdraw rejected")
	check(not econ.withdraw(50000, true), "over-balance withdraw rejected")
	check(econ.withdraw(2500, true), "valid withdraw succeeds")
	check(econ.bank_balance() == 7500, "bank balance matches after withdraw")

	# Legacy Bond (LB) strict separation & duplicate-claim guard
	check(econ.award_lb(30, "test_ch1_complete", "chapter"), "LB award succeeds once")
	check(econ.lb_balance() == start_lb + 30, "LB balance updated separately from TAKA")
	check(econ.has_claimed_lb("test_ch1_complete"), "LB claim recorded")
	check(not econ.award_lb(30, "test_ch1_complete", "chapter"), "duplicate LB claim rejected")
	check(not econ.award_lb(-5, "bad_lb", "chapter"), "negative LB award rejected")
	check(econ.taka_balance() == start_tk + 42500, "LB did not alter TAKA balance")

	# Daily jobs duplicate safety
	var pre_job_tk: int = econ.taka_balance()
	check(not econ.complete_job("delivery", 0, 1, false), "incomplete job rejected")
	check(econ.complete_job("delivery", 0, 1, true), "valid daily job pays TAKA")
	check(econ.taka_balance() == pre_job_tk + 250, "job payout matches catalog")
	check(not econ.complete_job("delivery", 0, 1, true), "duplicate same-day job rejected")
	check(econ.complete_job("delivery", 1, 1, true), "different character can run same-day job")
	check(econ.complete_job("delivery", 0, 2, true), "same character can run job on next day")

	# Valuables / Jewellery / Gold / Diamonds + LB exclusive
	check(not econ.buy_valuable("gold_ring", false), "remote valuable purchase rejected")
	check(econ.buy_valuable("gold_ring", true), "TAKA buys gold ring at shop")
	check(econ.valuable_count("gold_ring") == 1, "gold ring count incremented")
	check(econ.sell_valuable("gold_ring", true), "gold ring resale pays TAKA")
	check(econ.valuable_count("gold_ring") == 0, "gold ring count decremented")
	check(econ.buy_valuable("legacy_emblem", true), "LB buys exclusive Legacy Crest")
	check(econ.lb_balance() == start_lb + 5, "LB spent properly on exclusive item")
	check(not econ.buy_valuable("legacy_emblem", true), "insufficient LB blocks repeat buy")
	check(not econ.sell_valuable("legacy_emblem", true), "LB exclusive crest is non-resellable")

	# Denomination breakdown
	var bd: Dictionary = econ.denomination_breakdown(1873)
	check(bd.get(1000, 0) == 1 and bd.get(500, 0) == 1 and bd.get(200, 0) == 1 and bd.get(100, 0) == 1 and bd.get(50, 0) == 1 and bd.get(20, 0) == 1 and bd.get(2, 0) == 1 and bd.get(1, 0) == 1, "fictional TAKA denomination breakdown accurate")

	# History ledger capped at 50
	for i in 60:
		econ.log_transaction("cap_test", 1, "tk")
	check(econ.history().size() == 50, "transaction ledger capped at 50 entries")

	# Real save to disk & reload verification (run without --test)
	g.save()
	var cfg := ConfigFile.new()
	check(cfg.load(g.STORE) == OK, "save file readable on disk")
	var saved_inv: Dictionary = cfg.get_value("game", "inventory9", {})
	check(int(saved_inv.get("ul10_jkl_bank", -1)) == 7500, "bank balance persisted on disk")
	check(int(saved_inv.get("ul10_econ_j_lb", -1)) == start_lb + 5, "LB balance persisted on disk")
	check(saved_inv.get("ul10_econ_j_lb_claims", {}).has("test_ch1_complete"), "LB claims persisted on disk")
	check(saved_inv.get("ul10_jkl_bank_history", []) is Array and saved_inv.get("ul10_jkl_bank_history", []).size() == 50, "transaction history array persisted on disk")

	print("ECONOMY_J failures=", fails)
	g.sound.finish_audio()
	get_tree().quit(fails)
