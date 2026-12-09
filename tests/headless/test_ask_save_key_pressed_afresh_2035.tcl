# test_ask_save_key_pressed_afresh_2035.tcl -- issue 2035 (doc/claude/issues/2035-*.md; the card
# `ctrl-n-pressed-twice-or-held-answers-its-own-question-no`, answered `fresh`).
#
# Before: the box `Ask Save` bound y, n, Return and Escape to its buttons, and a binding for a
# letter takes the letter with Control held too. With the stock keys Ctrl-n is File > Clear
# Schematic: the Ctrl-n that opened `save file?`, held down or pressed once more, answered No,
# the sheet was cleared and its autosave file removed. Now the box takes a key as its answer
# only when it is pressed afresh (ask_save_key, ask_save_key_up, ask_save in src/xschem.tcl).
#
# THE KEYS ARE GENERATED IN THE SHAPE THE X SERVER SENDS THEM, measured with real keys through
# the XTEST extension on the code before the cure and after it (the receipt): a key that is
# held arrives as a release and a press WITH ONE TIME STAMP, again and again, carrying the
# chord's Control bit for as long as Control is down; a key pressed afresh has no release at
# its time. A generated press followed by its release would be no test of this.
#
#   K*   the box alone: a held chord, Control let go first, the chord pressed once more, Alt, a
#        held Return; and what answers as it always did: n, y, Return, Escape pressed afresh,
#        with NumLock on, a key with no time stamp, the box of two buttons
#   D*   the doors: Ctrl-n on an edited sheet and inside a block below an edited bench, the key
#        held: nothing is cleared, the autosave file stays
#   J*   THE JOIN WITH ISSUE 2078 (the box marks the window it is asked in, and the mark comes
#        off that window): the box asked for again while it is up, and the box closed by its
#        corner: the safe answer, one mark, and the releases the box has seen are kept
#
# A display-only suite (`dcases`): the box is a window. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R10-C-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ask_save_key_2035
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

if {!$GUI} {
    puts "skip: K D the box Ask Save is a window (a display-only suite)"
    finish
}

# THE HAND AT THE KEYBOARD WHILE THE BOX WAITS. `steps` is played when the box is in view
# (polled with a bound): {P|R keysym time state} is a press or a release as the server sends
# it; {?} notes that the box was still up at that point. A box that is still up at the end is
# taken down with the answer `left-up`, so that no row can wait for ever.
set ::UP {}
proc hand {steps {n 0}} {
    if {![winfo exists .dialog] || ![winfo viewable .dialog]} {
        if {$n < 300} { after 50 [list hand $steps [incr n]] }
        return
    }
    catch {focus -force .dialog}
    foreach s $steps {
        if {![winfo exists .dialog]} { return }
        lassign $s kind k t st
        if {$kind eq {?}} { lappend ::UP 1 ; continue }
        if {$kind eq {!}} { uplevel #0 $k ; continue }   ;# band J: a script run while the box is up
        event generate .dialog [expr {$kind eq {P} ? {<KeyPress>} : {<KeyRelease>}}] -keysym $k -time $t -state $st
    }
    if {[winfo exists .dialog]} { set tctx::rcode left-up ; destroy .dialog }
}
# a key held down: n repeats, each a release and a press at one time, `state` on both
proc held {k state {t0 5000} {n 6}} {
    set o {}
    for {set i 0} {$i < $n} {incr i} {
        set t [expr {$t0 + 40 * $i}]
        lappend o [list R $k $t $state] [list P $k $t $state]
    }
    return $o
}
# the box with `steps` played into it: the answer, and whether it was up at each {?}
proc box {steps {question {save file?}} {cancel 1}} {
    set ::UP {}
    after 50 [list hand $steps]
    set a [ask_save $question $cancel]
    return [list $a $::UP]
}

group K {
    check "K1 THE CHORD THAT OPENED THE BOX, HELD (n repeating with Control down): no answer; the box is up; a fresh Escape then cancels" \
        [box [concat [held n 4] {{?}} {{R n 5300 4} {R Control_L 5310 4} {P Escape 6000 0}}]] {{} 1}
    check "K2 CONTROL LET GO FIRST, n still held (n repeating with no Control): no answer; n let go and pressed afresh is No" \
        [box [concat [held n 4 5000 3] {{R Control_L 5100 4}} [held n 0 5120 6] {{?}} {{R n 5400 0} {P n 6000 0}}]] {no 1}
    check "K3 Ctrl-n PRESSED ONCE MORE while the box is up (let go and pressed, Control down): no answer; y pressed afresh is Yes" \
        [box {{R n 5000 4} {P n 5300 4} {R n 5400 4} {?} {R Control_L 5500 4} {P n 5900 4} {R n 5950 4} {?} {P y 6500 0}}] {yes {1 1}}
    check "K4 Alt-n is no answer either" [box {{P n 5000 8} {R n 5100 8} {?} {P Escape 6000 0}}] {{} 1}
    check "K5 A HELD Return (the key that sent a typed line): no answer; Return pressed afresh is Yes" \
        [box [concat [held Return 0] {{?}} {{R Return 5400 0} {P Return 6000 0}}]] {yes 1}
    check "K6 n pressed afresh answers No, as before" [box {{P n 5000 0}}] {no {}}
    check "K7 y pressed afresh answers Yes, as before" [box {{P y 5000 0}}] {yes {}}
    check "K8 Return pressed afresh answers Yes, as before" [box {{P Return 5000 0}}] {yes {}}
    check "K9 Escape answers Cancel, as before" [box {{P Escape 5000 0}}] {{} {}}
    check "K10 n with NumLock on (its bit in the state) answers No" [box {{P n 5000 16}}] {no {}}
    check "K11 a key a script generates, with no time stamp and its release before it, still answers" \
        [box {{R n 0 0} {P n 0 0}}] {no {}}
    check "K12 THE BOX OF TWO BUTTONS (`Save anyway?`): a held n is no answer, y pressed afresh is Yes" \
        [box [concat [held n 4] {{?}} {{R n 5300 4} {P y 6000 0}}] "Schematic file: tb.sch\nHas been changed since opening.\nSave anyway?" 0] {yes 1}
    check "K13 the question about a sheet above (the same box, other words): a held n is no answer" \
        [box [concat [held n 4] {{?}} {{P Escape 6000 0}}] "Schematic \"tb.sch\" has unsaved changes.\n\nSave changes before the window is cleared?"] {{} 1}
    check "K14 a release of ANOTHER key at the press's time does not make a fresh n a repeat" [box {{R Control_L 5000 4} {P n 5000 0}}] {no {}}
}

group D {
    # the door itself: Ctrl-n as the key's handler gets it, on the bench with an unsaved edit
    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    set bak0 [file exists $TBB]
    set ::UP {}
    after 50 [list hand [concat [held n 4] {{?}} {{R n 5300 4} {R Control_L 5310 4} {P Escape 6000 0}}]]
    xschem callback .drw 2 400 300 110 0 0 4 ; update idletasks
    check "D1 Ctrl-n ON AN EDITED SHEET, THE KEY HELD: the question waits; after Cancel the sheet, its edit, its `*` and its autosave file are as they were" \
        [list $bak0 $::UP [at] [has R1] [has RD] [xschem get modified] [file exists $TBB]] {1 1 {0 tb.sch} 1 0 1 1}

    # inside the block, below the edited bench: the question is about the bench
    down x1
    set ::UP {}
    after 50 [list hand [concat [held n 4] {{?}} {{R n 5300 4} {R Control_L 5310 4} {P Escape 6000 0}}]]
    xschem callback .drw 2 400 300 110 0 0 4 ; update idletasks
    check "D2 Ctrl-n INSIDE A BLOCK BELOW THE EDITED BENCH, THE KEY HELD: the question about the bench waits; after Cancel the window is in the block and the bench's autosave file stands" \
        [list $::UP [at] [file exists $TBB]] {1 {1 blk.sch} 1}
    xschem go_back 0
    check "D3 ...and back up, the bench has its edit" [list [at] [has RD] [xschem get modified]] {{0 tb.sch} 0 1}
    xschem set_modify 0
}

# ---------------------------------------------------------------------------
# J -- THE JOIN WITH ISSUE 2078. ask_save (src/xschem.tcl) answers Cancel at once when a box is
#      up already, BEFORE it forgets the releases (issue 2035) and BEFORE it marks the window
#      (issue 2078): a door pressed a second time, or a second typed line, while the box waits
#      leaves the box, its memory of the held key and the window's one mark as they were.
# ---------------------------------------------------------------------------
group J {
    fresh
    set ::AGAIN {}
    set r [box {{R n 5000 0}
                {! {set ::AGAIN [list [ask_save {a second question}] [xschem get semaphore] [winfo exists .dialog]]}}
                {P n 5000 0} {?} {P y 6000 0}}]
    check "J1 THE BOX ASKED FOR AGAIN WHILE IT IS UP (the door pressed a second time, a second typed line): the second question is answered Cancel at once, the window carries one mark and not two, the box stays up" \
        $::AGAIN {{} 1 1}
    check "J2 ...the box has not forgotten the release it saw before: the held n that follows is still no answer; y pressed afresh is the first door's answer, Yes; and the window is not left busy" \
        [list $r [xschem get semaphore]] {{yes 1} 0}
    set r [box {{! {if {[wm protocol .dialog WM_DELETE_WINDOW] ne {}} { uplevel #0 [wm protocol .dialog WM_DELETE_WINDOW] } else { destroy .dialog }}}}]
    check "J3 THE BOX CLOSED BY ITS CORNER (the window manager's close request): the answer is Cancel, and the window is not left busy" \
        [list $r [xschem get semaphore]] {{{} {}} 0}
    set r [box {{! {if {[wm protocol .dialog WM_DELETE_WINDOW] ne {}} { uplevel #0 [wm protocol .dialog WM_DELETE_WINDOW] } else { destroy .dialog }}}} "Schematic file: tb.sch\nHas been changed since opening.\nSave anyway?" 0]
    check "J4 the box of two buttons closed by its corner: neither Yes nor No (the save does not happen), the window is not left busy" \
        [list $r [xschem get semaphore]] {{{} {}} 0}
}

finish
