`timescale 1ns / 1ps

module processor #(
    // Update default paths for each benchmark (folder paths must have no spaces)
    parameter INST_ROM_FILE  = "C:/mips_lab9/hello_world.inst_rom.memh",
    parameter DATA_RAM0_FILE = "C:/mips_lab9/hello_world.data_ram0.memh",
    parameter DATA_RAM1_FILE = "C:/mips_lab9/hello_world.data_ram1.memh",
    parameter DATA_RAM2_FILE = "C:/mips_lab9/hello_world.data_ram2.memh",
    parameter DATA_RAM3_FILE = "C:/mips_lab9/hello_world.data_ram3.memh"
) (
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

    // ===========================================
    // 1. DATAPATH WIRES (Grouped by MIPS Stage)
    // ===========================================

    // Stage 1: Instruction Fetch & Next-PC Logic
    wire [31:0] pc_current;         // Current instruction address
    wire [31:0] pc_plus_4;          // Sequential next address (PC + 4)
    wire [31:0] pc_branch;          // Branch target: (PC + 4) + (sign_ext(imm) << 2)
    wire [31:0] pc_jump;            // Direct jump target: {PC+4[31:28], instr[25:0], 2'b00}
    wire [31:0] pc_next;            // Final next PC fed to pc_reg and inst_rom
    wire [31:0] instruction;        // 32-bit machine instruction from ROM

    // Instruction Bit-Fields
    wire [4:0]  rs     = instruction[25:21];  // Source register 1
    wire [4:0]  rt     = instruction[20:16];  // Source register 2 / I-type dest
    wire [4:0]  rd     = instruction[15:11];  // R-type destination register
    wire [4:0]  shamt  = instruction[10:6];   // Shift amount (SLL/SRL/SRA)
    wire [5:0]  funct  = instruction[5:0];    // R-type function code
    wire [15:0] imm_16 = instruction[15:0];   // 16-bit immediate value

    // Stage 2: Decode & Register File
    wire [4:0]  write_reg;          // Chosen destination register (rt, rd, or $31)
    wire [31:0] reg_data1;          // Value read from rs
    wire [31:0] reg_data2;          // Value read from rt
    wire [31:0] imm_sign_ext;       // 32-bit sign-extended immediate
    wire [31:0] imm_zero_ext  = {16'b0, imm_16};             // Zero-extender (ANDI/ORI/XORI)
    wire [31:0] imm_lui       = {imm_16, 16'b0};             // Upper immediate (LUI)
    wire [31:0] branch_offset = {imm_sign_ext[29:0], 2'b00}; // Branch offset << 2

    // Stage 3: Execute
    wire [31:0] alu_b;              // Second ALU input (reg_data2, sign_ext, zero_ext, LUI)
    wire [31:0] alu_result;         // 32-bit ALU output
    wire        alu_branch;         // 1 when branch condition evaluates true
    wire        alu_jump;           // 1 when J, JAL, JR, or JALR executes
    wire [31:0] shift_result;       // Output of shifter module (SLL/SRL/SRA)

    // Stage 4 & 5: Data Memory & Write-Back
    wire [31:0] mem_read_data;      // Raw 32-bit word loaded from data memory
    wire [31:0] load_data_ext;      // Formatted byte/halfword/word load data
    wire [31:0] write_back_data;    // Final data written back to register file

    // ===================================
    // 2. CONTROL SIGNALS & CONTROL UNIT
    // ===================================
    wire [1:0]  reg_dst;            // 00 = rt, 01 = rd, 10 = $31 (JAL)
    wire        reg_write;          // 1 = enable writing to register file
    wire [1:0]  alu_src;            // 00 = reg_data2, 01 = sign_ext, 10 = zero_ext, 11 = LUI
    wire [5:0]  alu_func;           // Selects ALU operation
    wire        mem_read;           // 1 = read from data memory (LW/LB/LBU/LH/LHU)
    wire        mem_write;          // 1 = write to data memory (SW/SB/SH)
    wire [1:0]  mem_size;           // 00 = byte, 01 = halfword, 11 = word
    wire        load_unsigned;      // 0 = sign-extend (LB/LH), 1 = zero-extend (LBU/LHU)
    wire [1:0]  mem_to_reg;         // 00 = ALU, 01 = Mem, 10 = PC+4, 11 = Shift
    wire [1:0]  pc_select;          // 00 = PC+4, 01 = Branch, 10 = Jump, 11 = JR/JALR (rs)

    control ctrl_unit (
        .instruction   (instruction),
        .alu_branch    (alu_branch),
        .alu_jump      (alu_jump),
        .reg_dst       (reg_dst),
        .reg_write     (reg_write),
        .alu_src       (alu_src),
        .alu_func      (alu_func),
        .mem_read      (mem_read),
        .mem_write     (mem_write),
        .mem_size      (mem_size),
        .load_unsigned (load_unsigned),
        .mem_to_reg    (mem_to_reg),
        .pc_select     (pc_select)
    );

    // ==============================================
    // STAGE 1: PROGRAM COUNTER & INSTRUCTION FETCH
    // ==============================================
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

    adder branch_adder (
        .a   (pc_plus_4),
        .b   (branch_offset),
        .out (pc_branch)
    );

    assign pc_jump = {pc_plus_4[31:28], instruction[25:0], 2'b00};

    // Single 4-way Next-PC MUX (no branch delay slot)
    mux4 #(.WIDTH(32)) next_pc_mux (
        .in0 (pc_plus_4),
        .in1 (pc_branch),
        .in2 (pc_jump),
        .in3 (reg_data1),           // rs directly for JR / JALR
        .sel (pc_select),
        .out (pc_next)
    );

    // Uses pc_next because inst_rom reads synchronously on the rising clock edge
    inst_rom #(
        .ADDR_WIDTH   (10),
        .INIT_PROGRAM (INST_ROM_FILE)
    ) inst_memory (
        .clock    (clock),
        .reset    (reset),
        .addr_in  (pc_next),
        .data_out (instruction)
    );

    // =================================
    // STAGE 2: DECODE & REGISTER FILE
    // =================================
    mux4 #(.WIDTH(5)) reg_dst_mux (
        .in0 (rt),
        .in1 (rd),
        .in2 (5'd31),               // $ra for JAL
        .in3 (5'd0),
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
        .out (imm_sign_ext)
    );

    // ===================
    // STAGE 3: EXECUTE
    // ===================
    mux4 #(.WIDTH(32)) alu_src_mux (
        .in0 (reg_data2),
        .in1 (imm_sign_ext),
        .in2 (imm_zero_ext),
        .in3 (imm_lui),             // {imm_16, 16'b0} for LUI (OR with $0)
        .sel (alu_src),
        .out (alu_b)
    );

    alu mips_alu (
        .Func_in    (alu_func),
        .A_in       (reg_data1),
        .B_in       (alu_b),
        .O_out      (alu_result),
        .Branch_out (alu_branch),
        .Jump_out   (alu_jump)
    );

    shifter shift_unit (
        .data_in   (reg_data2),
        .shamt     (shamt),
        .funct     (funct),
        .shift_out (shift_result)
    );

    // ======================
    // STAGE 4: DATA MEMORY
    // ======================
    data_memory #(
        .INIT_PROGRAM0 (DATA_RAM0_FILE),
        .INIT_PROGRAM1 (DATA_RAM1_FILE),
        .INIT_PROGRAM2 (DATA_RAM2_FILE),
        .INIT_PROGRAM3 (DATA_RAM3_FILE)
    ) data_mem (
        .clock           (clock),
        .reset           (reset),
        .addr_in         (alu_result),
        .writedata_in    (reg_data2),
        .re_in           (mem_read),
        .we_in           (mem_write),
        .size_in         (mem_size),        // 00 = SB, 01 = SH, 11 = SW
        .readdata_out    (mem_read_data),
        .serial_in       (serial_in),
        .serial_ready_in (serial_ready_in),
        .serial_valid_in (serial_valid_in),
        .serial_out      (serial_out),
        .serial_rden_out (serial_rden_out),
        .serial_wren_out (serial_wren_out)
    );

    load_data_formatter load_fmt (
        .data_in       (mem_read_data),
        .addr_low      (alu_result[1:0]),
        .mem_size      (mem_size),
        .load_unsigned (load_unsigned),
        .data_out      (load_data_ext)
    );

    // =====================
    // STAGE 5: WRITE-BACK
    // =====================
    mux4 #(.WIDTH(32)) mem_to_reg_mux (
        .in0 (alu_result),          // Arithmetic, logic, LUI, SLT/SLTU/SLTI/SLTIU
        .in1 (load_data_ext),       // LW, LB, LBU, LH, LHU
        .in2 (pc_plus_4),           // JAL, JALR
        .in3 (shift_result),        // SLL, SRL, SRA
        .sel (mem_to_reg),
        .out (write_back_data)
    );

endmodule