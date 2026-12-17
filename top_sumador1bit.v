// ------------------------------------------------------------
// Top para probar el sumador de 1 bit en la tarjeta
// Lab 2 - Parte 1
//
// Este modulo solo lo usamos para cargar el diseno en la FPGA.
// Montamos todo con lo minimo:
//  - A y B salen de interruptores que conectan el pin a GND. En
//    Quartus activamos la resistencia de pull-up interna de esos
//    pines, asi que el pin lee 1 con el interruptor abierto y 0 con
//    el interruptor en ON. Por eso los negamos: ON = 1.
//  - Ci sale de un DIP switch de 2 posiciones, montado igual que
//    los otros interruptores. Lo negamos igual.
//  - So y Co los vemos en los LEDs L1 y L2 de la tarjeta, que
//    prenden con 0, asi que tambien los negamos.
// ------------------------------------------------------------
module top_sumador1bit(
    input        sw_a,       // interruptor 1 (ON = 1)
    input        sw_b,       // interruptor 5 (ON = 1)
    input        boton_ci,   // interruptor de Ci (ON = 1)
    output [1:0] led         // led[0] = L1 (So), led[1] = L2 (Co)
);

    wire So, Co;   // aqui recibimos la salida del sumador

    // Usamos el mismo sumador que simulamos antes. Para probar la
    // version con primitivas solo cambiamos sumador1bit por
    // sumador1bit_prim en esta linea.
    sumador1bit s1 (.A(~sw_a), .B(~sw_b), .Ci(~boton_ci), .So(So), .Co(Co));

    // Negamos porque los LEDs de la tarjeta son activos en bajo
    assign led[0] = ~So;
    assign led[1] = ~Co;

endmodule
