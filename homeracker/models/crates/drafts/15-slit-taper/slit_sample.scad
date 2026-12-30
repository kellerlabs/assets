// Test strip: three label slits with a different tight end each, cut like in a crate's bottom rim
include <../../lib/crates.scad>
/* [Hidden] */
$fn = 64;
show = "strip";  // strip, clash, assembled
clash_i = 0;
KL_CRATE_LABEL_SLIT_WIDTH = KL_CRATE_LABEL_FOOT_WIDTH + 0.3;
KL_CRATE_LABEL_SLIT_FRONT = KL_CRATE_WALL_STRENGTH + KL_CRATE_LABEL_THICKNESS + 0.3;
ends = [2.1, 2.0, 1.9];  // slit thickness at its bottom
cuts = false;  // gaps in the lowest millimeter, so the strip warps less
pitch = 30;
height = 32;
SLOPE_Z = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;

module slit(end) {
  _back = KL_CRATE_WALL_STRENGTH - HR_EPSILON;
  _front = KL_CRATE_LABEL_SLIT_FRONT;
  _lip_z = KL_CRATE_LABEL_SLIT_DEPTH;
  _slope = _front + KL_CRATE_LABEL_SLIT_LEDGE;
  _top = _lip_z + _slope - _back;
  _o = 0.2;
  up(SLOPE_Z + KL_CRATE_LABEL_SLIT_Z) {
    zrot(-90) xrot(90) linear_extrude(KL_CRATE_LABEL_SLIT_WIDTH, center = true)
      polygon([[_back, 0], [KL_CRATE_WALL_STRENGTH + end, 0], [_front, 2], [_front, _lip_z], [_slope + _o, _lip_z], [_back, _top + _o]]);
    intersection() {
      up(_lip_z) multmatrix([[1, 0, 0, 0], [0, 1, 1, 0], [0, 0, 1, 0]]) linear_extrude(_top - _lip_z)
        translate([0, -_slope]) _crate_label_slit_opening(KL_CRATE_LABEL_SLIT_WIDTH / 2, _o);
      fwd(_back) cuboid([40, 20, 2 * _top], anchor = BACK);
    }
  }
}
module strip() difference() {
  zrot(-90) xrot(90) linear_extrude(3 * pitch, center = true)
    polygon([[0, 0], [7.2, 0], [10, 2.8], [10, SLOPE_Z], [KL_CRATE_WALL_STRENGTH, SLOPE_Z + 10 - KL_CRATE_WALL_STRENGTH], [KL_CRATE_WALL_STRENGTH, height], [0, height]]);
  if (cuts) xcopies(10, n = 8) cuboid([2, 40, 2], anchor = CENTER);  // 1mm above the print bed
  for (i = [0:2]) right((i - 1) * pitch) {
    slit(ends[i]);
    translate([0, -0.4, 20]) xrot(-90) zrot(180) linear_extrude(1) text(str_format(ends[i]), size = 7, font = KL_FONT_HEADING, halign = "center", valign = "center");
  }
}
function str_format(v) = format_fixed(v, 1);
module plate(i) right((i - 1) * pitch) translate([0, -KL_CRATE_WALL_STRENGTH, SLOPE_Z + KL_CRATE_LABEL_Z])
  crate_label_plate(28.2, anchor = BACK + BOTTOM);
if (show == "strip") color(HR_YELLOW) strip();
if (show == "clash") intersection() { strip(); plate(clash_i); }
if (show == "assembled") { color(HR_YELLOW) render() strip(); plate(1); }
if (show == "section") { color(HR_YELLOW) render() intersection() { strip(); cuboid([60, 100, 100], anchor = LEFT); } plate(1); }
