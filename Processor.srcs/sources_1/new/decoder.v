`timescale 1ns / 1ps

module decoder (
    input clk,
    input rst,
    input start,
    input [7:0] opcode_in,
    output reg [3:0] alu_op,
    output reg [2:0] read_idx,
    output reg [2:0] write_idx,
    output reg reg_write_en,
    output reg use_data_bus,
    output reg flags_write_en,
    output reg instr_done,
    output reg halt
);

    // FSM states
    localparam S_IDLE      = 3'd0;
    localparam S_DECODE    = 3'd1;
    localparam S_EXECUTE   = 3'd2;
    localparam S_WRITEBACK = 3'd3;
    localparam S_DONE      = 3'd4;
    localparam S_HALT      = 3'd5;

    reg [2:0] state;
    reg [7:0] opcode;

    // Register index encoding
    localparam R_A = 3'b000;
    localparam R_B = 3'b001;
    localparam R_C = 3'b010;
    localparam R_D = 3'b011;
    localparam R_E = 3'b100;
    localparam R_H = 3'b101;
    localparam R_L = 3'b110;

    // ALU operations
    localparam ALU_PASS = 4'b0000;
    localparam ALU_ADD  = 4'b0001;
    localparam ALU_SUB  = 4'b0010;
    localparam ALU_INC  = 4'b0011;
    localparam ALU_DEC  = 4'b0100;
    localparam ALU_AND  = 4'b0101;
    localparam ALU_OR   = 4'b0110;
    localparam ALU_XOR  = 4'b0111;
    localparam ALU_CMP  = 4'b1000;

    // Opcodes
    localparam OPC_MOV_A_B = 8'b01111000;
    localparam OPC_MOV_B_A = 8'b01000111;
    localparam OPC_MVI_A    = 8'b00111110;
    localparam OPC_MVI_B    = 8'b00000110;
    localparam OPC_ADD_B    = 8'b10000001;
    localparam OPC_SUB_B    = 8'b10010001;
    localparam OPC_INR_A    = 8'b00111100;
    localparam OPC_DCR_A    = 8'b00111101;
    localparam OPC_ANA_B    = 8'b10100001;
    localparam OPC_ORA_B    = 8'b10110001;
    localparam OPC_XRA_B    = 8'b10101001;
    localparam OPC_CMP_B    = 8'b10111001;
    localparam OPC_NOP      = 8'b00000000;
    localparam OPC_HLT      = 8'b01110110;

    // Internal registered control pulses
    reg reg_write_en_r;
    reg instr_done_r;

    // Control signals that persist through the instruction
    reg [3:0] alu_op_reg;
    reg [2:0] read_idx_reg;
    reg [2:0] write_idx_reg;
    reg use_data_bus_reg;
    reg flags_write_en_reg;
    reg halt_reg;

    // FSM with registered control signals
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_IDLE;
            opcode <= 8'h00;
            reg_write_en_r <= 1'b0;
            instr_done_r <= 1'b0;
            
            // Reset control signals
            alu_op_reg <= ALU_PASS;
            read_idx_reg <= R_A;
            write_idx_reg <= R_A;
            use_data_bus_reg <= 1'b0;
            flags_write_en_reg <= 1'b0;
            halt_reg <= 1'b0;
        end else begin
            // Default pulses off
            reg_write_en_r <= 1'b0;
            instr_done_r <= 1'b0;

            case (state)
                S_IDLE: begin
                    if (start) begin
                        opcode <= opcode_in;
                        state <= S_DECODE;
                        
                        // DECODE: Set up control signals based on opcode
                        case (opcode_in)
                            OPC_MOV_A_B: begin
                                alu_op_reg <= ALU_PASS; read_idx_reg <= R_B; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b0; halt_reg <= 1'b0;
                            end
                            OPC_MOV_B_A: begin
                                alu_op_reg <= ALU_PASS; read_idx_reg <= R_A; write_idx_reg <= R_B;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b0; halt_reg <= 1'b0;
                            end
                            OPC_MVI_A: begin
                                alu_op_reg <= ALU_PASS; read_idx_reg <= R_A; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b1; flags_write_en_reg <= 1'b0; halt_reg <= 1'b0;
                            end
                            OPC_MVI_B: begin
                                alu_op_reg <= ALU_PASS; read_idx_reg <= R_B; write_idx_reg <= R_B;
                                use_data_bus_reg <= 1'b1; flags_write_en_reg <= 1'b0; halt_reg <= 1'b0;
                            end
                            OPC_ADD_B: begin
                                alu_op_reg <= ALU_ADD; read_idx_reg <= R_B; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_SUB_B: begin
                                alu_op_reg <= ALU_SUB; read_idx_reg <= R_B; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_INR_A: begin
                                alu_op_reg <= ALU_INC; read_idx_reg <= R_A; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_DCR_A: begin
                                alu_op_reg <= ALU_DEC; read_idx_reg <= R_A; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_ANA_B: begin
                                alu_op_reg <= ALU_AND; read_idx_reg <= R_B; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_ORA_B: begin
                                alu_op_reg <= ALU_OR; read_idx_reg <= R_B; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_XRA_B: begin
                                alu_op_reg <= ALU_XOR; read_idx_reg <= R_B; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_CMP_B: begin
                                alu_op_reg <= ALU_CMP; read_idx_reg <= R_B; write_idx_reg <= R_A;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b1; halt_reg <= 1'b0;
                            end
                            OPC_NOP: begin
                                alu_op_reg <= ALU_PASS; 
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b0; halt_reg <= 1'b0;
                            end
                            OPC_HLT: begin
                                halt_reg <= 1'b1;
                            end
                            default: begin
                                alu_op_reg <= ALU_PASS;
                                use_data_bus_reg <= 1'b0; flags_write_en_reg <= 1'b0; halt_reg <= 1'b0;
                            end
                        endcase
                    end
                end

                S_DECODE: begin
                    state <= S_EXECUTE;
                end

                S_EXECUTE: begin
                    state <= S_WRITEBACK;
                end

                S_WRITEBACK: begin
                    reg_write_en_r <= 1'b1;
                    state <= S_DONE;
                end

                S_DONE: begin
                    instr_done_r <= 1'b1;
                    state <= S_IDLE;
                end

                S_HALT: begin
                    state <= S_HALT;
                end

                default: state <= S_IDLE;
            endcase
        end
    end

    // Output assignments from registered signals
    always @(*) begin
        alu_op = alu_op_reg;
        read_idx = read_idx_reg;
        write_idx = write_idx_reg;
        use_data_bus = use_data_bus_reg;
        flags_write_en = flags_write_en_reg;
        halt = halt_reg;
        reg_write_en = reg_write_en_r;
        instr_done = instr_done_r;
    end

endmodule