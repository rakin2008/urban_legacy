"""Pure stdlib + Pillow procedural 512x512 seamless character PBR map generator.
Outputs into assets/cast/:
  skin_normal.png     - Tangent-space skin micro-pore & epidermal grain normal map
  cloth_normal.png    - Tangent-space diagonal twill / denim / cotton weave normal map
  cloth_orm.png       - R=AO, G=Roughness, B=Metallic(0) matching cloth_normal
  leather_normal.png  - Tangent-space pebbled full-grain leather normal map
  leather_orm.png     - R=AO, G=Roughness, B=Metallic(0) matching leather_normal
  hair_strand.png     - R=strand albedo variation, G=fiber AO, B=Kajiya-Kay shift jitter

Run: /opt/pyenv/shims/python3 tools/cast/generate_char_maps.py
"""
import math
import random
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "cast"
SIZE = 512


def _make_grid(n: int, seed: int) -> list[float]:
    rng = random.Random(seed)
    return [rng.random() for _ in range(n * n)]


def _periodic_fbm(size: int, octaves: list[tuple[int, float]], seed: int) -> list[float]:
    """Fast seamless bilinear-interpolated multi-octave noise in [0, 1]."""
    out = [0.0] * (size * size)
    total_w = 0.0
    for oi, (freq, amp) in enumerate(octaves):
        total_w += amp
        grid = _make_grid(freq, seed + oi * 97)
        step = freq / float(size)
        # Precompute X coordinates and weights
        xs = []
        for x in range(size):
            fx = x * step
            x0 = int(fx) % freq
            x1 = (x0 + 1) % freq
            tx = fx - math.floor(fx)
            sx = tx * tx * (3.0 - 2.0 * tx)
            xs.append((x0, x1, sx))
        for y in range(size):
            fy = y * step
            y0 = int(fy) % freq
            y1 = (y0 + 1) % freq
            ty = fy - math.floor(fy)
            sy = ty * ty * (3.0 - 2.0 * ty)
            row0 = y0 * freq
            row1 = y1 * freq
            off = y * size
            inv_sy = 1.0 - sy
            for x in range(size):
                x0, x1, sx = xs[x]
                a = grid[row0 + x0] + (grid[row0 + x1] - grid[row0 + x0]) * sx
                b = grid[row1 + x0] + (grid[row1 + x1] - grid[row1 + x0]) * sx
                out[off + x] += (a * inv_sy + b * sy) * amp
    inv_w = 1.0 / max(total_w, 1e-6)
    for i in range(size * size):
        out[i] *= inv_w
    return out


def _height_to_normal(height: list[float], size: int, strength: float) -> bytes:
    """Convert seamless scalar heightfield [0,1] to OpenGL tangent-space RGB normal bytes."""
    buf = bytearray(size * size * 3)
    mask = size - 1
    p = 0
    for y in range(size):
        ym = ((y - 1) & mask) * size
        yp = ((y + 1) & mask) * size
        yc = y * size
        for x in range(size):
            xm = (x - 1) & mask
            xp = (x + 1) & mask
            dx = (height[yc + xp] - height[yc + xm]) * strength
            dy = (height[yp + x] - height[ym + x]) * strength
            nx = -dx
            ny = -dy
            nz = 1.0
            inv_len = 1.0 / math.sqrt(nx * nx + ny * ny + nz * nz)
            buf[p] = max(0, min(255, int((nx * inv_len * 0.5 + 0.5) * 255.0 + 0.5)))
            buf[p + 1] = max(0, min(255, int((ny * inv_len * 0.5 + 0.5) * 255.0 + 0.5)))
            buf[p + 2] = max(0, min(255, int((nz * inv_len * 0.5 + 0.5) * 255.0 + 0.5)))
            p += 3
    return bytes(buf)


def _clamp_u8(v: float) -> int:
    if v <= 0.0:
        return 0
    if v >= 1.0:
        return 255
    return int(v * 255.0 + 0.5)


def gen_skin_normal():
    """Subtle skin micro-pores + fine criss-cross dermal ridges."""
    fbm_low = _periodic_fbm(SIZE, [(16, 0.5), (32, 0.35), (64, 0.15)], seed=101)
    fbm_hi = _periodic_fbm(SIZE, [(64, 0.4), (128, 0.6)], seed=207)

    # Periodic scattered cellular pore dimples on a jittered 32x32 lattice
    cells = 32
    rng = random.Random(311)
    pts_x = [0.0] * (cells * cells)
    pts_y = [0.0] * (cells * cells)
    for cy in range(cells):
        for cx in range(cells):
            idx = cy * cells + cx
            pts_x[idx] = cx + 0.18 + rng.random() * 0.64
            pts_y[idx] = cy + 0.18 + rng.random() * 0.64

    h = [0.0] * (SIZE * SIZE)
    scale = cells / float(SIZE)
    tau_s = math.tau / float(SIZE)
    sin_a = [math.sin((x * 24) * tau_s) for x in range(SIZE)]
    cos_a = [math.cos((y * 24) * tau_s) for y in range(SIZE)]

    for y in range(SIZE):
        fy = y * scale
        cy = int(fy)
        y_off = y * SIZE
        c_row = ((cy) % cells) * cells
        c_up = ((cy - 1) % cells) * cells
        c_dn = ((cy + 1) % cells) * cells
        for x in range(SIZE):
            fx = x * scale
            cx = int(fx)
            min_d2 = 9.0
            for ry, dy_wrap in ((c_up, -1 if cy == 0 else 0), (c_row, 0), (c_dn, 1 if cy == cells - 1 else 0)):
                for dx_off in (-1, 0, 1):
                    ncx = (cx + dx_off) % cells
                    wx = cx + dx_off - ncx
                    px = pts_x[ry + ncx] + wx
                    py = pts_y[ry + ncx] + dy_wrap * cells
                    dx = fx - px
                    dy = fy - py
                    d2 = dx * dx + dy * dy
                    if d2 < min_d2:
                        min_d2 = d2
            # Crisp small pore pit
            d = math.sqrt(min_d2)
            pore = max(0.0, 1.0 - d * 3.8)
            pore = pore * pore
            # Diagonal micro skin creases
            idx = y_off + x
            crease = 0.04 * (sin_a[x] * cos_a[y] + math.sin((x + y) * 18 * tau_s) * 0.5)
            h[idx] = 0.62 + 0.16 * fbm_low[idx] + 0.14 * fbm_hi[idx] - 0.30 * pore + crease

    nrm = _height_to_normal(h, SIZE, strength=2.6)
    Image.frombytes("RGB", (SIZE, SIZE), nrm).save(OUT / "skin_normal.png")


def gen_cloth_maps():
    """Crisp seamless 3/1 diagonal denim/twill weave with slub variation."""
    slub_x = _periodic_fbm(SIZE, [(16, 0.55), (64, 0.45)], seed=401)
    slub_y = _periodic_fbm(SIZE, [(8, 0.5), (32, 0.5)], seed=419)
    macro = _periodic_fbm(SIZE, [(8, 0.5), (16, 0.3), (32, 0.2)], seed=433)

    h = [0.0] * (SIZE * SIZE)
    orm = bytearray(SIZE * SIZE * 3)
    # 64 threads across 512px -> 8px per thread (crisp & mipmap friendly)
    freq = 64.0 / float(SIZE)
    tw = math.tau * freq
    sin_u = [0.0] * SIZE
    cos_v = [0.0] * SIZE
    for i in range(SIZE):
        sin_u[i] = abs(math.sin(i * math.pi * freq))
        cos_v[i] = abs(math.sin((i * math.pi * freq) + math.pi * 0.5))

    p = 0
    for y in range(SIZE):
        yi = y * SIZE
        iy = int(y * freq)
        for x in range(SIZE):
            idx = yi + x
            ix = int(x * freq)
            # 3/1 twill weave pattern
            phase = (ix + iy) & 3
            warp_up = 1.0 if phase < 3 else 0.0
            tx = (x * freq) - math.floor(x * freq)
            ty = (y * freq) - math.floor(y * freq)
            # Rounded thread profiles
            prof_x = math.sin(tx * math.pi)
            prof_y = math.sin(ty * math.pi)
            if warp_up > 0.5:
                thread = 0.28 + 0.56 * prof_x + 0.10 * math.sin(ty * math.tau)
                ao = 0.72 + 0.28 * prof_x
                rough = 0.76 + 0.12 * (1.0 - prof_x) + 0.05 * macro[idx]
            else:
                thread = 0.16 + 0.44 * prof_y + 0.08 * math.sin(tx * math.tau)
                ao = 0.58 + 0.30 * prof_y
                rough = 0.84 + 0.10 * (1.0 - prof_y) + 0.04 * macro[idx]
            thread += (slub_x[idx] - 0.5) * 0.14 + (slub_y[idx] - 0.5) * 0.08
            h[idx] = thread
            orm[p] = _clamp_u8(ao)
            orm[p + 1] = _clamp_u8(rough)
            orm[p + 2] = 0  # Non-metallic cloth
            p += 3

    nrm = _height_to_normal(h, SIZE, strength=3.4)
    Image.frombytes("RGB", (SIZE, SIZE), nrm).save(OUT / "cloth_normal.png")
    Image.frombytes("RGB", (SIZE, SIZE), bytes(orm)).save(OUT / "cloth_orm.png")


def gen_leather_maps():
    """Seamless pebbled full-grain leather normal + ORM for shoes & belts."""
    cells = 28
    rng = random.Random(523)
    pts_x = [0.0] * (cells * cells)
    pts_y = [0.0] * (cells * cells)
    for cy in range(cells):
        for cx in range(cells):
            idx = cy * cells + cx
            pts_x[idx] = cx + 0.14 + rng.random() * 0.72
            pts_y[idx] = cy + 0.14 + rng.random() * 0.72

    micro = _periodic_fbm(SIZE, [(16, 0.35), (64, 0.40), (128, 0.25)], seed=547)
    h = [0.0] * (SIZE * SIZE)
    orm = bytearray(SIZE * SIZE * 3)
    scale = cells / float(SIZE)
    p = 0
    for y in range(SIZE):
        fy = y * scale
        cy = int(fy)
        y_off = y * SIZE
        c_row = (cy % cells) * cells
        c_up = ((cy - 1) % cells) * cells
        c_dn = ((cy + 1) % cells) * cells
        for x in range(SIZE):
            fx = x * scale
            cx = int(fx)
            d1 = 9.0
            d2 = 9.0
            for ry, dy_wrap in ((c_up, -1 if cy == 0 else 0), (c_row, 0), (c_dn, 1 if cy == cells - 1 else 0)):
                for dx_off in (-1, 0, 1):
                    ncx = (cx + dx_off) % cells
                    wx = cx + dx_off - ncx
                    px = pts_x[ry + ncx] + wx
                    py = pts_y[ry + ncx] + dy_wrap * cells
                    dx = fx - px
                    dy = fy - py
                    dist2 = dx * dx + dy * dy
                    if dist2 < d1:
                        d2 = d1
                        d1 = dist2
                    elif dist2 < d2:
                        d2 = dist2
            edge = math.sqrt(d2) - math.sqrt(d1)
            pebble = min(1.0, edge * 3.1)
            pebble = pebble * pebble * (3.0 - 2.0 * pebble)
            idx = y_off + x
            val = 0.18 + 0.68 * pebble + 0.14 * micro[idx]
            h[idx] = val
            ao = 0.68 + 0.32 * pebble
            rough = 0.56 - 0.18 * pebble + 0.08 * micro[idx]
            orm[p] = _clamp_u8(ao)
            orm[p + 1] = _clamp_u8(rough)
            orm[p + 2] = 0
            p += 3

    nrm = _height_to_normal(h, SIZE, strength=4.2)
    Image.frombytes("RGB", (SIZE, SIZE), nrm).save(OUT / "leather_normal.png")
    Image.frombytes("RGB", (SIZE, SIZE), bytes(orm)).save(OUT / "leather_orm.png")


def gen_hair_strand():
    """Seamless anisotropic vertical hair strand bundle texture.
    R = strand albedo variation, G = depth AO, B = Kajiya-Kay tangent shift jitter.
    """
    rng = random.Random(677)
    # Per-column multi-frequency hair fibers
    strands_r = [0.0] * SIZE
    strands_g = [0.0] * SIZE
    strands_b = [0.0] * SIZE
    # Bundle envelope + individual fibers
    bundle_phase = [rng.random() * math.tau for _ in range(24)]
    fiber_amp = [rng.uniform(0.65, 1.0) for _ in range(SIZE)]
    fiber_shift = [rng.uniform(0.0, 1.0) for _ in range(SIZE)]

    for x in range(SIZE):
        u = x / float(SIZE)
        clump = (
            0.55
            + 0.25 * math.sin(u * math.tau * 18.0 + bundle_phase[0])
            + 0.12 * math.sin(u * math.tau * 47.0 + bundle_phase[1])
            + 0.08 * math.cos(u * math.tau * 96.0 + bundle_phase[2])
        )
        fine = 0.5 + 0.5 * math.sin(u * math.tau * 180.0 + math.sin(u * math.tau * 13.0) * 1.4)
        strands_r[x] = max(0.0, min(1.0, (0.42 + 0.42 * fine) * (0.65 + 0.35 * clump) * fiber_amp[x]))
        strands_g[x] = max(0.0, min(1.0, 0.45 + 0.55 * clump * (0.55 + 0.45 * fine)))
        strands_b[x] = max(0.0, min(1.0, 0.5 * clump + 0.5 * fiber_shift[x]))

    # Gentle vertical wave along strands (seamless vertically)
    buf = bytearray(SIZE * SIZE * 3)
    p = 0
    for y in range(SIZE):
        v = y / float(SIZE)
        wave = math.sin(v * math.tau * 2.0) * 2.4 + math.sin(v * math.tau * 5.0) * 0.9
        v_taper = 0.88 + 0.12 * math.sin(v * math.pi)
        w_i = int(round(wave))
        for x in range(SIZE):
            sx = (x + w_i) & (SIZE - 1)
            r = strands_r[sx] * v_taper
            g = strands_g[sx] * (0.85 + 0.15 * v_taper)
            b = strands_b[sx]
            buf[p] = _clamp_u8(r)
            buf[p + 1] = _clamp_u8(g)
            buf[p + 2] = _clamp_u8(b)
            p += 3

    Image.frombytes("RGB", (SIZE, SIZE), bytes(buf)).save(OUT / "hair_strand.png")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    gen_skin_normal()
    gen_cloth_maps()
    gen_leather_maps()
    gen_hair_strand()
    for name in ("skin_normal.png", "cloth_normal.png", "cloth_orm.png", "leather_normal.png", "leather_orm.png", "hair_strand.png"):
        path = OUT / name
        print(f"Generated {name}: {path.stat().st_size} bytes")


if __name__ == "__main__":
    main()
