module control_unit (
    input  wire       clk,          // System clock
    input  wire       reset,        // 1 = Reset FSM to T0
    input  wire [3:0] opcode,       // 4-bit opcode from Instruction Register
    input  wire       zero_flag,    // 1 = ALU result is 0 (for JZ)
    input  wire       carry_flag,   // 1 = ALU produced carry/borrow (for JC)

    // Control signals sent to the rest of the CPU
    output reg        pc_inc,       // 1 = Increment PC (PC + 1)
    output reg        pc_load,      // 1 = Jump PC to operand (JMP/JC/JZ)
    output reg        ir_load,      // 1 = Latch RAM output into Instruction Register
    output reg        addr_sel,     // 0 = RAM addr from PC, 1 = RAM addr from IR operand
    output reg        ram_we,       // 1 = Write Accumulator into RAM (STA)
    output reg        reg_we,       // 1 = Write into Accumulator (R0)
    output reg  [1:0] alu_src_sel,  // 00 = RAM data, 01 = Immediate operand, 10 = Pass-through
    output reg  [2:0] alu_op,       // ALU operation code (matches 1_alu.v)
    output reg        out_load,     // 1 = Latch Accumulator into Output Display
    output reg        halted        // 1 = CPU stopped (HLT)
);

    // ---------------------------------------------------------
    // 1. FSM States (T-states)
    // ---------------------------------------------------------
    localparam S_FETCH_ADDR = 3'b000, // T0: Put PC on RAM address bus
               S_FETCH_INST = 3'b001, // T1: Load IR from RAM, increment PC
               S_DECODE     = 3'b010, // T2: Switch RAM addr to operand if needed
               S_EXECUTE    = 3'b011, // T3: Execute operation
               S_HALT       = 3'b100; // Frozen state for HLT

    reg [2:0] state, next_state;

    // ---------------------------------------------------------
    // 2. SAP-1+ Opcodes (4-bit binary)
    // ---------------------------------------------------------
    localparam OP_NOP = 4'b0000,
               OP_LDA = 4'b0001,
               OP_ADD = 4'b0010,
               OP_SUB = 4'b0011,
               OP_STA = 4'b0100,
               OP_LDI = 4'b0101,
               OP_JMP = 4'b0110,
               OP_JC  = 4'b0111,
               OP_JZ  = 4'b1000,
               OP_AND = 4'b1001,
               OP_OR  = 4'b1010,
               OP_XOR = 4'b1011,
               OP_OUT = 4'b1110,
               OP_HLT = 4'b1111;

    // ---------------------------------------------------------
    // 3. State Register (Sequential)
    // ---------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= S_FETCH_ADDR;
        else
            state <= next_state;
    end

    // ---------------------------------------------------------
    // 4. Next-State Logic (Combinational)
    // ---------------------------------------------------------
    always @(*) begin
        case (state)
            S_FETCH_ADDR: next_state = S_FETCH_INST;
            S_FETCH_INST: next_state = S_DECODE;
            S_DECODE:     next_state = S_EXECUTE;
            S_EXECUTE: begin
                if (opcode == OP_HLT)
                    next_state = S_HALT;
                else
                    next_state = S_FETCH_ADDR;
            end
            S_HALT:       next_state = S_HALT; // Stay halted until reset
            default:      next_state = S_FETCH_ADDR;
        endcase
    end

    // ---------------------------------------------------------
    // 5. Control Signal Outputs (Combinational)
    // ---------------------------------------------------------
    always @(*) begin
        // Default: turn ALL control signals OFF (0) to prevent latches
        pc_inc      = 1'b0;
        pc_load     = 1'b0;
        ir_load     = 1'b0;
        addr_sel    = 1'b0;
        ram_we      = 1'b0;
        reg_we      = 1'b0;
        alu_src_sel = 2'b00;
        alu_op      = 3'b000;
        out_load    = 1'b0;
        halted      = 1'b0;

        case (state)
            // T0: Point RAM address to Program Counter
            S_FETCH_ADDR: begin
                addr_sel = 1'b0;
            end

            // T1: Latch instruction from RAM into IR, advance PC
            S_FETCH_INST: begin
                addr_sel = 1'b0;
                ir_load  = 1'b1;
                pc_inc   = 1'b1;
            end

            // T2: Point RAM address to Operand (for memory instructions)
            S_DECODE: begin
                addr_sel = 1'b1;
            end

            // T3: Execute based on decoded 4-bit opcode
            S_EXECUTE: begin
                addr_sel = 1'b1;

                case (opcode)
                    OP_NOP: begin
                        // Do nothing
                    end

                    OP_LDA: begin
                        alu_src_sel = 2'b00; // Select RAM[operand]
                        alu_op      = 3'b101; // Pass B through ALU (check your 1_alu.v pass code)
                        reg_we      = 1'b1;  // Save into Accumulator (R0)
                    end

                    OP_ADD: begin
                        alu_src_sel = 2'b00; // Select RAM[operand]
                        alu_op      = 3'b000; // ADD (A + B)
                        reg_we      = 1'b1;
                    end

                    OP_SUB: begin
                        alu_src_sel = 2'b00; // Select RAM[operand]
                        alu_op      = 3'b001; // SUB (A - B)
                        reg_we      = 1'b1;
                    end

                    OP_STA: begin
                        ram_we      = 1'b1;  // Write Accumulator into RAM[operand]
                    end

                    OP_LDI: begin
                        alu_src_sel = 2'b01; // Select 4-bit immediate operand
                        alu_op      = 3'b101; // Pass immediate through ALU
                        reg_we      = 1'b1;
                    end

                    OP_JMP: begin
                        pc_load     = 1'b1;  // Jump PC to operand
                    end

                    OP_JC: begin
                        if (carry_flag)
                            pc_load = 1'b1;  // Jump only if Carry == 1
                    end

                    OP_JZ: begin
                        if (zero_flag)
                            pc_load = 1'b1;  // Jump only if Zero == 1
                    end

                    OP_AND: begin
                        alu_src_sel = 2'b00;
                        alu_op      = 3'b010; // Bitwise AND
                        reg_we      = 1'b1;
                    end

                    OP_OR: begin
                        alu_src_sel = 2'b00;
                        alu_op      = 3'b011; // Bitwise OR
                        reg_we      = 1'b1;
                    end

                    OP_XOR: begin
                        alu_src_sel = 2'b00;
                        alu_op      = 3'b100; // Bitwise XOR
                        reg_we      = 1'b1;
                    end

                    OP_OUT: begin
                        out_load    = 1'b1;  // Display Accumulator on output port
                    end

                    OP_HLT: begin
                        halted      = 1'b1;
                    end

                    default: begin
                        // Safe NOP for undefined opcodes
                    end
                endcase
            end

            S_HALT: begin
                halted = 1'b1;
            end
        endcase
    end

endmodule