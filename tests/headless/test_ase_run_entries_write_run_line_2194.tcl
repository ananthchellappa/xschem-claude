# Issue 2194 (item WA of the twelfth round, second batch; the card `same`): THE RUN ENTRIES OF
# THE ASE-L WINDOW WRITE THEIR LINE IN THE SESSION LOG BY THE RUN KEY'S RULE.
#
# What a designer saw: Simulation > Netlist and Run in the ASE-L window, pressed while a run
# was under way, was refused on the screen and written to the session log as the live line
# `ase::ui::do_run <session>` (the wrapper of every menu's pick wrote the entry's command);
# pressed with nothing running it started the run and the log held the netlist's line and
# no line of the run. Tools > Replay action log... on such a log started a run for the press
# the session had refused and none for the press it had made. Simulation > Run wrote its
# live line taken or refused; the strip's `N&>` wrote the netlist's line alone and the
# strip's `>` nothing.
# Now each of the four writes its own line (ase::ui::run_entry_logged, from ase::ui::do_run
# and ase::ui::do_run_existing): live when the simulator was started, after the netlist's
# own line; the comment `# refused: ...` when it was not.
# With it (a finding at the box of issue 2200): `Stop it and close` in the box about a run
# under way writes the line Simulation > Stop writes (ase::ui::runquit_answer), and so does
# the strip's `!` where it stopped a run (ase::ui::do_stop).
#
#   WA2194-U1  both arms, no log needed (a spy on `xschem log_action`): the two doors
#              called as the entries call them: taken, refused, and inside the run key's
#              own call (the key writes its own line: none here)
#   WA2194-U2  ...a run that could not start is a comment
#   WA2194-L1  the menu's Netlist and Run, taken: the netlist's line, then the live line
#   WA2194-L2  ...again during that run: the comment alone; the Command window's last line
#              is still the refusal's sentence
#   WA2194-L3  the menu's Run during the run: its comment alone
#   WA2194-L4  the strip's `N&>` and `>` during the run: a comment each
#   WA2194-L5  Simulation > Stop during the run: its own live line, once, as before
#   WA2194-L5b the strip's `!` during a run: the same line, once; with nothing running: none
#   WA2194-L6  the menu's Run, taken: its live line ONCE
#   WA2194-L7  the strip's `>`, taken: the live line
#   WA2194-L8  the strip's `N&>`, taken: the netlist's line, then the live line
#   WA2194-L0  a log of before (the entry's bare live line) replays as it did
#   WA2194-T1  the door typed alone in the Command window during a run: the comment
#   WA2194-T2  ...typed as the second of two commands: the typed line stays live and whole
#   WA2194-L9  the box at Ctrl+w during a run, `Stop it and close`: the stop's line, once
#   The repair pass (after the second reading; issue 2194, "The repair pass"):
#   WA2194-U3  a door given a session that is not open: one true sentence, nothing started
#   WA2194-U4, L10  a session named `(unsaved)`: its run and its stop are the live lines of
#              every session (issue 2257, the third repair pass: a replay starts no
#              simulation, each such line says a sentence); Netlist > Recreate stays the
#              comment `# not replayed: ...`
#   WA2194-L11 Netlist > Recreate: the entry's own live line, not the netlist's
#   WA2194-L5c Simulation > Stop with nothing running: the comment of a refused press
#   WA2194-LK  the run key's line names its session
#   WA2194-R5 to R8  those parts in a fresh xschem: no run and no file for `(unsaved)`;
#              another sheet in front: the bench's own netlist, written once, this
#              session's file untouched; a Stop after the run's end stops nothing; the
#              key's run is stopped by the stop's line, another sheet in front or not
#   (the netlist's own line is no longer written at an entry: rows L1, L8, L9, R2 turned)
#   The last pass (after the closing read; issue 2194, "The last pass"):
#   WA2194-L12, R9  the `(unsaved)` session, a pick inside the run key's work: a comment
#   WA2194-L13, R10 the netlist written and the run then refused: the line of Recreate
#   WA2194-L14, R11 a refused Netlist > Recreate: a comment, no netlist at a replay
#   WA2194-L15, R12 the campaign's maker and the export: no bare netlist line
#   (U3 holds the fourth door, Netlist > Recreate)
#   WA2194-U5  a netlist that cannot be made passes the engine's error on whole
#   WA2194-L13k the run key on the road of L13
#   WA2194-R1 to R4  those parts of the log given again in a FRESH xschem (a second xschem
#              with its own copy of the bench and its own stand-in simulator): the refused
#              presses start nothing, each taken press starts one run, the stop's line
#              stops the run the replay started (and a control, the same part without
#              that line, leaves it under way); it ends on the bench with no `replay
#              STOPPED`
#
# The L and R rows read the session log: they run with it on (`run_suites.sh --logdir`,
# the full regression's display arm); elsewhere they are one `skip:` line.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_run_entries_write_run_line_2194
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH runentries2194
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

set RUNL  [list ase::ui::do_run $gkey]
set EXL   [list ase::ui::do_run_existing $gkey]
set STOPL [list ase::ui::do_stop $gkey]

if {$HAVEX} {
  set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
  set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
  t_windows
}
proc t_on_main {} { if {$::HAVEX} { catch {xschem new_schematic switch $::cv} ; update } }

## ── the spy: what the doors hand to `xschem log_action` (the entries' own lines only) ──
proc t_spy_on {} {
  set ::T_LA {}
  rename ::xschem ::t_real_xschem
  proc ::xschem {args} {
    if {[lindex $args 0] eq {log_action}} { lappend ::T_LA [lrange $args 1 end] }
    return [uplevel 1 [linsert $args 0 ::t_real_xschem]]
  }
}
proc t_spy_off {} { rename ::xschem {} ; rename ::t_real_xschem ::xschem }
## live:<line> for a line of a run entry written live, comment:<text> for its comment
## (written to the file alone), nothing for the word that tells a menu's wrapper to add
## no line; everything else the doors hand over is left out
proc t_spied {} {
  set o {}
  foreach a $::T_LA {
    if {[llength $a] == 1 && ([string match {ase::ui::do_*} [lindex $a 0]] || [string match {ase::ui::unsaved_session_did *} [lindex $a 0]])} { lappend o live:[lindex $a 0] }
    if {[llength $a] == 2 && [lindex $a 0] eq {-noecho} && [string match {# refused: ase::ui::do_*} [lindex $a 1]]} { lappend o comment:[lindex $a 1] }
    if {[llength $a] == 2 && [lindex $a 0] eq {-noecho} && [string match {# not replayed: ase::ui::do_*} [lindex $a 1]]} { lappend o comment:[lindex $a 1] }
    if {$a eq {-nothing}} { lappend o nothing }
  }
  set ::T_LA {}
  return $o
}

## ── WA2194-U1: the doors, as the entries call them (both arms) ────────────────────────
t_on_main
t_hold
t_spy_on
set r [t_ans ase::ui::do_run $gkey]
set live [t_until {t_running} 30000]
set u1 [list $live [string match RAISED:* $r] [t_spied]]
t_ans ase::ui::do_run $gkey
lappend u1 [t_spied]
t_ans ase::ui::do_run_existing $gkey
lappend u1 [t_spied]
## the run key's own call of the door (ase::ui::run_for_window sets `runfrom` so)
set ::ase::ui::runfrom sheet
t_ans ase::ui::do_run $gkey
set ::ase::ui::runfrom window
lappend u1 [t_spied]
t_spy_off
set ended [t_release] ; t_settle 800
if {$HAVEX} { t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 1500 }
t_on_main
t_hold
t_spy_on
set r [t_ans ase::ui::do_run_existing $gkey]
set live2 [t_until {t_running} 30000]
lappend u1 $ended $live2 [string match RAISED:* $r] [t_spied]
t_spy_off
t_release ; t_settle 800
if {$HAVEX} { t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 1500 }
check "WA2194-U1 the door of Netlist and Run called with nothing running writes its live\
 line; called again during that run, its comment to the file alone and the word that keeps\
 a menu's wrapper from adding a line; the door of Run during the run the same with its own\
 name; the run key's own call of the door writes no line here (the key writes its own);\
 the door of Run with nothing running writes its live line (the run started; the door\
 raised; what the door of Netlist and Run wrote; ...refused; the door of Run refused; the\
 run key's call; the run ended; the run of Run started; it raised; what it wrote)" $u1 \
  [list 1 0 [list live:$RUNL] [list "comment:# refused: $RUNL" nothing] \
        [list "comment:# refused: $EXL" nothing] {} 1 1 0 [list live:$EXL]]

## ── WA2194-U2: a run that could not start ─────────────────────────────────────────────
t_on_main
rename ::ase::run ::t_real_run
proc ::ase::run {args} { error "stand-in: the run could not start" }
t_spy_on
set r [t_ans ase::ui::do_run $gkey]
set u2 [list [string match RAISED:* $r] [t_spied] [t_running]]
t_spy_off
rename ::ase::run {} ; rename ::t_real_run ::ase::run
check "WA2194-U2 a run that could not start (a stand-in for ase::run that raises): the door\
 says so as before and its line is the comment, not a live line (the door raised; what it\
 wrote; a run under way)" $u2 [list 0 [list "comment:# refused: $RUNL" nothing] 0]
catch {ase::ui::set_status $gkey idle}

## ── WA2194-U5 (the last pass): a netlist that cannot be made passes its error on whole ─
## A stand-in for the editor's netlister raises with an error code of its own.
t_on_main
rename ::xschem ::t_real_xschem5
proc ::xschem {args} {
  if {[lindex $args 0] eq {netlist}} { return -code error -errorcode {WA2194 7} "stand-in: the netlister failed" }
  return [uplevel 1 [linsert $args 0 ::t_real_xschem5]]
}
set rc5 [catch {ase::netlist [ase::session_state $gkey]} m5 o5]
rename ::xschem {} ; rename ::t_real_xschem5 ::xschem
set ec5 {} ; catch {set ec5 [dict get $o5 -errorcode]}
check "WA2194-U5 the editor's netlister raising under ASE-L's netlist: the caller gets the\
 error with its own code and text, and the count that holds the netlist's line back is\
 down again (it raised; the error's code; its text; the count)" \
  [list $rc5 $ec5 [string match {*the netlister failed*} $m5] $::ase::netlist_line_off] {1 {WA2194 7} 1 0}

set LOGFN [t_ans xschem get actionlog_filename]
set LOGOK [expr {$LOGFN ne {} && ![string match RAISED:* $LOGFN] && [file exists $LOGFN]}]

## ── WA2194-U3 (the repair pass): a line that names no open session ────────────────────
t_on_main
set NOK glib/bench/no_such_state
set NOSAID "ase: no ASE-L session named $NOK is open in this xschem; the line was not carried out."
t_said_on
t_spy_on
set u3 {}
foreach d {do_run do_run_existing do_stop do_netlist_recreate} {
  set ::T_SAID {}
  set r [t_ans ase::ui::$d $NOK]
  lappend u3 [list [string match RAISED:* $r] $::T_SAID [t_spied]]
}
t_spy_off
lappend u3 [t_running]
set e3 {}
foreach d {do_run do_run_existing do_stop do_netlist_recreate} {
  lappend e3 [list 0 [list $NOSAID] [list "comment:# refused: [list ase::ui::$d $NOK]" nothing]]
}
lappend e3 0
check "WA2194-U3 the doors of Netlist and Run, of Run, of Stop and of Netlist > Recreate\
 (every door that has a line of its own in the log) given a session that is\
 not open in this xschem: each says the one sentence that no such session is open and\
 nothing else (not that the schematic cannot be found, not silence), starts nothing, and\
 its own press is a comment (per door: it raised; all it said; what it wrote; then: a run\
 under way)" $u3 $e3

## ── WA2194-U4 (the repair pass): a session whose setup is not in the log ──────────────
## Tools > `Launch ASE-L` makes a session named `<library>/<cell>/(unsaved)`
## (ase::new_session); the state loaded into it is no line of the log. Netlist > Recreate
## of such a session that does its work writes `# not replayed: ...`, never a live line.
## Its run and its stop write the live line of every session (issue 2257, the third repair
## pass: given again they start and stop nothing and say one sentence each).
## With a display the entries are pressed in that session's own window (the menu's
## `Netlist and Run` and `Stop`, the strip's `>`); without one the doors are called.
set ukey [ase::new_session glib bench schematic]
set URUND [file join $scratch run_unsaved]
file mkdir $URUND
set ust [ase::session_state $ukey]
dict set ust rundir $URUND
dict set ust analyses {{type op enabled 1} {type tran enabled 1 stop 10m step 100u}}
dict set ust sim_entry {name g2122}
dict set ust sweep {}
dict set ust variables {}
dict set ust outputs {{name lp expr lp plot 1 save 0}}
dict set ust measurements {}
dict set ust save_op_params 0
ase::session_update $ukey $ust
set utop {}
if {$HAVEX} {
  ase::ui::open $ukey glib bench [lindex [split $ukey /] end] ; update
  set utop [ase::ui::window_for $ukey]
  catch {ase::ui::populate $ukey} ; catch {ase::ui::set_status $ukey idle} ; update
}
proc t_urunning {} { return [expr {[ase::ui::run_busy $::ukey] ne {}}] }
proc t_upress {door} {
  global ukey utop HAVEX
  if {!$HAVEX} { return [t_ans ase::ui::$door $ukey] }
  catch {xschem new_schematic switch $::cv} ; update
  switch -- $door {
    do_run          { return [t_ans $utop.mb.sim invoke [$utop.mb.sim index [ase::ui::lbl_netlist_and_run]]] }
    do_stop         { return [t_ans $utop.mb.sim invoke [$utop.mb.sim index [ase::ui::lbl_stop]]] }
    do_run_existing { return [t_ans $utop.strip.run invoke] }
    do_netlist_recreate { return [t_ans $utop.mb.sim.netlist invoke [$utop.mb.sim.netlist index [ase::ui::lbl_netlist_recreate]]] }
  }
}
proc t_notrep {door} { return "# not replayed: [list ase::ui::$door $::ukey]: a log writes no netlist of a session named (unsaved)" }
## the line of a run or of a stop of the session named `(unsaved)` (issue 2257, the last
## pass): a name of its own, which starts and stops nothing by any road
proc t_udid {door {key {}}} { if {$key eq {}} { set key $::ukey } ; return [list ase::ui::unsaved_session_did $door $key] }
set u4l0 0 ; if {$LOGOK} { set u4l0 [string length [t_rd $LOGFN]] }
t_hold
t_spy_on
set r [t_upress do_run]
set live [t_until {t_urunning} 30000] ; t_settle 300
set u4 [list [string match RAISED:* $r] $live [t_spied]]
set r [t_upress do_stop]
set stopped [t_until {expr {![t_urunning]}} 30000] ; t_settle 300
lappend u4 [string match RAISED:* $r] $stopped [t_spied]
catch {file delete $SLOWRUN} ; t_settle 800
if {$HAVEX} { t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 1500 }
t_hold
set r [t_upress do_run_existing]
set live2 [t_until {t_urunning} 30000] ; t_settle 300
lappend u4 [string match RAISED:* $r] $live2 [t_spied]
catch {file delete $SLOWRUN}
t_until {expr {![t_urunning]}} 90000 ; t_settle 800
if {$HAVEX} { t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 1500 }
## Netlist > Recreate of that session, nothing running: the netlist is written
set unl [file join $URUND bench.spice]
catch {file delete $unl}
set r [t_upress do_netlist_recreate] ; t_settle 300
lappend u4 [string match RAISED:* $r] [file exists $unl] [t_spied]
t_spy_off
set T10 {} ; if {$LOGOK} { set T10 [string range [t_rd $LOGFN] $u4l0 end] }
set u4n [expr {($HAVEX && !$LOGOK) ? 2 : 1}]
set ukey10 $ukey ; set NOTREP10 [t_notrep do_netlist_recreate]
set U4RUN [list "live:[t_udid do_run]"] ; set U4STOP [list "live:[t_udid do_stop]"]
if {$u4n == 2} { lappend U4RUN "live:[list ase::ui::do_run $ukey]" ; lappend U4STOP "live:[list ase::ui::do_stop $ukey]" }
check "WA2194-U4 a session named `(unsaved)` (the one Tools > Launch ASE-L makes): Netlist and\
 Run that starts the run, Stop that stops it and Run that starts one each write a LIVE\
 line under a name of its own, `ase::ui::unsaved_session_did <entry> <session>`, which\
 starts and stops nothing by any road (issue 2257, the last pass; in the third repair\
 pass the door's own name, which an older xschem and a `source` carried out; until that\
 pass the comment `# not replayed: ...`); Netlist > Recreate that writes the netlist\
 writes the comment `# not replayed: ...: a log writes no netlist of a session named\
 (unsaved)` to the file alone and the word that keeps a wrapper from adding a line (per\
 entry: it raised; the run started, was stopped, started, the netlist is there; what was\
 written. With a display and the session log OFF, the wrapper of a menu's pick has no log\
 to ask whether the door wrote its line and hands the entry's own command over as well:\
 a second line at this row's spy for the two menu entries, and nothing written anywhere)" $u4 \
  [list 0 1 $U4RUN 0 1 $U4STOP \
        0 1 [list "live:[t_udid do_run_existing]"] \
        0 1 [list "comment:[t_notrep do_netlist_recreate]" nothing]]
## ── the last pass (C1): a pick of that session's own Netlist and Run made INSIDE the run
## key's work (a stand-in for ase::ui::temp_take picks it once, as row L9 of
## test_run_key_log_line_2125 does for a session on a state view). The key goes to the
## session used last: this one.
set TC1 {}
set c1live -
if {$HAVEX && $LOGOK} {
  catch {xschem new_schematic switch $cv} ; update
  set ::t_inner 0
  rename ::ase::ui::temp_take ::t_real_tt
  proc ::ase::ui::temp_take {args} {
    if {$::t_inner == 1} {
      set ::t_inner 2
      catch {$::utop.mb.sim invoke [$::utop.mb.sim index [ase::ui::lbl_netlist_and_run]]}
    }
    return [::t_real_tt {*}$args]
  }
  set c1l0 [string length [t_rd $LOGFN]]
  t_hold
  set ::t_inner 1
  t_callkey $cv ; update
  set c1live [t_until {t_urunning} 30000] ; t_settle 600
  set TC1 [string range [t_rd $LOGFN] $c1l0 end]
  rename ::ase::ui::temp_take {} ; rename ::t_real_tt ::ase::ui::temp_take
  catch {file delete $SLOWRUN}
  t_until {expr {![t_urunning]}} 90000 ; t_settle 800
  t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 1500
}
## the session and its window go: the rows below are the state view's session alone
catch {dict set ::ase::sessions $ukey saved [ase::session_state $ukey]}
catch {ase::ui::close $ukey}
catch {ase::session_close $ukey}
catch {update}
t_on_main

set LROWS {WA2194-L1 WA2194-L2 WA2194-L3 WA2194-L4 WA2194-L5 WA2194-L5b WA2194-L6 WA2194-L7 WA2194-L8 WA2194-L0 WA2194-T1 WA2194-T2 WA2194-L9 WA2194-L5c WA2194-L10 WA2194-L11 WA2194-L12 WA2194-L13 WA2194-L13k WA2194-L14 WA2194-L15 WA2194-LK WA2194-R1 WA2194-R2 WA2194-R3 WA2194-R4 WA2194-R5 WA2194-R6 WA2194-R7 WA2194-R8 WA2194-R9 WA2194-R10 WA2194-R11 WA2194-R12}
if {!$HAVEX} {
  puts "skip: $LROWS the run entries' lines in the session log (no DISPLAY: the entries are the session window's)"
} elseif {!$LOGOK} {
  puts "skip: $LROWS the run entries' lines in the session log need the session log (run with --logdir)"
} else {
catch {xschem new_schematic switch $cv}
set ::t_l0 0
proc t_mark {} { set ::t_l0 [string length [t_rd $::LOGFN]] }
proc t_tail {} { return [string range [t_rd $::LOGFN] $::t_l0 end] }
## the lines of `text` that a replay runs and the comments of a refused press, in order;
## the netlist's own line is `N` (its path is the run directory's)
proc t_part {text} {
  set o {}
  foreach l [split [string trim $text] \n] {
    if {$l eq {}} { continue }
    if {[string match {#*} $l] && ![string match {# refused:*} $l] && ![string match {# not replayed:*} $l]} { continue }
    if {[string match {xschem netlist *} $l]} { lappend o N } else { lappend o $l }
  }
  return $o
}
# (the line that says which window became active, `window <n> activated: <name>`, is written
#  when the window manager hands the keyboard over, and on a loaded machine that can be after
#  the row's own line: it is no line of what a row did, and is left out of both readings)
proc t_ciw_own {} {
  set o {}
  foreach x [split [string trim [.ciw.l.t get 1.0 end]] "\n"] { if {![regexp {^window [0-9]+ activated: } $x]} { lappend o $x } }
  return $o
}
proc t_ciw_last {} {
  set l {}
  foreach x [t_ciw_own] { if {[string trim $x] ne {}} { set l $x } }
  return $l
}
set SIM $gtop.mb.sim
proc t_inv {lbl} { catch {xschem new_schematic switch $::cv} ; return [t_ans $::SIM invoke [$::SIM index $lbl]] }
proc t_done {} {
  t_until {expr {![t_running]}} 60000 ; t_settle 500
  t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 1700
  catch {xschem new_schematic switch $::cv} ; update
}
t_done

## ── WA2194-L10 (the repair pass): the part of the log the entries of U4 wrote ─────────
check "WA2194-L10 the session log's part of those four entries of the session named\
 `(unsaved)`: the three live lines of the run, the stop and the Run, each under the name\
 that starts and stops nothing (`ase::ui::unsaved_session_did <entry> <session>`: issue\
 2257, the last pass; until the third repair pass three comments `# not replayed: ...`),\
 the comment `# not replayed: ...` of Netlist > Recreate, and no netlist's line (the part\
 of the log)" [t_part $T10] \
  [list [t_udid do_run $ukey10] [t_udid do_stop $ukey10] [t_udid do_run_existing $ukey10] $NOTREP10]

## ── WA2194-L12 (the last pass, C1): the pick inside the key's work, `(unsaved)` ───────
check "WA2194-L12 in the session named `(unsaved)`, a pick of its Netlist and Run that lands\
 inside the run key's work: the run starts, and the session log holds the pick's live\
 line under the name that starts nothing (`ase::ui::unsaved_session_did do_run\
 <session>`, written by the door: issue 2257, the last pass; until the third repair pass\
 the comment `# not replayed: ...`), and the comment of the key's refused press (the run\
 started; the part of the log)" [list $c1live [t_part $TC1]] \
  [list 1 [list [t_udid do_run $ukey10] "# refused: ase::ui::run_for_current"]]

## ── WA2194-L11 (the repair pass): Netlist > Recreate, the session of a state view ─────
t_mark
set r [t_ans $gtop.mb.sim.netlist invoke [$gtop.mb.sim.netlist index [ase::ui::lbl_netlist_recreate]]] ; t_settle 400
set T11 [t_tail]
check "WA2194-L11 Simulation > Netlist > Recreate in the ASE-L window with nothing running:\
 the session log holds the entry's own live line, once, and not the netlist's own line (the\
 pick raised; the part of the log)" \
  [list [string match RAISED:* $r] [t_part $T11]] [list 0 [list [list ase::ui::do_netlist_recreate $gkey]]]
set RECL [list ase::ui::do_netlist_recreate $gkey]

## ── WA2194-L13 (the last pass, C2): the netlist written, the run then refused ─────────
## A pole-zero analysis with `klu` among the options is refused when the deck is made,
## AFTER the netlist was written. The record is what was done: the line of Netlist >
## Recreate, live, in the file alone; then the comment of the refused press. The setup is
## put right and Simulation > Run runs on that netlist.
set st13 [ase::session_state $gkey]
set an13 [dict get $st13 analyses]
set op13 {} ; catch {set op13 [dict get $st13 options]}
set stx $st13
dict set stx analyses [linsert $an13 end {type pz enabled 1 inp lp inn 0 outp lp outn 0}]
dict set stx options {{name klu value 1}}
ase::session_update $gkey $stx
set nlf13 [file join $RUND bench.spice]
catch {file delete $nlf13}
t_mark
set r [t_inv [ase::ui::lbl_netlist_and_run]] ; t_settle 700
set made13 [file exists $nlf13]
set run13 [t_running]
set last13 [string match {*pz analysis cannot run*} [join [lrange [t_ciw_own] end-3 end] |]]
set stx [ase::session_state $gkey]
dict set stx analyses $an13
dict set stx options $op13
ase::session_update $gkey $stx
t_hold
set r2 [t_inv [ase::ui::lbl_run]]
set live13 [t_until {t_running} 30000] ; t_settle 400
set T13 [t_tail]
t_release ; t_done
check "WA2194-L13 Simulation > Netlist and Run that writes its netlist and is then refused\
 (pole-zero under klu), the setup put right, Simulation > Run: the session log holds the\
 live line of Netlist > Recreate (what was done), the comment of the refused press, and\
 the live line of Run; the refusal's sentence is still among the Command window's last\
 lines (the pick raised; the netlist is there; a run under way after the refusal; the\
 sentence; Run started; the part of the log)" \
  [list [string match RAISED:* $r] $made13 $run13 $last13 $live13 [t_part $T13]] \
  [list 0 1 0 1 1 [list $RECL "# refused: $RUNL" $EXL]]

## ── WA2194-L13k (the last pass, C2): the same road by the run KEY ─────────────────────
set stx [ase::session_state $gkey]
dict set stx analyses [linsert $an13 end {type pz enabled 1 inp lp inn 0 outp lp outn 0}]
dict set stx options {{name klu value 1}}
ase::session_update $gkey $stx
catch {file delete $nlf13}
catch {xschem new_schematic switch $cv} ; update
t_mark
set r [t_ans t_callkey $cv]
update ; t_settle 900
set made13k [file exists $nlf13]
set run13k [t_running]
set T13k [t_tail]
set stx [ase::session_state $gkey]
dict set stx analyses $an13
dict set stx options $op13
ase::session_update $gkey $stx
t_done
check "WA2194-L13k the run key on the bench's sheet, the same setup (the netlist is written,\
 the run then refused): the session log holds the live line of Netlist > Recreate and the\
 comment of the key's refused press (the key raised; the netlist is there; a run under\
 way; the part of the log)" \
  [list [string match RAISED:* $r] $made13k $run13k [t_part $T13k]] \
  [list 0 1 0 [list $RECL "# refused: ase::ui::run_for_current"]]

## ── WA2194-L14 (the last pass): Netlist > Recreate refused while a run is under way ───
t_hold
t_ans $gtop.strip.netrun invoke
set live [t_until {t_running} 30000] ; t_settle 400
t_mark
set r [t_ans $gtop.mb.sim.netlist invoke [$gtop.mb.sim.netlist index [ase::ui::lbl_netlist_recreate]]] ; t_settle 400
set T14 [t_tail]
t_release ; t_done
check "WA2194-L14 Simulation > Netlist > Recreate picked while a run is under way: refused,\
 and the session log holds the comment `# refused: ...` alone, no live line (the run under\
 way; the pick raised; the part of the log)" \
  [list $live [string match RAISED:* $r] [t_part $T14]] [list 1 0 [list "# refused: $RECL"]]

## ── WA2194-L15 (the last pass): the other makers of a netlist write no bare line ──────
## The campaign's maker (ase::ui::camp_netlist_text, which Run Campaign and Re-run Point
## call) and Export for Optimizer (its folder chooser answered by a stand-in).
if {[llength [info commands ::tk_chooseDirectory]]} { rename ::tk_chooseDirectory ::t_real_cd }
set EXPD [file join $scratch exported2194]
proc ::tk_chooseDirectory {args} { return $::EXPD }
catch {xschem new_schematic switch $cv} ; update
catch {file delete $nlf13}
t_mark
set r [t_ans ase::ui::camp_netlist_text $gkey]
set T15a [t_tail]
set made15 [file exists $nlf13]
t_mark
set r2 [t_ans ase::ui::optexport $gkey] ; t_settle 500
set T15b [t_tail]
rename ::tk_chooseDirectory {}
if {[llength [info commands ::t_real_cd]]} { rename ::t_real_cd ::tk_chooseDirectory }
check "WA2194-L15 the campaign's maker of the netlist and Export for Optimizer: each makes\
 its netlist and the session log holds no `xschem netlist <file>` line and no other line\
 that a replay runs (the maker raised; the session's netlist is written; the part of the\
 log; the export raised; files the export wrote; the part of the log)" \
  [list [string match RAISED:* $r] $made15 [t_part $T15a] [string match RAISED:* $r2] \
        [expr {[llength [glob -nocomplain -directory $EXPD *]] > 0}] [t_part $T15b]] {0 1 {} 0 1 {}}

## ── WA2194-L1: the menu's Netlist and Run, taken ──────────────────────────────────────
t_hold
t_mark
set r [t_inv [ase::ui::lbl_netlist_and_run]]
set live [t_until {t_running} 30000] ; t_settle 400
set T1 [t_tail]
check "WA2194-L1 Simulation > Netlist and Run in the ASE-L window with nothing running: the\
 run starts and the session log holds the entry's live line ALONE, once: the netlist's\
 own line (`xschem netlist <file>`: a path and no design) is not written at this entry,\
 and no comment (the pick raised; the run started; the part of the log)" \
  [list [string match RAISED:* $r] $live [t_part $T1]] [list 0 1 [list $RUNL]]

## ── WA2194-L2: the same entry during the run ──────────────────────────────────────────
t_mark
set r [t_inv [ase::ui::lbl_netlist_and_run]] ; t_settle 400
set T2 [t_tail]
check "WA2194-L2 the same entry picked again while that run is under way: the session log\
 holds the comment `# refused: ...` alone, no live line, and the Command window's last\
 line is still the refusal's sentence (the pick raised; the part of the log; the Command\
 window's last line names the run under way)" \
  [list [string match RAISED:* $r] [t_part $T2] [string match {*a simulation is already running for*} [t_ciw_last]]] \
  [list 0 [list "# refused: $RUNL"] 1]

## ── WA2194-L3: the menu's Run during the run ──────────────────────────────────────────
t_mark
set r [t_inv [ase::ui::lbl_run]] ; t_settle 400
set T3 [t_tail]
check "WA2194-L3 Simulation > Run picked while the run is under way: its comment alone, no\
 live line (the pick raised; the part of the log)" \
  [list [string match RAISED:* $r] [t_part $T3]] [list 0 [list "# refused: $EXL"]]

## ── WA2194-L4: the strip's two buttons during the run ─────────────────────────────────
t_mark
set r1 [t_ans $gtop.strip.netrun invoke] ; t_settle 300
set r2 [t_ans $gtop.strip.run invoke] ; t_settle 400
set T4 [t_tail]
check "WA2194-L4 the strip's `N&>` and `>` pressed while the run is under way: a comment\
 each, no live line (a press raised; the part of the log)" \
  [list [expr {[string match RAISED:* $r1] || [string match RAISED:* $r2]}] [t_part $T4]] \
  [list 0 [list "# refused: $RUNL" "# refused: $EXL"]]

## ── WA2194-L5: Simulation > Stop during the run ───────────────────────────────────────
t_mark
set r [t_inv [ase::ui::lbl_stop]]
set stopped [t_until {expr {![t_running]}} 30000] ; t_settle 400
set T5 [t_tail]
check "WA2194-L5 Simulation > Stop during the run: the run is stopped and the session log\
 holds the entry's own live line, as before (the pick raised; the run ended; the part of\
 the log)" [list [string match RAISED:* $r] $stopped [t_part $T5]] [list 0 1 [list $STOPL]]
catch {file delete $SLOWRUN}
t_done

## ── WA2194-L5b: the strip's `!` during a run ──────────────────────────────────────────
t_hold
t_ans $gtop.strip.netrun invoke
set live [t_until {t_running} 30000] ; t_settle 400
t_mark
set r [t_ans $gtop.strip.stop invoke]
set stopped [t_until {expr {![t_running]}} 30000] ; t_settle 400
set T5b [t_tail]
t_mark
set r2 [t_ans $gtop.strip.stop invoke] ; t_settle 400
set T5c [t_tail]
check "WA2194-L5b the strip's `!` during a run: the run is stopped and the session log\
 holds the line Simulation > Stop writes, once; pressed again with nothing running it\
 writes the comment of a refused press and no live line (the run under way; the button\
 raised; the run ended; the part of the log; the part of the second press)" \
  [list $live [string match RAISED:* $r] $stopped [t_part $T5b] [t_part $T5c]] \
  [list 1 0 1 [list $STOPL] [list "# refused: $STOPL"]]
catch {file delete $SLOWRUN}
t_done

## ── WA2194-L6: the menu's Run, taken ──────────────────────────────────────────────────
t_hold
t_mark
set r [t_inv [ase::ui::lbl_run]]
set live [t_until {t_running} 30000] ; t_settle 400
set T6 [t_tail]
check "WA2194-L6 Simulation > Run with nothing running: the run starts and the session log\
 holds the entry's live line ONCE (the pick raised; the run started; the part of the\
 log)" [list [string match RAISED:* $r] $live [t_part $T6]] [list 0 1 [list $EXL]]
t_release ; t_done

## ── WA2194-L5c (the repair pass): Simulation > Stop with nothing running ─────────────
## The run of L6 has ended. The pick stops nothing: its record is the comment of a refused
## press, not a live line (given again after the run's own line, the live line stopped a
## run the session had let end).
t_mark
set r [t_inv [ase::ui::lbl_stop]] ; t_settle 400
set T6c [t_tail]
check "WA2194-L5c Simulation > Stop picked when nothing runs: it says that no simulation is\
 running and the session log holds the comment `# refused: ...` alone, no live line (the\
 pick raised; the part of the log; the Command window's last line)" \
  [list [string match RAISED:* $r] [t_part $T6c] [string match {*no simulation running for this session*} [t_ciw_last]]] \
  [list 0 [list "# refused: $STOPL"] 1]

## ── WA2194-L7: the strip's `>`, taken ─────────────────────────────────────────────────
t_hold
t_mark
set r [t_ans $gtop.strip.run invoke]
set live [t_until {t_running} 30000] ; t_settle 400
set T7 [t_tail]
check "WA2194-L7 the strip's `>` with nothing running: the run starts and the session log\
 holds the live line of Run (the button raised; the run started; the part of the log)" \
  [list [string match RAISED:* $r] $live [t_part $T7]] [list 0 1 [list $EXL]]
t_release ; t_done

## ── WA2194-L8: the strip's `N&>`, taken ───────────────────────────────────────────────
t_hold
t_mark
set r [t_ans $gtop.strip.netrun invoke]
set live [t_until {t_running} 30000] ; t_settle 400
set T8 [t_tail]
check "WA2194-L8 the strip's `N&>` with nothing running: the run starts and the session log\
 holds the live line of Netlist and Run alone, no netlist's line (the button raised; the\
 run started; the part of the log)" \
  [list [string match RAISED:* $r] $live [t_part $T8]] [list 0 1 [list $RUNL]]
t_release ; t_done

## ── WA2194-LK (the repair pass): the run KEY's line names its session ────────────────
## The key as the editor gets it, on the bench's sheet, nothing running: where it starts
## the run its line is the line the entry writes (`ase::ui::do_run <session>`), not the
## key's own name, which holds no session. Then Simulation > Stop: the stop's line.
t_hold
catch {xschem new_schematic switch $cv} ; update
t_mark
set r [t_ans t_callkey $cv]
update
set live [t_until {t_running} 30000] ; t_settle 400
set TKa [t_tail]
set r2 [t_inv [ase::ui::lbl_stop]]
set stopped [t_until {expr {![t_running]}} 30000] ; t_settle 400
set TK [t_tail]
check "WA2194-LK the run key pressed on the bench's sheet with nothing running: the run\
 starts and the session log holds the line that names the session, as the entry's does,\
 and not the key's own name; Simulation > Stop then adds the stop's line (the key raised;\
 the run started; the part of the log after the key; the run was stopped; the whole part)" \
  [list [string match RAISED:* $r] $live [t_part $TKa] $stopped [t_part $TK]] \
  [list 0 1 [list $RUNL] 1 [list $RUNL $STOPL]]
catch {file delete $SLOWRUN}
t_done

## ── WA2194-L0: a log of before ────────────────────────────────────────────────────────
## Before this issue a refused pick of the menu's entry was the bare live line. Such a
## log replays as it did: the line presses the door, and the run starts; a press made
## inside a replay writes no line into this session's log.
set F0 [file join $scratch older.log]
t_wr $F0 "$RUNL\n"
catch {xschem new_schematic switch $cv}
set t0 [t_tally]
t_mark
set r [t_ans replay_action_log_run $F0]
update
t_settle 1500
set l0run [t_running]
t_done
check "WA2194-L0 a session log of before this issue (the bare live line of the entry) given\
 again: NO run is started (issue 2257, the third repair pass: a replay starts no\
 simulation; until it the run started and ended), the line says its sentence in the\
 Command window, and the replayed line writes no line of its own into this session's log\
 (the replay's answer; a run under way; decks the simulator was handed; the sentence is\
 in the Command window; the part of the log)" \
  [list $r $l0run [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] \
        [expr {[string first "ase: the simulation of $gkey was not run again: a replay starts no simulation. Press Simulation > Netlist and Run to run it." [.ciw.l.t get 1.0 end]] >= 0}] \
        [t_part [t_tail]]] {1 0 0 1 {}}

## ── WA2194-T1, T2: the door typed in the Command window during a run ──────────────────
## Typed alone and refused, the typed line is the comment, as the menu's pick is. A typed
## line of two commands is left to the Command window, which writes it live and whole as
## before: a line that did work first is never turned into a comment (issue 2171).
proc t_type {cmd} {
  set e .ciw.c.e
  set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
  set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end
  $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return
  event generate $e <KeyRelease> -keysym Return
  update
  if {[llength $::ciw_history] == $n} { ciw_exec }
  if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
}
t_hold
catch {xschem new_schematic switch $cv}
t_ans $gtop.strip.netrun invoke
set live [t_until {t_running} 30000] ; t_settle 400
t_mark
t_type $RUNL ; t_settle 400
set TT1 [t_part [t_tail]]
set ::t_two 0
t_mark
t_type "set ::t_two 1 ; $RUNL" ; t_settle 400
set TT2 [t_part [t_tail]]
check "WA2194-T1 the door's name typed alone in the Command window while a run is under\
 way: refused, and the typed line is the comment alone (the run under way; the part of\
 the log)" [list $live $TT1] [list 1 [list "# refused: $RUNL"]]
check "WA2194-T2 a typed line of two commands, the second one the door, while the run is\
 under way: the first command ran and the Command window writes the typed line whole and\
 live, as before; no comment takes it (the first command ran; the part of the log)" \
  [list $::t_two $TT2] [list 1 [list "set ::t_two 1 ; $RUNL"]]
t_release ; t_done

## ── WA2194-L9: the box about a run under way, `Stop it and close` ─────────────────────
## The bench alone in the main window, saved; its run started with the menu's entry and
## held; Ctrl+w on the sheet as the editor gets it; the box's second button.
set B .aserunquit
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::t_exits }
set ::t_exits 0
rename ::ask_save ::t_real_ask_save
proc ::ask_save {args} { return {} }
## (the stand-ins for `exit` and `ask_save` are taken away again on every way out)
set rc9 [catch {
  catch {ase::ui::save_state $gkey}
  t_hold
  t_mark
  set r [t_inv [ase::ui::lbl_netlist_and_run]]
  set live [t_until {t_running} 30000] ; t_settle 400
  catch {xschem new_schematic switch $cv}
  xschem callback $cv 2 400 300 119 0 0 4 ; update
  set box [t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 8000]
  set btn {} ; catch {set btn [$B.btns.close cget -text]}
  catch {$B.btns.close invoke} ; update
  set stopped [t_until {expr {![t_running]}} 30000] ; t_settle 1500
  set T9 [t_tail]
} e9]
catch {rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save}
catch {rename ::exit {} ; rename ::t_real_exit ::exit}
catch {file delete $SLOWRUN}
if {$rc9} { error "WA2194-L9: $e9" }
set p9 [t_part $T9]
puts "say: WA2194-L9 the part of the log: $p9"
check "WA2194-L9 the bench alone in the main window, its run started with Simulation >\
 Netlist and Run and held, Ctrl+w on the sheet, the box `A simulation is running`, `Stop\
 it and close`: the run is stopped, and after the run's line the session log holds\
 the line Simulation > Stop writes, once (the run started; the box came; its button; the\
 run ended; the first two lines of the part; how often the stop's line stands in it)" \
  [list $live $box $btn $stopped [lrange $p9 0 1] [llength [lsearch -all -exact $p9 $STOPL]]] \
  [list 1 1 {Stop it and close} 1 [list $RUNL $STOPL] 1]

## ── WA2194-R1 to R4: the parts given again in a FRESH xschem ──────────────────────────
## A second xschem makes its own copy of the bench, its own session and its own stand-in
## simulator (this suite's fixture, in a scratch folder of its own), and is handed each
## part through the door of Tools > Replay action log... . Every step answers what the
## replay did: the door's answer, a raise, the `replay STOPPED` lines, the decks its
## simulator was handed, whether a run is still under way after the bound, the sheet in
## the schematic window.
set FOUT [file join $scratch fresh.out]
set FPR  [file join $scratch fresh_probe.tcl]
proc t_seg {name text} { return [t_wr [file join $::scratch $name.log] $text] }
## the part of L9 without the stop's line: the control of R4
set T9C {}
foreach l [split $T9 \n] { if {$l ne $STOPL} { append T9C $l \n } }
set STEPS [list \
  refused  [t_seg seg_refused "$T2$T3$T4"] 0 0 \
  taken    [t_seg seg_taken $T8] 0 0 \
  again    [t_seg seg_again $T7] 0 0 \
  front    [t_seg seg_front $T1] 0 1 \
  donestop [t_seg seg_donestop "$T6$T6c"] 1 0 \
  keystop  [t_seg seg_keystop $TK] 1 0 \
  keyfront [t_seg seg_keyfront $TK] 1 1 \
  launch   [t_seg seg_launch $T10] 0 0 \
  inner    [t_seg seg_inner $TC1] 0 0 \
  prefused [t_seg seg_prefused $T13] 0 0 \
  recrefused [t_seg seg_recrefused $T14] 0 0 \
  makers   [t_seg seg_makers "# the campaign's maker and the export\n$T15a$T15b"] 0 1 \
  control  [t_seg seg_control $T9C] 1 0 \
  stop     [t_seg seg_stop $T9] 1 0]
t_wr $FPR [string map [list @HERE@ $here @OUT@ $FOUT @STEPS@ $STEPS] {
set here {@HERE@}
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH runentries2194fresh
source [file join $here run_doors_fixture_2122.tcl]
set ::f_said {}
set out {}
if {[catch {
  if {$HAVEX} {
    set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
    t_windows ; catch {xschem new_schematic switch $cv}
  }
  catch {rename ::ciw_echo ::ciw_echo_f}
  proc ::ciw_echo {line {tag {}}} { lappend ::f_said $line ; return }
  t_said_on
  ## how often a netlist is written and how often a run reaches its start, by the commands
  set ::f_netl 0 ; set ::f_starts 0
  proc ::f_tr_x {cmd op} { if {[lindex $cmd 1] eq {netlist}} { incr ::f_netl } }
  proc ::f_tr_r {cmd op} { incr ::f_starts }
  trace add execution ::xschem enter ::f_tr_x
  trace add execution ::ase::run_deck enter ::f_tr_r
  foreach {name seg hold front} {@STEPS@} {
    if {$HAVEX} { catch {xschem new_schematic switch $cv} ; update }
    set extra {}
    set ocv {}
    if {$front && $HAVEX} {
      ## another sheet in front, in a tab of its own, when the part is given again
      xschem new_schematic create {} $OTHER ; update
      set ocv [xschem get current_win_path]
      lappend extra infront [file tail [xschem get schname]]
    }
    set uk {}
    if {$name eq {prefused}} {
      ## a run directory with no netlist
      catch {file delete [file join $RUND bench.spice]}
    }
    if {$name eq {launch} || $name eq {inner}} {
      ## a session as Tools > Launch ASE-L makes it at a replay: named `(unsaved)`, the
      ## DEFAULT setup; a run it would start is counted and not started, a netlist it
      ## would write is counted in its run directory
      set uk [ase::new_session glib bench schematic]
      if {$HAVEX} { ase::ui::open $uk glib bench [lindex [split $uk /] end] ; update }
      set ::f_runs 0
      rename ::ase::run_deck ::ase::f_real_run_deck
      proc ::ase::run_deck {args} { incr ::f_runs ; error "the row's stand-in: no run is started here" }
      set ud {} ; catch {set ud [ase::rundir [ase::session_state $uk]]}
      set files0 [llength [glob -nocomplain -directory $ud *]]
      if {$HAVEX} { catch {xschem new_schematic switch $cv} ; update }
    }
    if {$hold} { t_hold }
    set t0 [t_tally] ; set n0 [llength $::f_said] ; set nl0 $::f_netl ; set st0 $::f_starts ; set ::T_SAID {}
    set ans {} ; set rc [catch {set ans [replay_action_log_run $seg]} e]
    catch {update} ; t_settle 700
    ## with the simulator held a run the replay started ends only when a line stops it
    set bound [expr {($name eq {control} || $name eq {donestop}) ? 6000 : ($hold ? 25000 : 60000)}]
    set ended [t_until {expr {![t_running]}} $bound]
    if {$name eq {prefused}} { lappend extra nl [file exists [file join $RUND bench.spice]] }
    if {$name eq {launch} || $name eq {inner}} {
      rename ::ase::run_deck {} ; rename ::ase::f_real_run_deck ::ase::run_deck
      lappend extra runs $::f_runs files [expr {[llength [glob -nocomplain -directory $ud *]] - $files0}]
      catch {dict set ::ase::sessions $uk saved [ase::session_state $uk]}
      catch {ase::ui::close $uk} ; catch {ase::session_close $uk} ; catch {update}
    }
    if {$name eq {front}} {
      set txt {} ; catch {set txt [t_rd [file join $RUND bench.spice]]}
      lappend extra own [regexp -line {^V1 } $txt]
    }
    if {$ocv ne {}} {
      catch {xschem new_schematic switch $ocv} ; catch {xschem set_modify 0}
      catch {xschem new_schematic destroy $ocv {}} ; catch {update}
    }
    ## (a run that plotted leaves the editor on the Waveforms window: the sheet is read in
    ## the schematic window)
    if {$HAVEX} { catch {xschem new_schematic switch $cv} ; update }
    ## the sentences of the lines a replay does not carry out (issue 2257, the third repair
    ## pass): `held` of a run's line, `stopheld` of a stop's line
    lappend extra held [t_said_n {ase: * was not run again: a replay starts no simulation. Press Simulation > *}] \
      stopheld [t_said_n {ase: Stop was not carried out for *: a replay stops no simulation. Press Simulation > Stop to stop a run that is under way.}]
    lappend out $name [concat [list answer $ans raised $rc \
      stopped [llength [lsearch -all -glob [lrange $::f_said $n0 end] {*STOPPED*}]] \
      starts [expr {$::f_starts - $st0}] netl [expr {$::f_netl - $nl0}] ended $ended \
      sheet [file tail [xschem get schname]]] $extra]
    if {$hold} { t_release }
    t_until {expr {![t_running]}} 60000 ; t_settle 1200
  }
} err]} { lappend out RAISED $err }
set f [open {@OUT@} w] ; puts $f $out ; close $f
catch {xschem set_modify 0}
exit 0
}]
catch {file delete $FOUT}
## this xschem's own netlist of the bench, before the fresh one is handed the parts: a
## part of this session given again elsewhere must not write into this session's file
set NLF [file join $RUND bench.spice]
set NL0 [t_rd $NLF]
## the temp folder Export for Optimizer makes its netlist in: a part given again must
## leave no folder of an export there
set AXB [ase::optexport_sentinel_base]
set AX0 [lsort [glob -nocomplain -directory $AXB asexp_*]]
## (the bound of the second xschem is its own and shorter than the runner's; a run made to
## see the rows red, which waits longer at the held steps, names a longer one)
set FBOUND 110
if {[info exists ::env(WA2194_FRESH_BOUND)] && [string is integer -strict $::env(WA2194_FRESH_BOUND)]} { set FBOUND $::env(WA2194_FRESH_BOUND) }
catch {exec timeout -k 10 $FBOUND [info nameofexecutable] --pipe -q --nolog --script $FPR >& [file join $scratch fresh.log]}
## folders of an export that the second xschem left in the temp folder (none is right; one
## that is there is this row's own doing and is taken away again, file by file)
set AXNEW {}
foreach d [lsort [glob -nocomplain -directory $AXB asexp_*]] {
  if {[lsearch -exact $AX0 $d] < 0} {
    lappend AXNEW [file tail $d]
    foreach f [glob -nocomplain -directory $d *] { catch {file delete $f} }
    catch {file delete $d}
  }
}
set fr [string trim [t_rd $FOUT]]
puts "say: WA2194-R the fresh xschem answered: $fr"
proc t_fr {name {keys {answer raised stopped starts netl ended sheet}}} {
  set o {}
  foreach k $keys { if {[catch {dict get [dict get $::fr $name] $k} v]} { set v NO-ANSWER } ; lappend o $k $v }
  return $o
}
check "WA2194-R1 the part of the session log with the four refused presses (the menu's two\
 entries, the strip's two buttons), given again in a fresh xschem: no run is started; the\
 replay ends on the bench, with no `replay STOPPED`" [t_fr refused] \
  {answer 1 raised 0 stopped 0 starts 0 netl 0 ended 1 sheet bench.sch}
set KR {answer raised stopped starts netl ended sheet held stopheld}
check "WA2194-R2 a session opened on a state view, the part with the strip's `N&>` taken (the\
 entry's live line alone), given again there: NO run is started and no netlist is written\
 (issue 2257, the third repair pass: a replay starts no simulation, for a session opened\
 on a state view as for every other; until it one run was started and ended, its netlist\
 written once); the line says its sentence; on the bench, no `replay STOPPED`" [t_fr taken $KR] \
  {answer 1 raised 0 stopped 0 starts 0 netl 0 ended 1 sheet bench.sch held 1 stopheld 0}
check "WA2194-R3 the part with the strip's `>` taken, given again there: NO run is started on\
 the netlist that is there (the third repair pass of issue 2257; until it one run was\
 started and ended), no netlist is written, and the line says its sentence" [t_fr again $KR] \
  {answer 1 raised 0 stopped 0 starts 0 netl 0 ended 1 sheet bench.sch held 1 stopheld 0}
check "WA2194-R4 the part of the box's `Stop it and close` (the run's line and the\
 stop's line), given again there with the simulator held: NO run is started and nothing\
 is under way at the replay's end; the run's line says its sentence, and the stop's line\
 stops nothing and says its own (the third repair pass of issue 2257; until it the replay\
 started the run and its stop's line stopped it). The same part without the stop's line\
 (the control): no run, the run's sentence alone. THE PART ENDS WITH THE LINE OF THE KEY'S\
 CLEAR, `xschem exit` (issue 2292: the session's close cleared the sheet of the one tab, a\
 Waveform Viewer's window beside it, and wrote no line of that), so both replays end on\
 the cleared sheet, as the session did (the control; the part; the part's third line)" \
  [list [t_fr control {answer raised stopped starts ended sheet held stopheld}] [t_fr stop {answer raised stopped starts ended sheet held stopheld}] [lindex $p9 2]] \
  [list {answer 1 raised 0 stopped 0 starts 0 ended 1 sheet untitled.sch held 1 stopheld 0} \
        {answer 1 raised 0 stopped 0 starts 0 ended 1 sheet untitled.sch held 1 stopheld 1} {xschem exit}]
check "WA2194-R5 (the repair pass) the part of the session named `(unsaved)` (Netlist and\
 Run, Stop, Run, Netlist > Recreate: row L10), given again in a fresh xschem where such a\
 session stands with the default setup, as Tools > Launch ASE-L leaves it at a replay: NO\
 run is started and NO file is written in that session's run directory; no `replay\
 STOPPED`. (Issue 2257, the last pass: the two run lines and the stop's line are live\
 lines of the name that starts and stops nothing, and each says its sentence; until the\
 third repair pass they were comments that said nothing. The line of Netlist > Recreate\
 is the comment still: no netlist is written.)" \
  [t_fr launch {answer raised stopped runs files held stopheld}] {answer 1 raised 0 stopped 0 runs 0 files 0 held 2 stopheld 1}
check "WA2194-R6 (the repair pass) the part of Simulation > Netlist and Run (row L1) given\
 again in a fresh xschem with ANOTHER sheet's tab in front: NO run is started and NO\
 netlist is written, of the bench or of the sheet in front (issue 2257, the third repair\
 pass; until it the bench's run was started and its netlist written once); the line says\
 its sentence, and the netlist file of THIS xschem's session is as it was (the fresh\
 xschem: the sheet in front, runs started, netlists written, a netlist of the bench in its\
 run directory, the sentence; this session's file unchanged)" \
  [list [t_fr front {answer raised infront starts netl own held}] [expr {[t_rd $NLF] eq $NL0 && $NL0 ne {}}]] \
  [list {answer 1 raised 0 infront other.sch starts 0 netl 0 own 0 held 1} 1]
check "WA2194-R7 (the repair pass) the part of a run that ENDED and a Simulation > Stop\
 picked after it (rows L6 and L5c: the run's live line, the comment of the refused stop),\
 given again there with the simulator held: NO run is started (issue 2257, the third\
 repair pass; until it the run the replay started was still under way after it), the\
 run's line says its sentence, and the comment says nothing" [t_fr donestop {answer raised stopped starts ended held stopheld}] \
  {answer 1 raised 0 stopped 0 starts 0 ended 1 held 1 stopheld 0}
check "WA2194-R8 (the repair pass) the part of the run KEY and a Stop (row LK), given again\
 there with the simulator held: NO run is started and the stop's line stops nothing\
 (issue 2257, the third repair pass; until it the run was started and the stop's line\
 stopped it); each of the two lines says its sentence, on the bench's sheet and with\
 another sheet's tab in front alike (the bench in front; another sheet in front)" \
  [list [t_fr keystop {answer raised stopped starts ended held stopheld}] [t_fr keyfront {answer raised stopped infront starts ended held stopheld}]] \
  [list {answer 1 raised 0 stopped 0 starts 0 ended 1 held 1 stopheld 1} {answer 1 raised 0 stopped 0 infront other.sch starts 0 ended 1 held 1 stopheld 1}]
check "WA2194-R9 (the last pass, C1) the part of row L12 (the `(unsaved)` session, the pick\
 inside the key's work), given again in a fresh xschem where such a session stands with\
 the default setup: NO run is started and NO file is written in that session's run\
 directory" [t_fr inner {answer raised stopped runs files}] {answer 1 raised 0 stopped 0 runs 0 files 0}
check "WA2194-R10 (the last pass, C2) the part of row L13 (the netlist written, the run\
 refused, then Run), given again in a fresh xschem in a run directory with NO netlist: NO\
 netlist is written (issue 2257, the last pass, on the user's answer of 13 December 2026:\
 a replay holds Netlist > Recreate too; until it the line of Netlist > Recreate wrote the\
 netlist once) and NO run is made (the third repair pass; until it the run was made);\
 the line of Run says its sentence" \
  [t_fr prefused {answer raised stopped starts netl ended nl held}] \
  {answer 1 raised 0 stopped 0 starts 0 netl 0 ended 1 nl 0 held 1}
check "WA2194-R11 (the last pass) the part of row L14 (a refused Netlist > Recreate), given\
 again in a fresh xschem: no netlist is written where the session wrote none" \
  [t_fr recrefused {answer raised stopped starts netl}] {answer 1 raised 0 stopped 0 starts 0 netl 0}
check "WA2194-R12 (the last pass) the parts of row L15 (the campaign's maker, Export for\
 Optimizer), given again in a fresh xschem with ANOTHER sheet's tab in front: no netlist\
 is written, the netlist file of THIS xschem's session is as it was, and no folder of an\
 export is left in the temp folder (the fresh xschem: raised, the sheet in front,\
 netlists written; this session's file unchanged; export folders left)" \
  [list [t_fr makers {raised infront netl}] [expr {[t_rd $NLF] eq $NL0 && $NL0 ne {}}] $AXNEW] \
  [list {raised 0 infront other.sch netl 0} 1 {}]
}

if {$HAVEX} { catch {set ::tabbed_interface $tabs0} }
} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file delete $SLOWRUN}
if {[llength $::BG]} { puts "FAIL: background errors: $::BG : FAIL" ; incr fail }
if {$fail} {
  puts "OVERALL: $fail FAILED ($npass checks passed)"
  puts "RESULT: FAILED ($fail)"
  exit 1
}
puts "OVERALL: ok ($npass checks)"
puts "RESULT: ALL PASS ($npass checks)"
exit 0
