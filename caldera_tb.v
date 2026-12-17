// ------------------------------------------------------------
// Testbench del reto de la caldera
// Lab 2 - Parte 2
//
// Dejamos la temperatura objetivo en 10 y movimos la medida por
// debajo, igual y por encima. Tambien probamos los extremos y
// que con Sel = 0 todo quede apagado.
// ------------------------------------------------------------
`timescale 1ns/1ps

module caldera_tb;

    reg  [3:0] T, L;
    reg        Sel;
    wire PERFECT_LED, PROCESS_LED, BURN_LED;

    caldera uut (.T(T), .L(L), .Sel(Sel),
                 .PERFECT_LED(PERFECT_LED),
                 .PROCESS_LED(PROCESS_LED),
                 .BURN_LED(BURN_LED));

    initial begin
        $dumpfile("caldera_tb.vcd");
        $dumpvars(0, caldera_tb);

        // uut.R es la resta interna; la imprimimos para revisar
        $display(" T    L   Sel | R    | PERFECT PROCESS BURN");
        $monitor("%b %b  %b  | %b |    %b       %b      %b",
                 T, L, Sel, uut.R, PERFECT_LED, PROCESS_LED, BURN_LED);

        Sel = 1; L = 4'd10;                    // objetivo = 10
        T = 4'd6;  #10;                        // por debajo -> en proceso
        T = 4'd10; #10;                        // igual      -> perfecto
        T = 4'd13; #10;                        // por encima -> quemado
        T = 4'd0;  #10;                        // lo mas bajo
        T = 4'd15; #10;                        // lo mas alto
        L = 4'd0;  T = 4'd0;  #10;             // 0 - 0   -> perfecto
        L = 4'd15; T = 4'd14; #10;             // 14 - 15 -> en proceso
        Sel = 0;   T = 4'd10; L = 4'd10; #10;  // sin modo resta -> todo apagado

        $finish;
    end

endmodule
