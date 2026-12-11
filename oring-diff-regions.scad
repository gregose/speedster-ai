// Narrow acceptance regions for the changes made since the print-validated
// baseline ba493ae:
//   front: the bolt boss-face O-ring annuli.
//   back:  the bolt boss-face O-ring locator annuli, plus the crossover boss
//          wall-side ends extended into the side wall (one box per boss).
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
    for (h = xover_holes) {
        enc = xover_hole_enc(h, sign);
        lo = inner_wall_x_at(enc[0], enc[1]) - 0.5;
        hi = max_wall_x_in_boss(enc[0], enc[1]) + xover_boss_wall_embed + 0.5;
        translate([sign > 0 ? lo : -hi, enc[1] - 5.5, enc[0] - 5.5])
            cube([hi - lo, 11, 6]);
    }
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
    }
else assert(false, str("Unknown half: ", half));
