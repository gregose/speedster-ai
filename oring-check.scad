// Focused verification exports, in model coordinates. Not printable parts.
include <speedster-ai.scad>
render_mode = 99;
check_part = "rear";
$fn = 100;

module zones(radius=5.3, low=split_z-13) {
    bolt_positions() translate([0,0,low])
        cylinder(r=radius, h=split_z+0.5-low);
}

if (check_part == "rear")
    intersection() {
        back_half();
        zones(3, split_z-pillar_boss_projection-print_bolt_oring_locator_h-0.1);
    }
else if (check_part == "front")
    intersection() { front_half(); zones(); }
else if (check_part == "bosses") pillar_interlock_bosses();
else if (check_part == "coordinates") {
    t = pow(split_z/enclosure_depth, taper_power);
    x = (baffle_width*(1-t)+back_width*t)/2-bolt_inset;
    y = (baffle_height*(1-t)+back_height*t)/2-bolt_inset;
    echo(ORING_DATA=[enclosure_depth, split_z, pillar_boss_projection, print_bolt_oring_depth,
                    print_bolt_oring_locator_dia, print_bolt_oring_locator_h,
                    insert_depth, insert_dia, bolt_dia, min_landing_z(),
                    [floor(x), (x-floor(x))*1000000],
                    [floor(y), (y-floor(y))*1000000]]);
    echo(SEAL_DATA=[print_seal_depth,print_bolt_oring_offset,print_bolt_oring_depth,
                    seal_dia,bolt_oring_id,bolt_oring_cs,
                    bolt_oring_squeeze(),bolt_oring_fill(),
                    seal_dia-seal_depth,bolt_oring_cs-bolt_oring_gap(),
                    bolt_oring_coupon_validated ? 1 : 0]);
    cube(1);
} else assert(false, str("Unknown check_part: ", check_part));
