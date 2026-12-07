# For Task 1:
## Updated schematic

## Test bench for the control unit

iverilog -o control_sim.out control.v tb_control.v; vvp control_sim.out

