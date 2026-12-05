`timescale 1ns/1ps

module tb_register_file;
    reg clk;
    reg write_enable;
    reg [4:0] read_address1;
    reg [4:0] read_address2;
    reg [4:0] write_address;
    reg [31:0] write_data;

    wire [31:0] read_data1;
    wire [31:0] read_data2;

    integer errors;

    register_file uut (
        .clk           (clk),
        .write_enable  (write_enable),
        .read_address1 (read_address1),
        .read_address2 (read_address2),
        .write_address (write_address),
        .write_data    (write_data),
        .read_data1    (read_data1),
        .read_data2    (read_data2)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, tb_register_file);

        // Start with everything at 0
        errors        = 0;
        write_enable  = 0;
        read_address1 = 0;
        read_address2 = 0;
        write_address = 0;
        write_data    = 0;

        // TEST 1: Basic Write and Read ($1 = 0x11111111)
        @(negedge clk);              
        write_enable  = 1;
        write_address = 5'd1;        
        write_data    = 32'h11111111;
        read_address1 = 5'd1;      

        @(posedge clk); #1;       
        if (read_data1 === 32'h11111111)
            $display("[PASS] Test 1: Wrote & read $1 = %h", read_data1);
        else begin
            $display("[FAIL] Test 1: Expected 11111111, got %h", read_data1);
            errors = errors + 1;
        end

        // TEST 2: Simultaneous Dual Read ($1 and $2)
        @(negedge clk);
        write_enable  = 1;
        write_address = 5'd2;       
        write_data    = 32'h22222222;
        read_address1 = 5'd1;        
        read_address2 = 5'd2;       

        @(posedge clk); #1;
        if (read_data1 === 32'h11111111 && read_data2 === 32'h22222222)
            $display("[PASS] Test 2: Dual read ok -> $1=%h, $2=%h", read_data1, read_data2);
        else begin
            $display("[FAIL] Test 2: Expected 11111111 & 22222222, got %h & %h", read_data1, read_data2);
            errors = errors + 1;
        end

        // TEST 3: Write Enable Protection (write_enable = 0)
        @(negedge clk);
        write_enable  = 0;           
        write_address = 5'd1;       
        write_data    = 32'hBAD00000;
        read_address1 = 5'd1;

        @(posedge clk); #1;
        if (read_data1 === 32'h11111111)
            $display("[PASS] Test 3: write_enable=0 blocked overwrite -> $1 stayed %h", read_data1);
        else begin
            $display("[FAIL] Test 3: $1 got overwritten! Got %h", read_data1);
            errors = errors + 1;
        end

        // TEST 4: Register $0 Protection ($0 must ALWAYS be 0)
        @(negedge clk);
        write_enable  = 1;           
        write_address = 5'd0;        
        write_data    = 32'hFFFFFFFF;
        read_address1 = 5'd0;      

        @(posedge clk); #1;
        if (read_data1 === 32'h00000000)
            $display("[PASS] Test 4: $0 stayed hardwired to %h", read_data1);
        else begin
            $display("[FAIL] Test 4: $0 changed to %h!", read_data1);
            errors = errors + 1;
        end

        // TEST 5: Same-Cycle Read & Overwrite on $1
        @(negedge clk);
        write_enable  = 1;
        write_address = 5'd1;
        write_data    = 32'hCAFEBABE;
        read_address1 = 5'd1;
        #1;                          // Check BEFORE rising edge hits
        if (read_data1 === 32'h11111111)
            $display("[PASS] Test 5a: Before clock edge, $1 reads old value %h", read_data1);
        else begin
            $display("[FAIL] Test 5a: Expected old value 11111111, got %h", read_data1);
            errors = errors + 1;
        end

        @(posedge clk); #1;          // Let rising clock edge happen
        if (read_data1 === 32'hCAFEBABE)
            $display("[PASS] Test 5b: After clock edge, $1 updated to %h", read_data1);
        else begin
            $display("[FAIL] Test 5b: Expected new value CAFEBABE, got %h", read_data1);
            errors = errors + 1;
        end

        // TEST 6: Boundary Check (Last Register $31)
        @(negedge clk);
        write_enable  = 1;
        write_address = 5'd31;       // Highest register index (5'b11111)
        write_data    = 32'hDEADBEEF;
        read_address2 = 5'd31;

        @(posedge clk); #1;
        if (read_data2 === 32'hDEADBEEF)
            $display("[PASS] Test 6: Boundary register $31 = %h", read_data2);
        else begin
            $display("[FAIL] Test 6: Expected DEADBEEF in $31, got %h", read_data2);
            errors = errors + 1;
        end

        // TEST 7: Asynchronous Read (outputs change immediately with NO clock edge)
        @(negedge clk);
        write_enable  = 0;
        read_address1 = 5'd2;        // $2 holds 22222222 from Test 2
        read_address2 = 5'd1;        // $1 holds CAFEBABE from Test 5
        #1;                          // Wait 1ns only (no clock edge happened)
        if (read_data1 === 32'h22222222 && read_data2 === 32'hCAFEBABE)
            $display("[PASS] Test 7: Async read updated immediately without clock edge");
        else begin
            $display("[FAIL] Test 7: Async read failed! Got %h and %h", read_data1, read_data2);
            errors = errors + 1;
        end

        // TEST 8: Falling-Edge Rejection (must NOT write on negedge clk)
        @(posedge clk); #1;          // Clock is currently HIGH
        write_enable  = 1;
        write_address = 5'd3;
        write_data    = 32'h33333333;
        read_address1 = 5'd3;

        @(negedge clk); #1;          // Clock just fell (1 -> 0); $3 must still be 0
        if (read_data1 === 32'h00000000)
            $display("[PASS] Test 8a: Ignored write on falling edge ($3 still %h)", read_data1);
        else begin
            $display("[FAIL] Test 8a: Wrote on falling edge! Got %h", read_data1);
            errors = errors + 1;
        end

        @(posedge clk); #1;          // Clock just rose (0 -> 1); now $3 must update
        if (read_data1 === 32'h33333333)
            $display("[PASS] Test 8b: Wrote on rising edge ($3 updated to %h)", read_data1);
        else begin
            $display("[FAIL] Test 8b: Failed to write on rising edge! Got %h", read_data1);
            errors = errors + 1;
        end

        // TEST 9: Register $0 Check on Port 2 & Internal Array
        @(negedge clk);
        write_enable  = 0;
        read_address2 = 5'd0;
        #1;
        if (read_data2 === 32'h00000000 && uut.regs[0] === 32'h00000000)
            $display("[PASS] Test 9: $0 is 0 on read_data2 and inside uut.regs[0]");
        else begin
            $display("[FAIL] Test 9: $0 leaked non-zero value!");
            errors = errors + 1;
        end

        // TEST 10: Read Same Register on Both Ports Simultaneously
        read_address1 = 5'd3;
        read_address2 = 5'd3;
        #1;
        if (read_data1 === 32'h33333333 && read_data2 === 32'h33333333)
            $display("[PASS] Test 10: Both ports read $3 (%h) simultaneously", read_data1);
        else begin
            $display("[FAIL] Test 10: Same-register dual read failed! Got %h and %h", read_data1, read_data2);
            errors = errors + 1;
        end

        // Clean finish
        @(negedge clk);
        write_enable = 0;
        #10;

        $display("==========================================");
        if (errors == 0)
            $display("   ALL TESTS PASSED! (0 errors)");
        else
            $display("   FINISHED WITH %0d ERROR(S)", errors);
        $display("==========================================");

        $finish;
    end

endmodule