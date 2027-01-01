# Run after compiling, from the COAL-Final-Version directory.
vsim -voptargs=+acc work.tb_BranchPrediction_Integration
add wave -radix hexadecimal sim:/tb_BranchPrediction_Integration/uut/PC
add wave -radix hexadecimal sim:/tb_BranchPrediction_Integration/uut/PredNext
add wave -radix hexadecimal sim:/tb_BranchPrediction_Integration/uut/ActualNext
add wave sim:/tb_BranchPrediction_Integration/uut/Taken
add wave sim:/tb_BranchPrediction_Integration/uut/Redirect
add wave sim:/tb_BranchPrediction_Integration/uut/Stall
run -all
wave zoom full
