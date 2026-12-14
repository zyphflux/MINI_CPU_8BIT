module alu (
    input  wire [7:0] a,        // First 8-bit number (from Register A)
    input  wire [7:0] b,        // Second 8-bit number (from Register B)
    input  wire       sub,      // if we want to sub then 1 if add then 0
    output wire [7:0] result,   // 8-bit sum
    output wire       carry,    // Carry / No-borrow flag
    output wire       zero      // 1 if result == 0, else 0 for zero flag
);

    // 9-bit wire holds the 8-bit answer + 1 extra bit for overflow/borrow
    wire [8:0] sum9;

    assign sum9   = sub ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
    assign result = sum9[7:0];
    assign carry  = sub ? ~sum9[8] : sum9[8];
    assign zero   = (result == 8'd0);

endmodule