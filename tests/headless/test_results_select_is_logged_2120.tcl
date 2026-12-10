# test_results_select_is_logged_2120.tcl -- issue 2120: the pick of Results > `Select…` is a line
# of the session log, so that the log given again reads the same result at each Ctrl-R
# (doc/claude/issues/2120-*.md; the card
# `replay-of-a-session-with-results-select-does-not-end-on-the-sessions-strips`).
#
# The user's steps, in the Waveforms window: a typed X, a zoom, Results > `Select…` of the AC
# analysis, Ctrl-R, `u`, `u`, Shift-u, a typed X, `Select…` of the transient, Ctrl-R, `u`. The
# log held `wviewer::reload ...` for each Ctrl-R and no line for the two picks, so Tools >
# `Replay action log...` read whatever was selected then and ended on other strips.
# Now ase::ui::rsel_commit (src/ase_window.tcl) writes `ase::ui::rsel_replay <session> <file>
# <analysis> <kind>` for a pick that was taken, and that line makes the pick again with no
# dialog.
#
#   S*  the line itself (every arm, read through the seam ase::ui::log_action): one per pick
#       taken, none for a pick refused or given up; the line makes the same pick again; a
#       result that is gone at the replay says one sentence and raises nothing
#   V*  the viewer and the session log (a display, with --logdir): the card's session and its
#       replay on a viewer built the same way; a saved result; a log with no such line
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-F-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch results_select_logged_2120]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

# the seam: what the pick writes
rename ::ase::ui::log_action ::ase::ui::log_action_2120
proc ::ase::ui::log_action {line} { lappend ::logged $line ; ::ase::ui::log_action_2120 $line }
set ::logged {}
proc picks {} { return [lsearch -all -inline -glob $::logged {ase::ui::rsel_replay *}] }
# what the dialog chose last, for Ctrl-R: the file's tail, the analysis, the kind of row
proc noted {key} {
    set n [pcall ase::ui::rsel_noted $key]
    if {[llength $n] < 3} { return $n }
    return [list [file tail [lindex $n 0]] [lindex $n 1] [lindex $n 2]]
}
# is the dialog Results > `Select…` of this session up
proc winfo_rsel {key} {
    if {!$::GUI} { return 0 }
    set w {}
    catch {set w [dict get $::ase::ui::wins $key].rsel}
    return [expr {$w ne {} && [winfo exists $w]}]
}

group S {
    set key [ms_session s tbms]
    ms_both $::ms_raw 1.0
    set ::logged {}
    pcall ase::ui::rsel_arm $key $::ms_raw ac lastrun
    set r [pcall ase::ui::rsel_commit $key]
    check "F2120-S1 a pick that is taken (the AC analysis of the last run) writes one line, and the line names the session, the file, the analysis and the kind of row" \
        [list $r [picks]] [list 1 [list [list ase::ui::rsel_replay $key $::ms_raw ac lastrun]]]
    set after_ac [noted $key]
    set ::logged {}
    pcall ase::ui::rsel_arm $key [file join $scratch s nothere.raw] ac path
    set r [pcall ase::ui::rsel_commit $key]
    check "F2120-S2 a pick that is refused (a file that is not there) writes nothing" [list $r [picks]] {0 {}}
    pcall ase::ui::rsel_arm $key {} {} path
    set r [pcall ase::ui::rsel_commit $key]
    check "F2120-S3 Select with nothing picked writes nothing" [list $r [picks]] {0 {}}
    # the other analysis, then the line of the first pick given again
    pcall ase::ui::rsel_arm $key $::ms_raw tran lastrun
    pcall ase::ui::rsel_commit $key
    set after_tran [noted $key]
    set line [list ase::ui::rsel_replay $key $::ms_raw ac lastrun]
    set rc [catch {uplevel #0 $line} res]
    check "F2120-S4 the line given again makes the same pick, with no dialog: what Ctrl-R will read is the AC analysis again" \
        [list $rc $res [noted $key] [expr {$after_tran ne $after_ac}] [winfo_rsel $key]] [list 0 1 $after_ac 1 0]
    # a result that is gone at the replay
    set ::said {}
    rename ::ase::echo ::ase::echo_2120
    proc ::ase::echo {args} { lappend ::said [lindex $args 0] ; return }
    set ::logged {}
    set rc [catch {uplevel #0 [list ase::ui::rsel_replay $key [file join $scratch s nothere.raw] ac path]} res]
    rename ::ase::echo {} ; rename ::ase::echo_2120 ::ase::echo
    check "F2120-S5 a result that is gone when the line is given again: no error, 0, the pick before it stands, nothing is written, and ONE sentence says so" \
        [list $rc $res [noted $key] [picks] [llength $::said] \
              [string match {ase: the replay did not select the result 'nothere.raw' again (No such result file*); it goes on with the result that is in view, and Results > Select picks another.} [lindex $::said 0]]] \
        [list 0 0 $after_ac {} 1 1]
    set ::said {}
    rename ::ase::echo ::ase::echo_2120
    proc ::ase::echo {args} { lappend ::said [lindex $args 0] ; return }
    set rc [catch {uplevel #0 [list ase::ui::rsel_replay no/such/session $::ms_raw ac lastrun]} res]
    rename ::ase::echo {} ; rename ::ase::echo_2120 ::ase::echo
    check "F2120-S6 the line of a session that is not open: no error, 0, nothing is read into the window in front, and the sentence says why" \
        [list $rc $res $::said] [list 0 0 [list "ase: the replay did not select the result '[file tail $::ms_raw]' again (its ASE-L session is not open); it goes on with the result that is in view, and Results > Select picks another."]]
    catch {ase::session_close $key}
    ## THE JOIN OF THE ELEVENTH ROUND (J_VIEW) WITH ISSUES 2146 TO 2148: since
    ## those issues a noise result is read as its spectra and can be picked in
    ## Results > `Select…`; the line of such a pick names `noise`, and given
    ## again it makes the same pick (the display rows of the replay itself are
    ## group T2148-JL of test_noise_other_doors_2148.tcl)
    set key [ms_session sn tbms]
    file copy -force [file join [file dirname [file normalize [info script]]] data noise_stock_ngspice_2146.raw] $::ms_raw
    set ::logged {}
    pcall ase::ui::rsel_arm $key $::ms_raw noise lastrun
    set r [pcall ase::ui::rsel_commit $key]
    set after_nz [noted $key]
    set line [lindex [picks] 0]
    pcall ase::ui::rsel_arm $key {} {} path
    pcall ase::ui::rsel_commit $key
    set ::logged {}
    set rc [catch {uplevel #0 $line} res]
    check "F2120-S7 (the join with issue 2146) a pick of the NOISE analysis of the last run (a results file of stock ngspice with its spectra) writes one line that names `noise`; the line given again makes the same pick with no dialog, and writes its own line once more as every pick does" \
        [list $r $line $after_nz $rc $res [noted $key] [picks] [winfo_rsel $key]] \
        [list 1 [list ase::ui::rsel_replay $key $::ms_raw noise lastrun] [list [file tail $::ms_raw] noise lastrun] 0 1 [list [file tail $::ms_raw] noise lastrun] \
              [list [list ase::ui::rsel_replay $key $::ms_raw noise lastrun]] 0]
    catch {ase::session_close $key}
}

set logf [pcall xschem get actionlog_filename]
if {!$GUI} {
    puts "skip: F2120-V rows need a display (the real viewer, its keys)"
} elseif {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: F2120-V rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    # per strip: its traces, its Log X, the X and the Y window drawn, what it stores, whose kind
    proc strips {key} {
        set o {} ; set i -1
        foreach G [ms_gs $key] {
            incr i
            lappend o [list [lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}] \
                [expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}] [ms_x $key $i] [ms_y $key $i] \
                [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}] [wviewer::dget $G y1 {}] [wviewer::dget $G y2 {}] [wviewer::dget $G xkindby -]]
        }
        return $o
    }
    proc logsize {} { return [file size $::logf] }
    # the live lines the log gained (the `#` lines are reports and comments, some by a timer)
    proc loggained {n} {
        set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
        set o {}
        foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
        return $o
    }
    proc replay_lines {lines} {
        set lf [file join $::scratch replay_2120.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        return $r
    }
    group V {
        # the card's session
        set key [ms_base a tran]
        set n0 [logsize]
        ms_axes $key 0 {x1 2e-9 x2 6e-9}
        ms_b3box $key 1
        ms_axes $key 2 {y1 0.2 y2 0.8}
        ms_select $key ac ; ms_ctrlr $key
        ms_keyu $key ; ms_keyu $key ; ms_keyU $key
        ms_axes $key 1 {x1 1e2 x2 1e4}
        ms_select $key tran ; ms_ctrlr $key
        ms_keyu $key
        update
        set sess [list [strips $key] [ms_cur $key] [pcall wviewer::history_depth $key]]
        set lines [loggained $n0]
        ms_done $key
        set sel [lsearch -all -glob $lines {ase::ui::rsel_replay *}]
        set rel [lsearch -all -glob $lines {wviewer::reload *}]
        check "F2120-V1 the card's session (a typed X, a zoom, Select of the AC analysis, Ctrl-R, u, u, Shift-u, a typed X, Select of the transient, Ctrl-R, u): the log holds a line for each of the two picks, each before the line of its Ctrl-R" \
            [list [llength $sel] [llength $rel] [expr {[llength $sel] == 2 && [llength $rel] == 2 && [lindex $sel 0] < [lindex $rel 0] && [lindex $rel 0] < [lindex $sel 1] && [lindex $sel 1] < [lindex $rel 1]}] \
                  [lmap i $sel {lrange [lindex $lines $i] 3 4}]] {2 2 1 {{ac lastrun} {tran lastrun}}}
        set key [ms_base a tran]
        set r [replay_lines $lines]
        check "F2120-V2 those lines given again (the door of Tools > `Replay action log...`) on a viewer built the same way end on the session's strips, on its data in view and with its undo steps" \
            [list [string match ERR:* $r] [expr {[list [strips $key] [ms_cur $key] [pcall wviewer::history_depth $key]] eq $sess}]] {0 1}
        ms_done $key
        # a log of before this issue holds no line of a pick: it is read as it was
        set key [ms_base a tran]
        set old [lsearch -all -inline -not -glob $lines {ase::ui::rsel_replay *}]
        set r [replay_lines $old]
        check "F2120-V3 a log written before this issue (the same lines without the two picks) still replays to its end: no error, the Ctrl-R lines read what is selected then, as they did" \
            [list [string match ERR:* $r] [ms_cur $key]] {0 tran}
        ms_done $key
        # a saved result
        set key [ms_saved_ac b]
        set n0 [logsize]
        ms_select_saved $key ; ms_ctrlr $key
        update
        set sess [list [strips $key] [ms_cur $key] [pcall wviewer::history_depth $key]]
        set lines [loggained $n0]
        ms_done $key
        set pick [lsearch -inline -glob $lines {ase::ui::rsel_replay *}]
        set key [ms_saved_ac b]
        set r [replay_lines $lines]
        check "F2120-V4 Select of a SAVED result and Ctrl-R: the line says `saved`, and the replay ends on the session's strips and data in view" \
            [list [lrange $pick 3 4] [string match ERR:* $r] [expr {[list [strips $key] [ms_cur $key] [pcall wviewer::history_depth $key]] eq $sess}] [lindex $sess 1]] {{ac saved} 0 1 ac}
        ms_done $key
    }
}
check "F2120-E no error in the background" $::ms_bg {}
rename ::ase::ui::log_action {}
rename ::ase::ui::log_action_2120 ::ase::ui::log_action
ms_end
