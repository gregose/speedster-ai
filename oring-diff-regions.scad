// Narrow acceptance regions for the changes made since the print-validated
// baseline ba493ae:
//   front: the bolt boss-face O-ring annuli.
//   back:  the bolt boss-face O-ring locator annuli, the crossover boss
//          wall-side ends extended into the side wall (one box per boss), and
//          the two HP crossover standoff regions (removed (5,121), added
//          (87,5)); the rear inner-cavity taper band.
// These are masks, not edits to or replacements for the baseline artifacts.
include <speedster-ai.scad>
render_mode = 99;
half = "front";
reference_depth = 2.1; // ba493ae; use the prior depth for a narrower incremental comparison.
$fn = 100;

module annulus_region(inner, outer, low, high) {
    bolt_positions() translate([0,0,low]) difference() {
        cylinder(r=outer, h=high-low);
        translate([0,0,-0.1]) cylinder(r=inner, h=high-low+0.2);
    }
}

// Crossover boss wall-side end: from just inside the old end (the wall's x at
// the boss centre) to just past the new end, over the boss's y extent and the
// front half of its z extent (the wall flares outward toward the front).
// Model coordinates (call inside the back-half export rotation).
module xover_boss_embed_regions(sign) {
    for (h = xover_holes_for(sign)) {
        enc = xover_hole_enc(h, sign);
        lo = inner_wall_x_at(enc[0], enc[1]) - 0.5;
        hi = max_wall_x_in_boss(enc[0], enc[1]) + xover_boss_wall_embed + 0.5;
        translate([sign > 0 ? lo : -hi, enc[1] - 5.5, enc[0] - 5.5])
            cube([hi - lo, 11, 6]);
    }
}

// Whole crossover standoff (boss, brace and insert pocket) at one PCB hole:
// from just inside the PCB face plane to just past the wall-side end, over the
// boss's y extent, and from its front rim to the far end of its 45° brace.
// Used for the HP standoff that was removed (5,121) and the one that was
// added (87,5). Model coordinates, inside the back-half export rotation.
module xover_standoff_region(sign, hole) {
    enc = xover_hole_enc(hole, sign);
    br = xover_boss_dia / 2;
    face = xover_pcb_face_x_abs();
    hw = max_wall_x_in_boss(enc[0], enc[1]) + xover_boss_wall_embed;
    lo = face - 0.5;
    hi = hw + 0.5;
    z0 = enc[0] - br - 0.5;
    z1 = enc[0] + br + (hw - face) + 0.5;
    translate([sign > 0 ? lo : -hi, enc[1] - br - 0.5, z0])
        cube([hi - lo, 2*br + 1, z1 - z0]);
}

// Back inner-cavity taper band. The two side strips and two top/bottom strips
// cover the changed shell, from 0.5mm outside the untapered cavity to 2mm
// inside the maximum 10mm inset, including corner-rounding variation.
// Model coordinates, inside the export rotation.
module cavity_back_taper_region() {
    z0 = enclosure_depth - wall - 7.5;
    z1 = enclosure_depth - wall + 0.2;
    hw = inner_half_w_at(z0) + 0.5;
    hh = inner_half_h_at(z0) + 0.5;
    inset_inner = inner_half_w_at(z1) - wall - 2.0;
    top_inner = inner_half_h_at(z1) - wall - 2.0;
    translate([-hw, -hh, z0]) cube([hw - inset_inner, 2*hh, z1-z0]);
    translate([inset_inner, -hh, z0]) cube([hw - inset_inner, 2*hh, z1-z0]);
    translate([-hw, -hh, z0]) cube([2*hw, hh - top_inner, z1-z0]);
    translate([-hw, top_inner, z0]) cube([2*hw, hh - top_inner, z1-z0]);
    translate([-hw, -hh, z0]) cube([hw - inset_inner, hh - top_inner, z1-z0]);
    translate([inset_inner, -hh, z0]) cube([hw - inset_inner, hh - top_inner, z1-z0]);
    translate([-hw, top_inner, z0]) cube([hw - inset_inner, hh - top_inner, z1-z0]);
    translate([inset_inner, top_inner, z0]) cube([hw - inset_inner, hh - top_inner, z1-z0]);
}

if (half == "front")
    annulus_region(2.8, 5.25,
                   split_z-max(reference_depth,print_bolt_oring_depth)-0.01,
                   split_z-min(reference_depth,print_bolt_oring_depth)+0.01);
else if (half == "back")
    rotate([180,0,0]) {
        annulus_region(2.2, 2.9,
                       split_z-pillar_boss_projection-print_bolt_oring_locator_h-0.01,
                       split_z+0.11);
        xover_boss_embed_regions(-1);
        xover_boss_embed_regions(+1);
        xover_standoff_region(+1, [5, 121]);  // HP top-rear standoff removed
        xover_standoff_region(+1, [87, 5]);   // HP bottom-front standoff added
        cavity_back_taper_region();
    }
else assert(false, str("Unknown half: ", half));
