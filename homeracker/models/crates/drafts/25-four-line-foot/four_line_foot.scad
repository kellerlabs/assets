// Label plates C (three lines, as maintained) and D (four lines) for the slits of round 24 and the maintained crates.
name = "D";  // [C, D], before the include, since it sets constants of the label

include <../../lib/gridfinity_crate.scad>

show = "plate";  // [plate, front, clash]
lift = 0;

/* [Hidden] */
$fn = 64;

KL_CRATE_LABEL_LOOP_THICKNESS = name == "D" ? 1.6 : 1.2;
KL_CRATE_LABEL_LOOP_TURN_WIDTH = name == "D" ? 2.4 : 2;  // keeps the 0.8mm hollow in the turns

module plate() difference() {
  crate_label_plate(28.2, anchor = BACK + BOTTOM);
  translate([0, -KL_CRATE_LABEL_THICKNESS - 0.1, 15.5]) xrot(90) down(0.7) linear_extrude(1) text(name, size = 7, font = KL_FONT_HEADING, halign = "center", valign = "center");
}

wall_y = -(GRIDFINITY_BASE_UNIT + KL_GRIDFINITY_CRATE_CLEARANCE) / 2 - KL_CRATE_WALL_STRENGTH;
field = get_crate_label_fields(_gridfinity_crate_stations(2), 2 * GRIDFINITY_BASE_UNIT + KL_GRIDFINITY_CRATE_CLEARANCE - 2 * KL_CRATE_CORNER_RADIUS)[0][0];

module seated() translate([field, wall_y, KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH + KL_CRATE_LABEL_Z + lift]) plate();
module extension() gridfinity_crate_extension(2, 1, 6, anchor = BOTTOM);
module cut() render() intersection() {
  children();
  translate([field - 18, wall_y - 1.9, 0]) cube([36, 0.9, 45]);
}

if (show == "plate") xrot(90) plate();
if (show == "front") {
  color(HR_YELLOW) cut() extension();
  color(HR_CHARCOAL) cut() seated();
}
if (show == "clash") intersection() {
  extension();
  seated();
}
