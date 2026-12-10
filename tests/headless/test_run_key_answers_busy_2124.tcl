# Issue 2124 (item G of the eleventh round, part 2; the card `say`): THE RUN KEY SAYS THE
# SENTENCE OF THE STATE IT IS PRESSED IN, AS THE MENU ENTRY DOES.
#
# What a designer saw: Ctrl+Alt+Shift+R on the sheet while the editor was busy, under a
# campaign or under Re-run Point said nothing and brought nothing forward. The key table
# passed the key over (an idle-only row: handle_key_press, src/callback.c), so the
# sentences of those states came from the menu entry Tools > Netlist and Run (ASE-L)
# alone. Now this one action is let through (key_chord_answers_busy): its command only
# notes the press (ase::ui::run_for_current) and the work at idle says the state's
# sentence (ase::ui::run_for_window), with the Command window in front and the keyboard
# left on the sheet (issue 2068's way). A key that is held down says it once.
#
#   B1   both arms: the editor busy, the key once: the sentence once, nothing started
#   B2   both arms: the key five times at once (a key held down repeats): nothing more;
#        a press a good second later: the sentence once more
#   B3   both arms: the key's row is still an idle-only row of the key table
#   D1   the key typed on the sheet, the editor busy: the Command window is in front of
#        the schematic window, the keyboard is on the sheet, the next key lands there
#   D2   a campaign under way: the key says what the menu entry says there, and it is
#        the campaign's sentence
#   D3   Re-run Point under way: the same
#   D4   the editor not busy: the key starts the session's run and a second press is
#        answered with the run's sentence (as before)
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_run_key_answers_busy_2124
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH runkeybusy2124
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

if {$HAVEX} { t_windows ; catch {xschem new_schematic switch $cv} }
set EDBUSY {ase: the editor is busy; Netlist and Run was not started. Press the key again.}
t_said_on
## the editor made busy by hand for the length of `script`
proc t_busy {script} {
  set s0 [xschem get semaphore]
  xschem set semaphore [expr {$s0 + 1}]
  catch {uplevel #0 $script}
  catch {update}
  xschem set semaphore $s0
}

## ── B1: the editor busy, the key once (both arms) ─────────────────────────────────
set t0 [t_tally]
set ::T_SAID {}
t_busy { t_callkey ; update }
t_settle 200
check "B1 the run key pressed while the editor is busy: the sentence `$EDBUSY` is said\
 once, and no run was started (the sentence's lines; a run under way; decks the simulator\
 was handed)" \
  [list [t_said_n $EDBUSY] [t_running] [expr {[lindex [t_tally] 1] - [lindex $t0 1]}]] {1 0 0}

## ── B2: a key that is held down (both arms) ───────────────────────────────────────
t_settle 1200
set ::T_SAID {}
t_busy { for {set i 0} {$i < 5} {incr i} { t_callkey ; update } }
t_settle 200
set b2 [t_said_n $EDBUSY]
t_settle 1200
set ::T_SAID {}
t_busy { t_callkey ; update }
t_settle 200
check "B2 the key five times in a row on a busy editor (a key that is held down repeats):\
 the sentence once; a press a good second later: the sentence once more (lines of the\
 five; lines of the later press)" [list $b2 [t_said_n $EDBUSY]] {1 1}

## ── B3: the row of the key table (both arms) ──────────────────────────────────────
set rows {}
foreach l [t_ans xschem bindings dump] { if {[lindex $l 4] eq {ase.netlist_and_run}} { lappend rows [lrange $l 0 5] } }
check "B3 the key's row of the key table is as it was: Ctrl+Alt with the keysym R on the\
 sheet, an idle-only row (it is the ACTION that is answered on a busy editor, whichever\
 key carries it)" $rows {{key 82 ctrl+alt canvas ase.netlist_and_run idle}}

if {!$HAVEX} {
  puts "skip: D1 D2 D3 D4 the key typed on the sheet, a campaign and Re-run Point under way (no DISPLAY)"
} else {

## ── D1: the key typed on the sheet, the editor busy ──────────────────────────────
catch {wm deiconify $gtop} ; raise $gtop ; update
set front [t_sheet_front]
catch {lower .ciw $main} ; update
t_settle 1200
set ::T_SAID {}
set c0 [t_count $EDBUSY]
t_busy { t_runkey ; update ; t_settle 200 }
t_until {expr {[info exists ::ase::ui::kbdback] && !$::ase::ui::kbdback}} 6000
t_settle 300
set d1 [list $front [expr {[t_count $EDBUSY] - $c0}] [t_on_sheet] [expr {[t_lands] eq $main}]]
if {$HAVEWM} { lappend d1 [t_above .ciw $main] } else { lappend d1 nowm ; puts "skip: D1's stacking half needs a window manager (AUDIT_WM {$WMENV})" }
puts "say: D1 the key typed on a busy editor -> {sheet had the keyboard; lines in the Command window; keyboard on the sheet; next key lands in the schematic window; Command window above the schematic window} $d1; wm {$WM}"
check "D1 the key typed on the sheet while the editor is busy: the sentence is one more line\
 of the Command window, the keyboard is still on the sheet, the next key lands in the\
 schematic window, and the Command window is in front of the schematic window" \
  $d1 [list 1 1 1 1 [expr {$HAVEWM ? 1 : {nowm}}]]

## ── D2, D3: a campaign and Re-run Point under way ────────────────────────────────
## While a point is held, a timer presses the menu entry's command and then the key,
## each once, and lets the point go.
proc t_during {script} {
  set ::t_p0 [lindex [t_tally] 0]
  set ::t_did 0 ; set ::t_menu {} ; set ::t_keyl {} ; set ::t_sem {} ; set ::t_menu_at {} ; set ::t_key_at {}
  catch {t_sheet_front}
  t_hold
  proc ::t_press {} {
    if {$::t_did} { return }
    if {[lindex [t_tally] 0] - $::t_p0 < 1} { after 100 ::t_press ; return }
    set ::t_did 1
    catch {xschem new_schematic switch $::cv}
    set ::t_sem [xschem get semaphore]
    set ::T_SAID {}
    catch {lower .ciw $::main} ; catch {update}
    catch {ase::ui::run_for_current $::cv} ; catch {update}
    set ::t_menu $::T_SAID
    t_settle 900
    set ::t_menu_at [list [t_above1 .ciw $::main] [t_on_sheet]]
    set ::T_SAID {}
    catch {lower .ciw $::main} ; catch {update}
    catch {t_callkey $::cv} ; catch {update}
    set ::t_keyl $::T_SAID
    t_settle 900
    set ::t_key_at [list [t_above1 .ciw $::main] [t_on_sheet]]
    catch {file delete $::SLOWRUN}
  }
  after 200 ::t_press
  set r [t_ans {*}$script]
  catch {file delete $::SLOWRUN}
  update ; t_settle 300
  return $r
}
t_settle 1200
set st [ase::session_state $gkey]
dict set st sweep [dict create enabled 1 axes [list [list kind var name rload values {1 2}]]]
ase::session_update $gkey $st
set gw $gtop.camp
catch {ase::ui::camp_cancel $gkey}
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gw] 8000 ; update
catch {xschem new_schematic switch $cv}
set r2 [t_during [list $gw.btns2.run invoke]]
puts "say: D2 under a campaign (the editor's busy count at the press: $::t_sem): the menu entry said {$::t_menu}; the key said {$::t_keyl}; 0.9 s after each, {the Command window above the schematic window; the keyboard on the sheet}: the menu entry $::t_menu_at, the key $::t_key_at; wm {$WM}"
## (where the Command window stands 0.9 s later is told in the `say:` line and is no part
## of the verdict: during a campaign the form is put back above the windows a refusal
## raised, issue 1946, and which of the two is in front was not the same in two runs of
## the look's steps at 1366x768)
check "D2 a campaign under way, a point held, the keyboard on the sheet: the key says what\
 the menu entry Tools > Netlist and Run (ASE-L) says there, one sentence, and it is the\
 campaign's, not `the editor is busy`; the keyboard stays on the sheet after either (the\
 timer pressed; lines of the menu entry; lines of the key; the two are the same; it names\
 the campaign; it is the busy editor's sentence; the keyboard on the sheet after the menu\
 entry; after the key)" \
  [list $::t_did [llength $::t_menu] [llength $::t_keyl] [expr {$::t_menu eq $::t_keyl}] \
        [string match -nocase {*campaign*} [lindex $::t_keyl 0]] [expr {[lindex $::t_keyl 0] eq $EDBUSY}] \
        [lindex $::t_menu_at 1] [lindex $::t_key_at 1]] {1 1 1 1 1 0 1 1}

t_settle 1200
set RES $gtop.campres
if {![winfo exists $RES]} { catch {ase::ui::campaign_results $gkey} }
t_until [list winfo ismapped $RES] 8000 ; update
catch {ase::ui::campres_refresh $gkey} ; update
catch {$RES.tv selection set [lindex [$RES.tv children {}] 0]} ; update
catch {xschem new_schematic switch $cv}
set r3 [t_during [list ase::ui::campres_rerun $gkey]]
puts "say: D3 under Re-run Point (the editor's busy count at the press: $::t_sem; the door answered {[string range $r3 0 60]}): the menu entry said {$::t_menu}; the key said {$::t_keyl}; 0.9 s after each, {the Command window above the schematic window; the keyboard on the sheet}: the menu entry $::t_menu_at, the key $::t_key_at"
check "D3 a point being run again, held: the key says what the menu entry says there, one\
 sentence, and not `the editor is busy` (the timer pressed; lines of the menu entry; lines\
 of the key; the two are the same; it is the busy editor's sentence)" \
  [list $::t_did [llength $::t_menu] [llength $::t_keyl] [expr {$::t_menu eq $::t_keyl}] \
        [expr {[lindex $::t_keyl 0] eq $EDBUSY}]] {1 1 1 1 0}

## ── D4: the editor not busy (as before) ───────────────────────────────────────────
catch {ase::ui::camp_cancel $gkey} ; catch {destroy $RES} ; update
set st [ase::session_state $gkey] ; dict set st sweep {} ; ase::session_update $gkey $st
t_settle 1200
t_sheet_front
t_hold
set t0 [t_tally]
set ::T_SAID {}
t_runkey
set live [t_until {t_running} 30000]
t_settle 300
set ::T_SAID {}
t_runkey
t_settle 400
set again [t_said_n {*a simulation is already running for*}]
set ended [t_release]
t_settle 2200
check "D4 the editor not busy: the key starts the session's run, a second press during the\
 run is answered with the run's sentence, once, and one deck was run (as before); no\
 background error" [list $live $again $ended [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] [llength $::BG]] {1 1 1 1 0}
}

## ── B4 (both arms): the busy gate asks the row the dispatch takes ────────────────────
## The run action bound for a pointer over
## a GRAPH on the chord of plain `u`, whose row on the sheet is Edit > Undo, an idle-only
## row: `u` typed on a busy sheet is passed over, as before issue 2124. The gate asked
## whether ANY row of the chord carried the run action, and the undo ran on a busy editor.
## Last in the suite: it empties the fixture's sheet (never saved) and binds a key.
t_until {expr {![t_running]}} 60000
if {$HAVEX} { catch {xschem new_schematic switch $cv} ; update }
set b4 {}
catch {xschem unselect_all}
xschem select_all ; xschem delete ; catch {update}
lappend b4 [xschem get instances]
set bound [t_ans xschem bind key 117 0 graph ase.netlist_and_run idle]
t_busy { xschem callback [xschem get current_win_path] 2 300 300 117 0 0 0 ; update }
t_settle 200
lappend b4 [xschem get instances]
xschem callback [xschem get current_win_path] 2 300 300 117 0 0 0 ; catch {update}
t_settle 200
lappend b4 [xschem get instances]
puts "say: B4 the bind answered {$bound}; instances {after the delete; after `u` on the busy sheet; after `u` on the idle sheet} $b4"
check "B4 the run action bound for a pointer over a graph on the chord of plain `u`: `u`\
 typed on a BUSY sheet is passed over (the instances deleted before stay deleted), and on\
 the idle sheet it is Edit > Undo as always (instances after the delete; after `u` on the\
 busy sheet; after `u` on the idle sheet)" $b4 {0 0 3}

## ── B5 (display): a chord that cannot carry the run action asks no context when busy ──
## The gate asks the pointer's context (which has side effects: it sets the canvas cursor,
## ends a graph pan, gives up a marker drag) only for a chord that has some row with the
## run action. `d` has a row over a graph and an idle-only row on the sheet, and no row
## with the run action: typed on a busy sheet it is passed over and the cursor is untouched.
if {!$HAVEX} {
  puts "skip: B5 the canvas cursor after a key on a busy sheet (no DISPLAY)"
} else {
  catch {xschem new_schematic switch $cv} ; update
  catch {event generate $cv <Motion> -warp 1 -x 300 -y 300} ; update
  focus -force $cv ; update
  set rows {}
  foreach l [t_ans xschem bindings dump] { if {[lindex $l 1] eq {100} && [lindex $l 2] in {0 none {}}} { lappend rows [lrange $l 3 5] } }
  set i5 [xschem get instances]
  $cv configure -cursor watch ; update
  t_busy { t_key d 0 ; update }
  set c5 [$cv cget -cursor]
  $cv configure -cursor {} ; update
  puts "say: B5 the rows of plain `d`: $rows; the cursor after `d` on the busy sheet {$c5}"
  check "B5 plain `d` (a row over a graph and an idle-only row on the sheet, none with the\
 run action) typed on a BUSY sheet: the canvas cursor the row set to `watch` before is\
 still `watch` (the pointer's context was not asked), and the sheet is as it was (the\
 cursor; instances before and after)" [list $c5 $i5 [xschem get instances]] [list watch $i5 $i5]
}
} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
catch {file delete $SLOWRUN}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
