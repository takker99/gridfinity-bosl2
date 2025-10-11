include <gridfinity_block.scad>
include <BOSL2/std.scad>

// Test sample 1
render()
  // left_half()
  gridfinity_block([1, 1, 3], stacking_lip=true);
// gridfinity_feet(2,2)
//   show_anchors();
