# test_resting_command_not_in_progress_2206.tcl -- issue 2206: a wire or line command that only
# rests is not called `in-progress` by the command pressed next
# (doc/claude/issues/2206-*.md; the card
# `a-wire-or-line-command-that-only-rests-is-called-in-progress-by-every-other-command`,
# option `quiet`; issue 0389 was the first place it was written down).
#
# The user's steps: Shift-L, two clicks (a piece of line is put down), Escape once: nothing
# hangs on the pointer, the line command stays on for the next line. Then `r`: the status line
# read `Rectangle: in-progress line abandoned`, and nothing was in progress. The same at
# Shift-P, at Insert symbol, at the Descend pick and at every other command that comes through
# leave_wire_draw_for() (src/scheduler.c), and for the wire command left resting by the double
# click that ends a wire. Now the resting command goes off as before (its next click would
# start a wire under the new command) and nothing is said of it. The same for a command that
# only WAITS for its first click (`w` or Shift-L pressed, or the menu, and no click made): the
# ruling on the second reading of the item; `u` there says no word of a line either.
#
#   R*  the line command resting, then each door: no `abandoned` sentence, the command is off
#   W*  the wire command resting (a wire ended by a double click), then each door
#   N*  the user's next action: the clicks belong to the new command, nothing of the old one
#   K*  what is kept: a line or a wire BEGUN is named as before
#   P*  a command that only WAITS for its first click (its key or the menu): silent too
#   KD* the one thing kept at every door: a wire or a line BEGUN is named
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R12-U-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name resting_command_not_in_progress_2206
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set LAY [xschem get rectcolor]
proc wkey {} { key 119 }
proc Lkey {} { key 76 1 }
proc point {x y} { hover $x $y ; clickat $x $y }
proc drawn {} { list [xschem get wires] [xschem get lines $::LAY] [xschem get rects $::LAY] }
# a wire or a line hangs on the pointer; the command that is on (0 none, 1 wire, 4 line)
proc begun {} { list [bit 1] [bit 4] }
proc cmd_on {} { xschem get last_command }
proc said_abandoned {} { string match {*abandoned*} [line] }
# the line command resting: a piece put down, one Escape (the command stays for the next line)
proc rest_line {} { Lkey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 700 -250 ; esc }
# the wire command resting: a piece ended by a double click
proc rest_wire {} {
    wkey ; hover 600 -300 ; clickat 600 -300 ; hover 700 -300
    lassign [scr 700 -300] px py ; set ::LAST [list $px $py]
    xschem callback .drw 4 $px $py 0 1 0 0 ; xschem callback .drw 5 $px $py 0 1 0 256
    xschem callback .drw -3 $px $py 0 1 0 0 ; xschem callback .drw 5 $px $py 0 1 0 256
    update idletasks
    hover 720 -250
}
set PLAIN {Descend: click the instance to descend into (ESC to cancel)}
# the form that the key `t` asks, answered at once
rename enter_text enter_text_2206
proc enter_text {args} { set ::tctx::retval hello ; set ::props {} ; return }

foreach {g rest kind on} {R rest_line line 4 W rest_wire wire 1} {
    group $g {
        set k 0
        foreach {door what} {
            {key 114}                            {`r` (Rectangle)}
            {key 80 1}                           {Shift-P (Polygon)}
            {xschem place_symbol devices/res.sym} {Insert symbol (`xschem place_symbol devices/res.sym`)}
            {xschem arc}                         {the Arc command (`xschem arc`)}
            {hover 600 -200 ; key 116}           {`t` (a text)}
            {xschem net_label 0}                 {a net label (`xschem net_label 0`)}
        } {
            incr k
            begin_case
            $rest
            set was [list [begun] [cmd_on]]
            xschem statusmsg {idle}
            eval $door
            check "$g$k the $kind command resting (a piece put down, nothing on the pointer), then $what: nothing was in progress and no `abandoned` sentence is said, in the status line or in the Command window; the $kind command is off" \
                [list $was [said_abandoned] [told {*abandoned*}] [begun] [cmd_on]] [list [list {0 0} $on] 0 0 {0 0} 0]
            esc ; esc
            xschem unselect_all ; xschem set_modify 0
        }
        begin_case
        $rest
        set was [list [begun] [cmd_on]]
        xschem statusmsg {idle}
        xschem descend_pick
        check "${g}7 the $kind command resting, then the Descend pick: the prompt is the plain one, with no `in-progress $kind abandoned`; the $kind command is off" \
            [list $was [line] [begun] [cmd_on]] [list [list {0 0} $on] $::PLAIN {0 0} 0]
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
}

# the user's next action: the new command has the clicks
group N {
    begin_case
    rest_line
    set d0 [drawn]
    key 114
    hover 800 -100 ; clickat 800 -100 ; hover 900 0 ; clickat 900 0 ; hover 950 50
    check "N1 the line command resting, `r`, two clicks: one rectangle is drawn, and no line and no wire" \
        [drawn] [list [lindex $d0 0] [lindex $d0 1] [expr {[lindex $d0 2] + 1}]]
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
    begin_case
    rest_wire
    set d0 [drawn]
    key 114
    hover 800 -100 ; clickat 800 -100 ; hover 900 0 ; clickat 900 0 ; hover 950 50
    check "N2 the wire command resting, `r`, two clicks: one rectangle is drawn, and no wire and no line" \
        [drawn] [list [lindex $d0 0] [lindex $d0 1] [expr {[lindex $d0 2] + 1}]]
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

# what is kept: something BEGUN is named
group K {
    foreach {k key kind door word} {
        1 Lkey line {key 114}             {Rectangle: in-progress line abandoned}
        2 wkey wire {key 114}             {Rectangle: in-progress wire abandoned}
        3 Lkey line {xschem descend_pick} {Descend: in-progress line abandoned -- click the instance to descend into (ESC to cancel)}
        4 wkey wire {xschem place_symbol devices/res.sym} {Insert symbol: in-progress wire abandoned}
    } {
        begin_case
        $key ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
        set was [begun]
        xschem statusmsg {idle}
        eval $door
        check "K$k (kept) a $kind BEGUN (its key, one click, the rubber on the pointer), then `$door`: it is given up and the sentence names it" \
            [list [expr {$was ne {0 0}}] [begun] [line]] [list 1 {0 0} $word]
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
}

# as before: the wire command pressed over a resting line command says nothing (issue 2115's gate
# asks for a line BEGUN), and the clicks draw a wire
group K {
    begin_case
    rest_line
    set d0 [drawn]
    xschem statusmsg {idle}
    wkey
    set said [said_abandoned]
    hover 800 -100 ; clickat 800 -100 ; hover 900 -100 ; clickat 900 -100 ; hover 900 -50
    check "K5 (as before) the line command resting, then `w` and two clicks: no `abandoned` sentence; a piece of wire is drawn and no line" \
        [list $said [drawn]] [list 0 [list [expr {[lindex $d0 0] + 1}] [lindex $d0 1] [lindex $d0 2]]]
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

# a command that only WAITS for its first click (armed by its key or from the menu; no click
# made, no rubber on the pointer): nothing is begun, so it goes off with no sentence, as a
# command that rests (the ruling on the second reading of the item; rows P1 and P2 said the
# sentence before it)
group P {
    set k 0
    foreach {arm kind} {Lkey line wkey wire {catch {xschem line}} line {catch {xschem wire}} wire {catch {xschem snap_wire}} {snap wire}} {
        foreach {door what} {
            {key 114}                             {`r` (Rectangle)}
            {key 80 1}                            {Shift-P (Polygon)}
            {xschem place_symbol devices/res.sym} {Insert symbol}
        } {
            incr k
            begin_case
            eval $arm
            set was [list [begun] [bit 65536]]
            xschem statusmsg {idle}
            eval $door
            check "P$k the $kind command armed (`$arm`) and no click made (it waits for its first click), then $what: no `abandoned` sentence, in the status line or in the Command window; no wire and no line is begun" \
                [list $was [said_abandoned] [told {*abandoned*}] [begun]] [list {{0 0} 1} 0 0 {0 0}]
            esc ; esc
            xschem unselect_all ; xschem set_modify 0
        }
    }
    foreach {arm kind} {Lkey line wkey wire} {
        incr k
        begin_case
        eval $arm
        xschem statusmsg {idle}
        xschem descend_pick
        check "P$k the $kind command waiting for its first click, then the Descend pick: the prompt is the plain one" [line] $::PLAIN
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
        incr k
        begin_case
        eval $arm
        set was [bit 65536]
        xschem statusmsg {idle}
        ukey
        check "P$k the $kind command waiting for its first click, then `u`: the command goes off and no `in-progress` sentence is said" \
            [list $was [said_abandoned] [bit 65536] [begun]] {1 0 0 {0 0}}
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
    begin_case
    wkey
    set d0 [drawn]
    key 114
    hover 800 -100 ; clickat 800 -100 ; hover 900 0 ; clickat 900 0 ; hover 950 50
    check "P[incr k] the wire command waiting, `r`, two clicks: one rectangle is drawn, and no wire and no line" \
        [drawn] [list [lindex $d0 0] [lindex $d0 1] [expr {[lindex $d0 2] + 1}]]
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

# the one thing the rule must not lose: a wire or a line BEGUN keeps its sentence at every door
group KD {
    set k 0
    foreach {arm kind} {Lkey line wkey wire {catch {xschem snap_wire}} wire} {
        foreach door {
            {key 114} {key 80 1} {xschem place_symbol devices/res.sym} {xschem arc}
            {hover 600 -200 ; key 116} {xschem net_label 0} {xschem descend_pick}
        } {
            incr k
            begin_case
            eval $arm ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
            set was [begun]
            xschem statusmsg {idle}
            eval $door
            check "KD$k (kept) a $kind BEGUN (`$arm`, one click, the rubber on the pointer), then `$door`: the sentence names it" \
                [list [expr {$was ne {0 0}}] [begun] [string match "*: in-progress $kind abandoned*" [line]]] {1 {0 0} 1}
            esc ; esc
            xschem unselect_all ; xschem set_modify 0
        }
    }
    begin_case
    Lkey ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
    xschem statusmsg {idle}
    ukey
    check "KD[incr k] (kept) a line BEGUN, then `u`: it is given up and `Undo: in-progress line abandoned` is said" \
        [list [begun] [line]] {{0 0} {Undo: in-progress line abandoned}}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
    # the stock key set: `w` begins the wire under the pointer
    begin_case
    set ::cadence_compat 0 ; set ::infix_interface 1
    hover 600 -300 ; wkey ; hover 650 -300
    set was [begun]
    xschem statusmsg {idle}
    xschem place_symbol devices/res.sym
    set ::cadence_compat 1 ; set ::infix_interface 0
    check "KD[incr k] (kept) the stock keys: `w` begins a wire under the pointer, then Insert symbol: the sentence names it" \
        [list $was [begun] [line]] {{1 0} {0 0} {Insert symbol: in-progress wire abandoned}}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

rename enter_text {} ; rename enter_text_2206 enter_text
door_lib_end
finish
