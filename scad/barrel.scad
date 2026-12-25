// ============================================================
//  Fountain Pen — BARREL (body)  v0.3  — optional texture
//  Female M11.5 x 0.75 at the mouth takes the section; hollow for the converter.
//
//  Orientation: z = 0 is the MOUTH (section end), z = barrel_len is the closed rear end.
//  Print mouth-up so the internal thread's axis is vertical.
//  All units mm.
// ============================================================

include <threads.scad>
include <textures.scad>

/* [Preview] */
cutaway      = false;

/* [Surface] */
texture      = "none";  // [none, hammered, pebble, dunes, bark]
$fn          = 96;

/* [Outer shape] */
barrel_len   = 90.0;
mouth_od     = seam_od; // OD at the section joint (shared with cap mouth, set in threads.scad)
max_od       = 14.5;    // thickest point
peak_z       = 22.0;    // where the thickest point sits, measured from the mouth
end_od       = 10.5;    // OD at the rear end
rise_shape   = 0.6;     // mouth -> peak easing (<1 flares fast at the mouth = thicker wall over the thread)
fall_shape   = 1.6;     // peak -> end easing exponent (>1 = stays fat longer, then tapers)
end_fillet   = 1.5;     // rounding on the rear end
edge_round   = 0.3;     // global softening of remaining sharp edges

/* [Mouth / thread] */
th_depth     = 5.5;     // female thread depth (section inserts joint_len = 5)
mouth_chamfer= 0.25;    // chamfer at the thread entry

/* [Ink cavity] */
cav_d        = 8.7;     // converter is 7.5 mm at its widest -> 0.6 radial clearance
rear_wall    = 2.0;     // solid material at the closed end (at the floor's tip)
floor_angle  = 120;     // included angle of the conical floor (180 = flat; 120 = shallow, loses little length)

/* [Fit check] */
// X = with the converter fitted to the nib unit: distance from the REAR END of the
// housing's thread to the REAR END of the converter. Measure and enter it here.
conv_reach   = 77.0;
nib_thread_from_section_base = 7.5;   // section.scad: nt_bot (rear end of nib thread above section base)
conv_clear   = 1.0;     // end clearance behind the converter

// ---------- derived ----------
f_major  = joint_major + 2 * joint_clr_f;            // female cutter major
f_h      = iso_h_ext(joint_pitch);
f_minor  = f_major - 2 * f_h;
cav_tip   = barrel_len - rear_wall;                         // tip of the conical floor
cone_h    = floor_angle >= 180 ? 0 : (cav_d / 2) / tan(floor_angle / 2);
cav_flat  = cav_tip - cone_h;                                // full-diameter depth from the mouth
need_depth= joint_len + (conv_reach - nib_thread_from_section_base) + conv_clear;

// ---------- outer profile ----------
function ease_cos(t) = (1 - cos(180 * t)) / 2;

function r_outer(z) =
    z <= peak_z
      ? let(t = pow(z / peak_z, rise_shape)) mouth_od / 2 + (max_od - mouth_od) / 2 * ease_cos(t)
      : let(t = (z - peak_z) / (barrel_len - peak_z)) max_od / 2 - (max_od - end_od) / 2 * pow(t, fall_shape);

module half_profile() {
    steps = 120;
    zf = barrel_len - end_fillet;                         // start of the rear fillet
    side = [ for (i = [0 : steps]) let(z = zf * i / steps) [r_outer(z), z] ];
    rc   = r_outer(zf) - end_fillet;                      // fillet center radius
    arc  = [ for (a = [10 : 10 : 90]) [rc + end_fillet * cos(a), zf + end_fillet * sin(a)] ];
    polygon(concat([[0, 0]], side, arc, [[0, barrel_len]]));
}

module outer_body() {
    rotate_extrude($fn = $fn)
        intersection() {
            // round the silhouette on the full mirrored outline so the axis stays clean
            offset(r = edge_round) offset(delta = -edge_round)
                union() { half_profile(); mirror([1, 0]) half_profile(); }
            translate([0, -1]) square([max_od, barrel_len + 2]);
        }
}

// inner radius along z — feeds the texture's wall guard
function r_inner(z) =
    z < th_depth                          ? f_major / 2 :
    z < th_depth + (f_minor - cav_d) / 2  ? f_minor / 2 - (z - th_depth) :
    z < cav_flat                          ? cav_d / 2 :
    z < cav_tip                           ? (cav_d / 2) * (cav_tip - z) / cone_h : 0;

module barrel_textured_body(name) {
    zf   = barrel_len - end_fillet;
    rc   = r_outer(zf) - end_fillet;
    nz   = ceil((zf - 0.3) / tex_dz);
    prof = concat(
        [[mouth_od / 2 - 0.3, 0, 0]],                                      // mouth edge chamfer
        [ for (i = [0 : nz]) let(z = 0.3 + (zf - 0.3) * i / nz) [r_outer(z), z, tex_mask(z, zf)] ],
        [ for (a = [10 : 10 : 90]) [rc + end_fillet * cos(a), zf + end_fillet * sin(a), 0] ]);
    tex_revolve(prof, name, max_od, function(z) r_inner(z));
}

// ---------- barrel ----------
module barrel(texture = texture) {
    difference() {
        if (texture == "none") outer_body(); else barrel_textured_body(texture);

        // female joint thread (cutter overruns out of the mouth)
        translate([0, 0, -0.5])
            thread_solid(f_major, joint_pitch, th_depth + 0.5, f_h, joint_pitch / 8, joint_starts);
        translate([0, 0, -0.5]) cylinder(d = f_minor + 0.01, h = th_depth + 0.5);
        // entry chamfer
        translate([0, 0, -0.01])
            cylinder(d1 = f_major + 2 * mouth_chamfer, d2 = f_major - 0.2, h = mouth_chamfer + 0.1);

        // 45° step from thread minor down to the cavity (prints without overhang mouth-up)
        translate([0, 0, th_depth - 0.01])
            cylinder(d1 = f_minor, d2 = cav_d, h = (f_minor - cav_d) / 2 + 0.01);
        // converter cavity
        translate([0, 0, th_depth]) cylinder(d = cav_d, h = cav_flat - th_depth);
        // conical floor
        if (cone_h > 0)
            translate([0, 0, cav_flat - 0.01]) cylinder(d1 = cav_d, d2 = 0, h = cone_h + 0.01);
    }
}

if (cutaway)
    difference() { barrel(texture); translate([0, -20, -1]) cube([40, 40, barrel_len + 2]); }
else
    barrel(texture);

// ---------- sanity numbers ----------
echo(str("Female thread: major ", f_major, "  minor ", f_minor, "  depth ", th_depth));
echo(str("Wall over thread at mouth: ", (mouth_od - f_major) / 2,
         " mm   at thread bottom: ", (2 * r_outer(th_depth) - f_major) / 2, " mm"));
echo(str("Cavity: Ø", cav_d, ", full diameter to ", cav_flat, " mm from the mouth"));
echo(str("Wall at end of cavity: ", (2 * r_outer(cav_flat) - cav_d) / 2, " mm"));
echo(str("Converter fit: needs ", need_depth, " mm, have ", cav_flat, " mm  -> ",
         cav_flat >= need_depth ? "OK" : str("SHORT by ", need_depth - cav_flat, " mm — lengthen barrel_len")));
echo(str("Max conv_reach this barrel accepts: ",
         cav_flat - joint_len - conv_clear + nib_thread_from_section_base, " mm"));
echo(str("Step at joint (section → barrel mouth): ", (mouth_od - joint_major) / 2, " mm per side"));
