extends RefCounted
## Deterministic 2D Bridson Poisson-Disc sampler for organic world scattering.
## Guarantees minimum separation >= min_dist with zero rigid grid alignment.
## Used by terrain11.gd and land99.gd for trees, boulders, reeds, and grass tufts.

static func sample_rect(rect: Rect2, min_dist: float, seed_val: int, max_points: int = 48, k_attempts: int = 12) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if rect.size.x <= 0.01 or rect.size.y <= 0.01 or min_dist <= 0.05 or max_points <= 0:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cell_size: float = maxf(0.05, min_dist / sqrt(2.0))
	var cols: int = maxi(1, ceili(rect.size.x / cell_size))
	var rows: int = maxi(1, ceili(rect.size.y / cell_size))
	var grid: Array[int] = []
	grid.resize(cols * rows)
	grid.fill(-1)

	var active: Array[int] = []
	var first := Vector2(
		rect.position.x + rng.randf() * rect.size.x,
		rect.position.y + rng.randf() * rect.size.y
	)
	var first_idx := out.size()
	out.append(first)
	active.append(first_idx)
	var fc := clampi(int((first.x - rect.position.x) / cell_size), 0, cols - 1)
	var fr := clampi(int((first.y - rect.position.y) / cell_size), 0, rows - 1)
	grid[fr * cols + fc] = first_idx

	var min_d2: float = min_dist * min_dist
	while not active.is_empty() and out.size() < max_points:
		var pick_pos := rng.randi_range(0, active.size() - 1)
		var base_pt: Vector2 = out[active[pick_pos]]
		var found := false
		for _a in k_attempts:
			var angle := rng.randf() * TAU
			var rad := rng.randf_range(min_dist, min_dist * 2.0)
			var cand := base_pt + Vector2(cos(angle), sin(angle)) * rad
			if not rect.has_point(cand):
				continue
			var cc := int((cand.x - rect.position.x) / cell_size)
			var cr := int((cand.y - rect.position.y) / cell_size)
			if cc < 0 or cc >= cols or cr < 0 or cr >= rows:
				continue
			var ok := true
			var c0 := maxi(0, cc - 2)
			var c1 := mini(cols - 1, cc + 2)
			var r0 := maxi(0, cr - 2)
			var r1 := mini(rows - 1, cr + 2)
			for rr in range(r0, r1 + 1):
				var row_off := rr * cols
				for ccc in range(c0, c1 + 1):
					var n_idx := grid[row_off + ccc]
					if n_idx >= 0 and cand.distance_squared_to(out[n_idx]) < min_d2:
						ok = false
						break
				if not ok:
					break
			if ok:
				var idx := out.size()
				out.append(cand)
				active.append(idx)
				grid[cr * cols + cc] = idx
				found = true
				break
		if not found:
			active.remove_at(pick_pos)
	return out

static func sample_annulus(center: Vector2, r_min: float, r_max: float, min_dist: float, seed_val: int, max_points: int = 36) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var lo := maxf(0.0, r_min)
	var hi := maxf(lo + 0.1, r_max)
	if min_dist <= 0.05 or max_points <= 0:
		return out
	var box := Rect2(center - Vector2(hi, hi), Vector2(hi * 2.0, hi * 2.0))
	var raw := sample_rect(box, min_dist, seed_val, max_points * 3, 14)
	var lo2 := lo * lo
	var hi2 := hi * hi
	for pt in raw:
		var d2 := pt.distance_squared_to(center)
		if d2 >= lo2 and d2 <= hi2:
			out.append(pt)
			if out.size() >= max_points:
				break
	return out
