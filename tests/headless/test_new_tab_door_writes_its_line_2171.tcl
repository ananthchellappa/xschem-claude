# test_new_tab_door_writes_its_line_2171.tcl -- issue 2171 (doc/claude/issues/2171-*.md; the
# card `the-door-into-a-new-tab-writes-no-line-that-makes-its-tab-into-the-session-log`,
# answered `repair`).
#
# Before: File > Open selected schematic in new window (open_sub_schematic; its key Alt-e and
# the door's line typed in the Command window too) left `xschem unselect_all` and the way
# down's own line `xschem descend -inst <name>` in the session log and no line that makes the
# tab. A replay of the log ran that way down on the bench's tab, stopped at `instance not
# found` one line later, and ended with one tab where the session had three. The Descend
# form's New tab and New window and the Cadence-style Ctrl-Shift-x (hi_descend_newwin) wrote
# the same two lines. Now each door that made its tab writes ONE line of its own, the form a
# script uses (`open_sub_schematic <name>`; `hi_descend_newwin <name> <view> <tab|window> <n>
# <mode>`), its way down runs with its own line kept out of the log (newwin_door_descend,
# src/xschem.tcl), and a door whose tab was made and taken down again leaves a comment and no
# live line (newwin_door_taken_down).
#
#   D2171-U*  both arms: the door opens as before, and the scope that keeps lines out of the
#             log is closed again on every way out
#   D2171-L*  the session log and its replay (a session started with --logdir, a display):
#             each door's lines; a replay on the bench; the card's road of three tabs replayed
#             here and in a FRESH xschem; the doors that were refused or given up
#   D2171-Q*  the same class at two other doors of the File menu (--logdir, a display):
#             `Quit Xschem` given up at its question and `Close schematic` answered Cancel
#             leave the comment of a door that was stopped and no live line
#   D2171-T*  the repair pass, ruling R2: a hand's change of tab (REAL events on the tab's
#             button, and the key's road) is a line of the log; a road with a click on a
#             tab replays in a fresh xschem to the session's end
#   D2171-W*  the last pass, rulings L1 and L2: the typed text is cut into COMMANDS (W1 on
#             every arm; W2 to W5 by the real road); Ctrl-Tab by the real key writes the
#             tab's line (W6)
#   D2171-R*  the repair pass, rulings R1, R3, R4, R5: a typed line that did work and then met
#             a door that was stopped stays a live line; the door's line carries the copy of
#             a bus instance and the `Yes` of the own-schematic question; `Close schematic`
#             answered Cancel with the unsaved sheet a level above; every way the Quit ends
#             nothing
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name new_tab_door_line_2171
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

# where a session ended: every tab's level, sheet, devices and `*`, the tab in front, and
# what stands beside the cells. The same text is handed to the fresh xschem of row L6.
set ENDSTATE {
proc endstate2171 {dir} {
    set here [xschem get current_win_path] ; set r {}
    foreach {w name} [xschem tab_list] {
        if {[catch {xschem new_schematic switch $w}]} continue
        catch {update}
        set nm {} ; set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { lappend nm [xschem getprop instance $i name] }
        lappend r [list $w [xschem get currsch] [file tail [xschem get schname]] [lsort $nm] [xschem get modified] [xschem get wires] [xschem get sch_path]]
    }
    catch {xschem new_schematic switch $here} ; catch {update}
    return [list tabs [xschem get ntabs] front $here sheets $r beside [lsort [glob -nocomplain -directory $dir -tails *~* .tb* .blk*]]]
}
}
eval $ENDSTATE
proc live {seg} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string index $l 0] ne {#} && [string trim $l] ne {}} { lappend o $l } }
    return $o
}
proc comments {seg pat} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string match $pat $l]} { lappend o $l } }
    return $o
}
# a click on the block, as a hand selects it (the click is a line of the log)
proc click_x1 {} {
    xschem unselect_all
    set w [cur]
    set sx [expr {int((500 + [xschem get xorigin]) / [xschem get zoom])}]
    set sy [expr {int((0 + [xschem get yorigin]) / [xschem get zoom])}]
    catch {xschem callback $w 4 $sx $sy 0 1 0 0 ; xschem callback $w 5 $sx $sy 0 1 0 256}
    upd
    return [lindex [xschem selected_set] 0]
}
set FORMLINE [list hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit]

# ---- both arms: the door opens as before, and the log's scope is closed on every way out
group U {
    foreach {row door doorname} {
        U1 {open_sub_schematic} {File > Open selected schematic in new window (open_sub_schematic, the block selected)}
        U2 {open_sub_schematic x1} {the same door by the block's name, the line it writes (nothing selected)}
        U3 {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit} {the Descend form's New tab (hi_descend_newwin)}
    } {
        fresh ; del RD ; set w0 [cur]
        if {$row eq {U2}} { xschem unselect_all } else { sel x1 }
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {uplevel #0 $door} r] ; upd
        set inhere [list [expr {[cur] ne $w0}] [at] [has R1] [xschem get actionlog_suppress]]
        xschem go_back 0 ; upd
        set above [list [at] [has RD] [xschem get modified]]
        check "D2171-$row $doorname, the bench edited: the block opens in a new tab, one level down, above it the bench with its unsaved edit, and the scope that keeps lines out of the session log is closed again (raised; answer; tabs made; {a new tab in front; level and sheet; the block's own device; the log's scope}; one way up there: {level and sheet; the device deleted on the bench is back; `*`})" \
            [list $rc $r [expr {[xschem get ntabs] - $n0}] $inhere $above] [list 0 1 1 {1 {1 blk.sch} 1 0} {{0 tb.sch} 0 1}]
        tabs_gone $w0 ; xschem set_modify 0
    }
    # the way down refused AFTER the tab was made (the block's schematic is not there): the
    # tab is taken down again, the sentence is said, and the scope is closed
    foreach {row door doorname} {
        U4 {open_sub_schematic} {File > Open selected schematic in new window}
        U5 {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit} {the Descend form's New tab}
    } {
        fresh ; set w0 [cur] ; sel x1
        file rename $BLK $BLK.keep
        quiet ; set ::aoq ok ; set n0 [xschem get ntabs]
        set rc [catch {uplevel #0 $door} r] ; upd
        file rename $BLK.keep $BLK
        check "D2171-$row $doorname, THE BLOCK'S SCHEMATIC NOT THERE: nothing is opened, the bench's tab is in front as it was, the way down's own sentence is said, and the log's scope is closed again (raised; the answer is no; tabs made; the tab in front; level and sheet; the sentence said; the log's scope)" \
            [list $rc [expr {$r eq {} || $r eq {0}}] [expr {[xschem get ntabs] - $n0}] [expr {[cur] eq $w0}] [at] [said {is not there: blk.sch}] [xschem get actionlog_suppress]] \
            [list 0 1 0 1 {0 tb.sch} 1 0]
        tabs_gone $w0 ; xschem set_modify 0
    }
}

# the card's road, every step a line of the session log (the wrapper of a menu's pick)
proc L {cmd} { set rc [catch {menu_action_logged $cmd} e] ; upd ; if {$rc} { puts "note: step {$cmd} raised: [string range $e 0 120]" ; incr ::l_raised } }
proc Ldel {nm} { L {xschem unselect_all} ; L "xschem select instance [idx $nm]" ; L {xschem delete} ; L {xschem unselect_all} }
proc Lsel {nm} { L {xschem unselect_all} ; L "xschem select instance [idx $nm]" }
# A CLICK ON A TAB, by real events on its button: the pointer is put on the button first (the
# tab's own bindings ask which window is under the pointer), then a press and a release there.
# The button is found by the window its command names (the fourth word).
proc tabbut {w} {
    set tb {}
    foreach b [winfo children .tabs] { if {![catch {$b cget -command} c] && [lindex $c 3] eq $w} { set tb $b } }
    return $tb
}
proc tabclick {w} {
    set b [tabbut $w]
    if {$b eq {}} { puts "note: no tab button for $w" ; incr ::l_raised ; return none }
    catch {lower .ciw} ; catch {raise .} ; update
    set x [expr {[winfo width $b] / 2}] ; set y [expr {[winfo height $b] / 2}]
    set rx [expr {[winfo rootx $b] + $x}] ; set ry [expr {[winfo rooty $b] + $y}]
    event generate $b <Motion> -warp 1 -x $x -y $y ; update
    event generate $b <Enter> -x $x -y $y ; update
    if {[catch {
        event generate $b <ButtonPress-1> -x $x -y $y -rootx $rx -rooty $ry ; update
        event generate $b <ButtonRelease-1> -x $x -y $y -rootx $rx -rooty $ry ; update
    } e]} { puts "note: the click on the tab of $w raised: [string range $e 0 120]" ; incr ::l_raised }
    upd
    return [cur]
}
proc road {door} {
    set w0 [cur]
    Ldel RD ; Lsel x1 ; L $door ; set w1 [cur]
    tabclick $w0 ; Ldel R1 ; Lsel x1 ; L {xschem descend} ; L {xschem unselect_all}
    tabclick $w1 ; L {xschem go_back}
    L [list xschem new_schematic create {} $::TB]
    Ldel V1 ; L {xschem clear force}
    tabclick $w0 ; L {xschem go_back}
}
# a FRESH xschem: the bench on its start line, the part of the log replayed, the end written
proc fresh_replay {seg {bench {}} {asksave {}}} {
    if {$bench eq {}} { set bench $::TB }
    set out [file join $::scratch fresh.out]
    set pr  [file join $::scratch fresh_probe.tcl]
    set rc  [file join $::scratch fresh_rc]
    set sg  [file join $::scratch fresh_seg.log]
    file delete -force $out
    set f [open $sg w] ; fconfigure $f -translation binary ; puts -nonewline $f $seg ; close $f
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 1\nset tabbed_interface 1\nset netlist_dir {$::netlist_dir}"
    wfile $pr [string map [list @OUT@ $out @SEG@ $sg @DIR@ $::scratch @END@ $::ENDSTATE @SAVE@ $asksave] {
@END@
set ::f2said {} ; set ::f2asked 0 ; set ::f2boxes 0
catch {rename ::ciw_echo ::ciw_echo_f2}
proc ::ciw_echo {line {tag {}}} { lappend ::f2said $line ; return }
# the one question of the road (the third tab on the bench, `xschem new_schematic create`,
# which asks a script as it asks a hand) is answered as the session answered it; any other
# box is counted and given up
catch {rename ::already_open_question ::already_open_question_f2}
proc ::already_open_question {args} { incr ::f2asked ; return ok }
foreach b {alert_ tk_messageBox} { catch {rename ::$b ::${b}_f2} }
proc ::alert_ {args} { incr ::f2boxes ; return 1 }
proc ::tk_messageBox {args} { incr ::f2boxes ; return cancel }
# the questions a replayed line may ask: `Ask Save` (a Quit, the own-schematic question) and
# the form `Input number` (a bus instance): counted, and answered Cancel (or as the row says)
set ::f2asksave 0 ; set ::f2inputs 0
catch {rename ::ask_save ::ask_save_f2}
proc ::ask_save {args} { incr ::f2asksave ; return {@SAVE@} }
catch {rename ::input_line ::input_line_f2}
proc ::input_line {args} { incr ::f2inputs ; return {} }
proc f2go {} {
    set ok {} ; set rc [catch {set ok [replay_action_log_run {@SEG@}]} e]
    catch {update}
    set f [open {@OUT@} w]
    puts $f [list answer $ok raised $rc stopped [llength [lsearch -all -glob $::f2said {*STOPPED*}]] asked $::f2asked boxes $::f2boxes asksave $::f2asksave inputs $::f2inputs end [endstate2171 {@DIR@}]]
    close $f
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    catch {xschem exit closewindow force}
    exit
}
after 300 f2go
}]
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $bench >& [file join $::scratch fresh.log]}
    set r nofile
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete -force $out $pr $rc $sg [file join $::scratch fresh.log]
    return $r
}

group L {
    if {!$GUI || $LOG eq {}} {
        puts "skip: D2171-L1 D2171-L2 D2171-L3 D2171-L4 D2171-L5 D2171-L6 D2171-L7 D2171-L8 D2171-L9 D2171-L10 D2171-L11 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # the door at the File menu's own entry, the block selected by a click, OK at `Already open`
        fresh ; del RD ; set w0 [cur]
        set z0 [logsize]
        set clicked [click_x1]
        quiet ; set ::aoq ok
        set how [menu_pick File {Open selected schematic in new window}] ; update
        set seg1 [logslice $z0]
        set lv [live $seg1]
        set end1 [endstate2171 $scratch]
        check "D2171-L1 THE SESSION LOG AFTER File > Open selected schematic in new window OPENED THE BLOCK IN A NEW TAB (a click on the block, the pick, OK at `Already open`): the click, what the door did to the bench's tab, and ONE line of the door, by the block's name; no line of the way down inside the door (the block selected by the click; picked; asked; the first live line is the click's; the live lines after it; lines of a way down)" \
            [list $clicked $how $::asked [string match {xschem select_at *} [lindex $lv 0]] [lrange $lv 1 end] [lsearch -all -inline -glob $lv {xschem descend*}]] \
            [list x1 picked 1 1 {{xschem unselect_all} {open_sub_schematic x1}} {}]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; del RD ; set w0 [cur] ; xschem unselect_all
        quiet ; set ::aoq ok
        set ok [replay_slice $seg1] ; update
        check "D2171-L2 A REPLAY OF THAT PART OF THE LOG, on the bench as it stood at the click: it asks nothing, does not stop, and ends as the session did: two tabs, the new one in front one level down in the block, the edited bench above it (the replay's answer; `Already open` asked; `replay STOPPED` said; the end is the session's; the session's own end: tabs)" \
            [list $ok $::asked [said {STOPPED}] [expr {[endstate2171 $scratch] eq $end1}] [dict get $end1 tabs]] [list 1 0 0 1 1]
        tabs_gone $w0 ; xschem set_modify 0

        # Alt-e, and the door's line typed in the Command window
        fresh ; del RD ; set w0 [cur] ; sel x1
        quiet ; set ::aoq ok ; set z0 [logsize]
        catch {xschem callback .drw 2 300 300 101 0 0 8} ; update
        set lv [live [logslice $z0]]
        check "D2171-L3 Alt-e, THE KEY OF THE SAME DOOR: the same one line of the door, no line of the way down (asked; the tab made, one level down; the live lines)" \
            [list $::asked [at] $lv] [list 1 {1 blk.sch} {{xschem unselect_all} {open_sub_schematic x1}}]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; del RD ; set w0 [cur] ; xschem unselect_all
        quiet ; set ::aoq ok ; set z0 [logsize]
        set how [ciw_type {open_sub_schematic x1}] ; update
        set lv [live [logslice $z0]]
        check "D2171-L4 `open_sub_schematic x1` TYPED IN THE COMMAND WINDOW: the log holds the line once, as typed, and no line of the way down (typed; the tab made, one level down; the live lines)" \
            [list [string match typed* $how] [at] $lv] [list 1 {1 blk.sch} {{open_sub_schematic x1}}]
        tabs_gone $w0 ; xschem set_modify 0

        # THE CARD'S ROAD: three tabs at the session's end, replayed here and in a fresh xschem
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok ; set ::l_raised 0
        set z0 [logsize]
        road {open_sub_schematic}
        set seg3 [logslice $z0]
        set end3 [endstate2171 $scratch]
        set raised3 $::l_raised
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; set w0 [cur] ; xschem unselect_all ; quiet ; set ::aoq ok
        set ok [replay_slice $seg3] ; update
        set rep3 [endstate2171 $scratch]
        check "D2171-L5 THE CARD'S ROAD (the bench edited, the door, a CLICK on the first tab, an edit and a way down there, a click on the second tab, the way up there, a third tab on the bench cleared, a click on the first tab, the way up there), every step a line of the log, THEN THAT PART REPLAYED on the bench as saved: no `replay STOPPED`, and it ends as the session did: three tabs, each on the sheet it was on, and no autosave file beside the cell. The replay asks `Already open` once, at the third tab's own line (`xschem new_schematic create` asks a script as it asks a hand where another tab shows the sheet), and never at the door (steps that raised; the session's end: tabs beside the first, what stands beside the cells; the replay's answer; `replay STOPPED` said; `Already open` asked; the end is the session's)" \
            [list $raised3 [dict get $end3 tabs] [dict get $end3 beside] $ok [said {STOPPED}] $::asked [expr {$rep3 eq $end3}]] [list 0 2 {} 1 0 1 1]
        if {$rep3 ne $end3} { puts "note: the session ended {$end3}" ; puts "note: the replay ended  {$rep3}" }
        tabs_gone $w0 ; xschem set_modify 0
        fresh
        set fr [fresh_replay $seg3]
        set fend {} ; catch {set fend [dict get $fr end]}
        check "D2171-L6 THE SAME PART OF THE LOG REPLAYED IN A FRESH XSCHEM started on the bench (the third tab's `Already open` answered OK, as in the session): it ends with the session's three tabs, each on the sheet it was on, no `replay STOPPED`, no other box, no autosave file beside the cell (the replay's answer; raised; `replay STOPPED` said; `Already open` asked; other boxes; the end is the session's; what stands beside the cells here after it)" \
            [list [catch {dict get $fr answer} a ; set a] [catch {dict get $fr raised} a ; set a] [catch {dict get $fr stopped} a ; set a] [catch {dict get $fr asked} a ; set a] [catch {dict get $fr boxes} a ; set a] [expr {$fend eq $end3}] [beside]] [list 1 0 0 1 0 1 {}]
        if {$fend ne $end3} { puts "note: the session ended {$end3}" ; puts "note: the fresh xschem answered {$fr}" }

        # the Descend form's New tab: the same cure at the sibling door
        fresh ; del RD ; set w0 [cur]
        set z0 [logsize]
        click_x1
        quiet ; set ::aoq ok
        set rc [catch {by_hand {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit}} r] ; update
        set seg7 [logslice $z0] ; set lv [live $seg7]
        set end7 [endstate2171 $scratch]
        check "D2171-L7 THE DESCEND FORM'S New tab (the door of Ctrl-Shift-x too): the click, what the door did to the bench's tab, and ONE line of the door; no line of the way down inside it (raised; answer; asked; the first live line is the click's; the live lines after it)" \
            [list $rc $r $::asked [string match {xschem select_at *} [lindex $lv 0]] [lrange $lv 1 end]] \
            [list 0 1 1 1 [list {xschem unselect_all} $FORMLINE]]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; del RD ; set w0 [cur] ; xschem unselect_all
        quiet ; set ::aoq ok
        set ok [replay_slice $seg7] ; update
        check "D2171-L8 A REPLAY OF THAT PART OF THE LOG, on the bench as it stood: it asks nothing, does not stop, and ends as the session did (the replay's answer; `Already open` asked; `replay STOPPED` said; the end is the session's; the session's own end: tabs)" \
            [list $ok $::asked [said {STOPPED}] [expr {[endstate2171 $scratch] eq $end7}] [dict get $end7 tabs]] [list 1 0 0 1 1]
        tabs_gone $w0 ; xschem set_modify 0

        # a door whose tab was made and taken down again: a comment, no live line of the teardown
        foreach {row door doorname note} [list \
            L9 {menu_action_logged open_sub_schematic} {File > Open selected schematic in new window} {# declined: open_sub_schematic x1} \
            L10 {by_hand {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit}} {the Descend form's New tab} "# declined: $FORMLINE"] {
            fresh ; set w0 [cur] ; sel x1
            file rename $BLK $BLK.keep
            quiet ; set ::aoq ok ; set z0 [logsize]
            catch {uplevel #0 $door} ; update
            file rename $BLK.keep $BLK
            set seg [logslice $z0]
            fresh ; set w0 [cur] ; xschem unselect_all ; quiet
            xschem new_schematic create {} $OTH ; update
            set n1 [xschem get ntabs]
            xschem new_schematic switch $w0 ; update
            set ok [replay_slice $seg] ; update
            check "D2171-$row $doorname, THE BLOCK'S SCHEMATIC NOT THERE (the tab is made and taken down again): the log holds no line of that teardown and no line of a way down, and the comment of a door that was stopped; a replay of that part, with another tab open beside the bench, closes nothing (lines that close a tab; lines of a way down; the comment; the replay's answer; `replay STOPPED` said; tabs after the replay as before it)" \
                [list [lsearch -all -inline -glob [live $seg] {xschem new_schematic destroy*}] [lsearch -all -inline -glob [live $seg] {*descend*}] [comments $seg {# declined: *}] $ok [said {STOPPED}] [expr {[xschem get ntabs] == $n1}]] \
                [list {} {} [list $note] 1 0 1]
            tabs_gone $w0 ; xschem set_modify 0
        }
        # what must stay: nothing selected (this sheet once more), and Cancel at `Already open`
        fresh ; set w0 [cur] ; xschem unselect_all
        quiet ; set ::aoq ok ; set z0 [logsize]
        set how [menu_pick File {Open selected schematic in new window}] ; update
        set a [live [logslice $z0]]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; set w0 [cur] ; sel x1
        quiet ; set ::aoq cancel ; set z0 [logsize]
        menu_pick File {Open selected schematic in new window} ; update
        set seg [logslice $z0]
        set ::aoq ok
        check "D2171-L11 (guards) THE SAME ENTRY WITH NOTHING SELECTED writes the line that makes its tab (issue 2365), and GIVEN UP AT `Already open` it writes the comment of issue 2110 and no live line (nothing selected: picked, the live lines; Cancel: the live lines, the comment)" \
            [list $how $a [live $seg] [comments $seg {# declined: *}]] [list picked [list [list xschem new_schematic create 1 $::TB]] {} {{# declined: open_sub_schematic}}]
        tabs_gone $w0 ; xschem set_modify 0
    }
}

# ---- the same class at two other doors: a Quit and a Close schematic that were given up ----
group Q {
    if {!$GUI || $LOG eq {}} {
        puts "skip: D2171-Q1 D2171-Q2 D2171-Q3 D2171-Q4 D2171-Q5 D2171-Q6 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # the questions of the two doors, answered by the row: `Ask Save` (Quit) and the box
        # with OK and Cancel (Close schematic). Counted; the fixture's own stand-ins come back.
        proc q_press {ask box script} {
            set ::q_asked 0
            rename ::ask_save ::q_held_ask_save
            proc ::ask_save {args} "incr ::q_asked ; return [list $ask]"
            rename ::tk_messageBox ::q_held_box
            proc ::tk_messageBox {args} "incr ::q_asked ; return [list $box]"
            set rc [catch {uplevel #0 $script} r]
            catch {update}
            rename ::ask_save {} ; rename ::q_held_ask_save ::ask_save
            rename ::tk_messageBox {} ; rename ::q_held_box ::tk_messageBox
            if {$rc} { puts "note: q_press {$script} raised: [string range $r 0 160]" }
            return $rc
        }
        # File > Quit Xschem, the bench edited, the question answered Cancel
        fresh ; del RD ; quiet ; set z0 [logsize]
        set rc [q_press {} cancel {menu_pick File {Quit Xschem}}]
        set seg [logslice $z0]
        check "D2171-Q1 File > Quit Xschem ANSWERED Cancel (the bench holds unsaved changes): nothing ended, and the log holds the comment of a door that was stopped and no live line of the Quit (raised; questions asked; the sheet and its `*`; live lines; the comment)" \
            [list $rc [expr {$::q_asked > 0}] [file tail [xschem get schname]] [xschem get modified] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 1 tb.sch 1 {} {{# declined: quit_xschem}}]
        # the same line typed in the Command window
        set z0 [logsize]
        set rc [q_press {} cancel {ciw_type quit_xschem}]
        set seg [logslice $z0]
        check "D2171-Q2 `quit_xschem` TYPED in the Command window and answered Cancel: the typed line is its comment, no live line (raised; questions asked; the sheet and its `*`; live lines; comments that name the Quit)" \
            [list $rc [expr {$::q_asked > 0}] [file tail [xschem get schname]] [xschem get modified] [live $seg] [llength [comments $seg {#*quit_xschem*}]]] \
            [list 0 1 tb.sch 1 {} 1]
        # a replay of the first part ends nothing and asks nothing
        set ok [replay_slice "# declined: quit_xschem\n"] ; update
        check "D2171-Q3 A REPLAY of the Quit's comment asks nothing and ends nothing (the replay's answer; the sheet and its `*`)" \
            [list $ok [file tail [xschem get schname]] [xschem get modified]] [list 1 tb.sch 1]
        xschem set_modify 0

        # File > Close schematic on the one tab, the bench edited, the box answered Cancel
        fresh ; del RD ; quiet ; set z0 [logsize]
        set rc [q_press {} cancel {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        check "D2171-Q4 File > Close schematic ANSWERED Cancel on the one tab (unsaved changes): nothing closed, the comment of a door that was stopped and no live line (raised; the box asked; the sheet and its `*`; live lines; the comment)" \
            [list $rc [expr {$::q_asked > 0}] [file tail [xschem get schname]] [xschem get modified] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 1 tb.sch 1 {} {{# declined: xschem exit}}]
        xschem set_modify 0
        # the same in a second tab that holds unsaved changes; then answered OK there
        fresh ; set w0 [cur] ; quiet
        xschem new_schematic create {} $OTH ; update
        set w1 [cur] ; set n1 [xschem get ntabs]
        catch {xschem select instance 0 ; xschem delete}
        set z0 [logsize]
        set rc [q_press {} cancel {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        check "D2171-Q5 THE SAME IN A SECOND TAB that holds unsaved changes: the tab stays in front with its changes, the comment and no live line (raised; the box asked; tabs as before; the tab in front; its `*`; live lines; the comment)" \
            [list $rc [expr {$::q_asked > 0}] [expr {[xschem get ntabs] == $n1}] [expr {[cur] eq $w1}] [xschem get modified] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 1 1 1 1 {} {{# declined: xschem exit}}]
        set z0 [logsize]
        set rc [q_press {} ok {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        set closed [expr {[xschem get ntabs] == $n1 - 1}]
        tabs_gone $w0 ; xschem set_modify 0
        # and a tab with nothing unsaved: the entry's line as it always was
        fresh ; quiet ; set z0 [logsize]
        set rc2 [q_press {} cancel {menu_pick File {Close schematic}}]
        set seg2 [logslice $z0]
        # (issue 2292: the close writes the line of the tab it closes before its own line)
        check "D2171-Q6 (guards) ANSWERED OK the second tab closes and the log holds the tab's own line and the line that closes it; ON A SHEET WITH NOTHING UNSAVED the entry asks nothing and writes its line as before (OK: raised, the tab closed, the live lines, comments; nothing unsaved: raised, asked, the live lines, comments)" \
            [list $rc $closed [live $seg] [comments $seg {# declined: *}] $rc2 $::q_asked [live $seg2] [comments $seg2 {# declined: *}]] \
            [list 0 1 [list "xschem new_schematic switch [list $w1 $OTH]" "xschem new_schematic destroy $w1"] {} 0 0 {{xschem exit}} {}]
        xschem set_modify 0
    }
}

# ---- the repair pass, ruling R2: a hand's change of tab is a line of the log ----
group T {
    if {!$GUI || $LOG eq {}} {
        puts "skip: D2171-T1 D2171-T2 D2171-T3 D2171-T4 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # the tab's button, pressed by real events: the line; the tab in front pressed again: nothing
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok ; set ::l_raised 0
        sel x1 ; catch {menu_action_logged open_sub_schematic} ; update ; set w1 [cur]
        set z0 [logsize]
        set c1 [tabclick $w0] ; set seg1 [live [logslice $z0]] ; set z0 [logsize]
        set c2 [tabclick $w0] ; set seg2 [live [logslice $z0]] ; set z0 [logsize]
        xschem new_schematic switch $w1 ; update ; set seg3 [live [logslice $z0]] ; set z0 [logsize]
        catch {prev_tab} ; update ; set c4 [cur] ; set seg4 [live [logslice $z0]]
        check "D2171-T1 A CLICK ON THE BENCH'S TAB (real events on its button) is a line of the session log; a click on the tab that is in front already writes nothing; the product's own switch writes nothing, as before; the key's road to the previous tab (prev_tab, which presses the button) writes its line (steps that raised; the click: the tab in front, the lines; the second click: the tab in front, the lines; the bare switch: the lines; prev_tab: the tab in front, the lines)" \
            [list $::l_raised [list $c1 $seg1] [list $c2 $seg2] $seg3 [list $c4 $seg4]] \
            [list 0 [list $w0 [list "xschem new_schematic switch [list $w0 $TB]"]] [list $w0 {}] {} [list $w0 [list "xschem new_schematic switch [list $w0 $TB]"]]]
        # (turned by issue 2232: the tab's line carries the file of the sheet the tab shows,
        # so that a replay proves the sheet before it carries the next lines out there)
        tabs_gone $w0 ; xschem set_modify 0

        # the road of the reading: the door, a click on the bench's tab, an edit there, the door again
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok ; set ::l_raised 0
        set z0 [logsize]
        Lsel x1 ; L open_sub_schematic ; set w1 [cur]
        tabclick $w0
        L {xschem wire 600 -300 700 -300}
        Lsel x1 ; catch {by_hand {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit}} ; upd
        set segA [logslice $z0]
        set endA [endstate2171 $scratch]
        set raisedA $::l_raised
        tabs_gone $w0 ; xschem set_modify 0
        fresh
        set fr [fresh_replay $segA]
        set fend {} ; catch {set fend [dict get $fr end]}
        check "D2171-T2 THE DOOR, A CLICK ON THE BENCH'S TAB, AN EDIT THERE, THE DOOR AGAIN (the Descend form's New tab), THEN THAT PART OF THE LOG IN A FRESH XSCHEM: three tabs as in the session, the two block tabs one level down, the wire on the bench (steps that raised; the session: tabs beside the first, the bench's wires more than a block's; the fresh xschem: its answer, raised, `replay STOPPED` said, boxes, the end is the session's)" \
            [list $raisedA [dict get $endA tabs] [expr {[lindex [dict get $endA sheets] 0 5] > [lindex [dict get $endA sheets] 1 5]}] [catch {dict get $fr answer} a ; set a] [catch {dict get $fr raised} a ; set a] [catch {dict get $fr stopped} a ; set a] [catch {dict get $fr boxes} a ; set a] [expr {$fend eq $endA}]] \
            [list 0 2 1 1 0 0 0 1]
        if {$fend ne $endA} { puts "note: the session ended {$endA}" ; puts "note: the fresh xschem answered {$fr}" }

        # the door, a click on the bench's tab, an edit typed there, a click back, the Quit given up
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok ; set ::l_raised 0
        set z0 [logsize]
        Lsel x1 ; L open_sub_schematic ; set w1 [cur]
        tabclick $w0
        ciw_type {xschem wire 600 -300 700 -300} ; upd
        tabclick $w1
        rename ::ask_save ::t_held_ask_save ; proc ::ask_save {args} { return {} }
        catch {menu_pick File {Quit Xschem}} ; upd
        rename ::ask_save {} ; rename ::t_held_ask_save ::ask_save
        set segB [logslice $z0]
        set endB [endstate2171 $scratch]
        set raisedB $::l_raised
        tabs_gone $w0 ; xschem set_modify 0
        fresh
        set fr [fresh_replay $segB]
        set fend {} ; catch {set fend [dict get $fr end]}
        check "D2171-T3 THE DOOR, A CLICK ON THE BENCH'S TAB, AN EDIT TYPED THERE, A CLICK BACK ON THE BLOCK'S TAB, File > Quit Xschem ANSWERED Cancel, THEN THAT PART OF THE LOG IN A FRESH XSCHEM: no stop, no question, the block's tab in front, and the edit is on the bench (steps that raised; the session: the tab in front is the block's, the bench's `*`; the log's lines that change the tab; the fresh xschem: its answer, raised, `replay STOPPED` said, questions of a Quit, the end is the session's)" \
            [list $raisedB [expr {[dict get $endB front] eq $w1}] [lindex [dict get $endB sheets] 0 4] [lsearch -all -inline -glob [live $segB] {xschem new_schematic switch *}] [catch {dict get $fr answer} a ; set a] [catch {dict get $fr raised} a ; set a] [catch {dict get $fr stopped} a ; set a] [catch {dict get $fr asksave} a ; set a] [expr {$fend eq $endB}]] \
            [list 0 1 1 [list "xschem new_schematic switch [list $w0 $TB]" "xschem new_schematic switch [list $w1 [file join $scratch blk.sch]]"] 1 0 0 0 1]
        # (turned by issue 2232: each tab's line with the file of its sheet)
        if {$fend ne $endB} { puts "note: the session ended {$endB}" ; puts "note: the fresh xschem answered {$fr}" }

        # inside a scope that writes nothing, and what the buttons' commands read as
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok
        sel x1 ; catch {menu_action_logged open_sub_schematic} ; update ; set w1 [cur]
        set z0 [logsize]
        xschem log_action -suppress push
        set c5 [tabclick $w0]
        xschem log_action -suppress pop
        set seg5 [live [logslice $z0]]
        set words {} ; foreach w [list $w0 $w1] { lappend words [lrange [[tabbut $w] cget -command] 0 2] }
        check "D2171-T4 (guards) INSIDE A SCOPE THAT WRITES NOTHING the click changes the tab and writes no line; every tab's button runs the one proc, with the window as its fourth word (the tab in front after the click; the lines; the first three words of the two buttons' commands; the scope's depth after)" \
            [list $c5 $seg5 $words [xschem get actionlog_suppress]] [list $w0 {} {{tab_by_hand new_schematic switch} {tab_by_hand new_schematic switch}} 0]
        tabs_gone $w0 ; xschem set_modify 0
    }
}

# ---- the repair pass, rulings R1, R3, R4, R5 ----
group R {
    if {!$GUI || $LOG eq {}} {
        puts "skip: D2171-R1 D2171-R2 D2171-R3 D2171-R4 D2171-R5 D2171-R6 D2171-R7 D2171-R8 D2171-R9 D2171-R10 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        proc r_quit {script} {
            set ::r_asked 0
            rename ::ask_save ::r_held_ask_save ; proc ::ask_save {args} { incr ::r_asked ; return {} }
            set rc [catch {uplevel #0 $script} r] ; catch {update}
            rename ::ask_save {} ; rename ::r_held_ask_save ::ask_save
            return $rc
        }
        # R1: a typed line that did work and then met a Quit answered Cancel stays a live line.
        # Turned by issue 2232's closing read for the line of SEVERAL commands (one rule for a
        # door given up inside such a line): its commands before the Quit are lines of their
        # own, live, and the Quit given up is its comment; the row asserted the line whole
        # and live, and given again that line asked the Quit's question again. The two lines
        # of ONE command (`source`, the replay) stay whole and live, as they were.
        set qf [file join $scratch r_edit_quit.tcl]
        wfile $qf "xschem wire 600 -300 700 -300\nquit_xschem"
        set got {}
        foreach line [list "source $qf" "replay_action_log_run $qf" "xschem wire 600 -300 700 -300 ; quit_xschem"] {
            fresh ; quiet ; set n0 [xschem get wires] ; set z0 [logsize]
            set rc [r_quit [list ciw_type $line]]
            set seg [logslice $z0]
            set want [list $line] ; if {[llength [door_line_commands $line]] > 1} { set want [list {xschem wire 600 -300 700 -300}] }
            # (issue 2294: the door typed alone writes its own line with the record of its file's bytes)
            if {[lindex $line 0] eq {replay_action_log_run}} { set want [list [replay_door_line $qf [replay_log_record $qf]]] }
            lappend got [list $rc [expr {$::r_asked > 0}] [expr {[xschem get wires] - $n0}] [expr {[live $seg] eq $want}] [comments $seg {# declined: *}]]
            if {[live $seg] ne $want} { puts "note: typed {$line}: the log holds {[live $seg]} {[comments $seg {#*}]}" }
            xschem set_modify 0
        }
        check "D2171-R1 A LINE TYPED IN THE COMMAND WINDOW THAT DID WORK AND THEN MET A Quit ANSWERED Cancel (`source <a file of an edit and quit_xschem>`, `replay_action_log_run <that file>`, one line of the edit and the Quit) KEEPS ITS WORK IN THE LOG, live: the two lines of one command as typed with no comment, the line of two commands as the edit's own line and the Quit's comment (for each: raised; the Quit asked; wires drawn; the log's live lines are the typed line alone, or for the line of two commands the edit's command alone; comments of a stopped door)" \
            $got [list {0 1 1 1 {}} {0 1 1 1 {}} {0 1 1 1 {{# declined: quit_xschem}}}]
        fresh ; quiet ; set z0 [logsize]
        r_quit [list ciw_type "source $qf"]
        set segS [logslice $z0] ; set endS [endstate2171 $scratch]
        xschem set_modify 0 ; fresh
        set fr [fresh_replay $segS]
        set fend {} ; catch {set fend [dict get $fr end]}
        check "D2171-R2 THAT PART OF THE LOG (the typed `source`) IN A FRESH XSCHEM: the wire is drawn there too, and the Quit asks as in the session (answered Cancel) (the session: the bench's `*`; the fresh xschem: its answer, raised, `replay STOPPED` said, the Quit's question asked, the end is the session's)" \
            [list [lindex [dict get $endS sheets] 0 4] [catch {dict get $fr answer} a ; set a] [catch {dict get $fr raised} a ; set a] [catch {dict get $fr stopped} a ; set a] [catch {dict get $fr asksave} a ; set a] [expr {$fend eq $endS}]] \
            [list 1 1 0 0 1 1]
        if {$fend ne $endS} { puts "note: the session ended {$endS}" ; puts "note: the fresh xschem answered {$fr}" }

        # R1, the sibling walk: `Already open` answered Cancel, and a refusal, under a typed line that did work
        fresh ; set w0 [cur] ; quiet ; set ::aoq cancel ; set n0 [xschem get wires] ; set z0 [logsize]
        set lineA "xschem wire 600 -300 700 -300 ; open_sub_schematic x1"
        ciw_type $lineA ; upd
        set segA [logslice $z0] ; set dA [expr {[xschem get wires] - $n0}] ; set tA [xschem get ntabs]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok ; set n0 [xschem get wires] ; set z0 [logsize]
        set mark [xschem wait_mark]
        set lineB "source [file join $scratch r_edit_door.tcl]"
        wfile [file join $scratch r_edit_door.tcl] "xschem wire 600 -300 700 -300\nopen_sub_schematic x1"
        ciw_type $lineB ; upd
        xschem wait_unmark $mark
        set segB [logslice $z0] ; set dB [expr {[xschem get wires] - $n0}] ; set tB [xschem get ntabs]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; set w0 [cur] ; quiet ; set ::aoq cancel ; set z0 [logsize]
        ciw_type {open_sub_schematic x1} ; upd
        set segC [logslice $z0]
        set ::aoq ok
        tabs_gone $w0 ; xschem set_modify 0
        check "D2171-R3 THE SAME AT THE DOOR INTO A NEW TAB (the eleventh round's walk): one typed line of an edit and the door, `Already open` answered Cancel, and a typed `source` of an edit and the door in a busy window (refused): the typed line stays live, whole; the door's line typed alone and given up is still its comment (Cancel: wires drawn, tabs made, the live lines are the typed line alone, comments; refused: the same four; alone: live lines, the comment)" \
            [list [list $dA $tA [expr {[live $segA] eq [list $lineA]}] [llength [comments $segA {# declined: *}]]] \
                  [list $dB $tB [expr {[live $segB] eq [list $lineB]}] [llength [comments $segB {# declined: *}]]] \
                  [list [live $segC] [comments $segC {# declined: *}]]] \
            [list {1 0 1 0} {1 0 1 0} [list {} {{# declined: open_sub_schematic x1}}]]

        # R3: a bench with a bus instance and a block whose `schematic` names a file that is not there
        set TB3 [file join $scratch tb3.sch]
        wfile $TB3 "[string trimright $TB0 \n]\nC {colib/blk.sym} 700 0 0 0 {name=xb\[1:0\]}\nC {colib/blk.sym} 900 0 0 0 {name=x7 schematic=nothere.sch}"
        proc r_door {inst input save door} {
            fresh ; xschem load $::TB3 ; xschem unselect_all
            set ::r_w0 [cur] ; quiet ; set ::aoq ok
            set ::r_inputs 0 ; set ::r_saves 0
            rename ::input_line ::r_held_input_line ; proc ::input_line {args} "incr ::r_inputs ; return [list $input]"
            rename ::ask_save ::r_held_ask_save ; proc ::ask_save {args} "incr ::r_saves ; return [list $save]"
            set z0 [logsize]
            sel $inst
            set rc [catch {uplevel #0 $door} r] ; upd
            rename ::input_line {} ; rename ::r_held_input_line ::input_line
            rename ::ask_save {} ; rename ::r_held_ask_save ::ask_save
            set seg [logslice $z0]
            set end [endstate2171 $::scratch]
            tabs_gone $::r_w0 ; xschem set_modify 0 ; fresh
            return [list $rc $seg $end $::r_inputs $::r_saves]
        }
        lassign [r_door {xb[1:0]} 2 {} {menu_action_logged open_sub_schematic}] rc seg end nin nsv
        set fr [fresh_replay $seg $TB3]
        set fend {} ; catch {set fend [dict get $fr end]}
        check "D2171-R4 A BUS INSTANCE AT THE FILE MENU'S DOOR, copy 2 taken at `Input number`: the door's line carries the copy, and that part of the log in a fresh xschem raises no `Input number` and ends in the same copy (raised; the form asked in the session; the door's live line; the path of the new tab's sheet; the fresh xschem: its answer, `replay STOPPED` said, `Input number` asked, the end is the session's)" \
            [list $rc $nin [lindex [live $seg] end] [lindex [dict get $end sheets] 1 6] [catch {dict get $fr answer} a ; set a] [catch {dict get $fr stopped} a ; set a] [catch {dict get $fr inputs} a ; set a] [expr {$fend eq $end}]] \
            [list 0 1 {open_sub_schematic {xb[1:0]} 2} {.xb[0].} 1 0 0 1]
        if {$fend ne $end} { puts "note: the session ended {$end}" ; puts "note: the fresh xschem answered {$fr}" }
        foreach {row door doorname line} [list \
            R5 {menu_action_logged open_sub_schematic} {the File menu's door} {open_sub_schematic x7 1 own} \
            R6 {by_hand {hi_descend_newwin x7 [list nothere schematic [file join $::scratch nothere.sch]] tab 1 edit}} {the Descend form's New tab} "hi_descend_newwin x7 {nothere schematic [file join $scratch nothere.sch]} tab 1 edit own"] {
            lassign [r_door x7 {} yes $door] rc seg end nin nsv
            set fr [fresh_replay $seg $TB3]
            set fend {} ; catch {set fend [dict get $fr end]}
            check "D2171-$row THE OWN-SCHEMATIC QUESTION ANSWERED Yes AT [string toupper $doorname] (the block's `schematic` names a file that is not there): the door's line carries the answer, and that part of the log in a fresh xschem asks nothing and opens the cell's own schematic (raised; the question asked in the session; the door's live line; the new tab's sheet; the fresh xschem: its answer, `replay STOPPED` said, the question asked, the end is the session's)" \
                [list $rc $nsv [lindex [live $seg] end] [lindex [dict get $end sheets] 1 2] [catch {dict get $fr answer} a ; set a] [catch {dict get $fr stopped} a ; set a] [catch {dict get $fr asksave} a ; set a] [expr {$fend eq $end}]] \
                [list 0 1 $line blk.sch 1 0 0 1]
            if {$fend ne $end} { puts "note: the session ended {$end}" ; puts "note: the fresh xschem answered {$fr}" }
        }

        # R4: Close schematic answered Cancel one level down, the unsaved edit on the sheet above
        fresh ; del RD ; quiet
        sel x1 ; xschem descend ; upd
        set a0 [at] ; set m0 [list [xschem get modified] [xschem get hierarchy_modified]]
        set z0 [logsize]
        set rc [q_press {} cancel {menu_pick File {Close schematic}}]
        set seg [logslice $z0]
        set a1 [at]
        quiet ; set b0 $::boxes
        set ok [replay_slice $seg] ; upd
        check "D2171-R7 File > Close schematic ANSWERED Cancel ONE LEVEL DOWN, the unsaved edit on the bench above (the block's sheet itself has none): the comment and no live line, and a replay of that part raises no box (the level and sheet before; {the sheet's `*`, any level's}; raised; the box asked; the level and sheet after; live lines; the comment; the replay's answer; boxes at the replay)" \
            [list $a0 $m0 $rc [expr {$::q_asked > 0}] $a1 [live $seg] [comments $seg {# declined: *}] $ok [expr {$::boxes - $b0}]] \
            [list {1 blk.sch} {0 1} 0 1 {1 blk.sch} {} {{# declined: xschem exit}} 1 0]
        xschem set_modify 0 ; xschem go_back 0 ; xschem set_modify 0

        # R5: a second press of the Quit while its question is up, then Cancel
        fresh ; del RD ; quiet ; set z0 [logsize]
        set ::r_second {}
        rename ::ask_save ::r_held_ask_save
        proc ::ask_save {args} {
            catch {destroy .r_quitbox} ; toplevel .r_quitbox ; update
            catch {grab set .r_quitbox}
            set ::r_second [list [quit_second_press] [menu_pick File {Quit Xschem}]]
            catch {grab release .r_quitbox} ; destroy .r_quitbox ; update
            return {}
        }
        catch {menu_pick File {Quit Xschem}} ; upd
        rename ::ask_save {} ; rename ::r_held_ask_save ::ask_save
        set seg [logslice $z0]
        check "D2171-R8 A SECOND PRESS OF File > Quit Xschem WHILE ITS QUESTION IS UP, then Cancel: the second press writes no line, the first its comment, and no live line of a Quit is left ({the Quit knew its question was up, the second pick ran}; the sheet and its `*`; live lines; the comments)" \
            [list $::r_second [file tail [xschem get schname]] [xschem get modified] [live $seg] [comments $seg {# declined: *}]] \
            [list {1 picked} tb.sch 1 {} {{# declined: quit_xschem}}]
        xschem set_modify 0

        # R5: a Quit that ends nothing for another reason than Cancel (a run kept at its box)
        fresh ; del RD ; quiet ; set z0 [logsize]
        rename ::run_close_ask ::r_held_run_close_ask ; proc ::run_close_ask {args} { return 0 }
        set rc [catch {menu_pick File {Quit Xschem}} r] ; upd
        rename ::run_close_ask {} ; rename ::r_held_run_close_ask ::run_close_ask
        set seg [logslice $z0]
        check "D2171-R9 A QUIT THAT ENDS NOTHING BECAUSE A RUN IS KEPT AT ITS BOX (a stand-in for the box's answer): the same comment, no live line (raised; the sheet and its `*`; live lines; the comments)" \
            [list $rc [file tail [xschem get schname]] [xschem get modified] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 tb.sch 1 {} {{# declined: quit_xschem}}]
        xschem set_modify 0

        # R1/R5 as a HAND presses the entry: Tk's own menu code runs `<menu> invoke active`, and the entry is no longer
        # the active one when the question is answered (the pointer left the menu while the question's own loop ran).
        # A pick by number (menu_pick) cannot see a helper that reads the entry back through its index.
        fresh ; del RD ; quiet ; set z0 [logsize]
        set ::r_m {} ; set ::r_j {} ; set ::r_active {}
        set n [.menubar index end]
        for {set i 0} {$i <= $n} {incr i} {
            if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne {File}} continue
            set ::r_m [.menubar entrycget $i -menu] ; catch {uplevel #0 [$::r_m cget -postcommand]}
            set k [$::r_m index end]
            for {set j 0} {$j <= $k} {incr j} { if {[$::r_m type $j] eq {command} && [$::r_m entrycget $j -label] eq {Quit Xschem}} { set ::r_j $j } }
        }
        rename ::ask_save ::r_held_ask_save
        proc ::ask_save {args} { $::r_m activate none ; set ::r_active [$::r_m index active] ; return {} }
        set rc [catch { $::r_m activate $::r_j ; uplevel #0 [list $::r_m invoke active] } r] ; upd
        rename ::ask_save {} ; rename ::r_held_ask_save ::ask_save
        set seg [logslice $z0]
        check "D2171-R10 File > Quit Xschem PRESSED AS TK PRESSES IT (`invoke active`), the entry no longer active when the question is answered Cancel: the comment, no live line (raised; the entry was found; the menu's active entry at the answer; the sheet and its `*`; live lines; the comments)" \
            [list $rc [expr {$::r_j ne {}}] $::r_active [file tail [xschem get schname]] [xschem get modified] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 1 none tb.sch 1 {} {{# declined: quit_xschem}}]
        xschem set_modify 0
    }
}

# ---- the last pass (rulings L1, L2): the typed text cut into COMMANDS; Ctrl-Tab writes the tab's line ----
# a key by real events on the sheet of the tab in front (the keyboard put there first, as a click on the sheet does)
proc realkey {k state} {
    set w [cur] ; catch {lower .ciw} ; catch {raise .} ; catch {focus -force $w} ; update
    event generate $w <Motion> -warp 1 -x 300 -y 300 ; update
    set t [expr {[clock milliseconds] & 0x3fffffff}]
    event generate $w <KeyPress> -keysym $k -state $state -x 300 -y 300 -time $t ; update
    catch {event generate $w <KeyRelease> -keysym $k -state $state -x 300 -y 300 -time [expr {$t + 40}]} ; update
    upd
    return [cur]
}
group W {
    # the closing reader's unit table (verify12_Dc.md, F1), every line with its answer after ruling L1, and a few more
    set unit [list \
        {quit_xschem} 1 "  quit_xschem  " 1 {::quit_xschem} 1 {quit_xschem 0} 1 {quit_xschem ;# bye} 1 {quit_xschem;} 1 {quit_xschem; } 1 \
        "quit_xschem \\" 1 {quit_xschem "a;b"} 1 {quit_xschem {a ; b}} 1 {quit_xschem ";"} 1 {} 0 {quit_xschem;xschem wire 0 0 1 1} 0 \
        "quit_xschem \\\{" 1 {catch quit_xschem} 0 "quit_xschem\nquit_xschem" 0 \
        {xschem wire 1 2 3 4 ; quit_xschem} 0 {# quit_xschem} 0 "# a look\nquit_xschem" 1 {if {1} {quit_xschem}} 0 {quit_xschem [list a ; b]} 1 \
        "quit_xschem \\\n  0" 1 {;;quit_xschem;;} 1 {quit_xschem ;# bye ; xschem wire 0 0 1 1} 1 "quit_xschem ;# bye\nxschem wire 0 0 1 1" 0 \
        {after idle quit_xschem} 0 {source quit_xschem} 0 {myquit} 0]
    set wrong {}
    foreach {t e} $unit { set g ? ; catch {set g [door_is_whole_line $t {quit_xschem}]} ; if {$g ne $e} { lappend wrong [list $t $g] } }
    set doors {}
    foreach t [list {open_sub_schematic x1 ;# a look} {open_sub_schematic "x1";} {open_sub_schematic x1;xschem wire 100 -910 300 -910} {xschem wire 100 -910 300 -910;open_sub_schematic x1} {hi_descend_newwin x1 {schematic schematic /a;b.sch} tab 1 edit}] {
        set g ? ; catch {set g [door_is_whole_line $t $::newwin_door_lines]} ; lappend doors $g
    }
    check "D2171-W1 THE TYPED TEXT IS CUT INTO COMMANDS (a newline or a `;` cuts only where the piece so far is complete; an empty piece and a `#` piece are no command): the door is the whole line when exactly ONE command is left and its first word is the door (the lines of the unit table that answer otherwise, each with its answer; the door's five lines)" \
        [list $wrong $doors] [list {} {1 1 0 0 1}]
    if {!$GUI || $LOG eq {}} {
        puts "skip: D2171-W2 D2171-W3 D2171-W4 D2171-W5 D2171-W6 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # W2 (the reader's `semi`): the door once, a click on the bench's tab, then ONE typed line of the door and an edit
        # with no blank at the `;`, `Already open` answered Cancel: two commands, the line stays live, and a replay runs the
        # wire's command. WHERE the wire lands there is ruling L4's Limit, kept as ruled: the line's door is pressed again at
        # the replay, a script is asked nothing, a tab opens that the session gave up, and the wire is drawn in that tab.
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok ; set z0 [logsize]
        ciw_type {open_sub_schematic x1} ; upd
        tabclick $w0
        set n0 [xschem get wires] ; set t0 [xschem get ntabs] ; set ::aoq cancel ; set z1 [logsize]
        set line {open_sub_schematic x1;xschem wire 100 -910 300 -910}
        ciw_type $line ; upd
        set seg1 [logslice $z1] ; set segS [logslice $z0]
        set got [list [expr {[xschem get wires] - $n0}] [expr {[xschem get ntabs] - $t0}] [expr {[live $seg1] eq [list $line]}] [llength [comments $seg1 {# declined: *}]]]
        set bw [xschem get wires] ; set endW [endstate2171 $scratch]
        set ::aoq ok ; tabs_gone $w0 ; xschem set_modify 0 ; fresh
        set fr [fresh_replay $segS]
        set fw {} ; catch { foreach sh [dict get [dict get $fr end] sheets] { lappend fw [list [lindex $sh 0] [lindex $sh 2] [lindex $sh 5]] } }
        set sw {} ; foreach sh [dict get $endW sheets] { lappend sw [list [lindex $sh 0] [lindex $sh 2] [lindex $sh 5]] }
        check "D2171-W2 ONE TYPED LINE OF THE DOOR AND AN EDIT WITH NO BLANK AT THE `;` (`open_sub_schematic x1;xschem wire ...`), `Already open` answered Cancel: the wire is drawn, no tab is made, the line is in the log as typed and no comment stands for it; that part of the log in a FRESH xschem runs the line whole, so the wire is drawn there too: in the tab that the line's door opens at the replay, which asks a script nothing (the session: wires drawn, tabs made, the live lines are the typed line alone, comments; the fresh xschem: raised, `replay STOPPED` said, `Already open` asked; each tab's sheet and wires in the session; in the fresh xschem)" \
            [list $got [catch {dict get $fr raised} a ; set a] [catch {dict get $fr stopped} a ; set a] [catch {dict get $fr asked} a ; set a] $sw $fw] \
            [list {1 0 1 0} 0 0 0 {{.drw tb.sch 4} {.x1.drw blk.sch 2}} {{.drw tb.sch 3} {.x1.drw blk.sch 2} {.x2.drw blk.sch 3}}]

        # W3 (the reader's bz1, bz2): the same two shapes in a busy window, where the door is refused
        fresh ; set w0 [cur] ; quiet ; set ::aoq ok ; set n0 [xschem get wires] ; set z0 [logsize]
        set mark [xschem wait_mark]
        set l1 {open_sub_schematic x1;xschem wire 100 -910 300 -910}
        ciw_type $l1 ; upd
        set s1 [logslice $z0] ; set d1 [expr {[xschem get wires] - $n0}] ; set z1 [logsize]
        set l2 {open_sub_schematic x1 ;# a look}
        ciw_type $l2 ; upd
        set s2 [logslice $z1]
        xschem wait_unmark $mark
        check "D2171-W3 THE SAME IN A BUSY WINDOW (the door refused): the line of two commands stays live, whole, with its wire drawn; the door typed alone with a comment behind it opened nothing and is a comment (two commands: wires drawn, the live lines are the typed line alone, comments; the door with a tail: live lines, the comment; tabs beside the first)" \
            [list [list $d1 [expr {[live $s1] eq [list $l1]}] [llength [comments $s1 {# declined: *}]]] [list [live $s2] [comments $s2 {# declined: *}]] [xschem get ntabs]] \
            [list {1 1 0} [list {} [list "# declined: $l2"]] 0]
        tabs_gone $w0 ; xschem set_modify 0

        # W4 (the reader's d4, d14): the door alone with a tail, `Already open` answered Cancel
        set got {}
        foreach l [list {open_sub_schematic x1 ;# a look} {open_sub_schematic "x1";}] {
            fresh ; set w0 [cur] ; quiet ; set ::aoq cancel ; set z0 [logsize]
            ciw_type $l ; upd
            set sg [logslice $z0]
            lappend got [list [live $sg] [comments $sg {# declined: *}] [xschem get ntabs]]
            set ::aoq ok ; tabs_gone $w0 ; xschem set_modify 0
        }
        check "D2171-W4 THE DOOR TYPED ALONE WITH A TAIL (`open_sub_schematic x1 ;# a look`, `open_sub_schematic \"x1\";`), `Already open` answered Cancel: it opened nothing and its line is a comment, not a live line that a replay presses again (for each: live lines, the comment, tabs beside the first)" \
            $got [list [list {} [list {# declined: open_sub_schematic x1 ;# a look}] 0] [list {} [list {# declined: open_sub_schematic "x1";}] 0]]

        # W5 (the reader's q3, q4): the Quit typed alone with a tail, answered Cancel
        set got {}
        foreach l [list {quit_xschem ;# bye} {quit_xschem;}] {
            fresh ; del RD ; quiet ; set z0 [logsize]
            set rc [r_quit [list ciw_type $l]]
            set sg [logslice $z0]
            lappend got [list $rc [expr {$::r_asked > 0}] [live $sg] [comments $sg {# declined: *}]]
            xschem set_modify 0
        }
        check "D2171-W5 THE QUIT TYPED ALONE WITH A TAIL (`quit_xschem ;# bye`, `quit_xschem;`), answered Cancel: it ended nothing and its line is a comment (for each: raised, the Quit asked, live lines, the comment)" \
            $got [list [list 0 1 {} [list {# declined: quit_xschem ;# bye}]] [list 0 1 {} [list {# declined: quit_xschem;}]]]

        # W6 (ruling L2, the reader's s_ctab): Ctrl-Tab by the real key writes the tab's line; an edit typed after it is on
        # the same sheet at a replay in a fresh xschem; with one tab the key writes nothing
        fresh ; set w0 [cur] ; quiet ; set zk [logsize]
        set one [list [realkey Tab 4] [live [logslice $zk]]]
        set f2 [file join $scratch t2.sch]
        wfile $f2 "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
        set z0 [logsize]
        ciw_type "xschem new_schematic create {} $f2" ; upd ; set w1 [cur]
        tabclick $w0
        set z1 [logsize]
        set c1 [realkey Tab 4]
        set segK [live [logslice $z1]]
        ciw_type {xschem wire 0 0 100 0} ; upd
        set here [list [cur] [file tail [xschem get schname]] [xschem get wires]]
        set segS [logslice $z0] ; set endS [endstate2171 $scratch]
        tabs_gone $w0 ; xschem set_modify 0 ; fresh
        set fr [fresh_replay $segS]
        set fend {} ; catch {set fend [dict get $fr end]}
        check "D2171-W6 Ctrl-Tab BY THE REAL KEY, two tabs, the bench's in front: the other tab comes in front and the key writes the line a click on that tab writes; an edit typed after it is on that tab's sheet, and in a FRESH xschem too; with one tab the key writes nothing ({the tab in front after the key with one tab, its lines}; the second tab is not the first; the tab in front after the key; the key's lines; {the tab, its sheet, its wires after the edit}; the fresh xschem: raised, `replay STOPPED` said, the end is the session's)" \
            [list $one [expr {$w1 ne $w0}] [expr {$c1 eq $w1}] $segK $here [catch {dict get $fr raised} a ; set a] [catch {dict get $fr stopped} a ; set a] [expr {$fend eq $endS}]] \
            [list [list $w0 {}] 1 1 [list "xschem new_schematic switch [list $w1 $f2]"] [list $w1 t2.sch 1] 0 0 1]
        # (turned by issue 2232: the key's line with the file of the sheet that came in front)
        if {$fend ne $endS} { puts "note: W6 the session ended {$endS}" ; puts "note: W6 the fresh xschem answered {$fr}" }
    }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
