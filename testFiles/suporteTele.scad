// Author: Tiago Charters
// Maintainer: Tiago Charters
// Copyright (c) - 2023 Tiago Charters de Azevedo (tiagocharters@nextp.pt)
// This program is free software; you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation; either version 3, or (at your option)
// any later version.

// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.

// You should have received a copy of the GNU General Public License
// along with this program; if not, write to the Free Software
// Foundation, Inc., 51 Franklin Street, Fifth Floor,
// Boston, MA 02110-1301, USA.
////////////////////////////////////////////////////////////

resolution=16;

phi=1.618;
b=100;
h=15*phi;
besel=0.1*h;
echo("////Besel: ", besel);

////////////////////////////////////////////////////////////
//cellphone dimensions (mm)
////////////////////////////////////////////////////////////

height_cp=160;
width_cp=80;
depth_cp=40;

hc=10;
theta=20; //tilt angle max is 45
a=height_cp/2*cos(theta);
echo("////Angle of attack: ", 2*cos(theta));

module cellphone(pos=[0,0,0], rgb="#77cc77") {
    color(rgb)
    translate(pos + [ a/2*cos(theta)-2*besel-hc/2, 0, 0])
        rotate([0,-theta,0])
            hull(){
                translate([0,0,height_cp])
                    rotate([90,0,0])    
                        cylinder(h=width_cp, r=hc/2, center=true, $fn=resolution);
                
                rotate([90,0,0])    
                        cylinder(h=width_cp, r=hc/2, center=true, $fn=resolution);
            }
    
}

module phonestand(pos=[0,0,0], rgb="#cccc77"){
    
    color(rgb)
    translate(pos)
    difference(){
        minkowski(){
            cube([ a-2*besel, b-2*besel, h-2*besel], center=true);
            sphere( besel, $fn=resolution);
        }
        
        cellphone();

        translate([ 0, 0, -h+besel*(1-sqrt(2)/2)])
            cube([ a+1, b, h], center=true, $fn=resolution);

        translate([ -b/(b/10), 0, 0])
            minkowski(){
                cube([ a/2-2*besel, width_cp-2*besel, 10*h-2*besel], center=true);
                sphere( besel, $fn=resolution);
            }
    }
}

cellphone([0, 0, 30]);
phonestand();







