// ============================================================
//  Bolt-action pen — BARREL
//  Plain tube with the gated bolt slot, magnet pockets and tail thread.
//  The slot runs out the back so the nib cartridge can slide out.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

write_a = 90;                       // bolt sits on top of the pen when in a gate
slide_a = write_a - gate_turn;      // and moves along this line between gates
gates   = [0, s_short, travel];     // stowed, short, full

module _peg(a, z) rotate(a) translate([3, 0, z]) rotate([0, 90, 0]) cylinder(d = slot_w, h = 6, $fn = 32);
module gated_slot() {
    hull() { _peg(slide_a, bolt_in - travel); _peg(slide_a, barrel_end + 5); }
    for (g = gates) for (i = [0 : 5]) hull() {
        _peg(slide_a + gate_turn * i / 6, bolt_in - g); _peg(slide_a + gate_turn * (i + 1) / 6, bolt_in - g); }
}
module barrel() {
    difference() {
        translate([0, 0, split_z]) cylinder(r = body_r, h = barrel_end - split_z);
        translate([0, 0, split_z - 1]) cylinder(r = bore_r, h = barrel_end);
        translate([0, 0, split_z - 1]) cylinder(r = ring_r, h = spigot + ring_gap + 1);
        // 45 degree roof over the O-ring step
        translate([0, 0, split_z + spigot + ring_gap - 0.01]) cylinder(r1 = bore_r + 0.35, r2 = bore_r, h = 0.35);
        gated_slot();
        for (g = gates) rotate(write_a + mag_a) translate([4.87, 0, bolt_in - g]) rotate([0, 90, 0]) cylinder(d = mag_d + 0.1, h = 4, $fn = 40);
        translate([0, 0, barrel_end - 5]) thread_solid(2 * tail_r, 0.75, 6, iso_h_ext(0.75), 0.75 / 8, 1);
    }
}
// print orientation
translate([0, 0, -split_z]) barrel();
