// Draft seam mock-up, not a printable part. d = distance outwards from the cavity, seam at z = 0.
include <../../../core/lib/lockpin.scad>
$fn=48; gap=0; pull=0; cut="none"; show="all"; grip=2;  // lock pin grip: 0 standard, 2 none
W=130; D=70; w=1.2; lx=71; c=0.2;
module o2(d){ translate([12.1,12.1]) offset(r=4.1+d) square([W-24.2,D-24.2]); }
module slab(z,h,d){ translate([0,0,z]) linear_extrude(h) o2(d); }
module cone(z0,d0,z1,d1){ hull(){ slab(z0,.01,d0); slab(z1-.01,.01,d1);} }
module cav(){ translate([0,0,-60]) linear_extrude(130) offset(r=4.1) translate([12.1,12.1]) square([W-24.2,D-24.2]); }
module prof(p,d0,d1){ translate([lx,8-d0,0]) rotate([90,0,0]) linear_extrude(d1-d0) polygon(p); }
module half(p,d0,d1){ for(m=[0,1]) translate([lx,0,0]) mirror([m,0,0]) translate([-lx,0,0]) prof(p,d0,d1); }
module notch(z0,z1){ half([[-.1,z0],[8.5,z0],[8.5,z1],[-.1,z1]],w,9); }
module pinpos(){ translate([12.1-7/sqrt(2),12.1-7/sqrt(2),6]) rotate([0,0,-45]) children(); }
module pinhole(){ pinpos() cube([40,4,4],center=true); }
module urib(p){ for(x=[50,92]) translate([x-1,8,0]) rotate([90,0,90]) linear_extrude(2) polygon(p); }
module lower() color("#3f9b45") difference(){
  union(){
    difference(){
      union(){ slab(-40,34.01,w); cone(-6,w,.8,8); slab(.79,9.21,8);
        urib([[-.6,-40],[-8,-40],[-8,1],[-.6,1]]);
        half([[13,-40],[15,-40],[15,1],[8.5,1],[8.5,-8.5],[13,-13]],.6,8); }
      cone(0,1.9,4,5.9); slab(3.99,7,5.9); notch(-20,11);
    }
    half([[13.01,-13],[8.5,-8.5],[8.5,-10],[13.01,-14.5]],6.5,8);
  }
  cav(); pinhole();
}
module upper() color("#f7b600") difference(){
  union(){ cone(0,1.7,4,5.7); slab(3.99,6.01,5.7); cone(9.99,5.7,14.5,w); slab(0,45,w);
    urib([[-.6,10.3],[-5.6,10.3],[-8,12.7],[-8,45],[-.6,45]]);
    difference(){ half([[13,10.3],[15,10.3],[15,45],[13,45]],.6,8);
      translate([lx-20,8,10.3]) rotate([90,0,90]) linear_extrude(40) polygon([[-5.6,-.1],[-9,-.1],[-9,3.3]]);
      hull(){ translate([lx-20,8-3.9,17]) rotate([0,90,0]) cylinder(d=5.3,h=40); translate([lx-20,-3,24.1]) rotate([0,90,0]) cylinder(d=5.3,h=40);} } }
  cav(); notch(-1,16); pinhole();
}
module latch() color("#d0203c") { translate([lx-15.5,8-3.9,16.9]) rotate([0,90,0]) cylinder(d=5,h=31);
  half([[-.1,16.9],[8,16.9],[8,-8.8],[12.6,-13.4],[12.6,-23],[-.1,-23]],1.9,5.9);
  half([[-.1,-16],[12.6,-16],[12.6,-23],[-.1,-23]],1.9,8); }
module lp() color("#1f6fd6") pinpos() rotate([90,0,0]) rotate([0,0,90]) lockpin(grip_type=grip);
module cutter(){ if(cut=="latch") translate([lx-200,-90,-90]) cube([200,300,300]); if(cut=="pin") translate([-90,-90,6]) cube(300); }
module crop() difference(){ intersection(){ children(); translate([-40,-60,-60]) cube([137,96,150]); } cutter(); }
if(show=="all"){
  color("#3f9b45") crop() lower();
  color("#f7b600") crop() translate([0,0,gap]) upper();
  color("#d0203c") difference(){ translate([0,-pull,gap/2]) latch(); cutter(); }
  color("#1f6fd6") difference(){ translate([-pull*.8,pull*.8,gap]) lp(); cutter(); }
}
