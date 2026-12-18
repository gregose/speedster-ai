# Printing & Assembly Guide

Complete instructions for printing, calibrating, assembling, and testing the SpeedsterAI enclosure. For a project overview, see the [README](../README.md).

**B0** is the default enclosure. For the **P3 candidate**, use the
[P3 validation settings](#p3-validation-settings) and [P3 exports](p3.md#exporting)
instead of the B0 profile.

## Print Settings

### B0 default

**Material:** PETG (mandatory for airtightness and stiffness)

**Printer:** Bambu Lab H2D (350×320×325mm build volume). Both halves verified to fit within the build envelope.

| Setting | Value | Rationale |
|---------|-------|-----------|
| Layer height | 0.2mm | Good detail/speed balance |
| Perimeters | 5–6 | Fills most of 10mm wall, airtight |
| Infill | 50–80% gyroid | Fills remaining wall, adds damping |
| Top/bottom layers | 8+ | Solid baffle and back face |
| Supports | Minimal | Driver cutouts, counterbores; roundover profile is ≤45° overhang |

**Print orientation:**
- **Front half:** Baffle face DOWN (split face up) — roundover profile designed for ≤45° overhang; best surface finish on visible face
- **Back half:** Flat back face DOWN (split face up) — large flat surface on build plate for best adhesion

### P3 validation settings

**6 wall loops and 35% cubic infill are locked for P3 production.** Use them
for the test pieces and both halves of the 16 mm shell. The 25% economy option
was declined. Orient the front baffle-down and the rear back-face-down. Do not
copy the B0 gyroid settings or treat the earlier three-loop P3 slices as validation
of this profile.

Use **normal supports** (not tree) with a **support interface** beneath the broad
face-down driver recesses. After printing, check that the support comes out of all
eight driver insert pockets (four woofer, four tweeter) and leaves them clear for
the inserts.

At these final settings, print the [tolerance tests](#tolerance-test-print) and the
[P3 hardware coupon](p3.md#exporting) before committing to the full build:

1. **Dry fit:** the tolerance-test fits and the P3 coupon's tweeter seat, blind pocket
   and binding-post panel.
2. **C4:** retune cord compression for the new material.
3. **C5:** regenerate the [C5 set](#c5-cord-and-o-ring-test) at the derived depth and
   confirm it.

The [P3 print profile](p3.md#stage-14-decision-what-to-validate) remains unqualified
until the test prints pass. Check the sliced walls and supports on both halves;
the [P3 open items](p3.md#open-items) list the hardware fits still to confirm.
The 8 mm blind tweeter pockets remain unapproved.

[Stage 15 print validation](p3-stage-15-print-validation.md) records the slicer
checks of these settings, the support trials, the 25% comparison, estimates and the
order of test prints. Keep the rear supports. Blocking support in the front tweeter
pockets is a coupon trial only.

## Tolerance Test Print

Before printing the full enclosure, print the tolerance test to calibrate printer-specific fit tolerances. The test produces small bars with feature variants at ±0.3mm in 0.1mm increments, letting you find the exact offset for your printer/material/settings combination.

![Tolerance Test Overview](../renders/tolerance-test-overview.png)

### Exporting the Test STL

```bash
openscad tolerance-test.scad -o models/tolerance-test.stl
```

### Printing the Test

Separate the groups in your slicer and use their intended print directions. The legacy groups are:

| Group | Features | Print Orientation |
|-------|----------|-------------------|
| Face-down plate (A1, A2, A5) | M4 heatset, M3 heatset, M4 counterbore | Holes face DOWN on bed (z=0 on bed) — tests ceiling bridging |
| Through-hole plate (A4) | Binding post keyhole | Either orientation (through-hole) |
| Horizontal plate (B1) | M3 crossover boss insert | Bores enter from side face (Y axis) |
| Mating pieces (C1–C3) | Tongue, groove strip, interlock boss/recess | Flat on bed |

**Match the enclosure settings** so the tolerances transfer accurately. For B0,
use PETG, 0.2mm layers and 5–6 perimeters. For P3, print the tolerance tests and the
[P3 coupon](p3.md#exporting) with the [P3 validation settings](#p3-validation-settings).

### Testing Each Feature

Each bar has 7 variants labeled with the test diameter (e.g., 5.3, 5.4, **5.6\***, 5.7...). The nominal value is marked with an asterisk (**\***). Group labels are on the front face; diameter values are on the back face.

1. **A1 / A2 — Heat-set inserts:** Press an M4 or M3 heat-set insert into each hole using a soldering iron. Find the tightest hole that still accepts the insert cleanly without excess bulging. Record that diameter.
2. **A5 — Counterbore:** Test-fit an M4 bolt head into each counterbore pocket. The bolt should drop in freely without force. The narrower through-hole above tests the bolt shank clearance.
3. **A4 — Binding post:** Test-fit a binding post terminal. The keyway slot should prevent rotation. Find the variant where the post fits snugly.
4. **B1 — Horizontal insert:** Press an M3 heat-set insert into each horizontal bore. This tests the Z-axis print tolerance (perpendicular to layer lines), which often differs from X/Y tolerance.
5. **C1/C2 — Tongue and groove:** Slide the tongue piece into each groove channel. Find the groove width where the tongue slides smoothly without wobble.
6. **C3 — Interlock:** Press the boss piece into each recess variant. Find the clearance where the boss seats fully with light press-fit resistance.

### Applying Results

Open `speedster-ai.scad` and find the print-tuned dimension variables near the top of the file. Replace only the dimension you actually calibrated with the best-fit label. **The following is an illustrative example, not the current calibrated settings: do not paste it over existing values.** The current joint uses 3.3mm groove width, 2.2mm seal depth and 0.2mm interlock clearance.

```openscad
// Print-tuned dimensions — enter the label value from your best-fit test variant
print_m4_heatset_dia  = 5.6;   // A1: M4 heat-set insert bore diameter
print_m3_heatset_dia  = 4.5;   // A2: M3 heat-set insert bore diameter (X/Y plane)
print_m3_heatset_z    = 4.5;   // B1: M3 heat-set insert bore diameter (horizontal/Z axis)
print_counterbore_dia = 8.0;   // A5: bolt head counterbore diameter
print_bolt_dia        = 4.5;   // A5: M4 bolt through-hole diameter
print_bp_hole_dia     = 11.7;  // A4: binding post panel hole diameter
print_bp_keyway_w     = 2.7;   // A4: binding post keyway slot width
print_groove_w        = 3.6;   // C2: groove channel width
print_seal_depth      = 2.8;   // C4: seal depth below tongue tip for seal cord
print_interlock_clr   = 0.3;   // C3: interlock clearance per side
```

**Example:** You print the tolerance test, try pressing an M4 heat-set insert into each hole on bar A1, and find that the **5.8** variant gives the best fit. Change `print_m4_heatset_dia = 5.8;` — that value is now used for every M4 heat-set bore in the enclosure (woofer mounting, pillar inserts). No offset math required.

After updating, re-export the enclosure STLs:

```bash
./export.sh
```

### C5: Cord and O-ring test

C5 uses the enclosure's cord joint and boss/insert stack while preserving the calibrated C1–C4 dimensions. Keep those settings; for new material, tune dry fit first, then C4 cord compression, then confirm C5. C4 is open-ended and does not test airtightness.

**Selected depth:** `print_bolt_oring_depth = print_seal_depth + print_bolt_oring_offset` gives **3.0mm = 2.2mm + 0.8mm**. The offset came from the 3.0mm coupon's combined-seal gentle-puff result and keeps the seals contacting together through a groove-depth retune. Calculations use measured **2.85mm cord** and **2.05mm O-ring section**, with ID assumed at 6mm; see the [design rationale](design.md#rear-enclosure-bolt-o-rings-c5-selected-depth).

**When final material arrives:** record its measurements, retune C4, then print one C5 cap at the derived depth. Keep the 0.8mm offset initially; different material may need further adjustment. Do not treat an unvalidated-setting warning as physical acceptance.

- [C5 set](../models/oring-tolerance-test.stl): rear, one derived-depth front cap and bolt cover. Split the three objects and print flat **as exported** with the enclosure's 0.4mm-nozzle/0.2mm-layer profile. Existing rear/cover pieces can be reused.
- [Print preview](../renders/oring-tolerance-test.png) and section below. The larger engraved labels identify the cap depth; inspect the layer preview rather than assuming exact printed depths.

```bash
./export.sh --tests-only   # regenerate fixtures without changing speaker STLs
```

![C5 combined seals](../renders/oring-coupon-section.png)

**Hardware:** one kit NBR ring (6mm assumed ID, 2.05mm measured section), roughly 91mm of nominal 3mm cord, one Ø5.7×8mm M4 insert, one **M4×20 screw without a washer**, nominal 4mm OD PTFE tubing, and tape/removable sealant for the external fixture joints. Measure the printed groove before cutting the cord; its ends should meet closely without adhesive.

1. Inspect the 0.6mm locator for complete extrusion and cracks. Dry-fit without seals: the Ø4.5 passage must clear the screw and the halves must reach their hard stops.
2. Heat-set the insert flush with the front recess floor or at most 0.2mm below it. An 8mm insert leaves 1.0mm pocket spare when flush. Keep the iron clear of the sealing land and check for bulging.
3. Fit the PTFE tube from underneath. The **4.0mm CAD socket is provisional**, not a guaranteed dry seal. Seek firm hand insertion; if needed, use fully cured sealing material outside the tube joint only. Keep the bore/outlets clear. Confirm airflow through the tube alone and through the rear with the cap off.
4. With the rear facing upward, load the required seals, align the off-center bolt holes and lower the cap. Tighten gently to the stops without forcing. Fit the cover over the tightened head; the head must fit freely within its Ø8×6mm space.
5. Guard the **entire outer mating seam and cover-to-rear rim** with tape/removable sealant, leaving both outlets open. Keep it off the cord, groove, tongue, O-ring, locator and boss. Renew disturbed guards after opening; do not rely on flat faces or the screw head sealing.

Use **gentle mouth puffs**, never shop air or suction. Support the rear instead of squeezing the halves together. Each outlet is a Ø2mm hole on a smooth Ø14mm pad, so finger pressure stays away from the seam and screw.

| Seals installed | Finger covers | Check |
|---|---|---|
| Neither | Both outlets | Must resist flow: establishes the guard/finger/inlet/wall baseline |
| Neither | Cord outlet only | Bolt outlet must flow |
| Neither | Bolt outlet only | Cord outlet must flow |
| O-ring only | Cord outlet only | Look for little/no flow; releasing the finger restores flow |
| Cord only | Bolt outlet only | Compare airflow; far-end tipping can affect this test |
| Both | Neither outlet | Look for little/no flow compared with the deliberate-leak checks |

If a test leaks, cover both outlets again: continued leakage implicates the fixture guards, fingertips, inlet or printed walls. Do not interpret seal results unless the covered baseline holds and both uncovered paths flow. This is a **qualitative gross-leak screen**, not a measured pressure or leak rate.

**Cord-only far-end lift is expected:** the cord load acts about 7.5mm off the single bolt and tips the cap. It is not evidence that the production groove is too tight; do not retune C4 just to eliminate it. Confirm the selected stack with both seals, and inspect for pinching or locator damage after testing near the guide's lateral clearance.

## Assembly Instructions

1. Print both halves
2. Clean up supports from driver cutouts and counterbores
3. Install M4 heat-set inserts into front half pillars (8× for enclosure bolts)
4. Install M4 heat-set inserts into woofer screw holes (4× from front face)
5. Install M4 heat-set inserts into tweeter recess floor (4× from recess)
6. Install M3 heat-set inserts into crossover boss holes (3× per side wall, 6 total, from cavity)
7. With the rear back-face down and the tweeter end away from you, mount the LP crossover board on the right wall (−X) first, then the HP board on the left wall (+X), with 3 M3 standoff screws each. The HP board uses its holes at PCB (43,5), (87,121) and (87,5), the last being the bottom-front hole nearest the baffle; its top-rear hole at (5,121) has no standoff and stays unused. The LP board uses (43,5), (87,121) and (5,121).
8. Fit the two keyed binding posts while the rear is open. Wire the boards and posts, then route the driver leads across the split, clear of the joint. Leave enough slack to reach through the driver openings.
9. Support the rear back-face down with the projecting posts clear of the bench. Place the 3mm cord in its groove and eight tested 6×2 rings over the rear locating collars; no grease or adhesive.
10. **B0:** add loose polyfill to the cavity. **P3 only:** follow the [fill instructions](p3-fill-instructions.md) and [placement map](../renders/p3/fill-placement.png) for **100 g of fibre per speaker** (44 g front, 56 g rear). Keep the port, driver vents, boards, wiring and seals clear.
11. Lower the front onto the loaded rear, align tongue/groove and bosses/recesses, and check that the halves reach their hard stops without forcing. If crowded, reopen and clear the joint. For P3, reduce to **80 g** (about 35 g front, 45 g rear) rather than compressing the fill. Never pull the halves together with the bolts.
12. Insert 8× M4 bolts from back into front pillar inserts
13. Connect the tweeter leads, then mount the tweeter flush in its recess with M4 screws.
14. Connect the woofer leads, then surface-mount the woofer with M4 screws. Neither driver should press on fill.
15. Check the driver connections and polarity. Record the actual fill mass in each half for P3.

## Bill of Materials (per speaker)

### Enclosure Assembly
| Qty | Item | Spec |
|-----|------|------|
| 8 | M4 heat-set inserts | Ø5.7mm × 8mm deep |
| 8 | M4 socket head cap screws | 60mm length |
| 8 | NBR O-rings | 6mm ID × 2mm CS; verify with C5 before enclosure use |

### Woofer Mounting
| Qty | Item | Spec |
|-----|------|------|
| 4 | M4 heat-set inserts | Ø5.7mm × 6mm deep |
| 4 | M4 socket head cap screws | 10mm length |

### Tweeter Mounting
| Qty | Item | Spec |
|-----|------|------|
| 4 | M4 heat-set inserts | Ø5.7mm × 6mm deep |
| 4 | M4 socket head cap screws | 8mm length |

### Crossover Mounting
| Qty | Item | Spec |
|-----|------|------|
| 6 | M3 heat-set inserts | Ø4.5mm × 6mm deep |
| 6 | M3 standoff screws | 8mm length |

### Seal
| Qty | Item | Spec |
|-----|------|------|
| 1 | Round rubber seal cord | 3mm diameter, enough for perimeter (~700mm) |

### Binding Posts
| Qty | Item | Spec |
|-----|------|------|
| 2 | Dayton Audio BPP-SNB binding posts | Direct mount through the keyed rear holes. [Check the P3 clamp stack](p3.md#open-items) before use. |

### Drivers & Crossover
| Qty | Item |
|-----|------|
| 1 | Tang Band W4-1720 |
| 1 | Fountek NeoCD1.0 |
| 1 | Speedster crossover (see Carmody's BOM) |
| As needed | **B0 only:** polyfill (loose handfuls) |
| 100 g | **P3 only:** [loose polyester fibre](p3-fill-instructions.md), about 20–40 µm if specified. Weigh fibre only: 44 g front, 56 g rear. See the [bench guide (PDF)](p3-fill-bench-guide.pdf) for the 80 g fallback. |

## Airtightness Test

Cover the port with your palm and gently push the woofer cone inward. It should resist and return slowly. A quick return suggests a leak but does not locate it. Check the port cover, driver seats, binding posts and printed walls. At the split, check the perimeter cord and all eight O-rings for pinching or trapped fibre, and confirm the halves reach their hard stops. This is a qualitative check, not proof of airtightness.
