# way_down_fixture_1956.tcl -- the fixture and the helpers shared by the three suites of
# issues 1956, 1957 and 1958 (test_in_hand_not_written_at_the_way_down_1956.tcl,
# test_ase_way_home_is_asked_1957.tcl, test_autosave_written_beside_and_renamed_1958.tcl).
# Sourced after scratch.tcl, with `suite_name` set by the caller. Not a suite of its own.
#
# In the scratch folder: tb (V1, RD, R1, x1 of blk) and blk (R1). Every file writable.

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch $suite_name]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch tb.sch] "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
N 200 -100 200 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {devices/lab_pin} 200 -100 0 0 {name=l3 lab=IN}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE mlib [file join $scratch mlib]"   ;# the session bench of the suite of issue 1957
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set TB  [file join $scratch tb.sch]
set TBB [file join $scratch tb~.sch]
set TB0 [rbin $TB]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
# what stands beside the cells: autosave files and anything hidden (the part files of issue 1958)
proc beside {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~* .tb* .blk*]] }
# how often a pattern stands in the autosave file of tb, read from disk
proc infile {pat} {
    if {![file exists $::TBB] || [file isdirectory $::TBB]} { return nofile }
    return [regexp -all -line -- $pat [rbin $::TBB]]
}
# the bench again as it is saved, nothing in hand, nothing beside it
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach p [beside] {
        catch {file attributes [file join $::scratch $p] -permissions 0755}
        file delete -force [file join $::scratch $p]
    }
    xschem clear force
    set ::autosave_backup 1
    set ::descend_readonly 0
    xschem load $::TB
    xschem unselect_all
}
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; set r [xschem descend] ; xschem unselect_all ; return $r }
proc finish {} {
    global fail npass
    fresh
    check "E1 nothing of the suite is left beside the fixture" [beside] {}
    check "E2 the saved bench is as the fixture wrote it" [expr {[rbin $::TB] eq $::TB0}] 1
    if {$fail == 0} {
        puts "OVERALL: ok ($npass checks)"
        puts "RESULT: ALL PASS ($npass checks)"
    } else {
        puts "RESULT: $fail FAILED ($npass passed)"
    }
    flush stdout
    exit [expr {$fail == 0 ? 0 : 1}]
}
