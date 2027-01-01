# Run after compiling, from the COAL-Final-Version directory.
vsim -voptargs=+acc work.tb_Forwarding_Integration
add wave -radix hexadecimal sim:/tb_Forwarding_Integration/uut/PC
add wave -radix hexadecimal sim:/tb_Forwarding_Integration/uut/IFID_Inst
add wave -radix hexadecimal sim:/tb_Forwarding_Integration/uut/IDEX_Inst
add wave -radix hexadecimal sim:/tb_Forwarding_Integration/uut/EXMEM_Inst
add wave -radix hexadecimal sim:/tb_Forwarding_Integration/uut/MEMWB_Inst
add wave sim:/tb_Forwarding_Integration/uut/ForwardA
add wave sim:/tb_Forwarding_Integration/uut/ForwardB
add wave sim:/tb_Forwarding_Integration/uut/Stall
run -all
wave zoom full
