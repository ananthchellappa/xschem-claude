# test_ase_netlist_in_block_unsaved_1935.tcl -- issue 1935: a netlist asked from
# ASE-L from inside a block, with an unsaved edit on a sheet above, is the netlist
# of the sheet as the user sees it, and the sheet comes back as the user left it
# (doc/claude/issues/1935-*.md).
#
# The user's steps on the bandgap bench: delete a source at the top, do not save,
# descend into the block (browse mode opens it read-only), ask ASE-L for a
# netlist. The netlist and the simulation were of the SAVED bench, and the way
# back up showed the saved bench, read-only: the edit was left only in the
# autosave file. ase::with_design_current parked the autosave for a block without
# edits, so go_back() read the sheet above from its file. The cure: the trip asks
# the engine which levels on its way hold unsaved edits of this session
# (`xschem get unsaved_levels`) and then leaves the autosave on, and its climb is
# the ordinary one (ase::hier_ascend_to, `xschem go_back 0`).
#
# The trip is driven as its callers drive it: ase::with_design_current with the
# design's file and a script, here the netlist Find in design writes
# (`xschem netlist -noalert -internal <file>`).
#
# What each band holds, every row read after the user's NEXT action:
#   F   the fixture: three levels (tb > blk > sub), browse mode on; the delete of
#       RD at the top writes an autosave file; `xschem get unsaved_levels` names
#       the level on screen, and after a descend the level above.
#   N   the netlist written from inside the block has no RD; the script ran at
#       the design; the window is back in the block as it was; the autosave file
#       is byte for byte the one before the trip.
#   T   the user's way back up after the trip: RD is not on the sheet, the title
#       has its mark, the window is editable (Delete and Undo work), Undo and
#       Redo do what they do after the same way down and back with no trip, Save
#       writes the sheet without RD and removes the autosave file, and after the
#       user's next edit the autosave file is the one the same steps leave with
#       no trip.
#   M   the same through a caller of its own: the netlist Find in design reads.
#   A   the OP annotation switch is as it was after the trip (the way up reads
#       the edited sheet from its autosave file, and the engine switches the
#       annotation off on that road).
#   L   the same with the edit two levels up, and with an edit on the sheet in
#       between.
#   B   edits in the block AND above: both kept, the netlist has no RD.
#   C   no edit anywhere: the bench comes back editable under its own title,
#       and no autosave file is written.
#   R   a window that was read-only before stays read-only, with and without an
#       unsaved edit.
#   O   browse mode off: the same loss and the same cure.
#   X   the autosave off with an unsaved edit above: the trip refuses with a
#       sentence that names the cure and moves nothing; the cure is followed.
#   Q   (close pass) the sheet shown holds an unsaved edit that no autosave file
#       holds (it was made while the autosave was off): refused with a sentence
#       that names File > Save; that cure, the older sentence's typed one, and
#       an edit made with the autosave off after one that was written, each
#       followed to its end: no edit is lost in any order.
#   G   an autosave file of another session beside the sheet above (no edit of
#       this session): the trip parks the autosave as before and the file is not
#       read, written or removed.
#   W   a second window on the same design, and the design in a tab that is not
#       shown (display arm).
#
# WHICH ROWS CARRY THE REPAIR. Red with the Tcl change absent (the park kept and
# `go_back 2` in the climb): N1, T1 to T5, M1, L1, L2, C1, C2, R2, O1, O2, X1, W1, W2,
# and G1 by its leg on the mode (the bench came back read-only). Guards, green
# without it: F0, F1, N2, B1, R1, E1; F2 reads the engine's answer, which is new
# with the binary and not with the Tcl. A1: its legs on the switch are green
# without the change (the trip never read the autosave file) and were red with
# the change's first cut, which lost the switch; without the change the row is
# red by its leg on the netlist. Q1 (the sentence), Q2 and Q4 (the edit came back
# as saved) are red on the first commit of the issue, `b1cfe41bd`; Q3 is a guard.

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
set scratch [test_scratch ase_netlist_in_block_unsaved_1935]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# =============================================================================
# THE FIXTURE, in the scratch folder: three levels, every file writable
#   tb    V1, RD (the device the user deletes), R1, x1 (blk) and their labels
#   blk   R1, R3, xs (sub, in a second library), then two labels
#   sub   R1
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
N 300 100 300 130 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 100 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 560 100 0 0 {name=l0 lab=A}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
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
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set BLK [file join $scratch blk.sch]
set TOP0 [rbin $TOP]
set BLK0 [rbin $BLK]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set NL [file join $scratch sim trip.spice]
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it

# where the window is: {level, the sheet's file, read-only}
proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
proc title {} {
    if {!$::GUI} { return {} }
    update idletasks
    return [wm title [xschem get topwindow]]
}
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
# the user's descend and the user's way back up (the level left has no edit)
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }
proc up {} { xschem go_back ; return [at] }
proc baks {} { set t {} ; foreach f [lsort [glob -nocomplain -directory $::scratch -tails *~* lib2/*~*]] { lappend t $f } ; return $t }
proc bakbytes {cell} { set b [file join $::scratch $cell~.sch] ; if {![file exists $b]} { return {} } ; return [rbin $b] }
proc bakhas {cell nm} { set t [bakbytes $cell] ; if {$t eq {}} { return nofile } ; return [regexp "name=$nm\\M" $t] }
# every sheet of the fixture as it was written, no autosave file, the top afresh
proc fresh {{how {}}} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~* lib2/*~*] { file delete -force $f }
    wbin $::TOP $::TOP0 ; wbin $::BLK $::BLK0
    set ::autosave_backup 1
    xschem load {*}$how $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
# THE USER'S EDIT: one instance selected, Delete, not saved
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# THE SCRIPT OF THE TRIP: the design's netlist, written the way Find in design writes it.
# Answers where it ran and whether the netlist holds the device RD.
proc nl_write {} {
    file delete -force $::NL
    xschem netlist -noalert -internal $::NL
    set t {}
    catch {set t [rfile $::NL]}
    return [list [xschem get currsch] [file tail [xschem get schname]] [regexp -line -nocase {^RD } $t] [regexp -line -nocase {^R1 } $t]]
}
proc trip {} { set rc [catch {ase::with_design_current $::TOP [list nl_write]} r] ; return [list $rc $r] }
# THE USER'S NEXT ACTION on the sheet shown: R1 selected, Delete, then Undo. Answers
# {how many instances the Delete took, whether Undo brought them back}.
proc next_delete {} {
    set n0 [xschem get instances]
    xschem unselect_all
    xschem select instance [idx R1]
    catch {xschem delete}
    set n1 [xschem get instances]
    if {$n1 != $n0} { xschem undo }
    set n2 [xschem get instances]
    xschem unselect_all
    return [list [expr {$n0 - $n1}] [expr {$n2 == $n0}]]
}
# Undo until nothing changes, then Redo until nothing changes: the instance counts met
proc undo_walk {} {
    set seen [list [xschem get instances]]
    for {set i 0} {$i < 6} {incr i} { catch {xschem undo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    lappend seen redo
    for {set i 0} {$i < 6} {incr i} { catch {xschem redo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    return $seen
}
proc title_leg {row what got exp} {
    if {$::GUI} { check "$row $what" $got $exp } \
    else { puts "skip: $row $what (a title is read with `wm title`: no display on this arm)" }
}
set HAVE [expr {[info commands ::ase::with_design_current] ne {}}]
if {!$HAVE} { puts "FAIL: ase::with_design_current is not there : FAIL" ; incr fail }

# =============================================================================
# F  the fixture
# =============================================================================
group F {
    check "F0 the fixture: the top opens editable, the user's descend lands read-only in the block (browse mode), the user's way back gives the top back editable ({level sheet read-only} three times)" \
        [list [fresh] [down x1] [up]] {{0 tb.sch 0} {1 blk.sch 1} {0 tb.sch 0}}
    fresh
    del RD
    check "F1 the user's Delete of RD at the top, not saved: RD is off the sheet, the sheet is flagged, the autosave file is written without RD (RD on the sheet; modified; autosave files; RD in the autosave file)" \
        [list [has RD] [xschem get modified] [baks] [bakhas tb RD]] {0 1 tb~.sch 0}
    set a [xschem get unsaved_levels]
    down x1
    check "F2 `xschem get unsaved_levels` names the level whose unsaved edits are in an autosave file of this session: the level shown before the descend, the level above after it; a sheet with no edit names none (at the top; in the block; a fresh sheet)" \
        [list $a [xschem get unsaved_levels] [expr {[fresh] ne {} ? [xschem get unsaved_levels] : {}}]] {0 0 {}}
}

# =============================================================================
# N and T  the user's steps
# =============================================================================
# what the same steps leave WITH NO TRIP: the reference of rows T3 and T5
group REF {
    fresh ; del RD ; down x1 ; up
    set ::ref_undo [undo_walk]
    fresh ; del RD ; down x1 ; up
    xschem setprop instance [idx R1] value 7k ; xschem unselect_all
    set ::ref_next [bakbytes tb]
    puts "note: REF the way down and back with no trip: Undo and Redo walk the instance counts {$::ref_undo}; the autosave file after the next edit is [string length $::ref_next] bytes"
}
group N {
    fresh ; del RD
    set bytes0 [bakbytes tb]
    set here [down x1]
    set r [trip]
    check "N1 A NETLIST ASKED FROM INSIDE THE BLOCK, AN UNSAVED DELETE OF RD ON THE SHEET ABOVE: the script ran at the design and the netlist is of the sheet as the user sees it, without RD ({the trip raised; {level, sheet, RD in the netlist, R1 in the netlist}})" \
        $r {0 {0 tb.sch 0 1}}
    check "N2 after the trip the window is back in the block as it was, and the autosave file of the sheet above is byte for byte the one before the trip ({level sheet read-only} before; after; the file is the same; RD in it)" \
        [list $here [at] [expr {$bytes0 ne {} && [bakbytes tb] eq $bytes0}] [bakhas tb RD]] {{1 blk.sch 1} {1 blk.sch 1} 1 0}
    set w [up]
    set t [title]
    check "T1 THE USER'S WAY BACK UP AFTER THAT NETLIST: RD is still off the sheet, the sheet is editable and flagged, the autosave file is the one before the trip (where; RD on the sheet; modified; the file is the same)" \
        [list $w [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] {{0 tb.sch 0} 0 1 1}
    title_leg "T1 title" "the title names the sheet with the mark of unsaved edits and does not say read-only (names tb.sch; has the mark; says read-only)" \
        [list [string match {*tb.sch*} $t] [string match {*tb.sch\**} $t] [string match {*(read-only)*} $t]] {1 1 0}
    check "T2 the user's next Delete and Undo there work: the window is editable ({instances the Delete took; Undo brought them back})" \
        [next_delete] {1 1}
    fresh ; del RD ; down x1 ; trip ; up
    check "T3 Undo until nothing changes and Redo until nothing changes walk what they walk after the same way down and back with no trip (the instance counts met)" \
        [undo_walk] $::ref_undo
    fresh ; del RD ; down x1 ; trip ; up
    catch {xschem save}
    check "T4 FILE > SAVE AFTER THE WAY BACK writes the sheet without RD and the autosave file is gone (RD in the cell's file; R1 in it; autosave files; modified)" \
        [list [regexp {name=RD\M} [rbin $TOP]] [regexp {name=R1\M} [rbin $TOP]] [baks] [xschem get modified]] {0 1 {} 0}
    fresh ; del RD ; down x1 ; trip ; up
    xschem setprop instance [idx R1] value 7k ; xschem unselect_all
    check "T5 after the user's NEXT EDIT the autosave file is byte for byte the one the same steps leave with no trip, and holds both edits (the same bytes; RD in it; R1 is 7k in it)" \
        [list [expr {$::ref_next ne {} && [bakbytes tb] eq $::ref_next}] [bakhas tb RD] [regexp {name=R1 value=7k} [bakbytes tb]]] {1 0 1}
}

# =============================================================================
# M  the same through a caller of its own: the netlist Find in design reads
# =============================================================================
group M {
    if {[llength [info procs ::ase::ui::var_find_netlist]] == 0} {
        puts "skip: M1 the netlist Find in design reads (ase::ui::var_find_netlist is not there in this session)"
        return
    }
    fresh ; del RD
    set bytes0 [bakbytes tb]
    down x1
    set r [ase::ui::var_find_netlist probe $::TOP]
    set here [at]
    set w [up]
    check "M1 THE SAME THROUGH A CALLER OF ITS OWN, the netlist Find in design reads (ase::ui::var_find_netlist), asked from inside the block with the unsaved Delete above: its text has no RD, the window is back in the block, and the way back keeps the edit, flagged, the autosave file as before (answer; RD in the text; R1 in the text; in the block after; at the top; RD on the sheet; modified; the file is the same)" \
        [list [lindex $r 0] [regexp -line -nocase {^RD } [lindex $r 1]] [regexp -line -nocase {^R1 } [lindex $r 1]] $here $w [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] \
        {ok 0 1 {1 blk.sch 1} {0 tb.sch 0} 0 1 1}
}

# =============================================================================
# A  the OP annotation switch across the trip
# =============================================================================
group A {
    fresh
    xschem set annot_show 1
    del RD
    down x1
    set a [list [xschem get annot_show] [file tail [xschem get annot_root]]]
    set r [trip]
    check "A1 THE OP ANNOTATION SWITCHED ON AT THE TOP, an unsaved Delete there, the netlist asked from inside the block: after the trip the switch is as it was, for the same design (before; {trip}; after)" \
        [list $a $r [list [xschem get annot_show] [file tail [xschem get annot_root]]]] {{1 tb.sch} {0 {0 tb.sch 0 1}} {1 tb.sch}}
    xschem set annot_show 0
}

# =============================================================================
# L  two levels, and an edit on the sheet in between
# =============================================================================
group L {
    fresh ; del RD
    set bytes0 [bakbytes tb]
    down x1 ; set here [down xs]
    set r [trip]
    set back [at]
    set w1 [up] ; set w0 [up]
    check "L1 THE EDIT TWO LEVELS UP: the netlist has no RD, the window is back two levels down, and the user's two steps up end on the sheet without RD, flagged, the autosave file as before ({trip}; before; after; one up; two up; RD on the sheet; modified; the file is the same)" \
        [list $r $here $back $w1 $w0 [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] \
        {{0 {0 tb.sch 0 1}} {2 sub.sch 1} {2 sub.sch 1} {1 blk.sch 1} {0 tb.sch 0} 0 1 1}
    fresh
    down x1 ; xschem set readonly 0 ; del R3
    set bytes1 [bakbytes blk]
    down xs
    set r [trip]
    xschem go_back
    check "L2 AN EDIT ON THE SHEET IN BETWEEN (the block made editable, R3 deleted, then the descend into its own block): after the trip and the user's step up the block is without R3, editable and flagged, its autosave file as before ({trip}; where; R3 on the sheet; modified; the file is the same)" \
        [list $r [at] [has R3] [xschem get modified] [expr {$bytes1 ne {} && [bakbytes blk] eq $bytes1}]] \
        {{0 {0 tb.sch 1 1}} {1 blk.sch 0} 0 1 1}
}

# =============================================================================
# B  edits in the block and above
# =============================================================================
group B {
    fresh ; del RD
    set bytes0 [bakbytes tb]
    down x1 ; xschem set readonly 0 ; del R3
    set bytes1 [bakbytes blk]
    set r [trip]
    set blk [list [at] [has R3] [xschem get modified] [expr {[bakbytes blk] eq $bytes1}]]
    xschem set_modify 0     ;# the user's No to "save before going up": this level's edit is dropped
    xschem go_back 0
    check "B1 EDITS IN THE BLOCK AND ABOVE: the netlist has no RD; the block comes back with its own edit, editable and flagged, its autosave file as before; one step up the sheet above is without RD, flagged, its autosave file as before ({trip}; {where; R3 in the block; modified; the block's file is the same}; where; RD on the sheet; modified; the file is the same)" \
        [list $r $blk [at] [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] \
        {{0 {0 tb.sch 0 1}} {{1 blk.sch 0} 0 1 1} {0 tb.sch 0} 0 1 1}
}

# =============================================================================
# C  no edit anywhere
# =============================================================================
group C {
    fresh
    down x1
    set r [trip]
    set here [at]
    set w [up]
    set t [title]
    check "C1 NO EDIT ANYWHERE: after a netlist asked from inside the block the user's way back gives the bench back EDITABLE, not flagged, and no autosave file was written ({trip}; in the block after; at the top; modified; autosave files)" \
        [list $r $here $w [xschem get modified] [baks]] {{0 {0 tb.sch 1 1}} {1 blk.sch 1} {0 tb.sch 0} 0 {}}
    title_leg "C1 title" "the title names the bench, without the mark and without read-only (names tb.sch; has the mark; says read-only)" \
        [list [string match {*tb.sch*} $t] [string match {*tb.sch\**} $t] [string match {*(read-only)*} $t]] {1 0 0}
    check "C2 the user's next Delete and Undo at the top work ({instances the Delete took; Undo brought them back})" [next_delete] {1 1}
}

# =============================================================================
# R  a window that was read-only before
# =============================================================================
group R {
    fresh -readonly
    down x1
    set r [trip]
    check "R1 A WINDOW OPENED READ-ONLY stays read-only after the trip and the way back ({trip}; where; the Delete is refused: instances taken)" \
        [list $r [up] [lindex [next_delete] 0]] {{0 {0 tb.sch 1 1}} {0 tb.sch 1} 0}
    fresh ; del RD ; xschem set readonly 1
    set bytes0 [bakbytes tb]
    down x1
    set r [trip]
    set w [up]
    check "R2 A SHEET EDITED AND THEN MADE READ-ONLY: the netlist has no RD, and the way back gives it back read-only, without RD, still flagged, the autosave file as before ({trip}; where; RD on the sheet; modified; the file is the same)" \
        [list $r $w [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] {{0 {0 tb.sch 0 1}} {0 tb.sch 1} 0 1 1}
}

# =============================================================================
# O  browse mode off
# =============================================================================
group O {
    set ::descend_readonly 0
    fresh ; del RD
    set bytes0 [bakbytes tb]
    set here [down x1]
    set r [trip]
    set w [up]
    check "O1 BROWSE MODE OFF, the unsaved Delete above: the netlist has no RD, and the way back gives the sheet without RD, flagged, the autosave file as before ({trip}; in the block; at the top; RD on the sheet; modified; the file is the same)" \
        [list $r $here $w [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] {{0 {0 tb.sch 0 1}} {1 blk.sch 0} {0 tb.sch 0} 0 1 1}
    fresh ; del RD ; down x1 ; trip ; up
    check "O2 browse mode off: Undo and Redo after it walk what they walk with no trip" [undo_walk] $::ref_undo
    set ::descend_readonly 1
}

# =============================================================================
# X  the autosave off, an unsaved edit above
# =============================================================================
group X {
    fresh ; del RD
    set bytes0 [bakbytes tb]
    set here [down x1]
    set ::autosave_backup 0
    file delete -force $NL
    set rc [catch {ase::with_design_current $::TOP [list nl_write]} msg]
    puts "note: X1 the sentence: $msg"
    set nlw [file exists $NL]
    # following the sentence: the autosave on again, then the press
    set ::autosave_backup 1
    set r [trip]
    set w [up]
    check "X1 AN UNSAVED EDIT ABOVE AND THE AUTOSAVE SWITCHED OFF AFTER IT: the trip REFUSES before it moves, names the sheet and the one step that loses nothing there (the autosave on again), writes no netlist; the user does as it says and presses again: the netlist has no RD and the way back gives the sheet without RD, flagged (raised; names tb.sch; names the setting and the press after it, and no longer says that a way up reads the saved file; netlist written by the refused press; in the block after; the autosave file is the same; {the second press}; at the top; RD on the sheet; modified)" \
        [list $rc [string match {*tb.sch*} $msg] [expr {[string match {*set autosave_backup 1*} $msg] && [string match {*then press this again*} $msg] && ![string match {*saved file*} $msg]}] \
              $nlw $here [expr {[bakbytes tb] eq $bytes0}] $r $w [has RD] [xschem get modified]] \
        {1 1 1 0 {1 blk.sch 1} 1 {0 {0 tb.sch 0 1}} {0 tb.sch 0} 0 1}
    # X1b (the join of the sixth round, issue 1951's Open 5): WHAT THE SENTENCE SAYS OF THE
    # USER'S OWN WAY UP IS TRUE. With the autosave off the engine's way up reads the
    # autosave file this window wrote (issue 1951, shape 1); until then it read the saved
    # sheet (RD back, no mark), and the sentence said so.
    fresh ; del RD ; down x1
    set ::autosave_backup 0
    set w [up]
    puts "note: X1 the engine's own way up with the autosave off, no trip: the window is at {$w}, RD on the sheet [has RD], modified [xschem get modified]; the autosave file still holds the Delete: [expr {[bakhas tb RD] eq {0}}]"
    check "X1b the autosave switched off inside the block and the user's own way up, no trip: the sheet above comes back with its edit and its mark, as the refusal's sentence says (at the top; RD on the sheet; modified)" \
        [list $w [has RD] [xschem get modified]] {{0 tb.sch 0} 0 1}
    set ::autosave_backup 1
}

# =============================================================================
# Q  the sheet shown has an unsaved edit that no autosave file holds (close pass)
# =============================================================================
# The second reader's cases: a block made editable and edited WHILE THE AUTOSAVE WAS OFF.
# The refusal used to say "switch the autosave on and press it again"; doing that ran the
# trip and the block came back as saved. Every order of (autosave off / edit / autosave on
# / press) is followed here to its end, and the sheet and the files on disk are read.
proc qstate {} { list [at] [has R3] [expr {[idx R1] >= 0 ? [xschem getprop instance [idx R1] value] : {none}}] [xschem get modified] [baks] }
group Q {
    fresh ; down x1 ; xschem set readonly 0
    set ::autosave_backup 0
    del R3
    file delete -force $NL
    set a [qstate]
    set rc [catch {ase::with_design_current $::TOP [list nl_write]} msg]
    puts "note: Q1 the sentence: $msg"
    check "Q1 A BLOCK EDITED WHILE THE AUTOSAVE WAS OFF, the netlist asked from it: REFUSED before anything moves; the sentence names the sheet, says why in words true with the autosave off and with a file that does not hold the edits, names File > Save, and no setting to type and no issue number (before: {where; R3; R1; modified; autosave files}; raised; names blk.sch and why; says File > Save; names a setting or an issue; netlist written; after)" \
        [list $a $rc [string match {ase: 'blk.sch' has unsaved edits, and the autosave backup is off or its file does not hold these edits. *} $msg] [string match {*Save this sheet first (File > Save)*} $msg] [regexp {autosave_backup|issue [0-9]} $msg] [file exists $NL] [qstate]] \
        {{{1 blk.sch 0} 0 1k 1 {}} 1 1 1 0 0 {{1 blk.sch 0} 0 1k 1 {}}}
    # the step the older sentence named: the autosave on, the press again
    set ::autosave_backup 1
    set r [trip]
    check "Q2 THEN THE AUTOSAVE SWITCHED ON AND THE PRESS AGAIN (what the older sentence told the user to do): the trip runs and the block comes back WITH its edit, flagged, the edit now in its autosave file ({trip}; {where; R3; R1; modified; autosave files}; R3 in the autosave file)" \
        [list $r [qstate] [bakhas blk R3]] {{0 {0 tb.sch 1 1}} {{1 blk.sch 0} 0 1k 1 blk~.sch} 0}
    # the cure the sentence names: File > Save, with the autosave still off
    fresh ; down x1 ; xschem set readonly 0
    set ::autosave_backup 0
    del R3
    catch {ase::with_design_current $::TOP [list nl_write]}
    catch {xschem save}
    set r [trip]
    check "Q3 FOLLOWING THE SENTENCE (File > Save, the autosave still off, the press again): the trip runs, the block is the saved one without R3, and the cell's file on disk holds the edit ({trip}; {where; R3; R1; modified; autosave files}; R3 in the cell's file)" \
        [list $r [qstate] [regexp {name=R3\M} [rbin $BLK]]] {{0 {0 tb.sch 1 1}} {{1 blk.sch 0} 0 1k 0 {}} 0}
    set ::autosave_backup 1
    # an edit written, then one made with the autosave off, the autosave on again, the press
    fresh ; down x1 ; xschem set readonly 0
    del R3
    set ::autosave_backup 0
    xschem setprop instance [idx R1] value 7k ; xschem unselect_all
    set ::autosave_backup 1
    set stale [regexp {name=R1 value=1k} [bakbytes blk]]
    set r [trip]
    check "Q4 AN EDIT WRITTEN, THEN ONE MADE WITH THE AUTOSAVE OFF (the autosave file holds the first only), the autosave on again, the netlist asked: both edits come back with the block, flagged, and both are in the autosave file (the file was behind the sheet; {trip}; {where; R3; R1; modified; autosave files}; R3 in the file; R1 is 7k in the file)" \
        [list $stale $r [qstate] [bakhas blk R3] [regexp {name=R1 value=7k} [bakbytes blk]]] \
        {1 {0 {0 tb.sch 1 1}} {{1 blk.sch 0} 0 7k 1 blk~.sch} 0 1}
    # the same hole one level up is the engine's, at the user's own descend: printed, not asserted
    fresh ; del RD
    set ::autosave_backup 0
    xschem setprop instance [idx R1] value 7k ; xschem unselect_all
    set ::autosave_backup 1
    down x1 ; set w [up]
    puts "note: Q5 LIMIT, the engine's, with no netlist at all: RD deleted at the top, then R1 set to 7k with the autosave off, the autosave on again, the user's descend and way back: at {$w} RD on the sheet [has RD], R1 [xschem getprop instance [idx R1] value] (the edit made with the autosave off is gone at the descend; a trip from inside the block has nothing left to carry)"
}

# =============================================================================
# G  an autosave file of another session beside the sheet above
# =============================================================================
group G {
    fresh
    set foreign [string map {{name=R1 value=1k} {name=R1 value=5k}} $TOP0]
    wbin [file join $scratch tb~.sch] $foreign
    set here [down x1]
    set seen {}
    set rc [catch {ase::with_design_current $::TOP [list apply {{} { return [list $::autosave_backup [xschem getprop instance [idx R1] value] [xschem get modified]] }}]} seen]
    set w [up]
    check "G1 AN AUTOSAVE FILE OF ANOTHER SESSION beside the sheet above, no edit of this session: the trip parks the autosave as before, the script sees the saved sheet, and the file is neither read nor written nor removed ({raised; {autosave during the trip; R1 on the sheet; modified}}; no level named; at the top after; R1; modified; the file is byte for byte the planted one)" \
        [list [list $rc $seen] [xschem get unsaved_levels] $w [xschem getprop instance [idx R1] value] [xschem get modified] [expr {[bakbytes tb] eq $foreign}]] \
        {{0 {0 1k 0}} {} {0 tb.sch 0} 1k 0 1}
    file delete -force [file join $scratch tb~.sch]
}

# =============================================================================
# W  a second window on the same design; the design in a tab that is not shown
# =============================================================================
if {!$GUI} {
    puts "skip: W1 a second window on the same design (it needs a window: no display on this arm)"
    puts "skip: W2 the design in a tab that is not shown (it needs a window: no display on this arm)"
} else {
    group W {
        fresh ; del RD
        set bytes0 [bakbytes tb]
        down x1
        update
        set W1 [xschem get current_win_path]
        # the second window opens the design as it is saved
        xschem new_schematic create 1 $TOP ; update
        set W2 [xschem get current_win_path]
        set two [list [expr {$W1 ne $W2}] [at] [has RD] [xschem get modified]]
        xschem new_schematic switch $W1 ; update
        set r [trip]
        set w [up]
        set one [list $w [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]]
        xschem new_schematic switch $W2 ; update
        set other [list [at] [has RD] [xschem get modified]]
        check "W1 A SECOND WINDOW ON THE SAME DESIGN: the trip in the first window writes the netlist without RD and its way back keeps the edit, flagged, the autosave file as before; the second window is as it was ({the second window before}; {trip}; {the first after: where; RD; modified; the file is the same}; {the second after})" \
            [list $two $r $one $other] \
            [list {1 {0 tb.sch 0} 1 0} {0 {0 tb.sch 0 1}} {{0 tb.sch 0} 0 1 1} {{0 tb.sch 0} 1 0}]
        xschem new_schematic destroy $W2 force ; update
        xschem new_schematic switch $W1 ; update
        # the design in the tab that is not shown: the trip is asked while the other one is in front
        fresh ; del RD
        set bytes0 [bakbytes tb]
        down x1
        update
        set W1 [xschem get current_win_path]
        xschem new_schematic create 1 $BLK ; update
        set W2 [xschem get current_win_path]
        # ASE-L makes the design's window the current one for its work, without raising it
        xschem new_schematic switch $W1 {} 0 ; update
        set r [trip]
        set w [up]
        check "W2 THE DESIGN IN A WINDOW THAT IS NOT IN FRONT (a second one opened over it): the trip writes the netlist without RD and the way back keeps the edit, flagged, the autosave file as before ({trip}; where; RD on the sheet; modified; the file is the same)" \
            [list $r $w [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] \
            {{0 {0 tb.sch 0 1}} {0 tb.sch 0} 0 1 1}
        catch {xschem new_schematic destroy $W2 force} ; update
        catch {xschem new_schematic switch $W1} ; update
    }
}

# nothing of the suite is left beside the fixture
fresh
check "E1 no autosave file stands in the scratch folder" [baks] {}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
