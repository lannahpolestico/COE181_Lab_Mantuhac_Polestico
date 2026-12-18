`timescale 1ns / 1ps

module load_data_formatter (
    input  wire [31:0] data_in,
    input  wire [1:0]  addr_low,       // alu_result[1:0]
    input  wire [1:0]  mem_size,       // 00 = byte, 01 = halfword, 11 = word
    input  wire        load_unsigned,  // 0 = sign-extend (LB/LH), 1 = zero-extend (LBU/LHU)
    output reg  [31:0] data_out
);
    reg [7:0]  selected_byte;
    reg [15:0] selected_half;

    always @(*) begin
        // Little-endian byte selection
        case (addr_low)
            2'b00: selected_byte = data_in[7:0];
            2'b01: selected_byte = data_in[15:8];
            2'b10: selected_byte = data_in[23:16];
            2'b11: selected_byte = data_in[31:24];
        endcase

        // Little-endian halfword selection
        selected_half = addr_low[1] ? data_in[31:16] : data_in[15:0];

        // Shift and sign/zero extend based on load size
        case (mem_size)
            2'b00:   data_out = load_unsigned ? {24'b0, selected_byte}
                                              : {{24{selected_byte[7]}}, selected_byte};
            2'b01:   data_out = load_unsigned ? {16'b0, selected_half}
                                              : {{16{selected_half[15]}}, selected_half};
            default: data_out = data_in; // 2'b11 = LW
        endcase
    end
endmodule