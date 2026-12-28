// ============================================================
//  Retractable pen — shared dimensions, motion laws and helpers
//  Every part file includes this, so mating features stay in sync. Renders nothing itself.
//
//  Frame: z = distance BACK from the nose tip. +y = spine side (top of the pen).
//  Nib points toward -z. twist: 0 = closed, tw_end = writing, tw_eject = nib unit slides out the back.
// ============================================================
include <../threads.scad>

$fn = 72;

/* [Bought parts] */
ball_d    = 3.0;      // 2x drive balls
race_d    = 2.0;      // barrel bearing balls
wire_d    = 1.0;      // music wire: pushrod and hinge pin
nib_len   = 22.75;    // nib + feed beyond the housing face
hsg_bare  = 12.5;     // housing length ahead of its M7.5 x 0.5 thread
hsg_r     = 4.5;      // widest bare housing radius
conv_reach = 77;      // rear of housing thread -> rear of converter (as in barrel.scad)

/* [Motion] */
travel   = 33;
tw_eject = -20;
tw_door  = 50;        // door finished opening, nib starts
tw_out   = 280;       // nib fully out
tw_end   = 305;       // end of dwell
door_ang = 60;        // door swing

/* [Clearances] */
clr      = 0.10;      // sliding, radial
rot_clr  = 0.15;      // carrier inside the rotating sleeve
gasket_t = 0.5;       // soft sheet (silicone / TPU) glued to the door's inner face

/* [Radii] */
nose_bore = 4.85;
grip_r    = 7.5;
core_r    = 5.4;      // carrier tube
rib_r     = 6.1;      // carrier splines + ball centre radius
sock_r    = 7.8;      // bearing socket in the front body
rear_r    = 9.4;
spine_y   = 9.9;

/* [Stations along z] */
tip_in   = 15.5;      // nib tip when retracted
hinge_z  = 14;
hinge_y  = 6.6;
crank    = 2.2;       // door lever, hinge -> wire
wire_x   = 1.5;
wire_y   = 8.8;
sock_z   = 79;        // front of bearing socket
joint_z  = 92;        // front body ends / sleeve full diameter starts
ring_z   = 80.7;      // 14 x 1 O-ring
race_z   = 88.4;
ball_out = 95;        // drive-ball station, nib out
sleeve_end = 137;
tail_end = 146;

/* [Door shape] */
door_R = 7; door_t = 1.0; door_top = 5.05;      // trough radius, thickness, inner crest height
door_clip = 5.6;                                // half width / shut outline radius
module trough(r, z0, z1) translate([0, door_top - door_R, z0]) cylinder(r = r, h = z1 - z0, $fn = 120);

// ---------- derived ----------
car_in   = tip_in + nib_len + hsg_bare;     // carrier front face, retracted
ball_off = ball_out - (car_in - travel);    // ball position along the carrier
ball_in  = ball_out + travel;
car_len  = ball_off + 3.2;
stroke   = 2 * crank * sin(door_ang / 2);   // pushrod stroke
tip_shut = 82.7;                            // wire tip station, door shut
conv_end = car_in + 5 + conv_reach;
assert(conv_end + 1 < tail_end - 2, "Converter hits the tail cap");

// ---------- motion laws ----------
function _c(x) = min(1, max(0, x));
function _bl(t, b = 0.12) =                 // constant speed with rounded ends
    let(v = 1 / (1 - b)) t < b ? v * t * t / (2 * b) : t > 1 - b ? 1 - v * (1 - t) * (1 - t) / (2 * b) : v * (t - b / 2);
function door_open(tw) = door_ang * _bl(_c((tw - 6) / (tw_door - 10)));  // 0 = shut
function nib_out(tw)   = travel * _bl(_c((tw - tw_door) / (tw_out - tw_door)));
function wire_shift(tw) = crank * (sin(door_ang / 2) - sin(door_ang / 2 - door_open(tw)));

// ---------- helpers ----------
// Sweep a closed (r, z) profile along a list of [theta, z, z_scale, dr]
module theta_sweep(path, prof) {
    n = len(prof); m = len(path);
    pts = [ for (p = path) for (q = prof) let(r = q[0] + p[3]) [r * cos(p[0]), r * sin(p[0]), p[1] + q[1] * p[2]] ];
    polyhedron(points = pts, convexity = 12, faces = concat(
        [ for (i = [0 : m - 2]) for (j = [0 : n - 1]) let(k = (j + 1) % n)
            each [[i * n + j, (i + 1) * n + k, i * n + k], [i * n + j, (i + 1) * n + j, (i + 1) * n + k]] ],
        [[ for (j = [0 : n - 1]) j ]], [[ for (j = [n - 1 : -1 : 0]) (m - 1) * n + j ]]));
}
function _pscale(f0, f1, dth, r) = let(s = (f1 - f0) / (dth * PI / 180 * r)) sqrt(1 + s * s);
module torus(R, r) rotate_extrude() translate([R, 0]) circle(r, $fn = 20);
module at_hinge(a) translate([0, hinge_y, hinge_z]) rotate([a, 0, 0]) translate([0, -hinge_y, -hinge_z]) children();
module shut() at_hinge(-door_ang) children();   // open pose -> shut pose

// everything ahead of the shut door's gasket face
module ahead_of_seal() shut() difference() {
    translate([-12, -0.2, -40]) cube([24, 40, 80]);
    trough(door_R - gasket_t, -50, 50);
}
