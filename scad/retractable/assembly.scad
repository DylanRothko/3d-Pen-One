// ============================================================
//  Retractable pen — ASSEMBLY PREVIEW (not for printing)
//  Drag twist to run the mechanism; turn on cutaway to see inside.
// ============================================================
include <common.scad>
use <front.scad>
use <door.scad>
use <carrier.scad>
use <sleeve.scad>
use <tail.scad>

/* [View] */
twist   = 0;          // [-20:305]
cutaway = false;

// ---------- bought parts, for preview and collision checks ----------
module nib_unit() {      // conservative envelope; face at z = nib_len, tip at z = 0
    cylinder(r1 = 0.6, r2 = 4.5, h = 13); translate([0, 0, 13]) cylinder(r = 4.5, h = nib_len - 13);
    translate([0, 0, nib_len]) cylinder(r = hsg_r, h = 2);
    translate([0, 0, nib_len + 2]) cylinder(r = 3.7, h = hsg_bare - 2.1);
    translate([0, 0, nib_len + hsg_bare + 5.1]) cylinder(r = 3.75, h = conv_reach);
}
module pushrod() {       // shut position
    z0 = hinge_z - stroke / 2; y0 = hinge_y + crank * cos(door_ang / 2);
    translate([0, 0, 0]) { 
        translate([-1.5, y0, z0]) rotate([0, 90, 0]) cylinder(d = wire_d, h = wire_x + 1.5, $fn = 20);
        hull() { translate([wire_x, y0, z0]) sphere(d = wire_d, $fn = 20); translate([wire_x, wire_y, z0 + 8]) sphere(d = wire_d, $fn = 20); }
        translate([wire_x, wire_y, z0 + 8]) cylinder(d = wire_d, h = tip_shut - z0 - 8, $fn = 20);
        translate([wire_x, 7.15, tip_shut]) rotate([-90, 0, 0]) cylinder(d = wire_d, h = wire_y - 7.15 + 0.5, $fn = 20);
    }
}
module balls() for (a = [0, 180]) rotate(a) translate([rib_r, 0, ball_off]) sphere(d = ball_d, $fn = 32);

module pen(tw) {
    s = nib_out(tw);
    color("SteelBlue") front();
    color("Tomato") at_hinge(door_open(tw) - door_ang) door();
    color("Goldenrod") translate([0, 0, car_in - s]) carrier();
    color("Silver") translate([0, 0, car_in - s]) balls();
    color("LightGray") translate([0, 0, tip_in - s]) nib_unit();
    color("SlateGray") rotate(tw) sleeve();
    color("SteelBlue") rotate(tw + 100) tail();     // +100 = thread phase when screwed home
    color("White") translate([0, 0, wire_shift(tw)]) pushrod();
}

if (cutaway) difference() { pen(twist); translate([0, -30, -50]) cube([40, 60, 250]); }
else pen(twist);

echo(str("Length ", tail_end, " mm closed; nib shows ", travel - tip_in, " mm; max dia ", 2 * rear_r, "; grip ", 2 * grip_r,
         "; pushrod stroke ", stroke));
