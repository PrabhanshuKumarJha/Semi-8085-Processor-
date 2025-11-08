`timescale 1ns / 1ps

module register_file (
    input clk,
    input rst,
    input [2:0] read_idx,
    input [2:0] write_idx,
    input [7:0] write_data,
    input write_en,
    output reg [7:0] read_data,
    output reg [7:0] A_out, B_out, C_out, D_out, E_out, H_out, L_out
);

    // Internal register array (7 registers: A, B, C, D, E, H, L)
    reg [7:0] regs [0:6];
    
    // Register mapping
    localparam R_A = 3'b000;
    localparam R_B = 3'b001;
    localparam R_C = 3'b010;
    localparam R_D = 3'b011;
    localparam R_E = 3'b100;
    localparam R_H = 3'b101;
    localparam R_L = 3'b110;

    // Reset and write logic
    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 7; i = i + 1)
                regs[i] <= 8'h00;
        end else if (write_en) begin
            if (write_idx < 7)
                regs[write_idx] <= write_data;
        end
    end

    // Read logic
    always @(*) begin
        if (read_idx < 7)
            read_data = regs[read_idx];
        else
            read_data = 8'h00;
    end

    // Debug outputs
    always @(*) begin
        A_out = regs[R_A];
        B_out = regs[R_B];
        C_out = regs[R_C];
        D_out = regs[R_D];
        E_out = regs[R_E];
        H_out = regs[R_H];
        L_out = regs[R_L];
    end

endmodule