// ============================================================
//  RETRACTABLE FOUNTAIN PEN — v0.1 concept
//  One twist of the rear barrel runs everything from one printed cam sleeve:
//     1. a wire pushrod swings the nose door ("eyelid") open
//     2. two 3 mm steel balls in helical tracks drive the nib out
//     3. the tracks go flat (dwell), so writing pressure cannot push the nib back
//  Twisting back reverses the order. The pushrod wire is also the click spring.
//
//  Frame: z = distance BACK from the nose tip. +y = spine side (top of the pen).
//  Nib points toward -z. twist: 0 = closed, tw_end = writing, tw_eject = nib unit slides out the back.
// ============================================================
include <threads.scad>

/* [View] */
part    = "assembly"; // [assembly, front, door, carrier, sleeve, tail]
twist   = 0;          // [-20:305]
cutaway = false;
$fn     = 72;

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

// ============================================================
//  Door — curved like the bore wall, so it stows beside the nib when open.
//  Modelled in the OPEN pose.
// ============================================================
door_R = 7; door_t = 1.0; door_top = 5.05;      // trough radius, thickness, inner crest height
door_clip = 5.6;                                // half width / shut outline radius
module trough(r, z0, z1) translate([0, door_top - door_R, z0]) cylinder(r = r, h = z1 - z0, $fn = 120);
module door() {
    difference() {
        union() {
            intersection() {
                difference() { trough(door_R + door_t, -2, hinge_z - 0.2); trough(door_R, -3, hinge_z + 1); }
                translate([-10, 0.6, -3]) cube([20, 20, 30]);
                at_hinge(door_ang) translate([0, 0, -20]) cylinder(r = door_clip, h = 60);
            }
            // knuckle + lever
            translate([-1.0, 0, 0]) rotate([90, 0, 90]) linear_extrude(2.0) {
                hull() { translate([hinge_y, hinge_z]) circle(1.05, $fn = 32);
                         translate([door_top + 0.5, hinge_z - 2.2]) circle(0.5, $fn = 24); }
                hull() { translate([hinge_y, hinge_z]) circle(1.05, $fn = 32);
                         translate([hinge_y + crank * cos(door_ang / 2), hinge_z + crank * sin(door_ang / 2)]) circle(0.95, $fn = 32); }
            }
        }
        translate([-5, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(d = wire_d + 0.1, h = 10, $fn = 24);
        // slotted eye: the wire runs straight while the lever swings through an arc
        hull() for (c = [crank - 0.35, crank + 0.05])
            translate([-5, hinge_y + c * cos(door_ang / 2), hinge_z + c * sin(door_ang / 2)]) rotate([0, 90, 0]) cylinder(d = wire_d + 0.1, h = 10, $fn = 24);
    }
}

// everything ahead of the shut door's gasket face
module ahead_of_seal() shut() difference() {
    translate([-12, -0.2, -40]) cube([24, 40, 80]);
    trough(door_R - gasket_t, -50, 50);
}
module gasket() difference() {      // soft sheet, OPEN pose
    intersection() {
        difference() { trough(door_R + 0.01, -2, hinge_z - 0.2); trough(door_R - gasket_t - 0.05, -3, hinge_z + 1); }
        translate([-10, 0.6, -3]) cube([20, 20, 30]);
        at_hinge(door_ang) translate([0, 0, -20]) cylinder(r = door_clip, h = 60);
    }
}

// ============================================================
//  Front body — nose, grip, spine, bearing socket
// ============================================================
module front() {
    difference() {
        union() {
            rotate_extrude() polygon([[0, 0], [6.9, 0], [7.4, 0.6], [8.0, 9], [8.0, 15], [grip_r, 22], [grip_r, 48],
                                      [rear_r, 76], [rear_r, joint_z], [0, joint_z]]);
            // spine: carries the pushrod, stops the pen rolling
            hull() {
                translate([-3, 0, 9])  cube([6, 7.8, 1]);
                translate([-3, 0, 13]) cube([6, spine_y, 1]);
                translate([-3, 0, joint_z - 1]) cube([6, spine_y, 1]);
            }
        }
        // nib bore, then splined carrier bore
        translate([0, 0, -1]) cylinder(r = nose_bore, h = 40);
        translate([0, 0, 17.4]) cylinder(r = core_r + clr, h = 80);
        for (a = [30, 150, 270]) rotate(a) translate([0, -1 - clr, 17.4]) cube([rib_r + clr, 2 + 2 * clr, 80]);
        // door chamber: everything ahead of the shut door's inner face
        intersection() {
            translate([0, 0, -1]) cylinder(r = 6.95, h = 30);
            ahead_of_seal();
            translate([-10, -10, -1]) cube([20, 20, hinge_z + 3.2]);
        }
        // knuckle + lever slot
        intersection() { translate([-1.25, 4, hinge_z - 4.5]) cube([2.5, 8, 7.6]); ahead_of_seal(); }
        translate([-1.25, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(r = 1.2, h = 2.5, $fn = 40);
        translate([-1.25, hinge_y, hinge_z - 3.4]) cube([2.5, 5, 6.5]);
        translate([-5.5, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(d = wire_d + 0.05, h = 11, $fn = 24);
        // room for the wire's cross leg
        translate([-1.9, wire_y - 0.85, hinge_z - 2.2]) cube([4.1, 4, 4.4]);
        // pushrod channel: narrow mouth over the grip snaps the wire in, open at the rear so it can flex
        translate([wire_x - 0.6, wire_y - 0.55, hinge_z]) cube([1.2, 1.12, joint_z - hinge_z - 5]);
        translate([wire_x - 0.6, wire_y - 0.95, hinge_z]) cube([1.2, 1, 11]);      // wire dips to the lever here
        translate([wire_x - 0.42, wire_y, hinge_z]) cube([0.84, 4, 50]);
        translate([wire_x - 0.6, wire_y, 58]) cube([1.2, 4, 28.5]);
        translate([wire_x - 0.6, 5, tip_shut - 0.65]) cube([1.2, 6, stroke + 1.3]);     // tip reaches the cam
        // bearing socket + race + ball loading port (underside)
        translate([0, 0, sock_z]) cylinder(r = sock_r, h = 20);
        translate([0, 0, race_z]) torus(sock_r - 0.05, race_d / 2 + 0.05);
        translate([0, 0, race_z]) rotate([90, 0, 0]) cylinder(d = race_d + 0.15, h = 20, $fn = 24);
    }
}

// ============================================================
//  Carrier — nib unit screws in the front, converter sits inside, balls near the back
// ============================================================
module carrier() {     // front face at z = 0
    nt_h = iso_h_ext(0.5); nt_d = 7.5 + 0.2;
    difference() {
        union() {
            cylinder(r = core_r, h = car_len);
            for (a = [30, 150, 270]) rotate(a) translate([0, -1, 0]) cube([rib_r - 0.05, 2, car_len]);
            translate([0, 0, ball_off - 3.2]) cylinder(r = rib_r, h = 6.4);
        }
        translate([0, 0, -0.5]) thread_solid(nt_d, 0.5, 6, nt_h, 0.5 / 8, 1);
        translate([0, 0, -1]) cylinder(d = nt_d - 2 * nt_h + 0.01, h = 7);
        translate([0, 0, 5]) cylinder(r = 4.25, h = car_len);
        for (a = [0, 180]) rotate(a) translate([rib_r, 0, ball_off]) sphere(d = ball_d + 0.1, $fn = 40);
    }
}

// ============================================================
//  Cam sleeve = rear barrel
// ============================================================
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

module tail() {
    difference() {
        union() {
            intersection() {
                translate([0, 0, sleeve_end - 5]) thread_solid(16.0, 0.75, 5.1, iso_h_ext(0.75), 0.75 / 8, 1);
                translate([0, 0, sleeve_end - 5]) cylinder(r1 = 7.5, r2 = 12.6, h = 5.1);
            }
            hull() {
                translate([0, 0, sleeve_end]) cylinder(r = rear_r, h = 3);
                translate([0, 0, tail_end - 3]) scale([1, 1, 0.5]) sphere(6);
            }
        }
        translate([0, 0, sleeve_end - 6]) cylinder(r = 6.3, h = conv_end + 1.2 - sleeve_end + 6);
        translate([0, 0, 0]) cylinder(r = 6.3, h = sleeve_end + 1);
        translate([0, 0, sleeve_end + 0.99]) cylinder(r1 = 6.3, r2 = 3, h = 3.3);      // self-supporting roof
    }
}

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

if (part == "assembly") {
    if (cutaway) difference() { pen(twist); translate([0, -30, -50]) cube([40, 60, 250]); }
    else pen(twist);
}
// print orientation
if (part == "front")   front();
if (part == "door")    door();
if (part == "carrier") carrier();
if (part == "sleeve")  translate([0, 0, sleeve_end]) rotate([180, 0, 0]) sleeve();
if (part == "tail")    translate([0, 0, tail_end]) rotate([180, 0, 0]) tail();
// raw (assembled-frame) parts for the collision checker
if (part == "_sleeve") sleeve();
if (part == "_tail")   tail();
if (part == "_nib")    nib_unit();
if (part == "_wire")   pushrod();
if (part == "_balls")  balls();
if (part == "_gasket") gasket();
if (part == "_track")  drive_track(0);
if (part == "_sweep")  door_track();
if (part == "_motion") {
    cube(1);
    echo(MOTION = [ for (t = [tw_eject : 5 : tw_end]) [t, nib_out(t), door_open(t) - door_ang, wire_shift(t)] ]);
    echo(CONST = [car_in, tip_in, hinge_y, hinge_z]);
}
echo(str("Length ", tail_end, " mm closed; nib shows ", travel - tip_in, " mm; max dia ", 2 * rear_r, "; grip ", 2 * grip_r,
         "; pushrod stroke ", stroke));
