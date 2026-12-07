# ***For Question 1: Verification of Register File behavior***
<img width="1917" height="460" alt="image" src="https://github.com/user-attachments/assets/5a35955a-c68e-4ac1-b16e-89e477001a4e" />

<img width="950" height="338" alt="image" src="https://github.com/user-attachments/assets/692dbaa8-4733-43d0-912b-7a7b41cc06af" />

## **What the testbench verified:**

**10–20 ns & 20–30 ns (Tests 1 & 2)**: Shows write_enable = 1 writing 11111111 into $1 and 22222222 into $2 strictly on the rising clock edges, while read_data1 and read_data2 output both values simultaneously.

**30–40 ns (Test 3)**: write_data holds BAD00000 for $1, but because write_enable = 0, read_data1 remains 11111111 across the rising clock edge.

**40–50 ns (Test 4)**: Attempts to write FFFFFFFF to write_address = 00 ($0) with write_enable = 1; read_data1 stays 00000000, proving $0 is hardwired to zero.

**50–100 ns (Tests 5–10)**: Proves CAFEBABE updates only after the rising edge (50–60 ns), $31 (1F) stores DEADBEEF (60–70 ns), changing read_address updates outputs immediately without waiting for clk (70–80 ns), and falling clock edges are ignored (80–90 ns).

### 4 CORE principiles:
#### ***Instant and Independent Dual Reads (Tests 1, 2, 7, 10)***

**Tests 1 and 2** confirm that you can store values and read $1 and $2 at the same time. **Test 7** changes read_address1 and read_address2 and checks the outputs after #1 with no clock edge at all, proving reads are purely combinational (asynchronous). **Test 10** points both read ports at $3 simultaneously (simulating add $t0, $s1, $s1) to prove the two read ports do not interfere with each other

#### ***Rising-Edge-Only Writes & Setup Time (Tests 5, 8)***

**Test 5a** checks $1 before posedge clk (verifying it still holds the old 11111111), while **Test 5b** checks after posedge clk (verifying it updates to CAFEBABE). **Test 8a** checks right after negedge clk (the falling edge) to prove falling edges are ignored, and **Test 8b** confirms the write happens on the next rising edge.

#### ***Write Enable Control Gating (Test 3)***

**Test 3** puts junk data (BAD00000) on write_data aimed at $1 with write_enable = 0 and ticks the clock, proving $1 stays protected at 11111111.

#### ***Register $0 Immutability & Full 5-Bit Addressing (Tests 4, 6, 9)***

**Test 4** tries to overwrite $0 with FFFFFFFF while write_enable = 1, and **Test 9** inspects both read_data2 and the internal storage array (uut.regs[0]) to prove $0 is never modified. **Test 6** writes to $31 (5'b11111) to confirm the highest 5-bit address decodes properly. 

# ***For Question 2: Analysis and Synthesis***

## Component test benches for adder, mux2, pc, and sign-extender

#### Commands used:

iverilog -o pc_sim.out pc.v tb_pc.v; vvp pc_sim.out

iverilog -o mux2_sim.out mux2.v tb_mux2.v; vvp mux2_sim.out

iverilog -o sext_sim.out sign_extender.v tb_sign_extender.v; vvp sext_sim.out

iverilog -o adder_sim.out adder.v tb_adder.v; vvp adder_sim.out

### PC testbench
<img width="1597" height="460" alt="image" src="https://github.com/user-attachments/assets/21b9f654-0a7a-4160-b539-4d96cb0384f8" />
<img width="868" height="142" alt="image" src="https://github.com/user-attachments/assets/225103f1-5728-4764-80b8-5f3812fc3e79" />

At 0–10 ns, rst = 1 forces pc_out to 00400000. Once rst drops to 0, pc_out steps cleanly to 00400004 at 15 ns and 00400008 at 25 ns on the rising clock edges, then snaps back to 00400000 at 35 ns when rst goes high again.

### Adder testbench
<img width="1377" height="305" alt="image" src="https://github.com/user-attachments/assets/5d333c72-dbed-4d9a-b1df-d123c7188ce0" />
<img width="953" height="127" alt="image" src="https://github.com/user-attachments/assets/2e264dd0-ed37-446d-aafe-4841e530f0f5" />

Demonstrates pure combinational addition—computing 00400000 + 4 = 00400004, a forward branch (00400004 + 10 = 00400014), and a backward branch using two's complement (00400010 + FFFFFFFC = 0040000C) with zero clock delay.

### Mux2 testbench
<img width="1252" height="262" alt="image" src="https://github.com/user-attachments/assets/1b4a1574-158b-4272-a991-2d387a64328c" />
<img width="922" height="137" alt="image" src="https://github.com/user-attachments/assets/0d24741e-c458-45c0-99c7-becd578589d3" />

Verifies parameterization across two widths simultaneously—the 32-bit instance switches between AAAAAAAA (sel=0) and 55555555 (sel=1), while the 5-bit instance switches between 08 and 10.

### Sign-extender testbench
<img width="1171" height="218" alt="image" src="https://github.com/user-attachments/assets/2ec37874-cbe6-4ba4-ae66-22c9017b66ac" />
<img width="1030" height="142" alt="image" src="https://github.com/user-attachments/assets/340350e7-4caa-47e1-9a62-de3bb929a33f" />

Shows positive 16-bit inputs (0004, 7FFF) padded with leading zeros (00000004, 00007FFF), and negative inputs (FFFC, 8000, where MSB = 1) padded with leading Fs (FFFFFFFC, FFFF8000) to preserve their signed values.

## The analysis and synthesis in Quartus was successful. 
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/22305001-0355-4db4-8d64-814725c10ffd" />

# ***For Question 3: Schematic***
<img width="1508" height="651" alt="image" src="https://github.com/user-attachments/assets/db10fc97-0dd7-4e99-9155-fac8d6d0104b" />

# Architect's Corner

1. How is the clock cycle length determined?

Because every instruction must finish in one fixed clock cycle ($\text{CPI} = 1$), the clock period is determined by the critical path (longest propagation delay) of the slowest instruction, lw (Load Word). The clock cycle must be at least long enough for a signal to travel sequentially through all five functional units in series: Instruction Memory --> Register File (read) --> ALU --> Data Memory --> Register File (write setup).

2. What is the major performance inefficiency?
   
Because all instructions share the same fixed clock period, fast instructions are forced to wait for the worst-case delay of the slowest instruction. For example, addu skips Data Memory and finishes much earlier, yet the CPU remains idle until the full lw-length cycle ends—violating the principle of making the common case fast and severely limiting the maximum clock frequency (Clock Rate} = 1/Clock Cycle Time). 





