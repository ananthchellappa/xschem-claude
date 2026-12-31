# test_save_note_names_the_tab_2197.tcl -- issue 2197 (doc/claude/issues/2197-*.md; the card
# `after-a-no-at-the-saves-question-this-tab-is-said-about-a-tab-no-longer-in-front`,
# answered `name`).
#
# After a No at the save's question `Another tab or window of this xschem has saved ...`
# (save_saved_elsewhere_ask, src/xschem.tcl) the Command window read `... this tab keeps its
# sheet. To keep both, save this tab's sheet under another name (File > Save as).` A Quit
# that stops at this No brings the tab it was pressed in back in front, and the tab menu's
# `Save` asks about a tab that is not in front: `this tab` then stood under another tab. The
# note names the tab by the number its title bar shows and Quit's question names (`tab [4]`;
# a window of its own is `window [4]`) and says to go there first. Words only.
#
#   S2197-Q1  the card's road: Quit in the first tab, Yes, Yes, No
#   S2197-Q2  the cure the note names, followed: go to that tab, File > Save as
#   S2197-T1  the tab menu's `Save` on a tab that is not in front, No
#   S2197-F1  File > Save in the tab in front, No (the tab in front is named by its number)
#   S2197-W1  a window of its own: `window [n]`
#
# The question is asked only with a display (a session with no display is asked nothing and
# is told nothing: row S2197-S1 on both arms).
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-S-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name save_note_tab_2197
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
proc tabs {} { return [expr {[llength [xschem tab_list]] / 2}] }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
# the number the title bar shows for a tab or window
proc num {w} { foreach e [xschem windows] { if {[lindex $e 0] eq $w} { return [lindex $e 5] } } ; return {} }

# THE STAND-INS. Every question of `Ask Save` is noted by its kind and answered with the next
# of ::answers; with none left the box is closed by its corner ({}).
set ::asked {} ; set ::answers {} ; set ::texts {}
proc kind {ask} {
    if {[string match {*Has been changed since opening*} $ask]} { return old }
    if {[string match {Another tab or window of this xschem has saved '*' since this * read it.*} $ask]} { return new }
    return unsaved
}
rename ::ask_save ::ask_save_2197
proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::asked [kind $ask] ; lappend ::texts $ask
    if {![llength $::answers]} { return {} }
    set a [lindex $::answers 0] ; set ::answers [lrange $::answers 1 end]
    return $a
}
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2197
        proc $b {args} { return ok }
    }
}
set ::ciw {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_2197 }
proc ciw_echo {args} { lappend ::ciw [lindex $args 0] ; return }
set ::EXITS 0
rename ::exit ::exit_2197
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
proc others_gone {} {
    foreach e [xschem windows] {
        set w [lindex $e 0]
        if {$w eq {.drw}} continue
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
        catch {xschem new_schematic destroy $w {}} ; upd
    }
    catch {xschem new_schematic switch .drw} ; upd
}
# one tab on the bench as the fixture saved it; the file is 100 s old ("opened a while ago")
proc reset {} {
    others_gone
    xschem set_modify 0 ; xschem clear force
    foreach p [glob -nocomplain -directory $::scratch -tails tb_other*] { file delete -force [file join $::scratch $p] }
    wfile $::TB [string trimright $::TB0 \n]
    file mtime $::TB [expr {[clock seconds] - 100}]
    fresh
    set ::T0 [file mtime $::TB]
}
# the bench in two tabs (`how` tab) or in the main window and a window of its own (window),
# each with a sheet of its own: the second has deleted R1 (unsaved), the first has deleted RD
# and SAVED, both saves in one second. Leaves the first in front.
proc pair {{how tab}} {
    reset
    if {$how eq {tab}} { xschem new_schematic create {} $::TB } else { xschem new_schematic create_window {} $::TB }
    upd
    set ::w1 [cur]
    del R1 ; upd
    to .drw ; del RD ; set r [xschem save] ; upd
    file mtime $::TB $::T0
    return [list [expr {$::w1 ne {.drw}}] $r [saved_has $::TB RD] [saved_has $::TB R1]]
}
set PAIR {1 1 0 1}
# the note, word for word, about `who` (`tab [4]`, `window [4]`)
proc note_for {who} {
    return "Not saved: another tab or window of this xschem has saved 'tb.sch' since $who read it. The file is as it was saved there, and $who keeps its sheet. To keep both, go to that [lindex [split $who] 0] and save its sheet under another name (File > Save as)."
}
# the question of the save, word for word, as a `tab` or a `window` is asked it
proc ask_for {w} {
    return "Another tab or window of this xschem has saved 'tb.sch' since this $w read it.\n\nSave anyway writes this $w's sheet over it.\nReload from disk drops the unsaved edits here (u brings them back) and shows the file as it is now.\nCancel changes nothing; File > Save as then writes this $w's sheet under another name."
}
# the notes `Not saved: another tab ...` the Command window was told by the last door
proc notes {} {
    set out {}
    foreach l $::ciw { if {[string match {Not saved: another tab or window*} $l]} { lappend out $l } }
    return $out
}
# the second tab or window of `pair` after a No: still there, on the bench with its own
# sheet (R1 gone, RD there) and its mark; the cell as the first saved it (RD gone, R1 there)
proc second {} {
    set here [cur]
    to $::w1
    set got [list [at] [has R1] [has RD] [xschem get modified] [saved_has $::TB RD] [saved_has $::TB R1]]
    to $here
    return $got
}
set SECOND {{0 tb.sch} 0 1 1 0 1}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

group S {
    # a script, and a session with no display: nothing is asked and nothing is said
    reset
    set ::asked {} ; set ::ciw {}
    set r [save_saved_elsewhere_ask $::TB]
    check "S2197-S1 the question asked of a script (and of a session with no display): unasked, no box, and no note in the Command window" \
        [list $r $::asked [notes]] [list unasked {} {}]
}

if {!$GUI} {
    puts "skip: S2197-Q1 S2197-Q2 S2197-T1 S2197-F1 S2197-K1 S2197-W1 S2197-K2 S2197-K3 S2197-W9 the save's question and its note come only with a display (a session with no display is asked nothing: S2197-S1)"
} else {

group Q {
    # THE CARD'S ROAD: an edit in each tab, nobody saved; Quit in the first tab; Yes, Yes, No
    reset
    del RD ; upd
    xschem new_schematic create {} $::TB ; upd
    set ::w1 [cur]
    del R1 ; upd
    to .drw
    set n1 [num .drw] ; set n2 [num $::w1]
    set a [press {yes yes no} {quit_xschem}]
    set box2 [lindex $::texts 1]
    set got [notes]
    puts "note: S2197-Q1 the note, as said: [lindex $got 0]"
    set front [cur]
    set title [wm title .]
    check "S2197-Q1 THE CARD'S ROAD: one bench in two tabs, RD deleted in the first, R1 in the second, nobody saved; File > Quit Xschem in the first tab, Yes, Yes, No at the save's question: the Quit stops, the FIRST tab is in front again, and the ONE note in the Command window names the SECOND tab by its number, the number Quit's second box named, and says to go to that tab (what was asked; two numbers; Quit's second box names the second tab's; xschem not ended; tabs; the first tab in front, its title bar has the first number; the notes; the second tab keeps its sheet and its mark, the cell is the first tab's)" \
        [list $a [expr {$n1 ne {} && $n2 ne {} && $n1 ne $n2}] [string match "*It is the sheet of tab \\\[$n2\\\]*" $box2] $::EXITS [tabs] \
              [expr {$front eq {.drw}}] [string match "xschem \\\[$n1\\\] - tb.sch*" $title] $got [second]] \
        [list {unsaved unsaved new} 1 1 0 2 1 1 [list [note_for "tab \[$n2\]"]] $SECOND]

    # THE CURE THE NOTE NAMES, FOLLOWED: go to that tab, File > Save as under another name
    to $::w1
    set t2 [wm title .]
    set other [file join $scratch tb_other.sch]
    set r [press {} [list xschem saveas $other schematic]]
    check "S2197-Q2 THE CURE, FOLLOWED: the tab the note names is brought in front (its title bar has the number the note said), File > Save as under another name: both sheets are kept, the cell as the first tab saved it (RD gone, R1 there) and the other file with the second tab's sheet (R1 gone, RD there); nothing was asked (the title bar; asked; the cell RD, R1; the other file RD, R1; the tab shows the other file, unmarked)" \
        [list [string match "xschem \\\[$n2\\\] - tb.sch*" $t2] $r [saved_has $::TB RD] [saved_has $::TB R1] \
              [saved_has $other RD] [saved_has $other R1] [at] [xschem get modified]] \
        [list 1 {} 0 1 1 0 {0 tb_other.sch} 0]
    xschem set_modify 0 ; to .drw ; xschem set_modify 0
}

group T {
    # THE TAB MENU'S Save ON A TAB THAT IS NOT IN FRONT
    set p [pair tab]
    set n1 [num .drw] ; set n2 [num $::w1]
    set but .tabs[string map {.drw {}} $::w1]
    set a [press {no} [list tab_ctx_cmd $but save]]
    set got [notes]
    check "S2197-T1 THE TAB MENU'S `Save` ON A TAB THAT IS NOT IN FRONT, No at the save's question: the tab in front is the first one, before and after, and the note names the tab the menu was opened on by its number (the pair; the tab's button is there; asked; the tab in front; two numbers; the notes; the second tab keeps its sheet and its mark)" \
        [list $p [winfo exists $but] $a [cur] [expr {$n1 ne $n2}] $got [second]] \
        [list $PAIR 1 new .drw 1 [list [note_for "tab \[$n2\]"]] $SECOND]
    to $::w1 ; xschem set_modify 0 ; to .drw
}

group F {
    # File > Save IN THE TAB IN FRONT
    set p [pair tab]
    to $::w1
    set n2 [num $::w1]
    set title [wm title .]
    set a [press {no} {xschem save}]
    set got [notes]
    check "S2197-F1 File > Save IN THE TAB IN FRONT, No: the note names the tab in front by the number its title bar shows (the pair; asked; the title bar has the number; the notes; the tab keeps its sheet and its mark)" \
        [list $p $a [string match "xschem \\\[$n2\\\] - tb.sch*" $title] $got [second]] \
        [list $PAIR new 1 [list [note_for "tab \[$n2\]"]] $SECOND]
    check "S2197-K1 THE QUESTION ITSELF, asked of a tab: it says `this tab` four times, as it always did, and the note after it says `tab` too: the two read as one thought (the one question; its words)" \
        [list [llength $::texts] [lindex $::texts 0]] [list 1 [ask_for tab]]
    xschem set_modify 0 ; to .drw
}

group W {
    # A WINDOW OF ITS OWN
    set p [pair window]
    to $::w1
    set n2 [num $::w1]
    set top [xschem get top_path]
    set title {} ; catch {set title [wm title $top]}
    set a [press {no} {xschem save}]
    set got [notes]
    check "S2197-W1 A WINDOW OF ITS OWN (no tab strip), File > Save in it, No: the note says `window` and the number its title bar shows, and `go to that window` (the pair; a window of its own; asked; the title bar has the number; the notes; the window keeps its sheet and its mark)" \
        [list $p [expr {$top ne {}}] $a [string match "xschem \\\[$n2\\\] - tb.sch*" $title] $got [second]] \
        [list $PAIR 1 new 1 [list [note_for "window \[$n2\]"]] $SECOND]
    check "S2197-K2 THE QUESTION ITSELF, asked of A WINDOW OF ITS OWN: it says `this window` where it said `this tab`, the word of the note that follows a No (the one question; its words)" \
        [list [llength $::texts] [lindex $::texts 0]] [list 1 [ask_for window]]
    xschem set_modify 0 ; to .drw
}

group N {
    # THE TAB STRIP OFF: the main window is a window too. The second window saves, the main
    # window holds an unsaved edit and is asked.
    reset
    set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update
    reset
    xschem new_schematic create_window {} $::TB ; upd
    set ::w1 [cur]
    del R1 ; set r [xschem save] ; upd
    file mtime $::TB $::T0
    to .drw ; del RD ; upd
    set n1 [num .drw]
    set strip 0 ; catch {set strip [winfo ismapped .tabs]}
    set a [press {no} {xschem save}]
    set got [notes]
    check "S2197-K3 THE TAB STRIP OFF, the file saved from a second window, File > Save in THE MAIN WINDOW, No: the question says `this window`, and the note says `window` and the main window's number (a second window; its save; no tab strip; asked; the question's words; the notes; the main window keeps its sheet and its mark)" \
        [list [expr {$::w1 ne {.drw}}] $r $strip $a [lindex $::texts 0] $got [has RD] [xschem get modified]] \
        [list 1 1 0 new [ask_for window] [list [note_for "window \[$n1\]"]] 0 1]
    xschem set_modify 0
    reset
    set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
    check "S2197-W9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
}

}

reset
set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
rename ::exit {} ; rename ::exit_2197 ::exit
finish
