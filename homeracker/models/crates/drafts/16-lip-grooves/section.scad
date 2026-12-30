// Section through two stacked Gridfinity crates: the lower bins' stacking lips sit in the upper crate's grooves
include <../../lib/gridfinity_crate.scad>
include <../../../gridfinity/lib/bin.scad>
/* [Hidden] */
$fs = 0.5;
$fa = 3;
view = "section";  // [section, crate_below, lid_below]

module half() intersection() { children(); fwd(11) cuboid(400, anchor = FRONT); }

if (view == "crate_below") gridfinity_crate(2, 2, 6, anchor = BOTTOM);
if (view == "lid_below") gridfinity_crate_lid(2, 2, anchor = BOTTOM);
if (view == "section") {
  render() half() gridfinity_crate(2, 2, 6, anchor = BOTTOM);
  up(KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) color(HR_GREEN) render() half() grid_copies(n = 2, spacing = GRIDFINITY_BASE_UNIT) bin(1, 1, 6, anchor = BOTTOM);
  up(KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH + 6 * KL_GRIDFINITY_HEIGHT_UNIT) render() half() gridfinity_crate(2, 2, 6, anchor = BOTTOM);
}
