# test_ase_campaign_supply_line_1967.tcl -- issue 1967: the sentence about the
# supply of a co-simulation's default bridges goes up over the status bar of the
# ASE-L session window for a campaign's points and for a point run again too.
#
# The user's answer of 7 December 2026: "The line goes up for a campaign's
# points and for `Re-run Point` too".
#
#   SP  both arms: what the session window asks (ase::cosim_supply_why) after a
#       campaign and after a point run again, started for that session, on a
#       bench whose co-simulation got the default bridges at 1.8 V in the place
#       of a design variable VDD of '3.3V'; a plain VDD; a script's campaign
#       of a state no session holds.
#   SW  on a display: the session window and its Campaign form. `Run Campaign`
#       as the first thing the window runs: the line over the status bar while
#       the first point runs and when the campaign has ended, with the status
#       word of the run; the form's own note; a point run again after the text
#       was typed back. `skip:` without a display.
#
# The simulator is a stand-in script; every wait is a poll with a bound.
set ::autosave_backup 0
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
set scratch [test_scratch campsupply1967]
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
echo CAMP1967-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF @SLOWRUN@ $SLOWRUN \
                    @MEASV@ $MEASV @ERRD@ $ERRD] $STUB] 0755
catch {ase::sim_register camp1967 [file join $BIN campsim]}
catch {ase::sim_select camp1967}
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
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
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
  dict set st sim_entry {name camp1967}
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
## of what was echoed, the lines that say a failure or a stop, the run directory as <RUN>
proc t_said {rundir} {
  set o {}
  foreach l $::t_echo {
    if {[string match {*fail*} $l] || [string match {*stopped*} $l]
        || [string match {ase: simulation finished*} $l]} {
      lappend o [string map [list $rundir <RUN>] $l]
    }
  }
  return $o
}
## the comment lines of the index file ON DISK that name stopped points
proc t_index_stopline {rundir} {
  set o {}
  foreach l [split [t_rd [file join $rundir campaign index.tsv]] "\n"] {
    if {[string match {#*stopped*} $l]} { lappend o $l }
  }
  return $o
}
## columns shard, exit, raw and the measurement of every row of the index on disk
proc t_cols {rundir} {
  set o {}
  foreach r [t_index $rundir] { lappend o [list [lindex $r 0] [lindex $r 2] [lindex $r 3] [lindex $r 4]] }
  return $o
}
## runs `script` once, when the simulator of point `k` (1-based) of the campaign
## under way runs. On code that cannot say which simulator runs, when the stand-in
## was handed that point's deck.
proc t_when_point {k script} {
  set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
  proc ::t_press {} [string map [list @K@ $k @SCRIPT@ $script] {
    if {$::t_pressed ne {}} { return }
    set ok [expr {[lindex [t_tally] 0] >= @K@}]
    if {$ok && ![catch {ase::campaign_under_way} u]} {
      set ok [expr {$u ne {} && [dict get $u at] == @K@ - 1 && [dict get $u sim]}]
    }
    if {$ok} {
      set ::t_pressed [t_ans apply {{} {@SCRIPT@}}]
      if {$::t_pressed eq {}} { set ::t_pressed NOTHING }
      return
    }
    if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press }
  }]
  after 30 ::t_press
}
## the last line of a point's log ON DISK, its seconds left out
proc t_foot {rundir sid} {
  set t [string trimright [t_rd [file join $rundir campaign $sid bench_ase.log]] "\n"]
  set l [lindex [split $t "\n"] end]
  regsub {after [0-9.]+ s} $l {after T s} l
  return $l
}
proc t_res {r} {
  set o {}
  foreach k {status ran of stopped} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
set SIM ngspice
## a netlist with one co-simulation model
set CNL "* issue 1967\nvdd vdd 0 dc 1.8\na1 \[ a \] \[ q \] counter\nr1 a 0 1k\n.model counter d_cosim simulation=\"./counter.so\" delay=0\n.GLOBAL GND\n.end\n"
set SVAR "ASE: the design variable VDD holds '3.3V', which cannot be read as a plain number, so the default bridge models of the co-simulation use 1.8 V. Give VDD a plain number such as 3.3 (Variables > Edit…)."
## the session's bench: a campaign of two points over the temperature, the
## co-simulation never built, `vdd` in its design variable VDD
proc t_cosim {rundir vdd {axes {{kind temp values {27 50}}}}} {
  global gkey
  set st [t_bench $rundir [dict create enabled 1 axes $axes] {}]
  dict set st cosim [dict create build never trace 0 attach 0]
  dict set st variables [list [dict create name VDD value $vdd]]
  ase::session_update $gkey $st
  return $st
}
proc why {} { global gkey ; return [t_ans ase::cosim_supply_why $gkey] }
proc t_get {d k} { if {[catch {dict get $d $k} v]} { return "NOKEY:$d" } ; return $v }

## ── SP: WHAT THE SESSION WINDOW ASKS ───────────────────────────────────────────
set R1 [t_newdir r1]
set st [t_cosim $R1 3.3V]
set w0 [why]
set r1 [t_ans ase::campaign_run $SIM $st $CNL {} $gkey]
check "SP1 a campaign started for a session, on a bench whose design variable VDD holds '3.3V': nothing stood before; its two points ran, and the supply's sentence now stands for that session" \
  [list $w0 [t_get $r1 status] [t_get $r1 ran] [why]] [list {} done 2 $SVAR]
set st [t_cosim $R1 3.3]
set w2 [why]
set r2 [t_ans ase::campaign_run $SIM $st $CNL {} $gkey]
check "SP2 VDD typed as the plain number 3.3: the sentence ends at once, and a campaign on that bench says nothing" \
  [list $w2 [t_get $r2 status] [why]] [list {} done {}]
set st [t_cosim $R1 3.3V]
set w3 [why]
set r3 [t_ans ase::campaign_rerun $SIM $st $CNL 0 $gkey]
check "SP3 '3.3V' typed back: nothing comes back by itself; one point run again for the session: the sentence stands again" \
  [list $w3 [t_get $r3 status] [why]] [list {} done $SVAR]
## another text, asked about (as the window asks at every change): the record ends
t_cosim $R1 5V ; why
set st [t_cosim $R1 3.3V]
set w4 [why]
set st4 $st
dict set st4 rundir [t_newdir r4]
set r4 [t_ans ase::campaign_run $SIM $st4 $CNL]
set w4b [why]
set r4c [t_ans ase::campaign_run $SIM $st $CNL]
check "SP4 a script's campaign of a state no session holds (another run directory): it runs and no session is told; a script's campaign of the very state the session holds is that session's, and it is told" \
  [list $w4 [t_get $r4 status] $w4b [t_get $r4c status] [why]] [list {} done {} done $SVAR]
t_cosim $R1 5V ; why
## the second pass: THE AXIS IS THE SUPPLY. The line is about the decks: the point
## that ran last used the default bridges at 1.8 V, so the sentence stands, in that
## point's words and with the axis as the place of the cure
set VAX [list {kind var name VDD values {3.3V 2.5V}}]
set st [t_cosim $R1 3.3V $VAX]
set w5 [why]
set r5 [t_ans ase::campaign_run $SIM $st $CNL {} $gkey]
set w5b [why]
check "SP5 a campaign whose axis is the design variable VDD, with '3.3V' and '2.5V': after it the sentence stands, names the last point's '2.5V' and the 1.8 V, and says to write plain numbers in the axis, and no cure that does not work for that point (Variables > Edit...)" \
  [list $w5 [t_get $r5 status] [string match "*VDD holds '2.5V'*use 1.8 V*" $w5b] \
        [string match "*campaign axis*Simulation > Campaign*" $w5b] \
        [string match "*Variables > Edit*" $w5b]] [list {} done 1 1 0]
## that cure followed: plain numbers in the axis
set st [t_cosim $R1 3.3V [list {kind var name VDD values {3.3 2.5}}]]
set r5c [t_ans ase::campaign_run $SIM $st $CNL {} $gkey]
check "SP6 the same axis with the plain numbers 3.3 and 2.5: the decks say nothing and the sentence is gone" \
  [list [t_get $r5c status] [why]] [list done {}]
t_cosim $R1 5V ; why

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: SW1 SW2 SW3 SW5 SW4 the line over the status bar of the session window for a campaign's points and a point run again (no DISPLAY)"
} else {
  set GRUN [t_newdir grun]
  set st [t_cosim $GRUN 3.3V]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  catch {ase::ui::camp_cancel $gkey}
  ase::ui::campaign_dialog $gkey
  t_until [list winfo ismapped $gw] 8000
  update
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  ## the sheet's netlist is the co-simulation's (the bench's sheet has no such model)
  set nlargs [info args ase::ui::camp_netlist_text]
  set nlbody [info body ase::ui::camp_netlist_text]
  proc ase::ui::camp_netlist_text {args} { return $::CNL }
  ## the line over the status bar as it is drawn (nothing when it is not up), and
  ## the status word
  proc t_line {} {
    global gtop
    update
    set l $gtop.why
    if {![winfo exists $l] || ![winfo ismapped $l]} { return {} }
    return [$l cget -text]
  }
  proc t_stat {} { global gtop ; return [$gtop.status.stat cget -text] }
  set sw0 [list [t_line] [t_stat]]
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 1 { return [list [t_line] [t_stat]] }
  set sw1 [t_ans ase::ui::camp_run $gkey] ; update
  catch {file delete $SLOWF}
  check "SW1 Run Campaign as the first thing the session window runs: no line before; while the first point runs the supply's sentence is over the status bar with `Status: Running`; when the campaign has ended it still stands, with the run's `Status: Ready`" \
    [list $sw0 $::t_pressed [$gw.btns2.prog cget -text] [list [t_line] [t_stat]]] \
    [list {{} {Status: Ready}} [list $SVAR {Status: Running}] "2 of 2 done — 2 ran, 0 failed" [list $SVAR {Status: Ready}]]
  check "SW2 the Campaign form's own note does not repeat the sentence (it is the session window's line)" \
    [string match *co-simulation* [$gw.note cget -text]] 0
  ## the cure followed and taken back, as the forms do it, then one point again
  t_cosim $GRUN 3.3 ; catch {ase::ui::nocards_again $gkey}
  set sw3a [t_line]
  set st [t_cosim $GRUN 3.3V] ; catch {ase::ui::nocards_again $gkey}
  set sw3b [t_line]
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 1 { return [t_line] }
  set sw3 [t_ans ase::campaign_rerun $SIM $st $CNL 0 $gkey] ; update
  catch {file delete $SLOWF}
  check "SW3 VDD typed as 3.3: the line goes; '3.3V' typed back: it does not come back; the first point run again: the line is up while that point runs, and stands afterwards" \
    [list $sw3a $sw3b $::t_pressed [t_get $sw3 status] [t_line]] [list {} {} $SVAR done $SVAR]
  ## the second pass: the axis is the supply
  set st [t_cosim $GRUN 3.3V $VAX]
  catch {ase::ui::camp_cancel $gkey}
  ase::ui::campaign_dialog $gkey
  t_until [list winfo ismapped $gw] 8000
  update
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 2 { return [list [string match "*VDD holds '2.5V'*" [t_line]] [t_stat]] }
  set sw5 [t_ans ase::ui::camp_run $gkey] ; update
  catch {file delete $SLOWF}
  check "SW5 Run Campaign over an axis of VDD ('3.3V', '2.5V'): while the second point runs the line is up and names '2.5V'; when the campaign has ended it stands, with `Status: Ready`" \
    [list $::t_pressed [$gw.btns2.prog cget -text] [string match "*VDD holds '2.5V'*campaign axis*" [t_line]] [t_stat]] \
    [list {1 {Status: Running}} "2 of 2 done \u2014 2 ran, 0 failed" 1 {Status: Ready}]
  proc ase::ui::camp_netlist_text $nlargs $nlbody
  check "SW4 nothing raised in the background" $::t_bg {}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
