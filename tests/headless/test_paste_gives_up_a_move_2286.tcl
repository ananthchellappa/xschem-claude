# test_paste_gives_up_a_move_2286.tcl -- issue 2286: a paste taken while a move or a copy is
# under way gives it up first (doc/claude/issues/2286-*.md; the sibling of issue 2259, at the
# door of a paste).
#
# The user's steps: RD copied (Ctrl-c), R1 clicked, Ctrl-m and a click (the stretch move is
# under way: R1 hangs on the pointer with its wire), the pointer moved, Ctrl-v. The copy came
# in hand and R1 STAYED where the pointer had it, its wire bent, with neither the move's
# put-down nor its give-up run; after the copy was put down no `u` gave the bench back. Now
# the paste's door gives the move up first (leave_move_copy_for() in merge_file(),
# src/paste.c): R1 is back with its wire, one sentence says so, and the copy comes in hand.
#
#   P*  the stretch move under way, Ctrl-v: what the key leaves, the put-down, `u` and `u`
#   M*  a move begun by `m`; the other set of keys; the stock settings; fluid editing off
#   Y*  a copy under way
#   D*  the other doors of a paste: Edit > `Paste`, the right-button menu's `Paste`, a file
#       merged (`xschem merge <file>`), the line of a replay (`xschem paste dx dy`)
#   B*  one level down;  C*  the undo in memory
#   Q*  a move that only waits for its click; nothing under way; a paste already in hand
#   K*  one key further: the Delete key, `u` and `U`
#   H*  a drag with the button still held, Ctrl-v, the release (pinned, never red): the
#       copy is put down at the release, with no click, and one `u` takes it back
#   L*  the session log (with --logdir): the session's lines given again leave its sheet
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R14-E-fix.md, `## Part 2`.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name paste_gives_up_a_move_2286
# the settings the binary starts with, read before the fixture sets the user's
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
           intuitive_interface persistent_command enable_stretch infix_interface} {
    set STOCK($v) [expr {[info exists ::$v] ? [set ::$v] : {UNSET}}]
}
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

proc tidy {} { esc ; esc ; xschem unselect_all ; xschem set_modify 0 ; catch {xschem undo_type disk} }
proc delkey {} { key 65535 }
proc profile {p} {
    if {$p eq {other}} { set ::cadence_compat 0 ; set ::enable_stretch 0 ; set ::infix_interface 0 }
    if {$p eq {stock} || $p eq {stock0}} { foreach {v x} [array get ::STOCK] { if {$x ne {UNSET}} { set ::$v $x } } }
    if {$p eq {stock0}} { set ::infix_interface 0 }
}
proc nsel {} { xschem get lastsel }
proc waits {} { bit 65536 }
# RD into the clipboard
proc copy_rd {} { clickat 350 0 ; key 99 4 ; clickat 620 300 }
# R1 on the pointer, 60 right and 40 down of its place: by the stretch move that waits for
# its click, by the key `m`, by the key `c` (a copy)
proc mv_stretch {} { clickat 200 0 ; key 109 4 ; clickat 200 0 ; hover 230 20 ; hover 260 40 }
proc mv_m       {} { clickat 200 0 ; key 109 ; if {![under_way]} { clickat 200 0 } ; hover 230 20 ; hover 260 40 }
proc mv_c       {} { clickat 200 0 ; key 99 ; if {![under_way]} { clickat 200 0 } ; hover 230 20 ; hover 260 40 }
# with `infix_interface` on (the stock settings) Ctrl-m begins the move at once
proc mv_stock   {} { clickat 200 0 ; hover 200 0 ; key 109 4 ; if {![under_way]} { clickat 200 0 } ; hover 230 20 ; hover 260 40 }
# the copy put down at 320 120, the pointer moved on, Escape
proc put_down {} { hover 300 100 ; hover 320 120 ; clickat 320 120 ; hover 400 160 ; esc }

# One case: a move (or a copy) under way, the paste's door, the put-down, `u` twice.
# What is read: at the door (what was under way; R1; the wires; what is in hand; who is
# selected; the sentence, in the status line and in the Command window; the title), after
# the put-down, after each `u`.
proc paste_case {tag text mover what door word} {
    set s0 [sheet]
    copy_rd
    $mover
    set was [under_way]
    set ::CIW {}
    uplevel #0 $door
    set at_door [list [bit 256] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [selnames] [line] [told] [lsearch -exact $::CIW "$word: $what given up, as Escape does"] [xschem get modified]]
    put_down
    set down [list [under_way] [xschem get instances] [has RD1] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [selnames]]
    ukey
    set u1 [expr {[sheet] eq $s0}]
    ukey
    set u2 [expr {[sheet] eq $s0}]
    check "$tag $text: at the door the $what is given up (R1 at its place, the wires as loaded), the copy RD1 is in hand and alone selected, `$word: $what given up, as Escape does` is in the status line and once in the Command window, the title is clean; the click puts RD1 down (13 devices, R1 and the wires untouched); `u` takes the copy and the sheet is as loaded; a second `u` changes nothing" \
        [list $was $at_door $down $u1 $u2] \
        [list 1 [list 1 [lindex $s0 2] 1 RD1 "$word: $what given up, as Escape does" 1 0 0] [list 0 13 1 [lindex $s0 2] 1 RD1] 1 1]
}

group P {
    begin_case
    paste_case P1 "(the Cadence keys) RD copied, R1 clicked, Ctrl-m and a click on R1 (the stretch move is under way), the pointer moved 60 right and 40 down, Ctrl-v" \
        mv_stretch move {key 118 4} Paste
    tidy
}

group M {
    begin_case
    paste_case M1 "(the Cadence keys) RD copied, R1 clicked, the key `m` (R1 hangs on the pointer with its wire), the pointer moved, Ctrl-v" \
        mv_m move {key 118 4} Paste
    tidy
    foreach prof {other stock0 stock} {
        begin_case ; profile $prof
        paste_case M2-$prof "($prof settings) RD copied, R1 clicked, Ctrl-m[expr {$prof eq {stock} ? {} : { and a click on R1}}] (the stretch move is under way), the pointer moved, Ctrl-v" \
            [expr {$prof eq {stock} ? {mv_stock} : {mv_stretch}}] move {key 118 4} Paste
        tidy
    }
}
group M3 {
    # fluid editing off: the move changes nothing on the sheet until it is put down
    begin_case
    set ::fluid_editing 0
    paste_case M3 "(`fluid_editing` off) RD copied, R1 clicked, Ctrl-m and a click on R1, the pointer moved, Ctrl-v" \
        mv_stretch move {key 118 4} Paste
    tidy
}
group Y {
    begin_case
    set s0 [sheet]
    copy_rd
    mv_c
    set was [list [bit 64] [xschem get instances]]
    set ::CIW {}
    key 118 4
    set at_door [list [bit 64] [bit 256] [selnames] [line] [told] [xschem get modified]]
    put_down
    set down [list [under_way] [xschem get instances] [has RD1] [has R2] [selnames]]
    ukey
    check "Y1 (the Cadence keys) RD copied, R1 clicked, the key `c` (a copy of R1 hangs on the pointer), Ctrl-v: the copy under way is given up, as a move is (nothing of it is on the sheet), the copy of RD is in hand, `Paste: copy given up, as Escape does` is said once; the click puts RD1 down and no copy of R1 (13 devices); `u` gives the sheet as loaded" \
        [list $was $at_door $down [expr {[sheet] eq $s0}]] \
        [list {1 12} {0 1 RD1 {Paste: copy given up, as Escape does} 1 0} {0 13 1 0 RD1} 1]
    tidy
}

group D {
    # Edit > `Paste` and the toolbar's button: the verb
    begin_case
    paste_case D-menu "(the Cadence keys) R1 on the pointer by `m`, then Edit > `Paste` (`xschem paste`)" \
        mv_m move {xschem paste ; update idletasks} Paste
    tidy
    # the right-button menu's `Paste` (the menu is answered by a stand-in)
    rename context_menu context_menu_2286
    proc context_menu {args} { incr ::CTXN ; return 8 }
    set ::CTXN 0
    begin_case
    paste_case D-ctx "(the Cadence keys) R1 on the pointer by `m`, then the right button and the context menu's entry `Paste`" \
        mv_m move {lassign [scr 260 40] sx sy ; xschem callback .drw 4 $sx $sy 0 3 0 0 ; xschem callback .drw 5 $sx $sy 0 3 0 1024 ; update idletasks} Paste
    check "D-ctx.2 the context menu came once" $::CTXN 1
    tidy
    rename context_menu {} ; rename context_menu_2286 context_menu
    # a file merged: the same funnel, the word of the door is `Merge`
    begin_case
    set s0 [sheet]
    wfile [file join $scratch part_2286.sch] "$head\nC {devices/res} 0 0 0 0 {name=RM value=5}"
    mv_m
    set was [under_way]
    set ::CIW {}
    xschem merge [file join $scratch part_2286.sch] ; update idletasks
    set at_door [list [bit 256] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [selnames] [line] [told]]
    put_down
    set down [list [under_way] [xschem get instances] [has RM] [at_of R1]]
    ukey
    check "D-merge (the Cadence keys) R1 on the pointer by `m`, then a file merged (`xschem merge <file>`: File > `Merge` with its file chosen): the move is given up (R1 at its place, the wires as loaded), the file's device RM is in hand, `Merge: move given up, as Escape does` is said once; the click puts RM down (13 devices); `u` gives the sheet as loaded" \
        [list $was $at_door $down [expr {[sheet] eq $s0}]] \
        [list 1 [list 1 [lindex $s0 2] 1 RM {Merge: move given up, as Escape does} 1] [list 0 13 1 [lindex $s0 2]] 1]
    tidy
    file delete -force [file join $scratch part_2286.sch]
    # the line of a replay: `xschem paste dx dy` puts the copy down in one step
    begin_case
    set s0 [sheet]
    copy_rd
    mv_m
    set ::CIW {}
    xschem paste 40 40 ; update idletasks
    set got [list [under_way] [bit 256] [xschem get instances] [has RD1] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [told]]
    esc
    ukey
    check "D-line (the Cadence keys) R1 on the pointer by `m`, then the line a replay gives, `xschem paste 40 40`: the move is given up first (R1 at its place, the wires as loaded, the sentence once), the copy RD1 is put down by the line (13 devices), nothing is in hand; `u` gives the sheet as loaded" \
        [list $got [expr {[sheet] eq $s0}]] [list [list 0 0 13 1 [lindex $s0 2] 1 1] 1]
    tidy
}

group B {
    # one level down, in the block x1: its R1 has a wire on each pin
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    set w0 [wl]
    clickat 100 0 ; key 99 4 ; clickat 400 300
    clickat 100 0 ; key 109 ; hover 130 20 ; hover 160 40
    set was [list [under_way] [expr {[wl] eq $w0}]]
    set ::CIW {}
    key 118 4
    set at_door [list [bit 256] [at_of R1] [expr {[wl] eq $w0}] [line] [told]]
    hover 300 100 ; hover 320 120 ; clickat 320 120 ; hover 400 160 ; esc
    set n1 [xschem get instances]
    ukey
    check "B1 one level down (the block x1): its R1 copied, R1 on the pointer by `m` with its two wires (they are bent), Ctrl-v: R1 is back at 100 0 with its wires as loaded, the sentence is said once, the copy is in hand; the click puts it down (4 devices); `u` gives the block as loaded (3 devices, the wires as loaded)" \
        [list $was $at_door $n1 [xschem get instances] [expr {[wl] eq $w0}] [at_of R1]] \
        [list {1 0} {1 {100 0} 1 {Paste: move given up, as Escape does} 1} 4 3 1 {100 0}]
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
}

group C {
    begin_case
    catch {xschem undo_type memory}
    paste_case C-memory "(the undo in memory) RD copied, R1 clicked, Ctrl-m and a click on R1, the pointer moved, Ctrl-v" \
        mv_stretch move {key 118 4} Paste
    tidy
}

group Q {
    # a stretch move that only waits for its click
    begin_case
    set s0 [sheet]
    copy_rd
    clickat 200 0 ; key 109 4
    set waited [list [waits] [selnames] [nsel]]
    set ::CIW {}
    key 118 4
    set at_door [list [waits] [bit 256] [selnames] [nsel] [told]]
    put_down
    set down [list [xschem get instances] [has RD1] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [selnames] [nsel]]
    ukey
    check "Q1 RD copied, R1 clicked, Ctrl-m (the stretch move only WAITS for its click: R1 and the wire end on its pin are selected), Ctrl-v: the wait goes off with no word (nothing was under way), the copy RD1 is in hand and alone selected; the click puts it down, RD1 alone is selected (the wire end the door took is out); `u` gives the sheet as loaded" \
        [list $waited $at_door $down [expr {[sheet] eq $s0}]] \
        [list {1 R1 2} {0 1 RD1 1 0} [list 13 1 [lindex $s0 2] 1 RD1 1] 1]
    tidy
    # nothing under way: as before
    begin_case
    set s0 [sheet]
    copy_rd
    set ::CIW {}
    key 118 4
    set at_door [list [bit 256] [selnames] [told]]
    put_down
    check "Q2 (as before) RD copied, nothing under way, Ctrl-v: the copy is in hand, no sentence of a give-up is said; the click puts it down (13 devices)" \
        [list $at_door [xschem get instances] [has RD1]] [list {1 RD1 0} 13 1]
    tidy
    # a paste already in hand: as before, the first one is abandoned with its own sentence
    begin_case
    copy_rd
    key 118 4 ; hover 300 100
    set ::CIW {}
    key 118 4
    set at_door [list [bit 256] [xschem get instances] [line] [told]]
    put_down
    check "Q3 (as before) a copy of RD in hand by Ctrl-v, Ctrl-v again: the first copy is abandoned with its own sentence (`Paste: pending paste abandoned`), one copy is in hand; the click puts one RD1 down (13 devices)" \
        [list $at_door [xschem get instances] [has RD1] [has RD2]] [list {1 13 {Paste: pending paste abandoned} 0} 13 1 0]
    tidy
}

group K {
    # the Delete key after the put-down acts on the copy
    begin_case
    set s0 [sheet]
    copy_rd
    mv_stretch
    key 118 4
    hover 300 100 ; hover 320 120 ; clickat 320 120
    set sel [list [selnames] [nsel]]
    delkey
    check "K1 the steps of P1, the copy put down, then the Delete key with nothing between: RD1 was alone selected and is deleted; the sheet is as loaded" \
        [list $sel [has RD1] [expr {[sheet] eq $s0}]] {{RD1 1} 0 1}
    tidy
    # `u` then `U`
    begin_case
    set s0 [sheet]
    copy_rd
    mv_stretch
    key 118 4
    put_down
    set s1 [sheet]
    ukey
    set back [expr {[sheet] eq $s0}]
    Ukey
    check "K2 the steps of P1, the copy put down, `u` (the sheet as loaded), then `U`: the copy RD1 is on the sheet again and R1 and the wires are as loaded (the sheet as after the put-down)" \
        [list $back [expr {[sheet] eq $s1}] [has RD1] [at_of R1]] [list 1 1 1 [lindex $s0 2]]
    tidy
}

group H {
    # A DRAG OF A DEVICE WITH THE BUTTON STILL HELD, THEN Ctrl-v. The drag is given up at the
    # key, by the rule of a held drag (issue 2304, held_drag_key(), src/callback.c: for every
    # key that is not the drag's own, before the key's door, with the general sentence), and
    # the copy that comes in hand is begun by a KEY: the release of the held button is nothing
    # more, the copy waits for its click as a paste does anywhere else, and the pointer draws
    # no selection rectangle on the way. Before issue 2304 these two rows pinned what the
    # issue's file named as a Limit: the drag's flag still stood and the release put the copy
    # down where the pointer was, with no click.
    foreach {tag moved text} {
        H1 0 {the release where the pointer is}
        H2 1 {the pointer moved on with the button held, the release}
    } {
        begin_case
        set s0 [sheet]
        copy_rd
        lassign [scr 200 0] sx sy
        xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0
        lassign [scr 230 20] dx dy ; xschem callback .drw 6 $dx $dy 0 0 0 256
        lassign [scr 260 40] dx dy ; set ::LAST [list $dx $dy] ; xschem callback .drw 6 $dx $dy 0 0 0 256
        set was [list [bit 32] [at_of R1]]
        set ::CIW {}
        key 118 4
        set at_door [list [bit 256] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [selnames] [line] [told] [xschem get modified]]
        if {$moved} {
            foreach {x y} {300 100 320 120} {
                lassign [scr $x $y] dx dy ; set ::LAST [list $dx $dy] ; xschem callback .drw 6 $dx $dy 0 0 0 256
            }
        }
        xschem callback .drw 5 $dx $dy 0 1 0 256 ; update idletasks
        set rel [list [under_way] [bit 256] [bit 16] [xschem get instances] [has RD1] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [selnames]]
        hover 400 160 ; clickat 400 160
        set put [list [under_way] [bit 256] [xschem get instances] [has RD1] [at_of R1] [expr {[wl] eq [lindex $s0 1]}] [selnames]]
        esc
        ukey
        check "$tag RD copied, R1 dragged with the button held, Ctrl-v, $text: at the key the drag is given up (R1 at its place, the wires as loaded, the sentence of a held drag once, the title clean) and the copy RD1 is in hand; the release changes nothing (the copy still in hand, no selection rectangle, 13 devices, R1 and the wires as loaded); a click puts the copy down (nothing in hand, RD1 alone selected); one `u` gives the sheet as loaded" \
            [list $was $at_door $rel $put [expr {[sheet] eq $s0}]] \
            [list {1 {260 40}} [list 1 [lindex $s0 2] 1 RD1 {Move given up, as Escape does} 1 0] [list 1 1 0 13 1 [lindex $s0 2] 1 RD1] [list 0 0 13 1 [lindex $s0 2] 1 RD1] 1]
        tidy
    }
    # the END of a wire dragged, one wire in the clipboard. PINNED, NEVER SEEN RED: a wire's
    # end taken by the pointer is not a drag of the kind issue 2304's rule asks about (the
    # mark is shape_point_selected, not drag_elements), so the door of this issue gives it up
    # with its own sentence, and the release still puts the copy down where the pointer is,
    # with no click (handle_button_release(), src/callback.c). Nothing is lost, the wire that
    # was dragged is as it was, and one `u` takes the copy back. The issue's file, Limits.
    begin_case
    xschem wire 600 -200 700 -200 ; xschem wire 600 -300 700 -300 ; xschem set_modify 0 ; xschem unselect_all
    set s0 [sheet]
    proc four {} {
        set o {} ; set n [xschem get wires]
        for {set i 0} {$i < $n} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] }
        return $o
    }
    set w0 [four]
    clickat 650 -300 ; key 99 4 ; clickat 620 300
    hover 700 -200 ; lassign [scr 700 -200] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
    lassign [scr 730 -200] dx dy ; xschem callback .drw 6 $dx $dy 0 0 0 256
    lassign [scr 760 -200] dx dy ; set ::LAST [list $dx $dy] ; xschem callback .drw 6 $dx $dy 0 0 0 256
    set was [list [bit 32] [nsel]]
    set ::CIW {}
    key 118 4
    set at_door [list [bit 256] [line] [told] [xschem get modified]]
    xschem callback .drw 5 $dx $dy 0 1 0 256 ; update idletasks
    set new {} ; set kept 0
    foreach w [four] { if {[lsearch -exact $w0 $w] >= 0} { incr kept } else { lappend new $w } }
    set whole 0
    if {[llength $new] == 1} {
        lassign [lindex $new 0] x1 y1 x2 y2
        set whole [expr {$y1 == $y2 && abs($x2 - $x1) == 100}]
    }
    set rel [list [under_way] [bit 256] [xschem get wires] $kept [llength $new] $whole]
    hover 400 160 ; esc
    ukey
    check "H3 two wires added, the second copied, the END of the first dragged 60 right with the button held, Ctrl-v, the release: at the key the drag is given up with the sentence, once, and the title is clean; at the release nothing is in hand, the five wires of before are as they were (the dragged one too) and there is one more, a whole wire 100 long; one `u` gives the sheet as before the drag" \
        [list $was $at_door $rel [expr {[sheet] eq $s0}]] \
        [list {1 1} [list 1 {Paste: move given up, as Escape does} 1 0] [list 0 0 6 5 1 1] 1]
    rename four {}
    tidy
}

group L {
    if {[logfile] eq {}} {
        puts "skip: E2286-L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc again {lines} {
            set lf [file join $::scratch replay_2286.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin_case
            set rc [replay_action_log_run $lf]
            update idletasks
            file delete -force $lf
            return $rc
        }
        foreach {tag mover text} {L1 mv_stretch {Ctrl-m and a click on R1} L2 mv_m {the key `m`}} {
            begin_case
            set s0 [sheet]
            set n0 [logsize]
            copy_rd
            $mover
            key 118 4
            put_down
            set sess [sheet]
            xschem log_action {# end of the steps}
            set lines [loggained $n0]
            tidy
            set rc [again $lines]
            set rep [sheet]
            esc ; esc
            check "$tag RD copied, R1 clicked, $text, the pointer moved, Ctrl-v, the copy put down: the session's lines given again through the replay door end on the session's sheet (13 devices, R1 at its place, the wires as loaded; no line of the move that was given up; the lines: $lines)" \
                [list $rc [lindex $sess 0] [lindex $sess 2] [expr {[lindex $sess 1] eq [lindex $s0 1]}] [expr {$rep eq $sess}] [llength [lsearch -all -glob $lines {xschem move_objects*}]]] \
                [list 1 13 [lindex $s0 2] 1 1 0]
            xschem unselect_all ; xschem set_modify 0
        }
        # with the `u` after it
        begin_case
        set s0 [sheet]
        set n0 [logsize]
        copy_rd
        mv_stretch
        key 118 4
        put_down
        ukey
        set sess [sheet]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        tidy
        set rc [again $lines]
        set rep [sheet]
        esc ; esc
        check "L3 the same steps and then `u`: the session ends on the sheet as loaded and so do its lines given again (the lines: $lines)" \
            [list $rc [expr {$sess eq $s0}] [expr {$rep eq $s0}]] {1 1 1}
        xschem unselect_all ; xschem set_modify 0
        rename again {}
    }
}

door_lib_end
finish
