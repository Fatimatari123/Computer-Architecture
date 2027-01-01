# Run this after: do scripts/compile.do
foreach tb {tb_Processor_SC tb_Forwarding_Integration tb_BranchPrediction_Integration tb_ControlFlow_Integration} {
    puts "===== RUNNING $tb ====="
    vsim -voptargs=+acc work.$tb
    run -all
    quit -sim
}
puts "===== FINISHED: inspect PASS/FAIL lines above ====="
