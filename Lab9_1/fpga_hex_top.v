`timescale 1ns / 1ps

module fpga_hex_top #(
    // Update these 5 paths for the benchmark you want to flash (no spaces)
    parameter INST_ROM_FILE  = "C:/mips_lab9/fib/fib.inst_rom.memh",
    parameter DATA_RAM0_FILE = "C:/mips_lab9/fib/fib.data_ram0.memh",
    parameter DATA_RAM1_FILE = "C:/mips_lab9/fib/fib.data_ram1.memh",
    parameter DATA_RAM2_FILE = "C:/mips_lab9/fib/fib.data_ram2.memh",
    parameter DATA_RAM3_FILE = "C:/mips_lab9/fib/fib.data_ram3.memh",

    // Board defaults: 50 MHz / (2*5) = 5 MHz CPU clock, 2,500,000 ticks = 0.5 s/step
    // Set SCROLL_TICKS to 5000000 for 1.0 s/step; override both in simulation
    parameter DIV_HALF     = 5,
    parameter SCROLL_TICKS = 2500000
) (
    input  wire       clk_50,       // CLOCK_50 (PIN_AF14)
    input  wire       key_reset_n,  // KEY[0] (PIN_AA14, active-low)
    output wire       led_done,     // LEDR[0] (PIN_V16): ON once first char is captured
    output wire [6:0] HEX1,         // Left / tens digit (active-low: {g,f,e,d,c,b,a})
    output wire [6:0] HEX0          // Right / ones or letter digit (active-low)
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
    // 2. Synchronized reset (also self-resets after flash)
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
    // 4. Unified capture buffer + player (up to 31 slots)
    //    - 1-digit number -> (" ", d)   (HEX1 off, HEX0 = d)
    //    - 2-digit number -> (d1, d2)   (HEX1 = d1, HEX0 = d2)
    //    - Letter         -> (" ", ch)  (HEX1 off, HEX0 = ch)
    //    - Word space     -> (" ", " ") (only after letters)
    // ---------------------------------------------------
    reg [7:0]  slot_left  [0:31];
    reg [7:0]  slot_right [0:31];
    reg [5:0]  slot_len   = 6'd0;   // Number of stored slots (0..31)
    reg        in_num     = 1'b0;   // 1 while reading digits of current number
    reg        saw_letter = 1'b0;   // 1 while inside text (enables space gaps)
    reg [5:0]  scroll_idx = 6'd0;   // Current slot (slot_len = blank loop pause)
    reg [31:0] scroll_cnt = 32'd0;
    integer    i;

    wire is_digit  = (serial_out >= "0") && (serial_out <= "9");
    wire is_letter = ((serial_out >= "A") && (serial_out <= "Z")) ||
                     ((serial_out >= "a") && (serial_out <= "z"));
    wire [4:0] cur_idx = slot_len[4:0] - 5'd1;

    always @(posedge cpu_clk) begin
        if (rst_cpu) begin
            for (i = 0; i < 32; i = i + 1) begin
                slot_left[i]  <= 8'h20;
                slot_right[i] <= 8'h20;
            end
            slot_len   <= 6'd0;
            in_num     <= 1'b0;
            saw_letter <= 1'b0;
            scroll_idx <= 6'd0;
            scroll_cnt <= 32'd0;
        end else begin
            if (serial_wren_out) begin
                if (is_digit) begin
                    saw_letter <= 1'b0;
                    if (!in_num) begin
                        // First digit -> HEX0 only (HEX1 blank)
                        if (slot_len < 6'd31) begin
                            slot_left[slot_len[4:0]]  <= 8'h20;
                            slot_right[slot_len[4:0]] <= serial_out;
                            slot_len                  <= slot_len + 6'd1;
                            in_num                    <= 1'b1;
                        end
                    end else begin
                        // Second digit -> shift first digit to HEX1, new digit to HEX0
                        slot_left[cur_idx]  <= slot_right[cur_idx];
                        slot_right[cur_idx] <= serial_out;
                    end
                end else if (is_letter) begin
                    // Letters go on HEX0 only (HEX1 blank)
                    in_num     <= 1'b0;
                    saw_letter <= 1'b1;
                    if (slot_len < 6'd31) begin
                        slot_left[slot_len[4:0]]  <= 8'h20;
                        slot_right[slot_len[4:0]] <= serial_out;
                        slot_len                  <= slot_len + 6'd1;
                    end
                end else begin
                    // Any non-alphanumeric byte ends the current number
                    in_num <= 1'b0;
                    // Keep a blank gap between words in text (ignore spaces in number lists)
                    if ((serial_out == 8'h20) && saw_letter && (slot_len < 6'd31)) begin
                        slot_left[slot_len[4:0]]  <= 8'h20;
                        slot_right[slot_len[4:0]] <= 8'h20;
                        slot_len                  <= slot_len + 6'd1;
                        saw_letter                <= 1'b0;
                    end
                end
            end

            // Step through 0..slot_len (index == slot_len is a blank loop pause)
            if (slot_len > 6'd0) begin
                if (scroll_cnt >= SCROLL_TICKS - 1) begin
                    scroll_cnt <= 32'd0;
                    if (scroll_idx >= slot_len)
                        scroll_idx <= 6'd0;
                    else
                        scroll_idx <= scroll_idx + 6'd1;
                end else begin
                    scroll_cnt <= scroll_cnt + 32'd1;
                end
            end
        end
    end

    assign led_done = (slot_len > 6'd0);

    // ---------------------------------------------------
    // 5. Active-low ASCII to 7-segment decoder (0 = ON, 1 = OFF)
    //    Bit order: {g, f, e, d, c, b, a}
    // ---------------------------------------------------
    function [6:0] ascii_to_7seg;
        input [7:0] ch;
        begin
            case (ch)
                "0":      ascii_to_7seg = 7'b1000000;
                "1":      ascii_to_7seg = 7'b1111001;
                "2":      ascii_to_7seg = 7'b0100100;
                "3":      ascii_to_7seg = 7'b0110000;
                "4":      ascii_to_7seg = 7'b0011001;
                "5":      ascii_to_7seg = 7'b0010010;
                "6":      ascii_to_7seg = 7'b0000010;
                "7":      ascii_to_7seg = 7'b1111000;
                "8":      ascii_to_7seg = 7'b0000000;
                "9":      ascii_to_7seg = 7'b0010000;
                "H", "h": ascii_to_7seg = 7'b0001001;
                "E", "e": ascii_to_7seg = 7'b0000110;
                "L", "l": ascii_to_7seg = 7'b1000111;
                "O", "o": ascii_to_7seg = 7'b0100011;
                "W", "w": ascii_to_7seg = 7'b1000001; // Renders as U on 7-seg
                "R", "r": ascii_to_7seg = 7'b0101111;
                "D", "d": ascii_to_7seg = 7'b0100001;
                "-":      ascii_to_7seg = 7'b0111111;
                ",":      ascii_to_7seg = 7'b1110111;
                default:  ascii_to_7seg = 7'b1111111; // Blank / space
            endcase
        end
    endfunction

    // Blank on the end-of-sequence pause and during the last 20% of each step
    // so repeated chars/numbers ("ll", "1" -> "1") visibly blink
    wire       show_blank = (scroll_idx == slot_len) ||
                            (scroll_cnt >= ((SCROLL_TICKS / 5) * 4));
    wire [4:0] disp_idx   = scroll_idx[4:0];

    assign HEX1 = show_blank ? 7'b1111111 : ascii_to_7seg(slot_left[disp_idx]);
    assign HEX0 = show_blank ? 7'b1111111 : ascii_to_7seg(slot_right[disp_idx]);

endmodule
