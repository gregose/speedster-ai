// Narrow acceptance regions for the boss-face change versus ba493ae.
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

if (half == "front")
    annulus_region(2.8, 5.25,
                   split_z-max(reference_depth,print_bolt_oring_depth)-0.01,
                   split_z-min(reference_depth,print_bolt_oring_depth)+0.01);
else if (half == "back")
    rotate([180,0,0])
        annulus_region(2.2, 2.9,
                       split_z-pillar_boss_projection-print_bolt_oring_locator_h-0.01,
                       split_z+0.11);
else assert(false, str("Unknown half: ", half));
