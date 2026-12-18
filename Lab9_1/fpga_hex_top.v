`timescale 1ns / 1ps

module fpga_hex_top #(
    // Update these 5 paths for the benchmark you want to display (no spaces)
    parameter INST_ROM_FILE  = "C:/mips_lab9/memh/hello_world/hello_world.inst_rom.memh",
    parameter DATA_RAM0_FILE = "C:/mips_lab9/memh/hello_world/hello_world.data_ram0.memh",
    parameter DATA_RAM1_FILE = "C:/mips_lab9/memh/hello_world/hello_world.data_ram1.memh",
    parameter DATA_RAM2_FILE = "C:/mips_lab9/memh/hello_world/hello_world.data_ram2.memh",
    parameter DATA_RAM3_FILE = "C:/mips_lab9/memh/hello_world/hello_world.data_ram3.memh",

    // Board defaults: 50 MHz / (2*5) = 5 MHz CPU clock, 2,500,000 ticks = 0.5 s/step
    // Override these in simulation so you don't wait millions of cycles
    parameter integer DIV_HALF     = 5,
    parameter integer SCROLL_TICKS = 2500000
) (
    input  wire       clk_50,       // CLOCK_50
    input  wire       key_reset_n,  // KEY[0] (active-low pushbutton)
    output wire       led_done,     // LEDR[0]: turns on once output is captured
    output wire [6:0] HEX5,         // Leftmost digit (active-low: {g,f,e,d,c,b,a})
    output wire [6:0] HEX4,
    output wire [6:0] HEX3,
    output wire [6:0] HEX2,
    output wire [6:0] HEX1,
    output wire [6:0] HEX0          // Rightmost digit
);

    // ---------------------------------------------------
    // 1. Even clock divider (50% duty cycle for negedge RAM)
    // ---------------------------------------------------
    reg [7:0] div_cnt = 8'd0;
    reg       cpu_clk = 1'b0;

    always @(posedge clk_50) begin
        if (div_cnt == DIV_HALF - 1) begin
            div_cnt <= 8'd0;
            cpu_clk <= ~cpu_clk;
        end else begin
            div_cnt <= div_cnt + 8'd1;
        end
    end

    // ---------------------------------------------------
    // 2. Synchronized reset (self-resets after programming)
    // ---------------------------------------------------
    reg [1:0] rst_pipe = 2'b11;

    always @(posedge cpu_clk) begin
        rst_pipe <= {rst_pipe[0], ~key_reset_n};
    end

    wire rst_cpu = rst_pipe[1];

    // ---------------------------------------------------
    // 3. MIPS Single-Cycle Processor
    // ---------------------------------------------------
    wire [7:0] serial_out;
    wire       serial_rden_out;
    wire       serial_wren_out;

    processor #(
        .INST_ROM_FILE  (INST_ROM_FILE),
        .DATA_RAM0_FILE (DATA_RAM0_FILE),
        .DATA_RAM1_FILE (DATA_RAM1_FILE),
        .DATA_RAM2_FILE (DATA_RAM2_FILE),
        .DATA_RAM3_FILE (DATA_RAM3_FILE)
    ) cpu (
        .clock           (cpu_clk),
        .reset           (rst_cpu),
        .serial_in       (8'd0),
        .serial_valid_in (1'b0),
        .serial_ready_in (1'b1),
        .serial_out      (serial_out),
        .serial_rden_out (serial_rden_out),
        .serial_wren_out (serial_wren_out)
    );

    // ---------------------------------------------------
    // 4. Character buffer (64 bytes, padded with spaces) + scroller
    // ---------------------------------------------------
    reg [7:0]  msg_buf [0:63];
    reg [5:0]  msg_len    = 6'd0;
    reg [5:0]  scroll_idx = 6'd0;
    reg [31:0] scroll_cnt = 32'd0;
    integer    i;

    always @(posedge cpu_clk) begin
        if (rst_cpu) begin
            msg_len    <= 6'd0;
            scroll_idx <= 6'd0;
            scroll_cnt <= 32'd0;
            for (i = 0; i < 64; i = i + 1) begin
                msg_buf[i] <= 8'h20; // Fill with spaces
            end
        end else begin
            // Capture emitted printable characters (skip \n, \r, \0)
            if (serial_wren_out && (msg_len < 6'd48)) begin
                if (serial_out != 8'h0A && serial_out != 8'h0D && serial_out != 8'h00) begin
                    msg_buf[msg_len] <= serial_out;
                    msg_len          <= msg_len + 6'd1;
                end
            end

            // Scroll 1 character right-to-left every SCROLL_TICKS cycles
            if (msg_len > 6'd0) begin
                if (scroll_cnt >= SCROLL_TICKS - 1) begin
                    scroll_cnt <= 32'd0;
                    if (scroll_idx >= msg_len)
                        scroll_idx <= 6'd0;
                    else
                        scroll_idx <= scroll_idx + 6'd1;
                end else begin
                    scroll_cnt <= scroll_cnt + 32'd1;
                end
            end
        end
    end

    assign led_done = (msg_len > 6'd0);

    // ---------------------------------------------------
    // 5. Active-low 7-segment ASCII decoder (0 = ON, 1 = OFF)
    //    Bit order: {g, f, e, d, c, b, a}
    // ---------------------------------------------------
    function [6:0] ascii_to_7seg;
        input [7:0] ch;
        begin
            case (ch)
                8'h30: ascii_to_7seg = 7'b1000000; // '0'
                8'h31: ascii_to_7seg = 7'b1111001; // '1'
                8'h32: ascii_to_7seg = 7'b0100100; // '2'
                8'h33: ascii_to_7seg = 7'b0110000; // '3'
                8'h34: ascii_to_7seg = 7'b0011001; // '4'
                8'h35: ascii_to_7seg = 7'b0010010; // '5'
                8'h36: ascii_to_7seg = 7'b0000010; // '6'
                8'h37: ascii_to_7seg = 7'b1111000; // '7'
                8'h38: ascii_to_7seg = 7'b0000000; // '8'
                8'h39: ascii_to_7seg = 7'b0010000; // '9'
                8'h48, 8'h68: ascii_to_7seg = 7'b0001001; // 'H' / 'h'
                8'h45, 8'h65: ascii_to_7seg = 7'b0000110; // 'E' / 'e'
                8'h4C, 8'h6C: ascii_to_7seg = 7'b1000111; // 'L' / 'l'
                8'h4F, 8'h6F: ascii_to_7seg = 7'b0100011; // 'o' (avoids looking like '0')
                8'h57, 8'h77: ascii_to_7seg = 7'b1000001; // 'W' -> 'U' (closest single-digit shape)
                8'h52, 8'h72: ascii_to_7seg = 7'b0101111; // 'r'
                8'h44, 8'h64: ascii_to_7seg = 7'b0100001; // 'd'
                8'h2D: ascii_to_7seg = 7'b0111111; // '-'
                8'h2C: ascii_to_7seg = 7'b1110111; // ',' (bottom bar separator)
                default: ascii_to_7seg = 7'b1111111; // Blank / space
            endcase
        end
    endfunction

    wire [7:0] ch5 = msg_buf[scroll_idx];
    wire [7:0] ch4 = msg_buf[scroll_idx + 6'd1];
    wire [7:0] ch3 = msg_buf[scroll_idx + 6'd2];
    wire [7:0] ch2 = msg_buf[scroll_idx + 6'd3];
    wire [7:0] ch1 = msg_buf[scroll_idx + 6'd4];
    wire [7:0] ch0 = msg_buf[scroll_idx + 6'd5];

    assign HEX5 = ascii_to_7seg(ch5);
    assign HEX4 = ascii_to_7seg(ch4);
    assign HEX3 = ascii_to_7seg(ch3);
    assign HEX2 = ascii_to_7seg(ch2);
    assign HEX1 = ascii_to_7seg(ch1);
    assign HEX0 = ascii_to_7seg(ch0);

endmodule