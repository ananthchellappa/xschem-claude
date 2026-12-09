# test_block_tab_closes_without_a_word_2077.tcl -- issue 2077 (doc/claude/issues/2077-*.md;
# the card `ctrl-w-in-a-blocks-tab-asks-about-the-bench-another-tab-still-edits`, answered
# `silent`).
#
# Before: the bench edited, its block opened in a second tab (File > Open selected schematic
# in new window, the Descend form's New tab). Ctrl-w in that tab asked `Schematic "<bench>" has
# unsaved changes.` about a sheet the tab does not show and the first tab is still editing.
# Now the tab closes without a word while another tab still holds the bench with its edits and
# this tab holds nothing of its own above the block (close_without_a_word, src/xschem.tcl;
# carried_levels_release(), src/save.c); in every other case it asks as before.
#
#   T2077-K*  the block's tab closes with no question; the first tab keeps the bench, its `*`
#             and the autosave file (bytes and time), and is asked when IT is closed
#   T2077-K5, K6  the other doors of the tab's close (File > Close schematic, the tab menu's
#             Close): the same condition, no box
#   T2077-L1, L2  the session log after a silent close, replayed, ends on the bench (--logdir)
#   T2077-G*  what must still ask: a tab that went up and came down, a tab that edited the
#             bench, the first tab gone, two block tabs with the first tab gone, the block
#             itself edited; and what never asked: the bench saved meanwhile
#
# The questions are counted through a stand-in for the box `Ask Save`, answered Cancel so that
# the code before the cure leaves the tab standing. Seen red on that code:
# doc/claude/left_1915_batch/receipts/R10-T-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name block_tab_closes_2077
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set BLK [file join $scratch blk.sch]
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
# the bench's autosave file as it is on the disk: its bytes and the time it was written
proc bak {} {
    if {![file exists $::TBB]} { return nofile }
    return [list [rbin $::TBB] [exec stat -c %y $::TBB]]
}
# every question of a close is counted and answered with ::answer ({} is Cancel)
set ::asked {} ; set ::answer {}
if {[llength [info commands ::ask_save]]} { rename ::ask_save ::ask_save_2077 }
proc ::ask_save {args} { lappend ::asked [lindex $args 0] ; return $::answer }
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2077
        proc $b {args} { incr ::boxes ; return cancel }
    }
}
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_2077 }
proc ciw_echo {args} { return }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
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
}
# the bench edited in the first tab, its block opened in a second tab by `door`
# (menu: File > Open selected schematic in new window; form: the Descend form's New tab).
# Leaves the block's tab in front; answers {first tab, block's tab, the door's answer}.
proc open_block_tab {door} {
    fresh
    del RD
    set w0 [cur]
    xschem unselect_all ; xschem select instance [idx x1]
    if {$door eq {form}} {
        set r [hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit]
    } else {
        set r [open_sub_schematic]
    }
    upd
    return [list $w0 [cur] $r]
}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

group K {
    foreach {row door name} {
        K1 menu {File > Open selected schematic in new window}
        K3 form {the Descend form's New tab}
    } {
        lassign [open_block_tab $door] w0 w1 r
        set n1 [xschem get ntabs]
        set here [list $r [expr {$w1 ne $w0}] [at] [xschem get modified]]
        set f1 [bak]
        set ::asked {} ; set ::answer {} ; set ::boxes 0
        close_schematic_window ; upd
        check "T2077-$row THE BENCH EDITED, ITS BLOCK OPENED IN A SECOND TAB BY $name, CTRL-W IN THAT TAB: no question and no box; the tab is closed; the first tab is in front on the bench with its `*` and its edit; the autosave file's bytes and time as they were ({the door's answer, a new tab, level and sheet, edited} before; questions; boxes; tabs closed; in front; level and sheet; `*`; RD on the sheet; the file as it was)" \
            [list $here [llength $::asked] $::boxes [expr {$n1 - [xschem get ntabs]}] [expr {[cur] eq $w0}] [at] \
                  [xschem get modified] [has RD] [expr {[bak] eq $f1}]] \
            [list {1 1 {1 blk.sch} 0} 0 0 1 1 {0 tb.sch} 1 0 1]
        # the user's next actions in the first tab: an edit, the way down and back up, Ctrl-w
        if {[cur] ne $w0} { tabs_gone $w0 }
        del R1
        set down [down x1] ; set lvl [xschem get currsch]
        xschem go_back 0 ; upd
        set ::asked {} ; set ::answer {}
        close_schematic_window ; upd
        check "T2077-[string map {K1 K2 K3 K4} $row] ...AND THE FIRST TAB GOES ON: its next edit is in the autosave file with the first one, its way down and back up keeps both, and Ctrl-w there asks about the bench (Cancel: all stays) ({RD, R1} lines in the file; went down, level; back on; `*`; RD, R1 on the sheet; questions; about; still open on)" \
            [list [list [infile {name=RD\M}] [infile {name=R1\M}]] [list $down $lvl] [at] [xschem get modified] \
                  [list [has RD] [has R1]] [llength $::asked] \
                  [regexp {^Schematic "tb\.sch" has unsaved changes\.} [lindex $::asked 0]] [at]] \
            [list {0 0} {1 1} {0 tb.sch} 1 {0 0} 1 1 {0 tb.sch}]
        tabs_gone $w0
    }

    # the other doors of the tab's close run `xschem exit`: File > Close schematic (the File
    # menu's own command) and the tab menu's Close. The engine's box is asked with a display only
    if {!$GUI} {
        puts "skip: T2077-K5 T2077-K6 the box `UNSAVED data: want to exit?` is asked only with a display"
    } else {
        foreach {row how name} {
            K5 menu {File > Close schematic (the File menu's own command)}
            K6 tabmenu {the tab menu's Close}
        } {
            lassign [open_block_tab menu] w0 w1 r
            set n1 [xschem get ntabs]
            set f1 [bak]
            set ::asked {} ; set ::answer {} ; set ::boxes 0
            if {$how eq {menu}} {
                set rc [catch {menu_action_logged {xschem exit}} e]
            } else {
                set tb {}
                foreach b [winfo children .tabs] {
                    if {![catch {$b cget -command} c] && [lindex $c 3] eq $w1} { set tb $b }
                }
                set rc [catch {tab_ctx_cmd $tb close} e]
            }
            update
            catch {xschem new_schematic switch $w0} ; update
            check "T2077-$row THE SAME STATE, $name IN THE BLOCK'S TAB: no box and no question; the tab is closed; the first tab keeps the bench with its `*` and its edit, and the autosave file's bytes and time are as they were (raised; boxes; questions; tabs closed; the first tab: level and sheet, `*`, RD on the sheet; the file as it was)" \
                [list $rc $::boxes [llength $::asked] [expr {$n1 - [xschem get ntabs]}] [at] [xschem get modified] [has RD] \
                      [expr {[bak] eq $f1}]] \
                [list 0 0 0 1 {0 tb.sch} 1 0 1]
            tabs_gone $w0
        }
    }
}

# THE SESSION LOG AFTER A SILENT CLOSE REPLAYS TO WHERE THE SESSION ENDED. The door writes the
# way down into the log (`xschem descend -inst x1`; the making of its tab is not in the log),
# and a close that asks walks the tab up and writes each `xschem go_back 0` before the
# destroy line. The silent close walks nothing, so it writes those lines itself
# (carried_levels_release(), src/save.c): a replay of the log on the bench as saved (Tools >
# Replay action log...: replay_action_log) then ends on the bench with the edit, as the
# session did, and not inside the block. Needs the action log open (--logdir).
group L {
    set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
    proc loglines {} { set f [open $::LOG r] ; set d [read $f] ; close $f ; return [split [string trimright $d \n] \n] }
    if {$LOG eq {}} {
        puts "skip: T2077-L1 T2077-L2 the session log is not open on this run (they run with --logdir)"
    } else {
        foreach {row how name} {
            L1 key {Ctrl-w}
            L2 menu {File > Close schematic (the File menu's own command)}
        } {
            if {$how eq {menu} && !$GUI} {
                puts "skip: T2077-L2 File > Close schematic asks its box, and is silent, only with a display"
                continue
            }
            fresh
            set w0 [cur]
            set n0 [llength [loglines]]
            # the card's session, with the commands a hand's clicks run: the edit, the door, the close
            xschem select_at 350 0
            set picked [lindex [xschem selected_set] 0]
            xschem delete
            xschem select_at 500 0
            lappend picked [lindex [xschem selected_set] 0]
            set r [open_sub_schematic] ; upd
            set n1 [xschem get ntabs]
            set ::asked {} ; set ::answer {} ; set ::boxes 0
            if {$how eq {key}} { close_schematic_window } else { catch {menu_action_logged {xschem exit}} }
            upd
            set ended [list [expr {$n1 - [xschem get ntabs]}] [llength $::asked] $::boxes [at] [xschem get modified] [has RD]]
            set new [lrange [loglines] $n0 end]
            set up [lsearch -exact $new {xschem go_back 0}]
            set gone [lsearch -glob $new {xschem new_schematic destroy *}]
            set rec [file join [file dirname $LOG] t2077_${row}_[pid].log]
            set fd [open $rec w] ; puts $fd [join $new \n] ; close $fd
            # the bench as saved again, in one tab; then the session's log is replayed
            tabs_gone $w0
            fresh
            set saved [list [at] [xschem get modified] [has RD]]
            set rc [catch {replay_action_log $rec} e] ; upd
            if {$rc} { puts "note: the replay raised: [string range $e 0 200]" }
            check "T2077-$row THE SESSION OF THE CARD CLOSED BY $name, ITS LOG REPLAYED ON THE BENCH AS SAVED: the replay ends where the session ended, on the bench at level 0 with the edit, and not inside the block ({the devices picked}; the door; the session's end: {tabs closed, questions, boxes, level and sheet, `*`, RD on the sheet}; the log holds the way up, and before the destroy line; the bench as saved before the replay; the replay raised; after the replay: level and sheet, `*`, RD on the sheet)" \
                [list $picked $r $ended [list [expr {$up >= 0}] [expr {$up >= 0 && $gone > $up}]] $saved $rc \
                      [at] [xschem get modified] [has RD]] \
                [list {RD x1} 1 {1 0 0 {0 tb.sch} 1 0} {1 1} {{0 tb.sch} 0 1} 0 {0 tb.sch} 1 0]
            file delete -force $rec
            set g 0
            while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
            xschem set_modify 0
            tabs_gone $w0
        }
    }
}

group G {
    # the tab went up to the bench and came down again, with nothing edited there.
    # G1 AND G1n TURNED AT THE FOLLOW-UP OF THE JOIN (this issue's Open 1, answered by this
    # issue's own rule: Ctrl-w in a block's tab is silent while another tab holds the bench
    # with its edits). They expected ONE question about the bench (G1: Cancel leaves the tab;
    # G1n: No closes it). The way up takes this issue's mark off, so the rule could not be
    # applied there; issue 2040's mark (sch_backup_tab[]: 3) and what the way down notes of
    # the sheet it leaves (level_backup_note(), src/save.c) tell that the tab only carried
    # the bench and did not edit it: carried_level() leaves it out of the close's questions.
    # The answers stay armed (Cancel, No, Yes): none is taken.
    lassign [open_block_tab menu] w0 w1 r
    xschem go_back 0 ; upd
    set up [list [at] [xschem get modified]]
    set d [down x1]
    set n1 [xschem get ntabs]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G1 THE BLOCK'S TAB WENT UP TO THE BENCH AND DOWN AGAIN, NOTHING EDITED THERE, CTRL-W: no question; the tab is closed and the first tab is in front on the bench ({on the bench, `*`} while up; down; questions; tabs closed; in front: the first tab; level and sheet)" \
        [list $up $d [llength $::asked] [expr {$n1 - [xschem get ntabs]}] [expr {[cur] eq $w0}] [at]] \
        [list {{0 tb.sch} 1} 1 0 1 1 {0 tb.sch}]
    tabs_gone $w0

    # ...with No armed: nothing is asked either; the first tab's edit and its autosave file stay
    lassign [open_block_tab menu] w0 w1 r
    xschem go_back 0 ; upd
    set d [down x1]
    set n1 [xschem get ntabs]
    set f1 [lindex [bak] 0]
    set ::asked {} ; set ::answer no
    close_schematic_window ; upd
    catch {xschem new_schematic switch $w0} ; upd
    check "T2077-G1n THE SAME STATE, No ARMED: nothing is asked; the tab closes, and the first tab keeps the bench with its `*`, its edit and its autosave file (down; questions; tabs closed; the first tab: level and sheet, `*`, RD on the sheet; the autosave file there with the same bytes; the saved cell still holds RD)" \
        [list $d [llength $::asked] [expr {$n1 - [xschem get ntabs]}] [at] [xschem get modified] [has RD] \
              [expr {[lindex [bak] 0] eq $f1}] [regexp -all -line {name=RD\M} [rbin $TB]]] \
        [list 1 0 1 {0 tb.sch} 1 0 1 1]
    tabs_gone $w0

    # ...with Yes armed, the answer that wrote the bench from this tab and removed the autosave
    # file the first tab relies on: nothing is asked, nothing is written, nothing is removed,
    # and the bench is asked about where its edit is held, at the first tab's own close
    lassign [open_block_tab menu] w0 w1 r
    xschem go_back 0 ; upd
    set d [down x1]
    set n1 [xschem get ntabs]
    set f1 [bak]
    set tb0 [rbin $TB]
    set ::asked {} ; set ::answer yes ; set ::boxes 0
    close_schematic_window ; upd
    set closed [list [llength $::asked] $::boxes [expr {$n1 - [xschem get ntabs]}]]
    catch {xschem new_schematic switch $w0} ; upd
    set first [list [at] [xschem get modified] [has RD] [expr {[bak] eq $f1}] [expr {[rbin $TB] eq $tb0}]]
    set n0 [xschem get ntabs]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G1s AFTER THAT SILENT CLOSE (Yes was armed): the first tab's autosave file is there with the same bytes and time, the first tab reads `*` with its edit, the cell's file is byte for byte what it was, and the first tab's OWN Ctrl-w asks about the bench ({questions, boxes, tabs closed} at the block tab's close; the first tab: {level and sheet, `*`, RD on the sheet, the autosave file as it was, the cell's file as it was}; its own Ctrl-w: {questions, about the bench, tabs closed (Cancel)})" \
        [list $d $closed $first [list [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {$n0 - [xschem get ntabs]}]]] \
        [list 1 {0 0 1} {{0 tb.sch} 1 0 1 1} {1 1 0}]
    tabs_gone $w0
    # the cell's file as the fixture wrote it, whatever that close did (on the code before the
    # follow-up it was written here, and the rows below would have started from another bench)
    xschem set_modify 0
    wfile $TB [string trimright $TB0 \n]

    # THE SAFE SIDE (a guard): the bench EDITED in the block's tab while it was up. That tab
    # holds an edit of its own on the bench, so its close still asks; Cancel leaves the tab,
    # No closes it, and both leave the first tab its `*`, its sheet and an autosave file
    lassign [open_block_tab menu] w0 w1 r
    xschem go_back 0 ; upd
    del R1
    set d [down x1]
    set tb0 [rbin $TB]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    set can [list [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {[cur] eq $w1}] [at]]
    to $w0
    lappend can [xschem get modified] [file exists $TBB]
    to $w1
    set n1 [xschem get ntabs]
    set ::asked {} ; set ::answer no
    close_schematic_window ; upd
    set no [list [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {$n1 - [xschem get ntabs]}]]
    catch {xschem new_schematic switch $w0} ; upd
    check "T2077-G2n THE BLOCK'S TAB WENT UP, EDITED THE BENCH (R1 deleted) AND CAME DOWN: its close STILL ASKS about the bench; Cancel leaves the tab and No closes it, and after each the first tab has its `*` and an autosave file; the first tab's sheet is its own (RD gone, R1 there) and the cell's file is as it was (down; Cancel: {questions, about the bench, in front: the block's tab, level and sheet, the first tab `*`, an autosave file}; No: {questions, about the bench, tabs closed}; the first tab: {level and sheet, `*`, RD, R1, an autosave file, the cell's file as it was})" \
        [list $d $can $no [list [at] [xschem get modified] [has RD] [has R1] [file exists $TBB] [expr {[rbin $TB] eq $tb0}]]] \
        [list 1 {1 1 1 {1 blk.sch} 1 1} {1 1 1} {{0 tb.sch} 1 0 1 1 1}]
    tabs_gone $w0

    # THE SAFE SIDE (a guard), the road where issue 2040's mark alone cannot tell: the FIRST
    # tab edited the bench and went down into the block itself; the door's tab then went up
    # and took that bench from the file, byte for byte, which puts the mark 3 on the first
    # tab's bench from outside (level_backup_taken(), src/save.c). The first tab DID edit
    # the bench: its close asks about it, as before
    lassign [open_block_tab menu] w0 w1 r
    to $w0
    set d [down x1]
    to $w1
    xschem go_back 0 ; upd
    set up [list [at] [xschem get modified]]
    to $w0
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G1c THE FIRST TAB EDITED THE BENCH AND WENT DOWN ITSELF, THE DOOR'S TAB THEN WENT UP TO THAT BENCH: Ctrl-w in the FIRST tab, inside the block, still asks about the bench it edited; Cancel leaves it (the first tab down; the door's tab: {on the bench, `*`}; questions; about the bench; in front: the first tab, one level down)" \
        [list $d $up [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {[cur] eq $w0}] [at]] \
        [list 1 {{0 tb.sch} 1} 1 1 1 {1 blk.sch}]
    foreach {w name} [xschem tab_list] {
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
    }
    catch {xschem new_schematic switch $w0} ; upd
    tabs_gone $w0

    # the tab went up, edited the bench and came down: it asks
    lassign [open_block_tab menu] w0 w1 r
    xschem go_back 0 ; upd
    del R1
    set d [down x1]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G2 THE BLOCK'S TAB WENT UP, EDITED THE BENCH AND CAME DOWN, CTRL-W THERE: asked about the bench; Cancel leaves the tab (down; questions; about the bench; in front: the block's tab)" \
        [list $d [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {[cur] eq $w1}]] {1 1 1 1}
    tabs_gone $w0

    # the first tab is closed first (No for the bench): the block's tab then asks, as before
    lassign [open_block_tab menu] w0 w1 r
    to $w0
    set n0 [xschem get ntabs]
    set ::asked {} ; set ::answer no
    close_schematic_window ; upd
    set first [list [llength $::asked] [expr {$n0 - [xschem get ntabs]}] [file exists $TBB]]
    set blk [list [at] [xschem get modified]]
    set wb [cur]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G3 THE FIRST TAB CLOSED FIRST (No for the bench), THEN CTRL-W IN THE BLOCK'S TAB: it asks about the bench, as before; Cancel leaves it ({questions, tabs closed, the autosave file still there} at the first tab's close; the tab left: {level and sheet, edited}; questions; about the bench; still there, one level down)" \
        [list $first $blk [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {[cur] eq $wb}] [at]] \
        [list {1 1 1} {{1 blk.sch} 0} 1 1 1 {1 blk.sch}]
    # what is left is taken down: the window goes up, its bench is given up
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    set w0 [cur]
    tabs_gone $w0

    # two tabs on the block, the first tab closed with No: neither vouches for the other
    lassign [open_block_tab menu] w0 w1 r
    to $w0
    xschem unselect_all ; xschem select instance [idx x1]
    set r2 [open_sub_schematic] ; upd
    set w2 [cur]
    to $w0
    set ::asked {} ; set ::answer no
    close_schematic_window ; upd
    set wb [cur]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G4 TWO TABS ON THE BLOCK, THE FIRST TAB CLOSED WITH No, CTRL-W IN ONE OF THEM: it asks about the bench (two tabs a door opened do not stand for the tab that held the edit) ({the second door's answer, a third tab}; the tab in front: {level and sheet}; questions; about the bench; still there)" \
        [list [list $r2 [expr {$w2 ne $w1 && $w2 ne $w0}]] [at] [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {[cur] eq $wb}]] \
        [list {1 1} {1 blk.sch} 1 1 1]
    foreach {w name} [xschem tab_list] {
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
    }
    set w0 [cur]
    tabs_gone $w0

    # the block itself edited in its tab: asked, as before
    lassign [open_block_tab menu] w0 w1 r
    del R1
    set ed [list [at] [xschem get modified]]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G5 THE BLOCK ITSELF EDITED IN ITS TAB, CTRL-W THERE: asked, as before; Cancel leaves the tab ({level and sheet, edited}; a question was put; in front: the block's tab, edited)" \
        [list $ed [expr {[llength $::asked] >= 1}] [expr {[cur] eq $w1}] [xschem get modified]] \
        [list {{1 blk.sch} 1} 1 1 1]
    tabs_gone $w0
    foreach p [glob -nocomplain -directory $scratch blk~*] { file delete -force $p }

    # ...and No at the question: the block's edit is dropped, the first tab's bench stays.
    # TURNED AT THE JOIN WITH ISSUE 2050 (the close button on a tab asks as Ctrl-w does, one
    # box for each sheet of hierarchy_unsaved_sheets): this row expected TWO questions, about
    # the block and then about the bench. The bench is nothing of this tab's own and the first
    # tab still holds it with its edit, so by this issue's rule it is not asked about here
    # either (hierarchy_level_carried, src/xschem.tcl; carried_level(), src/save.c): ONE
    # question, about the block.
    lassign [open_block_tab menu] w0 w1 r
    del R1
    set n1 [xschem get ntabs]
    set f1 [lindex [bak] 0]
    set blk0 [rbin $BLK]
    set ::asked {} ; set ::answer no
    close_schematic_window ; upd
    catch {xschem new_schematic switch $w0} ; upd
    check "T2077-G5n THE SAME STATE, No AT THE QUESTION: ONE question, about the block, none about the bench the first tab still edits; the tab closes and the block's edit is dropped, as answered; the first tab keeps the bench with its `*`, its edit and its autosave file (questions; about the block; tabs closed; the first tab: level and sheet, `*`, RD on the sheet; the bench's autosave file there with the same bytes; the block's file as it was; an autosave file of the block left)" \
        [list [llength $::asked] [regexp {"blk\.sch"} [lindex $::asked 0]] [expr {$n1 - [xschem get ntabs]}] [at] \
              [xschem get modified] [has RD] [expr {[lindex [bak] 0] eq $f1}] [expr {[rbin $BLK] eq $blk0}] \
              [llength [glob -nocomplain -directory $scratch blk~*]]] \
        [list 1 1 1 {0 tb.sch} 1 0 1 1 0]
    tabs_gone $w0
    foreach p [glob -nocomplain -directory $scratch blk~*] { file delete -force $p }

    # ...and Yes (the join's row; the second reader's F3 of this item, second half, and point 6
    # of item J's reader): Yes saved the block, a second question came about the bench, and Yes
    # there wrote the bench's file from this tab and removed the autosave file the first tab
    # relies on, the first tab still `*`. Now the one question is about the block: the block
    # is saved, the tab closes, and the bench's file, the first tab's edit, its `*` and its
    # autosave file (bytes and time) are as they were.
    lassign [open_block_tab menu] w0 w1 r
    del R1
    set n1 [xschem get ntabs]
    set f1 [bak]
    set tb0 [rbin $TB]
    set blk0 [rbin $BLK]
    set ::asked {} ; set ::answer yes ; set ::boxes 0
    close_schematic_window ; upd
    catch {xschem new_schematic switch $w0} ; upd
    check "T2077-G5y THE SAME STATE, Yes: ONE question, about the block; the block is saved without R1 and the tab closes; NOTHING of the bench is written or removed: its file as it was, the first tab on it with its `*` and its edit, the autosave file there with the same bytes and time (questions; about the block; boxes; tabs closed; the block's file changed, R1 in it; the bench's file as it was; the first tab: level and sheet, `*`, RD on the sheet; the autosave file as it was)" \
        [list [llength $::asked] [regexp {"blk\.sch"} [lindex $::asked 0]] $::boxes [expr {$n1 - [xschem get ntabs]}] \
              [list [expr {[rbin $BLK] ne $blk0}] [regexp {name=R1\M} [rbin $BLK]]] [expr {[rbin $TB] eq $tb0}] \
              [at] [xschem get modified] [has RD] [expr {[bak] eq $f1}]] \
        [list 1 1 0 1 {1 0} 1 {0 tb.sch} 1 0 1]
    tabs_gone $w0
    wfile $BLK [string trimright $blk0 \n]
    foreach p [glob -nocomplain -directory $scratch blk~*] { file delete -force $p }

    # the bench saved in the first tab meanwhile: nothing is unsaved, nothing was ever asked
    lassign [open_block_tab menu] w0 w1 r
    to $w0
    set rs [catch {xschem save}]
    to $w1
    set n1 [xschem get ntabs]
    set ::asked {} ; set ::answer {}
    close_schematic_window ; upd
    check "T2077-G6 THE BENCH SAVED IN THE FIRST TAB MEANWHILE, CTRL-W IN THE BLOCK'S TAB: nothing is asked and the tab closes, as before (saved; the autosave file; questions; tabs closed; in front: the first tab)" \
        [list $rs [file exists $TBB] [llength $::asked] [expr {$n1 - [xschem get ntabs]}] [expr {[cur] eq $w0}]] \
        {0 0 0 1 1}
    tabs_gone $w0
    xschem set_modify 0
    wfile $TB [string trimright $TB0 \n]
    if {$GUI} { check "T2077-G9 NOTHING RAISED IN THE BACKGROUND" $::BG {} }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
