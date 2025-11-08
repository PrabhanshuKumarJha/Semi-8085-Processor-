`timescale 1ns / 1ps

module processor_8085 (
    input clk,
    input rst,
    input [7:0] instruction_bus,
    input [7:0] data_bus_in,
    input instr_valid,
    output [7:0] A_out,
    output [7:0] B_out,
    output [7:0] C_out,
    output [7:0] D_out,
    output [7:0] E_out,
    output [7:0] H_out,
    output [7:0] L_out,
    output [4:0] flags,
    output instr_done,
    output halt
);

    // Internal wires
    wire [3:0] alu_op;
    wire [2:0] read_idx, write_idx;
    wire reg_write_en, use_data_bus, flags_write_en;
    
    // Register file connections
    wire [7:0] read_data;
    reg [7:0] write_data;
    wire [7:0] reg_A, reg_B, reg_C, reg_D, reg_E, reg_H, reg_L;
    
    // ALU connections
    wire [7:0] alu_a, alu_b;
    wire [7:0] alu_result;
    wire z_sig, s_sig, p_sig, cy_sig, ac_sig;
    
    // Immediate data latch
    reg [7:0] imm_latched;

    // Instantiate decoder
    decoder dec (
        .clk(clk), .rst(rst),
        .start(instr_valid),
        .opcode_in(instruction_bus),
        .alu_op(alu_op),
        .read_idx(read_idx),
        .write_idx(write_idx),
        .reg_write_en(reg_write_en),
        .use_data_bus(use_data_bus),
        .flags_write_en(flags_write_en),
        .instr_done(instr_done),
        .halt(halt)
    );

    // Instantiate register file
    register_file rf (
        .clk(clk), .rst(rst),
        .read_idx(read_idx),
        .write_idx(write_idx),
        .write_data(write_data),
        .write_en(reg_write_en),
        .read_data(read_data),
        .A_out(reg_A), .B_out(reg_B), .C_out(reg_C),
        .D_out(reg_D), .E_out(reg_E), .H_out(reg_H), .L_out(reg_L)
    );

    // ALU connections
    assign alu_a = reg_A;
    assign alu_b = use_data_bus ? imm_latched : read_data;

    // Instantiate ALU
    alu the_alu (
        .a(alu_a), .b(alu_b),
        .alu_op(alu_op),
        .result(alu_result),
        .z(z_sig), .s(s_sig), .p(p_sig), .cy(cy_sig), .ac(ac_sig)
    );

    // Latch immediate data
    always @(posedge clk or posedge rst) begin
        if (rst)
            imm_latched <= 8'h00;
        else if (instr_valid)
            imm_latched <= data_bus_in;
    end

    // Write data selection
    always @(*) begin
        write_data = alu_result;
    end

    // Flags register
    reg z_reg, s_reg, p_reg, cy_reg, ac_reg;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            z_reg <= 1'b0; s_reg <= 1'b0; p_reg <= 1'b0;
            cy_reg <= 1'b0; ac_reg <= 1'b0;
        end else if (flags_write_en) begin
            // For INR/DCR, preserve carry flag
            if (alu_op == 4'b0011 || alu_op == 4'b0100) begin
                cy_reg <= cy_reg;
            end else begin
                cy_reg <= cy_sig;
            end
            z_reg <= z_sig;
            s_reg <= s_sig;
            p_reg <= p_sig;
            ac_reg <= ac_sig;
        end
    end

    // Output assignments
    assign A_out = reg_A;
    assign B_out = reg_B;
    assign C_out = reg_C;
    assign D_out = reg_D;
    assign E_out = reg_E;
    assign H_out = reg_H;
    assign L_out = reg_L;
    assign flags = {s_reg, z_reg, p_reg, cy_reg, ac_reg};

endmodule