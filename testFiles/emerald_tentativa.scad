

module emerald(pos=[0,0,0]){
    translate(pos)
        color("green")
            difference(){
                sphere(d=10,$fn=6);
                translate([0,0,5])
                    cube([10,10,5], center=true);
                translate([0,0,-2.5])
                    cube([10,10,5], center=true);
                
            }
}

for(i=[0:4:64]){
    emerald([i+3.5,i+0.25,0]);
    
}
