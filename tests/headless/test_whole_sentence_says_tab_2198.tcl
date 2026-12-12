# test_whole_sentence_says_tab_2198.tcl -- issue 2198 (doc/claude/issues/2198-*.md; the card
# `words-left-as-they-were-around-two-tabs-and-the-autosave-file`, answered `tab-words`: its
# fifth thing only).
#
# The whole sentence in the Command window of a way up beside an autosave file that is not
# there to be taken (level_backup_return(), src/save.c: ::way_up_file_msg) said `This window
# shows ...`, `the file this window wrote` and `gives up this window's edits` in a tab of the
# window that shows the tab strip, under a short form that says `this tab's` since issue
# 2102. So did the refusal of the way down beside another session's file (carry_check():
# ::descend_refused_msg). Both say `tab` wherever the schematic window shows tabs
# (window_shows_tabs()); a window of its own, a main window without the strip and a session
# with no display keep `window`. Only the word: every row reads the sheet, its mark, the
# level and the file beside the sentence, and they are as they were.
#
#   S2198-W1  the first tab        S2198-W2  a second tab       S2198-W3  the file gone
#   S2198-W4  a window of its own  S2198-W5  the strip taken down (tabbed_interface off)
#   S2198-D1  the way down refused beside another session's file, in a tab
#   S2198-D2  the same in a window of its own
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-S-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name whole_says_tab_2198
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2198 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
set ::said {}
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2198
        proc $b {args} { return ok }
    }
}
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
# the sheet of another xschem: the saved bench with one more device
set OTHER "[rbin $TB]\nC {devices/res} 900 0 0 0 {name=R77 value=1k}\n"
# RD deleted on the bench in the window in front, the way down into x1; then the autosave
# file is written by something else (`how` other) or removed (gone) behind xschem's back,
# and the way up. Answers {level and sheet, RD, the other's device, `*`, kept or lost, the
# short form, the whole sentence, the Command window was told that sentence}.
proc up_beside {how} {
    del RD
    down x1
    if {$how eq {gone}} { file delete -force $::TBB } else { wfile $::TBB $::OTHER }
    set ::way_up_file {} ; set ::way_up_file_brief {} ; set ::way_up_file_msg {} ; set ::said {}
    xschem go_back 1 ; upd
    set got [list [at] [has RD] [has R77] [xschem get modified] $::way_up_file $::way_up_file_brief $::way_up_file_msg [expr {[lsearch -exact $::said $::way_up_file_msg] >= 0}]]
    xschem set_modify 0
    return $got
}
# The same road up to the bench that came back beside the other's file, and then the way
# down into x1 AGAIN. Answers {level and sheet, RD, `*`, the file is the other's still, the
# whole sentence, the Command window was told that sentence}.
proc down_beside {} {
    del RD
    down x1
    wfile $::TBB $::OTHER
    xschem go_back 1 ; upd
    set ::descend_refused_msg {} ; set ::said {}
    catch {down x1} ; upd
    set got [list [at] [has RD] [xschem get modified] [expr {[rbin $::TBB] eq "$::OTHER\n"}] $::descend_refused_msg [expr {[lsearch -exact $::said $::descend_refused_msg] >= 0}]]
    xschem set_modify 0
    return $got
}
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
}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }
# the word the sentences are to say here: `tab` where the main window shows the tab strip
set STRIP [expr {$GUI && [winfo exists .tabs]}]
set WHO [expr {$STRIP ? {tab} : {window}}]
proc cap {w} { return [string toupper [string index $w 0]][string range $w 1 end] }
# the whole sentence of the way up, word for word, with the word of the arm
proc whole_other {who} {
    return "Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this $who wrote when it went down: something else has written it since, most likely another xschem session that is editing this cell, and then that session's unsaved edits are in it. That file was left as it is. This $who shows 'tb.sch' with its own unsaved edits, as it left them; they are in no file now. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this $who's edits), or close the other session without saving and then File > Save here. While the other session is open, a save here removes its autosave file and an edit here is written over it."
}
proc whole_gone {who} {
    return "Going up: the autosave file of 'tb.sch' (tb~.sch) is gone, and this xschem did not remove it: most likely another xschem session that has this cell open has saved it or closed it. This $who shows 'tb.sch' with its own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save writes them into the cell (it asks first when the cell on the disk has changed since this $who read it); File > Reload gives them up and shows the cell as it is on the disk."
}
proc brief_other {who} { return "See the Command window: 'tb.sch' shows this ${who}'s own edits; its autosave file is not this ${who}'s." }
proc down_other {who} {
    return "*: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) is not this session's: another xschem session is editing this cell and has unsaved edits of its own. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this $who's edits), or close the other session without saving and then File > Save here. A save here while the other session is open removes its autosave file, and its edits are then in no file. Nothing was changed."
}

group W {
    if {$GUI} {
        check "S2198-W0 with a display and the tabbed interface on, the main window shows the tab strip" $STRIP 1
    } else {
        puts "skip: S2198-W0 S2198-W4 S2198-W5 S2198-D2 S2198-W9 the tab strip and a window of its own need a display (rows W1 to W3 and D1 hold `window` here: no window shows tabs)"
    }
    fresh
    set w0 [cur]
    lassign [up_beside other] here rd r77 mod kept brief whole told
    puts "note: S2198-W1 the whole sentence, as said: $whole"
    check "S2198-W1 THE FIRST TAB of the schematic window, the bench's autosave file written by something else while the tab was in the block, the way up: the whole sentence says `$WHO` three times, as the short form does, and the Command window is told that sentence; the tab shows its own bench with its mark, the other's device is not on it (level and sheet; RD; R77; `*`; kept; the short form; the whole sentence; told)" \
        [list $here $rd $r77 $mod $kept $brief $whole [expr {$told || !$GUI}]] \
        [list {0 tb.sch} 0 0 1 kept [brief_other $WHO] [whole_other $WHO] 1]

    fresh
    xschem new_schematic create noconfirm $TB ; upd
    set w1 [cur]
    lassign [up_beside other] here rd r77 mod kept brief whole told
    check "S2198-W2 A SECOND TAB on the bench, the same road in it: the whole sentence says `$WHO` there too (a second tab; level and sheet; RD; `*`; the whole sentence)" \
        [list [expr {$w1 ne $w0}] $here $rd $mod $whole] \
        [list 1 {0 tb.sch} 0 1 [whole_other $WHO]]
    tabs_gone $w0

    fresh
    lassign [up_beside gone] here rd r77 mod kept brief whole told
    check "S2198-W3 THE FILE REMOVED BEHIND XSCHEM'S BACK, the way up in the first tab: the whole sentence says `[cap $WHO]` and `$WHO` (level and sheet; RD; `*`; kept; the whole sentence)" \
        [list $here $rd $mod $kept $whole] [list {0 tb.sch} 0 1 kept [whole_gone $WHO]]

    if {$GUI} {
        # a window of its own has no tab strip: `window`, as before
        fresh
        xschem new_schematic create_window noconfirm $TB ; upd
        set w1 [cur]
        set top [xschem get top_path]
        lassign [up_beside other] here rd r77 mod kept brief whole told
        check "S2198-W4 A WINDOW OF ITS OWN (no tab strip), the same road in it: the whole sentence says `window`, as before (a window of its own; level and sheet; RD; `*`; the whole sentence)" \
            [list [expr {$w1 ne $w0 && $top ne {}}] $here $rd $mod $whole] \
            [list 1 {0 tb.sch} 0 1 [whole_other window]]
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $w1 {}} ; upd
        catch {xschem new_schematic switch $w0} ; upd

        # the strip taken down: the main window shows no tabs
        set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update
        fresh
        lassign [up_beside other] here rd r77 mod kept brief whole told
        check "S2198-W5 THE TAB STRIP TAKEN DOWN (tabbed_interface off), the same road in the main window: `window`, as before (the strip there; level and sheet; RD; `*`; the whole sentence)" \
            [list [winfo exists .tabs] $here $rd $mod $whole] [list 0 {0 tb.sch} 0 1 [whole_other window]]
        set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
    }
}

group D {
    fresh
    set w0 [cur]
    lassign [down_beside] here rd mod theirs whole told
    puts "note: S2198-D1 the refusal, as said: $whole"
    check "S2198-D1 THE WAY DOWN REFUSED beside another session's autosave file, in the first tab (the bench came back beside that file, and the way down is pressed again): its whole sentence says `gives up this $WHO's edits`, and the Command window is told that sentence; nothing was changed (level and sheet: still the bench; RD; `*`; the other's file as it was; the whole sentence; told)" \
        [list $here $rd $mod $theirs [string match [down_other $WHO] $whole] [expr {$told || !$GUI}]] \
        [list {0 tb.sch} 0 1 1 1 1]
    if {$GUI} {
        fresh
        xschem new_schematic create_window noconfirm $TB ; upd
        set w1 [cur]
        lassign [down_beside] here rd mod theirs whole told
        check "S2198-D2 the same in A WINDOW OF ITS OWN: `gives up this window's edits`, as before (a window of its own; level and sheet; RD; `*`; the other's file; the whole sentence)" \
            [list [expr {$w1 ne $w0}] $here $rd $mod $theirs [string match [down_other window] $whole]] \
            [list 1 {0 tb.sch} 0 1 1 1]
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $w1 {}} ; upd
        catch {xschem new_schematic switch $w0} ; upd
        check "S2198-W9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

fresh
set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
