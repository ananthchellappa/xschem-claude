# test_thing_in_hand_given_up_by_u_2117.tcl -- issue 2117: a copy on the pointer (and a symbol or
# a text being placed) that `u` gives up is written to the session log so that the log, given
# again, ends on the session's sheet (doc/claude/issues/2117-*.md; the card
# `copy-on-the-pointer-given-up-by-u-is-logged-as-an-undo-and-a-replay-takes-an-edit-back`).
#
# The user's steps: a wire drawn, a device clicked, Ctrl-c, Ctrl-v (its copy hangs on the
# pointer), `u`: the copy is given up and the wire stays. The log gained `xschem wire ...`,
# `xschem select_at ...`, `xschem copy`, `xschem undo`: no line for the paste, and the press as a
# plain undo. Tools > `Replay action log...` on those lines took the wire back.
# Now the `undo` arm of run_core() (src/scheduler.c) asks whether the start of the thing in hand
# is a line of the log (hand_start_in_log(), src/save.c): a comment when it is not (Ctrl-v, the
# key of a symbol or a text, a script's command), `xschem undo` when it is (the Command window,
# the Edit menu), where the replay has the thing in hand and the line gives it up there too.
#
#   K*  taken by its key, from the right button's menu or by a script's command (no line for
#       the start): a comment, and the replay leaves the session's sheet
#   C*  asked in the Command window, picked in the Edit menu (the start is a line): `xschem
#       undo` stays, and the replay leaves the session's sheet with nothing in hand
#       (also two lines typed as ONE text whose first line is a comment: C-comment-first)
#   Z*  a line written later, with the thing still in hand, is not taken for the start's; a
#       text that is a comment as a whole (a report, `# declined:`, `# failed:`) never is
#   O*  a log written before this issue replays as it did; a real undo is still one
#
# The rows read the session log: they run with --logdir (run_suites.sh --logdir, and the
# display lane of the full regression).
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-F-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name thing_in_hand_given_up_by_u_2117
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

proc wkey {} { key 119 }
proc logfile {} { xschem get actionlog_filename }
proc logsize {} { set f [logfile] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
# the lines the log gained, without the `#=` reports that timers write
proc loggained {n} {
    set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#=*} $l]} { lappend o $l } }
    return $o
}
proc sheet {} {
    set w {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend w [lrange [xschem wire_coord $i] 0 3] }
    list [xschem get instances] [lsort $w] [xschem get texts]
}
# a paste, a symbol, a text or a pin on the pointer
proc inhand {} { expr {([xschem get ui_state] & (256 | 1024 | 8192 | 16384)) != 0} }
proc logged_edit {} { wkey ; hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300 ; clickat 1100 -300 ; esc ; esc }
# a line typed in the Command window: through its own entry and ciw_exec on a display, by
# ciw_exec's own sequence without one (the entry is a widget)
proc typed {cmd} {
    if {$::GUI && [winfo exists .ciw.c.e]} {
        .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $cmd ; ciw_exec
    } else {
        xschem log_action -reset ; xschem log_action -suppressecho 1
        set ::ciw_out_pending {}
        set code [catch {uplevel #0 $cmd} res]
        xschem log_action -suppressecho 0 ; ciw_log_outcome $code $cmd $res
    }
    update idletasks
}
proc pick {menu label} { set m [xschem get top_path].menubar.$menu ; $m invoke [$m index $label] ; update idletasks }
# a press of a button of the toolbar
proc tb {name} { [xschem get top_path].toolbar.b$name invoke ; update idletasks }
# the forms that a text and a symbol ask, answered at once
rename enter_text enter_text_2117
proc enter_text {args} { set ::tctx::retval hello ; set ::props {} ; return }
rename load_file_dialog load_file_dialog_2117
proc load_file_dialog {args} { return [file join $::scratch blk.sym] }
set nfb_was [expr {[info exists ::new_file_browser] ? $::new_file_browser : 0}]
set ::new_file_browser 0
# a pick of the canvas's own menu (the right button): the menu is answered at once
set ctx_had [llength [info procs context_menu]]
if {$ctx_had} { rename context_menu context_menu_2117 }
proc context_menu {} { return $::ctxpick }
proc rightpick {n} { set ::ctxpick $n ; lassign $::LAST mx my ; xschem callback .drw 5 $mx $my 0 3 0 1024 ; update idletasks }

# The session (an edit that IS in the log, the thing taken in hand, `u`), then the lines the log
# gained given again to the bench as saved (replay_action_log, the door of Tools > `Replay
# action log...`): {the thing was in hand} {the session kept the edit} {the replay ends on the
# session's sheet} {`xschem undo` among the lines} {the comment among them} {the replay ends with
# something in hand}
proc replayed {begin {lines_var {}}} {
    start
    set n0 [logsize]
    logged_edit
    set s1 [sheet]
    eval $begin
    set had [inhand]
    ukey
    set sess [sheet]
    esc ; esc
    set lines [loggained $n0]
    if {$lines_var ne {}} { upvar 1 $lines_var lv ; set lv $lines }
    set lf [file join $::scratch replay_2117.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    start
    catch {replay_action_log $lf}
    set rep [sheet] ; set hand [inhand]
    esc ; esc
    file delete -force $lf
    list $had [expr {$sess eq $s1}] [expr {$rep eq $sess}] [expr {[lsearch -exact $lines {xschem undo}] >= 0}] \
        [expr {[lsearch -glob $lines {# undo:*}] >= 0}] $hand
}

if {[logfile] eq {}} {
    puts "skip: K C Z O rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group K {
        foreach {k what begin} {
            paste       {RD clicked, Ctrl-c, Ctrl-v: its copy on the pointer}       {copy_paste}
            paste-two   {RD and R1 selected, Ctrl-c, Ctrl-v: both copies on the pointer} {clickat 350 0 ; xschem select instance [idx R1] ; key 99 4 ; key 118 4 ; hover 380 60}
            paste-cmd   {RD copied, a script's `xschem paste`}                      {clickat 350 0 ; key 99 4 ; xschem paste ; hover 380 60}
            text        {the key `t`, a text typed in its form: the text on the pointer} {hover 600 -300 ; key 116 ; hover 620 -280}
            text-cmd    {a script's `xschem place_text`}                             {xschem place_text ; hover 620 -280}
            symbol      {Shift-I, a symbol chosen: the symbol on the pointer}        {hover 600 -300 ; key 73 1 ; hover 620 -280}
            symbol-cmd  {a script's `xschem place_symbol`}                           {xschem place_symbol colib/blk.sym ; hover 620 -280}
            paste-ctx   {RD copied, the right button's menu, `Paste clipboard`}               {clickat 350 0 ; key 99 4 ; hover 380 60 ; rightpick 8 ; hover 390 70}
            text-ctx    {the right button's menu, `Insert text`}                     {hover 600 -300 ; rightpick 6 ; hover 620 -280}
            symbol-ctx  {the right button's menu, `Insert symbol`}                   {hover 600 -300 ; rightpick 1 ; hover 620 -280}
        } {
            check "F2117-K-$k an edit, $what, `u`: it was in hand, the edit is kept; the log's lines given again leave the session's sheet; no `xschem undo` among them, the comment in its place; nothing in hand after the replay" \
                [replayed $begin] {1 1 1 0 1 0}
        }
        # the toolbar's buttons: their press writes no line for the start either
        if {$GUI && [winfo exists [xschem get top_path].toolbar.bEditPaste]} {
            foreach {k what begin} {
                paste-tb    {RD copied, the toolbar's `Paste`}      {clickat 350 0 ; key 99 4 ; tb EditPaste ; hover 380 60}
                text-tb     {the toolbar's `Insert Text`}           {hover 600 -300 ; tb ToolInsertText ; hover 620 -280}
                symbol-tb   {the toolbar's `Insert Symbol`}         {hover 600 -300 ; tb ToolInsertSymbol ; hover 620 -280}
            } {
                check "F2117-K-$k an edit, $what, `u`: it was in hand, the edit is kept; the log's lines given again leave the session's sheet; no `xschem undo` among them, the comment in its place; nothing in hand after the replay" \
                    [replayed $begin] {1 1 1 0 1 0}
            }
        } else {
            puts "skip: F2117-K-paste-tb K-text-tb K-symbol-tb -- the toolbar's buttons need a display with the toolbar on it"
        }
    }
    group C {
        foreach {k what begin line} {
            paste  {RD copied, `xschem paste` typed in the Command window}                 {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {xschem paste}
            text   {`xschem place_text` typed in the Command window}                       {typed {xschem place_text} ; hover 620 -280} {xschem place_text}
            symbol {`xschem place_symbol colib/blk.sym` typed in the Command window}       {typed {xschem place_symbol colib/blk.sym} ; hover 620 -280} {xschem place_symbol colib/blk.sym}
        } {
            set r [replayed $begin lines]
            check "F2117-C-$k an edit, $what, `u`: the start is a line of the log, so the press stays `xschem undo` and no comment is written; the replay has the thing in hand at that line, gives it up there, and ends on the session's sheet with nothing in hand" \
                [list $r [expr {[lsearch -exact $lines $line] >= 0}]] {{1 1 1 1 0 0} 1}
        }
        # two lines put into the Command window as ONE text, the first a comment (a snippet pasted
        # with its comment line): the text has a live line, so it is the start's line
        set r [replayed {clickat 350 0 ; key 99 4 ; typed "# place the copy\nxschem paste" ; hover 380 60} lines]
        check "F2117-C-comment-first an edit, RD copied, the two lines `# place the copy` and `xschem paste` typed in the Command window as one text, `u`: the text is the start's line, so the press stays `xschem undo` and no comment is written; the replay ends on the session's sheet with nothing in hand" \
            [list $r [expr {[lsearch -exact $lines {xschem paste}] >= 0}]] {{1 1 1 1 0 0} 1}
        if {!$GUI || ![winfo exists .ciw.c.e]} {
            puts "skip: F2117-C-comment-first-key -- Alt+F5 and the Command window's own entry need a display"
        } else {
            set r [replayed {clickat 350 0 ; key 99 4 ; key 65474 8 ; update ; .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 "# place the copy\nxschem paste" ; ciw_exec ; update idletasks ; hover 380 60} lines]
            check "F2117-C-comment-first-key the same after Alt+F5, the two lines put into the Command window's own entry and its own Return: `xschem undo`; the replay ends on the session's sheet with nothing in hand" \
                [list $r [expr {[lsearch -exact $lines {xschem paste}] >= 0}]] {{1 1 1 1 0 0} 1}
        }
        if {!$GUI} {
            puts "skip: F2117-C-menu -- a menu's pick needs a display"
        } else {
            set r [replayed {clickat 350 0 ; key 99 4 ; pick edit Paste ; hover 380 60} lines]
            check "F2117-C-menu an edit, RD copied, Edit > Paste, `u`: the pick's line `xschem paste` is in the log and the press stays `xschem undo`; the replay ends on the session's sheet with nothing in hand" \
                [list $r [expr {[lsearch -exact $lines {xschem paste}] >= 0}]] {{1 1 1 1 0 0} 1}
        }
    }
    group Z {
        # a line that is written with the copy still in hand, after the pointer moved: not the start's
        set r [replayed {copy_paste ; xschem log_action {xschem zoom_full} ; hover 390 70} lines]
        check "F2117-Z1 Ctrl-v, the pointer moved, a zoom's line written with the copy still in hand, `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
            [list $r [expr {[lsearch -exact $lines {xschem zoom_full}] >= 0}]] {{1 1 1 0 1 0} 1}
        # ...and a second thing taken by its key after one whose start was a line: the note is of
        # the last. The two sheets are not compared here (they were not when the Escape that gave
        # the typed text up wrote no line; since issue 2193 it writes `xschem abort_operation 1`,
        # and row Z5 of test_escape_gives_up_a_started_line_2193.tcl compares them)
        set r [replayed {typed {xschem place_text} ; hover 620 -280 ; esc ; esc ; copy_paste}]
        check "F2117-Z2 a text asked in the Command window and given up with Escape, then Ctrl-c, Ctrl-v, `u`: the comment (the line of the text's start is not taken for the paste's)" \
            [list [lindex $r 0] [lindex $r 1] [lindex $r 3] [lindex $r 4]] {1 1 0 1}
        # THE POINTER STILL after Ctrl-v (no hover in these rows): a line of another writer is not the
        # start's. A `#` line (a report of the Waveforms window, written by a timer) never is...
        set r [replayed {clickat 350 0 ; key 99 4 ; key 118 4 ; xschem log_action {#= a report by a timer}}]
        check "F2117-Z3 Ctrl-v, the pointer not moved, a `#=` report written to the log, `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
            $r {1 1 1 0 1 0}
        # ...and a line typed in the Command window AFTER the copy came in hand is that line's own
        set r [replayed {clickat 350 0 ; key 99 4 ; key 118 4 ; typed {xschem zoom_full}} lines]
        check "F2117-Z4 Ctrl-v, the pointer not moved, `xschem zoom_full` typed in the Command window, `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
            [list $r [expr {[lsearch -exact $lines {xschem zoom_full}] >= 0}]] {{1 1 1 0 1 0} 1}
        # ...nor is a `# declined:` line, the `#=` line of a result, or the `# failed:` line of a typed
        # line that took the copy in hand and then failed
        set r [replayed {clickat 350 0 ; key 99 4 ; key 118 4 ; xschem log_action -noecho {# declined: xschem reload}}]
        check "F2117-Z6 Ctrl-v, the pointer not moved, a `# declined:` line written to the log, `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
            $r {1 1 1 0 1 0}
        set r [replayed {clickat 350 0 ; key 99 4 ; key 118 4 ; xschem log_action -result {some result}}]
        check "F2117-Z7 Ctrl-v, the pointer not moved, the `#=` line of a result written to the log, `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
            $r {1 1 1 0 1 0}
        set r [replayed {clickat 350 0 ; key 99 4 ; typed {xschem paste ; error boom} ; hover 380 60}]
        check "F2117-Z8 RD copied, `xschem paste ; error boom` typed in the Command window (the copy in hand, the line in the log as `# failed: ...`), `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
            $r {1 1 1 0 1 0}
        # ...nor is a text of several lines that are all comments (blanks before the `#`, a blank line)
        set r [replayed {clickat 350 0 ; key 99 4 ; key 118 4 ; xschem log_action -noecho "# one\n\n   # two"}]
        check "F2117-Z9 Ctrl-v, the pointer not moved, a text of two comment lines and a blank one written to the log, `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
            $r {1 1 1 0 1 0}
        # THE JOIN OF THE ELEVENTH ROUND (issues 2117 and 2125): THE RUN KEY'S LINE IS WRITTEN LATE.
        # A press of the run key writes nothing at once; the work it leaves for the editor's next
        # idle moment writes `ase::ui::run_for_current` when the run started
        # (ase::ui::run_key_logged, called by ase::ui::run_for_window). With Ctrl-v typed between
        # the press and that work, the pointer not moved, that live line came while the copy's
        # start was still waited for and was taken for it: `u` wrote `xschem undo`, and the log
        # given again took back the edit the session had kept. The row calls the work's own
        # writer, as the work does after a press that started the run.
        set r [replayed {clickat 350 0 ; key 99 4 ; key 118 4 ; ase::ui::run_key_logged 1 ase::ui::run_for_current} lines]
        check "F2117-Z10 Ctrl-v, the pointer not moved, the run key's late line written by its work (a run that started), `u`: the comment, not `xschem undo`; the run's line is in the log; the replay leaves the session's sheet" \
            [list $r [expr {[lsearch -exact $lines {ase::ui::run_for_current}] >= 0}]] {{1 1 1 0 1 0} 1}
        if {!$GUI} {
            puts "skip: F2117-Z5 -- a menu's pick needs a display"
        } else {
            set r [replayed {clickat 350 0 ; key 99 4 ; key 118 4 ; pick view {Zoom Full}} lines]
            check "F2117-Z5 Ctrl-v, the pointer not moved, View > Zoom Full picked, `u`: the comment, not `xschem undo`; the replay leaves the session's sheet" \
                [list $r [expr {[lsearch -exact $lines {xschem zoom_full}] >= 0}]] {{1 1 1 0 1 0} 1}
        }
    }
    if {!$GUI} {
        puts "skip: F2117-TT1 TT2 -- a second tab needs a display"
    } else {
    group T {
        # two tabs: each answers for its own thing in hand. The boxes of a second tab on the
        # same file are answered at once
        foreach b {tk_messageBox alert_ ask_save} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_2117 } }
        proc ::tk_messageBox {args} { return ok }
        proc ::alert_ {args} { return 1 }
        proc ::ask_save {args} { return yes }
        proc tab2 {} { xschem new_schematic create {} $::TB ; update ; return [xschem get current_win_path] }
        proc closetabs {} {
            catch {xschem new_schematic switch .drw {} 0}
            foreach w [list .x1.drw .x2.drw .x3.drw] { catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 } }
            catch {xschem new_schematic switch .drw {} 0} ; update
        }
        # TT1: a copy asked in the Command window, still in hand in tab 1; a text by its key in tab 2
        start ; set n0 [logsize] ; logged_edit
        clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60
        set h1 [inhand]
        set t2 [tab2]
        hover 600 -300 ; key 116 ; hover 620 -280
        set h2 [inhand]
        esc ; esc
        xschem new_schematic switch .drw ; update
        set h1b [inhand]
        ukey
        set devs [xschem get instances]
        esc ; esc
        set lines [loggained $n0]
        closetabs
        set lf [file join $::scratch tabs_2117.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        start
        catch {replay_action_log $lf}
        set rep [list [inhand] [expr {[xschem get instances] == $devs}]]
        esc ; esc ; file delete -force $lf
        check "F2117-TT1 `xschem paste` typed in the Command window (the copy in hand in tab 1), a second tab, there the key `t` (a text in hand) and Escape, back in tab 1 (the copy still in hand), `u`: the press is `xschem undo`, not the comment; the log given again ends with nothing in hand and the session's count of devices" \
            [list $h1 $h2 $h1b [expr {[lsearch -exact $lines {xschem undo}] >= 0}] [expr {[lsearch -glob $lines {# undo:*}] >= 0}] $rep] {1 1 1 1 0 {0 1}}
        # TT2, the mirror: a text asked in the Command window in tab 2, still in hand there; then a
        # copy by its keys in tab 1; `u` in tab 2, then `u` in tab 1: each press is its own tab's
        start ; set n0 [logsize] ; logged_edit
        set t2 [tab2]
        typed {xschem place_text} ; hover 620 -280
        set h2 [inhand]
        xschem new_schematic switch .drw ; update
        clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60
        set h1 [inhand]
        xschem new_schematic switch $t2 ; update
        set h2b [inhand]
        ukey
        set l2 [lindex [loggained $n0] end]
        xschem new_schematic switch .drw ; update
        ukey
        set l1 [lindex [loggained $n0] end]
        esc ; esc ; closetabs
        check "F2117-TT2 a text asked in the Command window in tab 2 (in hand there), then Ctrl-c, Ctrl-v in tab 1 (a copy in hand there); `u` in tab 2 is `xschem undo` (its start is a line of the log), `u` in tab 1 is the comment (its start is not)" \
            [list $h2 $h1 $h2b $l2 [string range $l1 0 6]] {1 1 1 {xschem undo} {# undo:}}
        foreach b {tk_messageBox alert_ ask_save} { rename ::$b {} ; if {[llength [info commands ::${b}_2117]]} { rename ::${b}_2117 ::$b } }
        rename tab2 {} ; rename closetabs {}
    }
    }
    group O {
        # a log of before this issue: `xschem undo` where the paste by its keys was given up. It
        # replays as it did: the line is a plain undo and takes the wire back
        start
        set lf [file join $::scratch old_2117.log]
        set f [open $lf w]
        puts $f "xschem wire 1000 -300 1100 -300\nxschem select_at 350 0\nxschem copy\nxschem undo"
        close $f
        set w0 [xschem get wires]
        catch {replay_action_log $lf}
        check "F2117-O1 a log written before this issue (`xschem undo` after the copy) replays as it did: the line is a plain undo and the wire it drew is taken back" \
            [expr {[xschem get wires] - $w0}] 0
        file delete -force $lf
        esc ; esc
        # a real undo is still written as one
        start
        set n0 [logsize]
        logged_edit
        ukey
        check "F2117-O2 an edit, `u` with nothing in hand: the log says `xschem undo`" \
            [list [xschem get wires] [expr {[lsearch -exact [loggained $n0] {xschem undo}] >= 0}]] {3 1}
        # a copy that was PUT DOWN and then taken back: its two lines replay to the session's sheet
        start
        set n0 [logsize]
        logged_edit
        copy_paste ; clickat 380 60 ; esc ; esc
        set placed [xschem get instances]
        ukey
        set sess [sheet]
        set lines [loggained $n0]
        set lf [file join $::scratch put_2117.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        start
        catch {replay_action_log $lf}
        check "F2117-O3 Ctrl-v, a click (the copy is put down), `u` (the copy is taken back): written as before, the paste's line and `xschem undo`; the replay ends on the session's sheet" \
            [list $placed [expr {[sheet] eq $sess}] [expr {[lsearch -exact $lines {xschem undo}] >= 0}] [llength [lsearch -all -glob $lines {xschem paste *}]]] {13 1 1 1}
        file delete -force $lf
        esc ; esc
    }
}

set ::new_file_browser $nfb_was
rename context_menu {}
if {$ctx_had} { rename context_menu_2117 context_menu }
rename enter_text {} ; rename enter_text_2117 enter_text
rename load_file_dialog {} ; rename load_file_dialog_2117 load_file_dialog
finish
