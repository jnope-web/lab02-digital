// ------------------------------------------------------------
// Sumador completo de 1 bit (version con primitivas)
// Lab 2 - Parte 1
//
// Aqui hicimos el mismo sumador pero armandolo compuerta por
// compuerta, como si dibujaramos el circuito. En las primitivas
// de Verilog el primer parametro es la salida y los demas son
// las entradas.
// ------------------------------------------------------------
module sumador1bit_prim(
    input  A,
    input  B,
    input  Ci,
    output So,
    output Co
);

    // Cables internos para unir unas compuertas con otras
    wire x1;            // aqui guardamos A xor B
    wire ab, aci, bci;  // los tres productos del acarreo

    // Suma: primero hacemos A xor B y despues le sumamos Ci
    xor g1 (x1, A, B);
    xor g2 (So, x1, Ci);

    // Acarreo: usamos directamente lo que nos dio el mapa de
    // Karnaugh, Co = AB + ACi + BCi (tres AND y una OR)
    and g3 (ab, A, B);
    and g4 (aci, A, Ci);
    and g5 (bci, B, Ci);
    or  g6 (Co, ab, aci, bci);

endmodule
