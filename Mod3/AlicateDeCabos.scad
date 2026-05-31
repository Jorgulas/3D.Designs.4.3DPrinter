
// ---------- Parâmetros Configuráveis ----------
//
// ** Sliders bacanos para o customizador **

// -- Texto com Nome do aluno
std_name = "Douglas";

// -- Texto do Número do aluno
std_number = "47269";

// -- Opções: "print", "assembly", "mount", "male", "female", "clip"
show = "print";

// -- Cor
std_color = "white";

// -- Espessura total do alicate montado
thickness = 12; // "12" é a minha escolha pessoal

// -- Comprimento da mandíbula a partir da roda
jawlen = 30;

// -- Largura do gancho da mandíbula
jaw_hook_width = 4;

// -- Profundidade do corte para fazer o gancho
jawcutdepth = 4.0;

// -- Raio do cubo (zona circular)
rhub = 12; //  nota: é possível que se tenha que afastar mais as peças em "print"

// -- Qual o comprimento da empunhadura (a partir do centro) que deseja?
handle_len = 91;

// -- Qual a curvatura da empunhadura (bezier) que deseja? (1:1)
handle_shift = 20;

// -- Deseja incluir a corcunda para puxar com o dedo?
include_bump = true;

// -- Deseja tentar manter os dentes paralelos quando o alicate abre 5 mm?
level_teeth = true;


// ---------- Parâmetros Avançados ----------
//
// Por favor, EVITAR MEXER NISTO!!
// São valores sensíveis para controlar os detalhes e a forma do objeto.


jawbevel = 1;       // milímetros de besel na mandíbula
jbstep = 1/40;      // step (fração de 1) nas curvas Bézier da mandíbula
hbstep = 5/100;     // step (fração de 5) nas curvas Bézier do cabo
overhang = 54;      // saliência mínima (ângulo) para a impressão não fazer overhang (não é perfeito)
rclearance = 0.14;  // folga radial entre o eixo e a bucha/presilha
cutrad = 1.5;       // raio do corte na base do gancho

plugthk = 10.1;      // espessura nominal da ficha JST (dimensões encontradas online) (acima de 54 é morte (da peça))

springlen = 31;     // comprimento das molas de lâmina
springtip = 2.0;    // largura da ponta da mola (antes de afinar)

// posição da barriga na empunhadura (% da distância entre início e final da empunhadura/cabo)
bumppos = 0.35;

// comprimento da barriga (mesma ideia de %)
bumplen = 0.27;
bumpheight = 6;     // altura da “bossa” em milimetros

// ---------- inicializações ----------
//
//  Secção para cálculo de variáveis, a partir das de cima,
// com o intuito de evitar repetir cálculos.
// -- Maior parte inserido pelo GPT

handle_base = rhub;             // largura da empunhadura junto ao cubo
handle_end = 0.75* handle_base; // largura da empunhadura na ponta

hookrad = jawlen-jaw_hook_width;// raio do pivô até à parte interior do gancho
cutoutlen = hookrad-rhub;       // comprimento desde o cubo até à parte interior do gancho
cutlen = cutoutlen-cutrad;      // comprimento da curva Bézier do corte

serpentlen = handle_len - 0.25*thickness;   // comprimento da parte “serpenteada” da empunhadura

// encaixe preciso -- sugestao GPT
openang = asin(0.5*plugthk/hookrad);        // ângulo que cada metade abre para agarrar a ficha
yshear = tan(openang);                      // corte em Y para alinhar dentes quando aberto

raxle = 0.6*rhub;           // raio do eixo

clipht = raxle/2;           // altura extrudida da mola de retenção (clip)
clipwidth = raxle;          // largura do clip
cliphalfwid = clipwidth/2;  // meia largura do clip
clipbase = cliphalfwid-0.7; // tamanho da base de cada perna do clip

// pontos de controlo da curva da empunhadura (curva Bézier)
// isto define o “S” da empunhadura visto de lado
hbzpath = let(dx=1) [
    [ -0.5*handle_base-dx, 0],
    [-0.1*handle_shift-dx, 0.2*serpentlen],
    [-1.4*handle_shift-dx, 0.5*serpentlen],
    [-handle_shift-dx, serpentlen]
];

// ---------- renderização principal ----------

if (show == "male") {
    maleside();
}

else if (show == "female") {
    femaleside();
}

else if (show == "clip") {
    clip();
}

else if (show == "assembly") {
    ang = openang;
	
    // metade macho com o clip
    rotate([0,0,ang]) {
        maleside();
        
		translate([0,0,thickness]) 
		rotate([-90,0,90]) 
			clip();
    }
	
    // metade fêmea
    rotate([0,0,-ang]) 
	translate([0,0,thickness]) 
	rotate([0,180,0]) 
		femaleside();
		
    // cilindro branco a simular a ficha JST
    if (ang==openang) 
		color("white") 
		translate([0,-hookrad,0]) 
		cylinder(thickness,d=plugthk, $fn=32);
}

else if (show == "mount") {
    // vista de montagem (peças separadas umas em cima das outras)
    ang = 11;
    rotate([0,0,ang]) {
        maleside();
		
        translate([0,0,5*thickness]) 
		rotate([-90,0,90]) 
			clip();
    }
	
    rotate([0,0,-ang]) 
	translate([0,0,3*thickness]) 
	rotate([0,180,0]) 
		femaleside();
		
    // “eixo” a vermelho para se ver melhor
    color("red") 
	translate([0,0,-thickness]) 
		cylinder(7*thickness, d=0.5, $fn=8);
}

else if (show == "print") {
    // peças deitadas para impressão 3D
	
	translate([-handle_shift,0,0]) maleside();
	translate([handle_shift,0,0])  femaleside();
	translate([-handle_shift-1.5*rhub,-hookrad,clipht/2]) clip(); 
	
}

else {
    size=10;
    font="Times New Roman:style=Italic";
    alignment="center";
    
    color("red")
    translate($vpt)
    rotate($vpr)
    linear_extrude(4)
    union(){
        text(
            text="Não selecionou", 
            size=size, 
            font=font,
            valign=alignment,
            halign=alignment);
			
        translate([0,-size-2])
        text("nenhuma das opções.", 
            size=size,
            font=font,
            valign=alignment,
            halign=alignment);
    }
}

// ---------- módulos 2D ----------
//
// Secção que define perfis 2D que depois são extrudidos para 3D.

// escrever nome na empunhadura
module write_name(txt, font="Courier New:style=Bold Italic"){
	linear_extrude(2)
    text(text=txt,size=4,font=font,
    halign="center",valign="center");
}

// forma do corpo da mandíbula antes do recorte do "dente" 
// -- totalmente GPT
module jawbodypolygon() {
    jawbodyprofile = [
        [0,0],
        for(t=[0:jbstep:1.001])
            bezier_point2d(t, [
                [rhub-jawbevel,0],
                [1.2*rhub-jawbevel,-jawlen/3],
                [1.2*rhub-jawbevel,-2*jawlen/3],
                [2.6*jawcutdepth-jawbevel,-jawlen]
            ]),
        [0,-jawlen],
        [0,-rhub],
        [-rhub/2, -rhub*0.42]
    ];
    // offset duplo para arredondar um pouco o polígono 
    offset(r=1, $fn=32) offset(r=-1) polygon(points=jawbodyprofile);
}

// forma do recorte (gancho) dentro do corpo da mandíbula 
// -- totalmente GPT
module jawcutpolygon() {
    jawcutprofile = [
        for (t=[0:jbstep:0.999])
            bezier_point2d(t, [
                [0,-rhub],
                [jawcutdepth,-rhub-cutlen/4],
                [jawcutdepth,-rhub-2*cutlen/3],
                [jawcutdepth,-rhub-cutlen]
            ]),
        // arco redondo no fundo do recorte
        for(a=[0:-10:-90.01])
            [ jawcutdepth+cutrad*(cos(a)-1), -rhub-cutlen+cutrad*(sin(a)) ],
        [-jawcutdepth,-jawlen+jaw_hook_width],
        [-jawcutdepth,-rhub]
    ];
    polygon(points=jawcutprofile);
}

// ---------- módulos 3D ----------
//
// A partir dos perfis 2D, aqui construímos as peças 3D.

// metade “fêmea” do alicate
module femaleside() {
    hr = raxle + rclearance;
	echo(hr);
    difference() {
		color(std_color)
			handle_template();
		
        translate([0,0,-1]) {
            // furo da bucha (onde roda o eixo)
            cylinder(thickness+2, r=hr, $fn=96);
            // furo para a anilha
            cylinder(2, r=hr+1, $fn=96);
        }
        // bevel do furo da anilha
        translate([0,0,1]) 
			cylinder(2, r1=hr+1, r2=hr-1, $fn=96);
			
        // bevel da bucha do eixo
        translate([0,0,thickness/2-1.5]) 
			cylinder(2, r1=hr-1, r2=hr+1, $fn=96);
			
		rotate([0,0,110])
        translate([handle_shift+len(std_name),2,thickness-1]) 
			write_name(std_name);	
    }
}

// metade “macho” do alicate (eixo + slot do clip) - 50/50 eu + GPT
module maleside() {
    difference() {
		color(std_color)
        union() {
            handle_template();
            // eixo no centro
            translate([0,0,thickness/2]) axle();
        }
        // furo para o clip atravessar
        cube([clipht+2*rclearance, clipwidth+2*rclearance, 3*thickness], center=true);
        // recorte onde o clip “agarra”
        translate([0,0,1+clipbase/2-3+0.3])
            cube([clipht+2*rclearance, 2*(clipwidth+rclearance)-clipbase, 6], center=true);
         
        rotate([0,0,110])
        translate([handle_shift+len(std_number),2,thickness-1]) 
			write_name(std_number);
    }
}

// template da empunhadura antes de adaptar para macho/fêmea
module handle_template() {
    difference() {
        union() {
            // mandíbula pode ser simples ou cisalhada para nivelar dentes
            if (level_teeth) 
				shearjaw(); 
			else 
				jaw();

            handle_arm();
            spring();
			
            // cubo beveled
            cylinder(jawbevel, r1=rhub-jawbevel, r2=rhub, $fn=96);
            translate([0,0,jawbevel]) 
				cylinder(thickness/2+1-jawbevel, r=rhub, $fn=96);
        }
        // espaço beveled para a outra metade do alicate
        translate([0,0,thickness/2]) 
			cylinder(thickness/2+2, r=rhub+0.5, $fn=96);
			
        translate([0,0,thickness-jawbevel]) 
			cylinder(2*jawbevel, r1=rhub, r2=rhub+2*jawbevel, $fn=96);
			
        // desbastar o bordo exterior afiado da mandíbula
        rotate([0,0,-24]) 
		rotate_extrude(angle=15, convexity=4, $fn=96)
            translate([rhub+0.01,0,-1]) 
			square([5,thickness+2]);
			
        // cortar o bordo inclinado na base da empunhadura (à martelo)
        hull() {
            rotate([0,0,2]) 
			translate([-5-rhub, 0, 0.66*thickness]) 
				cube([6,0.1,thickness]);

            rotate([0,0,-45]) 
			translate([-5-rhub, 0, thickness+0.1]) 
				cube([6,0.1,thickness]);
        }
    }
}

// eixo da metade “macho”
module axle() {
    slotwid = clipht+2*rclearance;
    difference() {
        translate([0,0,-0.5]) union() {
            // cabeça cortada do eixo
            cylinder(2, r1=raxle+1, r2=raxle-1, $fn=96);
            
            // parte cilíndrica do eixo
            cylinder(thickness/2+0.5, r=raxle, $fn=96);
        }
        // slot para encaixar o clip
        translate([0,0,4+thickness/2-2])
            cube([slotwid, 1.99*rhub, 8], center=true);
			
        // “entrada” beveled para facilitar a inserção do clip
        translate([0,0,thickness/2-1]) 
		rotate([0,90,0])
        translate([0,0,-slotwid/2])
			linear_extrude(slotwid) 
				rotate([0,0,45]) 
				square(slotwid+4, center=true);
    }
}

// clip (sem as “pernas” de bloqueio) para o eixo macho
module clip() {
    hw = clipwidth/2;
    thickness_adj = 0.4;   // ligeiro ajuste de espessura para PLA
	color(std_color)
    union() {
        // parte circular que encaixa no eixo
        rotate([-90,0,0]) 
        intersection() {
            union() {
                cylinder(1, r=raxle+0.8, $fn=96);
                translate([0,0,1]) cylinder(1, r1=raxle+0.8, r2=raxle, $fn=96);
            }
            cube([2*rhub, clipht, 10], center=true);
        }
        // pernas do clip e bloqueios
        translate([0,0,-clipht/2]) {
            // polígono principal do clip
            linear_extrude(clipht, convexity=6) polygon(points=[
                // exterior da perna esquerda
                [-hw,0], [-hw,thickness],
                
                // topo da perna esquerda
                [-hw+clipbase/4,thickness],
                [-hw+clipbase/2-thickness_adj/2,thickness-clipbase/4],
                
                // V central
                [-hw+clipbase-thickness_adj,3],
                [hw-clipbase+thickness_adj,3],
                
                // topo da perna direita
                [hw-clipbase/2+thickness_adj/2,thickness-clipbase/4],
                [hw-clipbase/4,thickness],
                
                // exterior da perna direita
                [hw,thickness], [hw,0]
            ]);
			
            // bloqueio esquerdo
            cliplock();
			
            // bloqueio direito (espelhado)
            mirror([1,0,0]) cliplock();
        }
    }
}

// pequenas saliências de lock do clip - totalmente GPT
module cliplock() {
    hw = clipwidth/2;
    linear_extrude(clipht) polygon(points=[
        [-hw+0.1, thickness-1-clipbase/2],
        [-hw-clipbase/2, thickness-1-clipbase/2],
        [-hw-clipbase/2, thickness-clipbase/2],
        [-hw,thickness],
        [-hw+0.1,thickness]
    ]);
}

// mola (leaf spring) de cada empunhadura
module spring() {
    bev = 0.5;                          // bevel na mola
    scy = handle_len/serpentlen;        // fator de normalização do comprimento
    posy = scy*(1.9*rhub+springlen);    // posição Y da base da mola
    t = posy/handle_len;                // posição da base como fração da empunhadura
    w = t*(handle_end-handle_base)+handle_base; // largura da empunhadura nessa posição
    xz = bezier_point2d(t, hbzpath);    // coordenadas (x,z) da base
    xz1 = bezier_point2d(t+0.01, hbzpath);  // outro ponto perto para calcular inclinação
    armang = atan((xz1[1]-xz[1]) / (xz1[0]-xz[0])); // ângulo da empunhadura na base
    base = [ xz[0] + w/2, xz[1], 0 ];   // localização da base da mola no lado da empunhadura

    // corpo da mola
    translate(base) union() {
        // lâmina principal da mola (afina na ponta)
        hull() {
            rotate([0,0,-60]) {
                // parte principal da mola
                springxc(2*springtip, bev);
				
                // manualmente modelar ponta da mola a diminuir de largura
                translate([springlen-3,0,0]) 
					springxc(springtip,bev);
					
                translate([springlen-2,0.05*springtip,0]) 
					springxc(0.9*springtip,bev);
					
                translate([springlen-1,0.15*springtip,0]) 
					springxc(0.7*springtip,bev);
					
                translate([springlen-0.1,0.35*springtip,1])
                    cube([0.1,0.3*springtip,thickness-2]);
            }
        }
        // base da mola, ligada à empunhadura (trapézio triangular)
        hull() {
            r = 2*springtip;
            // cilindro beveled (base redonda)
            rotate_extrude(angle=360, $fn=32)
                polygon(points=[
                    [0,0], [0,thickness],
                    [r-bev,thickness], [r, thickness-bev],
                    [r,bev], [r-bev,0]
                ]);
            // ligação beveled à lateral da empunhadura
            rotate([0,0,armang]) translate([-7*springtip,-w/2,0])
                rotate([0,0,-90]) springxc(10*springtip,bev);
        }
    }
}

// secção transversal da mola (vista de lado)
// é basicamente um retângulo com cantos beveled
// depois liga-se a mola com hull()
module springxc(width, bev=0.5) {
    w = 0.5*width;
    t = thickness;
    translate([0.1,0,0]) 
	rotate([0,-90,0])
        linear_extrude(0.1) 
		polygon(points=[
            [0,bev], 				[0,width-bev],
            [bev,width], 			[thickness-bev,width],
            [thickness,width-bev], 	[thickness,bev],
            [thickness-bev,0], 		[bev,0]
        ]);
}


// mandíbula com saliência para que os dentes fiquem paralelos
// quando o alicate está aberto +/- 5 mm
// Calculo da matriz:
// 1 linha: Escala X | Cortar X ao longo de Y | Cortar X ao longo de Z | Translate X
// 2 linha: Cortar Y ao longo de X | Escala Y |	Cortar Y ao longo de Z | Translate Y
// 3 linha: Cortar Z ao longo de X | Cortar Z ao longo de Y | Escala Z | Translate Z
// obtive mais ajuda em:
// - reddit post: https://www.reddit.com/r/openscad/comments/1ngmzih/using_multmatrix/
module shearjaw() {
    m = [ [1, 0, 0, 0],
          [-yshear, 1, 0, 0],
          [0, 0, 1, 0] ];
    multmatrix(m) jaw();
}

// mandíbula completa, com recorte e bevels
module jaw() {
    difference() {
        union() {
            // corpo da mandíbula com bevel
            // fatores de escala para o bevel
            jbx = (1.2*rhub-2*jawbevel)/(1.2*rhub); // escala X
            jby = (jawlen-2*jawbevel)/jawlen;       // escala Y
            // volume de bevel inferior
            translate([0.6*rhub,-jawlen/2,jawbevel])
                rotate([0,180,0])
                    linear_extrude(jawbevel, scale=[jbx,jby], convexity=4)
                        mirror([1,0,0]) translate([-0.6*rhub,jawlen/2]) jawbodypolygon();
            // volume intermédio
            translate([0,0,jawbevel])
                linear_extrude(thickness-2*jawbevel, convexity=4) jawbodypolygon();
            // volume de bevel superior
            translate([0.6*rhub,-jawlen/2,thickness-jawbevel])
                linear_extrude(jawbevel, scale=[jbx,jby], convexity=4)
                    translate([-0.6*rhub,jawlen/2]) jawbodypolygon();
        }
        // recorte para o gancho (separado em módulo próprio)
        jawcutout();
    }
}

// recorte da mandíbula
// Este módulo pode ser ajustado para outros tipos de alicate.
// Usa jawcutdepth (profundidade) e cutoutlen (comprimento).
module jawcutout() {
	union() {
		// fatores de escala para o bevel
		jcx = (jawcutdepth+2*jawbevel)/jawcutdepth;
		jcy = (cutoutlen+4*jawbevel)/cutoutlen;
		yshift = rhub+cutoutlen/2;
		
		// volume de bevel inferior
		translate([0,-yshift,jawbevel])
		rotate([0,180,0])
		linear_extrude(jawbevel*2, scale=[jcx,jcy], convexity=4)
			mirror([1,0,0]) 
			translate([0,yshift,0]) 
			jawcutpolygon();
			
		// volume intermédio
		translate([0,0,jawbevel-0.1])
		linear_extrude(thickness-2*jawbevel+0.2, convexity=4) 
			jawcutpolygon();
		
		// volume de bevel superior
		translate([0,-yshift,thickness-jawbevel])
		linear_extrude(jawbevel*2, scale=[jcx,jcy], convexity=4)
			translate([0,yshift,0]) 
			jawcutpolygon();
	}
}
    
// empunhadura em “S”, afunilado na ponta, usando secção híbrida
// (parte circular + parte octogonal)
module handle_arm() {
    // construir pilha de polígonos para a empunhadura
    stack = [
        // corpo principal da empunhadura
        for(t=[0:hbstep:1.001])
			let(
				// curvatura da empunhadura
				xz = bezier_point2d(t, hbzpath),
				
				// grossura da empunhadura
				width = t*(handle_end-handle_base)+handle_base + 2,
				
				// barriga da empunhadura
				bump = include_bump ? graspbump(t) : 0
				) 
					handlexc(width, xz[1], xz[0], bump=bump),


        // ponta da empunhadura com bevel (reduzida)
        let(xz = bezier_point2d(1.0, hbzpath))
            handlexc(handle_end, handle_len, xz[0], scl=0.5) 
    ];

    // transformar a pilha de secções num sólido 3D
    translate([0,0,thickness/2]) 
	rotate([-90,0,0]) 
		polyhedron_stack(stack);
}

// Construir um polyhedron a partir de uma pilha de polígonos.
// Cada polígono tem coordenadas stack = [x,y,z].
// -- Totalmente GPT
module polyhedron_stack(stack) {
    nz = len(stack);    // número de “camadas” em Z 		~22
    np = len(stack[0]); // número de vértices por polígono 	~25
	
    facets = [
        // fechar a primeira abertura
        [ for(j=[0:np-1]) j ],

        // faces laterais (quads) do corpo
        for(i=[0:nz-2])
            for(j=[0:np-1]) let(
                k1 = i*np + j,
                k4 = i*np + ((j+1)%np),
                k2 = k1 + np,
                k3 = k4 + np
            )
                [k1, k2, k3, k4],

        // fechar a última abertura
        [ for(j=[np*nz-1:-1:np*nz-np]) j ] 
    ];

    polyhedron(flatten(stack), facets, convexity=6);
}

// ---------- funções auxiliares ----------

// flatten (torná-lo 1D) um array de arrays num array unidimensional
// -- utilizado por polyhedron_stack para gerar a empunhadura
function flatten(l) = [ for (a = l) for (b = a) b ] ;



// secção transversal da empunhadura (em pé)
// lado esquerdo é um arco de círculo,
// lado direito é um octógono. Os dois lados são simétricos.
//
//  width = largura total desejada
//  z = altura (eixo Z)
//  x0 = deslocamento em X
//  scl = fator de escala (usado no fim da empunhadura)
//  minfacewidth = largura mínima da face horizontal
// -- Sugestão ajustada do GPT
function handlexc(width, z, x0, scl=1, minfacewidth=4, bump=1) =
    let(
        r = 0.5*thickness/cos(overhang),    // raio da parte circular
        zfw = r*sin(overhang),              // ponto de interseção com limites verticais
        wid = max(width, 2*r*(1-zfw)+minfacewidth),
        w2 = wid/2 - r,
        hw = wid/2,
        astep = (90-overhang)/10
    ) [
        // lado direito (secção tipo octógono)
        [scl*(w2+zfw)+x0, -scl*thickness/2, z],
        [scl*hw+x0, scl*(-thickness/2+r-zfw), z],
        [scl*hw+x0, scl*(thickness/2-r+zfw), z],
        [scl*(w2+zfw)+x0, scl*thickness/2, z],

        // lado esquerdo (arco circular), deslocado por "bump"
        for(a=[90+overhang:astep:270.01-overhang])
            [scl*(r*cos(a)-w2-bump)+x0, scl*r*sin(a), z]
	];

// “barriga” para melhorar a pega do dedo
// -- Sugestão ajustada do GPT
function graspbump(t, peak=bumppos, length=bumplen, amplitude=bumpheight) =
    (t < peak-(length/2) || t > peak+(length/2))
        ? 0
        : 0.5 * amplitude * (1 + cos(360*(t-peak)/length)); // 360 tem a melhor curvatura (quase parece Bézier)

        
// Curva Bézier cúbica
// Fontes: 
//   - https://github.com/isinsuatay/Cubic-Bezier-With-Python
//   - visualizador: https://cubic-bezier.com/
//   - código bom: https://bezier.readthedocs.io/en/stable/python/reference/bezier.curve.html
//   - video de ajuda: https://www.youtube.com/watch?v=tOx5UI8GGns
// obter coordenada [x,y] da curva cúbica Bézier a partir de 4 pontos de controlo
function bezier_point2d(t, p) = [
    bezier_coordinate(t, p[0][0],p[1][0],p[2][0],p[3][0]),
    bezier_coordinate(t, p[0][1],p[1][1],p[2][1],p[3][1])
];

// coordenada única (x OU y) da curva Bézier no parâmetro t (0..1)
// chamada duas vezes: uma para x, outra para y
function bezier_coordinate(t, n0, n1, n2, n3) =
    n0*pow((1-t), 3)
    + 3*n1*t*pow((1-t), 2)
    + 3*n2*pow(t, 2) * (1-t)
    + n3*pow(t, 3);
