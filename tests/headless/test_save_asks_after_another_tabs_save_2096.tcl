# test_save_asks_after_another_tabs_save_2096.tcl -- issue 2096 (doc/claude/issues/2096-*.md;
# the cards `two-tabs-on-one-bench-the-tab-that-only-looked-writes-its-older-bench-over-what-
# the-other-tab-saved` and `two-tabs-that-both-edited-the-bench-the-later-yes-writes-over-the-
# other-tabs-saved-edit`, both answered `ask`).
#
# Before: two tabs of one xschem on one bench each hold a sheet of their own, and a save wrote
# the sheet of the tab that saved over what the other tab had saved meanwhile. The only box
# that could come (`Has been changed since opening.` / `Save anyway?`) rests on the file's
# time in whole seconds as the tab knew it: it did not come after a way up that took the time
# anew (a block's tab that went up to the bench, down, and was closed with Yes), nor when both
# saves fell in one second. Now the save asks first, with the box `Ask Save` and two buttons
# (save_saved_elsewhere_ask, src/xschem.tcl; save_schematic(), save_tell_other_tabs(),
# src/save.c), at any pace; the older box comes only for a change no tab of this xschem made,
# and alone.
#
#   A2096-R*  the roads of the first card: the tab that only carried the bench
#   A2096-C*  the second card: both tabs edited the bench
#   A2096-D*  every door whose Yes saves: No writes nothing, leaves the `*`, stops the door
#   A2096-Y*  Yes writes this tab's sheet; the next save asks nothing
#   A2096-Q*  one bench in two tabs, an edit in each: Quit, Yes at every box, ends
#   A2096-U*  a No leaves the undo list as it was
#   A2096-O*  the saves a while apart: the same question (one question per save)
#   A2096-X*  a change no tab of this xschem made: the older box, alone; its No stops
#             File > Clear Schematic and File > Open too
#   A2096-M*  what the tab was told travels: the way down and up, a netlist, a reload, the
#             other tab's later sheet, two spellings of one file, a Save as after No, a
#             third tab opened from the tab that was told (on its bench, and below it)
#   A2096-S*  a script and a session with no display are asked nothing; `xschem save` answers 1
#   A2096-B*  the box itself (display): its buttons and keys (Return is No here, and here
#             alone), Escape, the corner, where it stands, dragged short; Escape in the
#             older box; B4x and B5q (the join of the eleventh round, items A, C and X): this
#             box and the box of a two-tab Quit on a 1366x768 screen, dragged short
#   A2096-L*  the session log after a No and after a Yes, replayed (--logdir); a door that a
#             No, Escape or Cancel stopped leaves a comment and no live line, and its log
#             replayed in a fresh xschem ends where the session ended
#
# "As a hand": the question is asked of a menu, a key, a button or a typed command, not of a
# file read as a script nor of a session started with --pipe; the rows drive the doors inside
# `hand` (typed_mark_on, and the --pipe mark off for the call). "In one second": the older box
# compares the file's time in whole seconds; the rows give the file the time it had before the
# other tab's save (same_second), which is what two saves within one second leave, at any
# pace of the machine.
# Seen red on the code before: doc/claude/left_1915_batch/receipts/R11-A-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name save_asks_2096
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set BLK [file join $scratch blk.sch]
set BLK0 [rbin $BLK]
# a third level for this suite: the block holds a sub-block (tb > blk > sub)
file copy -force [file join $scratch blk.sym] [file join $scratch sub.sym]
wfile [file join $scratch sub.sch] [string trimright $BLK0 \n]
set BLK1 "[string trimright $BLK0 \n]\nC {colib/sub.sym} 300 0 0 0 {name=x2}\n"
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
proc tabs {} { return [expr {[llength [xschem tab_list]] / 2}] }   ;# how many tabs there are
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
# an entry of the File menu, as the menu runs it
proc fmenu {label} { set m [xschem get top_path].menubar.file ; $m invoke [$m index $label] }

# THE STAND-INS. Every question of `Ask Save` is noted by its kind and answered with the next
# of ::answers; with none left the box is closed by its corner ({}).
#   unsaved  a door's `has unsaved changes` / `save file?`
#   old      `Has been changed since opening.` / `Save anyway?`
#   new      this issue's question (the file is named)
set ::asked {} ; set ::answers {} ; set ::texts {}
proc kind {ask} {
    if {[string match {*Has been changed since opening*} $ask]} { return old }
    if {[string match {Another tab or window of this xschem has saved '*' since this tab read it.*} $ask]} { return new }
    return unsaved
}
rename ::ask_save ::ask_save_2096
proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::asked [kind $ask] ; lappend ::texts $ask
    if {![llength $::answers]} { return {} }
    set a [lindex $::answers 0] ; set ::answers [lrange $::answers 1 end]
    return $a
}
set ::boxes {}
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2096
        proc $b {args} { lappend ::boxes [string range [lindex $args 0] 0 60] ; return ok }
    }
}
set ::ciw {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_2096 }
proc ciw_echo {args} { lappend ::ciw [lindex $args 0] ; return }
# the Load form of File > Open: counted, and given up
set ::loadform 0
if {[info commands load_file_dialog] ne {}} { rename load_file_dialog load_file_dialog_2096 }
proc load_file_dialog {args} { incr ::loadform ; return {} }
set ::EXITS 0
rename ::exit ::exit_2096
proc ::exit {args} { incr ::EXITS ; return }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }

# as a hand does it: no file is being read, and the session is not a --pipe one
proc hand {body} {
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set m [typed_mark_on]
    set c [catch {uplevel 1 $body} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    if {$c} { return "RAISED: [string range $r 0 200]" }
    return $r
}
# a door pressed by hand with the answers given: what was asked, in order
proc press {answers script} {
    set ::asked {} ; set ::texts {} ; set ::answers $answers ; set ::ciw {} ; set ::EXITS 0
    set r [hand [list uplevel #0 $script]] ; upd
    set ::answers {}
    if {[string match RAISED:* $r]} { return $r }
    return $::asked
}
proc tabs_gone {} {
    foreach {w name} [xschem tab_list] {
        if {$w eq {.drw}} continue
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
        catch {xschem new_schematic destroy $w {}} ; upd
    }
    catch {xschem new_schematic switch .drw} ; upd
}
# one tab on the bench as the fixture saved it; the files are 100 s old ("opened a while ago")
proc reset {} {
    tabs_gone
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0 ; xschem clear force
    foreach p [glob -nocomplain -directory $::scratch -tails tb_other*] { file delete -force [file join $::scratch $p] }
    wfile $::TB [string trimright $::TB0 \n] ; wfile $::BLK [string trimright $::BLK1 \n]
    foreach f [list $::TB $::BLK] { file mtime $f [expr {[clock seconds] - 100}] }
    fresh
    set ::T0 [file mtime $::TB]
}
# the file's time, in whole seconds, as before the other tab's save: both saves in one second
proc same_second {{f {}} {t {}}} {
    if {$f eq {}} { set f $::TB ; set t $::T0 }
    file mtime $f $t
}
# tab 1 with RD deleted (unsaved) and the block's tab the door opens; leaves it in front
proc door {} {
    reset ; del RD
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd
    set ::w1 [cur]
    return [expr {$::w1 ne {.drw}}]
}
# the bench in two tabs, each with a sheet of its own: tab 2 has deleted R1 (unsaved), tab 1
# has deleted RD and SAVED. `one` puts both saves in one second. Leaves tab 2 in front.
proc pair {{one 1} {file {}}} {
    reset
    if {$file eq {}} { set file $::TB }
    xschem new_schematic create {} $file ; upd
    set ::w1 [cur]
    del R1 ; upd
    to .drw ; del RD ; set r [xschem save] ; upd
    set ::T1S [file mtime $::TB]   ;# the file's time as tab 1 knows it after its save
    if {$one} { same_second }
    to $::w1
    return [list [expr {$::w1 ne {.drw}}] $r [saved_has $::TB RD] [saved_has $::TB R1]]
}
set PAIR {1 1 0 1}
# what tab 2 of `pair` is after a door that stopped: still there, in front, on the bench with
# its own sheet (R1 gone, RD there) and its mark; the cell as tab 1 saved it
proc stands {} {
    return [list [tabs] [expr {[cur] eq $::w1}] [at] [has R1] [has RD] [xschem get modified] \
                 [saved_has $::TB RD] [saved_has $::TB R1]]
}
set STANDS {2 1 {0 tb.sch} 0 1 1 0 1}
set OVERNOTE {Saved over what another tab or window of this xschem had saved in 'tb.sch'. A tab or window that still shows that sheet holds it in its window alone: closing it, or a Quit, may not ask about it. File > Save as there keeps it under another name.}
# issue 2197: the note names the tab or window the question was asked of by its number (`tab [4]`);
# which number it is, is row S2197-Q1 of test_save_note_names_the_tab_2197.tcl
set NOTSAVED {^Not saved: another tab or window of this xschem has saved 'tb\.sch' since (tab|window) \[([0-9]+)\] read it\. The file is as it was saved there, and \1 \[\2\] keeps its sheet\. To keep both, go to that \1 and save its sheet under another name \(File > Save as\)\.$}
# was the Command window told that sentence by the last door? (with the action log on it is told the logged line too)
proc told {} { return [expr {[lsearch -regexp $::ciw $::NOTSAVED] >= 0}] }

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

if {!$GUI} {
    puts "skip: A2096-R A2096-C A2096-D A2096-Y A2096-O A2096-M A2096-B the question is asked only with a display (a session with no display is asked nothing: A2096-S)"
} else {

# ── R: THE FIRST CARD, THE TAB THAT ONLY CARRIED THE BENCH ──────────────────────────
group R {
    # road one: the block's tab went up to the bench and stays there; tab 1 edits and saves
    set d [door] ; xschem go_back 0 ; upd
    to .drw ; del R1 ; xschem save ; upd ; same_second ; to $w1
    set here [list [at] [has R1] [xschem get modified]]
    set a [press {yes no} {close_schematic_window}]
    check "A2096-R1 ROAD ONE, BOTH IN ONE SECOND: the block's tab went up to the bench (it shows R1, marked); tab 1 deleted R1 and saved; Ctrl-w in the second tab, Yes: the save ASKS (this issue's question, after the door's own); No: nothing is written (the cell is as tab 1 saved it, R1 gone), the tab stays on the bench with its sheet and its mark, and the Command window says why" \
        [list $d $here $a [tabs] [at] [has R1] [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD] [told]] \
        [list 1 {{0 tb.sch} 1 1} {unsaved new} 2 {0 tb.sch} 1 1 0 0 1]
    check "A2096-R1w the question names the file and says in one sentence that another tab saved it since this tab read it" \
        [lindex [split [lindex $::texts end] \n] 0] \
        {Another tab or window of this xschem has saved 'tb.sch' since this tab read it.}
    set a [press {yes yes} {close_schematic_window}]
    check "A2096-R1y the same close answered Yes at both: this tab's sheet is written (R1 is back in the cell: the user said so), the tab is closed" \
        [list $a [tabs] [saved_has $::TB R1] [saved_has $::TB RD]] {{unsaved new} 1 1 0}

    # road two: the same, and the block's tab goes DOWN again before its close. Since issue 2097
    # the way down of a tab that only carried the bench makes no autosave file once the other
    # tab's save removed it: the close has nothing to ask about (the rows of that road are in
    # test_way_down_of_a_tab_that_only_carried_2097.tcl)
    set d [door] ; xschem go_back 0 ; upd
    to .drw ; del R1 ; xschem save ; upd ; to $w1
    set dn [down x1] ; upd
    set a [press {yes no} {close_schematic_window}]
    check "A2096-R2 ROAD TWO: the block's tab went up, tab 1 deleted R1 and saved, the block's tab went down again (issue 2097: its way down writes no autosave file); its Ctrl-w asks NOTHING and closes the tab; the cell is as tab 1 saved it" \
        [list $d $dn $a [tabs] [at] [has R1] [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD]] \
        [list 1 1 {} 1 {0 tb.sch} 0 0 0 0]
    # ...and with an edit of the tab's own on the bench (V1 deleted there) the tab is no longer
    # one that only carries: its way down writes the file, its close asks, and the save asks.
    # The way up of the close takes the file's time anew, so the older box never came here
    set d [door] ; xschem go_back 0 ; upd ; del V1 ; upd
    to .drw ; del R1 ; xschem save ; upd ; to $w1
    set dn [down x1] ; upd
    set a [press {yes no} {close_schematic_window}]
    check "A2096-R2e ROAD TWO WITH AN EDIT OF THE TAB'S OWN, THE SAVES A WHILE APART: the block's tab went up and deleted V1, tab 1 deleted R1 and saved, the block's tab went down again; its Ctrl-w asks about the bench, Yes: the save ASKS; No: nothing is written, the tab stays (on the bench the close walked up to) with its sheet and its mark" \
        [list $d $dn $a [tabs] [at] [has R1] [has V1] [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD] [saved_has $::TB V1]] \
        [list 1 1 {unsaved new} 2 {0 tb.sch} 1 0 1 0 0 1]
    set dn [down x1] ; upd
    set a [press {yes yes} {close_schematic_window}]
    check "A2096-R2y the same close answered Yes at both: this tab's bench is written (R1 back, V1 gone), the tab is closed" \
        [list $dn $a [tabs] [saved_has $::TB R1] [saved_has $::TB RD] [saved_has $::TB V1]] {1 {unsaved new} 1 1 0 0}

    # road three: no save in tab 1: nothing was saved elsewhere, and nothing more is asked
    set d [door] ; xschem go_back 0 ; upd
    to .drw ; del R1 ; upd ; to $w1
    set a [press {yes yes} {xschem save}]
    check "A2096-R3 ROAD THREE, NO SAVE IN TAB 1: the second tab's own File > Save on the bench is asked nothing (no tab saved the file) and writes its sheet" \
        [list $d $a [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD]] {1 {} 0 1 0}
    xschem set_modify 0
}

# ── C: THE SECOND CARD, BOTH TABS EDITED THE BENCH ─────────────────────────────────
group C {
    set d [door] ; xschem go_back 0 ; upd ; del R1 ; set dn [down x1] ; upd
    set a [press {yes yes} {close_schematic_window}]
    set mid [list $a [tabs] [saved_has $::TB R1] [saved_has $::TB RD]]
    same_second
    to .drw
    set a [press {no} {save_door}]
    check "A2096-C1 BOTH EDITED, IN ONE SECOND: the block's tab went up, deleted R1, went down; its Ctrl-w asks about the bench and Yes saves it (R1 and RD gone); the first tab (R1 there, marked) then File > Save: the save ASKS; No: the cell is as the other tab saved it, this tab keeps R1 and its mark" \
        [list $d $dn $mid $a [has R1] [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD] [told]] \
        [list 1 1 {unsaved 1 0 0} new 1 1 0 0 1]
    set a [press {yes} {save_door}]
    check "A2096-C2 ...and Yes there writes the first tab's sheet (R1 is back in the cell) and takes the mark off" \
        [list $a [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD]] {new 0 1 0}
    del V1
    set a [press {yes} {save_door}]
    check "A2096-C3 ...and this tab's next save is asked nothing: it wrote the file last" \
        [list $a [xschem get modified] [saved_has $::TB V1]] {{} 0 0}
}

# ── D: EVERY DOOR WHOSE Yes SAVES: No STOPS IT ──────────────────────────────────────
group D {
    foreach {row name ans script} {
        D1 {File > Save (the toolbar's Save)}            {no}      {save_door}
        D2 {File > Save from the menu}                   {no}      {fmenu Save}
        D3 {Ctrl-s}                                      {no}      {xschem callback [cur] 2 400 300 115 0 0 4}
        D4 {Ctrl-w}                                      {yes no}  {close_schematic_window}
        D5 {the window's close button}                   {yes no}  {main_window_close}
        D6 {File > Quit Xschem}                          {yes no}  {quit_xschem}
        D7 {File > Clear Schematic (`save file?` answered Yes)} {yes no} {fmenu {Clear Schematic}}
        D8 {a load over the window (`save file?` answered Yes)} {yes no} {xschem load $::BLK}
    } {
        set p [pair]
        set a [press $ans $script]
        set want [expr {[llength $ans] == 2 ? {unsaved new} : {new}}]
        check "A2096-$row $name IN THE TAB WHOSE FILE THE OTHER TAB SAVED, answered No at the question: nothing is written, the tab stands as it was with its sheet and its mark, the door stopped, xschem did not end" \
            [list $p $a [stands] $::EXITS] [list $PAIR $want $STANDS 0]
        check "A2096-${row}x ...the corner of the box (no answer) is a No" \
            [list [press [lrange $ans 0 end-1] $script] [stands] $::EXITS] [list $want $STANDS 0]
        xschem set_modify 0 ; to .drw ; xschem set_modify 0
    }
    # the way up from a block: both tabs are in the block, the other tab saved it
    reset
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd ; set w1 [cur]
    set T1 [file mtime $BLK]
    del R1 ; upd
    to .drw ; set dn [down x1] ; del p1 ; set r [xschem save] ; upd ; same_second $BLK $T1
    to $w1
    set a [press {yes no} {xschem go_back}]
    check "A2096-D9 THE WAY UP FROM A BLOCK THE OTHER TAB SAVED (`Save changes to this cell before returning to the upper level?` answered Yes), No at the question: nothing is written (the block's file is as the other tab saved it: R1 there, p1 gone), the tab stays in the block with its sheet and its mark" \
        [list [expr {$w1 ne {.drw}}] $dn $r $a [at] [has R1] [has p1] [xschem get modified] [saved_has $BLK R1] [saved_has $BLK p1]] \
        [list 1 1 1 {unsaved new} {1 blk.sch} 0 1 1 1 0]
    set a [press {yes yes} {xschem go_back}]
    check "A2096-D9y ...and Yes there writes this tab's block and goes up" \
        [list $a [at] [saved_has $BLK R1] [saved_has $BLK p1]] {{unsaved new} {0 tb.sch} 0 1}
    to .drw ; xschem set_modify 0 ; xschem go_back 0 ; to $w1
}

# ── Y: Yes WRITES THIS TAB'S SHEET ──────────────────────────────────────────────────
group Y {
    set p [pair]
    set a [press {yes} {save_door}]
    check "A2096-Y1 Yes at the question (File > Save): this tab's sheet is in the cell (R1 gone, RD back), its mark is gone" \
        [list $p $a [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD]] [list $PAIR new 0 0 1]
    del V1
    set a [press {yes} {save_door}]
    check "A2096-Y2 ...the next save here is asked nothing" [list $a [xschem get modified] [saved_has $::TB V1]] {{} 0 0}
    same_second $::TB $::T1S
    to .drw ; del l1 ; upd
    set a [press {no} {save_door}]
    check "A2096-Y3 ...and the OTHER tab, which has not read the file since, is asked at its next save" \
        [list $a [xschem get modified] [saved_has $::TB l1]] {new 1 1}
    xschem set_modify 0

    # the OTHER tab after a Yes when both tabs stay. It is NOT marked (a mark made Quit ask about
    # it, its Yes brought the question, and that Yes marked the first tab again: Q1): it reads
    # as saved, and ONE note says so at the Yes
    set p [pair]
    set a [press {yes} {save_door}]
    set notes [llength [lsearch -all -exact $::ciw $OVERNOTE]]
    set label {} ; catch { set label [.tabs.x0 cget -text] }
    set seen [list $notes [string match {*\**} $label] [string match {*\**} [wm title .]]]
    to .drw
    set other [list [xschem get modified] [has RD] [has R1] [string match {*tb.sch\**} [wm title .]]]
    check "A2096-Y5 THE OTHER TAB AFTER A Yes, BOTH TABS STANDING: ONE note in the Command window says that the save went over what another tab had saved and how to keep that tab's sheet; the other tab is not marked: its label and the title read no `*` before and after it is brought in front, `xschem get modified` is 0 there, and it shows its own sheet" \
        [list $p $a $seen $other] [list $PAIR new {1 0 0} {0 0 1 0}]
    set other2 [file join $scratch tb_other.sch]
    set r [press {yes} [list xschem saveas $other2 schematic]]
    check "A2096-Y6 THE CURE THE NOTE NAMES: File > Save as in that tab (it reads as saved) writes ITS sheet under another name, with nothing asked; the cell stays as the Yes wrote it" \
        [list $r [file tail [xschem get schname]] [saved_has $other2 RD] [saved_has $other2 R1] [saved_has $::TB RD] [saved_has $::TB R1]] \
        {{} tb_other.sch 0 1 1 0}
    file delete -force $other2
    xschem set_modify 0 ; to $w1 ; xschem set_modify 0
    set p [pair]
    set a [press {no} {save_door}]
    set atno [llength [lsearch -all -exact $::ciw $OVERNOTE]]
    to .drw ; set ::ciw {}
    set closed [press {} {close_schematic_window}]
    check "A2096-Y8 the note is NOT said at a No; and what it warns of is so: with both tabs standing, the tab that reads as saved is closed by Ctrl-w's road with nothing asked" \
        [list $p $a $atno $closed [tabs]] [list $PAIR new 0 {} 1]

    # `xschem edit_file` saves the sheet first: a No there does not open the editor on the file
    set p [pair]
    set ::edits 0
    rename ::edit_file ::edit_file_2096 ; proc ::edit_file {args} { incr ::edits ; return {} }
    set a [press {no} {xschem unselect_all ; xschem edit_file}]
    set after_no [list $a $::edits [stands]]
    set a [press {yes} {xschem unselect_all ; xschem edit_file}]
    rename ::edit_file {} ; rename ::edit_file_2096 ::edit_file
    check "A2096-Y7 `xschem edit_file` (it saves the sheet, then opens the editor on the file) in the tab that was told: No: nothing written AND the editor is not opened on a file the user declined to write; Yes: the sheet is written and the editor opens" \
        [list $p $after_no $a $::edits [xschem get modified] [saved_has $::TB R1]] [list $PAIR [list new 0 $STANDS] new 1 0 0]
    xschem set_modify 0

    set p [pair]
    file attributes $::TB -permissions 0444
    if {[file writable $::TB]} {
        puts "skip: A2096-Y4 a read-only file can be written here (a privileged user)"
    } else {
        set ::boxes {}
        set a [press {yes} {save_door}]
        set failed [list $a [expr {[llength $::boxes] >= 1}] [stands]]
        file attributes $::TB -permissions 0644
        set a2 [press {no} {save_door}]
        check "A2096-Y4 A SAVE THAT FAILS AFTER Yes (the file cannot be written any more): the save's own alert, nothing written, the sheet and its mark stay; the next save asks again" \
            [list $p $failed $a2 [stands]] [list $PAIR [list new 1 $STANDS] new $STANDS]
    }
    file attributes $::TB -permissions 0644
    xschem set_modify 0
}

# ── Q: ONE BENCH IN TWO TABS, AN EDIT IN EACH, NOBODY SAVED: QUIT, Yes AT EVERY BOX ──
# the plain road of the user's kept card `two-tabs-on-one-bench-each-is-asked-about-its-own-
# bench-at-quit-...`: Quit must END, with a handful of boxes. The stand-in answers Yes twelve
# times and then closes the box by its corner, so a Quit that keeps asking stops there.
group Q {
    reset
    xschem new_schematic create {} $::TB ; upd ; set w1 [cur]
    del R1 ; upd
    to .drw ; del RD ; upd
    set a [press {yes yes yes yes yes yes yes yes yes yes yes yes} {quit_xschem}]
    check "A2096-Q1 ONE BENCH IN TWO TABS, RD deleted in the first, R1 in the second, nobody saved; File > Quit Xschem in the first tab, Yes at every box: each tab is asked about its bench, the second save asks this issue's question, and XSCHEM ENDS, after at most four boxes" \
        [list [expr {$w1 ne {.drw}}] [expr {[llength $a] <= 4}] [expr {$::EXITS >= 1}] $a] {1 1 1 {unsaved unsaved new}}
    xschem set_modify 0 ; catch {to $w1 ; xschem set_modify 0} ; catch {to .drw}
}

# ── U: A No LEAVES THE UNDO LIST ────────────────────────────────────────────────────
group U {
    set p [pair]
    set a [press {no} {save_door}]
    xschem undo ; upd
    set u [has R1]
    xschem redo ; upd
    check "A2096-U1 after No the undo list is as it was: u brings back the device this tab deleted, U takes it out again" \
        [list $p $a $u [has R1] [xschem get modified]] [list $PAIR new 1 0 1]
    xschem set_modify 0
}

# ── O: THE SAVES A WHILE APART: THE SAME QUESTION, NOT THE OLDER BOX ────────────────
group O {
    set p [pair 0]
    set a [press {no} {save_door}]
    check "A2096-O1 THE SAVES A WHILE APART (the file's time is not the one this tab knows): this issue's question comes, because the session knows who saved the file, and `Has been changed since opening.` does not come as well; No: nothing written" \
        [list $p $a [stands]] [list $PAIR new $STANDS]
    set a [press {yes} {save_door}]
    check "A2096-O2 ...Yes there writes this tab's sheet with no second question" \
        [list $a [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD]] {new 0 0 1}
    del V1
    check "A2096-O3 ...and the next save here is asked nothing" [list [press {yes} {save_door}] [saved_has $::TB V1]] {{} 0}
    # the doors that put another sheet in the window: with the file's time moved their own
    # `save file?` is not asked (save(), as before); the one question is this issue's
    foreach {row name ans script want} {
        O4 {Ctrl-w}                    {yes no} {close_schematic_window}      {unsaved new}
        O5 {File > Clear Schematic}    {no}     {fmenu {Clear Schematic}}     new
        O6 {File > Open}               {no}     {fmenu Open}                  new
    } {
        set p [pair 0] ; set ::loadform 0
        set a [press $ans $script]
        check "A2096-$row $name A WHILE AFTER THE OTHER TAB'S SAVE, No at the question: nothing is written, the tab stands as it was with its sheet and its mark, no Load form comes" \
            [list $p $a [stands] $::loadform] [list $PAIR $want $STANDS 0]
        xschem set_modify 0 ; to .drw ; xschem set_modify 0
    }
    # road one of the first card, the saves a while apart
    set d [door] ; xschem go_back 0 ; upd
    to .drw ; del R1 ; xschem save ; upd ; to $w1
    set a [press {yes no} {close_schematic_window}]
    check "A2096-O7 ROAD ONE, THE SAVES A WHILE APART: Ctrl-w in the tab that went up to the bench, Yes: this issue's question (it was `Save anyway?`); No: nothing written, the tab stays" \
        [list $d $a [tabs] [at] [has R1] [xschem get modified] [saved_has $::TB R1] [told]] {1 {unsaved new} 2 {0 tb.sch} 1 1 0 1}
    xschem set_modify 0
}

# ── X: A CHANGE NO TAB OF THIS XSCHEM MADE: THE OLDER BOX, ALONE ────────────────────
# one tab with an edit (R1 deleted); the file's time is moved by another program
# (issue 2453: the bytes change too: a file with a new time alone is not asked about)
proc written_outside {f t} { set h [open $f a] ; puts $h {} ; close $h ; file mtime $f $t }
proc outside {} { reset ; del R1 ; upd ; written_outside $::TB [expr {$::T0 + 30}] }
group X {
    outside
    set a [press {no} {save_door}]
    check "A2096-X1 ONE TAB, THE FILE CHANGED BY ANOTHER PROGRAM: `Has been changed since opening.` / `Save anyway?` comes, alone, with its words; No: nothing written, the sheet and its mark stay" \
        [list $a [lindex [split [lindex $::texts end] \n] 1] [has R1] [xschem get modified] [saved_has $::TB R1]] \
        {old {Has been changed since opening.} 0 1 1}
    foreach {row name script} {
        X2 {File > Clear Schematic} {fmenu {Clear Schematic}}
        X3 {File > Open}            {fmenu Open}
        X4 {Ctrl-s}                 {xschem callback [cur] 2 400 300 115 0 0 4}
    } {
        outside ; set ::loadform 0
        set a [press {no} $script]
        check "A2096-$row $name THERE, `Save anyway?` answered No: THE DOOR STOPS (the sheet is not cleared, the Load form does not come); the edit is on the sheet with its mark and in the autosave file; nothing written" \
            [list $a [at] [has R1] [xschem get modified] [saved_has $::TB R1] [infile {name=R1\M}] $::loadform] \
            {old {0 tb.sch} 0 1 1 0 0}
    }
    outside
    set a [press {yes} {fmenu {Clear Schematic}}]
    check "A2096-X5 File > Clear Schematic THERE, `Save anyway?` answered Yes: the sheet is written and then cleared, as before" \
        [list $a [file tail [xschem get schname]] [saved_has $::TB R1]] {old untitled.sch 0}
    xschem set_modify 0
}

# ── M: WHAT THE TAB WAS TOLD TRAVELS WITH ITS SHEET ─────────────────────────────────
group M {
    set p [pair]
    xschem netlist ; upd
    check "A2096-M1 a netlist made in the tab (its walk loads the blocks) leaves the question: File > Save still asks" \
        [list $p [press {no} {save_door}] [stands]] [list $PAIR new $STANDS]
    set dn [down x1] ; xschem go_back 0 ; upd
    check "A2096-M2 ...and so do a way down and up (the bench comes back from its autosave file, the older sheet)" \
        [list $dn [press {no} {save_door}] [stands]] [list 1 new $STANDS]
    xschem set_modify 0 ; xschem reload ; upd ; del V1
    set a [press {yes} {save_door}]
    check "A2096-M3 a reload reads the file as the other tab saved it: an edit and a save after it are asked nothing" \
        [list $a [xschem get modified] [saved_has $::TB V1] [saved_has $::TB RD] [saved_has $::TB R1]] {{} 0 0 0 1}

    # the cure the box names: after No, File > Save as under another name
    set p [pair]
    set a [press {no} {save_door}]
    set other [file join $scratch tb_other.sch]
    set r [press {yes} [list xschem saveas $other schematic]]
    check "A2096-M4 THE CURE THE BOX NAMES: after No, File > Save as under another name writes this tab's sheet there with nothing asked; the cell stays as the other tab saved it" \
        [list $p $a $r [file tail [xschem get schname]] [xschem get modified] [saved_has $other R1] [saved_has $other RD] [saved_has $::TB RD] [saved_has $::TB R1]] \
        [list $PAIR new {} tb_other.sch 0 0 1 0 1]
    file delete -force $other

    # the other tab's LATER sheet: a tab that takes it from the autosave file is not older
    set d [door]
    to .drw ; set r [xschem save] ; same_second ; del R1 ; upd
    to $w1 ; xschem go_back 0 ; upd
    set here [list [at] [has R1] [has RD] [xschem get modified]]
    set a [press {no} {save_door}]
    check "A2096-M5 tab 1 saved, then deleted R1 (unsaved); the block's tab goes up and takes that sheet (R1 and RD gone, marked): it is NOT older than the save, and its File > Save is asked nothing" \
        [list $d $r $here $a [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD]] \
        [list 1 1 {{0 tb.sch} 0 0 1} {} 0 0 0]

    # two spellings of one file are one file (issue 2041's test)
    set lnk ${scratch}_lnk
    file delete -force $lnk
    if {[catch {file link -symbolic $lnk $scratch}]} {
        puts "skip: A2096-M6 no symbolic link can be made here"
    } else {
        set p [pair 1 [file join $lnk tb.sch]]
        set a [press {no} {save_door}]
        check "A2096-M6 the second tab holds the bench under ANOTHER SPELLING of its path (through a linked folder): the other tab's save is told to it all the same, and its File > Save asks" \
            [list $p $a [xschem get modified] [saved_has $::TB RD] [saved_has $::TB R1]] [list $PAIR new 1 0 1]
        xschem set_modify 0
        tabs_gone
        file delete -force $lnk
    }

    # a THIRD tab that takes the older sheet from the tab that was told is as old as that tab
    set p [pair]
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd ; set w2 [cur]
    xschem go_back 0 ; upd
    set here [list [expr {$w2 ne $w1 && $w2 ne {.drw}}] [at] [has R1] [has RD] [xschem get modified]]
    set a [press {no} {save_door}]
    check "A2096-M8 A THIRD TAB: the door pressed in the tab that was told (File > Open selected schematic in new window on its block), the new tab goes up to the bench and shows that tab's older sheet: its File > Save asks too; No: nothing written" \
        [list $p $here $a [xschem get modified] [saved_has $::TB RD] [saved_has $::TB R1]] \
        [list $PAIR {1 {0 tb.sch} 0 1 1} new 1 0 1]
    xschem set_modify 0

    # ...and so is a tab the door opens from BELOW that bench: the levels above travel with it
    set p [pair]
    set dn [down x1] ; upd
    xschem unselect_all ; xschem select instance [idx x2]
    open_sub_schematic ; upd ; set w2 [cur]
    set there [at]
    xschem go_back 0 ; xschem go_back 0 ; upd
    set here [list [expr {$w2 ne $w1 && $w2 ne {.drw}}] $there [at] [has R1] [has RD] [xschem get modified]]
    set a [press {no} {save_door}]
    check "A2096-M9 THE DOOR PRESSED BELOW THE BENCH: the tab that was told goes down into its block and opens the sub-block in a new tab; that tab's way up to the bench shows the older sheet, and its File > Save asks; No: nothing written" \
        [list $p $dn $here $a [xschem get modified] [saved_has $::TB RD] [saved_has $::TB R1]] \
        [list $PAIR 1 {1 {2 sub.sch} {0 tb.sch} 0 1 1} new 1 0 1]
    xschem set_modify 0

    # a tab that comes up to its OWN bench from the bytes it kept (the other tab's save removed
    # the autosave file while this tab was in its block: issue 2040) is still the older sheet
    reset
    xschem new_schematic create {} $::TB ; upd ; set w1 [cur]
    del R1 ; upd ; set dn [down x1] ; upd
    to .drw ; del RD ; set r [xschem save] ; upd ; same_second
    to $w1 ; xschem go_back 0 ; upd
    set here [list [at] [has R1] [has RD] [xschem get modified]]
    set a [press {no} {save_door}]
    check "A2096-M10 the second tab deleted R1 and went DOWN; the first tab deleted RD and saved (the autosave file is gone); the second tab's way up shows its own bench from the bytes it kept (R1 gone, RD there, marked): its File > Save asks; No: nothing written" \
        [list [expr {$w1 ne {.drw}}] $dn $r $here $a [xschem get modified] [saved_has $::TB RD] [saved_has $::TB R1]] \
        [list 1 1 1 {{0 tb.sch} 0 1 1} new 1 0 1]
    xschem set_modify 0

    # a tab opened after the save has read what was saved
    reset ; del RD ; xschem save ; upd ; same_second
    xschem new_schematic create {} $::TB ; upd ; set w1 [cur]
    del R1
    set a [press {no} {save_door}]
    check "A2096-M7 a tab opened AFTER the other tab's save read what was saved: its save is asked nothing" \
        [list [expr {$w1 ne {.drw}}] $a [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD]] {1 {} 0 0 0}
}

# ── B: THE BOX ITSELF ───────────────────────────────────────────────────────────────
group B {
    # the real box, read and answered by a poll that waits for it (bounded). `what`:
    # escape, corner, return, y, no, cancel; with `short-` in front the box is first dragged
    # to its least height and read there. `script` puts the box up.
    proc box_key {seq} {
        set b [bind .dialog $seq]
        if {$b eq {}} { return - }
        foreach {w name} {.dialog.f1.b1 Yes .dialog.f1.b2 Cancel .dialog.f1.b3 No} { if {[string first $w $b] >= 0} { return $name } }
        return ?
    }
    proc box_do {what {script {save_saved_elsewhere_ask $::TB}}} {
        set ::box_seen {} ; set ::box_keys {} ; set ::box_short {} ; set ::box_n 0
        proc ::box_poll {what} {
            if {[incr ::box_n] > 400} { catch {destroy .dialog} ; return }
            if {![winfo exists .dialog] || ![winfo exists .dialog.f1.b3] || ![winfo viewable .dialog]} { after 50 [list ::box_poll $what] ; return }
            set kids {} ; foreach c [winfo children .dialog.f1] { lappend kids [$c cget -text] }
            set bottom [expr {[winfo rooty .dialog] + [winfo height .dialog]}]
            set right [expr {[winfo rootx .dialog] + [winfo width .dialog]}]
            set ::box_seen [list [wm title .dialog] $kids [.dialog.l1 cget -text] \
                [expr {[winfo rootx .dialog] >= 0 && [winfo rooty .dialog] >= 0 && $bottom <= [winfo screenheight .] && $right <= [winfo screenwidth .]}] \
                [expr {[.dialog.l1 cget -wraplength] > 0}]]
            set ring {} ; foreach c [winfo children .dialog.f1] { if {[$c cget -default] eq {active}} { lappend ring [$c cget -text] } }
            set ::box_keys [list Return [box_key <Return>] Escape [box_key <Escape>] y [box_key <y>] n [box_key <n>] ring $ring]
            if {[string match short-* $what]} {
                set what [string range $what 6 end]
                set full [winfo height .dialog]
                wm geometry .dialog [winfo width .dialog]x[lindex [wm minsize .dialog] 1]
                for {set k 0} {$k < 60 && [winfo height .dialog] >= $full} {incr k} { update ; after 50 }
                update
                set inview 1
                foreach c [winfo children .dialog.f1] {
                    set y [expr {[winfo y .dialog.f1] + [winfo y $c]}]
                    if {![winfo ismapped $c] || $y < 0 || $y + [winfo height $c] > [winfo height .dialog]} { set inview 0 }
                }
                set ::box_short [list [expr {[winfo height .dialog] < $full}] $inview]
            }
            switch -- $what {
                escape { event generate .dialog <Escape> }
                corner { destroy .dialog }
                return { event generate .dialog <Return> }
                y      { event generate .dialog <y> }
                no     { .dialog.f1.b3 invoke }
                cancel { .dialog.f1.b2 invoke }
            }
            # a key the box does not take leaves it up: closed by its corner, bounded
            if {[winfo exists .dialog]} { after 300 {catch {destroy .dialog}} }
        }
        after 50 [list ::box_poll $what]
        rename ::ask_save ::ask_save_standin ; rename ::ask_save_2096 ::ask_save
        set r [hand $script]
        rename ::ask_save ::ask_save_2096 ; rename ::ask_save_standin ::ask_save
        after cancel [list ::box_poll $what]
        return $r
    }
    reset
    set r [box_do escape]
    check "A2096-B1 THE BOX: `Ask Save` with the buttons Save anyway, Reload from disk and Cancel (issue 2453; before: Yes and No), the question's words, inside the screen, its text wrapped; Escape answers No" \
        [list $r $::box_seen [winfo exists .dialog]] \
        [list no [list {Ask Save} {{Save anyway} Cancel {Reload from disk}} [save_saved_elsewhere_words $::TB] 1 1] 0]
    check "A2096-B2 the box closed by its corner answers No" [list [box_do corner] [winfo exists .dialog]] {no 0}
    check "A2096-B3 THE KEYS OF THIS BOX: the button Cancel answers no; Return answers NO and the default ring is on Cancel (a Return pressed afresh after the door's own box no longer writes over the other tab's save); the key y answers Yes" \
        [list [box_do no] [box_do return] $::box_keys [box_do y]] \
        [list no no {Return No Escape No y Yes n No ring Cancel} yes]
    set r [box_do short-no]
    check "A2096-B4 THE BOX DRAGGED TO ITS LEAST HEIGHT keeps both buttons in view (the text is cut, not the buttons)" \
        [list $r $::box_short] {no {1 1}}
    # the keys of every OTHER `Ask Save` box are as they were
    set r [box_do short-cancel {ask_save "Schematic \"tb.sch\" has unsaved changes.\n\nSave changes before closing?"}]
    check "A2096-B5 a door's own box (Yes, Cancel, No): Return is Yes, Escape is Cancel, y Yes, n No, no default ring, as before; dragged to its least height it keeps its three buttons in view" \
        [list $r $::box_keys $::box_short] [list {} {Return Yes Escape Cancel y Yes n No ring {}} {1 1}]
    # THE JOIN OF THE ELEVENTH ROUND (items A, C and X; rulings R5 of item A and R4 of item C):
    # the two boxes on a 1366x768 screen, by the pointer at its lower right corner, where a
    # box by the pointer would pass both edges. Item X's test (issue 2155: the frame counts,
    # geom_inside_screen) must answer that the box IS inside, as it comes up and again after
    # it was dragged to its least height (`wm minsize`), and there the buttons' row, packed
    # first (this issue), is whole inside the box's edge. On a larger screen the product's
    # one proc for the room (screen_room) answers 1366x768 for the length of the rows; the
    # same figures were measured on a real 1366x768 screen (R11-JOIN-JT.md).
    # jbox_do answers {the box's answer} and leaves ::jb: text, kids, by (1: by the pointer it
    # would pass an edge of the room), full (1: inside as it came up), short {made shorter,
    # every button whole inside the box's edge, inside after the drag}.
    proc jbox_poll {} {
        if {[incr ::jb_n] > 400} { catch {destroy .dialog} ; return }
        if {![winfo exists .dialog] || ![winfo exists .dialog.f1.b3] || ![winfo viewable .dialog]} { after 50 ::jbox_poll ; return }
        update
        lassign [screen_room .dialog] x0 y0 x1 y1
        set w [winfo width .dialog] ; set h [winfo height .dialog]
        set kids {} ; foreach c [winfo children .dialog.f1] { lappend kids [$c cget -text] }
        set ::jb(text) [.dialog.l1 cget -text] ; set ::jb(kids) $kids
        set ::jb(by) [expr {[lindex $::jb_ptr 0] - 60 + $w > $x1 && [lindex $::jb_ptr 1] - 35 + $h > $y1}]
        regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] pos
        set ::jb(full) [expr {[geom_inside_screen .dialog $pos $w $h {} 0] eq $pos}]
        wm geometry .dialog ${w}x[lindex [wm minsize .dialog] 1]
        for {set k 0} {$k < 60 && [winfo height .dialog] >= $h} {incr k} { update ; after 50 }
        for {set k 0} {$k < 6} {incr k} { update ; after 50 }
        update
        set inview 1
        foreach c [winfo children .dialog.f1] {
            set y [expr {[winfo y .dialog.f1] + [winfo y $c]}]
            if {![winfo ismapped $c] || $y < 0 || $y + [winfo height $c] > [winfo height .dialog]} { set inview 0 }
        }
        regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] pos
        set ::jb(short) [list [expr {[winfo height .dialog] < $h}] $inview \
            [expr {[geom_inside_screen .dialog $pos [winfo width .dialog] [winfo height .dialog] {} 0] eq $pos}]]
        if {[winfo exists .dialog.f1.b2]} { .dialog.f1.b2 invoke } else { .dialog.f1.b3 invoke }
    }
    proc jbox_do {script} {
        array unset ::jb ; array set ::jb {text {} kids {} by {} full {} short {}} ; set ::jb_n 0
        after 50 ::jbox_poll
        rename ::ask_save ::ask_save_standin ; rename ::ask_save_2096 ::ask_save
        set r [hand $script]
        rename ::ask_save ::ask_save_2096 ; rename ::ask_save_standin ::ask_save
        after cancel ::jbox_poll
        return $r
    }
    set jroom 0
    if {[winfo screenwidth .] > 1366 || [winfo screenheight .] > 768} {
        rename screen_room screen_room_2096
        proc screen_room {win} { return {0 0 1366 768} }
        set jroom 1
    }
    set jptr0 [winfo pointerxy .]
    proc jwarp {x y} { event generate . <Motion> -warp 1 -x [expr {$x - [winfo rootx .]}] -y [expr {$y - [winfo rooty .]}] ; update }
    lassign [screen_room .] jx0 jy0 jx1 jy1
    jwarp [expr {$jx1 - 6}] [expr {$jy1 - 6}]
    set ::jb_ptr [winfo pointerxy .]
    reset
    set r [jbox_do {save_saved_elsewhere_ask $::TB}]
    check "A2096-B4x THE JOIN (items A and X): THE TEN-LINE BOX ON A 1366x768 SCREEN, BY THE POINTER AT ITS LOWER RIGHT CORNER: it comes up INSIDE the screen by the test that counts the frame (issue 2155), and DRAGGED TO ITS LEAST HEIGHT there it keeps both buttons whole inside its edge and stays inside (the pointer is at the corner; the answer; the buttons; by the pointer it would pass both edges; inside as it came up; {made shorter, the buttons in view, inside})" \
        [list [expr {$::jb_ptr eq [list [expr {$jx1 - 6}] [expr {$jy1 - 6}]]}] $r $::jb(kids) $::jb(by) $::jb(full) $::jb(short)] \
        [list 1 no {{Save anyway} Cancel {Reload from disk}} 1 1 {1 1 1}]
    # the box of a two-tab Quit, put up by the Quit itself: the bench in two tabs, an edit in each
    reset
    xschem new_schematic create {} $::TB ; upd ; set jw1 [cur]
    del R1 ; upd
    to .drw ; del RD ; upd
    set ::EXITS 0
    set r [jbox_do {quit_xschem}]
    check "A2096-B5q THE JOIN (items A and C, ruling R4 of item C): THE BOX OF A TWO-TAB QUIT WITH ISSUE 2104'S LINE (the bench in two tabs, an edit in each, File > Quit Xschem), on a 1366x768 screen by the pointer at its lower right corner: inside the screen as it comes up, and DRAGGED TO ITS LEAST HEIGHT it keeps its THREE buttons whole inside its edge and stays inside; Cancel: both tabs stand, xschem did not end (the buttons; the box carries the line of its tab; by the pointer it would pass both edges; inside as it came up; {made shorter, the buttons in view, inside}; tabs; xschem ended)" \
        [list $::jb(kids) [string match "Schematic \"tb.sch\" has unsaved changes.\nIt is the sheet of tab \\\[*\\\], the tab in front (the title bar has its number).\n\nSave changes before quitting?" $::jb(text)] \
              $::jb(by) $::jb(full) $::jb(short) [tabs] $::EXITS] \
        [list {Yes Cancel No} 1 1 1 {1 1 1} 2 0]
    xschem set_modify 0 ; catch {to $jw1 ; xschem set_modify 0} ; catch {to .drw}
    jwarp [lindex $jptr0 0] [lindex $jptr0 1]
    if {$jroom} { rename screen_room {} ; rename screen_room_2096 screen_room }
    set r [box_do corner {ask_save "Do you want to open this cell's own schematic instead?" 0}]
    check "A2096-B6 any other box with two buttons (the way down's question about a view that is not there): Return is Yes, Escape does nothing, as before" \
        [list $r $::box_keys] [list {} {Return Yes Escape - y Yes n No ring {}}]
    # `Save anyway?`, put up by the save itself (one tab, the file changed by another program)
    outside
    set ::answers {}
    set r [box_do escape {save_door}]
    check "A2096-B7 THE BOX `Save anyway?` (the older box; issue 2453: the three buttons and the keys of the box above); ESCAPE ANSWERS Cancel: nothing written, the sheet and its mark stay" \
        [list [lindex $::box_seen 1] [lindex [split [lindex $::box_seen 2] \n] 1] $::box_keys [has R1] [xschem get modified] [saved_has $::TB R1] [winfo exists .dialog]] \
        [list {{Save anyway} Cancel {Reload from disk}} {Has been changed since opening.} {Return No Escape No y Yes n No ring Cancel} 0 1 1 0]
    xschem set_modify 0
    check "A2096-B8 the two marks of the box are off again after it" [list $::ask_save_escape_is_no $::ask_save_return_is_no] {0 0}
}

}

# ── S: A SCRIPT, AND A SESSION WITH NO DISPLAY, ARE ASKED NOTHING ───────────────────
group S {
    # road one of the first card, by the door (it makes its tab with no display too)
    set d [door] ; xschem go_back 0 ; upd
    to .drw ; del R1 ; set r1 [xschem save] ; upd ; same_second ; to $w1
    set here [list $d $r1 [at] [has R1] [xschem get modified] [saved_has $::TB R1]]
    set ::asked {} ; set ::ciw {}
    set rc [catch {xschem save} r]
    check "A2096-S1 `xschem save` FROM A SCRIPT in the tab whose file the other tab saved (on both arms): nothing is asked and nothing is written (issue 2453: the cell stays without R1), the command answers 0, the `*` stays, and `xschem save anyway` writes the sheet with no note of a Yes" \
        [list $here $rc $r $::asked [xschem get modified] [saved_has $::TB R1] [saved_has $::TB RD] [xschem save anyway] [saved_has $::TB R1] [lsearch -exact $::ciw $OVERNOTE]] [list {1 1 {0 tb.sch} 1 1 0} 0 0 {} 1 0 0 1 1 -1]
    if {!$GUI} {
        puts "skip: A2096-S2 a command typed by a hand is asked only with a display"
    } else {
        set p [pair]
        set ::asked {} ; set ::answers {no}
        set r [hand {xschem save}]
        check "A2096-S2 `xschem save` TYPED BY A HAND there, answered No: it is asked, nothing is written, the command answers 0 (issue 1993's answer of a save that did not happen)" \
            [list $p $::asked $r [stands]] [list $PAIR new 0 $STANDS]
        xschem set_modify 0
    }
}

# ── L: THE SESSION LOG AFTER A No AND AFTER A Yes ───────────────────────────────────
group L {
    set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
    proc loglines {} {
        set f [open $::LOG r] ; set d [read $f] ; close $f
        set out {}
        foreach l [split [string trimright $d \n] \n] { if {![string match {#=*} $l]} { lappend out $l } }
        return $out
    }
    if {$LOG eq {} || !$GUI} {
        puts "skip: A2096-L1 A2096-L2 A2096-L3 the session log is not open on this run, or there is no display (they run with --logdir on the display arm)"
    } else {
        set p [pair]
        set n0 [llength [loglines]]
        set a [press {no} {xschem save}]
        set new [lrange [loglines] $n0 end]
        check "A2096-L1 THE LOG AFTER No: the save that was not made is a comment, and no live `xschem save` line stands" \
            [list $p $a [lsearch -exact $new {xschem save}] [expr {[lsearch -exact $new {# not saved, answered No: xschem save}] >= 0}]] \
            [list $PAIR new -1 1]
        # replayed in the same tab (a replay is a script: asked nothing): the file is not written
        set rec [file join [file dirname $LOG] a2096_L_[pid].log]
        set fd [open $rec w] ; puts $fd [join $new \n] ; close $fd
        set before [rbin $::TB]
        set rc [catch {replay_action_log $rec} e] ; upd
        if {$rc} { puts "note: the replay raised: [string range $e 0 200]" }
        check "A2096-L2 ...that log replayed: the cell is not written, as in the session" \
            [list $rc [expr {[rbin $::TB] eq $before}] [stands]] [list 0 1 $STANDS]
        set n0 [llength [loglines]]
        set a [press {yes} {xschem save}]
        set new [lrange [loglines] $n0 end]
        check "A2096-L3 THE LOG AFTER Yes: `xschem save anyway` (issue 2453: a replay writes the file, asked nothing)" \
            [list $a [expr {[lsearch -exact $new {xschem save anyway}] >= 0}] [lsearch -glob $new {# not saved*}]] {new 1 -1}
        file delete -force $rec

        # A DOOR THAT A No STOPPED LEAVES NO LIVE LINE: File > Clear Schematic and File > Open at
        # the older box (the file changed by another program), by the commands a hand's clicks
        # run; the session's log replayed by Tools' replay in a FRESH xschem on the bench as
        # saved (bounded: a form that waits is the outcome `waiting`, no file is `nofile`)
        proc fresh_replay {rec} {
            set out [file join $::scratch replay.out] ; set pr [file join $::scratch replay_probe.tcl]
            set rc [file join $::scratch replay_rc] ; set ld [file join $::scratch replay_logdir]
            file delete -force $out $ld ; file mkdir $ld
            wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 1"
            wfile $pr [string map [list @OUT@ $out @REC@ $rec] {
proc r_out {how} {
    set r1 -1
    catch { set r1 0 ; set n [xschem get instances] ; for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {R1}} { set r1 1 } } }
    set f [open {@OUT@} w]
    puts $f [list $how sheet [file tail [xschem get schname]] modified [xschem get modified] R1 $r1 form [winfo exists .load]]
    close $f
    catch {xschem set_modify 0}
    exit
}
after 20000 {r_out waiting}
after 500 { catch {replay_action_log_run {@REC@}} ; update ; r_out ended }
}]
            catch {exec timeout 60 [info nameofexecutable] --logdir $ld --rcfile $rc --script $pr $::TB >& [file join $::scratch replay.log]}
            set r nofile
            if {[file exists $out]} { set r [string trim [rbin $out]] }
            file delete -force $out $pr $rc $ld [file join $::scratch replay.log] $::TBB
            return $r
        }
        foreach {row name script ans line} {
            L6 {File > Clear Schematic, No at `Save anyway?`}          {fmenu {Clear Schematic}} {no} {# not saved, answered No: xschem clear schematic}
            L7 {File > Open, No at `Save anyway?`}                     {fmenu Open}              {no} {# not saved, answered No: xschem load}
            L8 {File > Clear Schematic, Escape or the corner at `Save anyway?`} {fmenu {Clear Schematic}} {} {# not saved, answered No: xschem clear schematic}
        } {
            reset
            set n0 [llength [loglines]]
            xschem select_at 200 0 ; xschem delete ; upd
            written_outside $::TB [expr {$::T0 + 30}]
            set ::loadform 0
            set a [press $ans $script]
            set new [lrange [loglines] $n0 end]
            set live [llength [lsearch -all -regexp $new {^xschem (clear|load)}]]
            set kept [list [at] [has R1] [xschem get modified] $::loadform]
            set fd [open $rec w] ; puts $fd [join $new \n] ; close $fd
            xschem set_modify 0
            reset
            set got [fresh_replay $rec]
            check "A2096-$row $name: THE DOOR STOPPED AND THE SESSION LOG SAYS SO: its line is the comment, no live line of the door stands; that log replayed in a fresh xschem ends on the bench with the edit (R1 deleted, marked), the sheet not cleared, no Load form up" \
                [list $a $kept [expr {[lsearch -exact $new $line] >= 0}] $live $got] \
                [list old {{0 tb.sch} 0 1 0} 1 0 {ended sheet tb.sch modified 1 R1 0 form 0}]
            file delete -force $rec
        }
        # ...the same door stopped by the NEW question's No, and by Cancel at its own `save file?`
        set p [pair]
        set n0 [llength [loglines]]
        set a [press {yes no} {fmenu {Clear Schematic}}]
        set new [lrange [loglines] $n0 end]
        check "A2096-L9 File > Clear Schematic stopped by No at this issue's question: the comment, and no live line of the door" \
            [list $p $a [expr {[lsearch -exact $new {# not saved, answered No: xschem clear schematic}] >= 0}] [llength [lsearch -all -regexp $new {^xschem (clear|load)}]] [stands]] \
            [list $PAIR {unsaved new} 1 0 $STANDS]
        xschem set_modify 0 ; to .drw ; xschem set_modify 0
        reset ; del R1 ; upd
        set n0 [llength [loglines]]
        set ::loadform 0
        set a1 [press {{}} {fmenu {Clear Schematic}}]
        set a2 [press {{}} {fmenu Open}]
        set new [lrange [loglines] $n0 end]
        check "A2096-L10 Cancel at `save file?` of File > Clear Schematic and of File > Open (older: the menu's wrapper wrote the door's live line): each is the comment `# declined: ...`, no live line; the sheet stays, no Load form" \
            [list $a1 $a2 [expr {[lsearch -exact $new {# declined: xschem clear schematic}] >= 0}] [expr {[lsearch -exact $new {# declined: xschem load}] >= 0}] [llength [lsearch -all -regexp $new {^xschem (clear|load)}]] [at] [has R1] [xschem get modified] $::loadform] \
            {unsaved unsaved 1 1 0 {0 tb.sch} 0 1 0}
        xschem set_modify 0

        # ROAD TWO BY THE COMMANDS A HAND'S CLICKS RUN, ITS LOG REPLAYED on the bench as saved,
        # in one tab (Tools > Replay action log...: replay_action_log). The session log holds no
        # tab switch (older), so a replay runs every line in the tab in front. Since issue 2097
        # the block's tab makes an edit of its own on the bench (V1 deleted, after tab 1's save):
        # a tab that only carried the bench is asked nothing on this road any more.
        foreach {row ans} {L4 no L5 yes} {
            reset
            set n0 [llength [loglines]]
            xschem select_at 350 0 ; xschem delete
            xschem select_at 500 0 ; open_sub_schematic ; upd ; set w1 [cur]
            xschem go_back ; upd
            to .drw ; xschem select_at 200 0 ; xschem delete ; xschem save ; upd
            to $w1 ; xschem select_at 0 0 ; xschem delete
            xschem select_at 500 0 ; xschem descend ; upd
            set a [press [list yes $ans] {close_schematic_window}]
            set ended [list $a [tabs] [saved_has $::TB RD] [saved_has $::TB R1]]
            set new [lrange [loglines] $n0 end]
            set live [expr {[lsearch -exact $new {xschem save}] >= 0 ? [llength [lsearch -all -exact $new {xschem save}]] : 0}]
            set fd [open $rec w] ; puts $fd [join $new \n] ; close $fd
            xschem set_modify 0
            reset
            set rc [catch {replay_action_log $rec} e] ; upd
            if {$rc} { puts "note: the replay raised: [string range $e 0 200]" }
            set got [list $ended $live $rc [saved_has $::TB RD] [saved_has $::TB R1]]
            if {$row eq {L4}} {
                check "A2096-L4 ROAD TWO (WITH AN EDIT OF THE TAB'S OWN) ANSWERED No, ITS LOG REPLAYED: the session's log holds ONE live `xschem save` (tab 1's) and the declined one as a comment; the replay ends with the cell as the session left it (RD and R1 gone: tab 1's save), nothing written over it" \
                    $got [list {{unsaved new} 2 0 0} 1 0 0 0]
            } else {
                puts "skip: A2096-L5 road two answered Yes, its log replayed, is measured and not asserted: the session log holds no switch of tabs (older), so the replay makes both saves in one tab and cannot end on the session's file. Session {$ended}, live `xschem save` lines $live, replay rc $rc, cell after the replay RD=[saved_has $::TB RD] R1=[saved_has $::TB R1] (the session's Yes left R1 in the cell)"
            }
            file delete -force $rec
            xschem set_modify 0
        }
    }
}

check "A2096-Z1 no background error in the whole run" $::BG {}
tabs_gone
set ::tabbed_interface $tabs0
reset
xschem set_modify 0
foreach p [glob -nocomplain -directory $scratch -tails tb_other*] { file delete -force [file join $scratch $p] }
file delete -force ${scratch}_lnk
wfile $TB [string trimright $TB0 \n] ; wfile $BLK [string trimright $BLK0 \n]
file delete -force [file join $scratch sub.sym] [file join $scratch sub.sch]
rename ::exit {} ; rename ::exit_2096 ::exit
finish
