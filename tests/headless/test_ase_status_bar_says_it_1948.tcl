## test_ase_status_bar_says_it_1948.tcl -- issue 1948, four things the ASE-L session
## window says over its status bar:
##   X. Tools > Export for Optimizer… asked during a run says its sentence over the
##      status bar too, the status left at `Running`;
##   F. the session window comes to the front again when it says a refusal;
##   T. an entry of issue 1933 that works after its refusal puts back what the bar
##      showed (a failed run still reads `Status: Error`);
##   D. a netlist into a run directory that cannot be written says what to do.
##
## Run:  tests/headless/run_suites.sh test_ase_status_bar_says_it_1948
##
## THE USER'S CHOICES (7 December 2026): "The sentence also over the status bar, the
## status left at `Running`"; "The ASE-L window comes to the front again when it says
## a refusal"; "The fourth round's entries put back what the bar showed, as this
## round's do"; "A sentence that says what to do. Make the run directory writable, or
## set another in Setup > `Run Directory…`".
##
## SECOND PASS (after the second reader, the same day): the sentence is said where a
## write FAILS and nothing is asked in advance (a Run that only rewrites the last
## run's files still runs: row E6); the siblings of the same cause (a read-only deck,
## a run directory that is a file or cannot be made, Display, `Re-run Point`: E7 to
## E10); a sentence that is not the entry's own is left with its word (T7, T8);
## Netlist and Run and Run asked during a run say it over the bar too (X6); the
## Simulation Log window is not brought forward (F7).
## THIRD PASS: a lift gives a line back only if its owner would still say it now
## (T9 to T12, the reader's four sequences).
##
## Rows D0 to D6 read the core's answer and run on both arms; every other row reads
## widgets on a display, and with none the suite prints one `skip:` line for them.
## The simulator is a stand-in script, so no row needs a simulator or a quiet machine.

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
set scratch [test_scratch statbar1948]
catch {test_sim_registry_isolate}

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
## what the Command window was told, as {text tag} pairs, since t_hear
set ::t_echo {}
proc t_hear {} { set ::t_echo {} }
proc t_heard {pat} {
  foreach a $::t_echo { if {[string match $pat [lindex $a 0]]} { return 1 } }
  return 0
}


if {[catch {

## ── THE STAND-IN SIMULATOR (as in test_ase_campaign_form_follows_1940) ───────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
## A run can be HELD: while the file `hold` is there the stand-in does not end (it
## writes `started` first), so a row acts during a run for as long as it needs and
## then takes the file away. No row waits a fixed time for a run. (The stand-in gives
## up by itself after two minutes, should a row die.)
set HOLDF [file join $scratch hold]
set STARTF [file join $scratch started]
## ...and it ends with the exit code the file `exitcode` names (a run that fails)
set EXITF [file join $scratch exitcode]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo SB1948-STUB-RAN
if [ -f @HOLDF@ ]; then
  echo started > @STARTF@
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.2; n=`expr $n + 1`; done
fi
if [ -f @EXITF@ ]; then exit `cat @EXITF@`; fi
exit 0
}
t_wr [file join $BIN campsim] [string map [list @RAW@ $RAWF @HOLDF@ $HOLDF @STARTF@ $STARTF @EXITF@ $EXITF] $STUB] 0755
catch {ase::sim_register sb1948 [file join $BIN campsim]}
catch {ase::sim_select sb1948}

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
set GRUN [file join $scratch grun]
file mkdir $GRUN
## the bench: a run directory, its analyses, a campaign
proc t_bench {rundir analyses sweep} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses $analyses
  dict set st sim_entry {name sb1948}
  dict set st sweep $sweep
  dict set st variables {{name myres value 1k}}
  dict set st outputs {}
  dict set st measurements {}
  ase::session_update $gkey $st
  return $st
}
set gst [t_bench $GRUN {{type op enabled 1}} {}]
proc t_sent {rd} {
  return "ase: the run directory [file normalize $rd] cannot be written: make it writable, or set another in Setup > Run Directory…"
}
proc t_sent_make {rd over} {
  return "ase: the run directory [file normalize $rd] is not there and cannot be made, because [file normalize $over] cannot be written: make that folder writable, or set another in Setup > Run Directory…"
}
set NL [file join $GRUN bench.spice]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui [file join $scratch glib bench schematic bench.sch] ; update } \
else { xschem load [file join $scratch glib bench schematic bench.sch] }

## ── D, THE CORE'S ANSWER (both arms) ─────────────────────────────────────────────
## D0: the run directory can be written: the netlist is written.
set d0 [t_ans ase::netlist $gst]
check "D0 a run directory that can be written: the netlist is written there" \
  [list $d0 [file isfile $NL]] [list $NL 1]
## D1: the card. The run directory cannot be written (its netlist of the last time
## is in it): the sentence, with both cures, and no system error passed through.
file attributes $GRUN -permissions 0555
set d1 [t_ans ase::netlist $gst]
check "D1 a netlist into a run directory that cannot be written: the sentence that\
 names both cures (it read: error deleting \".../bench.spice\": permission denied)" \
  $d1 "RAISED:[t_sent $GRUN]"
check "D1b ...and the netlist of the last time is still there, as it was" \
  [file isfile $NL] 1
## D2: the run directory is not there and cannot be made (the folder over it cannot
## be written): the same sentence.
set GSUB [file join $GRUN sub]
set st2 $gst ; dict set st2 rundir $GSUB
set d2 [t_ans ase::netlist $st2]
check "D2 a run directory that is not there and cannot be made: the sentence names\
 the folder to make writable (it read: can't create directory ...: permission denied)" \
  $d2 "RAISED:[t_sent_make $GSUB $GRUN]"
## D3: cure one, the directory made writable: the netlist is written.
file attributes $GRUN -permissions 0755
set d3 [t_ans ase::netlist $gst]
check "D3 the first cure the sentence names, the run directory made writable: the\
 netlist is written" [list $d3 [file isfile $NL]] [list $NL 1]
## D4: what must still pass. A netlist file that is read-only in a directory that
## can be written is replaced (it was before); a run directory not made yet under a
## folder that can be written is made.
file attributes $NL -permissions 0444
set d4 [list [t_ans ase::netlist $gst]]
set GNEW [file join $scratch gnew deeper]
set st4 $gst ; dict set st4 rundir $GNEW
lappend d4 [t_ans ase::netlist $st4] [file isdirectory $GNEW]
check "D4 not refused: a read-only netlist file in a run directory that can be\
 written, and a run directory that is not made yet where it can be made" \
  $d4 [list $NL [file join $GNEW bench.spice] 1]
## D5 (the second pass): nothing is tried in advance. The proc that tries whether a
## folder takes a new entry (it makes and removes one) is not called by a netlist
## that is written nor by one that is refused, and the first cut's question is gone.
rename ::ase::cap_dir_takes_entry ::ase::t_cap_real
set ::t_cap 0
proc ::ase::cap_dir_takes_entry {args} { incr ::t_cap ; return [uplevel 1 [linsert $args 0 ::ase::t_cap_real]] }
set d5 [list [expr {[t_ans ase::netlist $gst] eq $NL}]]
file attributes $GRUN -permissions 0555
lappend d5 [string match {RAISED:ase: the run directory*} [t_ans ase::netlist $gst]]
file attributes $GRUN -permissions 0755
lappend d5 $::t_cap [llength [info commands ::ase::rundir_unwritable_why]]
rename ::ase::cap_dir_takes_entry {}
rename ::ase::t_cap_real ::ase::cap_dir_takes_entry
check "D5 a netlist that is written and one that is refused try nothing in the run\
 directory beforehand (no folder made and removed there)" $d5 {1 1 0 0}
## D6: a run directory that is a file, and one under a file: the sentence names the file.
set AFILE [t_wr [file join $scratch afile] x]
set st6 $gst ; dict set st6 rundir $AFILE
set d6 [list [t_ans ase::netlist $st6]]
dict set st6 rundir [file join $AFILE sub]
lappend d6 [t_ans ase::netlist $st6]
check "D6 a run directory that is a file, and one under a file: the sentence names\
 the file to remove (it read: can't create directory ...: file already exists)" $d6 \
  [list "RAISED:ase: the run directory $AFILE is a file and not a folder: remove or rename that file, or set another in Setup > Run Directory…" \
        "RAISED:ase: the run directory [file join $AFILE sub] cannot be made, because $AFILE is a file and not a folder: remove or rename that file, or set another in Setup > Run Directory…"]

if {!$HAVEX} {
  puts "skip: X1 X2 X3 X4 X5 X6 F1 F2 F3 F4 F5 F6 F7 T1 T2 T3 T4 T5 T6 T7 T8 T9 T10 T11 T12 T13 E1 E2 E2n E2b E3 E4 E5 E6 E7 E8 E9 E10 the session window's status bar and its place among the windows on a display (no DISPLAY)"
} else {

rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
proc t_sc {} { global gtop ; update ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
## the sentence over the status bar as the user sees it: its text when it is on
## screen, inside the session window and wrapped to its width; `{}` with none
proc t_why {} {
  global gtop
  set w $gtop.why
  update
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
  set y0 [expr {[winfo rooty $w] - [winfo rooty $gtop]}]
  if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $gtop]} { return OUT-OF-VIEW }
  if {[winfo reqwidth $w] > [winfo width $gtop]} { return NOT-WRAPPED }
  return [$w cget -text]
}
proc t_run {} {
  global gkey
  ase::ui::do_run $gkey
  t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000
  t_until {expr {[ase::session_getattr $::gkey run_id {}] eq {}}} 20000
  update
}
proc t_hold {} {
  global gkey HOLDF STARTF
  catch {file delete $STARTF}
  t_wr $HOLDF x
  ase::ui::do_run $gkey
  set ok [t_until {file exists $::STARTF} 60000]
  t_until {expr {[$::gtop.status.stat cget -text] eq {Status: Running}}} 20000
  update
  return $ok
}
proc t_let_go {} {
  global HOLDF
  catch {file delete $HOLDF}
  t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000
  t_until {expr {[ase::session_getattr $::gkey run_id {}] eq {}}} 20000
  update
}
## the viewer a Display that worked has opened is closed again
proc t_close_view {} {
  update
  catch {if {[info exists ::viewdata_w] && [winfo exists $::viewdata_w]} { destroy $::viewdata_w }}
  update
}
## 1 when toplevel `a` stands over toplevel `b`. The window manager restacks when it
## gets to it: the order is read once it has been the same for 200 ms, with a bound.
proc t_over {a b} {
  set t0 [clock milliseconds] ; set last {} ; set since $t0
  while {[clock milliseconds] - $t0 < 4000} {
    update
    set now [wm stackorder .]
    if {$now ne $last} { set last $now ; set since [clock milliseconds] }
    if {[clock milliseconds] - $since >= 200} { break }
    after 20
  }
  return [wm stackorder $a isabove $b]
}
## a run on the netlist that is there, to its end
proc t_run_existing {} {
  global gkey
  ase::ui::do_run_existing $gkey
  t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000
  t_until {expr {[ase::session_getattr $::gkey run_id {}] eq {}}} 20000
  update
}
set IDLE $::ase::ui::idlebg($gkey)
set ::t_dir {} ; set ::t_asked 0
catch {rename ::tk_chooseDirectory ::t_real_chooseDirectory}
proc ::tk_chooseDirectory {args} { incr ::t_asked ; return $::t_dir }
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
ase::ui::set_status $gkey idle
update

## ── E: THE RUN DIRECTORY THAT CANNOT BE WRITTEN, AT THE ENTRIES OF THE WINDOW ────
## E1: the card. Simulation > Netlist > Recreate.
file attributes $NL -permissions 0644
set SENT [t_sent $GRUN]
file attributes $GRUN -permissions 0555
t_hear
ase::ui::do_netlist_recreate $gkey
set e1 [list [t_sc] [expr {[t_why] eq $SENT}] [t_heard $SENT] [t_heard {error deleting*}]]
puts "say: Recreate -> [t_sc] {[t_why]}"
check "E1 Netlist > Recreate into a run directory that cannot be written: Status:\
 Error and the sentence with both cures over the status bar, in view and wrapped,\
 and in the Command window; no `error deleting` anywhere" \
  $e1 {{{Status: Error} red} 1 1 0}
## E2: the entries beside it that write into the run directory say the same
## sentence: Netlist and Run, Run (on the netlist that is there), Run Campaign.
catch {ase::ui::camp_cancel $gkey}
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gtop.camp] 8000
set ::ase::ui::dlg($gkey,camp,axes) [list {kind var name myres values {1k 2k}}]
ase::ui::camp_sync $gkey
update
set e2 {}
foreach {nm cmd} {
  {Netlist and Run} {ase::ui::do_run $gkey}
  {Run}             {ase::ui::do_run_existing $gkey}
  {Run Campaign}    {ase::ui::camp_run $gkey}
} {
  ase::ui::set_status $gkey idle
  t_hear
  catch $cmd r
  puts "say: $nm -> [t_sc] {[t_why]} heard {[lindex $::t_echo end]}"
  lappend e2 [list $nm [t_sc] [expr {[t_why] eq $SENT}] [t_heard $SENT] [t_heard {*permission denied*}] \
                [ase::ui::run_busy $gkey]]
}
set e2n [expr {$SENT in [split [$gtop.camp.note cget -text] "\n"] || [$gtop.camp.note cget -text] eq $SENT}]
catch {ase::ui::camp_cancel $gkey}
check "E2n ...and Run Campaign says it in the note of its form too" $e2n 1
check "E2 Netlist and Run, Run and Run Campaign into that run directory: the same\
 sentence over the status bar and in the Command window, no `permission denied`,\
 nothing started" \
  $e2 {{{Netlist and Run} {{Status: Error} red} 1 1 0 {}} {Run {{Status: Error} red} 1 1 0 {}} {{Run Campaign} {{Status: Error} red} 1 1 0 {}}}
## E2b: what does not write there is not refused: Export for Optimizer (it writes
## into its own folder) and Netlist > Display (it reads) work as before.
ase::ui::set_status $gkey idle
set ::t_dir [file join $scratch expd]
ase::ui::optexport $gkey
set e2b [list [file isfile [file join $::t_dir README.txt]] [t_sc] [t_why]]
ase::ui::view_netlist $gkey
update
lappend e2b [expr {[info exists ::viewdata_w] && [winfo exists $::viewdata_w]}] [t_sc] [t_why]
t_close_view
check "E2b with that run directory, Export for Optimizer into another folder writes\
 and Netlist > Display shows the deck: neither is refused, the bar is left" \
  $e2b [list 1 [list {Status: Ready} $IDLE] {} 1 [list {Status: Ready} $IDLE] {}]
## E3: cure one. The directory made writable: Recreate writes, the sentence goes
## and the bar reads what it read before the refusal.
ase::ui::set_status $gkey idle
ase::ui::do_netlist_recreate $gkey
set e3 [list [expr {[t_why] eq $SENT}]]
file attributes $GRUN -permissions 0755
set e3r [ase::ui::do_netlist_recreate $gkey]
lappend e3 $e3r [t_sc] [t_why]
check "E3 the first cure, the run directory made writable: Recreate writes the\
 netlist, the sentence goes and the bar reads the Ready it read before" \
  $e3 [list 1 $NL [list {Status: Ready} $IDLE] {}]
## E4: cure two. Another run directory set in Setup > Run Directory…, typed in its
## form and OK pressed: Recreate writes there.
file attributes $GRUN -permissions 0555
ase::ui::do_netlist_recreate $gkey
set e4 [list [expr {[t_why] eq $SENT}]]
set GRUN2 [file join $scratch grun2]
set rdw [ase::ui::rundir_dialog $gkey]
update
$rdw.path delete 0 end
$rdw.path insert 0 $GRUN2
ase::ui::rundir_ok $gkey
update
set e4r [ase::ui::do_netlist_recreate $gkey]
lappend e4 $e4r [t_sc] [t_why] [winfo exists $gtop.rundir]
check "E4 the second cure, another run directory typed in Setup > Run Directory…\
 and OK: Recreate writes the netlist there and the sentence goes" \
  $e4 [list 1 [file join $GRUN2 bench.spice] [list {Status: Ready} $IDLE] {} 0]
file attributes $GRUN -permissions 0755
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
ase::ui::set_status $gkey idle
update
## E5: the refusal leaves the sheet as it was: an edit not saved (a wire drawn) is
## still on the sheet, the sheet still says it has unsaved edits, no file is made
## beside the cell, and one undo takes the wire away as before.
set cdir [file join $scratch glib bench schematic]
set w0 [xschem get wires]
xschem wire 400 -400 500 -400
update
set files0 [lsort [glob -nocomplain -tails -directory $cdir *]]
set e5 [list [expr {[xschem get wires] - $w0}] [xschem get modified]]
file attributes $GRUN -permissions 0555
ase::ui::do_netlist_recreate $gkey
lappend e5 [expr {[t_why] eq $SENT}] [expr {[xschem get wires] - $w0}] [xschem get modified] \
           [expr {[lsort [glob -nocomplain -tails -directory $cdir *]] eq $files0}]
file attributes $GRUN -permissions 0755
xschem undo
lappend e5 [expr {[xschem get wires] - $w0}]
xschem set modified 0
check "E5 the refusal with an edit not saved on the sheet: the wire is still there,\
 the sheet still has unsaved edits, no file is made beside the cell, and one undo\
 takes the wire away" $e5 {1 1 1 1 1 1 0}
ase::ui::do_netlist_recreate $gkey
ase::ui::set_status $gkey idle
update

## E6 (the second pass, the reader's H1; ISSUE 1968 TURNS IT ROUND). A run directory
## made read-only with the files of its last run still writable: Simulation > Run
## ran to a green Ready there and appended its plots to the old results file, which
## it could not delete. The user's choice of 7 December 2026 for exactly this case:
## that Run is refused with the sentence, as Recreate is (rows C1 and W2 of
## test_ase_run_writes_and_deletes_1968 read the results file).
set GH [file join $scratch ghold]
file mkdir $GH
set gst [t_bench $GH {{type op enabled 1}} {}]
ase::ui::populate $gkey
t_run
set e6 [list [t_sc]]
file attributes $GH -permissions 0555
t_hear
t_run_existing
lappend e6 [t_sc] [t_why] [t_heard {ase: simulation finished (exit 0)*}] [t_heard {*cannot be written*}]
ase::ui::do_netlist_recreate $gkey
lappend e6 [t_sc] [expr {[t_why] eq [t_sent $GH]}]
file attributes $GH -permissions 0755
check "E6 a run directory made read-only, the files of its last run writable: Run\
 is refused with the sentence over the status bar (issue 1968), no run made;\
 Recreate there says the sentence" \
  $e6 [list {{Status: Ready} Green} {{Status: Error} red} [t_sent $GH] 0 1 {{Status: Error} red} 1]
## E7 (L1): the deck of the last run is read-only in a run directory that can be
## written. Run says which file and both cures; each cure followed.
ase::ui::do_netlist_recreate $gkey
ase::ui::set_status $gkey idle
set DECK [file join $GH bench_ase.spice]
file attributes $DECK -permissions 0444
set RO "ase: $DECK cannot be written, the file is read-only: make it writable or delete it, or set another in Setup > Run Directory…"
t_hear
ase::ui::do_run_existing $gkey
set e7 [list [t_sc] [expr {[t_why] eq $RO}] [t_heard $RO] [t_heard {couldn't open*}]]
file attributes $DECK -permissions 0644
t_run_existing
lappend e7 [t_sc] [t_why]
file attributes $DECK -permissions 0444
ase::ui::do_run_existing $gkey
lappend e7 [expr {[t_why] eq $RO}]
file delete -force $DECK
t_run_existing
lappend e7 [t_sc] [t_why]
check "E7 a read-only deck file in a run directory that can be written: Run says the\
 file and the cures over the status bar and in the Command window, no `couldn't\
 open`; the file made writable: Run runs; read-only again and deleted: Run runs" \
  $e7 {{{Status: Error} red} 1 1 0 {{Status: Ready} Green} {} 1 {{Status: Ready} Green} {}}
## E8 (L2): the run directory is a file. Recreate names the file; the file removed:
## Recreate makes the directory and writes.
ase::ui::set_status $gkey idle
set GF [file join $scratch gfile]
t_wr $GF x
set gst [t_bench $GF {{type op enabled 1}} {}]
ase::ui::populate $gkey
set FS "ase: the run directory $GF is a file and not a folder: remove or rename that file, or set another in Setup > Run Directory…"
ase::ui::do_netlist_recreate $gkey
set e8 [list [t_sc] [expr {[t_why] eq $FS}]]
file delete -force $GF
set e8r [ase::ui::do_netlist_recreate $gkey]
lappend e8 $e8r [t_sc] [t_why]
check "E8 a run directory that is a file: Recreate says so and names the cure; the\
 file removed: Recreate makes the directory, writes, and the sentence goes" \
  $e8 [list {{Status: Error} red} 1 [file join $GF bench.spice] [list {Status: Ready} $IDLE] {}]
## E9 (M2): Netlist > Display with a run directory that is not there and cannot be
## made raised the system's error out of the entry. It says the sentence; the folder
## made writable: Display goes on to its own next answer (no netlist yet).
set GP [file join $scratch gpar]
file mkdir $GP
file attributes $GP -permissions 0555
set gst [t_bench [file join $GP sub] {{type op enabled 1}} {}]
ase::ui::populate $gkey
ase::ui::set_status $gkey idle
set e9 [list [catch {ase::ui::view_netlist $gkey} e9r]]
t_close_view
lappend e9 [t_sc] [expr {[t_why] eq [t_sent_make [file join $GP sub] $GP]}]
file attributes $GP -permissions 0755
ase::ui::view_netlist $gkey
t_close_view
lappend e9 [string match {ase: no netlist yet:*} [t_why]] [file isdirectory [file join $GP sub]]
ase::ui::do_netlist_recreate $gkey
lappend e9 [t_sc] [t_why]
check "E9 Netlist > Display, the run directory not there and the folder over it\
 read-only: no error out of the entry, the sentence over the status bar; that\
 folder made writable: Display answers `no netlist yet`, and Recreate writes" \
  $e9 [list 0 {{Status: Error} red} 1 1 1 [list {Status: Ready} $IDLE] {}]
## E10 (M3): `Re-run Point` into a run directory that cannot be written says the
## sentence above the table of Campaign Results too, where the button is.
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
ase::ui::set_status $gkey idle
catch {ase::ui::camp_cancel $gkey}
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gtop.camp] 8000
set ::ase::ui::dlg($gkey,camp,axes) [list {kind var name myres values {1k 2k}}]
ase::ui::camp_sync $gkey
update
$gtop.camp.btns2.run invoke
t_until {expr {![info exists ::ase::ui::dlg($::gkey,camp,running)] || !$::ase::ui::dlg($::gkey,camp,running)}} 60000
update
$gtop.camp.btns2.res invoke
set rw $gtop.campres
t_until [list winfo ismapped $rw] 8000
update
$rw.tv selection set [lindex [$rw.tv children {}] 0]
update
set e10 [list [expr {[$rw.run cget -text] eq $SENT}]]
file attributes $GRUN -permissions 0555
$rw.btns.rerun invoke
update
lappend e10 [expr {[$rw.run cget -text] eq $SENT}] [winfo ismapped $rw.run] [expr {[t_why] eq $SENT}] [t_sc]
file attributes $GRUN -permissions 0755
$rw.btns.rerun invoke
t_until {expr {[ase::ui::run_busy $::gkey] eq {} && (![info exists ::ase::ui::dlg($::gkey,camp,running)] || !$::ase::ui::dlg($::gkey,camp,running))}} 60000
update
lappend e10 [expr {[$rw.run cget -text] eq $SENT}] [t_why]
catch {destroy $rw}
catch {ase::ui::camp_cancel $gkey}
check "E10 Re-run Point into a run directory that cannot be written: the sentence\
 on the line above the table of Campaign Results and over the session's status\
 bar; the directory made writable and Re-run Point pressed again: both lines free\
 of it" $e10 {0 1 1 1 {{Status: Error} red} 0 {}}
ase::ui::do_netlist_recreate $gkey
ase::ui::set_status $gkey idle
update

## ── T: AN ENTRY OF ISSUE 1933 THAT WORKS PUTS BACK WHAT THE BAR SHOWED ───────────
## a Display with no netlist to show is refused (its sentence names Recreate); a
## Recreate that works is the entry that lifts it
proc t_refuse_display {} {
  global gkey NL
  catch {file delete -force $NL}
  ase::ui::view_netlist $gkey
  t_close_view
  return [list [t_sc] [expr {[t_why] ne {}}]]
}
## T1: after a run that FAILED (the stand-in ends with exit code 1).
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
set t1 [list [t_sc] [t_why] [t_refuse_display]]
ase::ui::do_netlist_recreate $gkey
lappend t1 [t_sc] [t_why]
check "T1 a run that failed (Status: Error, red); Netlist > Display with no netlist:\
 its sentence; Netlist > Recreate, which works: the sentence goes and the bar reads\
 the failed run's Status: Error in red again (it read Status: Ready)" \
  $t1 {{{Status: Error} red} {} {{{Status: Error} red} 1} {{Status: Error} red} {}}
## T2: the card's own steps. The failed run's Error; Session > Design Window with
## the design's file gone from the library: its sentence; the file put back;
## Netlist > Display, which works.
set cdir [file join $scratch glib bench schematic]
file rename $cdir $cdir.away
ase::ui::design_window $gkey
set t2 [list [string match {ase: cannot find the schematic of this session's design*} [t_why]] [t_sc]]
file rename $cdir.away $cdir
ase::ui::view_netlist $gkey
t_close_view
lappend t2 [t_sc] [t_why]
check "T2 the failed run's Error; Session > Design Window with the design's file not\
 in its library: the sentence; the file put back and Netlist > Display, which\
 works: the bar reads the failed run's Status: Error in red, no sentence" \
  $t2 {1 {{Status: Error} red} {{Status: Error} red} {}}
## T3: a refusal of these entries, a Find in design that fails over it and one that
## answers: the entry's sentence is back (its cause holds); the entry then works:
## the failed run's word.
set t3 [list [t_refuse_display]]
set s3 [t_why]
t_ans ase::ui::var_find $gkey 0 no_such_variable
lappend t3 [string match {ase: Find in design*} [t_why]]
$gtop.body.vars.tv selection set 0
t_ans ase::ui::var_find $gkey
lappend t3 [expr {[t_why] eq $s3}] [t_sc]
ase::ui::do_netlist_recreate $gkey
lappend t3 [t_sc] [t_why]
check "T3 over the failed run: a Display refused, a Find in design that fails and\
 one that answers: the Display's sentence stands again; Recreate works: the\
 failed run's Status: Error in red, no sentence" \
  $t3 {{{{Status: Error} red} 1} 1 1 {{Status: Error} red} {{Status: Error} red} {}}
## T4: after a run that ended well (Status: Ready, green).
t_run
set t4 [list [t_sc] [t_refuse_display]]
ase::ui::do_netlist_recreate $gkey
lappend t4 [t_sc] [t_why]
check "T4 a run that ended well (Status: Ready, green); a Display refused and a\
 Recreate that works: the green Ready of the run again (it lost its colour)" \
  $t4 {{{Status: Ready} Green} {{{Status: Error} red} 1} {{Status: Ready} Green} {}}
## T5: nothing has run (the resting Ready): as before.
ase::ui::set_status $gkey idle
set t5 [list [t_sc] [t_refuse_display]]
ase::ui::do_netlist_recreate $gkey
lappend t5 [t_sc] [t_why]
check "T5 the resting Ready; a Display refused and a Recreate that works: the\
 resting Ready in its colour, as before" \
  $t5 [list [list {Status: Ready} $IDLE] {{{Status: Error} red} 1} [list {Status: Ready} $IDLE] {}]
## T6: a run under way; and a run that ENDS while the sentence stands takes it down
## and writes its own word: the entry that works afterwards touches nothing.
## ISSUE 1968: Recreate asked while the run goes on is refused with its own sentence;
## the Display's sentence that stood goes with its `Error`, as it did when Recreate
## worked there, so the word is the run's `Running` (the second pass).
set T6BUSY "ase: a simulation is running for bench_ase.raw, so no netlist can be written now: wait for it to end, or stop it (Simulation > Stop), then ask for the netlist again"
set t6 [list [t_hold] [t_sc] [t_refuse_display]]
ase::ui::do_netlist_recreate $gkey
lappend t6 [t_sc] [t_why] [expr {[ase::ui::run_busy $gkey] ne {}}]
lappend t6 [t_refuse_display]
t_let_go
lappend t6 [t_sc] [t_why]
ase::ui::do_netlist_recreate $gkey
lappend t6 [t_sc] [t_why]
check "T6 a run under way (Status: Running); a Display refused and a Recreate asked\
 during the run: refused with its sentence, Running again, the run still\
 going; a Display refused once more and the run ends over the sentence: the run's\
 own green Ready, no sentence, and a Recreate that works after it changes nothing" \
  $t6 [list 1 {{Status: Running} orange} {{{Status: Error} red} 1} {{Status: Running} orange} $T6BUSY 1 {{{Status: Error} red} 1} {{Status: Ready} Green} {} {{Status: Ready} Green} {}]

## T7 (the second pass, the reader's H2): A SENTENCE THAT IS NOT THE ENTRY'S OWN IS LEFT,
## WITH ITS WORD. A failed run; a Tran row with a negative stop time, refused at the
## run's door (issue 1941: that sentence stands until the row is cured); Display,
## which works: the bar is as it was. Then a Display that is refused over it and a
## Recreate that works: the gate's sentence and its word are back.
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
set gst [t_bench $GRUN {{type tran enabled 1 stop -1 step 10n}} {}]
ase::ui::populate $gkey
update
ase::ui::do_run $gkey
set KEPT [t_why]
set t7 [list [t_sc] [string match {Not run: the tran analysis*} $KEPT]]
ase::ui::view_netlist $gkey
t_close_view
lappend t7 [t_sc] [expr {[t_why] eq $KEPT}]
lappend t7 [t_refuse_display]
ase::ui::do_netlist_recreate $gkey
lappend t7 [t_sc] [expr {[t_why] eq $KEPT}]
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
t_run
lappend t7 [t_sc] [t_why]
check "T7 a failed run, then a Tran row with stop -1 refused at the run's door (its\
 sentence, Status: Error); Display, which works: Error and that sentence still (it\
 read Status: Ready, the sentence gone); a Display refused over it and a Recreate\
 that works: Error and that sentence again; the row cured and a good run: its\
 green Ready, no sentence" \
  $t7 {{{Status: Error} red} 1 {{Status: Error} red} 1 {{{Status: Error} red} 1} {{Status: Error} red} 1 {{Status: Ready} Green} {}}
## T8 (L3): Session > Design Window refused, the file put back, Design Window pressed
## again: it works and takes its own sentence down; the failed run's word is back.
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
file rename $cdir $cdir.away
ase::ui::design_window $gkey
set t8 [list [string match {ase: cannot find the schematic of this session's design*} [t_why]] [t_sc]]
file rename $cdir.away $cdir
set t8r [ase::ui::design_window $gkey]
lappend t8 $t8r [t_sc] [t_why]
check "T8 a failed run; Session > Design Window refused (the design's file gone); the\
 file put back and Design Window pressed again: it works, its sentence goes and\
 the bar reads the failed run's Status: Error in red (the sentence stayed)" \
  $t8 {1 {{Status: Error} red} 1 {{Status: Error} red} {}}
t_run

## T9 to T12 (the third pass, the reader's S): NOTHING COMES BACK WHOSE CAUSE IS GONE. A
## lift gives back the line that stood under its sentence only if the one who put
## that line up would still say it now.
## T9: a failed run; the Tran row refused at the run's door (K); a Display refused
## over it; the row cured as OK of Analyses > Choose… does (it asks
## ase::ui::kept_lift); Recreate, which works: K is not back over a correct row.
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
set gst [t_bench $GRUN {{type tran enabled 1 stop -1 step 10n}} {}]
ase::ui::populate $gkey
update
ase::ui::do_run $gkey
set t9 [list [string match {Not run: the tran analysis*} [t_why]] [lindex [t_refuse_display] 1]]
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
update
ase::ui::kept_lift $gkey
ase::ui::do_netlist_recreate $gkey
lappend t9 [lindex [t_sc] 0] [t_why]
ase::ui::view_netlist $gkey
t_close_view
lappend t9 [lindex [t_sc] 0] [t_why]
check "T9 a failed run; a Tran row with stop -1 refused at the run's door; a Display\
 refused over that sentence; the row cured as the form's OK does; Recreate, which\
 works: the failed run's Error and NO sentence (the Tran sentence came back over\
 a correct row); a Display that works: the same" \
  $t9 {1 1 {Status: Error} {} {Status: Error} {}}
## T10: a failed run; a Find in design that fails (F); Session > Design Window refused
## over it; a Find that answers; the file put back; Design Window, which works.
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
t_ans ase::ui::var_find $gkey 0 no_such_variable
set t10 [list [string match {ase: Find in design*} [t_why]]]
file rename $cdir $cdir.away
ase::ui::design_window $gkey
lappend t10 [string match {ase: cannot find the schematic*} [t_why]]
file rename $cdir.away $cdir
$gtop.body.vars.tv selection set 0
t_ans ase::ui::var_find $gkey
lappend t10 [string match {ase: cannot find the schematic*} [t_why]]
ase::ui::design_window $gkey
lappend t10 [t_sc] [t_why]
check "T10 a failed run; a Find that fails; Design Window refused over it; the file\
 back and a Find that answers (the Design Window's sentence stays); Design\
 Window works: the failed run's Error in red and NO sentence (the Find's failure\
 came back after a Find that had answered)" \
  $t10 {1 1 1 {{Status: Error} red} {}}
## T11: the same with Export for Optimizer: refused, Design Window refused over it,
## an Export that writes, Design Window works.
set ::t_dir $GRUN
ase::ui::optexport $gkey
set t11 [list [string match {ase: Export for Optimizer:*} [t_why]]]
file rename $cdir $cdir.away
ase::ui::design_window $gkey
lappend t11 [string match {ase: cannot find the schematic*} [t_why]]
file rename $cdir.away $cdir
set ::t_dir [file join $scratch expt11]
ase::ui::optexport $gkey
lappend t11 [file isdirectory $::t_dir]
ase::ui::design_window $gkey
lappend t11 [t_sc] [t_why]
check "T11 a failed run; an Export refused; Design Window refused over it; the file\
 back and an Export that writes; Design Window works: the failed run's Error in\
 red and NO sentence (the Export's refusal came back after an Export that wrote)" \
  $t11 {1 1 1 {{Status: Error} red} {}}
## T12, the mirror: a Display refused (no netlist); the Tran row refused at the run's
## door over it; Recreate, which works (the Tran sentence stays: its cause stands);
## the row cured: `no netlist yet` is not back over a netlist that is there.
set t12 [list [lindex [t_refuse_display] 1]]
set gst [t_bench $GRUN {{type tran enabled 1 stop -1 step 10n}} {}]
ase::ui::populate $gkey
update
ase::ui::do_run $gkey
set KEPT [t_why]
ase::ui::do_netlist_recreate $gkey
lappend t12 [string match {Not run: the tran analysis*} $KEPT] [expr {[t_why] eq $KEPT}]
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
update
ase::ui::kept_lift $gkey
lappend t12 [lindex [t_sc] 0] [t_why]
check "T12 a failed run; a Display refused (no netlist yet); the Tran row refused at\
 the run's door over it; Recreate works and that sentence stays; the row cured as\
 the form's OK does: the failed run's Error and NO sentence (`no netlist yet`\
 came back though the netlist was there)" \
  $t12 {1 1 1 {Status: Error} {}}
## T12j (the join of the sixth round): A NOTICE NEVER TAKES A REFUSAL'S PLACE. The Tran
## row refused at the run's door (K, Status: Error); a notice whose cause holds
## (the co-simulation supply's sentence of issue 1949, its record written as
## ase::cosim_supply_take writes it); Recreate, which works: K stands with its
## word (T7's rule), the notice is not written over it; the row cured as the
## form's OK does: K goes, and the notice, asked of its cause then, is there.
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
set gst [t_bench $GRUN {{type tran enabled 1 stop -1 step 10n}} {}]
ase::ui::populate $gkey
update
ase::ui::do_run $gkey
set KEPT [t_why]
set SUPJ {ASE: the join's stand-in for the supply's sentence}
ase::session_setattr $gkey cosim_supply [list $SUPJ [ase::cosim_supply_text [ase::session_state $gkey]]]
ase::ui::do_netlist_recreate $gkey
set t12j [list [string match {Not run: the tran analysis*} $KEPT] [t_sc] [expr {[t_why] eq $KEPT}]]
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::session_setattr $gkey cosim_supply [list $SUPJ [ase::cosim_supply_text [ase::session_state $gkey]]]
ase::ui::populate $gkey
update
lappend t12j [expr {[t_why] eq $KEPT}]
ase::ui::kept_lift $gkey
lappend t12j [lindex [t_sc] 0] [expr {[t_why] eq $SUPJ}]
ase::session_setattr $gkey cosim_supply {}
ase::ui::set_status $gkey idle
lappend t12j [t_why]
check "T12j a failed run; the Tran row refused at the run's door; a notice whose\
 cause holds; Recreate, which works: Error and the Tran sentence still (the\
 notice stood in its place under that Error); the bench written again: still\
 that sentence; the row cured: the failed run's Error and the notice; the\
 notice's cause ended: no sentence" \
  $t12j {1 {{Status: Error} red} 1 1 {Status: Error} 1 {}}
## T12k (the join of the sixth round, ase::ui::line_back through ase::ui::door_back): A
## NOTICE UNDER A SENTENCE OF ISSUE 1933'S ENTRIES IS ASKED OF ITS CAUSE AT THE LIFT, both
## ways: one whose cause ended while the refusal stood does not come back, one whose
## cause began while the refusal stood is there after the lift.
ase::session_setattr $gkey cosim_supply [list $SUPJ [ase::cosim_supply_text [ase::session_state $gkey]]]
ase::ui::populate $gkey
update
set t12k [list [expr {[t_why] eq $SUPJ}]]
lappend t12k [lindex [t_refuse_display] 1] [expr {[t_why] ne $SUPJ}]
ase::session_setattr $gkey cosim_supply {}
ase::ui::populate $gkey
update
ase::ui::do_netlist_recreate $gkey
lappend t12k [t_why]
lappend t12k [lindex [t_refuse_display] 1]
ase::session_setattr $gkey cosim_supply [list $SUPJ [ase::cosim_supply_text [ase::session_state $gkey]]]
ase::ui::populate $gkey
update
lappend t12k [expr {[t_why] ne $SUPJ && [t_why] ne {}}]
ase::ui::do_netlist_recreate $gkey
lappend t12k [expr {[t_why] eq $SUPJ}]
ase::session_setattr $gkey cosim_supply {}
ase::ui::set_status $gkey idle
lappend t12k [t_why]
check "T12k a notice; a Display refused over it; the notice's cause ended under the\
 refusal; Recreate, which works: no sentence (not the notice it had noted); a\
 Display refused with no notice; a notice's cause begun under it (the refusal\
 stays); Recreate, which works: the notice; its cause ended: no sentence" \
  $t12k {1 1 1 {} 1 1 1 {}}
## T13 (the reader's T): the Tran row refused at the run's door, then Session >
## Revert, which puts back the state on disk (it has no such row): the sentence
## goes with its cause.
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
set gst [t_bench $GRUN {{type tran enabled 1 stop -1 step 10n}} {}]
ase::ui::populate $gkey
update
ase::ui::do_run $gkey
set t13 [list [string match {Not run: the tran analysis*} [t_why]]]
ase::ui::revert_state $gkey
update
set t13bad 0
foreach a [ase::state_get [ase::session_state $gkey] analyses] { if {[ase::state_get $a stop {}] eq {-1}} { set t13bad 1 } }
lappend t13 $t13bad [lindex [t_sc] 0] [t_why]
check "T13 a failed run; a Tran row with stop -1 refused at the run's door; Session >\
 Revert (the state on disk has no such row): the failed run's Error and no\
 sentence (the sentence stayed over a row that was gone)" $t13 {1 0 {Status: Error} {}}
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
update
t_run

## ── X: EXPORT FOR OPTIMIZER ASKED DURING A RUN ───────────────────────────────────
## X1: the card. The run is held; the export is asked.
set ::t_dir [file join $scratch expx] ; set ::t_asked 0
set x1 [list [t_hold]]
set BUSY [ase::run_busy_msg [ase::ui::run_busy $gkey]]
t_hear
ase::ui::optexport $gkey
lappend x1 [t_sc] [expr {[t_why] eq $BUSY}] [t_heard $BUSY] $::t_asked [file exists $::t_dir] \
           [expr {[ase::ui::run_busy $gkey] ne {}}]
puts "say: Export during a run -> [t_sc] {[t_why]}"
check "X1 Tools > Export for Optimizer… while a run of the session goes on: its\
 sentence over the status bar (in view, wrapped) and in the Command window, the\
 status still Running in its colour, no folder asked, nothing written, the run\
 going on" $x1 {1 {{Status: Running} orange} 1 1 0 0 1}
## X2: the run ends: the sentence goes and the bar reads the run's own end.
t_let_go
set x2 [list [t_sc] [t_why]]
## ...and the export then works and changes nothing on the bar
ase::ui::optexport $gkey
lappend x2 $::t_asked [file isdirectory $::t_dir] [t_sc] [t_why]
check "X2 the run ends: the sentence goes, the bar reads the run's green Ready; the\
 export asked again asks for its folder, writes, and leaves the bar as it is" \
  $x2 {{{Status: Ready} Green} {} 1 1 {{Status: Ready} Green} {}}
## X3: a run that FAILS after the export was asked during it reads as a failed run
## reads with no export asked.
t_wr $EXITF 1
t_run
set x3ref [list [t_sc] [t_why]]
t_hold
ase::ui::optexport $gkey
set x3 [list [t_sc] [expr {[t_why] eq $BUSY}]]
t_let_go
catch {file delete $EXITF}
lappend x3 [expr {[list [t_sc] [t_why]] eq $x3ref}] [lindex $x3ref 0]
check "X3 the export asked during a run that then fails: Running with the sentence;\
 at the run's end the bar reads what a failed run reads with no export asked" \
  $x3 {{{Status: Running} orange} 1 1 {{Status: Error} red}}
## X4: during the run another entry's failure stands (a Find in design that cannot\
## be done: Status: Error); the export asked then: the status is the run's again.
t_hold
t_ans ase::ui::var_find $gkey 0 no_such_variable
set x4 [list [t_sc]]
ase::ui::optexport $gkey
lappend x4 [t_sc] [expr {[t_why] eq $BUSY}]
$gtop.body.vars.tv selection set 0
t_ans ase::ui::var_find $gkey
lappend x4 [t_sc] [t_why]
t_let_go
lappend x4 [t_sc] [t_why]
check "X4 a run under way and a Find in design that fails (Status: Error); the export\
 asked: its sentence, the word left as it was found (that Error: the second pass);\
 a Find that answers: Running, no sentence; the run ends: its green Ready" \
  $x4 {{{Status: Error} red} {{Status: Error} red} 1 {{Status: Running} orange} {} {{Status: Ready} Green} {}}

## X5: under a campaign the campaign's own refusal answers (issue 1939), as before:
## the export asked while the first point of a campaign is held.
catch {ase::ui::camp_cancel $gkey}
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gtop.camp] 8000
set ::ase::ui::dlg($gkey,camp,axes) [list {kind var name myres values {1k 2k}}]
ase::ui::camp_sync $gkey
update
catch {file delete $STARTF}
t_wr $HOLDF x
set ::t_x5 {} ; set ::t_x5_t0 [clock milliseconds]
proc ::t_x5_during {} {
  global gkey gtop HOLDF STARTF
  if {$::t_x5 ne {}} { return }
  if {[info exists ::ase::ui::dlg($gkey,camp,running)] && $::ase::ui::dlg($gkey,camp,running)
      && [file exists $STARTF]} {
    set camp {}
    catch {set camp [ase::campaign_busy [ase::session_state $gkey] netlist $gkey]}
    set ::t_asked 0
    ase::ui::optexport $gkey
    update
    set why [ase::ui::status_why_up $gkey]
    set ::t_x5 [list [expr {$camp ne {}}] [expr {$why eq $camp}] [string match {*a simulation is already running*} $why] $::t_asked]
    file delete $HOLDF
    return
  }
  if {[clock milliseconds] - $::t_x5_t0 < 60000} {
    after 30 ::t_x5_during
  } else {
    set ::t_x5 TIMEOUT
    file delete $HOLDF
  }
}
after 30 ::t_x5_during
$gtop.camp.btns2.run invoke
update
catch {file delete $HOLDF}
t_until {expr {![info exists ::ase::ui::dlg($::gkey,camp,running)] || !$::ase::ui::dlg($::gkey,camp,running)}} 60000
update
catch {ase::ui::camp_cancel $gkey}
check "X5 Run Campaign, its first point held; Export for Optimizer asked: the\
 campaign's own refusal is the sentence over the status bar, not the run's, and no\
 folder is asked for (as before)" $::t_x5 {1 1 0 0}
ase::ui::set_status $gkey idle

## X6 (the second pass): Netlist and Run and Run asked in the session window during a
## run say it over the status bar too, the status left; the run key on the sheet
## says it in the Command window alone, as before. The run's end takes the line down.
set x6 [list [t_hold]]
t_hear
set x6k [ase::ui::run_for_window {}]
lappend x6 [expr {$x6k eq $gkey}] [t_sc] [t_why] [t_heard $BUSY]
t_hear
ase::ui::do_run $gkey
lappend x6 [t_sc] [expr {[t_why] eq $BUSY}] [t_heard $BUSY]
t_let_go
lappend x6 [t_sc] [t_why]
t_hold
t_hear
ase::ui::do_run_existing $gkey
lappend x6 [t_sc] [expr {[t_why] eq $BUSY}] [t_heard $BUSY] [expr {[ase::ui::run_busy $gkey] ne {}}]
t_let_go
lappend x6 [t_sc] [t_why]
check "X6 a run under way: the run key's entry (the action of Ctrl-Alt-Shift-R on\
 the sheet) reaches this session and says it in the Command window alone;\
 Netlist and Run in the session window: the sentence over the status bar, Running\
 left; the run ends: green Ready, no line; again with Run: the same" \
  $x6 {1 1 {{Status: Running} orange} {} 1 {{Status: Running} orange} 1 1 {{Status: Ready} Green} {} {{Status: Running} orange} 1 1 1 {{Status: Ready} Green} {}}

## ── F: THE SESSION WINDOW COMES TO THE FRONT WHEN IT SAYS A REFUSAL ──────────────
set dtop [winfo toplevel [xschem get current_win_path]]
puts "note: window manager: [expr {[catch {exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | head -1}} r] ? {unknown} : $r}]; screen [winfo screenwidth .]x[winfo screenheight .]"
## F1: the card. The design's window stands over the session window; an Export that
## is refused (into the bench's own run directory).
ase::ui::set_status $gkey idle
raise $dtop
set f1 [list [t_over $dtop $gtop]]
set ::t_dir $GRUN
ase::ui::optexport $gkey
lappend f1 [expr {[t_why] ne {}}] [t_over $gtop $dtop]
check "F1 the design's window over the session window; an Export for Optimizer that\
 is refused: the session window stands over the design's window, its sentence in\
 view" $f1 {1 1 1}
## F2: not for a change of the status alone (a run that starts and ends, a status\
## written), and an export that works leaves the windows as they are.
raise $dtop
update
ase::ui::set_status $gkey fail
ase::ui::set_status $gkey idle
set f2 [list [t_over $dtop $gtop]]
t_run
lappend f2 [t_over $dtop $gtop]
set ::t_dir [file join $scratch expf]
ase::ui::optexport $gkey
lappend f2 [file isdirectory $::t_dir] [t_over $dtop $gtop]
check "F2 the design's window over the session window: a status written, a run from\
 start to end and an export that works leave it there" $f2 {1 1 1 1}
## F3: a form of the session the user types in keeps the keyboard and stays over\
## the session window (Setup > Run Directory…, the pointer's keys in its field).
set rdw [ase::ui::rundir_dialog $gkey]
update
raise $dtop
raise $rdw
focus -force $rdw.path
update
set fk0 [test_keyboard_where $rdw.path]
set f3 [list [expr {$fk0 eq "$rdw.path"}] [t_over $dtop $gtop] [t_over $rdw $dtop]]
set ::t_dir $GRUN
ase::ui::optexport $gkey
update
lappend f3 [expr {[t_why] ne {}}] [t_over $gtop $dtop] [t_over $rdw $gtop] [expr {[focus] eq $fk0}]
ase::ui::rundir_cancel $gkey
check "F3 the Run Directory form open over both, the keyboard in its field; a\
 refusal: the session window over the design's, the form still over the session\
 window, the keyboard still in the form's field" $f3 {1 1 1 1 1 1 1}
## F4: the Campaign form over the design's window, the design's over the session\
## window (a campaign's run has raised it): a refusal keeps the form on top.
ase::ui::campaign_dialog $gkey
set gw $gtop.camp
t_until [list winfo ismapped $gw] 8000
raise $dtop
raise $gw
set f4 [list [t_over $gw $dtop] [t_over $dtop $gtop]]
set ::t_dir $GRUN
ase::ui::optexport $gkey
lappend f4 [t_over $gtop $dtop] [t_over $gw $gtop] [t_over $gw $dtop]
catch {ase::ui::camp_cancel $gkey}
check "F4 the Campaign form over the design's window over the session window; a\
 refusal: the session window over the design's, the form over both" $f4 {1 1 1 1 1}
## F5: a box that asks something (it holds the pointer and the keys) is not covered.
toplevel .t_box
label .t_box.l -text {a box that asks}
pack .t_box.l
update
raise $dtop
raise .t_box
grab set .t_box
update
set ::t_dir $GRUN
ase::ui::optexport $gkey
set f5 [list [expr {[t_why] ne {}}] [t_over .t_box $gtop] [t_over $dtop $gtop]]
grab release .t_box
destroy .t_box
check "F5 a box of another window that asks something holds the pointer: the\
 refusal is said, and the session window is not brought over the box" $f5 {1 1 1}
## F6: two sessions on the design. A refusal in one brings that one's window
## forward and leaves the other where it was; then the other way round.
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
set GRUNB [file join $scratch grunb]
file mkdir $GRUNB
set stb [ase::session_state $gkey2]
dict set stb rundir $GRUNB
dict set stb analyses {{type op enabled 1}}
dict set stb sim_entry {name sb1948}
ase::session_update $gkey2 $stb
ase::open_state glib bench ngspice_state2
update
set gtop2 [ase::ui::window_for $gkey2]
raise $gtop2
raise $gtop
raise $dtop
set f6 [list [t_over $dtop $gtop] [t_over $dtop $gtop2]]
set ::t_dir $GRUN
ase::ui::optexport $gkey
lappend f6 [t_over $gtop $dtop] [t_over $dtop $gtop2] [ase::ui::status_why_text $gkey2]
set ::t_dir $GRUNB
ase::ui::optexport $gkey2
lappend f6 [t_over $gtop2 $dtop] [expr {[ase::ui::status_why_text $gkey2] ne {}}]
check "F6 two sessions on the design, the design's window over both: a refusal in\
 the first brings the first forward, the second stays under the design's window\
 and says nothing; a refusal in the second brings the second forward" \
  $f6 {1 1 1 1 {} 1 1}
catch {ase::ui::close_window $gkey2}
## F7 (the second pass, the reader's M5): the Simulation Log window of the session,
## standing over the session window and under the design's, is not brought forward.
set lw [ase::ui::log_open $gkey]
if {$lw eq {} || ![winfo exists $lw]} { set lw $gtop.logwin }
t_until [list winfo ismapped $lw] 8000
raise $gtop
raise $lw
raise $dtop
set f7 [list [t_over $lw $gtop] [t_over $dtop $lw]]
set ::t_dir $GRUN
ase::ui::optexport $gkey
lappend f7 [expr {[t_why] ne {}}] [t_over $gtop $dtop] [t_over $dtop $lw]
catch {destroy $lw}
check "F7 the Simulation Log window over the session window, the design's window\
 over both; a refusal: the session window over the design's, the Log window left\
 under the design's window (it came forward too)" $f7 {1 1 1 1 1}
ase::ui::set_status $gkey idle

catch {rename ::tk_chooseDirectory {}}
catch {rename ::t_real_chooseDirectory ::tk_chooseDirectory}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
catch {file attributes $GRUN -permissions 0755}
t_finish
