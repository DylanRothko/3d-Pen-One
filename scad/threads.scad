// ============================================================
//  Fountain Pen — shared thread library + all cross-part constants
//  (section/barrel joint, seam OD, cap bayonet)
//  include <threads.scad> from every part so mating threads stay in sync.
// ============================================================

// ---- Section <-> Barrel joint (single source of truth) ----
joint_major   = 11.5;   // nominal major diameter (M11.5, custom size)
joint_pitch   = 0.75;   // M11.5 x 0.75 fine
joint_starts  = 1;      // 2 = quicker-engaging double start (change here, both parts follow)
joint_len     = 5.0;    // section's threaded zone length (incl. relief)
joint_relief  = 0.75;   // section's undercut at the top of the thread
joint_clr_m   = 0.05;   // radial clearance taken off the male (section)
joint_clr_f   = 0.05;   // radial clearance added to the female (barrel)

// ---- Shared outer dimensions ----
pen_section_len = 25.0;   // section overall length
seam_od         = 13.9;   // barrel mouth OD = cap mouth OD (they meet flush).
                          // 13.9 leaves ~0.7–0.8 mm of cap wall behind the bayonet slots.

// ---- Cap bayonet (v2: lugs on the section at the base of the grip, J-slots in the cap mouth) ----
// Section frame: z measured from the section's barrel end (barrel face at joint_len).
// Cap frame:     z measured from the cap mouth.
// Push the cap on: each section lug enters an axial channel at the cap mouth. Twist
// clockwise (seen from the nib): a ramp draws the cap toward the barrel, compressing the
// O-ring, then the lug drops into a detent pocket and the O-ring holds it there.
// Clockwise is also the tightening direction of the section's RH barrel thread.
bay_n         = 3;        // lugs / slots (3 = self-centering)
bay_turn      = 45;       // locking rotation, degrees
bay_lug_w     = 1.2;      // lug width (circumferential)
bay_lug_h     = 1.0;      // lug height (axial)
bay_lug_z     = 7.5;      // lug centre on the section (2.5 mm above the barrel face)
bay_lug_tip_r = 6.1;      // lug tip radius (stands 0.35 proud of the 11.5 mm grip)
bay_slot_r    = 6.25;     // slot floor radius in the cap (0.15 radial clearance over the lug tip)
bay_clr_c     = 0.15;     // slot clearance per side, circumferential
bay_clr_a     = 0.12;     // slot clearance per side, axial
bay_ramp      = 0.30;     // how far the ramp pulls the cap toward the barrel
bay_notch     = 0.15;     // how far the cap springs back into the detent pocket

cap_bore      = 11.8;     // cap ID over the grip
cap_seat_gap  = 0.85;     // section nib face -> cap O-ring seat, when locked (O-ring squeeze 15%)
cap_mouth_gap = 0.20;     // cap mouth -> barrel face, when locked (reads as a seam line)
oring_id      = 9.5;      // nitrile O-ring 9.5 x 1.0 (ID x cross-section)
oring_cs      = 1.0;

// derived bayonet positions — lug-centre height in the CAP frame (lug bearing on the
// slot's lower face, i.e. the lip, because the O-ring pushes the cap toward the nib)
bay_lug_lock  = bay_lug_z - (joint_len + cap_mouth_gap);   // locked, in the detent pocket
bay_lug_low   = bay_lug_lock + bay_notch;                  // end of ramp (cap pushed furthest down)
bay_lug_start = bay_lug_low - bay_ramp;                    // where the entry channel meets the ramp
bay_lip       = bay_lug_start - bay_lug_h / 2;             // cap material below the slot (the hook)
assert(bay_lip >= 1.2, "Bayonet lip in the cap mouth is too short — raise bay_lug_z");
// O-ring gap at entry / bottom of ramp (must stay <= cs and >= ~0.65 cs)
assert(cap_seat_gap + bay_ramp - bay_notch <= oring_cs + 0.01, "O-ring loose at entry");
assert(cap_seat_gap - bay_notch >= 0.65 * oring_cs, "O-ring over-squeezed at bottom of ramp");
assert(cap_mouth_gap - bay_notch > 0, "Cap mouth would hit the barrel at bottom of ramp");

// ISO 60° profile depth helpers
function iso_h_ext(p) = 0.6134 * p;   // external thread depth
function iso_h_int(p) = 0.5413 * p;   // internal thread depth (basic)

// ============================================================
//  Thread generator
//  Helical thread as a radial height-field polyhedron:
//  r(theta, z) = r_minor + profile((z - lead*theta/360) mod pitch)
//  Watertight, no CGAL unions needed, works for any # of starts.
//  For a female thread, difference() a thread_solid grown by the clearance.
// ============================================================
function _pmod(a, m) = a - m * floor(a / m);

// trapezoidal 60° profile, u in [0, pitch); returns height above minor radius
function _profile(u, p, h, crest) =
    let(fl   = h * tan(30),
        root = max(0, p - crest - 2 * fl),
        a = root / 2, b = a + fl, c = b + crest, d = c + fl)
    u < a ? 0 :
    u < b ? (u - a) / fl * h :
    u < c ? h :
    u < d ? h - (u - c) / fl * h : 0;

module thread_solid(d_major, pitch, length, h, crest, starts = 1, segs = $fn, zsteps = 0) {
    rmin = d_major / 2 - h;
    lead = pitch * starts;
    nz   = zsteps > 0 ? zsteps : ceil(length / (pitch / 24));
    pts = [ for (k = [0 : nz]) for (j = [0 : segs - 1])
              let(t = j * 360 / segs, z = k * length / nz,
                  r = rmin + _profile(_pmod(z - lead * t / 360, pitch), pitch, h, crest))
              [r * cos(t), r * sin(t), z] ];
    N = (nz + 1) * segs;
    // Faces must wind CLOCKWISE seen from outside (OpenSCAD convention). Reversed, the solid is
    // inside-out: CGAL silently repairs it, but previews and the Manifold backend do not.
    side = [ for (k = [0 : nz - 1]) for (j = [0 : segs - 1])
               let(a = k * segs + j, b = k * segs + (j + 1) % segs,
                   c = (k + 1) * segs + (j + 1) % segs, d = (k + 1) * segs + j)
               each [[a, c, b], [a, d, c]] ];
    bot = [ for (j = [0 : segs - 1]) [N, j, (j + 1) % segs] ];
    top = [ for (j = [0 : segs - 1]) [N + 1, nz * segs + (j + 1) % segs, nz * segs + j] ];
    polyhedron(points = concat(pts, [[0, 0, 0], [0, 0, length]]),
               faces  = concat(side, bot, top), convexity = 10);
}
