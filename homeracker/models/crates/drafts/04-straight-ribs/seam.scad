// Draft seam mock-up, not a printable part. d = distance outwards from the cavity, seam at z = 0.
include <../../../core/lib/lockpin.scad>
$fn=48; gap=0; pull=0; cut="none"; show="all";
length_inner=126; count=2;
W=length_inner+16; D=70; w=1.2; depth=8;
rib_out=9.5; notch=4; tab_out=7.4; pocket_w=8.1;      // half widths of a closing station
hole_z=4.4; hole_d=4.7; tab_h=8.2; bar_z=12.8; bar_d=4.2;
plate=2; lip=1.4;                                     // upper crate's flat rib, stacking lip
function station(i)=8+length_inner/count*(i+.5);
module o2(d){ translate([12.1,12.1]) offset(r=4.1+d) square([W-24.2,D-24.2]); }
module slab(z,h,d){ translate([0,0,z]) linear_extrude(h) o2(d); }
module cone(z0,d0,z1,d1){ hull(){ slab(z0,.01,d0); slab(z1-.01,.01,d1);} }
module cav(){ translate([0,0,-60]) linear_extrude(130) o2(0); }
module prof(p,d0,d1){ translate([0,8-d0,0]) rotate([90,0,0]) linear_extrude(d1-d0) polygon(p); }
module half(p,d0,d1){ for(m=[0,1]) mirror([m,0,0]) prof(p,d0,d1); }
module box(x0,x1,d0,d1,z0,z1){ translate([x0,8-d1,z0]) cube([x1-x0,d1-d0,z1-z0]); }
module at() { for(i=[0:count-1]) translate([station(i),0,0]) children(); }
module pinhole(){ box(-9.6,9.6,hole_d-2,hole_d+2,hole_z-2,hole_z+2); }
module pocket() half([[notch-.1,-3],[notch,-3],[pocket_w,-7.1],[pocket_w,-24],[notch-.1,-24]],w,9);
module lower() difference(){
  union(){
    difference(){
      union(){ slab(-45,45,w); cone(lip-2-6.8,w,lip-2,8); slab(lip-2.01,2.01,8); }
      cone(0,6.4,1.6,8); slab(1.59,2,9);
      at(){ box(-rib_out-.2,rib_out+.2,w,9,0,9); box(-notch,notch,w,9,-30,9); pocket(); }
    }
    at(){
      difference(){ half([[notch,-45],[rib_out,-45],[rib_out,0],[notch,0]],.6,8); pocket(); }
      half([[notch,-3],[pocket_w+.1,-7.2],[pocket_w+.1,-8.6],[notch,-4.4]],6.7,8);
      half([[notch,-.01],[tab_out,-.01],[tab_out,tab_h],[notch,tab_h]],1.4,8);
      box(-tab_out,tab_out,1.4,2.7,-.01,tab_h);
    }
  }
  cav(); at() pinhole();
}
module upper() difference(){
  union(){ cone(0,6.2,1.6,7.8); slab(1.59,plate-1.59,7.8); slab(0,45,w);
    at() half([[notch,0],[rib_out,0],[rib_out,45],[notch,45]],.6,8); }
  cav();
  at(){ box(-notch,notch,w,9,-1,bar_z+7); box(-tab_out-.2,tab_out+.2,w,9,-1,tab_h+.2); pinhole();
    hull(){ translate([-12,8-bar_d,bar_z+.1]) rotate([0,90,0]) cylinder(d=5.3,h=24); translate([-12,-3,bar_z+.1+11-bar_d]) rotate([0,90,0]) cylinder(d=5.3,h=24);} }
}
module latch(){ translate([-9.5,8-bar_d,bar_z]) rotate([0,90,0]) cylinder(d=5,h=19);
  half([[-.1,bar_z],[3.6,bar_z],[3.6,-3.2],[7.8,-7.4],[7.8,-17],[-.1,-17]],3.1,6.5);
  half([[-.1,-10],[7.8,-10],[7.8,-17],[-.1,-17]],3.1,8); }
module lp() translate([0,8-hole_d,hole_z]) rotate([90,0,0]) rotate([0,0,-90]) lockpin(grip_type=LP_GRIP_NO_GRIP);
module cutter(){ if(cut=="latch") translate([station(0)-200,-90,-90]) cube([200,300,300]); if(cut=="hole") translate([-90,-292-hole_d,-90]) cube([400,300,300]); if(cut=="profile") translate([-128.5,-90,-90]) cube([200,300,300]); }
module crop() difference(){ intersection(){ children(); translate([-40,-60,-60]) cube([400,90,150]); } cutter(); }
if(show=="all"){
  color("#3f9b45") crop() lower();
  color("#f7b600") crop() translate([0,0,gap]) upper();
  color("#d0203c") difference(){ translate([station(0),-pull,gap/2]) latch(); cutter(); }
  color("#1f6fd6") difference(){ translate([station(1)+pull*.95,0,gap]) lp(); cutter(); }
}
