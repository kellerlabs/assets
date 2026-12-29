include <C:/Users/kelle/workspace/homeracker/models/core/lib/lockpin.scad>
$fn=48; gap=0; pull=0; W=100; D=60; R=8; w=1.2; lx=63; c=0.2;
module o2(d){ translate([R-d,R-d]) offset(r=4.1+d) offset(delta=-4.1-d) square([W-2*R+2*d,D-2*R+2*d]); }
module slab(z,h,d){ translate([0,0,z]) linear_extrude(h) o2(d); }
module cav(){ translate([0,0,-50]) linear_extrude(100) o2(0); }
module outer(z,h){ slab(z,h,R); }
module prof(p,y0,y1){ translate([lx,y1,0]) rotate([90,0,0]) linear_extrude(y1-y0) polygon(p); }
function mir(p)=concat(p,[for(i=[len(p)-1:-1:0])[-p[i][0],p[i][1]]]);
module half(p,y0,y1){ for(m=[0,1]) translate([lx,0,0]) mirror([m,0,0]) translate([-lx,0,0]) prof(p,y0,y1); }
module pinhole(){ translate([2,1.4,2]) cube([26,4,4]); }
module lower() color("#4a4a4a") {
  difference(){
    union(){ slab(-30,30,w); hull(){slab(-2,2,R);slab(-9,.01,w);}
      half([[5.5,0],[17,0],[17,-17.5],[5.5,-6]],0.01,7);
      half([[17,-17.4],[17,-19.5],[5.5,-8],[5.5,-5.9]],0.01,1.2);}
    cav();
    prof(mir([[5.5,1],[5.5,-12]]),-1,6.8);
  }
  difference(){ intersection(){outer(-1,9); translate([8.5+c/2,0,-1]) cube([15-c,6.8-c,9]);} pinhole(); }
}
module upper() color("#f7b600") difference(){
  union(){ slab(0,25,w); hull(){slab(0,2,R);slab(9,.01,w);}
    intersection(){outer(0,10); cube([27,8,10]);}
    prof(mir([[17,0],[17,6]]),0.01,7); prof(mir([[17,6],[17,8.5]]),0.01,1.4); }
  cav(); prof(mir([[5.5,-1],[5.5,12]]),-1,6.8);
  prof(mir([[13,6],[13,12]]),1.4,6.8);
  translate([8.5,-1,-1]) cube([15,7.8,9.2]);
  translate([-1,-1,-1]) cube([7.5,7.8,9.2]);
  pinhole();
}
module latch() color("#c41e3a") { translate([lx-12,4.1,8.7]) rotate([0,90,0]) cylinder(d=5,h=24);
  prof(mir([[5,9],[5,-6.3],[13,-14.3],[13,-21]]),1.6,6.4); }
module lp() color("#0056b3") translate([16,3.4,4]) rotate([90,0,0]) rotate([0,0,90]) lockpin();
intersection(){ translate([-40,-60,-60]) cube([125,100,140]); union(){ lower(); translate([0,0,gap]) upper(); } }
translate([0,-pull,gap/2]) latch(); translate([-pull,0,gap]) lp();
