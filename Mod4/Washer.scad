// Washer.scad
// Optimized Code

$fn = 128; // 

// --- Parameters ---
thickness = 5.3;
altura = 18;
p_maior = 20;
p_menor = 10;
ondulacoes = 100; // flutes
res = 0.7; // depth resolution
centro = 2;
ratio = 0.6;
// adjustment calculation to handle ratio offsets
adjustment = (abs(ratio - 0.5)) * 10 * 0.5; 

// --- Helper Functions ---

function pudding_profile(r, flutes, depth, steps=200) =
    [ for (i=[0:steps-1])
        let(angle = i * 360 / steps)
        let(rad = r + depth * cos(angle * flutes))
        [rad * cos(angle), rad * sin(angle)]
    ];

// --- Modules ---

module pudding(r1, r2, h, flutes, depth, inverted=false) {
    step = 0.1; 
    
    // Elliptical easing function for 90-degree round over
    function get_radius(z) = inverted 
        ? r1 + (r2-r1) * sqrt(1 - pow(z/h, 2)) 
        : r2 + (r1-r2) * sqrt(1 - pow(z/h, 2));

    for (z=[0:step:h-step]) {
        rad_bot = get_radius(z);
        rad_top = get_radius(min(z+step, h));
        
        hull() {
            translate([0,0,z])
                linear_extrude(height=0.1)
                polygon(pudding_profile(rad_bot, flutes, depth));
                
            translate([0,0,z+step])
                linear_extrude(height=0.1)
                polygon(pudding_profile(rad_top, flutes, depth));
        }
    }
}

module washer_hull() {
    difference() {
        // Outer Body
        pudding(r1=p_maior, r2=p_menor, h=altura, flutes=ondulacoes, depth=res);

        difference() {
            union() {
                // Inner Funnel
                translate([0,0,altura*ratio + adjustment])
                pudding(r1=p_menor+3, r2=centro, h=altura*(1-ratio), flutes=ondulacoes, depth=res, inverted=true);

                // Center Cap
                translate([0,0,altura*ratio + adjustment])
                mirror([0,0,1])
                pudding(r1=centro, r2=0, h=2, flutes=ondulacoes, depth=res);
            }
            
            
        }
    }
}

module pipe_elbow(r_bend=6) {
    rotate_extrude(angle=90)
    translate([r_bend, 0, 0])
    difference() {
        circle(r=4);
        circle(r=3);
    }
}

module center_holes() {
     for(i=[0:30:360]) {
          translate([0,0,2])
          rotate([0,0,i])
          translate([3, -0.5, 0])
          cube([p_menor*0.8, 1, altura]);
     }
}

module side_holes() {
     rotate([0,0,5])
     for(i=[0:10:310]) {
          translate([0,0,altura*1.5]) 
          rotate([0,45,i])
          translate([p_maior, -altura*0.5, 0])
          cylinder(h=6, r=0.3, $fn=8);
     }
}

module washer() {
     // Pipe connection parameters
     pipe_y_end = -16;
     elbow_z = 7.9;

     // Elbow Connection
     translate([p_menor+1, pipe_y_end, elbow_z])
     rotate([90, 0, -90]) 
     pipe_elbow();
     
     difference () {
          difference() {
               union() {
                    washer_hull();
                    
                    // Horizontal pipe
                    translate([p_menor+1, 0, altura-4.1])
                    rotate([90, 0, 0])
                    cylinder(h=abs(pipe_y_end), r=4);     
                    
                    // Vertical pipe
                    translate([p_menor+1, -altura-4 ,altura/2-1])
                    rotate([180, 0, 0])
                    cylinder(h=altura/2-1, r=4);
               }

               // Hollow channels
               
               // Horizontal
               translate([p_menor+1, 0.1, altura-4.1])
               rotate([90, 0, 0])
               cylinder(h=abs(pipe_y_end)+0.2, r=3);     

               // Vertical
               translate([p_menor+1, -altura-4, altura/2+1])
               rotate([180, 0, 0])
               cylinder(h=altura/2+2, r=3);
               
               // Cleanup internal intrusions
               translate([0,0,-thickness])
               resize([0,0,altura+5])
               washer_hull();
          }

          center_holes();
          side_holes();
     }
}

mirror([0,0,1])
scale([3.5,3.5,3.5])
washer();
