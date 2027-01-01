# Run from COAL-Final-Version directory.
if {![file isdirectory work]} {
    vlib work
}
vmap work work
foreach source_file [lsort [glob *.v]] {
    vlog $source_file
}
