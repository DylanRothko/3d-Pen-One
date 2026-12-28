// ============================================================
//  Retractable pen — FRONT BODY
//  Nose, grip, spine and bearing socket.
//  Prints nose down. The door chamber in the nose needs supports.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module front() {
    difference() {
        union() {
            rotate_extrude() polygon([[0, 0], [7.55, 0], [7.8, 0.4], [8.0, 9], [8.0, 15], [grip_r, 22], [grip_r, 48],
                                      [rear_r, 76], [rear_r, joint_z], [0, joint_z]]);
            // spine: carries the pushrod, stops the pen rolling
            hull() {
                translate([-3, 0, 9])  cube([6, 7.8, 1]);
                translate([-3, 0, 13]) cube([6, spine_y, 1]);
                translate([-3, 0, joint_z - 1]) cube([6, spine_y, 1]);
            }
        }
        // nib bore, then splined carrier bore
        translate([0, 0, -1]) cylinder(r = nose_bore, h = 40);
        translate([0, 0, 17.4]) cylinder(r = core_r + clr, h = 80);
        for (a = [30, 150, 270]) rotate(a) translate([0, -1 - clr, 17.4]) cube([rib_r + clr, 2 + 2 * clr, 80]);
        // door chamber: everything ahead of the shut door's inner face
        intersection() {
            translate([0, 0, -1]) cylinder(r = 6.95, h = 30);
            ahead_of_seal();
            translate([-10, -10, -1]) cube([20, 20, hinge_z + 3.2]);
        }
        // knuckle + lever slot
        intersection() { translate([-1.25, 4, hinge_z - 4.5]) cube([2.5, 8, 7.6]); ahead_of_seal(); }
        translate([-1.25, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(r = 1.2, h = 2.5, $fn = 40);
        translate([-1.25, hinge_y, hinge_z - 3.4]) cube([2.5, 5, 6.5]);
        translate([-5.5, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(d = wire_d + 0.05, h = 11, $fn = 24);
        // room for the wire's cross leg
        translate([-1.9, wire_y - 0.85, hinge_z - 2.2]) cube([4.1, 4, 4.4]);
        // pushrod channel: narrow mouth over the grip snaps the wire in, open at the rear so it can flex
        translate([wire_x - 0.6, wire_y - 0.55, hinge_z]) cube([1.2, 1.12, joint_z - hinge_z - 5]);
        translate([wire_x - 0.6, wire_y - 0.95, hinge_z]) cube([1.2, 1, 11]);      // wire dips to the lever here
        translate([wire_x - 0.42, wire_y, hinge_z]) cube([0.84, 4, 50]);
        translate([wire_x - 0.6, wire_y, 58]) cube([1.2, 4, 28.5]);
        translate([wire_x - 0.6, 5, tip_shut - 0.65]) cube([1.2, 6, stroke + 1.3]);     // tip reaches the cam
        // bearing socket + race + ball loading port (underside)
        translate([0, 0, sock_z]) cylinder(r = sock_r, h = 20);
        translate([0, 0, race_z]) torus(sock_r - 0.05, race_d / 2 + 0.05);
        translate([0, 0, race_z]) rotate([90, 0, 0]) cylinder(d = race_d + 0.15, h = 20, $fn = 24);
    }
}

front();
