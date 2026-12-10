# Issue 2152: THE LIBRARY TEST BEHIND THE SEARCH FOR A DESIGN VARIABLE KEEPS A COPY OF THE PATH.
#
# `xschem hier_instances` (ASE-L's search for where a design variable is used walks its list)
# asks for every block whether the block's library is one the netlist leaves out
# (hier_instances_expands(), src/spice_netlist.c). The block's path was handed to the test as
# Tcl's own answer string, and the test (check_lib(), src/netlist.c) evaluates Tcl before it
# reads that string: by Tcl's rules the string may be gone by then. And it was: the test read
# whatever Tcl had answered last, which at each pattern is the pattern itself, so with any
# pattern in `xschem_libs` every block counted as left out and the search walked none (row
# B2, red on the unrepaired code; with no pattern nothing is compared, row B1, which held).
# Rows R1 and R2 read the source (comments stripped): the copy is taken before the test, and
# no library test of the C code is handed the answer of a call.
#
# Scratch cells only; nothing of the tree is saved. Registered in hcases (no display) AND
# dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_hier_instances_lib_test_keeps_path_2152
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
set tmp  [test_scratch libtest2152]

proc w_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
## C text without its comments (not a C tokeniser: a comment mark inside a string would fool it)
proc w_nocomment {text} {
    regsub -all {/\*.*?\*/} $text " " text
    set out {}
    foreach l [split $text "\n"] { regsub {//.*$} $l "" l ; lappend out $l }
    return [join $out "\n"]
}
## the text of a C function of a file: from the line that opens it to the first closing brace in column 0
proc w_func {text head} {
    set a [string first $head $text]
    if {$a < 0} { return {} }
    set b [string first "\n\}" $text $a]
    if {$b < 0} { return {} }
    return [string range $text $a $b]
}

# ---------------------------------------------------------------------------
# R: the source. The copy is taken before the test and freed after it; no library test of
# the C code is handed the answer of a call
# ---------------------------------------------------------------------------
set body [w_func [w_nocomment [w_slurp [file join $repo src spice_netlist.c]]] {static int hier_instances_expands(}]
set p_copy [string first {my_strdup2(_ALLOC_ID_, &abs_path, abs_sym_path(} $body]
set p_test [string first {check_lib(1, abs_path)} $body]
set p_free [expr {$p_test < 0 ? -1 : [string first {my_free(_ALLOC_ID_, &abs_path)} $body $p_test]}]
set between [expr {$p_copy >= 0 && $p_free > $p_copy ? [string range $body $p_copy $p_free] : {return}}]
check "V2152-R1 hier_instances_expands(): a copy of the block's path is taken before the library test, the test is given the copy, the copy is freed after it, and nothing returns between the copy and the free" \
    [list [expr {$body ne {}}] [expr {$p_copy >= 0 && $p_copy < $p_test}] [expr {$p_free > $p_test}] \
          [regexp {\mreturn\M} $between] [regexp {check_lib\([^;]*abs_sym_path\(} $body]] {1 1 1 0 0}

set sites 0 ; set bad {}
foreach f [lsort [glob -nocomplain -directory [file join $repo src] *.c]] {
    foreach l [split [w_nocomment [w_slurp $f]] "\n"] {
        set rest $l
        while {[regexp -indices {check_lib\(\s*[0-9]+\s*,} $rest m]} {
            incr sites
            set rest [string range $rest [expr {[lindex $m 1] + 1}] end]
            if {![regexp {^\s*[A-Za-z_][A-Za-z0-9_]*\s*\)} $rest]} { lappend bad "[file tail $f]: [string trim $rest]" }
        }
    }
}
check "V2152-R2 every library test in the C code is given a name that is kept (a variable), never the answer of a call that Tcl may let go of" \
    [list [expr {$sites > 0}] $bad] {1 {}}

# ---------------------------------------------------------------------------
# B: the list and the netlist agree about which blocks are written
# ---------------------------------------------------------------------------
proc w_put {lib cell view ext body} {
    global tmp
    set f [file join $tmp lib $lib $cell $view $cell.$ext]
    file mkdir [file dirname $f]
    set fp [open $f w] ; puts $fp $body ; close $fp
    return $f
}
set fp [open [file join $tmp library.defs] w]
puts $fp "DEFINE t [file join $tmp lib t]"
puts $fp "DEFINE u [file join $tmp lib u]"
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
catch {library_registry_reload}

set HDR "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {%s}\nV {}\nS {}\nE {}"
set BOX "L 4 -30 -20 30 -20 {}\nL 4 -30 20 30 20 {}\nL 4 -30 -20 -30 20 {}\nL 4 30 -20 30 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\nT {@symname} -25 -10 0 0 0.2 0.2 {}\nT {@name} -25 -35 0 0 0.2 0.2 {}"
set BODY "C {devices/iopin} -200 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -200 40 0 0 {name=p2 lab=B}\nC {devices/res} 0 0 0 0 {name=R1 value=1k m=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=B}"
foreach {lib cell} {t blk_in u blk_out} {
    w_put $lib $cell symbol sym "[format $HDR "type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 m=1\"\n"]\n$BOX"
    w_put $lib $cell schematic sch "[format $HDR {}]\n$BODY"
}
set top [w_put t top_lt schematic sch "[format $HDR {}]\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {t/blk_in} 300 200 0 0 {name=x1 m=1}\nC {devices/lab_pin} 260 200 0 0 {name=la1 lab=A}\nC {devices/lab_pin} 340 200 0 0 {name=lb1 lab=B}\nC {u/blk_out} 300 400 0 0 {name=x2 m=1}\nC {devices/lab_pin} 260 400 0 0 {name=la2 lab=A}\nC {devices/lab_pin} 340 400 0 0 {name=lb2 lab=B}"]
## the sheets `xschem hier_instances` walks, and the blocks a SPICE netlist defines
proc w_sheets {} { return [lsort [lmap e [pcall xschem hier_instances] {file tail [lindex $e 0]}]] }
proc w_defs {} {
    global tmp
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    pcall xschem set netlist_type spice
    pcall xschem set netlist_name lt.spice
    pcall xschem netlist
    set f [file join $::netlist_dir lt.spice]
    if {![file exists $f]} { return {NO NETLIST} }
    set r {}
    foreach l [split [w_slurp $f] \n] { if {[regexp -nocase {^\.subckt\s+(\S+)} $l -> n]} { lappend r $n } }
    return [lsort $r]
}
set libs0 [expr {[info exists ::xschem_libs] ? $::xschem_libs : {}}]
pcall xschem load $top
set ::xschem_libs {}
check "V2152-B1 held: no library is left out: the search walks the sheet and both blocks, and the netlist defines both" \
    [list [w_sheets] [w_defs]] {{blk_in.sch blk_out.sch top_lt.sch} {blk_in blk_out}}
## three patterns, the last one the library's: the test evaluates Tcl several times before it
## reads the path it was given
set ::xschem_libs [list {/zz_no_such_a/} {/zz_no_such_b/} "[file join $tmp lib u]/"]
check "V2152-B2 `xschem_libs` leaves the library of one block out of the netlist: the search walks the sheet of the OTHER block, which the netlist defines, and not the sheet of the block that is left out" \
    [list [w_sheets] [w_defs]] {{blk_in.sch top_lt.sch} blk_in}
set ::xschem_libs $libs0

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
