// ============================================================
//  Retractable pen — CARRIER
//  The nib unit screws into the front, the converter sits inside, the drive balls sit near the back.
//  Prints front end (nib thread) down.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module carrier() {     // front face at z = 0
    nt_h = iso_h_ext(0.5); nt_d = 7.5 + 0.2;
    difference() {
        union() {
            cylinder(r = core_r, h = car_len);
            for (a = [30, 150, 270]) rotate(a) translate([0, -1, 0]) cube([rib_r - 0.05, 2, car_len]);
            translate([0, 0, ball_off - 3.2]) cylinder(r = rib_r, h = 6.4);
        }
        translate([0, 0, -0.5]) thread_solid(nt_d, 0.5, 6, nt_h, 0.5 / 8, 1);
        translate([0, 0, -1]) cylinder(d = nt_d - 2 * nt_h + 0.01, h = 7);
        translate([0, 0, 5]) cylinder(r = 4.25, h = car_len);
        for (a = [0, 180]) rotate(a) translate([rib_r, 0, ball_off]) sphere(d = ball_d + 0.1, $fn = 40);
    }
}

carrier();
