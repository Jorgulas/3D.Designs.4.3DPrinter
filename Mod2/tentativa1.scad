
tri_diameter = 60;
vertical_size = (0.76*tri_diameter);
square_size = 15;
scl = 3;

module external_squares() {
    distance = (vertical_size - (square_size/2))/scl;

    coords = [
        [-1,-1], [0,-1], [1,-1],
        [-1, 0], [0, 0], [1, 0],
        [-1, 1], 		 [1, 1] // [0,1] is error
    ];

    for (c = coords) {
		
        j = c[0];  i = c[1];
        x = j * (distance);  y = i * (distance);
		
        rotation = 30 * (j + 1);

        shapes = (i==0 && j==0) ?
             [[ distance, -distance], [-distance, -distance]]
            : [[x,y]];

        for (s = shapes)
            rotate(rotation)
			translate(s)
			square(square_size/scl, center=true);
    }
}

nr_sides=3;
module triangle_holes() {
	scale([scl,scl])
	difference() {
		circle(d=tri_diameter,$fn=nr_sides);
		
		external_squares();
	}	
}

color("pink")
linear_extrude(height=360,center=true,twist=15*4,scale=2, $fn=128)
    triangle_holes();