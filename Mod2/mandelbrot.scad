// Parameters
steps   = 512;              // grid resolution per axis
maxIter = 100;              // max escape iterations
xmin=-2.4; xmax=1.5;        // real bounds
ymin=-1.5; ymax=1.5;        // imag bounds
hScale  = 12.3;             // vertical scaling
max_height  = 4;

//------ RECURSIVE ESCAPE‐COUNT ------
function escapeCount(cx, cy, maxIter, z=[0,0], i=0) =
    i == maxIter
		? maxIter                                 	// chegou ao limite
		: (z[0]*z[0] + z[1]*z[1] > max_height)
			? i                         			// escapou
			: escapeCount( cx, cy, maxIter,
				[ z[0]*z[0] - z[1]*z[1] + cx,  2*z[0]*z[1] + cy ],   // z_n+1
				i + 1
			  );

//------ DISTANCE ESTIMATION‐COUNT ------
function distEst(cx, cy, maxIter,
                 z=[0,0], dz=[0,0], i=0) =
    // "estou fora daqui": escapamos quando |z| cresce > 2
    let(r2 = z[0]*z[0] + z[1]*z[1])
    (r2 > max_height || i == maxIter)
      ? (r2 <= max_height
          // pontos interiores: altura = 0 (superfície plana)
          ? 0
          // exteriores: |z|*ln|z| / |dzdc|
          : let(
              magZ   = sqrt(r2),
              magDz  = sqrt(dz[0]*dz[0] + dz[1]*dz[1])
            )
            magZ * log(magZ) / magDz
        )
      // iterar: z' = z^2 + c; dz' = 2*z*dz + 1
      : distEst(
          cx, cy, maxIter,
          [ z[0]*z[0] - z[1]*z[1] + cx,
            2*z[0]*z[1] + cy ],
          [ 2*(z[0]*dz[0] - z[1]*dz[1]) + 1,
            2*(z[0]*dz[1] + z[1]*dz[0])     ],
          i + 1
        );

		
// Gerar pontos
pts = [
  for (i=[0:steps], j=[0:steps])
    let(
      x = xmin + (xmax - xmin) * i/steps,
      y = ymin + (ymax - ymin) * j/steps,
      m = distEst(x, y, maxIter),
	  op = m * hScale
    ) 
	if (op <= max_height)
		[ x, y, op > max_height ? max_height : op]
	else [x,y,max_height]
];


// Aplanar faces dos triangulos
faces = concat(
  // primeito triangulo
  [ for(i=[0:steps-1], j=[0:steps-1])
      let(
		a=i*(steps+1)+j, 
		b=a+1, 
		c=a+steps+1, 
		d=c+1)
      [a, b, d]
  ],

  // segundo triangulo
  [ for(i=[0:steps-1], j=[0:steps-1])
      let(
		a=i*(steps+1)+j, 
		b=a+1, 
		c=a+steps+1, 
		d=c+1)
      [a, d, c]
  ]
);

module mandelMesh() {
	color("pink")
	polyhedron(points=pts, faces=faces, convexity=10);	
}

mandelMesh();



