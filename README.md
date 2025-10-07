# gridfinity-bosl2

This repository provides Gridfinity-compatible storage block modules for OpenSCAD, refactored to leverage the BOSL2 library (anchors, position/tag utilities, and BOSL primitives). Use these modules to generate Gridfinity bins and accessories with clearer documentation and easier composition.

## License

This project is a fork of [wromijn/openscad-gridfinity-block](https://github.com/wromijn/openscad-gridfinity-block)
and is licensed under the Apache License 2.0.

### Changes in this fork:
- Refactored to use BOSL2 library features (anchors, positioning, attachments)
- Added comprehensive BOSL2-style documentation comments
- Improved code structure and maintainability

See LICENSE file for full license text.
---
# Gridfinity Block


## What is it?
An OpenSCAD model to create custom storage bins for the Gridfinity system. This library defines a solid block that can be customized using built-in subtraction functions to carve out specific shapes, holes, or compartments. And there are magnet holes too!

<p align="center">
<img src="https://github.com/user-attachments/assets/aae9cd4e-d49b-428c-865d-8bc6d732be17" alt="gridfinity-block visual" height="200">
</p>

## Quickstart
This creates a block that's 1x1 units and 4U high, with the [0,0,0] point being the center of the top surface. The nested sphere is subtracted from the block.

```openscad
use <openscad-gridfinity-block/gridfinity_block.scad>

$fn=128;

gridfinity_block([ 1, 1, 4 ], stacking_lip = true, center=true) {
    sphere(r=15);
};
```

## Examples and documentation
Please see the [Project wiki](https://github.com/wromijn/openscad-gridfinity-block/wiki)

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

*Note: The Gridfinity system was originally conceptualized by Zack Freedman. See [https://gridfinity.xyz/](https://gridfinity.xyz/) for more information about Gridfinity.*
