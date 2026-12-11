#!/usr/bin/env python3
"""Focused CAD checks, not measurements of physical sealing, print strength or slicing."""
import ast
import json
import os
from pathlib import Path

import manifold3d as m3
import numpy as np
import trimesh

from diff_stl import import_mesh, volume
from stl_regression import openscad


def require_zero(solid, message):
    value = volume(solid)
    if abs(value) > 0.001:
        raise AssertionError(f"{message}: {value:.9f} mm3")
    return value


def cylinder(radius, low, high, xy=(0, 0)):
    return m3.Manifold.cylinder(high-low, radius, radius, 100).translate([*xy, low])


def annulus(inner, outer, low, high, xy=(0, 0)):
    return cylinder(outer, low, high, xy)-cylinder(inner, low-0.1, high+0.1, xy)


def load(path, strict=True):
    solid, info = import_mesh(trimesh.load(path, force="mesh"))
    if solid is None or (strict and not info["valid"]):
        raise AssertionError(f"Invalid verification input {path}: {info}")
    if abs(info["import_volume_delta_mm3"]) > 0.001:
        raise AssertionError(f"Volume-changing verification import: {path}")
    return solid, info


def check_print_overhang(path):
    mesh = trimesh.load(path, force="mesh")
    bed = mesh.bounds[0, 2]
    above_bed = mesh.triangles[:, :, 2].max(axis=1) > bed + 0.001
    unsupported = above_bed & (mesh.face_normals[:, 2] < -np.sqrt(0.5)-1e-6)
    if unsupported.any():
        raise AssertionError(f"{path}: {int(unsupported.sum())} faces exceed 45-degree overhang")


def check_tube_socket(solid, diameter, xy, socket_depth, transition_h, feed_dia, height, label):
    radius = diameter/2
    require_zero(cylinder(radius-0.01, 0, socket_depth-0.01, xy) ^ solid,
                 f"{label}: tube socket blocked")
    # The outer witness circumscribes a circle, conservatively proving 2mm of wall.
    outer = (radius+2)/np.cos(np.pi/100)
    require_zero(annulus(radius+0.01, outer, 0.1, socket_depth-0.01, xy)-solid,
                 f"{label}: less than 2mm surrounding socket wall")
    require_zero(cylinder(feed_dia/2-0.01, socket_depth+transition_h, height, xy) ^ solid,
                 f"{label}: pressure feed blocked")


def echo_data(path, name):
    prefix = f"ECHO: {name} = "
    line = next(line for line in path.read_text().splitlines() if line.startswith(prefix))
    return ast.literal_eval(line[len(prefix):])


def check_seal_calibration(binary, out):
    baseline = echo_data(out/"coordinates.stl.log", "SEAL_DATA")
    cord_depth, offset, depth, cord, ring_id, section, squeeze, fill, cord_contact, ring_contact, tested = baseline
    if not (tested == 1 and np.isclose(depth, 3) and np.isclose(depth, cord_depth+offset) and
            np.isclose(cord, 2.85) and np.isclose(section, 2.05) and np.isclose(ring_id, 6) and
            0.32 < squeeze < 0.33 and 1 < fill < 1.02 and np.isclose(ring_contact-cord_contact, 0.01)):
        raise AssertionError(f"Measured, user-tested seal setting not reproduced: {baseline}")
    path = out/"retuned-cord.stl"
    openscad(binary, Path("oring-check.scad"), path, 'check_part="coordinates"', "print_seal_depth=2.3")
    retuned = echo_data(path.with_suffix(".stl.log"), "SEAL_DATA")
    if not (np.isclose(retuned[2], 3.1) and np.isclose(retuned[2], retuned[0]+retuned[1]) and
            np.isclose(retuned[9]-retuned[8], ring_contact-cord_contact) and retuned[10] == 0 and
            "WARNING: C5 SETTING NOT PRINT-VALIDATED" in path.with_suffix(".stl.log").read_text()):
        raise AssertionError(f"C4 retune failed to carry the depth or invalidate test acceptance: {retuned}")
    for label, setting, message in (
        ("no-squeeze", "print_bolt_oring_offset=1.6", "positive gap and positive squeeze"),
        ("locator-contact", "print_bolt_oring_offset=0.4", "Locator would contact"),
        ("short-pocket", "insert_depth=11.2", "Blind pocket must fit"),
        ("thin-wall", "pillar_dia=15.5", "O-ring recess reduces"),
    ):
        try:
            openscad(binary, Path("oring-check.scad"), out/f"{label}.stl",
                     'check_part="coordinates"', setting)
        except RuntimeError as error:
            if message not in str(error):
                raise
        else:
            raise AssertionError(f"{label}: required geometry assertion did not fail")
    print("PASS: measured C5 acceptance, C4-derived depth/contact timing, unvalidated-setting warning and hard geometry guards")
    return {"cord_depth_mm": cord_depth, "offset_mm": offset, "recess_depth_mm": depth,
            "measured_cord_mm": cord, "assumed_ring_id_mm": ring_id, "measured_ring_section_mm": section,
            "ring_squeeze_percent": 100*squeeze, "conservative_fill_percent": 100*fill,
            "cord_contact_gap_mm": cord_contact, "ring_contact_gap_mm": ring_contact,
            "retuned_depth_mm": retuned[2], "retuned_setting_requires_confirmation": retuned[10] == 0}


def check_finger_paths(rear, front, cover, rear_h, depth, projection, insert, tube, outlets, joint):
    cord_xy, bolt_xy, outlet_dia, pad_r, head_dia, cover_h, floor, wall = outlets
    body_r, cord_r, cord_offset, groove_w, tongue_w, tongue_h, seal_depth = joint
    tube_dia, tube_xy, *_ = tube
    cord_center = (-cord_offset, 0)

    def body_outline(offset, low, high):
        return (cylinder(body_r+offset, low, high, cord_center) +
                cylinder(pad_r+offset, low, high, cord_xy)).hull()

    def cover_outline(offset, low, high):
        return (cylinder(head_dia/2+wall+offset, low, high) +
                cylinder(pad_r+offset, low, high, bolt_xy)).hull()

    def head_channel(offset, low, high):
        return (cylinder(head_dia/2+offset, low, high) +
                cylinder(outlet_dia/2+offset, low, high, bolt_xy)).hull()

    require_zero(head_channel(-0.01, floor+0.01, cover_h) ^ cover,
                 "Bolt cover head chamber/channel blocked")
    require_zero((head_channel(1.99, floor+0.01, cover_h-0.01) -
                  head_channel(0.01, floor, cover_h))-cover,
                 "Bolt cover wall below nominal 2mm")
    require_zero((cover_outline(-0.01, 0.01, floor-0.01) -
                  cylinder(outlet_dia/2+0.01, 0, floor, bolt_xy))-cover,
                 "Bolt cover floor below 2mm")
    for label, solid, xy, high in (("cord", rear, cord_xy, rear_h),
                                   ("bolt", cover, bolt_xy, floor)):
        require_zero(cylinder(outlet_dia/2-0.01, 0, high, xy) ^ solid,
                     f"{label} finger outlet blocked")
        require_zero(annulus(outlet_dia/2+0.01, pad_r-0.05, 0.01, floor-0.01, xy)-solid,
                     f"{label} finger pad is not smooth/supported")
    assembled_cover = cover.translate([0, 0, -cover_h])
    plastic = rear + front + assembled_cover
    require_zero(assembled_cover ^ (rear+front), "Bolt cover interferes with fixture")
    hardware = (cylinder(2, -4, 20) + cylinder(3.5, -4, 0) +
                annulus(2, insert/2, rear_h+depth, rear_h+depth+8))
    require_zero(hardware ^ plastic, "Nominal M4x20/7x4 head/8mm insert interference")
    require_zero(cylinder(tube_dia/2+1, -0.5, 0, tube_xy) ^ assembled_cover,
                 "Bolt cover crowds PTFE inlet")

    # Deliberately open 0.05mm seams so flat CAD faces cannot substitute for guards.
    outer_gap = (body_outline(0.1, rear_h-0.025, rear_h+0.025) -
                 cylinder(cord_r+groove_w/2+0.01, rear_h-0.1, rear_h+0.1, cord_center))
    cover_gap = cover_outline(0.1, -0.025, 0.025)-head_channel(0, -0.1, 0.1)
    plastic = plastic-outer_gap-cover_gap
    perimeter_guard = (body_outline(0.3, rear_h-0.6, rear_h+0.6) -
                       body_outline(-0.05, rear_h-0.7, rear_h+0.7))
    cover_guard = cover_outline(0.3, -0.6, 0.6)-cover_outline(-0.05, -0.7, 0.7)
    inlet_plug = cylinder(tube_dia/2+0.1, -0.1, 0.1, tube_xy)
    bolt_plug = cylinder(outlet_dia/2+0.1, -cover_h-0.1, -cover_h+0.1, bolt_xy)
    cord_plug = cylinder(outlet_dia/2+0.1, -0.1, 0.1, cord_xy)
    # Ideal barriers check path isolation, NOT actual elastomer shape or sealing.
    ring_barrier = annulus(3, 5.1, rear_h+projection-0.01, rear_h+depth+0.01)
    cord_barrier = annulus(cord_r-groove_w/2-0.01, cord_r+groove_w/2+0.01,
                           rear_h-tongue_h-seal_depth-0.01, rear_h-tongue_h+0.01, cord_center)
    domain = m3.Manifold.cube([80, 70, 60]).translate([-45, -35, -15])
    source = cylinder(0.1, rear_h-0.6, rear_h-0.4, tube_xy)
    outside = cylinder(0.2, 0, 1, (25, 25))
    base = plastic + hardware + inlet_plug
    guarded = base + perimeter_guard + cover_guard
    cases = [
        ("neither seal, both outlets covered", guarded+bolt_plug+cord_plug, False),
        ("neither seal, bolt outlet open", guarded+cord_plug, True),
        ("neither seal, cord outlet open", guarded+bolt_plug, True),
        ("ideal O-ring only, cord outlet covered", guarded+ring_barrier+cord_plug, False),
        ("ideal O-ring only, cord outlet open", guarded+ring_barrier, True),
        ("ideal cord only, bolt outlet covered", guarded+cord_barrier+bolt_plug, False),
        ("ideal cord only, bolt outlet open", guarded+cord_barrier, True),
        ("both ideal barriers, both outlets open", guarded+ring_barrier+cord_barrier, False),
        ("perimeter guard omitted, both outlets covered", base+cover_guard+bolt_plug+cord_plug, True),
        ("cover guard omitted, both outlets covered", base+perimeter_guard+bolt_plug+cord_plug, True),
    ]
    results = []
    for label, solid, expected_open in cases:
        require_zero(source ^ solid, f"{label}: test source blocked")
        air = domain-solid
        volume(air)
        # decompose() returns oriented boundary shells, including the enclosing
        # domain and negative solid shells. Use the innermost positive air shell.
        containing = [part for part in air.decompose() if volume(part ^ source) > 0.001]
        if not containing:
            raise AssertionError(f"{label}: no air region contains the test source")
        connected = min(containing, key=volume)
        open_path = volume(connected ^ outside) > 0.001
        if open_path != expected_open:
            raise AssertionError(f"{label}: connected-to-atmosphere={open_path}, expected {expected_open}")
        results.append({"setup": label, "connected_to_atmosphere": open_path})
    print("PASS: C5 guarded baseline, both outlet paths and independent ideal-barrier paths; "
          "each missing guard deliberately leaks")
    return {"cases": results, "artificial_seam_gap_mm": 0.05, "guard_thickness_mm": 0.3,
            "head_clearance_diameter_mm": head_dia, "head_clearance_depth_mm": cover_h-floor,
            "outlet_diameter_mm": outlet_dia, "finger_pad_diameter_mm": 2*pad_r,
            "limitations": "Ideal guards, plugs and seal barriers; physical fingers/tape/tube/printed walls must pass the baseline."}


def main():
    out = Path("tmp/oring-validation")
    out.mkdir(parents=True, exist_ok=True)
    binary = os.environ.get("OPENSCAD", "openscad")
    for part in ("rear", "front", "bosses", "coordinates"):
        openscad(binary, Path("oring-check.scad"), out/f"{part}.stl", f'check_part="{part}"')
    calibration = check_seal_calibration(binary, out)
    log = (out/"coordinates.stl.log").read_text()
    line = next(line for line in log.splitlines() if line.startswith("ECHO: ORING_DATA = "))
    enclosure_depth, split, projection, depth, locator, locator_h, pocket, insert, bore, landing, x, y = ast.literal_eval(line.split(" = ", 1)[1])
    x, y = x[0]+x[1]/1e6, y[0]+y[1]/1e6
    points = [(0,y), (0,-y), (x,0), (-x,0), (x,y-15), (-x,y-15), (x,15-y), (-x,15-y)]
    rear, rear_info = load(out/"rear.stl")
    front, front_info = load(out/"front.stl", strict=False)
    bosses, boss_info = load(out/"bosses.stl")
    require_zero(front ^ rear, "Front/rear collision")
    require_zero(front ^ bosses, "Front/boss collision")
    for i, xy in enumerate(points):
        require_zero(cylinder(bore/2, split-projection-locator_h, split+0.4, xy) ^ rear,
                     f"Bolt {i+1}: bore blockage")
        require_zero(annulus(bore/2+0.01, locator/2-0.01,
                             split-projection-locator_h+0.01, split+0.3, xy)-rear,
                     f"Bolt {i+1}: collar/root unsupported")
        require_zero(annulus(bore/2, insert/2, split, split+0.1, xy)-rear,
                     f"Bolt {i+1}: residual dimple")
        require_zero(annulus(insert/2+0.01, 5.19, split-depth+0.01, split, xy) ^ front,
                     f"Bolt {i+1}: front gland not cleared")
        require_zero(annulus(3, 5.1, split-depth-0.15, split-depth-0.01, xy)-front,
                     f"Bolt {i+1}: gland floor missing")
        require_zero(cylinder(insert/2-0.01, split-pocket-0.1, split-pocket-0.01, xy)-front,
                     f"Bolt {i+1}: insert pocket no longer blind")
    openscad(binary, Path("tolerance-test.scad"), out/"coupon-rear.stl", 'test_group="oring-rear"')
    coupon_rear, coupon_info = load(out/"coupon-rear.stl")
    check_print_overhang(out/"coupon-rear.stl")
    coupon_log = out/"coupon-rear.stl.log"
    tube = echo_data(coupon_log, "C5_TUBE")
    tube_dia, tube_xy, socket_depth, transition_h, feed_dia = tube
    outlets = echo_data(coupon_log, "C5_OUTLETS")
    joint = echo_data(coupon_log, "C5_JOINT")
    candidate_depths = echo_data(coupon_log, "C5_DEPTHS")
    if candidate_depths != [depth]:
        raise AssertionError(f"C5 must provide one cap at the production-derived depth: {candidate_depths}")
    openscad(binary, Path("tolerance-test.scad"), out/"coupon-cover.stl", 'test_group="oring-cover"')
    cover, cover_info = load(out/"coupon-cover.stl")
    check_print_overhang(out/"coupon-cover.stl")
    rear_h, front_h = enclosure_depth-split-114, split-64
    stacks = []
    finger_paths = None
    for d in candidate_depths:
        path = out/f"coupon-front-{d}.stl"
        openscad(binary, Path("tolerance-test.scad"), path, 'test_group="oring-front"', f"oring_test_depth={d}")
        cap, cap_info = load(path)
        check_print_overhang(path)
        assembled = cap.rotate([180, 0, 0]).translate([0, 0, rear_h+front_h])
        require_zero(assembled ^ coupon_rear, f"C5 depth {d}: solid interference")
        if d == depth:
            finger_paths = check_finger_paths(coupon_rear, assembled, cover, rear_h, d,
                                             projection, insert, tube, outlets, joint)
        # Compare the test's entire critical r<5.2 stack to the actual enclosure boss.
        # Use the first exported boss, move its mating face to fixture coordinates.
        pick = bosses ^ cylinder(5.1, split-projection-locator_h-0.1, split+0.21, points[0])
        actual_boss = pick.translate([-points[0][0], -points[0][1], -split]).rotate([180,0,0]).translate([0,0,rear_h])
        require_zero(actual_boss-coupon_rear, "C5 does not reproduce production boss")
        require_zero(cylinder(insert/2-0.01, 0.1, front_h-pocket-0.01)-cap,
                     f"C5 depth {d}: blind floor missing")
        for inset in (0, 0.2):
            spare = pocket-d-8-inset
            coupon_engagement = 20-rear_h-d-inset
            speaker_engagement = 60-(landing-split)-d-inset
            if spare < 0.1-1e-6 or not 0 < coupon_engagement <= 8 or not 0 < speaker_engagement <= 8:
                raise AssertionError("Insert depth or engagement exceeds finite pocket")
            stacks.append({"depth_mm": d, "inset_mm": inset, "pocket_spare_mm": spare,
                           "coupon_M4x20_engagement_mm": coupon_engagement,
                           "speaker_M4x60_engagement_mm": speaker_engagement,
                           "collar_insert_gap_mm": d-projection-locator_h+inset})
        print(f"C5 D={d}: watertight, no solid interference, blind insert fits flush/inset")
    check_tube_socket(coupon_rear, tube_dia, tube_xy, socket_depth, transition_h, feed_dia, rear_h, "C5 default")
    _, cord_r, cord_offset, groove_w, _, tongue_h, seal_depth = joint
    require_zero(annulus(cord_r-groove_w/2+0.01, cord_r+groove_w/2-0.01, 0.01,
                         rear_h-tongue_h-seal_depth-0.01, (-cord_offset, 0))-coupon_rear,
                 "C5 cord-groove floor lost")
    tube_result = {"cad_diameter_mm": tube_dia, "minimum_verified_wall_mm": 2,
                   "socket_depth_mm": socket_depth, "transition_height_mm": transition_h,
                   "maximum_overhang_degrees": float(np.degrees(np.arctan((tube_dia-feed_dia)/2/transition_h)))}
    print("PASS: C5 PTFE inlet has clear feed, 2mm walls and a supported cord-groove floor")
    # The head and mating faces must not mask either test seal.
    require_zero(cylinder(bore/2-0.01, 0, rear_h+projection+locator_h) ^ coupon_rear,
                 "Fixture bolt outlet blocked")
    vent = m3.Manifold.cube([1.9, 0.2, 0.2]).translate([3, -0.1, 0.1])
    require_zero(vent ^ coupon_rear, "Under-head escape vent blocked")
    result = {"local_rear": rear_info, "local_front": front_info, "bosses": boss_info,
              "coupon_rear": coupon_info, "coupon_cover": cover_info, "stacks": stacks,
              "finger_paths": finger_paths, "seal_calibration": calibration,
              "tube_socket": tube_result,
              "physical_limitations": "No clamp-strength, leak-rate, extrusion-width or layer-rounding certification."}
    (out/"report.json").write_text(json.dumps(result, indent=2)+"\n")
    print("PASS: all 8 production bosses, continuous bores/root support, C5 stack and flow-path checks")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
