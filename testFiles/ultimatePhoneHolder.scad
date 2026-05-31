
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

sphereRadius = 5;
n_of_dents = 6;
cube_size = n_of_dents * sphereRadius*2;


//difference() {
//    cube([20,10,10]);
//    
//    rotate([0,0,90])
//        translate([sphereRadius, 0, -1])
//            cylinder(r=sphereRadius, h=12, $fn=32);
//    
//}

// Simple gear dent example in OpenSCAD

gear_teeth = 18;      // number of teeth
outer_radius = 10;    // gear outer radius
inner_radius = 20;    // gear inner radius
tooth_depth = 5;      // how far teeth stick out
dent_width = 6;       // width of dent

overall_width=8;

module quarter_gear() {
    for (i = [0 : gear_teeth - 1]) {
        rotate(i * 360 / gear_teeth)
            translate([inner_radius, 0])
                square([tooth_depth, 4], center = true);
    }
}

module one_dent() {
    translate([inner_radius, 0])
        square([tooth_depth-0.5, 3.5], center = true);
}

module gear(thickness=overall_width, draw_dents=true) {
    linear_extrude(height = thickness,convexity=2)
    difference() {
        intersection() {
            // Gear body
            rotate([0,0,45]) {
                union() {
                    // Base circle
                    circle(r = inner_radius, $fn = gear_teeth);
                    
                    // Dents
                    if (draw_dents)
                        quarter_gear();
                    else 
                        one_dent();
                }
            }
            // Dent cutout
            translate([0,0])
                square(inner_radius+dent_width);
        };
        
        circle(15, $fn=gear_teeth);
    }
}

module outer_lock_gear() {
    difference() {
        rotate_extrude(angle=89.9, convexity=2)
            translate([16,1,20])
                square([10,9]);
        
        gear(11);
        
        translate([15,-1])
            cube([15,1.1,10]);
    }
}

module inner_support() {
    gear(draw_dents=false);
}



module outer_support() {
    
    translate([22.6,-10,1])
        cube([3.4,40,9]);
    
    translate([22,-10,1])
        cube([3.4,10,9]);
    outer_lock_gear();
}



translate([0,0,-10])
    inner_support();

outer_support();




//linear_extrude(height = 8)
//    translate([-10,14.75,0]) square([10,6]);



