# Development Guide

Instructions for working with the SpeedsterAI OpenSCAD model — rendering, exporting, validating, and the development container. For a project overview, see the [README](../README.md).

## Prerequisites

- [OpenSCAD](https://openscad.org/) (tested with 2024.x nightly builds with Manifold backend)
- For printing: slicer software (Bambu Studio, PrusaSlicer, etc.)
- For geometric validation: Python 3 with `pip install trimesh manifold3d numpy`

## Using the SCAD File

Open `speedster-ai.scad` in OpenSCAD. The default view shows the full assembled enclosure. Check the console for volume estimation and driver fit diagnostics.

### Rendering

Run `./render.sh` to generate 9 standard PNG renders (1920×1080) in the `renders/` directory:

| View | Description |
|------|-------------|
| `front.png` | Front baffle face — driver cutouts, roundover, heat-set insert holes |
| `back.png` | Back panel — terminal recess, port exit flare, bolt counterbores |
| `side.png` | Side profile — taper from wide baffle to narrow back |
| `three_quarter_front.png` | 3/4 front isometric — hero shot |
| `three_quarter_back.png` | 3/4 back isometric — terminal + port + taper |
| `exploded_front.png` | Exploded from front — split halves, pillar interlocks, tongue-and-groove |
| `exploded_back.png` | Exploded from back — port tube, crossover bosses, internal features |
| `component_fit_front.png` | Component envelopes from front — transparent shell with color-coded internals |
| `component_fit_back.png` | Component envelopes from back — port tube, crossover boards, binding posts |

The `render_mode` variable can also be set from CLI: `openscad -D render_mode=1` for exploded, `=2` for front half only, `=3` for back half only, `=4` for inner cavity, `=5` for component fit.

### Exporting for Print

Run `./export.sh` to generate print-ready STL files in the `models/` directory:

```bash
./export.sh           # exports to models/ (default)
./export.sh mydir/    # exports to custom directory
./export.sh --tests-only  # tolerance fixtures only; preserves speaker STLs
```

This uses the Manifold backend and reports geometry status. The default exports both halves and the tolerance fixtures; `--tests-only` skips both speaker exports. Review generated STLs in your slicer before printing.

Alternatively, in the OpenSCAD GUI, uncomment ONE export option at the bottom of the file, then Render (F6) and Export as STL (F7).

### Adjusting Volume

Change `enclosure_depth` (currently 205mm). The echo block reports estimated volume. Each 1mm of depth change ≈ 0.033L. The measured `inner_cavity()` mesh is 5.821L gross after the 5mm rear-wall taper (5.838L before it); the net estimate is ~5.64L and the effective air volume is ~5.31L after the estimated 0.33L crossover displacement. The SCAD Simpson's rule echo does not include the cavity floor/back insets and overestimates by about 0.08L because it uses only 3 sample points and doesn't fully capture the roundover zone. For precise volume changes, export `inner_cavity()` with `validation_export=1` and measure the STL mesh.

### Validating the Design

Run `./validate.sh` to execute the full validation pipeline:

```bash
./validate.sh               # Full validation (assertions + geometric collision checks)
./validate.sh --skip-geometric  # Fast mode — assertions only (~2s)
```

**Phase 1 — Analytical assertions (22 checks):** Runs inside OpenSCAD at every render. Checks driver fit, cavity clearances, tweeter-port separation, crossover positioning, PCB corner containment, binding post fit, split plane validity, volume tolerance, and print envelope compliance.

**Phase 2 — Geometric collision detection (21 checks):** Python script (`validate.py`) exports each component envelope as STL, then uses trimesh + manifold3d to verify 6 cavity containment checks and 15 pair-wise collision checks across all internal components. Requires `pip install trimesh manifold3d numpy`.

The component fit can also be inspected visually with `render_mode=5` (transparent enclosure + color-coded component envelopes).

### Coordinate System

- **Z axis:** 0 at front baffle face, increasing toward back
- **Y axis:** Vertical, positive up. Woofer at y=−45, tweeter at y=+55
- **X axis:** Horizontal, positive right (facing speaker)

### O-ring checks and geometric STL regression

After a geometry change, run the full pipeline, export the speaker and tolerance STLs, and regenerate renders. Do not commit until the user has reviewed the generated STLs in a slicer and approved committing.

```bash
./validate.sh
./export.sh
python3 validate_oring.py
python3 -m unittest -v test_diff_stl
python3 stl_regression.py
./render.sh
```

`validate_oring.py` checks the rear collar/bore/root geometry, C4-to-C5 depth coupling, retained clearance guards, and the C5 insert/bolt stack, printability and guarded air paths. Its ideal seal barriers do not certify rubber deformation, physical sealing or clamp strength.

`stl-baseline.json` pins the print-validated commit and original STL hashes. `stl_regression.py` verifies those artifacts and re-exports their source; `diff_stl.py` compares added and removed material in fixed export coordinates against the bounded masks in `oring-diff-regions.scad` (the bolt boss-face O-ring regions, the crossover boss wall-side end regions, the HP standoff that moved from its top-rear hole to its bottom-front hole, and the inner back-wall taper band). Never repair or replace the baseline to obtain a pass.

Reports, diagnostic solids and preview SCADs go under `tmp/stl-regression/`. Exit **0** means accepted geometry, **1** means an out-of-region change, and **2** means inconclusive input; invalid or volume-changing imports cannot pass. The current whole-STL comparison is **inconclusive** because the baseline meshes are non-manifold.

If Git metadata is unavailable inside the container, prepare references on the host before running the comparisons there:

```bash
python3 stl_regression.py --prepare-only
devcontainer exec --workspace-folder . python3 stl_regression.py --prepared
```

## Development Container

The project includes a devcontainer that serves two purposes: a reproducible development environment with all tools pre-installed, and a security boundary for AI-assisted work. It runs an x86_64 Linux container with OpenSCAD nightly (Manifold backend — 10-100× faster CSG than CGAL), Python validation tools, and GitHub Copilot CLI.

The container is isolated from the host OS — the AI agent can run OpenSCAD, export STLs, execute validation scripts, and iterate on the design, but it has no access to the host filesystem, network services, or system resources outside the project directory. The GitHub token used is a fine-grained PAT scoped to only the "Copilot Requests" permission — it cannot read repositories, push code, or access any other GitHub API. This lets the agent work at full speed (render, validate, export in seconds) while limiting the blast radius of any mistake to the project workspace.

### Prerequisites

- [Docker](https://www.docker.com/) or [Colima](https://github.com/abiosoft/colima) (macOS)
- [devcontainer CLI](https://github.com/devcontainers/cli): `npm install -g @devcontainers/cli`
- [Docker Buildx](https://github.com/docker/buildx): `brew install docker-buildx` (link with `mkdir -p ~/.docker/cli-plugins && ln -sfn $(which docker-buildx) ~/.docker/cli-plugins/docker-buildx`)

**Colima users (Apple Silicon):** Start with Rosetta support for x86_64 emulation:
```bash
colima start --vm-type vz --vz-rosetta --mount-type virtiofs --cpu 4 --memory 8 --disk 100
```

### Quick Start

1. **Store a GitHub token** (fine-grained PAT with only "Copilot Requests" permission):
   ```bash
   # Create token at: https://github.com/settings/personal-access-tokens/new
   security add-generic-password -a copilot -s speedster-ai-copilot -w "github_pat_..."
   ```

2. **Launch Copilot CLI in the container:**
   ```bash
   ./copilot.sh
   ```
   This builds the container on first run, forwards your git identity, and starts an interactive Copilot session with full tool access.

3. **Run tools directly:**
   ```bash
   devcontainer exec --workspace-folder . ./validate.sh          # Full validation
   devcontainer exec --workspace-folder . ./export.sh            # Export STLs
   devcontainer exec --workspace-folder . ./render.sh            # Generate renders
   ```

### What's in the Container

| Tool | Purpose |
|------|---------|
| OpenSCAD nightly (Manifold) | Fast CSG rendering — STL exports in ~4s |
| Python 3 + trimesh + manifold3d | Geometric collision detection |
| xvfb | Headless OpenGL for `--preview` renders |
| GitHub Copilot CLI | AI-assisted development |
| GitHub CLI + Node.js | GitHub integration |

Copilot session state persists across container rebuilds via a named Docker volume.
