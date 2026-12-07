`timescale 1ns/1ps

module tb_control;
    reg  [31:0] instruction;

    wire        reg_dst;
    wire        reg_write;
    wire        alu_src;
    wire [5:0]  alu_func;
    wire        mem_read;
    wire        mem_write;
    wire        mem_to_reg;

    integer errors;

    control uut (
        .instruction (instruction),
        .reg_dst     (reg_dst),
        .reg_write   (reg_write),
        .alu_src     (alu_src),
        .alu_func    (alu_func),
        .mem_read    (mem_read),
        .mem_write   (mem_write),
        .mem_to_reg  (mem_to_reg)
    );

    initial begin
        $dumpfile("control.vcd");
        $dumpvars(0, tb_control);

        errors      = 0;
        instruction = 32'd0;

        // TEST 1: ADD $t0, $s1, $s2 (opcode=000000, funct=100000)
        instruction = 32'h02324020;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b1, 1'b1, 1'b0, 6'b100000, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 1: ADD  -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 1: ADD  -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 2: SUB $t0, $s1, $s2 (opcode=000000, funct=100010)
        instruction = 32'h02324022;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b1, 1'b1, 1'b0, 6'b100010, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 2: SUB  -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 2: SUB  -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 3: AND $t0, $s1, $s2 (opcode=000000, funct=100100)
        instruction = 32'h02324024;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b1, 1'b1, 1'b0, 6'b100100, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 3: AND  -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 3: AND  -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 4: OR $t0, $s1, $s2 (opcode=000000, funct=100101)
        instruction = 32'h02324025;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b1, 1'b1, 1'b0, 6'b100101, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 4: OR   -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 4: OR   -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 5: XOR $t0, $s1, $s2 (opcode=000000, funct=100110)
        instruction = 32'h02324026;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b1, 1'b1, 1'b0, 6'b100110, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 5: XOR  -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 5: XOR  -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 6: NOR $t0, $s1, $s2 (opcode=000000, funct=100111)
        instruction = 32'h02324027;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b1, 1'b1, 1'b0, 6'b100111, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 6: NOR  -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 6: NOR  -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 7: ADDI $t2, $zero, 16384 (opcode=001000)
        instruction = 32'h200A4000;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b0, 1'b1, 1'b1, 6'b100000, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 7: ADDI -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 7: ADDI -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 8: LW $t0, 4($s1) (opcode=100011)
        instruction = 32'h8E280004;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b0, 1'b1, 1'b1, 6'b100000, 1'b1, 1'b0, 1'b1})
            $display("[PASS] Test 8: LW   -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 8: LW   -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 9: SW $t0, 4($s1) (opcode=101011)
        instruction = 32'hAE280004;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b0, 1'b0, 1'b1, 6'b100000, 1'b0, 1'b1, 1'b0})
            $display("[PASS] Test 9: SW   -> dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
        else begin
            $display("[FAIL] Test 9: SW   -> Got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        // TEST 10: Unsupported Opcode (verifies safe defaults & no 'x' outputs)
        instruction = 32'hFC000000;
        #10;
        if ({reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg} ===
            {1'b0, 1'b0, 1'b0, 6'b100000, 1'b0, 1'b0, 1'b0})
            $display("[PASS] Test 10: DEFAULT -> Safe outputs, no 'x' values");
        else begin
            $display("[FAIL] Test 10: DEFAULT -> Expected safe defaults, got dst=%b wr=%b src=%b alu=%b rd=%b mwr=%b m2r=%b",
                     reg_dst, reg_write, alu_src, alu_func, mem_read, mem_write, mem_to_reg);
            errors = errors + 1;
        end

        $display("==========================================");
        if (errors == 0)
            $display("   ALL TESTS PASSED! (0 errors)");
        else
            $display("   FINISHED WITH %0d ERROR(S)", errors);
        $display("==========================================");

        $finish;
    end
endmodule