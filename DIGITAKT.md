---
lang: en-US
---

# Digitakt stand

`digitakt_stand.scad` holds two rear risers that tilt a compact desktop unit
towards you. They are sized for an Elektron Digitakt (215 × 176 × 63 mm,
1.5 kg) and give 10°, 15°, 20°, 25°, 30° and 35°. Print them in PLA or PETG.

The front feet stay on the desk and each rear foot stands on a riser. Every
force is then vertical, so nothing can slide and no hinge or friction holds the
tilt. The tilt depends only on the riser height `h` and on the distance `s`
between the front and rear feet: `sin(tilt) = h / s`.

> Measure `foot_spacing` (`s`, centre to centre, along the bottom) on your own
> unit before printing. The default is 150 mm. A 3 mm error changes the tilt by
> 0.2–0.8°.

## Designs

Pick one with `design` in the Customizer.

### Twist-lock puck (`puck`, default)

Each riser is a tower of six nested rings, printed in place collapsed as a
26 mm puck with a Ø63 mm base. To set it up:

1. Pull the cap up until it stops.
2. Turn it about 40° anticlockwise, seen from above.
3. Let go: the next ring is locked out and the tower is 5° steeper.

Repeat to go up to 35°. The lowest label above the base ring is the current
tilt (the base ring itself reads 10°). To lower the tower, lift the lowest
pulled-out ring slightly, turn it back and push it down.

Each ring hangs on three lugs that run in J-shaped slots in the ring around
it. At the end of each slot, the lug drops 1.5 mm into a V-shaped seat. Under
load, the three V-seats act as a kinematic coupling: they centre the ring and
stop it from turning. Turning a ring again means lifting it first.

| Tilt (`s` = 150)  |  10° |  15° |  20° |  25° |  30° |  35° |
| ----------------- | ---: | ---: | ---: | ---: | ---: | ---: |
| Rings pulled out  |    0 |    1 |    2 |    3 |    4 |    5 |
| Cap height (mm)   | 26.0 | 38.8 | 51.3 | 63.4 | 75.0 | 86.0 |
| Base width/height | 2.43 | 1.63 | 1.23 | 1.00 | 0.84 | 0.74 |

The tilt list is a parameter. Each ring adds the next step, so any increasing
list works, as long as the console prints no warning about the slots.

### Tilt bricks (`bricks`)

These are solid blocks with no moving parts. A brick whose sides are `s·sin`
of three tilts gives one tilt per pair of opposite faces. Each face is engraved
with the tilt it gives when it faces up. Two bricks per foot cover every 5°:

| Brick (mm)          | Tilts           | Narrowest base vs height |
| ------------------- | --------------- | ------------------------ |
| 26.0 × 51.3 × 75.0  | 10°, 20°, 30°   | 26 × 51 under 75         |
| 38.8 × 63.4 × 86.0  | 15°, 25°, 35°   | 39 × 63 under 86         |

Place them with the long side of the base running front to back. Print four
bricks in total (two of each). They print lying flat, with 10–15 % infill.

## Print

- **Puck:**
  - Print two pucks, as laid out by `view = print`.
  - Use 0.2 mm layers, 3+ walls and 15 % infill.
  - Supports and brim are not needed.
  - Turn on elephant-foot compensation if your printer has it: the rings and
    lugs all start on the first layer, 0.45 mm apart.
  - If the rings come out welded, raise `ring_gap` and `clearance`.
- **Check the fit:** `view = section` cuts a puck in half with `preview_tilt`
  rings pulled out. `view = assembled` shows both risers under a ghost Digitakt.

## Designs explored

The requirements were a full-desk-weight unit, tilts as low as 10° and
positive locking, ideally foldable. These designs were rejected:

| Design                                     | Why it was dropped                                                                                                                                                                                                            |
| ------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Laptop-stand kickstand (strut + notch rack) | At low tilts the strut foot barely moves: the notches for 10° and 15° would be only 2–4 mm apart in every layout tried. The base also sticks 40–60 mm out behind the unit.                                                      |
| FlatJack-style tent with notched tie       | It works, with notches 7–27 mm apart, but leaves long enough for 86 mm lie almost flat at 26 mm. The rear leaf then reaches about 90 mm behind the unit, under the cables.                                                      |
| Casement stay (notched prop on a rod)      | It has the best notch spacing (about 13 mm), but at low tilts the unused length of the stay would go into the desk.                                                                                                            |
| Tilt prism (one polygon, rolled)           | One centrally symmetric prism for all six heights has tall poses standing on 4–6 mm facets.                                                                                                                                    |
| Staircase riser                            | The higher steps rise behind the rear panel, where they block the jacks. Turned sideways, they tower beside the unit.                                                                                                          |
| Cam or star wheel on an axle               | The heights span a 4:1 ratio, so the cam would be either taller than the lowest height or bigger than the riser.                                                                                                               |
| Scissor lift or worm-gear jack             | The scissor has the same small foot travel at low tilts as the kickstand. A jack needs a screw, and two of them have to be matched by hand.                                                                                     |

The puck and the bricks hold the load in pure compression. Their base gets
narrower than their height only at 30–35°, and even there it is 0.74–0.84 of
the height. They leave the rear panel free.
