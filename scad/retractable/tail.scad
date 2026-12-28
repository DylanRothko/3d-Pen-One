// ============================================================
//  Retractable pen — TAIL CAP
//  Screws into the back of the cam sleeve. Remove it to slide the nib unit out.
//  Prints thread end down, with a small support under the shoulder.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module tail() {
    difference() {
        union() {
            intersection() {
                translate([0, 0, sleeve_end - 5]) thread_solid(16.0, 0.75, 5.1, iso_h_ext(0.75), 0.75 / 8, 1);
                translate([0, 0, sleeve_end - 5]) cylinder(r1 = 7.5, r2 = 12.6, h = 5.1);
            }
            hull() {
                translate([0, 0, sleeve_end]) cylinder(r = rear_r, h = 3);
                translate([0, 0, tail_end - 3]) scale([1, 1, 0.5]) sphere(6);
            }
        }
        translate([0, 0, sleeve_end - 6]) cylinder(r = 6.3, h = conv_end + 1.2 - sleeve_end + 6);
        translate([0, 0, 0]) cylinder(r = 6.3, h = sleeve_end + 1);
        translate([0, 0, sleeve_end + 0.99]) cylinder(r1 = 6.3, r2 = 3, h = 3.3);      // self-supporting roof
    }
}

// print orientation
translate([0, 0, -(sleeve_end - 5)]) tail();
