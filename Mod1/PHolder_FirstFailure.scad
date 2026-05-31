
//// Parameters
//width = 100;       // total width of the polygon
//height = 50;       // height of the straight sides
//amp = 10;          // amplitude of the sine wave
//cycles = 2;        // number of sine wave cycles along the top
//steps = 100;       // resolution of the wave
//
//blend = 0.5; // 0 = pure sine, 1 = flat
//y = height + amp * ((1 - blend) * sin(...) + blend);
//
//
//// Generate top wave points
//top_points = [
//    for (i = [0 : steps])
//        [ i * width/steps,
//          height + amp * sin( i * cycles * 360 / steps ) ]
//];
//
//// Generate bottom edge points (straight line back to start)
//bottom_points = [
//    [width, 0],
//    [0, 0]
//];
//
//// Combine into polygon point list
//all_points = concat(top_points, bottom_points);
//
//polygon(points = all_points);

sphereRadius = 7;
n_of_dents = 6;
cube_size = n_of_dents * sphereRadius*2;


gear_teeth = 18;      // number of teeth
outer_radius = 15;    // gear outer radius
inner_radius = 20;    // gear inner radius
tooth_depth = 5;      // how far teeth stick out
dent_width = 6;       // outer width of dent

overall_width=13;

girth = 6;

// ----- Phone Group -----
module phone() {
    // My phone's sizes: 11.5 x 79.0 x 161.5 mm
    phone_sizes = [11.5, 79, 161.5];
    
    #
    color("#1a1a1a")
    translate([16,-10,phone_sizes[1]-phone_sizes[1]/4])
    rotate([-90,0,60])
        cube(phone_sizes);
}

// ------ Gear Group ------
// Module for Inner support
module quarter_gear() {
    for (i = [0 : gear_teeth - 1]) {
        rotate(i * 360 / gear_teeth)
        translate([inner_radius, 0])
            square([tooth_depth, 4], center = true);
    }
}

// Module for Outer support
module one_dent() {
    translate([inner_radius, 0])
        square([tooth_depth-0.5, 3.8], center = true);
}

module gear(
    thickness=overall_width, 
    draw_dents=true, 
    def_outer_size=outer_radius
) {
        // Defines height of 2D image
        linear_extrude(height = thickness, convexity=2) {
            
            // Inferior Edge
            rotate([0,0,-18])
            translate([15,-5,0])
                square([4.4,2]);
            
            // Upper Edge
            rotate([0,0,18])
            translate([-5,15,0])
                square([2,4.4]);
            
            // Whole Semicircle
            difference() {
                
                intersection() {
                    // Gear body
                    rotate([0,0,45])
                        union() {
                            // Base circle
                            circle(r = inner_radius, $fn = gear_teeth);
                            
                            // Teeth (6)
                            if (draw_dents)     quarter_gear();
                                
                            // Tooth (1)
                            else                one_dent();
                        }
                    
                    // Cutout to center of mass
                    rotate([0,0,-45])
                    translate([2,17,0])
                        // Center of mass is assumed has the center of the phone
                        square([50,25], center = true);
                    
                };
                
                circle(def_outer_size, $fn=gear_teeth);      
            }
        }
}

module outer_lock_gear() {
    // Create a thick circumfrence and subtract the gear dent
    difference() {
        // Circumfrence
        
        rotate_extrude(angle=91.9, convexity=2)
            translate([20,1,20])
                square([girth, overall_width]);
        
        // Gear
        gear(overall_width);
        
        // Z-Fighting extra subtraction  
        translate([15,-1])
            cube([15, 1.1, overall_width+1]);
    }
}

module inner_support() {
    
    // holder inner gear
    gear(draw_dents=false, def_outer_size=18);
}


module outer_support() {
    trans_drag = 0.3;
    trans_def = 14 + girth;
    
    // extra ground block
    translate([trans_def-trans_drag,-10,1])   
        cube([girth + trans_drag, 10, overall_width]);
    
    // horizontal pillar
    translate([trans_def+2.6,-10,1]) 
        cube([girth-2.6, trans_def+21.93, overall_width]);
    
    // vertical pillar
    translate([0.1, trans_def+5.9, 1]) rotate([0,0,-75]) 
        cube([girth-2.6, trans_def+3.3, overall_width]);
    
    outer_lock_gear();
        
}

//function hypothenuse(c1,c2) = sqrt(pow(c1,2)+pow(c2,2));


phone();

_scale = 2.5;

color("red")
translate([-20,7,2])
scale([_scale,_scale,_scale-0.20])
    inner_support();

translate([-15,15,-3.5])
color("green")
scale(_scale)
outer_support();




//linear_extrude(height = 8)
//    translate([-10,14.75,0]) square([10,6]);



