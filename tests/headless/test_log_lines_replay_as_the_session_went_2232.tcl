# test_log_lines_replay_as_the_session_went_2232.tcl -- issue 2232 (doc/claude/issues/2232-*.md;
# the card `older-the-session-log-three-doors-whose-lines-do-not-replay-as-the-session-went`,
# answered `build`, and what the readers of issues 2192 and 2231 handed to it).
#
# Lines of the session log that did not replay as the session went:
#   a Quit that saved a sheet at `Yes` in a tab it brought in front wrote a bare `xschem save`
#     (a replay saved the tab in front THERE), and the same line for a save whose write failed;
#   a tab's line that names a window that is not there said nothing at a replay, and the
#     lines after it landed on the tab in front;
#   the block's tab closed without a word (File > Close schematic, Ctrl-w) with the bench
#     edited in another tab: a replay asked `UNSAVED data: want to exit?`;
#   a typed line of several commands whose last is a door stopped at `save file?` left the
#     door's comment alone: the commands before it were in no line;
#   the `Yes` at `save file?` of File > Clear Schematic and of the way up, and of a typed
#     line of several commands that ends in `xschem load`, saved and wrote no line.
#
#   and, found by the second reading: the tab's line took a tab of that name that held
#     another sheet, and the save after it wrote that sheet; a typed line that named its
#     door twice wrote a door that was given up as a live line; `xschem new_schematic
#     switch` with no window name ended xschem.
#
#   R2232-U*  every arm: the tab's line at a replay; the helpers where no Quit and no typed
#             line is under way; U5: the bare sub-words in a second xschem
#   R2232-Q*  the session log (--logdir, a display): the Quit's saves; Q7: the Quit's log
#             given to a second xschem that already holds a tab of that name, another sheet
#   R2232-C*  the block's tab closed without a word
#   R2232-F*  a typed line of several commands, the door stopped; F5 to F7: the door twice
#   R2232-Y*  the save of a `Yes` at more doors and at typed lines of several commands
#   R2232-A*  issue 2192's two doors at the question about the bench above (File > Open and
#             File > Clear Schematic one level down in a block, and the two typed): Cancel
#             leaves the door's comment; Yes and No as they were; each log given again in a
#             fresh xschem on a display and without one; A13, A14: a typed line of two
#             commands; A15: File > Clear Symbol
#   R2232-S*the first of two tabs closed: the line is the command that was given
#   R2232-T1  this file's groups Q and S in a second xschem with the tabs off (R2232_TABS=0
#             in its environment); there row S5 runs
# Every row that names "given again" reads the END of that log given again in a FRESH xschem
# on a fresh copy of the files (the tabs, the tab in front, each sheet, its `*`, the files).
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-R-fix.md, part 2.
source [file join [file dirname [info script]] scratch.tcl]

# The folder this suite was started in. A second xschem of this suite runs with the autosave
# on (the rows read the autosave files beside the cells) and is started where the suite was,
# so the autosave of a sheet never saved, `untitled~.sch`, lands in $PWD of the start: tests/
# under the regression's driver, where it stayed for every later case of the arm (row G1 of
# test_no_untitled_litter looks at that folder). start_litter_clean takes it away again,
# after every second xschem and at the suite's end, and only where it was not there before
# the suite began; row R2232-Z1 holds it.
set ::start_dir2232 [expr {[info exists ::env(PWD)] && [file isdirectory $::env(PWD)] ? $::env(PWD) : [pwd]}]
set ::start_litter2232 [file join $::start_dir2232 untitled~.sch]
set ::start_had2232 [file exists $::start_litter2232]
proc start_litter_clean {} {
    if {!$::start_had2232 && [file exists $::start_litter2232]} { catch {file delete $::start_litter2232} }
}
set suite_name log_lines_2232
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

# R2232_TABS=0 in the environment: this file run with the tabs off (separate windows), its
# groups Q and S only. Row T1 starts a second xschem that way and reads its last line.
set SUITE2232 [info script]
set TABS2232 [expr {![info exists ::env(R2232_TABS)] || $::env(R2232_TABS) ne {0}}]
if {!$TABS2232} {
    rename group group_all2232
    proc group {name script} { if {$name in {Q S}} { uplevel 1 [list group_all2232 $name $script] } }
}
set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface $TABS2232
if {$GUI} { catch {setup_tabbed_interface} ; update }

set T3 [file join $scratch t3.sch]
wfile $T3 [string trimright [rbin $OTH] \n]
file mkdir [file join $scratch ro]
set T4 [file join $scratch ro t4.sch]
wfile $T4 [string trimright [rbin $OTH] \n]
set FILES {tb.sch oth.sch t3.sch blk.sch ro/t4.sch}
foreach f $FILES { set F0($f) [rbin [file join $scratch $f]] }
proc put {file text} { set f [open $file w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f }
# the files as the fixture wrote them, every one writable, nothing beside them
proc files_again {} {
    catch {file attributes [file join $::scratch ro] -permissions 0755}
    foreach f $::FILES {
        set p [file join $::scratch $f]
        catch {file attributes $p -permissions 0644}
        put $p $::F0($f)
    }
    foreach p [beside] { file delete -force [file join $::scratch $p] }
    foreach p [glob -nocomplain -directory [file join $::scratch ro] *~*] { file delete -force $p }
}

# where a session ended: every tab's level, sheet, devices, `*` and wires, the tab in front,
# what stands beside the cells, and each file as it is on the disk (its size and a sum)
set ENDSTATE {
proc endstate2232 {dir files} {
    set here [xschem get current_win_path] ; set r {}
    foreach {w name} [xschem tab_list] {
        if {[catch {xschem new_schematic switch $w}]} continue
        catch {update}
        set nm {} ; set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { lappend nm [xschem getprop instance $i name] }
        lappend r [list $w [xschem get currsch] [file tail [xschem get schname]] [lsort $nm] [xschem get modified] [xschem get wires]]
    }
    catch {xschem new_schematic switch $here} ; catch {update}
    set sums {}
    foreach f $files {
        set p [file join $dir $f]
        if {![file exists $p]} { lappend sums [list $f nofile] ; continue }
        set h [open $p r] ; fconfigure $h -translation binary ; set d [read $h] ; close $h
        lappend sums [list $f [string length $d] [zlib crc32 $d]]
    }
    return [list tabs [xschem get ntabs] front $here sheets $r beside [lsort [glob -nocomplain -directory $dir -tails *~* .tb* .blk*]] files $sums]
}
}
eval $ENDSTATE
proc endstate {} { return [endstate2232 $::scratch $::FILES] }
proc changed {end f} { foreach e [dict get $end files] { if {[lindex $e 0] eq $f} { return [expr {[lrange $e 1 end] ne [list [string length $::F0($f)] [zlib crc32 $::F0($f)]]}] } } ; return ? }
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
set ::l_raised 0
proc L {cmd} { set rc [catch {menu_action_logged $cmd} e] ; upd ; if {$rc} { puts "note: step {$cmd} raised: [string range $e 0 120]" ; incr ::l_raised } }
# an edit as a hand's menu picks write it: one device deleted by its name
proc edit_del {nm} { L {xschem unselect_all} ; L "xschem select instance [idx $nm]" ; L {xschem delete} ; L {xschem unselect_all} }

# the questions, stood in for: `Ask Save` is answered by the cell its text names (::ans: cell
# -> yes | no | {} for Cancel; `*` for every other question) and counted; the box of the
# engine's close is answered by ::boxans; the Load form answers ::formans
set ::ans {} ; set ::asked_cells {}
catch {rename ::ask_save ::ask_save_r2232}
proc ::ask_save {args} {
    set cell * ; regexp {Schematic "([^"]+)"} [lindex $args 0] -> cell
    set cell [file rootname $cell]
    lappend ::asked_cells $cell
    foreach {k v} $::ans { if {$k eq $cell} { return $v } }
    if {[dict exists $::ans *]} { return [dict get $::ans *] }
    return {}
}
set ::boxans ok ; set ::boxn 0
catch {rename ::tk_messageBox ::tk_messageBox_r2232}
proc ::tk_messageBox {args} { incr ::boxn ; return $::boxans }
set ::formans {} ; set ::forms 0
catch {rename ::load_file_dialog ::load_file_dialog_r2232}
proc ::load_file_dialog {args} { incr ::forms ; return $::formans }
proc begin {} {
    files_again ; fresh ; quiet
    set ::ans {} ; set ::asked_cells {} ; set ::boxans ok ; set ::boxn 0 ; set ::formans {} ; set ::forms 0 ; set ::l_raised 0
}
# after a row: every tab but the first closed, nothing unsaved, the files as the fixture's
proc tidy {w0} {
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    tabs_gone $w0
    files_again ; fresh
}

# a FRESH xschem: the bench on its start line, the part of the log given again through the
# replay door, the end written. Every box and form is counted and given up: a replay that
# asks is a replay that does not end as the session did.
# (`pre`: what the fresh xschem does before the replay, for a replay into a session that
# already holds tabs.) child_xschem: a second xschem on the bench with a script of its own;
# what it wrote into @OUT@ comes back, `nofile` where it wrote nothing (it died, or timed out).
proc child_xschem {body bench {nogui 0}} {
    set out [file join $::scratch fresh.out]
    set pr  [file join $::scratch fresh_probe.tcl]
    set rc  [file join $::scratch fresh_rc]
    file delete -force $out
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 1\nset tabbed_interface $::TABS2232\nset netlist_dir {$::netlist_dir}"
    wfile $pr [string map [list @OUT@ $out] $body]
    set more {} ; if {$nogui} { set more --nogui }
    # ::child_cwd: the folder the second xschem is started in. A sheet never saved is named
    # after $PWD of the start, the shell's word for that folder, so both are set for it
    set here [pwd] ; set hadpwd [info exists ::env(PWD)] ; if {$hadpwd} { set pwd0 $::env(PWD) }
    if {[info exists ::child_cwd] && $::child_cwd ne {}} { cd $::child_cwd ; set ::env(PWD) $::child_cwd }
    catch {exec timeout 150 [info nameofexecutable] {*}$more --nolog --rcfile $rc --script $pr $bench >& [file join $::scratch fresh.log]}
    cd $here ; if {$hadpwd} { set ::env(PWD) $pwd0 } else { unset -nocomplain ::env(PWD) }
    start_litter_clean
    set r nofile
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete -force $out $pr $rc [file join $::scratch fresh.log]
    return $r
}
proc fresh_replay {seg bench {nogui 0} {pre {}}} {
    set sg  [file join $::scratch fresh_seg.log]
    put $sg $seg
    set r [child_xschem [string map [list @SEG@ $sg @DIR@ $::scratch @FILES@ $::FILES @END@ $::ENDSTATE @PRE@ $pre] {
@END@
set ::f2said {} ; set ::f2boxes 0
catch {rename ::ciw_echo ::ciw_echo_f2}
proc ::ciw_echo {line {tag {}}} { lappend ::f2said $line ; return }
foreach b {alert_ tk_messageBox ask_save} { catch {rename ::$b ::${b}_f2} }
proc ::alert_ {args} { incr ::f2boxes ; return 1 }
proc ::tk_messageBox {args} { incr ::f2boxes ; return cancel }
proc ::ask_save {args} { incr ::f2boxes ; return {} }
catch {rename ::already_open_question ::already_open_question_f2}
proc ::already_open_question {args} { incr ::f2boxes ; return ok }
catch {rename ::input_line ::input_line_f2}
proc ::input_line {args} { incr ::f2boxes ; return {} }
catch {rename ::load_file_dialog ::load_file_dialog_f2}
proc ::load_file_dialog {args} { incr ::f2boxes ; return {} }
proc f2go {} {
    @PRE@
    set ok {} ; set rc [catch {set ok [replay_action_log_run {@SEG@}]} e]
    catch {update}
    set stops [lsearch -all -inline -glob $::f2said {*STOPPED*}]
    set f [open {@OUT@} w]
    puts $f [list answer $ok raised $rc stopped [llength $stops] boxes $::f2boxes said [string range [lindex $stops 0] 0 700] end [endstate2232 {@DIR@} {@FILES@}]]
    close $f
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    catch {xschem exit closewindow force}
    exit
}
if {[info exists ::has_x] && $::has_x && [llength [info commands winfo]]} { after 300 f2go } else { f2go }
}] $bench $nogui]
    file delete -force $sg
    return $r
}
# the session's log slice given again in a fresh xschem on the files as the fixture wrote
# them: {the replay's answer; raised; `replay STOPPED` lines; boxes and forms; the end is the
# session's}
proc given_again {row seg end0 {nogui 0}} {
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    tabs_gone .drw
    files_again ; fresh
    set fr [fresh_replay $seg $::TB $nogui]
    set got {} ; catch {set got [list [dict get $fr answer] [dict get $fr raised] [dict get $fr stopped] [dict get $fr boxes] [expr {[dict get $fr end] eq $end0}]]}
    # for a row that pins a Limit: the end but for what stands beside the cells, and that list
    set ::ga_but_beside ? ; set ::ga_beside ?
    catch {
        set ::ga_but_beside [expr {[dict remove [dict get $fr end] beside] eq [dict remove $end0 beside]}]
        set ::ga_beside [dict get $fr end beside]
    }
    if {$got ne {1 0 0 0 1}} { puts "note: $row the session's end {$end0} ; the log {[live $seg]} ; given again {$fr}" }
    files_again
    return $got
}

# the session put away (nothing unsaved, one tab, the files as the fixture wrote them) before
# its log is given to a second xschem by fresh_replay
proc settle {} {
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    tabs_gone .drw
    files_again ; fresh
}

# ---- every arm ----
group U {
    set r [child_xschem {
proc u5go {} {
    set f [open {@OUT@} w]
    catch {xschem new_schematic create {} {}} ; catch {update}
    foreach w {switch switch_no_tcl_ctx destroy detach} {
        set rc [catch {xschem new_schematic $w} e]
        puts $f [list $w $rc [string match "xschem new_schematic $w: the name of a tab or window is needed after it*Nothing was changed." $e]] ; flush $f
    }
    foreach w {switch switch_no_tcl_ctx destroy detach} {
        set rc [catch {xschem new_schematic $w {}} e]
        puts $f [list $w-empty $rc [string match "xschem new_schematic $w: the name of a tab or window is needed after it*Nothing was changed." $e]] ; flush $f
    }
    set rc [catch {xschem new_schematic switch {} {}} e]
    puts $f [list switch-empty-file $rc [string match "xschem new_schematic switch: the name of a tab or window is needed after it*" $e]] ; flush $f
    # issue 2314: the short form refuses as the long one does (it answered 1 and said nothing)
    puts $f [list twin [catch {xschem switch {}} e] [string match "xschem switch: the name of a tab or window is needed after it*Nothing was changed." $e]] ; flush $f
    puts $f [list bare [catch {xschem new_schematic} e]] ; flush $f
    puts $f [list control [catch {xschem new_schematic switch .drw} e] [xschem get current_win_path]] ; flush $f
    close $f
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    catch {xschem exit closewindow force}
    exit
}
if {[info exists ::has_x] && $::has_x && [llength [info commands winfo]]} { after 300 u5go } else { u5go }
} $TB [expr {!$GUI}]]
    check "R2232-U5 A SUB-WORD OF `xschem new_schematic` THAT NEEDS A WINDOW'S NAME AND IS GIVEN NONE ANSWERS AN ERROR WITH ONE SENTENCE, AND XSCHEM LIVES: a second xschem with a second tab runs `switch`, `switch_no_tcl_ctx`, `destroy` and `detach` bare, then `switch .drw` (each: the word, raised, the sentence; the control: raised, the tab in front)" \
        [split $r \n] [list {switch 1 1} {switch_no_tcl_ctx 1 1} {destroy 1 1} {detach 1 1} {switch-empty 1 1} {switch_no_tcl_ctx-empty 1 1} {destroy-empty 1 1} {detach-empty 1 1} {switch-empty-file 1 1} {twin 1 1} {bare 0} {control 0 .drw}]

    # U6: a second xschem with NO display, separate windows, the session log on: a second
    # window, the main window's sheet edited, `xschem exit`. No box can come up there, so no
    # discard was answered: the line is the command as it was given, never `force`. (Without
    # a display the close's question finds no box and the close does not happen at all; the
    # second xschem stands in for the box with one that answers OK, as a script does that
    # carries its own, so that the close's line is written.)
    set u6dir [file join $scratch u6log] ; file mkdir $u6dir
    set u6rc [file join $scratch u6_rc] ; set u6pr [file join $scratch u6_probe.tcl]
    wfile $u6rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset tabbed_interface 0\nset netlist_dir {$::netlist_dir}"
    wfile $u6pr [string map [list @OTH@ $OTH] {
proc ::tk_messageBox {args} { return ok }
catch {xschem new_schematic create {} {@OTH@}}
catch {xschem new_schematic switch .drw}
catch {xschem select instance 0 ; xschem delete ; xschem unselect_all}
catch {xschem log_action "# u6 windows [xschem get ntabs] modified [xschem get modified]"}
catch {xschem exit}
catch {xschem log_action "# u6 after"}
foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
exit
}]
    catch {exec timeout 150 [info nameofexecutable] --nogui --logdir $u6dir --rcfile $u6rc --script $u6pr $TB >& [file join $scratch u6.log]}
    set u6 {}
    foreach lf [glob -nocomplain -directory $u6dir *] {
        foreach l [split [rbin $lf] \n] { if {[string match {xschem exit*} $l] || [string match {# u6 *} $l]} { lappend u6 $l } }
    }
    check "R2232-U6 WITH NO DISPLAY `xschem exit` ON AN EDITED MAIN SHEET (separate windows, a second window open) WRITES THE COMMAND AS IT WAS GIVEN, NEVER `xschem exit force`: nothing is asked without a display, so no discard was answered (the lines of a second xschem's session log: its state before the close, the close's line, the mark after it)" \
        $u6 [list {# u6 windows 1 modified 1} {xschem exit} {# u6 after}]

    begin ; set w0 [cur]
    set n0 [xschem get wires]
    set ok [replay_slice "xschem new_schematic switch .x7.drw\nxschem wire 600 -300 700 -300\n"] ; upd
    check "R2232-U1 A TAB'S LINE THAT NAMES A WINDOW THAT IS NOT THERE STOPS THE REPLAY with one sentence, and the line after it is not carried out on the tab in front (the replay's answer; `replay STOPPED` lines; the sentence names the line, says why and what to do; wires drawn; `*`; the tab in front)" \
        [list $ok [said {replay STOPPED}] [said {replay STOPPED.*xschem new_schematic switch \.x7\.drw: no tab or window of that name is open here.*Nothing was changed by this line.*Open the tabs as the session}] [expr {[xschem get wires] - $n0}] [xschem get modified] [cur]] \
        [list 0 1 1 0 0 $w0]
    begin
    set n0 [xschem get wires]
    set ok [replay_slice "xschem new_schematic switch .drw\nxschem wire 600 -300 700 -300\n"] ; upd
    set one [list $ok [said {replay STOPPED}] [expr {[xschem get wires] - $n0}]]
    xschem set_modify 0 ; begin
    xschem new_schematic create {} $OTH ; upd ; set w1 [cur]
    to $w0
    set ok [replay_slice "xschem new_schematic switch $w1\nxschem wire 600 -300 700 -300\n"] ; upd
    set two [list $ok [said {replay STOPPED}] [cur] [file tail [xschem get schname]] [xschem get modified]]
    set rc [catch {xschem new_schematic switch .x7.drw} r]
    set rcp [catch {xschem new_schematic switch previous} rp]
    check "R2232-U2 (guards) A TAB'S LINE WHOSE WINDOW IS THERE replays as it did (the first tab's line in a session of one tab: the replay's answer, stops, the wire drawn; a second tab's line: the answer, stops, that tab in front with its sheet edited); OUTSIDE A REPLAY the command on a window that is not there answers 1 and raises nothing, as ever, and `previous` raises nothing" \
        [list $one $two [list $rc $r] $rcp] \
        [list {1 0 1} [list 1 0 $w1 oth.sch 1] {0 1} 0]
    tidy $w0
    # the two helpers where no Quit is under way and no line was typed: they write nothing
    begin
    catch {xschem log_action -reset}
    set a [quit_save_window] ; set b [door_typed_first {xschem load}]
    check "R2232-U3 OUTSIDE A QUIT AND OUTSIDE A TYPED LINE the two helpers do nothing (quit_save_window answers nothing; door_typed_first answers 0; a line was written for the press)" \
        [list $a $b [xschem log_action -emitted]] [list {} 0 0]
    if {$GUI} {
        puts "skip: R2232-U4 the replay without a display runs on the arm without one (--nogui)"
    } else {
        begin
        set end0 [endstate]
        set fr [fresh_replay "xschem new_schematic switch .x7.drw\nxschem wire 600 -300 700 -300\n" $TB 1]
        set got {} ; catch {set got [list [dict get $fr answer] [dict get $fr stopped] [regexp {no tab or window of that name is open here} [dict get $fr said]] [expr {[dict get $fr end] eq $end0}]]}
        if {$got ne {0 1 1 1}} { puts "note: R2232-U4 {$fr}" }
        check "R2232-U4 IN A FRESH XSCHEM WITHOUT A DISPLAY the replay stops at such a line the same way and the bench is as it was loaded (the replay's answer; `replay STOPPED` lines; the sentence; the end is the bench as loaded)" \
            $got [list 0 1 1 1]
        files_again
    }
}

group Q {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2232-Q1 R2232-Q2 R2232-Q7 R2232-Q3 R2232-Q4 R2232-Q5 R2232-Q6 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # three tabs, an edit in each, the bench's tab in front; Quit: the bench No, the
        # second tab Yes, the third Cancel
        begin ; set w0 [cur] ; set z0 [logsize]
        L [list xschem new_schematic create {} $OTH] ; set w1 [cur] ; edit_del R3
        L [list xschem new_schematic create {} $T3] ; set w2 [cur] ; edit_del R3
        tab_by_hand new_schematic switch $w0 ; upd
        edit_del RD
        set zq [logsize]
        set ::ans {tb no oth yes t3 {}}
        set rc [catch {menu_pick File {Quit Xschem}} r] ; upd
        set seg [logslice $z0] ; set qseg [logslice $zq]
        set end0 [endstate]
        check "R2232-Q1 A QUIT OF THREE TABS (the bench answered No, the second tab Yes, the third Cancel) saves the second tab's sheet alone, and ITS SAVE'S LINE NAMES ITS TAB AND ITS SHEET: the tab's own line, with the file of the sheet it showed, before `xschem save`, and the tab the session ended on after it (steps that raised; raised; asked about; the Quit's live lines; its comment; the tab in front; files changed on the disk: the bench, the second, the third)" \
            [list $::l_raised $rc $::asked_cells [live $qseg] [comments $qseg {# declined: *}] [cur] [changed $end0 tb.sch] [changed $end0 oth.sch] [changed $end0 t3.sch]] \
            [list 0 0 {tb oth t3} [list "xschem new_schematic switch [list $w1 $OTH]" {xschem save} "xschem new_schematic switch [list $w0 $TB]"] {{# declined: quit_xschem}} $w0 0 1 0]
        check "R2232-Q2 THAT LOG GIVEN AGAIN IN A FRESH XSCHEM ends where the session ended: the second tab's file written, the bench's file as it was, the bench's tab in front, nothing asked (the replay's answer; raised; `replay STOPPED` lines; boxes and forms; the end is the session's: tabs, the tab in front, each tab's level, sheet, devices, `*` and wires, the files beside the cells, each file on the disk)" \
            [given_again R2232-Q2 $seg $end0] [list 1 0 0 0 1]
        # the same log given to an xschem that ALREADY HOLDS A TAB of the second tab's name
        # with another sheet (the block's, one device deleted, unsaved) beside the bench
        set fr [fresh_replay $seg $::TB 0 "xschem new_schematic create {} {[file join $scratch blk.sch]} ; catch {update} ; xschem select instance 0 ; xschem delete ; xschem unselect_all ; set ::pre_tab \[xschem get current_win_path\] ; xschem new_schematic switch .drw ; catch {update}"]
        set got {} ; catch {
            set e [dict get $fr end] ; set there {}
            foreach t [dict get $e sheets] { if {[lindex $t 0] eq $w1} { set there [list [lindex $t 2] [lindex $t 4]] } }
            set got [list [dict get $fr answer] [dict get $fr stopped] [dict get $fr boxes] \
                [regexp {replay STOPPED.*xschem new_schematic switch \S+: the tab of that name holds \S*blk\.sch here, and held \S*oth\.sch in the session that wrote the log.*Nothing was changed by this line} [dict get $fr said]] \
                $there [changed $e blk.sch] [changed $e oth.sch] [changed $e tb.sch] [changed $e t3.sch]]
        }
        if {$got ne [list 0 1 0 1 {blk.sch 1} 0 0 0 0]} { puts "note: R2232-Q7 the log {[live $seg]} ; given again {$fr}" }
        check "R2232-Q7 THAT LOG GIVEN TO AN XSCHEM WHOSE TAB OF THAT NAME HOLDS ANOTHER SHEET, EDITED, STOPS AT THE TAB'S LINE AND WRITES NOTHING: the sentence names the tab and both sheets, the other sheet's file is as it was and its `*` is kept, and no file of the log is written (the replay's answer; `replay STOPPED` lines; boxes and forms; the sentence; that tab's sheet and `*`; files changed on the disk: the other sheet's, the second tab's, the bench's, the third's)" \
            $got [list 0 1 0 1 {blk.sch 1} 0 0 0 0]
        files_again

        # a save that FAILED: the second tab's file and its folder cannot be written
        begin ; set w0 [cur] ; set z0 [logsize]
        L [list xschem new_schematic create {} $T4] ; set w1 [cur] ; edit_del R3
        tab_by_hand new_schematic switch $w0 ; upd
        edit_del RD
        file attributes $T4 -permissions 0444 ; file attributes [file join $scratch ro] -permissions 0555
        set zq [logsize]
        set ::ans {tb no t4 yes}
        set rc [catch {menu_pick File {Quit Xschem}} r] ; upd
        file attributes [file join $scratch ro] -permissions 0755 ; file attributes $T4 -permissions 0644
        set seg [logslice $z0] ; set qseg [logslice $zq]
        set end0 [endstate]
        check "R2232-Q3 A QUIT WHOSE Yes MET A FILE THAT CANNOT BE WRITTEN saves nothing, stops, and WRITES NO LIVE LINE OF A SAVE: the save is the comment of a save that failed (raised; asked about; alerts of the save; live `xschem save` lines; the comment of the failed save; the Quit's comment; the tab in front; the file changed on the disk)" \
            [list $rc $::asked_cells [expr {$::boxes > 0}] [lsearch -all -inline -exact [live $qseg] {xschem save}] [comments $qseg {# failed: *}] [comments $qseg {# declined: *}] [cur] [changed $end0 ro/t4.sch]] \
            [list 0 {tb t4} 1 {} {{# failed: xschem save}} {{# declined: quit_xschem}} $w0 0]
        foreach p [glob -nocomplain -directory [file join $scratch ro] *~*] { file delete -force $p }
        set end0 [endstate]
        check "R2232-Q4 THAT LOG GIVEN AGAIN IN A FRESH XSCHEM, where the file can be written, does not write it: the end is the session's (the replay's answer; raised; `replay STOPPED` lines; boxes and forms; the end is the session's)" \
            [given_again R2232-Q4 $seg $end0] [list 1 0 0 0 1]

        # the Yes in the tab Quit was pressed in: the bare line, no tab's line
        begin ; set w0 [cur] ; set z0 [logsize]
        L [list xschem new_schematic create {} $OTH] ; set w1 [cur] ; edit_del R3
        tab_by_hand new_schematic switch $w0 ; upd
        edit_del RD
        set zq [logsize]
        set ::ans {tb yes oth {}}
        set rc [catch {menu_pick File {Quit Xschem}} r] ; upd
        set qseg [logslice $zq] ; set end0 [endstate]
        check "R2232-Q5 (guard) THE Yes IN THE TAB QUIT WAS PRESSED IN writes the bare `xschem save` and no tab's line, as before (raised; asked about; the Quit's live lines; its comment; the bench's file changed; the second tab's)" \
            [list $rc $::asked_cells [live $qseg] [comments $qseg {# declined: *}] [changed $end0 tb.sch] [changed $end0 oth.sch]] \
            [list 0 {tb oth} {{xschem save}} {{# declined: quit_xschem}} 1 0]
        tidy $w0

        # the two writers of the save's line, each on a sheet whose file cannot be written: the
        # key Ctrl-s, and the command (File > Save's own line)
        begin ; set w0 [cur]
        L [list xschem new_schematic create {} $T4] ; set w1 [cur] ; edit_del R3
        file attributes $T4 -permissions 0444 ; file attributes [file join $scratch ro] -permissions 0555
        set z0 [logsize]
        set rck [catch {xschem callback $w1 2 300 300 115 0 0 4} r] ; upd
        set kseg [logslice $z0] ; set z0 [logsize]
        L {xschem save}
        set cseg [logslice $z0]
        file attributes [file join $scratch ro] -permissions 0755 ; file attributes $T4 -permissions 0644
        check "R2232-Q6 A SAVE WHOSE WRITE FAILED IS A COMMENT AT BOTH WRITERS OF THE SAVE'S LINE, the key Ctrl-s and the command `xschem save`: no live line of a save (the key: raised, live lines, the comment; the command: steps that raised, live lines, the comment; `*`; the file changed on the disk; alerts of the two saves)" \
            [list $rck [live $kseg] [comments $kseg {# failed: *}] $::l_raised [live $cseg] [comments $cseg {# failed: *}] [xschem get modified] [expr {[rbin $T4] ne $F0(ro/t4.sch)}] [expr {$::boxes >= 2}]] \
            [list 0 {} {{# failed: xschem save}} 0 {} {{# failed: xschem save}} 1 0 1]
        tidy $w0
    }
}

group C {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2232-C1 R2232-C2 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        foreach {row how name} {
            C1 menu {File > Close schematic}
            C2 key {Ctrl-w}
        } {
            begin ; set w0 [cur] ; set z0 [logsize]
            edit_del RD
            L {xschem unselect_all} ; L "xschem select instance [idx x1]"
            L open_sub_schematic ; upd
            set w1 [cur] ; set lvl [at] ; set n1 [xschem get ntabs]
            set zc [logsize]
            if {$how eq {key}} { set rc [catch {close_schematic_window} r] } else { set rc [catch {menu_pick File {Close schematic}} r] }
            upd
            set seg [logslice $z0] ; set cseg [logslice $zc]
            set end0 [endstate]
            # (issue 2292: the close writes the line of the tab it closes, the place alone below the tab's top
            # level, BEFORE the lines of its way up: given again, those lines are carried out in that tab)
            check "R2232-$row THE BLOCK'S TAB CLOSED BY $name WITH THE BENCH EDITED IN THE OTHER TAB closes without a word, and its lines given again in a fresh xschem ASK NOTHING and end where the session ended: on the bench with its edit, one tab (steps that raised; the block's tab: level and sheet; raised; boxes and questions of the session; tabs closed; the tab's own line stands first, then the line that lets the tab let go, the way up and the destroy line; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
                [list $::l_raised $lvl $rc [list $::boxn [llength $::asked_cells]] [expr {$n1 - [xschem get ntabs]}] [live $cseg] [given_again R2232-$row $seg $end0]] \
                [list 0 {1 blk.sch} 0 {0 0} 1 [list "xschem new_schematic switch $w1" {xschem backup carried_release above} {xschem go_back 0} "xschem new_schematic destroy $w1"] {1 0 0 0 1}]
        }
        tidy .drw
    }
}

group F {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2232-F1 R2232-F2 R2232-F3 R2232-F4 R2232-F5 R2232-F6 R2232-F7 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        foreach {row door} {
            F1 {xschem load}
            F2 {xschem clear schematic}
        } {
            begin ; set z0 [logsize] ; set n0 [xschem get wires]
            set ::ans {* {}}
            set how [ciw_type "xschem wire 600 -300 700 -300 ; $door"]
            set seg [logslice $z0] ; set end0 [endstate]
            check "R2232-$row A TYPED LINE OF TWO COMMANDS WHOSE SECOND, `$door`, IS STOPPED AT `save file?` (Cancel) KEEPS ITS FIRST COMMAND: the wire's line is live, the door alone is the comment, and that log given again draws the wire and leaves the sheet (typed; questions; wires drawn; the sheet; `*`; live lines; comments; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
                [list [string match typed* $how] [llength $::asked_cells] [expr {[xschem get wires] - $n0}] [file tail [xschem get schname]] [xschem get modified] [live $seg] [comments $seg {# declined: *}] [given_again R2232-$row $seg $end0]] \
                [list 1 1 1 tb.sch 1 {{xschem wire 600 -300 700 -300}} [list "# declined: $door"] {1 0 0 0 1}]
        }
        # the same at the way up: one level down, the wire typed and then `xschem go_back`
        begin ; set z0 [logsize]
        L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
        set n0 [xschem get wires]
        set ::ans {blk {}}
        set how [ciw_type {xschem wire 600 -300 700 -300 ; xschem go_back}]
        set seg [logslice $z0] ; set end0 [endstate]
        set sess [list [string match typed* $how] $::l_raised [llength $::asked_cells] [expr {[xschem get wires] - $n0}] [at] [lrange [live $seg] end-0 end] [comments $seg {# declined: *}]]
        check "R2232-F4 THE SAME AT THE WAY UP: `xschem wire ... ; xschem go_back` typed in a block, its question answered Cancel, keeps the wire's line, and that log given again ends in the block with the wire (typed; steps that raised; questions; wires drawn; level and sheet; the last live line; comments; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list {*}$sess [given_again R2232-F4 $seg $end0]] \
            [list 1 0 1 1 {1 blk.sch} {{xschem wire 600 -300 700 -300}} {{# declined: xschem go_back}} {1 0 0 0 1}]
        # the door twice in one typed line: its place cannot be told, so NOTHING of the line is
        # live, and the log given again raises no box (a live line of a door that was given up
        # would raise `save file?` there)
        begin ; set z0 [logsize]
        L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
        edit_del R1
        set zc [logsize]
        set ::ans {blk {}}
        set how [ciw_type {xschem go_back ; xschem go_back}]
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        set sess [list [string match typed* $how] $::l_raised [llength $::asked_cells] [at] [live $cseg] [comments $cseg {# declined: *}]]
        check "R2232-F5 THE DOOR TWICE IN ONE TYPED LINE (`xschem go_back ; xschem go_back` in an edited block, Cancel and Cancel) WRITES NO LIVE LINE: two comments, and that log given again raises no box and ends in the block as the session did (typed; steps that raised; questions; level and sheet; live lines of the press; comments; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list {*}$sess [given_again R2232-F5 $seg $end0]] \
            [list 1 0 2 {1 blk.sch} {} {{# declined: xschem go_back} {# declined: xschem go_back}} {1 0 0 0 1}]
        xschem set_modify 0
        foreach {row line asks decl} {
            F6 {xschem wire 600 -300 700 -300 ; xschem load ; xschem load} 2 {{# declined: xschem load} {# declined: xschem load}}
            F7 {xschem wire 600 -300 700 -300 ; xschem load ; xschem clear schematic ; xschem load} 3 {{# declined: xschem load} {# declined: xschem clear schematic} {# declined: xschem load}}
        } {
            begin ; set z0 [logsize]
            set ::ans {* {}}
            set how [ciw_type $line]
            set seg [logslice $z0] ; set end0 [endstate]
            set ga [given_again R2232-$row $seg $end0]
            check "R2232-$row A TYPED LINE THAT NAMES ITS DOOR MORE THAN ONCE (`$line`, every question Cancel) WRITES NO LIVE LINE OF A DOOR: comments alone, and that log given again raises no box (the wire is then in no line: the Limit) (typed; questions; live lines; comments; given again: the replay's answer, raised, stops, boxes and forms)" \
                [list [string match typed* $how] [llength $::asked_cells] [live $seg] [comments $seg {# declined: *}] [lrange $ga 0 3]] \
                [list 1 $asks {} $decl {1 0 0 0}]
            xschem set_modify 0
        }
        # the door alone, typed and stopped: its comment and nothing else, as before
        begin ; edit_del RD ; set z0 [logsize]
        set ::ans {* {}}
        set how [ciw_type {xschem clear schematic}]
        set seg [logslice $z0]
        check "R2232-F3 (guard) THE DOOR ALONE, TYPED AND STOPPED AT `save file?`, is its comment and nothing else, as before (questions; the sheet; `*`; live lines; comments of a line that did not run)" \
            [list [llength $::asked_cells] [file tail [xschem get schname]] [xschem get modified] [live $seg] [llength [comments $seg {# declined: *clear schematic*}]]] \
            [list 1 tb.sch 1 {} 1]
        xschem set_modify 0
    }
}

group Y {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2232-Y1 R2232-Y2 R2232-Y6 R2232-Y7 R2232-Y8 R2232-Y3 R2232-Y9 R2232-Y4 R2232-Y5 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # a typed line that drew a wire and then `xschem load`, Yes: a file chosen; the form left
        foreach {row chosen name lines} {
            Y1 1 {A FILE CHOSEN at the Load form} 3
            Y2 0 {the Load form left} 2
        } {
            begin ; set z0 [logsize]
            set ::ans {* yes} ; set ::formans [expr {$chosen ? $OTH : {}}]
            set how [ciw_type {xschem wire 600 -300 700 -300 ; xschem load}]
            set seg [logslice $z0] ; set end0 [endstate]
            set want [list {xschem wire 600 -300 700 -300} {xschem save}]
            if {$chosen} { lappend want "xschem load {$OTH}" }
            check "R2232-$row A TYPED LINE THAT DREW A WIRE AND THEN `xschem load`, `save file?` ANSWERED Yes, $name: the log holds the wire's line, the save's line[expr {$chosen ? { and the open's} : {}}], and given again it ends where the session ended, the bench's file written with the wire (typed; questions; forms; the sheet; `*`; the bench's file changed; live lines; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
                [list [string match typed* $how] [llength $::asked_cells] $::forms [file tail [xschem get schname]] [xschem get modified] [changed $end0 tb.sch] [live $seg] [given_again R2232-$row $seg $end0]] \
                [list 1 1 1 [expr {$chosen ? {oth.sch} : {tb.sch}}] 0 1 $want {1 0 0 0 1}]
        }
        # a typed line that drew a wire and then one of three more doors, Yes: the wire's line, the
        # save's line, the door's own command
        foreach {row door name endsheet} [list Y6 {xschem clear schematic} {xschem clear schematic} untitled.sch Y7 "xschem load -inplace {$OTH}" {xschem load -inplace {<file>}} oth.sch Y8 "xschem load {$OTH}" {xschem load {<file>}} oth.sch] {
            begin ; set z0 [logsize]
            set ::ans {* yes}
            set how [ciw_type "xschem wire 600 -300 700 -300 ; $door"]
            set seg [logslice $z0] ; set end0 [endstate]
            check "R2232-$row A TYPED LINE THAT DREW A WIRE AND THEN `$name`, `save file?` ANSWERED Yes: the log holds the wire's line, the save's line and the door's own command, and given again it ends where the session ended, the bench's file written with the wire (typed; questions; the sheet; the bench's file changed; live lines; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
                [list [string match typed* $how] [llength $::asked_cells] [file tail [xschem get schname]] [changed $end0 tb.sch] [live $seg] [given_again R2232-$row $seg $end0]] \
                [list 1 1 $endsheet 1 [list {xschem wire 600 -300 700 -300} {xschem save} $door] {1 0 0 0 1}]
            xschem set_modify 0
        }
        # File > Clear Schematic, Yes
        begin ; set z0 [logsize]
        edit_del RD
        set zc [logsize]
        set ::ans {* yes}
        set rc [catch {menu_pick File {Clear Schematic}} r] ; upd
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        check "R2232-Y3 File > Clear Schematic ON AN EDITED BENCH, `save file?` ANSWERED Yes: the save has its own line before the door's, and that log given again writes the bench's file and clears the sheet, as the session did (steps that raised; raised; questions; the sheet; the bench's file changed; live lines of the press; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list $::l_raised $rc [llength $::asked_cells] [file tail [xschem get schname]] [changed $end0 tb.sch] [live $cseg] [given_again R2232-Y3 $seg $end0]] \
            [list 0 0 1 untitled.sch 1 {{xschem save} {xschem clear schematic}} {1 0 0 0 1}]
        # File > Clear Schematic INSIDE A BLOCK with the bench above edited, Yes and Yes: the
        # door's own line follows the lines of its walk
        begin ; set z0 [logsize]
        edit_del RD
        L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
        set lvl [at]
        edit_del R1
        set zc [logsize]
        set ::ans {* yes}
        set rc [catch {menu_pick File {Clear Schematic}} r] ; upd
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        check "R2232-Y9 File > Clear Schematic INSIDE AN EDITED BLOCK WITH THE BENCH ABOVE EDITED, Yes AND Yes: the block and the bench are written, the sheet is cleared, and THE DOOR'S OWN LINE FOLLOWS THE LINES OF ITS WALK; that log given again ends on the cleared sheet with both files written, as the session did (steps that raised; the block: level and sheet; raised; questions; the sheet; files changed: the block's, the bench's; live lines of the press; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list $::l_raised $lvl $rc [llength $::asked_cells] [file tail [xschem get schname]] [changed $end0 blk.sch] [changed $end0 tb.sch] [live $cseg] [given_again R2232-Y9 $seg $end0]] \
            [list 0 {1 blk.sch} 0 2 untitled.sch 1 1 {{xschem save} {xschem go_back 0} {xschem save} {xschem clear schematic}} {1 0 0 0 1}]
        # the way up by its key, the block edited, Yes
        begin ; set z0 [logsize]
        L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
        set lvl [at]
        edit_del R1
        set zc [logsize]
        set ::ans {* yes}
        set rc [catch {xschem callback .drw 2 300 300 101 0 0 4} r] ; upd
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        check "R2232-Y4 THE WAY UP (Ctrl-e) FROM AN EDITED BLOCK, ITS QUESTION ANSWERED Yes: the save has its own line before the way up's, and that log given again writes the block's file and ends on the bench, nothing asked (steps that raised; the block: level and sheet; raised; questions; where the session ended; the block's file changed; live lines of the press; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list $::l_raised $lvl $rc [llength $::asked_cells] [at] [changed $end0 blk.sch] [live $cseg] [given_again R2232-Y4 $seg $end0]] \
            [list 0 {1 blk.sch} 0 1 {0 tb.sch} 1 {{xschem save} {xschem go_back}} {1 0 0 0 1}]
        xschem set_modify 0
        # `xschem load -inplace {<file>}` typed over the edited bench, Yes
        begin ; set z0 [logsize]
        edit_del RD
        set zc [logsize]
        set ::ans {* yes}
        set how [ciw_type "xschem load -inplace {$OTH}"]
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        check "R2232-Y5 `xschem load -inplace {<file>}` TYPED OVER AN EDITED BENCH, `save file?` ANSWERED Yes: the save has its own line before the typed line, and that log given again writes the bench's file before it loads the other sheet (typed; steps that raised; questions; the sheet; the bench's file changed; live lines of the press; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list [string match typed* $how] $::l_raised [llength $::asked_cells] [file tail [xschem get schname]] [changed $end0 tb.sch] [live $cseg] [given_again R2232-Y5 $seg $end0]] \
            [list 1 0 1 oth.sch 1 [list {xschem save} "xschem load -inplace {$OTH}"] {1 0 0 0 1}]
        xschem set_modify 0
    }
}

# the two doors at the question about the bench above (issue 2192: the user's ruling of
# 2026-12-12, card `two-doors-at-the-bench-above`). One level down in a block that is as it
# was loaded, the bench above edited: File > Open and File > Clear Schematic, and the same two
# typed in the Command window, each answered Cancel, Yes and No at that question. Cancel
# leaves the door's comment and no live line; Yes and No go on as they did (guards). Each log
# is given again in a fresh xschem on a display and in one without.
group A {
    set arows {} ; for {set i 1} {$i <= 15} {incr i} { lappend arows R2232-A$i }
    if {!$GUI || $LOG eq {}} {
        puts "skip: $arows the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        set n 0
        foreach {road door press} [list \
            {File > Open}              {xschem load}            {menu_pick File Open} \
            {File > Clear Schematic}   {xschem clear schematic} {menu_pick File {Clear Schematic}} \
            {`xschem load` typed}      {xschem load}            {ciw_type {xschem load}} \
            {`xschem clear schematic` typed} {xschem clear schematic} {ciw_type {xschem clear schematic}}] {
            set isload [expr {$door eq {xschem load}}]
            foreach answer {cancel yes no} {
                incr n
                begin ; set z0 [logsize]
                edit_del RD
                L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
                set lvl [at]
                set zc [logsize]
                set ::ans [list tb [dict get {cancel {} yes yes no no} $answer]] ; set ::formans $OTH
                set r {} ; set rc [catch $press r] ; upd
                set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
                set sess [list $::l_raised $lvl $rc [expr {$r eq {picked} || [string match typed* $r]}] [llength $::asked_cells] $::forms [at] [changed $end0 tb.sch] [live $cseg] [comments $cseg {# *: *}]]
                set ga1 [given_again R2232-A$n $seg $end0]
                set b1 [list $::ga_but_beside $::ga_beside]
                set ga2 [given_again R2232-A$n-without-a-display $seg $end0 1]
                set b2 [list $::ga_but_beside $::ga_beside]
                if {$answer eq {cancel}} {
                    check "R2232-A$n $road, ONE LEVEL DOWN IN A BLOCK, `Cancel` AT THE QUESTION ABOUT THE EDITED BENCH ABOVE LEAVES THE COMMENT `# declined: $door` AND NO LIVE LINE: nothing was opened, cleared or saved, and that log given again ends in the block as the session did, on a display and without one (steps that raised; the block: level and sheet; raised; the press was made; questions; forms; where the session ended; the bench's file changed; live lines of the press; its comments; given again on a display: the replay's answer, raised, stops, boxes and forms, the end is the session's; the same without a display)" \
                        [list {*}$sess $ga1 $ga2] \
                        [list 0 {1 blk.sch} 0 1 1 0 {1 blk.sch} 0 {} [list "# declined: $door"] {1 0 0 0 1} {1 0 0 0 1}]
                } elseif {$answer eq {yes}} {
                    set own [expr {$isload ? "xschem load {$OTH}" : $door}]
                    check "R2232-A$n (guard) $road, ONE LEVEL DOWN IN A BLOCK, `Yes` AT THE QUESTION ABOUT THE EDITED BENCH ABOVE GOES ON AS IT DID: the bench is saved, the door does its work, the lines are the walk's (the way up, the save) and then the door's own, no comment, and that log given again ends where the session ended with the bench's file written, on a display and without one (steps that raised; the block: level and sheet; raised; the press was made; questions; forms; where the session ended; the bench's file changed; live lines of the press; its comments; given again on a display: the replay's answer, raised, stops, boxes and forms, the end is the session's; the same without a display)" \
                        [list {*}$sess $ga1 $ga2] \
                        [list 0 {1 blk.sch} 0 1 1 $isload [list 0 [expr {$isload ? {oth.sch} : {untitled.sch}}]] 1 [list {xschem go_back 0} {xschem save} $own] {} {1 0 0 0 1} {1 0 0 0 1}]
                } elseif {$isload} {
                    # `No`: the session dropped the bench's edits with their autosave file. The
                    # log holds the way up and the open; given again the open is a script's and
                    # loads over the edited bench, asking nothing: the same sheets and files,
                    # and the bench's autosave file is left beside its cell (a Limit, as it was)
                    check "R2232-A$n (guard, a Limit) $road, ONE LEVEL DOWN IN A BLOCK, `No` AT THE QUESTION ABOUT THE EDITED BENCH ABOVE GOES ON AS IT DID: the bench is not saved, the other sheet is opened, the lines are the way up and the open's own, no comment; that log given again asks nothing and ends on the same sheets and files, BUT LEAVES THE BENCH'S AUTOSAVE FILE, which the session's `No` removed (steps that raised; the block: level and sheet; raised; the press was made; questions; forms; where the session ended; the bench's file changed; live lines of the press; its comments; what stood beside the cells in the session; given again on a display: the replay's answer, raised, stops, boxes and forms, the end is the session's, the end but for what stands beside the cells is, what stands beside them; the same without a display)" \
                        [list {*}$sess [dict get $end0 beside] [list $ga1 {*}$b1] [list $ga2 {*}$b2]] \
                        [list 0 {1 blk.sch} 0 1 1 1 {0 oth.sch} 0 [list {xschem go_back 0} "xschem load {$OTH}"] {} {} {{1 0 0 0 0} 1 tb~.sch} {{1 0 0 0 0} 1 tb~.sch}]
                } else {
                    # `No` at the clear: the log holds the way up and the door's line; given
                    # again that line is a script's clear over the edited bench, which asks
                    # `save file?` there: one box, and at its Cancel the bench stays, edited (a
                    # Limit, as it was: the session's `No` is in no line)
                    check "R2232-A$n (guard, a Limit) $road, ONE LEVEL DOWN IN A BLOCK, `No` AT THE QUESTION ABOUT THE EDITED BENCH ABOVE GOES ON AS IT DID: the bench is not saved, the sheet is cleared, the lines are the way up and the door's own, no comment; that log given again DOES NOT END AS THE SESSION DID: its clear asks `save file?` about the edited bench (one box), and given up there it leaves the bench in the window, edited (steps that raised; the block: level and sheet; raised; the press was made; questions; forms; where the session ended; the bench's file changed; live lines of the press; its comments; given again on a display: the replay's answer, raised, stops, boxes and forms, the end is the session's; the same without a display)" \
                        [list {*}$sess $ga1 $ga2] \
                        [list 0 {1 blk.sch} 0 1 1 0 {0 untitled.sch} 0 [list {xschem go_back 0} $door] {} {1 0 0 1 0} {1 0 0 1 0}]
                }
                xschem set_modify 0
            }
        }
        # a typed line of two commands whose door is given up at that question: one rule, the
        # rule of the sheet's own `save file?` (rows F1, F2): the wire's line stays live, the
        # door is its comment (turned by the closing read: A13 was the line whole and live,
        # A14 one comment of the whole line)
        foreach {row door} {A13 {xschem load} A14 {xschem clear schematic}} {
            begin ; set z0 [logsize]
            edit_del RD
            L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
            set zc [logsize] ; set n0 [xschem get wires]
            set ::ans {tb {}}
            set how [ciw_type "xschem wire 600 -300 700 -300 ; $door"]
            set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
            set got [list [string match typed* $how] $::l_raised [llength $::asked_cells] [expr {[xschem get wires] - $n0}] [at] [live $cseg] [comments $cseg {# *: *}]]
            check "R2232-$row A TYPED LINE OF TWO COMMANDS THAT DREW A WIRE AND THEN MET `$door`, `Cancel` AT THE QUESTION ABOUT THE BENCH ABOVE, KEEPS THE WIRE'S LINE LIVE AND WRITES THE DOOR AS ITS COMMENT, and that log given again draws the wire, asks nothing and ends in the block (typed; steps that raised; questions; wires drawn; where the session ended; live lines of the press; its comments; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
                [list {*}$got [given_again R2232-$row $seg $end0]] [list 1 0 1 1 {1 blk.sch} {{xschem wire 600 -300 700 -300}} [list "# declined: $door"] {1 0 0 0 1}]
            xschem set_modify 0
        }
        # the symbol's entry of the same door (File > Clear Symbol), Cancel
        begin ; set z0 [logsize]
        edit_del RD
        L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
        set zc [logsize]
        set ::ans {tb {}}
        set r {} ; set rc [catch {menu_pick File {Clear Symbol}} r] ; upd
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        set sess [list $::l_raised $rc $r [llength $::asked_cells] [at] [changed $end0 tb.sch] [live $cseg] [comments $cseg {# *: *}]]
        check "R2232-A15 File > Clear Symbol, ONE LEVEL DOWN IN A BLOCK, `Cancel` AT THE QUESTION ABOUT THE EDITED BENCH ABOVE LEAVES THE COMMENT `# declined: xschem clear symbol` AND NO LIVE LINE, and that log given again ends in the block as the session did (steps that raised; raised; the pick; questions; where the session ended; the bench's file changed; live lines of the press; its comments; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list {*}$sess [given_again R2232-A15 $seg $end0]] \
            [list 0 0 picked 1 {1 blk.sch} 0 {} {{# declined: xschem clear symbol}} {1 0 0 0 1}]
        xschem set_modify 0
    }
}

# what the closing read found (verify13_RPc.md), each with its replay in a fresh xschem
group L {
    set lrows {} ; for {set i 1} {$i <= 9} {incr i} { lappend lrows R2232-L$i }
    if {!$GUI || $LOG eq {}} {
        puts "skip: $lrows the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        set busy "xschem new_schematic create {} {[file join $scratch blk.sch]} ; catch {update} ; xschem select instance 0 ; xschem delete ; xschem unselect_all ; xschem new_schematic switch .drw ; catch {update}"
        # L1: the Ctrl-e hop's line (the third writer of a tab's line) carries its sheet
        begin ; set w0 [cur] ; set z0 [logsize]
        catch {uplevel #0 [list source [file join [file dirname $SUITE2232] .. .. utils cadence_nav.tcl]]}
        L [list xschem new_schematic create {} $T3] ; set w1 [cur] ; edit_del R3
        tab_by_hand new_schematic switch $w0 ; upd
        set zh [logsize]
        set rc [catch {cadence::focus_window $w1} e] ; upd
        set hseg [logslice $zh]
        L {xschem save}
        set seg [logslice $z0] ; set end0 [endstate]
        set sess [list $rc [cur] [live $hseg] [changed $end0 t3.sch]]
        settle
        set fr [fresh_replay $seg $::TB 0 $busy]
        set got {} ; catch {
            set e [dict get $fr end] ; set there {}
            foreach t [dict get $e sheets] { if {[lindex $t 0] eq $w1} { set there [list [lindex $t 2] [lindex $t 4]] } }
            set got [list [dict get $fr answer] [dict get $fr stopped] [dict get $fr boxes] \
                [regexp {replay STOPPED.*xschem new_schematic switch \S+: the tab of that name holds \S*blk\.sch here, and held \S*t3\.sch in the session that wrote the log.*Nothing was changed by this line} [dict get $fr said]] \
                $there [changed $e blk.sch] [changed $e t3.sch] [changed $e tb.sch]]
        }
        if {$got ne [list 0 1 0 1 {blk.sch 1} 0 0 0]} { puts "note: R2232-L1 the log {[live $seg]} ; given again {$fr}" }
        check "R2232-L1 THE CTRL-E HOP'S LINE CARRIES ITS SHEET (cadence::focus_window writes through tab_line_log), AND GIVEN TO AN XSCHEM WHOSE TAB OF THAT NAME HOLDS ANOTHER SHEET, EDITED, THE REPLAY STOPS THERE AND THE SAVE AFTER IT WRITES NOTHING (the hop raised; the tab in front; the hop's line; the session's save wrote the tab's file; given again: the replay's answer; `replay STOPPED` lines; boxes and forms; the sentence; that tab's sheet and `*`; files changed on the disk: the other sheet's, the hop's tab's, the bench's)" \
            [list {*}$sess $got] [list 0 $w1 [list "xschem new_schematic switch [list $w1 $T3]"] 1 [list 0 1 0 1 {blk.sch 1} 0 0 0]]
        tidy $w0
        # L2, L3: a tab whose sheet was never saved has no path to prove: its line replays in an
        # xschem started in another folder, and stops where the tab found shows a real sheet
        begin ; set w0 [cur] ; set z0 [logsize]
        L {xschem new_schematic create} ; upd ; set w1 [cur]
        tab_by_hand new_schematic switch $w0 ; upd
        set zh [logsize]
        tab_by_hand new_schematic switch $w1 ; upd
        set hseg [logslice $zh]
        tab_by_hand new_schematic switch $w0 ; upd
        L {xschem wire 600 -300 700 -300}
        set seg [logslice $z0] ; set end0 [endstate]
        set unt [lindex [live $hseg] 0]
        file mkdir [file join $scratch elsewhere]
        set ::child_cwd [file join $scratch elsewhere]
        set ga [given_again R2232-L2 $seg $end0]
        set ::child_cwd {}
        check "R2232-L2 THE LINE OF A TAB WHOSE SHEET WAS NEVER SAVED REPLAYS IN AN XSCHEM STARTED IN ANOTHER FOLDER: the line names the untitled sheet with the session's start folder, the replay compares only that the tab found shows an untitled sheet too, and goes to its end, the wire drawn (the line is a tab's line that ends in an untitled name; that name's folder is not the folder the second xschem is started in; given again from that other folder: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list [regexp {^xschem new_schematic switch \S+ \S*/untitled(-\d+)?\.sch$} $unt] [expr {[file dirname [lindex $unt end]] ne [file join $scratch elsewhere]}] $ga] [list 1 1 {1 0 0 0 1}]
        settle
        set fr [fresh_replay $seg $::TB 0 $busy]
        set got {} ; catch {
            set e [dict get $fr end]
            set got [list [dict get $fr answer] [dict get $fr stopped] [dict get $fr boxes] \
                [regexp {replay STOPPED.*the tab of that name holds \S*blk\.sch here, and held \S*untitled(-\d+)?\.sch in the session that wrote the log.*Nothing was changed by this line} [dict get $fr said]] \
                [changed $e blk.sch] [changed $e tb.sch] [lindex [lindex [dict get $e sheets] 0] 5]]
        }
        if {$got ne [list 0 1 0 1 0 0 3]} { puts "note: R2232-L3 the log {[live $seg]} ; given again {$fr}" }
        check "R2232-L3 THAT LINE GIVEN TO AN XSCHEM WHOSE TAB OF THAT NAME HOLDS A SHEET WITH A FILE, EDITED, STOPS THE REPLAY AND WRITES NOTHING (the replay's answer; `replay STOPPED` lines; boxes and forms; the sentence names both sheets; files changed on the disk: the other sheet's, the bench's; the bench's wires: the wire after the stop is not drawn)" \
            $got [list 0 1 0 1 0 0 3]
        tidy $w0
        # L4: a typed line that ends in a door above a block, Yes and Yes: the door's own line
        # stands AFTER the lines of its walk
        begin ; set z0 [logsize]
        edit_del RD
        L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
        set zc [logsize]
        set ::ans {* yes}
        set how [ciw_type {xschem wire 600 -300 700 -300 ; xschem clear schematic}]
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        check "R2232-L4 A TYPED LINE THAT DREW A WIRE AND THEN `xschem clear schematic`, ONE LEVEL DOWN WITH THE BENCH ABOVE EDITED, Yes AND Yes, WRITES THE DOOR'S OWN LINE AFTER THE LINES OF ITS WALK: the wire, the block's save, the way up, the bench's save, the clear; given again both files are written as the session wrote them and nothing is asked (typed; questions; where the session ended; files changed: the block's, the bench's; live lines of the press; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list [string match typed* $how] [llength $::asked_cells] [at] [changed $end0 blk.sch] [changed $end0 tb.sch] [live $cseg] [given_again R2232-L4 $seg $end0]] \
            [list 1 2 {0 untitled.sch} 1 1 {{xschem wire 600 -300 700 -300} {xschem save} {xschem go_back 0} {xschem save} {xschem clear schematic}} {1 0 0 0 1}]
        xschem set_modify 0
        # L5, L6: commands typed AFTER a door that was answered Yes: each its own line after the
        # door's line, at the two doors whose own line the engine writes for the typed line
        foreach {row door endsheet} [list L5 {xschem clear schematic} untitled.sch L6 "xschem load -inplace {$OTH}" oth.sch] {
            begin ; set z0 [logsize]
            set ::ans {* yes}
            set how [ciw_type "xschem wire 600 -300 700 -300 ; $door ; xschem wire 600 -400 700 -400"]
            set seg [logslice $z0] ; set end0 [endstate]
            check "R2232-$row A COMMAND TYPED AFTER A DOOR THAT WAS ANSWERED Yes IS A LINE OF ITS OWN AFTER THE DOOR'S (`xschem wire ... ; $door ; xschem wire ...`): the first wire, the save, the door, the second wire; given again the bench's file is written with the first wire and the sheet the door brought holds the second, unsaved, as in the session (typed; questions; the sheet; `*`; the bench's file changed; live lines; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
                [list [string match typed* $how] [llength $::asked_cells] [file tail [xschem get schname]] [xschem get modified] [changed $end0 tb.sch] [live $seg] [given_again R2232-$row $seg $end0]] \
                [list 1 1 $endsheet 1 1 [list {xschem wire 600 -300 700 -300} {xschem save} $door {xschem wire 600 -400 700 -400}] {1 0 0 0 1}]
            xschem set_modify 0
        }
        # L7: the same line at the door that writes its own line itself (the open through its
        # form): the second wire is in no line (a Limit); the files are the session's
        begin ; set z0 [logsize]
        set ::ans {* yes} ; set ::formans $OTH
        set how [ciw_type {xschem wire 600 -300 700 -300 ; xschem load ; xschem wire 600 -400 700 -400}]
        set seg [logslice $z0] ; set end0 [endstate]
        set sess [list [string match typed* $how] [llength $::asked_cells] $::forms [file tail [xschem get schname]] [xschem get modified] [changed $end0 tb.sch] [live $seg]]
        set ga [given_again R2232-L7 $seg $end0]
        check "R2232-L7 (a Limit) THE SAME LINE AT `xschem load` THROUGH ITS FORM: the first wire, the save and the open's own line are written, THE WIRE TYPED AFTER THE DOOR IS IN NO LINE; given again nothing is asked and every file is as the session left it, and the sheet the open brought is without that wire (typed; questions; forms; the sheet; `*`; the bench's file changed; live lines; given again: the replay's answer, raised, stops, boxes and forms; the end but for that sheet's `*` and wires is not compared)" \
            [list {*}$sess [lrange $ga 0 3]] [list 1 1 1 oth.sch 1 1 [list {xschem wire 600 -300 700 -300} {xschem save} "xschem load {$OTH}"] {1 0 0 0}]
        xschem set_modify 0
        # L8: a door given up at its FORM earlier in a typed line is never a live line
        begin ; set z0 [logsize] ; set n0 [xschem get wires]
        set ::ans {* {}} ; set ::formans {}
        set how [ciw_type {xschem load ; xschem wire 600 -300 700 -300 ; xschem clear schematic}]
        set seg [logslice $z0]
        set sess [list [string match typed* $how] [llength $::asked_cells] $::forms [expr {[xschem get wires] - $n0}] [live $seg] [comments $seg {# declined: *}]]
        settle
        set fr [fresh_replay $seg $::TB]
        set got {} ; catch {set got [list [dict get $fr answer] [dict get $fr raised] [dict get $fr stopped] [dict get $fr boxes]]}
        check "R2232-L8 A DOOR GIVEN UP AT ITS LOAD FORM EARLIER IN A TYPED LINE IS NOT WRITTEN LIVE (`xschem load ; xschem wire ... ; xschem clear schematic` on a clean bench, the Load form left, then `Cancel` at the clear's `save file?`): two comments and no live line, nothing of the line being live from the first door given up onward; given again no form and no box (typed; questions; forms; wires drawn in the session; live lines; comments; given again: the replay's answer, raised, stops, boxes and forms)" \
            [list {*}$sess $got] [list 1 1 1 1 {} {{# declined: xschem load} {# declined: xschem clear schematic}} {1 0 0 0}]
        files_again ; fresh
        # L9: the key of the same door (Ctrl-n in the default key table), one level down,
        # Cancel at the question about the bench above
        begin ; set z0 [logsize]
        edit_del RD
        L {xschem unselect_all} ; L "xschem select instance [idx x1]" ; L {xschem descend} ; L {xschem unselect_all}
        set zc [logsize]
        set ::ans {tb {}}
        set rc [catch {xschem callback .drw 2 300 300 110 0 0 4} r] ; upd
        set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
        check "R2232-L9 THE KEY Ctrl-n (the default keys), ONE LEVEL DOWN IN A BLOCK, `Cancel` AT THE QUESTION ABOUT THE EDITED BENCH ABOVE, LEAVES THE COMMENT `# declined: xschem clear schematic` AND NO LIVE LINE, and that log given again ends in the block as the session did (raised; questions; where the session ended; live lines of the press; its comments; given again: the replay's answer, raised, stops, boxes and forms, the end is the session's)" \
            [list $rc [llength $::asked_cells] [at] [live $cseg] [comments $cseg {# *: *}] [given_again R2232-L9 $seg $end0]] \
            [list 0 1 {1 blk.sch} {} {{# declined: xschem clear schematic}} {1 0 0 0 1}]
        xschem set_modify 0
    }
}

# the close of the main window's own sheet with another tab open: the line is the command
# that was given, not the name of the place that went
group S {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2232-S1 R2232-S2 R2232-S3 R2232-S4 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # With the tabs off (row T1's second xschem) the window's own line, with its sheet, stands
        # before the close's line, and row S5 runs: the close picked in the main window while
        # the log has the other window in front.
        # THE LIMIT the rows S1 and S3 pin: the session's answer removed the autosave file of
        # the edits it dropped; `xschem exit force` given again closes the tab and leaves the
        # autosave file the replay's own edit wrote (the next open of that cell offers it)
        foreach {row edited how name line} {
            S1 1 menu {EDITED, File > Close schematic answered OK} {xschem exit force}
            S2 0 menu {with nothing unsaved, File > Close schematic} {xschem exit}
            S3 1 key  {EDITED, Ctrl-w answered No} {xschem exit force}
            S4 0 key  {with nothing unsaved, Ctrl-w} {xschem exit}
            S5 0 menu {with nothing unsaved, File > Close schematic of the main window while the log has the other window in front (separate windows: a click into a window writes no line)} {xschem exit}
        } {
            if {$row eq {S5} && $TABS2232} { continue }
            begin ; set w0 [cur] ; set z0 [logsize]
            L [list xschem new_schematic create {} $OTH] ; set w1 [cur]
            if {$row eq {S5}} { to $w0 } else { tab_by_hand new_schematic switch $w0 ; upd }
            if {$edited} { edit_del RD }
            set n1 [xschem get ntabs] ; set zc [logsize]
            set ::ans {tb no} ; set ::boxans ok
            if {$how eq {key}} { set rc [catch {close_schematic_window} r] } else { set rc [catch {menu_pick File {Close schematic}} r] }
            upd
            set seg [logslice $z0] ; set cseg [logslice $zc] ; set end0 [endstate]
            set sess [list $::l_raised $rc $::boxn [llength $::asked_cells] [expr {$n1 - [xschem get ntabs]}] [file tail [xschem get schname]]]
            set ga [given_again R2232-$row $seg $end0]
            # (issue 2292: the close writes the line of the tab it closes before its own line, with tabs too)
            check "R2232-$row THE FIRST OF TWO TABS, $name: the tab is closed, the other sheet is in the main window, and the line is the command that was given (`$line`), behind the line of the tab that is closed, not the name of the place that went; that log given again closes the bench's tab and ends on the other sheet, as the session did[expr {$edited ? {, but for the autosave file of the dropped edits, which stays beside the cell (the Limit)} : {}}] (steps that raised; raised; boxes; questions; tabs closed; the sheet in front; live lines of the press; lines that name a place; given again: the replay's answer, raised, stops, boxes and forms; the end is the session's but for what stands beside the cells; what the session left beside them; what the replay left)" \
                [list {*}$sess [live $cseg] [llength [lsearch -all -glob [live $cseg] {xschem new_schematic destroy *}]] [lrange $ga 0 3] $::ga_but_beside [dict get $end0 beside] $::ga_beside] \
                [list 0 0 [expr {$edited && $how eq {menu}}] [expr {$edited && $how eq {key}}] 1 oth.sch [list "xschem new_schematic switch [list $w0 $TB]" $line] 0 {1 0 0 0} 1 {} [expr {$edited ? {tb~.sch} : {}}]]
        }
        tidy .drw
    }
}

# the tabs off: this file again in a second xschem, separate windows, its groups Q and S
group T {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2232-T1 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        set td [file join $scratch tabsoff_log] ; set to [file join $scratch tabsoff.out]
        file mkdir $td
        set ::env(R2232_TABS) 0
        catch {exec timeout 500 [info nameofexecutable] --pipe -q --logdir $td --script $SUITE2232 >& $to}
        unset ::env(R2232_TABS)
        set t {} ; catch {set t [rbin $to]}
        set res {} ; regexp -line {^RESULT: .*$} $t res
        set fails [regexp -all -inline -line {^FAIL: R2232-\S+} $t]
        if {![regexp {^RESULT: ALL PASS \(\d+ checks\)$} $res] || [llength $fails]} { puts "note: R2232-T1 {$res} {$fails} [string range $t end-900 end]" }
        check "R2232-T1 WITH THE TABS OFF (separate windows) THE QUIT'S ROWS AND THE CLOSE'S ROWS HOLD: this file's groups Q and S run in a second xschem started with the tabs off, its own session log on (its last line says all pass; rows that failed there)" \
            [list [regexp {^RESULT: ALL PASS \(\d+ checks\)$} $res] $fails] [list 1 {}]
        foreach f [glob -nocomplain -directory $td *] { file delete -force $f }
        file delete -force $td $to
    }
}

files_again
file delete -force [file join $scratch ro] $T3 $OTH
catch {rename ::tk_messageBox {} ; rename ::tk_messageBox_r2232 ::tk_messageBox}
catch {rename ::ask_save {} ; rename ::ask_save_r2232 ::ask_save}
catch {rename ::load_file_dialog {} ; rename ::load_file_dialog_r2232 ::load_file_dialog}
if {$GUI && !$tabs0} { set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update }
start_litter_clean
check "R2232-Z1 THE FOLDER THIS SUITE WAS STARTED IN holds no autosave file of a sheet never saved that was not there before the suite (`untitled~.sch` in $::start_dir2232)" \
    [expr {$::start_had2232 || ![file exists $::start_litter2232]}] 1
finish
