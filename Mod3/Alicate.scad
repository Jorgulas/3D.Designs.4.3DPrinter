bit_color_height = 25;


scale_surface = 0.01 * bit_color_height;
compatible_subtractions = [-10,-1];


sl = [2,2,10.7];
sh = [10 * -10 * scale_surface, 10 * scale_surface * scale_surface];

module file () {
    mirror([1,0,0])
    surface(file="sla.png", invert=true, center=true, convexity=1);
}

module hole_def(r=30, h=bit_color_height) {
    cylinder(h=h,r=r, center=true, $fn=128);
}

module desenho_gimp() {
    // The scissors have around ~10.71 height
    // which means one on top of each other = ~21.42 total height
    
    // Fixed translation values for centering
    // dx: 55.0704  dy: -0.070438  dz: 0
    // dx: 1.07044  dy: 54.0704  dz: 0
    translate([-56.475,-35])
    difference() {
        scale([1,1,scale_surface])
        file();

        color ("gray")
        translate([0,0, sh[0]]) cube ([1000, 1000, sl[0]], center=true);
        
        color ("pink")
        translate([0,0, sh[1]]) cube ([1000, 1000, sl[1]], center=true);
        
        color ("pink")
        translate([0,0, -8]) cube ([1000, 1000, sl[2]], center=true);
        
    }
}


module alicate() {
    
    difference() {
        desenho_gimp();
        
        color("blue")
        translate([-170,0,-bit_color_height/2])  // = 12.5
        hole_def();
        
        color("green")
        translate([0,-93,-bit_color_height/2-15]) // = 14.5,since 13.51 is the limit
        hole_def();
    }
  
    translate([0,0,-bit_color_height*1.15])  // z = 13.5 (touching 'gimp's ground
    hole_def(r=29.9, h=29);                  // height = 25
    

}


alicate();


