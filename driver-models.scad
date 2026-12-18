// Optional mechanical fit references, in mm. These do not replace the
// conservative clearance checks in component-envelopes.scad.
//
//   Tang Band W4-1720   references/tang-band-w4-1720.png and
//                       references/264-872--tang-band-w4-1720-spec-sheet.pdf
//   Fountek NeoCD1.0    references/neo-cd-1.0.png and references/NEOCD1.0.pdf p.3
//
//   [D] dimensioned on the drawing (tolerance where given)
//   [S] scaled from an orthographic view calibrated on dimensioned features;
//       the drawing is not guaranteed to scale, so allow roughly +/-1 mm
//   [A] assumed, not specified on the drawing
//
// Z0 is the baffle face, +Z into the cabinet, +Y up, +X right.
// Individual drivers are centred on Z. "installed" places both at their
// Speedster positions without generating an enclosure.

part = "installed";    // [installed, woofer, tweeter, keepouts]
w_variant = "82";      // ["82":82 mm, "86":86 mm]
tolerance = "nominal"; // [nominal, max]
show_connectors = false;
tweeter_up = true;

/* [Hidden] */
$fn = 120;

// ============================================================================
// Tang Band W4-1720
// ============================================================================
// Drawing datums (checked on the vector side view):
//   82 +/-0.5 : flange BACK face (= mounting face, Z0) to magnet back.
//   89 +/-0.5 : front of the raised trim ring to magnet back.
//   => only 82 mm sits behind the baffle; 89 - 82 - 4.5 = 2.5 mm trim ring
//      in front of the 4.5 mm flange.
//   The optional "86" case [A] moves the motor back 4 mm by lengthening
//   the struts. It is not a dimension from the drawing above.

tb_flange_d      = 125.5;  // [D] +/-0.3
tb_flange_t      = 4.5;    // [D] +/-0.2
tb_hole_circle   = 115.0;  // [D] +/-0.3, 45 deg diamond as installed
tb_hole_circle_tol = 0.3;  // [D]
tb_pattern_dev   = 0;      // Independent pitch diameter offset; limits +/-tb_hole_circle_tol
tb_hole_d        = 5.2;    // [D] +/-0.2
tb_hole_tol      = 0.2;    // [D] max material: 5.0
tb_cbore_d       = 8.5;    // [D] +/-0.3 (front face)
tb_cbore_tol     = 0.3;    // [D] max material: 8.2
tb_cbore_depth   = 1.0;    // [A] not dimensioned
// Hole-to-lip concentricity and hole angular position are not toleranced.
tb_ring_od       = 91.5;   // [S] trim ring OD
tb_ring_id       = 80.0;   // [A] ring ID hidden by cone
tb_ring_h        = 2.5;    // [D-derived] 89 - 82 - 4.5 (scaled view: 3.3)
tb_lip_d         = 95.5;   // [D] +/-0.5 basket mounting lip directly behind flange
tb_lip_depth     = 2.4;    // [S] lip thickness behind mounting face, ~+/-1 mm
tb_basket_top_r  = 39.1;   // [S] strut outer radius just behind the lip
tb_strut_mid_r   = 37.0;   // [S] strut outer radius at the mid ring
tb_midring_r     = 45.2;   // [S] mid ring / terminal ring outer radius (drawn ~Ø90.4)
tb_midring_z     = [19.8, 23.9]; // [S]
tb_topplate_r    = 32.6;   // [S] motor top plate radius where struts land
tb_topplate_z    = 36.3;   // [S]
tb_magnet_d      = 90.0;   // [D] +/-1.8
tb_motor_depth   = 82.0;   // [D] +/-0.5 (variant 82)
tb_strut_count   = 4;      // [A] count and phase not on drawing
tb_strut_w       = 11.0;   // [S] apparent strut group width
tb_strut_t       = 2.5;    // [A] strut wall thickness
tb_term_angle    = 90;     // [A] terminal block azimuth (deg, 90 = top)
tb_term_r        = [39.0, 43.5]; // [S/A] radial extent inferred from side view
tb_term_w        = 28.3;   // [S] tangential width
tb_term_z        = [12.8, 20.3]; // [S]
tb_tab_z_end     = 27.7;   // [S] spade tab tips
tb_tab_x         = [[-9.5,-7.0],[8.7,11.2]]; // [S] tangential positions
tb_conn_allow    = 3.0;    // [A] female spade + wire radial allowance

function tb_dz(variant) = (variant == "86") ? 4 : 0;

module tb_w4_1720(variant = "82", tol = "nominal", connectors = false) {
    assert(variant == "82" || variant == "86", "Expected woofer variant \"82\" or \"86\"");
    assert(tol == "nominal" || tol == "max", "Expected nominal or max tolerance");
    mx = (tol == "max");
    fl_r  = tb_flange_d/2 + (mx ? 0.15 : 0);
    fl_t  = tb_flange_t + (mx ? 0.2 : 0);
    lip_r = tb_lip_d/2 + (mx ? 0.25 : 0);
    mag_r = tb_magnet_d/2 + (mx ? 0.9 : 0);
    dz    = tb_dz(variant);
    back  = tb_motor_depth + dz + (mx ? 0.5 : 0);
    s     = mag_r / (tb_magnet_d/2);   // scale the motor radially with magnet tol

    // Flange + trim ring (in front of Z0)
    difference() {
        union() {
            translate([0,0,-fl_t]) cylinder(r = fl_r, h = fl_t);
            translate([0,0,-fl_t - tb_ring_h]) difference() {
                cylinder(r = tb_ring_od/2, h = tb_ring_h + 0.01);
                translate([0,0,-1]) cylinder(r = tb_ring_id/2, h = tb_ring_h + 2);
            }
        }
        for (i = [0:3]) rotate(45 + 90*i) translate([(tb_hole_circle + tb_pattern_dev)/2, 0, 0]) {
            translate([0,0,-fl_t-1]) cylinder(d = tb_hole_d - (mx ? tb_hole_tol : 0), h = fl_t + 2, $fn = 32);
            translate([0,0,-fl_t-0.01]) cylinder(d = tb_cbore_d - (mx ? tb_cbore_tol : 0), h = tb_cbore_depth + 0.01, $fn = 32);
        }
    }
    // Basket mounting lip (full ring) directly behind the flange
    difference() {
        cylinder(r = lip_r, h = tb_lip_depth);
        translate([0,0,-1]) cylinder(r = tb_basket_top_r - tb_strut_t, h = tb_lip_depth + 2);
    }
    // Struts: shell following the drawn outer line, cut into windows
    intersection() {
        rotate_extrude() polygon([
            [tb_basket_top_r, tb_lip_depth - 0.01], [tb_strut_mid_r, tb_midring_z[0]],
            [tb_strut_mid_r, tb_midring_z[1]], [tb_topplate_r, tb_topplate_z + dz],
            [tb_topplate_r - tb_strut_t, tb_topplate_z + dz],
            [tb_strut_mid_r - tb_strut_t, tb_midring_z[1]],
            [tb_strut_mid_r - tb_strut_t, tb_midring_z[0]],
            [tb_basket_top_r - tb_strut_t, tb_lip_depth - 0.01]]);
        for (i = [0:tb_strut_count-1]) rotate(360/tb_strut_count*i)
            translate([0, -tb_strut_w/2, 0]) cube([60, tb_strut_w, tb_topplate_z + dz + 1]);
    }
    // Mid / terminal ring (full ring)
    translate([0,0,tb_midring_z[0]]) difference() {
        cylinder(r = tb_midring_r, h = tb_midring_z[1] - tb_midring_z[0]);
        translate([0,0,-1]) cylinder(r = tb_strut_mid_r - tb_strut_t, h = 10);
    }
    // Motor [S]: revolved outline scaled to the dimensioned depth
    translate([0,0,dz]) rotate_extrude() polygon([
        [0, tb_topplate_z], [tb_topplate_r*s, tb_topplate_z], [42.8*s, 47.8], [42.8*s, 52.1],
        [mag_r, 52.1], [mag_r, 69.5], [42.8*s, 69.5], [42.8*s, 73.1],
        [28.2*s, back - dz], [0, back - dz]]);
    // Cone/spider [A]: visual only, inside the basket
    rotate_extrude() polygon([[16, 12], [tb_ring_id/2 - 1, -fl_t], [tb_ring_id/2 - 2, -fl_t],
                              [15, 12.5]]);
    // Terminal block and spade tabs
    rotate(tb_term_angle - 90) {
        translate([-tb_term_w/2, tb_term_r[0], tb_term_z[0]])
            cube([tb_term_w, tb_term_r[1] - tb_term_r[0], tb_term_z[1] - tb_term_z[0]]);
        for (t = tb_tab_x) translate([t[0], tb_term_r[1] - 0.8, tb_term_z[1]])
            cube([t[1] - t[0], 0.8, tb_tab_z_end - tb_term_z[1]]);
        if (connectors) for (t = tb_tab_x)
            translate([t[0] - 1, tb_term_r[1] - 0.8, tb_term_z[1]])
                cube([t[1] - t[0] + 2, tb_conn_allow, tb_tab_z_end - tb_term_z[1] + 3]);
    }
}

// ============================================================================
// Fountek NeoCD1.0
// ============================================================================
// Drawn with terminals up (+Y); installed orientation is an assumption.

fk_face_d    = 100.0;  // [D] +/-0.30
fk_face_t    = 4.0;    // [D]
fk_depth     = 70.0;   // [D] front of faceplate to terminal plate
fk_hole_sq   = 60.8;   // [D]
fk_hole_d    = 3.5;    // [D] Keep the drawing callout, not an inferred M4 clearance.
fk_spot_d    = 7.6;    // [D]
fk_spot_depth= 0.5;    // [A] depth not shown
fk_horn_out  = [35.4, 52.7]; // [S] front horn opening
fk_horn_in   = [18.4, 39.4]; // [S] ribbon window (ribbon 8 x 38 per spec)
fk_screw_xy  = [23.6, 19.1]; // [S] bar screws (hex heads)
fk_screw_head= 7.0;    // [S] ~Ø7 head (drawn ring Ø7.7)
fk_screw_proud = 0.67; // [S] head proud of faceplate front
fk_body_w    = 55.0;   // [D] across the rounded bars
fk_bar_y     = 46.0;   // [D] outer edges of the Ø8 bars
fk_bar_d     = 8.0;    // [D]
fk_main_w    = 47.2;   // [S] main block width
fk_lug       = [24.0, 66.0]; // [D] lug width / overall height
fk_lug_z     = 51.8;   // [S] lugs end
fk_main_z    = 39.6;   // [S] main block + bars end
fk_rear      = [47.2, 30.1, 62.8]; // [S] rear block w, h, end z
fk_cap       = [45.2, 29.1, 67.8]; // [S] rear cap w, h, end z
fk_term      = [35.0, 5.3, 14.8];  // [S] board width, y0, y1 (z 67.8-70)
fk_tabs      = [[-11.6,-5.4],[4.6,11.4]]; // [S] spade tabs X range, up to Y 22.8
fk_tab_y1    = 22.8;   // [S]
fk_conn_allow= 3.0;    // [A] female spade allowance beyond tabs

module fk_neocd1(tol = "nominal", terminals_up = true, connectors = false) {
    assert(tol == "nominal" || tol == "max", "Expected nominal or max tolerance");
    mx = (tol == "max");
    rotate(terminals_up ? 0 : 180) {
        // Faceplate with horn, holes, spot rings; front at Z0
        difference() {
            cylinder(d = fk_face_d + (mx ? 0.3 : 0), h = fk_face_t);
            hull() {
                translate([-fk_horn_out[0]/2, -fk_horn_out[1]/2, -0.01]) cube([fk_horn_out[0], fk_horn_out[1], 0.01]);
                translate([-fk_horn_in[0]/2, -fk_horn_in[1]/2, fk_face_t]) cube([fk_horn_in[0], fk_horn_in[1], 0.02]);
            }
            for (sx = [-1,1], sy = [-1,1]) translate([sx*fk_hole_sq/2, sy*fk_hole_sq/2, 0]) {
                translate([0,0,-1]) cylinder(d = fk_hole_d, h = fk_face_t + 2, $fn = 32);
                translate([0,0,-0.01]) cylinder(d = fk_spot_d, h = fk_spot_depth + 0.01, $fn = 32);
            }
        }
        // Bar screw heads, slightly proud
        for (sx = [-1,1], sy = [-1,1]) translate([sx*fk_screw_xy[0], sy*fk_screw_xy[1], -fk_screw_proud])
            cylinder(d = fk_screw_head, h = fk_screw_proud + 0.01, $fn = 32);
        // Main block + rounded bars
        translate([0,0,fk_face_t - 0.01]) linear_extrude(fk_main_z - fk_face_t + 0.01) {
            square([fk_main_w, fk_bar_y], center = true);
            for (sy = [-1,1]) translate([0, sy*(fk_bar_y/2 - fk_bar_d/2)])
                hull() for (sx = [-1,1]) translate([sx*(fk_body_w/2 - fk_bar_d/2), 0]) circle(d = fk_bar_d, $fn = 40);
        }
        // Lugs (magnet/pole stack), full 66 tall
        translate([0,0,fk_face_t - 0.01]) linear_extrude(fk_lug_z - fk_face_t + 0.01)
            square(fk_lug, center = true);
        // Rear block and cap
        translate([0,0,fk_main_z - 0.01]) linear_extrude(fk_rear[2] - fk_main_z + 0.01)
            square([fk_rear[0], fk_rear[1]], center = true);
        translate([0,0,fk_rear[2] - 0.01]) linear_extrude(fk_cap[2] - fk_rear[2] + 0.01)
            square([fk_cap[0], fk_cap[1]], center = true);
        // Terminal board and spade tabs (lying in the rear plane)
        translate([-fk_term[0]/2, fk_term[1], fk_cap[2] - 0.01]) cube([fk_term[0], fk_term[2] - fk_term[1], fk_depth - fk_cap[2] + 0.01]);
        for (t = fk_tabs) translate([t[0], fk_term[2] - 0.01, fk_depth - 0.8]) cube([t[1] - t[0], fk_tab_y1 - fk_term[2], 0.8]);
        if (connectors) for (t = fk_tabs)
            translate([t[0] - 1, fk_term[1], fk_depth - 0.8]) cube([t[1] - t[0] + 2, fk_tab_y1 - fk_term[1] + 3, fk_conn_allow]);
    }
}

// Simplified comparison solids for a 16 mm baffle, without mounting holes.
// component-envelopes.scad remains the source for enclosure validation.
module tb_keepout(wall = 16) {
    translate([0,0,-4.7]) cylinder(d = 125.8, h = 4.7);
    cylinder(d = 96.0, h = wall + 7);
    translate([0,0,wall + 7]) cylinder(d = 91.8, h = 89.5 - wall - 7);
}
module fk_keepout() {
    cylinder(d = 100.3, h = 4);
    translate([-27.5, -33, 4]) cube([55, 66, 66]);
}

if (part == "woofer") tb_w4_1720(w_variant, tolerance, show_connectors);
else if (part == "tweeter") fk_neocd1(tolerance, tweeter_up, show_connectors);
else if (part == "installed" || part == "keepouts") {
    translate([0, -45, 0])
        if (part == "keepouts") tb_keepout();
        else tb_w4_1720(w_variant, tolerance, show_connectors);
    translate([0, 55, 0])
        if (part == "keepouts") fk_keepout();
        else fk_neocd1(tolerance, tweeter_up, show_connectors);
} else assert(false, str("Unknown driver part: ", part));
