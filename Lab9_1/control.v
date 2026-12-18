`timescale 1ns / 1ps

module control (
    input  wire [31:0] instruction,
    input  wire        alu_branch,
    input  wire        alu_jump,
    output reg  [1:0]  reg_dst,       // 00 = rt, 01 = rd, 10 = $31 (JAL)
    output reg         reg_write,     // 1 = enable writing to register file
    output reg  [1:0]  alu_src,       // 00 = reg_data2, 01 = sign_ext, 10 = zero_ext, 11 = LUI
    output reg  [5:0]  alu_func,      // ALU Func_in per List of Operations
    output reg         mem_read,      // 1 = read from data memory
    output reg         mem_write,     // 1 = write to data memory
    output reg  [1:0]  mem_size,      // 00 = byte, 01 = halfword, 11 = word
    output reg         load_unsigned, // 0 = sign-extend (LB/LH), 1 = zero-extend (LBU/LHU)
    output reg  [1:0]  mem_to_reg,    // 00 = ALU, 01 = Mem, 10 = PC+4, 11 = Shift
    output wire [1:0]  pc_select      // 00 = PC+4, 01 = Branch, 10 = Jump, 11 = JR/JALR (rs)
);

    wire [5:0] opcode = instruction[31:26];
    wire [4:0] rt     = instruction[20:16];
    wire [4:0] rd     = instruction[15:11];
    wire [5:0] funct  = instruction[5:0];

    reg is_jump_reg;

    // Separate from decode always @(*) so alu_branch/alu_jump never loop back into ALU control
    assign pc_select = alu_jump   ? (is_jump_reg ? 2'b11 : 2'b10) :
                       alu_branch ? 2'b01 :
                                    2'b00;

    always @(*) begin
        // Default safe values (prevents latches and accidental writes on NOP)
        reg_dst       = 2'b00;
        reg_write     = 1'b0;
        alu_src       = 2'b00;
        alu_func      = 6'b100000; // Default to ADD (Branch_out = 0, Jump_out = 0)
        mem_read      = 1'b0;
        mem_write     = 1'b0;
        mem_size      = 2'b11;     // Default to full 32-bit word
        load_unsigned = 1'b0;
        mem_to_reg    = 2'b00;
        is_jump_reg   = 1'b0;

        case (opcode)
            // =====================================
            // R-TYPE INSTRUCTIONS (opcode = 000000)
            // =====================================
            6'b000000: begin
                case (funct)
                    6'b000000: begin // SLL (guard keeps NOP 32'h00000000 harmless)
                        if (rd != 5'd0) begin
                            reg_dst    = 2'b01;
                            reg_write  = 1'b1;
                            mem_to_reg = 2'b11;
                        end
                    end
                    6'b000010: begin // SRL
                        reg_dst    = 2'b01;
                        reg_write  = 1'b1;
                        mem_to_reg = 2'b11;
                    end
                    6'b000011: begin // SRA
                        reg_dst    = 2'b01;
                        reg_write  = 1'b1;
                        mem_to_reg = 2'b11;
                    end
                    6'b001000: begin // JR (jump to rs)
                        alu_func    = 6'b111011;
                        is_jump_reg = 1'b1;
                    end
                    6'b001001: begin // JALR (rd = PC+4, jump to rs)
                        reg_dst     = 2'b01;
                        reg_write   = 1'b1;
                        alu_func    = 6'b111011;
                        mem_to_reg  = 2'b10;
                        is_jump_reg = 1'b1;
                    end
                    6'b100000: begin // ADD
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100000;
                    end
                    6'b100001: begin // ADDU
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100001;
                    end
                    6'b100010: begin // SUB
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100010;
                    end
                    6'b100011: begin // SUBU
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100011;
                    end
                    6'b100100: begin // AND
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100100;
                    end
                    6'b100101: begin // OR
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100101;
                    end
                    6'b100110: begin // XOR
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100110;
                    end
                    6'b100111: begin // NOR
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b100111;
                    end
                    6'b101010: begin // SLT (signed)
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b101010;
                    end
                    6'b101011: begin // SLTU (unsigned)
                        reg_dst   = 2'b01;
                        reg_write = 1'b1;
                        alu_func  = 6'b101011;
                    end
                    default: begin
                        // Unimplemented R-types keep reg_write = 0
                    end
                endcase
            end

            // =====================================
            // BRANCHES & JUMPS
            // =====================================
            6'b000001: begin // REGIMM (distinguished by rt field)
                case (rt)
                    5'b00000: alu_func = 6'b111000; // BLTZ
                    5'b00001: alu_func = 6'b111001; // BGEZ
                    default:  alu_func = 6'b100000; // Safe default (no branch)
                endcase
            end

            6'b000010: begin // J / JUMP
                alu_func    = 6'b111010;
                is_jump_reg = 1'b0;
            end

            6'b000011: begin // JAL ($31 = PC+4, jump to direct target)
                reg_dst     = 2'b10;
                reg_write   = 1'b1;
                alu_func    = 6'b111010;
                mem_to_reg  = 2'b10;
                is_jump_reg = 1'b0;
            end

            6'b000100: begin // BEQ
                alu_src  = 2'b00;
                alu_func = 6'b111100;
            end

            6'b000101: begin // BNE
                alu_src  = 2'b00;
                alu_func = 6'b111101;
            end

            6'b000110: begin // BLEZ
                alu_func = 6'b111110;
            end

            6'b000111: begin // BGTZ
                alu_func = 6'b111111;
            end

            // =====================================
            // IMMEDIATE ARITHMETIC, LOGIC & LUI
            // =====================================
            6'b001000: begin // ADDI (sign-extended)
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b01;
                alu_func   = 6'b100000;
                mem_to_reg = 2'b00;
            end

            6'b001001: begin // ADDIU (sign-extended)
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b01;
                alu_func   = 6'b100001;
                mem_to_reg = 2'b00;
            end

            6'b001010: begin // SLTI (signed, sign-extended immediate)
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b01;
                alu_func   = 6'b101010;
                mem_to_reg = 2'b00;
            end

            6'b001011: begin // SLTIU (unsigned, sign-extended immediate)
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b01;
                alu_func   = 6'b101011;
                mem_to_reg = 2'b00;
            end

            6'b001100: begin // ANDI (zero-extended)
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b10;
                alu_func   = 6'b100100;
                mem_to_reg = 2'b00;
            end

            6'b001101: begin // ORI (zero-extended)
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b10;
                alu_func   = 6'b100101;
                mem_to_reg = 2'b00;
            end

            6'b001110: begin // XORI (zero-extended)
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b10;
                alu_func   = 6'b100110;
                mem_to_reg = 2'b00;
            end

            6'b001111: begin // LUI: $0 | {imm_16, 16'b0} via ALU OR
                reg_dst    = 2'b00;
                reg_write  = 1'b1;
                alu_src    = 2'b11;
                alu_func   = 6'b100101;
                mem_to_reg = 2'b00;
            end

            // =====================================
            // LOADS & STORES
            // =====================================
            6'b100000: begin // LB (byte, sign-extended)
                reg_dst       = 2'b00;
                reg_write     = 1'b1;
                alu_src       = 2'b01;
                alu_func      = 6'b100000;
                mem_read      = 1'b1;
                mem_size      = 2'b00;
                load_unsigned = 1'b0;
                mem_to_reg    = 2'b01;
            end

            6'b100001: begin // LH (halfword, sign-extended)
                reg_dst       = 2'b00;
                reg_write     = 1'b1;
                alu_src       = 2'b01;
                alu_func      = 6'b100000;
                mem_read      = 1'b1;
                mem_size      = 2'b01;
                load_unsigned = 1'b0;
                mem_to_reg    = 2'b01;
            end

            6'b100011: begin // LW (word)
                reg_dst       = 2'b00;
                reg_write     = 1'b1;
                alu_src       = 2'b01;
                alu_func      = 6'b100000;
                mem_read      = 1'b1;
                mem_size      = 2'b11;
                load_unsigned = 1'b0;
                mem_to_reg    = 2'b01;
            end

            6'b100100: begin // LBU (byte, zero-extended)
                reg_dst       = 2'b00;
                reg_write     = 1'b1;
                alu_src       = 2'b01;
                alu_func      = 6'b100000;
                mem_read      = 1'b1;
                mem_size      = 2'b00;
                load_unsigned = 1'b1;
                mem_to_reg    = 2'b01;
            end

            6'b100101: begin // LHU (halfword, zero-extended)
                reg_dst       = 2'b00;
                reg_write     = 1'b1;
                alu_src       = 2'b01;
                alu_func      = 6'b100000;
                mem_read      = 1'b1;
                mem_size      = 2'b01;
                load_unsigned = 1'b1;
                mem_to_reg    = 2'b01;
            end

            6'b101000: begin // SB (byte store)
                alu_src   = 2'b01;
                alu_func  = 6'b100000;
                mem_write = 1'b1;
                mem_size  = 2'b00;
            end

            6'b101001: begin // SH (halfword store)
                alu_src   = 2'b01;
                alu_func  = 6'b100000;
                mem_write = 1'b1;
                mem_size  = 2'b01;
            end

            6'b101011: begin // SW (word store)
                alu_src   = 2'b01;
                alu_func  = 6'b100000;
                mem_write = 1'b1;
                mem_size  = 2'b11;
            end

            default: begin
                // Keeps safe defaults (all writes disabled)
            end
        endcase
    end

endmodule