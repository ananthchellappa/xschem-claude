# test_wire_and_line_give_each_other_up_2115.tcl -- issue 2115: `w` pressed with a line begun
# gives the line up, and Shift-L pressed with a wire begun gives the wire up, as every other
# pair of drawing commands does (doc/claude/issues/2115-*.md; the card
# `w-with-a-line-begun-and-shift-l-with-a-wire-begun-leave-both-hanging`, option
# `give-up-first`).
#
# The user's steps: Shift-L and one click: a line hangs on the pointer. `w`: the line was not
# given up; two clicks then put down a piece of wire, and both a wire and a line were in hand.
# The mirror: `w`, one click, Shift-L, two clicks. Now every arm of the wire command and of the
# line command calls leave_other_draw_for() (src/callback.c), beside the gates the other pairs
# have: the teardown is abort_wire_line_command(), one held sentence names what went.
#
#   A*  Shift-L, a click, `w`, two clicks: the line is given up at the `w`, a piece of wire is
#       put down, only the wire is in hand; one Escape lets it go. The sentence.
#   B*  the mirror: `w`, a click, Shift-L, two clicks
#   C*  with `infix_interface` on (the command starts at the key)
#   M*  the menu's commands (Tools > Insert wire: `xschem wire`; Insert line: `xschem line`),
#       `xschem wire gui`, `xschem line gui`, `xschem snap_wire`, and the key `s` (the snap
#       wire of the user's form)
#   R*  a piece already put down stays; the undo list holds the pieces and no step of what was
#       given up
#   P*  a device selected before stays selected
#   N*  every gate names what went: a line given up by `r`, Shift-P, the Descend pick or a
#       symbol is called a line, a wire a wire
#   G*  the session log (with --logdir): the session's lines given again leave its sheet
#   K*  what is as before: `w` with a wire begun and Shift-L with a line begun go on with their
#       own run; a command of the other kind that only waits for its click is replaced with
#       no word
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name wire_and_line_give_each_other_up_2115
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

set LAY [xschem get rectcolor]
proc wkey {} { key 119 }
proc Lkey {} { key 76 1 }
proc point {x y} { hover $x $y ; clickat $x $y }
proc drawn {} { list [xschem get wires] [xschem get lines $::LAY] }
# what hangs on the pointer: {a wire} {a line}
proc inhand {} { list [bit 1] [bit 4] }

# a command begun: in the user's form its key and one click; with infix_interface on the key
# alone, at the pointer. Then the pointer moved: it hangs on the pointer, nothing is put down
proc begun {key infix} {
    if {$infix} { hover 600 -300 ; $key ; hover 650 -300 } else { $key ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300 }
}
# one piece put down by the command pressed last, the next still in hand
proc piece {infix} {
    if {$infix} { point 900 -300 ; hover 900 -250 } else { hover 800 -300 ; clickat 800 -300 ; point 900 -300 ; hover 900 -250 }
}
foreach infix {0 1} {
    set how [expr {$infix ? {(infix_interface on: the command starts at the key)} : {(the user's form: the command starts at the first click)}}]
    foreach {c first second gone kept word} {
        A Lkey wkey 4 1 {Wire: in-progress line abandoned}
        B wkey Lkey 1 4 {Line: in-progress wire abandoned}
    } {
        if {$infix} { set c [expr {$c eq {A} ? {C} : {D}}] }
        set fn [expr {$gone == 4 ? {a line} : {a wire}}]
        set sn [expr {$kept == 4 ? {line} : {wire}}]
        set sk [expr {$second eq {wkey} ? {`w`} : {Shift-L}}]
        group $c {
            begin_case
            set ::infix_interface $infix
            set d0 [drawn]
            begun $first $infix
            set was [list [bit $gone] [bit $kept]]
            $second
            check "${c}1 $how $fn begun and hanging on the pointer, then $sk: it is given up, nothing was put down" \
                [list $was [bit $gone] [drawn]] [list {1 0} 0 $d0]
            check "${c}2 the status line says what went" [line] $word
            piece $infix
            set d1 [expr {$kept == 1 ? [list [expr {[lindex $d0 0] + 1}] [lindex $d0 1]] : [list [lindex $d0 0] [expr {[lindex $d0 1] + 1}]]}]
            check "${c}3 the clicks that follow put down one piece of $sn, and only a $sn is in hand" \
                [list [drawn] [bit $kept] [bit $gone]] [list $d1 1 0]
            esc
            check "${c}4 one Escape: nothing is in hand" [inhand] {0 0}
            esc
            hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300
            check "${c}5 a second Escape and a click: nothing more is drawn, nothing is in hand" \
                [list [drawn] [inhand]] [list $d1 {0 0}]
            xschem unselect_all ; xschem set_modify 0
        }
    }
}
set ::infix_interface 0

group M {
    foreach {k cmd begun_by gone word} {
        1 {xschem wire}      Lkey 4 {Wire: in-progress line abandoned}
        2 {xschem wire gui}  Lkey 4 {Wire: in-progress line abandoned}
        3 {xschem snap_wire} Lkey 4 {Snap wire: in-progress line abandoned}
        4 {xschem line}      wkey 1 {Line: in-progress wire abandoned}
        5 {xschem line gui}  wkey 1 {Line: in-progress wire abandoned}
        6 {key 115}          Lkey 4 {Snap wire: in-progress line abandoned}
    } {
        begin_case
        set d0 [drawn]
        $begun_by ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
        set was [bit $gone]
        eval $cmd
        set name [expr {$cmd eq {key 115} ? {the key s (the snap wire in the user's form)} : "`$cmd`"}]
        check "M$k [expr {$gone == 4 ? {a line} : {a wire}}] begun, then $name: it is given up with its word, nothing was put down, and the new command waits for its click" \
            [list $was [bit $gone] [line] [drawn] [expr {$cmd eq {key 115} ? 1 : [bit 65536]}]] [list 1 0 $word $d0 1]
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
}

group R {
    # a piece of line already put down stays, and the undo list holds the pieces alone
    begin_case
    set d0 [drawn]
    Lkey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 700 -250
    wkey
    hover 800 -300 ; clickat 800 -300 ; point 900 -300 ; hover 900 -250
    check "R1 a piece of line put down and the next in hand, `w`, two clicks: the piece of line stays, a piece of wire is put down, only the wire is in hand" \
        [list [drawn] [inhand]] [list [list [expr {[lindex $d0 0] + 1}] [expr {[lindex $d0 1] + 1}]] {1 0}]
    esc ; esc
    set walk {}
    foreach k {ukey ukey ukey} { $k ; lappend walk [drawn] }
    check "R2 Escape, then `u` three times: the piece of wire, the piece of line, nothing: what was given up left no step" \
        $walk [list [list [lindex $d0 0] [expr {[lindex $d0 1] + 1}]] $d0 $d0]
    xschem unselect_all ; xschem set_modify 0
}

group P {
    begin_case
    xschem select instance [idx RD]
    Lkey ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
    if {[selnames] eq {}} { xschem select instance [idx RD] }
    set sel0 [selnames]
    wkey
    check "P1 RD selected, a line begun, `w`: the line is given up and what was selected is still selected" \
        [list $sel0 [bit 4] [expr {[selnames] eq $sel0}] [has RD]] {RD 0 1 1}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

group K {
    begin_case
    set d0 [drawn]
    wkey ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
    xschem statusmsg {idle}
    wkey
    check "K1 (as before) `w` with a wire begun: the wire is not given up, nothing is said of a give-up" \
        [list [inhand] [string match {*abandoned*} [line]]] {{1 0} 0}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
    begin_case
    set d0 [drawn]
    Lkey ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
    xschem statusmsg {idle}
    Lkey
    check "K2 (as before) Shift-L with a line begun: the line is not given up, nothing is said of a give-up" \
        [list [inhand] [string match {*abandoned*} [line]]] {{0 1} 0}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
    begin_case
    set d0 [drawn]
    Lkey
    xschem statusmsg {idle}
    wkey
    hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 700 -250
    check "K3 (as before) Shift-L that only waits for its click, then `w`: no word; the clicks draw a wire, and no line" \
        [list [drawn] [inhand]] [list [list [expr {[lindex $d0 0] + 1}] [lindex $d0 1]] {1 0}]
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

# EVERY GATE NAMES WHAT WENT: the older gates said `wire` for a line too
group N {
    foreach {k begun_by gate word} {
        1 Lkey {key 114}            {Rectangle: in-progress line abandoned}
        2 wkey {key 114}            {Rectangle: in-progress wire abandoned}
        3 Lkey {key 80 1}           {Polygon: in-progress line abandoned}
        4 Lkey {xschem descend_pick} {Descend: in-progress line abandoned -- click the instance to descend into (ESC to cancel)}
        5 wkey {xschem descend_pick} {Descend: in-progress wire abandoned -- click the instance to descend into (ESC to cancel)}
        6 Lkey {xschem place_symbol devices/res.sym} {Insert symbol: in-progress line abandoned}
    } {
        begin_case
        set d0 [drawn]
        $begun_by ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
        set was [inhand]
        eval $gate
        set said [line]
        check "N$k [expr {$begun_by eq {Lkey} ? {a line} : {a wire}}] begun, then `$gate`: it is given up, nothing was put down, and the gate names what went" \
            [list [expr {$was ne {0 0}}] [inhand] [drawn] $said] [list 1 {0 0} $d0 $word]
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
    # the line command resting (a piece put down, Escape once: the command stays for the next line)
    begin_case
    Lkey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 700 -250 ; esc
    set was [list [inhand] [xschem get last_command]]
    xschem statusmsg {idle}
    key 114
    # issue 2206 turned this row: it held `Rectangle: in-progress line abandoned`, said over a
    # command that only rested. Nothing was in progress, and nothing is said of it now; a line
    # BEGUN is still named (row N1). Rows of test_resting_command_not_in_progress_2206.tcl.
    check "N7 the line command resting after a piece (one Escape), then `r`: nothing was in progress and no `abandoned` sentence is said; the line command is off" \
        [list $was [string match {*abandoned*} [line]] [xschem get last_command]] [list {{0 0} 4} 0 0]
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

group G {
    if {[logfile] eq {}} {
        puts "skip: G rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        foreach {k first second} {1 Lkey wkey 2 wkey Lkey} {
            begin_case
            set d0 [drawn]
            set n0 [logsize]
            begun $first 0
            $second
            piece 0
            esc ; esc
            set sess [drawn]
            set lines [loggained $n0]
            begin_case
            foreach l $lines { if {[string match {xschem *} $l] && ![string match {xschem exit*} $l]} { catch {uplevel #0 $l} } }
            esc ; esc
            check "G$k one command begun, the other pressed, a piece put down, Escape: the session's lines given again on the saved bench leave the session's sheet, the one piece (the lines: $lines)" \
                [list [expr {$sess ne $d0}] [expr {[drawn] eq $sess}]] {1 1}
            xschem unselect_all ; xschem set_modify 0
        }
    }
}

door_lib_end
finish
