#!/bin/bash
# SpeedsterAI — STL Export Pipeline
# Exports print-ready front and back half STLs from speedster-ai.scad
#
# Usage: ./export.sh [--tests-only] [output_dir]
#   output_dir defaults to ./models/
#   --tests-only leaves the speaker STL files untouched
#
# Output files:
#   speedster-ai-front.stl  — Front half (print baffle-face down, already oriented)
#   speedster-ai-back.stl   — Back half (print flat back-face down, rotated 180°)
#
# Requires OpenSCAD installed at the standard macOS location.
# Full renders take ~2-3 minutes per half.

set -euo pipefail

SCAD="speedster-ai.scad"
TESTS_ONLY=false
if [ "${1:-}" = "--tests-only" ]; then
    TESTS_ONLY=true
    shift
fi
OUTDIR="${1:-models}"

# Auto-detect OpenSCAD
if [ -z "${OPENSCAD:-}" ]; then
    if command -v openscad &>/dev/null; then
        OPENSCAD="openscad"
    elif [ -x "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD" ]; then
        OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
    else
        echo "Error: OpenSCAD not found. Install it or set OPENSCAD env var." >&2
        exit 1
    fi
fi

if [ ! -f "$SCAD" ]; then
    echo "Error: $SCAD not found. Run from project root." >&2
    exit 1
fi

mkdir -p "$OUTDIR" tmp
TMPDIR=$(mktemp -d tmp/export.XXXXXX)
trap "rm -rf $TMPDIR" EXIT

SCAD_ABS="$(cd "$(dirname "$SCAD")" && pwd)/$(basename "$SCAD")"

echo "Exporting STLs to $OUTDIR/..."
echo ""

export_mesh() {
    local input="$1" output="$2"
    shift 2
    if ! "$OPENSCAD" "$input" --backend=manifold "$@" -o "$output" >"$TMPDIR/export.log" 2>&1; then
        cat "$TMPDIR/export.log" >&2
        return 1
    fi
    if grep -E '^ERROR:' "$TMPDIR/export.log"; then
        return 1
    fi
    grep -E 'Status|Genus|Vertices|Facets|WARNING' "$TMPDIR/export.log" || true
    test -s "$output"
}

if [ "$TESTS_ONLY" = false ]; then
# Export front half
echo "Exporting front half..."
cat > "$TMPDIR/front.scad" << EOF
include <$SCAD_ABS>
front_half();
EOF
export_mesh "$TMPDIR/front.scad" "$OUTDIR/speedster-ai-front.stl" -D 'render_mode=99'

# Export back half (rotated so flat back face is on build plate)
echo "Exporting back half..."
cat > "$TMPDIR/back.scad" << EOF
include <$SCAD_ABS>
rotate([180,0,0]) back_half();
EOF
export_mesh "$TMPDIR/back.scad" "$OUTDIR/speedster-ai-back.stl" -D 'render_mode=99'
fi

echo "Exporting tolerance tests and the C5 seal fixture..."
export_mesh tolerance-test.scad "$OUTDIR/tolerance-test.stl"
export_mesh tolerance-test.scad "$OUTDIR/oring-tolerance-test.stl" -D 'test_group="oring"'

echo ""
echo "Done. STLs saved to $OUTDIR/"
ls -lh "$OUTDIR"/*.stl
