# test_close_entries_follow_ctrl_w_2107.tcl -- issue 2107: in a block's tab, File > `Close
# schematic` and the tab menu's `Close tab` follow Ctrl-w's rule in the two states that were
# left.
#
# The user's answer of 9 December 2026 (card `file-close-schematic-and-the-tab-menus-close-
# ask-differently-from-ctrl-w-in-a-blocks-tab`, `same`): "The two entries follow the key's
# rule in these two states too."
#
# The rule (issue 2077): a close does not ask about a sheet above that this tab only carries
# while another tab still holds it with its edits. The two entries ask with the engine's box
# `<cells>: UNSAVED data: want to exit?` (OK, Cancel), and that stays their box.
#
#   S1  the block's tab went up to the bench and came down again, nothing edited: each entry
#       closes the tab with no box (it asked `tb.sch: UNSAVED data: want to exit?`). The first
#       tab keeps the bench, its `*`, its edit and its autosave file (bytes and time), and is
#       asked about the bench at ITS close.
#   S2  the block edited in its tab: the box names the block alone (it named `blk.sch,
#       tb.sch`). Cancel leaves all; OK closes the tab and drops the block's edit, as that box
#       always did; nothing of the bench is written or removed.
#   S3  both at once: up and down, then the block edited: the box names the block alone.
#   S4  the block edited and saved first (File > Save), then the entry: no box.
#   G   what must still name the bench: the tab edited the bench itself; the first tab is gone;
#       and a tab on the bench, edited, is asked about as before.
#   L   the session log after the silent close of S1, replayed, ends on the bench (--logdir).
#
# Every row needs a display: the engine's box is asked only with one.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name close_entries_follow_ctrl_w_2107
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set BLK [file join $scratch blk.sch]
set BLK0 [rbin $BLK]
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
# the bench's autosave file as it is on the disk: its bytes and the time it was written
proc bak {} {
    if {![file exists $::TBB]} { return nofile }
    return [list [rbin $::TBB] [exec stat -c %y $::TBB]]
}
# `Ask Save` is counted and answered with ::answer ({} is Cancel); the engine's box is
# recorded with its words and answered with ::boxanswer (ok, cancel)
set ::asked {} ; set ::answer {}
if {[llength [info commands ::ask_save]]} { rename ::ask_save ::ask_save_2107 }
proc ::ask_save {args} { lappend ::asked [lindex $args 0] ; return $::answer }
set ::boxes {} ; set ::boxanswer cancel
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} { rename $b ${b}_2107 }
}
proc tk_messageBox {args} {
    set m {} ; catch {set m [dict get $args -message]}
    lappend ::boxes $m
    return $::boxanswer
}
proc alert_ {args} { lappend ::boxes "alert: [lindex $args 0]" ; return }
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_2107 }
proc ciw_echo {args} { return }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
# every tab but $w0 is closed with nothing asked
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
# the bench edited in the first tab (RD deleted), its block opened in a second tab by File >
# Open selected schematic in new window. Leaves the block's tab in front.
proc open_block_tab {} {
    fresh
    del RD
    set w0 [cur]
    xschem unselect_all ; xschem select instance [idx x1]
    set r [open_sub_schematic]
    upd
    return [list $w0 [cur] $r]
}
# one of the two entries, pressed in the tab `w`
proc entry {how w} {
    if {$how eq {menu}} {
        return [catch {.menubar.file invoke {Close schematic}} e]
    }
    set tb {}
    foreach b [winfo children .tabs] {
        if {![catch {$b cget -command} c] && [lindex $c 3] eq $w} { set tb $b }
    }
    return [catch {tab_ctx_cmd $tb close} e]
}
proc blk_restore {} {
    foreach p [glob -nocomplain -directory $::scratch blk~*] { file delete -force $p }
    wfile $::BLK [string trimright $::BLK0 \n]
}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

if {!$GUI} {
    puts "skip: C2107-S1 C2107-S2 C2107-S3 C2107-S4 C2107-G1 C2107-G2 C2107-G3 C2107-L1 the engine's box `UNSAVED data: want to exit?` is asked only with a display"
} else {

group S1 {
    foreach {how name} {menu {File > Close schematic} tabmenu {the tab menu's Close tab}} {
        lassign [open_block_tab] w0 w1 r
        xschem go_back 0 ; upd
        set up [list [at] [xschem get modified]]
        set d [down x1]
        set n1 [xschem get ntabs]
        set f1 [bak] ; set tb0 [rbin $TB]
        set ::asked {} ; set ::boxes {} ; set ::boxanswer ok
        set rc [entry $how $w1] ; update
        set closed [list $rc $::boxes [llength $::asked] [expr {$n1 - [xschem get ntabs]}]]
        catch {xschem new_schematic switch $w0} ; update
        check "C2107-S1 THE BLOCK'S TAB WENT UP TO THE BENCH AND DOWN AGAIN, NOTHING EDITED THERE, $name: NO BOX and no question; the tab is closed; the first tab keeps the bench with its `*` and its edit, the autosave file's bytes and time and the cell's file are as they were ({on the bench, `*`} while up; down; {raised, boxes, questions, tabs closed}; the first tab: level and sheet, `*`, RD on the sheet; the autosave file as it was; the cell's file as it was)" \
            [list $up $d $closed [at] [xschem get modified] [has RD] [expr {[bak] eq $f1}] [expr {[rbin $TB] eq $tb0}]] \
            [list {{0 tb.sch} 1} 1 {0 {} 0 1} {0 tb.sch} 1 0 1 1]
        set n0 [xschem get ntabs]
        set ::asked {} ; set ::answer {}
        close_schematic_window ; upd
        check "C2107-S1 ...and the bench is asked about where its edit is held: the first tab's own Ctrl-w asks about it (Cancel: all stays) (questions; about the bench; tabs closed; `*`)" \
            [list [llength $::asked] [regexp {"tb\.sch"} [lindex $::asked 0]] [expr {$n0 - [xschem get ntabs]}] [xschem get modified]] {1 1 0 1}
        tabs_gone $w0
    }
}

group S2 {
    foreach {how name} {menu {File > Close schematic} tabmenu {the tab menu's Close tab}} {
        # Cancel
        lassign [open_block_tab] w0 w1 r
        del R1
        set f1 [bak] ; set tb0 [rbin $TB]
        set n1 [xschem get ntabs]
        set ::asked {} ; set ::boxes {} ; set ::boxanswer cancel
        set rc [entry $how $w1] ; update
        set can [list $rc $::boxes [expr {$n1 - [xschem get ntabs]}] [expr {[cur] eq $w1}] [at] [xschem get modified] [has R1]]
        # the tab's Ctrl-w afterwards still asks about the block alone
        set ::asked {} ; set ::answer {}
        close_schematic_window ; upd
        lappend can [llength $::asked] [regexp {"blk\.sch"} [lindex $::asked 0]]
        to $w0
        check "C2107-S2 THE BLOCK EDITED IN ITS TAB (R1 deleted), $name, Cancel: ONE box, and it names the block alone; the tab stays in the block with its edit, and its Ctrl-w afterwards asks one question, about the block; the first tab keeps the bench with its `*`, its edit and its autosave file (bytes and time), the cell's file is as it was ({raised, the box, tabs closed, in front: the block's tab, level and sheet, `*`, R1 on the sheet, Ctrl-w's questions, about the block}; the first tab: level and sheet, `*`, RD; the autosave file as it was; the cell's file as it was)" \
            [list $can [at] [xschem get modified] [has RD] [expr {[bak] eq $f1}] [expr {[rbin $TB] eq $tb0}]] \
            [list [list 0 [list {blk.sch: UNSAVED data: want to exit?}] 0 1 {1 blk.sch} 1 0 1 1] {0 tb.sch} 1 0 1 1]
        tabs_gone $w0
        blk_restore

        # OK
        lassign [open_block_tab] w0 w1 r
        del R1
        set f1 [bak] ; set tb0 [rbin $TB]
        set n1 [xschem get ntabs]
        set ::asked {} ; set ::boxes {} ; set ::boxanswer ok
        set rc [entry $how $w1] ; update
        set ok [list $rc $::boxes [expr {$n1 - [xschem get ntabs]}]]
        catch {xschem new_schematic switch $w0} ; update
        check "C2107-S2 THE SAME STATE, $name, OK: the one box names the block alone; the tab closes and the block's edit is dropped, as that box always did (the block's file as it was, no autosave file of the block left); NOTHING of the bench is written or removed: its file as it was, the first tab on it with its `*` and its edit, the autosave file with the same bytes and time ({raised, the box, tabs closed}; the block's file as it was; autosave files of the block; the first tab: level and sheet, `*`, RD; the autosave file as it was; the cell's file as it was)" \
            [list $ok [expr {[rbin $BLK] eq $BLK0}] [llength [glob -nocomplain -directory $scratch blk~*]] \
                  [at] [xschem get modified] [has RD] [expr {[bak] eq $f1}] [expr {[rbin $TB] eq $tb0}]] \
            [list [list 0 [list {blk.sch: UNSAVED data: want to exit?}] 1] 1 0 {0 tb.sch} 1 0 1 1]
        tabs_gone $w0
        blk_restore
    }
}

group S4 {
    # the cure the box's limit names: File > Save in the block's tab first, then the entry
    lassign [open_block_tab] w0 w1 r
    del R1
    set f1 [bak] ; set tb0 [rbin $TB]
    set sv [catch {xschem save} e]
    set n1 [xschem get ntabs]
    set ::asked {} ; set ::boxes {} ; set ::boxanswer cancel
    set rc [entry menu $w1] ; update
    set closed [list $sv $rc $::boxes [expr {$n1 - [xschem get ntabs]}]]
    catch {xschem new_schematic switch $w0} ; update
    check "C2107-S4 THE BLOCK EDITED AND SAVED IN ITS TAB (File > Save), THEN File > Close schematic: no box; the tab is closed; the block's file holds the edit (no R1); the first tab keeps the bench with its `*`, its edit and its autosave file, the bench's file is as it was ({the save raised, the entry raised, boxes, tabs closed}; R1 in the block's file; the first tab: level and sheet, `*`, RD; the autosave file as it was; the bench's file as it was)" \
        [list $closed [regexp {name=R1\M} [rbin $BLK]] [at] [xschem get modified] [has RD] [expr {[bak] eq $f1}] [expr {[rbin $TB] eq $tb0}]] \
        [list {0 0 {} 1} 0 {0 tb.sch} 1 0 1 1]
    tabs_gone $w0
    blk_restore
}

group S3 {
    lassign [open_block_tab] w0 w1 r
    xschem go_back 0 ; upd
    set d [down x1]
    del R1
    set f1 [bak]
    set n1 [xschem get ntabs]
    set ::asked {} ; set ::boxes {} ; set ::boxanswer cancel
    set rc [entry menu $w1] ; update
    check "C2107-S3 UP AND DOWN, THEN THE BLOCK EDITED, File > Close schematic, Cancel: one box, about the block alone; the tab stays; the bench's autosave file is as it was (down; raised; the box; tabs closed; in front: the block's tab, edited; the autosave file as it was)" \
        [list $d $rc $::boxes [expr {$n1 - [xschem get ntabs]}] [expr {[cur] eq $w1}] [xschem get modified] [expr {[bak] eq $f1}]] \
        [list 1 0 [list {blk.sch: UNSAVED data: want to exit?}] 0 1 1 1]
    tabs_gone $w0
    blk_restore
}

group G {
    # the tab went up, EDITED the bench and came down: the bench is its own, it is named
    lassign [open_block_tab] w0 w1 r
    xschem go_back 0 ; upd
    del R1
    set d [down x1]
    set n1 [xschem get ntabs]
    set ::asked {} ; set ::boxes {} ; set ::boxanswer cancel
    set rc [entry menu $w1] ; update
    check "C2107-G1 THE BLOCK'S TAB WENT UP, EDITED THE BENCH AND CAME DOWN, File > Close schematic: the box still names the bench (the tab holds an edit of its own on it); Cancel leaves the tab (down; raised; the box; tabs closed; in front: the block's tab)" \
        [list $d $rc $::boxes [expr {$n1 - [xschem get ntabs]}] [expr {[cur] eq $w1}]] \
        [list 1 0 [list {tb.sch: UNSAVED data: want to exit?}] 0 1]
    tabs_gone $w0
    xschem set_modify 0
    wfile $TB [string trimright $TB0 \n]

    # the first tab closed first (No for the bench): nobody else holds the bench, it is named
    lassign [open_block_tab] w0 w1 r
    to $w0
    set ::asked {} ; set ::answer no
    close_schematic_window ; upd
    set wb [cur]
    set ::asked {} ; set ::boxes {} ; set ::boxanswer cancel
    set rc [entry tabmenu $wb] ; update
    check "C2107-G2 THE FIRST TAB CLOSED FIRST (No for the bench), THEN the tab menu's Close tab IN THE BLOCK'S TAB: the box names the bench, as before; Cancel leaves the tab (raised; the box; still there, one level down)" \
        [list $rc $::boxes [expr {[cur] eq $wb}] [at]] \
        [list 0 [list {tb.sch: UNSAVED data: want to exit?}] 1 {1 blk.sch}]
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    set w0 [cur]
    tabs_gone $w0

    # a tab on the bench itself, edited: asked about as before
    fresh
    set w0 [cur]
    xschem new_schematic create {} [file join $scratch blk.sch] ; upd
    set w1 [cur]
    del R1
    set n1 [xschem get ntabs]
    set ::asked {} ; set ::boxes {} ; set ::boxanswer cancel
    set rc [entry menu $w1] ; update
    check "C2107-G3 A TAB ON A SHEET OF ITS OWN, EDITED, File > Close schematic: the box names that sheet, as before; Cancel leaves the tab and its edit (raised; the box; tabs closed; edited)" \
        [list $rc $::boxes [expr {$n1 - [xschem get ntabs]}] [xschem get modified]] \
        [list 0 [list {blk.sch: UNSAVED data: want to exit?}] 0 1]
    xschem set_modify 0
    tabs_gone $w0
    blk_restore
    check "C2107-G9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
}

# THE SESSION LOG AFTER THE SILENT CLOSE OF S1 REPLAYS TO WHERE THE SESSION ENDED: the tab is
# not walked up, so the close writes one `xschem go_back 0` for each level the tab is down,
# before the destroy line (carried_levels_release_wide(), src/save.c), as issue 2077's silent
# close does. Needs the action log open (--logdir).
group L {
    set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
    proc loglines {} { set f [open $::LOG r] ; set d [read $f] ; close $f ; return [split [string trimright $d \n] \n] }
    if {$LOG eq {}} {
        puts "skip: C2107-L1 the session log is not open on this run (it runs with --logdir)"
    } else {
        lassign [open_block_tab] w0 w1 r
        xschem go_back 0 ; upd
        set d [down x1]
        set n0 [llength [loglines]]
        set n1 [xschem get ntabs]
        set ::asked {} ; set ::boxes {} ; set ::boxanswer ok
        set rc [entry menu $w1] ; update
        set new {}
        foreach ln [lrange [loglines] $n0 end] { if {![string match {#*} $ln]} { lappend new $ln } }
        set up [lsearch -exact $new {xschem go_back 0}]
        set gone [lsearch -glob $new {xschem new_schematic destroy *}]
        catch {xschem new_schematic switch $w0} ; update
        check "C2107-L1 THE SILENT CLOSE OF S1 BY File > Close schematic, THE SESSION LOG ON: the log holds the way up the tab did not make, before the line of the tab's close; the session ended on the bench with its edit (raised; boxes; tabs closed; a way up is in the log; it stands before the destroy line; the first tab: level and sheet, `*`, RD)" \
            [list $rc $::boxes [expr {$n1 - [xschem get ntabs]}] [expr {$up >= 0}] [expr {$up >= 0 && $gone > $up}] [at] [xschem get modified] [has RD]] \
            [list 0 {} 1 1 1 {0 tb.sch} 1 0]
        tabs_gone $w0
        # measured, not judged: what the log holds after OK at the box (the block edited)
        lassign [open_block_tab] w0 w1 r
        del R1
        set n0 [llength [loglines]]
        set ::boxes {} ; set ::boxanswer ok
        set rc [entry menu $w1] ; update
        set new {}
        foreach ln [lrange [loglines] $n0 end] { if {![string match {#*} $ln]} { lappend new $ln } }
        puts "note: C2107-L the log after OK at the box, the block edited: way up lines [llength [lsearch -all -exact $new {xschem go_back 0}]], destroy lines [llength [lsearch -all -glob $new {xschem new_schematic destroy *}]]"
        catch {xschem new_schematic switch $w0} ; update
        tabs_gone $w0
        blk_restore
    }
}
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
