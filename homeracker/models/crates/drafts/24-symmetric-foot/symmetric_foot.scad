// Label plate whose foot is one closed springy loop, like a lock pin. Its sides run parallel to the ends of the slit, both
// bulge by the same amount. Round u-turns lead into a wide dome that rises when the sides move in.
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

// [name, thickness of the loop, chamfer at the lower front edge]
PLATES = [["A", 0.84, 0.2], ["B", 1, 0.2], ["C", 1.2, 0.4]];
BULGE = 0.4;                // of the slit's ends and the loop, on each side
PLAY = KL_CRATE_LABEL_SLIT_TOLERANCE / 2;  // on each side
BULGE_TOP = 5.9;            // in the slit, right below the rounding of its ends
WIDEST_Z = BULGE_TOP / 2 - KL_TOLERANCE;  // in the middle
TURN_WIDTH = 2;             // center line of the u-turn
TURN_Z = 1.4;
DOME_TOP = 4.4;             // leaves room to rise
SMOOTHING = 0.3;            // of all corners
SLIT_THICKNESS = KL_CRATE_LABEL_THICKNESS + KL_CRATE_LABEL_SLIT_TOLERANCE;  // the same down to the bottom

pitch = 30;
height = 32;
SLOPE_Z = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;
HALF = KL_CRATE_LABEL_FOOT_WIDTH / 2;

// front view of the foot, z = 0 is its lower edge. The hollow reaches up to roof, the lower edge of the wide part.
module foot_2d(thickness, roof) {
  _h = thickness / 2;
  _edge_z = BULGE_TOP - KL_TOLERANCE;
  _bottom_z = -KL_TOLERANCE;
  // outside of the loop, parallel to the slit
  _upper = function(z) HALF + BULGE * (_edge_z - z) / (_edge_z - WIDEST_Z);
  _lower = function(z) HALF + BULGE * (z - _bottom_z) / (WIDEST_Z - _bottom_z);
  _turn_x = _lower(TURN_Z) - _h;
  _turn = [for (a = [10:10:180]) [_turn_x - TURN_WIDTH / 2 * (1 - cos(a)), TURN_Z - (TURN_Z - _h) * sin(a)]];
  _side = round_corners([[_upper(roof + 1) - _h, roof + 1], [HALF + BULGE - _h, WIDEST_Z], [_turn_x, TURN_Z]], method = "smooth", joint = [0, 0.3, 0], k = 0.6, closed = false);
  _dome = [for (a = [5:5:90]) [(_turn_x - TURN_WIDTH) * cos(a), TURN_Z + (DOME_TOP - _h - TURN_Z) * sin(a)]];
  _half = concat(_side, _turn, _dome, [[-0.5, DOME_TOP - _h]]);
  offset(r = -SMOOTHING) offset(delta = SMOOTHING) offset(r = SMOOTHING) offset(delta = -SMOOTHING) {
    xflip_copy() for (p = pair(_half)) hull() for (q = p) translate(q) circle(_h);
    translate([0, roof]) rect([2 * _upper(roof), 2], anchor = FRONT);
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
        // the wide part's lower edge is a slope, one step for each printed layer
        for (z = [0:PRINTING_LAYER_HEIGHT:_t - HR_EPSILON]) up(z) linear_extrude(PRINTING_LAYER_HEIGHT + (z < _t - 0.3 ? HR_EPSILON : 0)) foot_2d(PLATES[i][1], KL_CRATE_LABEL_SLOPE - min(z + PRINTING_LAYER_HEIGHT, _t - _chamfer));
        // leads the foot into the slit
        translate([0, 0, _t]) xrot(45) cuboid([100, sqrt(2) * PLATES[i][2], sqrt(2) * PLATES[i][2]]);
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
      polygon([[0, 0], [_half, 0], [_half + BULGE, WIDEST_Z + KL_TOLERANCE], [_half, BULGE_TOP], [0, BULGE_TOP]]);
  }
}

module strip() difference() {
  zrot(-90) xrot(90) linear_extrude(3 * pitch, center = true)
    polygon([[0, 0], [7.2, 0], [10, 2.8], [10, SLOPE_Z], [KL_CRATE_WALL_STRENGTH, SLOPE_Z + 10 - KL_CRATE_WALL_STRENGTH], [KL_CRATE_WALL_STRENGTH, height], [0, height]]);
  xcopies(10, n = 8) cuboid([2, 40, 2]);
  for (i = [0:2]) right((i - 1) * pitch) {
    slit();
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
