// Lower part of a real 2 x 1 Gridfinity crate: four label slits, and the bottom with its grooves for stacking lips.
// The two slits marked with a dot have relieved corners, where seams and round corners can't touch the plate.
include <../../lib/gridfinity_crate.scad>

/* [Hidden] */
$fs = 0.4;
$fa = 2;
height = 16;
relief = 0.4;  // radius

_slit_x = get_crate_label_fields(_gridfinity_crate_stations(2), 84.2 - 2 * KL_CRATE_CORNER_RADIUS)[1][0];
_front_y = -42.2 / 2;
_slit_z = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH + KL_CRATE_LABEL_SLIT_Z;

module reliefs() translate([_slit_x, _front_y, _slit_z]) xflip_copy()
  for (distance = [KL_CRATE_WALL_STRENGTH + relief, KL_CRATE_LABEL_SLIT_FRONT - relief])
    translate([KL_CRATE_LABEL_SLIT_WIDTH / 2, -distance]) cylinder(r = relief, h = KL_CRATE_RIB_DEPTH);

difference() {
  gridfinity_crate(2, 1, 6, anchor = BOTTOM);
  color(KL_CRATE_PRIMARY_COLOR) up(height) cuboid([200, 200, 100], anchor = BOTTOM);
  zrot_copies([0, 180]) color(KL_CRATE_SECONDARY_COLOR) {
    reliefs();
    // dot on the slope in front of the slit
    translate([_slit_x, _front_y - 7, 6]) sphere(1);
  }
}
