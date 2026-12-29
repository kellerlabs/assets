// Draft seam mock-up, not a printable part. d = distance outwards from the cavity, seam at z = 0.
include <../../../core/lib/lockpin.scad>
$fn=48; gap=0; pull=0; cut="none"; show="all"; grip=0;  // lock pin grip: 0 standard, 2 none
W=142; D=70; w=1.2; stations=[50,92]; tab_h=11; hole_z=7; hole_d=4.7; bar_z=15.5; bar_d=4.2;
module o2(d){ translate([12.1,12.1]) offset(r=4.1+d) square([W-24.2,D-24.2]); }
module slab(z,h,d){ translate([0,0,z]) linear_extrude(h) o2(d); }
module cone(z0,d0,z1,d1){ hull(){ slab(z0,.01,d0); slab(z1-.01,.01,d1);} }
module cav(){ translate([0,0,-60]) linear_extrude(130) o2(0); }
module prof(p,d0,d1){ translate([0,8-d0,0]) rotate([90,0,0]) linear_extrude(d1-d0) polygon(p); }
module half(p,d0,d1){ for(m=[0,1]) mirror([m,0,0]) prof(p,d0,d1); }
module box(x0,x1,d0,d1,z0,z1){ translate([x0,8-d1,z0]) cube([x1-x0,d1-d0,z1-z0]); }
module at() { for(x=stations) translate([x,0,0]) children(); }
module pinhole(){ box(-9.6,9.6,hole_d-2,hole_d+2,hole_z-2,hole_z+2); }
module pocket() half([[5.4,-4.4],[9.2,-8.2],[9.2,-18],[5.4,-18]],w,9);
module lower() difference(){
  union(){
    difference(){
      union(){ slab(-45,45,w); cone(-8.8,w,-2,8); slab(-2.01,5.5,8); }
      cone(0,4,4,8); slab(3.5,2,9);
      at(){ box(-9.7,9.7,w,9,0,9); box(-5.5,5.5,w,9,-30,9); pocket(); box(9.6,32.5,2.5,6.8,hole_z-4.2,9); }
    }
    at(){
      difference(){ half([[5.5,-45],[9.5,-45],[9.5,-22],[12.2,-19.3],[12.2,-7.5],[9.5,-4.8],[9.5,0],[5.5,0]],.6,8);
        pocket(); }
      half([[5.5,-4.4],[9.3,-8.2],[9.3,-9.6],[5.5,-5.8]],6.7,8);
      half([[5.5,-.01],[7.4,-.01],[7.4,tab_h],[5.5,tab_h]],1.4,8);
      box(-7.4,7.4,1.4,2.7,-.01,tab_h);
    }
  }
  cav(); at() pinhole();
}
module upper() difference(){
  union(){
    difference(){ union(){ cone(0,3.8,4.2,8); slab(4.19,1.72,8); cone(5.9,8,12.7,w); slab(0,45,w); }
      at(){ box(9.6,32.5,2.5,9,hole_z-4.2,13); } }
    at() half([[5.5,0],[9.5,0],[9.5,45],[5.5,45]],.6,8);
  }
  cav();
  at(){ box(-5.5,5.5,w,9,-1,bar_z+8); box(-7.6,7.6,w,9,-1,tab_h+.2); pinhole();
    hull(){ translate([-12,8-bar_d,bar_z+.1]) rotate([0,90,0]) cylinder(d=5.3,h=24); translate([-12,-3,bar_z+.1+11-bar_d]) rotate([0,90,0]) cylinder(d=5.3,h=24);} }
}
module latch(){ translate([-9.5,8-bar_d,bar_z]) rotate([0,90,0]) cylinder(d=5,h=19);
  half([[-.1,bar_z],[5.1,bar_z],[5.1,-4.6],[8.9,-8.4],[8.9,-17],[-.1,-17]],3.1,6.5);
  half([[-.1,-11],[8.9,-11],[8.9,-17],[-.1,-17]],3.1,8); }
module lp() translate([0,8-hole_d,hole_z]) rotate([90,0,0]) rotate([0,0,-90]) lockpin(grip_type=grip);
module cutter(){ if(cut=="latch") translate([stations[0]-200,-90,-90]) cube([200,300,300]); if(cut=="pin") translate([-90,-90,hole_z]) cube(300); if(cut=="hole") translate([-90,-292-hole_d,-90]) cube([400,300,300]); }
module crop() difference(){ intersection(){ children(); translate([-40,-60,-60]) cube([400,90,150]); } cutter(); }
if(show=="all"){
  color("#3f9b45") crop() lower();
  color("#f7b600") crop() translate([0,0,gap]) upper();
  color("#d0203c") difference(){ translate([stations[0],-pull,gap/2]) latch(); cutter(); }
  color("#1f6fd6") difference(){ translate([stations[1]+pull*.9,0,gap]) lp(); cutter(); }
}
