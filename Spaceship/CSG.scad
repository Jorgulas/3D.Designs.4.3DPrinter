//
// Parametric Spaceship — OpenSCAD
// by ChatGPT (pt-PT friendly comments)
//
// Tweak the parameters below to reshape the ship.
//-------------------------------------------------

$fn = 32;                // Smoothness for spheres/cylinders
ship_scale = 1.0;        // Global scale

// Main proportions
len_nose   = 24 * ship_scale;
len_body   = 70 * ship_scale;
len_tail   = 20 * ship_scale;

r_body_front = 9 * ship_scale;
r_body_rear  = 8 * ship_scale;
r_tail_end   = 4 * ship_scale;

wing_thickness = 2 * ship_scale;
fin_thickness  = 2 * ship_scale;

// Engine params
engine_len = 18 * ship_scale;
engine_r   = 3 * ship_scale;

// Canopy params
canopy_r     = 8 * ship_scale;
canopy_pos_x = len_nose + 20 * ship_scale;
canopy_pos_z = 6 * ship_scale;

// Greebles (surface detail)
greeble_count = 18;
greeble_seed  = 47;

//-------------------------------------------------
// Helpers
//-------------------------------------------------

module cyl_x(h, r1, r2) {
    // Cylinder oriented along +X
    rotate([0,90,0]) cylinder(h=h, r1=r1, r2=r2, center=false);
}

module capsule_x(r1, r2, len) {
    // Smooth transition between two radii along +X
    hull() {
        translate([0,0,0]) sphere(r=r1);
        translate([len,0,0]) sphere(r=r2);
    }
}

module nozzle_x(len=6*ship_scale, r_outer=5*ship_scale, r_inner=3.3*ship_scale) {
    // Simple flared nozzle
    difference() {
        cyl_x(len, r_outer, r_outer*0.85);
        translate([len*0.1,0,0]) cyl_x(len*1.2, r_inner, r_inner*0.8);
    }
}

module engine_nacelle(pos=[0,0,0], length=engine_len, r=engine_r) {
    translate(pos) {
        union() {
            color([0.75,0.75,0.80])
            hull() {
                sphere(r=r);
                translate([length,0,0]) sphere(r=r*0.95);
            }
            color([0.18,0.18,0.22])
            translate([length,0,0]) nozzle_x(len=3.5*ship_scale, r_outer=r*0.95, r_inner=r*0.6);
            color([0.18,0.18,0.22])
            translate([-2*ship_scale,0,0]) cyl_x(2*ship_scale, r*0.6, r*0.95); // intake bevel
        }
    }
}

module wing(side=1) {
    // side = +1 (right, +Y), -1 (left, -Y)
    wing_pts = [
        [0, 0],
        [32*ship_scale, 6*ship_scale],
        [56*ship_scale, 10*ship_scale],
        [58*ship_scale, 14*ship_scale],
        [14*ship_scale, 18*ship_scale],
        [0, 12*ship_scale]
    ];

    module wing_shape() {
        linear_extrude(height=wing_thickness, center=true)
            polygon(points=wing_pts);
    }

    // Position wings roughly mid-body
    x_root = len_nose + 26*ship_scale;
    y_off  = side * (r_body_front*0.9);

    translate([x_root, y_off, 0]) {
        color([0.60,0.65,0.70])
        if (side < 0) mirror([0,1,0]) wing_shape(); else wing_shape();
    }
}

module tail_fin(side=1) {
    // side = +1 top fin, -1 ventral fin (smaller)
    scale_factor = (side > 0) ? 1.0 : 0.7;
    isDown = (side > 0) ? 90 : 270;

    fin_pts = [
        [0, 0],
        [12*ship_scale, 0],
        [20*ship_scale, 12*ship_scale],
        [ 4*ship_scale, 22*ship_scale],
        [0, 16*ship_scale]
    ];

    base_x = len_nose + len_body + 4*ship_scale;

    translate([base_x, 0, 0]) {
        rotate([isDown,0,0]){
            color([0.62,0.67,0.72])
            scale([scale_factor, scale_factor, 1])
                linear_extrude(height=fin_thickness, center=true)
                    polygon(points=fin_pts);
            if (side < 0) mirror([0,0,1])
                scale([scale_factor, scale_factor, 1])
                    linear_extrude(height=fin_thickness, center=true)
                        polygon(points=fin_pts);
        }
    }
}

module canopy() {
    color([0.25,0.45,0.8, 0.65]) // translucent blue
    translate([canopy_pos_x, 0, canopy_pos_z])
        scale([1.1, 0.9, 0.6]) sphere(r=canopy_r);
}

module greebles(seed=greeble_seed, count=greeble_count) {
    // Small boxes along the spine for texture
    for (i = [0:count-1]) {
        x = len_nose + rands(6*ship_scale, len_body-10*ship_scale, 1, seed+i)[0];
        y = rands(-2*ship_scale, 2*ship_scale, 1, seed*2+i)[0];
        z = rands(4*ship_scale, 6*ship_scale, 1, seed*3+i)[0];

        sx = rands(1.2*ship_scale, 2.6*ship_scale, 1, seed*4+i)[0];
        sy = rands(0.8*ship_scale, 1.6*ship_scale, 1, seed*5+i)[0];
        sz = rands(0.5*ship_scale, 1.2*ship_scale, 1, seed*6+i)[0];

        color([0.45,0.48,0.52])
        translate([x, y, z]) cube([sx, sy, sz], center=true);
    }
}

//-------------------------------------------------
// Fuselage
//-------------------------------------------------
module fuselage() {
    color([0.70,0.73,0.78]) union() {
        // Nose
        translate([0,0,0]) cyl_x(len_nose, 0.1*ship_scale, r_body_front);

        // Main body (smooth)
        translate([len_nose, 0, 0]) capsule_x(r_body_front, r_body_rear, len_body);

        // Tail taper
        translate([len_nose + len_body, 0, 0]) cyl_x(len_tail, r_body_rear, r_tail_end);

        // Main rear nozzle
        color([0.18,0.18,0.22])
        translate([len_nose + len_body + len_tail, 0, 0]) nozzle_x(
            len=6*ship_scale,
            r_outer=(r_tail_end+1.0*ship_scale),
            r_inner=(r_tail_end*0.75)
        );
    }
}

//-------------------------------------------------
// Full Ship
//-------------------------------------------------
module spaceship() {
    // Build along +X; already oriented “forward”
    
translate([0,0,90])
    rotate([0,45,0])
        union() {
            fuselage();
            canopy();
            wing(+1);
            wing(-1);
            engine_nacelle([len_nose + 26*ship_scale, +14*ship_scale, -4*ship_scale]);
            engine_nacelle([len_nose + 26*ship_scale, -14*ship_scale, -4*ship_scale]);
            tail_fin(+1);
            tail_fin(-1);
            greebles();
        }
}

// Uncomment to put the ship on a simple stand

module stand() {
    translate([0,0,15]){
        color([0.15,0.15,0.17])
            translate([len_nose + 30*ship_scale, 0, -12*ship_scale])
                rotate([0,0,90])
                    cylinder(h=30*ship_scale, r=1.6*ship_scale);
        color([0.12,0.12,0.14])
            translate([len_nose + 15*ship_scale, 0, -13.6*ship_scale])
                cube([40*ship_scale, 28*ship_scale, 2*ship_scale], center=true);
    }
}

scale([3,3,3]) {
    spaceship();
    stand();
}
