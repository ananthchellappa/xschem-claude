# test_ase_netlist_refused_in_edited_block_1937.tcl -- issue 1937: a netlist asked
# from ASE-L from inside a block that holds unsaved edits, or below such a block,
# is refused before anything moves, with a sentence that names the sheet and
# File > Save (doc/claude/issues/1937-*.md).
#
# The user's steps on the bandgap bench: descend into the block, make it
# editable, delete a capacitor, do not save, ask ASE-L for a netlist. The
# netlister reads every sheet below the design from its saved file: the netlist
# and the simulation held the capacitor and nothing said so. The cure:
# ase::block_edits_refusal, asked by ase::netlist before its round trip, by Find
# in design's own netlist and by Export for Optimizer before it asks for a
# folder.
#
# The door is driven as ASE-L's doors drive it, on both arms: ase::netlist with a
# state that names the design (proc door says how that proc is reached without a
# display).
#
# What each band holds, every row read after the user's NEXT action:
#   F   the fixture: three levels (tb > blk > sub), browse mode on; the answer of
#       ase::block_edits_refusal where nothing is to refuse.
#   S   the refusals: the block shown holds an unsaved edit (S1, with the title
#       and Undo after it); File > Save followed and the door asked again (S2); a
#       sheet in between holds it (S3, with its cure); the same with the autosave
#       off, where the way up alone would lose the edit (S4, with its cure and
#       the control); edits in the block and on the bench (S5); a block edited
#       and then made read-only (S6, with its cure).
#   K   what is kept: an unsaved edit on the bench itself is not refused, at the
#       top and from inside a clean block (K1); no edit anywhere (K2); the
#       highlight's trip from an edited block is not refused and keeps the edit
#       (K3).
#   D   the other doors: Find in design's netlist (D1); Export for Optimizer
#       asks before its folder dialog (D2).
#   Y   a symbol with unsaved edits is refused in words true of a symbol (Y1);
#       every sentence says `press this again` (W1). Second pass.
#   M   where the sentence is shown (second pass, display arm, read at the
#       screen size the arm runs on): over the session window's status bar at
#       Netlist and Run (M1); there and in the Campaign form's note at Run
#       Campaign (M2).
#
# WHICH ROWS CARRY THE REPAIR. Red with the change absent (seen with the Tcl of
# `69c1848f5` as the share directory): F1 (the proc is not there), S1, S1u, S2
# (its leg on the refusal), S3, S4, S5, S6, S6c, D1, D2, Y1, M1, M2. Guards, green
# without it: F0, F2, K1, K2, K3, E1.
# SECOND PASS. Red on the first pass's Tcl (as the share directory): Y1 (a symbol
# was called a sheet and a block), W1 (one sentence said `press it again`), M1
# (no line over the status bar at Netlist and Run), M2 (the Campaign form's note
# did not change and the session window had no line).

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
set scratch [test_scratch ase_netlist_refused_in_edited_block_1937]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# =============================================================================
# THE FIXTURE, in the scratch folder: three levels, every file writable
#   tb    V1, RD (a device of the bench), R1, x1 (blk) and their labels
#   blk   R1, R3 (the device the user deletes in the block), xs (sub)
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
puts $f "DEFINE mlib [file join $scratch mlib]"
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
set RUN [file join $scratch run]
file mkdir $RUN
set NL [file join $RUN tb.spice]
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
# the session's state as far as a netlist reads it: the design and where it is written
set STATE [dict create design [dict create lib colib cell tb view schematic] \
               rundir $RUN simulator ngspice save_op_params 0]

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
# the user's descend and the user's way back up
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }
proc up {} { xschem go_back ; return [at] }
proc baks {} { set t {} ; foreach f [lsort [glob -nocomplain -directory $::scratch -tails *~* lib2/*~*]] { lappend t $f } ; return $t }
proc bakbytes {cell} { set b [file join $::scratch $cell~.sch] ; if {![file exists $b]} { return {} } ; return [rbin $b] }
# the autosave files as they stand on the disk: {name bytes mtime} of each
proc baksig {} {
    set t {}
    foreach f [baks] { set p [file join $::scratch $f] ; lappend t [list $f [file size $p] [exec stat -c %y $p]] }
    return $t
}
# every sheet of the fixture as it was written, no autosave file, no netlist, the top afresh
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~* lib2/*~*] { file delete -force $f }
    file delete -force $::NL
    wbin $::TOP $::TOP0 ; wbin $::BLK $::BLK0
    set ::autosave_backup 1
    xschem load $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
# THE USER'S EDIT: one instance selected, Delete, not saved
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# THE USER'S STEPS OF THE ISSUE: into the block, Edit > Make Editable, Delete of R3
proc edit_block {} { down x1 ; xschem set readonly 0 ; del R3 }
# THE DOOR: the netlist as every door of ASE-L asks it, ase::netlist with the session's
# state, on BOTH arms. {raised; the answer}
# Without a display ase::netlist takes its script arm (it loads the design over the
# window) unless the word `has_x` stands, so the word stands for the length of the call:
# the refusal and the trip are then the product's own. The netlister cannot run under a
# word that promises a Tk it does not have (it asks `winfo`), so around the netlister's
# own body, ase::netlist_in_place, the word is taken away again and put back.
if {!$GUI && [llength [info procs ::ase::netlist_in_place]]} {
    rename ::ase::netlist_in_place ::ase::netlist_in_place_1937
    proc ::ase::netlist_in_place {state cell} {
        set had [info exists ::has_x] ; set v {}
        if {$had} { set v $::has_x ; unset ::has_x }
        set rc [catch {::ase::netlist_in_place_1937 $state $cell} r o]
        if {$had} { set ::has_x $v }
        return -options $o $r
    }
}
# While the word stands, every draw of the trip asks `winfo exists .sim` (the simulator
# settings behind the floaters) and, with no Tk, writes a line on stderr for each: so for
# the length of the call a `winfo` that answers 0 stands in, when there is none.
proc door {} {
    set fake 0 ; set stub 0
    if {![info exists ::has_x]} { set ::has_x 1 ; set fake 1 }
    if {$fake && [llength [info commands ::winfo]] == 0} { proc ::winfo {args} { return 0 } ; set stub 1 }
    set rc [catch {ase::netlist $::STATE} r]
    if {$stub} { rename ::winfo {} }
    if {$fake} { unset -nocomplain ::has_x }
    return [list $rc $r]
}
# what the sentence of a refusal says: {names the sheet; names File > Save; says nothing was changed}
set ::SENT {}
proc says {r sheet} {
    set s [lindex $r 1]
    if {[lindex $r 0] && [lsearch -exact $::SENT $s] < 0} { lappend ::SENT $s ; puts "note: the sentence as raised: $s" }
    return [list [lindex $r 0] [expr {[string first "'$sheet'" $s] >= 0}] \
                [expr {[string first {File > Save} $s] >= 0}] \
                [expr {[string first {Nothing was changed.} $s] >= 0}]]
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
proc title_leg {row what got exp} {
    if {$::GUI} { check "$row $what" $got $exp } \
    else { puts "skip: $row $what (a title is read with `wm title`: no display on this arm)" }
}
set HAVE [expr {[info commands ::ase::block_edits_refusal] ne {}}]

# =============================================================================
# F  the fixture
# =============================================================================
group F {
    check "F0 the fixture: the top opens editable, the user's descend lands read-only in the block (browse mode), one more lands in its own block ({level sheet read-only} three times)" \
        [list [fresh] [down x1] [down xs]] {{0 tb.sch 0} {1 blk.sch 1} {2 sub.sch 1}}
    check "F1 ase::block_edits_refusal is there" $HAVE 1
    if {!$HAVE} return
    set a [ase::block_edits_refusal $TOP]
    fresh
    set b [ase::block_edits_refusal $TOP]
    del RD
    set c [ase::block_edits_refusal $TOP]
    check "F2 nothing to refuse: two levels down with no edit anywhere; at the design; at the design with an unsaved edit on it (the three answers)" \
        [list $a $b $c] {{} {} {}}
}

# =============================================================================
# S  the refusals
# =============================================================================
group S {
    fresh ; edit_block
    set here [at]
    set sig0 [baksig]
    set r [door]
    check "S1 THE BLOCK SHOWN HOLDS AN UNSAVED DELETE OF R3, A NETLIST ASKED FROM ASE-L: refused, and the sentence names the sheet and File > Save ({raised; names 'blk.sch'; names File > Save; says nothing was changed})" \
        [says $r blk.sch] {1 1 1 1}
    check "S1 nothing moved: the window is on the block as it was, R3 is off the sheet, the sheet is flagged, no netlist was written, and the autosave files on the disk are the ones before, to the time they were written ({level sheet read-only} before; after; R3 on the sheet; modified; {netlist}; the files are the same; their names)" \
        [list $here [at] [has R3] [xschem get modified] [nl] [expr {[baksig] eq $sig0}] [baks]] \
        {{1 blk.sch 0} {1 blk.sch 0} 0 1 {0 - -} 1 blk~.sch}
    set t [title]
    title_leg "S1 title" "the title names the block with the mark of unsaved edits (names blk.sch; has the mark)" \
        [list [string match {*blk.sch*} $t] [string match {*blk.sch\**} $t]] {1 1}
    xschem undo
    set u [has R3]
    xschem redo
    check "S1u THE USER'S UNDO AFTER THE REFUSAL brings R3 back and Redo takes it again: the block's history is as it was (R3 after Undo; after Redo; modified)" \
        [list $u [has R3] [xschem get modified]] {1 0 1}

    fresh ; edit_block
    set r1 [door]
    catch {xschem save}
    set r2 [door]
    check "S2 THE SENTENCE'S CURE FOLLOWED, File > Save in the block and the door again: the netlist is written, and the block's subcircuit in it is without R3 ({raised} before the Save; {raised} after it; {netlist written; RD at its top; R3 in the block}; R3 in the block's file; autosave files; where; modified)" \
        [list [lindex $r1 0] [lindex $r2 0] [nl] [regexp {name=R3\M} [rbin $BLK]] [baks] [at] [xschem get modified]] \
        {1 0 {1 1 0} 0 {} {1 blk.sch 0} 0}

    fresh ; edit_block
    set bytes1 [bakbytes blk]
    set here [down xs]
    set sig0 [baksig]
    set r [door]
    check "S3 A SHEET IN BETWEEN HOLDS THE UNSAVED DELETE (the block edited, then the descend into its own block): refused, naming the sheet in between and File > Save, and nothing moved ({raised; names 'blk.sch'; names File > Save; nothing was changed}; says it is a sheet in between; where before; after; {netlist}; the autosave files are the same)" \
        [list [says $r blk.sch] [expr {[string first {a sheet between this one and the design} [lindex $r 1]] >= 0}] $here [at] [nl] [expr {[baksig] eq $sig0}]] \
        {{1 1 1 1} 1 {2 sub.sch 1} {2 sub.sch 1} {0 - -} 1}
    set w [up]
    set back [list $w [has R3] [xschem get modified]]
    catch {xschem save}
    set r2 [door]
    check "S3c ITS CURE FOLLOWED, the user's way up to that sheet, File > Save there, the door again: the sheet came back with its edit, flagged, and the netlist is without R3 ({where; R3 on the sheet; modified} after the way up; {raised}; {netlist written; RD at its top; R3 in the block}; R3 in the block's file)" \
        [list $back [lindex $r2 0] [nl] [regexp {name=R3\M} [rbin $BLK]]] \
        {{{1 blk.sch 0} 0 1} 0 {1 1 0} 0}

    # the control of S4. It used to read: with the autosave off the way up alone reads the saved
    # sheet ({1 0}: R3 back, no mark). Since issue 1951 the way up reads the file this window
    # wrote whatever the setting says at that moment, so the edit is kept there too ({0 1}). The
    # sentence still names the setting first, which loses nothing.
    fresh ; edit_block ; down xs
    set ::autosave_backup 0
    up
    set lost [list [has R3] [xschem get modified]]
    set ::autosave_backup 1
    fresh ; edit_block ; down xs
    set ::autosave_backup 0
    set sig0 [baksig]
    set r [door]
    set s [lindex $r 1]
    check "S4 THE SAME WITH THE AUTOSAVE SWITCHED OFF AFTER THE EDIT: refused, and the sentence names the setting BEFORE the way up; since issue 1951 the way up alone keeps that sheet's edit all the same ({R3 on the sheet; modified} after the way up alone, the control; {raised; names 'blk.sch'; names File > Save; nothing was changed}; names `set autosave_backup 1`; that comes before the way up; the autosave files are the same)" \
        [list $lost [says $r blk.sch] [expr {[string first {set autosave_backup 1} $s] >= 0}] \
              [expr {[string first {set autosave_backup 1} $s] < [string first {then go up to that sheet} $s]}] [expr {[baksig] eq $sig0}]] \
        {{0 1} {1 1 1 1} 1 1 1}
    set ::autosave_backup 1
    set w [up]
    set back [list $w [has R3] [xschem get modified]]
    catch {xschem save}
    set r2 [door]
    check "S4c ITS CURE FOLLOWED, the autosave on again, the way up, File > Save, the door again: the edit is kept and is in the netlist ({where; R3 on the sheet; modified} after the way up; {raised}; {netlist written; RD at its top; R3 in the block})" \
        [list $back [lindex $r2 0] [nl]] {{{1 blk.sch 0} 0 1} 0 {1 1 0}}

    fresh ; del RD
    set bytes0 [bakbytes tb]
    edit_block
    set r [door]
    set a [list [says $r blk.sch] [nl] [at] [has R3] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]]
    catch {xschem save}
    set r2 [door]
    set n2 [nl]
    set w [up]
    check "S5 EDITS IN THE BLOCK AND ON THE BENCH: refused for the block; after File > Save in the block the netlist holds both edits, and the user's way up shows the bench without RD, flagged, its autosave file as before ({{raised; names 'blk.sch'; File > Save; nothing was changed}; {netlist}; where; R3 on the sheet; modified; the bench's file is the same}; {raised} after the Save; {netlist written; RD at its top; R3 in the block}; where; RD on the sheet; modified; the bench's file is the same)" \
        [list $a [lindex $r2 0] $n2 $w [has RD] [xschem get modified] [expr {[bakbytes tb] eq $bytes0}]] \
        {{{1 1 1 1} {0 - -} {1 blk.sch 0} 0 1 1} 0 {1 0 0} {0 tb.sch 0} 0 1 1}

    fresh ; edit_block
    xschem set readonly 1
    set here [at]
    set sig0 [baksig]
    set r [door]
    check "S6 A BLOCK EDITED AND THEN MADE READ-ONLY: refused, the sentence names Edit > Make Editable before File > Save (File > Save refuses a read-only sheet), and nothing moved ({raised; names 'blk.sch'; names File > Save; nothing was changed}; names Edit > Make Editable, before File > Save; where before; after; R3 on the sheet; modified; {netlist}; the autosave files are the same)" \
        [list [says $r blk.sch] [expr {[string first {(Edit > Make Editable)} [lindex $r 1]] >= 0 && [string first {(Edit > Make Editable)} [lindex $r 1]] < [string first {(File > Save)} [lindex $r 1]]}] \
              $here [at] [has R3] [xschem get modified] [nl] [expr {[baksig] eq $sig0}]] \
        {{1 1 1 1} 1 {1 blk.sch 1} {1 blk.sch 1} 0 1 {0 - -} 1}
    set s1 [catch {xschem save}]
    xschem set readonly 0
    set s2 [catch {xschem save}]
    set r2 [door]
    check "S6c ITS CURE FOLLOWED: File > Save alone refuses the read-only sheet; made editable, saved, the door again: the netlist is without R3 (Save raised while read-only; Save raised after Make Editable; {raised}; {netlist written; RD at its top; R3 in the block})" \
        [list $s1 $s2 [lindex $r2 0] [nl]] {1 0 0 {1 1 0}}
    xschem set readonly 0
}

# =============================================================================
# Y  a symbol with unsaved edits; W  one wording
# =============================================================================
group Y {
    fresh
    xschem unselect_all ; xschem select instance [idx x1] ; xschem descend_symbol ; xschem unselect_all
    xschem set readonly 0
    xschem set_modify 1     ;# the symbol flagged as edited (by command, not by a drawing step)
    set here [at]
    set r [door]
    set s [lindex $r 1]
    check "Y1 INSIDE THE BLOCK'S SYMBOL, FLAGGED AS EDITED: refused in words that are true of a symbol: it is named, called a symbol and not a sheet, and File > Save is the cure ({raised; names 'blk.sym'; names File > Save; nothing was changed}; says `Save this symbol first`; says `this sheet`; says `every block`; where before; after; modified)" \
        [list [says $r blk.sym] [expr {[string first {Save this symbol first (File > Save)} $s] >= 0}] [expr {[string first {this sheet} $s] >= 0}] \
              [expr {[string first {every block} $s] >= 0}] $here [at] [xschem get modified]] \
        {{1 1 1 1} 1 0 0 {1 blk.sym 0} {1 blk.sym 0} 1}
    xschem set_modify 0
    xschem go_back 0
    set n [llength $::SENT] ; set this 0 ; set it 0
    foreach s $::SENT {
        if {[string first {press this again} $s] >= 0} { incr this }
        if {[string first {press it again} $s] >= 0} { incr it }
    }
    check "W1 ONE WORDING: every sentence the rows above read (the sheet shown, a sheet in between, the autosave off, read-only, a symbol) ends its cure with `press this again` (all of them say it; none says `press it again`; the kinds were read)" \
        [list [expr {$n > 0 && $this == $n}] $it [expr {$n >= 5}]] {1 0 1}
}

# =============================================================================
# K  what is kept
# =============================================================================
group K {
    fresh ; del RD
    set bytes0 [bakbytes tb]
    set r0 [door]
    set n0 [nl]
    set a0 [list [at] [has RD] [xschem get modified]]
    file delete -force $NL
    down x1
    set r1 [door]
    set n1 [nl]
    set here [at]
    set w [up]
    check "K1 AN UNSAVED EDIT ON THE BENCH ITSELF IS NOT REFUSED: at the top and from inside the block (which holds no edit) the netlist is written, of the bench as the window holds it, without RD, and the edit is kept ({raised} at the top; {netlist written; RD at its top; R3 in the block}; {where; RD on the sheet; modified}; {raised} from inside the block; {netlist}; where; after the way up; RD on the sheet; modified; the bench's autosave file is the same)" \
        [list [lindex $r0 0] $n0 $a0 [lindex $r1 0] $n1 $here $w [has RD] [xschem get modified] [expr {$bytes0 ne {} && [bakbytes tb] eq $bytes0}]] \
        {0 {1 0 1} {{0 tb.sch 0} 0 1} 0 {1 0 1} {1 blk.sch 1} {0 tb.sch 0} 0 1 1}

    fresh ; down x1 ; set here [down xs]
    set r [door]
    check "K2 NO EDIT ANYWHERE, asked two levels down: the netlist is written and the window is back where it was, with no autosave file ({raised}; {netlist written; RD at its top; R3 in the block}; where before; after; autosave files)" \
        [list [lindex $r 0] [nl] $here [at] [baks]] {0 {1 1 1} {2 sub.sch 1} {2 sub.sch 1} {}}

    fresh ; edit_block
    set bytes1 [bakbytes blk]
    set rc [catch {ase::with_design_current $TOP [list xschem get currsch]} lv]
    check "K3 THE TRIP ITSELF IS NOT REFUSED FROM AN EDITED BLOCK (Results > Highlight Non-Converged Nodes makes it and writes no netlist): it reaches the design and brings the block back with its edit, flagged ({raised; the level its script ran at}; where; R3 on the sheet; modified; the block's autosave file holds the edit)" \
        [list [list $rc $lv] [at] [has R3] [xschem get modified] [expr {$bytes1 ne {} && ![regexp {name=R3\M} [bakbytes blk]]}]] \
        {{0 0} {1 blk.sch 0} 0 1 1}
}

# =============================================================================
# D  the other doors
# =============================================================================
group D {
    if {[llength [info procs ::ase::ui::var_find_netlist]] == 0} {
        puts "skip: D1 the netlist Find in design reads (ase::ui::var_find_netlist is not there in this session)"
    } else {
        fresh ; edit_block
        set here [at]
        set sig0 [baksig]
        set r [ase::ui::var_find_netlist probe $::TOP]
        check "D1 FIND IN DESIGN'S OWN NETLIST, asked from the edited block: not written, the same sentence is its reason, and nothing moved (answer; {names 'blk.sch'; names File > Save}; where before; after; R3 on the sheet; modified; the autosave files are the same)" \
            [list [lindex $r 0] [lrange [says [list 1 [lindex $r 1]] blk.sch] 1 2] $here [at] [has R3] [xschem get modified] [expr {[baksig] eq $sig0}]] \
            {err {1 1} {1 blk.sch 0} {1 blk.sch 0} 0 1 1}
    }
    if {[llength [info procs ::ase::ui::optexport]] == 0} {
        puts "skip: D2 Export for Optimizer (ase::ui::optexport is not there in this session)"
    } else {
        set b [info body ::ase::ui::optexport]
        set i [string first {ase::block_edits_refusal} $b]
        set j [string first {tk_chooseDirectory} $b]
        # (the join of the fifth round: the export says it as its own sentence,
        # ase::ui::entry_refused, which notes what the bar showed and then gives
        # the sentence to ase::ui::door_refused, so that the export that then
        # works takes it down: issue 1940)
        check "D2 EXPORT FOR OPTIMIZER asks before its folder dialog, and says the refusal in the session window (the question is in the door; it stands before the dialog; it is given to ase::ui::entry_refused, which says it through ase::ui::door_refused)" \
            [list [expr {$i >= 0}] [expr {$i >= 0 && $j > $i}] \
                  [expr {[regexp {entry_refused \$key \$why} $b] && [regexp {ase::ui::door_refused \$key \$msg} [info body ::ase::ui::entry_refused]]}]] {1 1 1}
    }
}

# =============================================================================
# M  where the sentence is SHOWN (second pass): the run door and Run Campaign
# =============================================================================
proc t_until {script {ms 20000}} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < $ms} {
        if {![catch {uplevel #0 $script} r] && $r} { return 1 }
        after 20 ; catch {update}
    }
    return 0
}
# a widget's text as the user sees it: the text when the widget is mapped, inside its own
# window and inside the screen; a word that says what is wrong otherwise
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
    puts "skip: M1 M2 where the sentence is shown at Netlist and Run and at Run Campaign (they need the session window and the Campaign form: no display on this arm)"
} else {
    group M {
        # a bench of its own in the layout a session needs (library / cell / view)
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        file copy -force $BLK [file join $mlib mblk schematic mblk.sch]
        file copy -force [file join $scratch blk.sym] [file join $mlib mblk symbol mblk.sym]
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        dict set st sweep {enabled 1 axes {{kind var name myres values {1k 2k}}}}
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        set MNL [file join $scratch mrun bench.spice]
        # the user's steps: into the block, Make Editable, Delete of R3
        xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        xschem set readonly 0 ; del R3
        set here [at]
        catch {ase::ui::do_run $gkey}
        update
        set line [seen $gtop.why]
        check "M1 NETLIST AND RUN FROM INSIDE THE EDITED BLOCK (ase::ui::do_run, the door of the menu entry, the button and the key): the sentence is in the session window, over its status bar, on screen, and nothing ran or moved (screen; the status; the line names the sheet; names File > Save; a netlist file; where before; after; R3 on the sheet; modified)" \
            [list "[winfo screenwidth .]x[winfo screenheight .]" [$gtop.status.stat cget -text] [expr {[string first {'mblk.sch'} $line] >= 0}] \
                  [expr {[string first {(File > Save)} $line] >= 0}] [file exists $MNL] $here [at] [has R3] [xschem get modified]] \
            [list "[winfo screenwidth .]x[winfo screenheight .]" {Status: Error} 1 1 0 {1 mblk.sch 0} {1 mblk.sch 0} 0 1]
        ase::ui::set_status $gkey idle
        ase::ui::campaign_dialog $gkey
        t_until [list winfo ismapped $gtop.camp] 8000
        update
        set res {}
        catch {set res [ase::ui::camp_run $gkey]}
        update
        set note [seen $gtop.camp.note]
        set btn [seen $gtop.camp.btns2.run]
        check "M2 RUN CAMPAIGN FROM INSIDE THE EDITED BLOCK (ase::ui::camp_run with the Campaign form open): the sentence is in the form's note and over the session window's status bar, both on screen; the form's Run Campaign button is still on screen; nothing ran or moved (the door's answer; the note names the sheet; names File > Save; the session window's line is the same sentence; the button is in view; a netlist file; where; R3 on the sheet; modified)" \
            [list [expr {[dict exists $res status] ? [dict get $res status] : {}}] [expr {[string first {'mblk.sch'} $note] >= 0}] [expr {[string first {(File > Save)} $note] >= 0}] \
                  [expr {[seen $gtop.why] eq $note}] [expr {$btn ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] [file exists $MNL] [at] [has R3] [xschem get modified]] \
            {nonetlist 1 1 1 1 0 {1 mblk.sch 0} 0 1}
        catch {ase::ui::camp_cancel $gkey}
        catch {destroy $gtop.camp}
        xschem set_modify 0
        xschem go_back 0
        catch {ase::ui::set_status $gkey idle}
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
