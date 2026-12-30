// Label plate whose foot is one closed springy loop, like a lock pin. Its sides go straight down from the plate and form
// an arrow left and right, which clicks into recesses at the ends of the slit. The wave at the bottom lets them move in.
// Fits the strip of 19-springy-foot.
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

// [name, nub: how far it sticks out, thickness of the loop, chamfer at the lower front edge]
PLATES = [["A", 0.3, 0.84, 0.2], ["B", 0.4, 0.84, 0.2], ["C", 0.3, 1.2, 0.4]];
NECK = 7.8;                 // half width of the loop where it meets the plate
ROOF = 5.6;                 // of the hollow
ARROW_Z = 3.2;
BOTTOM = 8.2;               // half width of the loop at the bottom
WAVE = 3.2;                 // height
SMOOTHING = 0.3;            // of all corners
NUB_Z = [1.7, 3.1, 3.3];    // start of the lead-in, start and end of the flat part, only for the recess
RAMP = tan(55);             // of the recess
RECESS = 0.45;
RECESS_CLEARANCE = 0.1;     // above and below the largest nub
SLIT_THICKNESS = KL_CRATE_LABEL_THICKNESS + KL_CRATE_LABEL_SLIT_TOLERANCE;  // the same down to the bottom

pitch = 30;
height = 32;
SLOPE_Z = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;
HALF = KL_CRATE_LABEL_FOOT_WIDTH / 2;

// center line of the right half
function loop_path(tip, h) =
  let(_path = [[NECK - h, ROOF + 0.5], [NECK - h, ROOF - 0.4], [tip, ARROW_Z], [BOTTOM - h, h], [5.4, h], [2, h + WAVE], [0, h + WAVE]])
  round_corners(_path, method = "smooth", joint = [0, 0.4, 0.7, 1, 1, 0.9, 0], k = 0.6, closed = false);

// front view of the foot, z = 0 is its lower edge
module foot_2d(nub, thickness) {
  _h = thickness / 2;
  _tip = HALF + nub - _h;
  // rounding the arrow shortens it
  _half = loop_path(_tip + _tip - max(column(loop_path(_tip, _h), 0)), _h);
  offset(r = -SMOOTHING) offset(delta = SMOOTHING) offset(r = SMOOTHING) offset(delta = -SMOOTHING) {
    xflip_copy() stroke(concat(_half, [[-0.1, _h + WAVE]]), width = thickness, endcaps = "butt");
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
        linear_extrude(_t) foot_2d(PLATES[i][1], PLATES[i][2]);
        // leads the foot into the slit
        translate([0, 0, _t]) xrot(45) cuboid([100, sqrt(2) * PLATES[i][3], sqrt(2) * PLATES[i][3]]);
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
  _low = NUB_Z[0] + KL_TOLERANCE - RECESS_CLEARANCE;
  _high = NUB_Z[2] + KL_TOLERANCE + RECESS_CLEARANCE;
  up(SLOPE_Z + KL_CRATE_LABEL_SLIT_Z) {
    zrot(-90) xrot(90) linear_extrude(2 * _half, center = true)
      polygon([[_back, 0], [_front, 0], [_front, _lip_z], [_slope + _o, _lip_z], [_back, _top + _o]]);
    intersection() {
      up(_lip_z) multmatrix([[1, 0, 0, 0], [0, 1, 1, 0], [0, 0, 1, 0]]) linear_extrude(_top - _lip_z)
        translate([0, -_slope]) _crate_label_slit_opening(_half, _o);
      fwd(_back) cuboid([40, 20, 2 * _top], anchor = BACK);
    }
    // the ceiling is as steep as the ramp, prints without supports
    _crate_extrude_outwards(_back, _front) xflip_copy()
      polygon([[_half - 0.1, _low], [_half, _low], [_half + RECESS, _low + 0.8], [_half + RECESS, _high], [_half, _high + RECESS * RAMP], [_half - 0.1, _high + RECESS * RAMP]]);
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
