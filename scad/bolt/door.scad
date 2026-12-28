// ============================================================
//  Bolt-action pen — DOOR (print in Flexible 80A)
//  One flexible part: curved flap, living hinge and glued anchor tab.
//  The nib nudges it open; the hinge springs it shut. Printed slightly over-closed for preload.
//  Keep supports off the inner face and the rim: that is the seal.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

preload = 5;      // degrees of over-closing built into the print

module door_leaf() intersection() {        // OPEN pose
    difference() { trough(door_R + door_t, -3, hinge_z - 1); trough(door_R, -4, hinge_z + 1); }
    translate([-10, 0.4, -4]) cube([20, 20, 30]);
    at_hinge(door_ang) translate([0, 0, -20]) cylinder(r = door_clip, h = 60);
}
// swing: 0 = shut, door_ang = open
module door(swing = 0) {
    a = swing - door_ang;
    at_hinge(a) door_leaf();
    strip([[hinge_y, hinge_z], [hinge_y + 2 * sin(a), hinge_z - 2 * cos(a)]], hinge_w, hinge_t);   // living hinge
    door_tab();
}

// print orientation
translate([0, 0, tab_end + hinge_t / 2]) rotate([180, 0, 0]) door(-preload);
