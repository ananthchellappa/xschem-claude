# test_text_after_stretch_key_twice_2262.tcl -- issue 2262: a text put down after a stretch
# move's key was pressed twice and given up is put down alone and has its line in the session
# log (doc/claude/issues/2262-*.md; the card
# `session-log-a-text-put-down-after-a-stretch-key-pressed-twice-is-a-comment-and-the-replay-has-no-text`).
#
# The user's steps: V1 clicked, Ctrl-m twice (the stretch move that waits for its click),
# Escape, then `t`, a text typed and a click. The text was put down WITH THE TWO WIRES ON V1
# SELECTED beside it (the Delete key then deleted the wires too), and the session log held
# the comment `# place text (text not cleanly recordable)` where the text's line belongs:
# the replay had no text. The engine's mark of a move with wires outlived the wait that was
# given up. Now a thing being placed takes that mark down first (placement_creates(),
# src/select.c): the text is put down alone and its line is written.
#
#   T*  the text after the stretch key twice and Escape, in the user's keys and the other
#       profile; what is selected after the put-down is read and the Delete key acts on it
#   S*  the same cause at its other doors: Ctrl-Shift-M, the menu's stretch entry, no Escape,
#       a symbol, a copy pasted
#   N*  what is as before: the key once; a stretch move that begins still takes its wires
#   K*  the twin mark (xctx->connect_by_kissing): the door of the stretch move that inserts
#       wires, given up, then a copy pasted: the copy is not wired to its source
#   R*  only a thing taken in hand takes the marks down: a script's `xschem instance ...`
#       given while a stretch door waits leaves the next move what it was
#   L*  the session log (with --logdir): the text's line, and the lines given again
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R14-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name text_after_stretch_key_twice_2262
# the settings the binary starts with, read before the fixture sets the user's
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
           intuitive_interface persistent_command enable_stretch infix_interface} {
    set STOCK($v) [expr {[info exists ::$v] ? [set ::$v] : {UNSET}}]
}
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

# the text dialog is answered by a stand-in: a text typed, OK
rename enter_text enter_text_2262
proc enter_text {args} { set ::tctx::retval hello ; set ::props {} ; return }
proc tidy {} { esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
proc delkey {} { key 65535 }
# the other profile: the stock keys, where Ctrl-m is the stretch move that waits
# `stock`: every setting as the binary starts with it; `stock0`: the same with
# `infix_interface` off (the stretch doors wait for their click)
proc profile {p} {
    if {$p eq {other}} { set ::cadence_compat 0 ; set ::enable_stretch 0 ; set ::infix_interface 0 }
    if {$p eq {stock} || $p eq {stock0}} { foreach {v x} [array get ::STOCK] { if {$x ne {UNSET}} { set ::$v $x } } }
    if {$p eq {stock0}} { set ::infix_interface 0 }
}
# how many wires are selected (whole or by an end)
proc selwires {} { set n 0 ; foreach e [xschem objects -selected] { if {[dict get $e type] eq {wire}} { incr n } } ; return $n }
proc text_down {} { hover 300 250 ; key 116 ; hover 300 300 ; clickat 300 300 }
# the stretch doors that wait, each pressed twice
set DOORS {
    ctrl-m         {key 109 4 ; key 109 4}
    ctrl-shift-m   {key 77 5 ; key 77 5}
    menu           {xschem move_objects stretch ; xschem move_objects stretch}
}

group T {
    foreach prof {user other} {
        begin_case
        profile $prof
        set w0 [wl] ; set t0 [xschem get texts]
        clickat 0 0
        key 109 4 ; key 109 4
        set waited [list [bit 65536] [selnames] [xschem get lastsel]]
        esc
        clickat 620 300
        text_down
        check "T-$prof.1 ($prof keys) V1 clicked, Ctrl-m twice (the stretch move waits; V1 is selected and the two wires on it are taken by an end: three things), Escape, a click on empty sheet, `t`, a text typed and a click: the text is on the sheet and is ALONE selected (no wire is selected with it), nothing is in hand" \
            [list $waited [expr {[xschem get texts] - $t0}] [selnames] [selwires] [bit 1024] [bit 32]] {{1 V1 3} 1 text: 0 0 0}
        delkey
        check "T-$prof.2 then the Delete key: the text, the thing that was selected, goes; the three wires of the bench are all there" \
            [list [expr {[xschem get texts] - $t0}] [expr {[wl] eq $w0}]] {0 1}
        tidy
    }
}

group S {
    foreach {door steps} $DOORS {
        if {$door eq {ctrl-m}} { continue }
        begin_case
        profile other
        set t0 [xschem get texts]
        clickat 0 0
        eval $steps
        esc
        clickat 620 300
        text_down
        check "S-$door the stretch door `$door` twice, Escape, a click on empty sheet, a text put down: the text is alone selected" \
            [list [expr {[xschem get texts] - $t0}] [selnames] [selwires]] {1 text: 0}
        tidy
    }
    # no Escape: the `t` itself ends the wait
    begin_case
    set t0 [xschem get texts]
    clickat 0 0
    key 109 4 ; key 109 4
    text_down
    check "S-noesc V1 clicked, Ctrl-m twice, then `t` at once (no Escape), a text put down: the text is alone selected" \
        [list [expr {[xschem get texts] - $t0}] [selnames] [selwires]] {1 text: 0}
    tidy
    # a symbol placed after the same steps
    begin_case
    set i0 [xschem get instances] ; set w0 [wl]
    clickat 0 0
    key 109 4 ; key 109 4
    esc
    clickat 620 300
    xschem place_symbol colib/blk.sym ; hover 300 -350 ; clickat 300 -350
    set sel [selnames]
    delkey
    check "S-symbol the same steps, then a symbol placed (`xschem place_symbol colib/blk.sym` and a click): the new symbol x2 is alone selected; the Delete key takes it and no wire" \
        [list [expr {[xschem get instances] - $i0}] $sel [expr {[wl] eq $w0}]] {0 x2 1}
    tidy
    # a copy pasted after the same steps
    begin_case
    set w0 [wl]
    clickat 350 0 ; key 99 4
    clickat 0 0
    key 109 4 ; key 109 4
    esc
    clickat 620 300
    key 118 4 ; hover 700 300 ; clickat 700 300
    set sel [selnames]
    delkey
    check "S-paste RD copied, the same steps, then Ctrl-v and a click: the copy RD1 is alone selected; the Delete key takes it and no wire" \
        [list $sel [has RD1] [expr {[wl] eq $w0}]] {RD1 0 1}
    tidy
}

group N {
    # the key once and Escape: right before, and still
    begin_case
    set t0 [xschem get texts]
    clickat 0 0
    key 109 4
    esc
    clickat 620 300
    text_down
    check "N1 (as before) V1 clicked, Ctrl-m ONCE, Escape, a click on empty sheet, a text put down: the text is alone selected" \
        [list [expr {[xschem get texts] - $t0}] [selnames] [selwires]] {1 text: 0}
    tidy
    # a stretch move that BEGINS after a text was placed still takes the wires on its pins
    begin_case
    profile other
    text_down
    clickat 620 300
    clickat 0 0
    key 109 4
    clickat 0 0 ; hover -50 0 ; clickat -100 0
    check "N2 (as before) a text put down, then V1 clicked, Ctrl-m, a click on V1 and a click 100 to the left (the other profile): V1 went WITH its two wires (the stretch move works after a placement)" \
        [list [at_of V1] [lsearch -all -inline -glob [wl] {0,*}]] {{-100 0} {}}
    tidy
}

# THE TWIN MARK. Ctrl-Shift-M is the stretch move that inserts wires where a moved pin
# touches (xctx->connect_by_kissing); with `infix_interface` off it waits for its click.
# Given up, it left that mark up, and the copy pasted next was WIRED to its source.
group K {
    foreach prof {user stock0} {
        begin_case
        profile $prof
        set w0 [wl]
        clickat 350 0 ; key 99 4 ; clickat 620 300
        clickat 0 0
        key 77 5
        set waited [bit 65536]
        esc
        clickat 620 300
        key 118 4 ; hover 700 300 ; clickat 700 300
        set got [list $waited [has RD1] [at_of RD1] [expr {[wl] eq $w0}] [selnames]]
        esc ; esc
        check "K-$prof ($prof settings) RD copied (Ctrl-c), V1 clicked, Ctrl-Shift-M (the stretch move that inserts wires waits for its click), Escape, a click on empty sheet, Ctrl-v and a click at 700 300: the copy RD1 is put down there, alone selected, and NO wire is drawn from it to the pins of RD (the wires of the bench are as loaded)" \
            $got [list 1 1 {700 300} 1 RD1]
        tidy
    }
}

# ONLY A THING TAKEN IN HAND TAKES THE MARKS DOWN. A script's `xschem instance ...` puts a
# device at a place and takes nothing in hand: given while a stretch door waits it leaves
# the marks as they are, and the move after it is what it is without that line.
group R {
    set inst {xschem instance devices/res.sym 900 300 0 0 {name=RX value=1}}
    # the steps (the stock settings): the door waits, the script's line, Escape
    # twice, V1 clicked, `m`, put down 60 right and 40 down
    foreach {tag with} {ref {} inst 1} {
        begin_case
        profile stock
        clickat 0 0
        xschem move_objects stretch
        set waited [bit 65536]
        if {$with ne {}} { eval $inst }
        esc ; esc
        clickat 0 0
        key 109 ; if {![under_way]} { clickat 0 0 }
        hover 20 10 ; hover 60 40 ; clickat 60 40
        esc ; esc
        set R($tag) [list $waited [at_of V1] [lsearch -all -inline -not -glob [wl] {*900*}]]
        tidy
    }
    check "R1 (the stock settings) V1 clicked, Edit > `Move objects stretching attached wires` (it waits), a script's `xschem instance devices/res.sym 900 300 ...`, Escape twice, V1 clicked, `m`, put down 60 right and 40 down: V1 and the wires are where the same steps leave them WITHOUT the script's line (the door waited: [lindex $R(ref) 0]; without: V1 [lindex $R(ref) 1], wires [lindex $R(ref) 2])" \
        [list [lindex $R(inst) 0] [expr {$R(inst) eq $R(ref)}]] {1 1}
    # the wait still up when the script's line comes: the door's own click then moves V1
    # with its wires, as without the line
    foreach {tag with} {ref {} inst 1} {
        begin_case
        profile stock
        clickat 0 0
        xschem move_objects stretch
        if {$with ne {}} { eval $inst }
        clickat 0 0
        hover 20 10 ; hover 60 40 ; clickat 60 40
        esc ; esc
        set R($tag) [list [at_of V1] [lsearch -all -inline -not -glob [wl] {*900*}]]
        tidy
    }
    check "R2 (the stock settings) the same door still waiting when the script's line comes, then the door's own click on V1 and a click 60 right and 40 down: V1 went with its wires as it does without the line (without: V1 [lindex $R(ref) 0], wires [lindex $R(ref) 1])" \
        [list [expr {[lindex $R(ref) 0] ne {0 0}}] [expr {$R(inst) eq $R(ref)}]] {1 1}
}

group L {
    if {[logfile] eq {}} {
        puts "skip: E2262-L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc gained_all {n0} {
            set fd [open [logfile] r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
            set o {} ; foreach l [split [string trimright $t \n] \n] { if {$l ne {}} { lappend o $l } } ; return $o
        }
        proc again {lines} {
            set lf [file join $::scratch replay_2262.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin_case
            set rc [replay_action_log_run $lf]
            update idletasks
            file delete -force $lf
            return $rc
        }
        foreach {door steps} $DOORS {
            begin_case
            profile other
            set n0 [logsize]
            set ::W0 [wl]
            clickat 0 0
            eval $steps
            esc
            clickat 620 300
            text_down
            set sess [list [xschem get texts] [wl] [selnames]]
            set sess_sel [selnames]
            set sess [lrange $sess 0 1]
            xschem log_action {# end of the steps}
            set all [gained_all $n0]
            set lines [loggained $n0]
            tidy
            set rc [again $lines]
            set rep [list [xschem get texts] [wl]]
            esc ; esc
            check "L-$door V1 clicked, the stretch door `$door` twice, Escape, a click on empty sheet, a text put down: the log holds the text's line `xschem text 300 300 0 0 hello {} 0.4 1 selected` and NO comment `# place text`; in the session the text is alone selected; the lines given again through the replay door end on the session's sheet: the text is there, the wires as they were (what is selected after a put-down's line is issue 2244's Limit) (all the lines: $all)" \
                [list [llength [lsearch -all -exact $all {xschem text 300 300 0 0 hello {} 0.4 1 selected}]] [llength [lsearch -all -glob $all {# place text*}]] $rc $sess_sel $sess $rep] [list 1 0 1 text: [list 1 $::W0] [list 1 $::W0]]
            xschem unselect_all ; xschem set_modify 0
        }
        rename again {} ; rename gained_all {}
    }
}

rename enter_text {} ; rename enter_text_2262 enter_text
door_lib_end
finish
