***For Question 1: Verification of Register File behavior***
<img width="1917" height="460" alt="image" src="https://github.com/user-attachments/assets/5a35955a-c68e-4ac1-b16e-89e477001a4e" />

<img width="950" height="338" alt="image" src="https://github.com/user-attachments/assets/692dbaa8-4733-43d0-912b-7a7b41cc06af" />

**What the testbench verified:**

***Instant and Independent Dual Reads (Tests 1, 2, 7, 10)***

**Tests 1 and 2** confirm that you can store values and read $1 and $2 at the same time. **Test 7** changes read_address1 and read_address2 and checks the outputs after #1 with no clock edge at all, proving reads are purely combinational (asynchronous). **Test 10** points both read ports at $3 simultaneously (simulating add $t0, $s1, $s1) to prove the two read ports do not interfere with each other

***Rising-Edge-Only Writes & Setup Time (Tests 5, 8)***

**Test 5a** checks $1 before posedge clk (verifying it still holds the old 11111111), while **Test 5b** checks after posedge clk (verifying it updates to CAFEBABE). **Test 8a** checks right after negedge clk (the falling edge) to prove falling edges are ignored, and **Test 8b** confirms the write happens on the next rising edge.

***Write Enable Control Gating (Test 3)***

**Test 3** puts junk data (BAD00000) on write_data aimed at $1 with write_enable = 0 and ticks the clock, proving $1 stays protected at 11111111.

***Register $0 Immutability & Full 5-Bit Addressing (Tests 4, 6, 9)***

**Test 4** tries to overwrite $0 with FFFFFFFF while write_enable = 1, and **Test 9** inspects both read_data2 and the internal storage array (uut.regs[0]) to prove $0 is never modified. **Test 6** writes to $31 (5'b11111) to confirm the highest 5-bit address decodes properly. 

***For Question 2: Analysis and Synthesis***
The analysis and synthesis in Quartus was successful. 

<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/22305001-0355-4db4-8d64-814725c10ffd" />

***For Question 3: Schematic***
<img width="1390" height="522" alt="image" src="https://github.com/user-attachments/assets/d7687c33-ff87-48a6-9d04-1b8e5863ff5c" />






