`timescale 1ns/1ps

module tb_mux2;
    // 32-bit mux signals
    reg  [31:0] in0_32, in1_32;
    reg         sel_32;
    wire [31:0] out_32;

    // 5-bit mux signals
    reg  [4:0]  in0_5, in1_5;
    reg         sel_5;
    wire [4:0]  out_5;

    integer errors;

    mux2 #(.WIDTH(32)) uut32 (
        .in0 (in0_32),
        .in1 (in1_32),
        .sel (sel_32),
        .out (out_32)
    );

    mux2 #(.WIDTH(5)) uut5 (
        .in0 (in0_5),
        .in1 (in1_5),
        .sel (sel_5),
        .out (out_5)
    );

    initial begin
        $dumpfile("mux2.vcd");
        $dumpvars(0, tb_mux2);

        errors = 0;

        // TEST 1: 32-bit mux selects in0 when sel = 0
        in0_32 = 32'hAAAAAAAA;
        in1_32 = 32'h55555555;
        sel_32 = 0;
        #5;
        if (out_32 === 32'hAAAAAAAA)
            $display("[PASS] Test 1: 32-bit sel=0 picked in0 (%h)", out_32);
        else begin
            $display("[FAIL] Test 1: Expected AAAAAAAA, got %h", out_32);
            errors = errors + 1;
        end

        // TEST 2: 32-bit mux selects in1 when sel = 1
        sel_32 = 1;
        #5;
        if (out_32 === 32'h55555555)
            $display("[PASS] Test 2: 32-bit sel=1 picked in1 (%h)", out_32);
        else begin
            $display("[FAIL] Test 2: Expected 55555555, got %h", out_32);
            errors = errors + 1;
        end

        // TEST 3: 5-bit mux selects in0 (rt) when sel = 0
        in0_5 = 5'd8;
        in1_5 = 5'd16;
        sel_5 = 0;
        #5;
        if (out_5 === 5'd8)
            $display("[PASS] Test 3: 5-bit sel=0 picked in0 (%0d)", out_5);
        else begin
            $display("[FAIL] Test 3: Expected 8, got %0d", out_5);
            errors = errors + 1;
        end

        // TEST 4: 5-bit mux selects in1 (rd) when sel = 1
        sel_5 = 1;
        #5;
        if (out_5 === 5'd16)
            $display("[PASS] Test 4: 5-bit sel=1 picked in1 (%0d)", out_5);
        else begin
            $display("[FAIL] Test 4: Expected 16, got %0d", out_5);
            errors = errors + 1;
        end

        $display("Mux2 Testbench finished with %0d error(s).", errors);
        $finish;
    end
endmodule