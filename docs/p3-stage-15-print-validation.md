# P3 Stage 15: print validation in the slicer

**These are slicer checks only. No P3 part has been printed.** Stage 15 examined the
G-code for the [selected validation settings](printing.md#p3-validation-settings)
before any test print. It does not qualify a print profile or show strength, fit or
airtightness. It also does not approve the 8 mm blind tweeter pockets. Stage 14B
re-sliced ten jobs with 25% instead of 35% cubic infill to show what that changes
in the print. Its acoustic model is reported in the
[Stage 14B infill sensitivity study](p3-stage-14b-wall-infill-sensitivity.md).

For the decisions that led here, see the [results history](p3-results-history.md)
and the [Stage 14 report (PDF)](p3-stage-14-simulation.pdf).

## Summary

- **Keep 6 wall loops and 35% cubic for the first tests.** The toolpaths gave no
  reason to change them before printing.
- **Keep the rear supports.** Blocking support in the rear screw passages makes them
  easier to clear, but the circular screw-head seats would then print over air.
- **Front support blocker: test only.** Blocking support inside the four tweeter
  pockets is worth comparing on the P3 coupon. The woofer pockets need a separate
  test piece.
- **25% cubic (Stage 14B)** leaves the walls, sealing paths, first pocket-floor
  closures, port, joint and seams unchanged. It saves about 11% filament and 12% print
  time. In exchange, the first solid layers over the sparser infill bridge longer gaps.
  35% remains the baseline for validation; 25% has not been adopted.
- **Print the test pieces first:** calibrate the filament, then print the tolerance tests,
  the P3 coupon, the C4 cord test and the C5 seal test. Print the full halves only
  after those pass.
- **Filament:** at 35%, a pair plus one set of test pieces needs about 5.28 kg by
  slicer estimate, more than the 5 kg on hand.

## Setup

All slices used Bambu Studio 02.09.02.62 from the command line, with its own system
presets and a single filament. The models are the current P3 front and rear exports
in print orientation: the front with the baffle down and the rear with the back
face down.

| Setting | Value | Basis |
|---|---|---|
| Printer, nozzle | Bambu Lab H2D, 0.4 mm, right nozzle | Target printer |
| Process | 0.20mm Standard @BBL H2D | Preset |
| Filament | Bambu PETG HF base profile | Stand-in for VOXEL Galaxy PETG+ HS Pro, as its maker recommends. Not tuned to it. |
| Nozzle temperature | 255 °C, including the first layer | Trial value; the preset uses 245 °C. Not a verified recommendation. |
| Bed | High Temp Plate setting at 75 °C | Stand-in for the H2D Darkmoon Satin plate. Trial value. |
| Walls | **6 loops** | Selected in Stage 13 |
| Sparse infill | **35% cubic** (25% in Stage 14B) | Selected in Stage 13 |
| Top / bottom shells | 6 / 6 | Starting point |
| Supports | Normal (not tree), snug, 2 top and 2 bottom interface layers, interface spacing 0.5 mm, top gap 0.2 mm, side gap 0.35 mm | Interface under the broad face-down recesses |
| Support from the bed only | On for the front and most test pieces. Off for the rear and the B1 test, which shares the rear's rule. | The rear needs support on the part inside its screw passages |

The G-code confirms every requested setting. It does not record two minor
settings: nozzle type and textured-plate temperature. These have **not** been calibrated
for the actual filament: flow ratio, pressure advance, maximum volumetric speed,
temperature, density, bridge cooling, and adhesion and release on the Darkmoon plate
at 75 °C. All masses use the base profile's 1.28 g/cm³.

## Baseline slices at 35%

| | Layers | Time | Filament |
|---|---:|---:|---:|
| Front half | 522 | 22 h 26 min | 1,149.9 g |
| Rear half | 1,038 | 27 h 59 min | 1,397.6 g |
| **One speaker** | | **50 h 24 min** | **2,547.5 g** |
| **Pair** | | **100 h 49 min** | **5,094.9 g** |

Time and filament are Bambu Studio estimates, not measurements. The layer
counts include support layers printed at their own height. Bambu Studio reported
no warnings.

## What the toolpaths show

Every extrusion move was rebuilt from the G-code at its programmed width
and height, then compared with the CAD section of the same layer. These are
**2D checks of nominal paths**. They can show a path missing where the design needs
plastic. They cannot show adhesion between layers, sag or leaks.

### Sealing paths

- **No gaps in the nominal sealing paths.** On every layer, the walls, solid infill
  and bridges separate the air inside the cabinet from every passage that crosses the
  wall. Support and sparse infill are not counted. That holds on all 710 rear layers
  and 490 front layers. On the rear these are the eight screw passages, the binding-post holes
  and the port. On the front they are the eight driver insert pockets, the eight joint
  insert pockets and the driver openings.
- **The check finds real gaps.** The same test on the rear before the
  [screw-passage sleeves](p3.md#joint) found the original 13 open layers between
  83.6 and 86.0 mm.
- **Centre screw passages:** the narrowest continuous wall band is 1.233 mm, with at
  least five wall crossings, on every layer from 23.6 to 92 mm. The CAD wall there is
  about 2.5 mm.
- **The other six passages** are thinner. The wall to the cavity narrows to 1.09 mm
  near 86 mm, and from 84 to 86 mm the narrowest crossings have only two wall lines.
  No gap appears in the nominal paths, but **watch these on the first print**.

### Blind pocket floors

| Pockets | CAD floor | What the paths show |
|---|---|---|
| Four tweeter M4 (8 mm deep) | 4 mm | A bridge and four solid layers cover the pocket outline in the first 1 mm of floor. The next layer leaves up to 0.21 mm² uncovered, then sparse infill. The upper bridge at 15.0 mm leaves 2.9–4.0 mm² of each pocket outline uncovered. Full coverage returns at 15.2–15.8 mm. |
| Four woofer M4 | 8 mm | The first closing layer covers all four pockets. The next five layers each leave up to 0.05 mm² uncovered, so the first 1 mm is not fully closed. Above that, sparse infill and a sloping inner side. |

Neither floor is a measured seal. The 8 mm tweeter insert depth is still
**unresolved**.

### Supports, overhangs and removal

"Backed" means the share of the new overhang directly above the support interface,
at the intended 0.2 mm gap.

| Overhang | Backing | Support left to remove |
|---|---|---|
| Tweeter seat (broad face-down recess) | 47.7% | Through the open recess. Longest unbacked bridge interval about 5.5 mm. |
| Four woofer M4 pocket roofs | 39% | 29 layers inside each pocket. |
| Four tweeter M4 pocket roofs | 39% | 30 layers inside each pocket. |
| Eight screw-head seats, rear | 42–45% | 311 layers in each Ø8 mm passage. The seats are rings of wall, not straight bridges. |
| Six M3 crossover pockets, rear | 38–48% | 16 layers each. Every crossing bridge has both ends on printed plastic. |

The woofer's front face prints directly on the bed. The flare behind it opens away
from the bed, so it is not a second face-down recess.

### Port, joint and seams

- **Port:** the bore stays open on all 710 layers. The smallest nominal diameter is
  34.89 mm (34.925 mm in CAD). The first chamfer layer above the bed overlaps the
  layer below by only about 20%, so check it for curling.
- **Joint:** at one measured cross-section, the 3.0 mm tongue sits in a 3.3 mm
  groove with 0.15 mm clearance per side. That does not show registration,
  compression or sealing.
- **Seams:** the seams are aligned. The front's outer seam runs along the upper-left
  edge roundover, so expect a visible line. Most of the rear seam follows one side,
  and the port bore has its own. Appearance and blobs can only be judged on a print.

### Binding posts

The 16 mm rear panel leaves 9.0 mm of each post's stud. A rough stack of washers and
nut, scaled from the manufacturer's drawing, would leave about 1.4 mm of thread.
That stack is not dimensioned. Check thread length, washer order, nut engagement
and tool access on the P3 coupon.

## Support trials

Each trial added one local support-blocker shape and changed nothing else. It was
then compared with the original slice.

| Trial | Result | Decision |
|---|---|---|
| Front: blocker in all eight driver pockets | Clears the pockets and keeps the seat support (47.8% backed). Each pocket roof bridges at most 5.7 mm, with both ends anchored. Each woofer roof also gains an unsupported overhang-wall span of about 3.5 mm. Its ends rely on the bead edges overlapping neighbouring plastic. Saves 0.5 g and 2 min. | **Test only:** compare on the P3 coupon, and test a woofer pocket separately |
| P3 coupon: same blocker in its tweeter pocket | Matches the front tweeter pocket: 5.7 mm bridges with both ends anchored. It cannot test the woofer roofs or the front seat edge. | Print beside the original coupon |
| Rear: blocker in the eight passages and six M3 pockets | Removes all rear support (10.1 g, 31 min). Each of the eight screw-head seats then has 20.7–23.0 mm of its contour with nothing below. | **Rejected** |
| Global "no support under bridges" | Support under the driver recesses falls to about 10% | **Rejected** |

The unsupported-extrusion check of the review software agrees. The rear blocker
adds new unsupported spans at both centre seats. The front blocker adds a warning at
each woofer pocket. On the tweeter roofs, the check exempts the bridges as planned,
which does not show that they will span cleanly.

## Editable projects

Bambu Studio project files exported from these slices did not reproduce the reviewed
G-code when sliced again. The front reordered and reversed some moves, and the rear
changed support and some other paths. **No project file is supplied.** Slice the STL
with the settings above and check the preview yourself.

## Stage 14B: 25% vs 35% cubic

Each row compares the same job at six wall loops. CAD, placement, presets,
temperatures and support settings stayed the same within each pair. All ten
comparisons confirmed that only infill density changed, and layer counts matched.
The rear kept its supports. The blocked front and coupon are trials, not defaults.

**Bambu Studio estimates per job** (hours:minutes:seconds and grams, including
support). Totals below use the unrounded estimates.

| Job | 35% time | 35% filament | 25% time | 25% filament |
|---|---:|---:|---:|---:|
| Front half, supported | 22:25:36 | 1,149.86 g | 19:38:40 | 1,018.00 g |
| Front half, support blocked in all eight driver pockets | 22:23:41 | 1,149.33 g | 19:36:43 | 1,017.47 g |
| Rear half, supported | 27:58:50 | 1,397.60 g | 24:36:07 | 1,244.97 g |
| P3 coupon, supported | 0:38:06 | 19.16 g | 0:36:38 | 18.18 g |
| P3 coupon, support blocked in the tweeter pocket | 0:37:56 | 19.09 g | 0:36:29 | 18.10 g |
| A1/A2/A5 face-down plate | 1:42:43 | 42.39 g | 1:40:36 | 41.80 g |
| A4 binding-post keyhole | 0:46:47 | 19.89 g | 0:45:33 | 19.35 g |
| B1 horizontal insert, rear support rule | 0:25:53 | 10.16 g | 0:25:30 | 10.02 g |
| C1–C4 joint and cord plate | 1:41:45 | 62.50 g | 1:40:44 | 62.11 g |
| C5 seal set, as exported | 1:00:21 | 30.11 g | 0:57:55 | 28.56 g |

**Build estimates** use the supported halves. The standard test set includes
the supported P3 coupon and the five tolerance jobs above. The extra coupon
lets you compare support removal without committing to a full blocked front.

| Part | 35% | 25% | Change |
|---|---:|---:|---:|
| **One speaker** | **50 h 24 min, 2,547.5 g** | **44 h 15 min, 2,263.0 g** | **−284.5 g** |
| **Pair** | **100 h 49 min, 5,094.9 g** | **88 h 30 min, 4,525.9 g** | **−569.0 g (−11.2%), −12 h 19 min (−12.2%)** |
| Standard test set | 6 h 16 min, 184.2 g | 6 h 07 min, 180.0 g | −4.2 g |
| Test set with extra blocked coupon | 6 h 53 min, 203.3 g | 6 h 43 min, 198.1 g | −5.2 g |
| Pair plus standard test set | 107 h 04 min, 5,279.1 g | 94 h 37 min, 4,706.0 g | −573.2 g |
| Pair plus test set with extra blocked coupon | 107 h 42 min, 5,298.2 g | 95 h 13 min, 4,724.1 g | −574.2 g |

Blocking the front pockets saves only 0.53 g per front at either density. These are new
slice estimates of the current CAD. Stage 13's figures of 2,554 g and 2,269 g per
speaker came from earlier slices and remain historical. Those historical figures
appear in the [Stage 14B acoustic study](p3-stage-14b-wall-infill-sensitivity.md#4-print-trade-and-decision).
That study models a small difference in wall sound and bass between the two
densities; it does not measure strength or audibility.

**No change at 25%:**

- every outer, inner and overhang wall, and the top and bottom surfaces, on both halves
  and all test pieces
- the sealing paths and the centre-passage wall bands
- the first closing layers of every pocket floor, and the first closures over support
- the port, the joint faces and the seams

**What changed:**

- **Sparse infill**, as intended.
- **Solid layers over infill.** The first solid layers over the sparser infill
  bridge longer gaps, for example inside the 16 mm baffle and back panel near 15 mm.
  The longest gap between lower paths grows from 3.3 to 4.6 mm on the front,
  3.0 to 4.4 mm on the rear and 2.8 to 4.3 mm on the coupon. The unsupported-extrusion
  check flags 117 more spans on the front, all of them this internal solid infill.
  These layers are not sealing walls, but they may sag or pillow.
- **Tweeter pocket upper bridge.** Still incomplete at 15.0 mm, now with
  2.8–3.3 mm² uncovered instead of 2.9–4.0 mm².
- **Small test pieces.** Walls print more slowly on some layers to meet the
  minimum layer time.
- **Rear support.** Some support lines inside the side screw passages move across
  the bore. The amount inside each passage changes by less than 0.3%. Support under
  the screw-head seats and in the M3 pockets is unchanged.

Nothing in these toolpaths shows a 25% part to be weaker or stronger, or one that
fits better or seals better. Identical CAD and six nominal walls do not prove
identical fit, reliability or print-qualified pockets. 35% remains the baseline for
the first test prints.

## Test pieces and order

| Order | Test piece | Checks | 35% estimate |
|---|---|---|---|
| 0 | Filament calibration | Flow, pressure advance, temperature, Darkmoon adhesion and release | — |
| 1 | [Tolerance tests](printing.md#tolerance-test-print) A1/A2/A5, A4, B1, C1–C4 | Insert, counterbore and keyhole fits. B1 with the rear support rule. | 4 h 37 min, 134.9 g |
| 2 | [P3 coupon](p3.md#exporting) | Tweeter seat, 8 mm blind pocket, binding-post panel | 38 min, 19.2 g |
| 2 | P3 coupon with the tweeter blocker | Compare removal, sag and the intact pocket floor | 38 min, 19.1 g |
| 3 | C4 | Retune cord compression for the new material | (in the C1–C4 plate) |
| 4 | [C5 set](printing.md#c5-cord-and-o-ring-test) | Regenerate the cap at the depth derived from C4, then confirm | 1 h 00 min, 30.1 g |
| 5 | Woofer pocket and rear screw-seat sections | Support removal and seat quality where the coupon does not reach | not sliced |

Without the extra blocker coupon, the set takes 6 h 16 min and 184.2 g at 35%.
With it, 6 h 53 min and 203.3 g. The test sections in row 5 are not costed.

**Filament.** A pair plus one set of test pieces needs about 5,279 g at 35% or
4,706 g at 25%, before calibration, purge, a regenerated C5 cap or any reprint.
Against the 5 kg on hand for this build, 35% falls about 280 g short. Get at least
2 kg more; one failed rear half alone uses 1.4 kg. Each half needs more than 1 kg,
so plan a spool change or an AMS backup for every half. Colour match between spools
is not checked.

## Still to check on printed parts

1. Adhesion and release on the Darkmoon plate at 75 °C, with prints of 22 to 28 hours.
2. Support removal from all eight driver pockets, eight screw passages and six M3
   pockets without damaging the pocket walls or the screw-head seats.
3. The 8 mm blind tweeter pockets: insert depth, screw reach and the floor (unresolved).
4. The six thinner side passages, insert heating and airtightness of the
   assembled speaker.
5. The binding-post clamp.
6. Sag on the driver seats and internal skins, port chamfer curl and seam appearance.
7. At 25%, the solid layers over the sparser infill, if that option is considered.

## How the checks were made

- The slicer ran in a sandbox with no network or access to user profiles.
  Exported STLs were sliced directly. Settings were read back from each G-code file.
- Each extrusion move was rebuilt at its recorded width and height, with
  rounded ends and arcs approximated as straight chords. Each layer was then compared
  with the CAD section at mid-layer. Wall bands count only wall lines.
  The sealing check also counts solid infill and bridges. Support and sparse infill
  never count as a seal.
- Support backing compares each new overhang with the support interface at the
  programmed 0.2 mm gap. It does not assume the plastic touches.
- The review software's own layer-by-layer feature check covers only a sample of
  layers on parts this size. That makes the rebuilt moves the main evidence.
- Repeating the 35% analysis reproduced the earlier Stage 15 results exactly before
  the 25% results were compared.
