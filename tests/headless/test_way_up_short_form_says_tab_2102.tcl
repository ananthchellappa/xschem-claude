# test_way_up_short_form_says_tab_2102.tcl -- issue 2102 (doc/claude/issues/2102-*.md; the card
# `the-way-ups-short-form-says-this-windows-in-a-window-with-tabs`, answered `tab`).
#
# The short form of the way up beside an autosave file that is not there to be taken
# (level_backup_return(), src/save.c: the status line, ::way_up_file_brief) said `this
# window's own edits ... is not this window's` in a tab of the window that shows the tab
# strip. It says `tab` wherever the schematic window shows tabs (window_shows_tabs()); a
# window of its own, a main window without the strip and a session with no display keep
# `this window's`. Only the word. The whole sentence in the Command window says the same
# word since issue 2198 (tests/headless/test_whole_sentence_says_tab_2198.tcl).
#
#   B2102-W1  the first tab        B2102-W2  a second tab       B2102-W3  the file gone
#   B2102-W4  a window of its own  B2102-W5  the strip taken down (tabbed_interface off)
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_up_says_tab_2102
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2102 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
set ::said {}
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2102
        proc $b {args} { return ok }
    }
}
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
# the sheet of another xschem: the saved bench with one more device
set OTHER "[rbin $TB]\nC {devices/res} 900 0 0 0 {name=R77 value=1k}\n"
# RD deleted on the bench in the window in front, the way down into x1; then the autosave
# file is written by something else (`how` other) or removed (gone) behind xschem's back,
# and the way up. Answers {level and sheet, RD, the other's device, `*`, kept or lost, the
# short form, the status line, the whole sentence}.
proc up_beside {how} {
    del RD
    down x1
    if {$how eq {gone}} { file delete -force $::TBB } else { wfile $::TBB $::OTHER }
    set ::way_up_file {} ; set ::way_up_file_brief {} ; set ::way_up_file_msg {}
    xschem go_back 1 ; upd
    set got [list [at] [has RD] [has R77] [xschem get modified] $::way_up_file $::way_up_file_brief [sline] $::way_up_file_msg]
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
# the word the short form is to say here: `tab` where the main window shows the tab strip
set STRIP [expr {$GUI && [winfo exists .tabs]}]
set WHO [expr {$STRIP ? {tab} : {window}}]
proc brief_other {who} { return "See the Command window: 'tb.sch' shows this ${who}'s own edits; its autosave file is not this ${who}'s." }
proc brief_gone  {who} { return "See the Command window: 'tb.sch' shows this ${who}'s own edits; its autosave file is gone." }
# issue 2198: the whole sentence says the word of the short form (it said `window` in a tab)
set WHOLE "*is no longer the file this $WHO wrote when it went down*This $WHO shows 'tb.sch' with its own unsaved edits*which gives up this $WHO's edits*"

group W {
    if {$GUI} {
        check "B2102-W0 with a display and the tabbed interface on, the main window shows the tab strip" $STRIP 1
    } else {
        puts "skip: B2102-W0 B2102-W4 B2102-W5 B2102-W9 the tab strip and a window of its own need a display (rows W1 to W3 hold `this window's` here: no window shows tabs)"
    }
    fresh
    set w0 [cur]
    lassign [up_beside other] here rd r77 mod kept brief line whole
    check "B2102-W1 THE FIRST TAB of the schematic window, the bench's autosave file written by something else while the tab was in the block, the way up: the tab shows its own bench with its mark, and the short form says `$WHO` (level and sheet; RD; the other's device; `*`; kept; the short form; the status line reads it; the whole sentence in the Command window as it was)" \
        [list $here $rd $r77 $mod $kept $brief [expr {$line eq $brief}] [string match $WHOLE $whole]] \
        [list {0 tb.sch} 0 0 1 kept [brief_other $WHO] 1 1]

    fresh
    xschem new_schematic create noconfirm $TB ; upd
    set w1 [cur]
    lassign [up_beside other] here rd r77 mod kept brief line whole
    check "B2102-W2 A SECOND TAB on the bench, the same road in it: the short form says `$WHO` there too (a second tab; level and sheet; RD; `*`; the short form; the status line reads it; the whole sentence says the same word, issue 2198)" \
        [list [expr {$w1 ne $w0}] $here $rd $mod $brief [expr {$line eq $brief}] [string match $WHOLE $whole]] \
        [list 1 {0 tb.sch} 0 1 [brief_other $WHO] 1 1]
    tabs_gone $w0

    fresh
    lassign [up_beside gone] here rd r77 mod kept brief line whole
    check "B2102-W3 THE FILE REMOVED BEHIND XSCHEM'S BACK, the way up in the first tab: the short form says `$WHO` (level and sheet; RD; `*`; kept; the short form)" \
        [list $here $rd $mod $kept $brief] [list {0 tb.sch} 0 1 kept [brief_gone $WHO]]

    if {$GUI} {
        # a window of its own has no tab strip: `this window's`, as before
        fresh
        xschem new_schematic create_window noconfirm $TB ; upd
        set w1 [cur]
        set top [xschem get top_path]
        lassign [up_beside other] here rd r77 mod kept brief line whole
        check "B2102-W4 A WINDOW OF ITS OWN (no tab strip), the same road in it: the short form says `this window's`, as before (a window of its own; level and sheet; RD; `*`; the short form)" \
            [list [expr {$w1 ne $w0 && $top ne {}}] $here $rd $mod $brief] \
            [list 1 {0 tb.sch} 0 1 [brief_other window]]
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $w1 {}} ; upd
        catch {xschem new_schematic switch $w0} ; upd

        # the strip taken down: the main window shows no tabs
        set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update
        fresh
        lassign [up_beside other] here rd r77 mod kept brief line whole
        check "B2102-W5 THE TAB STRIP TAKEN DOWN (tabbed_interface off), the same road in the main window: `this window's`, as before (the strip there; level and sheet; RD; `*`; the short form)" \
            [list [winfo exists .tabs] $here $rd $mod $brief] [list 0 {0 tb.sch} 0 1 [brief_other window]]
        set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
        check "B2102-W9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
