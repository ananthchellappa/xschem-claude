## Issue 2094 -- A NETLIST OF ONE LEVEL SAYS WHAT IT IS, AND `Run` NAMES IT.
##
## The key for a netlist of the current level (Shift-N; `xschem netlist -nohier`) writes the
## sheet on screen alone into <netlist folder>/<cell>.spice. That is the whole netlist's own
## file, and the one an ASE-L session with no run directory of its own simulates at `Run`:
## with a block on the sheet the simulator stops (`unknown subckt`), the session window read
## a red `Error`, and nothing named the key. Now such a file holds ONE comment line under
## its title line, and the session window asks the file: the sentence, with its cure
## (Simulation > Netlist and Run), stands over the status bar, is in the Simulation Log and
## in the Command window. The whole netlist, a netlist of one level of a sheet with no
## block, and a netlist of one level in another format are as they were.
##
## THE JOIN WITH ITEM X (issues 2091, 2092; the tenth round's join J_XY): rows JXY-J1 to
## JXY-J6 read a sheet that holds a block AND something item X says (a device whose value
## is written as ?, a block whose definition is left out): which item's sentence each door
## says, never both at one place, never none where the file lacks something.
##
## The rows read what a designer reads: the netlist's FILE, the line over the session
## window's status bar (in view, wrapped), the status word and its colour, the Simulation
## Log's text, what the Command window was told. Scratch sheets only; nothing of the tree
## is saved. Registered in hcases (no display) AND dcases (display). Run:
##   tests/headless/run_suites.sh [--nogui] test_one_level_netlist_says_it_2094
##
## RED FIRST, on the code before the item (the suite run with the unrepaired binary and Tcl):
## Y2094-F1 F2 (no such line in the file), F7 F8 F9 (no such proc; no sentence), F11 (no
## sentence beside the failed run), Y2094-W1 W3 W6 (no line over the bar, nothing in the log
## or the Command window), W4 (red only in the file the key wrote, which held no line).
## Green there: F3 F4 F5 F6 F10 (what must stay as it was), W2 (the cure), W5 (nothing said).
## THE REPAIR PASS (red on the first cut's build and Tcl): F8 and F11 (the sentence was said
## beside a run that did not fail), W5 (the sentence over a green Ready), W1 and W6 (the
## sentence twice in the Simulation Log, at the run's start and at its end), and every row
## that reads the words (the comment no longer says the blocks are missing).
## THE LAST PASS (red on the repair pass's build): W7 (the Simulation Log's block at the failed
## end held issue 1989's sentence beside this one), and every row that reads the words (the
## cure is said as a condition; the key is named as Help > Keys names it).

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
set scratch [test_scratch onelevel2094]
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
## what the Command window was told, as {text tag} lists, since t_hear
set ::t_echo {}
proc t_hear {} { set ::t_echo {} }
proc t_said {text} {
  set n 0
  foreach a $::t_echo { if {[lindex $a 0] eq $text} { incr n } }
  return $n
}
## ...and how often something that matches `pat`
proc t_heard {pat} {
  set n 0
  foreach a $::t_echo { if {[string match $pat [lindex $a 0]]} { incr n } }
  return $n
}
proc t_canvas {} {
  set w .drw
  catch { set c [xschem get current_win_path] ; if {$c ne {}} { set w $c } }
  return $w
}
## the key for a netlist of the current level, as the editor gets it (Shift-N)
proc t_key_N {} { xschem callback [t_canvas] 2 0 0 78 0 0 0 ; catch {update idletasks} }

if {[catch {

## ── THE STAND-IN SIMULATOR (as in test_ase_run_says_no_netlist_1984) ─────────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
## it ends as the simulator does: exit 1 on a deck that calls a block it does not define
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
# (row JXY-J3b reads the session window WHILE a run goes on: the run waits for as long as
# this file is there, a bounded number of short sleeps at the most)
n=0
while [ -f @HOLD@ ] && [ $n -lt 100 ]; do sleep 0.1; n=`expr $n + 1`; done
if grep -qi '^x1 ' "$deck" && ! grep -qi '^\.subckt mblk' "$deck"; then
  echo "Error: unknown subckt: x1 in 0 mblk"
  exit 1
fi
# (the join with item X: ...and on a device written with ? for its value, as ngspice does)
if grep -q '^[Rr][^ ]* .* ?$' "$deck"; then
  echo "Error: unknown parameter (?)"
  exit 1
fi
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ >> "$out"; fi
echo OL2094-STUB-RAN
exit 0
}
set HOLD [file join $scratch hold.run]
t_wr [file join $BIN standin] [string map [list @RAW@ $RAWF @HOLD@ $HOLD] $STUB] 0755
catch {ase::sim_register ol2094 [file join $BIN standin]}
catch {ase::sim_select ol2094}

## ── THE SHEETS: a bench with one block; a sheet with no block; a block that is not
##    netlisted (spice_ignore on the instance); a block that is a primitive ───────────
set glib [file join $scratch glib]
foreach c {bench plain ign prim incl joinb joinc} { file mkdir [file join $glib $c schematic] }
file mkdir [file join $glib mblk schematic] [file join $glib mblk symbol] [file join $glib pblk symbol]
file mkdir [file join $glib cblk schematic] [file join $glib cblk symbol]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set SRC "C {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}"
set PINS "C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}\nC {devices/lab_pin} 540 0 0 2 {name=l6 lab=0}"
t_wr [file join $glib bench schematic bench.sch] "$head\n$SRC\nC {glib/mblk} 500 0 0 0 {name=x1}\n$PINS\n"
t_wr [file join $glib plain schematic plain.sch] "$head\n$SRC\nC {devices/res} 500 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin} 500 -30 0 0 {name=l5 lab=IN}\nC {devices/lab_pin} 500 30 0 0 {name=l6 lab=0}\n"
t_wr [file join $glib ign schematic ign.sch] "$head\n$SRC\nC {glib/mblk} 500 0 0 0 {name=x1 spice_ignore=true}\n$PINS\n"
t_wr [file join $glib prim schematic prim.sch] "$head\n$SRC\nC {glib/pblk} 500 0 0 0 {name=x1}\n$PINS\n"
## the bench again, with a code block on the sheet that defines the block itself (the way an
## extracted netlist is brought in): its netlist of one level is COMPLETE
t_wr [file join $glib incl schematic incl.sch] "$head\n$SRC\nC {glib/mblk} 500 0 0 0 {name=x1}\n$PINS\nC {devices/code_shown} 0 200 0 0 {name=INC only_toplevel=false value=\".subckt mblk A B\nR1 A B 1k\n.ends\"}\n"
t_wr [file join $glib mblk schematic mblk.sch] "$head\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin} 100 -30 0 0 {name=l3 lab=A}\nC {devices/lab_pin} 100 30 0 0 {name=l4 lab=B}\n"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"%s}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"
t_wr [file join $glib mblk symbol mblk.sym] [format $SYM {}]
## THE JOIN WITH ITEM X (issues 2091, 2092; rows JXY-J1 to JXY-J5): the bench again with a
## device whose value is a script that fails (item X writes ? for the value and a comment
## above the device's line), and a bench whose block's symbol has a stray closing brace in
## its format (item X leaves the block's definition out of the WHOLE netlist and writes a
## comment where it would stand; the shape is that of test_netlist_block_definition_said_2091)
t_wr [file join $glib joinb schematic joinb.sch] "$head\n$SRC\nC {glib/mblk} 500 0 0 0 {name=x1}\n$PINS\nC {devices/res} 700 0 0 0 {name=R2 value=\"tcleval(\[ol2094_no_such_command\])\"}\nC {devices/lab_pin} 700 -30 0 0 {name=l7 lab=IN}\nC {devices/lab_pin} 700 30 0 0 {name=l8 lab=0}\n"
t_wr [file join $glib joinc schematic joinc.sch] "$head\n$SRC\nC {glib/cblk} 500 0 0 0 {name=x1}\n$PINS\n"
t_wr [file join $glib cblk schematic cblk.sch] [t_rd [file join $glib mblk schematic mblk.sch]]
t_wr [file join $glib cblk symbol cblk.sym] [string map [list {format="@name @pinlist @symname"} {format="tcleval(@name @pinlist @symname m=@m\})"} \
  {template="name=x1"} {template="name=x1 m=1"}] [format $SYM {}]]
t_wr [file join $glib pblk symbol pblk.sym] [format $SYM "\nspice_primitive=true"]
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib $glib"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
## the netlist folder: the session of the rows below has no run directory of its own,
## so this folder is where it runs and where the key writes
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

## THE WORDS, as the product says them
set COMMENT "* NETLIST OF ONE LEVEL: the netlist of this sheet alone, the blocks placed on it are not expanded here"
## (the key as Help > Keys names it: the suite reads the table's own line, as the product does)
set KEYS [t_rd [file join $repo src keys.help]]
set KEY {} ; regexp -line {^(\S.*?)\s+Top level only netlist\s*$} $KEYS -> KEY ; set KEY [join $KEY { }]
set SENT "The netlist bench.spice is of one sheet alone: the key that Help > Keys lists as Top level only netlist ($KEY), or the command xschem netlist -nohier, wrote it, and the blocks on that sheet are not expanded in it. If the simulator stopped at a block that is not defined, Simulation > Netlist and Run writes the whole netlist and runs it."
set BRIEF "The netlist lacks the expansion of its blocks (it is of one sheet alone): if a block is not defined, ASE-L's Simulation > Netlist and Run writes the whole netlist"
## WHETHER THE SESSION'S LAST RUN FAILED, for the rows that run no simulator: the session asks
## ase::run_failed (the log of the result in view); these rows answer in its place
proc t_failed {yes} {
  if {![llength [info commands ::ase::t_run_failed_real]]} { rename ::ase::run_failed ::ase::t_run_failed_real }
  if {$yes eq {real}} { rename ::ase::run_failed {} ; rename ::ase::t_run_failed_real ::ase::run_failed ; return }
  proc ::ase::run_failed {key} [list return [expr {$yes ? {exit 1 log /nowhere/x_ase.log} : {}}]]
}
## what a netlist file shows: {second line is the comment, lines that hold the marker,
## .subckt lines of the block, lines that call x1}
proc t_file {f} {
  set d [t_rd $f]
  if {$d eq {NO-FILE}} { return NO-FILE }
  set ls [split $d \n]
  return [list [expr {[lindex $ls 1] eq $::COMMENT}] [regexp -all -nocase {NETLIST OF ONE LEVEL} $d] \
    [regexp -all -line -nocase {^\.subckt mblk} $d] [regexp -all -line -nocase {^x1 } $d]]
}

## ── F1: the command, one level (both arms) ───────────────────────────────────────
t_sheet bench
file delete -force $NL
xschem netlist -nohier
set one [t_rd $NL]
puts "say: the head of a netlist of one level -> [join [lrange [split $one \n] 0 2] { | }]"
check "Y2094-F1 a netlist of one level of a sheet that holds a block (xschem netlist -nohier):\
 the file's second line, under the title line, is the one comment that says what it is;\
 the block is called and not defined" \
  [list [string match {\*\* sch_path: *} [lindex [split $one \n] 0]] [t_file $NL]] {1 {1 1 0 1}}

## ── F2: the key (both arms) ──────────────────────────────────────────────────────
file delete -force $NL
t_key_N
check "Y2094-F2 the key for a netlist of the current level (Shift-N) writes the same file,\
 byte for byte" [list [t_file $NL] [expr {[t_rd $NL] eq $one}]] {{1 1 0 1} 1}

## ── F3: the whole netlist (both arms) ────────────────────────────────────────────
file delete -force $NL
xschem netlist
set whole [t_rd $NL]
check "Y2094-F3 the whole netlist of that sheet holds no such line; the block is defined\
 in it" [t_file $NL] {0 0 1 1}

## ── F4, F5: sheets whose netlist of one level is whole (both arms) ───────────────
proc t_both {cell} {
  t_sheet $cell
  set f [file join $::SHARED $cell.spice]
  file delete -force $f ; xschem netlist -nohier ; set a [t_rd $f]
  file delete -force $f ; xschem netlist ; set b [t_rd $f]
  return [list [regexp -all -nocase {NETLIST OF ONE LEVEL} $a] [expr {$a ne {NO-FILE} && $a eq $b}]]
}
check "Y2094-F4 a sheet with no block: its netlist of one level holds no such line and is,\
 byte for byte, its whole netlist" [t_both plain] {0 1}
## (the whole netlist of `ign` still writes the definition nobody calls, so the two files
## differ there: what counts is that the netlist of one level calls nothing it leaves out)
t_sheet ign
set fi [file join $SHARED ign.spice]
file delete -force $fi ; xschem netlist -nohier
check "Y2094-F5 a block that is not netlisted (spice_ignore on it) is not called, so nothing\
 is left out: no such line. A block that is a primitive (spice_primitive on its symbol)\
 has no definition in any netlist: no such line, and the netlist of one level is the\
 whole one" [list [t_file $fi] [t_both prim]] {{0 0 0 0} {0 1}}

## ── F6: the other formats (both arms) ────────────────────────────────────────────
t_sheet bench
set f6 {}
foreach ty {spectre verilog vhdl tedax} {
  xschem set netlist_type $ty
  xschem set netlist_name ol.$ty
  set f [file join $SHARED ol.$ty]
  file delete -force $f
  catch {xschem netlist -nohier}
  set d [t_rd $f]
  lappend f6 [expr {$d eq {NO-FILE} ? {NO-FILE} : [regexp -all -nocase {NETLIST OF ONE LEVEL} $d]}]
}
xschem set netlist_name {}
xschem set netlist_type spice
check "Y2094-F6 a netlist of one level in Spectre, Verilog, VHDL and tEDAx is written and\
 holds no such line (SPICE only)" $f6 {0 0 0 0}

## ── F7: the reader (both arms) ───────────────────────────────────────────────────
set f1 [t_wr [file join $scratch one.spice] $one]
set f2 [t_wr [file join $scratch bench.spice] $one]
set f3 [t_wr [file join $scratch whole.spice] $whole]
set ls [split $whole \n]
## the writer's words where the writer never puts them: further down, and in the title line
set f4 [t_wr [file join $scratch down.spice] [join [linsert $ls 3 $COMMENT] \n]]
set f5 [t_wr [file join $scratch title.spice] "$COMMENT\n[join [lrange $ls 1 end] \n]"]
## a user's own comment that holds the marker and other words, on the second line
set f6f [t_wr [file join $scratch user.spice] [join [linsert $ls 1 {* NETLIST OF ONE LEVEL: mine, by hand}] \n]]
## the same file in capitals (the reader compares whatever the case)
set f7 [t_wr [file join $scratch bench_flat.spice] [string toupper $one]]
check "Y2094-F7 the netlist file is asked (netlist_one_level_file_why): the sentence with the\
 file's name and the cure for a netlist of one level, also in capitals; the short form\
 for the status line; nothing for the Campaign form, Campaign Results and the export;\
 nothing for the whole netlist, for no file, for the words further down, in the title\
 line, and for another comment with the marker" \
  [list [t_ans netlist_one_level_file_why $f2] [t_ans netlist_one_level_file_why $f2 brief] \
    [t_ans netlist_one_level_file_why $f2 campaign] [t_ans netlist_one_level_file_why $f2 results] \
    [t_ans netlist_one_level_file_why $f2 export] \
    [string map [list bench_flat.spice bench.spice] [t_ans netlist_one_level_file_why $f7]] \
    [t_ans netlist_one_level_file_why $f3] [t_ans netlist_one_level_file_why [file join $scratch nix.spice]] \
    [t_ans netlist_one_level_file_why $f4] [t_ans netlist_one_level_file_why $f5] \
    [t_ans netlist_one_level_file_why $f6f]] \
  [list $SENT $BRIEF {} {} {} $SENT {} {} {} {} {}]

## ── F8: the session asks ITS netlist file (both arms) ────────────────────────────
library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
proc t_bench {key rundir} {
  set st [ase::session_state $key]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name ol2094}
  dict set st sweep {}
  dict set st variables {}
  dict set st outputs {}
  dict set st measurements {}
  ase::session_update $key $st
  return $st
}
set gst [t_bench $gkey {}]
t_sheet bench
file delete -force $NL
t_failed 1
set none [t_ans ase::ui::netlist_lacks_why $gkey]
xschem netlist
set f8 [list $none [t_ans ase::ui::netlist_lacks_why $gkey]]
t_key_N
## the session's last run did NOT fail: nothing is said, whatever the file says of itself
t_failed 0
lappend f8 [t_ans ase::ui::netlist_lacks_why $gkey] [t_ans ase::ui::netlist_lacks_why $gkey brief] \
  [expr {[t_ans netlist_one_level_file_why $NL] eq $SENT}]
## ...its last run FAILED: the sentence, the short form, nothing for a campaign or the export
t_failed 1
lappend f8 [t_ans ase::ui::netlist_lacks_why $gkey] [t_ans ase::ui::netlist_lacks_why $gkey brief] \
  [t_ans ase::ui::netlist_lacks_why $gkey campaign] [t_ans ase::ui::netlist_lacks_why $gkey results] \
  [t_ans ase::ui::netlist_lacks_why $gkey export] \
  [expr {[t_ans ase::run_netlist_file $gst] eq [file normalize $NL]}]
xschem netlist
lappend f8 [t_ans ase::ui::netlist_lacks_why $gkey]
check "Y2094-F8 a session with no run directory of its own: with no netlist and with the\
 whole netlist it says nothing. After the key, with a last run that did not fail, it\
 says nothing in any form though the file says what it is; beside a run that FAILED its\
 netlist file (the one Run simulates) says the sentence, the short form, and nothing for\
 a campaign or the export; the next whole netlist ends it" \
  $f8 [list {} {} {} {} 1 $SENT $BRIEF {} {} {} 1 {}]

## ── F9: a netlist of one level that also lacks a device (both arms) ──────────────
## (issue 1989's comment, as the netlister writes it where the device's line should be)
set LACK "* NOT IN THIS NETLIST: R9 on bench.sch. Its line cannot be worked out: a brace in it has no partner (look at the attributes of R9 and at the format of its symbol)"
set ls1 [split $one \n]
t_wr $NL [join [linsert $ls1 2 $LACK] \n]
t_failed 1
set f9 [list [t_ans ase::ui::netlist_lacks_why $gkey] [t_ans ase::ui::netlist_lacks_why $gkey brief] \
  [string match {campaign: the netlist lacks R9 on bench.sch*} [t_ans ase::ui::netlist_lacks_why $gkey campaign]]]
## a run of that file that did not fail went on without the device: issue 1989's sentence
t_failed 0
lappend f9 [string match {The netlist bench.spice lacks R9 on bench.sch: *} [t_ans ase::ui::netlist_lacks_why $gkey]]
## the same file without the line of one level: issue 1989's sentence, as before
t_failed 1
t_wr $NL [join [linsert [lreplace $ls1 1 1] 1 $LACK] \n]
lappend f9 [string match {The netlist bench.spice lacks R9 on bench.sch: *} [t_ans ase::ui::netlist_lacks_why $gkey]] \
  [string match {The netlist lacks R9: *} [t_ans ase::ui::netlist_lacks_why $gkey brief]]
check "Y2094-F9 a netlist of one level that also lacks a device (issue 1989's comment): beside\
 a run that failed ONE sentence, this one, in the long and the short form, and the\
 Campaign form's words still name the device; beside a run that did not fail issue\
 1989's sentence (the run went on without the device); the same file without the line\
 of one level says issue 1989's sentence as before" $f9 [list $SENT $BRIEF 1 1 1 1]

## ── F10: a netlist of one level written before this change (both arms) ───────────
t_wr $NL [join [lreplace $ls1 1 1] \n]
check "Y2094-F10 a netlist of one level as it was written before this change (no such line)\
 says nothing, in any form, also beside a run that failed" \
  [list [t_file $NL] [t_ans ase::ui::netlist_lacks_why $gkey] [t_ans ase::ui::netlist_lacks_why $gkey brief] \
    [t_ans ase::ui::netlist_lacks_why $gkey campaign]] {{0 0 0 1} {} {} {}}
file delete -force $NL
t_failed real

## ── THE JOIN WITH ITEM X (issues 2091, 2092): rows JXY-J1 to JXY-J4 (both arms) ──────
## A file can be BOTH of one level (this item's line under the title) AND hold comments of
## item X (a device whose value is `?`, a block whose definition is left out). ONE sentence
## per door, never both, never neither where the file lacks something:
##   * the netlist's own doors (the key, the command, Netlist and Run): item X's sentence
##     alone (netlist_unworked_end); this item says nothing there;
##   * the session window (ase::ui::netlist_lacks_why), long and short form: beside a run of
##     a file of one level that FAILED this item's sentence alone; in every other state
##     item X's (the tail of that proc);
##   * the Campaign form's note, the Campaign Results line: item X's, whatever the run did.
## THE MERGED CODE WAS RIGHT AT EVERY ONE OF THESE: the rows pin it. HOW EACH WAS SEEN RED
## (lines taken out of a scratch state of the source, this suite run on the display arm, the
## source put back; the logs are named in doc/claude/left_1915_batch/receipts/R10-JOIN-JX.md):
##   * ase::ui::netlist_lacks_why without its early return of this item's sentence: J1, J2
##     (its form `onelevel`), J3b, J5, J6;
##   * ...without its last line, item X's question: J1, J2, J3b, J6;
##   * ase::ui::do_run_existing without the line that says the sentence at the start: J3b, J6;
##   * ase::ui::log_notice without the line that keeps the start's sentence out of the block
##     at the failed end: J3b;
##   * ase::ui::run_finished without the line that says this item's sentence: J3b, J6;
##   * global_spice_netlist() with the guard off its call of netlist_one_level_note(), and
##     netlist_unworked_end() (src/token.c) without the two lines that take a short form
##     down: J2, J4, J3b, J5;
##   * spice_block_netlist() without its call of netlist_unworked_block(), and
##     netlist_unworked_end() without the line that puts the short form up: J3a, J4, J5.
library_new_view glib joinb ngspice_state1 ngspice_state1
set jpath [xschem cellview_path glib/joinb ngspice_state1]
if {$jpath eq {}} { error "fixture: the join's state view did not resolve" }
set jkey [ase::session_key glib joinb ngspice_state1]
ase::session_open $jkey [file normalize $jpath]
set jst [t_bench $jkey {}]
set NLJ [file join $SHARED joinb.spice]
## item X's words, as the product says them for the ONE thing this file lacks
set XERR {invalid command name "ol2094_no_such_command"}
set XENT [list [list R2 joinb.sch value {} $XERR value]]
set XCMT "* NOT IN THIS NETLIST: the attribute value of R2 on joinb.sch. A question mark is written for it because its script failed: Tcl says $XERR"
set XHEAD {The netlist joinb.spice lacks the attribute value of R2 on joinb.sch: *}
set XBRIEF {The netlist lacks attribute value of R2: its script failed (see the Command window)}
foreach {v form} {XLONG long XCAMP campaign XRES results XEXP export} {
  set $v [netlist_unworked_words_for joinb.spice $XENT $form]
}
set XSHEET [netlist_unworked_words_for {of joinb.sch} $XENT long]
set SENTJ [string map [list bench.spice joinb.spice] $SENT]
## the comments of item X in a netlist's text, each whole (the line breaker continues a
## long comment on lines that start `*+`), with the line each starts at and the line after
proc t_xcomments {text} {
  set out {} ; set ls [split $text \n]
  for {set i 0} {$i < [llength $ls]} {incr i} {
    set l [lindex $ls $i]
    if {[string first {NOT IN THIS NETLIST} $l] < 0} continue
    set at $i
    while {[string range [lindex $ls [expr {$i + 1}]] 0 1] eq {*+}} { incr i ; append l [string range [lindex $ls $i] 2 end] }
    lappend out [list $at $l [lindex $ls [expr {$i + 1}]]]
  }
  return $out
}
## what the session says of its netlist file, in every form a door asks:
## {long brief campaign results export onelevel}
set JFORMS {long brief campaign results export onelevel}
proc t_forms {key} {
  set o {}
  foreach f $::JFORMS { lappend o [t_ans ase::ui::netlist_lacks_why $key $f] }
  return $o
}
## ...named: Y (this item's sentence), X (item X's), - (nothing), else the words themselves
proc t_who {key} {
  set o {}
  foreach f $::JFORMS got [t_forms $key] {
    set w $got
    if {$got eq {}} { set w - } \
    elseif {$got eq $::SENTJ || $got eq $::BRIEF} { set w Y } \
    elseif {($f eq {long} && $got eq $::XLONG) || ($f eq {brief} && $got eq $::XBRIEF) ||
            ($f eq {campaign} && $got eq $::XCAMP) || ($f eq {results} && $got eq $::XRES) ||
            ($f eq {export} && $got eq $::XEXP)} { set w X }
    lappend o $w
  }
  return $o
}

## ── J1: one level, a block AND a device whose value is ? ─────────────────────────
t_sheet joinb
file delete -force $NLJ
xschem netlist -nohier
set j1t [t_rd $NLJ]
set j1l [split $j1t \n]
set j1x [t_xcomments $j1t]
puts "say: JXY-J1 the file -> line 2 {[lindex $j1l 1]} ; item X's comments {$j1x}"
t_failed 1
set j1f [t_who $jkey]
t_failed 0
set j1g [t_who $jkey]
check "JXY-J1 a sheet with a block AND a device whose value is a script that fails, one level\
 (xschem netlist -nohier): the file's second line is this item's comment, item X's comment\
 stands below it, right above the device's line with its ?; the reader of item X's\
 comments (netlist_unworked_read) answers that device alone and not this item's line.\
 The session, beside a run that FAILED: this item's sentence alone in the long and the\
 short form; beside a run that did not fail: item X's in both. The words of the Campaign\
 form's note, of the Campaign Results line and of the export are item X's in both states" \
  [list [string match {\*\* sch_path: *} [lindex $j1l 0]] [expr {[lindex $j1l 1] eq $COMMENT}] \
    [regexp -all -nocase {NETLIST OF ONE LEVEL} $j1t] [llength $j1x] \
    [expr {[lindex $j1x 0 0] > 1}] [expr {[lindex $j1x 0 1] eq $XCMT ? 1 : [lindex $j1x 0 1]}] \
    [regexp -nocase {^R2 \S+ \S+ \?\s*$} [lindex $j1x 0 2]] \
    [expr {[t_ans netlist_unworked_read $j1t] eq $XENT ? 1 : [t_ans netlist_unworked_read $j1t]}] \
    [string match $XHEAD $XLONG] $j1f $j1g] \
  {1 1 1 1 1 1 1 1 1 {Y Y X X X Y} {X X X X X -}}

## ── J2: the whole netlist of the same sheet ──────────────────────────────────────
file delete -force $NLJ
xschem netlist
set j2t [t_rd $NLJ]
set j2x [t_xcomments $j2t]
t_failed 1
set j2f [t_who $jkey]
t_failed 0
set j2g [t_who $jkey]
check "JXY-J2 the whole netlist of that sheet: no line of this item's (the block is defined in\
 it), item X's comment above the device's line; the session says item X's sentence in every\
 form, beside a run that failed and beside one that did not, and never this item's" \
  [list [regexp -all -nocase {NETLIST OF ONE LEVEL} $j2t] [regexp -all -line -nocase {^\.subckt mblk} $j2t] \
    [llength $j2x] [expr {[lindex $j2x 0 1] eq $XCMT ? 1 : [lindex $j2x 0 1]}] \
    [expr {[t_ans netlist_unworked_read $j2t] eq $XENT}] $j2f $j2g] \
  {0 1 1 1 1 {X X X X X -} {X X X X X -}}

## ── J3 (the netlist's own doors; the Run is row JXY-J3b, display arm) ────────────
## the key and the command on that sheet: ONE sentence, item X's, about the sheet; nothing
## of this item's is said or kept; the status line reads item X's short form
proc t_nu {name} { if {[info exists ::netlist_unworked($name)]} { return $::netlist_unworked($name) } ; return {} }
set j3 {}
foreach door {key command} {
  catch {xschem statusmsg { }}
  set n0 [t_nu count] ; if {$n0 eq {}} { set n0 0 }
  file delete -force $NLJ
  if {$door eq {key}} { t_key_N } else { xschem netlist -nohier }
  set n1 [t_nu count] ; if {$n1 eq {}} { set n1 0 }
  lappend j3 [list [expr {$n1 - $n0}] [expr {[t_nu msg] eq $XSHEET ? 1 : [t_nu msg]}] \
    [regexp -all -nocase {one sheet alone|one level} [t_nu msg]] \
    [expr {[t_ans xschem get statusmsg] eq $XBRIEF ? 1 : [t_ans xschem get statusmsg]}] \
    [expr {[lindex [split [t_rd $NLJ] \n] 1] eq $COMMENT}]]
}
check "JXY-J3a at the key for a netlist of the current level and at the command, on the sheet\
 with a block and a device whose value is ?: ONE sentence is said, item X's, about the\
 sheet; it holds nothing of this item's; the status line reads item X's short form; the\
 file written is of one level" $j3 {{1 1 0 1 1} {1 1 0 1 1}}
catch {xschem statusmsg { }}

## ── J4: a block whose symbol's format item X cannot take (issue 2091) ────────────
t_sheet joinc
set NLC [file join $SHARED joinc.spice]
file delete -force $NLC
xschem netlist -nohier
set j4a [t_rd $NLC]
file delete -force $NLC
xschem netlist
set j4b [t_rd $NLC]
puts "say: JXY-J4 one level -> {[t_xcomments $j4a]} lines that call x1 {[regexp -all -inline -line -nocase {^x1 .*$} $j4a]} ; whole -> {[t_xcomments $j4b]}"
check "JXY-J4 a block whose symbol's format has a stray brace (issue 2091), one level: this\
 item's comment at line 2 and NO comment of item X's (the definition is not this file's to\
 hold: nothing of item X's is read from it); the whole netlist of that sheet: no line of\
 this item's, and item X's comment where the definition would stand (its reader answers\
 the block)" \
  [list [expr {[lindex [split $j4a \n] 1] eq $COMMENT}] [llength [t_xcomments $j4a]] [t_ans netlist_unworked_read $j4a] \
    [regexp -all -line -nocase {^x1 } $j4a] \
    [regexp -all -nocase {NETLIST OF ONE LEVEL} $j4b] [llength [t_xcomments $j4b]] \
    [t_ans netlist_unworked_read $j4b] [regexp -all -line -nocase {^\.subckt cblk} $j4b]] \
  [list 1 0 {} 1 0 1 [list [list cblk glib/cblk {} {} {} block]] 0]
file delete -force $NLC $NLJ
t_failed real
catch {xschem statusmsg { }}

## ── F11: A REAL SIMULATOR on a netlist of one level (both arms; needs ngspice on PATH) ──
## Two benches through ASE-L's own launch: `bench` (its block is not in the file: the run
## fails) and `incl` (a code block on the sheet defines the block: the file is complete and
## the run ends well). The simulator must take the comment at line 2 and still read line 1
## as the title; the sentence stands beside the run that failed and not beside the other.
set NG [lindex [auto_execok ngspice] 0]
if {$NG eq {}} {
  puts "skip: Y2094-F11 no ngspice on PATH, so the rows that run a simulator on a netlist of one level did not run"
} else {
  ## (the suite's stand-in simulator is the one selected: this row names the real one)
  catch {ase::sim_register real2094 $NG}
  set f11 {}
  foreach which {bench incl} {
    t_sheet $which
    set src [file join $SHARED $which.spice]
    file delete -force $src ; xschem netlist -nohier
    set text [t_rd $src]
    set d [file normalize [file join $scratch real_$which]]
    file mkdir $d
    ## the simulator reads this in its run directory: two threads, whatever the machine has
    t_wr [file join $d .spiceinit] "set num_threads=2\n"
    set st [ase::state_default]
    dict set st design [dict create lib L2094 cell $which view schematic]
    dict set st rundir $d
    dict set st simulator ngspice
    dict set st sim_entry {name real2094}
    dict set st analyses {{type op enabled 1}}
    dict set st outputs [list [dict create name vin expr v(in) save 1 plot 0]]
    dict set st measurements {}
    set sp [file join $scratch real_$which.state]
    ase::state_save $sp $st
    set key L2094/$which/real
    catch {ase::session_close $key}
    ase::session_open $key $sp
    set nl [t_wr [file join $d $which.spice] $text]
    set rc [catch {ase::run_deck [ase::session_state $key] $nl} id]
    if {!$rc} { catch {ase::wait $id} }
    set deck {} ; foreach g [glob -nocomplain -directory $d *_ase.spice] { set deck [t_rd $g] }
    set log {} ; foreach g [glob -nocomplain -directory $d *_ase.log] { set log [t_rd $g] }
    set dl [split $deck \n]
    set vin {}
    catch {set vin [dict get [[ase::backend_hook ngspice result_probe] [ase::session_state $key] {}] vin]}
    set circ {} ; regexp -line -nocase {^Circuit: .*$} $log circ
    puts "say: real simulator, $which -> rc=$rc failed={[t_ans ase::run_failed $key]} vin={$vin} deck line 1 {[lindex $dl 0]} ; the simulator's title line {$circ} ; values {[t_ans [ase::backend_hook ngspice result_probe] [ase::session_state $key] {}]}"
    lappend f11 [list $rc \
      [string match {\*\* sch_path: *} [lindex [split $text \n] 0]] [expr {[lindex [split $text \n] 1] eq $COMMENT}] \
      [regexp -all -line -nocase {^\.subckt mblk} $text] \
      [string match {\*\* sch_path: *} [lindex $dl 0]] [expr {[lindex $dl 1] eq $COMMENT}] \
      [regexp -nocase -line {^Circuit: \*\* sch_path: } $log] \
      [expr {[t_ans ase::run_failed $key] ne {}}] [expr {$vin ne {} && abs($vin - 1.0) < 1e-6}] \
      [expr {[t_ans ase::ui::netlist_lacks_why $key] eq [string map [list bench.spice $which.spice] $SENT] ? {SENTENCE} : [t_ans ase::ui::netlist_lacks_why $key]}]]
    catch {ase::session_close $key}
  }
  check "Y2094-F11 a real simulator on a netlist of one level, the comment at line 2: it reads\
 line 1 as the title in both. The bench whose block is not in the file: the run fails\
 and the sentence stands beside it. The bench that defines its block itself (a code\
 block on the sheet): the file is complete, the run ends well, v(in) reads 1, and\
 NOTHING is said" $f11 {{0 1 1 0 1 1 1 1 0 SENTENCE} {0 1 1 1 1 1 1 0 1 {}}}
}

if {!$HAVEX} {
  puts "skip: Y2094-W1 W2 W3 W4 W5 W6 W7 JXY-J3b JXY-J6 JXY-J5 the session window's status bar, the Simulation Log and the Command window at Run (they need the session window: no display on this arm)"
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
proc t_menu {which {top {}}} {
  if {$top eq {}} { set top $::gtop }
  switch -- $which {
    run      { $top.mb.sim invoke [ase::ui::lbl_run] }
    nlrun    { $top.mb.sim invoke [ase::ui::lbl_netlist_and_run] }
  }
  update
}
## the Simulation Log's text, and how often it holds `text` under ASE-L's own head line
proc t_log {{top {}}} {
  if {$top eq {}} { set top $::gtop }
  set t {} ; catch {set t [$top.logwin.t get 1.0 {end - 1 chars}]} ; return $t
}
proc t_count {hay needle} {
  set n 0 ; set i 0
  while {[set i [string first $needle $hay $i]] >= 0} { incr n ; incr i [string length $needle] }
  return $n
}
## the design's window made current, as Session > Design Window does it
proc t_design {{key {}}} {
  if {$key eq {}} { set key $::gkey }
  catch {ase::ui::design_window $key}
  update
  xschem set netlist_type spice
  set ::netlist_dir $::SHARED
}
set gst [t_bench $gkey {}]
ase::ui::populate $gkey
ase::ui::set_status $gkey idle
update
set HEAD [ase::ui::lbl_log_notice]

## ── W1: the card. Netlist and Run; the key at the top; Simulation > Run. ─────────
t_design
t_menu nlrun ; t_ended
set w1 [list [t_sc] [t_why] [t_file $NL]]
t_design
t_key_N
lappend w1 [t_file $NL]
t_hear
t_menu run ; t_ended
puts "say: Run of a netlist of one level -> [t_sc] {[t_why]}"
set lg [t_log]
lappend w1 [t_sc] [expr {[t_why] eq $SENT ? 1 : [t_why]}] [t_said $SENT] \
  [t_count $lg $SENT] [t_count $lg $HEAD]
check "Y2094-W1 Netlist and Run (green Ready, no line); the key at the top writes the sheet\
 alone into the session's netlist; Simulation > Run then ends in the red Error of the\
 simulator AND the sentence with its cure stands over the status bar, in view and\
 wrapped, is said once in the Command window, and is in the Simulation Log under\
 ASE-L's own head line" \
  $w1 {{{Status: Ready} Green} {} {0 0 1 1} {1 1 0 1} {{Status: Error} red} 1 1 1 1}

## ── W2: the cure as it is written, right after that failure ──────────────────────
t_hear
t_menu nlrun ; t_ended
check "Y2094-W2 the cure followed (Simulation > Netlist and Run): the whole netlist is\
 written, the run ends on the green Ready, the line is gone and is not said again" \
  [list [t_sc] [t_why] [t_file $NL] [t_said $SENT]] {{{Status: Ready} Green} {} {0 0 1 1} 0}

## ── W3: a second session window on the same netlist folder, opened after the key ──
t_design
t_key_N
t_menu run ; t_ended
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
t_bench $gkey2 {}
ase::open_state glib bench ngspice_state2
update
set gtop2 [ase::ui::window_for $gkey2]
catch {ase::ui::populate $gkey2} ; catch {ase::ui::set_status $gkey2 idle} ; update
check "Y2094-W3 after the key and a Run that failed, a second session window on the same\
 netlist file and the same results says the sentence at its opening, with its status\
 word as it was" \
  [list [expr {[t_why $gtop2] eq $SENT ? 1 : [t_why $gtop2]}] [lindex [t_sc $gtop2] 0]] {1 {Status: Ready}}
catch {ase::ui::close_window $gkey2}
catch {destroy $gtop2}
update

## ── W4: a session with a run directory of its own ────────────────────────────────
library_new_view glib bench ngspice_state3 ngspice_state3
set gkey3 [ase::session_key glib bench ngspice_state3]
ase::session_open $gkey3 [file normalize [xschem cellview_path glib/bench ngspice_state3]]
set GRUN3 [file join $scratch grun3]
file mkdir $GRUN3
t_bench $gkey3 $GRUN3
ase::open_state glib bench ngspice_state3
update
set gtop3 [ase::ui::window_for $gkey3]
catch {ase::ui::populate $gkey3} ; catch {ase::ui::set_status $gkey3 idle} ; update
set NL3 [file join $GRUN3 bench.spice]
t_design
t_menu nlrun $gtop3 ; t_ended $gkey3
set w4 [list [t_sc $gtop3] [t_why $gtop3] [t_file $NL3]]
set was [t_rd $NL3]
t_design
set ::netlist_dir $SHARED
t_key_N
lappend w4 [expr {[t_rd $NL3] eq $was}] [t_file $NL]
t_hear
t_menu run $gtop3 ; t_ended $gkey3
lappend w4 [t_sc $gtop3] [t_why $gtop3] [t_said $SENT]
check "Y2094-W4 a session with a run directory of its own: the key writes into the netlist\
 folder and leaves that session's netlist as it was; its Run ends on the green Ready\
 and says no such line" \
  $w4 {{{Status: Ready} Green} {} {0 0 1 1} 1 {1 1 0 1} {{Status: Ready} Green} {} 0}
catch {ase::ui::close_window $gkey3}
catch {destroy $gtop3}
update

## ── W5: a run that ENDS WELL on such a file says nothing ─────────────────────────
## (the block defined in the file itself, as a bench does that brings its block's netlist in)
t_design
set ::netlist_dir $SHARED
t_key_N
set d [t_rd $NL]
set at [string last "\n.end" $d]
t_wr $NL "[string range $d 0 $at].subckt mblk A B\nR1 A B 1k\n.ends\n[string range $d [expr {$at + 1}] end]"
t_hear
t_menu run ; t_ended
set lg [t_log]
check "Y2094-W5 a netlist of one level that the simulator takes (the block defined in it): Run\
 ends on the green Ready and NOTHING is said: no line over the status bar, nothing in the\
 Command window, nothing of ASE-L's in the Simulation Log; the file still says what it\
 is" \
  [list [t_sc] [t_why] [t_said $SENT] [t_count $lg $SENT] [expr {[lindex [split [t_rd $NL] \n] 1] eq $COMMENT}]] \
  {{{Status: Ready} Green} {} 0 0 1}

## ── W6: Run pressed twice on the file the key wrote: said once per failed run ──────
t_design
set ::netlist_dir $SHARED
t_key_N
t_menu run ; t_ended
t_hear
t_menu run ; t_ended
set lg [t_log]
set w6 [list [t_sc] [expr {[t_why] eq $SENT ? 1 : [t_why]}] [t_said $SENT] [t_count $lg $SENT]]
t_hear
t_menu nlrun ; t_ended
lappend w6 [t_sc] [t_why] [t_said $SENT]
check "Y2094-W6 Run pressed again on the file the key wrote: the red Error and the sentence\
 again, said ONCE in the Command window for that run and once in its Simulation Log;\
 Netlist and Run then ends on the green Ready with nothing said" \
  $w6 {{{Status: Error} red} 1 1 1 {{Status: Ready} Green} {} 0}

## ── W7: the file the key wrote ALSO lacks a device (issue 1989's comment): which sentence when ──
t_design
set ::netlist_dir $SHARED
t_key_N
t_wr $NL [join [linsert [split [t_rd $NL] \n] 2 $LACK] \n]
t_hear
t_menu run ; t_ended
set lg [t_log]
## the Simulation Log of that run: its first lines are the start's (issue 1989's sentence, as
## for any earlier netlist that lacks a device); the block at its failed end holds this
## sentence ALONE, as the status bar does
set endblock [string range $lg [string last $HEAD $lg] end]
set w7 [list [t_sc] [expr {[t_why] eq $SENT ? 1 : [t_why]}] [t_said $SENT] \
  [t_heard {The netlist bench.spice lacks R9 on bench.sch: *}] \
  [t_count $lg $HEAD] [t_count $lg {The netlist bench.spice lacks R9 on bench.sch}] [t_count $lg $SENT] \
  [t_count $endblock $SENT] [t_count $endblock {The netlist bench.spice lacks R9 on bench.sch}]]
t_menu nlrun ; t_ended
lappend w7 [t_sc] [t_why]
check "Y2094-W7 a file of one level that also lacks a device, Run: issue 1989's sentence is\
 said at the start of the run as for any earlier netlist (once, and the first lines of\
 the Simulation Log); the run fails, and what stands then is this sentence alone, said\
 once: over the status bar, in the Command window, and in the block at the end of the\
 Simulation Log, which does not say issue 1989's sentence again; Netlist and Run ends on\
 the green Ready with no line" $w7 {{{Status: Error} red} 1 1 1 2 1 1 1 0 {{Status: Ready} Green} {}}

## ── THE JOIN WITH ITEM X at the session window: rows JXY-J3b and JXY-J5 ──────────
## the Command window as a designer reads it: how many of its lines since t_ciw_mark are
## `sentence`, and how many hold words of this item's sentence
proc t_ciw_mark {} { catch {update} ; set ::t_ciw0 1 ; catch {set ::t_ciw0 [lindex [split [.ciw.l.t index end] .] 0]} }
proc t_ciw_lines {} {
  catch {update}
  if {![winfo exists .ciw.l.t]} { return NO-COMMAND-WINDOW }
  return [split [.ciw.l.t get "$::t_ciw0.0 - 1 lines" end] \n]
}
proc t_ciw {sentence} {
  set n 0
  foreach l [t_ciw_lines] { if {$l eq $sentence} { incr n } }
  return $n
}
proc t_ciw_y {} {
  set n 0
  foreach l [t_ciw_lines] { if {[regexp -nocase {of one sheet alone|netlist of one level} $l]} { incr n } }
  return $n
}
## the schematic window's status line, when the editor is idle (the end of a run writes
## it then: ase::ui::lacks_field_again)
proc t_field {} {
  catch {update} ; after 50 ; catch {update}
  return [string trim [t_ans xschem get statusmsg]]
}
## what a move of the pointer in the sheet writes there: the hold of a line just said is over
proc t_pointer {} { catch {xschem statusmsg {mouse = 10 20}} }
## the entry `Netlist` of the menu bar of the window the editor is on
proc t_menu_netlist {} { [xschem get top_path].menubar invoke Netlist ; catch {update} }
## (the Command window is made when a session starts with a display; a suite's start has
## none until it asks, as test_netlist_block_definition_said_2091 does)
if {![winfo exists .ciw.l.t]} { catch {ciw_create} ; update }
ase::open_state glib joinb ngspice_state1
update
set jtop [ase::ui::window_for $jkey]
if {$jtop eq {} || ![winfo exists $jtop]} { error "fixture: no session window for the join's bench" }
t_bench $jkey {}
catch {ase::ui::populate $jkey} ; catch {ase::ui::set_status $jkey idle} ; update

## ── J3b: Netlist and Run, the key, Run, Run again, the cure ──────────────────────
## (a) Netlist and Run: the whole netlist; the simulator stops at the device written with ?
t_design $jkey
t_ciw_mark
t_menu nlrun $jtop ; t_ended $jkey
set j3a [list [t_sc $jtop] [expr {[t_why $jtop] eq $XLONG ? {X} : [t_why $jtop]}] [t_ciw $XSHEET] [t_ciw_y] \
  [regexp -all -nocase {NETLIST OF ONE LEVEL} [t_rd $NLJ]]]
## (b) the key at the top of that sheet
t_design $jkey
t_ciw_mark
t_key_N
set j3k [list [t_ciw $XSHEET] [t_ciw $XLONG] [t_ciw_y] [expr {[t_field] eq $XBRIEF ? {X} : [t_field]}] \
  [expr {[lindex [split [t_rd $NLJ] \n] 1] eq $COMMENT}]]
t_pointer
## (c) Run of that file, and (d) Run pressed again: each starts with item X's sentence about
## the FILE, once, which stands over the bar WHILE the run goes on (the stand-in waits until
## the row has read the window), and ends failed with this item's alone, once
set j3r {}
foreach press {first again} {
  t_ciw_mark
  t_wr $HOLD x
  t_menu run $jtop
  set during [list [lindex [t_sc $jtop] 0] [expr {[t_why $jtop] eq $XLONG ? {X} : [t_why $jtop]}] [t_ciw $SENTJ]]
  file delete -force $HOLD
  t_ended $jkey
  set lg [t_log $jtop]
  set first [string range $lg 0 [expr {[string first $HEAD $lg [expr {[string first $HEAD $lg] + 1}]] - 1}]]
  set endblock [string range $lg [string last $HEAD $lg] end]
  lappend j3r [list $during [t_sc $jtop] [expr {[t_why $jtop] eq $SENTJ ? {Y} : [t_why $jtop]}] \
    [t_ciw $XLONG] [t_ciw $SENTJ] [t_ciw $XSHEET] \
    [t_count $lg $HEAD] [t_count $first $XLONG] [t_count $first $SENTJ] \
    [t_count $endblock $SENTJ] [t_count $endblock {lacks the attribute value of R2}] \
    [expr {[t_field] eq $BRIEF ? {Y} : [t_field]}]]
  t_pointer
}
puts "say: JXY-J3b Run of a file of one level that also holds item X's comment -> [lindex $j3r 0]"
## (d2) what a change of that window's status asks (ase::ui::nocards_show: the line it puts
## over the bar), and a second session window opened on the same file and the same results
set j3w [list [expr {[t_ans ase::ui::nocards_show $jkey] eq $SENTJ ? {Y} : [t_ans ase::ui::nocards_show $jkey]}]]
library_new_view glib joinb ngspice_state2 ngspice_state2
set jkey2 [ase::session_key glib joinb ngspice_state2]
ase::session_open $jkey2 [file normalize [xschem cellview_path glib/joinb ngspice_state2]]
t_bench $jkey2 {}
ase::open_state glib joinb ngspice_state2
update
set jtop2 [ase::ui::window_for $jkey2]
catch {ase::ui::populate $jkey2} ; catch {ase::ui::set_status $jkey2 idle} ; update
lappend j3w [expr {[t_why $jtop2] eq $SENTJ ? {Y} : [t_why $jtop2]}]
## (e) the cure this item's sentence names: the whole netlist again; item X's sentence at
## the netlist, and over the bar of the run that stops at the device; nothing of this item's
t_design $jkey
t_ciw_mark
t_menu nlrun $jtop ; t_ended $jkey
set j3e [list [t_sc $jtop] [expr {[t_why $jtop] eq $XLONG ? {X} : [t_why $jtop]}] [t_ciw $XSHEET] [t_ciw_y] \
  [expr {[t_field] eq $XBRIEF ? {X} : [t_field]}]]
## ...and the second window at its next change of status: item X's, alone
catch {ase::ui::set_status $jkey2 idle} ; update
lappend j3w [expr {[t_why $jtop2] eq $XLONG ? {X} : [t_why $jtop2]}]
catch {ase::ui::close_window $jkey2}
catch {destroy $jtop2}
update
check "JXY-J3b the session window of a bench with a block AND a device whose value is ?.\
 Netlist and Run: item X's sentence at the netlist, once, and over the bar of the run, which\
 stops at that device; nothing of this item's. The key: item X's sentence about the sheet, once, in\
 the Command window, nothing of this item's, item X's short form on the status line. Run of\
 that file, and Run again: each says item X's sentence about the file ONCE, at its start\
 (the Command window; the first lines of the Simulation Log; over the status bar while the\
 run goes on, where nothing of this item's is said yet), and at its failed end this\
 item's sentence ALONE, once: over the status bar, in the Command window, in the last\
 block of the Simulation Log, and in its short form on the schematic window's status line.\
 A change of that window's status then, and a second session window opened on that file:\
 this item's sentence alone. The cure (Netlist and Run): item X's sentence again, at the\
 netlist and over the bar, and nothing of this item's; the second window says item X's\
 alone at its next change of status" \
  [list $j3a $j3k $j3r $j3e $j3w] \
  [list {{{Status: Error} red} X 1 0 0} {1 0 0 X 1} \
    {{{{Status: Running} X 0} {{Status: Error} red} Y 1 1 0 2 1 0 1 0 Y} {{{Status: Running} X 0} {{Status: Error} red} Y 1 1 0 2 1 0 1 0 Y}} \
    {{{Status: Error} red} X 1 0 X} {Y Y X}]

## ── J6: AS BUILT, AN OPEN CARD OF THE JOIN (receipt R10-JOIN-JX, `A file of one level that
##    is complete and holds a value written as ?`) ────────────────────────────────────
## The file the key wrote, with the block's definition in it (as a bench does that brings its
## block's netlist in itself: row W5) AND the device written with ?. The simulator stops at
## the device (both real ones do: `unknown parameter (?)`). Run says item X's sentence, which
## names that device, at its start; at its failed end this item's sentence stands ALONE (the
## rule of rows F9 and W7: one sentence beside a failed run of a file of one level), though
## the cure it names as a condition is not this run's. The cure followed all the same
## (Netlist and Run) says item X's sentence at the netlist and over the bar.
t_design $jkey
set ::netlist_dir $SHARED
t_key_N
t_pointer
set d [t_rd $NLJ]
set at [string last "\n.end" $d]
t_wr $NLJ "[string range $d 0 $at].subckt mblk A B\nR1 A B 1k\n.ends\n[string range $d [expr {$at + 1}] end]"
t_ciw_mark
t_menu run $jtop ; t_ended $jkey
set lg [t_log $jtop]
set j6 [list [t_sc $jtop] [expr {[t_why $jtop] eq $SENTJ ? {Y} : [t_why $jtop]}] [t_ciw $XLONG] [t_ciw $SENTJ] \
  [regexp -all {unknown parameter} $lg] [regexp -all {unknown subckt} $lg] \
  [t_count [string range $lg 0 [expr {[string first $HEAD $lg [expr {[string first $HEAD $lg] + 1}]] - 1}]] $XLONG]]
t_design $jkey
t_ciw_mark
t_menu nlrun $jtop ; t_ended $jkey
lappend j6 [t_sc $jtop] [expr {[t_why $jtop] eq $XLONG ? {X} : [t_why $jtop]}] [t_ciw $XSHEET] [t_ciw_y]
check "JXY-J6 (as built; an open card of the join) a file of one level that is complete (the\
 block is defined in it) and holds a device written with ?: the simulator stops at the\
 device; Run says item X's sentence, which names it, once at its start (the Command window,\
 the first lines of the Simulation Log), and at its failed end this item's sentence alone;\
 Netlist and Run then says item X's at the netlist and over the bar, nothing of this item's" \
  $j6 {{{Status: Error} red} Y 1 1 1 0 1 {{Status: Error} red} X 1 0}

## ── J5: the schematic window's status line after the failed Run ──────────────────
## (a) the bench whose whole netlist lacks nothing: this item's short form stands at the
## end of the failed Run and goes down at the next netlist asked from that window
t_design
set ::netlist_dir $SHARED
t_key_N
t_pointer
t_menu run ; t_ended
set j5 [list [expr {[t_field] eq $BRIEF ? {Y} : [t_field]}]]
t_design
t_ciw_mark
t_menu_netlist
lappend j5 [t_field] [t_file $NL] [t_ciw_y]
## (b) the bench whose whole netlist still lacks a value: item X's short form comes up in
## its place (the status line never reads both, and is never left on this item's words
## over a whole netlist)
t_design $jkey
set ::netlist_dir $SHARED
t_key_N
t_pointer
t_menu run $jtop ; t_ended $jkey
lappend j5 [expr {[t_field] eq $BRIEF ? {Y} : [t_field]}]
t_design $jkey
t_ciw_mark
t_menu_netlist
lappend j5 [expr {[t_field] eq $XBRIEF ? {X} : [t_field]}] [regexp -all -nocase {NETLIST OF ONE LEVEL} [t_rd $NLJ]] \
  [t_ciw $XSHEET] [t_ciw_y]
check "JXY-J5 the schematic window's status line: at the end of the failed Run of a file of\
 one level it reads this item's short form; the next whole netlist asked from that window\
 (the menu bar's Netlist) takes it down when that netlist lacks nothing, and nothing is said;\
 when the whole netlist still lacks a value it puts item X's short form in its place and\
 says item X's sentence about the sheet, once, in the Command window, nothing of this item's" \
  $j5 {Y {} {0 0 1 1} 0 Y X 0 1 0}
catch {ase::ui::close_window $jkey}
catch {destroy $jtop}
update
catch {ase::ui::close_window $gkey}
update
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
set ::autosave_backup 0
catch {xschem set modified 0}
t_finish
