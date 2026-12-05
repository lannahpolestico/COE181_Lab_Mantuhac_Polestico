`timescale 1ns/1ps

module tb_pc;
    reg         clk;
    reg         rst;
    reg  [31:0] pc_next;
    wire [31:0] pc_out;

    integer errors;

    pc uut (
        .clk     (clk),
        .rst     (rst),
        .pc_next (pc_next),
        .pc_out  (pc_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("pc.vcd");
        $dumpvars(0, tb_pc);

        errors  = 0;
        rst     = 1;
        pc_next = 32'h00400004;

        // TEST 1: Reset sets PC to 0x00400000
        @(posedge clk); #1;
        if (pc_out === 32'h00400000)
            $display("[PASS] Test 1: Reset set pc_out = %h", pc_out);
        else begin
            $display("[FAIL] Test 1: Expected 00400000, got %h", pc_out);
            errors = errors + 1;
        end

        // TEST 2: Advance PC when rst = 0
        @(negedge clk);
        rst     = 0;
        pc_next = 32'h00400004;

        @(posedge clk); #1;
        if (pc_out === 32'h00400004)
            $display("[PASS] Test 2: Updated pc_out = %h", pc_out);
        else begin
            $display("[FAIL] Test 2: Expected 00400004, got %h", pc_out);
            errors = errors + 1;
        end

        // TEST 3: Advance PC again
        @(negedge clk);
        pc_next = 32'h00400008;

        @(posedge clk); #1;
        if (pc_out === 32'h00400008)
            $display("[PASS] Test 3: Updated pc_out = %h", pc_out);
        else begin
            $display("[FAIL] Test 3: Expected 00400008, got %h", pc_out);
            errors = errors + 1;
        end

        // TEST 4: Reset again mid-run
        @(negedge clk);
        rst = 1;

        @(posedge clk); #1;
        if (pc_out === 32'h00400000)
            $display("[PASS] Test 4: Re-reset set pc_out = %h", pc_out);
        else begin
            $display("[FAIL] Test 4: Expected 00400000, got %h", pc_out);
            errors = errors + 1;
        end

        $display("PC Testbench finished with %0d error(s).", errors);
        $finish;
    end
endmodule