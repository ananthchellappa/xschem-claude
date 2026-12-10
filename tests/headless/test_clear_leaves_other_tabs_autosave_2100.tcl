# test_clear_leaves_other_tabs_autosave_2100.tcl -- issue 2100 (doc/claude/issues/2100-*.md; the
# card `sheet-cleared-in-a-doors-tab-removes-the-autosave-file-the-first-tab-relies-on`,
# answered `keep-file`).
#
# A clear removes the autosave file this window wrote last (drop_owned_backup(), src/save.c).
# It removed it also while another tab relied on it: the first tab, down in a block with the
# bench's edits in that file, then came up to the bench as saved, its edits gone, with
# nothing said. The file now stays while another window or tab relies on it
# (backup_claimed_elsewhere()); with no other tab on the sheet it goes with the clear, as
# before (issue 1980).
#
#   B2100-K*  the card's road, for `xschem clear` typed (No at `save file?`), `xschem clear
#             force` and File > Clear Schematic (No): the file stays, the first tab comes up
#             to the bench with its edits, and goes on
#   B2100-N*  the neighbours and what must stay: no other tab (the file goes); the first tab
#             still on the bench; Yes at `save file?`; `u` in the cleared tab
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name clear_leaves_other_tab_2100
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
proc wbin {p t} { set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $t ; close $f }
proc cellhas {nm} { return [regexp "name=$nm\\M" [rbin $::TB]] }
proc untitled {} { return [string match untitled* [file tail [xschem get schname]]] }
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2100 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
set ::asked {} ; set ::answer {}
if {[llength [info commands ::ask_save]]} { rename ::ask_save ::ask_save_2100 }
proc ::ask_save {args} {
    lappend ::asked [expr {[llength $args] ? [lindex $args 0] : {save file?}}]
    set a [lindex $::answer 0] ; set ::answer [lrange $::answer 1 end]
    return $a
}
if {[llength [info commands ::already_open_question]]} { rename ::already_open_question ::already_open_question_2100 }
proc ::already_open_question {args} { return ok }
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2100
        proc $b {args} { incr ::boxes ; return ok }
    }
}
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
# a line a person types in the Command window, in a session a person drives (issue 1930's mark)
proc typed {script} {
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set m [typed_mark_on]
    set rc [catch {uplevel #0 $script} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return [expr {$rc ? "RAISED:$r" : $r}]
}
# every tab but $w0 is closed with nothing asked; the bench is as the fixture saved it
proc tabs_gone {w0} {
    foreach {w name} [xschem tab_list] {
        if {$w eq $w0} continue
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
        catch {xschem new_schematic destroy $w {}} ; upd
    }
    catch {xschem new_schematic switch $w0} ; upd
    xschem set_modify 0
    wbin $::TB $::TB0
}
# THE CARD'S STATE: RD deleted in the first tab; the block opened in a second tab by File >
# Open selected schematic in new window; R1 deleted in the first tab, which then goes down
# into the block; the second tab goes up to the bench. Leaves the second tab in front on the
# bench. Answers {first tab, second tab, {a second tab, the first tab's level and sheet, the
# second tab's level and sheet, RD, R1 there, `*`}}.
proc card_state {} {
    fresh
    del RD
    set w0 [cur]
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd
    set w1 [cur]
    to $w0
    del R1
    down x1
    set at0 [at]
    to $w1
    xschem go_back ; upd
    return [list $w0 $w1 [list [expr {$w1 ne $w0}] $at0 [at] [has RD] [has R1] [xschem get modified]]]
}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

group K {
    foreach {row how answers name} {
        K1 {typed {xschem clear}}                    {no no}  {`xschem clear` typed in the Command window, No at `save file?`}
        K2 {typed {xschem clear force}}              {}       {`xschem clear force` typed in the Command window (nothing is asked)}
        K3 {menu_action_logged {xschem clear schematic}} {no no} {File > Clear Schematic (the menu's own command), No at `save file?`}
    } {
        lassign [card_state] w0 w1 st
        set f0 [rbin $TBB]
        set ::answer $answers ; set ::asked {} ; set ::said {} ; set ::boxes 0
        set rc [catch {uplevel #0 $how} e] ; upd
        set here [list [expr {[cur] eq $w1}] [untitled] [xschem get instances] [xschem get modified]]
        set file [expr {[file exists $TBB] && [rbin $TBB] eq $f0}]
        # `u` in the cleared tab: every clear empties the undo list (issue 2031)
        catch {xschem undo} ; upd
        set undo [list [untitled] [xschem get instances]]
        # the first tab's next action: the way up
        to $w0
        set ::said {}
        xschem go_back ; upd
        check "B2100-$row TWO TABS ON ONE BENCH (the first tab went down with its two edits in the autosave file, the second tab went up to the bench), THE SHEET CLEARED IN THE SECOND TAB BY $name: the second tab shows an empty untitled sheet, the autosave file stays, byte for byte, and the first tab comes up to the bench WITH its edits and its `*` ({a second tab, the first tab in the block, the second on the bench, RD, R1 there, `*`} before; raised; questions; {the second tab in front, untitled, devices, `*`} after; the file as it was; {untitled, devices} after `u` there; the first tab: level and sheet, RD, R1, `*`; the saved cell untouched)" \
            [list $st $rc [llength $::asked] $here $file $undo [list [at] [has RD] [has R1] [xschem get modified]] \
                  [expr {[rbin $TB] eq $TB0}]] \
            [list {1 {1 blk.sch} {0 tb.sch} 0 0 1} 0 [expr {[llength $answers] ? 1 : 0}] {1 1 0 0} 1 {1 0} {{0 tb.sch} 0 0 1} 1]
        # ...and the first tab goes on: one more edit, the way down and back up
        del V1
        set d [down x1]
        xschem go_back ; upd
        check "B2100-${row}b ...AND THE FIRST TAB GOES ON: its next edit is in the file with the two before, and its way down and back up keeps all three (went down; level and sheet; RD, R1, V1 on the sheet; `*`; {RD, R1, V1} lines in the file)" \
            [list $d [at] [list [has RD] [has R1] [has V1]] [xschem get modified] \
                  [list [infile {name=RD\M}] [infile {name=R1\M}] [infile {name=V1\M}]]] \
            [list 1 {0 tb.sch} {0 0 0} 1 {0 0 0}]
        tabs_gone $w0
    }
}

group N {
    # no other tab on the bench: the file goes with the clear, as before (issue 1980)
    foreach {row how answers} {N1 {typed {xschem clear}} {no no} N1f {typed {xschem clear force}} {}} {
        fresh
        del RD
        set had [file exists $TBB]
        set ::answer $answers ; set ::asked {}
        catch {uplevel #0 $how} ; upd
        check "B2100-$row WITH NO OTHER TAB ON THE SHEET THE CLEAR REMOVES THE AUTOSAVE FILE, AS BEFORE (the file before; untitled, empty; files beside the cell)" \
            [list $had [untitled] [xschem get instances] [beside]] [list 1 1 0 {}]
    }
    # the first tab still ON the bench with its edit, the second tab took the sheet as a door
    # gives it (the first tab's edits, from the file) and is cleared
    fresh
    del RD
    set w0 [cur]
    xschem new_schematic create noconfirm $TB ; upd
    set w1 [cur]
    xschem load_backup $TB ; upd
    set took [list [expr {$w1 ne $w0}] [has RD] [xschem get modified]]
    set ::answer {} ; set ::asked {}
    typed {xschem clear force} ; upd
    set file [list [file exists $TBB] [infile {name=RD\M}]]
    to $w0
    set d [down x1]
    xschem go_back ; upd
    check "B2100-N2 THE FIRST TAB STILL ON THE BENCH WITH ITS EDIT, A SECOND TAB THAT TOOK THE SHEET FROM THE AUTOSAVE FILE IS CLEARED: the file stays for the first tab, whose way down and back up keeps the edit ({a second tab, RD there, `*`} before; {the file there, RD lines in it}; went down; level and sheet; RD; `*`)" \
        [list $took $file $d [at] [has RD] [xschem get modified]] [list {1 0 1} {1 0} 1 {0 tb.sch} 0 1]
    tabs_gone $w0

    # Yes at `save file?` of the typed clear in the second tab: that is a save (it removes the
    # file, as every save does); the first tab comes up to the cell as that tab saved it
    lassign [card_state] w0 w1 st
    set ::answer {yes yes} ; set ::asked {}
    typed {xschem clear} ; upd
    set cell [list [cellhas RD] [cellhas R1]]
    to $w0
    xschem go_back ; upd
    check "B2100-N3 THE SAME ROAD, YES AT `save file?`: the second tab saved the bench with both edits before it was cleared (a save removes the autosave file, as before); the first tab comes up to that cell, nothing lost (questions; RD, R1 in the cell; files beside the cell; the first tab: level and sheet, RD, R1)" \
        [list [llength $::asked] $cell [beside] [list [at] [has RD] [has R1]]] [list 1 {0 0} {} {{0 tb.sch} 0 0}]
    tabs_gone $w0
    if {$GUI} { check "B2100-N9 NOTHING RAISED IN THE BACKGROUND" $::BG {} } \
    else { puts "skip: B2100-N9 a background error is raised only where Tk's event loop runs (a display)" }
}

# THE LINE OF EDITS (issue 2040): the file stays at a clear only while the tab that is cleared
# is of the same line of edits as the tab that relies on it (it took its sheet from that
# file). A tab that opened the bench again from its own file has written ITS sheet into the
# autosave file: that file goes with its clear, as before, and as at its close.
proc sheet3 {} { return [list [at] [has RD] [has R1] [has V1] [xschem get modified]] }
proc file3 {} { if {![file exists $::TBB]} { return nofile } ; return [list [infile {name=RD\M}] [infile {name=R1\M}] [infile {name=V1\M}]] }
proc again {} { xschem new_schematic create noconfirm $::TB ; upd ; return [cur] }
group T {
    # a third tab that TOOK the sheet from the file and made no edit is cleared, then the second
    lassign [card_state] w0 w1 st
    set w2 [again]
    xschem load_backup $TB ; upd
    set t3 [sheet3]
    set f0 [rbin $TBB]
    typed {xschem clear force} ; upd
    set a [expr {[file exists $TBB] && [rbin $TBB] eq $f0}]
    to $w1
    typed {xschem clear force} ; upd
    set b [expr {[file exists $TBB] && [rbin $TBB] eq $f0}]
    to $w0
    xschem go_back ; upd
    check "B2100-T3b THREE TABS, THE THIRD TOOK THE SHEET FROM THE AUTOSAVE FILE (no edit of its own) AND IS CLEARED, THEN THE SECOND: the file stays, byte for byte, and the first tab comes up with its two edits (a third tab; its sheet when it took it; the file as it was after each clear; the first tab: level and sheet, RD, R1, V1, `*`)" \
        [list [expr {$w2 ne $w1 && $w2 ne $w0}] $t3 $a $b [sheet3]] [list 1 {{0 tb.sch} 0 0 1 1} 1 1 {{0 tb.sch} 0 0 1 1}]
    tabs_gone $w0

    # a third tab that opened the bench AGAIN FROM ITS OWN FILE edits and is cleared
    lassign [card_state] w0 w1 st
    set w2 [again]
    set t3 [sheet3]
    del V1 ; upd
    set a [file3]
    typed {xschem clear force} ; upd
    set b [beside]
    to $w0
    set ::said {}
    xschem go_back ; upd
    set up [sheet3]
    to $w1
    check "B2100-T3c THREE TABS, THE THIRD OPENED THE BENCH AGAIN FROM ITS OWN FILE, EDITED AND IS CLEARED: the autosave file held that tab's own sheet and goes with the clear, as before the change; the first tab does not come up to the sheet that was thrown away (the third tab's sheet when it opened; {RD, R1, V1} lines in the file after its edit; files beside the cell after the clear; the first tab: level and sheet, RD, R1, V1, `*`; the second tab still shows the two edits)" \
        [list $t3 $a $b $up [sheet3]] [list {{0 tb.sch} 1 1 1 0} {1 1 0} {} {{0 tb.sch} 1 1 1 0} {{0 tb.sch} 0 0 1 1}]
    tabs_gone $w0

    # the same, and then the second tab is cleared too
    lassign [card_state] w0 w1 st
    set w2 [again]
    del V1 ; upd
    typed {xschem clear force} ; upd
    set a [beside]
    to $w1
    typed {xschem clear force} ; upd
    set b [beside]
    to $w0
    xschem go_back ; upd
    check "B2100-T3n ...AND THEN THE SECOND TAB CLEARED TOO: no autosave file is left, and the first tab comes up to the cell as saved, not to a sheet that was thrown away (files beside the cell after each clear; the first tab: level and sheet, RD, R1, V1, `*`)" \
        [list $a $b [sheet3]] [list {} {} {{0 tb.sch} 1 1 1 0}]
    tabs_gone $w0

    # two tabs, each opened the bench from its own file, each with an edit; the second is cleared
    fresh
    del RD
    set w0 [cur]
    set w1 [again]
    set t2 [sheet3]
    del V1 ; upd
    set a [file3]
    set ::answer {no no} ; set ::asked {}
    typed {xschem clear} ; upd
    set b [beside]
    to $w0
    set t1 [sheet3]
    set d [down x1]
    xschem go_back ; upd
    check "B2100-T2o TWO TABS THAT EACH OPENED THE BENCH FROM ITS OWN FILE, EACH WITH AN EDIT, THE SECOND CLEARED (No): its own sheet is not left in an autosave file; the first tab keeps its edit, and its way down and back up writes its own sheet (the second tab's sheet when it opened; {RD, R1, V1} lines in the file after its edit; files beside the cell after the clear; the first tab; went down; the first tab after; the file then)" \
        [list $t2 $a $b $t1 $d [sheet3] [file3]] [list {{0 tb.sch} 1 1 1 0} {1 1 0} {} {{0 tb.sch} 0 1 1 1} 1 {{0 tb.sch} 0 1 1 1} {0 1 1}]
    tabs_gone $w0

    # one line of edits, the cleared tab held an edit of its own (issue 2040, Open 3, side a)
    lassign [card_state] w0 w1 st
    del V1 ; upd
    typed {xschem clear force} ; upd
    set a [file3]
    to $w0
    set ::said {} ; set ::way_up_shared_msg {}
    xschem go_back ; upd
    # the sentence is the way up's own (::way_up_shared_msg); the Command window is told it
    # where there is one (a display)
    set told [string match {*comes back with the edits that another tab or window of this xschem has made*} $::way_up_shared_msg]
    set n [llength [lsearch -all -glob $::said {*comes back with the edits that another tab or window of this xschem has made*}]]
    check "B2100-T1e ONE LINE OF EDITS, THE TAB THAT IS CLEARED HELD AN EDIT OF ITS OWN: the file stays with all three edits, and the first tab comes up with its two and the one that was thrown away, and is told so, as at that tab's close ({RD, R1, V1} lines in the file after the clear; the first tab: level and sheet, RD, R1, V1, `*`; the way up's sentence about another tab's edits; in the Command window once, with a display)" \
        [list $a [sheet3] $told [expr {$::GUI ? $n : 1}]] \
        [list {0 0 0} {{0 tb.sch} 0 0 0 1} 1 1]
    tabs_gone $w0

    # the tab the sheet was taken FROM is cleared while the tab that took it is below with an edit of its own
    fresh
    del RD
    set w0 [cur]
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd
    set w1 [cur]
    xschem go_back ; upd
    del R1 ; upd
    set d [down x1]
    to $w0
    typed {xschem clear force} ; upd
    set a [file3]
    to $w1
    xschem go_back ; upd
    check "B2100-T1o ONE LINE OF EDITS, THE FIRST TAB (still on the bench) IS CLEARED WHILE THE SECOND IS DOWN IN THE BLOCK WITH AN EDIT OF ITS OWN ON THE BENCH: the file stays, and the second tab comes up with both edits (went down; {RD, R1, V1} lines in the file after the clear; the second tab: level and sheet, RD, R1, V1, `*`)" \
        [list $d $a [sheet3]] [list 1 {0 0 1} {{0 tb.sch} 0 0 1 1}]
    tabs_gone $w0

    # A NETLIST DOES NOT MAKE THE TAB ONE OF ANOTHER LINE. The door's tab took a BLOCK's sheet (the
    # bench, here under a parent sheet); a netlist is run in that tab (its walk reads the sheets
    # below the one it shows, each from its own file) and in the first tab; then the door's tab is
    # cleared: the file stays, as in row T3b
    set PAR [file join $scratch par.sch]
    wfile [file join $scratch tb.sym] [string trimright [rbin [file join $scratch blk.sym]] "\n"]
    wfile $PAR "$head\nC {colib/tb.sym} 0 0 0 0 {name=x0}"
    fresh
    xschem clear force ; xschem load $PAR ; xschem unselect_all
    set w0 [cur]
    set d0 [down x0]
    del RD
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd
    set w1 [cur]
    to $w0
    del R1
    set d1 [down x1]
    set at0 [at]
    to $w1
    xschem go_back ; upd
    set took [sheet3]
    set f0 [rbin $TBB]
    set n1 [catch {xschem netlist} e1] ; upd
    set after1 [sheet3]
    to $w0
    set n0 [catch {xschem netlist} e0] ; upd
    to $w1
    set a [expr {[file exists $TBB] && [rbin $TBB] eq $f0}]
    typed {xschem clear force} ; upd
    set b [expr {[file exists $TBB] && [rbin $TBB] eq $f0}]
    to $w0
    xschem go_back ; upd
    check "B2100-T4n THE DOOR'S TAB TOOK A BLOCK'S SHEET, A NETLIST IS RUN IN IT AND IN THE FIRST TAB, THEN IT IS CLEARED: the netlists leave the autosave file as it was, the clear leaves it too, and the first tab comes up to the block with its two edits (the two ways down and where the first tab then is; the door's tab after its way up: level and sheet, RD, R1, V1, `*`; the same after its netlist; the netlists raised nothing; the file byte for byte after the netlists, after the clear; the first tab after its way up)" \
        [list [list $d0 $d1 $at0] $took $after1 [list $n1 $n0] $a $b [sheet3]] \
        [list {1 1 {2 blk.sch}} {{1 tb.sch} 0 0 1 1} {{1 tb.sch} 0 0 1 1} {0 0} 1 1 {{1 tb.sch} 0 0 1 1}]
    tabs_gone $w0
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
