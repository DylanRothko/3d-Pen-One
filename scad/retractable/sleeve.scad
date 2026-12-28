// ============================================================
//  Retractable pen — CAM SLEEVE
//  The rear barrel you twist: drive-ball tracks, door cam and bearing neck in one part.
//  Prints tail end down.
//  Dimensions shared between parts live in common.scad.
// ============================================================
include <common.scad>

function _steps(a, b, d) = [ for (i = [0 : ceil((b - a) / d)]) a + (b - a) * i / ceil((b - a) / d) ];
module drive_track(a0) {
    tws = _steps(tw_eject, tw_end, 3); rr = ball_d / 2 + 0.16;
    theta_sweep([ for (i = [len(tws) - 1 : -1 : 0]) let(t = tws[i])
                    [a0 - t, ball_in - nib_out(t), _pscale(nib_out(t - 0.5), nib_out(t + 0.5), 1, rib_r), 0] ],
                [ for (k = [0 : 19]) [rib_r + rr * cos(-18 * k), rr * sin(-18 * k)] ]);
    for (t = [tw_eject, tw_end]) rotate(a0 - t) translate([rib_r, 0, ball_in - nib_out(t)]) sphere(rr, $fn = 32);
    rotate(a0 - tw_eject) translate([rib_r, 0, ball_in]) cylinder(r = rr, h = 20, $fn = 24);       // way out the back
}
click = 0.2;                                                             // dimple depth at each end
function _dip(t) = -click * max(_c(1 - abs(t) / 5), _c(1 - abs(t - tw_end + 6) / 5));
module door_track() {
    a0 = atan2(wire_y - 1, wire_x); w = wire_d / 2 + 0.1; fl = 7.1;
    tws = _steps(tw_eject - 5, tw_end + 5, 1.25);
    // the wire tip is not exactly radial: a0 is its angle where it meets the groove
    theta_sweep([ for (i = [len(tws) - 1 : -1 : 0]) let(t = tws[i])
                    [a0 - t, tip_shut + wire_shift(t), _pscale(wire_shift(t - 0.5), wire_shift(t + 0.5), 1, 7.4), _dip(t)] ],
                [[fl, w], [9, w], [9, -w], [fl, -w]]);
}
module sleeve() {
    difference() {
        union() {
            translate([0, 0, sock_z + 0.3]) cylinder(r = sock_r - clr, h = joint_z - sock_z);
            translate([0, 0, joint_z + 0.2]) cylinder(r = rear_r, h = sleeve_end - joint_z - 0.2);
        }
        translate([0, 0, 70]) cylinder(r = rib_r + rot_clr, h = 80);
        drive_track(0); drive_track(180);
        door_track();
        translate([0, 0, ring_z]) difference() { translate([0, 0, -0.6]) cylinder(r = 9, h = 1.2); translate([0, 0, -1]) cylinder(r = 6.95, h = 2); }
        translate([0, 0, race_z]) torus(sock_r - 0.05, race_d / 2 + 0.05);
        // tail thread + seat for the 16 x 1 O-ring
        translate([0, 0, sleeve_end - 6]) thread_solid(16.2, 0.75, 7, iso_h_ext(0.75), 0.75 / 8, 1);
        translate([0, 0, sleeve_end - 0.75]) cylinder(r1 = 8.1, r2 = 8.86, h = 0.76);
        // grip flutes
        for (a = [0 : 15 : 345]) rotate(a) translate([rear_r + 0.75, 0, joint_z + 3]) cylinder(r = 1, h = sleeve_end - joint_z - 8, $fn = 20);
    }
}

// print orientation
translate([0, 0, sleeve_end]) rotate([180, 0, 0]) sleeve();
