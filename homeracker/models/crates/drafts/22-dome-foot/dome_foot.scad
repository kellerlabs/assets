// Label plate whose foot is one closed springy loop, like a lock pin. Its sides lean out from a narrow neck, round u-turns
// lead into a wide dome that rises when the sides move in. The slit bulges from its edge down, each plate has its own slit.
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

// [name, squeeze: how far each side moves in to pass the slit's edge]
PLATES = [["A", 0.15], ["B", 0.25], ["C", 0.35]];
GAP = 0.05;                 // between the loop and the slit's ends at rest
THICKNESS = 1.2;            // of the loop, three lines
NECK = 7.5;                 // half width of the loop where it meets the plate
ROOF = 5.6;                 // of the hollow
WIDEST_Z = 2.5;
TURN = [5.8, 7.8];          // center line of the u-turn, inner and outer end
TURN_Z = 1.4;
DOME_TOP = 4.4;             // leaves room to rise
SMOOTHING = 0.3;            // of all corners
SLIT_THICKNESS = KL_CRATE_LABEL_THICKNESS + KL_CRATE_LABEL_SLIT_TOLERANCE;  // the same down to the bottom

pitch = 30;
height = 32;
SLOPE_Z = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;
HALF = KL_CRATE_LABEL_FOOT_WIDTH / 2;

// front view of the foot, z = 0 is its lower edge
module foot_2d(squeeze) {
  _h = THICKNESS / 2;
  _tip = KL_CRATE_LABEL_SLIT_WIDTH / 2 + squeeze - _h;
  _turn = [for (a = [30:10:180]) [mean(TURN) + (TURN[1] - TURN[0]) / 2 * cos(a), TURN_Z - (TURN_Z - _h) * sin(a)]];
  _side = function(tip) round_corners([[NECK - _h, ROOF], [tip, WIDEST_Z], _turn[0]], method = "smooth", joint = [0, 0.6, 0], k = 0.6, closed = false);
  _dome = [for (a = [5:5:90]) [TURN[0] * cos(a), TURN_Z + (DOME_TOP - _h - TURN_Z) * sin(a)]];
  // rounding the widest point makes it narrower
  _half = concat(_side(2 * _tip - max(column(_side(_tip), 0))), select(_turn, 1, -1), _dome, [[-0.5, DOME_TOP - _h]]);
  offset(r = -SMOOTHING) offset(delta = SMOOTHING) offset(r = SMOOTHING) offset(delta = -SMOOTHING) {
    xflip_copy() for (p = pair(_half)) hull() for (q = p) translate(q) circle(_h);
    translate([0, ROOF - 0.2]) rect([2 * NECK, 3.6], anchor = FRONT);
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

module slit(squeeze) {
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
      polygon([[0, 0], [_half - 0.05, 0], [_half + squeeze + GAP, WIDEST_Z + KL_TOLERANCE], [_half, _lip_z], [0, _lip_z]]);
  }
}

module strip() difference() {
  zrot(-90) xrot(90) linear_extrude(3 * pitch, center = true)
    polygon([[0, 0], [7.2, 0], [10, 2.8], [10, SLOPE_Z], [KL_CRATE_WALL_STRENGTH, SLOPE_Z + 10 - KL_CRATE_WALL_STRENGTH], [KL_CRATE_WALL_STRENGTH, height], [0, height]]);
  xcopies(10, n = 8) cuboid([2, 40, 2]);
  for (i = [0:2]) right((i - 1) * pitch) {
    slit(PLATES[i][1]);
    translate([0, 0.4, 24]) xrot(90) xflip() linear_extrude(1) text(PLATES[i][0], size = 7, font = KL_FONT_HEADING, halign = "center", valign = "center");
  }
}

module standing_plate(i, at_own_slit = true) translate([(at_own_slit ? (i - 1) * pitch : 0) + side, -KL_CRATE_WALL_STRENGTH, SLOPE_Z + KL_CRATE_LABEL_Z + lift]) xrot(90) plate(i);

if (show == "plates") for (i = [0:2]) right((i - 1) * 32) translate([0, -12, KL_CRATE_LABEL_THICKNESS]) yrot(180) color(HR_CHARCOAL) plate(i);
if (show == "strip") color(HR_YELLOW) strip();
if (show == "front") {
  // cut through the middle of the plate
  color(HR_CHARCOAL) render() intersection() { standing_plate(plate_i); fwd(KL_CRATE_WALL_STRENGTH + 1) cuboid([100, 0.9, 100], anchor = FRONT); }
  color(HR_YELLOW) render() intersection() { strip(); fwd(KL_CRATE_WALL_STRENGTH + 1) cuboid([29, 0.9, 100], anchor = FRONT); }
}
if (show == "assembled") { color(HR_YELLOW) render() strip(); color(HR_CHARCOAL) render() standing_plate(plate_i); }
if (show == "clash") intersection() { strip(); standing_plate(plate_i); }
