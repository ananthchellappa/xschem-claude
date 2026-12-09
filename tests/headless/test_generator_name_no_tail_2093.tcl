# Issue 2093: THE NAME OF A GENERATOR SYMBOL IN A NETLIST CARRIES NOTHING OF ANOTHER STRING.
#
# A generator symbol whose argument is an attribute (`gen.tcl(@lab\)`): in a netlist its name
# was followed by the tail of the sheet's path (`gen_tcl(VDD)<tail of the path>`), as much of
# it as the path's length left, so two copies of one tree gave two netlists. The cause:
# translate() read its text from the one static buffer of get_trailing_path() (the answer of
# get_sym_name()), and its own token branches overwrote that buffer with the sheet's path
# while the text was still being read. translate() now reads from a copy.
#
# The rows read the netlist's file. Scratch sheets and a scratch generator only; nothing of
# the tree is saved. Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_generator_name_no_tail_2093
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
set tmp  [test_scratch gentail2093]

proc gn_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
## one netlist of the sheet in the window, into the folder `sub`; answers its text
proc gn_netlist {sub {type spice}} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl $sub]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist
    update idletasks
    set f [file join $::netlist_dir $name]
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [gn_slurp $f]
}
set nl_n 0
## the lines of a netlist that hold `word`, trimmed
proc gn_lines {nl word} {
    set o {}
    foreach l [split $nl \n] { if {[string first $word $l] >= 0} { lappend o [string trim $l] } }
    return $o
}
## a netlist without the lines that name the sheet's own folder (the path comments)
proc gn_body {nl dir} {
    set o {}
    foreach l [split $nl \n] { if {[string first $dir $l] < 0} { lappend o $l } }
    return [join $o \n]
}

## the generator: a script that prints a symbol with two pins whose line names the symbol
set gdir [file join $tmp genlib]
file mkdir $gdir
set fp [open [file join $gdir gen.tcl] w]
puts $fp "#!/bin/sh\n# the next line restarts using tclsh \\\nexec tclsh \"\$0\" \"\$@\"\nputs \"v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=resistor\nformat=\\\"@name @pinlist @symname\\\"\nspectre_format=\\\"@name ( @pinlist ) @symname\\\"\ntemplate=\\\"name=R1 lab=x\\\"}\nV {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}\""
close $fp
catch {file attributes [file join $gdir gen.tcl] -permissions 0755}
## the generator's folder goes first on the search list (the devices are on it already)
set ::pathlist [linsert $::pathlist 0 $gdir]

## the same sheet in two folders whose paths have different lengths, neither on the library
## path: a generator named with an attribute, one named with a typed argument, a generator
## that is not there (the placeholder's line names it), an ordinary device
set SHEET "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nC {gen.tcl(@lab\\\\)} 0 0 0 0 {name=R1 lab=VDD}\nC {gen.tcl(VSS)} 300 0 0 0 {name=R2 lab=x}\nC {nosuch.tcl(@lab\\\\)} 600 0 0 0 {name=p1 lab=VDD}\nC {res.sym} 900 0 0 0 {name=R4 value=1k m=1}"
set dir_a [file join $tmp a]
set dir_b [file join $tmp a_folder_with_a_much_longer_name_than_the_other_one]
foreach d [list $dir_a $dir_b] {
    file mkdir $d
    set fp [open [file join $d gtop.sch] w] ; puts $fp $SHEET ; close $fp
}

# ---------------------------------------------------------------------------
# GN1: SPICE: the name of a generator whose argument is an attribute is the generator's
# name alone; GN2: a generator that is not there: the placeholder's line names it alone
# ---------------------------------------------------------------------------
pcall xschem load [file join $dir_a gtop.sch]
set nl_a [gn_netlist a]
check "GN1 the SPICE line of a generator symbol whose argument is an attribute ends with the generator's name worked out, and nothing after it; a generator with a typed argument and an ordinary device are as they were" \
    [list [regexp -all -line {^R1 \S+ \S+ gen_tcl_VDD\s*$} $nl_a] [regexp -all -line {^R2 \S+ \S+ gen_tcl_VSS\s*$} $nl_a] [regexp -all -line {^R4 \S+ \S+ 1k} $nl_a]] \
    {1 1 1}
check "GN2 a generator symbol that is not there: the placeholder's line names the generator worked out, and nothing of the sheet's path" \
    [gn_lines $nl_a {IS MISSING}] [list {*  p1 -  nosuch_tcl_VDD  IS MISSING !!!!}]

# ---------------------------------------------------------------------------
# GN3: the same sheet in a folder whose path has another length gives the same netlist, but
# for the lines that name the folder
# ---------------------------------------------------------------------------
pcall xschem load [file join $dir_b gtop.sch]
set nl_b [gn_netlist b]
check "GN3 the same sheet in a folder whose path has another length: the two SPICE netlists are the same but for the lines that name the folder, and no line of either holds a piece of its folder's name after a symbol's name" \
    [list [expr {[gn_body $nl_a $dir_a] eq [gn_body $nl_b $dir_b]}] [regexp -all -line {\)\S*(folder|gentail)} $nl_a] [regexp -all -line {\)\S*(folder|gentail)} $nl_b]] \
    {1 0 0}

# ---------------------------------------------------------------------------
# GN4: the other formats that name the symbol through the same reading: Spectre and VHDL
# ---------------------------------------------------------------------------
set sp [gn_netlist b spectre]
set vh [gn_netlist b vhdl]
check "GN4 the Spectre line and the VHDL instance of that generator symbol name it worked out, with nothing after it" \
    [list [regexp -all -line {^R1 \( \S+ \S+ \) gen_tcl_VDD\s*$} $sp] [regexp -all -line {^R1 : gen_tcl_VDD\s*$} $vh] [regexp -all {\)\S*(folder|gentail)} $sp$vh]] \
    {1 1 0}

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
