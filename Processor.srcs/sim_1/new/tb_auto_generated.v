`timescale 1ns / 1ps

// ===========================================
// 8085 Processor Testbench
// Auto-generated from assembly code
// ===========================================

module tb_auto_generated;
    reg clk, rst;
    reg [7:0] instruction_bus;
    reg [7:0] data_bus_in;
    reg instr_valid;
    
    wire [7:0] A, B, C, D, E, H, L;
    wire [4:0] flags;
    wire instr_done, halt;
    
    // Instantiate the processor
    processor_8085 uut (
        .clk(clk),
        .rst(rst),
        .instruction_bus(instruction_bus),
        .data_bus_in(data_bus_in),
        .instr_valid(instr_valid),
        .A_out(A),
        .B_out(B),
        .C_out(C),
        .D_out(D),
        .E_out(E),
        .H_out(H),
        .L_out(L),
        .flags(flags),
        .instr_done(instr_done),
        .halt(halt)
    );
    
    // Clock generation (100MHz)
    always #5 clk = ~clk;
    
    initial begin
        // Initialize signals
        clk = 0;
        rst = 1;
        instr_valid = 0;
        instruction_bus = 0;
        data_bus_in = 0;
        
        // Apply reset
        #20 rst = 0;
        
        $display("==================================================================================");
        $display("Time | Instruction    | A   | B   | C   | D   | E   | H   | L   | Flags(SZPCA)");
        $display("-----|----------------|-----|-----|-----|-----|-----|-----|-----|-------------");
        
        // Wait after reset
        #30;
        
        // ===========================================
        // Auto-generated testbench
        // Generated: 2025-11-08 22:36:38
        // ===========================================

        // Instruction 1: MVI A, 25h
        instr_valid = 1;
        instruction_bus = 8'b00111110;
        data_bus_in = 8'b00100101;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | MVI A, 25h   | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        // Instruction 2: MVI B, 15h
        instr_valid = 1;
        instruction_bus = 8'b00000110;
        data_bus_in = 8'b00010101;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | MVI B, 15h   | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        // Instruction 3: ADD B
        instr_valid = 1;
        instruction_bus = 8'b10000001;
        data_bus_in = 8'h00;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | ADD B        | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        // Instruction 4: MVI A, 10h
        instr_valid = 1;
        instruction_bus = 8'b00111110;
        data_bus_in = 8'b00010000;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | MVI A, 10h   | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        // Instruction 5: SUB B
        instr_valid = 1;
        instruction_bus = 8'b10010001;
        data_bus_in = 8'h00;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | SUB B        | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        // Instruction 6: INR A
        instr_valid = 1;
        instruction_bus = 8'b00111100;
        data_bus_in = 8'h00;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | INR A        | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        // Instruction 7: DCR A
        instr_valid = 1;
        instruction_bus = 8'b00111101;
        data_bus_in = 8'h00;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | DCR A        | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        // Instruction 8: HLT
        instr_valid = 1;
        instruction_bus = 8'b01110110;
        data_bus_in = 8'h00;
        @(posedge clk);
        #1 instr_valid = 0;
        wait(instr_done);
        @(posedge clk);
        $display("%4t | HLT          | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);
        #20; // Instruction delay

        
        // End simulation
        #100;
        $display("==================================================================================");
        $display("Simulation completed successfully!");
        $display("==================================================================================");
        $finish;
    end

endmodule
