# test_escape_gives_up_a_started_line_2193.tcl -- issue 2193: Escape of a thing whose start is a
# line of the session log writes the line that gives it up (doc/claude/issues/2193-*.md; the card
# `four-older-places-where-the-session-log-does-not-replay-a-thing-in-hand-as-the-session-had-
# it`, its third thing).
#
# The user's steps: `xschem paste` (or `xschem place_text`, `xschem place_symbol <cell>`) typed
# in the Command window, the copy on the pointer, Escape. The log held the typed line and
# nothing for the Escape; Tools > `Replay action log...` on those lines ended with the copy
# still on the pointer (and the next click put it down: one device more than the session).
# Now escape_terminal() (src/callback.c) writes `xschem abort_operation 1` after an Escape that
# gave up a thing whose start is a line of the log (hand_start_in_log(), src/save.c: the rule
# `u` has had since issue 2117). A thing taken by its key has no line for its start, and its
# Escape still writes none.
#
#   E*  typed in the Command window, picked in the Edit menu, then Escape: the line is written
#       and the replay ends where the session ended, nothing in hand
#   K*  taken by its key or by a script's command (no line for the start): no line for Escape
#   H*  a click's line still held when the line is typed: the click stands first (the repair pass)
#   Z*  the neighbours: put down, `u`, a second Escape, nothing in hand, a wire, a busy window
#   C*  (rows U2193-C, the issue's Limits turn) the thing given up by a COMPETING command: the
#       key of a wire, a line, a rectangle or a polygon, the Arc, Circle, Snap wire and Zoom box
#       commands, the key `t`, Delete: the gate writes the line; `u` and `U` keep their own
#   T*  two tabs: each Escape answers for its own tab's thing in hand (a display)
#   O*  a log written before this issue replays as it did; the line with nothing in hand
#
# The rows E, K and Z read the session log: they run with --logdir (run_suites.sh --logdir,
# and the display lane of the full regression).
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R12-RB-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name escape_gives_up_a_started_line_2193
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

proc wkey {} { key 119 }
proc logfile {} { xschem get actionlog_filename }
proc logsize {} { set f [logfile] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
# the lines the log gained, without the `#=` reports that timers write and the mark of the end
proc loggained {n} {
    set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split $t \n] {
        if {[string trim $l] ne {} && ![string match {#=*} $l] && $l ne {# end of the steps}} { lappend o $l }
    }
    return $o
}
proc devs {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        lappend o [list [xschem getprop instance $i name] [lrange [xschem instance_coord $i] 2 5]]
    }
    lsort $o
}
proc wires {} {
    set w {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend w [lrange [xschem wire_coord $i] 0 3] }
    lsort $w
}
# a paste, a symbol, a text or a pin on the pointer
proc inhand {} { expr {([xschem get ui_state] & (256 | 1024 | 8192 | 16384)) != 0} }
# the sheet, the whole selection, and whether a thing is in hand
proc state {} { list [devs] [wires] [xschem get texts] [selnames] [inhand] }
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
# the forms that a text and a symbol ask, answered at once
rename enter_text enter_text_2193
proc enter_text {args} { set ::tctx::retval hello ; set ::props {} ; return }
rename load_file_dialog load_file_dialog_2193
proc load_file_dialog {args} { return [file join $::scratch blk.sym] }
set nfb_was [expr {[info exists ::new_file_browser] ? $::new_file_browser : 0}]
set ::new_file_browser 0

proc replay_of {lines} {
    set lf [file join $::scratch replay_2193.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    start
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    set rep [state]
    catch {xschem abort_operation} ; esc ; esc
    file delete -force $lf
    list $rep $rc
}
# The session (an edit that IS in the log, the thing taken in hand, what the row presses), then
# the lines the log gained given again to the bench as saved: {the thing was in hand before the
# presses} {the session kept the edit and has nothing in hand} {the replay ends where the
# session ended: sheet, selection, nothing in hand} {how many lines `xschem abort_operation 1`}
# {the replay ends on the session's SHEET with the same thing, or nothing, in hand}
proc escaped {begin {presses {esc}} {lines_var {}}} {
    start
    set n0 [logsize]
    logged_edit
    set s1 [list [devs] [wires] [xschem get texts]]
    uplevel #0 $begin
    set had [inhand]
    uplevel #0 $presses
    set sess [state]
    xschem log_action {# end of the steps}
    set lines [loggained $n0]   ;# read before the two Escapes below: they are not the session's
    esc ; esc
    if {$lines_var ne {}} { upvar 1 $lines_var lv ; set lv $lines }
    lassign [replay_of $lines] rep rc
    list $had [expr {[lrange $sess 0 2] eq $s1 && ![lindex $sess 4]}] [expr {!$rc && $rep eq $sess}] \
        [llength [lsearch -all -exact $lines {xschem abort_operation 1}]] \
        [expr {!$rc && [lrange $rep 0 2] eq [lrange $sess 0 2] && [lindex $rep 4] == [lindex $sess 4]}]
}

# ── a log written before this issue; the line with nothing in hand (every arm) ───────
group O {
    start
    lassign [replay_of {{xschem select_at 350 0} {xschem copy} {xschem paste}}] rep rc
    check "RB2193-O1 a log written before this issue (`xschem select_at 350 0`, `xschem copy`, `xschem paste`, no line for the Escape) is run as it was: it ends with the copy on the pointer" \
        [list $rc [lindex $rep 4]] {0 1}
    lassign [replay_of {{xschem select_at 350 0} {xschem copy} {xschem paste} {xschem abort_operation 1}}] rep rc
    check "RB2193-O2 the same lines and `xschem abort_operation 1`: nothing on the pointer, the bench's twelve devices, nothing selected" \
        [list $rc [lindex $rep 4] [llength [lindex $rep 0]] [lindex $rep 3]] {0 0 12 {}}
    lassign [replay_of {{xschem select_at 0 0} {xschem abort_operation 1}}] rep rc
    check "RB2193-O3 `xschem abort_operation 1` with nothing in hand takes nothing away: V1 stays selected, the sheet is the bench's" \
        [list $rc [lindex $rep 3] [llength [lindex $rep 0]] [llength [lindex $rep 1]]] {0 V1 12 3}
}

if {[logfile] eq {}} {
    puts "skip: RB2193-E H K Z T rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group E {
        foreach {k what begin line} {
            paste  {RD copied, `xschem paste` typed in the Command window}            {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {xschem paste}
            text   {`xschem place_text` typed in the Command window}                  {typed {xschem place_text} ; hover 620 -280} {xschem place_text}
            symbol {`xschem place_symbol colib/blk.sym` typed in the Command window}  {typed {xschem place_symbol colib/blk.sym} ; hover 620 -280} {xschem place_symbol colib/blk.sym}
        } {
            set r [escaped $begin {esc} lines]
            check "RB2193-E-$k an edit, $what, Escape: the thing was in hand and is given up, the edit is kept; the log holds the typed line and then `xschem abort_operation 1`; the log's lines given again end where the session ended, nothing on the pointer" \
                [list $r [expr {[lsearch -exact $lines $line] >= 0 && [lsearch -exact $lines $line] < [lsearch -exact $lines {xschem abort_operation 1}]}]] {{1 1 1 1 1} 1}
        }
        # a pin being placed, asked in the Command window (the rule's fourth kind of thing)
        set r [escaped {typed {set ::pin_new_name P1 ; set ::pin_new_dir in ; xschem add_sch_pin -place} ; hover 620 -280} {esc} lines]
        check "RB2193-E-pin an edit, `xschem add_sch_pin -place` typed in the Command window (a pin on the pointer), Escape: `xschem abort_operation 1`; the log's lines given again end where the session ended, nothing on the pointer" \
            $r {1 1 1 1 1}
        # with `escape_deselects` on, Escape still only gives the thing up: the line is the same
        set ::escape_deselects 1
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {esc} lines]
        set ::escape_deselects 0
        check "RB2193-E-deselects the setting `escape_deselects` on, RD copied, `xschem paste` typed, Escape: the same line, and the log's lines given again end where the session ended" \
            $r {1 1 1 1 1}
        # ...and what is done after the Escape is done on the session's sheet in the replay too
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60 ; esc ; clickat 0 0} {key 65535} lines]
        check "RB2193-E-then RD copied, `xschem paste` typed, Escape, a click on V1 and Delete: V1 is deleted in the session and in the replay, and RD and its copy are not (eleven devices)" \
            [list [lindex $r 2] [lindex $r 3] [xschem get instances] [has V1] [has RD]] {1 1 11 0 1}
        # ONE typed line of two commands: the line that gives up takes the copy and leaves the wire
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem wire 2000 2000 2100 2000 ; xschem paste} ; hover 380 60} {esc} lines]
        check "RB2193-E-two RD copied, `xschem wire 2000 2000 2100 2000 ; xschem paste` typed as one line, Escape: the copy is given up and the wire of that line stays, in the session and in the replay" \
            [list $r [expr {[lsearch -exact [wires] {2000 2000 2100 2000}] >= 0}]] {{1 0 1 1 1} 1}
        # ...and a file of two lines run by a typed `source`
        set sf [file join $::scratch two_2193.tcl]
        wfile $sf "xschem wire 2000 2000 2100 2000\nxschem paste"
        set r [escaped "clickat 350 0 ; key 99 4 ; typed {source $sf} ; hover 380 60" {esc} lines]
        check "RB2193-E-sourced RD copied, `source <a file whose lines draw a wire and paste>` typed, Escape: the copy is given up and the file's wire stays, in the session and in the replay" \
            [list $r [expr {[lsearch -exact $lines "source $sf"] >= 0}]] {{1 0 1 1 1} 1}
        file delete -force $sf
        if {!$GUI} {
            puts "skip: RB2193-E-menu -- a menu's pick needs a display"
        } else {
            set r [escaped {clickat 350 0 ; key 99 4 ; pick edit Paste ; hover 380 60} {esc} lines]
            check "RB2193-E-menu an edit, RD copied, Edit > Paste, Escape: the pick's line `xschem paste` and then `xschem abort_operation 1`; the log's lines given again end where the session ended, nothing on the pointer" \
                [list $r [expr {[lsearch -exact $lines {xschem paste}] >= 0}]] {{1 1 1 1 1} 1}
        }
    }
    # ── A CLICK'S LINE STILL HELD WHEN THE LINE IS TYPED (the repair pass, the second reader's F1).
    # A click's `xschem select_at` waits for the next line of the log. The Command window's
    # writer (log_action_noecho(), src/util.c) did not write it first, so the typed line landed
    # BEFORE the click that came before it: given again, the click ran with the thing in hand
    # and its unselect put the thing down on the sheet. Now the click's line stands first.
    proc clickfirst {lines line} {
        set i [lindex [lsearch -all -glob $lines {xschem select_at *}] end]
        set j [lsearch -exact $lines $line]
        expr {$i ne {} && $j >= 0 && $i < $j}
    }
    group H {
        start ; set devs0 [xschem get instances] ; set texts0 [xschem get texts]
        foreach {k what begin line} {
            paste  {RD clicked, Ctrl-c, a click on V1, `xschem paste` typed}
                   {clickat 350 0 ; key 99 4 ; clickat 0 0 ; typed {xschem paste} ; hover 380 60} {xschem paste}
            text   {a click on V1, `xschem place_text` typed}
                   {clickat 0 0 ; typed {xschem place_text} ; hover 620 -280} {xschem place_text}
            symbol {a click on V1, `xschem place_symbol colib/blk.sym` typed}
                   {clickat 0 0 ; typed {xschem place_symbol colib/blk.sym} ; hover 620 -280} {xschem place_symbol colib/blk.sym}
            pin    {a click on V1, `xschem add_sch_pin -place` typed}
                   {clickat 0 0 ; typed {set ::pin_new_name P1 ; set ::pin_new_dir in ; xschem add_sch_pin -place} ; hover 620 -280}
                   {set ::pin_new_name P1 ; set ::pin_new_dir in ; xschem add_sch_pin -place}
        } {
            set r [escaped $begin {esc} lines]
            check "RB2193-H-$k an edit, $what in the Command window, Escape: the click's line stands BEFORE the typed line in the log, and the log's lines given again end where the session ended; read at the end of the replay: the bench's devices and texts, not one more, and nothing on the pointer" \
                [list $r [clickfirst $lines $line] [expr {[xschem get instances] - $devs0}] [expr {[xschem get texts] - $texts0}] [inhand]] {{1 1 1 1 1} 1 0 0 0}
        }
        # ...and with nothing in hand: a click, then a move typed there
        start ; set n0 [logsize]
        clickat 0 0 ; typed {xschem move_objects 100 0}
        set sess [state] ; set v1s [where V1]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        lassign [replay_of $lines] rep rc
        check "RB2193-H-move a click on V1, `xschem move_objects 100 0` typed in the Command window: V1 stands 100 to the right in the session; the click's line stands before the typed line, and the log's lines given again move V1 too (read at the end of the replay)" \
            [list $v1s [clickfirst $lines {xschem move_objects 100 0}] [expr {!$rc && $rep eq $sess}] [where V1]] {{100 0} 1 1 {100 0}}
        # what the typed line keeps: it is written after its command ran, so a line that fails
        # is written as its `# failed:` comment, and the click before it still stands first
        start ; set n0 [logsize]
        clickat 0 0 ; typed {error stop_here_2193}
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        set f [lsearch -glob $lines {# failed:*stop_here_2193*}]
        check "RB2193-H-failed a click on V1, then a line that fails typed in the Command window: the line is written as its `# failed:` comment, after the click's line, and no command of it is written" \
            [list [expr {$f > 0 && [string match {xschem select_at *} [lindex $lines [expr {$f - 1}]]]}] [lsearch -exact $lines {error stop_here_2193}]] {1 -1}
        # ...and a `descend` typed there still takes the held click into its own line
        start ; set n0 [logsize]
        lassign [where x1] a b ; clickat $a [expr {$b + 10}] ; typed {xschem descend}
        set lvl [xschem get currsch]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        check "RB2193-H-descend a click on the block x1, `xschem descend` typed in the Command window: the sheet is one level down, the log holds `xschem descend -inst x1` and no `xschem select_at` line (the click is taken into the descend's own line, as before)" \
            [list $lvl [lsearch -exact $lines {xschem descend -inst x1}] [lsearch -glob $lines {xschem select_at *}]] {1 0 -1}
        start
    }
    group K {
        foreach {k what begin} {
            paste     {RD clicked, Ctrl-c, Ctrl-v: its copy on the pointer}  {copy_paste}
            paste-cmd {RD copied, a script's `xschem paste`}                 {clickat 350 0 ; key 99 4 ; xschem paste ; hover 380 60}
            text      {the key `t`, a text typed in its form}                {hover 600 -300 ; key 116 ; hover 620 -280}
            symbol    {Shift-I, a symbol chosen}                             {hover 600 -300 ; key 73 1 ; hover 620 -280}
        } {
            set r [escaped $begin {esc} lines]
            check "RB2193-K-$k an edit, $what, Escape: the start has no line in the log and Escape writes none; the edit is kept and the log's lines given again leave the session's sheet with nothing on the pointer" \
                [list [lindex $r 0] [lindex $r 1] [lindex $r 3] [lsearch -glob $lines {xschem abort_operation*}] [lindex $r 4]] {1 1 0 -1 1}
        }
    }
    group Z {
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {esc ; esc ; esc}]
        check "RB2193-Z1 `xschem paste` typed, Escape three times: ONE line `xschem abort_operation 1`; the log's lines given again end where the session ended" $r {1 1 1 1 1}
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {ukey} lines]
        check "RB2193-Z2 `xschem paste` typed, then `u` (the rule of issue 2117): `xschem undo` and no `xschem abort_operation` line; the log's lines given again end where the session ended" \
            [list $r [expr {[lsearch -exact $lines {xschem undo}] >= 0}]] {{1 1 1 0 1} 1}
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60 ; hover 700 300 ; clickat 700 300} {esc} lines]
        check "RB2193-Z3 `xschem paste` typed and the copy PUT DOWN with a click, then Escape: nothing was in hand at the Escape and no `xschem abort_operation` line is written" \
            [list [lindex $r 0] [lindex $r 3]] {0 0}
        set r [escaped {clickat 350 0} {esc ; esc}]
        check "RB2193-Z4 a device selected, nothing in hand, Escape twice: no line" [list [lindex $r 0] [lindex $r 3]] {0 0}
        set r [escaped {typed {xschem place_text} ; hover 620 -280 ; esc ; copy_paste} {esc} lines]
        # the selection is not compared in this row: after Ctrl-v and Escape nothing is selected
        # in the session and the log has no line that lets the selection go (issue 2117, Open 1)
        check "RB2193-Z5 a text asked in the Command window and given up with Escape, then Ctrl-c, Ctrl-v and Escape: ONE line `xschem abort_operation 1` (the typed text's); the keyed paste's Escape writes none; the log's lines given again leave the session's sheet with nothing on the pointer" \
            [list [lindex $r 0] [lindex $r 1] [lindex $r 3] [lindex $r 4]] {1 1 1 1}
        set r [escaped {wkey ; hover 600 -300 ; clickat 600 -300 ; hover 700 -300} {esc ; esc}]
        check "RB2193-Z6 a wire begun by its key, Escape twice: no `xschem abort_operation` line" [lindex $r 3] 0
        # a window that is busy refuses the Escape: the thing stays in hand and nothing is written
        start
        set n0 [logsize]
        clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60
        set sem [xschem get semaphore]
        xschem set semaphore 2
        esc
        set busy_hand [inhand]
        xschem set semaphore $sem
        set busy_lines [loggained $n0]
        esc
        set after_lines [loggained $n0]
        check "RB2193-Z7 `xschem paste` typed, the window busy (a form up), Escape: the copy stays on the pointer and no line is written; the Escape after the form is gone gives it up and writes the line" \
            [list $busy_hand [lsearch -exact $busy_lines {xschem abort_operation 1}] [inhand] [expr {[lsearch -exact $after_lines {xschem abort_operation 1}] >= 0}]] {1 -1 0 1}
        esc ; esc
    }
    # -- A THING WHOSE START IS A LINE, GIVEN UP BY A COMPETING COMMAND (the issue's Limits turn).
    # The key of another command gives a thing in hand up through its gate (leave_merge_for(),
    # leave_placement_for(), src/callback.c: "Wire: pending paste abandoned"); Delete gives a
    # paste up (paste_in_hand_given_up()). The gates wrote nothing, and the log given again
    # ended with the thing still on the pointer. Each row is read at the END of the replay.
    group C {
        foreach {b what begin} {
            paste  {RD copied, `xschem paste` typed}             {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60}
            text   {`xschem place_text` typed}                   {typed {xschem place_text} ; hover 620 -280}
            symbol {`xschem place_symbol colib/blk.sym` typed}   {typed {xschem place_symbol colib/blk.sym} ; hover 620 -280}
        } {
            foreach {g gate gwhat} {
                w    {key 119}          {the key `w` (a wire)}
                L    {key 76 1}         {Shift-L (a line)}
                r    {key 114}          {the key `r` (a rectangle)}
                P    {key 80 1}         {Shift-P (a polygon)}
                arc  {xschem arc}       {the Arc command}
                circ {xschem circle}    {the Circle command}
                snap {xschem snap_wire} {the Snap wire command}
                zoom {xschem zoom_box}  {the Zoom box command}
            } {
                set r [escaped $begin $gate lines]
                check "U2193-C-$b-$g an edit, $what in the Command window, then $gwhat: the thing was in hand and is given up, the edit is kept; ONE line `xschem abort_operation 1`; the log's lines given again end where the session ended, nothing on the pointer" \
                    $r {1 1 1 1 1}
            }
        }
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {hover 600 -300 ; key 116 ; hover 620 -280 ; esc} lines]
        check "U2193-C-paste-t `xschem paste` typed, then the key `t` (the copy is given up, a text is taken by its key) and Escape: ONE line `xschem abort_operation 1`, the gate's; the keyed text's Escape writes none; the log's lines given again end where the session ended" \
            $r {1 1 1 1 1}
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {key 65535} lines]
        check "U2193-C-paste-del `xschem paste` typed, then the Delete key (the copy is given up, nothing is deleted): ONE line `xschem abort_operation 1`; the log's lines given again end where the session ended, nothing on the pointer" \
            $r {1 1 1 1 1}
        set r [escaped {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60} {typed {xschem place_text} ; hover 620 -280 ; esc} lines]
        set a [lsearch -exact $lines {xschem abort_operation 1}]
        check "U2193-C-paste-typed `xschem paste` typed, then `xschem place_text` typed (the copy is given up, a text is in hand), Escape: the gate's line stands BEFORE `xschem place_text`, which is still written, and the Escape's line after it; the log's lines given again end where the session ended" \
            [list $r [expr {$a >= 0 && $a < [lsearch -exact $lines {xschem place_text}]}]] {{1 1 1 2 1} 1}
        # a thing taken by its KEY has no line for its start: its give-up at a gate writes none
        set r [escaped {copy_paste} {key 119} lines]
        check "U2193-C-keyed RD clicked, Ctrl-c, Ctrl-v (no line for the start), then the key `w`: the copy is given up and NO `xschem abort_operation` line is written; the log's lines given again leave the session's sheet with nothing on the pointer" \
            [list [lindex $r 0] [lindex $r 1] [lindex $r 3] [lsearch -glob $lines {xschem abort_operation*}] [lindex $r 4]] {1 1 0 -1 1}
        # `u` and `U` come through the same gates and keep their own line
        foreach {k press own what begin} {
            text-u  ukey {xschem undo} {`xschem place_text` typed}  {typed {xschem place_text} ; hover 620 -280}
            paste-U Ukey {xschem redo} {RD copied, `xschem paste` typed} {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60}
        } {
            set r [escaped $begin $press lines]
            check "U2193-C-$k $what, then `[expr {$press eq {ukey} ? {u} : {U}}]`: the thing is given up, the press writes its own line `$own` and NO `xschem abort_operation` line; the log's lines given again end where the session ended" \
                [list $r [expr {[lsearch -exact $lines $own] >= 0}]] {{1 1 1 0 1} 1}
        }
    }
    if {!$GUI} {
        puts "skip: RB2193-T1 T2 U2193-T3 -- a second tab needs a display"
    } else {
    group T {
        # two tabs: each Escape answers for its own tab's thing in hand (the start of the thing
        # is noted in the window's own record, issue 2117). The boxes of a second tab on the
        # same file are answered at once
        foreach b {tk_messageBox alert_ ask_save} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_2193 } }
        proc ::tk_messageBox {args} { return ok }
        proc ::alert_ {args} { return 1 }
        proc ::ask_save {args} { return yes }
        proc tab2 {} { xschem new_schematic create {} $::TB ; update ; xschem zoom_full ; update idletasks ; return [xschem get current_win_path] }
        proc closetabs {} {
            catch {xschem new_schematic switch .drw {} 0}
            foreach w [list .x1.drw .x2.drw .x3.drw] { catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 } }
            catch {xschem new_schematic switch .drw {} 0} ; update
        }
        proc naborts {n0} { llength [lsearch -all -exact [loggained $n0] {xschem abort_operation 1}] }
        # T1: a copy asked in the Command window, in hand in tab 1; a copy by its keys in tab 2
        start ; set n0 [logsize] ; logged_edit
        clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60
        set h1 [inhand]
        set t2 [tab2]
        clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60
        set h2 [inhand]
        esc
        set h2b [inhand] ; set a2 [naborts $n0]
        xschem new_schematic switch .drw ; update
        set h1b [inhand]
        esc
        set h1c [inhand] ; set a1 [naborts $n0]
        esc ; esc ; closetabs
        check "RB2193-T1 `xschem paste` typed in the Command window (the copy in hand in tab 1), a second tab, there Ctrl-c, Ctrl-v (a copy in hand) and Escape: no line (its start is not a line); back in tab 1 the copy is still in hand, Escape: the line `xschem abort_operation 1`, once" \
            [list $h1 $h2 $h2b $a2 $h1b $h1c $a1 [expr {$t2 ne {.drw}}]] {1 1 0 0 1 0 1 1}
        # T2, the mirror: a text asked in the Command window in tab 2, in hand there; a copy by its
        # keys in tab 1; Escape in tab 1 writes nothing, Escape in tab 2 writes the line
        start ; set n0 [logsize] ; logged_edit
        set t2 [tab2]
        typed {xschem place_text} ; hover 620 -280
        set h2 [inhand]
        xschem new_schematic switch .drw ; update
        clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60
        set h1 [inhand]
        esc
        set h1b [inhand] ; set a1 [naborts $n0]
        xschem new_schematic switch $t2 ; update
        set h2b [inhand]
        esc
        set h2c [inhand] ; set a2 [naborts $n0]
        esc ; esc ; closetabs
        check "RB2193-T2 a text asked in the Command window in tab 2 (in hand there), then Ctrl-c, Ctrl-v in tab 1 (a copy in hand there) and Escape: no line; back in tab 2 the text is still in hand, Escape: the line `xschem abort_operation 1`, once" \
            [list $h2 $h1 $h1b $a1 $h2b $h2c $a2] {1 1 0 0 1 0 1}
        # the gate of a competing command asks its own tab's note too: a copy asked in the
        # Command window in hand in tab 1; in tab 2 a copy by its keys and `w` (no line); back
        # in tab 1, `w`: the line, once
        start ; set n0 [logsize] ; logged_edit
        clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60
        set h1 [inhand]
        set t2 [tab2]
        clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60
        set h2 [inhand]
        key 119
        set h2b [inhand] ; set a2 [naborts $n0]
        esc ; esc
        xschem new_schematic switch .drw ; update
        set h1b [inhand]
        key 119
        set h1c [inhand] ; set a1 [naborts $n0]
        esc ; esc ; closetabs
        check "U2193-T3 `xschem paste` typed in the Command window (the copy in hand in tab 1), a second tab, there Ctrl-c, Ctrl-v and the key `w`: that copy is given up and no line is written (its start is not a line); back in tab 1 the typed copy is still in hand, `w`: it is given up and the line `xschem abort_operation 1` is written, once" \
            [list $h1 $h2 $h2b $a2 $h1b $h1c $a1 [expr {$t2 ne {.drw}}]] {1 1 0 0 1 0 1 1}
        foreach b {tk_messageBox alert_ ask_save} { rename ::$b {} ; if {[llength [info commands ::${b}_2193]]} { rename ::${b}_2193 ::$b } }
        rename tab2 {} ; rename closetabs {} ; rename naborts {}
    }
    }
}

set ::new_file_browser $nfb_was
rename enter_text {} ; rename enter_text_2193 enter_text
rename load_file_dialog {} ; rename load_file_dialog_2193 load_file_dialog
finish
