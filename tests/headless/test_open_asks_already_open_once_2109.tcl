# test_open_asks_already_open_once_2109.tcl -- issue 2109 (doc/claude/issues/2109-*.md; the
# card `with-a-place-free-file-open-on-a-sheet-another-tab-shows-asks-already-open-twice`,
# answered `once`).
#
# Before: with the setting `open_in_new_window` on and a place free, File > Open of a sheet
# that another tab shows asked `Already open`, was answered OK, and asked the same box again:
# the Open command asks (ask_new_file(), src/actions.c), and the command it then runs
# (`xschem load_new_window <file>`, src/scheduler.c) asked a second time. Now the command is
# told that its question was answered at this press (already_open_answered()), and one OK
# opens the tab. The command's own question stays wherever the Open command did not ask.
#
#   T2109-O1  File > Open, OK: asked once, the tab is made
#   T2109-O2  File > Open, Cancel: asked once, nothing made
#   T2109-O3 O4 O5  (guards) the command typed or run by another door asks its own question
#             once, also right after a press of File > Open; the setting off: once, in place
#   T2109-L1  the session log of the press of O1 (runs with --logdir)
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name open_once_2109
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

# the bench in the first tab, another sheet in a second tab, which is in front
proc two_tabs {} {
    tabs_gone .drw
    fresh
    xschem new_schematic create {} $::OTH ; upd
    return [cur]
}

group O {
    if {!$GUI} {
        puts "skip: T2109-O1 T2109-O2 T2109-O3 T2109-O4 T2109-O5 T2109-O9 the file dialog, the box `Already open` and a tab need a display"
    } else {
        set oinw 0 ; catch {set oinw $::open_in_new_window}
        set nfb 0 ; catch {set nfb $::new_file_browser}
        set ::new_file_browser 0
        if {[llength [info commands ::load_file_dialog]]} { rename ::load_file_dialog ::load_file_dialog_d2109 }
        proc ::load_file_dialog {args} { return $::PICK }
        if {[llength [info commands ::load_additional_files]]} { rename ::load_additional_files ::load_additional_files_d2109 }
        proc ::load_additional_files {args} { return }
        set ::PICK $TB

        set ::open_in_new_window 1
        set t2 [two_tabs]
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs] ; set l0 [llength [loglines]]
        set rc [catch {menu_action_logged {xschem load}} r] ; update
        set ::l1 [lrange [loglines] $l0 end]
        check "T2109-O1 `open_in_new_window` ON, A PLACE FREE, File > Open OF THE BENCH THE FIRST TAB SHOWS, pressed in a second tab: `Already open` IS ASKED ONCE, and that one OK opens the bench in a third tab (raised; `Already open` asked; other boxes; tabs made; the tab in front is a new one; what it shows)" \
            [list $rc $::asked $::boxes [expr {[xschem get ntabs] - $n0}] [expr {[cur] ni [list .drw $t2]}] [at]] \
            {0 1 0 1 1 {0 tb.sch}}

        # (guard) right after that press the command, run by another door, asks its own question
        to $t2
        quiet ; set ::aoq cancel ; set n0 [xschem get ntabs]
        set rc [catch {by_hand {xschem load_new_window $TB}} r] ; update
        check "T2109-O3 (guard) RIGHT AFTER THAT PRESS, `xschem load_new_window <the bench>` RUN BY ANOTHER DOOR (the file chooser's): its own question is asked, once; Cancel opens nothing (raised; asked; tabs made)" \
            [list $rc $::asked [expr {[xschem get ntabs] - $n0}]] {0 1 0}

        set t2 [two_tabs]
        quiet ; set ::aoq cancel ; set n0 [xschem get ntabs]
        set rc [catch {menu_action_logged {xschem load}} r] ; update
        check "T2109-O2 THE SAME PRESS ANSWERED Cancel: asked once, no tab is made, the tab in front and its sheet stay (raised; asked; tabs made; the tab in front; what it shows)" \
            [list $rc $::asked [expr {[xschem get ntabs] - $n0}] [expr {[cur] eq $t2}] [at]] {0 1 0 1 {0 oth.sch}}

        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {xschem load_new_window $TB} r] ; update
        check "T2109-O4 (guard) AFTER A Cancel AT File > Open, `xschem load_new_window <the bench>` AS A SCRIPT RUNS IT: its own question is asked, once, and OK opens the tab (raised; asked; tabs made; what the tab in front shows)" \
            [list $rc $::asked [expr {[xschem get ntabs] - $n0}] [at]] {0 1 1 {0 tb.sch}}

        # the same Cancel at the File menu's own entry, for the session log (rows L2 and L3):
        # what the press leaves there, and that part given back with the two tabs as they
        # stood, the Load form counted and given up
        if {$LOG ne {}} {
            set t2 [two_tabs]
            quiet ; set ::aoq cancel ; set n0 [xschem get ntabs]
            set l0 [llength [loglines]] ; set c0 [logcount] ; set z0 [logsize]
            set how [menu_pick File Open] ; update
            set ::l2 [list $how $::asked [expr {[xschem get ntabs] - $n0}] [lrange [loglines] $l0 end] [logdeclined $c0]]
            set seg [logslice $z0]
            set t2 [two_tabs]
            quiet ; set ::aoq ok ; set n0 [xschem get ntabs] ; set ::lfd 0
            rename ::load_file_dialog ::load_file_dialog_l3
            proc ::load_file_dialog {args} { incr ::lfd ; return {} }
            set ok [replay_slice $seg] ; update
            rename ::load_file_dialog {} ; rename ::load_file_dialog_l3 ::load_file_dialog
            set ::l3 [list $ok $::lfd $::asked [expr {[xschem get ntabs] - $n0}]]
        }

        set ::open_in_new_window 0
        set t2 [two_tabs]
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {menu_action_logged {xschem load}} r] ; update
        check "T2109-O5 (guard) `open_in_new_window` OFF: File > Open of the bench another tab shows asks once and loads into the tab in front, as before (raised; asked; tabs made; the tab in front; what it shows)" \
            [list $rc $::asked [expr {[xschem get ntabs] - $n0}] [expr {[cur] eq $t2}] [at]] {0 1 0 1 {0 tb.sch}}

        tabs_gone .drw ; xschem set_modify 0
        rename ::load_file_dialog {}
        if {[llength [info commands ::load_file_dialog_d2109]]} { rename ::load_file_dialog_d2109 ::load_file_dialog }
        rename ::load_additional_files {}
        if {[llength [info commands ::load_additional_files_d2109]]} { rename ::load_additional_files_d2109 ::load_additional_files }
        set ::open_in_new_window $oinw
        set ::new_file_browser $nfb
        check "T2109-O9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

group L {
    if {!$GUI || $LOG eq {}} {
        puts "skip: T2109-L1 T2109-L2 T2109-L3 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        check "T2109-L1 THE SESSION LOG of the press of row O1: one line, the open into a new tab with the file's name (the lines that are no comment)" \
            $::l1 [list "xschem load_new_window {$TB}"]
        check "T2109-L2 THE SESSION LOG AFTER File > Open (the File menu's own entry) WAS ANSWERED Cancel AT `Already open`: no live line, and the comment the tree writes for a door that did nothing (picked; asked; tabs made; the new lines that are no comment; the comment)" \
            $::l2 [list picked 1 0 {} {{# declined: xschem load}}]
        check "T2109-L3 A REPLAY OF THAT PART OF THE LOG, the two tabs as they stood: no Load form comes to wait for a hand, nothing is asked, no tab is made (replayed; Load forms that came; `Already open` asked; tabs made)" \
            $::l3 {1 0 0 0}
    }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
