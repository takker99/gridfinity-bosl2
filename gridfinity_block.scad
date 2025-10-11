// LibFile: gridfinity_block.scad
//   A Gridfinity-compatible block/bin system for modular storage solutions.
//   This library provides modules for creating customizable Gridfinity blocks
//   with features like square holes, round holes, and stacking lips.
//   .
//   Rewritten to use BOSL2 library features including anchors, positioning,
//   and attachments for cleaner, more maintainable code.
//
// FileSummary: Gridfinity-compatible modular storage block system
// FileGroup: Storage Solutions
//
// Includes:
//   include <BOSL2/std.scad>

// Copyright (c) 2025 The Gridfinity Block Contributors
// Licensed under the Apache License, Version 2.0 (see LICENSE file)
// https://github.com/wromijn/openscad-gridfinity-block

include <BOSL2/std.scad>

// Section: Configuration

// Constant: GF_WALL_THICKNESS
// Description: Standard wall thickness for Gridfinity blocks
GF_WALL_THICKNESS = 1.3;

// Constant: GF_TOLERANCE
// Description: Manufacturing tolerance for Gridfinity block dimensions
GF_TOLERANCE = 0.5;

// Constant: GF_GRID_SIZE
// Description: Standard Gridfinity grid unit size in millimeters
GF_GRID_SIZE = 42;

// Constant: GF_HEIGHT_UNIT
// Description: Standard Gridfinity height unit in millimeters
GF_HEIGHT_UNIT = 7;

/* [Hidden] */
_EPSILON = 0.01;

// Section: Main Modules

// Module: gridfinity_block()
// Usage:
//   gridfinity_block(size, <stacking_lip=>, <anchor=>, <spin=>, <orient=>);
// Topics: Gridfinity, Storage, Organization
// Description:
//   Creates a Gridfinity-compatible storage block with configurable dimensions.
//   The block includes feet for grid compatibility and an optional stacking lip.
//   Children can be subtracted from the interior to create custom compartments.
//   .
//   ```
//   ┌─────────────────┐
//   │                 │  ← Optional stacking lip
//   │  ╔═══════════╗  │
//   │  ║           ║  │  ← Main body
//   │  ║  (holes)  ║  │
//   │  ╚═══════════╝  │
//   └──┬─┬─────┬─┬──┘
//      │▓│     │▓│      ← Gridfinity feet
//      └─┘     └─┘
//   ```
// Arguments:
//   size = Size as `[x_units, y_units, z_units]`. X and Y are in grid units (42mm each), Z is in height units (7mm each).
//   ---
//   stacking_lip = If true, adds a lip for stacking blocks. Default: false
//   anchor = Translate so anchor point is at origin (0,0,0). See BOSL2 anchor documentation. Default: `BOTTOM`
//   spin = Rotate this many degrees around the Z axis after anchor. See BOSL2 spin documentation. Default: `0`
//   orient = Vector to rotate top towards, after spin. See BOSL2 orient documentation. Default: `UP`
// Example(3D,VPD=300): Basic 2x1x3 Block
//   include <gridfinity_block.scad>
//   gridfinity_block([2, 1, 3]);
// Example(3D,VPD=300): With Stacking Lip
//   include <gridfinity_block.scad>
//   gridfinity_block([2, 1, 3], stacking_lip=true);
module gridfinity_block(size, stacking_lip = false, anchor = BOTTOM, spin = 0, orient = UP) {
  assert(is_list(size) && len(size) == 3, "size must be [x_units, y_units, z_units]");

  bin_dim = [
    GF_GRID_SIZE * size[0] - GF_TOLERANCE,
    GF_GRID_SIZE * size[1] - GF_TOLERANCE,
    GF_HEIGHT_UNIT * (size[2] - 1),
  ];

  foot_height = 4.75;
  floor_thickness = 0.95;
  wall_height = bin_dim.z + 2.25 - foot_height;

  total_height = wall_height + foot_height + floor_thickness;

  attachable(anchor, spin, orient, size=[bin_dim.x, bin_dim.y, total_height]) {
    down(total_height / 2)
      // Gridfinity feet at the bottom
      gridfinity_feet(slice(size, 0, 1), anchor=BOTTOM)
        position(TOP)
          // Main block body above feet
          cuboid([bin_dim.x, bin_dim.y, floor_thickness], anchor=BOTTOM, rounding=3.75, edges="Z")
            position(TOP)
              rect_tube(size=[bin_dim.x, bin_dim.y], wall=GF_WALL_THICKNESS, rounding=3.75, irounding=0.8, height=wall_height, anchor=BOTTOM)

              // Optional stacking lip (kept as before)
              if (stacking_lip) {
                position(TOP)
                  stacking_lip(slice(size, 0, 1), anchor=BOTTOM);
              }

    children();
  }
}

// Section: Internal Modules

// Module: gridfinity_feet()
// Usage: Internal
//   gridfinity_feet(x_units, y_units);
// Description:
//   Creates the standard Gridfinity foot pattern with magnet holes.
//   This is an internal module used by gridfinity_block().
//   .
//   ```
//   ┌─────┐     ┌─────┐
//   │ ● ● │     │ ● ● │  ← Magnet holes
//   │     │ ... │     │
//   │ ● ● │     │ ● ● │
//   └─────┘     └─────┘
//     Foot        Foot
//   ```
module gridfinity_feet(units, anchor = BOTTOM, spin = 0, orient = UP) {
  assert(is_list(units) && len(units) == 2, "units must be [x_units, y_units]");

  radius = [0.8, 1.6, 3.75];
  height = [0.8, 1.8, 2.15];
  size = [GF_GRID_SIZE - GF_TOLERANCE - 2 * (height[0] + height[2]), GF_GRID_SIZE - GF_TOLERANCE - 2 * height[2], GF_GRID_SIZE - GF_TOLERANCE];
  foot_height = sum(height);

  // Make the feet attachable so callers can anchor/rotate/orient them cleanly.
  attachable(anchor, spin, orient, size=[GF_GRID_SIZE * units.x - GF_TOLERANCE, GF_GRID_SIZE * units.y - GF_TOLERANCE, foot_height]) {
    grid_copies(n=units, spacing=GF_GRID_SIZE)
      down(foot_height / 2)
        diff("magnet") {
          prismoid(size[0], size[1], h=height[0], rounding1=radius[0], rounding2=radius[1], anchor=BOTTOM) {
            position(TOP)
              cuboid([size[1], size[1], height[1]], rounding=radius[1], edges="Z", anchor=BOTTOM)
                position(TOP)
                  prismoid(size[1], size[2], h=height[2], rounding1=radius[1], rounding2=radius[2], anchor=BOTTOM);
            // Magnet holes
            position(BOTTOM) tag("magnet") grid_copies(n=[2, 2], spacing=GF_GRID_SIZE - GF_TOLERANCE - (height[1] + height[0] + 4.8) * 2)
                  cyl(h=2 + _EPSILON, d=6, anchor=BOTTOM);
          }
        }
    children();
  }
}

// Module: stacking_lip()
// Usage: Internal
//   stacking_lip(size, <anchor=>, <spin=>, <orient=>);
// Description:
//   Creates the stacking lip feature for gridfinity blocks.
//   This allows blocks to securely stack on top of each other.
//   .
//   ```
//   ╔═══════════════╗
//   ║╔═════════════╗║  ← Lip profile
//   ║║             ║║     (inverted foot)
//   ║╚═════════════╝║
//   ╚═══════════════╝
//   ```
module stacking_lip(units, anchor = BOTTOM, spin = 0, orient = UP) {
  assert(is_list(units) && len(units) == 2, "units must be [x_units, y_units]");

  outer_radius = 3.75;
  radius = [0.8, 1.6, outer_radius];
  height = [0.7, 1.8, 1.9];
  size = [GF_GRID_SIZE * units.x - GF_TOLERANCE, GF_GRID_SIZE * units.y - GF_TOLERANCE];
  isize = [
    size - 2 * [height[0] + height[2], height[0] + height[2]],
    size - 2 * [height[2], height[2]],
  ];
  thicknesses = [height[0] + height[1], height[2]];
  sizes = [GF_GRID_SIZE - GF_TOLERANCE - height[0] - height[2], GF_GRID_SIZE - GF_TOLERANCE - height[2], GF_GRID_SIZE - GF_TOLERANCE];
  foot_height = sum(height);

  // Make the feet attachable so callers can anchor/rotate/orient them cleanly.
  attachable(anchor, spin, orient, size=[GF_GRID_SIZE * units.x - GF_TOLERANCE, GF_GRID_SIZE * units.y - GF_TOLERANCE, foot_height]) {
    down(foot_height / 2)
      rect_tube(size1=size, size2=size, isize1=isize[0], isize2=isize[1], h=height[0], rounding=outer_radius, irounding1=radius[0], irounding2=radius[1], anchor=BOTTOM)
        position(TOP)
          rect_tube(size=size, isize=isize[1], h=height[1], rounding=outer_radius, irounding=radius[1], anchor=BOTTOM)
            position(TOP)
              rect_tube(size1=size, size2=size, isize1=isize[1], isize2=[size.x - 0.95, size.y - 0.95], h=height[2], rounding=outer_radius, irounding1=radius[1], irounding2=radius[2], anchor=BOTTOM);
    children();
  }
}
