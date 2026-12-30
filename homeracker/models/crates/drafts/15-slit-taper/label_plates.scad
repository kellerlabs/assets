// Four label plates with different feet, to find out what jams in the slits. Print them face down, as they lie.
include <../../lib/crates.scad>

/* [Hidden] */
$fn = 64;
show = "print";  // [print, clash, foot]
clash_plate = 0;
slit_end = 2.1;

// [name, foot width, bevel along the back edges, foot thinner by]
// all of them: 1mm chamfer at the lower front edge, 2.5mm rounded corners
PLATES = [["A", 17, 0, 0], ["B", 16.6, 0.4, 0], ["C", 17, 0, 0.2], ["D", 16.6, 0.4, 0.2]];
LEAD_IN = 1;
ROUNDING = 2.5;

// front view, y is the height, z the distance from the plate's back
module foot(width, bevel, thinner) {
  kl_rounded_stack([
    for (level = [[thinner, bevel, bevel], if (bevel > 0) [thinner + bevel, 0, 0], [2 - LEAD_IN, 0, 0], [2, 0.4, LEAD_IN]])
    kl_rounded_level([-width / 2 + level[1], level[2]], [width / 2 - level[1], KL_CRATE_LABEL_HEIGHT - 2], level[0], ROUNDING - level[1])
  ]);
}

module plate(i) {
  _shoulder = KL_CRATE_LABEL_SLOPE - KL_CRATE_LABEL_THICKNESS;
  _chamfer = KL_CRATE_LABEL_CHAMFER;
  _t = KL_CRATE_LABEL_THICKNESS;
  difference() {
    union() {
      _crate_label_stack(28.2, [[0, 0, KL_CRATE_LABEL_SLOPE], [_t - _chamfer, 0, _shoulder + _chamfer], [_t, _chamfer, _shoulder + _chamfer]], KL_CRATE_LABEL_ROUNDING);
      foot(PLATES[i][1], PLATES[i][2], PLATES[i][3]);
    }
    translate([0, 15.5, _t - 0.6]) linear_extrude(1) text(PLATES[i][0], size = 9, font = KL_FONT_HEADING, halign = "center", valign = "center");
  }
}

if (show == "print") for (i = [0:3]) translate([(i % 2 - 0.5) * 33, floor(i / 2) * 29 - 26, 2]) mirror([0, 0, 1]) mirror([1, 0, 0]) color(HR_CHARCOAL) plate(i);
if (show == "foot") for (i = [0:3]) right(33 * i) xrot(90) color(HR_YELLOW) plate(i);
if (show == "clash") intersection() {
  translate([0, -KL_CRATE_WALL_STRENGTH, 0]) xrot(90) plate(clash_plate);
  // slit of the test strip, seen from the plate's lower edge
  difference() {
    translate([-20, -10, -3]) cube([40, 10, 7 - KL_TOLERANCE]);
    down(KL_TOLERANCE) zrot(-90) xrot(90) linear_extrude(17.3, center = true)
      polygon([[KL_CRATE_WALL_STRENGTH - 0.01, 0], [KL_CRATE_WALL_STRENGTH + slit_end, 0], [KL_CRATE_WALL_STRENGTH + 2.3, 2], [KL_CRATE_WALL_STRENGTH + 2.3, 20], [KL_CRATE_WALL_STRENGTH - 0.01, 20]]);
  }
}
