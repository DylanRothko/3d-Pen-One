// ============================================================
//  Bolt-action pen — shared dimensions and helpers
//  Every part file includes this, so mating features stay in sync. Renders nothing itself.
//
//  Frame: z = distance BACK from the nose tip. +y = top of the pen. Nib points toward -z.
//  Tuned for resin printing (Form Studio 1, 50 um layers): thin walls, 0.1 mm sliding fits.
//  The bolt is screwed to the nib carrier. A gated slot in the barrel guides and locks it.
// ============================================================
include <../threads.scad>

$fn = 120;

/* [Bought parts] */
nib_len    = 22.75;   // nib + feed beyond the housing face
hsg_bare   = 12.5;    // housing length ahead of its M7.5 x 0.5 thread
hsg_r      = 4.5;     // widest bare housing radius
refill_reach = 40;    // rear of housing thread -> rear of refill. 40 = short international cartridge (37-39 mm), 77 = converter
bolt_d     = 3.0;     // M3 x 12 steel set screw
mag_d      = 2.0;     // 2 x 1 mm disc magnets
mag_t      = 1.0;

/* [Reach] */
show_full  = 17;      // nib showing, full gate
show_short = 11.5;    // nib showing, short gate
gate_turn  = 36;      // sideways bolt movement into a gate, degrees

/* [Radii] */
bore_r   = 4.65;      // inside of grip and barrel
car_r    = 4.55;      // carrier outside
refill_r = 3.85;      // carrier inside (refills up to 7.5 mm)
body_r   = 5.9;
nose_r   = 6.4;       // slight lip that hides the door
tail_r   = 5.3;       // tail thread, female major radius

/* [Stations along z] */
hinge_z  = 12.5;
tip_in   = 13.8;      // nib tip when stowed
split_z  = 44;        // grip / barrel seam
spigot   = 6.4;       // grip spigot length
ring_r    = 5.4;      // O-ring bore, also the spigot socket
ring_gap = 1.2;       // room for the 9 x 1 O-ring behind the spigot

/* [Door] */
door_R    = 5.5;      // trough radius: a little flatter than the bore, so it seats on its edges
door_t    = 0.8;
door_top  = 4.6;      // inner crest height when open
door_clip = 5.25;     // outline radius when shut
door_ang  = 60;       // swing
hinge_t   = 0.6;      // living hinge thickness (Flexible 80A)
hinge_y   = door_top + hinge_t / 2;   // hinge strip lies flush with the door's inner face
hinge_w   = 5.2;      // must stay wider than the bore opening beside the hinge
tab_y     = 5.25;     // anchor tab steps up, away from the bore
tab_w     = 3.6;
tab_end   = 18.5;     // glued anchor tab ends here

// ---------- derived ----------
travel   = tip_in + show_full;
s_short  = tip_in + show_short;
car_in   = tip_in + nib_len + hsg_bare;       // carrier front face, stowed
plug_off = 5 + refill_reach + 0.8;              // bolt plug, measured along the carrier
plug_len = 8;
bolt_off = plug_off + plug_len / 2;
car_len  = plug_off + plug_len;
bolt_in  = car_in + bolt_off;                 // bolt station, stowed
barrel_end = car_in + car_len + 5.5;
ring_z   = split_z + spigot + ring_gap / 2;
slot_w   = bolt_d + 0.3;
mag_a    = (bolt_d / 2 + 0.15 + 0.4 + mag_d / 2) / 5.3 * 180 / PI;   // magnet centre beyond the bolt centre, degrees
assert(ring_z - 1 > car_in, "O-ring must sit on the carrier, not in front of it");

// ---------- door geometry (shared by door.scad and grip.scad) ----------
module at_hinge(a) translate([0, hinge_y, hinge_z]) rotate([a, 0, 0]) translate([0, -hinge_y, -hinge_z]) children();
module trough(r, z0, z1) translate([0, door_top - door_R, z0]) cylinder(r = r, h = z1 - z0, $fn = 120);
module ahead_of_seal() at_hinge(-door_ang) difference() {     // everything in front of the shut door
    translate([-12, -0.4, -40]) cube([24, 40, 80]);
    trough(door_R - 0.03, -50, 50);
    translate([-3.6, 0, hinge_z - 0.97]) cube([7.2, door_top - 0.03, 40]);    // flat seat under the hinge strip, wider than the strip so the corners seal
}
// strip profile (z, y), tab end -> hinge -> door, for a swing angle a (0 = open, -door_ang = shut)
module strip(pts, w, t) translate([-w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(w)
    for (i = [0 : len(pts) - 2]) hull() for (p = [pts[i], pts[i + 1]]) translate(p) circle(d = t, $fn = 24);
module door_tab(c = 0) {
    strip([[hinge_y, hinge_z + 0.1], [tab_y, hinge_z + 1.1]], tab_w + 2 * c, hinge_t + 2 * c);
    strip([[tab_y, hinge_z + 1.1], [tab_y, tab_end]], tab_w + 2 * c, hinge_t + 2 * c);
}
