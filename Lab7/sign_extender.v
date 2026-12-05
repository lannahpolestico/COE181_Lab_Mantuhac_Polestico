module sign_extender (
    input      [15:0] in,
    output reg [31:0] out
);

    always @(*) begin
        if (in[15] == 1'b1) begin
            // Negative number: fill upper 16 bits with 1s
            out = {16'hFFFF, in};
        end else begin
            // Positive number: fill upper 16 bits with 0s
            out = {16'h0000, in};
        end
    end

endmodule