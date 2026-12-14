module instruction_register (
    input  wire       clk,       // Clock signal
    input  wire       reset,     // 1 = Clear stored instruction to 0
    input  wire       load,      // 1 = Capture new 8-bit instruction from bus
    input  wire [7:0] instr_in,  // 8-bit instruction coming from RAM/Bus
    output wire [3:0] opcode,    // Top 4 bits -> goes to Control Unit
    output wire [3:0] operand    // Bottom 4 bits -> goes to MAR / PC / Regs
);

    reg [7:0] ir_reg; // Internal 8-bit storage

    always @(posedge clk or posedge reset) begin
        if (reset)
            ir_reg <= 8'd0;
        else if (load)
            ir_reg <= instr_in;
    end

    // Continuously split the stored instruction into two 4-bit fields
    assign opcode  = ir_reg[7:4];
    assign operand = ir_reg[3:0];

endmodule