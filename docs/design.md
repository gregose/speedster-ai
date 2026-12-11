# Design Details

Detailed engineering notes on the SpeedsterAI enclosure design. For a project overview, see the [README](../README.md).

## Curved-Back Wedge Shape

Quadratic taper (power 2.0) from 180×264mm baffle to 118×211mm back over 205mm depth. Concentrates volume near the baffle where driver clearance matters most, then tapers aggressively toward the back. The curved side walls also break up internal standing waves that plague rectangular cabinets.

## Front Edge Roundover

20mm front edge roundover with a cubic Hermite spline profile, plus a 2mm 45° baffle edge chamfer. The profile is defined by `roundover_inset_at(z)` — a compound function with two zones:

1. **Baffle edge chamfer** (z=0 to z=2mm): Linear 45° bevel softens the front face edge.
2. **Hermite cubic** (z=2mm to z=33mm): Smooth G1-continuous curve blending to the full body width. The ratio `roundover_depth / baffle_roundover = 33/20 = 1.65` ensures the slope magnitude is monotonically decreasing, keeping max overhang at exactly 45° for FDM printability.

Reduces diffraction effects above ~2737 Hz. The original MDF box had sharp baffle edges — any roundover is an improvement.

## Back Edge Chamfer

2mm 45° bevel on the back face edge, mirroring the front baffle edge chamfer. Defined by `back_inset_at(z)` — a linear function from `z = enclosure_depth - back_edge_chamfer` (203mm) to `z = enclosure_depth` (205mm). Breaks up the sharp 90° corner where the back face meets the side walls.

Printable without supports: the back half prints back-face-down, so the chamfer is at the bed and the outer wall grows outward from it. The chamfer inset is combined with the front roundover inset in `cross_section_at(z)`, keeping the logic unified. Does not affect internal dimensions — the inner cavity stops at `z = enclosure_depth - wall` (195mm), well before the chamfer zone.

## Inner Cavity Floor Taper

Extra wall inset near the cavity floor (`cavity_floor_taper = 5`) that gradually opens the cavity over 5mm. At z=wall (10mm), the inner cross-section has an additional 10mm inset per side (effectively doubling wall thickness to ~32mm). This linearly tapers to zero by z=15mm, where normal wall thickness resumes.

**Problem:** Without the taper, the print transitions from fully solid to hollow in a single layer at z=10mm — a 63% drop in material per layer. The sudden pressure/thermal change causes a visible ridge on the outer wall.

**Solution:** `cavity_floor_inset_at(z)` adds a linear extra inset to `inner_cross_section_at()`, spreading the solid→hollow transition across ~25 layers (at 0.2mm). Volume impact is ~0.02L (0.3%) — negligible.

## Inner Cavity Back-Wall Taper

The back half prints back-face-down. Its rear wall is solid from z=205mm to the cavity's inner back wall at z=195mm; without a transition, printing changes abruptly from solid to perimeter-only walls. `cavity_back_taper = 5` and `cavity_back_inset_at(z)` add up to 10mm of inset per side at z=195mm, tapering to zero toward the cavity. The inset narrows both dimensions of `inner_cross_section_at()` while leaving the corner radius unchanged; its existing safe-radius clamp keeps rounded corners valid.

The cavity and outer-shell slice boundaries stay aligned. With the existing body slices, the inset is 0 / 0 / 4.2 / 10mm per side at z≈183.5 / 187.8 / 192.1 / 195mm. The hull interpolation makes the effective transition about 7.2mm long: 2:1 slope for the first 2.9mm, then approximately 45°. This surface faces upward in the back-half print orientation and adds no overhang.

Measured `inner_cavity()` mesh volume falls from 5.837803L to 5.820615L, a loss of 17.187cm³ (0.0172L). Using the reconciled pre-taper estimate of 5.66L net and 5.33L effective, the updated estimates are about 5.64L net and 5.31L effective. The Simpson's-rule echo does not include cavity insets.

Measured clearances with the corrected crossover envelopes: the crossover PCB rear edge is 5.81mm from the added taper material; the bottom-rear PCB corner's cavity-wall clearance remains 1.046mm. HP/LP envelope volumes remain 145,635 / 177,551mm³. Port-rib clearance is 9.57mm at the upper ribs and 11.99mm at the side ribs. The nearest LP z=177 standoff-brace clearance to the taper material is 0.98mm, with no intersection. The binding-post width check has 41.95mm available versus 20.65mm required.

## Port System

**Port dimensions:** 34.925mm diameter × 114.3mm long (Carmody spec: 1.375" × 4.5"), tuned to ~55 Hz.

**Entry flare:** 15mm concave quarter-circle bell at the cavity-side opening. Provides 3.5× area expansion at the mouth for reduced turbulence and chuffing at higher SPL.

**Exit flare:** 45° linear chamfer confined to the 10mm back wall. Bore widens linearly from 34.9mm at the inner wall to 54.9mm at the back face. Always exactly 45° overhang — fully printable without supports. (The original concave quarter-circle exit was replaced because it had 0° overhang at the mouth.)

**Gusset ribs:** 6 triangular gussets at the port tube-to-back-wall junction (15mm tall, 10mm radial, 2mm thick). Spread the tube-to-wall load across more layer lines for better FDM adhesion — the tube axis is parallel to layer lines, making this junction rely entirely on interlayer adhesion without the ribs.

## Woofer Rear Chamfer

45° chamfer on the baffle cutout interior starting at z=3mm (leaving 3mm of straight bore for screw thread engagement). Opens the bore from 96.5mm to ~110.5mm at the inner wall surface, reducing back-wave reflections off the cutout edge.

## Internal Baffle Ribs

Spoke-to-pillar stiffening rib pattern on the inner baffle surface to reduce panel resonance. The flat baffle (180×264mm) is the largest unsupported panel; ribs break it into smaller zones with higher natural frequencies.

**Layout:** Concentric ring (R=60mm) around the woofer bore + 7 radial spokes from ring to pillar/bolt positions (top-center pillar skipped — spoke would cross the tweeter bore).

**Cross-section:** Isosceles trapezoid — 9mm base (at baffle surface) tapering to 3mm tip over 10mm height. The wider base maximizes stiffness where bending stress is highest, and the taper looks more refined than rectangular ribs. The ring rib inner edge (R=55.5mm) clears the woofer bore chamfer expansion (R=55.25mm) by 0.25mm.

**Printability:** Front half prints baffle-down, so ribs grow upward from the bed — no overhang. The taper angle (~17°) is well within FDM limits.

## Split Plane & Seal

Front/back split at z=80.7mm with integral tongue-and-groove seal joint. The split plane is aligned with the port tube front end so the port stays entirely in the back half.

- **Tongue:** 3mm wide × 4mm tall ridge on front half, centered 5mm from outer wall
- **Groove:** 3.3mm wide × 6.2mm deep channel in back half (0.15mm clearance per side)
- **Seal:** Nominal 3mm rubber cord, measured at 2.85–2.90mm (2.85mm used in calculations), with 2.2mm below the closed tongue. This print-validated joint is unchanged.

Provides X-Y self-alignment during assembly plus airtight seal when compressed.

## Pillar System

8 pillar pairs at the split-plane perimeter provide:
- **Wall reinforcement** — 16mm diameter pillars stiffen the side walls
- **Bolt anchorage** — M4 heat-set inserts in front half pillars accept bolts from back
- **Alignment** — interlock boss (back half) / recess (front half) at each pillar for shear-resistant registration

Back pillars extend 30mm past the split face with a 15° taper (30mm cone) blending into the inner wall. This covers the bolt through-hole and distributes load.

### Rear enclosure-bolt O-rings (C5-selected depth)

The perimeter cord runs outside the bolt passages, leaving an air path through them. Individual boss-face O-rings close that path without rerouting the cord or changing the calibrated alignment surfaces and hard stops.

Each rear boss locates a kit NBR ring with **2.05mm measured section; ID remains assumed at 6mm**. Assemble rear back-face-down: load the perimeter cord and eight rings on the upward-facing collars, then lower the front. Do not use grease or adhesive for positioning. The front tweeter washer/O-ring arrangement is untouched.

- Boss OD remains 10mm, projection 1.61mm; front recess OD remains 10.4mm. Hard stops and the split plane do not move.
- `print_bolt_oring_depth = print_seal_depth + print_bolt_oring_offset`: the 2.2mm cord space plus the tested 0.8mm offset gives **3.0mm**. Closed ring gap is 1.39mm, giving about 32% calculated squeeze and 101% conservative fill.
- The 0.8mm offset comes from the user's successful combined-seal C5 test, not a higher universal squeeze/fill limit. With the current material, calculated first contact is 0.65mm before closure for the cord and 0.66mm for the O-ring; a groove-depth retune carries both together. Different material still needs C4 followed by one C5 confirmation at the derived depth.
- The rear locator is Ø5.7 × 1.0mm (`print_bolt_oring_locator_dia`, `print_bolt_oring_locator_h`), with a 0.6mm radial wall. It locates rather than carries clamp load. Ring ID and hardness remain unmeasured.
- One Ø4.5 passage continues through the collar, boss and root. The root overlaps the rear pillar by 0.2mm, eliminating the shallow under-boss void while preserving the front insert pocket and its blind bottom.
- The 8mm insert has 1.0mm spare depth when flush, 0.8mm when seated 0.2mm deeper. Collar-to-insert clearance is 0.39/0.59mm respectively. Recess radial pillar wall remains at least 2.8mm. These clearances do not establish insert pull-out strength.

The measured sizes affect calculations, not plastic geometry. The model recognizes only the recorded C5-tested seal stack; other settings emit an explicit unvalidated-setting warning. Positive squeeze, locator clearance, finite insert-pocket length and pillar-wall assertions remain enforced. The former 30% squeeze/85% fill assertions are not replaced with wider limits.

The rear prints collar-up with vertical bore/walls and no new unsupported collar underside; the front recess is an upward-opening pocket. The user's gentle-puff result selects this depth but does not certify full-enclosure sealing, clamp strength or worst-offset capture. See the [C5 procedure](printing.md#c5-cord-and-o-ring-test). C3 remains the original independent diameter-fit test.

## Bolt Counterbore Landing

For each of the 8 bolt positions, the taper cross-section is analyzed to find the z-depth where the wall still provides 4mm of material around the bolt center. An 8mm cylinder is cut from that z to the back exterior, creating a flat perpendicular face for the bolt head. All 8 counterbores use the shallowest landing z (~113mm) so all bolts are the same standard length (~M4×60mm).

## Crossover Mounting

HP and LP crossover boards mount on opposite side walls via M3 heat-set inserts in printed bosses. Each boss has:
- **45° triangular brace** starting at the bottom of the boss for overhang-free FDM printing
- **D-shaped cross-section** — hull of cylinder + slab eliminates crescent gaps between round boss and flat brace
- **Corner-aware positioning** — `inner_wall_x_at(z,y)` accounts for internal corner rounding. The PCB face plane and the insert pockets use the *innermost* wall point in the boss footprint (`min_wall_x_in_boss()`), so no boss protrudes past the wall and every boss keeps its minimum depth. The wall-side end uses the *outermost* wall point in the footprint (`max_wall_x_in_boss()`) plus `xover_boss_wall_embed` (0.5mm). The side walls flare outward toward the baffle, so a boss ended at the wall position of its centre left a thin crescent gap at its rounded front rim; the extra length is buried in the 10mm wall and merged by the union. Asserts keep every brace unclamped (45°) and leave at least `xover_boss_min_skin` (2mm) of wall outside the embedded end.
- **Per-board hole sets** — each board has 3 standoffs, but not the same three. `xover_holes_lp = [[43,5],[87,121],[5,121]]` and `xover_holes_hp = [[43,5],[87,121],[87,5]]` (PCB coordinates, mapped to the wall by `xover_hole_enc()`; `xover_holes_for(sign)` selects the set). The HP board's top-rear hole (5,121, a standoff at z=177, y=21) is not used. The boards are installed LP first, then HP, and once the LP board is in, that screw can't be reached with a screwdriver. Its screw moved to the bottom-front hole (87,5) at z=95, y=−95, where the body widens toward the baffle and access is fine, and the unused standoff was removed (a screwless rest would let the board buzz). Leaving the board's top-rear corner unsupported is accepted. The new standoff is the same size as the others, with a 45° brace and a boss end of 74.53mm. It meets the HP board only at the PCB face; every modeled component lies on the cavity side of the board. The PCB face plane (±49.566mm) is still set by the LP standoff at z=177, so the board position does not change.

PCB z range: 90–182mm. Clears the woofer motor depth (89.5mm) with 0.5mm margin.

## Component Envelope Validation

A comprehensive test suite verifies all internal components fit without collisions:

**Phase 1 — Analytical assertions (22 checks):** Runs inside OpenSCAD at every render. Checks driver fit, cavity clearances, tweeter-port separation, crossover positioning, PCB corner containment, binding post fit, split plane validity, volume tolerance, and print envelope compliance.

**Phase 2 — Geometric collision detection (21 checks):** Python script (`validate.py`) exports each component envelope as STL, then uses trimesh + manifold3d to verify 6 cavity containment checks and 15 pair-wise collision checks across all internal components.

The component fit can be inspected visually with `render_mode=5` (transparent enclosure + color-coded component envelopes).

## Coordinate System

- **Z axis:** 0 at front baffle face, increasing toward back
- **Y axis:** Vertical, positive up. Woofer at y=−45, tweeter at y=+55
- **X axis:** Horizontal, positive right (facing speaker)
