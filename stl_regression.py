#!/usr/bin/env python3
"""Compare original committed artifacts, unchanged-source exports, and current STLs.

Run from the repository root after export.sh. No alignment, rescaling or repairs.
Exit 2 means inconclusive, never successful acceptance of invalid Boolean inputs.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys


def openscad(binary, source, output, *defines):
    command = [binary, str(source), "--backend=manifold", "-o", str(output)]
    for definition in defines:
        command.extend(["-D", definition])
    result = subprocess.run(command, capture_output=True, text=True, timeout=600)
    output.with_suffix(output.suffix + ".log").write_text(result.stdout + result.stderr)
    if result.returncode or "ERROR:" in result.stderr or not output.is_file():
        raise RuntimeError(f"OpenSCAD failed for {output}:\n{result.stderr}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--openscad", default=os.environ.get("OPENSCAD", "openscad"))
    parser.add_argument("--out", type=Path, default=Path("tmp/stl-regression"))
    parser.add_argument("--prepare-only", action="store_true",
                        help="Capture and hash Git inputs on the host, without OpenSCAD/Python geometry packages")
    parser.add_argument("--prepared", action="store_true",
                        help="Use verified snapshots when worktree Git metadata is outside the container mount")
    args = parser.parse_args()
    manifest = json.loads(Path("stl-baseline.json").read_text())
    args.out.mkdir(parents=True, exist_ok=True)
    source_dir = args.out / "unchanged-source"
    baseline_dir = args.out / "baseline"
    source_dir.mkdir(exist_ok=True)
    baseline_dir.mkdir(exist_ok=True)
    if args.prepare_only and args.prepared:
        raise ValueError("--prepare-only and --prepared are mutually exclusive")
    snapshots = {}
    if not args.prepared:
        for name in ("speedster-ai.scad", "component-envelopes.scad", "tolerance-test.scad"):
            content = subprocess.run(["git", "show", f"{manifest['commit']}:{name}"],
                                     check=True, capture_output=True).stdout
            target = source_dir / name
            target.write_bytes(content)
            snapshots[str(target.relative_to(args.out))] = hashlib.sha256(content).hexdigest()
        for path, digest in manifest["sha256"].items():
            original = subprocess.run(["git", "show", f"{manifest['commit']}:{path}"],
                                      check=True, capture_output=True).stdout
            if hashlib.sha256(original).hexdigest() != digest:
                raise ValueError(f"Committed baseline hash does not match the manifest: {path}")
            baseline = baseline_dir / Path(path).name
            if baseline.exists() and baseline.read_bytes() != original:
                raise ValueError(f"Refusing to overwrite a different preserved baseline: {baseline}")
            if not baseline.exists():
                baseline.write_bytes(original)
            snapshots[str(baseline.relative_to(args.out))] = digest
        (args.out/"prepared.json").write_text(json.dumps(
            {"commit": manifest["commit"], "sha256": snapshots}, indent=2)+"\n")
    prepared = json.loads((args.out/"prepared.json").read_text())
    if prepared["commit"] != manifest["commit"]:
        raise ValueError("Prepared snapshot has a different baseline commit")
    expected = {f"unchanged-source/{name}" for name in
                ("speedster-ai.scad", "component-envelopes.scad", "tolerance-test.scad")}
    expected.update(f"baseline/{Path(path).name}" for path in manifest["sha256"])
    if set(prepared["sha256"]) != expected:
        raise ValueError("Prepared snapshot file set does not match the required Git inputs")
    for name, digest in prepared["sha256"].items():
        if hashlib.sha256((args.out/name).read_bytes()).hexdigest() != digest:
            raise ValueError(f"Prepared snapshot changed: {name}")
    if args.prepare_only:
        print(f"Verified Git inputs preserved in {args.out}")
        return 0
    summary = {"baseline_manifest": manifest, "halves": {}}
    exit_code = 0
    for half in ("front", "back"):
        path = f"models/speedster-ai-{half}.stl"
        baseline = baseline_dir / Path(path).name
        if hashlib.sha256(baseline.read_bytes()).hexdigest() != manifest["sha256"][path]:
            raise ValueError(f"Prepared baseline no longer matches the committed artifact: {path}")
        wrapper = source_dir / f"{half}.scad"
        rotation = "rotate([180,0,0]) " if half == "back" else ""
        wrapper.write_text(f"include <speedster-ai.scad>\n{rotation}{half}_half();\n")
        unchanged = source_dir / f"{half}.stl"
        openscad(args.openscad, wrapper, unchanged, "render_mode=99")
        allowed = args.out / f"{half}-allowed.stl"
        openscad(args.openscad, Path("oring-diff-regions.scad"), allowed, f'half="{half}"')
        reports = {}
        for label, candidate in (("unchanged-source", unchanged), ("current", Path(path))):
            output = args.out / f"{half}-{label}"
            result = subprocess.run([sys.executable, "diff_stl.py", str(baseline), str(candidate),
                                     "--allowed", str(allowed), "--out", str(output)],
                                    capture_output=True, text=True, timeout=600)
            if result.returncode not in (0, 1, 2) or not (output / "report.json").exists():
                raise RuntimeError(f"Diff failed:\n{result.stdout}\n{result.stderr}")
            report = json.loads((output / "report.json").read_text())
            reports[label] = report
            print(f"{half} {label}: {report['status']}; byte_identical={report.get('byte_identical')}; "
                  f"volumes_mm3={report.get('volumes_mm3')}")
            if label == "current":
                exit_code = max(exit_code, result.returncode)
            elif not report.get("byte_identical"):
                print(f"BASELINE DISCREPANCY: {half} source export differs from the original artifact.")
                exit_code = max(exit_code, 2)
        summary["halves"][half] = reports
    (args.out / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(f"Reports and diagnostic solids: {args.out}; exit={exit_code}")
    return exit_code


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        print(f"STL comparison inconclusive: {error}", file=sys.stderr)
        sys.exit(2)
