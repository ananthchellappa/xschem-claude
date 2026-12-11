# test_door_refuses_while_form_holds_typed_2170.tcl -- issue 2170 (doc/claude/issues/2170-*.md;
# the card `a-property-forms-typed-edit-is-dropped-when-a-door-into-a-new-tab-is-taken-with-
# the-form-up`, answered `refuse`).
#
# Before: with the instance's `Edit Properties` form up (the key `q`) and something typed in
# it, a door that opens the block beside its bench (File > Open selected schematic in new
# window and its key Alt-e: open_sub_schematic; the Descend form's New tab and New window, and
# the Cadence-style Ctrl-Shift-x: hi_descend_newwin) asked `Already open` over the form and at
# OK made its tab; the form then stood over another tab than its own, and its OK wrote
# nothing. The form floats, no command waits under it and the window carries no mark, so issue
# 2110's test did not see it. Now the door asks the form too (newwin_form_typed,
# newwin_form_typed_say, newwin_busy_refusal in src/xschem.tcl): refused with one sentence
# before `Already open`, the form stays with what was typed, and its OK then writes it.
#
#   D2170-F*  the form up with one letter typed in its name field (the state of the card):
#             each door is refused with the one sentence and nothing else; then the form's OK
#   D2170-G*  what must stay: the form up with nothing typed, the form on another tab's
#             instance, no form
#   D2170-J*  the join with issue 2165: the form's own sheet is not in front (another tab,
#             one level down): the door is not refused, and the form's OK writes once its
#             sheet is in front again
#   D2170-N1  both arms: the test calls nothing of Tk where there is no display
#   D2170-L*  the session log: a refused press leaves no live line (runs with --logdir)
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name door_form_typed_2170
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

set FORM_CIW {^Press OK or Cancel in the Edit Properties form first: it holds changes that are not applied, so nothing was opened}
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks ; update } }
proc close_form {} { catch {while {[winfo exists .dialog]} { catch {slickprop::cancel} ; catch {destroy .dialog} ; update }} }
# the key `q` on the selected block, as the engine's key handler takes it
proc form_on {nm} {
    close_form
    sel $nm
    xschem callback .drw 2 300 300 113 0 0 0
    settle
    return [expr {[winfo exists .dialog.fnav] && [info exists ::slickprop_form_open] && $::slickprop_form_open}]
}
proc field {} { if {[catch {$::slickprop::cur(entry,name) get} v]} { return NOFIELD } ; return $v }
# one letter typed at the end of the form's name field
proc type_q {} {
    set e $::slickprop::cur(entry,name)
    focus -force $e ; settle
    $e icursor end
    $e insert end q
    event generate $e <KeyRelease> -keysym q
    settle
}
proc names {} {
    set o {} ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lappend o [xschem getprop instance $i name] }
    return $o
}
# one press of a door while the form holds the typed letter
proc f_press {door} {
    quiet
    set s0 [stands]
    set l0 [llength [loglines]] ; set b0 [logsize] ; set c0 [logcount]
    if {[catch {uplevel #0 $door} e]} { set ::f_rc "RAISED:$e" } else { set ::f_rc ran }
    settle
    set ::f_slice [logslice $b0]
    set ::f_seen [list $::asked $::boxes [said $::FORM_CIW] [said "nothing was opened \\($::f_verb\\)\$"] [sline]]
    set ::f_after [list [expr {[stands] eq $s0}] [winfo exists .dialog.fnav] [field]]
    set ::f_log [list [lrange [loglines] $l0 end] [logdeclined $c0]]
}

group F {
    if {!$GUI} {
        puts "skip: D2170-F0 D2170-F1 D2170-F2 D2170-F3 D2170-F4 D2170-F5 D2170-F9 the property form needs a display"
    } else {
        # the Cadence-style key as the user's settings bind it: the rc's own line, and the
        # proc it names (utils/cadence_nav.tcl)
        set rcline {}
        set fd [open [file join $repo src cadence_style_rc] r] ; set rctext [read $fd] ; close $fd
        regexp -line {^bind \.drw <Control-Shift-Key-X>\s+\{.*\}\s*$} $rctext rcline
        catch {source [file join $repo utils cadence_nav.tcl]}
        set bound [expr {$rcline ne {} && ![catch {uplevel #0 $rcline}]}]
        fresh
        set up [form_on x1]
        set clean [slickprop::is_dirty]
        type_q
        check "D2170-F0 (fixture) THE STATE OF THE CARD: the key `q` on the block opens `Edit Properties`, one letter is typed in its name field, the form holds something that is not applied, and the window carries NO mark: no command waits under the form (the Cadence-style key bound from the rc's own line; the form up; it held nothing before the letter; the field; it holds something now; the window's mark; the sheet not edited yet)" \
            [list $bound $up $clean [field] [slickprop::is_dirty] [xschem get semaphore] [xschem get modified]] {1 1 0 x1q 1 0 0}
        close_form
        set ::aoq ok
        foreach {row door doorname VERB} {
            F1 {focus -force .drw ; update ; event generate .drw <Control-Shift-Key-X> -x 300 -y 300} {the Cadence-style key Ctrl-Shift-x, pressed on the canvas as a key (the road of the card)} {Descend}
            F2 {menu_action_logged open_sub_schematic} {File > Open selected schematic in new window (the File menu's own command)} {Open in new window}
            F3 {by_hand {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit}} {the Descend form's New tab} {Descend}
            F4 {xschem callback .drw 2 300 300 101 0 0 8} {Alt-e, the key of the File menu's entry} {Open in new window}
            F5 {ciw_type {open_sub_schematic x1}} {the door's line typed in the Command window} {Open in new window}
        } {
            fresh ; set w0 [cur]
            set up [form_on x1]
            type_q
            set ::f_verb $VERB ; set ::f_rc {} ; set ::f_seen {} ; set ::f_after {} ; set ::f_log {} ; set ::f_slice {}
            f_press $door
            # THE USER'S NEXT ACTION: the form's OK, back on the form
            quiet
            set okrc [catch {.dialog.fb.ok invoke} okr] ; settle
            set after_ok [list $okrc [winfo exists .dialog] [cur] [at] [expr {[lsearch -exact [names] x1q] >= 0}] [expr {[lsearch -exact [names] x1] >= 0}] [xschem get modified] [said {nothing was changed}]]
            check "D2170-$row `Edit Properties` IS UP WITH ONE LETTER TYPED, THEN $doorname: THE DOOR REFUSES with the one sentence and nothing else: `Already open` is not asked, no box, no tab, nothing written or unselected, the form stays with what was typed; AND THE FORM'S OK THEN WRITES IT ({the form came; the door ran}; {`Already open` asked; boxes; the sentence in the Command window; it names the door; the status line}; {everything as it was; the form still up; its name field}; then OK: {raised; the form closed; the tab in front; level and sheet; the block has the typed name; the old name is gone; `*`; 'nothing was changed' said})" \
                [list [list $up $::f_rc] $::f_seen $::f_after $after_ok] \
                [list {1 ran} [list 0 0 1 1 "Press OK or Cancel in the Edit Properties form first ($VERB)"] {1 1 x1q} [list 0 0 $w0 {0 tb.sch} 1 0 1 0]]
            if {$row eq {F2}} { set ::l_menu $::f_log ; set ::l_menu_slice $::f_slice }
            if {$row eq {F5}} { set ::l_typed $::f_log ; set ::l_typed_slice $::f_slice }
            close_form ; tabs_gone $w0
            xschem set_modify 0
        }
        check "D2170-F9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

group G {
    if {!$GUI} {
        puts "skip: D2170-G1 D2170-G2 D2170-G3 the property form, the box `Already open` and a tab need a display"
    } else {
        # the form up, NOTHING typed: the door is as it was
        fresh ; set w0 [cur]
        set up [form_on x1]
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {by_hand {open_sub_schematic}} r] ; settle
        check "D2170-G1 (guard) THE FORM IS UP AND HOLDS NOTHING TYPED: the door is not refused, it asks `Already open` once and at OK opens the block in a new tab, as before (the form up; it holds nothing; raised; answer; asked; the sentence said; tabs made; where the new tab stands)" \
            [list $up [slickprop::is_dirty] $rc $r $::asked [said $FORM_CIW] [expr {[xschem get ntabs] - $n0}] [at]] {1 0 0 1 1 0 1 {1 blk.sch}}
        close_form ; tabs_gone $w0 ; xschem set_modify 0
        # the form holds something typed for a block of ANOTHER tab: a door pressed in the tab
        # in front is as it was (the form's own tab is not the one the door leaves)
        fresh ; set w0 [cur]
        set up [form_on x1]
        type_q
        xschem new_schematic create {} $OTH ; settle
        set w1 [cur]
        xschem unselect_all
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {by_hand {open_sub_schematic}} r] ; settle
        check "D2170-G2 (guard) THE FORM HOLDS SOMETHING TYPED FOR A BLOCK OF ANOTHER TAB, and the door is pressed in the tab in front (nothing selected: this sheet once more): not refused for the form (the form up and typed; a second tab in front; raised; answer; the sentence said; tabs made)" \
            [list [list $up [field]] [expr {$w1 ne $w0}] $rc $r [said $FORM_CIW] [expr {[xschem get ntabs] - $n0}]] {{1 x1q} 1 0 1 0 1}
        close_form ; tabs_gone $w0 ; xschem set_modify 0
        # no form at all: the box and the tab, as before
        fresh ; set w0 [cur] ; sel x1
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {by_hand {open_sub_schematic}} r] ; settle
        check "D2170-G3 (guard) NO FORM: the door asks `Already open` once and at OK opens the block in a new tab (raised; answer; asked; the sentence said; tabs made; where the new tab stands)" \
            [list $rc $r $::asked [said $FORM_CIW] [expr {[xschem get ntabs] - $n0}] [at]] {0 1 1 0 1 {1 blk.sch}}
        tabs_gone $w0 ; xschem set_modify 0
    }
}

# ---- THE JOIN WITH ISSUE 2165 (the form belongs to a SHEET: one window, one level, one file;
# slickprop::home_away). The door asks that rule: it is refused only where the form's own sheet
# is in front, because only there the form's OK would write. Where the sheet is away (another
# tab in front, another level of the form's own window) issue 2165 keeps the typed edit: the
# form stays, and its OK writes once its sheet is in front again. So the door's sentence, which
# names OK, is never said where that OK would be refused.
#   D2170-J1  the first reader's steps `a_form2`: the form typed for a block of the bench's
#             tab, a click on the block's tab, the door taken there; then the hand's next
#             actions (the click back on the bench's tab, the form's OK)
#   D2170-J2  one level down in the form's own window: the door is not refused there; then
#             the way up and the form's OK
# a click on a tab's button, as a hand makes it
proc tab_click {w} {
    set b [expr {$w eq {.drw} ? {.tabs.x0} : ".tabs.[lindex [split $w .] 1]"}]
    if {[catch {$b invoke} e]} { return "RAISED:$e" }
    settle
    return [cur]
}
proc form_state {} { list [winfo exists .dialog.fnav] [field] }
group J {
    if {!$GUI} {
        puts "skip: D2170-J1 D2170-J2 D2170-J9 the property form and a tab need a display"
    } else {
        # J1: a second tab by the door, the form typed in the bench's tab, a click on the
        # block's tab, the door there (nothing selected: this sheet once more)
        fresh ; set w0 [cur]
        sel x1 ; quiet ; set ::aoq ok
        catch {by_hand {open_sub_schematic}} ; settle
        set w1 [cur]
        set back [tab_click $w0]
        set up [form_on x1]
        type_q
        set there [tab_click $w1]
        set f1 [form_state]
        xschem unselect_all
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {by_hand {open_sub_schematic}} r] ; settle
        set door [list $rc $r [said $FORM_CIW] [string match {Press OK or Cancel*} [sline]] [expr {[xschem get ntabs] - $n0}]]
        set f2 [form_state]
        # THE USER'S NEXT ACTIONS: a click on the bench's tab, then the form's OK
        set home [tab_click $w0]
        set f3 [form_state]
        quiet
        set okrc [catch {.dialog.fb.ok invoke} okr] ; settle
        set after_ok [list $okrc [winfo exists .dialog] [cur] [at] [expr {[lsearch -exact [names] x1q] >= 0}] [expr {[lsearch -exact [names] x1] >= 0}] [xschem get modified] [said {nothing was changed}]]
        check "D2170-J1 (the join with issue 2165; the first reader's steps `a_form2`) THE FORM HOLDS ONE TYPED LETTER FOR A BLOCK OF THE BENCH'S TAB, A CLICK ON THE BLOCK'S TAB, THE DOOR TAKEN THERE: the door is not refused and no sentence names OK; the form stays with what was typed all the way; AND BACK ON THE BENCH'S TAB THE FORM'S OK WRITES IT ({two tabs; the click went back to the bench; the form came; the click put the block's tab in front}; the form after that click; the door: {raised; answer; the sentence of issue 2170 said; the status line names OK; tabs made}; the form after the door; {the click put the bench in front}; the form there; then OK: {raised; the form closed; the tab in front; level and sheet; the block has the typed name; the old name is gone; `*`; 'nothing was changed' said})" \
            [list [list [expr {$w1 ne $w0}] [expr {$back eq $w0}] $up [expr {$there eq $w1}]] $f1 $door $f2 [expr {$home eq $w0}] $f3 $after_ok] \
            [list {1 1 1 1} {1 x1q} {0 1 0 0 1} {1 x1q} 1 {1 x1q} [list 0 0 $w0 {0 tb.sch} 1 0 1 0]]
        close_form ; tabs_gone $w0 ; xschem set_modify 0

        # J2: the form typed on the bench, the plain way down in the form's own window (the
        # key `e`, `Current window`: no door into a new tab), the door one level down
        fresh ; set w0 [cur]
        set up [form_on x1]
        type_q
        set dn [xschem descend] ; settle
        set lvl [at]
        set f1 [form_state]
        xschem unselect_all
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {by_hand {open_sub_schematic}} r] ; settle
        set door [list $rc $r [said $FORM_CIW] [string match {Press OK or Cancel*} [sline]] [expr {[xschem get ntabs] - $n0}]]
        set f2 [form_state]
        # THE USER'S NEXT ACTIONS: a click on the form's own tab, the way up, then the form's OK
        set home [tab_click $w0]
        xschem go_back ; settle
        set up_at [at]
        set f3 [form_state]
        quiet
        set okrc [catch {.dialog.fb.ok invoke} okr] ; settle
        set after_ok [list $okrc [winfo exists .dialog] [cur] [at] [expr {[lsearch -exact [names] x1q] >= 0}] [expr {[lsearch -exact [names] x1] >= 0}] [xschem get modified] [said {nothing was changed}]]
        check "D2170-J2 (the join with issue 2165) THE FORM HOLDS ONE TYPED LETTER, THE PLAIN WAY DOWN IN ITS OWN WINDOW, THE DOOR TAKEN ONE LEVEL DOWN: the form's own sheet is not in front, so the door is not refused and no sentence names an OK that would be refused there; AND AFTER THE WAY UP THE FORM'S OK WRITES IT ({the form came; the way down's answer; level and sheet}; the form one level down; the door: {raised; answer; the sentence of issue 2170 said; the status line names OK; tabs made}; the form after the door; {the click put the form's tab in front; level and sheet after the way up}; the form there; then OK: {raised; the form closed; the tab in front; level and sheet; the block has the typed name; the old name is gone; `*`; 'nothing was changed' said})" \
            [list [list $up $dn $lvl] $f1 $door $f2 [list [expr {$home eq $w0}] $up_at] $f3 $after_ok] \
            [list {1 1 {1 blk.sch}} {1 x1q} {0 1 0 0 1} {1 x1q} {1 {0 tb.sch}} {1 x1q} [list 0 0 $w0 {0 tb.sch} 1 0 1 0]]
        close_form ; tabs_gone $w0 ; xschem set_modify 0
        check "D2170-J9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

# the same test where there is no display (and on a display with no form on the screen): the
# form's mark alone, left set, refuses nothing, and nothing of Tk is called
group N {
    fresh ; set w0 [cur] ; sel x1
    quiet ; set ::aoq ok
    set m0 0 ; catch {set m0 $::slickprop_form_open}
    set ::slickprop_form_open 1
    set t [list [catch {newwin_form_typed} r] $r]
    set n0 [xschem get ntabs]
    set rc [catch {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit} r]
    upd
    set ::slickprop_form_open $m0
    check "D2170-N1 ON BOTH ARMS: the form's mark set and no such form on any screen: the test answers 0 without raising, and the Descend form's New tab opens the block in a new tab as before ({raised, answer} of the test; the door: raised, answer; the sentence said; tabs made; where the new tab stands)" \
        [list $t [list $rc $r] [said $FORM_CIW] [expr {[xschem get ntabs] - $n0}] [at]] {{0 0} {0 1} 0 1 {1 blk.sch}}
    tabs_gone $w0 ; xschem set_modify 0
}

group L {
    if {!$GUI || $LOG eq {}} {
        puts "skip: D2170-L1 D2170-L2 D2170-L3 D2170-L4 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        check "D2170-L1 THE SESSION LOG after the refused press of File > Open selected schematic in new window (row F2), up to the form's OK: no live line is left for a door that opened nothing (the new lines that are no comment; the comments of a line that did not run)" \
            $::l_menu {{} {}}
        check "D2170-L2 THE SESSION LOG after the door's line typed in the Command window was refused (row F5): no live line, and the line as a comment (the new lines that are no comment; the comment)" \
            $::l_typed {{} {{# declined: open_sub_schematic x1}}}
        foreach {row slice what} [list L3 $::l_menu_slice {the File menu's entry (row F2)} L4 $::l_typed_slice {the line typed in the Command window (row F5)}] {
            fresh ; set w0 [cur] ; sel x1
            quiet ; set s0 [stands]
            set ok [replay_slice $slice] ; update
            check "D2170-$row A REPLAY OF THE PART OF THE LOG WRITTEN AT THE REFUSED PRESS of $what, with no form up: it opens no tab the session never had; the bench, what is selected and what stands beside it are as they were (replayed; everything as it was)" \
                [list $ok [expr {[stands] eq $s0}]] {1 1}
            tabs_gone $w0 ; xschem set_modify 0
        }
    }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
