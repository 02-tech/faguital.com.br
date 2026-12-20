// Suporte fino para placa/cartao em encosto de cabeca
// V0.1 parametrica — medidas em milimetros

$fn = 96;

// Medidas principais ajustaveis
distancia_pinos = 140;     // centro a centro
diametro_pino   = 12;      // ferrinho do encosto
folga           = 0.45;    // folga radial do encaixe

// Estrutura
parede_anel     = 2.6;
altura_anel     = 6;
abertura_anel   = 6.2;
espessura_lamina = 3;
altura_ponte    = 9;
largura_haste   = 12;
comprimento_haste = 72;
largura_base    = 76;
altura_base     = 24;
raio_cantos     = 4;

raio_interno = diametro_pino/2 + folga;
raio_externo = raio_interno + parede_anel;
y_lamina = raio_externo - espessura_lamina;

module retangulo_arredondado_2d(largura, altura, raio) {
    hull() {
        for (x = [-largura/2 + raio, largura/2 - raio])
            for (z = [raio, altura - raio])
                translate([x, z]) circle(r = raio);
    }
}

// Anel em C, aberto para a traseira do carro (+Y)
module encaixe_c() {
    linear_extrude(height = altura_anel)
    difference() {
        difference() {
            circle(r = raio_externo);
            circle(r = raio_interno);
        }
        translate([-abertura_anel/2, 0])
            square([abertura_anel, raio_externo + 1]);
    }
}

module lamina_vertical(largura, altura, raio = 0) {
    translate([0, y_lamina, 0])
        rotate([90, 0, 0])
            linear_extrude(height = espessura_lamina)
                if (raio > 0)
                    retangulo_arredondado_2d(largura, altura, raio);
                else
                    translate([-largura/2, 0]) square([largura, altura]);
}

module suporte_em_uso() {
union() {
    // Dois encaixes dos pinos
    translate([-distancia_pinos/2, 0, 0]) encaixe_c();
    translate([ distancia_pinos/2, 0, 0]) encaixe_c();

    // Ponte fina logo abaixo dos encaixes
    translate([0, 0, -altura_ponte])
        lamina_vertical(distancia_pinos + 2*raio_externo, altura_ponte + 1, 2);

    // Haste central descendente
    translate([0, 0, -(altura_ponte + comprimento_haste)])
        lamina_vertical(largura_haste, comprimento_haste + 2, 2);

    // Base plana para colar o encaixe do cartao
    translate([0, 0, -(altura_ponte + comprimento_haste + altura_base)])
        lamina_vertical(largura_base, altura_base + 2, raio_cantos);
}}

// Orientacao pronta para imprimir: lamina deitada na mesa e aberturas dos C para cima.
// Dimensoes aproximadas na mesa: 158 x 111 x 18 mm (cabe na A1 Mini).
translate([0, 0, raio_externo])
    rotate([90, 0, 0])
        suporte_em_uso();
