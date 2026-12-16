`timescale 1ns / 1ps

module sap1_cpu_top_tb;

    reg        clk;
    reg        reset;
    wire [7:0] out_display;
    wire       halted;

    sap1_cpu_top CPU (
        .clk         (clk),
        .reset       (reset),
        .out_display (out_display),
        .halted      (halted)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sap1_cpu.vcd");
        $dumpvars(0, sap1_cpu_top_tb);

        $display("Time | PC   | State | Opcode | Acc (Dec) | Out_Display (Bin | Dec) | Halted");
        $display("-----------------------------------------------------------------------------");
        $monitor("%4t | %b |  %b  |  %b  |    %3d    |      %b      | %3d |   %b",
                 $time, CPU.pc_out, CPU.CU_UNIT.state, CPU.ir_opcode,
                 CPU.acc_out, out_display, out_display, halted);

        reset = 1;
        #12;
        reset = 0;

        wait (halted == 1'b1);
        #20;

        $display("-----------------------------------------------------------------------------");
        $display("CPU HALTED! Final Output = %b (%0d)", out_display, out_display);
        $finish;
    end

endmodule