// this module is 3-bit D-flipflop register; holds mem address of the 
// instruction currently executing

module pc #(

//Instead of hardcoding a "magic number," a parameter makes the 
//starting address configurable while defaulting to 0x00400000 (since MIPS is byte addressable, PC + 4)
    parameter RESET_ADDR = 32'h00400000
) (
    input clk,
    input rst,
    input [31:0] pc_next,
    output reg [31:0] pc_out
);

    // Update the PC only on the rising edge of the clock
    // <= is a non-blocking assignment required in this block because it is
    // its clocked, so registers update simlutaneously without race conditions 
    always @(posedge clk) begin
        if (rst == 1'b1) begin
            pc_out <= RESET_ADDR;   // Reset to starting address (0x00400000)
        end else begin
            pc_out <= pc_next;      // Move to the next instruction address
        end
    end

endmodule