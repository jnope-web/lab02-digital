// ------------------------------------------------------------
// Top para probar el sumador/restador en la tarjeta
// Lab 2 - Parte 2
//
// Igual que en la parte 1: los interruptores van a GND con la
// pull-up interna activada (Sel esta en el DIP de 2 posiciones),
// asi que negamos las entradas (ON = 1). El resultado
// va a los LEDs L1-L4, que prenden con 0, y Co al LED verde
// externo, que prende con 1.
// ------------------------------------------------------------
module top_sumador_restador(
    input  [3:0] sw_a,       // interruptores 1 a 4 (A)
    input  [3:0] sw_b,       // interruptores 5 a 8 (B)
    input        boton_sel,  // interruptor de Sel (OFF = suma, ON = resta)
    output [3:0] led,        // LEDs L1-L4 de la tarjeta
    output       Co          // LED verde de la protoboard
);

    wire [3:0] So;   // aqui recibimos el resultado

    sumador_restador sr (.A(~sw_a), .B(~sw_b), .Sel(~boton_sel), .So(So), .Co(Co));

    // Negamos porque los LEDs de la tarjeta son activos en bajo
    assign led = ~So;

endmodule
