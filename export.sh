#!/bin/sh
# Export one STL per material, for a multi-material slicer (OrcaSlicer, PrusaSlicer, Bambu Studio).
#   ./export.sh                          PLA + PETG + TPU grip pads: flatjack_mat1/2/3.stl
#   ./export.sh -D snap_catches=true     extra options, as in the Customizer
#   NAME=hinge_test ./export.sh -D 'view="hinge_test"'   the hinge test coupon
# Every file shares the same origin: load them together as one object with several parts.
set -e
cd "$(dirname "$0")"
name=${NAME:-flatjack}
for m in 1 2 3; do
  out="${name}_mat$m.stl"
  # later -D options override earlier ones
  if openscad -q -D two_rigid_materials=true -D grip_pads=true "$@" -D "export_material=$m" -o "$out" flatjack.scad &&
    [ -s "$out" ]; then
    echo "$out"
  else
    rm -f "$out"
    echo "material $m: nothing to export" >&2
  fi
done
