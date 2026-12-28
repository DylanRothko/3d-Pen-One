// ============================================================
//  Bolt-action pen — BOLT KNOB
//  Screws onto the top of the bolt. Lock with a drop of glue.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

knob_h = 4.6;
module knob() difference() {
    union() {
        cylinder(d1 = 4.6, d2 = 6.6, h = 1.2);
        translate([0, 0, 1.19]) cylinder(d = 6.6, h = knob_h - 2);
        translate([0, 0, knob_h - 0.82]) cylinder(d1 = 6.6, d2 = 5, h = 0.82);
    }
    translate([0, 0, -1]) cylinder(d = 2.6, h = knob_h, $fn = 32);
    for (a = [0 : 30 : 330]) rotate(a) translate([3.55, 0, 1]) cylinder(r = 0.5, h = 5, $fn = 16);
}
// print orientation
translate([0, 0, knob_h]) rotate([180, 0, 0]) knob();
