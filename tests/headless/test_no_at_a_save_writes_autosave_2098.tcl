# test_no_at_a_save_writes_autosave_2098.tcl -- issue 2098 (doc/claude/issues/2098-*.md; the
# card `after-a-quit-stopped-at-save-anyway-no-the-tabs-edit-is-in-no-file`, answered `write`).
#
# Before: two tabs of one xschem on one bench, an edit in each; one tab saves, and that save
# removes the bench's autosave file. The other tab's save then asks (issue 2096's question, or
# `Has been changed since opening.` / `Save anyway?`), and a No left that tab on its sheet with
# its `*` and NO autosave file: the edit the No was said to keep was in the window alone. Now
# the No writes the tab's autosave file (backup_after_declined_save(), save_schematic(),
# src/save.c), at every door whose save asks, and only where nothing stands under that name.
#
# And: a way up that was not made (Cancel at its question; a Yes whose save did not happen;
# an answer given after another tab came in front) left the live line `xschem go_back` in the
# session log, and a replay ran the way up once more (its question came up where the session
# had been answered). Now it is a comment (go_back_stop_log(), go_back(), src/actions.c).
#
#   A2098-W*  the card: a Quit stopped at No, at each of the two questions
#   A2098-D*  one row per door whose save asks: the file is there after the No (a tab with an
#             edit of its own); D8: a tab that only CARRIED the bench writes nothing at its No
#   A2098-O*  the file is the tab's own: its next way down and up, and its close with No; O3:
#             the Limit, the other tab's next edit writes that tab's sheet under the name
#   A2098-N*  what is NOT written: another tab's file, another xschem's file, the autosave
#             off, a sheet with no edit, a symbol in hand; a write that fails says the
#             edit's sentence
#   A2098-G*  the way up that was not made: the session log's lines, and each log replayed
#             in a fresh xschem (--logdir)
#   A2098-J*  the join of the eleventh round (items A, B and C on one road): one bench in two
#             tabs, an edit in each, Quit: the box names its tab, the save asks, its No writes
#             the autosave file; under two spellings; beside a read-only autosave file
#
# "As a hand": see test_save_asks_after_another_tabs_save_2096.tcl.
# Seen red on the code before: doc/claude/left_1915_batch/receipts/R11-A-fix.md, `## Part 2`.

source [file join [file dirname [info script]] scratch.tcl]
set suite_name no_writes_autosave_2098
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set BLK [file join $scratch blk.sch]
set BLKB [file join $scratch blk~.sch]
set BLK0 [rbin $BLK]
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
proc tabs {} { return [expr {[llength [xschem tab_list]] / 2}] }
proc saved_has {file nm} { if {![file exists $file]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $file]] }
proc fmenu {label} { set m [xschem get top_path].menubar.file ; $m invoke [$m index $label] }
proc emenu {label} { set m [xschem get top_path].menubar.edit ; $m invoke [$m index $label] }

# THE STAND-INS. Every question of `Ask Save` is noted by its kind and answered with the next
# of ::answers; with none left the box is closed by its corner ({}). An answer `swap:<a>`
# brings the tab ::swap_to in front first (an answer given after another tab came in front).
set ::asked {} ; set ::answers {} ; set ::swap_to {} ; set ::texts {}
proc kind {ask} {
    if {[string match {*Has been changed since opening*} $ask]} { return old }
    if {[string match {Another tab or window of this xschem has saved '*' since this tab read it.*} $ask]} { return new }
    return unsaved
}
rename ::ask_save ::ask_save_2098
proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::asked [kind $ask] ; lappend ::texts $ask   ;# ::texts: the words, for the rows J
    if {![llength $::answers]} { return {} }
    set a [lindex $::answers 0] ; set ::answers [lrange $::answers 1 end]
    if {[string match swap:* $a]} { xschem new_schematic switch $::swap_to ; set a [string range $a 5 end] }
    return $a
}
set ::boxes {}
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2098
        proc $b {args} { lappend ::boxes [string range [lindex $args 0] 0 60] ; return ok }
    }
}
set ::ciw {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_2098 }
proc ciw_echo {args} { lappend ::ciw [lindex $args 0] ; return }
set ::loadform 0
if {[info commands load_file_dialog] ne {}} { rename load_file_dialog load_file_dialog_2098 }
proc load_file_dialog {args} { incr ::loadform ; return {} }
set ::EXITS 0
rename ::exit ::exit_2098
proc ::exit {args} { incr ::EXITS ; return }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }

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
proc press {answers script} {
    set ::asked {} ; set ::answers $answers ; set ::ciw {} ; set ::EXITS 0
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
# one tab on the bench as the fixture saved it; the files are 100 s old
proc reset {} {
    tabs_gone
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0 ; xschem clear force
    catch {file attributes $::scratch -permissions 0755}
    catch {file attributes $::BLK -permissions 0644}
    wfile $::TB [string trimright $::TB0 \n] ; wfile $::BLK [string trimright $::BLK0 \n]
    foreach f [list $::TB $::BLK] { file mtime $f [expr {[clock seconds] - 100}] }
    set ::autosave_backup 1
    fresh
    set ::T0 [file mtime $::TB]
}
proc same_second {{f {}} {t {}}} {
    if {$f eq {}} { set f $::TB ; set t $::T0 }
    file mtime $f $t
}
# the bench in two tabs, each with a sheet of its own: tab 2 has deleted R1 (unsaved), tab 1
# has deleted RD and SAVED (its save removed the autosave file). Leaves tab 2 in front.
proc pair {} {
    reset
    xschem new_schematic create {} $::TB ; upd
    set ::w1 [cur]
    del R1 ; upd
    to .drw ; del RD ; set r [xschem save] ; upd
    same_second
    to $::w1
    return [list [expr {$::w1 ne {.drw}}] $r [saved_has $::TB RD] [saved_has $::TB R1] [file exists $::TBB]]
}
set PAIR {1 1 0 1 0}
# what tab 2 of `pair` is after a door that stopped, and what is in the autosave file
proc stands {} {
    return [list [tabs] [expr {[cur] eq $::w1}] [at] [has R1] [has RD] [xschem get modified] \
                 [saved_has $::TB RD] [saved_has $::TB R1]]
}
set STANDS {2 1 {0 tb.sch} 0 1 1 0 1}
# the autosave file of the bench: is it there, and does it hold tab 2's sheet (R1 gone, RD there)
proc inbak {} { return [list [file exists $::TBB] [saved_has $::TBB R1] [saved_has $::TBB RD]] }
set INBAK {1 0 1}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

if {!$GUI} {
    puts "skip: A2098-W A2098-D A2098-O A2098-N the save's two questions are asked only with a display (a session with no display is asked nothing: issue 2096, rows A2096-S)"
} else {

# ── W: THE CARD: A QUIT STOPPED AT No ───────────────────────────────────────────────
group W {
    set p [pair]
    set a [press {yes no} {quit_xschem}]
    check "A2098-W1 THE CARD: two tabs on one bench, an edit in each; the other tab saved (its save removed the autosave file); File > Quit Xschem here, Yes, then No at the save's question: the Quit stops, both tabs stay, AND the bench's autosave file is there again with this tab's sheet (R1 gone, RD there); the cell is as the other tab saved it" \
        [list $p $a [stands] $::EXITS [inbak]] [list $PAIR {unsaved new} $STANDS 0 $INBAK]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0

    # `Save anyway?`: the file changed and no tab of this xschem saved it: another xschem's save,
    # which also removes the autosave file by its path
    reset ; del R1 ; upd
    set had [file exists $TBB]
    file delete -force $TBB ; wfile $TB [rbin $TB] ; file mtime $TB [expr {$T0 + 30}] ;# (the bytes change too: issue 2453)
    set a [press {yes no} {quit_xschem}]
    check "A2098-W2 ...AND AT `Save anyway?` (the cell changed and the autosave file went without this xschem's doing: another xschem saved the cell): Quit, Yes, No: the Quit stops, the tab stands with its edit and its mark, and its autosave file is there again with the edit" \
        [list $had $a [at] [has R1] [xschem get modified] $::EXITS [file exists $TBB] [saved_has $TBB R1]] \
        [list 1 {unsaved old} {0 tb.sch} 0 1 0 1 0]
    xschem set_modify 0
}

# ── J: THE JOIN OF THE ELEVENTH ROUND: THE ROAD WHERE ITEMS A, B AND C MEET ─────────
# One bench in two tabs, an edit in each, nobody saved; File > Quit Xschem in the first tab.
#   item C (issue 2104): each of Quit's two boxes names its tab under its first sentence;
#   item A (issues 2096, 2098): the first Yes saves the first tab's bench at once, so the
#     second Yes meets the save's question (another tab saved the file), and its No stops the
#     Quit and writes the second tab's sheet into the bench's autosave file;
#   item B (issues 2041, 2101, 2099): the second tab may hold the bench under another spelling
#     of its path (a linked folder), and its edit beside the first tab's READ-ONLY autosave
#     file says the sentence that speaks of the other tab.
# The rows fence what stands on the merged code: the join changed nothing of the product for
# them (doc/claude/left_1915_batch/receipts/R11-JOIN-JT.md says how each was seen red).
# issue 2197: the note names the tab the question was asked of by its number (@N@)
set JNOT {Not saved: another tab or window of this xschem has saved 'tb.sch' since tab [@N@] read it. The file is as it was saved there, and tab [@N@] keeps its sheet. To keep both, go to that tab and save its sheet under another name (File > Save as).}
set JTABWAY {That file holds the edits of another tab or window of this session on the same sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either save in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only.}
# the number the title bar shows for a tab, and the whole question of a Quit about its bench
proc jnum {w} { foreach e [xschem windows] { if {[lindex $e 0] eq $w} { return [lindex $e 5] } } ; return {} }
proc jbox {n} { return "Schematic \"tb.sch\" has unsaved changes.\nIt is the sheet of tab \[$n\], the tab in front (the title bar has its number).\n\nSave changes before quitting?" }
# THE ROAD. `file`: the name the second tab opens the bench under; `ro`: the first tab's
# autosave file is made read-only before the second tab's edit. Answers
#   {the autosave file after the first tab's edit {there, R1, RD}}
#   {what the second tab's edit said about its autosave file (the folder as `*`)}
#   {what was asked; box 1 is the first tab's; box 2 is the second tab's; two numbers; box 3
#    is the save's question; xschem ended; tabs; the Command window was told `Not saved`;
#    RD, R1 in the cell; the autosave file {there, R1, RD}; it can be written; the tab in
#    front after the stop is the FIRST tab, the one the Quit was pressed in (as a Quit that
#    stops always left it: the sentence `Not saved: ...` then stands in the Command window
#    under another tab, and since issue 2197 it names the second tab by its number)}
#   {the second tab: level and sheet, R1, RD, `*`} {the first tab: the same}
#   {a second Quit, Cancel: what was asked; its box is the second tab's; xschem ended}
proc jroad {file ro} {
    reset
    del RD ; upd
    set own [inbak]
    if {$ro} { file attributes $::TBB -permissions 0444 }
    xschem new_schematic create {} $file ; upd
    set ::w1 [cur]
    set ::autosave_failed_said {}
    del R1 ; upd
    set said [string map [list " in [file dirname $file] is " { in * is }] $::autosave_failed_said]
    to .drw
    set n1 [jnum .drw] ; set n2 [jnum $::w1]
    set ::texts {}
    set a [press {yes yes no} {quit_xschem}]
    set t $::texts
    set road [list $a [expr {[lindex $t 0] eq [jbox $n1]}] [expr {[lindex $t 1] eq [jbox $n2]}] \
        [expr {$n1 ne {} && $n2 ne {} && $n1 ne $n2}] \
        [string match {Another tab or window of this xschem has saved 'tb.sch' since this tab read it.*} [lindex $t 2]] \
        $::EXITS [tabs] [expr {[lsearch -exact $::ciw [string map [list @N@ $n2] $::JNOT]] >= 0}] [saved_has $::TB RD] [saved_has $::TB R1] \
        [inbak] [file writable $::TBB] [expr {[cur] eq {.drw}}]]
    to $::w1 ; set second [list [at] [has R1] [has RD] [xschem get modified]]
    to .drw  ; set first  [list [at] [has R1] [has RD] [xschem get modified]]
    set ::texts {}
    set a2 [press {{}} {quit_xschem}]
    set again [list $a2 [expr {[lindex $::texts 0] eq [jbox $n2]}] $::EXITS]
    catch {file attributes $::TBB -permissions 0644}
    xschem set_modify 0 ; catch {to $::w1 ; xschem set_modify 0} ; catch {to .drw}
    return [list $own $said $road $second $first $again]
}
set JROAD [list {unsaved unsaved new} 1 1 1 1 0 2 1 0 1 $INBAK 1 1]
set JWANT [list {1 1 0} {} $JROAD {{0 tb.sch} 0 1 1} {{0 tb.sch} 1 0 0} {unsaved 1 0}]
group J {
    set one [jroad $::TB 0]
    check "A2098-J1 THE JOIN'S ROAD (items A, B, C): one bench in two tabs, RD deleted in the first, R1 in the second, nobody saved; File > Quit Xschem in the first tab, Yes, Yes, No: THE FIRST BOX NAMES THE FIRST TAB and its Yes saves that bench at once; THE SECOND BOX NAMES THE SECOND TAB; its Yes meets the save's question (another tab saved the file); No: the Quit stops, both tabs stay, the cell is as the first tab saved it, AND THE AUTOSAVE FILE HOLDS THE SECOND TAB'S SHEET; a second Quit asks about the second tab alone, by its number" \
        $one $JWANT
    set lnk [file join $scratch jlnk]
    catch {file delete $lnk}
    if {[catch {file link -symbolic $lnk $scratch}]} {
        puts "skip: A2098-J2 A2098-J4 a linked folder could not be made in the scratch folder"
    } else {
        set two [jroad [file join $lnk tb.sch] 0]
        check "A2098-J2 ...UNDER TWO SPELLINGS of the bench's path (the second tab opened it through a linked folder): every answer of that road is the one a single spelling gives" \
            [list [expr {[file join $lnk tb.sch] ne $::TB}] $two] [list 1 $one]
    }
    # the first tab's autosave file read-only: is a read-only file refused to this user at all
    reset ; del RD ; upd
    file attributes $::TBB -permissions 0444
    set priv [file writable $::TBB]
    file attributes $::TBB -permissions 0644
    xschem set_modify 0
    if {$priv} {
        puts "skip: A2098-J3 A2098-J4 a read-only file can be written here (a privileged user)"
    } else {
        set SAID "'tb.sch': the autosave file of this edit could not be written: tb~.sch in * is read-only. This edit and the ones after it are in the window only, and a crash would lose them. $JTABWAY"
        set ro [jroad $::TB 1]
        check "A2098-J3 THE SAME ROAD WITH THE FIRST TAB'S AUTOSAVE FILE READ-ONLY: the second tab's edit says, once, the sentence that speaks of the other tab and its two ways (item B); the Quit's boxes and the save's question are the road's; the first tab's Yes removed the read-only file with its save, and after the No THE AUTOSAVE FILE IS THERE AGAIN, WRITABLE, WITH THE SECOND TAB'S SHEET" \
            $ro [lreplace $JWANT 1 1 $SAID]
        if {[file exists $lnk]} {
            set ro2 [jroad [file join $lnk tb.sch] 1]
            check "A2098-J4 ...AND UNDER TWO SPELLINGS: every answer is the one a single spelling gives (the sentence names the folder as the tab spells it)" $ro2 $ro
        }
    }
    catch {file delete $lnk}
    # item D's door that loads another sheet INTO the window (File > Open with the setting
    # `open_in_new_window` off) reaches the save through its own `save file?`: the rows D
    # below have File > Clear Schematic and a typed load, not this door (R11-A-fix.md,
    # `Part 2: Join`, for D)
    set oinw 0 ; catch {set oinw $::open_in_new_window}
    set ::open_in_new_window 0
    set jlf {} ; catch {set jlf [xschem get actionlog_filename]}
    if {$jlf ne {} && ![file exists $jlf]} { set jlf {} }
    set p [pair] ; set ::loadform 0
    set jn0 [expr {$jlf eq {} ? 0 : [file size $jlf]}]
    set a [press {yes no} {fmenu Open}]
    check "A2098-J5 THE JOIN (items A and D): File > Open in the tab that was told (`save file?` answered Yes, then No at the save's question): the door stopped before its Load form, nothing is opened, the tab stands as it was, and its sheet is in the bench's autosave file again" \
        [list $p $a [stands] $::EXITS [inbak] $::loadform] [list $PAIR {unsaved new} $STANDS 0 $INBAK 0]
    if {$jlf eq {}} {
        puts "skip: A2098-J6 the session log is read only in a session started with --logdir (run_suites.sh --logdir)"
    } else {
        set live {} ; set notes {}
        foreach l [split [string trim [string range [rbin $jlf] $jn0 end]] \n] {
            if {[string match {#=*} $l]} continue
            if {[string index $l 0] eq {#}} { lappend notes $l } elseif {[string match {xschem load*} $l] || [string match {xschem save*} $l]} { lappend live $l }
        }
        check "A2098-J6 ...AND THE SESSION LOG OF THAT PRESS: no live line of an open or a save, and ONE comment says what was not done (live lines; the comments)" \
            [list $live $notes] [list {} {{# not saved, answered No: xschem load}}]
    }
    set ::open_in_new_window $oinw
    xschem set_modify 0 ; to .drw ; xschem set_modify 0
}

# ── D: ONE ROW PER DOOR WHOSE SAVE ASKS ─────────────────────────────────────────────
group D {
    foreach {row name ans script} {
        D1 {File > Save (the toolbar's Save)}            {no}      {save_door}
        D2 {File > Save from the menu}                   {no}      {fmenu Save}
        D3 {Ctrl-s}                                      {no}      {xschem callback [cur] 2 400 300 115 0 0 4}
        D4 {Ctrl-w}                                      {yes no}  {close_schematic_window}
        D5 {the window's close button}                   {yes no}  {main_window_close}
        D6 {File > Clear Schematic (`save file?` answered Yes)} {yes no} {fmenu {Clear Schematic}}
        D7 {a load typed over the window (`save file?` answered Yes)} {yes no} {xschem load $::BLK}
    } {
        set p [pair]
        set a [press $ans $script]
        set want [expr {[llength $ans] == 2 ? {unsaved new} : {new}}]
        check "A2098-$row $name, No at the save's question: the door stopped, the tab stands as it was, and its sheet is in the bench's autosave file again" \
            [list $p $a [stands] $::EXITS [inbak]] [list $PAIR $want $STANDS 0 $INBAK]
        xschem set_modify 0 ; to .drw ; xschem set_modify 0
    }
    set p [pair]
    set a [press {} {save_door}]
    check "A2098-D1x the box closed by its corner (no answer) is a No here too: the file is written" \
        [list $p $a [stands] [inbak]] [list $PAIR new $STANDS $INBAK]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0

    # a tab that only CARRIED the bench (a door's tab that went up to it; the first tab then
    # deleted R1 and saved) holds nothing of its own: its No writes nothing (issue 2097's rule:
    # such a tab does not write its older bench into the autosave file)
    set d8 {}
    foreach {ans script} {
        {no}      {xschem callback [cur] 2 400 300 115 0 0 4}
        {yes no}  {close_schematic_window}
        {yes no}  {quit_xschem}
    } {
        reset ; del RD
        xschem unselect_all ; xschem select instance [idx x1]
        open_sub_schematic ; upd ; set w1 [cur]
        xschem go_back 0 ; upd
        to .drw ; del R1 ; xschem save ; upd ; same_second ; to $w1
        set before [file exists $TBB]
        set a [press $ans $script]
        lappend d8 [list [expr {$w1 ne {.drw}}] $before $a [tabs] [at] [has R1] [has RD] [xschem get modified] $::EXITS [file exists $TBB] [saved_has $TB R1]]
        xschem set_modify 0 ; to .drw ; xschem set_modify 0
    }
    check "A2098-D8 A TAB THAT ONLY CARRIED THE BENCH (the block's tab went up to it; the first tab then deleted R1 and saved) HOLDS NOTHING OF ITS OWN, AND ITS No WRITES NOTHING: Ctrl-s; Ctrl-w, Yes; Quit, Yes; No at the save's question each time: the tab stays on the bench with the sheet it carried (R1 there, RD gone) and its mark, NO autosave file is made (it would hold a bench older than the cell), and the cell is as the first tab saved it" \
        $d8 [list {1 0 new 2 {0 tb.sch} 1 0 1 0 0 0} {1 0 {unsaved new} 2 {0 tb.sch} 1 0 1 0 0 0} {1 0 {unsaved new} 2 {0 tb.sch} 1 0 1 0 0 0}]

    # the way up from a block the other tab saved
    reset
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd ; set w1 [cur]
    set T1 [file mtime $BLK]
    del R1 ; upd
    to .drw ; set dn [down x1] ; del p1 ; set r [xschem save] ; upd ; same_second $BLK $T1
    to $w1
    set before [file exists $BLKB]
    set a [press {yes no} {xschem go_back}]
    check "A2098-D9 THE WAY UP FROM A BLOCK THE OTHER TAB SAVED, Yes, No at the save's question: the tab stays in the block with its sheet and its mark, and the block's autosave file is there again with this tab's sheet (R1 gone, p1 there)" \
        [list [expr {$w1 ne {.drw}}] $dn $r $before $a [at] [has R1] [has p1] [xschem get modified] [file exists $BLKB] [saved_has $BLKB R1] [saved_has $BLKB p1]] \
        [list 1 1 1 0 {unsaved new} {1 blk.sch} 0 1 1 1 0 1]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0 ; xschem go_back 0 ; to $w1
}

# ── O: THE FILE IS THE TAB'S OWN ────────────────────────────────────────────────────
group O {
    set p [pair]
    set a [press {no} {save_door}]
    set dn [down x1] ; upd
    set below [list [at] [file exists $TBB]]
    set up [press {} {xschem go_back}]
    check "A2098-O1 AFTER THE No, THE NEXT WAY DOWN AND UP: the tab goes down (it is not refused: the file is its own) and comes up to its sheet (R1 gone, RD there, marked) with nothing asked" \
        [list $p $a $dn $below $up [at] [has R1] [has RD] [xschem get modified] [inbak]] \
        [list $PAIR new 1 {{1 blk.sch} 1} {} {0 tb.sch} 0 1 1 $INBAK]
    set a [press {no} {close_schematic_window}]
    check "A2098-O2 ...AND ITS CLOSE WITH No (`Save changes before closing?`): the tab is closed, its edit is dropped as the No says, and the autosave file it wrote goes with it: nothing is left beside the cell, which is as the other tab saved it" \
        [list $a [tabs] [file exists $TBB] [saved_has $TB RD] [saved_has $TB R1]] {unsaved 1 0 0 1}
    xschem set_modify 0

    # THE LIMIT (issue 2040's ground: one autosave file for a cell among the tabs): the file a
    # No wrote is this tab's only until the other tab's next edit
    set p [pair]
    set a [press {no} {save_door}]
    set mine [inbak]
    to .drw ; set ::ciw {} ; del V1 ; upd
    set theirs [list [file exists $TBB] [saved_has $TBB V1] [saved_has $TBB R1] [saved_has $TBB RD]]
    set said 0 ; foreach l $::ciw { if {![string match {xschem *} $l]} { incr said } }
    to $::w1
    check "A2098-O3 THE LIMIT: after the No the file holds this tab's sheet ONLY UNTIL THE OTHER TAB'S NEXT EDIT: that edit writes the other tab's sheet under the same name (V1 gone, R1 there, RD gone) and says nothing (the Command window gets no line but the session log's echo of the edit); this tab's sheet (R1 gone, RD there, marked) is in its window alone again" \
        [list $p $a $mine $theirs $said [has R1] [has RD] [xschem get modified]] \
        [list $PAIR new $INBAK {1 0 1 0} 0 0 1 1]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0
}

# ── N: WHAT IS NOT WRITTEN ──────────────────────────────────────────────────────────
group N {
    # another tab's file: the first tab edited again after its save, and its edit wrote the file
    set p [pair]
    to .drw ; del V1 ; upd ; to $w1
    set b0 [rbin $TBB] ; set t0 [file mtime $TBB]
    set a [press {no} {save_door}]
    check "A2098-N1 A FILE THAT IS ANOTHER TAB'S IS NOT WRITTEN OVER: the first tab edited again after its save (its edit wrote the autosave file); No at the question here: that file is byte for byte and time for time what the first tab wrote" \
        [list $p $a [stands] [expr {[rbin $TBB] eq $b0}] [expr {[file mtime $TBB] == $t0}] [saved_has $TBB V1]] \
        [list $PAIR new $STANDS 1 1 0]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0

    # a file this xschem did not write (another xschem on the bench, an earlier session)
    set p [pair]
    wfile $TBB "not a sheet of this xschem"
    set a [press {no} {save_door}]
    check "A2098-N2 NOR A FILE THIS XSCHEM DID NOT WRITE (another xschem on the bench, an earlier session's): it is as it was" \
        [list $p $a [stands] [string trim [rbin $TBB]]] [list $PAIR new $STANDS {not a sheet of this xschem}]
    file delete -force $TBB
    xschem set_modify 0 ; to .drw ; xschem set_modify 0

    set p [pair]
    set ::autosave_backup 0
    set a [press {no} {save_door}]
    set ::autosave_backup 1
    check "A2098-N3 WITH THE AUTOSAVE OFF nothing is written beside the cell" \
        [list $p $a [stands] [file exists $TBB]] [list $PAIR new $STANDS 0]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0

    set p [pair]
    xschem set_modify 0
    set a [press {no} {save_door}]
    check "A2098-N4 A SHEET THAT HOLDS NO EDIT (its mark taken off) writes no autosave file, whatever is asked" \
        [list $p [xschem get modified] [file exists $TBB]] [list $PAIR 0 0]
    to .drw ; xschem set_modify 0

    # something in hand at the No (a symbol being placed, not put down): the save gives it up
    # first (issue 2028) and the write is the way down's, which leaves out what is in hand
    set p [pair]
    set n0 [xschem get instances]
    xschem place_symbol colib/blk.sym
    set inhand [expr {([xschem get ui_state] & 8192) != 0}]
    set a [press {no} {save_door}]
    set infile nofile
    if {[file exists $TBB]} { set infile [expr {[regexp -all -line {^C \{} [rbin $TBB]] - $n0}] }
    check "A2098-N6 A SYMBOL IN HAND AT THE No (being placed, not put down): the autosave file holds the sheet WITHOUT it, and it is not left on the sheet" \
        [list $p $inhand $a $infile [expr {[xschem get instances] - $n0}] [saved_has $TBB R1] [saved_has $TBB RD]] \
        [list $PAIR 1 new 0 0 0 1]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0

    # the write fails: the folder takes no new file
    set p [pair]
    file attributes $scratch -permissions 0555
    if {[file writable $scratch]} {
        puts "skip: A2098-N5 a read-only folder can be written here (a privileged user)"
    } else {
        unset -nocomplain ::autosave_failed_said
        set a [press {no} {save_door}]
        set said [expr {[info exists ::autosave_failed_said] && [string match {*autosave*} $::autosave_failed_said]}]
        set a2 [press {no} {save_door}]
        file attributes $scratch -permissions 0755
        check "A2098-N5 A WRITE THAT FAILS (the folder takes no new file) says the sentence of an edit whose autosave failed, once; the tab stands as it was, and a second No does not say it again" \
            [list $p $a $said [stands] [file exists $TBB] $a2 [llength [lsearch -all -glob $::ciw {*autosave*}]]] \
            [list $PAIR new 1 $STANDS 0 new 0]
    }
    file attributes $scratch -permissions 0755
    xschem set_modify 0 ; to .drw ; xschem set_modify 0
}
}

# ── G: THE WAY UP THAT WAS NOT MADE LEAVES NO LIVE LINE ─────────────────────────────
group G {
    set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
    proc loglines {} {
        set f [open $::LOG r] ; set d [read $f] ; close $f
        set out {}
        foreach l [split [string trimright $d \n] \n] { if {![string match {#=*} $l]} { lappend out $l } }
        return $out
    }
    if {$LOG eq {} || !$GUI} {
        puts "skip: A2098-G1 A2098-G1m A2098-G1k A2098-G2 A2098-G2n A2098-G3 A2098-G4 A2098-G5 the session log is not open on this run, or there is no display (they run with --logdir on the display arm)"
    } else {
        # the session's log replayed by Tools' replay in a FRESH xschem on the bench as saved
        # (bounded: a box or a form that waits is the outcome `waiting`, no file is `nofile`)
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
    puts $f [list $how level [xschem get currsch] sheet [file tail [xschem get schname]] modified [xschem get modified] R1 $r1]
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
            file delete -force $out $pr $rc $ld [file join $::scratch replay.log] $::TBB $::BLKB
            return $r
        }
        set rec [file join [file dirname $LOG] a2098_G_[pid].log]
        # the session: down into the block, R1 deleted there, then Edit > Pop
        foreach {row name prep ans line} {
            G1 {Cancel at the way up's question}
               {}
               {{}}       {# declined: xschem go_back}
            G2 {Yes, then No at `Save anyway?` (the block's file changed since it was read)}
               {set t_ [file mtime $::BLK] ; wfile $::BLK [rbin $::BLK] ; file mtime $::BLK [expr {$t_ + 30}]}
               {yes no}   {# not saved, answered No: xschem go_back}
            G3 {Yes, and the write fails (the block's file cannot be written any more)}
               {file attributes $::BLK -permissions 0444}
               {yes}      {# failed: xschem go_back}
        } {
            reset
            set n0 [llength [loglines]]
            xschem select_at 500 0 ; xschem descend ; upd
            xschem select_at 100 0 ; xschem delete ; upd
            set in [list [at] [has R1] [xschem get modified]]
            eval $prep
            if {$row eq {G3} && [file writable $::BLK]} {
                puts "skip: A2098-G3 a read-only file can be written here (a privileged user)"
                file attributes $::BLK -permissions 0644 ; xschem set_modify 0
                continue
            }
            set a [press $ans {emenu Pop}]
            catch {file attributes $::BLK -permissions 0644}
            set new [lrange [loglines] $n0 end]
            set live [llength [lsearch -all -regexp $new {^xschem go_back}]]
            set kept [list [at] [has R1] [xschem get modified]]
            set fd [open $rec w] ; puts $fd [join $new \n] ; close $fd
            xschem set_modify 0
            reset
            set got [fresh_replay $rec]
            check "A2098-$row Edit > Pop in an edited block, $name: THE WAY UP WAS NOT MADE AND THE SESSION LOG SAYS SO: the tab stays in the block with its edit; the log holds the comment and no live `xschem go_back`; that log replayed in a fresh xschem ends where the session ended (in the block, R1 deleted, marked)" \
                [list $in $kept [expr {[lsearch -exact $new $line] >= 0}] $live $got] \
                [list {{1 blk.sch} 0 1} {{1 blk.sch} 0 1} 1 0 {ended level 1 sheet blk.sch modified 1 R1 0}]
            file delete -force $rec
        }
        # THE JOIN OF ISSUES 2113 AND 2098 (the eleventh round's join J_HAND; go_back(),
        # src/actions.c): the Cancel of G1 with a MOVE IN HAND. The way up gives the move up
        # before its question (door_before_box()), the Cancel keeps the level, the give-up's
        # sentence is said and the comment of issue 2098 is written after it: no live line of
        # the way up and none of a move, so the log given again does not go up and moves nothing
        reset
        set n0 [llength [loglines]]
        xschem select_at 500 0 ; xschem descend ; upd
        xschem select_at 100 0 ; xschem delete ; upd
        xschem unselect_all ; xschem select instance [idx p1]
        set p1at [lrange [xschem instance_coord p1] 2 3]
        xschem callback [cur] 2 400 300 109 0 0 0
        xschem callback [cur] 6 430 320 0 0 0 0 ; xschem callback [cur] 6 460 340 0 0 0 0 ; upd
        set was [expr {([xschem get ui_state] & 32) != 0}]
        set a [press {{}} {emenu Pop}]
        set new [lrange [loglines] $n0 end]
        set live [llength [lsearch -all -regexp $new {^xschem (go_back|move_objects)}]]
        set kept [list [at] [has R1] [xschem get modified] [expr {([xschem get ui_state] & 96) != 0}] \
                      [expr {[lrange [xschem instance_coord p1] 2 3] eq $p1at}]]
        set told [list [llength [lsearch -all -exact $::ciw {Move given up, as Escape does}]] [xschem get statusmsg]]
        set fd [open $rec w] ; puts $fd [join $new \n] ; close $fd
        xschem unselect_all ; xschem set_modify 0
        reset
        set got [fresh_replay $rec]
        check "A2098-G1m (the join of issues 2113 and 2098) Edit > Pop in an edited block WITH A MOVE IN HAND, Cancel: one question; the move is given up (p1 in its place, nothing in hand), the sentence is in the Command window once and stands in the status line; the tab stays in the block with its edit; the log holds the comment and no live line of the way up or of a move; that log replayed in a fresh xschem ends where the session ended (a move was in hand; what was asked; {level, R1, the mark, in hand, p1 in its place}; {the sentence in the Command window, the status line}; the comment; live lines; the replay)" \
            [list $was $a $kept $told [expr {[lsearch -exact $new {# declined: xschem go_back}] >= 0}] $live $got] \
            [list 1 unsaved {{1 blk.sch} 0 1 0 1} {1 {Move given up, as Escape does}} 1 0 {ended level 1 sheet blk.sch modified 1 R1 0}]
        file delete -force $rec
        # Yes, then No at part 1's question (the other tab saved the block): the same comment
        reset
        xschem unselect_all ; xschem select instance [idx x1]
        open_sub_schematic ; upd ; set w1 [cur]
        set T1 [file mtime $::BLK]
        del R1 ; upd
        to .drw ; set dn [down x1] ; del p1 ; xschem save ; upd ; same_second $::BLK $T1
        to $w1
        set n0 [llength [loglines]]
        set a [press {yes no} {emenu Pop}]
        set new [lrange [loglines] $n0 end]
        check "A2098-G2n Edit > Pop in a block THE OTHER TAB SAVED, Yes, then No at `Another tab or window of this xschem has saved ...`: the tab stays in the block with its edit; the log holds the comment `# not saved, answered No: xschem go_back` and no live `xschem go_back`" \
            [list $a [at] [has R1] [xschem get modified] [expr {[lsearch -exact $new {# not saved, answered No: xschem go_back}] >= 0}] [llength [lsearch -all -regexp $new {^xschem go_back}]]] \
            {{unsaved new} {1 blk.sch} 0 1 1 0}
        xschem set_modify 0 ; to .drw ; xschem set_modify 0 ; xschem go_back 0 ; to $w1
        # the same Cancel by the key (Ctrl-e, through the key bindings' own wrapper)
        reset
        set n0 [llength [loglines]]
        xschem select_at 500 0 ; xschem descend ; upd
        xschem select_at 100 0 ; xschem delete ; upd
        set a [press {{}} {xschem callback [cur] 2 400 300 101 0 0 4}]
        set new [lrange [loglines] $n0 end]
        check "A2098-G1k Ctrl-e in an edited block, Cancel: the tab stays in the block with its edit; the log holds the comment and no live `xschem go_back`" \
            [list $a [at] [has R1] [xschem get modified] [expr {[lsearch -exact $new {# declined: xschem go_back}] >= 0}] [llength [lsearch -all -regexp $new {^xschem go_back}]]] \
            {unsaved {1 blk.sch} 0 1 1 0}
        xschem set_modify 0
        # an answer given after another tab came in front (issue 2116's guard)
        reset
        xschem new_schematic create {} $::TB ; upd ; set ::swap_to [cur]
        to .drw
        set n0 [llength [loglines]]
        xschem select_at 500 0 ; xschem descend ; upd
        xschem select_at 100 0 ; xschem delete ; upd
        set a [press {swap:yes} {emenu Pop}]
        set front [expr {[cur] eq $::swap_to}]
        to .drw
        set new [lrange [loglines] $n0 end]
        set live [llength [lsearch -all -regexp $new {^xschem go_back}]]
        set kept [list [at] [has R1] [xschem get modified]]
        set fd [open $rec w] ; puts $fd [join $new \n] ; close $fd
        xschem set_modify 0
        reset
        set got [fresh_replay $rec]
        check "A2098-G4 Edit > Pop in an edited block, Yes given AFTER ANOTHER TAB CAME IN FRONT (issue 2116: nothing is saved or dropped and no level is left): the log holds the comment `# declined: xschem go_back` and no live line; replayed in a fresh xschem it ends in the block with the edit" \
            [list $a $front $kept [expr {[lsearch -exact $new {# declined: xschem go_back}] >= 0}] $live $got] \
            [list unsaved 1 {{1 blk.sch} 0 1} 1 0 {ended level 1 sheet blk.sch modified 1 R1 0}]
        file delete -force $rec
        # the way up that IS made still writes its line
        reset
        set n0 [llength [loglines]]
        xschem select_at 500 0 ; xschem descend ; upd
        xschem select_at 100 0 ; xschem delete ; upd
        set a [press {no} {emenu Pop}]
        set new [lrange [loglines] $n0 end]
        check "A2098-G5 the way up that IS made (No: the block's edit is dropped) writes its live line once and no comment" \
            [list $a [at] [llength [lsearch -all -exact $new {xschem go_back}]] [llength [lsearch -all -glob $new {#*xschem go_back}]]] \
            {unsaved {0 tb.sch} 1 0}
        xschem set_modify 0
    }
}

if {$GUI} { check "A2098-Z1 no background error in the whole run" $::BG {} }
tabs_gone
set ::tabbed_interface $tabs0
reset
xschem set_modify 0
wfile $TB [string trimright $TB0 \n] ; wfile $BLK [string trimright $BLK0 \n]
rename ::exit {} ; rename ::exit_2098 ::exit
finish
