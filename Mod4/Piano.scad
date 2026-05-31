_ = 0; // for better readability

// print, mounted, lifted, hammer, wippen, jack, support, key
assembly_mode = "lifted";

pin_freedom_ratio = 0.92;

keys_len = 25; // 25 key + 100 body
keys_len_body = 100;
keys_width = 5;
keys_height = 6;

dark_key_offset = [keys_width/2,keys_len/4,keys_height/2];

thickness = 30/100;
besel_modifier = 1.1;

scale_meter = 1/100; // 1 meter = 100 cm
pla_kg_per_m3 = 1250; // 1250 kg/m3

// 1.25 g/cm3 = 1250 [kg/m3] * 1000 [g/kg] * (1/100)^3 [m3/cm3]
pla_grams_per_cm3 = pla_kg_per_m3 * 1000 * pow(scale_meter, 3); 


// !!! Global Width for printing !!!
part_width = 20;
pin_thickness = 3;

// Module selection logic
module print_module() {
    if      (assembly_mode == "hammer" ) print_hammer();
    else if (assembly_mode == "wippen" ) print_wippen();
    else if (assembly_mode == "jack"   ) print_jack();
    else if (assembly_mode == "support") print_back_mount();
    else if (assembly_mode == "key"    ) print_white_key();
    else if (assembly_mode == "mounted") action_assembly();
    else if (assembly_mode == "lifted" ) action_assembly();
    else if (assembly_mode == "print"  ) printed_assembly();
    
    else action_assembly();
}

print_module();

// image resolution reference
mount_ref = [400,317];
/* //image : 400x317
    color("pink")
    rotate([90,_,_])
    surface(file="slatefrombesiege_simple.png", invert=true); 
*/


// total weight
tt_weight = _;

function is_left_dark_key(i)   = i == 0 || i == 4 || i == 5;
function is_right_dark_key(i)  = i == 2 || i == 7;

function calculate_key_dip(i) = is_left_dark_key(i) ? -1 : is_right_dark_key(i) ? +1 : _;

module dark_key(extra_cut=0) {
	color("#303030")
	
    cube([keys_width/2+extra_cut, keys_len+extra_cut, keys_height+extra_cut]);
}


// --- Action Mechanism Constants (Schematic alignment) ---
pin_extension_perc = 1.3; // percentage of extension
pin_radius = pin_thickness * pin_freedom_ratio;


// -------------------------
// ----- Helper Modules ----
// -------------------------
module profile_shape(points, thickness=part_width) {
    linear_extrude(height=thickness) 
    polygon(points);
}

module bearing_pin(pin_height=5) {
    color("silver") 
    translate([_, _, -pin_height]) 
    cylinder(h=part_width*3, r=pin_thickness, $fn=32);
}

module pin() {
    color("silver")
    rotate([-90,_,_]) 
    cylinder(h=part_width*pin_extension_perc, r=pin_radius, $fn=32);
}

// -------------------------
// --- Component Modules ---
// -------------------------

// ------------
// -- Hammer --
// ------------
module hammer() {
    shank_len = mount_ref[0]/2.26;
    white_head_height = 47;
    white_head_diameter = white_head_height * 3/4;
    pin_height = 5;
 
    // 1. Hammer Butt
    color("#8B4513")
    difference() {
        translate([-5, _, -pin_height/2]) 
        cube([10, part_width, 10]);

        translate([_,_, pin_height/2]) 
        rotate([-90, _, _])
        bearing_pin(pin_height);
    }
    
    // 2. Shank
    color("#8B4513")
    translate([5, _, _])
        cube([shank_len, part_width, pin_height]);
        
    // 3. Hammer Head
    color("white") 
    translate([shank_len + pin_height, _, white_head_height/2]) 
    resize([white_head_diameter, part_width, white_head_height])
        rotate([-90,_])
        cylinder(r=1, $fn=20);
    
    // 4. Knuckle
    knuck_radius = 20;
    translate([93, _, _])
        difference() {
            color("red")
            translate([0, part_width, pin_height])
                rotate([90,_])
                cylinder(h=part_width, r=knuck_radius, $fn=32);

            translate([-knuck_radius, -0.5, _])
                cube([knuck_radius*2,part_width+1, knuck_radius*2]);
        }
}

// ----------
// -- Jack --
// ----------
j_color = "#d49b66";
pin_height = 5;
j_width = 12;

module upper_half() {
    u_ratio = 0.19;
    color(j_color)
    translate([_,_,j_width/2-1])
    union() {
        cube([j_width, part_width, mount_ref[1]*u_ratio-j_width/2]);

        translate([pin_height+1,_,mount_ref[1]*u_ratio-j_width/2])
        rotate([-90, _, _])
        cylinder(h=part_width, r=j_width/2, $fn=16);
    }
}

module lower_half() {
    l_ratio = 0.125;
    color(j_color)
    translate([pin_height/2-1.4,_,1.6])
    hull() {
        translate([j_width/2-pin_thickness, _ , j_width/2])
        rotate([-90, -7, _])
        cylinder(h=part_width, r=j_width/2, $fn=16);

        translate([mount_ref[0]*l_ratio-pin_height/2 ,_, pin_height+1])
        rotate([-90, _, _])
        cylinder(h=part_width, r=j_width/2, $fn=16);
    }
}

module snap_in() {
    rotate([_,45])
    translate([-1,_,-8])
    union() {
        resize([2,_,12])
        upper_half();
        
        resize([5,_,2])
        translate([2,_,-2])
        lower_half();
    }
}

jack_pos = [mount_ref[0]*0.632, _, mount_ref[1]*0.43];
pin_shift = [pin_radius,-1, j_width/2];
module jack() {
    
    union() {
        upper_half();
        translate([2,_,-2])
        lower_half();
    }

    //translate(pin_shift)
    //rotate([-90, _, _])
    //bearing_pin();

    snap_in();
}

// ------------
// -- Wippen --
// ------------
module wippen(own_pos = [_,_,_]) {
    w_color = "#99724e";
    wippen_width = 14;
    wippen_arm_len = 54;

    module middle_joint() {
        translate([wippen_arm_len, _ ])
        rotate([-90, _, _])
        cylinder(h=part_width, r=wippen_width/2, $fn=4);
    }
    
    // Left part
    color(w_color)
    difference() {
        hull() {
            rotate([-90, _, _])
            cylinder(h=part_width, r=wippen_width/2, $fn=16);
            
            middle_joint();
        }

        rotate([-90,_,_])
        bearing_pin();
    }

    // Right part
    color(w_color)
    difference() {
        hull() {
            translate([wippen_arm_len-8, _, -wippen_width/2])
            cube([14, part_width, wippen_width]);

            translate([wippen_arm_len, _, -wippen_width-5])
            cube([28, part_width, wippen_width]);
        }

        

        rotate([_, -3])
        translate(jack_pos - own_pos)
        rotate([_,-2])
        resize(_,part_width+5)
        
        snap_in();
    }

    // Top part
    color(w_color)
    hull() {
        translate([-1, _, _])
        middle_joint();

        translate([wippen_arm_len-1, _, 20])
        rotate([-90, _, _])
        cylinder(h=part_width, r=wippen_width/2, $fn=16);
    }

    
}

// --------------------
// -- Let Off Button --
// --------------------
module let_off_button() {
    color("red")
    rotate([-90, _, _])
        cylinder(h=part_width*pin_extension_perc, r=6, $fn=16);
}

// ------------------
// -- Key Geometry --
// ------------------
key_total_len = 180; // Extended to 180 to reach back check pos 
pivot_x = 155; // Balance pin pos
module balance_mount() {
    b_color = "#99724e";
    b_size = 16;
    rotate([-90,_,_])
    color(b_color)
    cylinder(h=part_width, r=b_size, $fn=16);
}

// -----------
// --- Key ---
// -----------
module white_key_flat(i) {
    k_color = "#99724e";
    subtraction_perc = 0.80;
    _i = 1;
    difference() {
        union() {
            // Main stick
            color(k_color)
            cube([mount_ref[0]*0.87, part_width, mount_ref[1]*0.075]);
            
            // Key Front (Dip)
            color("#fffff0")
            translate([_, _, _])
                cube([100, part_width + calculate_key_dip(_i), mount_ref[1]*0.075+1]);
                
            // Capstan (Driver)
            color("gold")
            translate([mount_ref[0]*0.625, _, mount_ref[1]*0.075]) {
                cube([12, part_width, 25]);

                translate([6, _, 25])
                rotate([-90, _, _])
                cylinder(h=part_width, r=12/2, $fn=16);
            }
            
            // Balance Mount
            translate([pivot_x, _, 5])
            balance_mount();
        }

        translate([5, -1, -1])
        cube([mount_ref[0]*0.44*subtraction_perc-6, part_width+2, mount_ref[1]*0.075*subtraction_perc]);


        translate([pivot_x + 15, -1, -1])
        cube([mount_ref[0]*0.54*subtraction_perc-6, part_width+2, mount_ref[1]*0.075*subtraction_perc]);
        
        // Balance Pin Hole
        translate([pivot_x, -1, -7])
            #pin();
    }
}

// --------------------
// --- Balance Rail ---
// --------------------
module balance_rail_flat() {
    rgb_brf = "#4d4d4d";
    shift = 3;
    distance = 271 + shift;
    length = 80;
    
    h = 3;
    key_stop = 25;
    offset_from_ground = key_stop+12;
    
    // A simple block to hold the key pivot
    color(rgb_brf)
    translate([_,part_width*pin_extension_perc+1,_])
    rotate([90]) 
    hull() {
        profile_shape([[shift, offset_from_ground], 
            [ distance+length, offset_from_ground], 
            [ distance+length, key_stop*2]],
            part_width*pin_extension_perc+1);
        
        translate([_,offset_from_ground-h])
        cube([distance+length, h, part_width*pin_extension_perc+1]);
    }
}

// ------------------
// --- Back Mount ---
// ------------------
module back_mount() {

    wall_thick_perc = 0.2;

    // Holder
    module holder(size=10) { // Default radius : 10
        translate([_,part_width*wall_thick_perc-1])
        rotate([90])
        cylinder(h=part_width*wall_thick_perc,r=size);
    }

    // attach jack's let off
    translate([mount_ref[0]*0.755, _, mount_ref[1]*0.505])
        let_off_button();
        
    color("pink") {
        
        // attach balance rail
        translate([_,-1])
            balance_rail_flat();

        // -- holders
        translate([mount_ref[0]*0.755,_,mount_ref[1]*0.18 -7])
            hull () {
                // jack holder
                translate([_,_, mount_ref[1]*0.505 - mount_ref[1]*0.18 +7]) // subtract Z
                holder();
                
                // key holder
                holder();
            }

        // -- jack holders
        translate([mount_ref[0]*0.474, _, mount_ref[1]*0.418])
            hull () {
                rotate([_,90])
                translate([_,_, mount_ref[1]*0.505 - mount_ref[1]*0.18 +7]) // subtract Z
                holder();
                
                holder();
            }
        
        
        hull () {
            // piano pin holder
            translate([mount_ref[0]*0.01 + pivot_x, _, mount_ref[1]*0.18 -10])
                rotate([_,30])
                holder($fn=6);
                
            // wippen pin holder
            translate([mount_ref[0]*0.474, _, mount_ref[1]*0.418])
                holder();

            // hammer pin holder
            translate([mount_ref[0]*0.474, _, mount_ref[1]*0.667+5/2])
                holder();
        }
        
        
        // -- Pins
        // key rotation
        translate([mount_ref[0]*0.01 + pivot_x, _, mount_ref[1]*0.18 -7])
            pin();
        // wippen
        translate([mount_ref[0]*0.474, _,mount_ref[1]*0.418])
            pin();
        // hammer
        translate([mount_ref[0]*0.474, _, mount_ref[1]*0.667+5/2])    
            pin();
    }
    
}

// ------------------------------------------------------------------------------------------------
// --- Assembly ---
// ------------------------------------------------------------------------------------------------
module action_assembly() {
// mounted module        

    // balance rail
    translate([_,-3])
    back_mount();
    

    // key
    translate([mount_ref[0]*0.01+0.165, 0.1, mount_ref[1]*0.19 - 0.196])
    rotate([_, 1.1])
        white_key_flat();
        
    // wippen
    wippen_cords = [mount_ref[0]*0.474,_,mount_ref[1]*0.418];
    translate(wippen_cords)
    rotate([_, 3])
        wippen(wippen_cords);
    
    // jack
    j_rotation = [_,-2,_];
    translate(jack_pos)
    rotate(j_rotation) 
        jack();
        
    // hammer
    translate([mount_ref[0]*0.474, _, mount_ref[1]*0.667])
    rotate([_, 8])
        hammer();
    
        
    // 5. String Line (Visual Target)
    color("gold") 
    translate([mount_ref[0]/2, 5/2, mount_ref[1]-26])  
    rotate([_, 90]) 
    cylinder(h=200, r=1);

}

// -------------------------
// --- Printing Assembly ---
// -------------------------

module print_back_mount() {
// support mount
    translate([_,35,1])
    rotate([90])
    back_mount();
}

module print_jack() {
// jack
    translate([200,-12])
    rotate([90]) 
        jack();
}

module print_wippen() {
// wippen
    wippen_cords = [mount_ref[0]*0.474,_,mount_ref[1]*0.418];
    rotate([-90])
    translate([50,-part_width,-35])
        wippen(wippen_cords,jack_pin_pos);
}

module print_hammer() {
// hammer
    translate([10,-20,part_width])
    rotate([-90,_,-50])
    hammer();
}

module print_white_key() {
// key
    translate([350,10])
    rotate([90,_,180])
    white_key_flat();
}


// print module
module printed_assembly() {
    print_hammer();
    print_back_mount();
    print_wippen();
    print_jack();
    print_white_key();
}



