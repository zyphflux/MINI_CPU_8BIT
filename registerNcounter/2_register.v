module register(input clk,input load,input reset,input wire[7:0]d,output reg[7:0]q);


    always @(posedge clk or posedge reset) begin
        if (reset)
            q <= 8'd0;
        else if (load)
            q <= d;
    end

endmodule