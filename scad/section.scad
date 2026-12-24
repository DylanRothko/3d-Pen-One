// ============================================================
//  Fountain Pen — SECTION (grip)  v0.5  — bayonet lugs at grip base
//  Houses a JoWo #6 nib unit (M7.5 x 0.5 housing thread)
//  Screws into the barrel via an external thread at its base.
//  3 small lugs at the base of the grip lock the cap (geometry in threads.scad).
//
//  Orientation: z = 0 is the BARREL end, z = section_len is the NIB end.
//  All units mm. Threads + joint constants come from threads.scad.
// ============================================================

include <threads.scad>

/* [Preview] */
cutaway      = false;   // true = slice in half to inspect the bore
$fn          = 96;

/* [Section body] */
section_od   = 11.5;
section_len  = pen_section_len;   // set in threads.scad

/* [Barrel thread — external, at base] (joint values live in threads.scad) */
bt_len       = joint_len;     // threaded zone length from the base (incl. relief)
bt_major     = joint_major;
bt_pitch     = joint_pitch;
bt_starts    = joint_starts;
bt_clr       = joint_clr_m;   // radial clearance taken off this (male) side
bt_relief    = joint_relief;  // undercut so the barrel seats flat on a shoulder
bt_chamfer   = 0.4;           // lead-in chamfer at the base

/* [Nib unit thread — internal, directly below the bore stack] */
nt_major     = 7.5;     // JoWo #6 housing: M7.5 x 0.5 (fixed by the bought nib unit — do not scale with the bores)
nt_pitch     = 0.5;
nt_len       = 5.0;     // full engagement length (10 turns)
nt_clr       = 0.10;    // radial clearance added to the (female) hole — tune after test print
tap_mode     = false;   // true = leave a plain tap-drill bore instead of printed threads
tap_drill    = 7.0;     // M7.5x0.5 tap drill

/* [Bore stack, measured from the NIB end] */
b1_d = 9.5;   b1_depth = 0.5;    // front counterbore
b2_d = 9.0;   b2_depth = 1.5;
b3_d = 8.1;   b3_depth = 10.5;   // clearance bore for the nib unit nose
// then nt_len of M7.5x0.5, then a smooth rear bore down to z = 0

/* [Bayonet] */
bayonet      = true;    // false = no cap lugs (e.g. for a different cap)

/* [Rear bore — smooth, from nib thread to the barrel end] */
rear_bore_d   = 8.5;    // clears the 7.5 mm converter (0.5 radial). Thinnest wall in the pen sits under the barrel thread
rear_chamfer  = 0.3;    // entry chamfer at the barrel end

// ---------- derived ----------
nt_top   = section_len - (b1_depth + b2_depth + b3_depth);  // top of nib thread (z)
nt_bot   = nt_top - nt_len;                                // bottom of nib thread (z)
rear_len = nt_bot;                                         // smooth rear bore length
assert(nt_bot >= 0, "Bore stack + nib thread is longer than the section");

// ============================================================
//  Bayonet lugs — 3 small bumps at the base of the grip, just above the barrel.
//  The tip follows the cylinder (r = bay_lug_tip_r) so it feels like a smooth
//  ridge under a finger rather than a sharp block; the load faces (top/bottom) stay flat.
// ============================================================
module bayonet_lugs() {
    for (k = [0 : bay_n - 1]) rotate(k * 360 / bay_n)
        intersection() {
            translate([section_od / 2 - 0.3, -bay_lug_w / 2, bay_lug_z - bay_lug_h / 2])
                cube([bay_lug_tip_r - section_od / 2 + 0.4, bay_lug_w, bay_lug_h]);
            translate([0, 0, bay_lug_z - bay_lug_h / 2 - 0.01])
                cylinder(r = bay_lug_tip_r, h = bay_lug_h + 0.02, $fn = 180);
        }
}

// ============================================================
//  Section
// ============================================================
module section() {
    bt_h     = iso_h_ext(bt_pitch);
    bt_maj   = bt_major - 2 * bt_clr;
    bt_minor = bt_maj - 2 * bt_h;
    thr_len  = bt_len - bt_relief;

    nt_h     = iso_h_ext(nt_pitch);              // cutter = mating screw profile...
    nt_cut_d = nt_major + 2 * nt_clr;            // ...grown by the clearance

    difference() {
        union() {
            // grip: full OD from top of thread zone to the nib end
            translate([0, 0, bt_len]) cylinder(d = section_od, h = section_len - bt_len);
            // cap bayonet lugs at the base of the grip
            if (bayonet) bayonet_lugs();
            // thread relief (undercut) — gives the barrel a flat shoulder to seat on
            translate([0, 0, thr_len - 0.01]) cylinder(d = bt_minor, h = bt_relief + 0.02);
            // external barrel thread with a lead-in chamfer at the base
            intersection() {
                thread_solid(bt_maj, bt_pitch, thr_len, bt_h, bt_pitch / 8, bt_starts);
                cylinder(d1 = bt_maj - 2 * bt_chamfer, d2 = bt_maj - 2 * bt_chamfer + 2 * thr_len,
                         h = thr_len);
            }
        }

        // ---- bore stack from the nib end ----
        z1 = section_len - b1_depth;
        z2 = z1 - b2_depth;
        z3 = z2 - b3_depth;                         // = nt_len
        translate([0, 0, z1])        cylinder(d = b1_d, h = b1_depth + 1);
        translate([0, 0, z2])        cylinder(d = b2_d, h = b2_depth + 0.01);
        translate([0, 0, z3 - 0.01]) cylinder(d = b3_d, h = b3_depth + 0.02);

        // ---- nib-unit thread ----
        if (tap_mode) {
            translate([0, 0, nt_bot - 0.01]) cylinder(d = tap_drill, h = nt_len + 0.02);
        } else {
            // overrun the cutter 0.5 mm into the bores either side so the thread runs out cleanly
            translate([0, 0, nt_bot - 0.5])
                thread_solid(nt_cut_d, nt_pitch, nt_len + 1.0, nt_h, nt_pitch / 8, 1);
            translate([0, 0, nt_bot - 0.01])
                cylinder(d = nt_cut_d - 2 * nt_h + 0.01, h = nt_len + 0.02);
        }

        // ---- smooth rear bore + entry chamfer ----
        if (rear_len > 0) {
            translate([0, 0, -0.01]) cylinder(d = rear_bore_d, h = rear_len + 0.02);
            translate([0, 0, -0.01])
                cylinder(d1 = rear_bore_d + 2 * rear_chamfer, d2 = rear_bore_d - 0.02,
                         h = rear_chamfer + 0.01);
        }
    }
}

// ---------- render ----------
if (cutaway)
    difference() { section(); translate([0, -20, -1]) cube([40, 40, section_len + 2]); }
else
    section();

// ---------- echo key numbers ----------
echo(str("Barrel thread: M", bt_major, "x", bt_pitch, "  male major=", bt_major - 2*bt_clr,
         "  minor=", bt_major - 2*bt_clr - 2*iso_h_ext(bt_pitch)));
echo(str("Nib thread: z ", nt_bot, "–", nt_top, " (", nt_len / nt_pitch, " turns), ",
         section_len - nt_top, " mm below the nib end"));
echo(str("Wall under barrel thread (vs rear bore): ",
         (bt_major - 2*bt_clr - 2*iso_h_ext(bt_pitch) - rear_bore_d) / 2, " mm"));
echo(str("Wall at nib thread (vs full OD): ", (section_od - nt_major - 2*nt_clr) / 2, " mm"));
echo(str("Bayonet lugs: centre ", bay_lug_z, " mm from the section base (",
         bay_lug_z - bt_len, " mm above the barrel face), ", bay_lug_tip_r - section_od / 2, " mm proud"));
assert(nt_bot >= bt_len, "Nib thread overlaps the barrel thread zone — wall gets thin");
