// ------------------------------------------------------------
// Testbench del sumador de 1 bit
// Lab 2 - Parte 1
//
// Con este testbench probamos las 8 combinaciones posibles de
// A, B y Ci. Pusimos las dos versiones (operadores y primitivas)
// al mismo tiempo para comparar que dieran lo mismo.
// ------------------------------------------------------------
`timescale 1ns/1ps

module sumador1bit_tb;

    // Las entradas son reg porque nosotros les damos los valores
    reg  A, B, Ci;
    // Las salidas son wire porque las maneja el modulo
    wire So, Co;           // salidas de la version con operadores
    wire So_p, Co_p;       // salidas de la version con primitivas

    sumador1bit      uut1 (.A(A), .B(B), .Ci(Ci), .So(So),   .Co(Co));
    sumador1bit_prim uut2 (.A(A), .B(B), .Ci(Ci), .So(So_p), .Co(Co_p));

    initial begin
        // Guardamos las ondas para verlas despues en GTKWave
        $dumpfile("sumador1bit_tb.vcd");
        $dumpvars(0, sumador1bit_tb);

        // Imprimimos una tabla en consola cada vez que algo cambia
        $display("A B Ci | Co So | Co_p So_p");
        $monitor("%b %b %b  | %b  %b  | %b    %b", A, B, Ci, Co, So, Co_p, So_p);

        // Recorremos la tabla de verdad completa, 10 ns por caso
        A = 0; B = 0; Ci = 0; #10;
        A = 0; B = 0; Ci = 1; #10;
        A = 0; B = 1; Ci = 0; #10;
        A = 0; B = 1; Ci = 1; #10;
        A = 1; B = 0; Ci = 0; #10;
        A = 1; B = 0; Ci = 1; #10;
        A = 1; B = 1; Ci = 0; #10;
        A = 1; B = 1; Ci = 1; #10;

        $finish;
    end

endmodule
