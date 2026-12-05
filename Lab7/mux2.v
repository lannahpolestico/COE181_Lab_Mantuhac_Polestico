module mux2 #(
    parameter WIDTH = 32
) (
    input      [WIDTH-1:0] in0,
    input      [WIDTH-1:0] in1,
    input                  sel,
    output reg [WIDTH-1:0] out
);

    // Combinational switch: updates immediately when any input changes
    always @(*) begin
        if (sel == 1'b0) begin
            out = in0;
        end else begin
            out = in1;
        end
    end

endmodule