# AGENTS.md — 16-bit Pipelined Nanoprocessor (VHDL)

## 1. Project Overview

This project involves designing and implementing a 16-bit nanoprocessor using VHDL, targeting the Basys 3 FPGA development board.

The project is an extension of an earlier 4-bit nanoprocessor developed using a hierarchical, bottom-up digital design approach.

The new processor should preserve the modular design philosophy of the original implementation while introducing:

- A 16-bit datapath.
- A 16-bit instruction format.
- An expanded register bank.
- An enhanced arithmetic and logical unit.
- Immediate-value instructions.
- Conditional branching and jump instructions.
- Expanded status flags.
- A three-stage instruction pipeline.
- Signed result handling and an improved seven-segment display system.

The implementation must follow a bottom-up development methodology. Small digital components must be implemented and verified before they are used to construct larger modules.

Do not attempt to implement the entire processor in one step.

---

ALL THE FILES ARE STRICTLY TO BE CREATED UNDER PROJECT_1 XPR AND IN THEIR RESPECTIVE BEHAVIORAL AND SIMULATION FOLDERS 

MAKE THE SIMULATON INTERVALS ATLEAST 100ns

## 2. General Development Rules

Follow these rules throughout the project.

1. Use VHDL for all hardware description files.
2. Use `IEEE.STD_LOGIC_1164.ALL` and `IEEE.NUMERIC_STD.ALL`.
3. Use `signed` and `unsigned` types appropriately for arithmetic operations.
4. Maintain a hierarchical architecture wherever practical.
5. Reuse lower-level components instead of unnecessarily duplicating their functionality.
6. Create a separate testbench for every significant module.
7. Simulate and verify a module before integrating it into a higher-level module.
8. Do not silently modify the agreed architecture, instruction encoding, signal widths or module interfaces.
9. Do not introduce additional instructions or hardware features without discussing their architectural implications first.
10. Avoid unnecessary comments in generated VHDL code. Use meaningful signal and component names.
11. Keep synthesizable design files separate from simulation-only testbenches.
12. Use consistent naming conventions across all modules.
13. Ensure that all modules are compatible with the selected Vivado version and Basys 3 FPGA.
14. Do not use behavioral descriptions to replace components that are explicitly required to be constructed hierarchically, such as the Half Adder, Full Adder and Ripple Carry Adder.
15. Do not proceed to the next development stage until the current stage passes its testbench.

When implementing a module, provide:
- Its purpose.
- Input and output specifications.
- The VHDL implementation.
- Its testbench.
- Expected test results.
- Any important design considerations.

---

# 3. Processor Architecture

## 3.1 Main Specifications

| Property | Specification |
|---|---|
| Datapath width | 16 bits |
| Instruction width | 16 bits |
| Register count | 8 logical registers |
| Register width | 16 bits |
| Writable registers | R1–R7 |
| R0 | Hardwired zero |
| Program ROM | Initially 8 × 16 bits |
| Program Counter | 3 bits |
| Arithmetic representation | Two's complement signed arithmetic |
| ALU result width | 16 bits |
| Multiplication result | 32-bit internal result |
| Data RAM | Not included in the initial architecture |
| Pipeline | Three stages |
| Display | Four-digit seven-segment display |
| Target FPGA | Digilent Basys 3 |

The initial processor is a register-based processor with an instruction ROM. It does not contain a separate data memory.

## 3.2 Register Bank

The processor contains eight logical registers:

- R0: Constant zero register.
- R1–R7: Seven writable 16-bit registers.

R0 must always return sixteen zero bits, regardless of the write address or write data.

Any write operation targeting R0 must be ignored.

The register bank must support:

- Two simultaneous read ports.
- One write port.
- A 3-bit address for each port.
- A 16-bit data interface.

---

# 4. Instruction Set Architecture

The processor uses 16-bit instruction words.

The instruction set contains arithmetic, logical, immediate and control-flow instructions.

## 4.1 Supported Instructions

### Arithmetic instructions

| Opcode | Instruction | Operation |
|---|---|---|
| 0000 | ADD | Rd = Ra + Rb |
| 0001 | SUB | Rd = Ra - Rb |
| 0010 | MUL | Rd = Ra × Rb |
| 0011 | DIV | Rd = Ra / Rb |

### Logical instructions

| Opcode | Instruction | Operation |
|---|---|---|
| 0100 | AND | Rd = Ra AND Rb |
| 0101 | OR | Rd = Ra OR Rb |
| 0110 | XOR | Rd = Ra XOR Rb |
| 0111 | NOT | Rd = NOT Ra |

### Immediate instructions

| Opcode | Instruction | Operation |
|---|---|---|
| 1000 | ADDI | Rd = Ra + sign-extended imm6 |
| 1001 | ANDI | Rd = Ra AND zero-extended imm6 |
| 1010 | ORI | Rd = Rd OR zero-extended imm8 |
| 1011 | LUI | Rd = imm8 concatenated with eight zero bits |

### Control-flow instructions

| Opcode | Instruction | Operation |
|---|---|---|
| 1100 | JMP | Jump to the specified instruction address |
| 1101 | BEQ | Branch if Ra equals Rb |
| 1110 | BLT | Branch if signed Ra is less than signed Rb |
| 1111 | Reserved | Not implemented |

## 4.2 Instruction Formats

All instruction formats must occupy exactly 16 bits.

### R-type

Used for register-to-register operations.

| Field | Width |
|---|---:|
| Opcode | 4 |
| Rd | 3 |
| Ra | 3 |
| Rb | 3 |
| Reserved | 3 |
| Total | 16 |

For NOT, Rb and the reserved fields must be zero.

### I-type

Used for ADDI and ANDI.

| Field | Width |
|---|---:|
| Opcode | 4 |
| Rd | 3 |
| Ra | 3 |
| Immediate | 6 |
| Total | 16 |

ADDI sign-extends the immediate. ANDI zero-extends it.

### U-type

Used for ORI and LUI.

| Field | Width |
|---|---:|
| Opcode | 4 |
| Rd | 3 |
| Immediate | 8 |
| Reserved | 1 |
| Total | 16 |

ORI uses the current value of Rd as an operand. LUI loads the immediate into the upper eight bits and clears the lower eight bits.

### B-type

Used for BEQ and BLT.

| Field | Width |
|---|---:|
| Opcode | 4 |
| Ra | 3 |
| Rb | 3 |
| Signed offset | 3 |
| Reserved | 3 |
| Total | 16 |

The signed branch offset has a range of -4 to +3.

The branch target is calculated relative to PC + 1:

PC_next = PC + 1 + sign_extend(offset)

### J-type

Used for JMP.

The initial instruction format may retain a 12-bit address field:

| Field | Width |
|---|---:|
| Opcode | 4 |
| Address | 12 |
| Total | 16 |

Since the initial ROM contains eight locations, only the lower three address bits are used. This leaves room for future ROM expansion.

All reserved fields must be zero.

## 4.3 Pseudo-instructions

The following operations should be supported through existing instructions rather than additional opcodes.

| Pseudo-instruction | Equivalent operation |
|---|---|
| MOV Rd, Ra | ADD Rd, Ra, R0 |
| NEG Rd, Ra | SUB Rd, R0, Ra |
| NOP | ADD R0, R0, R0 |

NOP must not cause unintended register or status-flag updates.

---

# 5. Arithmetic and Logical Unit

The ALU is 16 bits wide and supports the eight core arithmetic and logical operations.

## 5.1 Arithmetic Unit

The arithmetic unit contains:

- Add_Sub_16
- Multiplier_16
- Divider_16

### Addition and subtraction

Addition and subtraction must share the same 16-bit Ripple Carry Adder.

Subtraction must use two's complement:

A - B = A + NOT(B) + 1

A mode signal selects addition or subtraction.

### Multiplication

Use signed 16-bit operands.

The full multiplication result must be 32 bits.

The processor stores the lower 16 bits in the destination register.

Signed overflow must be detected when the mathematical result cannot be represented in signed 16-bit format.

Initially, multiplication may be described behaviorally using the numeric_std signed multiplication operator.

### Division

Implement signed division.

The following cases must be handled:

- Positive divided by positive.
- Positive divided by negative.
- Negative divided by positive.
- Negative divided by negative.
- Division by zero.

Division must truncate toward zero.

Division by zero must raise the Divide-by-zero flag and must not write an invalid result into the destination register.

Handle the signed minimum integer divided by -1 explicitly because that result cannot be represented in 16-bit signed arithmetic.

Initially, use a behavioral implementation. A structural restoring or non-restoring divider may be introduced as a later enhancement.

## 5.2 Logical Unit

The logical unit implements:

- AND
- OR
- XOR
- NOT

All operations are 16-bit bitwise operations.

## 5.3 ALU Interface

The ALU should receive:

- Operand A: 16 bits.
- Operand B: 16 bits.
- ALU operation selector.

It should produce:

- Result: 16 bits.
- Carry.
- Overflow.
- Zero.
- Negative.
- Divide-by-zero.

Flag behaviour must be explicitly defined for each operation. Flags that are not applicable to an operation must not accidentally retain misleading values.

---

# 6. Three-Stage Pipeline Architecture

The processor must use a three-stage pipeline.

The three stages are:

1. IF — Instruction Fetch.
2. ID — Instruction Decode and Register Read.
3. EX — Execute and Write Back.

There is no separate MEM stage because the initial processor does not contain data RAM or LOAD/STORE instructions.

## 6.1 Stage 1: Instruction Fetch (IF)

Components:

- Program_Counter
- PC_Control
- Program_Rom

Responsibilities:

- Fetch the instruction from Program ROM.
- Use the current PC as the ROM address.
- Calculate the sequential next PC.
- Select a redirected PC when a branch or jump is taken.

The fetched instruction and associated PC information are transferred into the IF_ID pipeline register.

## 6.2 Stage 2: Instruction Decode (ID)

Components:

- Instruction_Decoder
- Reg_Bank
- Operand selection logic

Responsibilities:

- Decode the instruction.
- Identify the opcode.
- Identify source and destination registers.
- Read register operands.
- Generate control signals.
- Sign-extend or zero-extend immediate values as required.
- Prepare the decoded instruction for execution.

The decoded control information, operands, destination register and relevant PC information are transferred into the ID_EX pipeline register.

## 6.3 Stage 3: Execute and Write Back (EX)

Components:

- ALU
- Branch_Control
- Write_Back
- Status_Flags

Responsibilities:

- Execute the selected arithmetic or logical operation.
- Evaluate conditional branches.
- Calculate the final result.
- Update status flags.
- Write the result into the destination register when appropriate.
- Redirect the PC when a branch or jump is taken.

The EX stage combines execution and write-back.

This is a deliberate simplification for the initial three-stage architecture.

## 6.4 Pipeline Registers

Two explicit pipeline registers are required.

### IF_ID_Register

Stores:

- Fetched 16-bit instruction.
- Associated PC value.
- Any additional information required for branch calculations.

### ID_EX_Register

Stores:

- Decoded opcode/control signals.
- Operand A.
- Operand B.
- Immediate value.
- Destination register address.
- Source register addresses.
- Associated PC information.
- Register write enable.
- Other required execution control signals.

Both pipeline registers must support:

- Clocked operation.
- Reset.
- Pipeline flushing.
- Stalling or holding their contents when required.

## 6.5 Pipeline Hazards

The pipeline must handle data and control hazards correctly.

### Data hazards

Implement forwarding from the EX-stage result to the ID-stage operand selection logic.

The forwarding logic must compare source register addresses against the destination register address of the instruction currently executing.

Forwarding must never use R0 as a writable destination.

If an operand cannot be resolved safely through forwarding, the processor must stall as necessary.

### Control hazards

Branch decisions are made in the EX stage.

When a branch or jump is taken:

- Update the PC with the target address.
- Flush the younger instruction currently held in IF_ID.
- Prevent incorrectly fetched instructions from modifying registers or flags.

### Structural hazards

Keep Program ROM separate from any future Data RAM to avoid memory-access conflicts.

### Pipeline timing

For independent instructions, the expected pipeline schedule is:

| Clock cycle | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Instruction 1 | IF | ID | EX | | | | |
| Instruction 2 | | IF | ID | EX | | | |
| Instruction 3 | | | IF | ID | EX | | |
| Instruction 4 | | | | IF | ID | EX | |

After the pipeline is filled, the ideal throughput is one completed instruction per clock cycle.

This is an ideal case without stalls or branch penalties.

## 6.6 Long-latency operations

Multiplication and division may create long combinational paths.

Initially, implement them as single-cycle combinational operations and verify whether the design meets timing.

Do not silently introduce multi-cycle execution.

If division cannot meet timing, propose a multi-cycle divider and the required pipeline-stall mechanism as a separate architectural enhancement.

---

# 7. Program Counter and Control Flow

The initial Program Counter is three bits wide.

It addresses eight locations in Program ROM.

The PC supports:

- Normal sequential execution.
- Relative branches.
- Absolute jumps.

Normal execution:

PC_next = PC + 1

Taken branch:

PC_next = PC + 1 + signed_offset

Jump:

PC_next = jump_target

The three-bit PC naturally wraps modulo eight.

All PC redirection must be coordinated with pipeline flushing.

---

# 8. Status Flags

The processor must support five status flags.

| Flag | Meaning |
|---|---|
| Z | Result is zero |
| N | Result is negative |
| V | Signed arithmetic overflow |
| C | Carry-out from arithmetic |
| DZ | Division by zero |

Status flag update rules must be explicitly defined.

For example:

- Z and N are derived from the relevant result.
- V is meaningful for signed arithmetic operations.
- C is meaningful for applicable arithmetic operations.
- DZ is raised on division by zero.

Do not allow instructions that should not update flags to modify them unintentionally.

---

# 9. Seven-Segment Display

The display subsystem is separate from the processor execution pipeline.

It receives the committed 16-bit result that should be displayed.

The display hierarchy consists of:

- Binary_to_BCD
- Seven_Segment_Decoder
- Display_Controller

## 9.1 Binary_to_BCD

Convert the unsigned magnitude of the result into decimal digits.

Handle the complete magnitude range from 0 to 32768.

The signed minimum value (-32768) requires special handling because its positive magnitude cannot be represented as a signed 16-bit value.

## 9.2 Seven_Segment_Decoder

Convert a decimal digit into the appropriate active-low segment signals.

Support the minus-sign pattern.

## 9.3 Display_Controller

Implement four-digit multiplexing.

Basys 3 uses a four-digit common-anode display with active-low digit enables and active-low segment outputs.

Use the board's 100 MHz clock and a clock-enable or counter-based refresh mechanism.

Display policy:

- Positive values from 0 to 9999 can be displayed normally.
- Negative values from -999 to -1 can be displayed with a minus sign and three magnitude digits.
- Values outside the available display range must show a clearly defined overflow pattern, such as four dashes.

Display-range overflow must remain separate from the processor's arithmetic overflow flag.

---

# 10. Hierarchical Module Structure

Preserve the hierarchical style of the original 4-bit nanoprocessor.

The proposed source hierarchy is:

Nano_Processor_7_seg.vhd (Nano_Processor_7_seg)
│
├── Nano_Processor.vhd (Nano_Processor)
│   │
│   ├── Slow_Clk.vhd (Slow_Clk)
│   │
│   ├── Program_Counter.vhd (Program_Counter)
│   │
│   ├── PC_Control.vhd (PC_Control)
│   │
│   ├── Program_Rom.vhd (Program_Rom)
│   │
│   ├── IF_ID_Register.vhd (IF_ID_Register)
│   │
│   ├── Instruction_Decoder.vhd (Instruction_Decoder)
│   │
│   ├── Reg_Bank.vhd (Reg_Bank)
│   │   │
│   │   ├── Decoder_3_to_8.vhd (Decoder_3_to_8)
│   │   │
│   │   ├── Reg_16.vhd (Reg_16) × 7
│   │   │   │
│   │   │   └── D_FF.vhd (D_FF) × 16 per register
│   │   │
│   │   └── R0 (Hardwired zero)
│   │
│   ├── Operand_MUXes
│   │   │
│   │   ├── Mux_16_8_to_1.vhd (Mux_16_8_to_1) × 2
│   │   │   │
│   │   │   └── Mux_16_2_to_1.vhd (Mux_16_2_to_1) × 7
│   │   │       │
│   │   │       └── Mux_2_to_1.vhd (Mux_2_to_1) × 16
│   │   │
│   │   └── Immediate_MUX.vhd (Immediate_MUX)
│   │
│   ├── ID_EX_Register.vhd (ID_EX_Register)
│   │
│   ├── ALU.vhd (ALU)
│   │   │
│   │   ├── Arithmetic_Unit.vhd (Arithmetic_Unit)
│   │   │   │
│   │   │   ├── Add_Sub_16.vhd (Add_Sub_16)
│   │   │   │   │
│   │   │   │   └── RCA_16.vhd (RCA_16)
│   │   │   │       │
│   │   │   │       └── FA.vhd (FA) × 16
│   │   │   │           │
│   │   │   │           └── HA.vhd (HA) × 2
│   │   │   │
│   │   │   ├── Multiplier_16.vhd (Multiplier_16)
│   │   │   │
│   │   │   └── Divider_16.vhd (Divider_16)
│   │   │
│   │   └── Logic_Unit.vhd (Logic_Unit)
│   │
│   ├── Branch_Control.vhd (Branch_Control)
│   │
│   ├── Forwarding_Unit.vhd (Forwarding_Unit)
│   │
│   ├── Hazard_Detection_Unit.vhd (Hazard_Detection_Unit)
│   │
│   ├── Write_Back.vhd (Write_Back)
│   │
│   └── Status_Flags.vhd (Status_Flags)
│
└── Display_Controller.vhd (Display_Controller)
    │
    ├── Binary_to_BCD.vhd (Binary_to_BCD)
    │
    └── Seven_Segment_Decoder.vhd (Seven_Segment_Decoder)

The hierarchy is conceptual. Some control logic may be implemented within the parent module if that results in cleaner interfaces, but the major responsibilities must remain clearly separated.

The pipeline registers must be explicitly instantiated or implemented as dedicated entities.

---

# 11. Bottom-Up Design and Implementation Flow

Development must follow the stages below.

Do not skip stages.

## Stage 1 — Basic Digital Components

Implement and test:

1. HA.vhd
2. FA.vhd
3. D_FF.vhd
4. Mux_2_to_1.vhd

Construction:

HA → FA → higher-level arithmetic circuits.

FA must be constructed from two HA instances and an OR gate.

Each module must have an independent testbench.

## Stage 2 — Arithmetic Components

Implement and test:

1. RCA_4.vhd
2. RCA_16.vhd
3. Add_Sub_16.vhd
4. Arithmetic_Unit.vhd
5. Multiplier_16.vhd
6. Divider_16.vhd

RCA_16 must use the previously tested FA component.

Add_Sub_16 must reuse RCA_16.

Test carry propagation, signed overflow and boundary conditions.

## Stage 3 — Register Components

Implement and test:

1. Reg_16.vhd
2. Decoder_3_to_8.vhd
3. Reg_Bank.vhd

Reg_16 must use D_FF instances.

Reg_Bank must use the decoder and seven writable registers.

Verify R0 behaviour and simultaneous reads.

## Stage 4 — Multiplexers

Implement and test:

1. Mux_16_2_to_1.vhd
2. Mux_16_8_to_1.vhd
3. Immediate_MUX.vhd

Reuse the already tested lower-level MUX modules.

## Stage 5 — Sequential Control Components

Implement and test:

1. Program_Counter.vhd
2. PC_Control.vhd
3. Program_Rom.vhd
4. Instruction_Decoder.vhd

Verify normal PC progression, branch target calculation, jump behaviour, instruction field extraction and all opcode decodings.

## Stage 6 — ALU Integration

Implement and test:

1. Logic_Unit.vhd
2. ALU.vhd

Integrate the arithmetic and logical operations.

Test every ALU operation and every status flag.

## Stage 7 — Three-Stage Pipeline Components

Implement and test:

1. IF_ID_Register.vhd
2. ID_EX_Register.vhd
3. Forwarding_Unit.vhd
4. Hazard_Detection_Unit.vhd
5. Branch_Control.vhd
6. Write_Back.vhd
7. Status_Flags.vhd

Test the pipeline registers independently before integrating them into the processor.

Test forwarding, stalling, branch redirection and flushing.

## Stage 8 — Processor Integration

Implement:

1. Nano_Processor.vhd

Connect all previously verified modules.

Initially test independent instructions without hazards.

Then test:
- Register dependencies.
- Immediate instructions.
- Arithmetic and logical operations.
- Branches and jumps.
- Forwarding.
- Pipeline stalls.
- Pipeline flushing.
- Flag updates.

## Stage 9 — Display Components

Implement and test:

1. Binary_to_BCD.vhd
2. Seven_Segment_Decoder.vhd
3. Display_Controller.vhd

Test positive, negative, zero and out-of-range results.

## Stage 10 — FPGA Integration

Implement:

1. Nano_Processor_7_seg.vhd
2. Basys 3 XDC constraints.

Run elaboration, synthesis, implementation and timing analysis.

Generate the bitstream and test the complete processor on the FPGA.

---

# 12. Simulation and Testbench Organisation

Keep all simulation files separate from synthesizable source files.

Recommended structure:

Testbench/
│
├── Basic_Components/
│   ├── TB_HA.vhd
│   ├── TB_FA.vhd
│   ├── TB_D_FF.vhd
│   └── TB_Mux_2_to_1.vhd
│
├── Arithmetic/
│   ├── TB_RCA_4.vhd
│   ├── TB_RCA_16.vhd
│   ├── TB_Add_Sub_16.vhd
│   ├── TB_Multiplier_16.vhd
│   └── TB_Divider_16.vhd
│
├── Register_Bank/
│   ├── TB_Reg_16.vhd
│   ├── TB_Decoder_3_to_8.vhd
│   └── TB_Reg_Bank.vhd
│
├── Multiplexers/
│   ├── TB_Mux_16_2_to_1.vhd
│   ├── TB_Mux_16_8_to_1.vhd
│   └── TB_Immediate_MUX.vhd
│
├── Control/
│   ├── TB_Program_Counter.vhd
│   ├── TB_PC_Control.vhd
│   ├── TB_Program_Rom.vhd
│   └── TB_Instruction_Decoder.vhd
│
├── ALU/
│   ├── TB_Logic_Unit.vhd
│   └── TB_ALU.vhd
│
├── Pipeline/
│   ├── TB_IF_ID_Register.vhd
│   ├── TB_ID_EX_Register.vhd
│   ├── TB_Forwarding_Unit.vhd
│   ├── TB_Hazard_Detection_Unit.vhd
│   └── TB_Pipeline.vhd
│
├── Processor/
│   ├── TB_Nano_Processor.vhd
│   └── TB_Nano_Processor_7_seg.vhd
│
└── Display/
    ├── TB_Binary_to_BCD.vhd
    ├── TB_Seven_Segment_Decoder.vhd
    └── TB_Display_Controller.vhd

Each testbench must verify normal operation, boundary conditions and relevant invalid or exceptional cases.

---

# 13. Expected GitHub Project Structure

Organise the repository as follows:

16-bit-nanoprocessor-vhdl/
│
├── AGENTS.md
├── README.md
│
├── Source/
│   ├── Nano_Processor_7_seg.vhd
│   ├── Nano_Processor.vhd
│   │
│   ├── Basic_Components/
│   │   ├── HA.vhd
│   │   ├── FA.vhd
│   │   ├── D_FF.vhd
│   │   └── Mux_2_to_1.vhd
│   │
│   ├── Arithmetic/
│   │   ├── RCA_4.vhd
│   │   ├── RCA_16.vhd
│   │   ├── Add_Sub_16.vhd
│   │   ├── Arithmetic_Unit.vhd
│   │   ├── Multiplier_16.vhd
│   │   └── Divider_16.vhd
│   │
│   ├── Register_Bank/
│   │   ├── Reg_16.vhd
│   │   ├── Decoder_3_to_8.vhd
│   │   └── Reg_Bank.vhd
│   │
│   ├── Multiplexers/
│   │   ├── Mux_16_2_to_1.vhd
│   │   ├── Mux_16_8_to_1.vhd
│   │   └── Immediate_MUX.vhd
│   │
│   ├── Control/
│   │   ├── Program_Counter.vhd
│   │   ├── PC_Control.vhd
│   │   ├── Program_Rom.vhd
│   │   └── Instruction_Decoder.vhd
│   │
│   ├── ALU/
│   │   ├── Logic_Unit.vhd
│   │   └── ALU.vhd
│   │
│   ├── Pipeline/
│   │   ├── IF_ID_Register.vhd
│   │   ├── ID_EX_Register.vhd
│   │   ├── Forwarding_Unit.vhd
│   │   ├── Hazard_Detection_Unit.vhd
│   │   ├── Branch_Control.vhd
│   │   ├── Write_Back.vhd
│   │   └── Status_Flags.vhd
│   │
│   └── Display/
│       ├── Binary_to_BCD.vhd
│       ├── Seven_Segment_Decoder.vhd
│       └── Display_Controller.vhd
│
├── Testbench/
│   └── [Organised testbench files]
│
├── Constraints/
│   └── Basys3_Master.xdc
│
└── Documentation/
    ├── Architecture.md
    ├── Instruction_Set.md
    └── Pipeline_Design.md

Vivado-generated files must not be unnecessarily committed to GitHub. Track synthesizable VHDL, testbenches, constraints, documentation, project configuration and other essential source assets.

---

# 14. How Antigravity Must Work on This Project

The development process must be incremental.

When asked to implement a component:

1. Identify its dependencies.
2. Check whether those dependencies have already been implemented and verified.
3. Inspect the existing project structure.
4. Confirm the required interface and signal widths against this document.
5. Implement only the requested module and its directly required testbench.
6. Simulate the module.
7. Inspect compilation and simulation errors.
8. Fix errors before proceeding.
9. Explain the implementation and the test results.
10. Wait for approval before moving to the next major module.

Do not regenerate existing modules unnecessarily.

Do not replace structural implementations with behavioral descriptions merely to simplify code.

Do not change the instruction set or pipeline architecture without first explaining the reason and obtaining approval.

If an architectural conflict or missing design decision is discovered, stop and ask for clarification instead of inventing a solution.

Maintain a record of:
- Completed modules.
- Testbench results.
- Known bugs.
- Pending dependencies.
- Architectural decisions.
- Next recommended implementation step.

The first implementation task must be:

**HA.vhd → TB_HA.vhd**

After successfully verifying the Half Adder, proceed to the Full Adder, then the D Flip-Flop and the 2-to-1 MUX.

The objective is to construct the processor progressively from verified digital building blocks, preserving the hierarchical design philosophy of the original 4-bit nanoprocessor.