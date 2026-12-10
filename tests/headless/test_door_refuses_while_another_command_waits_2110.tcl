# test_door_refuses_while_another_command_waits_2110.tcl -- issue 2110
# (doc/claude/issues/2110-*.md; the card `door-into-a-new-window-pressed-while-a-keys-dialog-
# waits-still-asks-already-open`, answered `inside`).
#
# Before: the doors that open a block beside its bench (File > Open selected schematic in new
# window and its key Alt-e: open_sub_schematic; the Descend form's New tab and New window, and
# the Cadence-style Ctrl-Shift-x: hi_descend_newwin) refused while a form of a MENU's command
# waited in the window (issue 2075's join), and still asked `Already open` while the dialog of
# a KEY waited: the one mark on the window was taken for the pressing key's own. Now the door
# asks the fact itself (newwin_other_command_waits, newwin_inside_wait, src/xschem.tcl): the
# window is marked and the press came out of the event loop of a command that waits. One more
# door, older: File > Open selected schematic in new window with NOTHING selected.
#
#   T2110-K*  Shift+B's dialog waits (the state of the card): each door is refused with the
#             one sentence and nothing else
#   T2110-K5  Tools > Insert text's form waits, nothing selected, the File menu's entry
#   T2110-G*  what must stay: the box with no other command under way, a key's own mark, a
#             wait that marks nothing
#   T2110-N1  the same test where there is no display
#   T2110-K6  Shift+B's dialog waits, the door's line typed in the Command window
#   T2110-L1 L2  the session log: a refused press leaves no live line (runs with --logdir)
#   T2110-L3     a refused press takes nothing from the line of the pick that waits
#   T2110-L4 L5  a replay of what a refused press wrote opens no tab
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name door_waits_2110
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

# one press of a door while the dialog waits: what stood before, what was asked and said,
# what stands after it, what the session log got
proc k_press {door selx} {
    if {$selx} { sel x1 } else { xschem unselect_all }
    set f0 [focus]
    set ::k_before [list [expr {[xschem get semaphore] > 0}] [winfo exists .dialog]]
    quiet
    set s0 [stands]
    set l0 [llength [loglines]] ; set b0 [logsize]
    if {[catch {uplevel #0 $door} e]} { set ::k_rc "RAISED:$e" } else { set ::k_rc ran }
    catch {update}
    set ::k_slice [logslice $b0]
    set ::k_seen [list $::asked $::boxes [said $::BUSY_CIW] [said "nothing was opened \\($::k_verb\\)\$"] [sline]]
    set ::k_after [list [expr {[stands] eq $s0}] [winfo exists .dialog] [expr {[focus] eq $f0}]]
    set ::k_log [lrange [loglines] $l0 end]
}

group K {
    if {!$GUI} {
        puts "skip: T2110-K1 T2110-K2 T2110-K3 T2110-K4 T2110-K5 T2110-K6 T2110-K9 a dialog that waits needs a display"
    } else {
        # the Cadence-style key as the user's settings bind it: the rc's own line, and the
        # proc it names (utils/cadence_nav.tcl)
        set rcline {}
        set fd [open [file join $repo src cadence_style_rc] r] ; set rctext [read $fd] ; close $fd
        regexp -line {^bind \.drw <Control-Shift-Key-X>\s+\{.*\}\s*$} $rctext rcline
        catch {source [file join $repo utils cadence_nav.tcl]}
        set bound [expr {$rcline ne {} && ![catch {uplevel #0 $rcline}]}]
        check "T2110-K0 the Cadence-style rc binds Ctrl-Shift-x to a Tk binding of the canvas, and the row below presses that binding" $bound 1
        set ::aoq cancel
        foreach {row door name VERB kb opener selx} {
            K1 {menu_action_logged open_sub_schematic} {File > Open selected schematic in new window (the File menu's own command)} {Open in new window} 1 KEYB 1
            K2 {focus -force .drw ; update ; event generate .drw <Control-Shift-Key-X> -x 300 -y 300} {the Cadence-style key Ctrl-Shift-x, pressed on the canvas as a key} {Descend} 0 KEYB 1
            K3 {by_hand {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit}} {the Descend form's New tab} {Descend} 1 KEYB 1
            K4 {xschem callback .drw 2 300 300 101 0 0 8} {Alt-e, the key of the File menu's entry} {Open in new window} 1 KEYB 1
            K5 {menu_action_logged open_sub_schematic} {File > Open selected schematic in new window with NOTHING selected} {Open in new window} 1 PLACE 0
        } {
            fresh
            del RD
            set w0 [cur]
            set sem0 [xschem get semaphore]
            set ::k_verb $VERB ; set ::k_rc {} ; set ::k_before {} ; set ::k_seen {} ; set ::k_after {} ; set ::k_log {}
            if {$opener eq {KEYB}} {
                set what {SHIFT+B'S DIALOG `Text input` WAITS (a key's dialog: one mark on the window, taken for the key's own)}
                set did [while_dialog $KEYB [list k_press $door $selx]]
            } else {
                set what {THE FORM OF Tools > Insert text WAITS (a menu's command)}
                set did [while_dialog {xschem place_text} [list k_press $door $selx]]
            }
            set sem1 [expr {[xschem get semaphore] == $sem0}]
            # the refusal pushed no undo step and took none: one `u` gives back the device
            # that was deleted before the press
            catch {xschem undo} ; set u1 [has RD]
            check "T2110-$row $what, THEN $name: THE DOOR REFUSES with the one sentence and nothing else: `Already open` is not asked, no box, no tab, nothing written or unselected, the dialog still waits ({the dialog came and the door ran}; {the window marked, the dialog up}; {`Already open` asked; boxes; the sentence in the Command window; it names the door; the status line}; {everything as it was; the dialog still up; the keyboard where it was}; the window's mark after the dialog is closed; one `u` then gives back the device deleted before the press)" \
                [list [list $did $::k_rc] $::k_before $::k_seen $::k_after $sem1 $u1] \
                [list {done ran} {1 1} [list 0 0 1 1 "Close the dialog of the command under way first, or let it end ($VERB)"] [list 1 1 $kb] 1 1]
            if {$row eq {K1}} { set ::l1 $::k_log ; set ::l1slice $::k_slice }
            tabs_gone $w0
            xschem set_modify 0
        }
        # the door's line typed in the Command window itself while Shift+B's dialog waits
        fresh ; del RD ; set w0 [cur]
        set ::k6 {} ; set ::k6_log {}
        set did [while_dialog $KEYB {
            sel x1 ; quiet ; set s0 [stands]
            set l0 [llength [loglines]] ; set c0 [logcount] ; set b0 [logsize]
            set how [ciw_type open_sub_schematic]
            catch {update}
            set ::k6_slice [logslice $b0]
            set ::k6 [list [string match typed* $how] $::asked $::boxes [said $::BUSY_CIW] [expr {[stands] eq $s0}] [winfo exists .dialog]]
            set ::k6_log [list [lrange [loglines] $l0 end] [logdeclined $c0]]
        }]
        check "T2110-K6 SHIFT+B'S DIALOG WAITS, THEN `open_sub_schematic` TYPED IN THE COMMAND WINDOW: refused with the one sentence and nothing else ({the dialog came and the line ran}; {typed; `Already open` asked; boxes; the sentence said; everything as it was; the dialog still up})" \
            [list $did $::k6] {done {1 0 0 1 1 1}}
        tabs_gone $w0 ; xschem set_modify 0
        set ::aoq ok
        check "T2110-K9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

group L {
    if {!$GUI || $LOG eq {}} {
        puts "skip: T2110-L1 T2110-L2 T2110-L3 T2110-L4 T2110-L5 T2110-L6 T2110-L7 T2110-L8 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        check "T2110-L1 THE SESSION LOG after the refused press of File > Open selected schematic in new window (row K1): no live line is left for a door that opened nothing (the lines that are no comment)" \
            $::l1 {}
        # the line of the command that waits is its own: a line typed in the Command window
        # whose form waits (the Command window writes it after the form), once with nothing
        # pressed while it waits and once with a door refused there that no wrapper writes
        # (the Descend form's New tab). Nothing is selected inside the wait: a line logged
        # there would end the comparison before it began.
        set got {}
        foreach press {0 1} {
            fresh ; del RD ; set w0 [cur]
            set l0 [llength [loglines]] ; set c0 [logcount] ; set ::l3_said $press
            if {$press} {
                set did [while_dialog {ciw_type {xschem place_text}} {quiet ; catch {by_hand {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit}} ; set ::l3_said [said $::BUSY_CIW]}]
            } else {
                set did [while_dialog {ciw_type {xschem place_text}} {quiet}]
            }
            lappend got [list $did [lrange [loglines] $l0 end] [logdeclined $c0]] $::l3_said
            tabs_gone $w0 ; xschem set_modify 0
        }
        check "T2110-L3 A DOOR REFUSED WHILE THE FORM OF A LINE TYPED IN THE COMMAND WINDOW WAITS TAKES NOTHING FROM THAT LINE'S OWN ENTRY IN THE SESSION LOG: `xschem place_text` typed, its form given up: the line is written as typed, with a refused press of the Descend form's New tab inside its wait as with none ({the form came; the new lines that are no comment; the comments} with nothing pressed; the same with the press; the sentence was said at the press)" \
            [list [lindex $got 0] [expr {[lindex $got 2] eq [lindex $got 0]}] [lindex $got 3]] {{done {{xschem place_text}} {}} 1 1}
        # A REPLAY ENDS WHERE THE SESSION ENDED: the part of the log each refused press wrote,
        # given back with the bench as it stood at the press and no command waiting
        foreach {row slice what} [list L4 $::l1slice {the File menu's entry (row K1)} L5 $::k6_slice {the line typed in the Command window (row K6)}] {
            fresh ; del RD ; set w0 [cur] ; sel x1
            quiet ; set s0 [stands]
            set ok [replay_slice $slice] ; update
            check "T2110-$row A REPLAY OF THE PART OF THE LOG WRITTEN AT THE REFUSED PRESS of $what, with no command waiting: it opens no tab the session never had; the bench, its edit, what is selected and its autosave file are as they were (replayed; everything as it was)" \
                [list $ok [expr {[stands] eq $s0}]] {1 1}
            tabs_gone $w0 ; xschem set_modify 0
        }
        # THE SAME DOOR GIVEN UP AT ITS QUESTION, nothing waiting: `Already open` answered
        # Cancel at the File menu's own entry, and at the door's line typed in the Command window
        fresh ; del RD ; set w0 [cur] ; sel x1
        quiet ; set ::aoq cancel ; set n0 [xschem get ntabs]
        set l0 [llength [loglines]] ; set c0 [logcount] ; set z0 [logsize]
        set how [menu_pick File {Open selected schematic in new window}] ; update
        check "T2110-L6 THE SESSION LOG AFTER File > Open selected schematic in new window WAS ANSWERED Cancel AT `Already open`, nothing waiting: no live line, and the comment the tree writes for a door that did nothing (picked; asked; tabs made; the new lines that are no comment; the comment)" \
            [list $how $::asked [expr {[xschem get ntabs] - $n0}] [lrange [loglines] $l0 end] [logdeclined $c0]] \
            {picked 1 0 {} {{# declined: open_sub_schematic}}}
        set seg [logslice $z0]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; del RD ; set w0 [cur] ; sel x1
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set ok [replay_slice $seg] ; update
        check "T2110-L7 A REPLAY OF THAT PART OF THE LOG, the bench as it stood at the press: nothing is asked and no tab is made that the session never had (replayed; `Already open` asked; tabs made)" \
            [list $ok $::asked [expr {[xschem get ntabs] - $n0}]] {1 0 0}
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; del RD ; set w0 [cur] ; sel x1
        quiet ; set ::aoq cancel ; set n0 [xschem get ntabs]
        set l0 [llength [loglines]] ; set c0 [logcount]
        set how [ciw_type {open_sub_schematic}] ; update
        check "T2110-L8 THE SAME Cancel AFTER THE DOOR'S LINE WAS TYPED IN THE COMMAND WINDOW: no live line, the typed line as a comment (typed; asked; tabs made; the new lines that are no comment; the comment)" \
            [list [string match typed* $how] $::asked [expr {[xschem get ntabs] - $n0}] [lrange [loglines] $l0 end] [logdeclined $c0]] \
            {1 1 0 {} {{# declined: open_sub_schematic}}}
        tabs_gone $w0 ; xschem set_modify 0
        set ::aoq ok
        check "T2110-L2 THE SESSION LOG after the door's line typed in the Command window was refused (row K6): no live line, and the line as a comment (the new lines that are no comment; the comment)" \
            $::k6_log {{} {{# declined: open_sub_schematic}}}
    }
}

group G {
    if {!$GUI} {
        puts "skip: T2110-G1 T2110-G2 T2110-G3 the box `Already open` and a tab need a display"
    } else {
        # no other command under way: the box, and at OK the tab
        fresh ; del RD ; set w0 [cur] ; sel x1
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {by_hand {open_sub_schematic}} r] ; update
        check "T2110-G1 (guard) NO OTHER COMMAND UNDER WAY: the door asks `Already open` once and at OK opens the block in a new tab, as before (raised; answer; asked; the sentence said; tabs made; where the new tab stands)" \
            [list $rc $r $::asked [said $BUSY_CIW] [expr {[xschem get ntabs] - $n0}] [at]] {0 1 1 0 1 {1 blk.sch}}
        tabs_gone $w0 ; xschem set_modify 0
        # a key of the editor's table that runs the door itself: the one mark is that key's own
        fresh ; del RD ; sel x1
        quiet ; set ::aoq cancel
        set sem0 [xschem get semaphore]
        xschem set semaphore [expr {$sem0 + 1}] ; set ::key_mark_win [cur]
        set rc [catch {by_hand {open_sub_schematic}} r]
        unset -nocomplain ::key_mark_win ; xschem set semaphore $sem0
        update
        check "T2110-G2 (guard) THE ONE MARK ON THE WINDOW IS THE PRESSING KEY'S OWN (a key of the editor's table whose script runs the door, nothing else under way): not refused, `Already open` is asked as before (raised; answer; asked; the sentence said)" \
            [list $rc $r $::asked [said $BUSY_CIW]] {0 0 1 0}
        # a wait that marks nothing (a script's vwait): the door opens as before
        quiet ; set ::aoq cancel ; set ::g3 {} ; sel x1
        after 10 {set ::g3 [list [catch {by_hand {open_sub_schematic}} r] $r] ; set ::g3d 1}
        vwait ::g3d
        check "T2110-G3 (guard) THE DOOR PRESSED FROM THE EVENT LOOP OF A WAIT WHILE THE WINDOW IS NOT MARKED BUSY (a script that waits): not refused, `Already open` is asked as before ({raised, answer}; asked; the sentence said)" \
            [list $::g3 $::asked [said $BUSY_CIW]] {{0 0} 1 0}
        set ::aoq ok
        xschem set_modify 0
    }
}

# the same test with no display: the state a key's dialog leaves (one mark, and the word
# that it is a key's), the door run from the event loop of a wait
group N {
    fresh ; del RD ; sel x1
    quiet
    set s0 [stands]
    set sem0 [xschem get semaphore]
    xschem set semaphore [expr {$sem0 + 1}] ; set ::key_mark_win [cur]
    set ::n1 {}
    after 10 {set ::n1 [list [catch {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit} r] $r] ; set ::n1d 1}
    vwait ::n1d
    unset -nocomplain ::key_mark_win ; xschem set semaphore $sem0
    check "T2110-N1 ON BOTH ARMS: one mark on the window and the word that it is a key's, the Descend form's New tab run from the event loop of a wait: refused with the sentence, nothing else ({raised, answer}; the sentence in the Command window; it names the door; everything as it was)" \
        [list $::n1 [said $BUSY_CIW] [said {nothing was opened \(Descend\)$}] [expr {[stands] eq $s0}]] {{0 0} 1 1 1}
    xschem set_modify 0
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
