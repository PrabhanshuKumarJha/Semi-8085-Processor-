#!/usr/bin/env python3
"""
8085 Assembly to Verilog Testbench Translator
Author: Prabhanshu Kumar Jha
"""

import os
import sys
import re
from datetime import datetime

# Dictionary of 8085 instructions with binary opcodes
OPCODES = {
    # Data Transfer Instructions
    'MOV A, B': '01111000', 'MOV B, A': '01000111',
    'MOV A, C': '01111001', 'MOV C, A': '01001111',
    'MOV A, D': '01111010', 'MOV D, A': '01011111',
    'MOV A, E': '01111011', 'MOV E, A': '01101111',
    'MOV A, H': '01111100', 'MOV H, A': '01110111',
    'MOV A, L': '01111101', 'MOV L, A': '01111111',
    
    'MVI A': '00111110', 'MVI B': '00000110', 'MVI C': '00001110',
    'MVI D': '00010110', 'MVI E': '00011110', 'MVI H': '00100110', 'MVI L': '00101110',
    
    # Arithmetic Instructions
    'ADD A': '10000000', 'ADD B': '10000001', 'ADD C': '10000010',
    'ADD D': '10000011', 'ADD E': '10000100', 'ADD H': '10000101', 'ADD L': '10000110',
    'ADI': '11000110',
    
    'SUB A': '10010000', 'SUB B': '10010001', 'SUB C': '10010010',
    'SUB D': '10010011', 'SUB E': '10010100', 'SUB H': '10010101', 'SUB L': '10010110',
    'SUI': '11010110',
    
    'INR A': '00111100', 'INR B': '00000100', 'INR C': '00001100',
    'INR D': '00010100', 'INR E': '00011100', 'INR H': '00100100', 'INR L': '00101100',
    
    'DCR A': '00111101', 'DCR B': '00000101', 'DCR C': '00001101',
    'DCR D': '00010101', 'DCR E': '00011101', 'DCR H': '00100101', 'DCR L': '00101101',
    
    # Logical Instructions
    'ANA A': '10100000', 'ANA B': '10100001', 'ANA C': '10100010',
    'ANA D': '10100011', 'ANA E': '10100100', 'ANA H': '10100101', 'ANA L': '10100110',
    
    'ORA A': '10110000', 'ORA B': '10110001', 'ORA C': '10110010',
    'ORA D': '10110011', 'ORA E': '10110100', 'ORA H': '10110101', 'ORA L': '10110110',
    
    'XRA A': '10101000', 'XRA B': '10101001', 'XRA C': '10101010',
    'XRA D': '10101011', 'XRA E': '10101100', 'XRA H': '10101101', 'XRA L': '10101110',
    
    'CMP A': '10111000', 'CMP B': '10111001', 'CMP C': '10111010',
    'CMP D': '10111011', 'CMP E': '10111100', 'CMP H': '10111101', 'CMP L': '10111110',
    
    # Control Instructions
    'NOP': '00000000', 'HLT': '01110110'
}

def parse_operand(operand):
    """Convert operand to 8-bit binary - FIXED PARSING"""
    operand = operand.strip()
    
    print(f"DEBUG: Parsing operand: '{operand}'")
    
    try:
        # Handle hex format: 8'h10 or 10h or 0x10
        if "8'h" in operand:
            # Format: 8'h10 - Extract the hex part after the quote
            parts = operand.split("'")
            if len(parts) >= 2:
                hex_val = parts[1].replace('h', '')  # Remove 'h' if present
                value = int(hex_val, 16)
                return format(value, '08b')
            else:
                raise ValueError(f"Invalid format: {operand}")
                
        elif operand.endswith('h'):
            # Format: 10h or 0Ah
            hex_val = operand[:-1]
            value = int(hex_val, 16)
            return format(value, '08b')
            
        elif operand.startswith('0x'):
            # Format: 0x10
            hex_val = operand[2:]
            value = int(hex_val, 16)
            return format(value, '08b')
            
        elif operand.startswith('h'):
            # Format: h10 (common in assembly)
            hex_val = operand[1:]
            value = int(hex_val, 16)
            return format(value, '08b')
            
        # Handle binary format: 8'b1010 or 1010b
        elif "8'b" in operand:
            parts = operand.split("'")
            if len(parts) >= 2:
                bin_val = parts[1].replace('b', '')  # Remove 'b' if present
                return bin_val.zfill(8)
            else:
                raise ValueError(f"Invalid format: {operand}")
                
        elif operand.endswith('b'):
            # Format: 1010b
            bin_val = operand[:-1]
            return bin_val.zfill(8)
            
        # Handle decimal
        else:
            value = int(operand)
            return format(value, '08b')
            
    except ValueError as e:
        print(f"ERROR: Cannot parse operand '{operand}'")
        print(f"Supported formats: 8'h10, 10h, 0x10, h10, 10, 8'b1010, 1010b")
        print(f"Error details: {e}")
        raise e

def load_assembly(file_path):
    """Load and clean assembly instructions"""
    print(f"DEBUG: Loading assembly from {file_path}")
    
    with open(file_path, 'r') as f:
        lines = f.readlines()
    
    instructions = []
    for line_num, line in enumerate(lines, 1):
        line = line.strip()
        
        # Skip empty lines and comment-only lines
        if not line:
            continue
            
        # Remove comments (both ; and // styles)
        if ';' in line:
            line = line.split(';')[0].strip()
        if '//' in line:
            line = line.split('//')[0].strip()
            
        # Skip if line is empty after removing comments
        if not line:
            continue
            
        instructions.append(line)
        print(f"DEBUG: Line {line_num}: '{line}'")
    
    return instructions

def generate_testbench(instructions, output_path):
    """Generate Verilog testbench from assembly instructions"""
    
    test_code = []
    test_code.append("        // ===========================================")
    test_code.append("        // Auto-generated testbench")
    test_code.append(f"        // Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    test_code.append("        // ===========================================")
    test_code.append("")
    
    valid_instruction_count = 0
    
    for i, instruction in enumerate(instructions):
        print(f"DEBUG: Processing instruction {i+1}: '{instruction}'")
        
        # Skip lines that are clearly comments or labels
        if (instruction.startswith(';') or 
            instruction.startswith('//') or 
            instruction.endswith(':') or
            ';' in instruction and instruction.split(';')[0].strip() == ''):
            test_code.append(f"        // COMMENT: {instruction}")
            test_code.append("")
            continue
            
        test_code.append(f"        // Instruction {i+1}: {instruction}")
        
        if ',' in instruction:
            parts = instruction.split(',')
            instr_part = parts[0].strip()
            operand_part = parts[1].strip()
            
            print(f"DEBUG: Instruction part: '{instr_part}', Operand part: '{operand_part}'")
            
            if instr_part in OPCODES:
                opcode = OPCODES[instr_part]
                try:
                    binary_operand = parse_operand(operand_part)
                    print(f"DEBUG: Opcode: {opcode}, Binary operand: {binary_operand}")
                    
                    test_code.append(f"        instr_valid = 1;")
                    test_code.append(f"        instruction_bus = 8'b{opcode};")
                    test_code.append(f"        data_bus_in = 8'b{binary_operand};")
                    test_code.append(f"        @(posedge clk);")
                    test_code.append(f"        #1 instr_valid = 0;")
                    test_code.append(f"        wait(instr_done);")
                    test_code.append(f"        @(posedge clk);")
                    test_code.append(f'        $display("%4t | {instruction:12} | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);')
                    test_code.append(f"        #20; // Instruction delay")
                    
                    valid_instruction_count += 1
                except Exception as e:
                    print(f"ERROR: Failed to parse operand in '{instruction}': {e}")
                    test_code.append(f"        // ERROR: {instruction} - {e}")
            else:
                print(f"WARNING: Unknown instruction '{instr_part}'")
                test_code.append(f"        // UNKNOWN INSTRUCTION: {instruction}")
                
        else:
            # Instruction without operand
            if instruction in OPCODES:
                opcode = OPCODES[instruction]
                print(f"DEBUG: Opcode: {opcode}")
                
                test_code.append(f"        instr_valid = 1;")
                test_code.append(f"        instruction_bus = 8'b{opcode};")
                test_code.append(f"        data_bus_in = 8'h00;")
                test_code.append(f"        @(posedge clk);")
                test_code.append(f"        #1 instr_valid = 0;")
                test_code.append(f"        wait(instr_done);")
                test_code.append(f"        @(posedge clk);")
                test_code.append(f'        $display("%4t | {instruction:12} | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %02h  | %b", $time, A, B, C, D, E, H, L, flags);')
                test_code.append(f"        #20; // Instruction delay")
                
                valid_instruction_count += 1
            else:
                print(f"WARNING: Unknown instruction '{instruction}'")
                test_code.append(f"        // UNKNOWN INSTRUCTION: {instruction}")
        
        test_code.append("")
    
    # Write complete testbench file
    template = generate_testbench_template()
    final_content = template.replace("        // {{INSTRUCTIONS}}", "\n".join(test_code))
    
    with open(output_path, 'w') as f:
        f.write(final_content)
    
    return valid_instruction_count

def generate_testbench_template():
    """Generate the testbench template"""
    return '''`timescale 1ns / 1ps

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
        
        // {{INSTRUCTIONS}}
        
        // End simulation
        #100;
        $display("==================================================================================");
        $display("Simulation completed successfully!");
        $display("==================================================================================");
        $finish;
    end

endmodule
'''

def create_sample_assembly(assembly_dir):
    """Create a sample assembly file with SIMPLIFIED formatting"""
    sample_content = """; Sample 8085 Assembly Program
; Using SIMPLIFIED number formats

MVI A, 10h       ; Load hex 10 (16 decimal) into A - SIMPLE FORMAT
MVI B, 05h       ; Load hex 05 into B - SIMPLE FORMAT
ADD B            ; A = A + B = 15h
SUB B            ; A = A - B = 10h
INR A            ; A = A + 1 = 11h
DCR A            ; A = A - 1 = 10h
MOV A, B         ; Copy B to A
MOV B, A         ; Copy A to B
NOP              ; No operation
HLT              ; Halt processor
"""
    
    sample_path = os.path.join(assembly_dir, "sample_program.txt")
    with open(sample_path, 'w') as f:
        f.write(sample_content)
    print(f"✓ Created sample assembly file: {sample_path}")

def main():
    """Main function"""
    print("=" * 60)
    print("      8085 ASSEMBLY TO VERILOG TESTBENCH TRANSLATOR")
    print("=" * 60)
    
    # Configuration
    ASSEMBLY_DIR = "AssemblyPrograms"
    OUTPUT_DIR = "../Processor.srcs/sim_1/new"
    
    # Create directories if they don't exist
    os.makedirs(ASSEMBLY_DIR, exist_ok=True)
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    
    # List available assembly files
    asm_files = [f for f in os.listdir(ASSEMBLY_DIR) if f.endswith(('.txt', '.asm'))]
    
    if not asm_files:
        print("No assembly files found! Creating sample file...")
        create_sample_assembly(ASSEMBLY_DIR)
        asm_files = [f for f in os.listdir(ASSEMBLY_DIR) if f.endswith(('.txt', '.asm'))]
    
    print("\nAvailable assembly programs:")
    for i, file in enumerate(asm_files, 1):
        print(f"  {i}. {file}")
    
    try:
        choice = int(input(f"\nSelect program (1-{len(asm_files)}): ")) - 1
        if choice < 0 or choice >= len(asm_files):
            raise ValueError
    except (ValueError, IndexError):
        print("Invalid selection!")
        return
    
    selected_file = asm_files[choice]
    input_path = os.path.join(ASSEMBLY_DIR, selected_file)
    output_path = os.path.join(OUTPUT_DIR, "tb_auto_generated.v")
    
    print(f"\nTranslating: {selected_file}")
    
    try:
        # Load and translate
        instructions = load_assembly(input_path)
        instruction_count = generate_testbench(instructions, output_path)
        
        print(f"✓ Successfully translated {instruction_count} instructions")
        print(f"✓ Testbench generated: {output_path}")
        print(f"\nNext steps:")
        print(f"  1. Open Vivado project")
        print(f"  2. Set 'tb_auto_generated.v' as top module for simulation")
        print(f"  3. Run simulation for 1000ns")
        
    except Exception as e:
        print(f"✗ Error: {e}")
        print(f"Please check your assembly file format.")

if __name__ == "__main__":
    main()