# Issue 2150: A VERILOG NETLIST NAMES A GENERATOR SYMBOL WITH ITS TOKEN WORKED OUT.
#
# A generator symbol placed with an attribute in its argument (`vgen.tcl(@lab\)`, lab=VDD): the
# Verilog netlist named the instance's module `vgen_tcl_@lab\`, where SPICE, Spectre and VHDL
# write `vgen_tcl_VDD` (issue 2093). For a generator that makes a block the instance then named
# a module that the same netlist defines under another name (`module symbolgen_tcl_inv_1200`).
# print_verilog_element() (src/token.c) now works the name out with translate(), as the other
# three writers do.
#
# The rows read the netlist's file. Scratch sheets and scratch generators, and one sheet of the
# tree that is loaded and never saved. Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_verilog_generator_name_2150
source [file join [file dirname [info script]] scratch.tcl]

set no_recent_files 1
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }
proc ::bgerror {msg} { puts "BGERROR: $msg"; incr ::fail }

if {[catch {

set here [file dirname [file normalize [info script]]]
set repo [file dirname [file dirname $here]]
set tmp  [test_scratch vgenname2150]
set sdir [file join $tmp syms]
file mkdir $sdir
## the scratch generators' folder goes first on the search list (the devices are on it already)
set ::pathlist [linsert $::pathlist 0 $sdir]

proc vg_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
set nl_n 0
## one netlist of the sheet in the window; answers its text
proc vg_netlist {type} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist
    update idletasks
    set f [file join $::netlist_dir $name]
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [vg_slurp $f]
}
## the lines of a netlist that match `re`, trimmed
proc vg_lines {nl re} {
    set o {}
    foreach l [split $nl \n] { if {[regexp $re [string trim $l]]} { lappend o [string trim $l] } }
    return $o
}

## two generators: each prints a two-pin symbol; the second one's symbol asks for a prefix in
## Verilog (verilogprefix); and an ordinary symbol of the same shape
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=resistor\n%sformat=\\\"@name @pinlist @symname\\\"\ntemplate=\\\"name=R1 lab=x\\\"}\nV {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}"
foreach {g extra} {vgen {} vpre {verilogprefix=pre_\n}} {
    set fp [open [file join $sdir $g.tcl] w]
    puts $fp "#!/bin/sh\n# the next line restarts using tclsh \\\nexec tclsh \"\$0\" \"\$@\"\nputs \"[format $SYM $extra]\""
    close $fp
    catch {file attributes [file join $sdir $g.tcl] -permissions 0755}
}
set fp [open [file join $sdir vplain.sym] w]
puts $fp [string map [list "\\\"" "\""] [format $SYM {}]]
close $fp

set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
set x 0 ; set n 0
foreach {sym at} [list "vgen.tcl(@lab\\\\)" {name=R1 lab=VDD} "vgen.tcl(VSS)" {name=R2 lab=x} "vpre.tcl(@lab\\\\)" {name=R3 lab=VDD} vplain.sym {name=R4 lab=x}] {
    append t "\nC {$sym} $x 0 0 0 {$at}"
    append t "\nC {lab_pin.sym} $x -30 0 0 {name=la[incr n] lab=A}"
    append t "\nC {lab_pin.sym} $x 30 0 0 {name=lb$n lab=B}"
    incr x 200
}
set fp [open [file join $tmp vtop.sch] w] ; puts $fp $t ; close $fp

# ---------------------------------------------------------------------------
# VG1: the Verilog netlist names each instance's module with the generator's name worked
# out; VG2: no line of it holds a token or a backslash; VG3: SPICE and VHDL name the same
# ---------------------------------------------------------------------------
pcall xschem load [file join $tmp vtop.sch]
set vl [vg_netlist verilog]
check "VG1 Verilog: a generator symbol placed with an attribute in its argument is named with the argument worked out (vgen_tcl_VDD), also behind a verilogprefix; a typed argument and an ordinary symbol are named as before" \
    [vg_lines $vl {^(pre_|vgen|vpre|vplain)\S*$}] {vgen_tcl_VDD vgen_tcl_VSS pre_vpre_tcl_VDD vplain}
check "VG2 Verilog: no line of that netlist holds a token (@) or a backslash" \
    [list [regexp -all {@} $vl] [regexp -all {\\} $vl]] {0 0}
set sp [vg_netlist spice]
set vh [vg_netlist vhdl]
check "VG3 the SPICE line and the VHDL instance of the same sheet carry the same names as the Verilog netlist" \
    [list [vg_lines $sp {^R[1-4] }] [vg_lines $vh {^R[1-4] : }]] \
    [list {{R1 A B vgen_tcl_VDD} {R2 A B vgen_tcl_VSS} {R3 A B vpre_tcl_VDD} {R4 A B vplain}} \
          {{R1 : vgen_tcl_VDD} {R2 : vgen_tcl_VSS} {R3 : vpre_tcl_VDD} {R4 : vplain}}]

# ---------------------------------------------------------------------------
# VG4: a generator that makes a block (the tree's test_symbolgen: symbolgen.tcl(inv,@ROUT\)
# with ROUT=1200): the instance names the module that the same netlist defines
# ---------------------------------------------------------------------------
pcall xschem load [file join $repo xschem_library generators test_symbolgen.sch]
set vl [vg_netlist verilog]
check "VG4 Verilog, a generator that makes a block: each instance names the module the netlist defines (symbolgen_tcl_inv_1200, symbolgen_tcl_buf_1200), and no line holds the token" \
    [list [vg_lines $vl {^symbolgen_tcl_(inv|buf)_\S*$}] [vg_lines $vl {^module symbolgen_tcl_(inv|buf)_}] [regexp -all {@ROUT} $vl]] \
    [list {symbolgen_tcl_inv_1200 symbolgen_tcl_buf_1200} {{module symbolgen_tcl_inv_1200} {module symbolgen_tcl_buf_1200}} 0]

} err]} {
    puts "FATAL: $err\n$::errorInfo"
    incr fail
}
if {$fail} {
    puts "RESULT: $fail FAILED, $npass passed"
} else {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
}
flush stdout
exit [expr {$fail ? 1 : 0}]
