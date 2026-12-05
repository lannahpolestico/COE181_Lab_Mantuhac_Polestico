`timescale 1ns/1ps

module tb_sign_extender;
    reg  [15:0] in;
    wire [31:0] out;

    integer errors;

    sign_extender uut (
        .in  (in),
        .out (out)
    );

    initial begin
        $dumpfile("sign_ext.vcd");
        $dumpvars(0, tb_sign_extender);

        errors = 0;

        // TEST 1: Small positive number (+4)
        in = 16'h0004;
        #5;
        if (out === 32'h00000004)
            $display("[PASS] Test 1: 0004 -> %h", out);
        else begin
            $display("[FAIL] Test 1: Expected 00000004, got %h", out);
            errors = errors + 1;
        end

        // TEST 2: Largest positive 16-bit signed number (+32767)
        in = 16'h7FFF;
        #5;
        if (out === 32'h00007FFF)
            $display("[PASS] Test 2: 7FFF -> %h", out);
        else begin
            $display("[FAIL] Test 2: Expected 00007FFF, got %h", out);
            errors = errors + 1;
        end

        // TEST 3: Negative number (-4 in two's complement)
        in = 16'hFFFC;
        #5;
        if (out === 32'hFFFFFFFC)
            $display("[PASS] Test 3: FFFC -> %h", out);
        else begin
            $display("[FAIL] Test 3: Expected FFFFFFFC, got %h", out);
            errors = errors + 1;
        end

        // TEST 4: Most negative 16-bit signed number (-32768)
        in = 16'h8000;
        #5;
        if (out === 32'hFFFF8000)
            $display("[PASS] Test 4: 8000 -> %h", out);
        else begin
            $display("[FAIL] Test 4: Expected FFFF8000, got %h", out);
            errors = errors + 1;
        end

        $display("Sign Extender Testbench finished with %0d error(s).", errors);
        $finish;
    end
endmodule