# test_ase_bus_save_says_it_2129.tcl -- issue 2129: a Saves row of a device's current under an
# instance of a bus says that it will hold nothing, in the Command window and in the row's
# cell, and names the two cures (doc/claude/issues/2129-*.md; the card
# `saves-row-of-a-devices-current-under-an-instance-of-a-bus-saves-nothing-in-silence`, `say`).
#
# Run:  tests/headless/run_suites.sh [--nogui] test_ase_bus_save_says_it_2129
#
#   J2129-P  both arms, no window:
#     P1  which rows are such a row (ase::output_bus_current): the current's wrapper round a
#         device whose path holds an instance of a bus; not a device under names of their
#         own, not a source's current, not a voltage, not a device that is itself a bus
#     P2  the rows of a state that are such a save now: ticked ones, each text once
#     P3  the sentence, word for word: one row; several rows (one sentence, a count); the
#         cell's form; nothing for no row
#     P4  the row's cell: the sentence for a ticked row, also under `Save all currents`;
#         what it read before for every other row and for the row unticked
#     P5  the save line is written as it was (the row as typed; a device under names of
#         their own without its wrapper)
#     P7  the instance of a bus is the path up to and with the last bracketed level (a
#         PDK's device in its wrapper, two levels each way); the cure's row under it
#     P6  a REAL simulator through ASE-L's own deck (needs ngspice on PATH): the row under
#         the bus is not in the results; the row the sentence names (a 0 V source in
#         series inside the block) and the row under a name of its own are
#   J2129-U  on a display, the session window:
#     U1  the Save of such a row ticked by a click in the Saves tab: said once in the
#         Command window; the row's cell reads the sentence and its tip the whole of it
#     U2  unticked: the cell is as before; ticked again: said again, once
#     U3  Netlist > Recreate with the row ticked and said: not said again; a row under
#         names of its own ticked: nothing said
#     U4  a state that holds three such rows ticked, Netlist > Recreate: ONE sentence with
#         a count; Recreate again: nothing
#     U5  Simulation > Netlist and Run with a new such row (a stand-in simulator): said
#         once at the run's start; Run again: nothing
#     U6  a second session window on the same bench without such a row: its cells and what
#         it is told are untouched
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch bus_save_says_it_2129]
source [file join [file dirname [info script]] quit_road_lib.tcl]

set BUS {i(@m.x1[1].m1[id])}
set OWN {i(@m.xd1.m1[id])}
set TAIL {the simulator saves no current of a device under an instance of a bus (x1[1]); put a 0 V source in series with the device inside the block and save that source's current (a source Vsense there is the row i(v.x1[1].vsense)), or place the block's instances one by one under names of their own}
set SENT "ase: the Saves row $BUS will hold nothing: $TAIL"
set CELL "not saved: $TAIL"
proc row {ex {save 0} {plot 0}} { return [dict create name {} expr $ex plot $plot save $save] }
proc ans {args} { if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" } ; return $r }
# what the Command window was told through ASE-L's own channel, since t_hear
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc t_hear {} { set ::t_echo {} }
proc t_said {text} { set n 0 ; foreach a $::t_echo { if {[lindex $a 0] eq $text} { incr n } } ; return $n }
proc t_heard {pat} { set n 0 ; foreach a $::t_echo { if {[string match $pat [lindex $a 0]]} { incr n } } ; return $n }

if {[catch {

group P {
  set p1 {}
  foreach ex [list $BUS {I(@m.x1[1].m1[id])} {-i(@m.x1[0].x2.m1[id])} {i(@m.x2.x1[3].msky130_fd_pr__nfet_01v8[id])} {i(@r.x1[1].r1[i])} \
                   $OWN {i(@m1[id])} {i(@m1[1][id])} {i(@m.x1.m1[1][id])} {i(v.x1[1].vsense)} {v(@m.x1[1].m1[vgs])} {@m.x1[1].m1[id]} \
                   {v(x1[1].out)} {i(@m.x1[1].m1[id]) 2 *} {} {i(vdd)}] {
    lappend p1 [ans ase::output_bus_current $ex]
  }
  check "J2129-P1 which rows are a device's current under an instance of a bus (ase::output_bus_current answers the path of the instances): the current's wrapper in either case, one leading minus, a block inside the bus instance, a bus instance inside a block, a resistor; NOT a device under names of their own, a device at the top, a device that is itself placed as a bus (at the top, in a block), a source's current under the bus instance, a voltage of the device, the name without the wrapper, a node, an expression, nothing, a source at the top" \
    $p1 {{x1[1]} {x1[1]} {x1[0]} {x2.x1[3]} {x1[1]} {} {} {} {} {} {} {} {} {} {} {}}

  set st [ase::state_default]
  dict set st outputs [list [row v(a) 1] [row $BUS 1] [row $OWN 1] [row {i(@m.x1[0].m1[id])} 0] [row $BUS 1] [row {-i(@m.x2[3].m1[id])} 1]]
  check "J2129-P2 the rows of a state that are such a save now (ase::bus_save_rows): the ticked ones, each text once, in the table's order; not the unticked one, not a voltage, not a device under names of its own; none in an empty state" \
    [list [ans ase::bus_save_rows $st] [ans ase::bus_save_rows [ase::state_default]] [ans ase::bus_save_rows {}]] \
    [list [list $BUS {-i(@m.x2[3].m1[id])}] {} {}]

  puts "say: the sentence -> [ans ase::bus_save_why [list $BUS]]"
  check "J2129-P3 the sentence, word for word (ase::bus_save_why): for one row it names the row, says that it will hold nothing and why, and names both cures (the 0 V source in series, with the row to save; instances under names of their own); for three rows ONE sentence with the first row and a count; the cell's form starts `not saved:`; nothing for no row and for a row that is not such a row" \
    [list [ans ase::bus_save_why [list $BUS]] \
          [ans ase::bus_save_why [list $BUS {i(@m.x1[0].m1[id])} {i(@m.x2[3].m1[id])}]] \
          [ans ase::bus_save_why [list $BUS] cell] [ans ase::bus_save_why {}] [ans ase::bus_save_why [list $OWN]]] \
    [list $SENT "ase: 3 Saves rows will hold nothing ($BUS and 2 more): $TAIL" $CELL {} {}]

  set sti [ase::state_default] ; dict set sti save_all_i 1
  check "J2129-P4 the row's Save Options cell (ase::ui::bus_save_cell): the sentence for such a row with its Save ticked, also under Save all currents (the blanket saves no such device either); the row unticked, a device under names of its own, a voltage and a source's current read what they read (blank; `alli` under the blanket for a current)" \
    [list [ans ase::ui::bus_save_cell [ase::state_default] [row $BUS 1]] [ans ase::ui::bus_save_cell $sti [row $BUS 1]] \
          [ans ase::ui::bus_save_cell [ase::state_default] [row $BUS 0]] [ans ase::ui::bus_save_cell $sti [row $BUS 0]] \
          [ans ase::ui::bus_save_cell [ase::state_default] [row $OWN 1]] [ans ase::ui::bus_save_cell $sti [row $OWN 1]] \
          [ans ase::ui::bus_save_cell [ase::state_default] [row v(a) 1]] [ans ase::ui::bus_save_cell $sti [row {i(v.x1[1].vsense)} 1]]] \
    [list $CELL $CELL {} alli {} alli {} alli]

  set st [ase::state_default]
  dict set st outputs [list [row $BUS 1] [row $OWN 1] [row {i(v.x1[1].vsense)} 1]]
  check "J2129-P5 the save lines are written as they were: the row under the bus as it is typed, the device under names of its own without the wrapper (issue 2095), the source's current as typed" \
    [ans ase::output_save_cards $st] [list $BUS {@m.xd1.m1[id]} {i(v.x1[1].vsense)}]

  # --- P7 (repair pass 1): the instance of a bus is the path up to and with the LAST
  # bracketed level, and the cure's row is spelled under that path; nothing below it
  set p7 {}
  foreach {ex path} {{i(@m.x4[1].xm1.msky130_fd_pr__nfet_01v8[id])} {x4[1]} {i(@m.x1[1].x2.m1[id])} {x1[1]}
                     {i(@m.x1.x2[0].m1[id])} {x1.x2[0]} {i(@m.x1[1].x2[0].m1[id])} {x1[1].x2[0]}} {
    set w [ans ase::bus_save_why [list $ex]]
    set i [string first {will hold nothing: } $w]
    set t [expr {$i < 0 ? {} : [string range $w $i end]}]
    set below 0
    set at 0
    while {[set k [string first "$path." $t $at]] >= 0} {
      if {[string range $t $k [expr {$k + [string length "$path.vsense"] - 1}]] ne "$path.vsense"} { incr below }
      set at [expr {$k + 1}]
    }
    lappend p7 [list [ans ase::output_bus_current $ex] \
      [expr {[string first "under an instance of a bus ($path);" $t] >= 0}] \
      [expr {[string first "is the row i(v.$path.vsense))" $t] >= 0}] $below]
  }
  puts "say: the sentence for a device of the PDK -> [ans ase::bus_save_why [list {i(@m.x4[1].xm1.msky130_fd_pr__nfet_01v8[id])}]]"
  check "J2129-P7 the instance of a bus the sentence names is the path up to and with the LAST bracketed level, and the cure's row is spelled under that path: a PDK's device in its wrapper under x4\[1\] (x4\[1\], not the wrapper xm1), a block inside the bus instance (x1\[1\]), a bus instance inside a block (x1.x2\[0\]), a bus instance inside a bus instance (x1\[1\].x2\[0\]); nothing below that level is spelled after the row's own name (for each: the path; the sentence names it; the row i(v.<path>.vsense); names below it)" \
    $p7 {{{x4[1]} 1 1 0} {{x1[1]} 1 1 0} {{x1.x2[0]} 1 1 0} {{x1[1].x2[0]} 1 1 0}}

  # --- P6: a real simulator, through ASE-L's own deck
  set NG [lindex [auto_execok ngspice] 0]
  if {$NG eq {}} {
    puts "skip: J2129-P6 no ngspice on PATH, so the row that runs a simulator on a block placed as a bus did not run"
  } else {
    catch {ase::sim_register real2129 $NG}
    set d [file normalize [file join $scratch real_bus]]
    file mkdir $d
    ## the simulator reads this in its run directory: two threads, whatever the machine has
    wfile [file join $d .spiceinit] "set num_threads=2"
    set text "** sch_path: bus2129\nvdd d 0 1.8\nvg g 0 1.8\nx1\[1\] d g 0 sub\nx1\[0\] d g 0 sub\nxd1 d g 0 sub\n.subckt sub d g s\nvsense d di 0\nm1 di g s s nm w=1u l=1u\n.ends\n.model nm nmos level=1\n.end"
    set st [ase::state_default]
    dict set st design [dict create lib L2129 cell busb view schematic]
    dict set st rundir $d
    dict set st simulator ngspice
    dict set st sim_entry {name real2129}
    dict set st analyses {{type op enabled 1}}
    dict set st outputs [list [row $BUS 1] [row {i(v.x1[1].vsense)} 1] [row $OWN 1]]
    dict set st measurements {}
    set sp [file join $scratch real_bus.state]
    ase::state_save $sp $st
    set key L2129/busb/real
    catch {ase::session_close $key}
    ase::session_open $key $sp
    set nl [file join $d busb.spice] ; wfile $nl $text
    set rc [catch {ase::run_deck [ase::session_state $key] $nl} id]
    if {!$rc} { catch {ase::wait $id} }
    set deck {} ; foreach g [glob -nocomplain -directory $d *_ase.spice] { set deck [rbin $g] }
    set vars {}
    foreach g [glob -nocomplain -directory $d *.raw] {
      set in 0
      foreach l [split [rbin $g] \n] {
        if {[string match {Variables:*} $l]} { set in 1 ; continue }
        if {[string match {Values:*} $l] || [string match {Binary:*} $l]} { set in 0 }
        if {$in && [regexp {^\s+\d+\s+(\S+)\s} $l -> v]} { lappend vars [string tolower $v] }
      }
    }
    puts "say: real simulator ($NG) -> rc=$rc failed={[ans ase::run_failed $key]} ; the results hold: [lsort -unique $vars]"
    check "J2129-P6 a real simulator on a block placed as a bus (x1\[1\], x1\[0\]) beside one under a name of its own (xd1), the three rows ticked, through ASE-L's own deck: the deck holds the three save lines; the run ends well; the results do NOT hold the device's current under the bus instance, and DO hold the 0 V source's current inside that instance (the row the sentence names) and the device's current under the name of its own (the run started; it failed; the three save lines; the bus row in the results; the source's row; the own-name row)" \
      [list $rc [expr {[ans ase::run_failed $key] ne {}}] \
            [list [regexp -line {^\.save i\(@m\.x1\[1\]\.m1\[id\]\)$} $deck] [regexp -line {^\.save i\(v\.x1\[1\]\.vsense\)$} $deck] [regexp -line {^\.save @m\.xd1\.m1\[id\]$} $deck]] \
            [expr {[lsearch -exact $vars {i(@m.x1[1].m1[id])}] >= 0}] [expr {[lsearch -exact $vars {i(v.x1[1].vsense)}] >= 0}] \
            [expr {[lsearch -exact $vars {i(@m.xd1.m1[id])}] >= 0}]] \
      {0 0 {1 1 1} 0 1 1}
    catch {ase::session_close $key}
  }
}

if {!$GUI} {
  puts "skip: J2129-U1 J2129-U2 J2129-U3 J2129-U4 J2129-U5 J2129-U6 the Saves tab's click, the row's cell and its tip, the doors of the session window (no display)"
} else {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
# the outputs of a session, set as a state holds them, and its panes painted
proc outs {key rows} {
  set st [ase::session_state $key] ; dict set st outputs $rows
  ase::session_update $key $st ; ase::ui::populate $key ; update
}
# the Saves tab's table of a session, shown
proc saves_tv {key} {
  set top [ase::ui::window_for $key]
  ase::ui::outputs_tab $key saves ; update
  return $top.body.saves.tv
}
# a click, as the pointer makes it, in the cell `col` of the row `item` of the table
set ::t_clock 100000
proc click_cell {tv item col} {
  update
  set b [$tv bbox $item $col]
  if {[llength $b] != 4} { return NO-CELL }
  lassign $b x y w h
  set cx [expr {$x + $w / 2}] ; set cy [expr {$y + $h / 2}]
  # (a press carries its time: presses with no time on them count as a double click at any pace)
  incr ::t_clock 1000
  event generate $tv <Motion> -x $cx -y $cy -time $::t_clock
  event generate $tv <ButtonPress-1> -x $cx -y $cy -time $::t_clock
  event generate $tv <ButtonRelease-1> -x $cx -y $cy -time [expr {$::t_clock + 40}]
  update
  return [list $cx $cy]
}
# the tip the cell `col` of the row `item` owes with the pointer in its middle (the whole
# text of a cell that is cut)
proc cell_tip {tv item col} {
  update
  set b [$tv bbox $item $col]
  if {[llength $b] != 4} { return NO-CELL }
  lassign $b x y w h
  return [ase::ui::cell_tip_text $tv [expr {$x + $w / 2}] [expr {$y + $h / 2}]]
}
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}

group U {
  s_setup 2
  lassign $::t_keys kA kB
  outs $kA [list [row v(a) 0] [row $BUS 0] [row $OWN 0]]
  outs $kB [list [row v(a) 1] [row $OWN 1]]
  set tv [saves_tv $kA]
  set tvB [saves_tv $kB]
  set cellB0 [list [$tvB set 0 saveopts] [$tvB set 1 saveopts]]
  set c0 [$tv set 1 saveopts]
  t_hear
  set cl [click_cell $tv 1 save]
  set st [ase::session_state $kA]
  puts "note: U1 the cell after the tick: [$tv set 1 saveopts]"
  check "J2129-U1 in the Saves tab, the Save of the row of a device's current under an instance of a bus ticked by a click: the Save is on, the sentence is said ONCE in the Command window, and the row's Save Options cell reads the sentence: its first words in the column, the whole of it in the cell's tip; the other rows' cells are blank (the cell before; the click landed; the row's Save; said; the cell; its tip is the whole sentence; the other cells)" \
    [list $c0 [expr {[llength $cl] == 2}] [ase::state_get [lindex [ase::state_get $st outputs] 1] save 0] [t_said $SENT] \
          [expr {[$tv set 1 saveopts] eq $CELL}] [expr {[cell_tip $tv 1 saveopts] eq $CELL ? 1 : [cell_tip $tv 1 saveopts]}] [list [$tv set 0 saveopts] [$tv set 2 saveopts]]] \
    {{} 1 1 1 1 1 {{} {}}}

  t_hear
  click_cell $tv 1 save
  set c2a [$tv set 1 saveopts] ; set n2a [t_heard {*will hold nothing*}]
  click_cell $tv 1 save
  check "J2129-U2 the Save unticked by a click: the cell is blank again and nothing is said; ticked again: the sentence is said again, once, and the cell reads it (the cell unticked; said then; said after the new tick; the cell)" \
    [list $c2a $n2a [t_said $SENT] [expr {[$tv set 1 saveopts] eq $CELL}]] {{} 0 1 1}

  t_hear
  set nl {}
  set rc3 [catch {set nl [ase::ui::do_netlist_recreate $kA]} e3] ; update
  set n3a [t_heard {*will hold nothing*}]
  click_cell $tv 2 save
  set rc3b [catch {ase::ui::do_netlist_recreate $kA} e3] ; update
  check "J2129-U3 Simulation > Netlist > Recreate with that row ticked and already said: the netlist is written and the sentence is NOT said again; the Save of the row of a device under names of its own ticked, and Recreate again: nothing is said, its cell is blank (raised; the netlist written; said at Recreate; raised; said after the own-name tick and Recreate; the own-name row's cell; the bus row's cell still reads the sentence)" \
    [list $rc3 [expr {$nl ne {} && [file exists $nl]}] $n3a $rc3b [t_heard {*will hold nothing*}] [$tv set 2 saveopts] [expr {[$tv set 1 saveopts] eq $CELL}]] \
    {0 1 0 0 0 {} 1}

  # a state that holds three such rows ticked (as a loaded state does): said at the netlist
  outs $kA [list [row v(a) 1] [row {i(@m.x1[0].m1[id])} 1] [row {i(@m.x2[3].m1[id])} 1] [row {i(@m.x2[2].m1[id])} 1]]
  t_hear
  catch {ase::ui::do_netlist_recreate $kA} ; update
  set n4 [t_heard {*will hold nothing*}]
  set one4 [t_said "ase: 3 Saves rows will hold nothing (i(@m.x1\[0\].m1\[id\]) and 2 more): [string map {{x1[1]} {x1[0]}} $TAIL]"]
  catch {ase::ui::do_netlist_recreate $kA} ; update
  check "J2129-U4 a state that holds three such rows with their Save ticked (none said yet), Netlist > Recreate: ONE sentence in the Command window, naming the first row and counting the others; Recreate again: nothing more (sentences at the first Recreate; it is the one with the count; sentences after the second)" \
    [list $n4 $one4 [t_heard {*will hold nothing*}]] {1 1 1}

  # Netlist and Run, a stand-in simulator
  set RAWF [file join $scratch stub.raw]
  wfile $RAWF "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00"
  set SIMB [file join $scratch standin2129]
  wfile $SIMB [string map [list @RAW@ $RAWF] {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
exit 0}]
  file attributes $SIMB -permissions 0755
  catch {ase::sim_register standin2129 $SIMB}
  set st [ase::session_state $kA] ; dict set st sim_entry {name standin2129}
  dict set st outputs [list [row {i(@m.x3[1].m1[id])} 1]]
  ase::session_update $kA $st ; ase::ui::populate $kA ; update
  set topA [ase::ui::window_for $kA]
  proc ended {key} {
    set top [ase::ui::window_for $key]
    t_until [list expr "\[ase::ui::run_busy $key\] eq {} && \[$top.status.stat cget -text\] ne {Status: Running}"] 60000
    t_until [list expr "\[ase::session_getattr $key run_id {}\] eq {}"] 20000
    update
  }
  t_hear
  catch {ase::ui::design_window $kA} ; update
  $topA.mb.sim invoke [ase::ui::lbl_netlist_and_run] ; update
  ended $kA
  set n5a [t_heard {*will hold nothing*}]
  set w5a [$topA.status.stat cget -text]
  $topA.mb.sim invoke [ase::ui::lbl_run] ; update
  ended $kA
  puts "note: U5 the status after Netlist and Run: $w5a ; after Run: [$topA.status.stat cget -text] ; the line over the bar: [ans ase::ui::status_why_up $kA] ; told: [lrange $::t_echo end-3 end]"
  check "J2129-U5 a new such row with its Save ticked, Simulation > Netlist and Run (a stand-in simulator): the sentence is said ONCE, at the run's start, and the run ends as it would; Simulation > Run after it: not said again (said at Netlist and Run; the status word after it; said after Run too; the status word)" \
    [list $n5a $w5a [t_heard {*will hold nothing*}] [$topA.status.stat cget -text]] {1 {Status: Ready} 1 {Status: Ready}}

  check "J2129-U6 the second session window on the same bench, which holds no such row (a voltage and a device under names of its own, both ticked): its cells read what they read, through every press above (its cells before; now)" \
    [list $cellB0 [list [$tvB set 0 saveopts] [$tvB set 1 saveopts]]] {{{} {}} {{} {}}}
  s_close_all
  one_window
}

if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
