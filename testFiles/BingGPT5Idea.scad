
// =============================
// Möbius Cradle Phone Holder
// Supportless, single print
// =============================

// =====================================
// Supportless Angled Cradle Phone Holder
// Single print, no supports required
// =====================================

/* ---------- Parameters ---------- */
phone_width       = 75;   // mm: phone width
phone_thickness   = 10;   // mm: phone thickness
case_slop         = 2;    // mm: extra clearance left/right
back_angle        = 65;   // degrees: tilt of backrest from the bed
back_height       = 110;  // mm: backrest height
base_thickness    = 6;    // mm
plate_thickness   = 5;    // mm: backrest plate thickness
lip_height        = 10;   // mm: front lip height
lip_depth         = 20;   // mm: front lip depth
lip_chamfer       = 6;    // mm: chamfer to avoid overhangs
base_radius       = 22;   // mm: base end fillet radius
base_extra_width  = 24;   // mm: extra width beyond phone
rail_height       = 6;    // mm: small side rails to prevent slide
rail_thickness    = 2.5;  // mm
rail_inset        = 2;    // mm: inset from edge
cable_notch_w     = 16;   // mm
cable_notch_d     = 8;    // mm (into the lip)
$fn = 96;

/* ---------- Derived ---------- */
hold_width = phone_width + case_slop;
base_width = hold_width + base_extra_width;

/* ---------- Main ---------- */
module phone_holder() {
    union() {
        base_plate();
        backrest();
        front_lip();
        side_rails();
    }
}

/* ---------- Base: wide, rounded, prints flat ---------- */
module base_plate() {
    hull() {
        translate([ base_width/2 - base_radius, 0, 0 ])
            cylinder(h = base_thickness, r = base_radius);
        translate([ -base_width/2 + base_radius, 0, 0 ])
            cylinder(h = base_thickness, r = base_radius);
    }
}

/* ---------- Backrest: true rotation around the bottom edge ---------- */
/* Rotates the plate about X at y=0 so it leans back supportlessly */
module backrest() {
    // Position the “hinge line” at y=0, bottom at z=base_thickness
    translate([ -hold_width/2, 0, base_thickness ])
        rotate([ -back_angle, 0, 0 ])
            cube([ hold_width, plate_thickness, back_height ]);
}

/* ---------- Front lip: chamfered wedge (no overhangs) with cable notch ---------- */
module front_lip() {
    // Build a right-triangle prism lip and subtract a centered cable notch
    difference() {
        // Lip wedge created by linear_extrude of a triangle profile
        translate([ -hold_width/2, 0, 0 ])
            linear_extrude(height = base_thickness + lip_height, center = false)
                polygon(points = [
                    [0,            0],
                    [hold_width,   0],
                    [hold_width,   lip_depth],
                    [0,            lip_depth - lip_chamfer] // chamfered top face
                ]);

        // Cable notch centered along width, carved into the front
        translate([ -cable_notch_w/2, -0.01, 0 ])  // -0.01 to guarantee clean boolean
            cube([ cable_notch_w, cable_notch_d + 0.02, base_thickness + lip_height ]);
    }
}

/* ---------- Side rails: low ribs near the bottom to stop lateral slide ---------- */
module side_rails() {
    // Rails follow the same rotation as the backrest but live low, where the phone touches
    rail_len = 40;         // how far up along the back they run
    rail_z   = base_thickness + 8; // starting height from the bed

    for (side = [-1, 1]) {
        translate([ side*(hold_width/2 - rail_inset - rail_thickness), 0, rail_z ])
            rotate([ -back_angle, 0, 0 ])
                cube([ rail_thickness, plate_thickness, rail_len ]);
    }
}

/* ---------- Render ---------- */
phone_holder();