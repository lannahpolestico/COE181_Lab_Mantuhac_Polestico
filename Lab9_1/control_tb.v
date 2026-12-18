`timescale 1ns / 1ps

module control_tb;
    reg  [31:0] instruction;
    reg         alu_branch;
    reg         alu_jump;

    wire [1:0]  reg_dst;
    wire        reg_write;
    wire [1:0]  alu_src;
    wire [5:0]  alu_func;
    wire        mem_read;
    wire        mem_write;
    wire [1:0]  mem_size;
    wire        load_unsigned;
    wire [1:0]  mem_to_reg;
    wire [1:0]  pc_select;

    integer errors = 0;

    control dut (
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

    task check(
        input [127:0] name,
        input [31:0]  instr,
        input         ab,
        input         aj,
        input [1:0]   e_dst,
        input         e_rw,
        input [1:0]   e_src,
        input [5:0]   e_alu,
        input         e_mr,
        input         e_mw,
        input [1:0]   e_sz,
        input         e_lu,
        input [1:0]   e_m2r,
        input [1:0]   e_pcs
    );
        begin
            instruction = instr;
            alu_branch  = ab;
            alu_jump    = aj;
            #10;
            if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_size, load_unsigned, mem_to_reg, pc_select} !==
                {e_dst,   e_rw,      e_src,   e_alu,    e_mr,     e_mw,      e_sz,     e_lu,          e_m2r,      e_pcs}) begin
                errors = errors + 1;
                $display("FAIL %0s (%h): dst=%b rw=%b src=%b alu=%b mr=%b mw=%b sz=%b lu=%b m2r=%b pcs=%b",
                         name, instr, reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_size, load_unsigned, mem_to_reg, pc_select);
            end else begin
                $display("PASS %0s (%h)", name, instr);
            end
        end
    endtask

    initial begin
        // name, instr, ab, aj, dst, rw, src, alu, mr, mw, sz, lu, m2r, pcs

        // Shifts & NOP
        check("NOP",     32'h0000_0000, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 6'b100000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("SLL",     32'h0009_4100, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b11, 2'b00);
        check("SRL",     32'h0009_4102, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b11, 2'b00);
        check("SRA",     32'h0009_4103, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b11, 2'b00);

        // R-type arithmetic/logic
        check("ADD",     32'h014A_5020, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("ADDU",    32'h014A_5021, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100001, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("SUB",     32'h028A_A022, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100010, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("SUBU",    32'h028A_A023, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100011, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("AND",     32'h01EC_6024, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100100, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("OR",      32'h01EC_6025, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100101, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("XOR",     32'h01EC_6026, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100110, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("NOR",     32'h01EC_6027, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b100111, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("SLT",     32'h01EC_602A, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b101010, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("SLTU",    32'h01EC_602B, 1'b0, 1'b0, 2'b01, 1'b1, 2'b00, 6'b101011, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);

        // Jumps
        check("JR",      32'h03E0_0008, 1'b0, 1'b1, 2'b00, 1'b0, 2'b00, 6'b111011, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b11);
        check("JALR",    32'h0100_F809, 1'b0, 1'b1, 2'b01, 1'b1, 2'b00, 6'b111011, 1'b0, 1'b0, 2'b11, 1'b0, 2'b10, 2'b11);
        check("J",       32'h0810_0000, 1'b0, 1'b1, 2'b00, 1'b0, 2'b00, 6'b111010, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b10);
        check("JAL",     32'h0C10_0000, 1'b0, 1'b1, 2'b10, 1'b1, 2'b00, 6'b111010, 1'b0, 1'b0, 2'b11, 1'b0, 2'b10, 2'b10);

        // Branches (not-taken and taken cases for pc_select)
        check("BLTZ_NT", 32'h0500_0004, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("BLTZ_T",  32'h0500_0004, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b01);
        check("BGEZ_T",  32'h0501_0004, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111001, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b01);
        check("BEQ_NT",  32'h1109_0004, 1'b0, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111100, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("BEQ_T",   32'h1109_0004, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111100, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b01);
        check("BNE_T",   32'h1509_0004, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111101, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b01);
        check("BLEZ_T",  32'h1900_0004, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111110, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b01);
        check("BGTZ_T",  32'h1D00_0004, 1'b1, 1'b0, 2'b00, 1'b0, 2'b00, 6'b111111, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b01);

        // Immediates & LUI
        check("ADDI",    32'h200A_4000, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b100000, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("ADDIU",   32'h240A_4000, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b100001, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("SLTI",    32'h280A_0001, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b101010, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("SLTIU",   32'h2C0A_0001, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b101011, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("ANDI",    32'h300A_FFFF, 1'b0, 1'b0, 2'b00, 1'b1, 2'b10, 6'b100100, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("ORI",     32'h340A_FFFF, 1'b0, 1'b0, 2'b00, 1'b1, 2'b10, 6'b100101, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("XORI",    32'h380A_FFFF, 1'b0, 1'b0, 2'b00, 1'b1, 2'b10, 6'b100110, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);
        check("LUI",     32'h3C0A_1234, 1'b0, 1'b0, 2'b00, 1'b1, 2'b11, 6'b100101, 1'b0, 1'b0, 2'b11, 1'b0, 2'b00, 2'b00);

        // Loads & Stores
        check("LB",      32'h8109_0003, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b100000, 1'b1, 1'b0, 2'b00, 1'b0, 2'b01, 2'b00);
        check("LH",      32'h8509_0002, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b100000, 1'b1, 1'b0, 2'b01, 1'b0, 2'b01, 2'b00);
        check("LW",      32'h8D54_0054, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b100000, 1'b1, 1'b0, 2'b11, 1'b0, 2'b01, 2'b00);
        check("LBU",     32'h9109_0003, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b100000, 1'b1, 1'b0, 2'b00, 1'b1, 2'b01, 2'b00);
        check("LHU",     32'h9509_0002, 1'b0, 1'b0, 2'b00, 1'b1, 2'b01, 6'b100000, 1'b1, 1'b0, 2'b01, 1'b1, 2'b01, 2'b00);
        check("SB",      32'hA109_0003, 1'b0, 1'b0, 2'b00, 1'b0, 2'b01, 6'b100000, 1'b0, 1'b1, 2'b00, 1'b0, 2'b00, 2'b00);
        check("SH",      32'hA509_0002, 1'b0, 1'b0, 2'b00, 1'b0, 2'b01, 6'b100000, 1'b0, 1'b1, 2'b01, 1'b0, 2'b00, 2'b00);
        check("SW",      32'hAE8A_000C, 1'b0, 1'b0, 2'b00, 1'b0, 2'b01, 6'b100000, 1'b0, 1'b1, 2'b11, 1'b0, 2'b00, 2'b00);

        if (errors == 0) $display("=== ALL CONTROL TESTS PASSED ===");
        else             $display("=== %0d TEST(S) FAILED ===", errors);
        $stop;
    end
endmodule