
// jump addr is for jumping from one addr to another addr it is an essential in a CPU
module counter (
    input  wire       clk,
    input  wire       load,
    input  wire       inc,
    input  wire       reset,
    input  wire [3:0] jump_addr,
    output reg  [3:0] count
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 4'd0;              // Start at address 0
        else if (load)
            count <= jump_addr;         // Jump to new address
        else if (inc)
            count <= count + 4'd1;      // Move to next instruction
    end

endmodule