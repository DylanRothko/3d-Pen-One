// ============================================================
//  Fountain Pen — CAP  v0.3  (bayonet slots in the mouth, optional texture)
//  3 J-slots recessed inside the cap mouth catch the lugs at the base of the
//  section's grip: push on, twist 45° clockwise looking down at the top of the
//  cap (same motion as closing a jar lid), click. Locking turns the same way
//  the section tightens into the barrel, so capping never loosens the section.
//  A 9.5 x 1.0 nitrile O-ring in the cap
//  presses on the section's nib face: it's the detent spring AND the seal
//  that keeps the nib from drying out.
//
//  Orientation: z = 0 is the cap MOUTH, z = cap_len is the closed finial.
//  Print finial-down / mouth-up. All units mm.
// ============================================================

include <threads.scad>
include <textures.scad>

/* [Preview] */
cutaway      = false;

/* [Surface] */
texture      = "none";  // [none, hammered, pebble, dunes, bark]
$fn          = 96;

/* [Nib envelope, measured from the section's nib face] */
nib_len      = 22.75;   // nib + feed protrusion beyond the section
nib_w        = 9.0;     // widest point
nib_clr_tip  = 1.5;     // air past the nib tip
cav_extra    = 10.0;    // extra cavity length beyond what the nib needs (added to the full-width run)
nib_wide_len = 12.0 + cav_extra;    // run the full-width cavity this far before tapering
nib_tip_cav  = 5.5;     // cavity diameter at the far end

/* [Outer shape] */
max_od       = 14.5;
peak_z       = 13.0;    // thickest point, from the mouth (mirrors the barrel's flare)
end_od       = 10.0;    // finial diameter before rounding
rise_shape   = 0.6;     // same easing as the barrel so the capped pen reads as one shape
fall_shape   = 1.6;
end_fillet   = 3.0;     // domed finial
edge_round   = 0.3;
end_wall     = 3.0;     // solid past the nib cavity

/* [Mouth / O-ring] */
mouth_chamfer = 0.15;   // kept small: only ~0.7 mm of wall stands behind the bayonet slots
oring_pocket_d = oring_id + 2 * oring_cs - 0.1;  // light radial squeeze keeps the ring in when uncapped
oring_pocket_h = 0.5;                            // ring stands 0.5 proud of the pocket

// ---------- frame transfer: section -> cap ----------
// When locked, the cap mouth sits cap_mouth_gap above the barrel face (= section z joint_len).
sec_to_cap  = joint_len + cap_mouth_gap;                   // section z = cap z + sec_to_cap
seat_z      = pen_section_len + cap_seat_gap - sec_to_cap;  // O-ring seat face in the cap
nib_face_z  = pen_section_len - sec_to_cap;                 // section nib face, locked
tip_z       = nib_face_z + nib_len;
cav_end     = tip_z + nib_clr_tip + cav_extra;
cap_len     = cav_end + end_wall;
nib_cav_d   = nib_w + 1.1;

// ---------- outer profile (same family as the barrel) ----------
function ease_cos(t) = (1 - cos(180 * t)) / 2;
function r_outer(z) =
    z <= peak_z
      ? let(t = pow(z / peak_z, rise_shape)) seam_od / 2 + (max_od - seam_od) / 2 * ease_cos(t)
      : let(t = (z - peak_z) / (cap_len - peak_z)) max_od / 2 - (max_od - end_od) / 2 * pow(t, fall_shape);

module half_profile() {
    steps = 120;
    zf = cap_len - end_fillet;
    side = [ for (i = [0 : steps]) let(z = zf * i / steps) [r_outer(z), z] ];
    rc   = r_outer(zf) - end_fillet;
    arc  = [ for (a = [10 : 10 : 90]) [rc + end_fillet * cos(a), zf + end_fillet * sin(a)] ];
    polygon(concat([[0, 0]], side, arc, [[0, cap_len]]));
}

module outer_body() {
    rotate_extrude($fn = $fn)
        intersection() {
            offset(r = edge_round) offset(delta = -edge_round)
                union() { half_profile(); mirror([1, 0]) half_profile(); }
            translate([0, -1]) square([max_od, cap_len + 2]);
        }
}

// inner radius along z — feeds the texture's wall guard
cone_len = cav_end - seat_z - nib_wide_len - nib_tip_cav / 2;
function r_inner(z) =
    z < slot_top + 0.3            ? bay_slot_r :          // bayonet slot band
    z < seat_z - oring_pocket_h   ? cap_bore / 2 :
    z < seat_z                    ? oring_pocket_d / 2 :
    z < seat_z + nib_wide_len     ? nib_cav_d / 2 :
    z < seat_z + nib_wide_len + cone_len
        ? nib_cav_d / 2 - (nib_cav_d - nib_tip_cav) / 2 * (z - seat_z - nib_wide_len) / cone_len :
    z < cav_end                   ? (nib_tip_cav / 2) * (cav_end - z) / (nib_tip_cav / 2) : 0;

module cap_textured_body(name) {
    zf   = cap_len - end_fillet;
    rc   = r_outer(zf) - end_fillet;
    nz   = ceil((zf - 0.3) / tex_dz);
    prof = concat(
        [[seam_od / 2 - 0.3, 0, 0]],
        [ for (i = [0 : nz]) let(z = 0.3 + (zf - 0.3) * i / nz) [r_outer(z), z, tex_mask(z, zf)] ],
        [ for (a = [10 : 10 : 90]) [rc + end_fillet * cos(a), zf + end_fillet * sin(a), 0] ]);
    tex_revolve(prof, name, max_od, function(z) r_inner(z));
}

// ---------- cap ----------
// J-slot, swept along the path of the lug centre in the cap frame:
// entry channel up from the mouth -> ramp (lug climbs = cap drawn toward the barrel)
// -> detent pocket (lug drops back as the O-ring pushes the cap toward the nib).
// The lug bears on the slot's LOWER face (the lip), so the cutter centre sits clr_a above it.
module _slot_block(r0, r1, w, h) translate([r0, -w / 2, -h / 2]) cube([r1 - r0, w, h]);

function slot_path() =
    let(steps = ceil(bay_turn / 2))
    concat([[0, -1.5]],                                                   // open to the mouth
           [ for (i = [0 : steps]) [bay_turn * i / steps,                  // lug moves +θ as cap turns −θ
                                    bay_lug_start + bay_ramp * i / steps] ],
           [[bay_turn, bay_lug_lock]]);                                    // detent pocket

slot_top = bay_lug_low + bay_clr_a + (bay_lug_h + 2 * bay_clr_a) / 2;     // highest point any slot reaches

module bayonet_slots() {
    w = bay_lug_w + 2 * bay_clr_c;
    h = bay_lug_h + 2 * bay_clr_a;
    p = slot_path();
    for (k = [0 : bay_n - 1]) rotate(k * 360 / bay_n)
        for (i = [0 : len(p) - 2]) hull()
            for (q = [p[i], p[i + 1]])
                translate([0, 0, q[1] + bay_clr_a]) rotate(q[0]) _slot_block(cap_bore / 2 - 0.3, bay_slot_r, w, h);
}

module cap(texture = texture) {
    difference() {
        if (texture == "none") outer_body(); else cap_textured_body(texture);
        // grip bore + mouth chamfer
        translate([0, 0, -0.01]) cylinder(d = cap_bore, h = seat_z - oring_pocket_h + 0.02);
        translate([0, 0, -0.01])
            cylinder(d1 = cap_bore + 2 * mouth_chamfer, d2 = cap_bore - 0.02, h = mouth_chamfer + 0.01);
        // O-ring pocket (floor = seat face)
        translate([0, 0, seat_z - oring_pocket_h - 0.01]) cylinder(d = oring_pocket_d, h = oring_pocket_h + 0.01);
        // nib cavity: full width, then taper, then 45° roof (prints without overhang finial-down)
        translate([0, 0, seat_z - 0.01]) cylinder(d = nib_cav_d, h = nib_wide_len + 0.01);
        translate([0, 0, seat_z + nib_wide_len - 0.01])
            cylinder(d1 = nib_cav_d, d2 = nib_tip_cav, h = cav_end - seat_z - nib_wide_len - nib_tip_cav / 2 + 0.01);
        translate([0, 0, cav_end - nib_tip_cav / 2 - 0.01])
            cylinder(d1 = nib_tip_cav, d2 = 0, h = nib_tip_cav / 2);
        // bayonet J-slots in the mouth
        bayonet_slots();
    }
}

module oring_dummy() {   // for assembly previews only
    translate([0, 0, seat_z - oring_cs / 2])
        rotate_extrude($fn = 48) translate([oring_id / 2 + oring_cs / 2, 0]) circle(d = oring_cs, $fn = 16);
}

if (cutaway)
    difference() { cap(texture); translate([0, -20, -1]) cube([40, 40, cap_len + 2]); }
else
    cap(texture);

// ---------- sanity numbers ----------
echo(str("Cap length: ", cap_len, " mm   capped pen ≈ ", 90 + cap_mouth_gap + cap_len, " mm (90 mm barrel)"));
echo(str("Bayonet: lip ", bay_lip, " mm below the slots; slots reach ", slot_top, " mm into the cap"));
echo(str("Wall behind slots: ", r_outer(0.15) - bay_slot_r, " mm at the mouth, ",
         r_outer(slot_top) - bay_slot_r, " mm at the slot top"));
echo(str("Wall at mouth: ", (seam_od - cap_bore) / 2 - mouth_chamfer, "–", (seam_od - cap_bore) / 2,
         " mm   at O-ring pocket: ", r_outer(seat_z) - oring_pocket_d / 2, " mm"));
echo(str("Nib cavity: Ø", nib_cav_d, " from z ", seat_z, " to ", cav_end, "  (nib tip at ", tip_z, ")"));
echo(str("O-ring gap: entry ", cap_seat_gap + bay_ramp - bay_notch, "  lowest ", cap_seat_gap - bay_notch,
         "  locked ", cap_seat_gap, "  (cs ", oring_cs, ")"));
