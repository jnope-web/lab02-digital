// ------------------------------------------------------------
// Top para probar el reto de la caldera en la tarjeta
// Lab 2 - Parte 2
//
// Las entradas se montan igual que en el sumador/restador:
// interruptores a GND con pull-up interna (Sel en el DIP de 2
// posiciones), todos negados para que ON = 1. Las tres salidas las vemos
// en los LEDs de la tarjeta, que prenden con 0, asi que las
// negamos tambien.
// ------------------------------------------------------------
module top_caldera(
    input  [3:0] sw_t,       // interruptores 1 a 4 (T, temperatura medida)
    input  [3:0] sw_l,       // interruptores 5 a 8 (L, temperatura objetivo)
    input        boton_sel,  // interruptor de Sel (ON = la caldera compara)
    output [2:0] led         // L1 = PERFECT, L2 = PROCESS, L3 = BURN
);

    wire perfect, process, burn;   // salidas del modulo de la caldera

    caldera c1 (.T(~sw_t), .L(~sw_l), .Sel(~boton_sel),
                .PERFECT_LED(perfect), .PROCESS_LED(process), .BURN_LED(burn));

    // Negamos porque los LEDs de la tarjeta son activos en bajo
    assign led[0] = ~perfect;
    assign led[1] = ~process;
    assign led[2] = ~burn;

endmodule
