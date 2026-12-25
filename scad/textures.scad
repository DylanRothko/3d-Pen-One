// ============================================================
//  Fountain Pen — surface texture library
//  Textures are baked straight into the outer surface as a displaced
//  surface of revolution (one polyhedron), so there are no thousands of
//  boolean bumps for CGAL to chew on.
//
//  Textures only CARVE INWARD from the smooth profile, so the max OD, the
//  seam and every fit stay exactly as designed. A wall guard clamps the
//  carve so the wall never drops below tex_min_wall — near thin zones
//  (thread mouths, the barrel tail) the texture fades out by itself.
// ============================================================

// ---- tuning ----
tex_depth    = 0.45;   // max carve depth (mm)
tex_min_wall = 0.9;    // never carve the wall thinner than this
tex_seed     = 7;      // change for a different random layout
tex_segs     = 180;    // facets around
tex_dz       = 0.2;    // ring spacing along the axis (mm)

// ---- helpers ----
function _fract(x) = x - floor(x);
function _wrap(i, n) = i - n * floor(i / n);
function _smooth(e0, e1, x) = let(t = min(1, max(0, (x - e0) / (e1 - e0)))) t * t * (3 - 2 * t);
function _hash2(i, j, s) = [ _fract(sin(i * 127.1 + j * 311.7 + s * 74.7) * 43758.5453),
                             _fract(sin(i * 269.5 + j * 183.3 + s * 246.1) * 43758.5453) ];

// Voronoi on a cylinder: u wraps with period n (cells around), v runs along the axis.
// Returns [F1, F2] (distance to nearest and second-nearest jittered site), in cell units.
function _voronoi(u, v, n, seed, jit = 0.85) =
    let(iu = floor(u), iv = floor(v), fu = u - iu, fv = v - iv,
        ds = [ for (a = [-1 : 1]) for (b = [-1 : 1])
                 let(h  = _hash2(_wrap(iu + a, n), iv + b, seed),
                     dx = a + (1 - jit) / 2 + jit * h[0] - fu,
                     dy = b + (1 - jit) / 2 + jit * h[1] - fv)
                 sqrt(dx * dx + dy * dy) ],
        f1 = min(ds),
        f2 = min([ for (d = ds) if (d > f1) d ]))
    [f1, f2];

// Smooth value noise, 0..1. u wraps with period n, v runs along the axis.
function _vnoise(u, v, n, seed) =
    let(iu = floor(u), iv = floor(v), fu = _smooth(0, 1, u - iu), fv = _smooth(0, 1, v - iv),
        a = _hash2(_wrap(iu, n), iv, seed)[0],     b = _hash2(_wrap(iu + 1, n), iv, seed)[0],
        c = _hash2(_wrap(iu, n), iv + 1, seed)[0], d = _hash2(_wrap(iu + 1, n), iv + 1, seed)[0])
    (a + (b - a) * fu) * (1 - fv) + (c + (d - c) * fu) * fv;

// Voronoi with stretched cells (cw x cl mm). Returns [distance in mm to the nearest cell
// border, random 0..1 for the cell]; true mm keep furrows equally wide in every direction.
function _plates(u, v, n, seed, cw, cl, jit = 0.8) =
    let(iu = floor(u), iv = floor(v),
        s  = [ for (a = [-1 : 1]) for (b = [-1 : 1])
                 let(h = _hash2(_wrap(iu + a, n), iv + b, seed))
                 [a + (1 - jit) / 2 + jit * h[0] - (u - iu),
                  b + (1 - jit) / 2 + jit * h[1] - (v - iv), h[0]] ],
        q  = [ for (p = s) p[0] * p[0] + p[1] * p[1] ],
        m  = min(q),
        o  = [ for (i = [0 : len(s) - 1]) if (q[i] == m) s[i] ][0])
    [ min([ for (i = [0 : len(s) - 1]) if (q[i] > m)
              (q[i] - m) / 2 / norm([(s[i][0] - o[0]) / cw, (s[i][1] - o[1]) / cl]) ]),
      o[2] ];

// ---- patterns: f(theta_deg, z_mm, ref_d) -> 0..1 (1 = deepest carve) ----
// ref_d sets cell size so cells are roughly square at the widest point.

// Hammered: shallow overlapping dishes, like hand-planished silver.
function tex_hammered(t, z, ref_d) =
    let(n = 13, cell = PI * ref_d / n, f = _voronoi(t / 360 * n, z / cell, n, tex_seed))
    max(0, 1 - pow(f[0] / 0.72, 2));

// Pebble: domed cells separated by soft grooves — river stones / turtle shell.
function tex_pebble(t, z, ref_d) =
    let(n = 11, cell = PI * ref_d / n, f = _voronoi(t / 360 * n, z / cell, n, tex_seed))
    pow(1 - _smooth(0, 0.42, f[1] - f[0]), 1.6);

// Dunes: wind-blown ridges that wander around the pen — wood grain / sand.
// All theta terms use integer multiples so the pattern wraps seamlessly.
function tex_dunes(t, z, ref_d) =
    let(w = 3.4,                                   // ridge spacing along the axis
        warp = 55 * sin(3 * t + 360 * z / 41) + 35 * sin(5 * t - 360 * z / 23) + 20 * sin(2 * t + 360 * z / 13))
    pow(0.5 + 0.5 * sin(360 * z / w + warp), 1.4);

// Bark: long, interlocking plates split by deep furrows that wander along the pen,
// with fine grain on the plates — like oak or ash.
function tex_bark(t, z, ref_d) =
    let(n    = 12, cw = PI * ref_d / n, cl = 22,   // plates around; plate width and length (mm)
        wob  = 0.9 * (_vnoise(t / 360 * 6, z / 7, 6, tex_seed + 3) - 0.5)
             + 0.35 * (_vnoise(t / 360 * 18, z / 2.2, 18, tex_seed + 4) - 0.5),
        c    = _plates(t / 360 * n + wob, z / cl + 0.12 * wob, n, tex_seed, cw, cl),
        edge = 1 - _smooth(0.05, 1.0, c[0]),                                 // furrow, wall to floor (mm)
        gr   = _vnoise(t / 360 * 48 + 2 * wob, z / 5, 48, tex_seed + 5))     // grain along the axis
    min(1, max(edge, 0.12 + 0.18 * c[1] + 0.5 * _smooth(0.4, 0.8, gr)));

function tex_eval(name, t, z, ref_d) =
    name == "hammered" ? tex_hammered(t, z, ref_d) :
    name == "pebble"   ? tex_pebble(t, z, ref_d) :
    name == "dunes"    ? tex_dunes(t, z, ref_d) :
    name == "bark"     ? tex_bark(t, z, ref_d) : 0;

// ---- displaced revolve ----
// prof: list of [r, z, mask] with z strictly increasing; mask 0..1 scales the carve.
// r_in: function(z) -> inner radius at z (for the wall guard).
//
// Wall guard: per ring, the carve budget is (wall - min_wall). That budget jumps wherever
// the bore steps, which would print as hard rings, so it is smoothed conservatively:
// a sliding MIN over ±win rings (never exceeds the true budget at any covered z), then
// a sliding AVERAGE of those mins (each term <= the budget here, so the average is too).
// The texture is then SCALED to the budget rather than clipped, so dimples get shallower
// near thin walls instead of growing flat floors.
module tex_revolve(prof, name, ref_d, r_in, depth = tex_depth, min_wall = tex_min_wall,
                   segs = tex_segs, win = 8) {
    nk    = len(prof);
    avail = [ for (k = [0 : nk - 1]) max(0, prof[k][0] - r_in(prof[k][1]) - min_wall) ];
    mn    = [ for (k = [0 : nk - 1]) min([ for (i = [max(0, k - win) : min(nk - 1, k + win)]) avail[i] ]) ];
    sm    = [ for (k = [0 : nk - 1])
                let(lo = max(0, k - win), hi = min(nk - 1, k + win))
                ([ for (i = [lo : hi]) 1 ] * [ for (i = [lo : hi]) mn[i] ]) / (hi - lo + 1) ];
    amp   = [ for (k = [0 : nk - 1]) prof[k][2] * min(depth, sm[k]) ];
    pts = [ for (k = [0 : nk - 1]) for (j = [0 : segs - 1])
              let(t  = j * 360 / segs,
                  r0 = prof[k][0], z = prof[k][1],
                  rr = r0 - (amp[k] > 0 ? amp[k] * tex_eval(name, t, z, ref_d) : 0))
              [rr * cos(t), rr * sin(t), z] ];
    N = nk * segs;
    // Faces must wind CLOCKWISE seen from outside (OpenSCAD convention). Reversed, the solid is
    // inside-out: CGAL silently repairs it, but previews and the Manifold backend do not.
    side = [ for (k = [0 : nk - 2]) for (j = [0 : segs - 1])
               let(a = k * segs + j, b = k * segs + (j + 1) % segs,
                   c = (k + 1) * segs + (j + 1) % segs, d = (k + 1) * segs + j)
               each [[a, c, b], [a, d, c]] ];
    bot = [ for (j = [0 : segs - 1]) [N, j, (j + 1) % segs] ];
    top = [ for (j = [0 : segs - 1]) [N + 1, (nk - 1) * segs + (j + 1) % segs, (nk - 1) * segs + j] ];
    polyhedron(points = concat(pts, [[0, 0, prof[0][1]], [0, 0, prof[nk - 1][1]]]),
               faces  = concat(side, bot, top), convexity = 30);
}

// Standard mask: fade in past the seam, fade out before the dome.
function tex_mask(z, z_end, seam_fade = [1.5, 4.5], end_fade = 3.0) =
    _smooth(seam_fade[0], seam_fade[1], z) * (1 - _smooth(z_end - end_fade, z_end - 0.3, z));
