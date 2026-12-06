// this module is used for the pc (PC+4) and the branch offset of PC+4
//We need separate adders because the main ALU is busy evaluating the 
//branch condition or executing instructions at the exact same time.

module adder (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire [31:0] out
);

    assign out = a + b;

endmodule