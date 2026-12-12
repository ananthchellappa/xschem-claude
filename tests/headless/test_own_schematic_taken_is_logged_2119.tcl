# test_own_schematic_taken_is_logged_2119.tcl -- issue 2119: after `Yes` at `Do you want to open
# this cell's own schematic instead?` the session log says that the cell's own schematic was
# taken, so that the log given again ends where the session stood
# (doc/claude/issues/2119-*.md; the card
# `replay-of-the-session-log-after-yes-goes-down-into-the-missing-file`).
#
# The user's steps: a block whose `schematic` attribute names a file that is not there, `e`,
# `Yes`: the window is on the cell's own schematic. The log held the plain way down
# (`xschem descend -inst x9`); Tools > `Replay action log...` on it went down into the file
# that is not there and ended one level down on an empty sheet.
# Now descend_schematic() (src/actions.c) writes `xschem descend -own -inst x9` for a way down
# that took the cell's own schematic, and that form takes it again with nothing asked.
#
#   O*  the form `xschem descend -own` itself (every arm): the cell's own schematic with no
#       question; refused where that file is not there either; a block with no such attribute
#       as the plain way down; a line of a log written before this issue as it did
#   L*  the session log (with --logdir): the line after `Yes` at each door of a hand, its
#       replay on the bench built the same way; nothing for `No`; without a display, where
#       nobody is asked (rows L-nogui and L-nogui-plain: they need the log ON and NO display,
#       which no arm of run_suites.sh and no lane of the full regression gives; by hand:
#       tests/headless/gated_xschem.sh --nogui --pipe -q --logdir <dir> --script <this file>)
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-F-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name own_schematic_taken_is_logged_2119
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# a symbol whose own schematic file is not there either
file copy -force [file join $scratch blk.sym] [file join $scratch nosch.sym]

rename ask_save ask_save_2119
proc ask_save {args} { incr ::asks ; return $::answer }
# the bench with two blocks whose `schematic` attribute names a file that is not there: x9 (the
# cell's own schematic is there) and x7 (it is not)
proc bench {} {
    fresh
    xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
    xschem instance colib/nosch.sym 900 0 0 0 {name=x7 schematic=colib/gone.sch}
    xschem unselect_all
    set ::asks 0 ; set ::answer yes
}
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc up {} { set g 0 ; while {[xschem get currsch] > 0 && [incr g] < 9} { xschem set_modify 0 ; xschem go_back 0 } }
proc defrow {inst} {
    return [hi_descend_pick_view [hi_descend_enum_views $inst] {} {} [hi_descend_inst_defsch $inst]]
}
proc logfile {} { xschem get actionlog_filename }
proc logsize {} { set f [logfile] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
proc loggained {n} {
    set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
    return $o
}
# where the window stands and what the sheet holds
proc stands {} { list [at] [xschem get instances] [xschem get wires] }

group O {
    bench ; set ::answer no
    set r [xschem descend -own -inst x9]
    check "F2119-O1 `xschem descend -own -inst x9` (the attribute names a file that is not there): the cell's own schematic is opened and nothing is asked" \
        [list $r [stands] $::asks [xschem get descend_error]] {1 {{1 blk.sch} 3 2} 0 {}}
    up
    bench ; set ::answer no ; sel x9
    set r [xschem descend -own]
    check "F2119-O2 the same form on the selected block, with no name" [list $r [stands] $::asks] {1 {{1 blk.sch} 3 2} 0}
    up
    bench ; set ::answer no
    set r [xschem descend -own -inst x7]
    check "F2119-O3 where the cell's own schematic is not there either the form is refused as the user's own way down is: nothing is opened, nothing is asked, no error is raised" \
        [list $r [stands] $::asks [expr {[xschem get descend_error] ne {}}]] {0 {{0 tb.sch} 14 3} 0 1}
    bench ; set ::answer no
    set r [xschem descend -own -inst x1]
    check "F2119-O4 a block with no `schematic` attribute: the form goes down as the plain way down does" \
        [list $r [stands] $::asks] {1 {{1 blk.sch} 3 2} 0}
    up
    bench ; set ::answer no
    set r [xschem descend -inst x9]
    check "F2119-O5 the line of a log written before this issue (`xschem descend -inst x9`) does what it did: down into the file that is not there, an empty sheet, the token `load-failed`" \
        [list $r [stands] $::asks [xschem get descend_error]] {0 {{1 gone.sch} 0 0} 0 load-failed}
    up
}

# the session's way down, the lines the log gained, and those lines given again (the door of
# Tools > `Replay action log...`) to the bench built the same way, with every question answered
# No: {the session: where it stands} {the lines of a way down among them} {the replay: where it
# stands} {questions asked in the replay}
proc replayed {answer session} {
    bench ; set ::answer $answer
    set n0 [logsize]
    eval $session
    set sess [stands]
    set all [loggained $n0]
    set lines [lsearch -all -inline -glob $all {xschem descend*}]
    up
    set lf [file join $::scratch replay_2119.log]
    set f [open $lf w] ; puts $f [join $all \n] ; close $f
    bench ; set ::answer no
    catch {replay_action_log $lf}
    set rep [stands] ; set asked $::asks
    up
    file delete -force $lf
    list $sess $lines $rep $asked
}
if {[logfile] eq {}} {
    puts "skip: F2119-L rows -- the session log is off here (--nolog); L-cmd L-key L-form L-no L-plain L-edit run with --logdir and on the display lane of the full regression, L-nogui L-nogui-plain only by hand (--nogui --logdir <dir>)"
} elseif {!$GUI} {
    group L {
        check "F2119-L-nogui without a display nobody is asked and `xschem descend -fallback` takes the cell's own schematic: the log says so, and its replay ends on that sheet" \
            [replayed yes {sel x9 ; xschem descend -fallback}] {{{1 blk.sch} 3 2} {{xschem descend -own -inst x9}} {{1 blk.sch} 3 2} 0}
        check "F2119-L-nogui-plain a block with no such attribute: the plain line, as before" \
            [replayed yes {sel x1 ; xschem descend -fallback}] {{{1 blk.sch} 3 2} {{xschem descend -inst x1}} {{1 blk.sch} 3 2} 0}
    }
    puts "skip: F2119-L-cmd L-key L-form L-no need a display (the question is asked only on one)"
} else {
    group L {
        # issue 2234: the form's line says the mode the form went down in (and the title's
        # number 1 before it); the other roads' line is the name alone, as before
        foreach {k what session line} {
            cmd  {the toolbar's and the menu's road (`xschem descend -fallback`)} {sel x9 ; xschem descend -fallback} {xschem descend -own -inst x9}
            key  {the editor's own key `e`}                                       {sel x9 ; xschem callback .drw 2 400 300 101 0 0 0 ; update idletasks} {xschem descend -own -inst x9}
            form {the form `Descend into x9`, its OK}                             {sel x9 ; hi_descend_current x9 [defrow x9] 1 edit} {xschem descend -own -inst x9 1 -mode edit}
        } {
            check "F2119-L-$k $what, the question answered Yes: the window is on the cell's own schematic; the log holds one line and it says so; given again, with nothing asked, it ends on the same sheet" \
                [replayed yes $session] [list {{1 blk.sch} 3 2} [list $line] {{1 blk.sch} 3 2} 0]
        }
        check "F2119-L-no the question answered No: nothing was opened and the log holds no line of a way down; the replay stays on the bench" \
            [replayed no {sel x9 ; xschem descend -fallback}] {{{0 tb.sch} 14 3} {} {{0 tb.sch} 14 3} 0}
        check "F2119-L-plain a block with no such attribute: the plain line, as before" \
            [replayed yes {sel x1 ; xschem descend -fallback}] {{{1 blk.sch} 3 2} {{xschem descend -inst x1}} {{1 blk.sch} 3 2} 0}
        # the way down, an edit below, the way up: the replay ends on the session's sheets
        bench ; set ::answer yes
        set n0 [logsize]
        sel x9 ; xschem descend -fallback
        user_settings ; xschem zoom_full ; update idletasks
        key 119 ; hover 300 300 ; clickat 300 300 ; hover 400 300 ; clickat 400 300 ; esc ; esc
        set below [stands]
        set lines [loggained $n0]
        up
        set lf [file join $::scratch replay_2119b.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        bench ; set ::answer no
        catch {replay_action_log $lf}
        check "F2119-L-edit `Yes`, then a wire drawn in the cell's own schematic: the replay draws it on that sheet, not on an empty one" \
            [list $below [stands] $::asks] {{{1 blk.sch} 3 3} {{1 blk.sch} 3 3} 0}
        up
        file delete -force $lf
    }
}

rename ask_save {}
rename ask_save_2119 ask_save
file delete -force [file join $scratch nosch.sym]
finish
