//this module takes a 16-bit immed (I-instruction)
//and turns it into a 32-bit number by copying the 
//sign bit (in[15]) into the upper 16 bits (out[31:16])
module sign_extender (
    input [15:0] in,
    output reg [31:0] out
);

    always @(*) begin
        if (in[15] == 1'b1) begin
            // if MSB is Negative number: fill upper 16 bits with 1s
            out = {16'hFFFF, in};
        end else begin
            // if MSB is Positive number: fill upper 16 bits with 0s
            out = {16'h0000, in};
        end
    end

endmodule