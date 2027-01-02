# For Task 1:
## Updated schematic

Schematic shown is similar to schematic in Lab 7 but with an added control unit (goal of this Lab)
<img width="1517" height="496" alt="image" src="https://github.com/user-attachments/assets/d48a4415-58a8-4c0f-9b3a-da95bc59ab04" />

# For Task 3:
## Test bench for the control unit

To simulate:
- iverilog -o control_sim.out control.v tb_control.v; vvp control_sim.out
<img width="1280" height="474" alt="image" src="https://github.com/user-attachments/assets/4cbc8e89-ce06-41a5-8230-b61b32ebce9a" />
<img width="530" height="288" alt="image" src="https://github.com/user-attachments/assets/a845ab68-f658-4cc1-a5c9-690d4ab89130" />

**Test 1 - ADD (0x02324020):** 

*Verifies R-type addition (opcode = 000000, funct = 100000)*, confirming reg_dst = 1 (writes to rd), reg_write = 1, alu_src = 0 (uses second register operand), alu_func = 100000 (0x20), and all memory signals remain 0.

**Test 2 - SUB (0x02324022):** 

*Verifies R-type subtraction (opcode = 000000, funct = 100010)*, confirming alu_func switches to 100010 (0x22) while keeping reg_dst = 1, reg_write = 1, and alu_src = 0.

**Test 3 - AND (0x02324024):** 

*Verifies bitwise R-type AND (opcode = 000000, funct = 100100)*, confirming alu_func updates to 100100 (0x24) with standard R-type datapath routing (reg_dst = 1, reg_write = 1, alu_src = 0).

**Test 4 - OR (0x02324025):** 

*Verifies bitwise R-type OR (opcode = 000000, funct = 100101)*, confirming alu_func updates to 100101 (0x25) while maintaining R-type register destination and write-enable settings.

**Test 5 - XOR (0x02324026):** 

*Verifies bitwise R-type XOR (opcode = 000000, funct = 100110)*, confirming alu_func updates to 100110 (0x26) with reg_dst = 1, reg_write = 1, and alu_src = 0.

**Test 6 - NOR (0x02324027):** 

*Verifies bitwise R-type NOR (opcode = 000000, funct = 100111)*, confirming alu_func updates to 100111 (0x27) with reg_dst = 1, reg_write = 1, and alu_src = 0.

**Test 7 - ADDI (0x200A4000):** 

*Verifies immediate addition (opcode = 001000)*, confirming reg_dst drops to 0 (writes to rt), alu_src rises to 1 (selects sign-extended immediate), alu_func = 100000 (0x20), and reg_write = 1 saves the result.

**Test 8 - LW (0x8E280004):** 

*Verifies load word (opcode = 100011)*, confirming alu_src = 1 and alu_func = 100000 compute the memory address, mem_read = 1 enables data memory reading, and mem_to_reg = 1 routes the loaded word into rt (reg_dst = 0, reg_write = 1).

**Test 9 - SW (0xAE280004):** 

*Verifies store word (opcode = 101011)*, confirming alu_src = 1 and alu_func = 100000 compute the target memory address, mem_write = 1 enables writing to data memory, and reg_write = 0 prevents modifying any register.

**Test 10 - DEFAULT / Invalid Opcode (0xFC000000):** 

*Verifies safe fallback behavior* on an unsupported opcode (111111) using strict === checks, confirming all write and memory enables (reg_write, mem_read, mem_write) stay at 0 with no x (unknown) outputs

# For Task 4: Simulation in ModelSim
## PC value verified (when reset = 1, PC = 32'h003FFFFC
<img width="587" height="377" alt="image" src="https://github.com/user-attachments/assets/be06cfd8-a2ce-482e-af4d-18bbf07ae64c" />

**Why 0x003FFFFC Instead of 0x00400000?**
- Because the instruction memory (inst_rom) is synchronous and wired to pc_next (pc_current + 4) rather than pc_current, resetting pc_current directly to 0x00400000 would cause pc_next to equal 0x00400004—skipping the very first instruction of the program.
- At reset = 1 (yellow cursor at 87292 ps), pc_current is 003ffffc and pc_next is 00400000, confirming that as soon as reset drops to 0, the CPU begins executing cleanly from the exact start of instruction memory (0x00400000).

In short, it verifies the reset initialization requirement for Task 4 so your lab7-test and nbhelloworld programs execute from instruction 0 without skipping the first line.

## To store a few values into registers 11, 12, and 13 in the processor
### edit processor, inst_mem, data_mem:
- lab7-test.inst_rom.memh *(for processor and inst_mem)*
- lab7-test.data_ram0.memh *(for data_mem)*
- lab7-test.data_ram1.memh
- lab7-test.data_ram2.memh
- lab7-test.data_ram3.memh
- lab7-test.dis
- lab7-test.spim.s

### To simulate
1. open Modelsim.exe
2. Run commands in the Transcript window
   - cd C:/mips_lab8
   - vlib work
   - vlog *.v
   - vsim work.testbench
  3. add all dut/processor components/wires AND regs in the waveform window (clock, reset, serial_out, and serial_wren, all internal processor signals, regs signals). Set all to decimal
  4. run command: *run 5us*
  5. press F key to collapse the waveform
  6. IF made edit to files
     - vlog processor.v
     - restart -f
     - run 5us 
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/707f5b1b-db3f-4131-82c2-1a5e1be282ae" />

**In Task 4 (lab7-test)**, the hexadecimal values left in registers $11, $12, and $13 at the end of the 5 µs simulation act as a self-checking signature proving that your entire single-cycle MIPS processor executed the test program without errors. Specifically, 
- $11 holds 0x1ab00003 ("lab 3"), serving as a status marker that confirms the program started, progressed through its instruction sequence, and reached the end properly; 
- $12 holds 0x0dec0ded ("decoded"), verifying that your Control Unit (control.v) and instruction slicing decoded every opcode and funct field accurately; and
- $13 holds 0xc0de0ace ("code ace"), confirming that your datapath (alu, sign_extender, register_file, data_memory, and write-back muxes) computed and saved the right results.

Because lab7-test constructs these three words using a sequence of ADD, ADDI, SUB, AND, OR, NOR, XOR, LW, and SW instructions, seeing all three exact values simultaneously proves that instruction fetch (pc.v resetting to 0x003FFFFC so pc_next fetches 0x00400000 on the first cycle), decode and control (all 7 control signals driven cleanly with no x states or latches), execute and memory operations, and write-back routing (mem_to_reg and reg_dst muxes latching on the rising clock edge) all worked together seamlessly. Any single bug in the hardware or wiring would have corrupted the calculations and prevented 0x0dec0ded and 0xc0de0ace from appearing.

## NO BRANCH, Hello World (for Task 5 as well)
### edit processor, inst_mem, data_mem:
- nbhelloworld.inst_rom.memh
- nbhelloworld.data_ram0.memh
- nbhelloworld.data_ram1.memh
- nbhelloworld.data_ram2.memh
- nbhelloworld.data_ram3.memh
- nbhelloworld.dis
- nbhelloworld.spim.s

### To simulate
1. Recompile via commands
   - vlog processor.v
   - restart -f
   - run 5us (1us in Task 5)
2. Check Transcript window

### run 5us
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/5eb4e963-46a0-4ac4-9986-d618a68effea" />

### run 1us
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/1f9706b2-9725-4180-b9db-f33bd5fe439a" />

**Conceptually:** Both run the exact same program with the exact same result. The 1us run stops right after the CPU finishes printing "Hello World", while the 5us run just keeps the simulation running after the program has already ended—like leaving a stopwatch running after a runner crosses the finish line.

**Technically:** nbhelloworld finishes executing all 11 serial writes between 370 ns and 770 ns, and runs out of instructions around 800 ns. Running for 1us (1,000 ns) cleanly captures the entire active execution window. Running for 5us (5,000 ns) lets the clock tick for an extra 4us, causing pc_current to keep incrementing past the end of the program while fetching undefined (xxxxxxxx) instructions with serial_wren_out stuck at 0.

# Synthesis and Compilation Report
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/9d16d57f-5dea-4956-8275-c0988728d503" />

## Fmax

Gives minimum clock period of $$T_{\min} = \frac{1}{F_{\max}} = \frac{1}{67.76 \times 10^6 \text{ Hz}} \approx 14.758 \text{ ns}$$

<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/fd53d320-bee8-4769-8387-99c71bb179b3" />



