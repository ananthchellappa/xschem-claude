# test_close_schematic_ok_writes_discard_line_2231.tcl -- issue 2231 (doc/claude/issues/2231-*.md;
# the card `file-close-schematic-answered-ok-on-the-one-tab-still-writes-a-live-xschem-exit-
# into-the-session-log`, answered `build`).
#
# Before: File > Close schematic on the one tab, the sheet holding unsaved changes, asks its
# box (`<cell>: UNSAVED data: want to exit?`). Answered OK the sheet is cleared and its
# autosave file removed, and the session log held the live `xschem exit`. A replay of that
# line asked the box again on a display, and without a display it kept the autosave file of
# the edit the session had dropped (issue 2173: an `xschem exit` that asked nothing keeps
# it). Now that OK writes a line of its own, `xschem exit force`: the discard was answered
# (close_schematic_entry, src/xschem.tcl). Cancel writes `# declined: xschem exit` and a sheet
# with nothing unsaved writes `xschem exit`, both as before; the bare `xschem exit` is not
# changed.
#
#   R2231-U*  every arm: the entry on a sheet with nothing unsaved; without a display the
#             entry asks nothing, keeps the autosave file and does NOT write the new line
#   R2231-S*  the session log (a session started with --logdir, a display): the line; what
#             it does when it is given back; the road replayed in a FRESH xschem, on a
#             display and without one; the lines that are as they were
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-R-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name close_ok_line_2231
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

# where a session ended: every tab's level, sheet, devices and `*`, the tab in front, and
# what stands beside the cells (the autosave files)
set ENDSTATE {
proc endstate2231 {dir} {
    set here [xschem get current_win_path] ; set r {}
    foreach {w name} [xschem tab_list] {
        if {[catch {xschem new_schematic switch $w}]} continue
        catch {update}
        set nm {} ; set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { lappend nm [xschem getprop instance $i name] }
        lappend r [list $w [xschem get currsch] [file tail [xschem get schname]] [lsort $nm] [xschem get modified] [xschem get wires]]
    }
    catch {xschem new_schematic switch $here} ; catch {update}
    return [list tabs [xschem get ntabs] front $here sheets $r beside [lsort [glob -nocomplain -directory $dir -tails *~* .tb* .blk*]]]
}
}
eval $ENDSTATE
proc live {seg} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string index $l 0] ne {#} && [string trim $l] ne {}} { lappend o $l } }
    return $o
}
proc comments {seg pat} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string match $pat $l]} { lappend o $l } }
    return $o
}
proc L {cmd} { set rc [catch {menu_action_logged $cmd} e] ; upd ; if {$rc} { puts "note: step {$cmd} raised: [string range $e 0 120]" ; incr ::l_raised } }

# the box of the close (`UNSAVED data: want to exit?`), stood in for: counted, answered by ::boxans
set ::boxans ok ; set ::boxn 0
catch {rename ::tk_messageBox ::tk_messageBox_r2231}
proc ::tk_messageBox {args} { incr ::boxn ; return $::boxans }
proc press {ans script} {
    set ::boxans $ans ; set ::boxn 0
    set rc [catch {uplevel #0 $script} r]
    upd
    if {$rc} { puts "note: press {$script} raised: [string range $r 0 160]" }
    return $rc
}
# what the entry hands to the session log, read where no log is open (the arm without a
# display): every `xschem log_action <line>` is noted and passed on
set ::handed {}
proc handed_on {} {
    set ::handed {}
    rename ::xschem ::xschem_r2231
    proc ::xschem {args} {
        if {[lindex $args 0] eq {log_action} && [llength $args] == 2 && [string index [lindex $args 1] 0] ne {-}} { lappend ::handed [lindex $args 1] }
        return [uplevel 1 [list ::xschem_r2231 {*}$args]]
    }
}
proc handed_off {} { rename ::xschem {} ; rename ::xschem_r2231 ::xschem }

# ---- every arm ----
group U {
    fresh ; quiet
    catch {xschem log_action -reset}
    handed_on
    set rc [catch {close_schematic_entry} r] ; upd
    handed_off
    check "R2231-U1 THE ENTRY ON THE ONE TAB WITH NOTHING UNSAVED asks nothing, clears the sheet and hands the log the line it always had (raised; boxes; the sheet; `*`; the lines handed to the log)" \
        [list $rc $::boxn [file tail [xschem get schname]] [xschem get modified] $::handed] \
        [list 0 0 untitled.sch 0 {{xschem exit}}]
    if {$GUI} {
        puts "skip: R2231-U2 the entry without a display runs on the arm without one (--nogui)"
    } else {
        fresh ; del RD ; quiet ; set b0 [file exists $TBB]
        catch {xschem log_action -reset}
        handed_on
        set rc [catch {close_schematic_entry} r] ; upd
        handed_off
        check "R2231-U2 WITHOUT A DISPLAY THE ENTRY ON AN EDITED BENCH asks nothing (nothing can be asked), the sheet is cleared, THE AUTOSAVE FILE STAYS (issue 2173), and the line handed to the log is the bare `xschem exit`, not the line of a discard that was answered (raised; the sheet; the autosave file before; after; the lines handed to the log)" \
            [list $rc [file tail [xschem get schname]] $b0 [file exists $TBB] $::handed] \
            [list 0 untitled.sch 1 1 {{xschem exit}}]
    }
}

# a FRESH xschem: the bench on its start line, the part of the log replayed, the end written.
# Every box is counted and answered Cancel: a replay that asks is a replay that does not end
# as the session did.
proc fresh_replay {seg bench {nogui 0}} {
    set out [file join $::scratch fresh.out]
    set pr  [file join $::scratch fresh_probe.tcl]
    set rc  [file join $::scratch fresh_rc]
    set sg  [file join $::scratch fresh_seg.log]
    file delete -force $out
    set f [open $sg w] ; fconfigure $f -translation binary ; puts -nonewline $f $seg ; close $f
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 1\nset tabbed_interface 1\nset netlist_dir {$::netlist_dir}"
    wfile $pr [string map [list @OUT@ $out @SEG@ $sg @DIR@ $::scratch @END@ $::ENDSTATE] {
@END@
set ::f2said {} ; set ::f2boxes 0
catch {rename ::ciw_echo ::ciw_echo_f2}
proc ::ciw_echo {line {tag {}}} { lappend ::f2said $line ; return }
foreach b {alert_ tk_messageBox ask_save} { catch {rename ::$b ::${b}_f2} }
proc ::alert_ {args} { incr ::f2boxes ; return 1 }
proc ::tk_messageBox {args} { incr ::f2boxes ; return cancel }
proc ::ask_save {args} { incr ::f2boxes ; return {} }
# the other boxes a replayed line can ask (`Already open`, the form `Input number`): counted
catch {rename ::already_open_question ::already_open_question_f2}
proc ::already_open_question {args} { incr ::f2boxes ; return ok }
catch {rename ::input_line ::input_line_f2}
proc ::input_line {args} { incr ::f2boxes ; return {} }
proc f2go {} {
    set ok {} ; set rc [catch {set ok [replay_action_log_run {@SEG@}]} e]
    catch {update}
    set f [open {@OUT@} w]
    puts $f [list answer $ok raised $rc stopped [llength [lsearch -all -glob $::f2said {*STOPPED*}]] boxes $::f2boxes end [endstate2231 {@DIR@}]]
    close $f
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    catch {xschem exit closewindow force}
    exit
}
if {[info exists ::has_x] && $::has_x && [llength [info commands winfo]]} { after 300 f2go } else { f2go }
}]
    set more {} ; if {$nogui} { set more --nogui }
    catch {exec timeout 150 [info nameofexecutable] {*}$more --nolog --rcfile $rc --script $pr $bench >& [file join $::scratch fresh.log]}
    set r nofile
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete -force $out $pr $rc $sg [file join $::scratch fresh.log]
    return $r
}

group S {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2231-S1 R2231-S2 R2231-S3 R2231-S4 R2231-S5 R2231-S6 R2231-S7 R2231-S8 R2231-S9 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # File > Close schematic on the one tab, the bench edited, the box answered OK
        fresh ; del RD ; quiet ; set b0 [file exists $TBB] ; set z0 [logsize]
        set rc [press ok {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        check "R2231-S1 File > Close schematic ANSWERED OK ON THE ONE TAB (the bench holds unsaved changes): the sheet is cleared, its autosave file removed, and the log holds the line of a discard that was answered, `xschem exit force`, and no bare `xschem exit` (raised; the box asked; the sheet; `*`; the autosave file before; after; live lines; comments of a door that was stopped)" \
            [list $rc $::boxn [file tail [xschem get schname]] [xschem get modified] $b0 [file exists $TBB] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 1 untitled.sch 0 1 0 {{xschem exit force}} {}]
        # that line given back on the bench EDITED AGAIN BEFORE THE REPLAY BEGAN: the edit is work
        # the replay did not make, and the replay door does not carry the line out (issue 2229,
        # replay_quit_line_force): no box, one sentence, the replay stops, all is kept. The line
        # given again where the replay itself made the edit ends as the session did: rows S4, S5.
        fresh ; del RD ; quiet ; set b0 [file exists $TBB]
        set ::boxans cancel ; set ::boxn 0
        set ok [replay_slice "xschem exit force\n"] ; upd
        check "R2231-S2 THAT LINE GIVEN BACK (Tools > Replay action log) ON THE BENCH EDITED AGAIN BEFORE THE REPLAY BEGAN is not carried out: the replay door stops at it, asks no box, and the sheet, its `*` and its autosave file are kept (the replay's answer; boxes; the sheet; `*`; the autosave file before; after)" \
            [list $ok $::boxn [file tail [xschem get schname]] [xschem get modified] $b0 [file exists $TBB]] \
            [list 0 0 tb.sch 1 1 1]

        # the road, replayed in a FRESH xschem: on a display, and without one
        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        L {xschem unselect_all} ; L "xschem select instance [idx RD]" ; L {xschem delete} ; L {xschem unselect_all}
        set mid [list [has RD] [xschem get modified] [file exists $TBB]]
        set rc [press ok {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        set end0 [endstate2231 $scratch]
        check "R2231-S3 THE ROAD (a device deleted on the bench; File > Close schematic answered OK) ends on an empty sheet with no autosave file beside the bench (steps that raised; before the close: the device is there, `*`, the autosave file; the close raised; the box asked; the end: tabs beside the first, the sheet, its `*`, files beside)" \
            [list $::l_raised $mid $rc $::boxn [dict get $end0 tabs] [lindex [dict get $end0 sheets] 0 2] [lindex [dict get $end0 sheets] 0 4] [dict get $end0 beside]] \
            [list 0 {0 1 1} 0 1 0 untitled.sch 0 {}]
        set fr [fresh_replay $seg $TB]
        set got {} ; catch {set got [list [dict get $fr answer] [dict get $fr raised] [dict get $fr stopped] [dict get $fr boxes] [expr {[dict get $fr end] eq $end0}]]}
        if {[lindex $got end] ne {1}} { puts "note: R2231-S4 session end {$end0} fresh replay {$fr}" }
        check "R2231-S4 THAT LOG REPLAYED IN A FRESH XSCHEM ON A DISPLAY ends where the session ended and asks nothing (the replay's answer; raised; `replay STOPPED` lines; boxes; the end is the session's: tabs, the tab in front, each tab's level, sheet, devices, `*` and wires, the files beside the cells)" \
            $got [list 1 0 0 0 1]
        foreach p [beside] { file delete -force [file join $scratch $p] }
        set fr [fresh_replay $seg $TB 1]
        set got {} ; catch {set got [list [dict get $fr answer] [dict get $fr raised] [dict get $fr stopped] [dict get $fr boxes] [lindex [dict get $fr end sheets] 0 2] [lindex [dict get $fr end sheets] 0 4] [dict get $fr end beside]]}
        if {$got ne [list 1 0 0 0 untitled.sch 0 {}]} { puts "note: R2231-S5 fresh replay without a display {$fr}" }
        check "R2231-S5 THE SAME LOG REPLAYED IN A FRESH XSCHEM WITHOUT A DISPLAY ends on the empty sheet and KEEPS NO AUTOSAVE FILE of the edit the session dropped (the replay's answer; raised; `replay STOPPED` lines; boxes; the sheet; `*`; the files beside the cells)" \
            $got [list 1 0 0 0 untitled.sch 0 {}]
        foreach p [beside] { file delete -force [file join $scratch $p] }

        # the lines that are as they were
        fresh ; del RD ; quiet ; set z0 [logsize]
        set rc [press cancel {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        set kept [list [file tail [xschem get schname]] [xschem get modified] [file exists $TBB]]
        xschem set_modify 0
        fresh ; quiet ; set z0 [logsize]
        set rc2 [press cancel {menu_pick File {Close schematic}}]
        set seg2 [logslice $z0]
        check "R2231-S6 (guards) ANSWERED Cancel the entry writes the comment of a door that was stopped and keeps the sheet, its `*` and its autosave file, as before; ON A SHEET WITH NOTHING UNSAVED it asks nothing and writes the bare `xschem exit`, as before (Cancel: raised, live lines, the comment, {the sheet; `*`; the autosave file}; nothing unsaved: raised, boxes, live lines, comments)" \
            [list $rc [live $seg] [comments $seg {# declined: *}] $kept $rc2 $::boxn [live $seg2] [comments $seg2 {# declined: *}]] \
            [list 0 {} {{# declined: xschem exit}} {tb.sch 1 1} 0 0 {{xschem exit}} {}]
        # the first of two tabs, edited, answered OK: the tab is closed. Since issue 2232 the
        # line is the command that was given with its answer (`xschem exit force`): the row
        # pinned the engine's `xschem new_schematic destroy <the other tab's place>`, which
        # closed nothing when the log was given again (rows R2232-S1 to S3 of
        # test_log_lines_replay_as_the_session_went_2232.tcl read the end of that log)
        fresh ; set w0 [cur] ; quiet
        xschem new_schematic create {} $OTH ; upd ; set w1 [cur]
        to $w0 ; del RD ; set n1 [xschem get ntabs] ; set z0 [logsize]
        set rc [press ok {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        set got [list $rc $::boxn [expr {$n1 - [xschem get ntabs]}] [file tail [xschem get schname]] [live $seg] [comments $seg {# declined: *}]]
        foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
        tabs_gone [cur]
        # (issue 2292: the close writes the line of the tab it closes before its own line)
        check "R2231-S9 THE FIRST OF TWO TABS, EDITED, answered OK: the tab is closed and the other sheet is in front; the log holds the line of the tab that is closed and the line of a discard that was answered here too, and no line that names the place that went (raised; the box asked; tabs closed; the sheet in front; live lines; comments)" \
            $got [list 0 1 1 oth.sch [list "xschem new_schematic switch [list $w0 $TB]" {xschem exit force}] {}]
        # one level down, the bench above edited: the box names the bench; the line is as it was
        fresh ; del RD ; quiet ; down x1 ; upd ; set lvl [at] ; set z0 [logsize]
        set rc [press ok {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        check "R2231-S7 (the issue's Limit) ONE LEVEL DOWN, THE BENCH ABOVE EDITED, answered OK: the box is asked, the sheet is cleared, the bench's autosave file is removed, and the line is the bare `xschem exit` as it was (level and sheet before; raised; the box asked; the sheet; the files beside the cells; live lines)" \
            [list $lvl $rc $::boxn [file tail [xschem get schname]] [beside] [live $seg]] \
            [list {1 blk.sch} 0 1 untitled.sch {} {{xschem exit}}]
        # why the new line is not written there: `xschem exit force` clears the sheet and leaves
        # the bench's autosave file, which the session's OK removed (the issue's Limits)
        fresh ; del RD ; quiet ; down x1 ; upd
        set ::boxans cancel ; set ::boxn 0
        catch {xschem exit force} ; upd
        check "R2231-S8 (why the Limit) ONE LEVEL DOWN, THE BENCH ABOVE EDITED, `xschem exit force` given as a line asks nothing, clears the sheet and LEAVES the bench's autosave file, which the session's OK removed: it is not the line of that OK (boxes; the sheet; files beside the cells)" \
            [list $::boxn [file tail [xschem get schname]] [beside]] [list 0 untitled.sch tb~.sch]
        xschem set_modify 0
    }
}

catch {rename ::tk_messageBox {} ; rename ::tk_messageBox_r2231 ::tk_messageBox}
if {$GUI && !$tabs0} { set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update }
finish
