# Issue 2122 (item G of the eleventh round, part 2; the card `keep`): A RUN STARTED IN THE
# ASE-L WINDOW LEAVES THE WINDOWS AS THEY ARE.
#
# What a designer saw: Session > Load State brings the Waveforms window up, and that
# window is then the one the editor counts as its current one. A click on the ASE-L
# window and Simulation > Netlist and Run (or Run Campaign, or Re-run Point): the
# schematic window came in front of the ASE-L window and the keyboard was on the
# schematic window's frame, where no key of the sheet arrives. The step into the design
# for the netlist (ase::ui::route_design -> ase::ui::design_window ->
# ase::ui::raise_window_entry) raised the window and moved the keyboard.
# Now the three doors that start a run ask for that step as `stay`: the design's window
# becomes the editor's current one, as before (the netlist is made from it), and a
# window that is on the screen is neither raised nor given the keyboard.
#
#   A1        both arms: which mode each door asks the step for (a stand-in notes it)
#   S2122-1   Netlist and Run in the session window's menu, the Waveforms window the
#             editor's current one, the run held: the ASE-L window is still above the
#             schematic window, the keyboard is still in it and the next key lands there
#   S2122-2   the same after the end of that run and its plot
#   S2122-3   Run Campaign in the Campaign form, two points: the same for the form
#   S2122-T1  ...with a figure in the session window's Temp entry that was not confirmed:
#             the decks of the two points say it (issue 2121's take at this door)
#   S2122-4   Re-run Point in the Campaign Results window: the same for that window
#   S2122-T2  ...and its deck says the figure of the Temp entry
#   MEASURE   card Delegated G6: text typed into the Temp entry DURING such a run
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_run_from_session_keeps_windows_2122
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH runsession2122
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

if {$HAVEX} { t_windows }

## ── A1: the mode of the step into the design, door by door (both arms) ────────────
## The editor stands on a sheet that is not the bench (so the step is taken); a stand-in
## notes the mode it is asked with and puts the bench back in the window.
set ::T_DW {}
rename ::ase::ui::design_window ::t_real_dw
proc ::ase::ui::design_window {key {raise_mode always}} { lappend ::T_DW $raise_mode ; xschem load $::SCH ; return 1 }
## (on a display the plot of a run makes the Waveforms window and leaves the editor on
## it: every load of this row is made in the schematic window)
proc t_on_main {} { if {$::HAVEX} { catch {xschem new_schematic switch $::cv} ; update } }
t_on_main
xschem load $OTHER
set a1 {}
set r [t_ans ase::ui::do_run $gkey]
t_until {expr {![t_running]}} 60000
t_settle 300
if {$HAVEX} { t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 300 }
lappend a1 $::T_DW [string match RAISED:* $r]
set ::T_DW {}
t_on_main
xschem load $OTHER
set r [t_ans ase::ui::do_netlist_recreate $gkey]
lappend a1 $::T_DW [string match RAISED:* $r]
rename ::ase::ui::design_window {} ; rename ::t_real_dw ::ase::ui::design_window
t_on_main
catch {xschem load $SCH}
## (turned by issue 2213: Netlist > Recreate asked for the step as `ifhidden`, and now asks
## for it as `stay`, as the run does; the suite of that issue reads the windows after it)
check "A1 the step into the design for the netlist is asked as `stay` by Netlist and Run\
 (the windows are left as they are) and, since issue 2213, by Netlist > Recreate too;\
 neither door raises an error (the modes Netlist and Run asked with; it raised; the modes\
 Recreate asked with; it raised)" $a1 {stay 0 stay 0}

if {!$HAVEX} {
  puts "skip: S2122-1 S2122-2 S2122-3 S2122-T1 S2122-4 S2122-T2 T1 W2 W1 the windows and the keyboard after a run started in the ASE-L window (no DISPLAY)"
} elseif {!$HAVEWM} {
  puts "skip: S2122-1 S2122-2 S2122-3 S2122-T1 S2122-4 S2122-T2 T1 W2 W1 no window manager on this display (AUDIT_WM {$WMENV}): which window is in front and which has the keyboard is a window manager's doing"
} else {

## the Waveforms window, as a loaded state brings it up
catch {wviewer::open $gkey} ; update
t_until {expr {[t_viewer] ne {} && [winfo ismapped [t_viewer]]}} 15000
set vtop [t_viewer]
set vcv [t_viewer_cv]
if {$vtop eq {} || $vcv eq {}} { error "fixture: no Waveforms window ($vtop / $vcv)" }
## the designer's state before the press: the pointer and the keyboard in window `w` of
## the session (its toplevel in front of the schematic window), the Waveforms window the
## one the editor counts as its current one. Answers {the editor is on the Waveforms
## window; the bench is not on that window's stack; the ASE-L window is above the
## schematic window; the keyboard is in `w`'s window}
proc t_state_session {w} {
  global gtop vcv main SCH
  set top [winfo toplevel $w]
  raise $gtop ; update
  if {$top ne $gtop} { raise $top ; update }
  catch {event generate $top <Motion> -warp 1 -x 40 -y 12} ; update
  catch {xschem new_schematic switch $vcv} ; update
  focus -force $w ; update
  t_until [list expr "\[t_kbd_top\] eq {$top}"] 8000
  return [list [expr {[xschem get current_win_path] eq $vcv}] [expr {[ase::stack_level [ase::ui::design_path $::gkey]] < 0}] \
               [t_above $gtop $main] [expr {[t_kbd_top] eq $top}]]
}
proc t_decktemp {deck} {
  set o {}
  foreach l [split [t_rd $deck] \n] { if {[regexp -nocase {^\s*\.temp\s+(\S+)} $l -> v]} { lappend o $v } }
  return $o
}
proc t_temp {} { return [ase::state_get [ase::session_state $::gkey] temperature 27] }
set te $gtop.tb.temp

## ── S2122-1: Netlist and Run in the session window's menu ─────────────────────────
t_hold
catch {destroy $lw} ; update
set pre [t_state_session $gtop]
set t0 [t_tally]
$gtop.mb.sim invoke [$gtop.mb.sim index [ase::ui::lbl_netlist_and_run]]
set live [t_until {t_running} 30000]
t_watch_over
set s1 [list $pre $live [t_above $gtop $main] [expr {[t_kbd_top] eq $gtop}] \
             [expr {[t_lands $gtop] eq $gtop}] [expr {[xschem get current_win_path] eq $cv}]]
puts "say: S2122-1 {editor on the Waveforms window; bench not on its stack; ASE-L above the schematic window; keyboard in the ASE-L window} $pre -> run under way $live; ASE-L above the schematic window [lindex $s1 2]; keyboard in {[t_kbd_top]} (ASE-L is $gtop, the schematic window $main); the editor's current window {[xschem get current_win_path]} (the sheet is $cv); wm {$WM}"
check "S2122-1 Simulation > Netlist and Run pressed in the ASE-L window while the Waveforms\
 window is the one the editor counts as its current one, the run held: the run is under\
 way, the ASE-L window is still above the schematic window, the keyboard is still in the\
 ASE-L window, the next key lands there, and the schematic window is the editor's current\
 one (the netlist was made from it) (the state before; the run started; ASE-L above the\
 schematic window; the keyboard in the ASE-L window; a key typed next lands there; the\
 editor is on the sheet)" $s1 {{1 1 1 1} 1 1 1 1 1}

## ── S2122-2: the end of that run ──────────────────────────────────────────────────
set ended [t_release]
t_until {expr {$::ase::ui::kbdback}} 3000
t_watch_over
set s2 [list $ended [t_status] [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] [t_above $gtop $main] \
             [expr {[t_kbd_top] eq $gtop}] [expr {[t_lands $gtop] eq $gtop}] [llength $::BG]]
puts "say: S2122-2 after the end: [t_status]; keyboard in {[t_kbd_top]}; Waveforms window above the ASE-L window [t_above1 $vtop $gtop]"
check "S2122-2 after the end of that run and its plot: the run ended well, one deck was\
 run, the ASE-L window is still above the schematic window, the keyboard is still in the\
 ASE-L window and the next key lands there; no background error" $s2 {1 {Status: Ready} 1 1 1 1 0}

## ── S2122-3, S2122-T1: Run Campaign in the Campaign form ─────────────────────────
set st [ase::session_state $gkey]
dict set st sweep [dict create enabled 1 axes [list [list kind var name rload values {1 2}]]]
ase::session_update $gkey $st
set gw $gtop.camp
catch {ase::ui::camp_cancel $gkey}
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gw] 8000 ; update
$te delete 0 end ; $te insert 0 85
set pre [t_state_session $gw.btns2.run]
set t0 [t_tally]
set tm0 [t_temp]
$gw.btns2.run invoke
update ; t_settle 500
set kb3 [t_kbd_top]
set d3 {}
foreach d [lsort [glob -nocomplain [file join $RUND campaign shard-* bench_ase.spice]]] { lappend d3 [t_decktemp $d] }
set s3 [list $pre [expr {[lindex [t_tally] 0] - [lindex $t0 0]}] [t_above $gtop $main] [t_above $gw $main] \
             [expr {$kb3 eq $gw}] [expr {[t_lands $gw] eq $gw}] [llength $::BG]]
puts "say: S2122-3 after Run Campaign: points run [lindex $s3 1]; keyboard in {$kb3} (the form is $gw, the schematic window $main); status [t_status]; form says {[t_ans $gw.btns2.prog cget -text]}"
check "S2122-3 Run Campaign pressed in the Campaign form while the Waveforms window is the\
 editor's current one, two points: both points ran, the ASE-L window and the Campaign form\
 are still above the schematic window, the keyboard is still in the form and the next key\
 lands there; no background error" $s3 {{1 1 1 1} 2 1 1 1 1 0}
check "S2122-T1 a figure in the session window's Temp entry that was not confirmed (85 over\
 the session's $tm0) when Run Campaign is pressed: the decks of both points say it and so\
 does the session (the decks' .temp lines; the session's temperature)" \
  [list $d3 [t_temp]] {{85 85} 85}

## ── S2122-4, S2122-T2: Re-run Point in the Campaign Results window ───────────────
set RES $gtop.campres
if {![winfo exists $RES]} { catch {ase::ui::campaign_results $gkey} }
t_until [list winfo ismapped $RES] 8000 ; update
catch {ase::ui::campres_refresh $gkey} ; update
catch {$RES.tv selection set [lindex [$RES.tv children {}] 0]} ; update
$te delete 0 end ; $te insert 0 40
set pre [t_state_session $RES.tv]
set t0 [t_tally]
set r4 [t_ans ase::ui::campres_rerun $gkey]
update ; t_settle 500
set kb4 [t_kbd_top]
set s4 [list $pre [expr {[lindex [t_tally] 0] - [lindex $t0 0]}] [t_above $gtop $main] [t_above $RES $main] \
             [expr {$kb4 eq $RES}] [expr {[t_lands $RES.tv] eq $RES}] [llength $::BG]]
puts "say: S2122-4 after Re-run Point: answered {[string range $r4 0 80]}; keyboard in {$kb4} (the results window is $RES); status [t_status]"
check "S2122-4 Re-run Point of the first point, asked in the Campaign Results window while\
 the Waveforms window is the editor's current one: the point ran, the ASE-L window and the\
 results window are still above the schematic window, the keyboard is still in the results\
 window and the next key lands there; no background error" $s4 {{1 1 1 1} 1 1 1 1 1 0}
check "S2122-T2 a figure in the Temp entry that was not confirmed (40) when Re-run Point is\
 asked: the point's deck says it and so does the session" \
  [list [t_decktemp [file join $RUND campaign shard-0001 bench_ase.spice]] [t_temp]] {40 40}

## ── MEASURE (no row): card Delegated G6, text typed into Temp DURING such a run ───
catch {
  $te delete 0 end ; $te insert 0 27 ; catch {ase::ui::temp_commit $gkey} ; update
  set st [ase::session_state $gkey] ; dict set st sweep {} ; ase::session_update $gkey $st
  t_hold
  t_state_session $te
  $gtop.mb.sim invoke [$gtop.mb.sim index [ase::ui::lbl_netlist_and_run]]
  t_until {t_running} 30000
  t_watch_over
  set g6 [list [focus -displayof .]]
  $te insert end 5
  lappend g6 [$te get] [t_temp]
  t_release
  t_until {expr {$::ase::ui::kbdback}} 3000
  t_watch_over
  lappend g6 [$te get] [t_temp] [focus -displayof .]
  puts "MEASURE G6 (a run started in the session window with the keyboard in the Temp entry; `5` typed after the 27 DURING the run, no Return): {keyboard during the run; the entry; the session's temperature; AFTER THE END: the entry; the session's temperature; the keyboard} $g6"
}

## ── WHICH SHEET THE WINDOW IN FRONT EDITS ────────────────────────────────────────────
## The mode `stay` leaves the design the editor's own sheet after the door. While every
## sheet of the editor stands in one window (tabs) the one canvas shows the editor's tab,
## so the sheet in view is the one a key or a menu entry acts on (row T1; the tab in view
## after the door is the design's: issue 2122's Limits). When a sheet stands in a window
## of its own (a tab taken out by `Detach to window`: row W2; separate windows: row W1)
## the design's window would stay BEHIND that window while being the editor's own, and
## Edit > `Delete` in the menu bar of the window in front would delete on the design's
## sheet behind it. There the doors bring the design's window in front with the keyboard,
## as before issue 2122, and the window in front is the editor's. The Waveforms window
## does not count as such a window: rows S2122-1 to S2122-4 above read that `stay` holds
## with it alone beside the schematic window.
proc t_mark {} {
  set o {}
  foreach b [winfo children .tabs] { catch { if {[$b cget -background] in {Palegreen DarkGreen}} { lappend o [$b cget -text] } } }
  return $o
}
catch {t_release}
t_until {expr {![t_running]}} 60000 ; t_watch_over
catch {$te delete 0 end ; $te insert 0 27 ; ase::ui::temp_commit $gkey} ; update
set st [ase::session_state $gkey] ; dict set st sweep {} ; ase::session_update $gkey $st
catch {destroy $lw} ; update
t_on_main
xschem load_new_window $OTHER ; update ; t_settle 400
set ::ocv [xschem get current_win_path]
raise $gtop ; update ; catch {event generate $gtop <Motion> -warp 1 -x 40 -y 12} ; update
focus -force $gtop ; update ; t_until [list expr "\[t_kbd_top\] eq {$gtop}"] 8000
set tpre [list [expr {[xschem get drw_front_win] eq $::ocv}] [t_mark]]
t_hold
set t0 [t_tally]
$gtop.mb.sim invoke [$gtop.mb.sim index [ase::ui::lbl_netlist_and_run]]
set live [t_until {t_running} 30000]
t_settle 1500
set tview [list [xschem get drw_front_win] [t_mark] [xschem get current_win_path]]
set tkb [expr {[t_kbd_top] eq $gtop}]
t_sheet_front
t_key a 4 ; t_settle 200
set tkey [list [file tail [xschem get schname]] [xschem get lastsel]]
catch {xschem unselect_all} ; update
set ended [t_release] ; t_watch_over ; t_settle 1200
puts "say: T1 tabs (tabbed_interface $::tabbed_interface): before the door the other sheet's tab in view $tpre; 1.5 s into the run {tab in front; mark; the editor's tab} $tview (bench on $cv, other.sch on $::ocv); Ctrl+a on the sheet acted on $tkey"
check "T1 with tabs, the other sheet's tab in view, Netlist and Run pressed in the ASE-L\
 window, the run held: the deck is made from the bench, the keyboard stays in the ASE-L\
 window, the tab in view is the DESIGN's (the mark and the editor's tab with it: issue\
 2122's Limits), and Ctrl+a typed on the sheet acts on the sheet in view (the state\
 before: the other tab in front, the mark; the run started; {the tab in front; the mark;\
 the editor's tab}; the keyboard in the ASE-L window; the sheet the key acted on and the\
 things selected; decks; the run ended)" \
  [list $tpre $live $tview $tkb $tkey [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] $ended] \
  [list {1 other.sch} 1 [list $cv bench.sch $cv] 1 {bench.sch 3} 1 1]

## the three doors with the other sheet in a window of its own, in front of the bench's
proc t_n {w what} {
  set cur [xschem get current_win_path]
  if {$cur ne $w} { xschem new_schematic switch $w }
  set n [xschem get $what]
  if {$cur ne $w} { xschem new_schematic switch $cur }
  return $n
}
## the other sheet's window in front of the bench's and the editor on it; the keyboard and
## the pointer in window `w` of the session: {the editor is on the other sheet; its window
## is above the bench's}
proc t_arrange {w} {
  global gtop wcv wtop main
  catch {xschem new_schematic switch $wcv} ; update
  raise $wtop ; update
  set top [winfo toplevel $w]
  raise $gtop ; update
  if {$top ne $gtop} { raise $top ; update }
  catch {event generate $top <Motion> -warp 1 -x 40 -y 12} ; update
  focus -force $w ; update
  t_until [list expr "\[t_kbd_top\] eq {$top}"] 8000
  return [list [expr {[xschem get current_win_path] eq $wcv}] [t_above $wtop $main]]
}
## What the Edit menu of the schematic window IN FRONT acts on, as a designer uses it: the
## pointer onto its menu bar, the window given the keyboard, Edit > Select all, Edit >
## Delete, Edit > Undo: {the editor is on the sheet of the window in front; the entries
## acted on that sheet; things were selected; Delete took its instances off; Undo gave
## them back}. Read on the editor's own sheet alone: no switch is made, so it can be asked
## while a campaign's point runs.
proc t_front_edit {} {
  global main cv wcv wtop
  set f {}
  foreach t [lreverse [wm stackorder .]] { if {$t eq $wtop || $t eq $main} { set f $t ; break } }
  if {$f eq {}} { return {no schematic window in the stacking order} }
  set fcv [expr {$f eq $wtop ? $wcv : $cv}]
  set fname [expr {$f eq $wtop ? {other.sch} : {bench.sch}}]
  set mb [expr {$f eq {.} ? {.menubar} : "$f.menubar"}]
  catch {event generate $mb <Motion> -warp 1 -x 60 -y 8} ; update
  focus -force $f ; update ; t_settle 300
  set ed [expr {[xschem get current_win_path] eq $fcv}]
  $mb.edit invoke [$mb.edit index {Select all}] ; update ; t_settle 150
  set on [file tail [xschem get schname]] ; set n0 [xschem get instances] ; set sel [xschem get lastsel]
  $mb.edit invoke [$mb.edit index {Delete}] ; update ; t_settle 150
  set n1 [xschem get instances]
  $mb.edit invoke [$mb.edit index {Undo}] ; update ; t_settle 150
  set n2 [xschem get instances]
  catch {xschem unselect_all} ; update
  return [list $ed [expr {$on eq $fname}] [expr {$sel > 0}] [expr {$n0 > 0 && $n1 == 0}] [expr {$n2 == $n0}]]
}
proc ::t_camp_during {} {
  if {$::t_cdur ne {not reached}} { return }
  if {[lindex [t_tally] 0] - $::t_p0 < 1} { after 100 ::t_camp_during ; return }
  set ::t_cdur {raised an error}
  catch {set ::t_cdur [t_front_edit]}
  catch {file delete $::SLOWRUN}
}
## {Netlist and Run, the run held: the state before, the run started, the Edit menu} {the
## run ended, decks} {Run Campaign: the state before, the Edit menu DURING the first
## point, points run, the Edit menu after its end} {Re-run Point: the state before, points
## run, the Edit menu after its end} {instances of the bench and of the other sheet at the end}
proc t_doors {} {
  global gtop gkey gw RES lw cv wcv
  set out {}
  catch {destroy $lw} ; catch {wviewer::close $gkey} ; update
  set st [ase::session_state $gkey] ; dict set st sweep {} ; ase::session_update $gkey $st
  set pre [t_arrange $gtop]
  t_hold ; set t0 [t_tally]
  $gtop.mb.sim invoke [$gtop.mb.sim index [ase::ui::lbl_netlist_and_run]]
  set live [t_until {t_running} 30000] ; t_watch_over
  lappend out [list $pre $live [t_front_edit]]
  set ended [t_release] ; t_watch_over ; t_settle 1500
  lappend out [list $ended [expr {[lindex [t_tally] 1] - [lindex $t0 1]}]]
  catch {destroy $lw} ; catch {wviewer::close $gkey} ; update
  set st [ase::session_state $gkey]
  dict set st sweep [dict create enabled 1 axes [list [list kind var name rload values {1 2}]]]
  ase::session_update $gkey $st
  catch {ase::ui::camp_cancel $gkey}
  ase::ui::campaign_dialog $gkey
  t_until [list winfo ismapped $gw] 8000 ; update
  set pre [t_arrange $gw.btns2.run]
  set ::t_p0 [lindex [t_tally] 0] ; set ::t_cdur {not reached}
  t_hold ; after 100 ::t_camp_during
  $gw.btns2.run invoke
  catch {file delete $::SLOWRUN}
  update ; t_settle 800
  lappend out [list $pre $::t_cdur [expr {[lindex [t_tally] 0] - $::t_p0}] [t_front_edit]]
  catch {destroy $lw} ; catch {wviewer::close $gkey} ; update
  if {![winfo exists $RES]} { catch {ase::ui::campaign_results $gkey} }
  t_until [list winfo ismapped $RES] 8000 ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  catch {$RES.tv selection set [lindex [$RES.tv children {}] 0]} ; update
  set pre [t_arrange $RES.tv]
  set p0 [lindex [t_tally] 0]
  t_ans ase::ui::campres_rerun $gkey
  update ; t_settle 800
  lappend out [list $pre [expr {[lindex [t_tally] 0] - $p0}] [t_front_edit]]
  lappend out [list [t_n $cv instances] [t_n $wcv instances]]
  return $out
}
set DOORS_OK {{{1 1} 1 {1 1 1 1 1}} {1 1} {{1 1} {1 1 1 1 1} 2 {1 1 1 1 1}} {{1 1} 1 {1 1 1 1 1}} {3 1}}

## a tab taken out into a window of its own (the tab row's `Detach to window`), tabs on
catch {destroy $lw} ; catch {wviewer::close $gkey} ; update
set dr [t_ans xschem new_schematic detach $::ocv] ; update ; t_settle 600
set wcv {} ; foreach e [xschem windows] { if {[file tail [lindex $e 4]] eq {other.sch}} { set wcv [lindex $e 0] } }
set wtop [winfo toplevel $wcv]
set w2pre [list $::tabbed_interface [expr {$wtop ne $main}] [t_ans ase::ui::sheets_in_more_than_one_window]]
set w2 [t_doors]
puts "say: W2 a detached tab: the detach answered {$dr}; other.sch on $wcv ($wtop), the bench on $cv ($main); {tabbed_interface; a window of its own; sheets in more than one window} $w2pre; the doors $w2"
check "W2 with tabs on and the other sheet's tab taken out into a window of its own\
 (`Detach to window`), that window in front of the bench's, each door pressed in the\
 session's windows: at Netlist and Run with the run held, at Run Campaign DURING its first\
 point and after its end, and at Re-run Point after its end, the schematic window in front\
 is the editor's own, and Edit > Select all, Delete and Undo in ITS menu bar act on the\
 sheet in front; both sheets have their instances at the end ({tabbed_interface; the other\
 sheet in a window of its own; the editor's sheets stand in more than one window}; the\
 doors: see t_doors)" [list $w2pre $w2] [list {1 1 1} $DOORS_OK]

## separate windows (tabbed_interface 0)
catch {destroy $lw} ; catch {wviewer::close $gkey} ; update
catch {xschem new_schematic switch $wcv ; xschem new_schematic destroy $wcv {}} ; update
catch {xschem new_schematic switch $cv} ; update
set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update
xschem load_new_window $OTHER ; update ; t_settle 400
set wcv [xschem get current_win_path] ; set wtop [winfo toplevel $wcv]
set w1pre [list $::tabbed_interface [expr {$wtop ne $main}] [t_ans ase::ui::sheets_in_more_than_one_window]]
set w1 [t_doors]
puts "say: W1 separate windows: other.sch on $wcv ($wtop), the bench on $cv ($main); {tabbed_interface; a window of its own; sheets in more than one window} $w1pre; the doors $w1"
check "W1 with separate windows (tabbed_interface 0), the other sheet's window in front of\
 the bench's, each door pressed in the session's windows: at Netlist and Run with the run\
 held, at Run Campaign DURING its first point and after its end, and at Re-run Point after\
 its end, the schematic window in front is the editor's own, and Edit > Select all, Delete\
 and Undo in ITS menu bar act on the sheet in front; both sheets have their instances at\
 the end ({tabbed_interface; the other sheet in a window of its own; the editor's sheets\
 stand in more than one window}; the doors: see t_doors)" [list $w1pre $w1] [list {0 1 1} $DOORS_OK]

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
