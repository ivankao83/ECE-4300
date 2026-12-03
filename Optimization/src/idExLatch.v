
`timescale 1ns / 1ps
module idExLatch(
    input wire clk,
    input wire rst,

    input wire [1:0] ctl_wb,
    input wire [2:0] ctl_mem,
    input wire [3:0] ctl_ex,

    input wire [31:0] npc,
    input wire [31:0] readdat1,
    input wire [31:0] readdat2,
    input wire [31:0] sign_ext,

    // Register numbers
    input wire [4:0] instr_bits_25_21, // rs (NEW)
    input wire [4:0] instr_bits_20_16, // rt
    input wire [4:0] instr_bits_15_11, // rd
    input wire [5:0] funct,

    output reg [1:0] wb_out,
    output reg [2:0] mem_out,
    output reg [3:0] ctl_out,

    output reg [31:0] npc_out,
    output reg [31:0] readdat1_out,
    output reg [31:0] readdat2_out,
    output reg [31:0] sign_ext_out,

    // Register numbers passed to Execute
    output reg [4:0] instr_bits_25_21_out, // rs (NEW)
    output reg [4:0] instr_bits_20_16_out, // rt
    output reg [4:0] instr_bits_15_11_out, // rd
    output reg [5:0] funct_out
);

    // Initialize all pipeline registers to zero
    initial begin
        wb_out = 0;
        mem_out = 0;
        ctl_out = 0;

        npc_out = 0;
        readdat1_out = 0;
        readdat2_out = 0;
        sign_ext_out = 0;

        instr_bits_25_21_out = 0; // rs used for forwarding
        instr_bits_20_16_out = 0;
        instr_bits_15_11_out = 0;
        funct_out = 0;
    end

    always @(posedge clk) begin
        if (rst) begin
            wb_out <= 0;
            mem_out <= 0;
            ctl_out <= 0;

            npc_out <= 0;
            readdat1_out <= 0;
            readdat2_out <= 0;
            sign_ext_out <= 0;

            instr_bits_25_21_out <= 0; // NEW
            instr_bits_20_16_out <= 0;
            instr_bits_15_11_out <= 0;
            funct_out <= 0;
        end
        else begin
            wb_out <= ctl_wb;
            mem_out <= ctl_mem;
            ctl_out <= ctl_ex;

            npc_out <= npc;
            readdat1_out <= readdat1;
            readdat2_out <= readdat2;
            sign_ext_out <= sign_ext;

            instr_bits_25_21_out <= instr_bits_25_21; // NEW
            instr_bits_20_16_out <= instr_bits_20_16;
            instr_bits_15_11_out <= instr_bits_15_11;
            funct_out <= funct;
        end
    end

endmodule
