module control (
    input [31:0] instruction,
    output reg reg_dst,
    output reg reg_write,
    output reg alu_src,
    output reg [5:0] alu_func,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg
);

    wire [5:0] opcode = instruction[31:26];
    wire [5:0] funct  = instruction[5:0];

    always @(*) begin
        // Default safe values (prevents latches and 'x' outputs)
        reg_dst    = 1'b0;
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        alu_func   = 6'b100000; // Default to ADD
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;

        case (opcode)
            6'b000000: begin // R-Type Instructions
                reg_dst    = 1'b1;
                reg_write  = 1'b1;
                alu_src    = 1'b0;
                mem_to_reg = 1'b0;

                case (funct)
                    6'b100000: alu_func = 6'b100000; // ADD
                    6'b100010: alu_func = 6'b100010; // SUB
                    6'b100100: alu_func = 6'b100100; // AND
                    6'b100101: alu_func = 6'b100101; // OR
                    6'b100110: alu_func = 6'b100110; // XOR
                    6'b100111: alu_func = 6'b100111; // NOR
                    default:   alu_func = 6'b100000;
                endcase
            end

            6'b001000: begin // ADDI
                reg_dst    = 1'b0;
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                alu_func   = 6'b100000; // ADD
                mem_to_reg = 1'b0;
            end

            6'b100011: begin // LW (Load Word)
                reg_dst    = 1'b0;
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                alu_func   = 6'b100000; // ADD (base + offset)
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;
            end

            6'b101011: begin // SW (Store Word)
                reg_dst    = 1'b0;
                reg_write  = 1'b0;
                alu_src    = 1'b1;
                alu_func   = 6'b100000; // ADD (base + offset)
                mem_write  = 1'b1;
                mem_to_reg = 1'b0;
            end

            default: begin
                // Keeps safe defaults (all writes disabled)
            end
        endcase
    end

endmodule