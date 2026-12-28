// ============================================================
//  Bolt-action pen — ASSEMBLY PREVIEW (not for printing)
//  Drag "drive" to work the bolt; turn on cutaway to see inside.
// ============================================================
include <common.scad>
use <grip.scad>
use <door.scad>
use <barrel.scad>
use <carrier.scad>
use <plug.scad>
use <knob.scad>
use <tail.scad>

/* [View] */
drive   = 0;          // [0:100]  0 = stowed, 100 = locked at full reach
cutaway = false;

// drive 0-15: bolt out of the stowed gate, 15-85: slide forward, 85-100: into the full gate
function _c(x) = min(1, max(0, x));
function slide(d) = travel * _c((d - 15) / 70);
function turn(d)  = gate_turn * (1 - _c(d / 15) + _c((d - 85) / 15));
// nib tip clears the door's way: preview value, the real door just rides on the nib
function swing(s) = door_ang * _c((s - 1) / 11);

module nib_unit() {      // conservative envelope; tip at z = 0
    cylinder(r1 = 0.6, r2 = 4.5, h = 13); translate([0, 0, 13]) cylinder(r = 4.5, h = nib_len - 13);
    translate([0, 0, nib_len]) cylinder(r = hsg_r, h = 2);
    translate([0, 0, nib_len + 2]) cylinder(r = 3.7, h = hsg_bare - 2.1);
    translate([0, 0, nib_len + hsg_bare + 5.1]) cylinder(r = 3.75, h = refill_reach);
}
module bolt() rotate([-90, 0, 0]) translate([0, 0, -2]) cylinder(d = bolt_d, h = 12, $fn = 32);
module magnets() for (g = [0, s_short, travel]) rotate(90 + mag_a) translate([4.89, 0, bolt_in - g]) rotate([0, 90, 0]) cylinder(d = mag_d, h = mag_t, $fn = 40);

module pen(d) {
    s = slide(d);
    color("SteelBlue") grip();
    color("Tomato") door(swing(s));
    color("SlateGray") barrel();
    color("SlateGray") tail();
    color("Silver") magnets();
    rotate(turn(d) - gate_turn) translate([0, 0, -s]) {
        color("LightGray") translate([0, 0, tip_in]) nib_unit();
        color("Goldenrod") translate([0, 0, car_in]) carrier();
        color("SteelBlue") translate([0, 0, car_in + plug_off]) plug();
        translate([0, 0, bolt_in]) { color("Silver") bolt();
            color("Tomato") translate([0, body_r + 0.2, 0]) rotate([-90, 0, 0]) knob(); }
    }
}
if (cutaway) difference() { pen(drive); translate([0, -30, -50]) cube([40, 60, 260]); }
else pen(drive);

echo(str("Length ", barrel_end + 1.99 + 0.45 * (body_r - 0.15), " mm; barrel dia ", 2 * body_r, "; nose dia ", 2 * nose_r, "; nib travel ", travel));
echo(CONST = [travel, s_short, gate_turn, car_in, tip_in, plug_off, bolt_in, body_r, hinge_y, hinge_z, door_ang]);
