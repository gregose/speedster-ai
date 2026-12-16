# SpeedsterAI — 3D Printed Speedster Speaker Enclosure

A 3D-printable [OpenSCAD](https://openscad.org/) enclosure for Paul Carmody's [Speedster](https://sites.google.com/site/undefinition/bookshelf-speakers/speedster) bookshelf speakers — designed from scratch with AI, optimized for FDM printing, and engineered to match Carmody's original acoustic spec.

The specifications and print files below are for **B0**, the default enclosure. The [P3 candidate](docs/p3.md) has its own [CAD](speedster-p3.scad) and [damping fill guide](docs/p3-fill-instructions.md). P3 is not yet approved for production.

| | |
|---|---|
| ![3/4 Front](renders/three_quarter_front.png) | ![3/4 Back](renders/three_quarter_back.png) |
| ![Front](renders/front.png) | ![Back](renders/back.png) |

## Why This Project

**Designed with AI from day one.** The entire enclosure was developed iteratively with an AI agent ([GitHub Copilot CLI](https://github.com/features/copilot)) working directly in OpenSCAD code. The workflow: describe a feature or problem → the agent writes or modifies the parametric model → export STLs → review in the slicer → iterate. Over 19 sessions, this loop produced the geometry, caught component collisions (tweeter-port overlap, crossover-woofer interference), built a [validation suite](docs/development.md#validating-the-design) for faster iteration without regressions, and documented every decision for future work. The full design history — including dead ends and reverted approaches — is preserved in [`docs/copilot.md`](docs/copilot.md). The agent runs in a [sandboxed devcontainer](docs/development.md#development-container) with only project files and a scope-limited token, so it has the tools it needs without host access.

**Every feature is designed for FDM.** The curved enclosure shape looks organic, but every surface was constrained for printability. The front roundover follows a [cubic Hermite spline](docs/design.md#front-edge-roundover) tuned to exactly 45° maximum overhang. Port flares, crossover bosses, and pillar braces all print without supports. A [tolerance test print](docs/printing.md#tolerance-test-print) calibrates every fit-critical dimension to your specific printer before committing to the full build.

**Acoustic fidelity to Carmody's design.** Same drivers, same crossover, same port tuning — the enclosure is the only thing that changed. Internal volume is approximately [5.64L net / 5.31L effective](docs/analysis.md) after the rear-wall taper (Carmody spec: 5.5L). The port dimensions are unchanged. What the original *couldn't* do: a 20mm baffle roundover for diffraction control, curved walls to break up standing waves, and port entry/exit flares to reduce chuffing. A [validation suite](docs/development.md#validating-the-design) runs at every build to verify all clearances and component fits.

| Exploded Front | Exploded Back |
|----------------|---------------|
| ![Exploded Front](renders/exploded_front.png) | ![Exploded Back](renders/exploded_back.png) |

| Side | Top |
|------|-----|
| ![Side](renders/side.png) | ![Top](renders/top.png) |

## Specifications

| | Original (Carmody) | SpeedsterAI |
|---|---|---|
| Internal volume | 5.5 L | ~5.64 L net / ~5.31 L effective |
| Port | 1.375" dia × 4.5" long | Same + entry bell / exit chamfer |
| Woofer | Tang Band W4-1720 | Same (heat-set inserts) |
| Tweeter | Fountek NeoCD1.0 | Same (heat-set inserts) |
| Wall | 1/2" MDF | 10mm PETG (5–6 perimeters) |
| Shape | Rectangular box | Curved-back wedge |
| Baffle roundover | None | 20mm Hermite spline |
| Bracing | None | 8× pillar pairs with interlocks |

## Design Highlights

- **Curved-back wedge** — quadratic taper from 180×264mm baffle to 118×211mm back over 205mm depth
- **Tongue-and-groove split** — self-aligning airtight seal at the split plane, no gasket trimming
- **8 bolted pillar pairs** — wall reinforcement + shear-resistant alignment via interlock boss/recess
- **Rear-bolt face seals** — C5-selected 3.0mm recesses, derived from cord depth plus a 0.8mm offset; existing alignment and perimeter seal unchanged
- **Internal crossover mounting** — HP and LP boards on opposite walls with heat-set insert bosses
- **Component envelope validation** — analytical clearance assertions and 21 geometric checks, plus focused O-ring and fixed-coordinate STL regression tools

See [docs/design.md](docs/design.md) for the full engineering breakdown.

| Component Fit Front | Component Fit Back |
|---------------------|-------------------|
| ![Component Fit Front](renders/component_fit_front.png) | ![Component Fit Back](renders/component_fit_back.png) |

## Get the STLs

- [Front half](models/speedster-ai-front.stl) — print baffle-face down
- [Back half](models/speedster-ai-back.stl) — print flat back-face down
- [Combined cord/O-ring test](models/oring-tolerance-test.stl) — rear fixture, one derived-depth cap (currently 3.0mm) and guarded bolt cover, with two finger-stop outlets; [procedure and diagram](docs/printing.md#c5-cord-and-o-ring-test)
- [Complete tolerance set](models/tolerance-test.stl) — existing tests unchanged, plus C5

The 3.0mm setting passed the user's combined-seal C5 gentle-puff test. **When final material arrives, retune the cord with C4, then confirm one C5 at the derived depth.** Full-enclosure sealing remains unverified. Whole-speaker STL regression is **inconclusive** because of non-manifold geometry and volume-changing Boolean imports; see the [qualified verification results](docs/analysis.md#rear-bolt-seal-verification).

Designed for the Bambu Lab H2D; the speaker halves need at least a **180 × 264 × 127mm** build volume, plus any brim/bed margin. PETG, 0.2mm layers, 5–6 perimeters.

## Quick Start

```bash
./render.sh          # Generate PNG renders (Blender Cycles, photorealistic)
./render.sh --fast   # Generate PNG renders (OpenSCAD, faster)
./export.sh          # Export print-ready STLs
./validate.sh        # Run full analytical and geometric validation
python3 validate_oring.py  # Check local seal geometry and coupon stacks
```

Open `speedster-ai.scad` in [OpenSCAD](https://openscad.org/) to explore the parametric model. All dimensions are parameters at the top of the file.

### Optional driver models

Open [driver-models.scad](driver-models.scad) in OpenSCAD for a mechanical fit reference, not a printable part. In the Customizer, set `part` to `"woofer"` (Tang Band W4-1720), `"tweeter"` (Fountek NeoCD1.0) or `"installed"` (default). The pair uses the baffle coordinates in mm: woofer flange back at `(0, -45, 0)` and tweeter faceplate front at `(0, 55, 0)`, with +Z into the cabinet.

`w_variant="82"` uses the drawn woofer depth behind the baffle; `"86"` models a deeper motor position. Set `tolerance="max"` for maximum material at the modelled tolerances, `show_connectors=true` for estimated spade clearances, or `tweeter_up=false` to turn the tweeter terminals down. The source distinguishes drawing dimensions `[D]`, scaled estimates `[S]` and assumptions `[A]`. Enclosure validation still uses [component-envelopes.scad](component-envelopes.scad).

The tweeter model retains the drawing's Ø3.5 mm holes. M4 screws fit one physical faceplate, but its holes were not measured. That fit does not guarantee M4 clearance on other units or confirm screw engagement in [P3's unapproved 8 mm blind pockets](docs/p3.md#driver-interfaces).

## Documentation

| Doc | Contents |
|-----|----------|
| [Printing & Assembly](docs/printing.md) | Print settings, tolerance calibration, step-by-step assembly, full BOM |
| [Design Details](docs/design.md) | Engineering rationale for every feature — port flares, roundover math, pillar system |
| [Development Guide](docs/development.md) | SCAD usage, render/export/validate pipelines, devcontainer setup |
| [Design Analysis](docs/analysis.md) | Verification data — volume measurements, clearance margins, collision results |
| [AI Design History](docs/copilot.md) | Design session log — decisions, iterations, and dead ends |

## File Structure

```
speedster-ai/
├── speedster-ai.scad         # Parametric OpenSCAD enclosure model
├── driver-models.scad        # Optional woofer and tweeter fit references
├── component-envelopes.scad  # Component clearance envelopes + validation assertions
├── tolerance-test.scad       # Printer tolerance calibration print
├── export.sh                 # STL export pipeline
├── render.sh                 # Render pipeline (10 PNG views, Blender or --fast OpenSCAD)
├── validate.sh               # Validation pipeline (assertions + collision checks)
├── validate.py               # Geometric collision detection (trimesh + manifold3d)
├── copilot.sh                # Launch Copilot CLI in the devcontainer
├── models/                   # Exported STL files
├── renders/                  # Generated PNG renders
├── references/               # Component datasheets
└── docs/                     # Detailed documentation
    ├── printing.md           # Print settings, assembly, BOM
    ├── design.md             # Engineering design details
    ├── development.md        # Dev guide, pipelines, devcontainer
    ├── analysis.md           # Design verification data
    └── copilot.md            # AI agent design context
```

## License

Enclosure design files are provided for personal/hobby use. The Speedster speaker design is by Paul Carmody. Crossover schematic and driver selection are his work.
