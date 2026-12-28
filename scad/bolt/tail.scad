// ============================================================
//  Bolt-action pen — TAIL CAP
//  Closes the back of the barrel and the open end of the slot.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

module tail() {
    intersection() {
        translate([0, 0, barrel_end - 4.5]) thread_solid(2 * tail_r - 0.2, 0.75, 4.6, iso_h_ext(0.75), 0.75 / 8, 1);
        translate([0, 0, barrel_end - 4.5]) cylinder(r1 = tail_r - 0.6, r2 = tail_r + 4, h = 4.6);
    }
    translate([0, 0, barrel_end]) cylinder(r1 = body_r, r2 = body_r - 0.15, h = 2);
    translate([0, 0, barrel_end + 1.99]) scale([1, 1, 0.45]) intersection() {
        sphere(body_r - 0.15); cylinder(r = 10, h = 10); }
}
// print orientation
translate([0, 0, -(barrel_end - 4.5)]) tail();
