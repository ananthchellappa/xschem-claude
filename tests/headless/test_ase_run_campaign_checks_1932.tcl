## test_ase_run_campaign_checks_1932.tcl -- issue 1932: `Run Campaign` gets the checks of
## a ticked campaign whatever the box says (part A), and a Campaign Results window left
## open follows the run (part B).
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_run_campaign_checks_1932
##
## WHAT THE USER MET (Simulation > Campaign…).
##  A. With an axis in the table and the box `Run this bench as a campaign` clear, the
##     note under the table was empty and `Run Campaign` was live. Pressed, it ran the
##     campaign with none of the refusals the same campaign gets when the box is ticked:
##     no run directory (the shards went into the directory every cell shares) and an
##     axis the simulator does not know as a parameter.
##  B. `Results…` opens the window `Campaign Results`. Left open over a second run it
##     went on showing the rows of the run before; only closed and opened again did it
##     show the new run.
##
## THE USER'S CHOICES (6 December 2026).
##  A. "Run Campaign always gets the checks of a ticked campaign. The note and the
##     refusals follow the axes, not the box".
##  B. "The open window follows the run. When a campaign run ends, a Campaign Results
##     window that is open shows that run's rows."
##
## Rows N need no window (both arms): the scripted road. Rows F click the Campaign form
## and rows R read the Campaign Results window; they need a display. R9 (a campaign
## stopped over an earlier run) stands before R7 in the file: it needs the bench R6 left. The simulator is a
## stand-in script (the one test_ase_campaign_gui_1464 uses), so nothing here needs a
## simulator on PATH and every row is the same on a busy machine.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch camprun1932]
catch {test_sim_registry_isolate}

## a product proc's answer, or what it raised
proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}

if {[catch {

## ── THE STAND-IN SIMULATOR ─────────────────────────────────────────────────────
## It writes the canned results file where the deck's own `write` line says, counts
## the decks it was handed, and ends with the exit code the file `exitcode` names
## (0 with no such file), so a row can make the points of one run fail.
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set TALLY [file join $scratch tally.txt]
set EXITF [file join $scratch exitcode]
## a point of a campaign takes the seconds the file `slow` names (rows that press
## while a run is under way)
set SLOWF [file join $scratch slow]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo CAMP1932-STUB-RAN
case "$deck" in *shard-*) if [ -f @SLOWF@ ]; then sleep `cat @SLOWF@`; fi ;; esac
if [ -f @EXITF@ ]; then exit `cat @EXITF@`; fi
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @EXITF@ $EXITF @SLOWF@ $SLOWF] $STUB] 0755
catch {ase::sim_register camp1932 [file join $BIN campsim]}
catch {ase::sim_select camp1932}
proc t_tally {} {
  global TALLY
  if {![file isfile $TALLY]} { return 0 }
  set f [::open $TALLY r] ; set t [read $f] ; ::close $f
  set n 0
  foreach l [split [string trim $t] "\n"] {
    if {[string match {*shard-*} $l]} { incr n }
  }
  return $n
}

## ── THE BENCH ──────────────────────────────────────────────────────────────────
set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 400 -300 500 -300 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {devices/gnd} 510 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 450 -330 0 0 {name=lA lab=A}
}
file mkdir [file join $scratch glib bench schematic]
t_wr [file join $scratch glib bench schematic bench.sch] $GSCH
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
## The directory "every other cell shares" is one of this suite's own: a bench with no
## run directory resolves to `netlist_dir`, and the code before the repair built a
## campaign there.
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch grun]
file mkdir $GRUN
proc t_bench {rundir sweep} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name camp1932}
  dict set st sweep $sweep
  ase::session_update $gkey $st
  return $st
}
proc t_sweep {} { global gkey ; return [ase::state_get [ase::session_state $gkey] sweep] }
set AX_TEMP {kind var name temp values {1 2}}
set AX_RES  {kind var name myres values {1k 2k}}
set NL "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"
## what the refusals of a state are, as their ids and as their sentences
proc t_ids {refs} { set o {} ; foreach r $refs { lappend o [lindex $r 0] } ; return $o }
proc t_says {refs} { set o {} ; foreach r $refs { lappend o [lindex $r 2] } ; return $o }

## ── N: THE SCRIPTED ROAD, WITH NO WINDOW ───────────────────────────────────────
## N1: the reader behind it all.
set n1a [ase::state_get [t_ans ase::campaign_ticked [dict create sweep [dict create enabled 0 axes [list $AX_RES]]]] sweep]
set n1b [t_ans ase::campaign_ticked [dict create sweep {enabled 1 axes {}} x 1]]
set n1c [t_ans ase::campaign_ticked {x 1}]
set n1d [ase::state_get [t_ans ase::campaign_ticked [dict create sweep [dict create enabled 0 axes [list $AX_RES] seed 7]]] sweep]
check "N1 the campaign as Run Campaign runs it: one with an axis and the switch off is\
 judged switched on, with its axes and its seed as they are; one with no axis, and a\
 bench with no campaign, are handed back untouched" \
  [list $n1a $n1b $n1c $n1d] \
  [list [dict create enabled 1 axes [list $AX_RES]] [dict create sweep {enabled 1 axes {}} x 1] \
        {x 1} [dict create enabled 1 axes [list $AX_RES] seed 7]]

## N2: the card's bench. No run directory, an axis `temp` as a design variable, the
## box clear. A script that calls the runner gets the two refusals a ticked campaign
## gets, with their sentences, and nothing is built in the shared directory.
set st_off [t_bench {} [dict create enabled 0 axes [list $AX_TEMP]]]
set st_on $st_off
dict set st_on sweep [dict create enabled 1 axes [list $AX_TEMP]]
set ref_on [t_ans ase::campaign_refusals ngspice $st_on]
catch {file delete $TALLY}
set n2 [t_ans ase::campaign_run ngspice $st_off $NL]
set n2st {} ; catch {set n2st [dict get $n2 status]}
set n2ref {} ; catch {set n2ref [dict get $n2 refusals]}
check "N2 a script that runs a campaign whose box is clear, on a bench with no run\
 directory and an axis `temp` swept as a design variable: refused, with the two\
 refusals of the same campaign ticked and their sentences, no point run and nothing\
 built in the directory every cell shares" \
  [list $n2st [t_ids $n2ref] [expr {$n2ref eq $ref_on}] [llength $ref_on] \
        [lindex [t_says $n2ref] 0] \
        [string match {'temp' is not a parameter in this simulator*} [lindex [t_says $n2ref] 1]] \
        [t_tally] [glob -nocomplain -tails -directory $SHARED *]] \
  [list refused {sharedrundir temp_not_param} 1 2 \
        {this bench names no run directory, so a campaign would build its shards in the directory every other cell shares} \
        1 0 {}]

## N3: Re-run Point's road gets the same.
set n3 [t_ans ase::campaign_rerun ngspice $st_off $NL 0]
set n3st {} ; catch {set n3st [dict get $n3 status]}
set n3ref {} ; catch {set n3ref [dict get $n3 refusals]}
check "N3 a script that re-runs one point of that campaign is refused the same way" \
  [list $n3st [expr {$n3ref eq $ref_on}] [glob -nocomplain -tails -directory $SHARED *]] \
  {refused 1 {}}

## N4: a campaign the bench can run, box clear: it runs, and the run says the notes of
## the same campaign ticked (they were not said at all).
file delete -force $GRUN ; file mkdir $GRUN
set st_off [t_bench $GRUN [dict create enabled 0 axes [list $AX_RES]]]
set st_on $st_off
dict set st_on sweep [dict create enabled 1 axes [list $AX_RES]]
set notes_on [t_ans ase::campaign_notes ngspice $st_on $NL]
catch {file delete $TALLY}
set n4 [t_ans ase::campaign_run ngspice $st_off $NL]
set n4v {} ; catch {set n4v [list [dict get $n4 status] [dict get $n4 ran] [dict get $n4 of]]}
set n4n {} ; catch {set n4n [dict get $n4 notes]}
check "N4 a campaign with a run directory and an axis the simulator takes, box clear,\
 run by a script: both points run, and the run says the notes of the same campaign\
 ticked, first of them how many points over which axis" \
  [list $n4v [expr {$n4n eq $notes_on}] [expr {[llength $notes_on] > 0}] \
        [string match {campaign: 2 points over 1 axis (myres)*} [lindex $n4n 0]] [t_tally] \
        [lsort [glob -nocomplain -tails -directory [file join $GRUN campaign] -type d *]]] \
  {{done 2 2} 1 1 1 2 {shard-0001 shard-0002}}

## N5: nothing changes for a ticked campaign, nor for a bench with none.
catch {file delete $TALLY}
set n5 [t_ans ase::campaign_run ngspice $st_on $NL]
set n5v {} ; catch {set n5v [list [dict get $n5 status] [dict get $n5 ran] [expr {[dict get $n5 notes] eq $notes_on}]]}
set st_none [t_bench $GRUN {}]
set n5b [t_ans ase::campaign_refusals ngspice $st_none]
set n5c [t_ans ase::campaign_notes ngspice $st_none $NL]
check "N5 a ticked campaign runs and says what it did before; a bench with no campaign\
 has no refusal and no note" [list $n5v $n5b $n5c] {{done 2 1} {} {}}

## ── THE FORM AND THE RESULTS WINDOW ────────────────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: F1 F2 F3 F4 F5 F6 R1 R2 R3 R4 R5 R6 R10 R11 R12 R13 R14 R9 R7 R8 the Campaign form and the Campaign Results window on a display (no DISPLAY)"
} else {
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  set rw $gtop.campres
  proc t_open {} {
    global gkey gw
    catch {ase::ui::camp_cancel $gkey}
    ase::ui::campaign_dialog $gkey
    t_until [list winfo ismapped $gw] 8000
    update
  }
  proc t_note {} { global gw ; return [split [$gw.note cget -text] "\n"] }
  proc t_run_state {} { global gw ; return [$gw.btns2.run cget -state] }
  proc t_box {} { global gkey ; return $::ase::ui::dlg($gkey,camp,enabled) }
  ## the box set to `on` by a click on it, as a hand does
  proc t_tick {on} {
    global gw
    if {[t_box] != $on} { $gw.on invoke }
    update
  }
  ## is `w` wholly inside its toplevel, as the user sees it
  proc t_inview {w} {
    update idletasks
    if {![winfo exists $w]} { return 0 }
    set top [winfo toplevel $w]
    if {![winfo ismapped $w]} { return 0 }
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    return [expr {$y0 >= 0 && $y0 + [winfo height $w] <= [winfo height $top]}]
  }
  set BOXCLEAR {The box is clear: Run Campaign still runs these axes, after the same checks. The box is read only by the noise section of Choose Analyses and by Export for Optimizer; Netlist and Run runs the bench once either way.}
  ## the sentence beside the box, as the user sees it: its text when it is on screen
  ## inside the dialog and wrapped to the width it has; `{}` when it says nothing
  proc t_boxwhy {} {
    global gw
    update idletasks
    if {![winfo exists $gw.onwhy]} { return NOLABEL }
    set t [$gw.onwhy cget -text]
    if {$t eq {}} { return {} }
    if {![t_inview $gw.onwhy]} { return OUT-OF-VIEW }
    if {[winfo reqwidth $gw.onwhy] > [winfo width $gw]} { return NOT-WRAPPED }
    return $t
  }

  ## F1: the card. No run directory, axis `temp` as a design variable.
  t_bench {} [dict create enabled 1 axes [list $AX_TEMP]]
  t_open
  set f1_on [t_note] ; set f1_on_run [t_run_state] ; set f1_on_why [t_boxwhy]
  t_tick 0
  set f1_off [t_note] ; set f1_off_run [t_run_state] ; set f1_off_why [t_boxwhy]
  check "F1 the card's bench (no run directory, an axis `temp` as a design variable):\
 with the box ticked the note is the two refusals, each with what to do about it after\
 a colon (the run directory in the words of the menu), and Run Campaign is greyed; with the\
 box cleared by a click the note is the same two refusals, Run Campaign is still greyed,\
 and beside the box, in view and wrapped, stands the sentence that says what the box is\
 for (nothing stands there while the box is ticked)" \
    [list $f1_on $f1_on_run \
          $f1_on_why [expr {$f1_off eq $f1_on}] $f1_off_why $f1_off_run] \
    [list [list "this bench names no run directory, so a campaign would build its shards in the directory every other cell shares: set one in Setup > Run Directory\u2026" \
                {'temp' is not a parameter in this simulator, so sweeping it as a design variable would run every point at the same temperature and say nothing: use a Temperature axis instead}] \
          disabled {} 1 $BOXCLEAR disabled]

  ## F2: the proc behind the button, called as a script calls it, with the box clear:
  ## the same refusal with its sentence; the box is stored as the user left it; no
  ## point run and nothing built.
  catch {file delete $TALLY}
  set f2 [t_ans ase::ui::camp_run $gkey]
  update
  set f2v {} ; catch {set f2v [list [dict get $f2 status] [t_ids [dict get $f2 refusals]] [lindex [t_says [dict get $f2 refusals]] 0]]}
  check "F2 Run Campaign pressed by a script on that form with the box clear: refused\
 with the two refusals and their sentences, the session window says Status: Error, no\
 point is run, nothing is built in the shared directory, the box is stored clear\
 as the user left it, and the line over the status bar is the note's first line, cure\
 included" \
    [list $f2v [$gtop.status.stat cget -text] [t_tally] \
          [glob -nocomplain -tails -directory $SHARED *] \
          [ase::state_get [t_sweep] enabled] [ase::campaign_enabled [ase::session_state $gkey]] \
          [expr {[t_ans ase::ui::status_why_text $gkey] eq "ase: [lindex $f1_on 0]"}]] \
    [list [list refused {sharedrundir temp_not_param} \
            {this bench names no run directory, so a campaign would build its shards in the directory every other cell shares}] \
          {Status: Error} 0 {} 0 0 1]

  ## F3: a campaign the bench can run. The note with the box clear is the ticked
  ## campaign's note with the sentence under it, the sentence is in view, and Run
  ## Campaign is live either way.
  file delete -force $GRUN ; file mkdir $GRUN
  t_bench $GRUN [dict create enabled 1 axes [list $AX_RES]]
  t_open
  set f3_on [t_note] ; set f3_on_run [t_run_state]
  t_tick 0
  set f3_off [t_note] ; set f3_off_run [t_run_state] ; set f3_off_why [t_boxwhy]
  set f3_view [list [t_inview $gw.note] [t_inview $gw.btns2.run] [t_inview $gw.btns.proceed] \
                    [expr {[$gw.note cget -wraplength] > 0 && [winfo reqwidth $gw.note] <= [$gw.note cget -wraplength] + 8}]]
  t_tick 1
  set f3_back [list [t_note] [t_boxwhy]]
  check "F3 a campaign the bench can run: with the box ticked the note starts with the\
 count of points and Run Campaign is live; with the box cleared by a click the note is\
 the same lines, the sentence stands beside the box, Run Campaign is live, the note, Run Campaign\
 and OK are inside the dialog and the note wraps; ticked again the sentence is gone" \
    [list [string match {campaign: 2 points over 1 axis (myres)*} [lindex $f3_on 0]] $f3_on_run \
          [expr {$f3_off eq $f3_on}] $f3_off_why $f3_off_run \
          $f3_view [expr {$f3_back eq [list $f3_on {}]}]] \
    [list 1 normal 1 $BOXCLEAR normal {1 1 1 1} 1]

  ## F4: pressed with the box clear it runs the campaign, says a ticked campaign's
  ## notes in the Command window, and stores the box clear; OK stores it clear too and
  ## the form opened again shows it clear with the sentence.
  t_tick 0
  set ::t_echo {}
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
  catch {file delete $TALLY}
  set f4 [t_ans ase::ui::camp_run $gkey]
  update
  rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
  set f4v {} ; catch {set f4v [list [dict get $f4 status] [dict get $f4 ran] [dict get $f4 of]]}
  set f4said 0
  foreach l $::t_echo { if {[string match {ase: campaign: 2 points over 1 axis (myres)*} $l]} { set f4said 1 } }
  set f4stored [ase::state_get [t_sweep] enabled]
  $gw.btns.proceed invoke
  update
  set f4ok [t_sweep]
  t_open
  check "F4 Run Campaign pressed with the box clear on that bench: both points run, the\
 Command window is told the count of points as for a ticked campaign, and the box is\
 stored clear; OK stores the campaign off with its axis, and the form opened again\
 shows the box clear with the sentence beside it" \
    [list $f4v [t_tally] $f4said $f4stored $f4ok [t_box] [t_boxwhy]] \
    [list {done 2 2} 2 1 0 [dict create enabled 0 axes [list $AX_RES]] 0 $BOXCLEAR]

  ## F5: what the sentence says of Netlist and Run is what Netlist and Run does: with
  ## the box TICKED it runs the bench once and builds no campaign.
  file delete -force $GRUN ; file mkdir $GRUN
  t_bench $GRUN [dict create enabled 1 axes [list $AX_RES]]
  catch {ase::ui::camp_cancel $gkey}
  catch {file delete $TALLY}
  ase::ui::do_run $gkey
  set f5done [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [file isfile $::TALLY]}} 60000]
  t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 20000
  check "F5 Netlist and Run on a bench whose campaign is ticked: the bench is run once\
 (one deck handed to the simulator, none of a point) and no campaign directory is made" \
    [list $f5done [t_tally] [file exists [file join $GRUN campaign]] \
          [expr {[file isfile $TALLY] ? [llength [split [string trim [read [set _f [::open $TALLY r]]][::close $_f]] "\n"]] : 0}]] \
    {1 0 0 1}

  ## F6: EVERY REFUSAL THE NOTE SHOWS NAMES ITS CURE (the close pass). The eight
  ## benches the second reader drove; for each, the note with the box clear, read
  ## line by line against the refusals core answers: every line is the refusal's
  ## sentence, a colon and what to do. One of the eight is no refusal (a Seed at
  ## the top of the range: the points count on from the bottom, and the note says
  ## so). Then all of the refusals of the longest note at once, on this screen:
  ## the note wrapped, `OK` and `Run Campaign` on the screen.
  proc t_case {rundir axes seed} {
    global gkey gw
    t_bench $rundir [dict create enabled 0 axes $axes]
    t_open
    $gw.sd.e delete 0 end
    $gw.sd.e insert 0 $seed
    ase::ui::camp_sync $gkey
    update
    set note [t_note]
    set refs [ase::ui::camp_refusals $gkey]
    set miss {}
    foreach r $refs {
      if {[string trim [lindex $r 3]] eq {}
          || [lsearch -exact $note "[lindex $r 2]: [lindex $r 3]"] < 0} { lappend miss [lindex $r 0] }
      puts "MEASURE F6 [lindex $r 0]: before {[lindex $r 2]} | now {[lindex $r 2]: [lindex $r 3]}"
    }
    return [list [llength $refs] $miss [t_run_state]]
  }
  set many {} ; for {set i 1} {$i <= 200} {incr i} { lappend many $i }
  set f6 {}
  lappend f6 [t_case {} [list {kind temp values {27 85}}] {}]
  lappend f6 [t_case $GRUN [list $AX_RES] abc]
  lappend f6 [t_case $GRUN [list $AX_RES] 0x10]
  lappend f6 [t_case $GRUN [list $AX_RES] 2147483647]
  lappend f6 [t_case $GRUN [list $AX_TEMP] {}]
  lappend f6 [t_case $GRUN [list $AX_RES $AX_RES] {}]
  lappend f6 [t_case $GRUN [list [list kind var name a values $many] [list kind var name b values [lrange $many 0 99]]] {}]
  lappend f6 [t_case $GRUN [list {kind var name myres values {}}] {}]
  set f6first [lindex [t_note] 0]
  t_case {} [list $AX_TEMP $AX_TEMP {kind var name myres values {}}] 0x10
  update idletasks
  set f6long [list [expr {[llength [t_note]] >= 5}] \
                [expr {[winfo reqwidth $gw.note] <= [$gw.note cget -wraplength] + 8}] \
                [expr {[winfo rooty $gw.btns.proceed] + [winfo height $gw.btns.proceed] <= [winfo screenheight .]}] \
                [expr {[winfo rooty $gw.btns2.run] + [winfo height $gw.btns2.run] <= [winfo screenheight .]}] \
                [t_inview $gw.note] [t_inview $gw.btns.proceed]]
  puts "MEASURE F6 the form with the longest note ([llength [t_note]] lines), box clear: [wm geometry $gw] on a screen [winfo screenwidth .]x[winfo screenheight .]"
  check "F6 the note of the Campaign form for each of eight benches, the box clear: no\
 run directory; a seed `abc`; a seed `0x10`; a Seed at the top of the range (no\
 refusal); `temp` as a design variable; two axes of one name; 20000 points; an axis\
 with no values. Each refusal stands in the note as its sentence, a colon and what to\
 do, and Run Campaign is greyed; then five refusals at once: the note is wrapped and\
 OK and Run Campaign are on the screen" \
    [list $f6 $f6long] \
    [list {{1 {} disabled} {1 {} disabled} {1 {} disabled} {0 {} normal} {1 {} disabled} {1 {} disabled} {1 {} disabled} {1 {} disabled}} \
          {1 1 1 1 1 1}]
  catch {$gw.sd.e delete 0 end}

  ## ── R: THE CAMPAIGN RESULTS WINDOW ──────────────────────────────────────────
  proc t_rows {} {
    global rw
    set o {}
    if {![winfo exists $rw.tv]} { return NOTABLE }
    foreach id [$rw.tv children {}] { lappend o [$rw.tv item $id -values] }
    return $o
  }
  proc t_col {name} {
    global rw
    if {![winfo exists $rw.tv]} { return NOTABLE }
    set i [lsearch -exact [$rw.tv cget -columns] $name]
    if {$i < 0} { return NOCOLUMN }
    set o {}
    foreach r [t_rows] { lappend o [lindex $r $i] }
    return $o
  }
  proc t_line {} { global rw ; if {![winfo exists $rw.run]} { return NOLINE } ; return [$rw.run cget -text] }
  proc t_camp {axes} {
    global gkey
    set ::ase::ui::dlg($gkey,camp,axes) $axes
    ase::ui::camp_sync $gkey
    update
  }
  ## the repaint of a point is held to once a second in the product; the rows read
  ## it at every point
  proc ::ase::ui::campres_follow_ms {} { return 0 }

  ## R1: a first run, then Results….
  file delete -force $GRUN ; file mkdir $GRUN
  catch {file delete $EXITF}
  t_bench $GRUN [dict create enabled 1 axes [list $AX_RES]]
  t_open
  set r1 [t_ans ase::ui::camp_run $gkey]
  update
  $gw.btns2.res invoke
  t_until [list winfo ismapped $rw] 8000
  update
  check "R1 after a campaign of two points, Results…: the window shows the two points\
 with their values of myres and their exit codes, and the line above the table says\
 which run this is and how its points ended" \
    [list [$rw.tv cget -columns] [t_col myres] [t_col exit] \
          [string match {The run written 20??-??-?? ??:??:??: 2 of 2 points ran, 0 failed.} [t_line]] \
          [t_inview $rw.run] [t_inview $rw.btns.close]] \
    {{shard myres exit raw} {1k 2k} {0 0} 1 1 1}

  ## R2: THE CARD. The window stays open; the user selects the second point, types a
  ## Spec limit and picks Y; the campaign is changed to three other values and run
  ## again, its points failing this time. The window shows that run.
  $rw.tv selection set 1
  $rw.hist.s.sp.min insert 0 0.5
  set ::ase::ui::dlg($gkey,campres,y) myres
  set ::ase::ui::dlg($gkey,campres,x) exit
  set ::ase::ui::dlg($gkey,campres,col) exit
  ase::ui::campres_refresh $gkey
  update
  set r2_before [list [t_col myres] [$rw.tv selection]]
  t_wr $EXITF 3
  t_camp [list {kind var name myres values {3k 4k 5k}}]
  ## what the window shows while the run is under way, read after each point and
  ## when the run starts (before its first point)
  set ::t_mid {}
  rename ::ase::ui::camp_step ::ase::ui::t_camp_step_real
  proc ::ase::ui::camp_step {key st i n r} {
    set v [::ase::ui::t_camp_step_real $key $st $i $n $r]
    catch {update}
    lappend ::t_mid [list [t_line] [t_col myres] [t_col exit] [t_col raw]]
    return $v
  }
  set ::t_start {}
  rename ::ase::campaign_run ::ase::t_campaign_run_real
  proc ::ase::campaign_run {args} {
    catch {update}
    set ::t_start [list [t_line] [t_col myres] [t_col exit] [t_col raw]]
    return [uplevel 1 [linsert $args 0 ::ase::t_campaign_run_real]]
  }
  set r2 [t_ans ase::ui::camp_run $gkey]
  update
  rename ::ase::campaign_run {} ; rename ::ase::t_campaign_run_real ::ase::campaign_run
  rename ::ase::ui::camp_step {} ; rename ::ase::ui::t_camp_step_real ::ase::ui::camp_step
  catch {file delete $EXITF}
  set r2v {} ; catch {set r2v [list [dict get $r2 status] [dict get $r2 ran]]}
  check "R2 the window left open over a second run (three other values of myres, its\
 points ending with exit code 3): without being closed it shows the three points of\
 that run with their exit codes, and the line says three ran and three failed; the\
 selected point, the Spec limit typed and the picks of Column, X and Y are as the\
 user left them" \
    [list $r2_before $r2v [winfo exists $rw] [t_col myres] [t_col exit] \
          [string match {The run written *: 3 of 3 points ran, 3 failed.} [t_line]] \
          [$rw.tv selection] [$rw.hist.s.sp.min get] \
          [list $::ase::ui::dlg($gkey,campres,col) $::ase::ui::dlg($gkey,campres,x) $::ase::ui::dlg($gkey,campres,y)]] \
    {{{1k 2k} 1} {done 3} 1 {3k 4k 5k} {3 3 3} 1 1 0.5 {exit exit myres}}

  ## R3: and while that run was under way the window never showed a mix. When the
  ## run starts its rows are the three points with nothing run; after each point the
  ## points done carry their exit code and the others `-`, also in the column of the
  ## results file, although the directories of the first two still hold the files of
  ## the run before; the line says how far the run is.
  set m1 [lindex $::t_mid 0] ; set m2 [lindex $::t_mid 1]
  check "R3 the same window while that run was under way: when it starts, the three\
 points with - in every other column and `0 of 3 points done`; after the first point,\
 that point's exit code and results file and - for the two that have not run (whose\
 directories still hold the run before); after the second, two; the line counts them" \
    [list $::t_start \
          [lindex $m1 0] [lindex $m1 1] [lindex $m1 2] [lrange [lindex $m1 3] 1 end] \
          [string match {shard-0001/*} [lindex [lindex $m1 3] 0]] \
          [lindex $m2 0] [lindex $m2 2] [lindex [lindex $m2 3] 2] [llength $::t_mid]] \
    [list [list {Running: 0 of 3 points done. A point not run yet shows -.} \
             {3k 4k 5k} {- - -} {- - -}] \
          {Running: 1 of 3 points done. A point not run yet shows -.} \
          {3k 4k 5k} {3 - -} {- -} 1 \
          {Running: 2 of 3 points done. A point not run yet shows -.} \
          {3 3 -} - 3]

  ## R4: a run with other columns. The axis gets another name and the bench a
  ## measurement: the table, its headings and the three drop-downs take the columns
  ## of that run; a pick that names a column that is gone takes the default, one that
  ## still names a column stays.
  set st [ase::session_state $gkey]
  dict set st measurements [list [dict create name vavg kind avg enabled 1 analysis op target v(a)]]
  ase::session_update $gkey $st
  set r4meas {}
  foreach r [ase::meas_rows [ase::session_state $gkey]] { if {[ase::meas_enabled $r]} { lappend r4meas [ase::meas_name $r] } }
  t_camp [list {kind var name rload values {7 8}}]
  set r4 [t_ans ase::ui::camp_run $gkey]
  update
  set r4cols [concat {shard rload exit raw} $r4meas]
  check "R4 the window left open over a run whose axis has another name (rload) and\
 whose bench has a measurement more: the table has that run's columns and its two\
 points, the three drop-downs offer those columns, Y (which named the column that is\
 gone) takes the window's default and Column and X (exit, still a column) stay" \
    [list [$rw.tv cget -columns] [t_col rload] [$rw.hist.col cget -values] [$rw.sc.x cget -values] \
          [$rw.sc.y cget -values] [t_ans $rw.tv heading rload -text] \
          [list $::ase::ui::dlg($gkey,campres,col) $::ase::ui::dlg($gkey,campres,x)] \
          [expr {[lsearch -exact $r4cols $::ase::ui::dlg($gkey,campres,y)] >= 0}] \
          [string match {The run written *: 2 of 2 points ran, 0 failed.} [t_line]]] \
    [list $r4cols {7 8} $r4cols $r4cols $r4cols rload {exit exit} 1 1]
  set st [ase::session_state $gkey]
  dict set st measurements {}
  ase::session_update $gkey $st

  ## R5: Re-run Point keeps the selection too (it repaints through the same proc).
  $rw.tv selection set 1
  update
  set r5 [t_ans ase::ui::campres_rerun $gkey]
  update
  check "R5 Re-run Point on the second point: the point is still the selected one\
 afterwards, so it can be re-run again" [list [$rw.tv selection] [t_col rload]] {1 {7 8}}

  ## R6: the window closed while the campaign runs: the run goes to its end and
  ## nothing is raised.
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  rename ::ase::ui::camp_step ::ase::ui::t_camp_step_real
  proc ::ase::ui::camp_step {key st i n r} {
    if {$i == 0} { catch {destroy $::rw} }
    return [::ase::ui::t_camp_step_real $key $st $i $n $r]
  }
  set r6 [t_ans ase::ui::camp_run $gkey]
  update
  rename ::ase::ui::camp_step {} ; rename ::ase::ui::t_camp_step_real ::ase::ui::camp_step
  set r6v {} ; catch {set r6v [list [dict get $r6 status] [dict get $r6 ran]]}
  check "R6 the Campaign Results window closed after the first point of a run: the run\
 goes to its end, nothing is raised and the window stays closed" \
    [list $r6v $::t_bg [winfo exists $rw] [$gw.btns2.prog cget -text]] \
    [list {done 2} {} 0 "2 of 2 done — 2 ran, 0 failed"]

  ## R10: PRESSES WHILE A RUN IS UNDER WAY (the close pass). A campaign of three
  ## points, each taking a second in the stand-in; the window open. When the form
  ## says `point 2 of 3` is running (polled, no fixed wait), with the first point
  ## in the table: `Re-run Point` is greyed and does nothing when pressed; its proc
  ## called by a script is refused with the sentence; `Export…` writes the rows
  ## the window shows; a pick of Column, X and Y and a key in a Spec field repaint
  ## and start nothing. The campaign goes to its end with every point good, and
  ## `Re-run Point` is live again and re-runs the point.
  ase::ui::campaign_results $gkey
  t_until [list winfo ismapped $rw] 8000
  t_wr $SLOWF 1
  t_camp [list {kind var name rload values {4 5 6}}]
  set ::t_pressed {} ; set ::t_press0 [clock milliseconds] ; set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  set ::t_echo {}
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
  proc ::t_press {} {
    global gw rw gkey scratch
    if {$::t_pressed ne {}} { return }
    if {[winfo exists $gw] && [string match {point 2 of 3*running*} [$gw.btns2.prog cget -text]]
        && [winfo exists $rw.tv] && [lindex [t_col exit] 0] eq {0} && [t_tally] >= 2} {
      set o {}
      lappend o [$rw.btns.rerun cget -state]
      catch {$rw.tv selection set 0}
      set n0 [t_tally]
      catch {$rw.btns.rerun invoke}
      set r [t_ans ase::ui::campres_rerun $gkey]
      lappend o [expr {[catch {dict get $r status} st] ? "NODICT:$r" : $st}] [expr {[t_tally] - $n0}]
      set exp [file join $scratch during.tsv]
      lappend o [t_ans ase::ui::campres_export_to $gkey $exp]
      set txt {} ; catch {set f [::open $exp r] ; set txt [read $f] ; ::close $f}
      set el {} ; foreach l [lrange [split [string trim $txt] "\n"] 1 end] { lappend el [lrange [split $l "\t"] 1 3] }
      lappend o $el
      foreach {v cb} [list col $rw.hist.col x $rw.sc.x y $rw.sc.y] {
        set ::ase::ui::dlg($gkey,campres,$v) exit
        catch {event generate $cb <<ComboboxSelected>>}
      }
      catch {$rw.hist.s.sp.max insert 0 9 ; event generate $rw.hist.s.sp.max <KeyRelease> -keysym 9}
      lappend o [t_col rload] [t_line]
      set ::t_pressed $o
      return
    }
    if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press }
  }
  after 30 ::t_press
  catch {file delete $TALLY}
  set r10 [t_ans ase::ui::camp_run $gkey]
  update
  rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
  catch {file delete $SLOWF}
  set r10v {} ; catch {set r10v [list [dict get $r10 status] [dict get $r10 ran] [dict get $r10 of]]}
  set r10said 0
  foreach l $::t_echo {
    if {$l eq "ase: a campaign of this session is running, so no point can be re-run now: wait for it to end, or press Stop in Simulation > Campaign\u2026, then press Re-run Point again"} { set r10said 1 }
  }
  set r10after [list [t_col exit] [t_tally] [$gtop.status.stat cget -text] [$rw.btns.rerun cget -state]]
  catch {$rw.tv selection set 1}
  set r10re [t_ans ase::ui::campres_rerun $gkey]
  update
  set r10rest {} ; catch {set r10rest [dict get $r10re status]}
  check "R10 the window while the second of three points runs: Re-run Point is greyed, a\
 press on it and a call of its proc by a script start nothing, the script is told that\
 a campaign is running and to wait or press Stop; Export… writes the three rows the\
 window shows (the first with its exit code, the others -); a pick of Column, X and Y\
 and a key in a Spec field leave the run's rows and its line in the window. The campaign\
 ends with three good points, Status: Ready, Re-run Point live again, and it then\
 re-runs the second point" \
    [list $::t_pressed $r10said $r10v $r10after $::t_bg $r10rest [t_tally]] \
    [list [list disabled busy 0 3 {{4 0 shard-0001/bench_ase.raw} {5 - -} {6 - -}} {4 5 6} \
                {Running: 1 of 3 points done. A point not run yet shows -.}] \
          1 {done 3 3} {{0 0 0} 3 {Status: Ready} normal} {} done 4]
  catch {$rw.hist.s.sp.max delete 0 end}

  ## R11: A COLUMN IS AS WIDE AS THE WIDEST VALUE IT SHOWS (the close pass). Read off
  ## the table: for every cell, the width of its text in the font the table draws in
  ## against the width of the cell's box. Then with that font four points larger.
  proc t_cut {} {
    global rw
    update idletasks
    set f [ttk::style lookup Ase.Treeview -font]
    if {$f eq {}} { set f TkDefaultFont }
    set cut {}
    foreach id [$rw.tv children {}] {
      set i 0
      foreach c [$rw.tv cget -columns] {
        set txt [lindex [$rw.tv item $id -values] $i]
        set box [$rw.tv bbox $id $c]
        if {[llength $box] == 4 && [font measure $f $txt] + 8 > [lindex $box 2]} { lappend cut "$c:$txt" }
        incr i
      }
    }
    return [lsort -unique $cut]
  }
  set r11a [t_cut]
  set r11f [ttk::style lookup Ase.Treeview -font]
  set r11sz {} ; set r11b NOFONT
  if {$r11f ne {} && ![catch {font configure $r11f -size} r11sz]} {
    font configure $r11f -size [expr {$r11sz < 0 ? $r11sz - 5 : $r11sz + 4}]
    ase::ui::campres_refresh $gkey
    update
    set r11b [t_cut]
    font configure $r11f -size $r11sz
    ase::ui::campres_refresh $gkey
    update
  }
  check "R11 every value of the results table fits the box of its cell (the results\
 file's name is the longest), at the font the table has and with that font four points\
 larger" [list $r11a $r11b [expr {[llength [$rw.tv children {}]] > 1}]] {{} {} 1}

  ## R12 to R14: THE WINDOW AND THE ROOM OF THE SCREEN (the third pass). The room is
  ## the product's two procs, ase::ui::fit_room and ase::ui::fit_room_w, and this
  ## suite answers for them, so the rows are the same on any screen: a room of
  ## 1366x768 and one of 1280x720, then a large one.
  proc t_room {wh} {
    foreach p {fit_room fit_room_w} {
      if {[llength [info commands ::ase::ui::${p}_product]]} {
        catch {rename ::ase::ui::$p {}} ; rename ::ase::ui::${p}_product ::ase::ui::$p
      }
    }
    if {$wh eq {}} { return }
    lassign $wh W H
    foreach p {fit_room fit_room_w} {
      if {[llength [info commands ::ase::ui::$p]]} { rename ::ase::ui::$p ::ase::ui::${p}_product }
    }
    proc ::ase::ui::fit_room {top} [list return [list 0 [expr {$H - 48}]]]
    proc ::ase::ui::fit_room_w {top} [list return [list 0 [expr {$W - 16}]]]
  }
  ## the buttons and the line above the table that are not wholly inside the
  ## window and inside the room
  proc t_out {} {
    global rw
    lassign [ase::ui::fit_room $rw] y0 y1
    lassign [ase::ui::fit_room_w $rw] x0 x1
    set tx [winfo rootx $rw] ; set ty [winfo rooty $rw]
    set bad {}
    foreach b [list $rw.btns.export $rw.btns.rerun $rw.btns.close $rw.run] {
      if {![winfo exists $b] || ![winfo viewable $b]} { lappend bad "[winfo name $b]:hidden" ; continue }
      set bx [winfo rootx $b] ; set by [winfo rooty $b]
      set bw [winfo width $b] ; set bh [winfo height $b]
      if {$bx < $tx || $by < $ty || $bx + $bw > $tx + [winfo width $rw] || $by + $bh > $ty + [winfo height $rw]} {
        lappend bad "[winfo name $b]:outside the window"
      } elseif {$bx < $x0 || $by < $y0 || $bx + $bw > $x1 || $by + $bh > $y1} {
        lappend bad "[winfo name $b]:outside the room"
      }
    }
    return $bad
  }
  ## the window against the room, read when it has settled
  proc t_roomed {} {
    global rw
    update
    t_until {expr {[t_out] eq {}}} 6000
    update
    lassign [ase::ui::fit_room $rw] y0 y1
    lassign [ase::ui::fit_room_w $rw] x0 x1
    set hsb [expr {[winfo exists $rw.hsb] && [winfo ismapped $rw.hsb]}]
    set cols [$rw.tv cget -columns]
    set id [lindex [$rw.tv children {}] 0]
    catch {$rw.tv xview moveto 1} ; update
    set bl [$rw.tv bbox $id [lindex $cols end]]
    set last [expr {[llength $bl] == 4 && [lindex $bl 0] + [lindex $bl 2] <= [winfo width $rw.tv] + 1}]
    catch {$rw.tv xview moveto 0} ; update
    set bf [$rw.tv bbox $id [lindex $cols 0]]
    set first [expr {[llength $bf] == 4 && [lindex $bf 0] >= 0 && [lindex $bf 0] < 4}]
    return [list [t_out] [expr {[winfo width $rw] <= $x1 - $x0}] [expr {[winfo height $rw] <= $y1 - $y0}] \
              $hsb $last $first [llength $cols]]
  }
  proc t_meas {n} {
    global gkey
    set ms {}
    for {set i 1} {$i <= $n} {incr i} {
      lappend ms [dict create name vout_average_over_the_whole_transient_$i kind avg enabled 1 analysis op target v(a)]
    }
    set st [ase::session_state $gkey]
    dict set st measurements $ms
    ase::session_update $gkey $st
  }
  ## R12: six long-named measurements, the window opened anew, a room of 1366x768
  t_room {1366 768}
  catch {destroy $rw}
  t_meas 6
  t_camp [list {kind var name rload values {7 8}}]
  set r12run [t_ans ase::ui::camp_run $gkey]
  update
  ase::ui::campaign_results $gkey
  t_until [list winfo ismapped $rw] 8000
  set r12 [t_roomed]
  puts "MEASURE R12 six long-named measurements, opened anew, room 1366x768: window [winfo width $rw]x[winfo height $rw], the table's columns ask [winfo reqwidth $rw.tv]"
  check "R12 six long-named measurements, the results window opened anew in a room of\
 1366x768: Export…, Re-run Point, Close and the line above the table are wholly inside\
 the window and the room, the window is no wider and no taller than the room, a\
 scrollbar stands under the table, the last column comes into view scrolled to the\
 right and the first is back scrolled to the left" $r12 {{} 1 1 1 1 1 10}
  ## R13: a room of 1280x720; the window open on a run with no measurement, then
  ## left open over the run that brings the six
  t_room {1280 720}
  catch {destroy $rw}
  t_meas 0
  set r13a [t_ans ase::ui::camp_run $gkey]
  update
  ase::ui::campaign_results $gkey
  t_until [list winfo ismapped $rw] 8000
  update
  set r13before [list [expr {[winfo exists $rw.hsb] && [winfo ismapped $rw.hsb]}] [llength [$rw.tv cget -columns]]]
  t_meas 6
  set r13b [t_ans ase::ui::camp_run $gkey]
  update
  set r13 [t_roomed]
  lassign [ase::ui::fit_room_w $rw] _x0 _x1
  lassign [ase::ui::fit_room $rw] _y0 _y1
  set r13edge [list [expr {[winfo rootx $rw] + [winfo width $rw] <= $_x1}] [expr {[winfo rooty $rw] + [winfo height $rw] <= $_y1}]]
  puts "MEASURE R13 left open over the run that adds six measurements, room 1280x720: window [winfo width $rw]x[winfo height $rw] at [winfo rootx $rw],[winfo rooty $rw]"
  check "R13 the results window open on a run with no measurement (no scrollbar under\
 the table), left open over the run that brings six long-named ones, in a room of\
 1280x720: the buttons and the line are wholly inside the window and the room, the\
 window is no larger than the room and its right and lower edges are inside it, the\
 scrollbar stands under the table, and the last and the first column are reached by it" \
    [list $r13before $r13 $r13edge] {{0 4} {{} 1 1 1 1 1 10} {1 1}}
  ## R14: one measurement in a large room: the window is the size its rows ask for,
  ## with no scrollbar under the table
  t_room {4000 3000}
  catch {destroy $rw}
  t_meas 0
  set st [ase::session_state $gkey]
  dict set st measurements [list [dict create name vbg kind avg enabled 1 analysis op target v(a)]]
  ase::session_update $gkey $st
  set r14a [t_ans ase::ui::camp_run $gkey]
  update
  ase::ui::campaign_results $gkey
  t_until [list winfo ismapped $rw] 8000
  update ; update idletasks
  t_until {expr {[winfo width $::rw] == [winfo reqwidth $::rw]}} 4000
  puts "MEASURE R14 one measurement, a large room: window [winfo width $rw]x[winfo height $rw] (asked [winfo reqwidth $rw]x[winfo reqheight $rw])"
  check "R14 one measurement in a large room: the window is as large as its rows ask\
 for, nothing stands under the table, and the buttons and the line are in view" \
    [list [expr {[winfo width $rw] == [winfo reqwidth $rw]}] [expr {[winfo height $rw] == [winfo reqheight $rw]}] \
          [expr {[winfo exists $rw.hsb] && [winfo ismapped $rw.hsb]}] [t_out]] {1 1 0 {}}
  t_room {}
  catch {destroy $rw}
  t_meas 0

  ## R9: A CAMPAIGN STOPPED OVER AN EARLIER RUN. Three points are run to the end;
  ## then the same campaign is run again and stopped after its first point (the
  ## Stop button's flag, set as the first point ends). The two points that did not
  ## run have `-` as their exit code in the index, and their directories still
  ## hold the first run's results files, which the index on disk gives them. The
  ## window shows `-` for them: a point that did not run shows no results file.
  ase::ui::campaign_results $gkey
  t_until [list winfo ismapped $rw] 8000
  t_camp [list {kind var name rload values {7 8 9}}]
  set r9a [t_ans ase::ui::camp_run $gkey]
  update
  set r9_full [t_col raw]
  rename ::ase::ui::camp_step ::ase::ui::t_camp_step_real
  proc ::ase::ui::camp_step {key st i n r} {
    if {$i == 0} { set ::ase::ui::dlg($key,camp,stop) 1 }
    return [::ase::ui::t_camp_step_real $key $st $i $n $r]
  }
  set r9 [t_ans ase::ui::camp_run $gkey]
  update
  rename ::ase::ui::camp_step {} ; rename ::ase::ui::t_camp_step_real ::ase::ui::camp_step
  set r9v {} ; catch {set r9v [list [dict get $r9 status] [dict get $r9 ran] [dict get $r9 of]]}
  set r9disk {}
  catch {
    foreach row [lrange [ase::campaign_index_read [ase::session_state $gkey]] 1 end] {
      lappend r9disk [string match {shard-*/*} [lindex $row 3]]
    }
  }
  puts "MEASURE R9 the index on disk after the stopped run: a results file named for each point = $r9disk (1 for a point that did not run means the earlier run's file)"
  check "R9 a campaign of three points run to its end, then run again and stopped after\
 its first point: the window shows that point with its exit code and results file, and\
 the two that did not run with - in both, not the results files of the run before; the\
 line says one of three ran" \
    [list [lmap v $r9_full {string match {shard-*/*} $v}] $r9v [t_col exit] \
          [string match {shard-0001/*} [lindex [t_col raw] 0]] [lrange [t_col raw] 1 end] \
          [string match {The run written *: 1 of 3 points ran, 0 failed.} [t_line]]] \
    {{1 1 1} {stopped 1 3} {0 - -} 1 {- -} 1}
  catch {destroy $rw}

  ## R7: the window that said no campaign has run. Opened on a bench whose run
  ## directory holds no campaign, it says so; left open over a run it becomes the
  ## table of that run.
  set GRUN2 [file join $scratch grun2]
  file delete -force $GRUN2 ; file mkdir $GRUN2
  t_bench $GRUN2 [dict create enabled 1 axes [list $AX_RES]]
  t_open
  $gw.btns2.res invoke
  t_until [list winfo ismapped $rw] 8000
  update
  set r7a [list [winfo exists $rw.tv] [expr {[winfo exists $rw.none] ? [$rw.none cget -text] : {NONE}}]]
  set r7 [t_ans ase::ui::camp_run $gkey]
  update
  check "R7 Results… on a bench with no campaign run says so; left open over the first\
 run it shows that run's two points" \
    [list $r7a [winfo exists $rw.tv] [t_col myres] [t_col exit] \
          [string match {The run written *: 2 of 2 points ran, 0 failed.} [t_line]]] \
    [list [list 0 {No campaign has run in this bench's run directory yet.}] 1 {1k 2k} {0 0} 1]

  ## R8: the window of ANOTHER session on the same run directory. A second state of
  ## the same bench, with the same run directory, has its Campaign Results window open
  ## on the run above; the first session runs other values. TURNED BY ISSUE 2088 (the
  ## user's choice of 8 December 2026): until then this row read that the other
  ## session's window was left as it was; since then every session window on the run
  ## directory paints its Campaign Results anew at a campaign's end, because the
  ## table is that directory's one index file
  ## (tests/headless/test_ase_campres_other_window_after_campaign_2088.tcl has the
  ## rows of that rule; this row keeps the two sessions' own runs).
  library_new_view glib bench ngspice_state2 ngspice_state2
  set gkey2 [ase::session_key glib bench ngspice_state2]
  ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
  set st2 [ase::session_state $gkey2]
  dict set st2 rundir $GRUN2
  dict set st2 analyses {{type op enabled 1}}
  dict set st2 sim_entry {name camp1932}
  dict set st2 sweep [dict create enabled 1 axes [list $AX_RES]]
  ase::session_update $gkey2 $st2
  ase::open_state glib bench ngspice_state2
  update
  set gtop2 [ase::ui::window_for $gkey2]
  ase::ui::campaign_results $gkey2
  t_until [list winfo ismapped $gtop2.campres] 8000
  update
  proc t_rows2 {} { global gtop2 ; set o {} ; if {![winfo exists $gtop2.campres.tv]} { return NOTABLE } ; foreach id [$gtop2.campres.tv children {}] { lappend o [lindex [$gtop2.campres.tv item $id -values] 1] } ; return $o }
  proc t_line2 {} { global gtop2 ; if {![winfo exists $gtop2.campres.run]} { return NOLINE } ; return [$gtop2.campres.run cget -text] }
  set r8a [list [t_rows2] [t_line2]]
  t_camp [list {kind var name myres values {9k}}]
  set r8 [t_ans ase::ui::camp_run $gkey]
  update
  set r8same [expr {[list [t_rows2] [t_line2]] eq $r8a}]
  set r8other [t_rows2]
  ## and the other way round: the second session runs its own campaign (three
  ## values); its window shows them, and so does the first session's (issue 2088)
  set r8mine [list [t_col myres] [t_line]]
  ase::ui::campaign_dialog $gkey2
  t_until [list winfo ismapped $gtop2.camp] 8000
  set ::ase::ui::dlg($gkey2,camp,axes) [list {kind var name myres values {20 30 40}}]
  ase::ui::camp_sync $gkey2
  set r8b [t_ans ase::ui::camp_run $gkey2]
  update
  check "R8 a second session of the same bench, on the same run directory, has its own\
 Campaign Results window open; a run of the first session (one point, 9k) shows in the\
 first session's window and, since issue 2088, in the second session's too, whose rows\
 and line are no longer those of before; a run of the second session (three values)\
 then shows in its own window and in the first session's" \
    [list [lindex $r8mine 0] $r8same [lindex $r8a 0] $r8other [t_rows2] [t_col myres]] \
    {9k 0 {1k 2k} 9k {20 30 40} {20 30 40}}
  catch {ase::ui::camp_cancel $gkey2}
  catch {ase::ui::camp_cancel $gkey}
  catch {destroy $rw}
  catch {destroy $gtop2.campres}
}

} err]} {
  check "X0 the suite ran to its end" "RAISED:$err\n[string range $::errorInfo 0 900]" {}
}
t_finish
