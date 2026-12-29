// Draft seam mock-up, not a printable part. d = distance outwards from the cavity, seam at z = 0.
include <../../../core/lib/lockpin.scad>
$fn=48; gap=0; pull=0; cut="none"; show="all";
length_inner=126; count=2;
W=length_inner+16; D=70; w=1.2; depth=8;
rib_out=9.5; notch=4; pocket_w=7.6;                   // half widths of a closing station
bar_z=6.3; bar_d=4.2; ceil_z=-3; hook=.8;             // T-bar cradle, pocket ceiling, hook in front of the arrow
hole_d=4.7; up_z=16.5; low_z=-17; floor_z=-22;        // lock pin holes, pocket floor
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
module pinhole(z){ box(-9.6,9.6,hole_d-2,hole_d+2,z-2,z+2); }
pc=ceil_z-(pocket_w-notch);  // pocket ceiling at the pocket's side wall
module pocket() half([[notch-.1,ceil_z],[notch,ceil_z],[pocket_w,pc],[pocket_w,floor_z],[notch,floor_z-(pocket_w-notch)],[notch-.1,floor_z-(pocket_w-notch)]],w,9);
module lower() difference(){
  union(){
    difference(){
      union(){ slab(-45,45,w); cone(lip-2-6.8,w,lip-2,8); slab(lip-2.01,2.01,8);
        at() half([[notch,-45],[rib_out,-45],[rib_out,0],[notch,0]],.6,8); }
      cone(0,6.4,1.6,8); slab(1.59,2,9);
      at(){ box(-rib_out-.2,rib_out+.2,6.4,9,0,9); box(-notch,notch,w,9,-50,9); pocket(); }
    }
    at() half([[notch,ceil_z],[pocket_w+.1,pc-.1],[pocket_w+.1,pc-.1-hook],[notch,ceil_z-hook]],6.7,8);
  }
  cav(); at() pinhole(low_z);
}
module upper() difference(){
  union(){ cone(0,6.2,1.6,7.8); slab(1.59,plate-1.59,7.8); slab(0,45,w);
    at(){ half([[notch,0],[rib_out,0],[rib_out,45],[notch,45]],.6,6.2); half([[notch,1.6],[rib_out,1.6],[rib_out,45],[notch,45]],.6,8); } }
  cav();
  at(){ box(-notch,notch,w,9,-1,46); pinhole(up_z);
    hull(){ translate([-12,8-bar_d,bar_z+.1]) rotate([0,90,0]) cylinder(d=5.3,h=24); translate([-12,-3,bar_z+.1+11-bar_d]) rotate([0,90,0]) cylinder(d=5.3,h=24);} }
}
module tbar() translate([-9.5,8-bar_d,bar_z]) rotate([0,90,0]) cylinder(d=5,h=19);
module latch(){ tbar(); a=pocket_w-.3; b=3.6;
  half([[-.1,bar_z],[b,bar_z],[b,ceil_z-.2],[a,ceil_z-.2-(a-b)],[a,-14],[-.1,-14]],1.7,6.4);
  half([[-.1,pc-hook-.4],[a,pc-hook-.4],[a,-14],[-.1,-14]],1.7,8); }
module splice() difference(){ union(){ tbar(); a=pocket_w-.2; b=3.8;
    half([[-.1,20.5],[b-1,20.5],[b,19.5],[b,-10.3],[a,-14.1],[a,-20.5],[a-1,-21.5],[-.1,-21.5]],1.7,8); }
  pinhole(up_z); pinhole(low_z); }
module lp(z) translate([0,8-hole_d,z]) rotate([90,0,0]) rotate([0,0,-90]) lockpin(grip_type=LP_GRIP_NO_GRIP);
module cutter(){ if(cut=="latch") translate([station(0)-200,-90,-90]) cube([200,300,300]); if(cut=="hole") translate([-90,-292-hole_d,-90]) cube([400,300,300]); if(cut=="profile") translate([-128.5,-90,-90]) cube([200,300,300]); }
module crop() difference(){ intersection(){ children(); translate([-40,-60,-60]) cube([400,90,150]); } cutter(); }
if(show=="all"){
  color("#3f9b45") crop() lower();
  color("#f7b600") crop() translate([0,0,gap]) upper();
  color("#d0203c") difference(){ translate([station(0),-pull,gap/2]) latch(); cutter(); }
  color("#b05fd0") difference(){ translate([station(1),-pull,gap/2]) splice(); cutter(); }
  color("#1f6fd6") difference(){ union(){ translate([station(1)+pull*.95,-pull,gap/2]) { lp(up_z); lp(low_z); } } cutter(); }
}
