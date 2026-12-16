module sap1_cpu_top (
    input  wire       clk,          // System clock
    input  wire       reset,        // Master reset
    output reg  [7:0] out_display,  // 8-bit Output Display (updated by OUT instruction)
    output wire       halted        // 1 = CPU halted (HLT instruction)
);

    // ---------------------------------------------------------
    // 1. Internal Wires (Buses & Control Signals)
    // ---------------------------------------------------------
    wire [3:0] pc_out;
    wire       pc_inc;
    wire       pc_load;

    wire [3:0] ram_addr;
    wire [7:0] ram_data_out;
    wire       ram_we;

    wire       ir_load;
    wire [3:0] ir_opcode;
    wire [3:0] ir_operand;

    wire       addr_sel;
    wire       reg_we;
    wire [1:0] alu_src_sel;
    wire [2:0] alu_op;
    wire       out_load;

    wire [7:0] acc_out;          // Accumulator value (stored in R0 of register_bank)
    wire [7:0] reg_write_data;   // Data going into R0
    wire [7:0] alu_b_in;         // Second input to ALU
    wire [7:0] alu_result;       // Output of ALU
    wire       alu_zero;
    wire       alu_carry;

    reg        zero_flag;
    reg        carry_flag;

    // ---------------------------------------------------------
    // 2. Address Multiplexer (PC vs. Instruction Operand)
    // ---------------------------------------------------------
    assign ram_addr = (addr_sel == 1'b0) ? pc_out : ir_operand;

    // ---------------------------------------------------------
    // 3. ALU Operand B & Register Write-Back Multiplexers
    // ---------------------------------------------------------
    assign alu_b_in = (alu_src_sel == 2'b01) ? {4'b0000, ir_operand} : ram_data_out;

    // Handle LDA (0001), LDI (0101), AND (1001), OR (1010), XOR (1011), and ADD/SUB
    assign reg_write_data = (ir_opcode == 4'b0001 || ir_opcode == 4'b0101) ? alu_b_in :
                            (ir_opcode == 4'b1001) ? (acc_out & alu_b_in) :
                            (ir_opcode == 4'b1010) ? (acc_out | alu_b_in) :
                            (ir_opcode == 4'b1011) ? (acc_out ^ alu_b_in) :
                            alu_result;

    // ---------------------------------------------------------
    // 4. Instantiate Your Exact Modules
    // ---------------------------------------------------------
    counter PC_UNIT (
        .clk       (clk),
        .load      (pc_load),
        .inc       (pc_inc),
        .reset     (reset),
        .jump_addr (ir_operand),
        .count     (pc_out)
    );

    ram_16x8 RAM_UNIT (
        .clk      (clk),
        .write_en (ram_we),
        .addr     (ram_addr),
        .data_in  (acc_out),
        .data_out (ram_data_out)
    );

    instruction_register IR_UNIT (
        .clk      (clk),
        .reset    (reset),
        .load     (ir_load),
        .instr_in (ram_data_out),
        .opcode   (ir_opcode),
        .operand  (ir_operand)
    );

    register_bank REGS_UNIT (
        .clk        (clk),
        .reset      (reset),
        .write_en   (reg_we),
        .write_addr (2'b00),          // R0 acts as Accumulator
        .write_data (reg_write_data),
        .read_addr1 (2'b00),          // Read R0
        .read_addr2 (2'b01),
        .read_data1 (acc_out),
        .read_data2 ()
    );

    alu ALU_UNIT (
        .a      (acc_out),
        .b      (alu_b_in),
        .sub    (alu_op[0]),          // 0 = ADD (000), 1 = SUB (001)
        .result (alu_result),
        .carry  (alu_carry),
        .zero   (alu_zero)
    );

    control_unit CU_UNIT (
        .clk         (clk),
        .reset       (reset),
        .opcode      (ir_opcode),
        .zero_flag   (zero_flag),
        .carry_flag  (carry_flag),
        .pc_inc      (pc_inc),
        .pc_load     (pc_load),
        .ir_load     (ir_load),
        .addr_sel    (addr_sel),
        .ram_we      (ram_we),
        .reg_we      (reg_we),
        .alu_src_sel (alu_src_sel),
        .alu_op      (alu_op),
        .out_load    (out_load),
        .halted      (halted)
    );

    // ---------------------------------------------------------
    // 5. Flag Registers & Output Display Register
    // ---------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            zero_flag   <= 1'b0;
            carry_flag  <= 1'b0;
            out_display <= 8'b0000_0000;
        end else begin
            // Update Zero/Carry flags on ADD (0010) and SUB (0011)
            if (reg_we && (ir_opcode == 4'b0010 || ir_opcode == 4'b0011)) begin
                zero_flag  <= alu_zero;
                carry_flag <= alu_carry;
            end
            // Latch Output Display on OUT (1110)
            if (out_load) begin
                out_display <= acc_out;
            end
        end
    end

endmodule