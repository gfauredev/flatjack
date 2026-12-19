---
lang: en-US
---

# FlatJack folding stand

A one-piece, print-in-place phone stand that folds into a 70 × 40 × 6 mm card.
It holds a phone at 40–80° in portrait (with room for a USB-C plug) or
landscape.

All parts nest side by side in one 6 mm layer, like a Swiss Army card, and every
hinge axis runs across the width:

```
K   green   kickstand: two arms + round crossbar, its foot on the table
M   blue    back-rest: legs, side rails and top bar
P   orange  ledge: two flip-out prongs around a plug gap, joined at their roots
T1  yellow  tie, part 1: hinged at M's foot, lies on the table
T2  red     tie, part 2: nested in T1, flips out to double the tie's length
```

Deployed, M, K and the tie form a closed triangle. The tie only carries tension
and K's crossbar is held down by the phone's weight, so the stand relies neither
on table friction nor on hinge friction.

For a desktop synth or drum machine, see the [Digitakt stand](DIGITAKT.md):
two twist-lock telescoping risers giving 10–35° in 5° steps.

## Quick start

1. Open `flatjack.scad` in OpenSCAD (2021.01 or newer) and open **Window ›
   Customizer**
2. Set `layer_height` (**Print fit**) to your printer’s
3. Set desired `card_length` and `card_width` (**Size**)
4. Check `view = deployed` to see the stand set up with a dummy phone
5. Consider printing `view = hinge_test` first (about 10 minutes, see
   [Hinges](#hinges)) to test
6. Render `view = print` and export the STL(s)

After each render, the console lists the size and volume, the tilt slots made
(and skipped), the sideways support widths, and for each tilt the tipping
margins of a 165 mm phone.

## Parameters

### Size

- `card_width` (default 40 mm, minimum 30.4 mm): every band across the card
  grows by the same factor (plug gap and tie, prongs, rails, kickstand arms), so
  the ledge and the feet widen against sideways rocking.
- `card_length` (default 70 mm): about 85 % of the extra length goes into the
  tie, kickstand and back-rest (deeper footprint, more margin against tipping
  back), the rest into the top bar. The split is tuned so one wanted tilt's T2
  slot sits exactly over the ledge hinge, where the ledge's root link rests when
  folded. The ledge itself does not move, so the USB-C clearance is unchanged.
- `thickness` (default 6 mm).
- `wanted_tilts`: each angle that fits on T1 or T2 gets a slot, the others are
  reported as skipped. At 70 mm, 70° falls on the T1/T2 hinge and is skipped; at
  90 mm it fits.

The model snaps the thickness, ledge floor, slot height, link air gap, pad and
label depths to whole layers of `layer_height`.

### Ledge

- `ledge_linking`:
  - `root` (default): a bar at the prong roots joins them. Flipping either prong
    flips both, and the plug gap stays open at the front so a cable slides in.
    When folded, the bar rests in a T2 tilt slot and a matching T1 notch.
  - `front`: a pull bar at the tips. It closes a loop, so the cable must be
    threaded.
  - `none`: two independent prongs.
- `ledge_height` (27 mm): hinge height up the back-rest. It sets how high the
  phone sits, so the plug clearance above the table.
- `ledge_angle` (87°): the ledge lands on a slanted stop face in M, just short
  of square, so the phone's weight presses it into the stop and slides the phone
  back against M.
- `ledge_depth` (14 mm): room for the phone and its case.
- `ledge_floor_thickness` (2 mm) and `lip_thickness` (2.5 mm): the lip is always
  as tall as the thickness allows (4 mm by default).

### Materials

Single material by default. On a multi-tool printer:

| Tool | Material       | Parts                           |
| ---- | -------------- | ------------------------------- |
| 1    | Rigid A (PLA)  | M, T2                           |
| 2    | Rigid B (PETG) | K, ledge, T1                    |
| 3    | TPU (95A)      | grip pads, snap catches, labels |

- `two_rigid_materials`: PLA and PETG don't bond, and every hinge pairs one with
  the other. The axles print fully round, resting in their bores: no bridging.
  Side gaps between the two materials are `gap_between_materials` (0.3 mm): at
  0.1 mm the nozzle smeared each wall into its neighbour and the whole stand
  printed locked. Each bore is one `layer_height` wider than the axle, plus
  `axle_clearance_between_materials` (0.15 mm) of free play: the layer steps of
  a round axle and its bore stick out about half a layer each, and with less
  room they interlock and the hinge prints locked. Print the hinge test coupon
  in both materials first: it has the longest axle (K ↔ M) and the same side
  gaps. The ledge and T1 are both PETG, so they keep a wider `ledge_tie_gap`
  (0.5 mm) along the prongs and around the root link. The link's middle rests on
  T2's PLA slot floor, like the axles. Over T1's arms the link is only 2 mm tall
  and bridges about 5 mm, `link_air_gap` (0.8 mm) above a shallow notch, so T1
  keeps 3.2 mm under it. A PLA layer between them would have nothing to hold it:
  it would print as a loose sliver.
- `grip_pads`: TPU inlays on M's face under the phone, the lips' inner faces,
  and T2's underside: at its rear end, then after every second tilt slot. They
  stand `pad_protrusion` (0.4 mm) proud, so they touch first and grip. T1 has
  none: its underside prints on the bed, where a pad can only be flush. The
  strips on M's face make the folded card that much thicker there. Both ends of
  K's foot crossbar also get rounded TPU caps, the same amount proud, so the
  stand rests on them. The tilt slots get deeper to fit the raised crossbar but
  keep their place, so each tilt comes out 0.2–0.7° steeper than its label.
- `snap_catches`: small TPU bumps that click K, T1, T2 and the ledge shut. Tune
  the click with `catch_strength`.
- `angle_labels`: each slot's angle written on the tie, `engrave`d (default) or
  as a flush TPU `inlay`. T2's labels print against the bed, since T2 flips over
  when deployed: turn on elephant-foot compensation.
- `export_material`: renders one material at a time. Material 2 is empty unless
  `two_rigid_materials` is on, and material 3 is empty without pads, catches or
  inlaid labels (the console warns).

To export and slice in several materials, see
[Multi-material print](#multi-material-print-orcaslicer).

## How it works

### Hinges

Every hinge is a plain cylinder, so a load pushes across the axle, never
sideways. An earlier cone-pin version failed: the cones pushed the thin arms
apart until the parts fell off.

- **Three captive through-axles**, each printed as one bar from arm to arm of
  the outer part, through a bore in the inner part. They also tie the arms
  together into closed frames: foot (M ↔ T1), tie (T1 ↔ T2), top (K ↔ M's top
  bar).
- **Two ledge pins** pass through M's side rails.
- **Single material**: axles bridge over 1.15 mm of air, with a flat underside,
  and the bores have a 45° teardrop roof. At 40 mm width the spans are about 9
  mm (tie), 17 mm (foot) and 33 mm (K). The K axle is the risky one: PLA with
  good cooling sags a few tenths of a millimetre over that span. If the hinge
  test coupon fuses, raise `axle_clearance` or improve bridge cooling.

### Stability

K's crossbar lies on the table across the full card width, and the tie's slots,
cut in its underside, straddle it. The arms slope down into it
(`kick_foot_taper`), so it stays K's lowest point at every tilt.

The worst case is a large phone in portrait at 40–60°: about 21 mm between its
centre of gravity and the rear tipping edge (console report). At 80° in
landscape it is only 3 mm behind the front edge, so use 80° in portrait only.

## Print

### Single material

- PLA or PETG, 0.2 mm layers, no supports, flat as exported. Brim only if your
  bed needs it.
- Turn on elephant-foot compensation, or squish the first layer a bit less, and
  use good part cooling for the bridges.
- After printing, flex each hinge a few times to break it free.
- Too tight or too loose: adjust `part_gap` and `axle_clearance`.

### Multi-material print (OrcaSlicer)

PLA + PETG, with optional TPU. TPU needs a printer with a separate toolhead for
it (e.g. a tool-changer): it doesn't feed reliably through a filament changer.

**Export** one STL per material, all with the same settings. Run:

```bash
./export.sh
```

This writes `flatjack_mat1.stl` (PLA), `flatjack_mat2.stl` (PETG) and
`flatjack_mat3.stl` (TPU grip pads). Add Customizer options as `-D` arguments,
e.g. `./export.sh -D snap_catches=true` or `./export.sh -D grip_pads=false`.
Without the script: turn on `two_rigid_materials` and `grip_pads`, then render
and export each `export_material` (1, 2, 3) in turn, without changing anything
else.

Print the hinge test coupon first, the same way:

```bash
NAME=hinge_test ./export.sh -D 'view="hinge_test"'
```

**Load** the files in OrcaSlicer:

1. Select a printer profile with one filament slot per material, and set the
   slots to PLA, PETG and TPU (95A).
2. Import all the STLs **at once** (select them together, or drag them in
   together). When asked whether to load them as a single object with multiple
   parts, answer yes. They share the same origin, so they fall into place: the
   TPU pads sit in their pockets. If they appear as separate objects, delete
   them and import again.
3. In the object list, set each part's filament: `mat1` → PLA, `mat2` → PETG,
   `mat3` → TPU.

**Process settings:**

- Layer height **and first layer height** = the `layer_height` you exported with
  (0.2 mm by default). The model puts every axle gap and pad on whole layers
  counted from the bed, so a different first layer shifts them.
- Supports off. Brim only if your bed needs it.
- Elephant-foot compensation about 0.1–0.15 mm. Keep the X-Y hole and contour
  compensation at 0, since they change the gaps between the materials.
- Prime tower: needed on a single-nozzle printer with a filament changer. On a
  tool-changer you can turn it off, but turn on ooze prevention if idle heads
  drip.
- Bed: textured PEI at about 60–65 °C suits all three filaments. PETG can tear
  smooth PEI.
- Use the filament presets' speeds. TPU must be slow (the generic TPU preset
  limits its flow).

**Check the preview** with the colour scheme set to filament. Around 1–5 mm up,
each axle and its bore must be different colours, with a thin dark gap around
the axle except along its bottom, where it rests on the bore floor.

After printing, flex each hinge a few times. Too tight or too loose: adjust
`axle_clearance_between_materials`, `gap_between_materials` and, between the
ledge and T1, `ledge_tie_gap`.

## Unfold (about 5 s)

1. Hold the card with the blue top bar up and swing the green kickstand out.
2. Let the yellow tie hang from the foot, then flip the red half out in line
   with it.
3. Only then flip either orange prong forward until it stops. Folding is the
   reverse: ledge first, then the tie.
4. Stand it on the green crossbar and lay the tie over it, with a slot
   straddling it. The slot nearest the foot is the steepest (80°).

## Design notes

In portrait the USB-C plug puts the ledge about 21 mm above the table. At 45°
that puts a big phone's centre of gravity about 70 mm behind the foot, so the
deployed footprint must be about 85 mm deep. FlatJack folds that into 70 mm.

Concepts tried and dropped:

- Stacked tri-fold strip: works, but 7.5 mm thick for the same length.
- Kickstand on table friction, no tie: slides on smooth desks.
- Detent hinge holding the angle: too much torque for printed flexures.
- Easel with notches on the back-rest: impossible over 45–75° with short parts.
- Fixed ledge: adds its depth to the folded thickness.
- One-piece tie: needs a 95–100 mm card; the T1 + T2 flip pair saves 25 mm.
- Rocker base: not stable with the centre of gravity this high.

`geom.py` is a standalone side-profile check with its own hard-coded constants.
