// ------------------------------------------------------------
// Testbench del sumador de 4 bits
// Lab 2 - Parte 1
//
// Escogimos casos que nos sirvieran para ver cosas distintas:
// una suma sin acarreos, acarreos que pasan por varias etapas,
// sumas que se pasan de 15 (Co = 1) y el valor maximo.
// ------------------------------------------------------------
`timescale 1ns/1ps

module sumador4bit_tb;

    reg  [3:0] A, B;
    reg        Ci;
    wire [3:0] So;
    wire       Co;
    wire [4:0] total;      // juntamos Co y So para ver el resultado completo

    sumador4bit uut (.A(A), .B(B), .Ci(Ci), .So(So), .Co(Co));

    // Con esto vemos el resultado en decimal de 0 a 31
    assign total = {Co, So};

    initial begin
        $dumpfile("sumador4bit_tb.vcd");
        $dumpvars(0, sumador4bit_tb);

        $display(" A    B   Ci | Co  So   | decimal");
        $monitor("%b %b  %b | %b  %b | %d + %d + %d = %d", A, B, Ci, Co, So, A, B, Ci, total);

        A = 4'd0;  B = 4'd0;  Ci = 0; #10;   //  0 + 0      = 0
        A = 4'd3;  B = 4'd4;  Ci = 0; #10;   //  3 + 4      = 7  (no hay acarreos)
        A = 4'd5;  B = 4'd3;  Ci = 0; #10;   //  5 + 3      = 8  (el acarreo recorre 3 bits)
        A = 4'd7;  B = 4'd8;  Ci = 0; #10;   //  7 + 8      = 15 (lo maximo sin Co)
        A = 4'd6;  B = 4'd9;  Ci = 1; #10;   //  6 + 9 + 1  = 16 (usamos el Ci)
        A = 4'd15; B = 4'd1;  Ci = 0; #10;   // 15 + 1      = 16 (el acarreo pasa por los 4 bits)
        A = 4'd12; B = 4'd10; Ci = 0; #10;   // 12 + 10     = 22
        A = 4'd15; B = 4'd15; Ci = 1; #10;   // 15 + 15 + 1 = 31 (el maximo posible)

        $finish;
    end

endmodule
