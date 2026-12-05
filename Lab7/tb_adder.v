`timescale 1ns/1ps

module tb_adder;
    reg  [31:0] a;
    reg  [31:0] b;
    wire [31:0] out;

    integer errors;

    adder uut (
        .a   (a),
        .b   (b),
        .out (out)
    );

    initial begin
        $dumpfile("adder.vcd");
        $dumpvars(0, tb_adder);

        errors = 0;

        // TEST 1: Sequential PC + 4
        a = 32'h00400000;
        b = 32'd4;
        #5;
        if (out === 32'h00400004)
            $display("[PASS] Test 1: 00400000 + 4 = %h", out);
        else begin
            $display("[FAIL] Test 1: Expected 00400004, got %h", out);
            errors = errors + 1;
        end

        // TEST 2: Forward branch target (PC+4 + 16)
        a = 32'h00400004;
        b = 32'h00000010;
        #5;
        if (out === 32'h00400014)
            $display("[PASS] Test 2: Forward branch = %h", out);
        else begin
            $display("[FAIL] Test 2: Expected 00400014, got %h", out);
            errors = errors + 1;
        end

        // TEST 3: Backward branch target (PC+4 + (-4))
        a = 32'h00400010;
        b = 32'hFFFFFFFC;
        #5;
        if (out === 32'h0040000C)
            $display("[PASS] Test 3: Backward branch = %h", out);
        else begin
            $display("[FAIL] Test 3: Expected 0040000C, got %h", out);
            errors = errors + 1;
        end

        $display("Adder Testbench finished with %0d error(s).", errors);
        $finish;
    end
endmodule