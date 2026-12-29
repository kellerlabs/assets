// Draft test print, round 14. d = distance outwards from the cavity, seam at z = 0, front wall at y = 8 - d.
include <../../../core/lib/support.scad>
include <../../../core/lib/lockpin.scad>
$fn=96; part="preview"; clash="none"; slide=0; slide_z=0; turn=0; cut="none"; gap=0;
length_inner=42; D=length_inner+16; low_h=38; up_h=26;
w=1.2; depth=10;                                      // crate wall, rib and rim depth
rib_out=9.6; notch=4; pocket_w=7.6;                   // half widths of a closing station
bar_z=6.3; bar_d=5.35; ceil_z=-3; groove=.9;           // T-bar cradle, pocket ceiling, tooth groove
hole_d=5.4; pin_z=-18.5; floor_z=-27;                 // lock pin hole, pocket floor
lead=1;                                               // chamfer on the pocket diagonals
stretch=.6; tooth=.8; latch_id=5;                     // latch 4 with rounded edges
rib_rounding=1; bar_rounding=1.5; end_rounding=2;                     // edges that stand vertical on the print bed bulge when sharp
seat=1.6; lip=1.4; plate=2; sink=1;                 // chamfer top, lip, flat rim, depth the upper crate sinks into the lower rib
hold=3;                                               // straight lift before the T-bar can slide out
back_stop=1.15; splice_back=1.7;
flat=2.5*cos(45);
module o2(d){ translate([12.1,12.1]) offset(r=4.1+d) square([length_inner-8.2,D-24.2]); }
module slab(z,h,d){ translate([0,0,z]) linear_extrude(h) o2(d); }
module cone(z0,d0,z1,d1){ hull(){ slab(z0,.01,d0); slab(z1-.01,.01,d1);} }
module prof(p,d0,d1){ translate([0,8-d0,0]) rotate([90,0,0]) linear_extrude(d1-d0) polygon(p); }
module half(p,d0,d1){ for(m=[0,1]) mirror([m,0,0]) prof(p,d0,d1); }
module box(x0,x1,d0,d1,z0,z1){ translate([x0,8-d1,z0]) cube([x1-x0,d1-d0,z1-z0]); }
module at() translate([D/2,0,0]) children();
module both() for(a=[0,180]) translate([D/2,D/2,0]) rotate(a) translate([-D/2,-D/2,0]) intersection(){ children(); translate([-5,-5,-100]) cube([D+10,D/2+5.01,200]); }
// HomeRacker support hole for the 15mm between the ribs, chamfered connector wall hole in the ribs
module support_hole() translate([0,8-hole_d,pin_z]) rotate([0,90,0]) lockpin_hole_support();
// top view: outer edges of a rib pair, and the notch between the ribs with rounded front edges
module rib_outline() translate([0,8-depth,-70]) linear_extrude(130) hull(){ for(m=[-1,1]) translate([m*(rib_out-rib_rounding),rib_rounding]) circle(rib_rounding); translate([-rib_out,depth-1]) square([rib_out*2,1]); }
module notch_cut(z0,z1) translate([0,8-depth,z0]) linear_extrude(z1-z0){ translate([-notch,-1]) square([notch*2,depth+1-w]);
  for(m=[0,1]) mirror([m,0]) difference(){ translate([notch-.01,-1]) square([rib_rounding+.01,1+rib_rounding]); translate([notch+rib_rounding,rib_rounding]) circle(rib_rounding); } }
module rib_hole() translate([0,8-hole_d,pin_z]) rotate([0,90,0]) lockpin_hole(depth=rib_out*2);
function pocket_shape(c,x=pocket_w)=[[notch-.1,c],[notch,c],[x,c-(x-notch)],[x,floor_z],[notch,floor_z-(x-notch)],[notch-.1,floor_z-(x-notch)]];
module pocket(){ half(pocket_shape(ceil_z),w+back_stop,depth+1); half(pocket_shape(-6.2),w,w+back_stop+.01);
  for(m=[0,1]) mirror([m,0,0]) hull(){ l=lead*sqrt(2); s=pocket_w-notch;
    prof([[notch-.1,ceil_z],[notch,ceil_z],[pocket_w,ceil_z-s],[notch-.1,ceil_z-s]],depth-lead,depth-lead+.01);
    prof([[notch-.1,ceil_z+l],[notch,ceil_z+l],[pocket_w,ceil_z-s+l],[pocket_w,ceil_z-s],[notch-.1,ceil_z-s]],depth,depth+.01); } }
module ramp(x0,x1,z0,h,d0){ for(m=[0,1]) mirror([m,0,0]) hull(){
  prof([[x0,z0+h],[x1,z0+h-(x1-x0)],[x1,z0-6],[x0,z0-6]],d0,d0+.8); prof([[x0,z0],[x1,z0-(x1-x0)],[x1,z0-6],[x0,z0-6]],d0,d0+.8+h); } }
module lower_full() difference(){
  union(){ slab(-60,60,w); cone(-.6-(depth-w),w,-.6,depth); slab(-.61,lip+.61,depth);
    at() intersection(){ rib_outline(); half([[notch,-60],[rib_out,-60],[rib_out,0],[notch,0]],.6,depth); } }
  cone(-sink,depth-seat-sink,seat,depth); slab(-sink,sink+1,0); slab(seat-.01,2,depth+1); slab(-61,70,0);
  at(){ notch_cut(-61,9); pocket(); ramp(notch-.01,pocket_w,ceil_z,groove,w+back_stop+.99); rib_hole(); } }
module lower(){ intersection(){ both() lower_full(); translate([-5,-5,-low_h]) cube([D+10,D+10,80]); } slab(-low_h,1.2,w); }
module upper_full() difference(){
  union(){ cone(-sink,depth-seat-sink-.2,seat,depth-.2); slab(seat-.01,plate-seat+.01,depth-.2); cone(plate-.01,depth-.2,plate+depth-w-.2,w); slab(-sink,45+sink,w);
    at() intersection(){ rib_outline(); union(){ half([[notch,-sink],[rib_out,-sink],[rib_out,45],[notch,45]],.6,depth-seat-sink-.2); half([[notch,seat],[rib_out,seat],[rib_out,45],[notch,45]],.6,depth); } } }
  slab(-2,70,0);
  at(){ notch_cut(-2,46); cradle(); } }
// cradle side view, x = d, y = z: round front and back at the same height, back flush with the crate wall, flat only at the bottom, straight lift, rounded column edge
module cradle() translate([-10,8,0]) rotate([90,0,90]) linear_extrude(20) mirror([1,0]) offset(r=-.6) offset(delta=.6){
    hull() for(z=[0,hold]) translate([0,z]){ translate([bar_d,bar_z+.1]) circle(d=5.3); translate([w+2.65,bar_z+.1]) circle(d=5.3); }
    hull() for(o=[0,depth+2]) translate([w+2.65+o,bar_z+.1+hold+o]) circle(d=5.3);
    translate([bar_d,8.2]) square([depth+2-bar_d,6]); }
module upper() intersection(){ both() upper_full(); translate([-5,-5,-sink]) cube([D+10,D+10,up_h+sink]); }
module tbar() intersection(){ translate([-9.5,8-bar_d,bar_z]) rotate([0,90,0]) cylinder(d=5,h=19); box(-20,20,bar_d-flat,bar_d+flat,-20,20); }
// front outline of a connector: half width of the head and the strap, lowest and highest point
module outline(head,strap,low,high) translate([0,9,0]) rotate([90,0,0]) linear_extrude(depth+2) for(q=[[9.5,bar_z-2.5,bar_z+2.5,bar_rounding],[head,low,0,end_rounding],[strap,low+end_rounding,high,bar_rounding]])
  translate([-q[0],q[1]]) translate([q[3],q[3]]) offset(r=q[3]) square([q[0]*2-q[3]*2,q[2]-q[1]-q[3]*2]);
module latch() intersection(){ latch_sharp(); outline(pocket_w-.3,3.6,-19,bar_z+2.5); }
module latch_sharp(){ a=pocket_w-.3; b=3.6; back=bar_d-flat; front=bar_d+flat; top=ceil_z+stretch; tbar();
  difference(){ union(){ half([[-.1,bar_z],[b,bar_z],[b,top],[a,top-(a-b)],[a,-19],[-.1,-19]],back,front); ramp(b-.01,a,top,tooth,back); }
    translate([-20,8-back,-19.01]) rotate([90,0,90]) linear_extrude(40) polygon([[.1,-.1],[-2.2,-.1],[-2.2,0],[.1,5.5]]);
    translate([0,8-front+PRINTING_LAYER_HEIGHT*2,-11.8]) rotate([90,0,0]) linear_extrude(2) text(str(latch_id),size=9,font="Liberation Sans:style=Bold",halign="center",valign="center"); } }
module splice() intersection(){ splice_sharp(); outline(pocket_w-.2,3.8,-24.5,9.8); }
module splice_sharp() difference(){ union(){ a=pocket_w-.2; b=3.8;
    hull(){ tbar(); box(-9.5,9.5,splice_back,splice_back+.01,5.6,7.1); }
    half([[-.1,9.8],[b,9.8],[b,-11.3],[a,-14.9],[a,-24.5],[-.1,-24.5]],splice_back,depth); }
  support_hole(); }
module pin(grip=LP_GRIP_NO_GRIP) translate([0,8-hole_d,pin_z]) rotate([90,0,0]) rotate(-90) lockpin(grip_type=grip);
module rear_side() translate([D/2,D/2,0]) rotate(180) translate([-D/2,-D/2,0]) children();
module moved() translate([0,-slide,slide_z]) translate([0,8-bar_d,bar_z]) rotate([-turn,0,0]) translate([0,bar_d-8,-bar_z]) children();
if(part=="lower") translate([0,0,low_h]) lower();
if(part=="upper") translate([0,0,sink]) upper();
if(part=="latch") translate([0,0,bar_d+flat-8]) rotate([90,0,0]) latch();
if(part=="splice") translate([0,0,8-splice_back]) rotate([-90,0,0]) splice();
if(part=="clash") intersection(){
  if(clash=="crates") upper(); else at() moved(){ if(clash=="splice") splice(); if(clash=="latch"||clash=="latch_open") latch(); if(clash=="pin") pin(LP_GRIP_STANDARD); if(clash=="pin_splice") pin(); }
  if(clash=="pin_splice") at() splice(); else if(clash=="crates") lower(); else if(clash=="latch_open") upper(); else union(){ lower(); upper(); } }
if(part=="preview") difference(){ union(){
    color("#3f9b45") lower(); color("#f7b600") translate([0,0,gap]) upper();
    at() translate([0,-gap*1.2,gap/2]) color("#d0203c") latch(); rear_side() at() translate([0,-gap*1.2,gap/2]){ color("#b05fd0") splice(); color("#1f6fd6") translate([gap,0,0]) pin(LP_GRIP_STANDARD); } }
  if(cut=="middle") translate([D/2+5.8,-50,-60]) cube([100,200,200]);
  if(cut=="hole") translate([-50,D-8+hole_d,-60]) cube([200,50,200]); }
