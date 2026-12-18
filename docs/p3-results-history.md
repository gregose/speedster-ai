# Speedster P3: design results through Stage 14

The models support keeping **231 mm depth, 16 mm walls, a 142 mm port and
100 g of polyester fill**. The deeper box and lower tuning give more usable
output at 40 Hz in exchange for slightly less upper bass. Six wall loops with 35% cubic infill
gave the largest reduction in wall sound among the print settings tested.
That is a choice for validation, not proof of an audible improvement.

This record follows the [P3 candidate](p3.md) through `a0b65eb6`. B0 remains
the default. See the [Stage 14 simulation report (PDF)](p3-stage-14-simulation.pdf)
for the complete comparison, plots, assumptions and source credits.

**Evidence:** Acoustic and stiffness results below are model predictions.
Dimensions and toolpaths are observations from files. Filament and time are
slicer estimates per speaker, not measured consumption. An earlier print
(`ba493ae`) checked geometry. A [combined-seal coupon](printing.md#c5-cord-and-o-ring-test)
passed a qualitative air check with its bolt O-ring recess 3.0 mm deep. That depth is
for the O-ring, not the cord, and the final coupons still need tuning for the new
material. Neither print tested an assembled P3. No P3 acoustic measurements enter
these results.

## Stages 0–4: why make the box deeper?

**0. Check the tools.** Before modelling the enclosure, we compared the
solvers with known solutions. An acoustic box mode came out at 571.668 Hz
against 571.667 Hz; beam and plate errors were 0.72% and 0.95%. These checks
test the calculations, not how closely a model represents a print.

**1. Fix the electrical design.** The crossover matched
[Paul Carmody's Speedster](https://web.archive.org/web/20210201051527/https://sites.google.com/site/undefinition/bookshelf-speakers/speedster).
We kept his Tang Band W4-1720 woofer, Fountek NeoCD1.0 ribbon and crossover.
The woofer's published mass and compliance imply 62.8 Hz resonance rather
than the listed 60 Hz, so we carried three consistent parameter sets.
The basic coil model gave about 3.9 ohms at 4 kHz against 7–7.5 on the
datasheet curve; we used a frequency-dependent fit instead.

**2. Count the air, not just the cavity.** Reconstructing B0 from the CAD
gave 5.82 L gross but only 4.97 L usable in the first estimate (4.75–5.17 L
depending on installed parts). Carmody's 5.5 L could mean gross with the
crossover inside (A1), gross with it outside (A2), or net (A3). We kept all
three. The external dimensions came from the
[DIY Sound Group kit](https://www.diysoundgroup.com/home-audio-speaker-kits/home-audio-series/other-home-audio-speakers/speedster-kit.html),
not confirmed drawings of Carmody's cabinet.

**3. Compare depth and tuning.** A bass circuit with a simulated port tested
each depth against matched reference cases. F3 is the frequency where bass
falls 3 dB below a reference level; lower means deeper. The screen required
no higher F3, no more than 0.25 dB less usable output at 30 and 40 Hz, and
no more than 0.5 dB extra upper-bass peak.

| Early 10 mm wall trial | Depth | Nominal F3 | Cases passing | Internal port output with 30 g fill (Stage 4) |
|---|---:|---:|---:|---:|
| B0 | 205 mm | 56.8 Hz | 26% | −17.9 dB |
| B1 | 220 mm | 53.3 Hz | 76% | −11.5 dB |
| B2 | 225 mm | 52.3 Hz | 86% | −7.8 dB |
| B3 | 235 mm | 50.7 Hz | 94% | −8.2 dB |

The percentages count 1,215 unweighted pairings per geometry for the nominal
driver set, not success probabilities. With 20 g of fill, nominal A1/A2/A3
cutoffs were 57.8/56.9/53.8 Hz.
Retuning B0 alone still left it over 2 Hz behind A3. B1 was the shallowest
trial to pass all nine references at nominal occupancy (three volume
readings, each with 20, 40 or 60 g of fill).

**4. Check the penalty inside and outside.** The cavity model showed why
we stopped at B1: the longer port's pipe resonance approached an internal
air mode near 1.1 kHz. The last column compares port flow with cone flow
over 300–2,000 Hz, not sound at the listener. Keeping fibre clear of the
inlet worked well at 30 g in B0. The provisional B1 choice of 55 g was a
compromise: no tested layout met both the damping target and the original
0.5 Hz limit on F3 increase.

A separate exterior model found B0's wider, rounded front and driver layout
changed the listening-window average by −0.68 to +0.64 dB versus MDF from
150 Hz to 7 kHz. No layout change was indicated. Flipping tweeter polarity
at fixed delay cost 5.1 dB **on average** over 1.5–7 kHz; that test could
not identify the correct wiring for every ribbon revision.

## Stages 5–9: what made the walls quieter?

**5. Compare construction.** A six-panel vibration model put B0's wall
sound power 7.3 dB above half-inch MDF over 100–1,000 Hz in the nominal
case. Heavy print settings still left 3.8 dB. Growing the walls outward to
16 mm preserved air space and left 1.8 dB on the shallower design or
2.9 dB on the deeper one. Neither matched MDF below 500 Hz.

**6. Slice the alternatives.** With three loops, 15% gyroid and supports
off, B0 used an estimated 1,059.7 g and 28.50 h; early P3 used 1,435.2 g
and 42.86 h. All 17 unsupported fronts drew cantilever warnings. Heavy B0
with six loops, 80% gyroid and supports reached 2,209 g and 90.5 h.
These are historical comparisons, not the selected profile.

**7. Choose a compromise.** P3 combined B1's extra air with thicker walls.
Compared with B0, outside depth grew from 205 to 231 mm, but inside depth
grew by only 14 mm. The original P3 ranking borrowed B1's 53.3 Hz and 76%
figures; it had not yet tested P3's changed port exit. No candidate passed
every acoustic test.

**8. Connect the panels.** A free-standing shell model added the joints,
drivers and port. In 13 matched pairs from 45 solves, P3 radiated 2.2–4.0 dB
less wall power than B0 overall (median 2.9). Both exceeded MDF below
500 Hz, but both were quieter at 500–1,000 Hz in 12 pairs: the MDF cabinet
had its own resonances. Side-wall motion, not just the front panel, mattered.

**9. Use actual print paths.** Modelling the 15% gyroid paths gave shear
stiffness around 22 MPa across layers but only 14–16 MPa horizontally in
the sides. These were not material measurements. P3's overall advantage
over B0 was 3.5 dB (2.6–3.8 across six cases). Its apparent near-match to
MDF overall (+0.3 dB) hid excesses of 14.2 and 9.7 dB in the 100–250 and
250–500 Hz bands. This was still the three-loop study design.

## Stages 10–12: what changed in the printable enclosure?

**10. Keep the woofer relief.** Airflow modelling put the restriction at
the driver's basket windows, not the baffle. At limited drive, speeds in
the opening were 2.2–2.7 m/s at the 99th percentile versus about 10.7 m/s
in the windows. Below 500 Hz the nominal change was at most 0.06 dB.
The deeper ring shifted a resonance from about 1.75 to 1.51 kHz, but
widening the opening did not fix it. The [F2 relief](p3.md#woofer-relief)
kept a 1.50 mm web beside the tweeter without moving either driver.

**11. Retune the port.** At the inherited 136.9 mm length, the thicker
chamfered exit reduced the moving air mass and raised predicted tuning
from 58.5 to 60.5 Hz. The length sweep favoured **142 mm** (126 mm inside
plus 16 mm rear wall), within a 140–143.5 mm range. At 55 g fill, the
proxy cavity gave F3 of 53.71 Hz but still lost up to 1.43 dB of usable
output at 30 Hz against heavily filled references.

**12. Replace the proxy with the occupied P3 cavity.** At 50/60 g the
proxy predicted internal port peaks of −18.8/−20.3 dB. The actual cavity
shape coupled more strongly to the inlet: −14.2/−15.7 dB. Of 57 layouts
and controls, 53 were eligible. After requiring the bass cutoff and peak
criteria to hold across input variations, six remained.

The empty box's internal port output peaked at +5.6 dB near 1.13 kHz.
Both 80 and 100 g gave
−17.3 dB nominally, but the worst case improved from −15.1 to −16.9 dB
at 100 g. More fibre gave little further reduction. This still left about
3–4 dB more internal output than the more heavily filled A1/A2 cases.
At 100 g, tuning fell from 58.6 Hz empty to 55.4 Hz. The nominal model
met all nine bass comparisons, but the worst sensitivity case still lost
0.85 dB at 30 Hz.
The [fill guide](p3-fill-instructions.md) specifies 44 g front and 56 g
rear, or 80 g total if the joint will not close freely.

### CAD and toolpath evidence

| Revision | What changed and why |
|---|---|
| `bd0ae830` → `ad7e643` | B0 to P3 candidate. Retained the driver layout and trimmed thin exterior bolt exits. The 8 mm blind tweeter pockets differ from the earlier 6 mm through pockets; fit is not established. |
| `2d4ff64` | Fixed the joint 94.1 mm behind the front and moved the inlet to 89 mm. Giving the [whole bell to the rear](p3.md#port-and-split) avoided a loose ring in the front half. |
| `491e2655` | A collar and six longer ribs raised the minimum port-wall section from 1.42 to 2.50 mm without changing the bore. This was the Stage 12 geometry, not a strength test. |
| `42429b91` | Two centre screw passages had closed CAD walls but open paths on 13 object layers each. [13 mm sleeves](p3.md#joint) reduced that to zero in the three-loop comparison, adding 0.48 g and 95 seconds to the rear slice. This does not prove airtightness. |
| `a6b3e87` → `a0b65eb6` | Added optional driver-fit models and the fill guide. The wall model includes the sleeves; the acoustic cavity solution predates them and assumes a seal. |

## Stage 13: print settings or damping sheets?

The updated shell model included the reinforced port, sleeves and estimated
crossover masses. It used stiffness calculated from sliced paths for each
pattern. It did not model the polyester fill as structural damping.
The table compares **the same P3 CAD** with supports. Wall power is relative
to the drivers and port, not relative to MDF; more negative is quieter.

| Wall loops and infill | Modelled wall power, 100–1,000 Hz | Estimated PETG | Estimated time |
|---|---:|---:|---:|
| 3, 15% gyroid | −26.7 dB | 1,460 g | 43.9 h |
| 3, 25% cubic | −32.5 dB | 1,811 g | 37.6 h |
| 3, 35% cubic | −33.7 dB | 2,156 g | 44.4 h |
| 6, 25% cubic | −34.4 dB | 2,269 g | 44.6 h |
| **6, 35% cubic** | **−35.5 dB** | **2,554 g** | **50.7 h** |

Three loops with 25% cubic gave the best value: the slicer predicted a
shorter print than gyroid despite the extra material. At 35% cubic alone,
going from three to six loops reduced wall power by 1.8 dB. Compared with
the economy option of **three loops and 25% cubic** (1,811 g, 37.6 h), the
[selected profile](printing.md#p3-validation-settings) of six loops and 35% cubic
buys about 3 dB more reduction for 743 g and 13.1 h extra. That comparison is not
against the six-loop 25% case in the table or in Stage 14B. It leaves more margin for
uncertain layer bonding but changes the paths around insert holes, so
earlier fit checks cannot qualify it. Even this setting left wall power
4.7 dB above MDF at 100–250 Hz.

These Stage 13 estimates are historical. The Stage 15 slices of the current CAD
give 2,547 g and 50.4 h per speaker at six loops and 35% cubic, and 2,263 g and
44.2 h at six loops and 25%. See [Stage 15](p3-stage-15-print-validation.md#stage-14b-25-vs-35-cubic).

The lining trials used the original control of three loops with 15% gyroid,
not the selected walls. Plain butyl on the sides added about 102 g for
essentially no overall gain. Foil-backed butyl added 93 g and reduced wall
power by about 1 dB.
A shelf brace tied to the port added only 0.5 dB of improvement over
three-loop 35% cubic and changed the cavity. Neither a new brace nor a
lining was selected. A side lining remains an option if measurements
identify a resonance.

## Stage 14: does the difference survive in the complete speaker?

The [full report](p3-stage-14-simulation.pdf) combines the occupied cavity,
port, exterior diffraction, fixed drivers and crossover, and wall power.
It compares P3 at 100 g with B0 at 30 g and nine MDF cases. The central
reference is A2 with 40 g, not a claim about the original build.

**Which volumes?** Parts-based estimates labelled A1/A2/A3 as
4.79/5.07/5.50 L and B0 as 4.86 L. The occupied air meshes actually used
for the MDF comparison gave **4.76/4.91/5.51 L**, each with 20, 40 or 60 g
of fill. These are the same MDF solutions used in Stage 12, not a second
bass study. Stage 14 used 4.98 L for B0 and about 5.40 L for P3.

**Which cutoff?** The earlier bass model put P3 in a large wall and used
200–400 Hz as its reference, giving F3 of **53.2 Hz**. In open space, bass
wraps around the cabinet. Against the speaker's own 300 Hz–3 kHz average,
F3 was **61.0 Hz** versus 65.2 Hz for central MDF and 62.5 Hz for B0.
P3 reached lower than eight of nine MDF cases; A3 with 20 g reached
60.1 Hz. P3's 6 dB cutoff of 50.3 Hz was lower than all nine.

**What changed on axis?** At 40 Hz the predicted maximum before
the woofer reached its travel limit was 75.6 dB at 1 m, versus 73.4 for
central MDF and 72.1 for B0. P3's advantage across MDF cases was **+0.2 to
+3.8 dB** at that frequency, not across the bass range. Group delay there
rose from 8.5 to 11.0 ms versus central MDF. Fill reduced the port's largest
on-axis effect from 4.8 to 0.55 dB over 0.7–3.5 kHz, a different quantity
from the internal flow ratio in Stage 12.

At 2.83 V, P3 averaged 0.57 dB less on axis at 100–300 Hz and 0.53 dB
less at 1–3 kHz than central MDF. These small misses of the ±0.5 dB
band-average target from 100 Hz to 7.2 kHz fall within model uncertainty.
Lower tuning, not wall sound, explains the upper-bass difference: the
walls added at most 0.0015 dB to total sound power at 100–250 Hz. The
crossover stayed near 4.2 kHz, with woofer-to-tweeter phase of −30° for
P3, −32° for central MDF and −25° for B0. No crossover change was indicated.

Only the selected P3 wall profile entered this complete-speaker comparison.
The MDF model does not reproduce Carmody's reported mid-40s Hz cutoff.
These comparisons therefore support a design choice, not equivalence to a
measured original. The model assumes sealed joints and flat driver faces;
it cannot establish real fit, room response, tweeter limits or audibility.

## Stage 15: print validation

The selected settings were then checked in the slicer before any test print.
Stage 14B repeated those slices at 25% cubic and separately modelled the acoustic
effect in the [Stage 14B study](p3-stage-14b-wall-infill-sensitivity.md). See
[Stage 15 print validation](p3-stage-15-print-validation.md) for the results, the
test-print order and the checks still open.
