module pc (
    input  wire clk,
    input  wire        rst,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc_out
);

    always @(posedge clk) begin
        if (rst)
            pc_out <= 32'h00400000; // Change to 32'h00000000 if your lab starts PC at 0
        else
            pc_out <= pc_next;
    end

endmodule