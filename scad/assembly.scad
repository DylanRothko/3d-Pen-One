// Fountain Pen — assembly preview (not for printing)
// Barrel mouth-up, section screwed fully home, cap locked on its bayonet.
use <section.scad>
use <barrel.scad>
use <cap.scad>
include <threads.scad>

cutaway  = false;
show_cap = true;
texture  = "none";   // [none, hammered, pebble, dunes, bark] — barrel + cap only; section stays smooth
$fn = 64;
barrel_len = 90;

module pen() {
    color("SteelBlue") translate([0, 0, barrel_len]) rotate([180, 0, 0]) barrel(texture);   // rotate, not mirror — mirror flips thread hand
    sec_base = barrel_len - joint_len;
    color("Goldenrod") translate([0, 0, sec_base]) section();
    if (show_cap)
        translate([0, 0, sec_base + joint_len + cap_mouth_gap]) rotate(-bay_turn) {   // locked position
            color("SteelBlue") cap(texture);
            color("DimGray") oring_dummy();
        }
}
if (cutaway) difference() { pen(); translate([0, -20, -1]) cube([40, 40, 200]); }
else pen();
