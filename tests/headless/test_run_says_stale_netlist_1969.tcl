# test_run_says_stale_netlist_1969.tcl -- issue 1969: Simulation > Run says when
# the netlist it simulates is older than a saved sheet, and names a block that
# is edited in another tab or window (doc/claude/issues/1969-*.md).
#
#   S  the netlist is older than a saved sheet (ase::run_stale_saved_why): where
#      this session wrote the netlist its own record decides (a sheet edited
#      and saved after it: said; a netlist written from the edited bench and
#      the bench saved after: nothing); with no record the times of the files,
#      in the words of a time comparison, and nothing where they are not sure.
#      For the rows on times the suite sets the files' times.
#   E  a block of the design edited in another tab (ase::run_elsewhere_why).
#   W  the session window: Simulation > Run, the line over the status bar and
#      in the Command window; the next netlist ends it; a line about unsaved
#      edits still goes at File > Save and the next Run says the other one.
#
# Every row reads what the user has after their NEXT action: the netlist file,
# the line over the status bar, the sheet in the other tab.
# WHICH ROWS CARRY THE REPAIR: the receipt R7-N-fix.md says how each was seen red.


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
set scratch [test_scratch run_says_stale_netlist_1969]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# =============================================================================
# THE FIXTURE, in the scratch folder
#   tb    V1, RD, x1 (blk)
#   blk   R1, R3 (the device the user deletes in the block)
#   oth   a sheet no design uses
# =============================================================================
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fx_sym {file} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
fx_sym blk.sym
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
N 300 100 300 130 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 100 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}"
wfile [file join $scratch oth.sch] "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}"
wfile [file join $scratch tb.sch] "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE mlib [file join $scratch mlib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set BLK [file join $scratch blk.sch]
set OTH [file join $scratch oth.sch]
set SYM [file join $scratch blk.sym]
set TOP0 [rbin $TOP]
set BLK0 [rbin $BLK]
set OTH0 [rbin $OTH]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set RUN [file join $scratch run]
file mkdir $RUN
set NL [file join $RUN tb.spice]
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
set STATE [dict create design [dict create lib colib cell tb view schematic] \
               rundir $RUN simulator ngspice save_op_params 0]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc baksig {} {
    set t {}
    foreach f [baks] { set p [file join $::scratch $f] ; lappend t [list $f [file size $p] [exec stat -c %y $p]] }
    return $t
}
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    file delete -force $::NL
    wbin $::TOP $::TOP0 ; wbin $::BLK $::BLK0 ; wbin $::OTH $::OTH0
    set ::autosave_backup 1
    xschem set readonly 0
    xschem load $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# THE USER'S STEPS: into the block, Edit > Make Editable, Delete of R3
proc edit_block {} { down x1 ; xschem set readonly 0 ; del R3 }
# the door of every netlist of ASE-L, on both arms (as the suite of issue 1937 asks it)
if {!$GUI && [llength [info procs ::ase::netlist_in_place]]} {
    rename ::ase::netlist_in_place ::ase::netlist_in_place_1969
    proc ::ase::netlist_in_place {state cell} {
        set had [info exists ::has_x] ; set v {}
        if {$had} { set v $::has_x ; unset ::has_x }
        set rc [catch {::ase::netlist_in_place_1969 $state $cell} r o]
        if {$had} { set ::has_x $v }
        return -options $o $r
    }
}
proc door {} {
    set fake 0 ; set stub 0
    if {![info exists ::has_x]} { set ::has_x 1 ; set fake 1 }
    if {$fake && [llength [info commands ::winfo]] == 0} { proc ::winfo {args} { return 0 } ; set stub 1 }
    set rc [catch {ase::netlist $::STATE} r]
    if {$stub} { rename ::winfo {} }
    if {$fake} { unset -nocomplain ::has_x }
    return [list $rc $r]
}
# the netlist the door wrote: {written; RD at its top; R3 inside the block's subcircuit}
proc nl {} {
    if {![file exists $::NL]} { return {0 - -} }
    set t [rfile $::NL]
    set i [string first "\n.subckt blk" [string tolower $t]]
    set top $t ; set sub {}
    if {$i >= 0} { set top [string range $t 0 $i] ; set sub [string range $t $i end] }
    return [list 1 [regexp -line -nocase {^RD } $top] [regexp -line -nocase {^R3 } $sub]]
}
# WHAT THE COMMAND WINDOW WAS TOLD: every line given to it, on both arms
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1969 }
# ⚠ IT ANSWERS NOTHING, AS THE PRODUCT'S OWN PROC DOES. The engine mirrors every logged
# action into the Command window through this proc (log_action_echo, util.c) and leaves
# the answer of that call as the answer of the command being logged. A stand-in that
# ended in its `catch` answered `0`, so with the action log on (the regression's display
# lane; `run_suites.sh` passes --nolog) `xschem save` answered `0` and the menu's pick
# echoed that as its output: row V8 was red there and green alone.
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1969]]} { catch {::ciw_echo_1969 $line $tag} }
    return
}
proc said {pat} { set n 0 ; foreach m $::said { if {[string match $pat $m]} { incr n } } ; return $n }
proc saidline {pat} { foreach m $::said { if {[string match $pat $m]} { return $m } } ; return {} }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
set ::NOTED {}
proc note_once {s} { if {$s ne {} && [lsearch -exact $::NOTED $s] < 0} { lappend ::NOTED $s ; puts "note: the sentence as the product says it: $s" } }
proc in {s what} { expr {[string first $what $s] >= 0} }
proc sv {{full 0}} { if {[catch {ase::run_stale_saved_why $::TOP $::NL $full} r]} { return NO-ANSWER } ; return $r }
proc ew {{win {}}} { if {[catch {ase::run_elsewhere_why $::TOP $::NL $win} r]} { return NO-ANSWER } ; return $r }
# THE EDITOR'S EVENT. The engine tells Tcl of a change of a sheet's mark (a first edit, a
# save) only with a display; on the arm with none the suite gives the event by hand, at
# the two moments the engine would (ase::sheet_mark_event is what the event calls).
proc ev {} { if {!$::GUI} { catch {ase::sheet_mark_event} } }
# the files' times, in seconds from a base well in the past: {netlist bench block ?symbol?}
set ::base [expr {[clock seconds] - 100000}]
proc T {dn dt db {ds -50}} {
    set b $::base
    file mtime $::NL [expr {$b + $dn}] ; file mtime $::TOP [expr {$b + $dt}]
    file mtime $::BLK [expr {$b + $db}] ; file mtime $::SYM [expr {$b + $ds}]
}
proc topdeck {} { set t [rfile $::NL] ; set i [string first "\n.subckt blk" [string tolower $t]] ; if {$i >= 0} { set t [string range $t 0 $i] } ; return $t }

group F {
    check "F0 the fixture: the top opens editable, the user's descend lands read-only in the block (browse mode)" \
        [list [fresh] [down x1]] {{0 tb.sch 0} {1 blk.sch 1}}
}
# =============================================================================
# S  the netlist is older than a saved sheet: THE SESSION'S OWN RECORD
# =============================================================================
group S {
    fresh
    set r0 [door]
    set a [sv]                                    ;# the netlist, then Run with nothing between
    del RD ; ev ; xschem save ; ev                ;# THE CARD'S STEPS: Delete on the bench, File > Save
    set m [xschem get modified]
    set c [sv]
    note_once $c
    set held [nl]                                 ;# the netlist Run simulates still holds RD
    check "S1 THE CARD'S CASE, BY THE SESSION'S RECORD (no file's time is set): the netlist written, THEN RD deleted on the bench and the bench saved: nothing right after the netlist; then a sentence that names the bench, says the netlist is older than the saved sheet, that the sheet was edited and saved after the netlist was written, and names the cure (the netlist was written: {raised}; said right after it; the bench is saved: modified; names 'tb.sch'; `the netlist is older than the saved sheet`; `was edited and saved after the netlist was written`; names Netlist and Run; the netlist file: {written, RD, R3})" \
        [list [lindex $r0 0] $a $m [in $c {'tb.sch'}] [in $c {the netlist is older than the saved sheet}] [in $c {was edited and saved after the netlist was written}] [in $c {Netlist and Run}] $held] {0 {} 0 1 1 1 1 {1 1 1}}
    # THE READER'S H1: the bench edited, THEN the netlist (it holds the edit), THEN File > Save
    fresh
    del RD ; ev
    set r1 [door]
    after 1100                                    ;# the save falls in a later second than the netlist
    xschem save ; ev
    set h [sv]
    check "S5 THE NETLIST WRITTEN FROM THE EDITED BENCH, THEN FILE > SAVE (the bench's file is newer than the netlist, and the netlist holds everything that was saved): `Run` has NOTHING to say (the netlist was written: {raised}; said; the bench's file newer than the netlist; RD at the netlist's top level; RD in the saved sheet)" \
        [list [lindex $r1 0] $h [expr {[file mtime $TOP] > [file mtime $NL]}] [regexp -line -nocase {^RD } [topdeck]] [regexp {name=RD } [rfile $TOP]]] {0 {} 1 0 0}
    # THE CLOSING PASS (the reader's P2): the bench edited, the netlist, the bench edited AGAIN,
    # File > Save. The second edit is told from the bench's autosave file, which the save
    # removes right after the engine's event: so this row needs the engine's own event.
    if {!$GUI} {
        puts "skip: S7 a second edit after the netlist, then a save (the engine sends its event at a save only with a display)"
    } else {
        fresh
        del RD
        set r2 [door]
        del V1                                    ;# the second edit, after the netlist
        xschem save
        set p2 [sv]
        check "S7 THE BENCH EDITED (Delete on RD), THE NETLIST, THE BENCH EDITED AGAIN (Delete on V1), FILE > SAVE: the netlist lacks what the saved sheet holds, and `Run` says so (the netlist was written: {raised}; names 'tb.sch'; `was edited and saved after the netlist was written`; V1 at the netlist's top level; V1 in the saved sheet; RD in either)" \
            [list [lindex $r2 0] [in $p2 {'tb.sch'}] [in $p2 {was edited and saved after the netlist was written}] [regexp -line -nocase {^V1 } [topdeck]] [regexp {name=V1 } [rfile $TOP]] \
                  [expr {[regexp -line -nocase {^RD } [topdeck]] + [regexp {name=RD } [rfile $TOP]]}]] {0 1 1 1 0 0}
    }
    # a block saved by this session after the netlist: into the block, Make Editable, Delete, Save
    fresh
    door
    edit_block ; ev
    xschem save ; ev
    xschem go_back
    set b [sv]
    note_once $b
    check "S6 A BLOCK SAVED BY THIS SESSION AFTER THE NETLIST (into the block, Edit > Make Editable, Delete on R3, File > Save, back up): the block is named, in the words of a save (names 'blk.sch'; `the netlist is older than the saved sheet`; `was edited and saved after the netlist was written`; names 'tb.sch'; the netlist file: {written, RD, R3})" \
        [list [in $b {'blk.sch'}] [in $b {the netlist is older than the saved sheet}] [in $b {was edited and saved after the netlist was written}] [in $b {'tb.sch'}] [nl]] {1 1 1 0 {1 1 1}}
    # ==== NO RECORD OF THE NETLIST (as in a new session): the times of the files are all there is
    fresh
    door
    ase::facts_clear
    T 0 5 -5
    set d [sv]
    note_once $d
    T 0 0 -5 ; set same [sv]                      ;# the two files of one second
    T 0 1 -5 ; set one [expr {[sv] eq $d && $d ni {{} NO-ANSWER}}]
    T 200000 5 -5 ; set f1 [sv]                   ;# the netlist's time is later than the clock
    T 0 200000 -5 ; set f2 [sv]                   ;# the sheet's time is later than the clock
    T 0 5 200000 ; set f3 [sv]                    ;# a block's time is later than the clock
    T 0 5 -5
    set t [rfile $NL]
    set t2 {}
    foreach l [split $t "\n"] { if {![regexp {s(ch|ym)_path:} $l]} { lappend t2 $l } }
    wbin $NL [join $t2 "\n"] ; T 0 5 -5
    set road [sv]                                 ;# a netlist that names no source: another road
    wbin $NL [string map [list $TOP [file join $scratch nosuch.sch]] $t] ; T 0 5 -5
    set otherd [sv]                               ;# a netlist that names another design
    file delete -force $NL
    set none [sv]
    check "S2 WITH NO RECORD OF THE NETLIST, THE WORDS OF A TIME COMPARISON, AND NEVER WHERE THE TIMES ARE NOT SURE: the bench's file 5 s newer: a sentence that names the file, says it changed on disk after the netlist was written and that Netlist and Run takes it in, and does not say `saved` (names 'tb.sch'; `the file of the sheet`; `changed on disk after the netlist was written`; `Netlist and Run takes the file in`; says `saved`); nothing for two files of the same second; the sentence from one second on; nothing when a time is later than the clock reads (the netlist's, the bench's, a block's); nothing for a netlist that names no source file, for one that names another design, and with no netlist file" \
        [list [list [in $d {'tb.sch'}] [in $d {the file of the sheet}] [in $d {changed on disk after the netlist was written}] [in $d {Netlist and Run takes the file in}] [in $d {saved}]] \
              $same $one $f1 $f2 $f3 $road $otherd $none] {{1 1 1 1 0} {} 1 {} {} {} {} {} {}}
    wbin $NL $t
    T 0 5 9 ; set b1 [sv] ; set b1f [sv 1]        ;# the bench's file, then the block's: the block changed last
    T 0 9 5 ; set b2 [sv] ; set b2f [sv 1]        ;# the block's, then the bench's: the bench changed last
    T 0 5 7 9 ; set b3 [sv] ; set b3f [sv 1]      ;# the symbol changed last
    note_once $b3f
    check "S3 SEVERAL NEWER FILES: THE ONE CHANGED LAST IS NAMED, AND THE COMMAND WINDOW'S SENTENCE NAMES THE OTHERS: the block last: the line names 'blk.sch' and counts one more, with where to read it; the Command window's form names 'tb.sch' after it; the bench last: the other way round; the symbol last: named as a symbol, the two sheets listed (per case: the line starts with the file changed last; `(and N more, named in the Command window)`; the Command window's form: `Also newer than the netlist:` with the others)" \
        [list [list [in $b1 {the file of the sheet 'blk.sch' (and 1 more, named in the Command window)}] [in $b1f {Also newer than the netlist: 'tb.sch'.}] [in $b1f {named in the Command window}]] \
              [list [in $b2 {the file of the sheet 'tb.sch' (and 1 more, named in the Command window)}] [in $b2f {Also newer than the netlist: 'blk.sch'.}]] \
              [list [in $b3 {the file of the symbol 'blk.sym' (and 2 more, named in the Command window)}] [in $b3f {Also newer than the netlist: 'blk.sch', 'tb.sch'.}]]] \
        {{1 1 0} {1 1} {1 1}}
    # THE CURE NAMED, FOLLOWED: the netlist is written again
    fresh
    door
    del RD ; ev ; xschem save ; ev
    set before [sv]
    set r1 [door]
    check "S4 THE CURE FOLLOWED (the netlist written again after the card's steps): nothing to say, and the netlist is of the sheet as saved (said before; the netlist was written: {raised}; said after; the netlist file: {written, RD, R3})" \
        [list [expr {$before ni {{} NO-ANSWER}}] [lindex $r1 0] [sv] [nl]] {1 0 {} {1 0 1}}
}
# =============================================================================
# E  a block of the design edited in another tab
# =============================================================================
group E {
    fresh
    if {!$GUI} {
        puts "skip: E1 E2 a second tab (a tab needs a display: none on this arm)"
        return
    }
    door
    set W1 [xschem get current_win_path]
    set e0 [ew $W1]
    xschem new_schematic create {} $BLK ; update
    set W2 [xschem get current_win_path]
    if {$W2 eq $W1} { error "the second tab did not open" }
    del R3
    set eon [ew $W1]                              ;# the editor on the tab that holds the edit
    xschem new_schematic switch $W1 ; update
    set e1 [ew $W1]                               ;# the editor on the design's tab
    note_once $e1
    xschem new_schematic switch $W2 ; update
    set there [list [file tail [xschem get schname]] [has R3] [xschem get modified]]
    xschem new_schematic switch $W1 ; update
    check "E1 THE BLOCK EDITED IN A SECOND TAB (R3 deleted, not saved): nothing before; then a sentence that names the sheet and the other tab, says the netlist does not hold the edits, and names the cure; the same with the editor on either tab; the other tab keeps its edit (said before; names 'blk.sch'; `in another tab or window`; `the netlist does not hold`; `in its own tab (File > Save)`; names Netlist and Run; the same asked from the other tab; the other tab: {sheet, R3, modified})" \
        [list $e0 [in $e1 {'blk.sch'}] [in $e1 {in another tab or window}] [in $e1 {the netlist does not hold}] [in $e1 {in its own tab (File > Save)}] [in $e1 {Netlist and Run}] [expr {$eon eq $e1}] $there] \
        {{} 1 1 1 1 1 1 {blk.sch 0 1}}
    # a sheet the netlist does not use, edited in a third tab: not named
    xschem new_schematic create {} $OTH ; update
    set W3 [xschem get current_win_path]
    del R3
    xschem new_schematic switch $W2 ; update
    xschem save ; update                          ;# the cure's first step, in the block's own tab
    xschem new_schematic switch $W1 ; update
    set e2 [ew $W1]
    xschem new_schematic switch $W3 ; update
    set oth [list [file tail [xschem get schname]] [xschem get modified]]
    xschem set_modify 0
    catch {xschem new_schematic destroy $W3 {}}   ;# (a tab is closed from inside it)
    xschem new_schematic switch $W2 ; update
    catch {xschem new_schematic destroy $W2 {}}
    catch {xschem new_schematic switch $W1} ; update
    set tabs [llength [xschem windows]]
    check "E2 THE BLOCK SAVED IN ITS OWN TAB, AND A SHEET NO DESIGN USES EDITED IN A THIRD: nothing is said (said; the third tab: {sheet, modified}; windows left after the two tabs are closed)" \
        [list $e2 $oth $tabs] {{} {oth.sch 1} 1}
}
proc t_until {script {ms 20000}} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < $ms} {
        if {![catch {uplevel #0 $script} r] && $r} { return 1 }
        after 20 ; catch {update}
    }
    return 0
}
proc seen {w} {
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return NOT-SHOWN }
    set top [winfo toplevel $w]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-ITS-WINDOW }
    if {[winfo rooty $w] < 0 || [winfo rooty $w] + [winfo height $w] > [winfo screenheight $w]} { return OFF-SCREEN }
    if {[winfo rootx $w] < 0 || [winfo rootx $w] + [winfo width $w] > [winfo screenwidth $w]} { return OFF-SCREEN }
    return [$w cget -text]
}
if {!$GUI} {
    puts "skip: W1 W2 W3 W4 W5 W6 the session window's status bar at Run (no display on this arm)"
} else {
    group W {
        fresh
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 250 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 250 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 250 30 0 0 {name=l10 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        set MB [file join $mlib bench schematic bench.sch]
        set MBLK [file join $mlib mblk schematic mblk.sch]
        set MSYM [file join $mlib mblk symbol mblk.sym]
        file copy -force $BLK $MBLK
        file copy -force $SYM $MSYM
        # (the sheets are made 1000 s old BEFORE anything opens them, so that a netlist
        # the suite makes older is still newer than every sheet nobody saved since; a
        # file's time is never set after it is open: File > Save would ask about it)
        foreach f [list $MB $MBLK $MSYM] { file mtime $f [expr {[clock seconds] - 1000}] }
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        dict set st save_op_params 0
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        file mkdir [file join $scratch mrun]
        set MNL [file join $scratch mrun bench.spice]
        set nrc [catch {ase::netlist [ase::session_state $gkey]} nr]
        if {$nrc || ![file exists $MNL]} { error "the bench's netlist was not written: $nr" }
        # THE SIMULATOR IS NOT STARTED (as in the suite of issue 1950): the step after the
        # door's own checks answers a run id; with REALRUN it starts a child process through
        # the product's own `execute`, which lives until the suite lets it go, and whose end
        # the product itself handles (ase::ui::run_finished).
        set ::REALRUN 0
        set ::GO [file join $scratch go.flag]
        file delete -force $::GO
        rename ::ase::run_deck ::ase::run_deck_orig
        proc ::ase::run_deck {state nl {cb {}} args} {
            set ::RAN $nl
            if {!$::REALRUN} { return 0 }
            set ::execute(callback) $cb
            return [execute 0 sh -c "echo simulator line one; while \[ ! -e '$::GO' \]; do sleep 0.1; done; echo simulator line last"]
        }
        proc run_over {} { catch {ase::ui::drop_trace $::gkey} ; ase::session_setattr $::gkey run_id {} }
        proc run_ends {} {
            wfile $::GO go
            set e [t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 30000]
            update
            file delete -force $::GO
            return $e
        }
        set m $gtop.mb.sim
        # control first: Run at the design with no edit and nothing saved since says nothing
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set c0 [list [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [seen $gtop.why] [said {*the netlist*}]]
        run_over ; ase::ui::set_status $gkey ok ; update
        # THE CARD'S STEPS: Edit > Make Editable, Delete on V1, File > Save, Simulation > Run
        xschem set readonly 0
        del V1
        xschem save ; update
        # (no file's time is set: the session's own record says that the bench was
        # edited and saved after the netlist it wrote)
        set nl0 [rbin $MNL]
        set ::RAN {} ; set ::said {} ; set ::REALRUN 1
        catch {$m invoke [$m index Run]} ; update
        set ::REALRUN 0
        set line [seen $gtop.why]
        note_once $line
        set w1 [list [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [in $line {'bench.sch'}] [in $line {the netlist is older than the saved sheet}] \
                    [in $line {Netlist and Run}] [said {*the netlist is older than the saved sheet 'bench.sch'*}] [expr {[rbin $MNL] eq $nl0}] [regexp -line -nocase {^V1 } $nl0]]
        set ended [run_ends]
        set l2 [seen $gtop.why]
        check "W1 SIMULATION > RUN AFTER DELETE ON V1 AND FILE > SAVE ON THE BENCH (the menu's entry; the netlist written by this session before the edit): the run goes ahead, the status word is the run's, and the line over the status bar, on screen, says that the netlist is older than the saved sheet and names the cure; the Command window has it once; the netlist that ran holds V1; the line stands after the run's own end (control, nothing saved since: {ran; status; line; lines}; then {ran; the status; names 'bench.sch'; `the netlist is older than the saved sheet`; names Netlist and Run; lines in the Command window; the netlist file as before; V1 in it}; the run ended within the bound; the status; the line as it was; background errors)" \
            [list $c0 $w1 $ended [$gtop.status.stat cget -text] [expr {$l2 eq $line && $line ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] [llength $::BG]] \
            [list {1 {Status: Running} NOT-SHOWN 0} {1 {Status: Running} 1 1 1 1 1 1} 1 {Status: Ready} 1 0]
        run_over
        # THE NEXT NETLIST ENDS IT (the cure named: here the netlist alone, Netlist > Recreate)
        set rrc [catch {ase::ui::do_netlist_recreate $gkey} rr] ; update
        check "W2 THE NEXT NETLIST (Simulation > Netlist > Recreate): the line is gone and the netlist is of the sheet as saved, without V1 ({raised}; the line; V1 in the netlist; background errors)" \
            [list $rrc [seen $gtop.why] [regexp -line -nocase {^V1 } [rfile $MNL]] [llength $::BG]] {0 NOT-SHOWN 0 0}
        # THE READER'S H1, THE MENU'S ENTRIES: Delete on RD (not saved), Netlist and Run, File >
        # Save in a later second, Run: the netlist holds everything that was saved
        del RD
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index {Netlist and Run}]} ; update
        set nar [list [expr {$::RAN ne {}}] [seen $gtop.why]]
        run_over ; ase::ui::set_status $gkey ok ; update
        after 1100
        xschem save ; update
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set wh [list [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [seen $gtop.why] [said {*the netlist is older*}] \
                    [expr {[file mtime $MB] > [file mtime $MNL]}] [regexp -line -nocase {^RD } [rfile $MNL]] [regexp {name=RD } [rfile $MB]]]
        run_over ; ase::ui::set_status $gkey ok ; update
        check "W5 DELETE ON RD (not saved), NETLIST AND RUN, FILE > SAVE, RUN (the menu's entries): the netlist was written from the edited sheet and holds what was saved, so `Run` goes ahead and says NOTHING, though the bench's file is newer than the netlist (Netlist and Run: {ran; the line}; then Run: {ran; the status; the line; lines about an older netlist in the Command window; the bench's file newer than the netlist; RD in the netlist; RD in the saved sheet})" \
            [list $nar $wh] [list {1 NOT-SHOWN} {1 {Status: Running} NOT-SHOWN 0 1 0 0}]
        # A LINE ABOUT UNSAVED EDITS STILL GOES AT FILE > SAVE, AND THE NEXT RUN SAYS THIS ONE.
        # Into the block, Edit > Make Editable, Delete on R3, Run; then File > Save; then Run.
        xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        xschem set readonly 0 ; del R3
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set la [seen $gtop.why]
        run_over ; ase::ui::set_status $gkey ok ; update
        xschem save ; update                      ;# File > Save in the block; the ASE-L window not touched
        set lb [seen $gtop.why]
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update  ;# the user's next Run
        set lc [seen $gtop.why]
        note_once $lc
        run_over ; ase::ui::set_status $gkey ok ; update
        check "W3 RUN FROM INSIDE A BLOCK WITH R3 DELETED, THEN FILE > SAVE THERE, THEN RUN AGAIN: the first Run names the block's unsaved edits; that line goes at the save (as before this issue); the next Run says the netlist is older than the saved block, by the session's record (the block alone: the bench, saved before under a netlist that held it, is not counted), once in the Command window, and the line stands through the next change of the status (first: names 'mblk.sch', `has unsaved edits`; after the save: the line; the next Run: ran, names 'mblk.sch', `the netlist is older than the saved sheet`, `was edited and saved after the netlist was written`, counts more, lines in the Command window; the line after the status changed is the same)" \
            [list [list [in $la {'mblk.sch'}] [in $la {has unsaved edits}]] $lb \
                  [list [expr {$::RAN ne {}}] [in $lc {'mblk.sch'}] [in $lc {the netlist is older than the saved sheet}] [in $lc {was edited and saved after the netlist was written}] [in $lc { more}] [said {*the netlist is older than the saved sheet 'mblk.sch'*}]] \
                  [expr {[seen $gtop.why] eq $lc}]] \
            [list {1 1} NOT-SHOWN {1 1 1 1 0 1} 1]
        # A BLOCK EDITED IN ANOTHER TAB: back on the bench, the netlist written anew, the block
        # opened in a second tab and R1 deleted there, not saved; Run asked on the bench's tab
        xschem go_back ; update
        set rrc [catch {ase::ui::do_netlist_recreate $gkey} rr] ; update
        set WD [xschem get current_win_path]
        set nl1 [rbin $MNL]
        xschem new_schematic create {} $MBLK ; update
        set WO [xschem get current_win_path]
        xschem set readonly 0 ; del R1
        xschem new_schematic switch $WD ; update
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set le [seen $gtop.why]
        note_once $le
        set w4 [list $rrc [expr {$WO ne $WD}] [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [in $le {'mblk.sch'}] [in $le {in another tab or window}] \
                    [in $le {the netlist does not hold}] [said {*'mblk.sch' has unsaved edits in another tab or window*}] [expr {[rbin $MNL] eq $nl1}]]
        run_over ; ase::ui::set_status $gkey ok ; update
        set le2 [seen $gtop.why]
        xschem new_schematic switch $WO ; update
        set there [list [file tail [xschem get schname]] [has R1] [xschem get modified]]
        xschem save ; update                      ;# the cure's first step, in the block's own tab
        set le3 [seen $gtop.why]
        catch {xschem new_schematic destroy $WO {}}   ;# (a tab is closed from inside it)
        catch {xschem new_schematic switch $WD} ; update
        check "W4 SIMULATION > RUN ON THE BENCH'S TAB WHILE THE BLOCK IS EDITED IN ANOTHER TAB (R1 deleted there, not saved): the run goes ahead, and the block is named over the status bar, on screen, and once in the Command window; the line stands after the run; the other tab keeps its edit; at File > Save in that tab the line goes with the ASE-L window not touched ({the netlist written anew: raised; a second tab; ran; the status; names 'mblk.sch'; `in another tab or window`; `the netlist does not hold`; lines in the Command window; the netlist file as before}; the line after the run is the same; the other tab: {sheet, R1, modified}; the line after the save; background errors)" \
            [list $w4 [expr {$le2 eq $le && $le ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] $there $le3 [llength $::BG]] \
            [list {0 1 1 {Status: Running} 1 1 1 1 1} 1 {mblk.sch 0 1} NOT-SHOWN 0]
        # THE CLOSING PASS (the reader's P1): A NETLIST OF A SECOND SESSION WINDOW BETWEEN. The
        # bench edited (not saved), Netlist > Recreate in window 1, Netlist > Recreate in a
        # second session window on the same bench (another run directory), File > Save in a
        # later second, Run in window 1: window 1's netlist holds everything that was saved.
        del l9
        set a1 [catch {ase::ui::do_netlist_recreate $gkey} rr] ; update
        library_new_view mlib bench ngspice_state2 ngspice_state2
        set gkey2 [ase::session_key mlib bench ngspice_state2]
        ase::session_open $gkey2 [file normalize [xschem cellview_path mlib/bench ngspice_state2]]
        set st2 [ase::session_state $gkey2]
        dict set st2 rundir [file join $scratch mrun2]
        dict set st2 analyses {{type op enabled 1}}
        dict set st2 save_op_params 0
        ase::session_update $gkey2 $st2
        file mkdir [file join $scratch mrun2]
        ase::open_state mlib bench ngspice_state2
        update
        set a2 [catch {ase::ui::do_netlist_recreate $gkey2} rr] ; update
        set two [file exists [file join $scratch mrun2 bench.spice]]
        after 1100
        xschem save ; update
        set n1 [rbin $MNL]
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set w6 [list [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [seen $gtop.why] [said {*the netlist is older*}] [expr {[file mtime $MB] > [file mtime $MNL]}]]
        run_over ; ase::ui::set_status $gkey ok ; update
        set a3 [catch {ase::ui::do_netlist_recreate $gkey} rr] ; update
        check "W6 THE BENCH EDITED, NETLIST > RECREATE IN WINDOW 1, NETLIST > RECREATE IN A SECOND SESSION WINDOW ON THE SAME BENCH, FILE > SAVE, RUN IN WINDOW 1: window 1's `Run` asks about the netlist it runs, which holds everything that was saved: it goes ahead and says nothing ({raised} of the three netlists; the second window's netlist was written; then {ran; the status; the line; lines about an older netlist in the Command window; the bench's file newer than window 1's netlist}; window 1's netlist is what a new Recreate writes)" \
            [list [list $a1 $a2 $a3] $two $w6 [expr {[rbin $MNL] eq $n1}]] [list {0 0 0} 1 {1 {Status: Running} NOT-SHOWN 0 1} 1]
        rename ::ase::run_deck {}
        rename ::ase::run_deck_orig ::ase::run_deck
        xschem set_modify 0
        catch {ase::ui::set_status $gkey idle}
    }
}

fresh

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
