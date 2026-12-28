// ============================================================
//  Retractable pen — DOOR GASKET (optional)
//  Print in TPU, or cut the door seal from 0.5 mm silicone sheet instead.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module gasket() difference() {      // soft sheet, OPEN pose
    intersection() {
        difference() { trough(door_R + 0.01, -2, hinge_z - 0.2); trough(door_R - gasket_t - 0.05, -3, hinge_z + 1); }
        translate([-10, 0.6, -3]) cube([20, 20, 30]);
        at_hinge(door_ang) translate([0, 0, -20]) cylinder(r = door_clip, h = 60);
    }
}

// print orientation
translate([0, hinge_z / 2, -1.249]) rotate([90, 0, 0]) gasket();
