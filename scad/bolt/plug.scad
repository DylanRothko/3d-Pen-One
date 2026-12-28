// ============================================================
//  Bolt-action pen — BOLT PLUG
//  Slides into the back of the carrier. The bolt screws into its captive M3 nut and pins the two
//  together; unscrew the bolt by its knob to change the cartridge.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module plug() difference() {
    cylinder(r = refill_r - 0.07, h = plug_len);
    translate([0, -2.6, plug_len / 2]) rotate([-90, 0, 0]) cylinder(d = bolt_d + 0.2, h = 10, $fn = 32);
    // M3 nut slides in from the back, one corner first, flats held by the slot sides; a drop of glue keeps it in
    hull() for (z = [plug_len / 2, plug_len + 5]) translate([0, -1.3, z]) rotate([-90, 0, 0]) rotate(30) cylinder(d = 5.6 / cos(30), h = 2.6, $fn = 6);
}
plug();
