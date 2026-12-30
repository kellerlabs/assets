# 🗃️ Crate Drafts

Design history of the [HomeRacker crates](https://github.com/kellerlabs/homeracker/blob/main/models/crates/README.md): 16 rounds, each with its OpenSCAD source and pictures, from round 7 on also with print files. The maintained model lives in the homeracker repo.

| Round | Adds |
|---|---|
| 01-corner-block | Latch and lock pin on separate blocks |
| 02-diving-chamfer | Upper crate centers itself in the lower one |
| 03-rib-tabs | One rib pair for both connectors |
| 04-straight-ribs | Straight rib fronts, flat rim |
| 05-splice-bar | Splice bar as a separate connector |
| 06-back-tooth | Tooth at the back of the latch, groove in the crate |
| 07-test-print | First print, latches 1 to 3 |
| 08-stronger-ribs | 10mm ribs, support-style lock pin hole, room for a thumb |
| 09-deeper-seat | Straight columns that hold the bar |
| 10-round-cradle | Upper crate sinks 1mm into the lower one |
| 11-flat-seat | Round seat with a flat bottom |
| 12-flush-back | Cradle flush with the wall, printed and approved |
| 13-round-edges | Rounded latch and splice bar, latch 5 |
| 14-round-ribs | Rounded rib edges, base of the maintained model |
| 15-slit-taper | Label slits that get tight towards the bottom, three variants to test |
| 16-lip-grooves | Grooves for stacking lips in the underside of Gridfinity crate and lid |

## 🔧 Rebuild a round

The sources include HomeRacker's core library. Copy this folder to `models/crates/drafts` in a [homeracker](https://github.com/kellerlabs/homeracker) checkout, then run `python models/crates/drafts/build.py 14-round-ribs`. The script works for rounds 11 to 14.
