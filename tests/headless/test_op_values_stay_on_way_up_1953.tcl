# test_op_values_stay_on_way_up_1953.tcl -- issue 1953: the OP values stay switched on
# at the way back up to a top sheet with unsaved edits (doc/claude/issues/1953-*.md).
#
# What the user saw, on a bench with the autosave on: Results > Annotate > `Operating
# Point info` ticked (or the key 6), one device deleted and not saved, Ctrl-x into a
# block, Ctrl-e: the values were gone and the entry was unticked, at every way back up.
# The cause: go_back() reads a sheet with unsaved edits from its autosave file through
# load_backup_as(), which loads it under the autosave file's own name and gives the
# sheet its name back afterwards; annot_show_check_root() ran in between, took the top
# sheet's own autosave file for another design and cleared the switch. The check now
# knows the autosave file of the sheet the switch was set for.
#
# What each band holds:
#   F   the fixture: three levels (tb > blk > sub), the autosave on; the switch set
#       through `xschem set annot_show`, which is what the menu entry and the key do.
#   U   the user's way back up to the edited top sheet: the switch reads what it read
#       before, in the editor and in the Tcl variable the menus show; the edit is still
#       on the sheet; the autosave file on the disk is byte for byte the file before.
#   K   `xschem load_backup`, the step ASE-L and the walks use to read a sheet back.
#   O   another design opened in the window still switches the values off; so does the
#       autosave file of ANOTHER design, and so does the autosave file of the sheet
#       itself opened by hand (one state, as before the issue: switch off, nothing drawn).
#   G   guards: no edit; an edited block one level down; a switch set in the settings
#       file (never noted against a sheet); the switch off stays off.
#   S   the walks that go down into the blocks and back on an edited bench.
#   W   a second window (display arm).
#
# The rows of F, U, K and O read WHAT THE SHEET DRAWS (the value of the fixture's run
# under V1, looked for in an SVG print of the sheet), the switch, and the Tcl variable
# the editor's menus show. ASE-L's own tick is read in the look of the receipt.
#
# WHICH ROWS CARRY THE REPAIR. Red with the change of annot_show_check_root() absent:
# U1, U2, U2a, U3, U5, K1 and W1. Every other row is a fixture leg or a guard: green
# before and after, it holds what the repair must not change (U0a: what the sheet shows
# after an edit and before any trip; O3, O3a: the autosave file opened by hand).

source [file join [file dirname [info script]] scratch.tcl]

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
set scratch [test_scratch op_values_stay_on_way_up_1953]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fx_sym {file} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
file mkdir [file join $scratch lib2]
fx_sym blk.sym
fx_sym lib2/sub.sym
wfile [file join $scratch lib2 sub.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=4k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}"
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 130 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 560 100 0 0 {name=l0 lab=A}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
set tb_text "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
N 200 -100 200 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/lab_pin} 200 -100 0 0 {name=l3 lab=IN}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
wfile [file join $scratch tb.sch] $tb_text
wfile [file join $scratch other.sch] $tb_text
wfile [file join $scratch tb2.sch] $tb_text

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
# the user's own descend opens the block as the settings say; this suite edits a block
set ::descend_readonly 0

# the run's result: an operating point with a branch current through V1
set RAW [file join $scratch op.raw]
wfile $RAW "Title: fixture
Date: today
Plotname: Operating Point
Flags: real
No. Variables: 2
No. Points: 1
Variables:
\t0\tv(in)\tvoltage
\t1\ti(v1)\tcurrent
Values:
 0\t1.000000000000000e+00
\t-1.500000000000000e-03
"
proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
# the switch as the editor holds it and as the menus show it (the Tcl variable)
proc sw {} { list [xschem get annot_show] $::annot_show }
# WHAT THE SHEET DRAWS: the fixture's run gives V1 a branch current of -1.5 mA; the sheet is
# printed to SVG as it would be drawn and the value is looked for under the source. 1 = drawn.
proc drawn {} {
    set svg [file join $::scratch seen.svg]
    file delete -force $svg
    if {[catch {xschem print svg $svg}] || ![file exists $svg]} { return ? }
    set t [rbin $svg]
    file delete -force $svg
    return [regexp -- {>-1\.5m</text>} $t]
}
# the switch, the tick's variable, and whether the value is drawn
proc see {} { list [xschem get annot_show] $::annot_show [drawn] }
proc bak {name} { return [file join $::scratch [file rootname $name]~.sch] }
proc bakbytes {name} { set b [bak $name]; if {![file exists $b]} { return nofile }; return [rbin $b] }
# every autosave file of the suite off the disk, the top sheet afresh, the switch off
proc open_top {{file {}}} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back }
    xschem set_modify 0
    foreach b [glob -nocomplain -directory $::scratch *~.sch] { file delete -force $b }
    foreach b [glob -nocomplain -directory [file join $::scratch lib2] *~.sch] { file delete -force $b }
    xschem load [expr {$file eq {} ? $::TOP : $file}]
    xschem set netlist_type spice
    catch {xschem annotate_op $::RAW 0}
    xschem set annot_show 0
    xschem unselect_all
    return [at]
}
# the user's unsaved edit: one device deleted (the title gets its mark, the autosave file is written)
proc edit {inst} {
    xschem unselect_all
    xschem select instance [idx $inst]
    xschem delete
    xschem unselect_all
}
# the user's trip: Ctrl-x into a block, Ctrl-e back
proc trip {inst} {
    xschem unselect_all
    xschem select instance [idx $inst]
    xschem descend
    set down [at]
    xschem unselect_all
    xschem go_back
    return $down
}

# =============================================================================
# F -- the fixture
# =============================================================================
group F {
    check "F0 the bench is open at the top" [open_top] {0 tb.sch}
    xschem set annot_show 1
    check "F1 the switch is on after it is set as the menu entry and the key set it, and the value of the run is drawn under V1 (the switch; the tick's variable; drawn)" [see] {1 1 1}
    xschem set annot_show 0
    check "F2 switched off, the value is not drawn" [see] {0 0 0}
}

# =============================================================================
# U -- the user's way back up to the edited top sheet
# =============================================================================
group U {
    open_top
    xschem set annot_show 1
    edit R1
    set n0 [xschem get instances]
    set b0 [bakbytes tb.sch]
    check "U0 the edit is unsaved and the autosave file on the disk holds it (the sheet says modified; the file exists; R1 in it)" \
        [list [xschem get modified] [expr {$b0 ne {nofile}}] [regexp {name=R1 } $b0]] {1 1 0}
    check "U0a after the edit and before any trip the values of the run before the edit are still drawn, as before the issue" [see] {1 1 1}
    set down [trip x1]
    check "U1 after Ctrl-x into the block and Ctrl-e back to the edited bench the OP values are still switched on (where the trip went; where the window is; the switch, the tick's variable, the value drawn)" \
        [list $down [at] [see]] {{1 blk.sch} {0 tb.sch} {1 1 1}}
    check "U1a the edit is still on the sheet, the sheet still says modified, and the autosave file is byte for byte the file before the trip" \
        [list [expr {[xschem get instances] == $n0}] [idx R1] [xschem get modified] [expr {[bakbytes tb.sch] eq $b0}]] {1 -1 1 1}
    trip x1
    check "U2 the next way back up keeps them on too" [see] {1 1 1}
    # the user's NEXT action: one more Delete, then Undo; the switch is not theirs to lose
    edit V1
    xschem undo
    check "U2a after the user's next Delete and Undo the switch is as it was and V1 is back" [list [sw] [expr {[idx V1] >= 0}]] {{1 1} 1}

    open_top
    xschem set annot_show 3
    edit R1
    trip x1
    check "U3 with `DC Node Voltages` ticked as well, both stay on and the value is drawn" [see] {3 3 1}

    # from two levels down, the way back up one level at a time
    open_top
    xschem set annot_show 1
    edit R1
    xschem unselect_all ; xschem select instance [idx x1] ; xschem descend
    xschem unselect_all ; xschem select instance [idx xs] ; xschem descend
    set deep [at]
    xschem go_back
    set mid [sw]
    xschem go_back
    check "U5 from two levels down, back up level by level to the edited bench: on at the block and on at the top (the deepest sheet; at the block; at the top; where)" \
        [list $deep $mid [see] [at]] {{2 sub.sch} {1 1} {1 1 1} {0 tb.sch}}
    open_top
}

# =============================================================================
# K -- `xschem load_backup`, the step ASE-L and the walks read a sheet back with
# =============================================================================
group K {
    open_top
    xschem set annot_show 1
    edit R1
    set n0 [xschem get instances]
    set r [xschem load_backup $TOP]
    check "K1 the bench read back from its autosave file (`xschem load_backup`) keeps the switch and the edit (it answered; the switch; the sheet's name; R1; modified)" \
        [list $r [see] [at] [idx R1] [xschem get modified]] {1 {1 1 1} {0 tb.sch} -1 1}
    open_top
}

# =============================================================================
# O -- another design in the window; the autosave files
# =============================================================================
group O {
    open_top
    xschem set annot_show 1
    xschem load [file join $scratch other.sch]
    check "O1 another design opened in the window switches the values off, as before" [list [at] [see]] {{0 other.sch} {0 0 0}}

    # the autosave file of ANOTHER design is another design
    open_top
    xschem set annot_show 1
    file copy -force [file join $scratch other.sch] [bak other.sch]
    xschem load [bak other.sch]
    check "O2 the autosave file of another design opened in the window switches them off" [list [at] [sw]] {{0 other~.sch} {0 0}}

    # the bench's own autosave file opened by hand right after the bench is another file in the
    # window: ONE state, the one of before the issue (the switch off, the tick off, no value drawn)
    open_top
    xschem set annot_show 1
    edit R1
    xschem set_modify 0
    xschem load [bak tb.sch]
    check "O3 the bench's own autosave file opened over the window right after the bench: the values are off, as before the issue (where; the switch, the tick's variable, the value drawn)" [list [at] [see]] {{0 tb~.sch} {0 0 0}}
    xschem load $TOP
    check "O3a and the bench opened again from there comes up with the values off: no value without its tick" [list [at] [see]] {{0 tb.sch} {0 0 0}}
    xschem set annot_show 1
    xschem load [file join $scratch other.sch]
    check "O4 and another design opened from there switches them off" [see] {0 0 0}

    # a switch set while the autosave file itself is the window's design belongs to THAT file
    open_top
    file copy -force $TOP [bak tb.sch]
    xschem load [bak tb.sch]
    xschem set annot_show 1
    xschem load $TOP
    check "O5 a switch set on the autosave file opened by hand does not follow to the cell's own file" [list [at] [sw]] {{0 tb.sch} {0 0}}
    open_top
}

# =============================================================================
# G -- guards
# =============================================================================
group G {
    open_top
    xschem set annot_show 1
    trip x1
    check "G1 with no edit the trip keeps the switch, as before" [list [at] [sw] [xschem get modified]] {{0 tb.sch} {1 1} 0}

    open_top
    xschem set annot_show 3
    xschem unselect_all ; xschem select instance [idx x1] ; xschem descend
    edit R3
    set down [trip xs]
    check "G2 an edited block one level down: the way back up to it keeps both ticks, as before (the trip; where; the switch; modified)" \
        [list $down [at] [sw] [xschem get modified]] {{2 sub.sch} {1 blk.sch} {3 3} 1}
    xschem set_modify 0
    xschem go_back
    check "G2a and the way up from there to the unedited bench keeps them" [list [at] [sw]] {{0 tb.sch} {3 3}}

    open_top
    trip x1
    edit R1
    trip x1
    check "G3 a switch that is off stays off across the trip" [sw] {0 0}

    # a switch set in the settings file is a bare variable: never noted against a sheet, never cleared
    open_top
    set ::annot_show 1
    xschem redraw
    edit R1
    trip x1
    set a [sw]
    xschem set_modify 0
    xschem load [file join $scratch other.sch]
    check "G4 a switch set as the settings file sets it stays on across the trip and across another design, as before" [list $a [sw]] {{1 1} {1 1}}
    xschem set annot_show 0
    open_top
}

# =============================================================================
# S -- the walks down into the blocks and back, on an edited bench
# =============================================================================
group S {
    if {[llength [info commands ::op_annot::write_save_file]] == 0} {
        puts "skip: S1 the save-card walk (op_annot::write_save_file is not loaded here)"
    } else {
        open_top
        xschem set annot_show 1
        edit R1
        set b0 [bakbytes tb.sch]
        set rc [catch {op_annot::write_save_file} r]
        check "S1 Simulation > Graphs > `Create device OP .save file` on the edited bench keeps the switch, the edit and the autosave file (it raised; where; the switch; R1; modified; the file as before)" \
            [list $rc [at] [sw] [idx R1] [xschem get modified] [expr {[bakbytes tb.sch] eq $b0}]] {0 {0 tb.sch} {1 1} -1 1 1}
    }
    set pf [file join $repo sky130A sky130_procs.tcl]
    if {![file exists $pf] || [catch {uplevel #0 [list source $pf]} e] || [llength [info procs ::sky130_sch_expand]] == 0} {
        puts "skip: S2 the walk of the sky130A workarea (sky130_sch_expand: its procs could not be read here)"
    } else {
        open_top
        xschem set annot_show 1
        edit R1
        set b0 [bakbytes tb.sch]
        set rc [catch {sky130_sch_expand 1 1 {.*}} r]
        check "S2 SKY130 > `Create FET .save file` on the edited bench keeps the switch, the edit and the autosave file (it raised; where; the switch; R1; modified; the file as before)" \
            [list $rc [at] [sw] [idx R1] [xschem get modified] [expr {[bakbytes tb.sch] eq $b0}]] {0 {0 tb.sch} {1 1} -1 1 1}
    }
    open_top
}

# =============================================================================
# W -- a second window (display arm): its switch is its own
# =============================================================================
group W {
    if {!$GUI} { puts "skip: W1 W2 a second window (no display on this arm)" ; return }
    open_top
    xschem set annot_show 0
    set w1 [xschem get current_win_path]
    xschem new_schematic create {} [file join $scratch tb2.sch] 0
    set w2 [xschem get current_win_path]
    if {$w2 eq $w1} { puts "skip: W1 W2 a second window (none was made here)" ; return }
    xschem set annot_show 1
    edit R1
    set down [trip x1]
    check "W1 in a second window the trip back up to its edited bench keeps that window's switch (the trip; where; the switch)" \
        [list $down [at] [sw]] {{1 blk.sch} {0 tb2.sch} {1 1}}
    xschem set_modify 0
    xschem new_schematic switch $w1 {} 0
    check "W2 and the first window's switch, off, is still off" [list [at] [xschem get annot_show]] {{0 tb.sch} 0}
    xschem new_schematic switch $w2 {} 0
    xschem set_modify 0
    xschem new_schematic destroy $w2 {} 0
    xschem new_schematic switch $w1 {} 0
    open_top
}

# nothing of the suite is left beside the fixture
foreach b [glob -nocomplain -directory $scratch *~.sch] { file delete -force $b }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
