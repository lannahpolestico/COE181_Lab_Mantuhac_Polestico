module pc #(
    parameter RESET_ADDR = 32'h00400000
) (
    input             clk,
    input             rst,
    input      [31:0] pc_next,
    output reg [31:0] pc_out
);

    // Update the PC only on the rising edge of the clock
    always @(posedge clk) begin
        if (rst == 1'b1) begin
            pc_out <= RESET_ADDR;   // Reset to starting address (0x00400000)
        end else begin
            pc_out <= pc_next;      // Move to the next instruction address
        end
    end

endmodule