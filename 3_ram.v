module ram_16x8 (
    input  wire       clk,       // Clock signal
    input  wire       write_en,  // 1 = Write 'data_in' into mem[addr] (STA instruction)
    input  wire [3:0] addr,      // 4-bit address (0 to 15)
    input  wire [7:0] data_in,   // 8-bit data to store into RAM
    output wire [7:0] data_out   // 8-bit instruction or data read from RAM
);

    // 16 bytes of RAM 
    reg [7:0] mem [0:15];
    integer i;

    
    initial begin
        // Fill all 16 slots with NOP (0000_0000) first
        for (i = 0; i < 16; i = i + 1)
            mem[i] = 8'b0000_0000;

        // Sample Program: Compute 14 + 28 = 42, display it, and halt
        //         Opcode_Operand
        mem[0]  = 8'b0001_1110; // 0001 (LDA) | 1110 (addr 14) -> A = RAM[14] (14)
        mem[1]  = 8'b0010_1111; // 0010 (ADD) | 1111 (addr 15) -> A = A + RAM[15] (28)
        mem[2]  = 8'b1110_0000; // 1110 (OUT) | 0000 (unused)  -> Display A (42)
        mem[3]  = 8'b1111_0000; // 1111 (HLT) | 0000 (unused)  -> Stop CPU

        // Data section (8-bit binary numbers)
        mem[14] = 8'b0000_1110; // 14 in binary
        mem[15] = 8'b0001_1100; // 28 in binary
    end

    // Synchronous write (writes on rising clock edge when write_en = 1)
    always @(posedge clk) begin
        if (write_en)
            mem[addr] <= data_in;
    end

    // Asynchronous read (immediately outputs whatever is at 'addr')
    assign data_out = mem[addr];

endmodule