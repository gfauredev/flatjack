// Digitakt stand: two rear risers that tilt a compact desktop unit
// (Elektron Digitakt: 215 × 176 × 63 mm, 1.5 kg) towards you.
//
// The front feet stay on the desk and each rear foot stands on a riser, so
// every force is vertical: nothing can slide, and the tilt only depends on the
// riser height h and the front-to-rear foot spacing s: sin(tilt) = h / s.
//
// Two designs:
//   puck   - a telescoping tower of nested rings, printed in place collapsed.
//            Pull the cap up and twist: one more ring locks out, 5° steeper.
//            Each ring hangs on three lugs dropped in V-seats (a kinematic
//            coupling), so the load centres it and keeps it locked.
//   bricks - solid blocks whose three sides give three tilts; two bricks per
//            foot cover 10–35° in 5° steps. No moving parts at all.

/* [View] */
design = "puck"; // [puck:Twist-lock puck, bricks:Tilt bricks]
// print: parts laid out for the printer. assembled: both risers under a ghost Digitakt. section: one puck cut in half
view = "print"; // [print, assembled, section]
// Tilt to show in the assembled and section views (index in tilts, 0 = first)
preview_tilt = 3; // [0:1:9]

/* [Device] */
// Centre-to-centre distance from front to rear rubber feet, measured along the bottom (mm)
foot_spacing = 150;
// Device width, depth and height, for the preview only (mm)
device_size = [215, 176, 63];
// Distance from the device's side to the centre of a rear foot, for the preview only (mm)
foot_side_inset = 15;

/* [Puck] */
// Tilts in degrees, smallest first: the collapsed puck gives the first, each ring pulled out gives the next
tilts = [10, 15, 20, 25, 30, 35];
// Wall thickness of each ring (mm)
wall = 2.4;
// Radius of the hollow inside the innermost ring; the cap on top is the foot rest (mm)
inner_radius = 9;
// Each ring stands this much prouder than the one around it, so you can grip the cap (mm)
ring_step = 0.8;
// Lug width, tangential (mm)
lug_width = 5;
// Lug height (mm)
lug_height = 3.5;
// Twist that locks a ring (degrees)
lock_angle = 40;
// Lift needed to leave a seat: the lock that stops a loaded ring from turning (mm)
seat_drop = 1.5;
// Width of the flange around the base (mm), 0 for none
base_flange = 6;
// Engrave each ring with the tilt it gives
labels = true;

/* [Bricks] */
// Tilts given by each brick: one per side pair, three per brick
brick_tilts = [[10, 20, 30], [15, 25, 35]];
// Edge rounding (mm)
brick_round = 2;

/* [Print fit] */
// Gap between neighbouring rings (mm): under 0.35 the nozzle may weld them
ring_gap = 0.45;
// Clearance around a lug in its slot (mm)
clearance = 0.4;
// Layer height you print with (mm)
layer_height = 0.2;
// Engraving depth (mm)
engrave_depth = 0.6;

/* [Hidden] */
$fn = 96;
eps = 0.01;

// ---------------------------------------------------------------- helpers ---

rise = function(t) foot_spacing * sin(t);
tilt_of = function(h) asin(h / foot_spacing);

module box(x0, x1, y0, y1, z0, z1) translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);

module tube(r0, r1, z0, z1) translate([0, 0, z0]) difference() {
    cylinder(r = r1, h = z1 - z0);
    translate([0, 0, -eps]) cylinder(r = r0, h = z1 - z0 + 2 * eps);
}

// Angular sector between radii r0..r1, angles a0..a1, heights z0..z1.
module sector(r0, r1, a0, a1, z0, z1)
    rotate(a0) rotate_extrude(angle = a1 - a0) translate([r0, z0]) square([r1 - r0, z1 - z0]);

// Text engraved around a cylinder of radius r, centred on angle a, height z.
module wrap_text(s, r, a, z, size) {
    step = 0.8 * size / r * 180 / PI;
    for (i = [0:len(s) - 1])
        rotate(a + (i - (len(s) - 1) / 2) * step) translate([r - engrave_depth, 0, z])
            rotate([90, 0, 90]) linear_extrude(engrave_depth + 1)
                text(s[i], size = size, halign = "center", valign = "center");
}

// ------------------------------------------------------------------ puck ----

N = len(tilts);
H = [for (t = tilts) rise(t)];
step_r = wall + ring_gap;
// Ring 0 is the outer base, ring N-1 the innermost one with the cap.
r_in = function(k) inner_radius + (N - 1 - k) * step_r;
r_out = function(k) r_in(k) + wall;
ring_h = function(k) H[0] - (N - 1 - k) * ring_step;
// How far ring k rises out of ring k-1: pulled innermost first, each ring adds the next tilt.
lift = function(k) H[N - k] - H[N - k - 1];
// Lugs of ring k sit at the slot angles of ring k-1; slots alternate by 60° so lugs miss them.
slot_angle = function(k) (k % 2) * 60;
v_clear = layer_height + 0.3;
lug_chamfer = 1;
// Top of the J-slot cut in ring k (it holds ring k+1).
ceiling = function(k) lift(k + 1) + seat_drop + lug_height + v_clear;
TOP_BAND = 3;

module lug(k)
    hull() {
        box(r_out(k) - 0.5, r_out(k - 1) - 0.4, -(lug_width / 2 - lug_chamfer), lug_width / 2 - lug_chamfer, 0, eps);
        box(r_out(k) - 0.5, r_out(k - 1) - 0.4, -lug_width / 2, lug_width / 2, lug_chamfer, lug_height);
    }

// J-shaped slot through ring k's wall, for one lug of ring k+1: up the channel,
// along the leg (lock_angle), down into the V-seat at the end.
module j_slot(k) {
    x0 = r_in(k) - 0.5;
    x1 = r_out(k) + 0.5;
    w = lug_width / 2 + clearance;
    aw = asin(w / r_in(k));
    d = lift(k + 1);
    top = ceiling(k);
    box(x0, x1, -w, w, -1, top);
    sector(x0, x1, -aw, lock_angle + aw, d + seat_drop, top);
    rotate(lock_angle) hull() {
        box(x0, x1, -(lug_width / 2 - lug_chamfer), lug_width / 2 - lug_chamfer, d - 0.5, d);
        box(x0, x1, -w, w, d + lug_chamfer + clearance, top);
    }
}

module ring(k) {
    h = ring_h(k);
    difference() {
        union() {
            if (k == N - 1) cylinder(r = r_out(k), h = h);
            else tube(r_in(k), r_out(k), 0, h);
            if (k == 0 && base_flange > 0)
                rotate_extrude() polygon([
                    [r_out(0) - eps, 0], [r_out(0) + base_flange, 0], [r_out(0) + base_flange, 1.2],
                    [r_out(0), 1.2 + base_flange]]);
            if (k > 0) for (a = [0, 120, 240]) rotate(slot_angle(k - 1) + a) lug(k);
        }
        if (k < N - 1) for (a = [0, 120, 240]) rotate(slot_angle(k) + a) j_slot(k);
        if (k == N - 1) {
            // hollow under the cap, with a 45° roof so it prints without a bridge
            cap = 2;
            translate([0, 0, -eps]) cylinder(r = r_in(k), h = h - cap - r_in(k) + eps);
            translate([0, 0, h - cap - r_in(k)]) cylinder(r1 = r_in(k), r2 = 0, h = r_in(k));
        }
        if (labels) {
            // visible band once ring k is pulled out: above the rim of ring k-1
            z = k == 0 ? h - 4 : (ring_h(k - 1) - lift(k) + h) / 2;
            wrap_text(str(tilts[k == 0 ? 0 : N - k], "°"), r_out(k), slot_angle(k) + 80, z, min(4, lift(max(k, 1)) - 4));
        }
    }
}

// Ring k's position when `out` rings are pulled out (innermost first).
function ring_out(k, out) = k >= N - out && k > 0;
function ring_z(k, out) = k == 0 ? 0 : ring_z(k - 1, out) + (ring_out(k, out) ? lift(k) : 0);
function ring_turn(k, out) = k == 0 ? 0 : ring_turn(k - 1, out) + (ring_out(k, out) ? lock_angle : 0);

module puck(out = 0)
    for (k = [0:N - 1])
        color(k % 2 ? "SteelBlue" : "LightSteelBlue")
            translate([0, 0, ring_z(k, out)]) rotate(ring_turn(k, out)) ring(k);

// ---------------------------------------------------------------- bricks ----

module rounded_box(s, r)
    hull() for (x = [-1, 1], y = [-1, 1], z = [-1, 1])
        translate([x * (s.x / 2 - r), y * (s.y / 2 - r), z * (s.z / 2 - r)]) sphere(r = r, $fn = 24);

// A brick centred on the origin; standing on its ±x, ±y or ±z face gives the
// 1st, 2nd or 3rd tilt. Each face is engraved with the tilt it gives facing up.
module brick(t3) {
    s = [for (t = t3) rise(t)];
    faces = [  // [tilt index, translate, rotate]
        [0, [s.x / 2, 0, 0], [90, 0, 90]], [0, [-s.x / 2, 0, 0], [90, 0, -90]],
        [1, [0, s.y / 2, 0], [90, 0, 180]], [1, [0, -s.y / 2, 0], [90, 0, 0]],
        [2, [0, 0, s.z / 2], [0, 0, 0]], [2, [0, 0, -s.z / 2], [0, 180, 0]]];
    difference() {
        rounded_box(s, brick_round);
        for (f = faces) translate(f[1]) rotate(f[2]) translate([0, 0, -engrave_depth])
            linear_extrude(engrave_depth + 1)
                text(str(t3[f[0]], "°"), size = min(10, min(s) / 3), halign = "center", valign = "center");
    }
}

// Laid on its biggest face (the first tilt is the shortest side).
module brick_flat(t3) {
    s = [for (t = t3) rise(t)];
    translate([0, 0, s.x / 2]) rotate([0, 90, 0]) brick(t3);
}

// -------------------------------------------------------------- previews ----

out_shown = min(preview_tilt, N - 1);
shown_tilt = design == "puck" ? tilts[out_shown] : brick_tilts[preview_tilt % len(brick_tilts)][floor(preview_tilt / len(brick_tilts)) % 3];
rear_y = device_size.x / 2 - foot_side_inset;

module ghost_device(t) {
    inset = (device_size.y - foot_spacing) / 2;
    %rotate([0, -t, 0]) translate([-inset, -device_size.x / 2, 4]) cube([device_size.y, device_size.x, device_size.z - 4]);
}

module pucks_assembled() {
    x = foot_spacing * cos(shown_tilt);
    for (y = [-rear_y, rear_y]) translate([x, y, 0]) puck(out_shown);
}

// Bricks sit on the desk: lift each one by half its height.
module bricks_assembled() {
    b = preview_tilt % len(brick_tilts);
    i = floor(preview_tilt / len(brick_tilts)) % 3;
    x = foot_spacing * cos(shown_tilt);
    for (y = [-rear_y, rear_y]) translate([x, y, rise(brick_tilts[b][i]) / 2])
        rotate(i == 0 ? [0, 90, 0] : i == 1 ? [90, 0, 0] : [0, 0, 0]) brick(brick_tilts[b]);
}

module print_layout() {
    if (design == "puck") {
        pitch = 2 * (r_out(0) + base_flange) + 5;
        for (i = [0, 1]) translate([i * pitch, 0, 0]) puck();
    } else {
        // two of each brick, one per rear foot
        biggest = [for (t = brick_tilts[len(brick_tilts) - 1]) rise(t)];
        for (b = [0:len(brick_tilts) - 1], copy = [0, 1])
            translate([copy * (biggest.z + 6), b * (biggest.y + 6), 0]) brick_flat(brick_tilts[b]);
    }
}

// ----------------------------------------------------------------- checks ---

if (design == "puck") {
    for (k = [0:N - 2]) {
        band = ring_h(k) - ceiling(k);
        if (band < TOP_BAND)
            echo(str("WARNING: ring ", k, " keeps only ", band, " mm above its slots; raise the first tilt, lower lug_height or seat_drop"));
    }
    echo(str("Puck: Ø", 2 * (r_out(0) + base_flange), " mm base, ", N, " rings; heights ",
        [for (h = H) round(h * 10) / 10], " mm for tilts ", tilts));
    echo(str("Ring lifts ", [for (k = [1:N - 1]) round(lift(k) * 10) / 10], " mm; overlap when pulled out ",
        [for (k = [1:N - 1]) round((ring_h(k - 1) - lift(k)) * 10) / 10], " mm"));
} else {
    for (b = brick_tilts) echo(str("Brick ", [for (t = b) round(rise(t) * 10) / 10], " mm gives tilts ", b));
}

// ------------------------------------------------------------------- main ---

if (view == "print") print_layout();
else if (view == "section") difference() {
    puck(design == "puck" ? out_shown : 0);
    box(-100, 100, -100, 0, -1, 200);
}
else {
    if (design == "puck") pucks_assembled(); else bricks_assembled();
    ghost_device(shown_tilt);
    %translate([-20, -device_size.x / 2 - 20, -1]) cube([foot_spacing + 80, device_size.x + 40, 1]);
}
