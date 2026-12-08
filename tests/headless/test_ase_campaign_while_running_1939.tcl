## test_ase_campaign_while_running_1939.tcl -- issue 1939: three things in ASE-L's
## campaign runner (Simulation > Campaign…).
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_while_running_1939
##
## WHAT THE USER MET.
##  1. While a campaign ran, Simulation > Netlist and Run was not refused: the bench was
##     netlisted under the campaign and its simulator ran beside the points. A second
##     `Run Campaign` (a script's, or a hand's on a Campaign form closed and opened
##     again) ran inside the first. The other way round, `Run Campaign` pressed while
##     an ordinary run was under way started nothing and said so in the Command window
##     alone.
##  2. After a campaign that was stopped, the file `campaign/index.tsv` gave a point
##     that did not run (exit `-`) the results file and the measurements its folder
##     still held from the run before.
##  3. A campaign whose points all failed for one reason said the simulator's first
##     error line once per point.
##
## THE USER'S CHOICES (6 December 2026).
##  1. "Refuse Netlist and Run, Run and a second campaign while one runs", with a
##     sentence like the one `Re-run Point` has, said in the session window as well.
##  2. "The file says `-` for a point that did not run".
##  3. "The line once per campaign, with the count".
##
## Rows L, C, I and E need no window (both arms): the sentences, the scripted road, the
## index file read from disk, what the Command window is told. Rows W press the session
## window's menu and the Campaign form while a campaign of slowed points runs; they need
## a display. The simulator is a stand-in script, so nothing here needs a simulator on
## PATH; every wait is a poll with a bound.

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
set scratch [test_scratch campbusy1939]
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
proc t_rd {path} {
  if {![file isfile $path]} { return NOFILE }
  set f [::open $path r] ; set t [read $f] ; ::close $f
  return $t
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
## It counts the decks it was handed. A point (a deck in a folder `shard-NNNN`) takes
## the seconds the file `slow` names; an ordinary run of the bench lasts for as long
## as the file `slowrun` is there (a minute at most), so a row ends it when it has
## pressed. A
## point for which the folder `errors` holds a file of its name (or the file `all`)
## prints that file as its output and ends with exit code 1; `@DIR@` in it stands for
## the point's own folder. A run that ends well writes the canned results file where
## the deck's `write` line says and, when the file `measv` names a value, a
## measurement `vavg` of that value beside it.
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set TALLY [file join $scratch tally.txt]
set SLOWF [file join $scratch slow]
set SLOWRUN [file join $scratch slowrun]
set MEASV [file join $scratch measv]
set ERRD [file join $scratch errors]
file mkdir $ERRD
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
d=`dirname "$deck"`
sid=`basename "$d"`
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*) pt=1 ;; *) pt=0 ;; esac
if [ $pt = 1 ] && [ -f @SLOWF@ ]; then sleep `cat @SLOWF@`; fi
hold=0
if [ $pt = 0 ]; then case "$deck" in */bench_ase.spice) hold=1 ;; esac; fi
if [ $hold = 1 ] && [ -f @SLOWRUN@ ]; then
  n=0
  while [ -f @SLOWRUN@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done
fi
ef=
if [ $pt = 1 ]; then
  if [ -f @ERRD@/$sid ]; then ef=@ERRD@/$sid; elif [ -f @ERRD@/all ]; then ef=@ERRD@/all; fi
fi
if [ -n "$ef" ]; then
  sed -e "s|@DIR@|$d|g" "$ef"
  exit 1
fi
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
if [ -f @MEASV@ ]; then printf 'ASE-MEAS\nvavg = %s\n' "`cat @MEASV@`" > "$d/bench_ase.meas"; fi
echo CAMP1939-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF @SLOWRUN@ $SLOWRUN \
                    @MEASV@ $MEASV @ERRD@ $ERRD] $STUB] 0755
catch {ase::sim_register camp1939 [file join $BIN campsim]}
catch {ase::sim_select camp1939}
## how many decks the simulator was handed: {of points, of ordinary runs of the
## bench}. A deck that is neither (the capability probe's) is not a run.
proc t_tally {} {
  global TALLY
  set p 0 ; set o 0
  if {[file isfile $TALLY]} {
    foreach l [split [string trim [t_rd $TALLY]] "\n"] {
      if {$l eq {}} { continue }
      if {[string match {*shard-*} $l]} { incr p } \
      elseif {[file tail $l] eq {bench_ase.spice}} { incr o } \
      else { set ::t_other([file tail $l]) 1 }
    }
  }
  return [list $p $o]
}
proc t_errors {pairs} {
  global ERRD
  foreach f [glob -nocomplain -directory $ERRD *] { file delete $f }
  foreach {name line} $pairs { t_wr [file join $ERRD $name] "$line\n" }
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
## A SECOND BENCH, WITH A BLOCK (the third pass): `bench2` instantiates `blk`, a
## symbol and a schematic of a library of plain files, so a netlist of it has a walk
## into a block to make.
file mkdir [file join $scratch colib] [file join $scratch glib bench2 schematic]
t_wr [file join $scratch colib blk.sym] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"
t_wr [file join $scratch colib blk.sch] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nN 100 -100 100 -30 {}\nN 100 30 100 100 {}\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\n"
t_wr [file join $scratch glib bench2 schematic bench2.sch] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nN 0 -100 0 -30 {}\nN 0 30 0 100 {}\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/lab_pin} 460 0 0 0 {name=la lab=IN}\nC {devices/lab_pin} 540 0 2 0 {name=lb lab=0}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE colib [file join $scratch colib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
proc t_bench {rundir sweep {meas {}}} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name camp1939}
  dict set st sweep $sweep
  dict set st measurements $meas
  ase::session_update $gkey $st
  return $st
}
proc t_axis {vals} { return [dict create enabled 1 axes [list [list kind var name rload values $vals]]] }
set MEAS [list [dict create name vavg kind avg enabled 1 analysis op target v(a)]]
set NL "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"
proc t_newdir {name} {
  global scratch
  set d [file join $scratch $name]
  file delete -force $d ; file mkdir $d
  return $d
}
## the rows of the index file as it is ON DISK: read here, not by the product
proc t_index {rundir} {
  set t [t_rd [file join $rundir campaign index.tsv]]
  set o {}
  foreach l [split [string trimright $t "\n"] "\n"] {
    if {[string index $l 0] eq {#}} { continue }
    lappend o [split $l "\t"]
  }
  return [lrange $o 1 end]
}
## everything the Command window is told, while `script` runs
proc t_echoed {script} {
  set ::t_echo {}
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
  set rc [catch {uplevel #0 $script} r]
  rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
  if {$rc} { return "RAISED:$r" }
  return $r
}
## of what was echoed, the lines about a failure, with the run directory as <RUN>
proc t_fail_lines {rundir} {
  set o {}
  foreach l $::t_echo {
    if {[string match {ase: the simulator's first error line*} $l]
        || [string match {ase: simulation finished*} $l]
        || [string match {ase: * failed with the same first error line*} $l]} {
      lappend o [string map [list $rundir <RUN>] $l]
    }
  }
  return $o
}

set STOP "Simulation > Campaign…"
set S_RUN "ase: a campaign of this session is running, so Netlist and Run starts nothing now: wait for it to end, or press Stop in $STOP, then press Netlist and Run again"
set S_EXI "ase: a campaign of this session is running, so Run starts nothing now: wait for it to end, or press Stop in $STOP, then press Run again"
set S_CMP "ase: a campaign of this session is running, so a second campaign cannot start now: wait for it to end, or press Stop in $STOP, then press Run Campaign again"
set S_RER "ase: a campaign of this session is running, so no point can be re-run now: wait for it to end, or press Stop in $STOP, then press Re-run Point again"
set S_NET "ase: a campaign of this session is running, so no netlist can be written now: wait for it to end, or press Stop in $STOP, then ask for the netlist again"
## ...and of a campaign that no form started (a script's): there is no Stop to press
foreach {v e} {S_RUN S_RUNQ S_EXI S_EXIQ S_CMP S_CMPQ S_RER S_RERQ S_NET S_NETQ} {
  set $e [string map [list ", or press Stop in $STOP" {}] [set $v]]
}

## ── L: THE SENTENCES ───────────────────────────────────────────────────────────
## L1: core types the words of the menus (the engine may not read the window file);
## they are the window's own labels, and the sentence for Re-run Point is issue 1932's.
set live1 [dict create what campaign dir /r session k n 4 reasons {} form 1 mine 1]
set l1 {}
foreach e {run existing campaign rerun netlist} {
  lappend l1 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal $live1 $e]]
}
set l1lab {}
catch {
  set l1lab [list \
    [string match "*so [ase::ui::lbl_netlist_and_run] starts nothing now*press [ase::ui::lbl_netlist_and_run] again" [lindex $l1 0]] \
    [string match "*so [ase::ui::lbl_run] starts nothing now*press [ase::ui::lbl_run] again" [lindex $l1 1]] \
    [string match "*press [ase::ui::lbl_camp_stop] in [ase::ui::lbl_simulation] > [ase::ui::lbl_camp_menu], then press [ase::ui::lbl_camp_run] again" [lindex $l1 2]] \
    [expr {[lindex $l1 3] eq [ase::ui::lbl_campres_rerun_busy]}]]
}
check "L1 the sentence of each entry refused while a campaign of the session runs, as the\
 product prints it; the names in it are the labels of the menus and buttons, and the one\
 for Re-run Point is the sentence issue 1932 gave it" \
  [list $l1 $l1lab] [list [list $S_RUN $S_EXI $S_CMP $S_RER $S_NET] {1 1 1 1}]

## L2: a campaign of another session, one a script started, and a point being run again.
set l2 {}
lappend l2 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal [dict create what campaign dir /r/b session k2 n 4 reasons {} form 1 mine 0] run]]
lappend l2 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal [dict create what campaign dir /r/b session {} n 4 reasons {} form 0 mine 0] campaign]]
lappend l2 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal [dict create what point dir /r/b session k n 4 reasons {} form 1 mine 1] existing]]
lappend l2 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal [dict create what campaign dir /r/b session k n 4 reasons {} form 0 mine 1] run]]
lappend l2 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal {} run]]
check "L2 the sentence names whose campaign it is and a cure that can be followed: another\
 session's (the session by its name, its run directory, and Stop in that session's form), one no session\
 started (no Stop to press), a point being run again (Stop in the form too, since issue 1965), one of this\
 session that no form started (no Stop: the form could not stop it); nothing under way,\
 no sentence" $l2 \
  [list "ase: a campaign of another session (k2) is running in /r/b, so Netlist and Run starts nothing now: wait for it to end, or press Stop in that session's $STOP, then press Netlist and Run again" \
        "ase: a campaign is running in /r/b, so a second campaign cannot start now: wait for it to end, then press Run Campaign again" \
        "ase: a point of this session's campaign is being run again, so Run starts nothing now: wait for it to end, or press Stop in $STOP, then press Run again" \
        $S_RUNQ \
        {}]

## ── C: THE SCRIPTED ROAD ───────────────────────────────────────────────────────
## C1: a campaign of three slowed points, run by a script over the session's state.
## While its first point runs (polled), a script calls every run entry of core. Each
## is refused with the sentence, as an error it can catch (the two campaign procs as
## their own refusals are: `status refused`). Nothing is started: the simulator is
## handed the three points and no other deck, and the campaign ends with all three.
set CRUN [t_newdir crun]
set stc [t_bench $CRUN [t_axis {1 2 3}]]
t_wr [file join $CRUN bench.spice] $NL
t_wr $SLOWF 1
catch {file delete $TALLY}
set ::t_tried {} ; set ::t_try0 [clock milliseconds]
proc ::t_try {} {
  global stc NL CRUN
  if {$::t_tried ne {}} { return }
  if {[lindex [t_tally] 0] >= 1} {
    set o {}
    lappend o [t_ans ase::run $stc]
    lappend o [t_ans ase::run_existing $stc]
    lappend o [t_ans ase::run_deck $stc [file join $CRUN bench.spice]]
    lappend o [t_ans ase::netlist $stc]
    set r [t_ans ase::campaign_run ngspice $stc $NL]
    lappend o [expr {[catch {list [dict get $r status] [dict get $r ran] [ase::campaign_busy_text [lindex [dict get $r refusals] 0]]} v] ? "NODICT:$r" : $v}]
    set r [t_ans ase::campaign_rerun ngspice $stc $NL 0]
    lappend o [expr {[catch {list [dict get $r status] [ase::campaign_busy_text [lindex [dict get $r refusals] 0]]} v] ? "NODICT:$r" : $v}]
    set ::t_tried $o
    return
  }
  if {[clock milliseconds] - $::t_try0 < 90000} { after 30 ::t_try }
}
after 30 ::t_try
set c1 [t_ans ase::campaign_run ngspice $stc $NL]
catch {file delete $SLOWF}
set c1v {} ; catch {set c1v [list [dict get $c1 status] [dict get $c1 ran] [dict get $c1 of]]}
set c1x {} ; foreach r [t_index $CRUN] { lappend c1x [lindex $r 2] }
check "C1 a script that calls Netlist and Run, Run, the run of a deck, the netlist, a\
 second campaign and the re-run of a point while a campaign of three points is under\
 way: each is refused with its sentence, which names no Stop for a campaign that no\
 form started (an error a script can catch; the two campaign procs answer a refusal),\
 nothing is started, the campaign ends with its three points\
 at exit code 0 and the simulator was handed three decks, all of points" \
  [list $::t_tried $c1v $c1x [t_tally] [t_ans ase::campaign_busy $stc run]] \
  [list [list "RAISED:$S_RUNQ" "RAISED:$S_EXIQ" "RAISED:$S_EXIQ" "RAISED:$S_NETQ" \
              [list refused 0 $S_CMPQ] [list refused $S_RERQ]] \
        {done 3 3} {0 0 0} {3 0} {}]

## C2: who is refused (the third pass: EVERY entry of EVERY session). With a campaign
## of this bench marked under way, for a state of a bench with ANOTHER run directory:
## Netlist and Run, a netlist on its own, a second campaign and Run of the netlist
## that is there are refused, naming the session whose campaign runs. Run of another
## state of the same run directory is refused as it was. A point's own state never is.
## And the mark goes when a campaign ends by a raise.
set c2 {}
set tok [t_ans ase::campaign_live_begin $stc campaign]
set st_else $stc ; dict set st_else rundir [file join $scratch elsewhere]
set st_same $stc ; dict set st_same title another-state
set C2WHO "ase: a campaign of another session ($gkey) is running in $CRUN, so"
lappend c2 [t_ans ase::campaign_busy $st_else run]
lappend c2 [t_ans ase::campaign_busy $st_else netlist]
lappend c2 [t_ans ase::campaign_busy $st_else campaign]
lappend c2 [t_ans ase::campaign_busy $st_else existing]
lappend c2 [t_ans ase::campaign_busy $st_same existing]
lappend c2 [expr {[t_ans ase::campaign_busy [t_ans ase::campaign_shard_state ngspice [ase::campaign_ticked $stc] 0 $NL] run] eq {}}]
t_ans ase::campaign_live_end $tok
lappend c2 [t_ans ase::campaign_busy $stc run]
rename ::ase::campaign_step ::ase::t_step_real
proc ::ase::campaign_step {args} { error "fixture: this point raises" }
set c2r [t_ans ase::campaign_run ngspice $stc $NL]
rename ::ase::campaign_step {} ; rename ::ase::t_step_real ::ase::campaign_step
lappend c2 $c2r [t_ans ase::campaign_busy $stc campaign]
check "C2 while a campaign of this bench is under way, a bench with another run directory:\
 Netlist and Run, a netlist on its own, a second campaign and Run of the netlist that\
 is there are refused, with the name of the session whose campaign runs and its run\
 directory; Run of another state of the same run directory is refused too; a point's\
 own state is not. When the campaign has ended, or ended by a raise, nothing is refused" $c2 \
  [list "$C2WHO Netlist and Run starts nothing now: wait for it to end, then press Netlist and Run again" \
        "$C2WHO no netlist can be written now: wait for it to end, then ask for the netlist again" \
        "$C2WHO a second campaign cannot start now: wait for it to end, then press Run Campaign again" \
        "$C2WHO Run starts nothing now: wait for it to end, then press Run again" \
        "$C2WHO Run starts nothing now: wait for it to end, then press Run again" \
        1 {} {RAISED:fixture: this point raises} {}]

## C3: ONE POINT BEING RUN AGAIN HOLDS THE STACK TOO (`Re-run Point`). While the
## second point of that campaign is run again, slowed, a script calls Netlist and
## Run, the re-run of another point and a campaign: each is refused, with the
## sentence of a point (no Stop to press); the point ends at exit code 0 and the
## simulator was handed that one deck.
t_wr $SLOWF 1
catch {file delete $TALLY}
set ::t_tried3 {} ; set ::t_try0 [clock milliseconds]
proc ::t_try3 {} {
  global stc NL
  if {$::t_tried3 ne {}} { return }
  if {[lindex [t_tally] 0] >= 1} {
    set o {}
    lappend o [t_ans ase::run $stc]
    set r [t_ans ase::campaign_rerun ngspice $stc $NL 2]
    lappend o [expr {[catch {list [dict get $r status] [ase::campaign_busy_text [lindex [dict get $r refusals] 0]]} v] ? "NODICT:$r" : $v}]
    set r [t_ans ase::campaign_run ngspice $stc $NL]
    lappend o [expr {[catch {dict get $r status} v] ? "NODICT:$r" : $v}]
    set ::t_tried3 $o
    return
  }
  if {[clock milliseconds] - $::t_try0 < 90000} { after 30 ::t_try3 }
}
after 30 ::t_try3
set c3 [t_ans ase::campaign_rerun ngspice $stc $NL 1]
catch {file delete $SLOWF}
set c3v {} ; catch {set c3v [list [dict get $c3 status] [dict get $c3 exit]]}
check "C3 while one point of a campaign is run again: Netlist and Run, the re-run of\
 another point and a campaign called by a script are refused, with the sentence of a\
 point being run again (wait for it to end; no Stop); the point ends at exit code 0, the\
 simulator was handed that one deck, and nothing is refused afterwards" \
  [list $::t_tried3 $c3v [t_tally] [t_ans ase::campaign_busy $stc run]] \
  [list [list "RAISED:ase: a point of this session's campaign is being run again, so Netlist and Run starts nothing now: wait for it to end, then press Netlist and Run again" \
              [list refused "ase: a point of this session's campaign is being run again, so no point can be re-run now: wait for it to end, then press Re-run Point again"] \
              refused] \
        {done 0} {1 0} {}]

## ── I: THE INDEX FILE, READ FROM DISK ──────────────────────────────────────────
## I1: three points run to the end with a measurement of 1.5; the same campaign run
## again (2.5) and stopped after its first point. The two points that did not run have
## `-` as exit code, results file and measurement, although their folders still hold
## the first run's files. Then the third point is run again (4.5): it gets its row, the
## first keeps its own, the second still says `-`.
set IRUN [t_newdir irun]
set sti [t_bench $IRUN [t_axis {7 8 9}] $MEAS]
t_wr $MEASV 1.5
set i1a [t_ans ase::campaign_run ngspice $sti $NL]
set i1full [t_index $IRUN]
t_wr $MEASV 2.5
proc ::t_stop1 {i n r} { return [expr {$i == 0 ? {stop} : {}}] }
set i1b [t_ans ase::campaign_run ngspice $sti $NL ::t_stop1]
set i1v {} ; catch {set i1v [list [dict get $i1b status] [dict get $i1b ran] [dict get $i1b of]]}
set i1stop [t_index $IRUN]
set i1held [list [file isfile [file join $IRUN campaign shard-0002 bench_ase.raw]] \
                 [string match {*vavg = 1.5*} [t_rd [file join $IRUN campaign shard-0003 bench_ase.meas]]]]
t_wr $MEASV 4.5
set i1c [t_ans ase::campaign_rerun ngspice $sti $NL 2]
set i1re [t_index $IRUN]
check "I1 the index file after a whole run of three points, after the same campaign run\
 again and stopped at its first point, and after the third point was run again: a point\
 that did not run has - for its exit code, its results file and its measurement, while\
 its folder still holds the earlier run's files; a point that ran keeps its row" \
  [list $i1full $i1v $i1stop $i1held $i1re] \
  [list {{shard-0001 7 0 shard-0001/bench_ase.raw 1.5} {shard-0002 8 0 shard-0002/bench_ase.raw 1.5} {shard-0003 9 0 shard-0003/bench_ase.raw 1.5}} \
        {stopped 1 3} \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 2.5} {shard-0002 8 - - -} {shard-0003 9 - - -}} \
        {1 1} \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 2.5} {shard-0002 8 - - -} {shard-0003 9 0 shard-0003/bench_ase.raw 4.5}}]

## I2: while a campaign runs over an earlier one, the file as it is on disk when each
## point has ended: the points not reached yet say `-`.
t_wr $MEASV 3.5
set ::t_seen {}
proc ::t_see {i n r} { lappend ::t_seen [t_index $::IRUN] ; return {} }
set i2 [t_ans ase::campaign_run ngspice $sti $NL ::t_see]
check "I2 a campaign run over an earlier one: the index file read as each of its three\
 points ends gives the points not reached yet - in the three columns, and the points\
 that ran their own values" $::t_seen \
  [list {{shard-0001 7 0 shard-0001/bench_ase.raw 3.5} {shard-0002 8 - - -} {shard-0003 9 - - -}} \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 3.5} {shard-0002 8 0 shard-0002/bench_ase.raw 3.5} {shard-0003 9 - - -}} \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 3.5} {shard-0002 8 0 shard-0002/bench_ase.raw 3.5} {shard-0003 9 0 shard-0003/bench_ase.raw 3.5}}]

## I3: AN INDEX FILE WRITTEN BEFORE THE CHANGE (a `-` beside an earlier run's results
## file and value). It reads as it did; the Campaign Results window's rows and its
## Export show `-` (issue 1932); Re-run Point finds the exit codes it carries over.
## Run a point again and the file is written in the new way.
set OLDIDX "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\nshard\trload\texit\traw\tvavg\nshard-0001\t7\t0\tshard-0001/bench_ase.raw\t2.5\nshard-0002\t8\t-\tshard-0002/bench_ase.raw\t1.5\nshard-0003\t9\t-\tshard-0003/bench_ase.raw\t1.5\n"
t_wr [file join $IRUN campaign index.tsv] $OLDIDX
set i3read [t_ans ase::campaign_index_read $sti]
set i3win [lrange [t_ans ase::ui::campres_unrun_rows $i3read] 1 end]
set i3exp [lrange [split [string trim [t_ans ase::campaign_export_text [t_ans ase::ui::campres_unrun_rows $i3read] tsv]] "\n"] end-1 end]
set i3ex [t_ans ase::campaign_index_exits ngspice $sti]
t_wr $MEASV 5.5
set i3r [t_ans ase::campaign_rerun ngspice $sti $NL 1]
check "I3 an index file of before the change, with an earlier run's results file and\
 value beside a - : it reads as it is written, the Campaign Results rows and their\
 Export give - for the two points that did not run, Re-run Point carries over the one\
 exit code; after the second point is run again the file says - in the row of the\
 third and gives the second its new value" \
  [list [lrange $i3read 2 3] [lrange $i3win 1 2] $i3exp $i3ex [t_index $IRUN]] \
  [list {{shard-0002 8 - shard-0002/bench_ase.raw 1.5} {shard-0003 9 - shard-0003/bench_ase.raw 1.5}} \
        {{shard-0002 8 - - -} {shard-0003 9 - - -}} \
        [list "shard-0002\t8\t-\t-\t-" "shard-0003\t9\t-\t-\t-"] \
        {shard-0001 0} \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 3.5} {shard-0002 8 0 shard-0002/bench_ase.raw 5.5} {shard-0003 9 - - -}}]
## I4: A POINT WHOSE RUN DID NOT START (the second pass). A whole run of three points
## (5.5 at the second after I3, 3.5 elsewhere... the values of the folders); then the
## campaign again with a value of 6.5 while the run of the second point raises before
## a simulator is started (as a refused pre-flight does). Its row keeps the exit code
## -1 and has no results file and no measurement, although its folder still holds the
## earlier run's; the Campaign Results rows and their Export agree. The third point
## run again leaves that row as it is; the second point run again gets its row. A
## file of before this (a -1 beside a results file and a value) reads as written.
t_wr $MEASV 6.5
rename ::ase::run_deck ::ase::t_run_deck_real
proc ::ase::run_deck {state args} {
  if {[string match {*shard-0002} [ase::state_get $state rundir]]} { return -code error "fixture: this point's pre-flight refuses" }
  return [uplevel 1 [linsert $args 0 ::ase::t_run_deck_real $state]]
}
set i4a [t_ans ase::campaign_run ngspice $sti $NL]
rename ::ase::run_deck {} ; rename ::ase::t_run_deck_real ::ase::run_deck
set i4v {} ; catch {set i4v [list [dict get $i4a status] [dict get $i4a ran]]}
set i4idx [t_index $IRUN]
set i4held [file isfile [file join $IRUN campaign shard-0002 bench_ase.raw]]
set i4rd [t_ans ase::campaign_index_read $sti]
set i4win [lindex [t_ans ase::ui::campres_unrun_rows $i4rd] 2]
set i4exp [lindex [split [string trim [t_ans ase::campaign_export_text [t_ans ase::ui::campres_unrun_rows $i4rd] tsv]] "\n"] 2]
t_wr $MEASV 7.5
set i4b [t_ans ase::campaign_rerun ngspice $sti $NL 2]
set i4idx2 [t_index $IRUN]
t_wr $MEASV 8.5
set i4c [t_ans ase::campaign_rerun ngspice $sti $NL 1]
set i4idx3 [t_index $IRUN]
set OLDIDX2 "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\nshard\trload\texit\traw\tvavg\nshard-0001\t7\t0\tshard-0001/bench_ase.raw\t6.5\nshard-0002\t8\t-1\tshard-0002/bench_ase.raw\t5.5\nshard-0003\t9\t0\tshard-0003/bench_ase.raw\t7.5\n"
t_wr [file join $IRUN campaign index.tsv] $OLDIDX2
set i4old [lindex [t_ans ase::campaign_index_read $sti] 2]
## the third pass (L8): the line above the Campaign Results table counts a point that
## did not start as the form does: failed, and not one that ran
set i4line [t_ans ase::ui::campres_run_line $gkey $i4rd]
check "I4 a point whose run did not start, over an earlier run: its row in the index file\
 keeps the exit code -1 and has - for the results file and the measurement, while its\
 folder still holds the earlier run's file; the Campaign Results row and its Export\
 line say the same; the third point run again leaves that row as it is; the second\
 point run again gets its results file and value; a file of before, with a results\
 file and a value beside -1, reads as it is written; the line above the Campaign\
 Results table says that two of the three points ran and one failed" \
  [list $i4v $i4idx $i4held $i4win $i4exp $i4idx2 $i4idx3 $i4old \
        [string match {The run written *: 2 of 3 points ran, 1 failed.} $i4line]] \
  [list {done 3} \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 6.5} {shard-0002 8 -1 - -} {shard-0003 9 0 shard-0003/bench_ase.raw 6.5}} \
        1 {shard-0002 8 -1 - -} "shard-0002\t8\t-1\t-\t-" \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 6.5} {shard-0002 8 -1 - -} {shard-0003 9 0 shard-0003/bench_ase.raw 7.5}} \
        {{shard-0001 7 0 shard-0001/bench_ase.raw 6.5} {shard-0002 8 0 shard-0002/bench_ase.raw 8.5} {shard-0003 9 0 shard-0003/bench_ase.raw 7.5}} \
        {shard-0002 8 -1 shard-0002/bench_ase.raw 5.5} 1]
puts "MEASURE I4 the line above the Campaign Results table for that run: $i4line"
catch {file delete $MEASV}

## ── E: THE REASON OF MANY FAILED POINTS, ONCE ──────────────────────────────────
## E1: four points that all fail for one reason (a file the netlist includes is not
## there). The simulator's first error line is said once, above the first point's
## finish line; the other three say their finish line alone; when the campaign ends
## one line gives the count, the points and the line with its cure.
set ERUN [t_newdir erun]
set ste [t_bench $ERUN [t_axis {1 2 3 4}]]
t_errors [list all {Error: Could not find include file par.cir}]
set e1 [t_echoed {ase::campaign_run ngspice $ste $NL}]
set e1v {} ; catch {set e1v [list [dict get $e1 status] [dict get $e1 ran]]}
set e1l [t_fail_lines $ERUN]
set HINT "a file named by a relative path is looked for in <RUN>: put it there, or write its full path"
set e1exp [list "ase: the simulator's first error line: Error: Could not find include file par.cir -- $HINT"]
foreach k {1 2 3 4} { lappend e1exp "ase: simulation finished (exit 1), log: <RUN>/campaign/shard-000$k/bench_ase.log" }
lappend e1exp "ase: 4 of the campaign's 4 points failed with the same first error line (shard-0001 to shard-0004): Error: Could not find include file par.cir -- $HINT"
set e1x {} ; foreach r [t_index $ERUN] { lappend e1x [lindex $r 2] }
check "E1 a campaign whose four points fail for one reason: the Command window is told\
 the simulator's first error line once, above the first point's finish line, the\
 finish line of each point, and at the end one line with the count, the points and the\
 line with what to do; every point has exit code 1 in the index" \
  [list $e1v $e1l $e1x] [list {done 4} $e1exp {1 1 1 1}]

## E2: points with other reasons keep their own line. The first and the third fail
## with a line that names the point's own folder (one reason), the second with
## another, the fourth runs.
t_errors [list shard-0001 {Error: cannot read @DIR@/coeffs.txt} \
               shard-0003 {Error: cannot read @DIR@/coeffs.txt} \
               shard-0002 {Fatal error: singular matrix}]
set e2 [t_echoed {ase::campaign_run ngspice $ste $NL}]
set e2l [t_fail_lines $ERUN]
check "E2 four points: the first and the third fail with a line that differs only by the\
 point's own folder, the second with a line of its own, the fourth runs. The first\
 point's line is said above its finish line and not again for the third; the second\
 point's line stands above its own finish line; the closing line counts two points and\
 quotes the line with the point's folder left open, not as the first point's" \
  $e2l \
  [list "ase: the simulator's first error line: Error: cannot read <RUN>/campaign/shard-0001/coeffs.txt" \
        "ase: simulation finished (exit 1), log: <RUN>/campaign/shard-0001/bench_ase.log" \
        "ase: the simulator's first error line: Fatal error: singular matrix" \
        "ase: simulation finished (exit 1), log: <RUN>/campaign/shard-0002/bench_ase.log" \
        "ase: simulation finished (exit 1), log: <RUN>/campaign/shard-0003/bench_ase.log" \
        "ase: simulation finished (exit 0), log: <RUN>/campaign/shard-0004/bench_ase.log" \
        "ase: 2 of the campaign's 4 points failed with the same first error line (shard-0001, shard-0003): Error: cannot read <RUN>/campaign/<the point's folder>/coeffs.txt"]

## E3: what must not change, and a campaign that is stopped. A point run again on its
## own says its line as before, with no closing line. A campaign stopped after two
## failed points says the line once and counts the two.
t_errors [list all {Error: Could not find include file par.cir}]
set e3a [t_echoed {ase::campaign_rerun ngspice $ste $NL 1}]
set e3al [t_fail_lines $ERUN]
proc ::t_stop2 {i n r} { return [expr {$i == 1 ? {stop} : {}}] }
set e3b [t_echoed {ase::campaign_run ngspice $ste $NL ::t_stop2}]
set e3bl [t_fail_lines $ERUN]
check "E3 a failing point run again on its own says its error line and its finish line,\
 as before; a campaign stopped after two failed points says the line once, the two\
 finish lines and a closing line that counts the two against the two points that ran\
 and says that two of the campaign's four did not run" \
  [list $e3al $e3bl] \
  [list [list "ase: the simulator's first error line: Error: Could not find include file par.cir -- $HINT" \
              "ase: simulation finished (exit 1), log: <RUN>/campaign/shard-0002/bench_ase.log"] \
        [list "ase: the simulator's first error line: Error: Could not find include file par.cir -- $HINT" \
              "ase: simulation finished (exit 1), log: <RUN>/campaign/shard-0001/bench_ase.log" \
              "ase: simulation finished (exit 1), log: <RUN>/campaign/shard-0002/bench_ase.log" \
              "ase: 2 of the 2 points that ran failed with the same first error line (shard-0001 to shard-0002); 2 of the campaign's 4 points did not run: Error: Could not find include file par.cir -- $HINT"]]
t_errors {}

## E4: how the closing line names the points.
check "E4 the points of a closing line: points in a row as the first to the last, up to\
 four others by name, more than four as the first three and how many more" \
  [list [t_ans ase::campaign_reason_where {shard-0002 shard-0003 shard-0004}] \
        [t_ans ase::campaign_reason_where {shard-0001 shard-0003}] \
        [t_ans ase::campaign_reason_where {shard-0001 shard-0003 shard-0004 shard-0009}] \
        [t_ans ase::campaign_reason_where {shard-0001 shard-0003 shard-0005 shard-0007 shard-0009}]] \
  [list {shard-0002 to shard-0004} {shard-0001, shard-0003} \
        {shard-0001, shard-0003, shard-0004, shard-0009} {shard-0001, shard-0003, shard-0005 and 2 more}]

puts "MEASURE the decks the stand-in was handed that are no run of the bench: [lsort [array names ::t_other]]"

## ── W: THE SESSION WINDOW AND THE CAMPAIGN FORM ────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: W1 W2 W5 W3 W4 W6 W7 W9 W8 the session window's menu and the Campaign form pressed while a campaign runs (no DISPLAY)"
} else {
  set GRUN [t_newdir grun]
  t_bench $GRUN [t_axis {1 2 3 4}]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  proc t_open {} {
    global gkey gw
    catch {ase::ui::camp_cancel $gkey}
    ase::ui::campaign_dialog $gkey
    t_until [list winfo ismapped $gw] 8000
    update
  }
  proc t_camp {axes} {
    global gkey
    set ::ase::ui::dlg($gkey,camp,axes) $axes
    ase::ui::camp_sync $gkey
    update
  }
  ## what the session window `top` of session `key` says: its status, the sentence
  ## over the status bar when that line is on screen inside the window and wrapped
  ## to the window's width (else what is wrong with it)
  proc t_says {key top} {
    update idletasks
    set s [$top.status.stat cget -text]
    set t [ase::ui::status_why_text $key]
    if {$t ne {}} {
      set w $top.why
      set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
      if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { set t "OUT-OF-VIEW:$t" }
      if {[winfo reqwidth $w] > [winfo width $top]} { set t "NOT-WRAPPED:$t" }
    }
    return [list $s $t]
  }
  ## the first line of the Campaign form's note, when the note is on screen inside
  ## the form, wrapped to the form's width and the form's buttons are on the screen
  ## (else what is wrong with it)
  proc t_note1 {} {
    global gw
    update idletasks
    if {![winfo exists $gw.note]} { return NONOTE }
    set t [lindex [split [$gw.note cget -text] "\n"] 0]
    set y0 [expr {[winfo rooty $gw.note] - [winfo rooty $gw]}]
    if {![winfo ismapped $gw.note] || $y0 < 0 || $y0 + [winfo height $gw.note] > [winfo height $gw]} { return "OUT-OF-VIEW:$t" }
    if {[winfo reqwidth $gw.note] > [winfo width $gw]} { return "NOT-WRAPPED:$t" }
    if {[winfo rooty $gw.btns2.run] + [winfo height $gw.btns2.run] > [winfo screenheight .]} { return "BUTTONS-OFF-SCREEN:$t" }
    return $t
  }
  ## a click as a pointer makes it: enter, press, release (a greyed button takes none)
  proc t_click {w} {
    event generate $w <Enter> ; event generate $w <ButtonPress-1> -x 5 -y 5
    event generate $w <ButtonRelease-1> -x 5 -y 5 ; update
  }
  ## the Campaign form as a hand finds it: its progress line (the number of the point
  ## and its value left open), whether Run Campaign and Stop are live or greyed
  proc t_form {} {
    global gw
    if {![winfo exists $gw]} { return NOFORM }
    set p [$gw.btns2.prog cget -text]
    regsub {^point [0-9]+ of} $p {point N of} p
    regsub {^stopped after [0-9]+ of} $p {stopped after N of} p
    regsub {\(rload=[0-9]+\)} $p {(rload=V)} p
    ## a button under the pointer reads `active`: it is live
    return [list $p [string map {active normal} [$gw.btns2.run cget -state]] \
                 [string map {active normal} [$gw.btns2.stop cget -state]]]
  }
  proc t_menu {top label} {
    set m $top.mb.sim
    if {$label eq [ase::ui::lbl_netlist_recreate]} { set m $top.mb.sim.netlist }
    $m invoke [$m index $label]
  }
  ## presses `script` once, when the Campaign form says that a point after the
  ## first is running (the second, on a machine that is not stalled)
  proc t_at_point2 {of script} {
    set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
    proc ::t_press {} [string map [list @OF@ $of @SCRIPT@ $script] {
      global gw
      if {$::t_pressed ne {}} { return }
      if {[winfo exists $gw] && [string match {point [2-9] of @OF@*running*} [$gw.btns2.prog cget -text]]
          && [lindex [t_tally] 0] >= 2} {
        set ::t_pressed [t_ans apply {{} {@SCRIPT@}}]
        if {$::t_pressed eq {}} { set ::t_pressed NOTHING }
        return
      }
      if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press }
    }]
    after 30 ::t_press
  }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }

  ## W1: THE USER'S CARD. A campaign of four slowed points from the form. While the
  ## second runs: Simulation > Netlist and Run, Simulation > Run, Netlist > Recreate
  ## from the menu, the run key's door, a script's `Run Campaign` and `Re-run Point`.
  ## Each says its sentence in the session window (`Status: Error`, the line over
  ## the status bar, in view and wrapped) and starts nothing. The campaign goes on:
  ## four points, `Status: Ready`, the line gone. Then the user's NEXT action,
  ## Netlist and Run, runs the bench once.
  t_open
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  t_at_point2 4 {
    global gtop gkey gw
    set o {}
    ## THE RUN KEY ITSELF (the second pass), as a generated key event on the schematic
    ## window with the keyboard there. The chord is marked idle-only in the editor's
    ## table (issue 1764), so it is skipped while a point is waited for: what it says
    ## is printed, not held; that it starts nothing, now or when the campaign ends,
    ## is held by the count of decks below.
    set ::t_echo2 {}
    rename ::ase::echo ::ase::t_echo_real
    proc ::ase::echo {args} { lappend ::t_echo2 [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
    set kwin [xschem get current_win_path]
    catch {focus -force $kwin} ; update
    catch {event generate $kwin <Control-Mod1-Shift-KeyPress-R> -x 400 -y 300} ; update ; update
    rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
    set ::t_key [list $::t_echo2 [t_says $gkey $gtop] [t_tally]]
    t_menu $gtop [ase::ui::lbl_netlist_and_run] ; lappend o [t_says $gkey $gtop]
    t_menu $gtop [ase::ui::lbl_run]             ; lappend o [t_says $gkey $gtop]
    t_menu $gtop [ase::ui::lbl_netlist_recreate] ; lappend o [t_says $gkey $gtop]
    set ::t_echo2 {}
    rename ::ase::echo ::ase::t_echo_real
    proc ::ase::echo {args} { lappend ::t_echo2 [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
    catch {ase::ui::run_for_window [xschem get current_win_path]}
    rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
    lappend o $::t_echo2
    set r [t_ans ase::ui::camp_run $gkey]
    lappend o [expr {[catch {list [dict get $r status] [dict get $r why]} v] ? "NODICT:$r" : $v}] [t_says $gkey $gtop] [t_note1]
    set r [t_ans ase::ui::campres_rerun $gkey]
    lappend o [expr {[catch {list [dict get $r status] [dict get $r why]} v] ? "NODICT:$r" : $v}]
    lappend o [$gw.btns2.run cget -state]
    return $o
  }
  set w1 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w1v {} ; catch {set w1v [list [dict get $w1 status] [dict get $w1 ran] [dict get $w1 of]]}
  set w1end [list [$gw.btns2.prog cget -text] [t_says $gkey $gtop] [t_tally]]
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  set w1next [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [lindex [t_tally] 1] >= 1}} 60000]
  t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 20000
  check "W1 a campaign of four points from the form; while the second runs, Netlist and\
 Run, Run and Netlist > Recreate from the session window's menu each turn the status to\
 Error and put their sentence over the status bar, in view and wrapped; the run key's\
 door says the Netlist and Run sentence (not `the editor is busy`); a script's Run\
 Campaign and Re-run Point are told theirs, the first also as the first line of the\
 form's note; Run Campaign is greyed. The run key pressed on the schematic window\
 starts nothing, then or later. The campaign ends\
 with its four points, Status: Ready, no line, four decks, all of points. Netlist and\
 Run pressed next runs the bench once" \
    [list $::t_pressed $w1v $w1end $w1next [t_says $gkey $gtop] [t_tally] $::t_bg] \
    [list [list [list {Status: Error} $S_RUN] [list {Status: Error} $S_EXI] [list {Status: Error} $S_NET] \
                [list $S_RUN] [list busy $S_CMP] [list {Status: Error} $S_CMP] [string range $S_CMP 5 end] \
                [list busy $S_RER] disabled] \
          {done 4 4} [list "4 of 4 done — 4 ran, 0 failed" {{Status: Ready} {}} {4 0}] \
          1 {{Status: Ready} {}} {4 1} {}]

  puts "MEASURE W1 the run key (Ctrl-Alt-Shift-R) generated on the schematic window while a point was waited for: said {[lindex $::t_key 0]}, the session window then read [lindex $::t_key 1], decks [lindex $::t_key 2]"

  ## W2: THE FORM PICKED AGAIN WHILE THE CAMPAIGN RUNS (the second pass), driven as a
  ## hand does: menu entries invoked, buttons clicked. Four slowed points; while one
  ## runs, Simulation > Campaign… is picked again: the form shows the campaign's
  ## progress, Run Campaign greyed, Stop live. A click on the greyed Run Campaign
  ## starts nothing. Netlist and Run is refused with the sentence that names Stop;
  ## Stop is clicked (the cure) and the form says that a stop was asked for; the form
  ## is picked once more at once, before the stopped point is done with: the stop
  ## stays asked for. The campaign stops; the points after it have - in the index.
  ## Netlist and Run pressed next runs the bench.
  t_bench $GRUN [t_axis {1 2 3 4}]
  t_open
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  t_at_point2 4 {
    global gtop gkey gw
    set o {}
    t_menu $gtop [ase::ui::lbl_camp_menu]
    t_until [list winfo ismapped $gw] 8000 ; update
    lappend o [t_form]
    ## the third pass (L7): the Delete key and a double click on the axis table
    ## follow its greyed buttons: the axis stays and no axis editor opens
    catch {$gw.ax.tv selection set [lindex [$gw.ax.tv children {}] 0]}
    catch {focus -force $gw.ax.tv} ; update
    catch {event generate $gw.ax.tv <Delete>} ; update
    catch {event generate $gw.ax.tv <Double-Button-1> -x 30 -y 30} ; update
    lappend o [list [llength $::ase::ui::dlg($gkey,camp,axes)] [winfo exists [ase::ui::camp_axis_win $gkey]]]
    catch {destroy [ase::ui::camp_axis_win $gkey]}
    set n0 [t_tally]
    t_click $gw.btns2.run
    lappend o [expr {[t_tally] eq $n0}] [lindex [t_says $gkey $gtop] 0]
    t_menu $gtop [ase::ui::lbl_netlist_and_run] ; lappend o [t_says $gkey $gtop]
    t_click $gw.btns2.stop
    lappend o [t_form]
    t_menu $gtop [ase::ui::lbl_camp_menu]
    t_until [list winfo ismapped $gw] 8000 ; update
    lappend o [t_form] $::ase::ui::dlg($gkey,camp,stop)
    return $o
  }
  set w2 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w2v {} ; catch {set w2v [list [dict get $w2 status] [expr {[dict get $w2 ran] < 4}]]}
  set w2ran 4 ; catch {set w2ran [dict get $w2 ran]}
  set w2x {} ; foreach r [t_index $GRUN] { lappend w2x [lindex $r 2] }
  set w2rest [lsort -unique [lrange $w2x $w2ran end]]
  set w2form [t_form]
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  set w2next [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [lindex [t_tally] 1] >= 1}} 60000]
  t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 20000
  set W2RUN "point N of 4 — running   (rload=V)"
  ## issue 1946 (the user's ruling of 7 December 2026): the point that this Stop
  ## interrupts while its simulator runs is said as stopped, not failed, in the
  ## form's line; test_ase_campaign_stop_and_front_1946 holds the rest.
  check "W2 Simulation > Campaign… picked again while a campaign of four points runs: the\
 form shows the point that runs, Run Campaign greyed and Stop live; the Delete key and\
 a double click on the axis table leave the axis and open no editor; a click on the\
 greyed Run Campaign starts nothing and leaves Status: Running; Netlist and Run is\
 refused with the sentence that names Stop; Stop clicked, the form says `stop asked`;\
 the form picked once more at once still says so and the stop is still asked for. The\
 campaign stops before its last point, the points after it have - as exit code, the\
 form says how many ran with Run Campaign live again; Netlist and Run pressed next\
 runs the bench once" \
    [list $::t_pressed $w2v $w2rest $w2form $w2next [t_says $gkey $gtop] [lindex [t_tally] 1] $::t_bg] \
    [list [list [list $W2RUN disabled normal] {1 0} 1 {Status: Running} [list {Status: Error} $S_RUN] \
                [list "$W2RUN   stop asked" disabled normal] [list "$W2RUN   stop asked" disabled normal] 1] \
          {stopped 1} - [list "stopped after N of 4 — 0 failed, 1 stopped" normal disabled] \
          1 {{Status: Ready} {}} 1 {}]

  ## W5: CANCEL OF THE FORM, THEN THE FORM OPENED AGAIN (the second pass). Cancel asks
  ## the campaign to stop after the point under way and closes the form; the form
  ## picked again from the menu says that a stop was asked for and does not take it
  ## back: the campaign stops after that point, with every point that ran good.
  t_bench $GRUN [t_axis {1 2 3 4}]
  t_open
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  t_at_point2 4 {
    global gtop gkey gw
    set o {}
    t_click $gw.btns.cancel
    lappend o [winfo exists $gw]
    t_menu $gtop [ase::ui::lbl_camp_menu]
    t_until [list winfo ismapped $gw] 8000 ; update
    lappend o [t_form]
    return $o
  }
  set w5 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w5v {} ; catch {set w5v [list [dict get $w5 status] [expr {[dict get $w5 ran] < 4}]]}
  set w5ran 4 ; catch {set w5ran [dict get $w5 ran]}
  set w5x {} ; foreach r [t_index $GRUN] { lappend w5x [lindex $r 2] }
  check "W5 Cancel clicked in the Campaign form while a campaign of four points runs,\
 then Simulation > Campaign… picked again: the form is back with the point that runs,\
 `stop asked`, Run Campaign greyed and Stop live; the campaign stops after that point\
 (the stop is not taken back): the points that ran have exit code 0, the others -,\
 Status: Ready, and the form says how many ran" \
    [list $::t_pressed $w5v [lsort -unique [lrange $w5x 0 [expr {$w5ran - 1}]]] [lsort -unique [lrange $w5x $w5ran end]] \
          [t_says $gkey $gtop] [t_form] $::t_bg] \
    [list [list 0 [list "$W2RUN   stop asked" disabled normal]] {stopped 1} 0 - {{Status: Ready} {}} \
          [list "stopped after N of 4 — every completed point is kept" normal disabled] {}]

  ## W3: THE OTHER WAY ROUND. An ordinary run under way (Netlist and Run, slowed);
  ## Run Campaign pressed in the form starts nothing and says why in the session
  ## window. The run goes to its end. Run Campaign pressed next runs the campaign.
  t_bench $GRUN [t_axis {5 6}]
  t_open
  catch {file delete $TALLY}
  set W3LINE "a simulation is already running for bench_ase.raw, so the campaign starts nothing now: wait for it to end, or stop it (Simulation > Stop), then press Run Campaign again"
  t_wr $SLOWRUN held
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  set w3live [t_until {expr {[ase::ui::run_busy $::gkey] ne {}}} 60000]
  set w3btn [$gw.btns2.run cget -state]
  catch {$gw.btns2.run configure -state normal}
  $gw.btns2.run invoke
  set w3said [t_says $gkey $gtop]
  set w3note [t_note1]
  ## pressed a second time: the note does not say it twice
  $gw.btns2.run invoke
  set w3twice [llength [lsearch -all -exact [split [$gw.note cget -text] "\n"] $W3LINE]]
  set w3pts [lindex [t_tally] 0]
  catch {file delete $SLOWRUN}
  set w3done [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running} && [$::gtop.status.stat cget -text] ne {Status: Error}}} 60000]
  set w3after [t_says $gkey $gtop]
  ## the second pass: the run has ended and nothing was pressed: the form's note
  ## is the campaign's own again
  set w3lift [t_note1]
  $gw.btns2.run invoke
  update
  check "W3 Run Campaign pressed while an ordinary run of the session is under way:\
 nothing starts, the status turns to Error and the line over the status bar says that\
 a simulation is running, to wait or to stop it, and to press Run Campaign again; the\
 same sentence is the first line of the form's own note (in view, wrapped, the buttons\
 on the screen), once after a second press; the run ends, Status: Ready and no line,\
 and with nothing pressed the note is the campaign's own again; Run Campaign pressed\
 next runs its two points and the note no longer says it" \
    [list $w3live $w3said $w3note $w3twice $w3pts $w3done $w3after $w3lift [$gw.btns2.prog cget -text] [t_tally] \
          [expr {[t_note1] ne $W3LINE}]] \
    [list 1 [list {Status: Error} "ase: $W3LINE"] $W3LINE 1 \
          0 1 {{Status: Ready} {}} {campaign: 2 points over 1 axis (rload), one simulator process per point} \
          "2 of 2 done — 2 ran, 0 failed" {2 1} 1]
  puts "MEASURE W3 the Run Campaign button while an ordinary run is under way: $w3btn"

  ## W4: A SECOND SESSION OF THE SAME BENCH (another state, the same run directory).
  ## While the first session's campaign runs, the second session's Netlist and Run
  ## and Run Campaign are refused in ITS window, naming the other session's campaign;
  ## the first session's window goes on saying Running. When the campaign has ended
  ## the second session's line is taken down.
  library_new_view glib bench ngspice_state2 ngspice_state2
  set gkey2 [ase::session_key glib bench ngspice_state2]
  ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
  set st2 [ase::session_state $gkey2]
  dict set st2 rundir $GRUN
  dict set st2 analyses {{type op enabled 1}}
  dict set st2 sim_entry {name camp1939}
  dict set st2 sweep [t_axis {8 9}]
  ase::session_update $gkey2 $st2
  ase::open_state glib bench ngspice_state2
  update
  set gtop2 [ase::ui::window_for $gkey2]
  ase::ui::campaign_dialog $gkey2
  t_until [list winfo ismapped $gtop2.camp] 8000
  t_bench $GRUN [t_axis {1 2 3}]
  t_open
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  t_at_point2 3 {
    global gtop gkey gtop2 gkey2
    set o {}
    t_menu $gtop2 [ase::ui::lbl_netlist_and_run] ; lappend o [t_says $gkey2 $gtop2]
    set r [t_ans ase::ui::camp_run $gkey2]
    lappend o [expr {[catch {dict get $r status} v] ? "NODICT:$r" : $v}] [t_says $gkey2 $gtop2]
    lappend o [t_says $gkey $gtop]
    ## the second pass: the second session's window is minimized before the
    ## campaign ends
    wm iconify $gtop2 ; update
    return $o
  }
  set w4 [t_ans ase::ui::camp_run $gkey]
  update
  ## ...and brought back: its line was taken down although it was not on screen
  set w4min [wm state $gtop2]
  wm deiconify $gtop2 ; t_until [list winfo ismapped $gtop2] 8000 ; update
  set w4two [list [$gtop2.status.stat cget -text] [expr {[winfo exists $gtop2.why] ? [$gtop2.why cget -text] : {}}]]
  catch {file delete $SLOWF}
  set w4v {} ; catch {set w4v [list [dict get $w4 status] [dict get $w4 ran]]}
  set OTH "ase: a campaign of another session ($gkey) is running in $GRUN, so"
  set OTHC "wait for it to end, or press Stop in that session's $STOP, then press"
  check "W4 a second session of the same bench and run directory, while the first\
 session's campaign of three points runs: its Netlist and Run and its Run Campaign are\
 refused in its own window with a sentence that names the other session's campaign and\
 its run directory; the first session's window still says Running; the campaign ends\
 with three points and no other deck, and the second session's line is taken down\
 although its window was minimized when the campaign ended" \
    [list $::t_pressed $w4v [t_tally] $w4two [t_says $gkey $gtop] $::t_bg] \
    [list [list [list {Status: Error} "$OTH Netlist and Run starts nothing now: $OTHC Netlist and Run again"] \
                busy [list {Status: Error} "$OTH a second campaign cannot start now: $OTHC Run Campaign again"] \
                {{Status: Running} {}}] \
          {done 3} {3 0} {{Status: Ready} {}} {{Status: Ready} {}} {}]
  puts "MEASURE W4 the second session's window when the campaign ended: $w4min"

  ## the entries of ANOTHER session's window pressed while the first session's
  ## campaign runs (rows W6 and W7): its menu's Netlist and Run, Netlist > Recreate and
  ## Run, its form's Run Campaign clicked, a script's netlist and run of its state
  proc t_other {key top} {
    set o {}
    t_menu $top [ase::ui::lbl_netlist_and_run] ; lappend o [t_says $key $top]
    t_menu $top [ase::ui::lbl_netlist_recreate] ; lappend o [lindex [t_says $key $top] 1]
    t_menu $top [ase::ui::lbl_run] ; lappend o [lindex [t_says $key $top] 1]
    t_click $top.camp.btns2.run
    lappend o [lindex [t_says $key $top] 1] [lindex [split [$top.camp.note cget -text] "\n"] 0]
    lappend o [t_ans ase::netlist [ase::session_state $key]] [t_ans ase::run [ase::session_state $key]]
    return $o
  }
  ## what `t_other` must answer: each entry refused with the sentence that names the
  ## session whose campaign runs, its run directory and Stop in that session's form
  proc t_other_exp {who} {
    global STOP
    set c "wait for it to end, or press Stop in that session's $STOP, then"
    return [list [list {Status: Error} "ase: $who Netlist and Run starts nothing now: $c press Netlist and Run again"] \
                 "ase: $who no netlist can be written now: $c ask for the netlist again" \
                 "ase: $who Run starts nothing now: $c press Run again" \
                 "ase: $who a second campaign cannot start now: $c press Run Campaign again" \
                 "$who a second campaign cannot start now: $c press Run Campaign again" \
                 "RAISED:ase: $who no netlist can be written now: $c ask for the netlist again" \
                 "RAISED:ase: $who Netlist and Run starts nothing now: $c press Netlist and Run again"]
  }
  set WHO "a campaign of another session ($gkey) is running in $GRUN, so"

  ## W6: A SECOND SESSION OF THE SAME BENCH WITH ANOTHER RUN DIRECTORY (the third pass;
  ## the second reader's H1: its Netlist and Run ran under the campaign, netlisted
  ## while the editor was busy). Every entry of its window is refused, in that
  ## window, naming the first session; the run key pressed on the schematic window
  ## with the second session the one used last starts nothing. The campaign ends
  ## with its three points and no other deck.
  set GRUN6 [t_newdir grun6]
  set st2 [ase::session_state $gkey2] ; dict set st2 rundir $GRUN6 ; ase::session_update $gkey2 $st2
  t_wr [file join $GRUN6 bench.spice] $NL
  ase::ui::campaign_dialog $gkey2
  t_until [list winfo ismapped $gtop2.camp] 8000
  t_bench $GRUN [t_axis {1 2 3}]
  t_open
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  t_at_point2 3 {
    global gtop gkey gtop2 gkey2
    set o [t_other $gkey2 $gtop2]
    ase::ui::touch $gkey2
    set ::t_echo2 {}
    rename ::ase::echo ::ase::t_echo_real
    proc ::ase::echo {args} { lappend ::t_echo2 [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
    set kwin [xschem get current_win_path]
    catch {focus -force $kwin} ; update
    catch {event generate $kwin <Control-Mod1-Shift-KeyPress-R> -x 400 -y 300} ; update ; update
    rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
    set ::t_key6 [list $::t_echo2 [t_tally]]
    lappend o [t_says $gkey $gtop]
    return $o
  }
  set w6 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w6v {} ; catch {set w6v [list [dict get $w6 status] [dict get $w6 ran]]}
  check "W6 a second session of the same bench with ANOTHER run directory, while the first\
 session's campaign of three points runs: its Netlist and Run, Netlist > Recreate and\
 Run from its menu, its form's Run Campaign and a script's netlist and run of its state\
 are each refused, in its own window (and its form's note), with a sentence that names\
 the session whose campaign runs, its run directory and Stop in that session's form;\
 the first session's window still says Running; the campaign ends with its three points\
 and no other deck (the run key pressed with the second session used last starts\
 nothing), and the second session's line is taken down" \
    [list $::t_pressed $w6v [t_tally] \
          [list [$gtop2.status.stat cget -text] [expr {[winfo exists $gtop2.why] ? [$gtop2.why cget -text] : {}}]] $::t_bg] \
    [list [concat [t_other_exp $WHO] [list {{Status: Running} {}}]] {done 3} {3 0} {{Status: Ready} {}} {}]
  puts "MEASURE W6 the run key generated on the schematic window with the second session used last: said {[lindex $::t_key6 0]}, decks [lindex $::t_key6 1]"

  ## W7: A SESSION OF ANOTHER BENCH, ONE WITH A BLOCK, its own run directory (the third
  ## pass). The same entries of its window, the same refusals; the campaign of the
  ## first bench ends with its three points and no other deck.
  library_new_view glib bench2 ngspice_state1 ngspice_state1
  set gkey3 [ase::session_key glib bench2 ngspice_state1]
  ase::session_open $gkey3 [file normalize [xschem cellview_path glib/bench2 ngspice_state1]]
  set GRUN7 [t_newdir grun7]
  set st3 [ase::session_state $gkey3]
  dict set st3 rundir $GRUN7
  dict set st3 analyses {{type op enabled 1}}
  dict set st3 sim_entry {name camp1939}
  dict set st3 sweep [t_axis {5 6}]
  ase::session_update $gkey3 $st3
  t_wr [file join $GRUN7 bench2.spice] $NL
  ase::open_state glib bench2 ngspice_state1
  update
  set gtop3 [ase::ui::window_for $gkey3]
  ase::ui::campaign_dialog $gkey3
  t_until [list winfo ismapped $gtop3.camp] 8000
  t_bench $GRUN [t_axis {1 2 3}]
  t_open
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  t_at_point2 3 {
    global gtop gkey gtop3 gkey3
    set o [t_other $gkey3 $gtop3]
    lappend o [t_says $gkey $gtop]
    return $o
  }
  set w7 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w7v {} ; catch {set w7v [list [dict get $w7 status] [dict get $w7 ran]]}
  check "W7 a session of ANOTHER bench (one with a block, its own run directory), while\
 the first bench's campaign of three points runs: its Netlist and Run, Netlist >\
 Recreate and Run from its menu, its form's Run Campaign and a script's netlist and run\
 of its state are each refused in its own window with the sentence that names the\
 session whose campaign runs; the campaign ends with its three points and no other\
 deck, and that window's line is taken down" \
    [list $::t_pressed $w7v [t_tally] \
          [list [$gtop3.status.stat cget -text] [expr {[winfo exists $gtop3.why] ? [$gtop3.why cget -text] : {}}]] $::t_bg] \
    [list [concat [t_other_exp $WHO] [list {{Status: Running} {}}]] {done 3} {3 0} {{Status: Ready} {}} {}]
  catch {ase::ui::camp_cancel $gkey3}

  ## W9 (the join of the fifth round, second pass): WHAT THE OTHER SESSION'S BAR SHOWED
  ## COMES BACK WHEN THE CAMPAIGN ENDS. The second session's bar as the end of a
  ## failed run of its own leaves it (Error on red), with a sentence another door
  ## left, as a good run leaves it (Ready on green), and with nothing run. Its
  ## Netlist and Run is refused while the first session's campaign runs; the
  ## campaign ends: the word, the colour and the line it had are back. It read
  ## the resting Ready every time: the word of the failed run was gone.
  set w9 {}
  set W9LINE "ase: the sentence another door left in the second session's window"
  foreach w9state {fail line ok idle} {
    switch -- $w9state {
      fail { ase::ui::set_status $gkey2 fail }
      line { ase::ui::set_status $gkey2 idle ; ase::ui::door_refused $gkey2 $W9LINE }
      ok { ase::ui::set_status $gkey2 ok }
      idle { ase::ui::set_status $gkey2 idle }
    }
    update
    set w9was [list [$gtop2.status.stat cget -text] [$gtop2.status.stat cget -background] [lindex [t_says $gkey2 $gtop2] 1]]
    t_bench $GRUN [t_axis {1 2 3}]
    t_open
    t_wr $SLOWF 1
    catch {file delete $TALLY}
    t_at_point2 3 {
      global gtop2 gkey2
      t_menu $gtop2 [ase::ui::lbl_netlist_and_run]
      set s [t_says $gkey2 $gtop2]
      return [list [lindex $s 0] [string match {ase: a campaign of another session*} [lindex $s 1]]]
    }
    t_ans ase::ui::camp_run $gkey
    update
    catch {file delete $SLOWF}
    set w9now [list [$gtop2.status.stat cget -text] [$gtop2.status.stat cget -background] [lindex [t_says $gkey2 $gtop2] 1]]
    lappend w9 [list $w9state $::t_pressed [expr {$w9now eq $w9was}] [lrange $w9now 0 1]]
  }
  check "W9 the second session's bar reads Error on red after a failed run of its own, its\
 Netlist and Run is refused while the first session's campaign runs (Error, the campaign's\
 sentence), the campaign ends: Error on red again, not Ready; with a sentence another\
 door had left there, that sentence is back under its Error; after a good run, Ready on\
 green; with nothing run, the resting Ready as before" \
    $w9 [list {fail {{Status: Error} 1} 1 {{Status: Error} red}} {line {{Status: Error} 1} 1 {{Status: Error} red}} \
              {ok {{Status: Error} 1} 1 {{Status: Ready} Green}} \
              [list idle {{Status: Error} 1} 1 [list {Status: Ready} $::ase::ui::idlebg($gkey2)]]]
  ase::ui::set_status $gkey2 idle

  ## W8: THE SESSION WINDOW CLOSED DURING ITS CAMPAIGN AND OPENED AGAIN (the third pass;
  ## the second reader's M4). Cancel on the form at a point (a stop is asked for), the
  ## session window closed, the session opened again from its state view: its Netlist
  ## and Run is refused with the sentence that names Stop, and its form, picked from
  ## the menu, has the campaign: the point that runs, `stop asked`, Run Campaign
  ## greyed, Stop live. The stop is not taken back: the campaign stops after that
  ## point, and its end raises nothing. (Last row: the session window is a new one.)
  t_bench $GRUN [t_axis {1 2 3 4}]
  t_open
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  t_at_point2 4 {
    global gtop gkey gw gtop2 gkey2
    set o {}
    t_click $gw.btns.cancel
    ase::ui::close $gkey ; update
    lappend o [winfo exists $gw]
    ## with the campaign's session window closed there is no Stop to press: another
    ## session's refusal says to wait and names none
    t_menu $gtop2 [ase::ui::lbl_netlist_and_run] ; lappend o [lindex [t_says $gkey2 $gtop2] 1]
    ase::open_state glib bench ngspice_state1 ; update
    set gtop [ase::ui::window_for $gkey] ; set gw $gtop.camp
    t_until [list winfo ismapped $gtop] 8000
    t_menu $gtop [ase::ui::lbl_netlist_and_run] ; lappend o [t_says $gkey $gtop]
    t_menu $gtop [ase::ui::lbl_camp_menu]
    t_until [list winfo ismapped $gw] 8000 ; update
    lappend o [t_form]
    return $o
  }
  set w8 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w8v {} ; catch {set w8v [list [dict get $w8 status] [expr {[dict get $w8 ran] < 4}]]}
  set w8ran 4 ; catch {set w8ran [dict get $w8 ran]}
  set w8x {} ; foreach r [t_index $GRUN] { lappend w8x [lindex $r 2] }
  check "W8 Cancel clicked on the form while a campaign of four points runs, the session\
 window closed (another session's refusal then names no Stop) and the session opened\
 again: its Netlist and Run is refused with the sentence that names Stop in Simulation >\
 Campaign…, and that form, picked from the\
 menu, shows the point that runs, `stop asked`, Run Campaign greyed and Stop live; the\
 campaign stops after that point (the stop is not taken back), the points after it\
 have - as exit code, and the campaign's end raises no error" \
    [list $::t_pressed $w8v [lsort -unique [lrange $w8x $w8ran end]] [string match RAISED* $w8] $::t_bg] \
    [list [list 0 "ase: $WHO Netlist and Run starts nothing now: wait for it to end, then press Netlist and Run again" \
                [list {Status: Error} $S_RUN] [list "$W2RUN   stop asked" disabled normal]] {stopped 1} - 0 {}]
  catch {ase::ui::camp_cancel $gkey2}
  catch {ase::ui::camp_cancel $gkey}
}

} err]} {
  check "X0 the suite ran to its end" "RAISED:$err\n[string range $::errorInfo 0 900]" {}
}
t_finish
