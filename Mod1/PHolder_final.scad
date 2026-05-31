

// ----- Phone Group -----
module phone() {
    // My phone's sizes: 11.5 x 79.0 x 161.5 mm
    phone_sizes = [11.5, 79, 161.5];
    
    translate([0,0,phone_sizes[1]/4])
    rotate([-90,0,60])
    cube(phone_sizes, center=true);
}


// ------ Gear Group ------
// General Width of EVERYTHING
OVERALL_WIDTH=13;

outer_radius = 15;    // gear outer radius
inner_radius = 20;    // gear inner radius

tooth_depth = 5;      // how far tooth stick out
nr_teeth = 18;        // number of teeth of full gear

// Module for Inner support
module quarter_gear() {
    for (i = [0 : nr_teeth - 1]) {
        rotate(i * 360 / nr_teeth)
        translate([inner_radius, 0])
            square([tooth_depth, 4], center = true);
    }
}

// Module for Outer support
module one_dent() {
    translate([inner_radius, 0])
        square([tooth_depth-0.2, 3.8], center = true);
}

module gear(
    thickness=OVERALL_WIDTH, 
    draw_dents=true, 
    def_outer_size=outer_radius
) {
	// Defines height of 2D image
	linear_extrude(height = thickness, convexity=4) {
		
		// Inferior and Upper Edge, respectively
		rotate([0,0, (draw_dents ? -45 : -60)+45]){
			rotate([0,0,-19]) translate([15,  -5]) square([4.4, 2]);
			rotate([0,0, 19]) translate([-5,15.2]) square([2, 4.4]);
		}
		
		// Whole Semicircle
		difference() {
			
			intersection() {
				// Gear body
				rotate([0,0,45]) 
				union() {
						// -- Base circle
						circle(r = inner_radius, $fn = 64);
						
						// -- Teeth to add/remove
						if (draw_dents) // Teeth (6) 
							quarter_gear();
						else // Tooth (1)
							one_dent();
				}
				
				// Cutout to center of mass (center of the phone)
				rotate([0,0, draw_dents ? -45 : -60]) translate([2,17,0])
				square([50,25], center = true);
			};
			
			circle(def_outer_size, $fn=64);      
		}
	}
}

width_gear = 6; // Whole width of the gear
module outer_lock_gear() {
    // Create a thick circumfrence and subtract the gear dent
	rotate([0,0,-3]) 
    difference() {
        // Circumfrence
        rotate_extrude(angle=95, convexity=4, $fn=64)
            translate([20, 1, 20])
            square([width_gear, OVERALL_WIDTH]);
        
        // Gear
        gear(OVERALL_WIDTH);
        
        // Z-Fighting extra subtraction 
        translate([15,-1])
        cube([15, 1, OVERALL_WIDTH+1]);
    }
}

module inner_support() {
    // holder inner gear
    gear(draw_dents=false, def_outer_size=18);
}


module outer_support() {
    offset_xtra = 3;
    trans_def = 14 + width_gear;
    loeb = 13; // length of extra block
    
    // extra ground block
    translate([trans_def-0.05, -loeb, 1])   
    cube([width_gear+0.05, loeb+3, OVERALL_WIDTH]);
    
    // horizontal pillar
    translate([trans_def+offset_xtra, -loeb, 1]) 
    cube([width_gear-offset_xtra, 2*loeb + 6*offset_xtra + 1, OVERALL_WIDTH]);
    
    
    // repair angle connection with ground block for "beauty"
    rotate_extrude(angle=15, $fn=64)
    translate([20,1])
    square([1,OVERALL_WIDTH-1]);
    
    outer_lock_gear();
}
// --- Fim de Gear Module --

// Ajuste de escala do objeto perante o mundo real
_scale = 2.6;

// -- Modulo Puramente para Apresentação --
module phone_on_stand(x=0) {
    // posições e angulos do telemóvel a corresponder à posição (position_snapped)
	phone_snapped=[[[-19,52],[0,0,-40]],
					[[-32,49],[0,0,-20]],
					[[-41,40],[0,0,0]],
					[[-49,29],[0,0,20]]];

	// angulos possiveis 20, 40, 60 e 80 graus
	angles_snapped=[[0,0,-23],[0,0,-3],[0,0,17],[0,0,37]];
    
    // posicao encaixada da parte assentada
	position_snapped=[[-15,15,0], [-15,15,-3.5]];
    
//  --- Positions to print
	position_print=[[-20,8,1.7], position_snapped[1]];
	
//  --- Mostrar Telémovel no devido angulo	
//	translate(phone_snapped[x][0])
//	rotate(phone_snapped[x][1])
//	phone();
    
//  --- Mostrar Telémovel no devido ângulo `angles_snapped[x]`
	color("#777777")
	translate(position_print[0]) // Padrão para impressão é `position_print[0]`
	rotate(angles_snapped[x])
	scale([_scale,_scale,_scale-0.20])
	inner_support();
	
//  --- Estático, sempre em position_print[1]
	translate(position_snapped[1])
	color("#eeeeee")
	scale(_scale)
	outer_support();
}

// Mudar valor v para alterar o ângulo do telefone
phone_on_stand(2);

