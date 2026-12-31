extends Node
## Tier 2 — Save Corruption & Checksum Tamper Verification (run WITHOUT -- --test in isolated XDG_DATA_HOME).
## Validates SHA-256 tamper rejection, garbage input handling, .bak fallback, negative wallet rejection,
## future schema read-only protection, and atomic save integrity.

const Harness = preload("res://tests/e2e/e2e_harness.gd")
const SessionScript = preload("res://scripts/session11.gd")

var h = Harness.new()

func _ready():
	var base := "user://e2e_corrupt_test.cfg"
	_cleanup(base)

	# 1. Valid atomic commit produces readable signed file
	var s1 = SessionScript.new()
	var cfg1 := s1.restore(base)
	cfg1.set_value("game", "wallet", 1234)
	cfg1.set_value("game", "blur_level", 2)
	h.assert_true(s1.commit(cfg1), "atomic commit creates valid signed save")
	h.assert_true(s1.read_file(base) != null, "signed save passes read_file()")

	# 2. Tamper wallet without updating SHA-256 checksum -> rejected
	var tampered := FileAccess.get_file_as_string(base).replace("wallet=1234", "wallet=999999")
	var w := FileAccess.open(base, FileAccess.WRITE)
	w.store_string(tampered)
	w.close()
	var s_check = SessionScript.new()
	h.assert_true(s_check.read_file(base) == null, "tampered checksummed save rejected by read_file()")

	# 3. Primary corrupt + valid .bak exists -> restore falls back to .bak!
	var s2 = SessionScript.new()
	_cleanup(base)
	var c_init := s2.restore(base)
	c_init.set_value("game", "wallet", 555)
	h.assert_true(s2.commit(c_init), "write initial save v1")
	c_init.set_value("game", "wallet", 777)
	h.assert_true(s2.commit(c_init), "second commit rotates v1 into .bak")
	h.assert_true(FileAccess.file_exists(base + ".bak"), ".bak backup created on overwrite")
	# Corrupt primary file with garbage
	var g_file := FileAccess.open(base, FileAccess.WRITE)
	g_file.store_string("NOT_A_VALID_CONFIG_%%%$$$###")
	g_file.close()
	var s_fb = SessionScript.new()
	var recovered: ConfigFile = s_fb.restore(base)
	h.assert_eq(int(recovered.get_value("game", "wallet", -1)), 555, "corrupt primary falls back to valid .bak (wallet=555)")

	# 4. Both primary and .bak corrupt -> safe read-only fallback (refuses to overwrite)
	var b_file := FileAccess.open(base + ".bak", FileAccess.WRITE)
	b_file.store_string("ALSO_CORRUPT_GARBAGE")
	b_file.close()
	var s_ro = SessionScript.new()
	var ro_cfg: ConfigFile = s_ro.restore(base)
	h.assert_true(ro_cfg != null, "double-corrupt save returns safe empty ConfigFile")
	h.assert_true(not s_ro.writable, "double-corrupt save sets writable=false to prevent data loss")
	h.assert_true(not s_ro.commit(ro_cfg), "read-only session refuses to commit over corrupt files")

	# 5. Negative wallet inside signed save -> rejected
	_cleanup(base)
	var s_neg = SessionScript.new()
	var c_neg := s_neg.restore(base)
	c_neg.set_value("game", "wallet", -500)
	h.assert_true(not s_neg.commit(c_neg), "commit rejects negative wallet self-check")

	# 6. Future schema version (> VERSION) -> read-only protection
	_cleanup(base)
	var fut_cfg := ConfigFile.new()
	fut_cfg.set_value("session", "version", 99)
	fut_cfg.set_value("game", "wallet", 100)
	var fut_raw := "; UL-SAVE\n" + fut_cfg.encode_to_text()
	var f_writer := FileAccess.open(base, FileAccess.WRITE)
	f_writer.store_string(fut_raw + "\n; UL11 " + fut_raw.sha256_text() + "\n")
	f_writer.close()
	var s_fut = SessionScript.new()
	s_fut.restore(base)
	h.assert_true(not s_fut.writable, "future schema version=99 marks session read-only")

	_cleanup(base)
	h.finish("t2_save_corruption")
	get_tree().quit(1 if h.fail_count > 0 else (2 if h.skip_count > 0 else 0))

func _cleanup(base: String):
	for suffix in ["", ".bak", ".tmp", ".next", ".writing"]:
		var p: String = base + str(suffix)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
