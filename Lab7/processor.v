module processor (
    input        clock,
    input        reset,

    // Serial I/O ports (wired straight through to data_memory)
    input  [7:0] serial_in,
    input        serial_valid_in,
    input        serial_ready_in,
    output [7:0] serial_out,
    output       serial_rden_out,
    output       serial_wren_out
);

    // Path to blank.memh (folder path must have no spaces)
    localparam BLANK_FILE = "C:/mips_lab/blank.memh";

    // =========================================================================
    // 1. DATAPATH WIRES (Grouped by MIPS Stage)
    // =========================================================================

    // Stage 1: Instruction Fetch
    wire [31:0] pc_current;         // Current instruction address
    wire [31:0] pc_plus_4;          // Next sequential address (PC + 4)
    wire [31:0] pc_next;            // Final next PC after branch/jump muxes
    wire [31:0] instruction;        // 32-bit machine instruction from ROM

    // Instruction Bit-Fields (split out for readability)
    wire [4:0]  rs           = instruction[25:21];  // Source register 1
    wire [4:0]  rt           = instruction[20:16];  // Source register 2 / I-type dest
    wire [4:0]  rd           = instruction[15:11];  // R-type destination register
    wire [15:0] imm_16       = instruction[15:0];   // 16-bit immediate value
    wire [25:0] jump_addr_26 = instruction[25:0];   // 26-bit jump address

    // Stage 2: Decode & Register File
    wire [4:0]  write_reg;          // Chosen destination register (rt or rd)
    wire [31:0] reg_data1;          // Value read from rs
    wire [31:0] reg_data2;          // Value read from rt
    wire [31:0] imm_extended;       // 32-bit sign-extended immediate

    // Stage 3: Execute & Branch/Jump Address Calculation
    wire [31:0] alu_b;              // Second ALU input (reg_data2 or imm_extended)
    wire [31:0] alu_result;         // 32-bit ALU output
    wire        branch_taken;       // 1 if branch condition is true
    wire        jump_taken;         // 1 if instruction is a jump
    wire [31:0] branch_offset;      // Sign-extended immediate shifted left by 2
    wire [31:0] branch_target;      // Target address if branch is taken
    wire [31:0] pc_after_branch;    // Output of branch mux
    wire [31:0] jump_target;        // Target address if jump is taken

    // Stage 4 & 5: Data Memory & Write-Back
    wire [31:0] mem_read_data;      // Word loaded from data memory
    wire [31:0] write_back_data;    // Final data written back to register file

    // =========================================================================
    // 2. CONTROL SIGNALS (Left unassigned until Control Unit lab)
    // =========================================================================
    wire        reg_dst;            // 0 = write to rt, 1 = write to rd
    wire        reg_write;          // 1 = enable writing to register file
    wire        alu_src;            // 0 = ALU uses reg_data2, 1 = uses imm_extended
    wire [5:0]  alu_func;           // Selects ALU operation
    wire        mem_read;           // 1 = read from data memory (lw)
    wire        mem_write;          // 1 = write to data memory (sw)
    wire        mem_to_reg;         // 0 = write ALU result, 1 = write memory data

    // =========================================================================
    // STAGE 1: PROGRAM COUNTER & INSTRUCTION FETCH
    // =========================================================================
    pc pc_reg (
        .clk     (clock),
        .rst     (reset),
        .pc_next (pc_next),
        .pc_out  (pc_current)
    );

    adder pc_adder (
        .a   (pc_current),
        .b   (32'd4),
        .out (pc_plus_4)
    );

    // Uses pc_next because inst_rom reads synchronously on the rising clock edge
    inst_rom #(
        .INIT_PROGRAM (BLANK_FILE)
    ) inst_memory (
        .clock    (clock),
        .reset    (reset),
        .addr_in  (pc_next),
        .data_out (instruction)
    );

    // =========================================================================
    // STAGE 2: DECODE & REGISTER FILE
    // =========================================================================
    mux2 #(.WIDTH(5)) reg_dst_mux (
        .in0 (rt),
        .in1 (rd),
        .sel (reg_dst),
        .out (write_reg)
    );

    register_file reg_file (
        .clk           (clock),
        .write_enable  (reg_write),
        .read_address1 (rs),
        .read_address2 (rt),
        .write_address (write_reg),
        .write_data    (write_back_data),
        .read_data1    (reg_data1),
        .read_data2    (reg_data2)
    );

    sign_extender sign_ext (
        .in  (imm_16),
        .out (imm_extended)
    );

    // =========================================================================
    // STAGE 3: EXECUTE & NEXT-PC SELECTION
    // =========================================================================
    mux2 #(.WIDTH(32)) alu_src_mux (
        .in0 (reg_data2),
        .in1 (imm_extended),
        .sel (alu_src),
        .out (alu_b)
    );

    alu mips_alu (
        .Func_in    (alu_func),
        .A_in       (reg_data1),
        .B_in       (alu_b),
        .O_out      (alu_result),
        .Branch_out (branch_taken),
        .Jump_out   (jump_taken)
    );

    // Calculate branch target: (PC + 4) + (sign_extended_imm * 4)
    assign branch_offset = {imm_extended[29:0], 2'b00};

    adder branch_adder (
        .a   (pc_plus_4),
        .b   (branch_offset),
        .out (branch_target)
    );

    mux2 #(.WIDTH(32)) branch_mux (
        .in0 (pc_plus_4),
        .in1 (branch_target),
        .sel (branch_taken),
        .out (pc_after_branch)
    );

    // Calculate jump target: upper 4 bits of (PC + 4) + 26-bit address shifted left by 2
    assign jump_target = {pc_plus_4[31:28], jump_addr_26, 2'b00};

    mux2 #(.WIDTH(32)) jump_mux (
        .in0 (pc_after_branch),
        .in1 (jump_target),
        .sel (jump_taken),
        .out (pc_next)
    );

    // =========================================================================
    // STAGE 4: DATA MEMORY
    // =========================================================================
    data_memory #(
        .INIT_PROGRAM0 (BLANK_FILE),
        .INIT_PROGRAM1 (BLANK_FILE),
        .INIT_PROGRAM2 (BLANK_FILE),
        .INIT_PROGRAM3 (BLANK_FILE)
    ) data_mem (
        .clock           (clock),
        .reset           (reset),
        .addr_in         (alu_result),
        .writedata_in    (reg_data2),
        .re_in           (mem_read),
        .we_in           (mem_write),
        .size_in         (2'b11),           // 4-byte word access
        .readdata_out    (mem_read_data),
        .serial_in       (serial_in),
        .serial_ready_in (serial_ready_in),
        .serial_valid_in (serial_valid_in),
        .serial_out      (serial_out),
        .serial_rden_out (serial_rden_out),
        .serial_wren_out (serial_wren_out)
    );

    // =========================================================================
    // STAGE 5: WRITE-BACK
    // =========================================================================
    mux2 #(.WIDTH(32)) mem_to_reg_mux (
        .in0 (alu_result),
        .in1 (mem_read_data),
        .sel (mem_to_reg),
        .out (write_back_data)
    );

endmodule