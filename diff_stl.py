#!/usr/bin/env python3
"""Fixed-coordinate solid differences. Exit 0 accepted, 1 outside mask, 2 inconclusive.

Non-manifold or volume-changing imports NEVER produce an acceptance result.
Diagnostic differences remain useful, but do not silently repair the source meshes.
"""
import argparse
import hashlib
import json
from pathlib import Path
import sys

import manifold3d as m3
import numpy as np
import trimesh

VOLUME_TOLERANCE = 0.005  # mm^3; not scaled with the size of the enclosure


def import_mesh(mesh):
    if not isinstance(mesh, trimesh.Trimesh) or not len(mesh.faces):
        raise ValueError("Expected a nonempty triangle mesh")
    if not np.isfinite(mesh.vertices).all():
        raise ValueError("Mesh contains non-finite coordinates")
    _, uses = np.unique(np.sort(mesh.edges, axis=1), axis=0, return_counts=True)
    solid = m3.Manifold(m3.Mesh64(
        vert_properties=np.asarray(mesh.vertices, np.float64),
        tri_verts=np.asarray(mesh.faces, np.uint64)))
    info = {
        "watertight": bool(mesh.is_watertight),
        "winding_consistent": bool(mesh.is_winding_consistent),
        "non_two_use_edges": int(np.count_nonzero(uses != 2)),
        "degenerate_faces": int(np.count_nonzero(mesh.area_faces < 1e-12)),
        "vertices": len(mesh.vertices), "triangles": len(mesh.faces),
        "surface_area_mm2": float(mesh.area),
        "signed_volume_mm3": float(mesh.volume),
        "bounds_mm": mesh.bounds.tolist(),
        "backend_status": str(solid.status()),
    }
    if solid.status() != m3.Error.NoError:
        info.update(valid=False, error="Boolean import rejected the input")
        return None, info
    loss = float(solid.volume() - mesh.volume)
    info.update(imported_volume_mm3=float(solid.volume()), import_volume_delta_mm3=loss)
    info["valid"] = bool(mesh.is_watertight and mesh.is_winding_consistent and
                         mesh.volume > 0 and abs(loss) <= VOLUME_TOLERANCE)
    return solid, info


def volume(solid):
    if solid.status() != m3.Error.NoError:
        raise ValueError(f"Boolean operation failed: {solid.status()}")
    result = float(solid.volume())
    if not np.isfinite(result):
        raise ValueError("Boolean returned a non-finite volume")
    return result


def compare(baseline, candidate, allowed):
    a, ai = import_mesh(baseline)
    b, bi = import_mesh(candidate)
    mask, mi = import_mesh(allowed)
    report = {"status": "inconclusive", "tolerance_mm3": VOLUME_TOLERANCE,
              "baseline": ai, "candidate": bi, "allowed_region": mi}
    if a is None or b is None or mask is None or not mi["valid"]:
        report["reason"] = "Boolean input rejected or allowed-region mesh invalid"
        return report, {}
    differences = {"added": b-a, "removed": a-b}
    differences.update({"added-outside": differences["added"]-mask,
                        "removed-outside": differences["removed"]-mask})
    quantities = {key: volume(value) for key, value in differences.items()}
    report["volumes_mm3"] = quantities
    report["diagnostic_bounds_mm"] = {}
    for key, solid in differences.items():
        vertices = np.asarray(solid.to_mesh64().vert_properties)[:, :3]
        report["diagnostic_bounds_mm"][key] = (
            [vertices.min(axis=0).tolist(), vertices.max(axis=0).tolist()] if len(vertices) else None)
    report["raw_signed_volume_delta_mm3"] = bi["signed_volume_mm3"]-ai["signed_volume_mm3"]
    report["net_boolean_volume_delta_mm3"] = quantities["added"]-quantities["removed"]
    report["delta_disagreement_mm3"] = (
        report["net_boolean_volume_delta_mm3"]-report["raw_signed_volume_delta_mm3"])
    report["surface_area_delta_mm2"] = bi["surface_area_mm2"]-ai["surface_area_mm2"]
    report["topology_note"] = (
        "Counts/areas include retessellation and degenerate/internal sheets; "
        "they do not establish solid equality or prove that a difference is topology-only.")
    if not ai["valid"] or not bi["valid"]:
        report["reason"] = "Non-manifold, inconsistent, or volume-changing input; differences are DIAGNOSTIC ONLY"
    elif abs(report["delta_disagreement_mm3"]) > VOLUME_TOLERANCE:
        report["reason"] = "Independent signed-volume delta disagrees with the Boolean result"
    elif any(value < -VOLUME_TOLERANCE for value in quantities.values()):
        report["reason"] = "Boolean difference returned a materially negative solid volume"
    elif any(abs(quantities[key]) > VOLUME_TOLERANCE for key in ("added-outside", "removed-outside")):
        report.update(status="out-of-region", reason="Material change outside the declared region")
    else:
        report.update(status="accepted", reason="Valid inputs; material changes confined to the declared region")
    return report, differences


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--allowed", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    try:
        paths = {"baseline": args.baseline, "candidate": args.candidate, "allowed": args.allowed}
        meshes = {key: trimesh.load(path, force="mesh") for key, path in paths.items()}
        report, differences = compare(meshes["baseline"], meshes["candidate"], meshes["allowed"])
        report["inputs"] = {key: {"path": str(path), "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
                            for key, path in paths.items()}
        report["byte_identical"] = (
            report["inputs"]["baseline"]["sha256"] == report["inputs"]["candidate"]["sha256"])
        report["difference_files"] = {}
        for key, solid in differences.items():
            output = args.out / f"{key}.stl"
            if volume(solid) > VOLUME_TOLERANCE:
                data = solid.to_mesh64()
                trimesh.Trimesh(vertices=data.vert_properties[:, :3], faces=data.tri_verts,
                                process=False).export(output)
                report["difference_files"][key] = str(output)
            else:
                output.unlink(missing_ok=True)
        # Preview transforms neither comparison input. Red=removed; green=added.
        overlay = [f'color([0.65,0.65,0.7,0.18]) import({json.dumps(str(args.baseline.resolve()))});']
        for key, color in (("added", "[0.1,0.8,0.2,1]"), ("removed", "[0.95,0.15,0.1,1]")):
            if key in report["difference_files"]:
                path = Path(report["difference_files"][key]).resolve()
                overlay.append(f"color({color}) import({json.dumps(str(path))});")
        (args.out / "overlay.scad").write_text("\n".join(overlay) + "\n")
    except (ValueError, OSError, RuntimeError) as error:
        report = {"status": "inconclusive", "reason": str(error)}
    (args.out / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    return {"accepted": 0, "out-of-region": 1, "inconclusive": 2}[report["status"]]


if __name__ == "__main__":
    sys.exit(main())
