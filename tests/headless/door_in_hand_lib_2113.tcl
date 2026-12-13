# door_in_hand_lib_2113.tcl -- what the four suites of issues 2113 to 2116 share
# (test_move_given_up_at_quit_and_way_up_2113.tcl,
# test_wire_or_line_begun_given_up_at_way_up_2114.tcl,
# test_wire_and_line_give_each_other_up_2115.tcl,
# test_way_up_answered_after_another_tab_2116.tcl). Sourced after scratch.tcl,
# way_down_fixture_1956.tcl (the bench tb: V1, RD, R1, x1 of blk and their labels, three wires;
# the block blk: R1 with a wire on each pin) and in_hand_keys_2005.tcl (the keys and the mouse
# of the user's form). Not a suite of its own.

# the pointer moved with Button-1 held: what a drag follows
proc motion {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 256 }
# the wires of the sheet, sorted; a wire of length zero shows as x,y,x,y
proc wl {} {
    set o {} ; set n [xschem get wires]
    for {set i 0} {$i < $n} {incr i} { lappend o [join [xschem wire_coord $i] ,] }
    return [lsort $o]
}
proc at_of {nm} { if {[catch {xschem instance_coord $nm} c]} { return GONE } ; return [lrange $c 2 3] }
# the sheet as a designer sees it: devices, every wire, where R1 is, the texts, the lines
proc sheet {} { list [xschem get instances] [wl] [at_of R1] [xschem get texts] [xschem get lines [xschem get rectcolor]] }
proc titled {} { list [xschem get modified] [file exists $::TBB] }
proc bak {} { if {[file exists $::TBB]} { return [rbin $::TBB] } ; return nofile }
# a cell's file on disk: where R1 stands in it, and how many wire lines it holds
proc infile_r1 {f} {
    if {![regexp -line {^C \{devices/res(?:\.sym)?\} (\S+) (\S+) \S+ \S+ \{name=R1 } [rbin $f] -> x y]} { return NOR1 }
    return [list $x $y]
}
proc infile_n {f} { regexp -all -line {^N } [rbin $f] }
proc put_back {f bytes} { set fd [open $f w] ; fconfigure $fd -translation binary ; puts -nonewline $fd $bytes ; close $fd }
# a move or a copy is under way
proc under_way {} { expr {([xschem get ui_state] & (32 | 64)) != 0} }
# A MOVE UNDER WAY TOGETHER WITH A WIRE, A LINE OR A SHAPE BEGUN. Since issue 2259 no key, menu
# entry or toolbar button makes that state: the key of a drawing command gives a move under
# way up, and the door of a move gives a drawing begun up. A script still reaches it, by the
# form of the move that takes a place and is no door of the rule: what is selected is picked
# up where the pointer is, with the wires on its pins, as the key `m` of the user's form picks
# it up. The suites that are about that state (Escape, Quit and the way up with both under
# way) make it so: the device clicked, the drawing begun by its key, then this.
proc move_by_script {} {
    xschem move_objects start [xschem get mousex_snap] [xschem get mousey_snap] kissing stretch
    update idletasks
}
# The same state with a COPY: no form of a script begins a copy that hangs on the pointer, so
# the key `c` is pressed past the gates (the suites' own construction seam).
proc copy_past_the_gates {} {
    xschem test_gate_bypass 1
    key 99
    xschem test_gate_bypass 0
}
# what the Command window was told (the stand-in ends with `return`), and the status line
if {[llength [info procs ciw_echo]]} { rename ciw_echo ciw_echo_door_lib }
proc ciw_echo {line {tag {}}} { lappend ::CIW $line ; return }
set CIW {}
proc told {{pat {*given up*}}} { set n 0 ; foreach l $::CIW { if {[string match $pat $l]} { incr n } } ; return $n }
proc line {} { xschem get statusmsg }
# the box `Ask Save`: counted, answered with ::ANSWER (yes, no, or {} for Cancel and the corner)
rename ask_save ask_save_door_lib
proc ask_save {args} { incr ::ASKED ; lappend ::ASKED_WORDS [lindex $args 0] ; return $::ANSWER }
set ASKED 0 ; set ASKED_WORDS {} ; set ANSWER {}
proc begin_case {} {
    start
    set ::CIW {} ; set ::ASKED 0 ; set ::ASKED_WORDS {} ; set ::ANSWER {}
    # the status line of the case before is taken down (a held line stands until a click)
    xschem statusmsg {idle}
}
# the stand-ins off again, before the fixture's `finish`
proc door_lib_end {} {
    rename ask_save {} ; rename ask_save_door_lib ask_save
    rename ciw_echo {}
    if {[llength [info procs ciw_echo_door_lib]]} { rename ciw_echo_door_lib ciw_echo }
}
# the session log of this xschem, {} under --nolog; its size; the lines gained since a size
proc logfile {} { if {[catch {xschem get actionlog_filename} f]} { return {} } ; return $f }
proc logsize {} { set f [logfile] ; if {$f eq {} || ![file exists $f]} { return 0 } ; file size $f }
proc loggained {n0} {
    set f [logfile] ; if {$f eq {} || ![file exists $f]} { return {} }
    set fd [open $f r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split [string trimright $t \n] \n] { if {$l ne {} && ![string match {#*} $l]} { lappend o $l } }
    return $o
}
