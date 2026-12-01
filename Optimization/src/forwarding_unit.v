`timescale 1ns / 1ps

//Detects data hazards and selects forwarding paths
module forwarding_unit(
    input wire [4:0] ID_EX_Rs,
    input wire [4:0] ID_EX_Rt,

    input wire [4:0] EX_MEM_Rd,
    input wire [4:0] MEM_WB_Rd,

    input wire EX_MEM_RegWrite,
    input wire MEM_WB_RegWrite,
    input wire EX_MEM_MemRead,

    output reg [1:0] ForwardA,
    output reg [1:0] ForwardB
);

    always @(*) begin
        //Default: use register values from Decode
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        //Check the first ALU operand (rs)
        if (EX_MEM_RegWrite &&
            EX_MEM_Rd != 5'd0 &&
            EX_MEM_Rd == ID_EX_Rs) begin

            //ALU results can be forwarded from EX/MEM
            if (!EX_MEM_MemRead)
                ForwardA = 2'b10;

        end
        else if (MEM_WB_RegWrite &&
                 MEM_WB_Rd != 5'd0 &&
                 MEM_WB_Rd == ID_EX_Rs) begin

            ForwardA = 2'b01;
        end

        //Check the second register operand (rt)
        if (EX_MEM_RegWrite &&
            EX_MEM_Rd != 5'd0 &&
            EX_MEM_Rd == ID_EX_Rt) begin

            if (!EX_MEM_MemRead)
                ForwardB = 2'b10;

        end
        else if (MEM_WB_RegWrite &&
                 MEM_WB_Rd != 5'd0 &&
                 MEM_WB_Rd == ID_EX_Rt) begin

            ForwardB = 2'b01;
        end
    end

endmodule