

module emerald(coords=[0,0,0]){
    height=0.4;
    diametro = 10;
    translate(coords){
        scale([1,1.5,height]){
            difference(){
                sphere(d=diametro, $fn=6);
                translate([0,0,2.5])
                    cube([diametro,diametro, diametro/2], center=true);
            }
        }
    }
}

for(i=[0:10]){
    r_i= i%2==0 ? -1: 1;
    for(j=[0:10]){
        r_j= j%2==0 ? -1: 1;
        slide=[i*pair*-r,j*pair*-r,0];
        echo(slide);
        translate(slide)
            emerald([pair*i*-r,pair*j*r,0]);
        
        
    }
    

    
}
