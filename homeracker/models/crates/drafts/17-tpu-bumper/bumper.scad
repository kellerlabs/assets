// Mock-up: TPU bumper that snaps over the crate's bottom rim like a phone case
include <../../lib/gridfinity_crate.scad>
part = "print";  // [print, tighter, assembly, section, clash]
units = [1, 1];
floor_strength = 3;
wall_strength = 1.6;
lip = 1;            // how far the lip reaches over the rim
gap = 0.1;          // between bumper and rim on each side, below 0 it grips the rim
shrink = 0.01;
lift = 0;
$fn = 100;

TIGHTER = [0, -0.2];     // gaps of the tighter variants
TIGHTER_SHRINK = 0.003;

cavity = _gridfinity_crate_cavity(units.x, units.y);
rim = KL_CRATE_RIB_DEPTH;
rim_low = KL_CRATE_SINK + _KL_CRATE_BOTTOM_RIM_SEAT;   // rim is widest from here
rim_top = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;       // to here
seat = _KL_CRATE_SEAT_DEPTH - KL_TOLERANCE;

// z = 0 is the crate's bottom face, sizes as they should be after cooling
module shape(gap) {
  outside = rim + gap + wall_strength;
  // only the rim's vertical part gets gripped, so the crate still sits on the floor
  play = max(gap, 0);
  lip_z = rim_top + lip + play * 1.5;  // tip of the lip
  top = lip_z + 0.9;
  difference() {
  kl_rounded_stack(_crate_levels(cavity, [[outside - 0.8, -floor_strength], [outside, 0.8 - floor_strength], [outside, top - 0.6], [outside - 0.6, top]]));
  kl_rounded_stack(_crate_levels(cavity, [[seat + play, 0], [rim + gap, rim_low], [rim + gap, rim_top + play / 2], [rim - lip, lip_z], [rim - lip, lip_z + 0.3], [rim - lip + 0.8, lip_z + 1.1]]));
  // room for the ribs of the closing stations, the lip runs out at 45 degrees
  for (side = _crate_sides(cavity, _gridfinity_crate_stations(units.x), _gridfinity_crate_stations(units.y)), p = side[2])
    move(p + v_mul(side[0], [cavity.x, cavity.y, 0]) / 2) zrot(side[3]) up(rim_top)
      linear_extrude(10) let(h = KL_CRATE_STATION_WIDTH / 2 + 0.5, d = rim + gap)
        polygon([[-h, -d], [h, -d], [h + 3, -d + 3], [-h - 3, -d + 3]]);
  }
}
module bumper(s = 0, gap = gap) color(HR_RED) scale([1 / (1 - s), 1 / (1 - s), 1]) shape(gap);
module the_crate() gridfinity_crate(units.x, units.y, 6, anchor = BOTTOM);

if (part == "print") up(floor_strength) bumper(shrink);
if (part == "assembly") { bumper(); up(lift) the_crate(); }
if (part == "section") { back_half(s = 300) bumper(); back_half(s = 300) the_crate(); }
if (part == "clash") intersection() { bumper(); up(lift) the_crate(); }
if (part == "tighter") for (i = [0, 1]) right((i - 0.5) * 72) up(floor_strength) difference() {
  bumper(TIGHTER_SHRINK, TIGHTER[i]);
  down(0.6) color(HR_RED) linear_extrude(2) text(str(i + 1), size = 12, font = KL_FONT_HEADING, halign = "center", valign = "center");
}
