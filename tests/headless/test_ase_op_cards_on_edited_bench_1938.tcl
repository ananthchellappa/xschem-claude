# test_ase_op_cards_on_edited_bench_1938.tcl -- issue 1938: a netlist of ASE-L on
# a bench with unsaved edits has its device OP save cards
# (doc/claude/issues/1938-*.md).
#
# Until this issue ase::op_cards_capture refused a sheet with unsaved edits (the
# provisional refusal of issue 0632): the netlist was written without the cards
# and the Command window said why. The refusal guarded two things, and the
# user's ruling of 2026-12-06 was to measure them again and lift it only if both
# pass: the walk behind the cards must not write or rewrite the autosave file of
# a block the user never touched, and must not leave cards out over an old one.
# Bands A and P are that measurement, held as rows.
#
# The fixture is a COPY of the shipped library sky130_tests_ase in the scratch
# folder (an unsaved edit writes an autosave file beside the cell, and nothing
# may be written beside a cell of the tree); the other libraries are read from
# the tree. The bench is tb_bandgap: one block (bandgap) with blocks of its own.
# The netlist is asked as every door of ASE-L asks it at the design's level,
# ase::netlist_in_place with the session's state; from inside a block the trip of
# ase::with_design_current carries the same call.
#
# What each band holds, every row read after the user's NEXT action:
#   F   the fixture: the saved bench has cards (the reference of the rows below).
#   A   an unsaved Delete of a source on the bench, the netlist at the top: the
#       cards are the reference's, the netlist is of the bench as seen, no
#       autosave file of a block was written, the bench's own holds the bytes it
#       held; the sheet, its flag, Undo and Redo, the user's next edit; Undo
#       and Redo to their ends against the same steps with no netlist (A5).
#   P   the same with an OLD autosave file of another session beside the two
#       blocks the walk passes: neither is read (the cards are complete), written
#       or removed, to the time it was written.
#   B   the netlist asked from inside the block, and from two levels down.
#   D   the DEVICE SET changed and not saved (a second block placed, the first
#       deleted): the cards are those of the sheet on screen, at Recreate, at
#       Netlist and Run and at the walk of Create device OP .save file.
#   H   the autosave write made to FAIL between two edits (second pass, the second
#       reader's H1), at the same three doors: the walk does not start; the
#       sheet, Undo and the file are the user's; the sentence names File > Save.
#   N   a netlist written WITHOUT the cards (third pass): the reason is kept for
#       the design's sheet and is gone at the netlist that has its cards (N1); the
#       session window shows it over its status bar, through a run and after it
#       (N2, with a display, read at the screen size the arm runs on); a door that
#       merely works leaves the run's status alone while the notice stands (N3).
#   X   what is still refused, by the walk: the autosave off. The netlist is
#       written, the cards are not, the sentence names File > Save; that cure
#       followed.
#   S   the OP annotation switch and the selection across the netlist at the top,
#       and the switch across the walk itself (the sibling door).
#
# WHICH ROWS CARRY THE REPAIR. Red with the change absent (seen with the Tcl of
# `69c1848f5` as the share directory): A1, P1, B1, B2 by their leg on the cards,
# X1 by its sentence, S1 by its leg on the cards, S2 (the switch came back off:
# the walk lost it before this issue too). Guards, green without it: F1, A2, A3,
# A4, A5, P2, X1's second row, X2, E1.
# SECOND PASS. Red on the first pass's Tcl (as the share directory, with the binary
# of this pass): H1-recreate, H1-run, H1-save (V5 was back on the sheet and the
# cards were collected), H3 (the trip went and C1 was back on the sheet). H1-save is red on `69c1848f5` too (the walk of the fourth
# round lost V5 the same way). D1-recreate and D1-run are red on `69c1848f5` (no
# cards on an edited bench) and green on the first pass; D1-save and H2 are guards
# (H2's leg on the verb's answer needs this pass's binary: before it the verb
# answered nothing).
# FOURTH PASS. Red on the third pass's Tcl: N3 (with the notice standing, Display
# turned `Running` and `Error` to `Ready`, and Recreate the green to the resting colour).
# THIRD PASS. Red on the second pass's Tcl (as the share directory): N0 (the proc is
# not there), N2 (no line over the status bar), X1 (the sentence did not say what
# reads blank), H3 (the trip's refusal spoke of netlisting and said `press it again`). S1's leg on the switch was red on the first
# cut of this issue, which lifted the refusal and lost the switch.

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
set scratch [test_scratch ase_op_cards_on_edited_bench_1938]
test_sim_registry_isolate

proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# =============================================================================
# THE FIXTURE: the workarea's libraries, with sky130_tests_ase copied here
# =============================================================================
set WS [file join $repo sky130A xschem_libs]
set LIB [file join $scratch sky130_tests_ase]
set READY 0
if {[file isdirectory [file join $WS sky130_tests_ase tb_bandgap]] && [file exists [file join $WS library.defs]]} {
    file delete -force $LIB
    file copy [file join $WS sky130_tests_ase] $LIB
    foreach f [glob -nocomplain -directory $LIB */schematic/*~*] { file delete -force $f }
    set out {}
    foreach l [split [rfile [file join $WS library.defs]] \n] {
        if {[regexp {^\s*DEFINE\s+(\S+)\s+(\S+)\s*$} $l -> name path]} {
            if {$name eq {sky130_tests_ase}} { set path $LIB } \
            else { set path [file normalize [file join $WS $path]] }
            lappend out "DEFINE $name $path"
        }
    }
    lappend out "DEFINE mlib [file join $scratch mlib]"
    set f [open [file join $scratch library.defs] w] ; puts $f [join $out \n] ; close $f
    set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
    # reading the workarea's procs registers its devices with the OP annotation
    set pf [file join $repo sky130A sky130_procs.tcl]
    if {[file exists $pf] && ![catch {uplevel #0 [list source $pf]}]} { set READY 1 }
}
set TOP [file join $LIB tb_bandgap schematic tb_bandgap.sch]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set RUN [file join $scratch run]
file mkdir $RUN
set NL [file join $RUN tb_bandgap.spice]
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
set STATE [dict create design [dict create lib sky130_tests_ase cell tb_bandgap view schematic] \
               rundir $RUN simulator ngspice save_op_params 1 \
               analyses [list [dict create type op enabled 1]]]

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
proc up {} { xschem go_back ; return [at] }
# the autosave files of the library copy as they stand on the disk: {name bytes mtime} of each
proc baks {} { set t {} ; foreach f [lsort [glob -nocomplain -directory $::LIB -tails */schematic/*~*]] { lappend t [file tail $f] } ; return $t }
proc baksig {{only {}}} {
    set t {}
    foreach f [lsort [glob -nocomplain -directory $::LIB */schematic/*~*]] {
        if {$only ne {} && [lsearch -exact $only [file tail $f]] < 0} continue
        lappend t [list [file tail $f] [file size $f] [exec stat -c %y $f]]
    }
    return $t
}
proc bakbytes {cell} { set b [file join $::LIB $cell schematic $cell~.sch] ; if {![file exists $b]} { return {} } ; return [rbin $b] }
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::LIB */schematic/*~*] { file delete -force $f }
    file delete -force $::NL
    set ::autosave_backup 1
    xschem load $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
# THE USER'S EDIT: one instance selected, Delete, not saved
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# what ASE-L says in the Command window during a netlist
set ::said {}
if {[llength [info procs ::ase::echo]]} {
    rename ::ase::echo ::ase::echo_1938
    proc ::ase::echo {msg args} { lappend ::said $msg ; catch {::ase::echo_1938 $msg {*}$args} }
}
proc said {pat} { set n 0 ; foreach m $::said { if {[string match $pat $m]} { incr n } } ; return $n }
# THE NETLIST AT THE DESIGN'S LEVEL, as every door of ASE-L asks it there. Answers
# {raised; V4 at the netlist's top; the device OP save cards kept for that netlist's text}
proc netlist_here {} {
    set ::said {}
    set rc [catch {ase::netlist_in_place $::STATE tb_bandgap} r]
    set ::said0 $::said
    return [list $rc {*}[nlread]]
}
proc nlread {} {
    if {![file exists $::NL]} { return {- -} }
    set t [rfile $::NL]
    set i [string first "\n.subckt" $t]
    set top $t
    if {$i >= 0} { set top [string range $t 0 $i] }
    set block {}
    catch {set block [ase::op_cards_for $t]}
    set ::lastblock $block
    return [list [regexp -line {^V4 } $top] [regexp -all -line {^\.save @} $block]]
}
# the same from a lower sheet: the trip, with the netlist's own body
proc netlist_from_block {} {
    set ::said {}
    set rc [catch {ase::with_design_current $::TOP [list ase::netlist_in_place $::STATE tb_bandgap]} r]
    return [list $rc {*}[nlread]]
}
# an OLD autosave file of another session beside a block: the saved sheet without one instance
proc plant {cell drop} {
    set out {} ; set depth 0 ; set dropping 0
    foreach l [split [rbin [file join $::LIB $cell schematic $cell.sch]] \n] {
        if {!$dropping && [string index $l 0] eq {C} && [regexp "name=$drop\\M" $l]} { set dropping 1 ; set depth 0 }
        if {$dropping} {
            incr depth [expr {[regexp -all "\\\x7b" $l] - [regexp -all "\\\x7d" $l]}]
            if {$depth <= 0} { set dropping 0 }
            continue
        }
        lappend out $l
    }
    wbin [file join $::LIB $cell schematic $cell~.sch] [join $out \n]
}
# Undo until nothing changes, then Redo until nothing changes: the instance counts met
proc undo_walk {} {
    set seen [list [xschem get instances]]
    for {set i 0} {$i < 6} {incr i} { catch {xschem undo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    lappend seen redo
    for {set i 0} {$i < 6} {incr i} { catch {xschem redo} ; lappend seen [xschem get instances] ; if {[lindex $seen end] == [lindex $seen end-1]} break }
    return $seen
}
# THE THREE DOORS of bands D and H. Each answers {raised; V5 at the netlist's top, or - when
# the door writes no netlist; the cards}, and leaves the cards' text in ::lastblock.
proc top_has {nm} {
    if {![file exists $::NL]} { return - }
    set t [rfile $::NL] ; set i [string first "\n.subckt" $t]
    if {$i >= 0} { set t [string range $t 0 $i] }
    return [regexp -line "^$nm " $t]
}
#   Netlist > Recreate at the design's level
proc door_recreate {} { set r [netlist_here] ; return [list [lindex $r 0] [top_has V5] [lindex $r 2]] }
#   Netlist and Run as ase::run asks it. The simulator is not started: ase::run_deck, the
#   step after the netlist, is replaced for the call.
proc door_run {} {
    set ::said {}
    rename ::ase::run_deck ::ase::run_deck_1938
    proc ::ase::run_deck {state nl {cb {}}} { return 0 }
    set rc [catch {ase::run $::STATE} r]
    rename ::ase::run_deck {}
    rename ::ase::run_deck_1938 ::ase::run_deck
    return [list $rc [top_has V5] [lindex [nlread] 1]]
}
#   the walk of Simulation > Graphs > Create device OP .save file
proc door_save {} {
    set ::said {}
    set rc [catch {op_annot::save_cards} r]
    set ::lastblock [expr {$rc ? {} : $r}]
    set ::saveerr [expr {$rc ? $r : {}}]
    return [list $rc - [regexp -all -line {^\.save @} $::lastblock]]
}
set DOORS [list \
    recreate door_recreate {Netlist > Recreate (ase::netlist_in_place)} \
    run      door_run      {Netlist and Run (ase::run, the simulator not started)} \
    save     door_save     {the walk of Create device OP .save file (op_annot::save_cards)}]
# the cards of one block of the bench in the text the door left
proc cards_of {blk} { return [regexp -all -line "^\\.save @\[a-z\]+\\.$blk\\." $::lastblock] }
proc undo_redo {nm} { xschem undo ; set a [has $nm] ; xschem redo ; return [list $a [has $nm] [xschem get modified]] }

if {!$READY || [llength [info procs ::ase::netlist_in_place]] == 0 || [llength [info procs ::op_annot::save_cards]] == 0} {
    puts "skip: every row of this suite (the sky130 workarea, its procs or ASE-L could not be read here)"
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    flush stdout
    exit 0
}

# =============================================================================
# F  the fixture and the reference
# =============================================================================
set REF 0
group F {
    set a [fresh]
    set r [netlist_here]
    set ::REF [lindex $r 2]
    set ::REFBLOCK $::lastblock
    check "F1 the fixture: the bench as saved, the netlist at the top has V4 and device OP save cards, and no autosave file is written (where; {raised; V4 at the netlist's top}; it has cards; the Command window counts them; autosave files)" \
        [list $a [lrange $r 0 1] [expr {$::REF > 0}] [said {ASE: * device OP save card(s) prepared*}] [baks]] \
        {{0 tb_bandgap.sch 0} {0 1} 1 1 {}}
}

# =============================================================================
# A  the unsaved edit on the bench, the netlist at the top
# =============================================================================
group A {
    fresh ; del V4
    set bytes0 [bakbytes tb_bandgap]
    set r [netlist_here]
    check "A1 AN UNSAVED DELETE OF V4 ON THE BENCH, THE NETLIST AT THE TOP: it is of the bench as seen and has every device OP save card of the saved bench, the same text ({raised; V4 at the netlist's top; the cards are as many as the reference's}; the same text; the Command window counts them; it says no cards were added)" \
        [list [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] == $::REF}]] [expr {$::lastblock eq $::REFBLOCK}] \
              [said {ASE: * device OP save card(s) prepared*}] [said {*no device OP save cards were added*}]] \
        {{0 0 1} 1 1 0}
    check "A2 the files on the disk after it: no autosave file of a block was written, and the bench's own holds byte for byte what the Delete wrote (autosave files; the bench's is the same; V4 in it)" \
        [list [baks] [expr {$bytes0 ne {} && [bakbytes tb_bandgap] eq $bytes0}] [regexp {name=V4\M} [bakbytes tb_bandgap]]] \
        {tb_bandgap~.sch 1 0}
    check "A3 the sheet after it: at the top, editable, V4 off the sheet, flagged; the user's Undo brings V4 back and Redo takes it again (where; V4 on the sheet; modified; {V4 after Undo; after Redo; modified})" \
        [list [at] [has V4] [xschem get modified] [undo_redo V4]] {{0 tb_bandgap.sch 0} 0 1 {1 0 1}}
    del V5
    check "A4 the user's NEXT EDIT (Delete of V5): the bench's autosave file holds both edits, and still no file of a block (V4 in it; V5 in it; autosave files)" \
        [list [regexp {name=V4\M} [bakbytes tb_bandgap]] [regexp {name=V5\M} [bakbytes tb_bandgap]] [baks]] {0 0 tb_bandgap~.sch}
}

group A5 {
    fresh ; del V4 ; del V5
    set ref [undo_walk]
    fresh ; del V4 ; del V5
    netlist_here
    set got [undo_walk]
    check "A5 UNDO UNTIL NOTHING CHANGES AND REDO UNTIL NOTHING CHANGES after two Deletes and the netlist walk what they walk after the two Deletes alone (the instance counts met with no netlist; they show both steps; the same after the netlist)" \
        [list $ref [expr {[llength $ref] >= 7}] [expr {$got eq $ref}]] [list $ref 1 1]
}

# =============================================================================
# P  an old autosave file of another session beside the blocks
# =============================================================================
group P {
    fresh
    plant bandgap x1 ; plant bandgap_opamp M4
    set old [list bandgap~.sch bandgap_opamp~.sch]
    set sig0 [baksig $old]
    del V4
    set r [netlist_here]
    check "P1 AN OLD AUTOSAVE FILE OF ANOTHER SESSION BESIDE BOTH BLOCKS (the block's without its own block, that one's without a transistor), the bench edited, the netlist at the top: no card is left out ({raised; V4 at the netlist's top; the cards are as many as the reference's}; the same text; a warning of the walk)" \
        [list [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] == $::REF}]] [expr {$::lastblock eq $::REFBLOCK}] [said {ASE op cards:*}]] \
        {{0 0 1} 1 0}
    check "P2 and neither old file was read into the window, written or removed: both are on the disk as planted, to the time they were written (both there; the same size and time; where; V4 on the sheet; modified)" \
        [list [llength $sig0] [expr {[baksig $old] eq $sig0}] [at] [has V4] [xschem get modified]] \
        {2 1 {0 tb_bandgap.sch 0} 0 1}
}

# =============================================================================
# B  from inside the block, and from two levels down
# =============================================================================
group B {
    fresh
    plant bandgap x1 ; plant bandgap_opamp M4
    set old [list bandgap~.sch bandgap_opamp~.sch]
    set sig0 [baksig $old]
    del V4
    set bytes0 [bakbytes tb_bandgap]
    set here [down x1]
    set r [netlist_from_block]
    set back [at]
    check "B1 THE NETLIST ASKED FROM INSIDE THE BLOCK, the bench edited: it has every card, the window is back in the block, the old files beside the blocks are as planted ({raised; V4 at the netlist's top; the cards are as many as the reference's}; where before; after; the old files are the same)" \
        [list [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] == $::REF}]] $here $back [expr {[baksig $old] eq $sig0}]] \
        {{0 0 1} {1 bandgap.sch 1} {1 bandgap.sch 1} 1}
    set here [down x1]
    set r [netlist_from_block]
    set back [at]
    set w1 [up] ; set w0 [up]
    check "B2 THE SAME FROM TWO LEVELS DOWN, then the user's two steps up: every card; the bench is without V4, flagged, its autosave file byte for byte the one the Delete wrote; the old files as planted ({raised; V4 at the netlist's top; the cards are as many as the reference's}; where before; after; one up; two up; V4 on the sheet; modified; the bench's file is the same; the old files are the same)" \
        [list [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] == $::REF}]] $here $back $w1 $w0 [has V4] [xschem get modified] \
              [expr {$bytes0 ne {} && [bakbytes tb_bandgap] eq $bytes0}] [expr {[baksig $old] eq $sig0}]] \
        {{0 0 1} {2 bandgap_opamp.sch 1} {2 bandgap_opamp.sch 1} {1 bandgap.sch 1} {0 tb_bandgap.sch 0} 0 1 1 1}
}

# =============================================================================
# D  the DEVICE SET changed and not saved: a second block placed, then the first deleted
# =============================================================================
group D {
    foreach {tag door what} $DOORS {
        fresh
        xschem instance sky130_tests_ase/bandgap 900 -460 0 0 {name=x2}
        xschem unselect_all
        set r1 [$door]
        set a [list [lindex $r1 0] [expr {[lindex $r1 2] == 2 * $::REF}] [expr {[cards_of x1] == $::REF}] [expr {[cards_of x2] == $::REF}]]
        del x1
        set r2 [$door]
        set b [list [lindex $r2 0] [expr {[lindex $r2 2] == $::REF}] [cards_of x1] [expr {[cards_of x2] == $::REF}]]
        check "D1-$tag A SECOND BLOCK x2 PLACED AND NOT SAVED, then $what: the cards are those of the sheet on screen, the saved bench's for each of the two blocks; then x1 deleted: the cards are x2's alone ({raised; twice the reference; x1 has the reference's; x2 has them}; {raised; the reference's count; cards that name x1; x2 has them}; x1 on the sheet; x2; modified)" \
            [list $a $b [has x1] [has x2] [xschem get modified]] {{0 1 1 1} {0 1 0 1} 0 1 1}
    }
}

# =============================================================================
# H  the autosave write FAILS between two edits (the file made read-only: the stand-in
#    for a full disk or a quota)
# =============================================================================
group H {
    foreach {tag door what} $DOORS {
        fresh ; del V4
        set bak [file join $::LIB tb_bandgap schematic tb_bandgap~.sch]
        file attributes $bak -permissions 0444
        if {[file writable $bak]} {
            puts "skip: H1-$tag the autosave write made to fail (this user writes a read-only file, so the write cannot be made to fail this way)"
            file attributes $bak -permissions 0644
            continue
        }
        del V5
        set before [list [has V5] [regexp {name=V5\M} [bakbytes tb_bandgap]] [catch {xschem backup write} w] $w]
        set sig0 [baksig]
        set r [$door]
        set after [list [has V4] [has V5] [xschem get modified] [at]]
        xschem undo ; set u1 [list [has V4] [has V5]]
        xschem undo ; set u2 [list [has V4] [has V5]]
        xschem redo ; xschem redo
        set same [expr {[baksig] eq $sig0}]
        file attributes $bak -permissions 0644
        if {$tag eq {save}} {
            set exp {1 - 0}
            set told [string match {*Save the sheet first (File > Save)*} $::saveerr]
        } else {
            set exp {0 0 0}
            set told [said {ASE: no device OP save cards were added*Save the sheet (File > Save), then netlist again.*}]
        }
        check "H1-$tag THE BENCH'S AUTOSAVE FILE CANNOT BE WRITTEN (made read-only after the Delete of V4), then the Delete of V5, then $what: the walk does not start, so the sheet stays the user's: without V5, flagged; Undo brings V5 back and then V4; the file is as it was; the sentence names File > Save ({V5 on the sheet; V5 still in the file; `xschem backup write` raised; its answer} before; {raised; V5 at the netlist's top; cards}; {V4 on the sheet; V5; modified; where}; {V4; V5} after one Undo; after two; the file is the same; the sentence)" \
            [list $before $r $after $u1 $u2 $same $told] \
            [list {0 1 0 0} $exp {0 0 1 {0 tb_bandgap.sch 0}} {0 1} {1 1} 1 1]
    }
    # ASE-L's own trip from inside an edited block asks the same answer (the highlight door
    # makes it; a netlist from there is refused before it, issue 1937)
    fresh ; down x1 ; xschem set readonly 0 ; del c2
    set bak [file join $::LIB bandgap schematic bandgap~.sch]
    file attributes $bak -permissions 0444
    if {[file writable $bak]} {
        puts "skip: H3 the trip from an edited block with the autosave write made to fail (this user writes a read-only file)"
        file attributes $bak -permissions 0644
    } else {
        del C1
        set sig0 [baksig]
        set here [at]
        set rc [catch {ase::with_design_current $::TOP [list xschem get currsch]} msg]
        set same [expr {[baksig] eq $sig0}]
        file attributes $bak -permissions 0644
        puts "note: the trip's own refusal as raised: $msg"
        check "H3 THE TRIP UP TO THE DESIGN FROM AN EDITED BLOCK WHOSE AUTOSAVE FILE CANNOT BE WRITTEN (read-only after the Delete of c2, then the Delete of C1): refused before it moves, naming File > Save; both Deletes stay on the sheet (raised; names File > Save; says `press this again` and no word about a netlist; where before; after; c2 on the sheet; C1; modified; the file is the same)" \
            [list $rc [expr {[string first {(File > Save)} $msg] >= 0}] [expr {[string first {press this again} $msg] >= 0 && ![regexp -nocase {netlist} $msg]}] $here [at] [has c2] [has C1] [xschem get modified] $same] \
            {1 1 1 {1 bandgap.sch 0} {1 bandgap.sch 0} 0 0 1 1}
    }
    xschem set_modify 0
    # the write that works answers 1, and the walk then runs: the reference of the rows above
    fresh ; del V4 ; del V5
    set w [xschem backup write]
    set r [door_recreate]
    check "H2 THE SAME TWO DELETES WITH THE FILE WRITABLE: `xschem backup write` answers 1 and the netlist has every card ({the answer}; {raised; V5 at the netlist's top; the cards are as many as the reference's}; V5 on the sheet; V5 in the file)" \
        [list $w [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] == $::REF}]] [has V5] [regexp {name=V5\M} [bakbytes tb_bandgap]]] {1 {0 0 1} 0 0}
}

# =============================================================================
# N  a netlist written WITHOUT the cards says so where the session window can show it
#    (third pass, the second reader's second look): the reason is kept for the design's
#    sheet until a netlist of it has its cards
# =============================================================================
group N {
    set have [llength [info procs ::ase::op_cards_unsaved_why]]
    check "N0 ase::op_cards_unsaved_why is there" $have 1
    if {!$have} return
    fresh
    netlist_here
    set clean [ase::op_cards_unsaved_why $TOP]
    del V4
    set bak [file join $::LIB tb_bandgap schematic tb_bandgap~.sch]
    file attributes $bak -permissions 0444
    if {[file writable $bak]} {
        puts "skip: N1 the reason kept after a netlist without cards (this user writes a read-only file)"
        file attributes $bak -permissions 0644
    } else {
        del V5
        netlist_here
        set why [ase::op_cards_unsaved_why $TOP]
        set told [expr {$why ne {} && [lsearch -exact $::said0 $why] >= 0}]
        file attributes $bak -permissions 0644
        catch {xschem save}
        set r [netlist_here]
        check "N1 AFTER A NETLIST WRITTEN WITHOUT THE CARDS (the autosave write made to fail) the reason is kept for the design's sheet, in one sentence that says why, what will read blank and the cure; a saved bench has none; after File > Save and the next netlist, which has its cards, it is gone (the reason of the saved bench; names the sheet; says the OP values read blank; names File > Save; it is what the Command window was told; {raised; the cards are as many as the reference's} after the Save; the reason then)" \
            [list $clean [expr {[string first {tb_bandgap.sch} $why] >= 0}] [expr {[string first {blank} $why] >= 0}] \
                  [expr {[string first {Save the sheet (File > Save), then netlist again.} $why] >= 0}] $told \
                  [list [lindex $r 0] [expr {[lindex $r 2] == $::REF}]] [ase::op_cards_unsaved_why $TOP]] \
            {{} 1 1 1 1 {0 1} {}}
        file copy -force [file join $WS sky130_tests_ase tb_bandgap schematic tb_bandgap.sch] $TOP
    }
}
# with a display: the session window shows that reason over its status bar, through a run
# and after it, and takes it down at the netlist that has its cards
proc seen {w} {
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return NOT-SHOWN }
    set top [winfo toplevel $w]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-ITS-WINDOW }
    if {[winfo rooty $w] < 0 || [winfo rooty $w] + [winfo height $w] > [winfo screenheight $w]} { return OFF-SCREEN }
    if {[winfo rootx $w] < 0 || [winfo rootx $w] + [winfo width $w] > [winfo screenwidth $w]} { return OFF-SCREEN }
    if {[winfo reqwidth $w] > [winfo width $top]} { return NOT-WRAPPED }
    return [$w cget -text]
}
if {![info exists ::has_x] || [info commands winfo] eq {}} {
    puts "skip: N2 the session window shows the reason over its status bar (it needs the session window: no display on this arm)"
} else {
    group N2 {
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
        set fd [open [file join $mlib bench schematic bench.sch] w]
        puts $fd "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {mlib/mblk} 500 0 0 0 {name=x1}\nC {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}\nC {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        close $fd
        set fd [open [file join $mlib mblk schematic mblk.sch] w]
        puts $fd "$head\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin} 100 -30 0 0 {name=l3 lab=A}\nC {devices/lab_pin} 100 30 0 0 {name=l4 lab=B}"
        close $fd
        set fd [open [file join $mlib mblk symbol mblk.sym] w]
        puts $fd "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
        close $fd
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        xschem set readonly 0
        del l2
        set bak [file join $mlib bench schematic bench~.sch]
        file attributes $bak -permissions 0444
        del l6
        set nl [ase::ui::do_netlist_recreate $gkey]
        update
        set a [seen $gtop.why]
        set sa [$gtop.status.stat cget -text]
        # what a run does to the status: it starts, it ends well
        ase::ui::set_status $gkey running ; update ; set b [seen $gtop.why]
        ase::ui::set_status $gkey ok ; update ; set c [seen $gtop.why]
        set sc [$gtop.status.stat cget -text]
        file attributes $bak -permissions 0644
        catch {xschem save}
        set nl2 [ase::ui::do_netlist_recreate $gkey]
        update
        set d [seen $gtop.why]
        check "N2 THE SESSION WINDOW AFTER A NETLIST WRITTEN WITHOUT THE CARDS (Recreate, the autosave write made to fail): the netlist is written and the status is not an error; the reason stands over the status bar, whole, wrapped and on screen; it stands while a run is under way and after the run has ended well; after File > Save and the next netlist it is gone (screen; a netlist was written; the status; the line says the cards are missing; says the OP values read blank; names File > Save; the same line while running; after the run, with its status; a netlist after the Save; the line then)" \
            [list "[winfo screenwidth .]x[winfo screenheight .]" [expr {$nl ne {} && [file exists $nl]}] $sa [expr {[string first {without the cards} $a] >= 0}] \
                  [expr {[string first {blank} $a] >= 0}] [expr {[string first {(File > Save)} $a] >= 0}] [expr {$b eq $a}] [list [expr {$c eq $a}] $sc] \
                  [expr {$nl2 ne {}}] $d] \
            [list "[winfo screenwidth .]x[winfo screenheight .]" 1 {Status: Ready} 1 1 1 1 {1 {Status: Ready}} 1 NOT-SHOWN]
        # N3 (fourth pass): the notice is no refusal. A door that merely works leaves the status
        # of the run alone, with the notice standing as without it. {word; colour} after each.
        proc wc {} { global gtop ; update ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
        proc three {} {
            global gkey
            set out {}
            ase::ui::set_status $gkey running ; set a [wc]
            catch {ase::ui::view_netlist $gkey} ; lappend out [list $a [wc]] ; catch {destroy $::viewdata_w}
            ase::ui::set_status $gkey fail ; set a [wc]
            catch {ase::ui::view_netlist $gkey} ; lappend out [list $a [wc]] ; catch {destroy $::viewdata_w}
            ase::ui::set_status $gkey ok ; set a [wc]
            catch {ase::ui::do_netlist_recreate $gkey} ; lappend out [list $a [wc]]
            return $out
        }
        set without [three]
        ase::ui::set_status $gkey idle
        del l1
        file attributes $bak -permissions 0444
        del l5
        ase::ui::do_netlist_recreate $gkey
        update
        set stands [expr {[string first {without the cards} [seen $gtop.why]] >= 0}]
        set with [three]
        set still [expr {[string first {without the cards} [seen $gtop.why]] >= 0}]
        file attributes $bak -permissions 0644
        set same {}
        foreach x $without { lappend same [expr {[lindex $x 0] eq [lindex $x 1]}] }
        check "N3 THE NOTICE IS NO REFUSAL: Netlist > Display while a run is under way, Display after a run that failed, Recreate after a run that ended well: each leaves the word and the colour of the status as the run set them, with the notice standing as without it ({before; after} of the three steps without the notice are equal; the notice stands; the three steps with it give what they give without it; the notice still stands)" \
            [list $same $stands [expr {$with eq $without}] $still] {{1 1 1} 1 1 1}
        if {$with ne $without} { puts "note: N3 without the notice: $without" ; puts "note: N3 with the notice: $with" }
        xschem set_modify 0
    }
}

# =============================================================================
# X  what is still refused: the autosave off
# =============================================================================
group X {
    fresh ; del V4
    set ::autosave_backup 0
    set sig0 [baksig]
    set r [netlist_here]
    check "X1 THE AUTOSAVE SWITCHED OFF AFTER THE EDIT, the netlist at the top: the netlist is written, of the bench as seen; the cards are not collected, and the Command window says so once, names File > Save and says the netlist was written ({raised; V4 at the netlist's top; cards}; the sentence; it names File > Save; it says the netlist was written; the older sentence about blocks never touched)" \
        [list $r [said {ASE: no device OP save cards were added*}] [said {*Save the sheet (File > Save), then netlist again.*}] \
              [said {*The netlist was written, without the cards: after a run from it the OP values*read blank.*}] [said {*ancestor cells you never touched*}]] \
        {{0 0 0} 1 1 1 0}
    check "X1 nothing of the sheet moved: at the top, V4 off the sheet, flagged, the autosave files as they were (where; V4 on the sheet; modified; the files are the same)" \
        [list [at] [has V4] [xschem get modified] [expr {[baksig] eq $sig0}]] {{0 tb_bandgap.sch 0} 0 1 1}
    catch {xschem save}
    set r [netlist_here]
    check "X2 THE SENTENCE'S CURE FOLLOWED, File > Save and the netlist again, the autosave still off: the netlist has every card ({raised; V4 at the netlist's top; the cards are as many as the reference's}; modified; V4 in the bench's file)" \
        [list [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] == $::REF}]] [xschem get modified] [regexp {name=V4\M} [rbin $TOP]]] \
        {{0 0 1} 0 0}
    set ::autosave_backup 1
    # the bench of the library copy as the tree has it, for the rows below
    file copy -force [file join $WS sky130_tests_ase tb_bandgap schematic tb_bandgap.sch] $TOP
}

# =============================================================================
# S  the OP annotation switch and the selection
# =============================================================================
group S {
    fresh
    xschem set annot_show 1
    del V4
    xschem select instance [idx V5]
    set a [list [xschem get annot_show] [xschem get lastsel]]
    set r [netlist_here]
    check "S1 THE OP ANNOTATION SWITCHED ON, V5 SELECTED, an unsaved Delete of V4, the netlist at the top: after it the switch is on and V5 is selected, as before ({switch; selected} before; {raised; V4 at the netlist's top; the cards are as many as the reference's}; {switch; selected} after; V5 is the one)" \
        [list $a [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] == $::REF}]] [list [xschem get annot_show] [xschem get lastsel]] \
              [expr {[string trim [xschem selected_set] "{} "] eq {V5}}]] \
        {{1 1} {0 0 1} {1 1} 1}
    xschem set annot_show 0
    xschem unselect_all
    fresh
    xschem set annot_show 1
    del V4
    set rc [catch {op_annot::save_cards} blk]
    check "S2 THE SAME SWITCH ACROSS THE WALK ITSELF, as Simulation > Graphs > Create device OP .save file runs it (op_annot::save_cards) on the edited bench: the switch is on after it, the edit is kept (raised; the switch; V4 on the sheet; modified)" \
        [list $rc [xschem get annot_show] [has V4] [xschem get modified]] {0 1 0 1}
    xschem set annot_show 0
}

# nothing of the suite is left beside the fixture
fresh
check "E1 no autosave file stands in the library copy" [baks] {}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
