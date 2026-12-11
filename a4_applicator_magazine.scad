// Manual A4 advertisement applicator - 300-sheet magazine, 3-sheet animation
// Load from the open top: draw the follower back by its tab, drop the stack in.
// Units: mm.  X = width, Y = toward the wall (wall face at Y=0), Z = up.
//
// ANIMATE: View > Animate, then FPS = 20, Steps = 400.
// SCRUB:   with animation off, change PREVIEW_T (0..1).
//
// Cycle: 1) pull the rear cord bar: glue roller rises over the sheet back
//        2) release: roller drops into the glue trough
//        3) push the U-lever: cassette presses the front sheet on the wall
//        4) pull the lever back: sheet stays, slipping past the corner tabs
//        5) slide 230 mm along the wall and repeat

VIEW = "assembly";   // [assembly, section, exploded]
PREVIEW_T = 0.0;     // [0:0.01:1]
SHOW_WALL = true;
SEE_THROUGH = true;   // translucent cassette so the gluing is visible
A = SEE_THROUGH ? 0.3 : 1;
$fn = 28;

T = $t > 0 ? $t : PREVIEW_T;

// ---------- dimensions ----------
W = 210; H = 297;        // A4 portrait
Z0 = 150;                // bottom edge of sheet
FACE0 = -80;             // front face of stack at rest
FACE_MAX = -0.8;         // front face when touching wall
TRAVEL = 84;             // cassette travel (includes ~4 pad squeeze)
SHEETS = 300; PAPER_T = 0.1;     // 80 gsm is about 0.1 mm
PITCH = 230;                    // spacing between adverts
PARK = 100; TOP = Z0 + H - 10;   // glue roller centre heights
RR = 16;                 // glue roller radius
RY = FACE0 + RR;         // roller axis Y
PY = -128; PZ = 60;      // lever pivot
PIN_Z = 300; ARM0 = -170;
LEVER = 430;

// ---------- motion ----------
function clamp(v) = min(1, max(0, v));
n       = min(2, floor(T*3));          // sheet number 0..2
u       = T*3 - n;                     // progress within this cycle
function ease(a,b) = let(v = clamp((u-a)/(b-a))) v*v*(3-2*v);
rz      = PARK + (TOP-PARK) * (ease(0.02,0.24) - ease(0.24,0.44));
c       = TRAVEL * (ease(0.48,0.62) - ease(0.70,0.84));
face    = min(FACE0 + c, FACE_MAX);
applied = u >= 0.66;
shift   = PITCH * (n + ease(0.86,1.0));
STACK   = (SHEETS - n - (applied ? 1 : 0)) * PAPER_T;
glue_h  = u < 0.24 ? max(0, min(rz, TOP) - Z0) : TOP - Z0;
theta   = atan((ARM0 + c - PY) / (PIN_Z - PZ));

// ---------- helpers ----------
module box(x0,x1,y0,y1,z0,z1) translate([x0,y0,z0]) cube([x1-x0,y1-y0,z1-z0]);
module xcyl(x0,x1,y,z,r) translate([x0,y,z]) rotate([0,90,0]) cylinder(r=r,h=x1-x0);
module zcyl(x,y,z0,z1,r) translate([x,y,z0]) cylinder(r=r,h=z1-z0);

// ---------- fixed frame ----------
module frame(){
  color("DimGray"){
    for(s=[-1,1]) scale([s,1,1]){
      box(120,180,-250,-30,0,16);              // side skid
      box(152,168,-30,-6,0,16);                // wall arm
      zcyl(145,-215,16,PIN_Z,6);               // rear rail post
      box(139,151,-71,-65,16,PIN_Z+6);         // front rail post
      box(154,166,PY-12,PY+12,16,PZ);          // pivot bearing
    }
    box(-180,180,-250,-225,0,16);              // rear tie
    box(-120,120,-40,-30,0,16);                // front tie
  }
  color("Black") for(x=[-160,160]) box(x-12,x+12,-6,0,0,24);   // wall bumpers
  color("Silver") for(s=[-1,1]) scale([s,1,1]){
    box(141,149,-218,-68,PIN_Z-4,PIN_Z+4);     // horizontal slide rail
    zcyl(128,RY,16,465,4);                     // roller guide rod
  }
}

module glue_trough(){
  color("SteelBlue") {
    difference(){
      box(-100,100,RY-20,RY+20,74,96);
      box(-97,97,RY-17,RY+17,78,100);
    }
    for(x=[-90,90]) box(x-5,x+5,RY-5,RY+5,10,74);
    box(-120,120,RY-5,RY+5,8,16);
  }
  color("Gold",0.8) box(-97,97,RY-17,RY+17,78,86);
}

// ---------- glue roller, sliders, cords and pull bar ----------
module glue_roller(){
  color("Goldenrod") xcyl(-95,95,RY,rz,RR);
  color("Silver") xcyl(-128,128,RY,rz,4);
  color("DarkSlateBlue") for(x=[-128,128]) box(x-6,x+6,RY-8,RY+8,rz-12,rz+12);
}
module cords(){
  kz = 440 - (rz - PARK);                      // pull bar moves opposite
  color("Black") for(x=[-122.5,122.5]){
    zcyl(x,RY,rz+12,465,1);
    translate([x,RY,465]) rotate([90,0,0]) cylinder(r=1,h=RY+230);
    zcyl(x,-230,kz,465,1);
    for(y=[RY,-230]) xcyl(x-3,x+3,y,462,6);
  }
  color("Firebrick") xcyl(-134,134,-230,kz,7);
  color("DimGray") for(s=[-1,1]) scale([s,1,1]) { zcyl(142,-236,16,468,4); box(122,142,-238,-232,458,466); }
}

// ---------- sliding cassette ----------
module cassette_body(){
  color("SlateGray", A) {
    for(s=[-1,1]) scale([s,1,1]){
      box(106,110,ARM0-8+c,-85+c,142,455);                 // side plate
      box(110,141,ARM0-6+c,ARM0+6+c,PIN_Z-6,PIN_Z+6);      // arm
      box(137,153,ARM0-12+c,ARM0+12+c,PIN_Z-10,PIN_Z+10);  // slide block
    }
    box(-106,106,-146+c,-85+c,146,Z0);                     // magazine floor
    box(-106,106,-150+c,-146+c,146,455);                   // back plate
  }
  color("Silver") for(s=[-1,1]) xcyl(s>0?153:-178, s>0?178:-153, ARM0+c, PIN_Z, 4); // lever pins
}
module follower(){      // spring plate that keeps the front sheet against the tabs
  back = face - STACK - 3;
  color("SeaGreen") {
    box(-104,104,back,back+3,152,445);
    box(-20,20,back,back+3,445,466);                        // loading pull tab
  }
  color("Silver") for(x=[-60,60], z=[220,380])              // light springs
    translate([x,-146+c,z]) rotate([-90,0,0]) cylinder(r=7,h=back-(-146+c));
}
module stack(){
  color("WhiteSmoke", SEE_THROUGH ? 0.45 : 1) box(-W/2,W/2,face-STACK,face-0.3,Z0,Z0+H);
  // glue film on the back of the front sheet
  if(!applied && glue_h > 0)
    color("Gold",0.85) box(-95,95,face-0.3,face,Z0,Z0+glue_h);
}
module corner_tabs(){
  color("OrangeRed") for(s=[-1,1], top=[0,1])
    translate([0,0,top ? Z0+H : Z0]) scale([s,1,top ? -1 : 1]){
      translate([W/2,face+0.6,0]) rotate([90,0,0])
        linear_extrude(0.6) polygon([[0,0],[-9,0],[0,9]]);
      box(W/2,W/2+1,-85+c,face+0.6,0,9);                   // spring finger
    }
}
module cassette(){ cassette_body(); follower(); stack(); corner_tabs(); }

// ---------- U-lever (both sides, so the cassette stays square) ----------
module lever(){
  color("Silver") xcyl(-180,180,PY,PZ,6);                  // pivot shaft
  translate([0,PY,PZ]) rotate([-theta,0,0]){
    color("DarkOrange") for(x=[-172,172]) difference(){
      box(x-5,x+5,-9,9,-10,LEVER);
      box(x-8,x+8,-4.5,4.5,230,256);                       // pin slot
    }
    color("Black") xcyl(-177,177,0,LEVER,10);              // hand grip
  }
}

// ---------- wall and the printed advert ----------
module wall(){ color([0.82,0.76,0.68]) box(-230,230+3*PITCH,0,10,0,520); }
module advert(){
  // seen from the machine side (-Y)
  color("White") box(-W/2,W/2,-0.5,0,Z0,Z0+H);
  color("Crimson") box(-90,90,-0.7,-0.5,Z0+210,Z0+275);
  color("White") translate([0,-0.7,Z0+232]) rotate([90,0,0])
    linear_extrude(0.2) text("YOUR AD", size=28, halign="center");
  color("Navy") for(i=[0:3]) box(-80,80,-0.7,-0.5,Z0+50+i*35,Z0+62+i*35);
}

module machine(){ frame(); glue_trough(); glue_roller(); cords(); lever(); cassette(); }
module scene(){
  if(SHOW_WALL) wall();
  for(i=[0:2]) if(i<n || (i==n && applied)) translate([i*PITCH,0,0]) advert();
  translate([shift,0,0]) machine();     // drawn last for transparency
}

if(VIEW=="assembly") scene();
if(VIEW=="section") difference(){        // right-hand half removed
  scene();
  box(20,500,-500,100,-50,700);
}
if(VIEW=="exploded"){
  frame();
  translate([0,90,-10]) glue_trough();
  translate([0,170,0]) glue_roller();
  translate([0,0,230]) cassette();
  translate([260,0,0]) lever();
}
