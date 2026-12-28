// ============================================================
//  Retractable pen — DOOR ("eyelid")
//  Curved like the bore wall, so it stows beside the nib when open. Modelled in the OPEN pose.
//  Prints lever up, with supports under the arch. Fine layers: the hinge is tiny.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module door() {
    difference() {
        union() {
            intersection() {
                difference() { trough(door_R + door_t, -2, hinge_z - 0.2); trough(door_R, -3, hinge_z + 1); }
                translate([-10, 0.6, -3]) cube([20, 20, 30]);
                at_hinge(door_ang) translate([0, 0, -20]) cylinder(r = door_clip, h = 60);
            }
            // knuckle + lever
            translate([-1.0, 0, 0]) rotate([90, 0, 90]) linear_extrude(2.0) {
                hull() { translate([hinge_y, hinge_z]) circle(1.05, $fn = 32);
                         translate([door_top + 0.5, hinge_z - 2.2]) circle(0.5, $fn = 24); }
                hull() { translate([hinge_y, hinge_z]) circle(1.05, $fn = 32);
                         translate([hinge_y + crank * cos(door_ang / 2), hinge_z + crank * sin(door_ang / 2)]) circle(0.95, $fn = 32); }
            }
        }
        translate([-5, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(d = wire_d + 0.1, h = 10, $fn = 24);
        // slotted eye: the wire runs straight while the lever swings through an arc
        hull() for (c = [crank - 0.35, crank + 0.05])
            translate([-5, hinge_y + c * cos(door_ang / 2), hinge_z + c * sin(door_ang / 2)]) rotate([0, 90, 0]) cylinder(d = wire_d + 0.1, h = 10, $fn = 24);
    }
}

// print orientation
translate([0, hinge_z / 2, -2.247]) rotate([90, 0, 0]) door();
