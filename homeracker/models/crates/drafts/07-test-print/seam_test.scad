// Test print of the round 6 joint: a 1 x 1 unit ring with a closing station front and back.
include <../06-back-tooth/seam.scad>
part="lower"; show="no"; length_inner=42; count=1; D=58; $fn=96;
low_h=32; up_h=26; latch_id=1;
// [installed stretch, tooth height] in mm, the number is imprinted two layers deep on the front
latches=[[.3,.8],[.3,.5],[.6,.5]];
module both() for(a=[0,180]) translate([29,29,0]) rotate([0,0,a]) translate([-29,-29,0]) intersection(){ children(); translate([-1,-1,-100]) cube([60,30.01,200]); }
module lower_test(){ intersection(){ both() lower(); translate([-1,-1,-low_h]) cube(60); } translate([0,0,-low_h]) linear_extrude(1.2) o2(w); }
module upper_test() intersection(){ both() upper(); translate([-1,-1,0]) cube([60,60,up_h]); }
module latch_test(id){ tight=latches[id-1][0]; t=latches[id-1][1]; a=pocket_w-.3; b=3.6; back=bar_d-flat; front=bar_d+flat; top=ceil_z+tight;
  intersection(){ tbar(); box(-20,20,back,front,-20,20); }
  difference(){ union(){
      half([[-.1,bar_z],[b,bar_z],[b,top],[a,top-(a-b)],[a,-18],[a-1,-19],[-.1,-19]],back,front);
      ramp(b-.01,a,top,t,back); }
    translate([-20,8-back,-19.01]) rotate([90,0,90]) linear_extrude(40) polygon([[.1,-.1],[-2.2,-.1],[-2.2,0],[.1,5.5]]);
    translate([0,8-front+PRINTING_LAYER_HEIGHT*2,-11.8]) rotate([90,0,0]) linear_extrude(2) text(str(id),size=9,font="Liberation Sans:style=Bold",halign="center",valign="center"); } }
if(part=="lower") translate([0,0,low_h]) lower_test();
if(part=="upper") upper_test();
if(part=="latch") translate([0,0,-(8-bar_d-flat)]) rotate([90,0,0]) latch_test(latch_id);
if(part=="splice") translate([0,0,6.3]) rotate([-90,0,0]) splice();
if(part=="pin") translate([0,0,1.9]) lockpin(grip_type=LP_GRIP_NO_GRIP);
if(part=="clash") intersection(){ union(){ lower_test(); translate([station(0),0,0]) splice(); } upper_test(); }
if(part=="clash2") intersection(){ lower_test(); translate([station(0),0,0]) splice(); }
if(part=="preview"){ color("#3f9b45") lower_test(); color("#f7b600") upper_test(); color("#d0203c") translate([station(0),0,0]) latch_test(1); translate([29,29,0]) rotate([0,0,180]) translate([-29,-29,0]) translate([station(0),0,0]){ color("#b05fd0") splice(); color("#1f6fd6"){ lp(up_z); lp(low_z);} } }
if(part=="plate"){ color("#3f9b45") translate([0,0,low_h]) lower_test(); color("#f7b600") translate([70,0,0]) upper_test(); for(i=[1:3]) color("#d0203c") translate([10+(i-1)*28,-32,-(8-bar_d-flat)]) rotate([90,0,0]) latch_test(i); color("#b05fd0") translate([96,-28,6.3]) rotate([-90,0,0]) splice(); color("#1f6fd6") for(i=[0,1]) translate([114+i*10,-28,1.9]) lockpin(grip_type=LP_GRIP_NO_GRIP); }
