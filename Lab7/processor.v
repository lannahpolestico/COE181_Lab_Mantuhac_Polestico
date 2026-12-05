module processor (
    input        clock,
    input        reset,
    // Serial I/O ports (must match testbench.v and lab spec exactly)
    input  [7:0] serial_in,
    input        serial_valid_in,
    input        serial_ready_in,
    output [7:0] serial_out,
    output       serial_rden_out,
    output       serial_wren_out
);

    // UPDATE THIS PATH to your blank.memh file (no spaces, use forward slashes)
    localparam BLANK_FILE = "C:/mips_lab/blank.memh";

    // ---------------------------------------------------------
    // 1. Datapath Wires (the arrows connecting boxes)
    // ---------------------------------------------------------
    wire [31:0] pc_current;
    wire [31:0] pc_plus_4;
    wire [31:0] instruction;

    wire [4:0]  write_reg_addr;
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] sign_ext_imm;

    wire [31:0] alu_input_b;
    wire [31:0] alu_result;
    wire        alu_branch;
    wire        alu_jump;

    wire [31:0] mem_read_data;
    wire [31:0] write_back_data;

    // ---------------------------------------------------------
    // 2. Placeholder Control Wires (connected to Control Unit in next lab)
    // ---------------------------------------------------------
    wire        reg_dst;
    wire        reg_write;
    wire        alu_src;
    wire [5:0]  alu_func;
    wire        mem_read;
    wire        mem_write;
    wire        mem_to_reg;

//PC AND INSTRUCTION FETCH
    pc pc_block (
        .clk     (clock),
        .rst     (reset),
        .pc_next (pc_plus_4),
        .pc_out  (pc_current)
    );

    adder pc_adder (
        .a   (pc_current),
        .b   (32'd4),
        .out (pc_plus_4)
    );

    // Note: addr_in connects to pc_plus_4 (PC_next) because inst_rom is clocked
    inst_rom #(
        .INIT_PROGRAM (BLANK_FILE)
    ) instruction_memory (
        .clock    (clock),
        .reset    (reset),
        .addr_in  (pc_plus_4),
        .data_out (instruction)
    );

//DECODE AND REGISTER FILE
    mux2 #(.WIDTH(5)) reg_dst_mux (
        .in0 (instruction[20:16]),
        .in1 (instruction[15:11]),
        .sel (reg_dst),
        .out (write_reg_addr)
    );

    register_file reg_file (
        .clk (clock),
        .we  (reg_write),
        .ra1 (instruction[25:21]),
        .ra2 (instruction[20:16]),
        .wa  (write_reg_addr),
        .wd  (write_back_data),
        .rd1 (read_data1),
        .rd2 (read_data2)
    );

    sign_extender imm_extender (
        .in  (instruction[15:0]),
        .out (sign_ext_imm)
    );

// EXECUTE
    mux2 #(.WIDTH(32)) alu_src_mux (
        .in0 (read_data2),
        .in1 (sign_ext_imm),
        .sel (alu_src),
        .out (alu_input_b)
    );

    alu main_alu (
        .Func_in    (alu_func),
        .A_in       (read_data1),
        .B_in       (alu_input_b),
        .O_out      (alu_result),
        .Branch_out (alu_branch),
        .Jump_out   (alu_jump)
    );

// DATA MEMORY
    data_memory #(
        .INIT_PROGRAM0 (BLANK_FILE),
        .INIT_PROGRAM1 (BLANK_FILE),
        .INIT_PROGRAM2 (BLANK_FILE),
        .INIT_PROGRAM3 (BLANK_FILE)
    ) ram (
        .clock           (clock),
        .reset           (reset),
        .addr_in         (alu_result),
        .writedata_in    (read_data2),
        .re_in           (mem_read),
        .we_in           (mem_write),
        .size_in         (2'b11),          // Hardwired to 2'b11 (4-byte word)
        .readdata_out    (mem_read_data),
        // Serial ports wired straight out to processor ports
        .serial_in       (serial_in),
        .serial_ready_in (serial_ready_in),
        .serial_valid_in (serial_valid_in),
        .serial_out      (serial_out),
        .serial_rden_out (serial_rden_out),
        .serial_wren_out (serial_wren_out)
    );

//WRITE BACK
    mux2 #(.WIDTH(32)) mem_to_reg_mux (
        .in0 (alu_result),
        .in1 (mem_read_data),
        .sel (mem_to_reg),
        .out (write_back_data)
    );

endmodule