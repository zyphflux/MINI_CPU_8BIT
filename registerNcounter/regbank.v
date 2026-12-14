module register_bank (
    input  wire       clk,         // Clock signal
    input  wire       reset,       // 1 = Clear R0, R1, R2, R3 to 0
    input  wire       write_en,    // 1 = Write 'write_data' into 'write_addr'
    input  wire [1:0] write_addr,  // Destination register (00=R0, 01=R1, 10=R2, 11=R3)
    input  wire [7:0] write_data,  // 8-bit value to store
    input  wire [1:0] read_addr1,  // First source register for ALU input A
    input  wire [1:0] read_addr2,  // Second source register for ALU input B
    output wire [7:0] read_data1,  // Value of selected register 1
    output wire [7:0] read_data2   // Value of selected register 2
);

    // 4 registers, each 8 bits wide (R0, R1, R2, R3)
    reg [7:0] regb [0:3];

    // Synchronous write + asynchronous reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            regb[0] <= 8'd0;
            regb[1] <= 8'd0;
            regb[2] <= 8'd0;
            regb[3] <= 8'd0;
        end else if (write_en) begin
            regb[write_addr] <= write_data;
        end
    end

    // for reading a and b
    assign read_data1 = regb[read_addr1];
    assign read_data2 = regb[read_addr2];

endmodule