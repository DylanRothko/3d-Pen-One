// ============================================================
//  Bolt-action pen — BOLT PLUG
//  Slides into the back of the carrier. The bolt screws into it and pins the two together.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module plug() difference() {
    cylinder(r = conv_r - 0.07, h = plug_len);
    translate([0, -2.6, plug_len / 2]) rotate([-90, 0, 0]) cylinder(d = 2.6, h = 10, $fn = 32);     // cut an M3 thread, or let the screw form it
}
plug();
