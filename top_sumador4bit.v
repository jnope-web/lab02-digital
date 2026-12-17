// ------------------------------------------------------------
// Top para probar el sumador de 4 bits en la tarjeta
// Lab 2 - Parte 1
//
// Este modulo solo lo usamos para cargar el diseno en la FPGA.
// Los interruptores conectan el pin a GND y en Quartus activamos
// la pull-up interna, asi que el pin lee 0 con el interruptor en
// ON. El interruptor de Ci (en un DIP de 2 posiciones) va igual.
// Por eso negamos todas las entradas: ON = 1.
// La suma la vemos en los LEDs L1-L4, que prenden con 0, asi que
// tambien la negamos. El acarreo va a un LED externo que prende
// con 1, por eso ese va directo.
// ------------------------------------------------------------
module top_sumador4bit(
    input  [3:0] sw_a,      // interruptores 1 a 4 (A)
    input  [3:0] sw_b,      // interruptores 5 a 8 (B)
    input        boton_ci,  // interruptor de Ci (ON = 1)
    output [3:0] led,       // LEDs L1-L4 de la tarjeta
    output       Co         // LED verde de la protoboard
);

    wire [3:0] So;   // aqui recibimos la suma del sumador

    // Usamos el mismo sumador que simulamos antes
    sumador4bit s4 (.A(~sw_a), .B(~sw_b), .Ci(~boton_ci), .So(So), .Co(Co));

    // Negamos porque los LEDs de la tarjeta son activos en bajo
    assign led = ~So;

endmodule
