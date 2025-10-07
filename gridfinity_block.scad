// LibFile: gridfinity_block.scad
//   A Gridfinity-compatible block/bin system for modular storage solutions.
//   This library provides modules for creating customizable Gridfinity blocks
//   with features like square holes, round holes, and stacking lips.
//   .
//   Rewritten to use {{BOSL2}} library features including anchors, positioning,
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
//   anchor = Translate so anchor point is at origin (0,0,0). See {{anchor}}. Default: `BOTTOM`
//   spin = Rotate this many degrees around the Z axis after anchor. See {{spin}}. Default: `0`
//   orient = Vector to rotate top towards, after spin. See {{orient}}. Default: `UP`
// Example(3D,VPD=300): Basic 2x1x3 Block
//   gridfinity_block([2, 1, 3]);
// Example(3D,VPD=300): With Stacking Lip
//   gridfinity_block([2, 1, 3], stacking_lip=true);
// Example(3D,VPD=300): With Custom Holes
//   gridfinity_block([3, 2, 6]) {
//       gb_square_hole([0, 0], [30, 20], 10);
//       gb_round_hole([60, 30], 15, 15);
//   }
module gridfinity_block(size, stacking_lip=false, anchor=BOTTOM, spin=0, orient=UP) {
    assert(is_list(size) && len(size) == 3, "size must be [x_units, y_units, z_units]");

    bin_dim = [
        GF_GRID_SIZE * size[0] - GF_TOLERANCE,
        GF_GRID_SIZE * size[1] - GF_TOLERANCE,
        GF_HEIGHT_UNIT * size[2]
    ];

    foot_height = 4.75;
    floor_thickness = 1;

    attachable(anchor, spin, orient, size=bin_dim) {
        diff() {
            union() {
                // Gridfinity feet
                _gridfinity_feet(size[0], size[1])
                    position(TOP)
                    // Main block body
                    cuboid(bin_dim, rounding=3.75, edges="Z", anchor=BOTTOM) {
                        // Optional stacking lip
                        if (stacking_lip) {
                            position(TOP)
                            _stacking_lip([bin_dim.x, bin_dim.y], anchor=BOTTOM);
                        }
                    }
            }

            // Interior cavity
            tag("remove")
            position(TOP)
            down(floor_thickness)
            cuboid(
                [bin_dim.x - 2*GF_WALL_THICKNESS,
                 bin_dim.y - 2*GF_WALL_THICKNESS,
                 bin_dim.z - floor_thickness + _EPSILON],
                anchor=TOP
            ) {
                // Pass special variables to children
                $inner_width = bin_dim.x - 2*GF_WALL_THICKNESS;
                $inner_length = bin_dim.y - 2*GF_WALL_THICKNESS;
                $inner_height = bin_dim.z - floor_thickness;

                // Apply children as additional subtractions
                children();
            }
        }
        children();
    }
}


// Module: gb_square_hole()
// Usage:
//   gb_square_hole(pos, size, depth, <radius=>, <center=>, <anchor=>, <spin=>, <orient=>);
// Topics: Gridfinity, Storage, Holes
// Description:
//   Creates a rectangular hole at the specified position within a gridfinity_block.
//   Must be used as a child of {{gridfinity_block()}}.
//   Children are subtracted from the hole's interior.
//   .
//   ```
//   ╔════════════╗
//   ║ ┌────────┐ ║  ← Square hole with
//   ║ │        │ ║     rounded corners
//   ║ │(child) │ ║
//   ║ └────────┘ ║
//   ╚════════════╝
//   ```
// Arguments:
//   pos = Position `[x, y]` relative to block interior corner (or center if center=true)
//   size = Hole size as `[width, length]`
//   depth = How deep to make the hole
//   ---
//   radius = Corner radius for rounded square. Default: 0.8
//   center = If true, pos is relative to hole center. Default: false
//   anchor = Translate so anchor point is at origin. Default: `TOP`
//   spin = Rotate this many degrees around Z axis. Default: `0`
//   orient = Vector to rotate top towards. Default: `UP`
// Example(3D,VPD=250): Simple Square Hole
//   gridfinity_block([2, 1, 3]) {
//       gb_square_hole([0, 0], [30, 20], 10);
//   }
// Example(3D,VPD=250): Centered Square Hole
//   gridfinity_block([2, 1, 3]) {
//       gb_square_hole([$inner_width/2, $inner_length/2], [40, 30], 15, center=true);
//   }
// Example(3D,VPD=250): With Interior Features
//   gridfinity_block([2, 2, 4]) {
//       gb_square_hole([0, 0], [50, 50], 20) {
//           position(CENTER)
//           cyl(h=$inner_height, d=15);
//       }
//   }
module gb_square_hole(pos, size, depth, radius=0.8, center=false, anchor=TOP, spin=0, orient=UP) {
    assert(is_list(pos) && len(pos) == 2, "pos must be [x, y]");
    assert(is_list(size) && len(size) == 2, "size must be [width, length]");
    assert(is_num(depth) && depth > 0, "depth must be positive number");

    offset = center ? [pos.x - size.x/2, pos.y - size.y/2] : pos;

    attachable(anchor, spin, orient, size=[size.x, size.y, depth]) {
        diff() {
            move([offset.x + size.x/2, offset.y + size.y/2, -depth/2])
            cuboid([size.x, size.y, depth + _EPSILON], rounding=radius, edges="Z");

            tag("remove")
            move([offset.x + size.x/2, offset.y + size.y/2, -depth/2]) {
                $inner_width = size.x;
                $inner_length = size.y;
                $inner_height = depth;
                children();
            }
        }
        children();
    }
}


// Module: gb_round_hole()
// Usage:
//   gb_round_hole(pos, diameter, depth, <anchor=>, <spin=>, <orient=>);
// Topics: Gridfinity, Storage, Holes
// Description:
//   Creates a cylindrical hole at the specified position within a gridfinity_block.
//   Must be used as a child of {{gridfinity_block()}}.
//   Children are subtracted from the hole's interior.
//   .
//   ```
//   ╔════════════╗
//   ║    ╭──╮    ║  ← Round hole
//   ║    │  │    ║
//   ║    │()│    ║  ← Optional child
//   ║    ╰──╯    ║
//   ╚════════════╝
//   ```
// Arguments:
//   pos = Position `[x, y]` relative to block interior corner
//   diameter = Hole diameter
//   depth = How deep to make the hole
//   ---
//   anchor = Translate so anchor point is at origin. Default: `TOP`
//   spin = Rotate this many degrees around Z axis. Default: `0`
//   orient = Vector to rotate top towards. Default: `UP`
// Example(3D,VPD=250): Simple Round Hole
//   gridfinity_block([2, 1, 3]) {
//       gb_round_hole([40, 20], 25, 15);
//   }
// Example(3D,VPD=250): With Interior Cylinder
//   gridfinity_block([2, 2, 4]) {
//       gb_round_hole([40, 40], 30, 20) {
//           position(CENTER)
//           cyl(h=$inner_height, d=10);
//       }
//   }
module gb_round_hole(pos, diameter, depth, anchor=TOP, spin=0, orient=UP) {
    assert(is_list(pos) && len(pos) == 2, "pos must be [x, y]");
    assert(is_num(diameter) && diameter > 0, "diameter must be positive");
    assert(is_num(depth) && depth > 0, "depth must be positive");

    attachable(anchor, spin, orient, size=[diameter, diameter, depth], cp=[pos.x, pos.y, -depth/2]) {
        diff() {
            move([pos.x, pos.y, -depth/2])
            cyl(h=depth + _EPSILON, d=diameter);

            tag("remove")
            move([pos.x, pos.y, -depth/2]) {
                $inner_width = diameter;
                $inner_length = diameter;
                $inner_height = depth;
                children();
            }
        }
        children();
    }
}


// Section: Internal Modules

// Module: _gridfinity_feet()
// Usage: Internal
//   _gridfinity_feet(x_units, y_units);
// Description:
//   Creates the standard Gridfinity foot pattern with magnet holes.
//   This is an internal module used by {{gridfinity_block()}}.
//   .
//   ```
//   ┌─────┐     ┌─────┐
//   │ ● ● │     │ ● ● │  ← Magnet holes
//   │     │ ... │     │
//   │ ● ● │     │ ● ● │
//   └─────┘     └─────┘
//     Foot        Foot
//   ```
module _gridfinity_feet(x_units, y_units) {
    // Foot profile layers [width, length, height, radius]
    layers = [
        [35.6, 35.6, 0, 0.8],
        [37.2, 37.2, 0.8, 1.6],
        [37.2, 37.2, 2.6, 1.6],
        [41.5, 41.5, 4.75, 3.75]
    ];

    foot_height = layers[len(layers)-1][2];

    attachable(anchor=BOTTOM, spin=0, orient=UP,
               size=[GF_GRID_SIZE*x_units, GF_GRID_SIZE*y_units, foot_height]) {
        diff() {
            for (gx = [0:x_units-1], gy = [0:y_units-1]) {
                move([
                    GF_GRID_SIZE * (gx - (x_units-1)/2),
                    GF_GRID_SIZE * (gy - (y_units-1)/2),
                    0
                ])
                _single_foot(layers);
            }

            // Magnet holes
            tag("remove")
            for (gx = [0:x_units-1], gy = [0:y_units-1]) {
                for (mx = [-1, 1], my = [-1, 1]) {
                    move([
                        GF_GRID_SIZE * (gx - (x_units-1)/2) + 13*mx,
                        GF_GRID_SIZE * (gy - (y_units-1)/2) + 13*my,
                        1
                    ])
                    cyl(h=2 + _EPSILON, d=6, anchor=CENTER);
                }
            }
        }
        children();
    }
}

// Module: _single_foot()
// Usage: Internal
//   _single_foot(layers);
// Description: Creates a single Gridfinity foot with tapered profile
module _single_foot(layers) {
    for (i = [0:2:len(layers)-2]) {
        layer = layers[i];
        next = layers[i+1];

        up(layer[2]) {
            if (layer[0] == next[0] && layer[1] == next[1] && layer[3] == next[3]) {
                cuboid([layer[0], layer[1], next[2] - layer[2]],
                       rounding=layer[3], edges="Z", anchor=BOTTOM);
            } else {
                hull() {
                    cuboid([layer[0], layer[1], _EPSILON],
                           rounding=layer[3], edges="Z", anchor=BOTTOM);
                    up(next[2] - layer[2])
                    cuboid([next[0], next[1], _EPSILON],
                           rounding=next[3], edges="Z", anchor=BOTTOM);
                }
            }
        }
    }
}

// Module: _stacking_lip()
// Usage: Internal
//   _stacking_lip(size);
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
module _stacking_lip(size) {
    lip_layers = [
        [size[0] - 2.6, size[1] - 2.6, -_EPSILON, 0.8],
        [size[0] - 1.9, size[1] - 1.9, 0.7, 1.6],
        [size[0] - 1.9, size[1] - 1.9, 2.5, 1.6],
        [size[0], size[1], 4.4, 3.75]
    ];

    diff() {
        cuboid([size[0], size[1], 4.4], rounding=3.75, edges="Z", anchor=BOTTOM);

        tag("remove")
        for (i = [0:2:len(lip_layers)-2]) {
            layer = lip_layers[i];
            next = lip_layers[i+1];

            up(layer[2]) {
                if (layer[0] == next[0] && layer[1] == next[1] && layer[3] == next[3]) {
                    cuboid([layer[0], layer[1], next[2] - layer[2]],
                           rounding=layer[3], edges="Z", anchor=BOTTOM);
                } else {
                    hull() {
                        cuboid([layer[0], layer[1], _EPSILON],
                               rounding=layer[3], edges="Z", anchor=BOTTOM);
                        up(next[2] - layer[2])
                        cuboid([next[0], next[1], _EPSILON],
                               rounding=next[3], edges="Z", anchor=BOTTOM);
                    }
                }
            }
        }
    }
}


// Section: Examples

// Example(3D,VPD=400): Complete Feature Demonstration
//   gridfinity_block([3, 2, 6], stacking_lip=true) {
//       gb_square_hole([0, 0], [30, 20], 10);
//       gb_square_hole([31, 0], [30, 20], 20);
//       gb_round_hole([72, 70], 12, 10);
//       gb_round_hole([92, 70], 15, 15);
//   }

// Example(3D,VPD=350,Spin): Organizer with Multiple Compartments
//   gridfinity_block([3, 2, 5]) {
//       for (x = [0:2]) {
//           gb_square_hole([x*35, 0], [30, 25], 15);
//           gb_round_hole([x*35 + 15, 45], 20, 20);
//       }
//   }