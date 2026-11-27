# Bangun project Vivado SPARTAN-7 (xc7s25csga225-1) dari isi folder SPARTAN-7
# Tanpa IP / block design AMD: semua modul dari rtl/, file dimuat lewat load_file.tcl
#   rtl/*.v *.sv *.vh *.mem          -> sources_1 (top = control)
#   xdc/*.xdc                        -> constrs_1
#   tb/*.v *.sv, tb/mem-files, tb/txt-files -> sim_1 (top = tb_seq_addr_generator)
#
# Batch:
#   vivado -mode batch -source create-project.tcl [-tclargs /path/folder/project]
# GUI: Tools -> Run Tcl Script -> SPARTAN-7/tcl/create-project.tcl
# Default folder project: SPARTAN-7/build (dibuat ulang dengan -force, isi lama terhapus)
# Script ini hanya membuat project, tidak menjalankan sintesis/implementasi.

set s7_root   [file normalize [file join [file dirname [info script]] ..]]
set proj_name lsi_spartan7
set proj_dir  [file join $s7_root build]
if {[llength $::argv] > 0} {
    set proj_dir [file normalize [lindex $::argv 0]]
}

set part      xc7s25csga225-1
set top       control
set sim_top   tb_seq_addr_generator

# ---------------- project ----------------
create_project $proj_name $proj_dir -part $part -force
set_property target_language Verilog [current_project]
set_property simulator_language Verilog [current_project]
set_property default_lib xil_defaultlib [current_project]

# ---------------- file (rtl, xdc, tb) ----------------
source [file join $s7_root tcl load_file.tcl]

# ---------------- top ----------------
set_property top $top [get_filesets sources_1]
set_property top_lib xil_defaultlib [get_filesets sources_1]
set_property top $sim_top [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# ---------------- cek: tidak ada IP / block design ----------------
set ip_files [get_files -quiet -filter {FILE_TYPE == IP || FILE_TYPE == {Block Designs}}]
if {[llength $ip_files] > 0} {
    puts "CREATE: PERINGATAN project berisi IP / block design: $ip_files"
}

puts "CREATE: project $proj_name di $proj_dir, part = $part, top = $top, sim top = $sim_top"
