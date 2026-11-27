# Load semua file SPARTAN-7 ke project Vivado yang sedang terbuka (atau buka .xpr dari argumen)
#   sources_1 : rtl/*.v *.sv *.vh, rtl/*.mem
#   constrs_1 : xdc/*.xdc
#   sim_1     : tb/*.v *.sv, tb/mem-files/*.mem, tb/txt-files/*.txt
# Aman dijalankan berulang: file yang sudah ada dilewati, tidak ada yang dihapus.
#
# GUI (project terbuka): source /path/ke/SPARTAN-7/tcl/load_file.tcl
# Batch:                 vivado -mode batch -source load_file.tcl -tclargs /path/ke/project.xpr

set s7_root [file normalize [file join [file dirname [info script]] ..]]

set s7_opened 0
if {[catch {current_project}]} {
    if {[llength $::argv] == 0} { error "LOAD: tidak ada project terbuka, beri path .xpr lewat -tclargs" }
    open_project [file normalize [lindex $::argv 0]]
    set s7_opened 1
}

proc s7_add {fileset dir pats} {
    set have [dict create]
    foreach f [get_files -quiet -of_objects [get_filesets $fileset]] { dict set have [file normalize $f] 1 }
    set new {}
    foreach p $pats {
        foreach f [lsort [glob -nocomplain -directory $dir $p]] {
            set n [file normalize $f]
            if {![dict exists $have $n]} { lappend new $n }
        }
    }
    if {[llength $new] > 0} {
        add_files -norecurse -fileset [get_filesets $fileset] $new
        foreach f $new { puts "LOAD: $fileset + [file tail $f]" }
    }
    return [llength $new]
}

s7_add sources_1 [file join $s7_root rtl]            {*.v *.sv *.vh *.mem}
s7_add constrs_1 [file join $s7_root xdc]            {*.xdc}
s7_add sim_1     [file join $s7_root tb]             {*.v *.sv}
s7_add sim_1     [file join $s7_root tb mem-files]   {*.mem}
s7_add sim_1     [file join $s7_root tb txt-files]   {*.txt}

foreach f [get_files -quiet *.vh] {
    set_property file_type {Verilog Header} $f
    set_property is_global_include 0 $f
}

foreach f [get_files -quiet -of_objects [get_filesets {sources_1 constrs_1 sim_1}]] {
    if {![file exists $f]} { puts "LOAD: PERINGATAN file hilang dari disk: $f" }
}

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "LOAD: sources_1 = [llength [get_files -quiet -of_objects [get_filesets sources_1]]],\
 constrs_1 = [llength [get_files -quiet -of_objects [get_filesets constrs_1]]],\
 sim_1 = [llength [get_files -quiet -of_objects [get_filesets sim_1]]]"

if {$s7_opened} { close_project }
