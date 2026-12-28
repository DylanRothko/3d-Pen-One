// ============================================================
//  Bolt-action pen — GRIP
//  Nose, door chamber and grip. The spigot glues into the barrel and traps the O-ring.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

use <door.scad>

spig_r = ring_r - 0.05;
module grip() {
    difference() {
        rotate_extrude() polygon([[0, 0], [nose_r - 0.15, 0], [nose_r, 0.4], [nose_r, 19], [body_r, 27], [body_r, split_z],
                                  [spig_r, split_z], [spig_r, split_z + spigot], [0, split_z + spigot]]);
        translate([0, 0, -1]) cylinder(r = bore_r, h = split_z + spigot + 2);
        // door chamber
        intersection() {
            translate([0, 0, -1]) cylinder(r = 5.9, h = 30);
            ahead_of_seal();
            translate([-10, -10, -1]) cube([20, 20, hinge_z + 4]);
        }
        // hinge room and glue pocket for the door's tab
        door_tab(0.05);
        // easy lead-in for the carrier
        translate([0, 0, split_z + spigot - 0.4]) cylinder(r1 = bore_r, r2 = bore_r + 0.3, h = 0.41);
    }
}
grip();
