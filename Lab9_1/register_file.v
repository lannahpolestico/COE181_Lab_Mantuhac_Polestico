module register_file (
    input clk,
    input write_enable,          // Write Enable  where 1 = allow write and 0 = read only
    input [4:0] read_address1,         // Read address 1 (0 to 31)
    input [4:0] read_address2,         // Read address 2 (0 to 31)
    input [4:0] write_address,          // Write address  (0 to 31)
    input [31:0] write_data,          // Write data (32-bit number to save from ALU result)
    output [31:0] read_data1,         // Read data 1
    output [31:0] read_data2          // Read data 2
);

//create an array of 32 storage slots, where each slot holds one 32-bit word. 
    reg [31:0] regs [0:31]; 
    integer i;

//start all registers at 0 (sets register $0 = 0)
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            regs[i] = 32'd0;
        end
    end

//Asynchronous Reads (combinational) - no clk read needed during Decode Stage
//whenever read_address1 or read_address2 changes, 
//the output of read_data1 and data2 immediatley outputs the 
//values stored in the registers of read_address1 and read_address2
    assign read_data1 = (read_address1 == 5'd0) ? 32'd0 : regs[read_address1];
    assign read_data2 = (read_address2 == 5'd0) ? 32'd0 : regs[read_address2];

//Synchronous Write (sequential) - only save data on the rising clock edge
//if write_enable is 1 and write_address is not equal to 0 
//(the MUX, 1 = rd (R-format), 0 = rt (I-format, lw, load word))
//if write_address IS equal to 0 or $0, then it will stay 0.
    always @(posedge clk) begin
        if (write_enable == 1'b1) begin
            if (write_address != 5'd0) begin //this blocks any writes to address 0, and $0 is guaranteed to always remain 0
                regs[write_address] <= write_data;
            end
        end
    end

endmodule