# test_ase_notice_asked_at_netlist_2126.tcl -- issue 2126: a notice about the netlist file that
# stands over an ASE-L session window's status bar is asked of the file again when a netlist
# is written anew, and goes down as soon as the file is whole (doc/claude/issues/2126-*.md;
# the card `one-level-sentence-stays-up-after-the-netlist-file-is-whole-again`, `recheck`).
#
# Run:  tests/headless/run_suites.sh [--nogui] test_ase_notice_asked_at_netlist_2126
#
#   J2126-N  both arms, no session window:
#     N1  the editor tells ASE-L where a netlist it was asked for has been written: the
#         `netlist` command, one level and whole, and the key; not a tool's own netlist
#     N2  with no notice standing nothing is queued and nobody is asked
#   J2126-W  on a display (a stand-in simulator that ends as the simulator does):
#     W1  the card's first road: the key, a `Run` that fails (the red Error and the sentence
#         of a netlist of one level), then the menu bar's `Netlist` of the schematic window:
#         the file is whole, the sentence is down, the red Error stays
#     W2  the card's second road: `Netlist and Run` in a SECOND session window of the same
#         cell: the first window's sentence is down, its red Error stays
#     W3  the earlier notice by the same rule (issue 1989: the netlist lacks a device): it
#         stands after a run; the menu bar's `Netlist` of a sheet that now holds every
#         device takes it down at once
#     W4  a notice whose cause BEGINS with a netlist does not go up there (as before: at the
#         window's next change of status)
#     W5  another entry's sentence over the notice is left when a netlist is written; lifted,
#         the line and the word are right
#     W6  the key pressed beside a failed result with no line standing: nothing goes up
#     W7  three netlists in a row: the windows are asked once
#     W8  two benches, each with its notice: a netlist that leaves both true leaves both up
#
# Scratch sheets only; nothing of the tree is saved. Registered in hcases and dcases.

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
set scratch [test_scratch notice_at_netlist_2126]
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
proc t_rd {path} {
  if {![file exists $path]} { return NO-FILE }
  set f [::open $path r] ; set d [::read $f] ; ::close $f
  return $d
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
proc t_canvas {} {
  set w .drw
  catch { set c [xschem get current_win_path] ; if {$c ne {}} { set w $c } }
  return $w
}
## the key for a netlist of the current level, as the editor gets it (Shift-N)
proc t_key_N {} { xschem callback [t_canvas] 2 0 0 78 0 0 0 ; catch {update idletasks} }

if {[catch {

## ── THE STAND-IN SIMULATOR: it ends as the simulator does, exit 1 on a deck that calls a
##    block it does not define ────────────────────────────────────────────────────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [t_wr [file join $scratch stub.raw] "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
if grep -qi '^x1 ' "$deck" && ! grep -qi '^\.subckt mblk' "$deck"; then
  echo "Error: unknown subckt: x1 in 0 mblk"
  exit 1
fi
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ >> "$out"; fi
exit 0
}
t_wr [file join $BIN standin] [string map [list @RAW@ $RAWF] $STUB] 0755
catch {ase::sim_register nl2126 [file join $BIN standin]}
catch {ase::sim_select nl2126}

## ── THE SHEETS: a bench with one block; the same with a device whose value is a script
##    that fails (its line cannot be worked out: issue 1989's notice) ─────────────────
set glib [file join $scratch glib]
foreach c {bench lackb} { file mkdir [file join $glib $c schematic] }
file mkdir [file join $glib mblk schematic] [file join $glib mblk symbol]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set SRC "C {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}"
set PINS "C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}\nC {devices/lab_pin} 540 0 0 2 {name=l6 lab=0}"
t_wr [file join $glib bench schematic bench.sch] "$head\n$SRC\nC {glib/mblk} 500 0 0 0 {name=x1}\n$PINS\n"
t_wr [file join $glib lackb schematic lackb.sch] "$head\n$SRC\nC {glib/mblk} 500 0 0 0 {name=x1}\n$PINS\nC {devices/res} 700 0 0 0 {name=R2 value=\"tcleval(\[nl2126_no_such_command\])\"}\nC {devices/lab_pin} 700 -30 0 0 {name=l7 lab=IN}\nC {devices/lab_pin} 700 30 0 0 {name=l8 lab=0}\n"
t_wr [file join $glib mblk schematic mblk.sch] "$head\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin} 100 -30 0 0 {name=l3 lab=A}\nC {devices/lab_pin} 100 30 0 0 {name=l4 lab=B}\n"
t_wr [file join $glib mblk symbol mblk.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib $glib"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
## the netlist folder: the sessions of the rows below have no run directory of their own,
## so this folder is where they run and where the key and the menu bar's Netlist write
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED
set ::autosave_backup 0
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
proc t_sheet {cell} {
  set f [file join $::glib $cell schematic $cell.sch]
  xschem load $f
  if {$::HAVEX} { update }
  xschem set netlist_type spice
  return $f
}
set NL [file join $SHARED bench.spice]
## what a netlist file shows: {lines that say it is of one level, .subckt lines of the block}
proc t_file {f} {
  set d [t_rd $f]
  if {$d eq {NO-FILE}} { return NO-FILE }
  return [list [regexp -all -nocase {NETLIST OF ONE LEVEL} $d] [regexp -all -line -nocase {^\.subckt mblk} $d]]
}

## ── N1: the editor tells ASE-L where a netlist it was asked for has been written ──────
t_sheet bench
set ::t_told 0
set had [llength [info procs ::ase::ui::netlist_written]]
if {$had} { rename ::ase::ui::netlist_written ::ase::ui::netlist_written_j2126 }
proc ::ase::ui::netlist_written {} { incr ::t_told ; return 0 }
set n1 {}
foreach door {{xschem netlist} {xschem netlist -nohier} t_key_N {xschem netlist -keep_symbols}} {
  set ::t_told 0
  file delete -force $NL
  catch {uplevel #0 $door}
  lappend n1 [list $::t_told [expr {[file exists $NL] ? 1 : 0}]]
}
rename ::ase::ui::netlist_written {}
if {$had} { rename ::ase::ui::netlist_written_j2126 ::ase::ui::netlist_written }
check "J2126-N1 the editor tells ASE-L where a netlist it was asked for has been written (ase::ui::netlist_written is called once, the file is there): the whole netlist by the command, the netlist of one level by the command, the key for a netlist of the current level; NOT for a tool's own netlist (-keep_symbols), which is written all the same" \
  $n1 {{1 1} {1 1} {1 1} {0 1}}

## ── N2: nothing to ask ────────────────────────────────────────────────────────────────
check "J2126-N2 with no notice standing in any session window, a netlist written queues nothing and nobody is asked (the answer of the call; windows asked; the answer again)" \
  [list [t_ans ase::ui::netlist_written] [t_ans ase::ui::netlist_written_ask] [t_ans ase::ui::netlist_written]] {0 0 0}

if {!$HAVEX} {
  puts "skip: J2126-W1 J2126-W2 J2126-W3 J2126-W4 J2126-W5 J2126-W6 J2126-W7 J2126-W8 the line over the session window's status bar when a netlist is written (they need the session window: no display on this arm)"
} else {

## ── THE SESSIONS ─────────────────────────────────────────────────────────────────────
proc t_session {cell state} {
  library_new_view glib $cell $state $state
  set key [ase::session_key glib $cell $state]
  ase::session_open $key [file normalize [xschem cellview_path glib/$cell $state]]
  set st [ase::session_state $key]
  dict set st rundir {}
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name nl2126}
  dict set st sweep {}
  dict set st variables {}
  dict set st outputs {}
  dict set st measurements {}
  ase::session_update $key $st
  ase::open_state glib $cell $state
  update
  catch {ase::ui::populate $key} ; catch {ase::ui::set_status $key idle} ; update
  return $key
}
proc t_sc {key} {
  set top [ase::ui::window_for $key]
  update ; return [list [$top.status.stat cget -text] [$top.status.stat cget -background]]
}
## the line over the status bar as a designer sees it: in view, wrapped; {} when none
proc t_why {key} {
  set top [ase::ui::window_for $key]
  set w $top.why
  update
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
  set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
  if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-VIEW }
  if {[winfo reqwidth $w] > [winfo width $top]} { return NOT-WRAPPED }
  return [$w cget -text]
}
proc t_ended {key} {
  set top [ase::ui::window_for $key]
  t_until [list expr "\[ase::ui::run_busy $key\] eq {} && \[$top.status.stat cget -text\] ne {Status: Running}"] 60000
  t_until [list expr "\[ase::session_getattr $key run_id {}\] eq {}"] 20000
  update
}
proc t_menu {which key} {
  set top [ase::ui::window_for $key]
  switch -- $which {
    run      { $top.mb.sim invoke [ase::ui::lbl_run] }
    nlrun    { $top.mb.sim invoke [ase::ui::lbl_netlist_and_run] }
  }
  update
}
## the design's window made current, as Session > Design Window does it
proc t_design {key} {
  catch {ase::ui::design_window $key}
  update
  xschem set netlist_type spice
  set ::netlist_dir $::SHARED
}
## the menu bar's Netlist button of the schematic window, pressed
proc t_menu_netlist {} { [xschem get top_path].menubar invoke Netlist ; catch {update} }
## the sentence of a netlist of one level, by its first words (issue 2094 owns the words)
proc t_one {key} { return [string match {The netlist bench.spice is of one sheet alone: *} [t_why $key]] }
## the road that puts the sentence up: the key at the top, then Simulation > Run
proc t_fail_road {key} {
  t_design $key
  t_key_N
  t_menu run $key ; t_ended $key
}

set gkey [t_session bench ngspice_state1]

## ── W1: the card's first road: the menu bar's Netlist of the schematic window ─────────
t_design $gkey
t_menu nlrun $gkey ; t_ended $gkey
set w1 [list [t_sc $gkey] [t_why $gkey] [t_file $NL]]
t_fail_road $gkey
puts "say: after the key and Run -> [t_sc $gkey] {[t_why $gkey]}"
lappend w1 [t_file $NL] [t_sc $gkey] [t_one $gkey]
t_design $gkey
t_menu_netlist
t_until [list expr "\[t_why $gkey\] eq {}"] 5000
lappend w1 [t_file $NL] [t_why $gkey] [t_sc $gkey]
check "J2126-W1 Netlist and Run (green Ready, no line); the key at the top and Simulation > Run: the red Error and the sentence of a netlist of one level over the status bar; then the menu bar's Netlist of the schematic window: the file holds its block again, the sentence is DOWN at once, and the status word still reads Error on red, true of the last run (the status; the line; the file; the file after the key; the status; the sentence; the file after Netlist; the line; the status)" \
  $w1 {{{Status: Ready} Green} {} {0 1} {1 0} {{Status: Error} red} 1 {0 1} {} {{Status: Error} red}}

## ── W6 (here, with the state W1 leaves): the key beside a failed result, no line standing
t_design $gkey
t_key_N
catch {update} ; after 150 ; catch {update}
check "J2126-W6 the red Error of the last run in view and no line standing, the key at the top writes the sheet alone again: NOTHING goes up at the key (the sentence is the end's of a failed Run, as before), and the next change of the window's status says it (the file; the line after the key; the status; the sentence after a change of the status)" \
  [list [t_file $NL] [t_why $gkey] [t_sc $gkey] [expr {[catch {ase::ui::nocards_show $gkey}] ? {RAISED} : [t_one $gkey]}]] \
  {{1 0} {} {{Status: Error} red} 1}

## ── W2: the card's second road: Netlist and Run in a second session window ────────────
t_fail_road $gkey
set gkey2 [t_session bench ngspice_state2]
set w2 [list [t_sc $gkey] [t_one $gkey]]
t_design $gkey2
t_menu nlrun $gkey2 ; t_ended $gkey2
t_until [list expr "\[t_why $gkey\] eq {}"] 5000
lappend w2 [t_file $NL] [t_sc $gkey2] [t_why $gkey2] [t_why $gkey] [t_sc $gkey]
check "J2126-W2 the first session window reads the red Error and the sentence; Simulation > Netlist and Run in a SECOND session window of the same cell (the same netlist file): the whole netlist is written and that window's run ends on the green Ready with no line; the FIRST window's sentence is down, and its status word still reads Error on red (the first's status; its sentence; the file; the second's status; the second's line; the first's line; the first's status)" \
  $w2 {{{Status: Error} red} 1 {0 1} {{Status: Ready} Green} {} {} {{Status: Error} red}}

## ── W5: another entry's sentence over the notice, when a netlist is written ───────────
t_fail_road $gkey
set OTHER "ase: a sentence of another entry of the session window, said over the notice"
set w5 [list [t_one $gkey]]
catch {ase::ui::entry_refused $gkey $OTHER} ; update
lappend w5 [expr {[t_why $gkey] eq $OTHER}]
t_design $gkey
t_menu_netlist
catch {update} ; after 150 ; catch {update}
lappend w5 [t_file $NL] [expr {[t_why $gkey] eq $OTHER}]
catch {ase::ui::entry_done $gkey} ; update
lappend w5 [t_why $gkey] [t_sc $gkey]
check "J2126-W5 the sentence stands, another entry's sentence is said over it, and the menu bar's Netlist writes the whole netlist: the other entry's sentence is left as it is; when that entry then works (its sentence is lifted) no line comes back, and the status word is the red Error of the last run again (the sentence; the other over it; the file; the other still there; the line after its lift; the status)" \
  $w5 {1 1 {0 1} 1 {} {{Status: Error} red}}
catch {ase::ui::close $gkey2} ; update

## ── W7: three netlists in a row: asked once ──────────────────────────────────────────
t_fail_road $gkey
set ::t_asked 0
set had7 [llength [info procs ::ase::ui::netlist_written_ask]]
if {$had7} {
  rename ::ase::ui::netlist_written_ask ::ase::ui::netlist_written_ask_j2126
  proc ::ase::ui::netlist_written_ask {} { incr ::t_asked ; return [::ase::ui::netlist_written_ask_j2126] }
}
set one7 [t_one $gkey]
t_design $gkey
xschem netlist ; xschem netlist ; xschem netlist
set before7 $::t_asked
catch {update} ; t_until [list expr "\[t_why $gkey\] eq {}"] 5000
if {$had7} { rename ::ase::ui::netlist_written_ask {} ; rename ::ase::ui::netlist_written_ask_j2126 ::ase::ui::netlist_written_ask }
check "J2126-W7 the sentence stands and the whole netlist is written three times in a row (the command, with nothing between): the windows are asked ONCE, when the editor is next idle, and the sentence is down (the sentence; asked before the editor is idle; asked in all; the line)" \
  [list $one7 $before7 $::t_asked [t_why $gkey]] {1 0 1 {}}

## ── W3, W4: the earlier notice by the same rule (issue 1989: the netlist lacks a device)
set lkey [t_session lackb ngspice_state1]
set NLL [file join $SHARED lackb.spice]
t_design $lkey
t_menu nlrun $lkey ; t_ended $lkey
set lacks [t_why $lkey]
puts "say: the notice of a netlist that lacks a device -> [t_sc $lkey] {$lacks}"
set w3 [list [t_sc $lkey] [expr {[string match {*R2*} $lacks] && [string match {*lacks*} $lacks]}]]
## the device given a value in memory (the sheet is not saved), and the menu bar's Netlist
t_design $lkey
xschem set readonly 0
set i -1
for {set k 0} {$k < [xschem get instances]} {incr k} { if {[xschem getprop instance $k name] eq {R2}} { set i $k } }
xschem setprop instance $i value 1k
t_menu_netlist
t_until [list expr "\[t_why $lkey\] eq {}"] 5000
lappend w3 [regexp -all -line {^R2 .* 1k} [t_rd $NLL]] [t_why $lkey] [t_sc $lkey]
check "J2126-W3 the earlier notice that follows the same rule (issue 1989): after Netlist and Run of a sheet with a device whose line cannot be worked out, the notice that the netlist lacks that device stands over the status bar beside the green Ready; the device given a value on the sheet and the menu bar's Netlist of the schematic window: the file holds the device, and the notice is DOWN at once, the status word as it was (the status; the notice names the device; the device's line in the file; the line; the status)" \
  $w3 {{{Status: Ready} Green} 1 1 {} {{Status: Ready} Green}}
## ...and the other way: the value made a failing script again, and Netlist
xschem setprop instance $i value {tcleval([nl2126_no_such_command])}
t_menu_netlist
catch {update} ; after 150 ; catch {update}
set w4 [list [regexp -all -line {^R2 .* 1k} [t_rd $NLL]] [t_why $lkey]]
catch {ase::ui::set_status $lkey idle} ; update
lappend w4 [expr {[t_why $lkey] eq $lacks}]
check "J2126-W4 the other way: the device's value made a failing script again and the menu bar's Netlist: the file lacks the device, and NO notice goes up at the netlist (nothing new goes up there); the window's next change of status says it, as before (the device's line in the file; the line after Netlist; the notice after a change of the status)" \
  $w4 {0 {} 1}

## ── W8: a notice that is asked again and is STILL TRUE stays ──────────────────────────
## The notice of the second bench stands (W4 left it up); the first bench gets its sentence
## again; then the second bench's netlist is written again, the device still failing.
catch {xschem set_modify 0}
t_fail_road $gkey
set w8 [list [t_one $gkey] [expr {[t_why $lkey] eq $lacks}] [t_file $NL]]
t_design $lkey
t_menu_netlist
catch {update} ; after 150 ; catch {update}
lappend w8 [regexp -all -line {^R2 .* 1k} [t_rd $NLL]] [t_file $NL] [t_one $gkey] [expr {[t_why $lkey] eq $lacks}] \
  [t_sc $gkey]
check "J2126-W8 two session windows of two benches, each with its notice standing (the first: a netlist of one sheet alone beside the red Error; the second: its netlist lacks a device), and the SECOND bench's netlist is written again with the device still failing: both windows are asked and both notices STAND, each still true of its own file (the first's sentence; the second's notice; the first's file; the device's line in the second's file; the first's file after; the first's sentence; the second's notice; the first's status)" \
  $w8 {1 1 {1 0} 0 {1 0} 1 1 {{Status: Error} red}}
catch {xschem set_modify 0}
catch {ase::ui::close $lkey} ; catch {ase::ui::close $gkey} ; update
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
