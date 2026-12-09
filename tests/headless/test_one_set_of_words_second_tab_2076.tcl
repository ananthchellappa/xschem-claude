# test_one_set_of_words_second_tab_2076.tcl -- issue 2076 (doc/claude/issues/2076-*.md; the
# card `second-tab-two-corners-where-the-words-about-the-other-tab-are-not-the-ones-said`,
# answered `same`).
#
# The way down has three sets of words for an autosave file that is not the window's own:
# about the file (it cannot be written), about another tab of this session, about another
# session. Two corners said the wrong set, both with the first tab's autosave file read-only:
#   (1) the tab a door opened beside the bench, holding the first tab's edits and none of its
#       own: after a walk of the editor was tried in it (refused in the walk's own words), the
#       next way down spoke of the other tab. The walk's write had taken off the mark that says
#       where the tab's edits came from before it knew that it could not write
#       (write_backup_leaving(), src/save.c).
#   (2) from a second tab that holds an edit of its own, File > Open selected schematic in new
#       window and the Descend form's New tab named the file and `File > Save first`, where
#       the way down from that same tab speaks of the other tab (newwin_refused_first,
#       src/xschem.tcl; door_unwritable_check(), src/save.c).
#
#   T2076-C*  the two corners; T2076-G*  what must stay
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R10-T-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name one_set_of_words_2076
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set BLK [file join $scratch blk.sch]
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2076 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::asked 0 ; set ::boxes 0
if {[llength [info commands ::already_open_question]]} { rename ::already_open_question ::already_open_question_2076 }
proc ::already_open_question {args} { incr ::asked ; return ok }
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2076
        proc $b {args} { incr ::boxes ; return ok }
    }
}
set ::restored 0
rename newwin_restore_unsaved newwin_restore_unsaved_2076
proc newwin_restore_unsaved {src} { incr ::restored ; newwin_restore_unsaved_2076 $src }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
proc quiet {} {
    catch {xschem statusmsg { }}
    set ::said {} ; set ::asked 0 ; set ::boxes 0 ; set ::restored 0
    set ::descend_refused_msg {} ; set ::descend_refused_brief {}
}
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
proc tab_gone {w0 w1} {
    if {$w1 ne $w0} {
        catch {xschem new_schematic switch $w1}
        xschem set_modify 0
        catch {xschem new_schematic destroy $w1 {}} ; upd
        catch {xschem new_schematic switch $w0} ; upd
    }
    xschem set_modify 0
    catch {file attributes $::TBB -permissions 0644}
}
# a second tab on the same bench, beside the first tab's autosave file made read-only.
# `how` door: the tab takes the bench's edits from that file, as a door into a new tab gives
# them (newwin_restore_unsaved: `xschem load_backup`); own: the tab shows the saved bench and
# makes an edit of its own. Answers {first tab, second tab}; {} when a read-only file can
# be written here.
proc second_tab {how} {
    fresh
    del RD
    set w0 [cur]
    file attributes $::TBB -permissions 0444
    if {[file writable $::TBB]} { catch {file attributes $::TBB -permissions 0644} ; return {} }
    xschem new_schematic create noconfirm $::TB ; upd
    set w1 [cur]
    if {$how eq {door}} { xschem load_backup $::TB } else { del R1 }
    upd
    return [list $w0 $w1]
}

set BRIEF  {Not going down: File > Save first (autosave file not writable).}
set BRIEF2 {Not going down: save in the other tab and Reload here, or close it and Save here.}
set TABWORDS {another tab or window of this session}
set WALKS {tb.sch has unsaved edits, and the autosave backup is off or its file does not hold these edits.*Save the sheet first (File > Save), then run it again.*}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

group C {
    # corner 1: the tab a door opened, a walk tried in it, then the way down
    set t [second_tab door]
    if {$t eq {}} {
        puts "skip: T2076-C1 T2076-C1b T2076-C2 T2076-G1 the autosave file is writable although read-only (a privileged user)"
    } else {
        lassign $t w0 w1
        set a0 [rbin $TBB]
        set took [list [expr {$w1 ne $w0}] [has RD] [xschem get modified]]
        set why [quiet_walk_refusal]
        quiet
        sel x1 ; set r [xschem descend] ; xschem unselect_all
        puts "note: the way down after the walk, as the product says it: $::descend_refused_msg"
        check "T2076-C1 THE TAB A DOOR OPENED BESIDE THE BENCH (the first tab's autosave file read-only), A WALK OF THE EDITOR TRIED IN IT, THEN THE WAY DOWN: the walk is refused in its own words, and the way down after it still names the file that cannot be written and File > Save first, not the other tab ({a second tab, RD on the sheet, `*`}; the walk's words; the way down's answer; its reason; its short form; words about another tab; the file as it was)" \
            [list $took [string match $WALKS $why] $r [xschem get descend_error] $::descend_refused_brief \
                  [regexp $TABWORDS $::descend_refused_msg] [expr {[rbin $TBB] eq $a0}]] \
            [list {1 0 1} 1 0 autosave-write-failed $BRIEF 0 1]
        # the way down pressed a second time: its own failed write does not take the mark off either
        quiet
        sel x1 ; set r [xschem descend] ; xschem unselect_all
        check "T2076-C1b ...AND THE WAY DOWN PRESSED AGAIN IN THAT TAB SAYS THE SAME WORDS AGAIN, about the file (the answer; the reason; the short form; words about another tab; the file as it was)" \
            [list $r [xschem get descend_error] $::descend_refused_brief [regexp $TABWORDS $::descend_refused_msg] \
                  [expr {[rbin $TBB] eq $a0}]] \
            [list 0 autosave-write-failed $BRIEF 0 1]
        # an edit of its own in that tab: from then on it is a tab with edits of its own
        del R1
        quiet
        sel x1 ; set r [xschem descend] ; xschem unselect_all
        check "T2076-G1 ...AND AFTER AN EDIT OF ITS OWN IN THAT TAB THE WAY DOWN SPEAKS OF THE OTHER TAB, as before (the answer; the reason; the short form; words about another tab; the file as it was)" \
            [list $r [xschem get descend_error] $::descend_refused_brief [regexp $TABWORDS $::descend_refused_msg] \
                  [expr {[rbin $TBB] eq $a0}]] \
            [list 0 foreign-autosave-file $BRIEF2 1 1]
        tab_gone $w0 $w1

        # the same tab, the file made writable, a walk whose write works: the file is the tab's
        lassign [second_tab door] w0 w1
        file attributes $TBB -permissions 0644
        set why [quiet_walk_refusal]
        quiet
        set r [down x1]
        check "T2076-C2 THE SAME TAB, THE FILE MADE WRITABLE, A WALK (its write works), THEN THE WAY DOWN: nothing is refused (the walk's refusal; the way down's answer; level and sheet; a refusal said)" \
            [list $why $r [at] $::descend_refused_msg] [list {} 1 {1 blk.sch} {}]
        xschem set_modify 0 ; xschem go_back 0 ; upd
        tab_gone $w0 $w1
    }

    # corner 2: a second tab with an edit of its own, the doors into a new tab
    foreach {row door name WORD} {
        C3 menu {File > Open selected schematic in new window (the File menu's own command)} {Open in new window:}
        C4 form {the Descend form's New tab} {Descend:}
    } {
        set t [second_tab own]
        if {$t eq {}} {
            puts "skip: T2076-$row the autosave file is writable although read-only (a privileged user)"
            continue
        }
        lassign $t w0 w1
        set a0 [rbin $TBB]
        set n0 [llength [xschem windows]]
        sel x1
        quiet
        if {$door eq {form}} {
            set rc [catch {by_hand {hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit}} r]
        } else {
            set rc [catch {menu_action_logged open_sub_schematic} r]
            set r {}
        }
        upd
        if {$row eq {C3}} { puts "note: the door from a second tab, as the product says it: $::descend_refused_msg" }
        check "T2076-$row A SECOND TAB WITH AN EDIT OF ITS OWN (the first tab's autosave file read-only), $name: refused in the words about the other tab, the words the way down from that tab says, and not with File > Save first alone; before anything is asked or made (raised; the short form in the status line; words about another tab in the whole sentence, which begins `$WORD`; the reason; `Already open` asked; a tab given the edits; tabs made; the file as it was; in front: the second tab on the bench with its edit)" \
            [list $rc [sline] [list [regexp $TABWORDS $::descend_refused_msg] [regexp "^$WORD not going down\\." $::descend_refused_msg]] [xschem get descend_error] $::asked $::restored \
                  [expr {[llength [xschem windows]] - $n0}] [expr {[rbin $TBB] eq $a0}] \
                  [list [expr {[cur] eq $w1}] [at] [has R1] [xschem get modified]]] \
            [list 0 $BRIEF2 {1 1} foreign-autosave-file 0 0 0 1 {1 {0 tb.sch} 0 1}]
        if {$row eq {C3}} {
            quiet
            sel x1 ; set r [xschem descend] ; xschem unselect_all
            check "T2076-G2 ...AND THE WAY DOWN FROM THAT SAME TAB SAYS THE SAME WORDS (the answer; the reason; the short form; words about another tab)" \
                [list $r [xschem get descend_error] $::descend_refused_brief [regexp $TABWORDS $::descend_refused_msg]] \
                [list 0 foreign-autosave-file $BRIEF2 1]
        }
        tab_gone $w0 $w1
    }
    if {$GUI} { check "T2076-C9 NOTHING RAISED IN THE BACKGROUND" $::BG {} }
}

# ── F: THE JOIN WITH ISSUE 2040 (the second reader's F2 of item T) ──────────────────────────
# The second tab a HAND makes with the door itself: File > Open selected schematic in new
# window on the edited bench, then Edit > Pop in the new tab. After its way up that tab names
# the autosave file as its own (load_backup_as_1(), src/save.c), while the first tab still
# shows the bench with its edit. With the file then read-only and an edit of its own in the
# tab, the way down and both doors said `File > Save first`, and that save removes the
# autosave file the first tab relies on. carry_check() (src/save.c) now asks both items'
# tests there (backup_claimed_elsewhere(), sheet_edits_held_elsewhere()) and says the words
# about the other tab. Seen red on the code before the join:
# doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md.
group F {
    fresh
    del RD
    set w0 [cur]
    sel x1
    set r [open_sub_schematic] ; upd
    set w1 [cur]
    set in [list $r [expr {$w1 ne $w0}] [at]]
    xschem go_back ; upd                       ;# Edit > Pop
    set up [list [at] [has RD] [xschem get modified]]
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: T2076-F1 T2076-F2 T2076-F3 T2076-F4 the autosave file is writable although read-only (a privileged user)"
    } else {
        del R1 ; upd                           ;# an edit of its own; its autosave write fails
        set a0 [rbin $TBB]
        quiet
        sel x1 ; set r [xschem descend] ; xschem unselect_all
        puts "note: the way down from the door's tab after Edit > Pop, as the product says it: $::descend_refused_msg"
        check "T2076-F1 THE TAB THE DOOR MADE, GONE UP WITH Edit > Pop (it shows the bench with the first tab's edit), THE AUTOSAVE FILE THEN READ-ONLY, AN EDIT OF ITS OWN, THE WAY DOWN: refused in the words about the other tab, not with File > Save first ({the door's answer, a new tab, one level down on the block}; {on the bench, RD gone, `*`}; the answer; the reason; the short form; {words about another tab, the first word}; the file as it was)" \
            [list $in $up $r [xschem get descend_error] $::descend_refused_brief \
                  [list [regexp $TABWORDS $::descend_refused_msg] [regexp {^Descend: not going down\.} $::descend_refused_msg]] \
                  [expr {[rbin $TBB] eq $a0}]] \
            [list {1 1 {1 blk.sch}} {{0 tb.sch} 0 1} 0 foreign-autosave-file $BRIEF2 {1 1} 1]
        foreach {row door name WORD} {
            F2 menu {File > Open selected schematic in new window (the File menu's own command)} {Open in new window:}
            F3 form {the Descend form's New tab} {Descend:}
        } {
            set n0 [llength [xschem windows]]
            sel x1
            quiet
            if {$door eq {form}} {
                set rc [catch {by_hand {hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit}} r]
            } else {
                set rc [catch {menu_action_logged open_sub_schematic} r]
            }
            upd
            check "T2076-$row ...AND FROM THAT TAB $name: the same words, before anything is asked or made (raised; the short form in the status line; {words about another tab, the door's first word}; the reason; `Already open` asked; a tab given the edits; tabs made; the file as it was; {in front: that tab, on the bench, R1 gone, `*`})" \
                [list $rc [sline] [list [regexp $TABWORDS $::descend_refused_msg] [regexp "^$WORD not going down\\." $::descend_refused_msg]] [xschem get descend_error] $::asked $::restored \
                      [expr {[llength [xschem windows]] - $n0}] [expr {[rbin $TBB] eq $a0}] \
                      [list [expr {[cur] eq $w1}] [at] [has R1] [xschem get modified]]] \
                [list 0 $BRIEF2 {1 1} foreign-autosave-file 0 0 0 1 {1 {0 tb.sch} 0 1}]
        }
        # the same test from the other side: the first tab, edited again, names the file as its
        # own too, and the other tab now holds an edit of its own on the same sheet
        catch {xschem new_schematic switch $w0} ; upd
        xschem wire 3000 3000 3100 3000 ; upd  ;# an edit in the first tab; its write fails too
        quiet
        sel x1 ; set r [xschem descend] ; xschem unselect_all
        check "T2076-F4 ...AND THE FIRST TAB, EDITED AGAIN BESIDE IT, IS TOLD OF THE OTHER TAB AT ITS WAY DOWN TOO: both tabs hold edits of their own on the one sheet (the answer; the reason; the short form; words about another tab; the file as it was)" \
            [list $r [xschem get descend_error] $::descend_refused_brief [regexp $TABWORDS $::descend_refused_msg] [expr {[rbin $TBB] eq $a0}]] \
            [list 0 foreign-autosave-file $BRIEF2 1 1]
    }
    tab_gone $w0 $w1
    if {$GUI} { check "T2076-F9 NOTHING RAISED IN THE BACKGROUND" $::BG {} }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
