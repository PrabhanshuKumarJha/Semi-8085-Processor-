`timescale 1ns / 1ps

module alu(
    input [7:0] a,
    input [7:0] b,
    input [3:0] alu_op,
    output reg [7:0] result,
    output reg z, s, p, cy, ac
);

    reg [8:0] temp;

    always @(*) begin
        // defaults
        temp = 0;
        result = 0;
        cy = 0;
        ac = 0;

        case (alu_op)
            4'b0001: begin // ADD
                temp = a + b;
                result = temp[7:0];
                cy = temp[8];
                ac = ((a[3:0] + b[3:0]) > 4'hF);
            end

            4'b0010: begin // SUB
                temp = {1'b0, a} - {1'b0, b};
                result = temp[7:0];
                cy = temp[8];
                ac = (a[3:0] < b[3:0]);
            end

            4'b0011: begin // INR
                temp = a + 1;
                result = temp[7:0];
                cy = 0;
                ac = ((a[3:0] + 1) > 4'hF);
            end

            4'b0100: begin // DEC
                temp = a - 1;
                result = temp[7:0];
                cy = 0;
                ac = (a[3:0] == 4'h0);
            end

            4'b0101: begin // AND
                result = a & b;
                cy = 0;
                ac = 0;
            end

            4'b0110: begin // OR
                result = a | b;
                cy = 0;
                ac = 0;
            end

            4'b0111: begin // XOR
                result = a ^ b;
                cy = 0;
                ac = 0;
            end

            4'b1000: begin // CMP
                temp = {1'b0, a} - {1'b0, b};
                result = temp[7:0];
                cy = temp[8];
                ac = (a[3:0] < b[3:0]);
            end

            default: begin // PASS (including 4'b0000)
                result = b;
                cy = 0;
                ac = 0;
            end
        endcase
    end

    // Flag computation
    always @(*) begin
        z = (result == 8'h00);
        s = result[7];
        p = ~(^result);
    end

endmodule