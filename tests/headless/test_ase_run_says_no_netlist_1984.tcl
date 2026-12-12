## Issue 1984 -- three things the rehearsals of the seventh round found in ASE-L.
##
##  (bar)    Simulation > `Run` with no netlist in the run directory gave `Status: Error`
##           and said why in the Command window alone. The sentence now stands over the
##           status bar too, with its cure (`Netlist and Run`, or Netlist > `Recreate`
##           and then `Run`), in the window the entry was pressed in.
##  (repair) A `Netlist and Run` that is refused before any netlist is written (from
##           inside a block, the bench above edited, the autosave off) showed the notice
##           of an EARLIER netlist, "The netlist was written, without the cards", under
##           its red `Error`. The refusal's own sentence stands there now; the notice
##           comes back when that sentence is lifted and the netlist on disk is still
##           the one without its cards.
##  (keep)   After a Results > `Delete…` that failed, the rows that are still in the list
##           stay selected, so `Delete` again works as the sentence says.
##
## RED FIRST, on the code before the repair (this suite run before src/ was changed):
## C1 (no such proc, and the old words), W1 W1b W1c W4 (no line over the bar), W2 W2b (the
## line was the notice), W3 W3b (`Nothing selected.`). THE SECOND PASS: C2 (no such proc),
## W5 W5b (no sentence of its own, the notice under the Error, the long reason twice),
## W6 W7 (no sentence; nothing came forward), W3c (`Nothing selected.` one press early);
## W8 is red on the first pass's Tcl (the window came back taller and higher). THE THIRD
## PASS: W5c (the correction of the name was named first) and W9 (after Apply Corrections
## the sentence stood) are red on the second pass's Tcl; C2 W5 for the new words. The rows W* need the session window:
## with no display the suite prints one `skip:` line for them.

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
set scratch [test_scratch runnonetlist1984]
catch {test_sim_registry_isolate}
set no_recent_files 1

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
## what the Command window was told, as {text tag} lists, since t_hear
set ::t_echo {}
proc t_hear {} { set ::t_echo {} }
proc t_heard {pat} {
  set n 0
  foreach a $::t_echo { if {[string match $pat [lindex $a 0]]} { incr n } }
  return $n
}

## ...and how often it was told exactly `text` (a path may hold a glob character)
proc t_said {text} {
  set n 0
  foreach a $::t_echo { if {[lindex $a 0] eq $text} { incr n } }
  return $n
}

if {[catch {

## ── THE STAND-IN SIMULATOR (as in test_ase_run_writes_and_deletes_1968) ─────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ >> "$out"; fi
echo RN1984-STUB-RAN
if [ -f @EXITF@ ]; then exit `cat @EXITF@`; fi
exit 0
}
## ...and it ends with the exit code the file `exitcode` names (a run that fails)
set EXITF [file join $scratch exitcode]
t_wr [file join $BIN standin] [string map [list @RAW@ $RAWF @EXITF@ $EXITF] $STUB] 0755
catch {ase::sim_register rn1984 [file join $BIN standin]}
catch {ase::sim_select rn1984}

## ── THE BENCH: a sheet with one block, so that a window can stand one level down ──
set glib [file join $scratch glib]
file mkdir [file join $glib bench schematic] [file join $glib mblk schematic] [file join $glib mblk symbol]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
t_wr [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {glib/mblk} 500 0 0 0 {name=x1}\nC {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}\nC {devices/lab_pin} 540 0 0 2 {name=l6 lab=0}\n"
t_wr [file join $glib mblk schematic mblk.sch] "$head\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin} 100 -30 0 0 {name=l3 lab=A}\nC {devices/lab_pin} 100 30 0 0 {name=l4 lab=MID}\nC {devices/res} 300 0 0 0 {name=R2 value=1k}\nC {devices/lab_pin} 300 -30 0 0 {name=l7 lab=MID}\nC {devices/lab_pin} 300 30 0 0 {name=l8 lab=B}\n"
t_wr [file join $glib mblk symbol mblk.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib $glib"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED
set ::autosave_backup 1
set SCH [file join $glib bench schematic bench.sch]

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch grun]
file mkdir $GRUN
proc t_bench {key rundir} {
  set st [ase::session_state $key]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name rn1984}
  dict set st sweep {}
  dict set st variables {}
  dict set st outputs {}
  dict set st measurements {}
  ase::session_update $key $st
  return $st
}
set gst [t_bench $gkey $GRUN]
set NL [file join $GRUN bench.spice]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }
proc t_bytes {p} {
  if {![file exists $p]} { return GONE }
  set f [::open $p r] ; fconfigure $f -translation binary ; set d [::read $f] ; ::close $f
  return $d
}
## THE SENTENCE, as the product says it for a netlist file
proc t_nonl {nl} {
  return "ase: no netlist to run: [file normalize $nl] is not there, and Run simulates the netlist on disk without writing one. Press Simulation > Netlist and Run, or Simulation > Netlist > Recreate and then Run."
}
set NONL [t_nonl $NL]

## ── C1: the core's answer (both arms) ───────────────────────────────────────────
file delete -force $NL
set e1 [t_ans ase::run_existing $gst]
set c1 [list [expr {$e1 eq "RAISED:$NONL"}] [expr {[t_ans ase::run_no_netlist_why $NL] eq $NONL}] \
  [file exists $NL] [llength [glob -nocomplain -directory $GRUN *]]]
puts "say: Run, no netlist (core) -> $e1"
check "C1 a Run with no netlist in the run directory is refused with one sentence that\
 names the file and both cures (ase::run_no_netlist_why makes it); nothing is written\
 into the run directory" $c1 {1 1 0 0}

## ── C2: the short form of the refusal for names (the second pass; both arms) ────────
set row1 {expr v(nix) kind voltage ident nix correction {} ambiguous 0 fixkind {}}
set row2 {expr i(vx) kind current ident vx correction {} ambiguous 0 fixkind {}}
set HEAD1 "ase: the run was not started: the output 'v(nix)' asks for voltage 'nix', which the netlist on disk does not have."
set TAIL " The full reason is in the Command window."
set ELSE " Press Simulation > Netlist and Run if the sheet changed since that netlist or the netlist is not this sheet's"
set c2 [list \
  [expr {[t_ans ase::preflight_names_short [dict create absent [list $row1] incrows {}] 0] eq "$HEAD1$ELSE; else correct that name in the Outputs pane (Edit\u2026 on the row).$TAIL"}] \
  [expr {[t_ans ase::preflight_names_short [dict create absent [list $row1] incrows {}] 1] eq "$HEAD1 The sheet is newer than that netlist: press Simulation > Netlist and Run.$TAIL"}] \
  [expr {[t_ans ase::preflight_names_short [dict create absent [list $row1 $row2] incrows {}] 0] eq "ase: the run was not started: 2 outputs ask for something the netlist on disk does not have (the first: 'v(nix)' asks for voltage 'nix').$ELSE; else correct those names in the Outputs pane (Edit\u2026 on the row).$TAIL"}] \
  [string match "ase: the run was not started: 1 .nodeset/.ic name in the include file names something the netlist on disk does not have.$ELSE; else change it in the file (*).$TAIL" \
     [t_ans ase::preflight_names_short [dict create absent {} incrows {{path /a/one.spice miss x}}] 0]] \
  [string match "ase: the run was not started: 2 .nodeset/.ic names in the include files name something the netlist on disk does not have.$ELSE; else change them in the files (*).$TAIL" \
     [t_ans ase::preflight_names_short [dict create absent {} incrows {{path /a/one.spice miss x} {path /a/two.spice stops 1}}] 0]] \
  [t_ans ase::preflight_names_short [dict create absent {} incrows {}] 0]]
puts "say: the short form -> [t_ans ase::preflight_names_short [dict create absent [list $row1] incrows {}] 0]"
check "C2 the short form of a run refused for names: which output, what the netlist on\
 disk does not have, and the cure that can be pressed (Netlist and Run when the sheet\
 is newer; else Netlist and Run named first, with the two cases a user knows it by,\
 then the correction of the name), one output or several with a count; names in one\
 include file or in several; nothing for a scan that names nothing" $c2 {1 1 1 1 1 {}}

if {!$HAVEX} {
  puts "skip: W1 W1b W6 W1c W4 W7 W8 W2 W2b W5 W5b W5c W9 W3 W3b W3c the session window's status bar, a window one level down and the Delete dialog on a display (no DISPLAY)"
} else {

rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
proc t_sc {{top {}}} {
  if {$top eq {}} { set top $::gtop }
  update ; return [list [$top.status.stat cget -text] [$top.status.stat cget -background]]
}
## the line over the status bar as a designer sees it: in view, wrapped
proc t_why {{top {}}} {
  if {$top eq {}} { set top $::gtop }
  set w $top.why
  update
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
  set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
  if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-VIEW }
  if {[winfo reqwidth $w] > [winfo width $top]} { return NOT-WRAPPED }
  return [$w cget -text]
}
proc t_ended {{key {}}} {
  if {$key eq {}} { set key $::gkey }
  set top [ase::ui::window_for $key]
  t_until [list expr "\[ase::ui::run_busy $key\] eq {} && \[$top.status.stat cget -text\] ne {Status: Running}"] 60000
  t_until [list expr "\[ase::session_getattr $key run_id {}\] eq {}"] 20000
  update
}
## the entries, pressed by their labels in the menu of the window
proc t_menu {which {top {}}} {
  if {$top eq {}} { set top $::gtop }
  switch -- $which {
    recreate { $top.mb.sim.netlist invoke [ase::ui::lbl_netlist_recreate] }
    run      { $top.mb.sim invoke [ase::ui::lbl_run] }
    nlrun    { $top.mb.sim invoke [ase::ui::lbl_netlist_and_run] }
  }
  update
}
proc t_idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
set gst [t_bench $gkey $GRUN]
ase::ui::populate $gkey
ase::ui::set_status $gkey idle
update

## ── W1: the card. A good run first, then the netlist is gone; Simulation > Run. ──
t_menu nlrun ; t_ended
set RAWP [ase::run_lock_key $gst]
set w1 [list [t_sc] [t_why] [file exists $NL]]
set rawwas [t_bytes $RAWP]
file delete -force $NL
t_hear
t_menu run ; t_ended
puts "say: Run, no netlist -> [t_sc] {[t_why]}"
lappend w1 [t_sc] [expr {[t_why] eq $NONL}] [t_said $NONL] [expr {[t_bytes $RAWP] eq $rawwas}] [file exists $NL]
## the first cure as it is written: Netlist > Recreate, and then Run
t_menu recreate
lappend w1 [t_sc] [t_why] [file exists $NL]
t_menu run ; t_ended
lappend w1 [t_sc] [t_why]
check "W1 Simulation > Run with no netlist in the run directory: Status: Error and the\
 sentence over the status bar, in view and wrapped, said once in the Command window,\
 the last results as they were, nothing written. The cure followed (Netlist >\
 Recreate): the bar shows again what it showed (the green Ready of the last run), the\
 line gone, the netlist there; Run then runs" \
  $w1 {{{Status: Ready} Green} {} 1 {{Status: Error} red} 1 1 1 0 {{Status: Ready} Green} {} 1 {{Status: Ready} Green} {}}

## ── W1b: the other cure: Netlist and Run. And the refusal pressed twice. ─────────
file delete -force $NL
t_menu run ; t_ended
t_hear
t_menu run ; t_ended
set w1b [list [t_sc] [expr {[t_why] eq $NONL}] [t_said $NONL]]
t_menu nlrun ; t_ended
lappend w1b [t_sc] [t_why] [file exists $NL]
check "W1b Run pressed again with no netlist says the same sentence again; the other\
 cure (Netlist and Run) writes the netlist and runs to the green Ready, the line gone" \
  $w1b {{{Status: Error} red} 1 1 {{Status: Ready} Green} {} 1}

## ── W6 (the second pass): a run that FAILED, a refused press, an entry that works ──
t_wr $EXITF 1
t_menu nlrun ; t_ended
set w6 [list [t_sc] [t_why]]
file delete $EXITF
file delete -force $NL
t_menu run ; t_ended
lappend w6 [t_sc] [expr {[t_why] eq $NONL}]
t_menu recreate
lappend w6 [t_sc] [t_why] [file exists $NL]
t_menu run ; t_ended
lappend w6 [t_sc] [t_why]
check "W6 a run that failed (Status: Error, no line); then Run with no netlist: the\
 sentence over the bar; then Netlist > Recreate: the sentence goes and the red Error\
 that stands is the failed run's again, the netlist there; Run then runs to the green\
 Ready" $w6 {{{Status: Error} red} {} {{Status: Error} red} 1 {{Status: Error} red} {} 1 {{Status: Ready} Green} {}}

## ── W1c: a second session window on the bench, with a run directory of its own ────
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
set GRUN2 [file join $scratch grun2]
file mkdir $GRUN2
t_bench $gkey2 $GRUN2
ase::open_state glib bench ngspice_state2
update
set gtop2 [ase::ui::window_for $gkey2]
catch {ase::ui::populate $gkey2} ; catch {ase::ui::set_status $gkey2 idle} ; update
set NL2 [file join $GRUN2 bench.spice]
set was1 [list [t_sc] [t_why]]
t_hear
t_menu run $gtop2 ; t_ended $gkey2
puts "say: Run, no netlist, the second window -> [t_sc $gtop2] {[t_why $gtop2]}"
set w1c [list [t_sc $gtop2] [expr {[t_why $gtop2] eq [t_nonl $NL2]}] [t_said [t_nonl $NL2]] \
  [expr {[list [t_sc] [t_why]] eq $was1}] [file exists $NL2]]
t_menu nlrun $gtop2 ; t_ended $gkey2
lappend w1c [t_sc $gtop2] [t_why $gtop2] [file exists $NL2] [expr {[list [t_sc] [t_why]] eq $was1}]
check "W1c the same in a second session window whose run directory holds no netlist:\
 the sentence stands over THAT window's status bar and names that run directory's\
 file; the first window's bar is untouched; Netlist and Run there then runs" \
  $w1c {{{Status: Error} red} 1 1 1 0 {{Status: Ready} Green} {} 1 1}
catch {ase::ui::close_window $gkey2}
catch {destroy $gtop2}
update

## ── W4: a sibling of the same road: the simulator cannot be started ──────────────
catch {ase::sim_register rn1984gone [file join $BIN notthere]}
set st [ase::session_state $gkey] ; dict set st sim_entry {name rn1984gone} ; ase::session_update $gkey $st
catch {ase::ui::populate $gkey} ; ase::ui::set_status $gkey idle ; update
t_hear
t_menu nlrun ; t_ended
set told {} ; set ntold 0
foreach a $::t_echo { if {[lindex $a 1] eq {error}} { set told [lindex $a 0] } }
foreach a $::t_echo { if {[lindex $a 0] eq $told} { incr ntold } }
puts "say: Netlist and Run, a simulator that cannot be started -> [t_sc] {[t_why]} (the Command window: {$told})"
## (how often the Command window is told is not this row's: the sentence of a simulator
## that is not there was said twice before this issue, and still is)
set w4 [list [t_sc] [expr {$told ne {}}] [expr {[t_why] eq $told}] [expr {$ntold >= 1}]]
set st [ase::session_state $gkey] ; dict set st sim_entry {name rn1984} ; ase::session_update $gkey $st
catch {ase::ui::populate $gkey} ; update
t_menu nlrun ; t_ended
lappend w4 [t_sc] [t_why]
check "W4 Netlist and Run with a simulator that cannot be started: Status: Error, and\
 the sentence the Command window was told stands over the status bar too;\
 with the simulator there again Netlist and Run runs to the green Ready, the line gone" \
  $w4 {{{Status: Error} red} 1 1 1 {{Status: Ready} Green} {}}

## ── W7 (the second pass): the run key on the sheet, refused ─────────────────────────
## The schematic window is put over the session window and given the keyboard, the
## chord is typed on its canvas (as row RK9 of test_ase_run_key_1764 types it).
set st [ase::session_state $gkey] ; dict set st sim_entry {name rn1984gone} ; ase::session_update $gkey $st
catch {ase::ui::populate $gkey} ; ase::ui::set_status $gkey idle ; update
set cv [xschem get current_win_path]
raise [winfo toplevel $cv] ; update
catch {focus -force $cv} ; update
t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 4000
if {[focus -displayof $cv] ne $cv} {
  puts "skip: W7 the canvas did not get the keyboard focus on this display"
} else {
  set so [wm stackorder .]
  set w7 [list [expr {[lsearch -exact $so [winfo toplevel $cv]] > [lsearch -exact $so $gtop]}]]
  t_hear
  event generate $cv <Control-Mod1-Shift-KeyPress-R> ; update
  event generate $cv <Control-Mod1-Shift-KeyRelease-R> ; update
  t_until {expr {[ase::ui::status_why_up $::gkey] ne {}}} 20000
  t_ended
  set told {}
  foreach a $::t_echo { if {[lindex $a 1] eq {error}} { set told [lindex $a 0] } }
  ## issue 2239 (card N51): THE ROW READ THE STACKING ORDER TOO EARLY. The session window
  ## comes forward by a `raise` (ase::ui::status_front) that the window manager carries
  ## out in its own time, and `wm stackorder` asks the X server: read in the moment the
  ## sentence went up it could still answer the old order, and the row was red once in
  ## many runs with its fourth value 0. The order is now waited for, bounded, and then
  ## read: a session window that never comes forward is still red, after the wait.
  t_until {expr {[lsearch -exact [wm stackorder .] $::gtop] > [lsearch -exact [wm stackorder .] [winfo toplevel $::cv]]}} 4000
  set so [wm stackorder .]
  puts "say: the run key, refused -> [t_sc] {[string range [t_why] 0 80]…} keyboard on [focus -displayof $cv]"
  lappend w7 [t_sc] [expr {$told ne {} && [t_why] eq $told}] \
    [expr {[lsearch -exact $so $gtop] > [lsearch -exact $so [winfo toplevel $cv]]}] \
    [expr {[focus -displayof $cv] eq $cv}]
  check "W7 the run key typed in the schematic window, which lies over the session\
 window; the run is refused: Status: Error and the sentence over the session\
 window's bar, the session window now over the sheet, the keyboard still on the\
 sheet" $w7 {1 {{Status: Error} red} 1 1 1}
}
## ── W8 (the second pass): the session window minimized when the line comes ─────────
proc t_geo {top} {
  ## the window's place and size once they have stopped changing (bounded)
  set g {} ; set same 0
  for {set i 0} {$i < 100 && $same < 5} {incr i} {
    update ; after 20
    set n [wm geometry $top]
    if {$n eq $g} { incr same } else { set same 0 ; set g $n }
  }
  return $g
}
catch {ase::ui::set_status $gkey idle} ; update
set g0 [t_geo $gtop]
wm iconify $gtop ; update
t_until [list expr "\[wm state $gtop\] eq {iconic} && !\[winfo ismapped $gtop\]"] 5000
if {[wm state $gtop] ne {iconic} || [winfo ismapped $gtop]} {
  catch {wm deiconify $gtop} ; update
  puts "skip: W8 this display has no window manager that minimizes a window"
} else {
  ## once with no line, for what this window manager does to a window by itself
  wm deiconify $gtop ; t_until [list winfo ismapped $gtop] 8000
  set g0b [t_geo $gtop]
  wm iconify $gtop ; update
  t_until [list expr "\[wm state $gtop\] eq {iconic} && !\[winfo ismapped $gtop\]"] 5000
  t_hear
  t_ans ase::ui::run_for_window [xschem get current_win_path]
  update ; t_ended
  set stood [expr {[ase::ui::status_why_up $gkey] ne {}}]
  wm deiconify $gtop ; t_until [list winfo ismapped $gtop] 8000
  set g1 [t_geo $gtop]
  set inview [expr {[t_why] ne {} && [t_why] ne {OUT-OF-VIEW} && [t_why] ne {NOT-WRAPPED}}]
  t_menu recreate
  set g2 [t_geo $gtop]
  puts "say: minimized when the line came -> before $g0 ; a cycle with no line $g0b ; back with the line $g1 ; the line gone $g2"
  check "W8 the session window minimized, the run key's refusal comes, the window is\
 brought back: the sentence stands in view and the window has the place and the size\
 it had; the sentence lifted (Netlist > Recreate): still that place and size" \
    [list $stood $inview [expr {$g1 eq $g0b}] [expr {$g2 eq $g0b}] [t_why]] {1 1 1 1 {}}
}
set st [ase::session_state $gkey] ; dict set st sim_entry {name rn1984} ; ase::session_update $gkey $st
catch {ase::ui::populate $gkey} ; update
t_menu nlrun ; t_ended

## ── W2: the notice of an earlier netlist, and a press refused before any netlist ──
## The bench is edited with the autosave off and netlisted: the netlist is written
## without its device OP save cards and the notice says so (issue 1938).
set ::autosave_backup 0
ase::ui::design_window $gkey
update
xschem set readonly 0
xschem unselect_all ; xschem select instance [t_idx l2] ; xschem delete ; xschem unselect_all
t_menu recreate
set notice [t_why]
set w2 [list [expr {[string first {The netlist was written, without the cards} $notice] >= 0}] [t_sc]]
set nlwas [t_bytes $NL]
## one level down (the way down made with the autosave on, so the bench's edit is in
## its autosave file), the bench above edited, the autosave off: Netlist and Run
set ::autosave_backup 1
xschem unselect_all ; xschem select instance [t_idx x1] ; xschem descend ; xschem unselect_all
update
set ::autosave_backup 0
lappend w2 [file tail [xschem get schname]]
t_hear
t_menu nlrun ; t_ended
set line [t_why]
puts "say: Netlist and Run refused before any netlist -> [t_sc] {$line}"
lappend w2 [t_sc] [string match {ase: 'bench.sch', a sheet above this one, has unsaved edits and the autosave backup is off.*} $line] \
  [expr {[string first {The netlist was written} $line] >= 0}] \
  [t_heard {ase: 'bench.sch', a sheet above this one, has unsaved edits and the autosave backup is off.*}] \
  [expr {[t_bytes $NL] eq $nlwas}] [file tail [xschem get schname]]
check "W2 a netlist written without its cards (the notice stands); then, one level down\
 with the autosave off, Netlist and Run is refused before any netlist: Status: Error,\
 and the line over the bar is that refusal's own sentence with its cure, not `The\
 netlist was written`; said once in the Command window; the netlist on disk is the\
 earlier one byte for byte; the window is still in the block" \
  $w2 {1 {{Status: Ready} Green} mblk.sch {{Status: Error} red} 1 0 1 1 mblk.sch}
## W2b: the refusal is lifted by an entry that works and writes no netlist (Display):
## the netlist on disk is still the earlier one, without its cards, so its notice is
## true again and comes back, with the word the bar showed before the refusal.
catch {ase::ui::view_netlist $gkey}
update
catch {if {[info exists ::viewdata_w] && [winfo exists $::viewdata_w]} { destroy $::viewdata_w }}
update
set w2b [list [t_sc] [expr {[t_why] eq $notice}]]
## and the way up shows the bench with its edit, not saved
xschem go_back
update
lappend w2b [file tail [xschem get schname]] [t_idx l2] [xschem get modified]
check "W2b Netlist > Display then works: the refusal's sentence goes, the bar shows\
 again what it showed, and the notice of the netlist on disk (still the one without\
 its cards) stands again; the bench above still holds the edit, not saved" \
  $w2b {{{Status: Ready} Green} 1 bench.sch -1 1}
xschem undo
xschem set_modify 0
set ::autosave_backup 1
catch {ase::ui::set_status $gkey idle}
update

## ── W5 (the second pass): Run refused for an output's name, under the notice ───────
## The notice of the netlist written without its cards stands again (its record is
## the sheet's); an output names a net the netlist on disk does not have, and nothing
## can be corrected automatically.
proc t_outputs {rows} {
  global gkey
  set st [ase::session_state $gkey] ; dict set st outputs $rows ; ase::session_update $gkey $st
  catch {ase::ui::populate $gkey} ; update
}
proc t_offer {} {
  global gtop
  update
  return [expr {[winfo exists $gtop.fix] && [winfo ismapped $gtop.fix]}]
}
set w5 [list [expr {[string first {The netlist was written, without the cards} [t_why]] >= 0}]]
t_outputs {{name o1 expr v(nix) save 1 plot 0}}
t_hear
t_menu run ; t_ended
set line [t_why]
puts "say: Run refused for an output's name -> [t_sc] {$line} offer [t_offer]"
lappend w5 [t_sc] \
  [expr {$line eq "ase: the run was not started: the output 'v(nix)' asks for voltage 'nix', which the netlist on disk does not have.$ELSE; else correct that name in the Outputs pane (Edit\u2026 on the row).$TAIL"}] \
  [expr {[string first {The netlist was written} $line] >= 0}] [t_offer] \
  [t_heard {ase: REFUSED — 1 output expression names something this circuit does not have.*}] \
  [t_heard {ase:   'v(nix)' — * 'nix' is not in the netlist*}]
## the cure as it is written: the name corrected in the output; Run
t_outputs {{name o1 expr v(IN) save 1 plot 0}}
t_menu run ; t_ended
lappend w5 [t_sc] [expr {[string first {the run was not started} [t_why]] >= 0}]
check "W5 the notice of an earlier netlist stands; Run is refused for an output that\
 names a net the netlist on disk does not have, with nothing to correct: Status:\
 Error and ONE short sentence of its own over the bar (the output, the name, the\
 cure), not `The netlist was written`, no offer; the long reason in the Command\
 window once; the name corrected: Run runs to the green Ready" \
  $w5 {1 {{Status: Error} red} 1 0 0 1 1 {{Status: Ready} Green} 0}
## W5b: a net really renamed on the sheet since the netlist (IN becomes INB), the
## output naming the new name: the cure is the netlist written again. (The netlist is
## written first from the sheet as saved: the session then knows that the sheet was
## edited after it, ase::run_stale_bench_why.)
t_menu recreate
t_outputs {{name o1 expr v(INB) save 1 plot 0}}
set w5b [list [xschem get modified]]
xschem setprop instance [t_idx l1] lab INB
xschem setprop instance [t_idx l5] lab INB
update
lappend w5b [xschem get modified]
t_hear
t_menu run ; t_ended
set line [t_why]
puts "say: Run refused, the net renamed on the sheet since -> [t_sc] {$line}"
lappend w5b [t_sc] \
  [string match "ase: the run was not started: the output 'v(INB)' asks for voltage 'INB', which the netlist on disk does not have. The sheet is newer than that netlist: press Simulation > Netlist and Run. The full reason is in the Command window." $line] \
  [t_heard {ase: REFUSED — 1 output expression names something this circuit does not have.*}]
t_menu nlrun ; t_ended
lappend w5b [t_sc] [expr {[string first {the run was not started} [t_why]] >= 0}]
## W5c (the third pass): the netlist was just written from the sheet with the rename,
## not saved. The name is put back on the sheet (still not saved) and the output asks
## for the name the sheet has again: the netlist on disk is stale, the session's record
## cannot tell (that netlist was written from a sheet already marked), and correcting
## the name is not the cure.
xschem setprop instance [t_idx l1] lab IN
xschem setprop instance [t_idx l5] lab IN
update
t_outputs {{name o1 expr v(IN) save 1 plot 0}}
t_menu run ; t_ended
set line [t_why]
puts "say: Run refused, the sheet edited again while it was unsaved -> [t_sc] {$line}"
set w5c [list [xschem get modified] [t_sc] \
  [expr {$line eq "ase: the run was not started: the output 'v(IN)' asks for voltage 'IN', which the netlist on disk does not have.$ELSE; else correct that name in the Outputs pane (Edit\u2026 on the row).$TAIL"}]]
t_menu nlrun ; t_ended
lappend w5c [t_sc] [expr {[string first {the run was not started} [t_why]] >= 0}]
set g 0
while {[xschem get modified] ne {0} && [incr g] < 8} { xschem undo }
xschem set_modify 0
t_outputs {}
check "W5b a net renamed on the sheet after the netlist was written, an output that\
 names the new name; Run is refused: the sentence names the output and says the\
 sheet is newer than that netlist, press Netlist and Run; the long reason once; that\
 cure followed: the run is made, green Ready, the sentence gone" \
  $w5b {0 1 {{Status: Error} red} 1 1 {{Status: Ready} Green} 0}
check "W5c a net renamed and netlisted while not saved, the name put back, Run: the\
 sentence names Netlist and Run FIRST (if the sheet changed since that netlist), the\
 correction of the name second; that cure followed: the run is made, green Ready" \
  $w5c {1 {{Status: Error} red} 1 {{Status: Ready} Green} 0}

## ── W9 (the third pass): the offer for real, Dismiss, Apply Corrections ─────────────
## An output asks for a net inside the block x1; the block is renamed on the sheet and
## the netlist written again: every refused name resolves under the new name, so a
## correction is offered under the sentence.
proc t_exprs {} {
  set o {}
  foreach r [ase::state_get [ase::session_state $::gkey] outputs] { lappend o [dict get $r expr] }
  return $o
}
t_menu recreate
t_outputs {{name o1 expr v(x1.MID) save 1 plot 0}}
t_menu nlrun ; t_ended
set w9 [list [t_sc] [t_why]]
xschem setprop instance [t_idx x1] name xb
update
t_hear
t_menu nlrun ; t_ended
set line1 [t_why]
set otext {} ; catch {set otext [$gtop.fix.msg cget -text]}
puts "say: the block renamed, Netlist and Run -> [t_sc] {$line1} ;; the offer: {$otext}"
set oy 0
catch {set oy [expr {[winfo rooty $gtop.fix] + [winfo height $gtop.fix] - [winfo rooty $gtop.status]}]}
lappend w9 [t_sc] \
  [string match "ase: the run was not started: the output 'v(x1.MID)' asks for voltage '*', which the netlist on disk does not have.$ELSE; else correct that name in the Outputs pane*" $line1] \
  [t_offer] [string match "*renamed 'xb'*" $otext] [expr {abs($oy) <= 2}] \
  [t_heard {ase: REFUSED — 1 output expression names something this circuit does not have.*}]
## Dismiss: the offer goes, the sentence stays (it is still true)
catch {$gtop.fix.dismiss invoke} ; update
lappend w9 [t_offer] [expr {[t_why] eq $line1}] [t_sc]
## pressed again: the offer is there again; Apply Corrections
t_menu nlrun ; t_ended
lappend w9 [t_offer] [expr {[t_why] eq $line1}]
catch {$gtop.fix.apply invoke} ; update
puts "say: Apply Corrections pressed -> [t_sc] {[t_why]} outputs [t_exprs]"
lappend w9 [t_offer] [t_why] [lindex [t_sc] 0] [t_exprs]
t_menu run ; t_ended
lappend w9 [t_sc] [t_why]
## ...and names in an include file: the press asks first, then rewrites the file
set INC [file join $GRUN inc_ns.spice]
t_wr $INC ".nodeset v(x1.MID)=0.5\n"
set st [ase::session_state $gkey] ; dict set st includes [list [list file $INC]] ; ase::session_update $gkey $st
catch {ase::ui::populate $gkey} ; update
t_hear
t_menu run ; t_ended
set line2 [t_why]
puts "say: a name in an include file, Run -> [t_sc] {$line2} offer [t_offer]"
lappend w9 [t_sc] \
  [string match "ase: the run was not started: 1 .nodeset/.ic name in the include file names something the netlist on disk does not have.$ELSE; else change it in the file (*).$TAIL" $line2] \
  [t_offer]
catch {$gtop.fix.apply invoke} ; update
set asked [winfo exists $gtop.fixconf]
if {$asked} { catch {$gtop.fixconf.btns.proceed invoke} ; update }
puts "say: Apply Corrections and OK, the include file -> [t_sc] {[t_why]} file {[string trim [t_bytes $INC]]}"
lappend w9 $asked [t_offer] [t_why] [lindex [t_sc] 0] [string trim [t_bytes $INC]]
t_menu run ; t_ended
lappend w9 [t_sc] [t_why]
set st [ase::session_state $gkey] ; dict set st includes {} ; ase::session_update $gkey $st
t_outputs {}
set g 0
while {[xschem get modified] ne {0} && [incr g] < 8} { xschem undo }
xschem set_modify 0
check "W9 an output asks for a net inside a block; the block renamed and netlisted:\
 the sentence, and the offer under it next to the status bar, the long reason once.\
 Dismiss: the offer goes, the sentence stays. Pressed again and Apply Corrections: the\
 output is rewritten, the offer AND the sentence go, the status is Ready again; Run\
 runs. A name in an include file: the sentence for the file, Apply Corrections asks,\
 OK: the file is rewritten, the sentence goes, Ready; Run runs" \
  $w9 [list {{Status: Ready} Green} {} {{Status: Error} red} 1 1 1 1 1 \
            0 1 {{Status: Error} red} 1 1 0 {} {Status: Ready} v(xb.MID) {{Status: Ready} Green} {} \
            {{Status: Error} red} 1 1 1 0 {} {Status: Ready} {.nodeset v(xb.MID)=0.5} {{Status: Ready} Green} {}]
catch {ase::ui::set_status $gkey idle} ; update

## ── W3: Results > Delete…, a delete that fails, and Delete again ─────────────────
ase::saved_save $gkey first {} {} 0
ase::saved_save $gkey second {} {} 0
ase::saved_save $gkey third {} {} 0
set ROOT [ase::saved_root $gkey]
ase::ui::rdel_dialog $gkey
update
set dw [ase::ui::rdel_win $gkey]
t_until [list winfo ismapped $dw] 8000
set tv $dw.saved.list.tv
proc t_row {name} {
  global tv gkey
  foreach id [$tv children {}] {
    if {[info exists ::ase::ui::dlg($gkey,rselmap,rdel-saved,$id)] && \
        [ase::state_get $::ase::ui::dlg($gkey,rselmap,rdel-saved,$id) name] eq $name} { return $id }
  }
  return {}
}
## Delete and OK, as the buttons: answers the dialog's line
proc t_delete {} {
  global dw gtop
  $dw.btns.delete invoke
  update
  if {[winfo exists $gtop.confirm]} { $gtop.confirm.btns.proceed invoke ; update }
  return [$dw.status cget -text]
}
$tv selection set [list [t_row first]]
update
file attributes $ROOT -permissions 0555
set m [t_delete]
puts "say: the Delete dialog -> $m"
set w3 [list [string match {Delete failed: first could not be removed and is still there,*then press Delete again.} $m] \
  [lsort [ase::ui::rdel_names $gkey]] [llength [$tv children {}]]]
## the cure as it is written, right after the failure: the folder made writable, Delete
file attributes $ROOT -permissions 0755
set m [t_delete]
lappend w3 $m [llength [$tv children {}]] [ase::ui::rdel_names $gkey]
check "W3 Results > Delete… on a result whose folder cannot be written: the line says\
 `Delete failed … press Delete again` and the row is still selected; the folder made\
 writable and Delete pressed, with no click in the list: deleted" \
  $w3 {1 first 3 {Deleted 1 saved result.} 2 {}}
## W3b: two rows asked, one deleted and one not; a third row never selected. (The tree
## delete of one result is made to fail by a stand-in, as in
## test_ase_run_writes_and_deletes_1968: a real one cannot be made to fail for one
## result and not the other on this file system.)
set SDIR [file join $ROOT [ase::state_get [ase::saved_find $gkey second] folder]]
rename ::ase::saved_rmtree ::t_real_rm
proc ::ase::saved_rmtree {p} {
  if {$p eq $::SDIR} { error "error deleting \"$p\": permission denied" }
  return [::t_real_rm $p]
}
ase::saved_save $gkey fourth {} {} 0
ase::ui::rdel_fill $gkey
update
$tv selection set [list [t_row second] [t_row fourth]]
update
set m [t_delete]
puts "say: the Delete dialog, one of two -> $m"
set w3b [list [string match {Deleted 1 saved result. Delete failed: second could not be removed*then press Delete again.} $m] [ase::ui::rdel_names $gkey] [llength [$tv children {}]]]
rename ::ase::saved_rmtree {}
rename ::t_real_rm ::ase::saved_rmtree
set m [t_delete]
lappend w3b $m [llength [$tv children {}]] [ase::ui::rdel_names $gkey] [expr {[t_row third] ne {}}]
check "W3b two results asked, one deleted and one not: only the one that is still there\
 stays selected (the third, never selected, is not); the cure followed and Delete\
 again deletes it, the third still in the list" \
  $w3b {1 second 2 {Deleted 1 saved result.} 1 {} 1}
## W3c (the second pass): after the delete that then worked, Delete once more.
$tv selection set [list [t_row third]]
update
file attributes $ROOT -permissions 0555
set m [t_delete]
file attributes $ROOT -permissions 0755
set w3c [list [string match {Delete failed: third could not be removed and is still there,*then press Delete again.} $m] [t_delete] [llength [$tv children {}]]]
set left [lsort [glob -nocomplain -tails -directory $ROOT *]]
$dw.btns.delete invoke
update
lappend w3c [winfo exists $gtop.confirm] [$dw.status cget -text] [expr {[lsort [glob -nocomplain -tails -directory $ROOT *]] eq $left}]
catch {destroy $gtop.confirm}
catch {ase::ui::rdel_close $gkey}
check "W3c a delete that failed, the cure, Delete: deleted; Delete once more: it\
 answers `Nothing selected.`, asks nothing and removes nothing" \
  $w3c {1 {Deleted 1 saved result.} 0 0 {Nothing selected.} 1}

}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file attributes $ROOT -permissions 0755}
t_finish
