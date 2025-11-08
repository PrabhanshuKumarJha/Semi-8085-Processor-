`timescale 1ns / 1ps

module tb_processor_8085;
    reg clk, rst;
    reg [7:0] instruction_bus;
    reg [7:0] data_bus_in;
    reg instr_valid;
    
    wire [7:0] A, B, C, D, E, H, L;
    wire [4:0] flags;
    wire instr_done, halt;
    
    // Instantiate processor
    processor_8085 uut (
        .clk(clk), .rst(rst),
        .instruction_bus(instruction_bus),
        .data_bus_in(data_bus_in),
        .instr_valid(instr_valid),
        .A_out(A), .B_out(B), .C_out(C), .D_out(D), .E_out(E), .H_out(H), .L_out(L),
        .flags(flags),
        .instr_done(instr_done),
        .halt(halt)
    );
    
    // Clock generation (100MHz)
    always #5 clk = ~clk;
    
    // Test procedure
    initial begin
        // Initialize
        clk = 0; rst = 1; instr_valid = 0;
        instruction_bus = 0; data_bus_in = 0;
        
        // Reset
        #20 rst = 0;
        
        $display("Time | Instruction  | A   | B   | C   | D   | E   | H   | L   | Flags(SZPCA)");
        $display("-----|--------------|-----|-----|-----|-----|-----|-----|-----|-------------");
        
        // Wait a bit after reset
        #30;
        
        // Test sequence
        // MVI A, 8'h10
        instr_valid = 1;
        instruction_bus = 8'b00111110; // MVI A opcode
        data_bus_in = 8'h10;
        @(posedge clk);
        #1 instr_valid = 0;
        
        wait(instr_done);
        @(posedge clk);
        $display("%4t | MVI A,10    | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", 
                 $time, A, B, C, D, E, H, L, flags);
        
        // Wait between instructions
        #20;
        
        // MVI B, 8'h05
        instr_valid = 1;
        instruction_bus = 8'b00000110; // MVI B opcode
        data_bus_in = 8'h05;
        @(posedge clk);
        #1 instr_valid = 0;
        
        wait(instr_done);
        @(posedge clk);
        $display("%4t | MVI B,05    | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", 
                 $time, A, B, C, D, E, H, L, flags);
        
        #20;
        
        // ADD B
        instr_valid = 1;
        instruction_bus = 8'b10000001; // ADD B opcode
        data_bus_in = 8'h00; // Not used for ADD B
        @(posedge clk);
        #1 instr_valid = 0;
        
        wait(instr_done);
        @(posedge clk);
        $display("%4t | ADD B      | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", 
                 $time, A, B, C, D, E, H, L, flags);
        
        #20;
        
        // SUB B
        instr_valid = 1;
        instruction_bus = 8'b10010001; // SUB B opcode
        @(posedge clk);
        #1 instr_valid = 0;
        
        wait(instr_done);
        @(posedge clk);
        $display("%4t | SUB B      | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", 
                 $time, A, B, C, D, E, H, L, flags);
        
        #20;
        
        // INR A
        instr_valid = 1;
        instruction_bus = 8'b00111100; // INR A opcode
        @(posedge clk);
        #1 instr_valid = 0;
        
        wait(instr_done);
        @(posedge clk);
        $display("%4t | INR A      | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", 
                 $time, A, B, C, D, E, H, L, flags);
        
        #20;
        
        // MOV A, B
        instr_valid = 1;
        instruction_bus = 8'b01111000; // MOV A,B opcode
        @(posedge clk);
        #1 instr_valid = 0;
        
        wait(instr_done);
        @(posedge clk);
        $display("%4t | MOV A,B    | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", 
                 $time, A, B, C, D, E, H, L, flags);
        
        #100;
        $display("=== SIMULATION COMPLETED ===");
        $finish;
    end
    
endmodule