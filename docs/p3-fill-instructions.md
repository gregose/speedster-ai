# P3 damping fill

At [assembly step 10](printing.md#assembly-instructions), use **100 g of loose polyester
fibre per P3 speaker: 44 g in the front half and 56 g in the rear**. Weigh only the
fibre. These are targets for the two halves, not amounts for individual regions.
They do not apply to B0.

[Printable bench guide (PDF)](p3-fill-bench-guide.pdf) ·
[Full-size map (PNG)](../renders/p3/fill-placement.png) ·
[Editable map (SVG)](../renders/p3/fill-placement.svg)

![Open front and rear halves and a centre section showing the port approach, driver spaces, board gaps and fill regions](../renders/p3/fill-placement.png)

## Keep these areas clear

Set both halves open-side up with the tweeter end away from you. The rim is the
joint face, not the tip of the tongue or port. Use section C to read the depth:
some areas take fill near the rim only, others only near the outer wall.
Keep **both fibre and any mesh** out of the following spaces.

| Half | Area | Clearance |
|---|---|---|
| Front | Port approach | Leave a Ø105 mm circle centred 3 mm below the tweeter opening's centre clear for 35 mm down from the rim. The rear inlet lip extends 5.1 mm into this half. |
| Front | Tweeter | Leave the recess and body space open. The body ends about 24 mm short of the rim. |
| Front | Woofer | Keep the Ø114 mm basket zone clear for the first 24 mm above the inner baffle face. Leave room for the magnet and a Ø30 mm column behind its pole vent. The nominal 82 mm motor ends about 12 mm short of the rim. |
| Rear | Port and pole vent | Keep the port mouth and entire bore open. Continue the Ø30 mm pole-vent column on the woofer axis for 8 mm below the rear rim. |
| Rear | Crossovers | Stay 5 mm off the boards, components and wiring. Leave the gap between each PCB and its side wall empty, from the rim to 23 mm above the inner back wall. |
| Both | Joint | Keep the cord, groove, tongue, O-rings, locating collars, bosses and mating faces clean. |

## Fill and close

1. After wiring and fitting the seals, tare a scale with any empty mesh bag on it.
   Weigh each portion separately. Tease the fibre into even tufts without hard clumps.
2. **Rear first (56 g):** support the back with the binding posts clear of the
   bench and the HP board on your left. Start against the back wall, including
   the 23 mm layer beneath the boards. Work up
   the walls, between components where clearance permits, and around the port
   tube, ribs and screw sleeves. Leave the driver leads free.
3. **Front (44 g):** rest the baffle on a soft cloth. Spread the fill along the walls
   and over the inner baffle face without covering the driver openings or inlet approach.
4. **Optional, untested:** retain the front tufts with thin open mesh or a mesh bag
   tucked inside the rim. Do not stretch mesh across the port approach or driver
   vents. Mesh was not part of the simulation.
5. Turn the front sideways about its top-to-bottom axis, keeping the tweeter end
   away from you. Its +X side goes over the HP board. Align the tongue, groove and
   bosses and lower the front onto the rear without trapping leads or fibre.
6. If the joint catches fibre or the halves do not reach the hard stops by hand,
   lift the front off and clear the joint. Use the **80 g fallback** (about 35 g
   front and 45 g rear). If it still will not seat freely, stop and find the
   obstruction. Do not compress the fill or use the bolts to pull the joint shut.

Before bolting, check the seals and hard stops. Look through both driver openings
and the port exit to confirm the air paths are clear and the leads are reachable.
Resume at [step 12](printing.md#assembly-instructions). Both drivers must seat
without pressing on fibre. Record the actual masses for each speaker.

## Basis and limits

This is a **simulated target**, not a physical fit or acoustic measurement.
The [P3 model](p3.md#predicted-effects) used the 142 mm port at `491e2655`,
generic polyester (about 20–40 µm), uniform fill outside the clear areas and sealed
joints and screw passages. It predicted a −3 dB point near 53 Hz and an internal
port leakage ratio near −17 dB at 1.1 kHz. The rear screw sleeves at `42429b91`
were checked in CAD: they occupy 0.77 cm³ of fill space and no keep-clear space.
There was no new acoustic simulation for that change.
