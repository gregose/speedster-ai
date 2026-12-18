# Stage 14B: What does 35% cubic infill buy over 25%?

**Keep six wall loops and 35% cubic infill for the P3 candidate.** The denser core reduces modelled cabinet sound overall, especially from 250 to 500 Hz. The saving at 25% is substantial: about **285 g of PETG and 6.1 printer-hours per speaker** in the historical Stage 13 slicer estimates. This comparison tests that trade, not a change to the chosen print settings. B0 remains the default design.

**Modelled:** changing to 25% raises the wall-to-source power ratio by about **1.1 dB** across 100–1,000 Hz. But the walls contribute only a small fraction of the sound. Across 100–1,000 Hz with the inherited pressure load, the largest sampled difference in whole-speaker **sound power** (sound radiated in all directions) is about **0.009 dB** with nominal material and **0.025 dB** with softer material. A separate 20–200 Hz bass calculation puts the largest on-axis level differences at **0.035 and 0.051 dB**, respectively. These are different tests, not numbers to add together.

**Evidence:** acoustic results below are model predictions, not measurements. Inputs and screening rules are assumptions unless identified as observed in a design, source or slicer. Conditional bounds show what specific assumptions permit, not the expected response. No listening, fit, strength or durability claim follows from this study.

[Download the results CSV](p3-stage-14b-results.csv) · [Stage 14 report (PDF)](p3-stage-14-simulation.pdf) · [Stage 15 print results](p3-stage-15-print-validation.md#stage-14b-25-vs-35-cubic) · Differences are **25% minus 35%**; maximum absolute differences ignore sign. Extra digits let readers audit small differences, not predict a physical print to that precision.

## What stayed fixed

- **Design input:** P3 at `a0b65eb629430cba834db2a422a47a72b67dc8cd`, reinforced 142 mm port, 34.925 mm bore, 100 g of loose polyester (44 g front, 56 g rear), Tang Band W4-1720 woofer, Fountek NeoCD1.0 tweeter and Paul Carmody’s published crossover. Only the requested density of the cubic lattice between solid perimeters changes. Six wall loops is a slicer setting, not a guarantee of identical toolpaths or fit.
- **Air and fill:** Stage 14 uses the Stage 12 occupied cavity at `491e2655ba9aa04c3f5c5e22d419de1003f75710`. Its 5.399 L occupied air mesh and distributed 100 g fill are unchanged throughout. The later pair of 13 mm screw sleeves displaces about 0.8 mL; the cavity was not remeshed. The Stage 13 structure includes the sleeves at the `42429b91` geometry revision.
- **References:** B0 with 30 g of fill, and nine medium-density fibreboard (MDF) models. These combine three interpretations of the original volume with 20, 40 or 60 g of fill. The occupied meshes contain about 4.76 L with the crossover inside, 4.91 L with it outside, or 5.51 L if the stated 5.5 L is net. The middle model with 40 g is the central comparison. All nine share one MDF wall spectrum.

**Two meanings of fill in the calculations.** The speaker model resolves air and fill in different parts of the cabinet. The separate wall model uses a single pressure for the entire box. Its inherited Stage 13 pressure calculation uses a **20 g lumped proxy**, not the distributed 100 g cavity. We kept that proxy to reproduce Stage 14, then checked a **100 g lumped proxy** separately. Neither proxy changes the assembly target.

## 1. How much sound comes from the walls?

The finite-element model divides the cabinet into small elements and calculates how they move under internal pressure and the reaction force from the woofer. It includes the joint (idealised as bonded), ring and spokes, port reinforcement, screw sleeves, crossover mounts and boards. The six-loop skin approximation applies to the tapered wall region; the density change applies across the core. The model uses representative sliced toolpaths to estimate stiffness, not a simulation of every individual extrusion.

**Modelled, inherited 20 g pressure proxy.** Wall power relative to the low-frequency source, in dB. More negative means less wall sound. The source here combines the woofer, port and modelled leakage, including their relative phase; it excludes the wall and tweeter. The complete-speaker calculation below also includes the tweeter.

| Cabinet | 100–250 Hz | 250–500 Hz | 500–1,000 Hz | 100–1,000 Hz | Peak in 100–1,000 Hz |
| --- | ---: | ---: | ---: | ---: | ---: |
| 35% selected | −37.56 | −33.77 | −35.55 | −35.53 | −27.68 at 306 Hz |
| 25% | −36.33 | −31.66 | −36.54 | −34.39 | −26.59 at 285 Hz |
| 35% softer | −35.48 | −30.10 | −35.49 | −33.10 | −22.16 at 321 Hz |
| 25% softer | −32.97 | −29.73 | −34.60 | −32.05 | −21.34 at 306 Hz |
| MDF | −42.31 | −32.20 | −20.15 | −25.03 | −10.66 at 737 Hz |
| B0 | −25.31 | −18.40 | −21.66 | −21.21 | −9.21 at 356 Hz |

The nominal change is **+1.23, +2.11 and −0.99 dB** in the three bands. The lighter wall is actually quieter in the top band of this model. Resonances move: the first flexible mode drops from about 219 to 209 Hz. In the lowest band the gap above MDF widens from about **4.75 to 5.98 dB**. That gap describes the wall contribution, not a boost of that size in the speaker response.

![Modelled wall-to-source power from 30 to 1,000 Hz. In panel A the two P3 curves lie below B0 at low frequencies but above MDF. In panel B the softer P3 walls peak near 300 Hz, closer to the dashed in-phase screen.](figures/fig14b-1-wall-sound.png)

*Figure 1. Inherited 20 g pressure proxy, nominal and softer cases. The dashed line assumes matching directional behaviour and constructive interference. The denser core lowers overall wall radiation, but not at every frequency.*

**Softer material is a sensitivity case, not a failed print.** We solved both six-loop cabinets again using an assumed factor of 0.70 rather than 1.00 on across-layer tensile and shear stiffness in the bead model. The effective property set also changes bead-profile and skin assumptions. This is not a 30% reduction in the stiffness of the whole cabinet, nor a test of bonding alone. Stiffness, damping and joint behaviour in real prints may fall outside both cases.

## 2. Does that change the whole speaker?

### Power and pressure answer different questions

**Modelled power:** we used the actual frequency-dependent wall ratios, not a constant offset. At each frequency we multiplied the intended power from drivers, port and leakage by one plus the linear wall ratio, with no phase correlation between the walls and the intended output. Stage 14 applies the same fractional addition to total power, the listening window (directions near the front), early reflections and the predicted room average. They therefore change by the same amount in dB by construction. We did not calculate a direction pattern for the walls.

**Conditional pressure bounds:** at a microphone directly ahead, waves can reinforce or cancel. We assumed the on-axis wall-to-source pressure ratio is the square root of the power ratio, as if both had the same directional gain. We then aligned or opposed their phases at each frequency. These are limits under that assumption only; the actual phase and directional gain are unknown.

**Inherited 20 g wall proxy, Stage 14 system grid, dB.** The three frequency columns give maximum **added power** in each band. The final two give the largest increase and deepest dip **relative to no wall sound** over 100–1,000 Hz, not the difference between infill settings.

| Cabinet | 100–250 Hz | 250–500 Hz | 500–1,000 Hz | In phase | Opposite phase |
| --- | ---: | ---: | ---: | ---: | ---: |
| 35% selected | 0.00149 | 0.00734 | 0.00708 | +0.350 | −0.365 |
| 25% | 0.00212 | 0.00947 | 0.00342 | +0.397 | −0.416 |
| 35% softer | 0.00270 | 0.02625 | 0.00525 | +0.651 | −0.704 |
| 25% softer | 0.00996 | 0.03067 | 0.00494 | +0.702 | −0.764 |
| MDF | 0.00029 | 0.03384 | 0.35346 | +2.220 | −2.989 |
| B0 | 0.01891 | 0.49169 | 0.33836 | +2.582 | −3.691 |

At matching frequencies the largest absolute **difference between settings** in added power is **0.00875 dB nominal** and **0.02524 dB softer**. The largest absolute difference in band means is about 0.00115 and 0.00120 dB, respectively, across the three wall bands, their combined range and the Stage 14 bands from 100 to 1,000 Hz. If each cabinet is allowed independent, opposing phase extremes, the conditional on-axis difference can span **−0.633 to +0.620 dB** nominal or **−1.127 to +1.081 dB** softer. These deliberately conservative scenarios do not predict what listeners would hear.

**Against the references:** with nominal walls and published driver inputs, average 100–300 Hz sound power is about 0.63 dB below central MDF at either setting (roughly 0.21–0.93 dB below across the nine cases) and 0.89 dB below B0. From 300 to 1,000 Hz it is about 0.02 dB below central MDF and 0.05 dB below B0. The change does not resolve the earlier narrow misses of the assumed ±0.5 dB band-average target from 100 Hz upward. Those remain inconclusive, not proof of equality or failure.

### What if a resonance moves?

**Assumed screens:** we asked how much louder the modelled walls could get before adding 0.1 dB of power or producing a **+1 dB in-phase** rise on axis. Neither is a hearing threshold or a structural safety factor. The second screen does not bound a destructive dip. The first two columns show headroom in the unshifted wall ratio. The last three show conditional **pressure** extrema when sliding each entire spectrum from 80% to 120% of its original frequency in 5-point steps, including the original.

| P3 | Power margin | In-phase margin | Shifted rise | Shifted dip | Shifted rise at 100–250 Hz |
| --- | ---: | ---: | ---: | ---: | ---: |
| 35% selected | 11.4 | 9.4 | +0.351 | −0.366 | +0.351 |
| 25% | 10.3 | 8.3 | +0.398 | −0.417 | +0.397 |
| 35% softer | 5.8 | 3.9 | +0.652 | −0.705 | +0.431 |
| 25% softer | 5.2 | 3.2 | +0.714 | −0.778 | +0.705 |

*All entries in dB, 100–1,000 Hz unless noted. Discrete shifts test sensitivity, not new structural solutions or limits between samples. Moving a peak down can matter more in the lowest band than in the combined range.*

### Does the pressure-load approximation drive the result?

**Modelled sensitivity:** we recalculated pressure and woofer reaction and applied them to the same four saved sets of vibration modes. Replaying the original 20 g load recovered the four repeated wall spectra within 4 × 10⁻¹⁴ dB. Only the fill mass in the simple pressure model changed; it still spreads the material over 75% of the air volume and assumes one pressure. We did not recalculate the distributed cavity, change the structural modes or replace the reference solutions.

| Material | Wall pressure input | 35% wall ratio | 25% wall ratio | Wall change | Max. absolute power change |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nominal | 20 g lumped | −35.53 | −34.39 | +1.14 | 0.00875 |
| Nominal | 100 g lumped | −35.59 | −34.50 | +1.10 | 0.00884 |
| Softer | 20 g lumped | −33.10 | −32.05 | +1.05 | 0.02524 |
| Softer | 100 g lumped | −33.26 | −32.23 | +1.03 | 0.02366 |

*All entries in dB, 100–1,000 Hz. Wall ratios are band means. The final column compares whole-speaker power at matched frequencies with the same distributed 100 g P3 acoustics.*

The **nominal 25%** wall spectrum has two nearly equal peaks. Their order changes with the pressure proxy:

| Wall pressure input | Near 285 Hz (dB) | Near 352 Hz (dB) |
| --- | ---: | ---: |
| 20 g lumped | −26.586 | −26.605 |
| 100 g lumped | −26.564 | −26.503 |

Those are samples on the original wall grid. Interpolating onto the speaker grid also puts the 352 Hz peak first for the inherited case. Which peak is tallest depends on the grid and the load; the small modelled power difference persists in both load checks. Neither check resolves local pressure on each panel or the mechanical contact of fill against a wall.

## 3. What does flexing do to the bass?

**Separate modelled sensitivity, distributed 100 g cavity.** A yielding wall acts a little like extra air behind the woofer. We added the static flexibility as a lossless spring in parallel with the cavity, recalculated the driver and port signals, and reused the exterior sound model. The original cavity-to-port transfer was retained. This approximation does not solve the spatial flow and moving walls together. It is separate from adding radiated wall sound in section 2.

**F3 and F6** are the first 3 and 6 dB drops going down in frequency from 300 Hz. The full-space on-axis reference is the mean level from 300 to 3,000 Hz. The earlier half-space bass model uses its own 200–400 Hz reference. **Tuning** here is a three-point fit to the impedance minimum between the two bass peaks, using log frequency. The rigid minimum was 55.38 Hz on the original grid and 55.42 Hz by interpolation. The extra digits resolve a numerical comparison, not a measured tuning tolerance.

| P3 | Extra air (L) | Tuning (Hz) | F3 on axis (Hz) | F6 on axis (Hz) | Half-space F3 (Hz) | Peak port speed (m/s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Rigid | 0.0000 | 55.42 | 60.97 | 50.34 | 53.15 | 6.932 |
| 35% selected | 0.0686 | 55.16 | 60.01 | 51.17 | 53.83 | 6.848 |
| 25% | 0.0777 | 55.12 | 59.90 | 51.28 | 53.90 | 6.838 |
| 35% softer | 0.0854 | 55.09 | 59.80 | 51.38 | 53.95 | 6.829 |
| 25% softer | 0.0989 | 55.04 | 59.64 | 51.55 | 54.04 | 6.813 |

*Published driver inputs. Port speed is the peak over 20–200 Hz at 2.83 V on the bass grid. Rigid means the original Stage 14 bass model, without an added wall spring.*

![On-axis model from 20 to 200 Hz. All flexible cases dip near 51 Hz and rise near 61 Hz relative to rigid walls. On an expanded scale, the 25% minus 35% difference peaks around 0.035 dB nominal and 0.051 dB softer.](figures/fig14b-2-bass-change.png)

*Figure 2. The right panel magnifies the difference between infill choices. The predicted effect of allowing the walls to flex is larger than the difference between the two printed walls.*

With nominal material, going to 25% shifts interpolated tuning by **−0.035 Hz**, on-axis F3 by **−0.114 Hz** and F6 by **+0.115 Hz**. Stage 14’s roughly 1 Hz drop in F3 for 35% versus rigid applies to the published driver inputs. With the alternative internally consistent driver parameters, F3 rises from 54.12 to 54.82 Hz instead; 25% gives 54.88 Hz. A small change in level can move a shallow crossing in either direction.

### Output limits, travel and delay

**Assumed limits:** 5 mm peak cone travel, 17 m/s peak port speed and 30 W nominal input (4 ohms). The lowest limit at each frequency sets usable output. These are modelling screens, not a tested continuous rating. With nominal material both settings reach the travel limit first at 30 and 40 Hz, the port limit at 50 and 63 Hz, and the power limit at 80 and 100 Hz. Predicted output near 40 Hz is about **75.6 dB SPL at 1 m** for either setting.

**Largest absolute differences at the same sampled frequency, 20–200 Hz.** Travel, port speed and level use 2.83 V. Group delay describes how the signal phase changes with frequency.

| Material | Level (dB) | Usable output (dB) | Travel (mm) | Port speed (m/s) | On-axis delay (ms) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nominal | 0.03457 | 0.02255 | 0.00289 | 0.02545 | 0.18724 |
| Softer | 0.05138 | 0.03265 | 0.00430 | 0.03753 | 0.27891 |

A difference **between maxima** is not a maximum **of differences**. The nominal peak port speed falls by about **0.0105 m/s**; comparing at the same frequencies gives about **0.02545 m/s** at the largest separation. Both nominal cones travel about 3.90 mm peak at 25 Hz. That one frequency does not bound the change elsewhere.

**Signed delay changes at the four reported frequencies, nominal, in ms:**

| Model | 30 Hz | 40 Hz | 50 Hz | 63 Hz |
| --- | ---: | ---: | ---: | ---: |
| Half-space | +0.0062 | −0.0002 | −0.1206 | +0.0816 |
| On-axis | +0.0064 | +0.0005 | −0.1157 | +0.0785 |

The half-space change with the largest magnitude among those four points is about **−0.12061 ms** at 50 Hz. Across the on-axis frequency grid, the difference reaches −0.18724 ms near 53 Hz.

**Why the output convention matters:** the Stage 14 flexible-wall check reused rigid-wall travel and speed limits. Here each flexible case uses its own limits. For 35% nominal the corrected limit calculation minus the old convention is about **+0.005, +0.056, +0.253 and −0.265 dB** near 30, 40, 50 and 63 Hz. These are method differences, not savings from changing infill. The original rigid case is unaffected.

## 4. Print trade and decision

**Observed in historical Stage 13 slices, not measured or final print costs.** Bambu Studio 02.09.02.62, H2D, 0.4 mm nozzle, 0.20 mm Standard, PETG HF, six top and bottom shells, normal supports with preset interfaces. Front baffle down, rear back down. Times sum both halves; pair estimates double the unrounded totals.

| Cubic | Per speaker | Printer time | Per pair | Printer time, pair |
| --- | ---: | ---: | ---: | ---: |
| 35% | 2553.6 g | 50.70 h | 5107.3 g | 101.41 h |
| 25% | 2269.1 g | 44.56 h | 4538.3 g | 89.12 h |

The lighter option saves an estimated **569 g and 12.3 hours per pair**. Final slicer estimates and toolpath checks are separate ([Stage 15](p3-stage-15-print-validation.md#stage-14b-25-vs-35-cubic)). The historical saving makes 25% worth considering if time and material dominate. For the chosen P3 build, 35% retains roughly **0.7–1.1 dB** more margin to the illustrative screens and reduces average wall sound. This study does not adopt 25%.

**Builder checks, not simulation results:** inspect the final toolpaths for continuous sealing and removable recess supports. The 8 mm blind tweeter pockets remain simulation-only, not approved. Retain final-setting physical fit and seal coupons before a full build. Joint fit, screw retention, warping, creep, finish and print reliability were not evaluated here. A later close-mic comparison at the side wall and woofer may flag local peaks; it cannot measure total cabinet sound power, isolate bonding quality or establish audibility.

## Methods and provenance

- **Controls:** repeated both nominal wall solves and used the original Stage 13 spectra for comparison. Band ratios agreed within 3.1 × 10⁻⁷ dB; pointwise errors were under 1.5 × 10⁻⁶ dB. The 35% Stage 14 power, listening-window and room curves and nine-case MDF power comparisons agreed to numerical precision (below 10⁻¹³ dB). The original bass sources, calibration and selected rigid and flexible metrics also reproduced to numerical precision using the original limit convention. These check repeatability, not physical accuracy.
- **Grids:** 300 logarithmic wall samples from 30 to 1,000 Hz. Wall bands average the linear power ratios before converting to dB. The 1,642-point system grid combines log-spaced samples and exterior-model frequencies. Wall ratios are interpolated in dB against log frequency, with no wall term outside the sampled range. Whole-speaker band comparisons average sampled dB differences. A missing wall term outside the range is not a prediction of silence.
- **Scope:** four structural runs (two controls and two softer cases), each with 44,682 degrees of freedom and 79–94 flexible modes retained to about 2 kHz. No new exterior field solve. The power and pressure calculations transfer relative wall sound from a simpler low-frequency source model, not a fully coupled directional simulation of drivers, fill and structure. No case establishes audibility or physical equivalence.

## Sources and credits

- **Paul Carmody, Speedster.** Credit for the original design, driver choice and crossover. The enclosure is our adaptation. None of his graphs, drawings or measurements are reproduced here. Design page with enclosure design, archived 2021: <https://web.archive.org/web/20210201051527/https://sites.google.com/site/undefinition/bookshelf-speakers/speedster>
- **The MDF model** is the study's own; its cabinet size follows the DIY Sound Group Speedster kit specifications. <https://www.diysoundgroup.com/home-audio-speaker-kits/home-audio-series/other-home-audio-speakers/speedster-kit.html>
- **Driver data:** Tang Band W4-1720 and Fountek NeoCD1.0 specification sheets (Parts Express copies), as in Stage 14. Their curves are not reproduced.
  - <https://www.parts-express.com/pedocs/specs/264-872--tang-band-w4-1720-spec-sheet.pdf>
  - <https://www.parts-express.com/pedocs/specs/296-701-fountek-neocd10-specifications-8786.pdf>
- **Reference limits:** Carmody specifies half-inch MDF and reports roughly 55 Hz tuning and mid-40s F3. The external 6 × 10 × 8.5 inch kit dimensions are a proxy, not confirmed original drawings. Our MDF predictions do not reproduce those published tuning and F3 values. Comparisons here are between models, not against measured originals.
- **Figures and data:** original simulations and historical Bambu Studio estimates. The CSV separates the pressure proxy from the P3 acoustic cavity; “n/a” means that column does not enter that calculation. No third-party figures are reproduced.
