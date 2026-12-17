// ------------------------------------------------------------
// Testbench del sumador/restador
// Lab 2 - Parte 2
//
// Primero probamos algunas sumas (Sel = 0) y despues restas
// (Sel = 1), incluyendo los ejemplos de la guia (7 - 5 y 3 - 7)
// y casos con resultado cero y negativo.
// ------------------------------------------------------------
`timescale 1ns/1ps

module sumador_restador_tb;

    reg  [3:0] A, B;
    reg        Sel;
    wire [3:0] So;
    wire       Co;

    sumador_restador uut (.A(A), .B(B), .Sel(Sel), .So(So), .Co(Co));

    initial begin
        $dumpfile("sumador_restador_tb.vcd");
        $dumpvars(0, sumador_restador_tb);

        $display(" A    B   Sel | Co  So");
        $monitor("%b %b  %b  | %b  %b", A, B, Sel, Co, So);

        // Sumas
        Sel = 0; A = 4'd3;  B = 4'd4;  #10;   // 3 + 4  = 7
        Sel = 0; A = 4'd9;  B = 4'd5;  #10;   // 9 + 5  = 14
        Sel = 0; A = 4'd15; B = 4'd1;  #10;   // 15 + 1 = 16, se prende Co

        // Restas
        Sel = 1; A = 4'd7;  B = 4'd5;  #10;   // 7 - 5  = 2   -> Co = 1, positivo
        Sel = 1; A = 4'd3;  B = 4'd7;  #10;   // 3 - 7  = -4  -> Co = 0, queda 1100
        Sel = 1; A = 4'd9;  B = 4'd9;  #10;   // 9 - 9  = 0   -> Co = 1
        Sel = 1; A = 4'd15; B = 4'd1;  #10;   // 15 - 1 = 14
        Sel = 1; A = 4'd0;  B = 4'd1;  #10;   // 0 - 1  = -1  -> Co = 0, queda 1111

        $finish;
    end

endmodule
