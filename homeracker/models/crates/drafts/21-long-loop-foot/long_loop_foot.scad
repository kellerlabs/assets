// Label plate whose foot is one closed springy loop, like a lock pin. Its sides bulge out along their whole length, and so
// do the ends of the slit, up to a short straight part below the slit's edge. The tall round wave lets the sides move in.
include <../../lib/crates.scad>

/* [View] */
show = "plates";  // [plates, strip, front, assembled, clash]

/* [Clash] */
plate_i = 1;
lift = 0;
side = 0;

/* [Hidden] */
$fn = 64;

KL_CRATE_LABEL_SLIT_DEPTH = 5;
KL_CRATE_LABEL_HEIGHT = 24.9;
TOP_CHAMFER = 1;  // at the back, lets the plate come out below the upper rim of a 6 unit extension

// [name, half width at the widest point], the slit's edges are at 8.65
PLATES = [["A", 8.75], ["B", 8.8], ["C", 8.85]];
THICKNESS = 1.2;            // of the loop, three lines
NECK = 8.2;                 // half width of the loop where it meets the plate
ROOF = 5.6;                 // of the hollow
WIDEST_Z = 2.4;
BOTTOM = 8.3;               // half width of the loop at the bottom
WAVE = 3.4;                 // height
WAVE_WIDTH = 6;             // half
SMOOTHING = 0.3;            // of all corners

SLIT_WIDEST = 8.9;          // half
SLIT_STRAIGHT = 0.6;        // height below the slit's edge, three layers
SLIT_THICKNESS = KL_CRATE_LABEL_THICKNESS + KL_CRATE_LABEL_SLIT_TOLERANCE;  // the same down to the bottom

pitch = 30;
height = 32;
SLOPE_Z = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;
HALF = KL_CRATE_LABEL_FOOT_WIDTH / 2;

// half of a wave from two arcs that meet halfway, from the bottom to the middle
function wave_path(width, height, z, n = 24) =
  let(_r = (width ^ 2 + height ^ 2) / (4 * height), _a = asin(width / 2 / _r))
  [
    for (i = [1:n]) let(_b = _a * i / n) [width - _r * sin(_b), z + _r * (1 - cos(_b))],
    for (i = [n - 1:-1:0]) let(_b = _a * i / n) [_r * sin(_b), z + height - _r * (1 - cos(_b))]
  ];

// front view of the foot, z = 0 is its lower edge
module foot_2d(widest) {
  _h = THICKNESS / 2;
  _side = function(tip) round_corners([[NECK - _h, ROOF + 1], [NECK - _h, KL_CRATE_LABEL_SLIT_DEPTH - SLIT_STRAIGHT - KL_TOLERANCE], [tip, WIDEST_Z], [BOTTOM - _h, _h], [WAVE_WIDTH, _h]],
    method = "smooth", joint = [0, 0.6, 0.8, 0.9, 0], k = 0.6, closed = false);
  _tip = widest - _h;
  // rounding the bulge makes it narrower
  _half = concat(_side(2 * _tip - max(column(_side(_tip), 0))), wave_path(WAVE_WIDTH, WAVE, _h), [[-0.1, _h + WAVE]]);
  _normals = path_normals(_half);
  offset(r = -SMOOTHING) offset(delta = SMOOTHING) offset(r = SMOOTHING) offset(delta = -SMOOTHING) {
    xflip_copy() polygon(concat(_half + _h * _normals, reverse(_half - _h * _normals)));
    translate([0, ROOF]) rect([2 * NECK, 3.4], anchor = FRONT);
  }
}

// lies on its back, y is the height
module plate(i) {
  _name = PLATES[i][0];
  _t = KL_CRATE_LABEL_THICKNESS;
  _shoulder = KL_CRATE_LABEL_SLOPE - _t;
  _chamfer = KL_CRATE_LABEL_CHAMFER;
  difference() {
    union() {
      _crate_label_stack(28.2, [[0, 0, KL_CRATE_LABEL_SLOPE], [_t - _chamfer, 0, _shoulder + _chamfer], [_t, _chamfer, _shoulder + _chamfer]], KL_CRATE_LABEL_ROUNDING);
      // no bevel all around at the print bed, together with the slicer's elephant foot compensation it erases the loop's first layer
      difference() {
        linear_extrude(_t) foot_2d(PLATES[i][1]);
        // leads the foot into the slit
        translate([0, 0, _t]) xrot(45) cuboid([100, sqrt(2) * _chamfer, sqrt(2) * _chamfer]);
      }
    }
    translate([0, KL_CRATE_LABEL_HEIGHT, 0]) xrot(45) cuboid([100, sqrt(2) * TOP_CHAMFER, sqrt(2) * TOP_CHAMFER]);
    translate([0, 15.5, _t - 0.6]) linear_extrude(1) text(_name, size = 7, font = KL_FONT_HEADING, halign = "center", valign = "center");
  }
}

module slit() {
  _back = KL_CRATE_WALL_STRENGTH - HR_EPSILON;
  _front = KL_CRATE_WALL_STRENGTH + SLIT_THICKNESS;
  _lip_z = KL_CRATE_LABEL_SLIT_DEPTH;
  _slope = _front + KL_CRATE_LABEL_SLIT_LEDGE;
  _top = _lip_z + _slope - _back;
  _o = 0.2;
  _half = KL_CRATE_LABEL_SLIT_WIDTH / 2;
  up(SLOPE_Z + KL_CRATE_LABEL_SLIT_Z) {
    zrot(-90) xrot(90) linear_extrude(2 * _half, center = true)
      polygon([[_back, 0], [_front, 0], [_front, _lip_z], [_slope + _o, _lip_z], [_back, _top + _o]]);
    intersection() {
      up(_lip_z) multmatrix([[1, 0, 0, 0], [0, 1, 1, 0], [0, 0, 1, 0]]) linear_extrude(_top - _lip_z)
        translate([0, -_slope]) _crate_label_slit_opening(_half, _o);
      fwd(_back) cuboid([40, 20, 2 * _top], anchor = BACK);
    }
    _crate_extrude_outwards(_back, _front) xflip_copy()
      polygon([[0, 0], [_half - 0.05, 0], [SLIT_WIDEST, WIDEST_Z + KL_TOLERANCE], [_half, _lip_z - SLIT_STRAIGHT], [_half, _lip_z], [0, _lip_z]]);
  }
}

module strip() difference() {
  zrot(-90) xrot(90) linear_extrude(3 * pitch, center = true)
    polygon([[0, 0], [7.2, 0], [10, 2.8], [10, SLOPE_Z], [KL_CRATE_WALL_STRENGTH, SLOPE_Z + 10 - KL_CRATE_WALL_STRENGTH], [KL_CRATE_WALL_STRENGTH, height], [0, height]]);
  xcopies(10, n = 8) cuboid([2, 40, 2]);
  xcopies(pitch, n = 3) slit();
}

module standing_plate(i) translate([side, -KL_CRATE_WALL_STRENGTH, SLOPE_Z + KL_CRATE_LABEL_Z + lift]) xrot(90) plate(i);

if (show == "plates") for (i = [0:2]) right((i - 1) * 32) translate([0, -12, KL_CRATE_LABEL_THICKNESS]) yrot(180) color(HR_CHARCOAL) plate(i);
if (show == "strip") color(HR_YELLOW) strip();
if (show == "front") {
  // cut through the middle of the plate
  color(HR_CHARCOAL) render() intersection() { standing_plate(plate_i); fwd(KL_CRATE_WALL_STRENGTH + 1) cuboid([100, 0.9, 100], anchor = FRONT); }
  color(HR_YELLOW) render() intersection() { strip(); fwd(KL_CRATE_WALL_STRENGTH + 1) cuboid([29, 0.9, 100], anchor = FRONT); }
}
if (show == "assembled") { color(HR_YELLOW) render() strip(); color(HR_CHARCOAL) render() standing_plate(plate_i); }
if (show == "clash") intersection() { strip(); standing_plate(plate_i); }
