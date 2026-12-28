// ============================================================
//  Bolt-action pen — CARRIER
//  Nib unit screws into the front, converter slides in from the back.
//  Side windows show the ink level and let you turn the converter knob.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module carrier() {     // front face at z = 0
    nt_h = iso_h_ext(0.5); nt_d = 7.5 + 0.2;
    difference() {
        union() { cylinder(r1 = car_r - 0.4, r2 = car_r, h = 0.6); translate([0, 0, 0.59]) cylinder(r = car_r, h = car_len - 0.59); }
        translate([0, 0, -0.5]) thread_solid(nt_d, 0.5, 6, nt_h, 0.5 / 8, 1);
        translate([0, 0, -1]) cylinder(d = nt_d - 2 * nt_h + 0.01, h = 7);
        translate([0, 0, 5]) cylinder(r = conv_r, h = car_len);
        // windows over the converter knob, pointed so they print without support
        for (a = [0, 180]) rotate(a) translate([0, 0, plug_off - 11]) rotate([0, 90, 0])
            linear_extrude(10) polygon([[8, -2.6], [8, 2.6], [-6, 2.6], [-8.6, 0], [-6, -2.6]]);
        // bolt hole
        translate([0, 0, bolt_off]) rotate([-90, 0, 0]) cylinder(d = bolt_d + 0.1, h = 10, $fn = 32);
    }
}
carrier();
