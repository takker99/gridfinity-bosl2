include <gridfinity_block.scad>
include <BOSL2/std.scad>

$fa = 4;
$fs = 0.25;

// Test sample 1
render()
  // left_half()
  gridfinity_block([1, 1, 4], stacking_lip=true, wall_thickness=1) attach_part("inside") show_anchors();
// gridfinity_feet(2,2)
//   show_anchors();
