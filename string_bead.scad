string_diam = 1.8;

center = [0, 0];

angle = 45;
distance = 3;

width = 8;
height = 7;
depth = 4;

left = [-distance * cos(angle), distance * sin(angle)];
right = [distance * cos(angle), distance * sin(angle)];
sink = [-width / 2, 0];


$fn = 10;

module block() {
  translate([-width/2, -height/2]) {
    cube([width, height, depth], false);
  }
}

module drills() {
  cylinder(h = depth + 0.1, d = string_diam, center = false);
  translate(left) {
    cylinder(h = depth + 0.1, d = string_diam, center = false);
  }
  translate(right) {
    cylinder(h = depth + 0.1, d = string_diam, center = false);
  }
}

module carves() {
  // bottom cutout
  translate([left.x, left.y, 0]) {
    length = 2 * distance * cos(angle);
    translate([0, -string_diam/2, 0]) {
      cube([length, string_diam, string_diam], false);
    }
  }
  
  // top - center to left
  translate([left.x, left.y, depth]) {
    rotate([0, 0, -angle]) {
      translate([0, -string_diam/2, -string_diam]) {
        cube([distance, string_diam, string_diam], false);
      }
    }
  }
  
  // top - right to sink
  translate([right.x, right.y, depth]) {
    a = atan((right.y - sink.y)/(right.x - sink.x));
    l = 20;
    rotate([0, 0, 180 + a]) {
      translate([0, -string_diam/2, -string_diam]) {
        cube([l, string_diam, string_diam], false);
      }
    }
  }
}

module body() {
  difference() {
    block();
    drills();
    carves();
  }
}


minkowski() {
  body();
  sphere(r = 0.2);
}