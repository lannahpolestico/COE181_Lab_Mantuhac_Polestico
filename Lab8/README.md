# For Task 1:
## Updated schematic

Schematic shown is similar to schematic in Lab 7 but with an added control unit (goal of this Lab)
<img width="1517" height="496" alt="image" src="https://github.com/user-attachments/assets/d48a4415-58a8-4c0f-9b3a-da95bc59ab04" />

# For Task 3:
## Test bench for the control unit

iverilog -o control_sim.out control.v tb_control.v; vvp control_sim.out
<img width="1280" height="474" alt="image" src="https://github.com/user-attachments/assets/4cbc8e89-ce06-41a5-8230-b61b32ebce9a" />
<img width="530" height="288" alt="image" src="https://github.com/user-attachments/assets/a845ab68-f658-4cc1-a5c9-690d4ab89130" />

# For Task 4: Simulation in ModelSim
## PC value verified (when reset = 1, PC = 32'h003FFFFC
<img width="587" height="377" alt="image" src="https://github.com/user-attachments/assets/be06cfd8-a2ce-482e-af4d-18bbf07ae64c" />

## To store a few values into registers 11, 12, and 13 in the processor
1. open Modelsim.exe
2. Run commands in the Transcript window
   - cd C:/mips_lab8
   - vlib work
   - vlog *.v
   - vsim work.testbench
  3. add all dut/processor components AND regs in the waveform window
  4. run command: *run 5us*
  5. press F key to collapse the waveform
  6. IF made edit to files
     - vlog processor.v
     - restart -f
     - run 5us 
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/f4f288b8-fc95-4c9c-8878-66e4384a8d1e" />
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/f252382d-06d1-42e4-8b06-c87fd0f13eb9" />
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/707f5b1b-db3f-4131-82c2-1a5e1be282ae" />

## NO BRANCH, Hello World
1. Recompile via commands
   - vlog processor.v
   - restart -f
   - run 5us (1us in Task 5)
2. Check Transcript window
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/7da40674-cb5f-48b6-a78d-d453a489a30c" />

# Synthesis and Compilation Report
<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/9d16d57f-5dea-4956-8275-c0988728d503" />

## Fmax

Gives minimum clock period of $$T_{\min} = \frac{1}{F_{\max}} = \frac{1}{67.76 \times 10^6 \text{ Hz}} \approx 14.758 \text{ ns}$$

<img width="1920" height="1020" alt="image" src="https://github.com/user-attachments/assets/fd53d320-bee8-4769-8387-99c71bb179b3" />



