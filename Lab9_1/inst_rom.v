`timescale 1ns / 1ps
//this module holds the compiled machine code
/*
** -------------------------------------------------------------------
**  Instruction Rom for Single-Cycle MIPS Processor for Altera FPGAs
**
**  Change Log:
**  1/13/2012 - Adrian Caulfield - Initial Implementation
**
**
**  NOTE:  The Provided Modules do NOT follow the course coding standards
*/

module inst_rom (
	input	clock,
	input reset,
	input [31:0] addr_in,
	output [31:0] data_out
);
	parameter ADDR_WIDTH=8;
	parameter INIT_PROGRAM="C:/mips_lab8/hello_world.inst_rom.memh";

	reg [31:0] rom [0:2**ADDR_WIDTH-1];
	reg [31:0] out;

// converts the memory file's endianness into the 32-bit word order 
//your datapath expects.
	assign data_out = {out[7:0],out[15:8],out[23:16],out[31:24]}; //flip bytes
	
	initial
	begin
		$readmemh(INIT_PROGRAM, rom);
	end
	
// CRUCIAL DESIGN, for example, in PC
// unlike textbook diagrams that connect PC (pc_current) to Instruction Memory, 
// inst_rom.v reads synchronously (always @(posedge clock)). Wiring pc_next into 
// inst_rom means that on the rising clock edge, pc latches pc_next at the exact same
// moment inst_rom fetches the instruction at pc_next—avoiding a one-cycle delay.
	always @(posedge clock) begin
		if (reset) begin
			out <= 32'h00000000;
		end else begin
			out <= rom[addr_in[ADDR_WIDTH+1:2]];
		end
	end

endmodule

