`timescale 1ns / 1ps
//Takes the values from Decode and passes the results to EX/MEM

module execute(
    input wire clk,
    input wire rst,
    input wire [1:0] ctlwb_in,
    input wire [2:0] ctlm_in,
    input wire [31:0] npc, rdata1, rdata2, s_extend,
    input wire [4:0] instr_2016, instr_1511, instr_2521,
    input wire [1:0] alu_op,
    input wire [5:0] funct,
    input wire alusrc, regdst,
    //Inputs needed for data forwarding
    input wire [31:0] ex_mem_forward_data,
    input wire [31:0] mem_wb_forward_data,
    input wire [4:0] ex_mem_forward_reg,
    input wire [4:0] mem_wb_forward_reg,
    input wire ex_mem_regwrite,
    input wire mem_wb_regwrite,
    input wire ex_mem_memread,
    output wire [1:0] ctlwb_out,
    output wire [2:0] ctlm_out,
    output wire [31:0] adder_out, alu_result_out, rdata2_out,
    output wire [4:0] muxout_out,
    output wire zero
);

    //internal wires to connect the modules
    wire [31:0] b, aluout;
    wire [31:0] adder_internal;
    wire [4:0] muxout;
    wire [2:0] control;
    wire aluzero;
    wire [1:0] ForwardA, ForwardB;
    
    
    //Values selected by the forwarding MUXes
    reg [31:0] forward_a_data;
    reg [31:0] forward_b_data;
    
    //Detects register dependencies and selects forwarding paths
    forwarding_unit forwarding0(
        .ID_EX_Rs(instr_2521),
        .ID_EX_Rt(instr_2016),
        .EX_MEM_Rd(ex_mem_forward_reg),
        .MEM_WB_Rd(mem_wb_forward_reg),
        .EX_MEM_RegWrite(ex_mem_regwrite),
        .MEM_WB_RegWrite(mem_wb_regwrite),
        .EX_MEM_MemRead(ex_mem_memread),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
        );
        
        
        //Selects the first ALU operand
        always @(*) begin
            case (ForwardA)
                2'b10: forward_a_data = ex_mem_forward_data;
                2'b01: forward_a_data = mem_wb_forward_data;
                default: forward_a_data = rdata1;
            endcase
        end 
    
//Selects the second register operand
    always @(*) begin
        case (ForwardB)
            2'b10: forward_b_data = ex_mem_forward_data;
            2'b01: forward_b_data = mem_wb_forward_data;
            default: forward_b_data = rdata2;
        endcase
    end

    //adds npc and the sign extended value
    ex_adder adder3(
        .add_in1(npc),
        .add_in2(s_extend << 2),
        .add_out(adder_internal)
    );

    //chooses the destination register
    bottom_mux bottom_mux3(
        .a(instr_1511),
        .b(instr_2016),
        .sel(regdst),
        .y(muxout)
    );

    //uses aluop and funct to select the alu operation
    alu_control alu_control3(
        .funct(funct),
        .aluop(alu_op),
        .select(control)
    );

    //performs the selected operation
    alu alu3(
        .a(forward_a_data),
        .b(b),
        .control(control),
        .result(aluout),
        .zero(aluzero)
    );


    //chooses between register data and immediate value
    top_mux top_mux3(
        .y(b),
        .a(s_extend),
        .b(forward_b_data),
        .alusrc(alusrc)
    );

    //stores the results for the next stage
    ex_mem ex_mem3(
        .clk(clk),
        .rst(rst),
        .ctlwb_out(ctlwb_in),
        .ctlm_out(ctlm_in),
        .adder_out(adder_internal),
        .aluzero(aluzero),
        .aluout(aluout),
        .readdat2(forward_b_data),
        .muxout(muxout),

        //outputs
        .wb_ctlout(ctlwb_out),
        .branch(ctlm_out[2]),
        .memread(ctlm_out[1]),
        .memwrite(ctlm_out[0]),
        .add_result(adder_out),
        .zero(zero),
        .alu_result(alu_result_out),
        .rdata2out(rdata2_out),
        .five_bit_muxout(muxout_out)
    );

endmodule