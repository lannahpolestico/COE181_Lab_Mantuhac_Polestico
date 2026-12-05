**For Question 1: Verification of Register File behavior**
<img width="1917" height="460" alt="image" src="https://github.com/user-attachments/assets/5a35955a-c68e-4ac1-b16e-89e477001a4e" />

<img width="950" height="338" alt="image" src="https://github.com/user-attachments/assets/692dbaa8-4733-43d0-912b-7a7b41cc06af" />

#What the testbench verified:#
Instant and Independent Dual Reads
***Tests 1 and 2*** confirm that you can store values and read $1 and $2 at the same time.
***Test 7*** changes read_address1 and read_address2 and checks the outputs after #1 with no clock edge at all—proving reads are purely combinational (asynchronous). 
***Test 10*** points both read ports at $3 simultaneously (simulating add $t0, $s1, $s1) to prove the two read ports do not interfere with each other

