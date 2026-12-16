// P3 enclosure candidate: in review, not approved for production.
// B0 (speedster-ai.scad) remains the default model and is not changed here.
// P3 uses 16 mm walls on a 231 mm deep cabinet, a local woofer relief that
// keeps a 1.5 mm web to the tweeter recess, trimmed rear bolt exits, a
// reinforced port root and a 142 mm port whose inlet no longer sets the
// cabinet split.
// See docs/p3.md for the rationale and open items.
//
// Export (OpenSCAD 2026.02.04, use the CGAL backend for exact output):
//   openscad --backend=CGAL --export-format asciistl -D 'p3_part="front"' -o p3-front.stl speedster-p3.scad
//   openscad --backend=CGAL --export-format asciistl -D 'p3_part="back"'  -o p3-back.stl  speedster-p3.scad

// UNRESOLVED: P3 uses 8 mm blind tweeter insert pockets, measured from the
// faceplate seat. B0's print-validated pockets are 6 mm deep and pass
// through its 10 mm baffle. The 8 mm depth has not been fit-tested; it does
// not change B0 and is not approved for production.
print_tweeter_pocket_depth = 8;
include <speedster-ai.scad>
render_mode = -1;
p3_part = "assembled"; // assembled, front, back, cavity, port, coupon

// Cabinet dimensions. port_length is the tube inside the 16 mm rear panel:
// 126 + 16 = 142 mm physical, with the port inlet at z = 89.0. B0 derives the
// split from the port (depth - wall - port_length). P3 fixes the split at
// z = 94.1 instead, so changing the port length does not move the joint.
wall = 16;
baffle_width = 192;
baffle_height = 276;
back_width = 130;
back_height = 223;
baffle_corner_r = 21;
back_corner_r = 23;
enclosure_depth = 231;
port_length = 126;
split_z = 94.1;
bolt_inset = 18;
tongue_inset = 8;

tweeter_insert_depth = print_tweeter_pocket_depth;
// The deeper split would cut two sideways crossover screw pockets. Move both
// boards together only far enough to keep their front edges and bosses in
// the rear half.
xover_z_start = max(90, split_z + 1);

// A plain taper landing would need a much longer joint screw. Keep the
// documented M4x60 with 6 mm in the front insert after the O-ring recess.
p3_joint_screw = 60;
p3_joint_engagement = 6;
p3_landing = split_z + p3_joint_screw - print_bolt_oring_depth - p3_joint_engagement;
assert(p3_landing <= min_landing_z(), "Insufficient exterior material for bolt heads");
assert(insert_depth - print_bolt_oring_depth > p3_joint_engagement);
assert(tweeter_insert_depth >= 6.2, "Pocket must accept the 6 mm insert below flush");
assert(wall - tweeter_recess_depth - tweeter_insert_depth >= 2,
       "Insufficient floor behind the blind tweeter pockets");

// The top and bottom tapers leave only 0.06 mm to the cavity at the head
// landing. Continue those two pillars as sleeves until buried in the wall.
// full_enclosure() clips these to the cavity before cutting the bolt holes.
// Allow a 1.2 mm perimeter stack on each side: the slicer can leave
// a gap between the bore and cavity perimeters even on a 2 mm wall.
p3_sleeve_r = 6.5;
assert(p3_sleeve_r < pillar_dia/2, "Sleeve must fit inside the pillar");
assert(p3_sleeve_r*cos(180/$fn) - bolt_landing_dia/2 >= 2 * 1.2,
       "Insufficient cavity-side wall at the top and bottom counterbores");

// Revolve each pillar once to avoid coincident edges at the split and
// where the 15° taper meets the sleeve. The other six still taper to a point.
module insert_pillars() {
    r = pillar_dia/2;
    shoulder = split_z + back_pillar_depth;
    sleeve_start = shoulder + (r - p3_sleeve_r)/tan(back_pillar_taper_angle);
    for (s = exit_sites()) {
        tail = s[0] == 0
            ? [[p3_sleeve_r, sleeve_start], [p3_sleeve_r, enclosure_depth], [0, enclosure_depth]]
            : [[0, shoulder + back_pillar_taper_h]];
        translate([s[0], s[1], 0]) rotate_extrude()
            polygon(concat([[0, wall], [r, wall], [r, shoulder]], tail));
    }
}
module back_pillars() {} // Already in the continuous profile above.

// ===================== Port inlet and split =====================
// B0 puts the port inlet exactly on the split, so its two half-space clips
// never cut the port. P3's inlet is 5.1 mm ahead of the fixed split. The clips
// alone would leave the front of the 15 mm entry bell as a loose ring in the
// front half and cut the bell at the joint. Instead the rear half owns all
// port material ahead of the split. It prints back-face-down, so it needs no
// flat inner plane at the joint.
port_inlet_z = enclosure_depth - wall - port_length;   // 89.0
port_bell_r = port_diameter/2 + port_entry_flare_r + port_wall_thick; // bell OD/2 at the inlet
port_owner_r = port_bell_r + 0.5;
assert(port_inlet_z <= split_z, "The port inlet must be at or ahead of the split");
assert(tweeter_env_total_depth <= port_inlet_z,
       str("Tweeter envelope (", tweeter_env_total_depth,
           ") overlaps the port inlet (", port_inlet_z, ")"));
// B0's own height check uses the split. The bell is now the rear half's
// front-most feature, so check its actual height (H2D build height 325 mm).
assert(enclosure_depth - port_inlet_z <= 325, "Rear half exceeds the H2D build height");
// The front half must have nothing inside the port's region: check the
// nearest front features, the joint pillars.
p3_port_pillar_gap = min([for (s = exit_sites())
    norm([s[0] - port_x_offset, s[1] - port_y_offset]) - pillar_dia/2 - port_owner_r]);
assert(p3_port_pillar_gap > 0, "The port region reaches a joint pillar");
echo(str("P3 port: inlet z = ", port_inlet_z, ", split z = ", split_z,
         ", length through the rear panel = ", enclosure_depth - port_inlet_z,
         " mm (also the rear half's print height), pillar gap = ", p3_port_pillar_gap, " mm"));
// Region owned by the rear half: the port and bell ahead of the split, to
// 1 mm past it so the union overlaps the rear half instead of touching it.
module port_forward_region() {
    if (port_inlet_z < split_z)
        translate([port_x_offset, port_y_offset, port_inlet_z - 1])
            cylinder(r = port_owner_r, h = split_z - port_inlet_z + 2);
}
module front_half_base() {
    difference() {
        union() {
            intersection() {
                full_enclosure();
                front_block();
            }
            intersection() {
                outer_shape();
                tongue();
            }
        }
        pillar_interlock_recesses();
        port_forward_region();
    }
}
module back_half() {
    union() {
        difference() {
            union() {
                intersection() {
                    full_enclosure();
                    back_block();
                }
                intersection() {
                    full_enclosure();
                    port_forward_region();
                }
            }
            bolt_counterbores();
            groove();
        }
        pillar_interlock_bosses();
    }
}
// Validation envelope: clip at the actual inlet, not at the split.
module port_envelope() {
    inner_back_z = enclosure_depth - wall;
    intersection() {
        port_tube_solid();
        translate([-100, -100, port_inlet_z])
            cube([200, 200, inner_back_z - port_inlet_z]);
    }
}

// ===================== Port root =====================
// At the inner back-wall face the 2.5 mm tube met the wall at a sharp corner,
// and the bore's R10 exit fillet starts about 4.1 mm in front of that face.
// That left about 1.4 mm between the bore and the cavity, and the six 2 mm
// ribs cover only about 10% of the circumference. P3 adds a continuous 45°
// collar to the port solid and doubles the rib length. Both are added before
// port_bore() is subtracted, so the bore, its exit fillet and chamfer and the
// entry bell are unchanged.
port_rib_height = 30;     // B0: 15
port_root_collar_h = 6;   // axial height above the inner back-wall face
port_root_collar_w = 6;   // radial width at the inner back-wall face
assert(port_root_collar_h == port_root_collar_w,
       "The root collar must stay at 45° for the back-down print");
// The tube, the entry bell and the collar are one revolved profile with B0's
// $fn, so the collar toe is a profile vertex. A separate collar unioned onto
// B0's cylinder left float-level sliver triangles around the toe.
// Profile (r, z), solid to the axis like B0's cylinder:
//   bell mouth (tube_r + flare_r, ps) to bell top (tube_r, ps + flare_r)
//   straight tube r = tube_r up to the collar toe (wall face - h)
//   45° collar to (tube_r + w, wall face), carried on 1 mm into the wall
//   top at wall face + 1, as B0's cylinder
module port_tube_solid() {
    ps = port_inlet_z + 0.01;
    inner_back_z = enclosure_depth - wall;
    tube_r = (port_diameter + 2*port_wall_thick) / 2;
    z0 = inner_back_z - port_root_collar_h;
    z_top = ps + port_length + 1 - 0.01;
    entry = port_entry_flare_r > 0
        ? [[tube_r + port_entry_flare_r, ps], [tube_r, ps + port_entry_flare_r]]
        : [[tube_r, ps]];
    translate([port_x_offset, port_y_offset, 0])
        rotate_extrude($fn = $fn)
            polygon(concat([[0, ps]], entry,
                           [[tube_r, z0],
                            [tube_r + port_root_collar_w + (z_top - inner_back_z), z_top],
                            [0, z_top]]));
}
// B0's rib feet stop at the nominal wall plane, but inner_cavity() runs 0.01 mm
// past it, so in CAD each foot sits 0.01 mm above the wall face. Here the foot
// strip runs 1 mm into the wall. full_enclosure() clips the ribs with
// inner_cavity(), so each foot ends on the cavity face and joins the wall,
// including beyond the collar. The rib shape inside the cavity is B0's.
module port_ribs() {
    port_end_z = enclosure_depth - wall;
    tube_outer_r = (port_diameter + 2*port_wall_thick) / 2;
    translate([port_x_offset, port_y_offset, 0])
    for (i = [0:port_rib_count-1]) {
        rotate([0, 0, i * 360/port_rib_count])
        hull() {
            translate([tube_outer_r - 0.5, -port_rib_thick/2,
                       port_end_z - port_rib_height])
                cube([1, port_rib_thick, port_rib_height]);
            translate([tube_outer_r, -port_rib_thick/2,
                       port_end_z - 1])
                cube([port_rib_extent, port_rib_thick, 2]);
        }
    }
}

// ===================== Woofer relief =====================
// The driver seat, the 96.5 mm bore and the M4 insert pockets match B0.
// Behind the bore, a 45° flare widens to woofer_relief_r (P3's flare cap,
// 7 mm beyond the bore) and then runs straight to the cavity. The woofer
// bore and the tweeter recess are only 1.5 mm apart at the baffle face, so a
// flare that started at z = 3 (above the 4 mm recess floor) thinned that web
// to about 0.4 mm. Next to the tweeter, the flare start is delayed to
// relief_delay_z and blends back to z = 3 with a cosine. The flare opens
// upward in the baffle-down print pose, so the change adds no overhang.
woofer_relief_r = woofer_bore_r + 7; // 55.25
assert(woofer_relief_r < 60 - baffle_rib_base_width/2, "Relief would undercut the ring");
relief_delay_z = 5.0;   // flare start next to the tweeter (mm from the face)
relief_plateau = 12;    // half-angle of the full delay about the top (deg)
relief_blend = 30;      // half-angle where the delay has blended out (deg)
function relief_start_z(a) =
    let(d = abs(((a - 90 + 540) % 360) - 180))
    d <= relief_plateau ? relief_delay_z :
    d >= relief_blend ? woofer_chamfer_start :
    woofer_chamfer_start + (relief_delay_z - woofer_chamfer_start) *
        (0.5 + 0.5 * cos(180 * (d - relief_plateau) / (relief_blend - relief_plateau)));
module woofer_relief() {
    n = $fn;
    rb = woofer_bore_r; rr = woofer_relief_r;
    pts = [for (i = [0:n-1]) let(a = 360*i/n, zs = relief_start_z(a), c = cos(a), s = sin(a))
              each [[rb*c, rb*s, -1], [rb*c, rb*s, zs],
                    [rr*c, rr*s, zs + (rr - rb)], [rr*c, rr*s, wall + 1]]];
    side = [for (i = [0:n-1], k = [0:2]) let(j = (i + 1) % n)
               [4*i + k, 4*i + k + 1, 4*j + k + 1, 4*j + k]];
    polyhedron(points = pts,
        faces = concat(side,
            [[for (i = [0:n-1]) 4*i]],            // bottom cap (CW seen from below)
            [[for (i = [n-1:-1:0]) 4*i + 3]]));    // top cap (CW seen from above)
}
module woofer_cutout() {
    translate([0, woofer_y_offset, 0]) {
        woofer_relief();
        for (i = [0 : woofer_screw_count - 1]) {
            angle = i * (360 / woofer_screw_count) + 45;
            translate([cos(angle) * woofer_screw_circle_dia/2,
                       sin(angle) * woofer_screw_circle_dia/2, -0.1])
                cylinder(d = woofer_insert_dia, h = woofer_insert_depth + 0.1);
        }
    }
}

// ===================== Rear bolt exits =====================
// The rear taper grazes each 8 mm bolt counterbore, which left sub-line
// feather edges where the bores break out of the outer surface. At all eight
// exits, wall outward of the bore that would be thinner than exit_min_wall
// is trimmed, with a 45° closure toward the front, so the exit stays a
// gradual slot and no new roof exceeds 45° in the back-down print pose.
// The counterbores, landings, seals and the rest of the outer silhouette are
// unchanged from the untrimmed P3.
exit_min_wall = 1.0;   // two 0.45 mm lines plus margin
// Bolt sites at the split plane: [x, y, outward angle]
function exit_sites() =
    let(t = split_z / enclosure_depth, tc = pow(t, taper_power),
        w = baffle_width * (1 - tc) + back_width * tc,
        h = baffle_height * (1 - tc) + back_height * tc,
        bx = w/2 - bolt_inset, ty = h/2 - bolt_inset, cy = ty - 15)
    [[0, ty, 90], [0, -ty, -90], [bx, 0, 0], [-bx, 0, 180],
     [bx, cy, 0], [-bx, cy, 180], [bx, -cy, 0], [-bx, -cy, 180]];
// Exact outer rounded-rectangle extents (cross_section_at, incl. back chamfer)
function exit_dims(z) =
    let(t = z / enclosure_depth, tc = pow(t, taper_power), ri = back_inset_at(z),
        w = baffle_width * (1 - tc) + back_width * tc - 2*ri,
        h = baffle_height * (1 - tc) + back_height * tc - 2*ri,
        r = min(baffle_corner_r * (1 - tc) + back_corner_r * tc, w/2 - 0.1, h/2 - 0.1))
    [w/2, h/2, r];
// Extent of the outline along +x at height y (half-width hw, half-height hh)
function exit_ext(hw, hh, r, y) =
    abs(y) <= hh - r ? hw : (hw - r) + sqrt(max(0, r*r - pow(abs(y) - (hh - r), 2)));
// Distance from the bolt axis to the outer surface along the outward direction,
// at tangential offset v (local +v = outward rotated +90°)
function exit_D(s, v, z) =
    let(d = exit_dims(z), a = s[2], o = [cos(a), sin(a)], p = [-sin(a), cos(a)],
        q = [s[0] + v*p[0], s[1] + v*p[1]])
    abs(o[0]) > 0.5 ? exit_ext(d[0], d[1], d[2], q[1]) - abs(s[0])
                    : exit_ext(d[1], d[0], d[2], q[0]) - abs(s[1]);
// Wall left outward of the bore at column v
function exit_rem(s, v, z) = exit_D(s, v, z) - sqrt(max(0, 16 - v*v));
exit_zs = [for (z = [150 : 0.25 : enclosure_depth + 1]) z];
exit_vs = [for (v = [0 : 0.02 : 3.999]) v];
// Half-width of the columns whose outward wall is thinner than exit_min_wall
function exit_a(s, z, sg) = max([0, for (v = exit_vs) if (exit_rem(s, sg*v, z) < exit_min_wall) v]);
// 45° closure toward the front (lower z): no roof steeper than 45° in print pose
function exit_close(a) = [for (i = [0:len(a)-1])
    max([for (j = [i:len(a)-1]) a[j] - (exit_zs[j] - exit_zs[i])])];
// Trim window in (v, z) from per-height half-widths (right, left), extruded
// outward from the bolt axis so only wall outward of the bore is removed
module exit_window(wr, wl) {
    idx = [for (i = [0:len(exit_zs)-1]) if (wr[i] > 0.001 || wl[i] > 0.001) i];
    if (len(idx) > 1)
        multmatrix([[0,0,1,0],[1,0,0,0],[0,1,0,0]])
            linear_extrude(height = 40)
                polygon(concat([for (i = idx) [wr[i], exit_zs[i]]],
                               [for (k = [len(idx)-1:-1:0]) [-wl[idx[k]], exit_zs[idx[k]]]]));
}
module exit_trim(s) {
    cr = exit_close([for (z = exit_zs) exit_a(s, z, 1)]);
    cl = exit_close([for (z = exit_zs) exit_a(s, z, -1)]);
    translate([s[0], s[1], 0]) rotate([0, 0, s[2]]) exit_window(cr, cl);
}

module p3_back() {
    difference() {
        back_half();
        bolt_positions()
            translate([0, 0, p3_landing])
                cylinder(d=bolt_landing_dia, h=enclosure_depth-p3_landing+1);
        for (s = exit_sites()) exit_trim(s);
    }
}

// Tolerance coupon: the actual tweeter seat, blind pocket and adjacent driver
// opening in print orientation, plus the complete 16 mm keyed binding-post stack.
module p3_coupon() {
    intersection() {
        front_half();
        translate([18, tweeter_y_offset+18, 0]) cube([30, 30, wall]);
    }
    translate([-bp_spacing/2, bp_y_offset+32, enclosure_depth])
        rotate([180,0,0]) intersection() {
            p3_back();
            translate([bp_spacing/2-13, bp_y_offset-13, enclosure_depth-wall])
                cube([26,26,wall+0.02]);
        }
}

if (validation_export == 0) {
    if (p3_part == "front") front_half();
    else if (p3_part == "back") rotate([180,0,0]) p3_back();
    else if (p3_part == "cavity") inner_cavity();
    else if (p3_part == "port") intersection() {
        port_bore();
        translate([-baffle_width/2, -baffle_height/2, port_inlet_z])
            cube([baffle_width, baffle_height, enclosure_depth-port_inlet_z]);
    }
    else if (p3_part == "coupon") p3_coupon();
    else if (p3_part == "assembled") rotate([90,0,0]) {
        color("SlateGray") front_half();
        color("LightSlateGray") p3_back();
    }
    else assert(false, str("Unknown P3 part: ", p3_part));
}
