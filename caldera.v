// ------------------------------------------------------------
// Reto: control termico de la caldera
// Lab 2 - Parte 2
//
// Comparamos la temperatura medida (T) con la objetivo (L) sin
// usar comparadores: calculamos R = T - L con nuestro
// sumador/restador y miramos el signo y si dio cero.
//   R < 0 -> PROCESS_LED  (todavia se esta fabricando)
//   R = 0 -> PERFECT_LED  (temperatura ideal)
//   R > 0 -> BURN_LED     (se quemo el lote)
// ------------------------------------------------------------
module caldera(
    input  [3:0] T,      // temperatura medida por el sensor
    input  [3:0] L,      // temperatura objetivo
    input        Sel,    // lo dejamos en 1 para que el circuito reste
    output PERFECT_LED,
    output PROCESS_LED,
    output BURN_LED
);

    wire [3:0] R;    // resultado de T - L
    wire Co;         // nos dice el signo de la resta
    wire cero;       // vale 1 cuando R = 0000

    // Usamos el sumador/restador de la parte 2: T va en A y L en B
    sumador_restador sr (.A(T), .B(L), .Sel(Sel), .So(R), .Co(Co));

    // R es cero cuando ninguno de sus bits vale 1 (una NOR de los 4 bits)
    assign cero = ~(R[3] | R[2] | R[1] | R[0]);

    // Agregamos Sel en las tres salidas porque con Sel = 0 el
    // circuito suma y la comparacion no tiene sentido; en ese caso
    // dejamos todos los LEDs apagados.
    assign PERFECT_LED = Sel & cero;          // R = 0
    assign PROCESS_LED = Sel & ~Co;           // Co = 0 -> R negativo
    assign BURN_LED    = Sel & Co & ~cero;    // Co = 1 y R no es cero -> R positivo

endmodule
