// this module is a hardware selector switch that routes either in0 
// (when sel == 0) or in1 (when sel == 1) to out

module mux2 #(
    //2^5 since this mux is both 5-bit for destination reg rd or rt
    //and 32-bit for choosing what 32-bit data values
    parameter WIDTH = 32 
) (
    input [WIDTH-1:0] in0, 
    input [WIDTH-1:0] in1,
    input sel,
    output reg [WIDTH-1:0] out
);

    // Combinational switch: updates immediately when any input changes
    //if and else guarantees Quartus synthesizes pure combinational logic 
    //rather than an accidental memory latch.
    always @(*) begin
        if (sel == 1'b0) begin
            out = in0;
        end else begin
            out = in1;
        end
    end

endmodule