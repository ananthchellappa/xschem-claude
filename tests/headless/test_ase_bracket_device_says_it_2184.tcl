## Issue 2184 -- the other rows that will hold nothing for a bracket in the device's name
## say so: a device's `gm` or `vth` under an instance of a bus, and a device that is itself
## placed as a bus.
##
## Issue 2129 told the row of a device's CURRENT under an instance of a bus. The simulator
## reads a device's name up to its first `[`, so no value of such a device is saved:
## `@m.xb[1].m1[gm]`, `@m.xb[1].m1[vth]`, and `@m9[1][id]`, `i(@m9[1][id])`, `@m9[0][gm]` of
## a device placed as a bus hold nothing, and nothing said so. Such a row with its Save
## ticked now says one more sentence of the same shape, in the Command window once per row
## and in the row's `Save Options` cell (doc/claude/issues/2184-*.md; the card
## `other-things-under-an-instance-of-a-bus-hold-nothing-and-are-not-told`, `say`).
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_bracket_device_says_it_2184
##
##   J2184-P  both arms, no window:
##     P1  which rows are such a row (ase::output_bracket_device answers the path up to and
##         with the last bracketed level); not issue 2129's row, not a device under names
##         of its own, not a voltage, not an expression
##     P2  the rows of a state that are such a row now, with their Save ticked, each once
##     P3  the sentence, word for word: a row of Measures, a row of Saves, several rows of
##         one tab, rows of both tabs, the cell's form, nothing for no row
##     P4  the row's cell: the sentence for a ticked row; issue 2129's row keeps its own
##         sentence; every other row reads what it read
##     P5  (a guard) issue 2129's answers and the save lines are what they were
##     P6  a session with no window: the sentence is said once through ASE-L's channel to
##         the Command window, not again at the next asking; 2129's row beside it is said
##         in its own sentence
##     P7  a REAL simulator on a deck (ngspice on PATH, or the program named by the
##         environment variable XSCHEM_T2184_NGSPICE): the values of a device under an
##         instance of a bus and of a device placed as a bus are NOT in the results; the
##         same under names of their own are
##   J2184-U  on a display, the session window:
##     U1  the Save of a Measures row `@m.xb[1].m1[gm]` ticked by a click: said once; the
##         row's `Save Options` cell reads the sentence and its tip the whole of it
##     U2  the Save of a Saves row `i(@m9[1][id])` ticked by a click: said once, as a row
##         of Saves; its cell and its tip
##     U3  unticked: the cell is blank and nothing is said; ticked again: said again, once
##     U4  three new such rows and one row of issue 2129, all ticked, Netlist > Recreate:
##         TWO sentences, one of each kind, the three counted in one; Recreate again: none
##     U5  a device under names of its own, ticked: nothing is said and its cell is blank
## RED FIRST on the code before the repair (this suite with a copy of that source folder
## as XSCHEM_SHAREDIR): P1 P2 P3 (no such procs), P4 P6 U1 U2 U3 U4 (nothing was said, the
## cells were blank). P5, P7 and U5 are guards, green before and after.

source [file join [file dirname [info script]] scratch.tcl]
set suite_tag bracket2184
source [file join [file dirname [info script]] session_boxes_fixture_2130.tcl]

set GM  {@m.xb[1].m1[gm]}
set VTH {@m.xb[1].m1[vth]}
set DBI {i(@m9[1][id])}
set BUS {i(@m.x1[1].m1[id])}
set OWN {@m.xd1.m1[gm]}
proc t_tail {path} { return "the simulator saves no value of a device whose name holds a bracket ($path); place the instances one by one under names of their own" }
set SENT_GM  "ase: the Measures row $GM will hold nothing: [t_tail {xb[1]}]"
set SENT_DBI "ase: the Saves row $DBI will hold nothing: [t_tail {m9[1]}]"
set CELL_GM  "not saved: [t_tail {xb[1]}]"
set CELL_DBI "not saved: [t_tail {m9[1]}]"
proc row {ex {save 0} {plot 0}} { return [dict create name {} expr $ex plot $plot save $save] }
# what the Command window was told through ASE-L's own channel, since t_hear
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc t_hear {} { set ::t_echo {} }
proc t_said {text} { set n 0 ; foreach a $::t_echo { if {[lindex $a 0] eq $text} { incr n } } ; return $n }
proc t_heard {pat} { set n 0 ; foreach a $::t_echo { if {[string match $pat [lindex $a 0]]} { incr n } } ; return $n }

if {[catch {
sb_setup

set p1 {}
foreach ex [list $GM $VTH {@m9[1][id]} $DBI {@m9[0][gm]} {-@m9[0][gm]} {I(@m9[1][id])} {@m.xb[1].m9[0][gm]} {@m.x1.x2[0].m1[gm]} \
                 {@m.x4[1].xm1.msky130_fd_pr__nfet_01v8[gm]} \
                 $BUS {i(@m.xb[1].m9[0][id])} {@m1[gm]} $OWN {i(@m1[id])} {v(@m.xb[1].m1[vgs])} "$GM 2 *" {v(xb[1].out)} {xb[1].out} {a[3]} {}] {
  lappend p1 [t_ans ase::output_bracket_device $ex]
}
check "J2184-P1 which rows are a value of a device whose name holds a bracket (ase::output_bracket_device\
 answers the path up to and with the last bracketed level): a device's gm and vth under an\
 instance of a bus; a device that is itself placed as a bus, bare and in the current's wrapper,\
 with one leading minus, in either case; such a device inside an instance of a bus; an instance\
 of a bus inside a block; a PDK's device in its wrapper. NOT: the two rows issue 2129 tells, a\
 device under names of its own, a voltage's wrapper, an expression, a node of a bus" \
  $p1 {{xb[1]} {xb[1]} {m9[1]} {m9[1]} {m9[0]} {m9[0]} {m9[1]} {xb[1].m9[0]} {x1.x2[0]} {x4[1]} {} {} {} {} {} {} {} {} {} {} {}}

set st [ase::state_default]
dict set st outputs [list [row v(a) 1] [row $GM 1] [row $OWN 1] [row $VTH 0] [row $GM 1] [row $DBI 1] [row $BUS 1]]
check "J2184-P2 the rows of a state that are such a row now, with their Save ticked\
 (ase::bracket_save_rows): each text once, in the table's order; not the unticked one, not\
 issue 2129's row, not a device under names of its own; none for a state without one" \
  [list [t_ans ase::bracket_save_rows $st] [t_ans ase::bracket_save_rows [ase::state_default]] [t_ans ase::bracket_save_rows {}]] \
  [list [list $GM $DBI] {} {}]

puts "say: the sentence -> [t_ans ase::bracket_save_why [list $GM]]"
check "J2184-P3 the sentence, word for word (ase::bracket_save_why): a row of Measures is named as\
 one, a row of Saves as one; several rows of one tab are ONE sentence that names the first and\
 counts the others; rows of both tabs are counted without a tab's name; the cell's form;\
 nothing for no row and for a row that is not such a row" \
  [list [t_ans ase::bracket_save_why [list $GM]] [t_ans ase::bracket_save_why [list $DBI]] \
        [t_ans ase::bracket_save_why [list $GM $VTH {@m9[0][gm]}]] [t_ans ase::bracket_save_why [list $DBI $GM]] \
        [t_ans ase::bracket_save_why [list $GM] cell] [t_ans ase::bracket_save_why {}] [t_ans ase::bracket_save_why [list $OWN]]] \
  [list $SENT_GM $SENT_DBI "ase: 3 Measures rows will hold nothing ($GM and 2 more): [t_tail {xb[1]}]" \
        "ase: 2 rows will hold nothing ($DBI and 1 more): [t_tail {m9[1]}]" $CELL_GM {} {}]

set sti [ase::state_default] ; dict set sti save_all_i 1
set c2129 [t_ans ase::bus_save_why [list $BUS] cell]
check "J2184-P4 the row's Save Options cell (ase::ui::bus_save_cell): the sentence for such a row\
 with its Save ticked, of either tab, also under Save all currents; the row unticked reads\
 what it read (blank; `alli` under the blanket for the current's wrapper); issue 2129's row\
 keeps its own sentence; a device under names of its own and a voltage read blank" \
  [list [t_ans ase::ui::bus_save_cell [ase::state_default] [row $GM 1]] [t_ans ase::ui::bus_save_cell [ase::state_default] [row $DBI 1]] \
        [t_ans ase::ui::bus_save_cell $sti [row $DBI 1]] \
        [t_ans ase::ui::bus_save_cell [ase::state_default] [row $GM 0]] [t_ans ase::ui::bus_save_cell $sti [row $DBI 0]] \
        [expr {[t_ans ase::ui::bus_save_cell [ase::state_default] [row $BUS 1]] eq $c2129 && $c2129 ne {}}] \
        [t_ans ase::ui::bus_save_cell [ase::state_default] [row $OWN 1]] [t_ans ase::ui::bus_save_cell [ase::state_default] [row v(a) 1]]] \
  [list $CELL_GM $CELL_DBI $CELL_DBI {} alli 1 {} {}]

set st [ase::state_default]
dict set st outputs [list [row v(a) 1] [row $GM 1] [row $DBI 1] [row $OWN 1] [row $BUS 1]]
set p5 {}
foreach ex [list $GM $VTH {@m9[1][id]} $DBI {@m9[0][gm]}] { lappend p5 [t_ans ase::output_bus_current $ex] }
check "J2184-P5 (a guard) issue 2129's own question answers nothing for these rows, its rows of a\
 state are its own, and the save lines are written as they were: the bare bracket row has no\
 line, the wrapper rows are as typed, the device under names of its own without change" \
  [list $p5 [t_ans ase::bus_save_rows $st] [t_ans ase::output_save_cards $st]] \
  [list {{} {} {} {} {}} [list $BUS] [list v(a) $DBI $OWN $BUS]]

## a session with no window: said through ASE-L's channel, once
set s0 [ase::session_state $gkey]
set st $s0
dict set st outputs [list [row v(in) 1] [row $GM 1] [row $BUS 1]]
ase::session_update $gkey $st
t_hear
set a1 [t_ans ase::ui::bus_saves_say $gkey]
set n1 [list [t_said $SENT_GM] [t_heard {*will hold nothing*}]]
set a2 [t_ans ase::ui::bus_saves_say $gkey]
check "J2184-P6 a session with no window, a Measures row of this kind and a row of issue 2129 both\
 ticked: asked once, TWO sentences are told to the Command window, this one and issue 2129's\
 own; asked again: nothing more (this sentence told; sentences told in all; the second asking\
 answers nothing; sentences after it)" \
  [list $n1 [expr {$a1 ne {} && ![string match RAISED* $a1]}] $a2 [t_heard {*will hold nothing*}]] {{1 2} 1 {} 2}
ase::session_update $gkey $s0
catch {ase::ui::bus_saves_say $gkey}

## (the repair pass, the second reading's F2) an expression of two signals is not such a row
set EXPRS [list {@m1[gm]/@m1[id]} {@m1[gm]+@m2[gm]} {@m1[gm]-@m2[gm]} {@m1[gm]*@m2[gm]} {@m.x1.m1[gm]/@m.x1.m1[id]} \
                {@m.xb[1].m1[gm]/@m.xb[1].m1[id]} {@m.xb[1].m1[gm] / @m.xb[1].m1[id]} {(@m.xb[1].m1[gm])/(@m.xb[1].m1[id])} \
                {i(@m9[1][id])/@m9[0][gm]} {@m9[1][id]@m9[0][id]}]
set p8 {} ; set c8 {} ; set o8 {}
foreach ex $EXPRS {
  lappend p8 [t_ans ase::output_bracket_device $ex]
  lappend c8 [t_ans ase::ui::bus_save_cell [ase::state_default] [row $ex 1]]
  lappend o8 [row $ex 1]
}
set st $s0
dict set st outputs $o8
ase::session_update $gkey $st
t_hear
set a8 [t_ans ase::ui::bus_saves_say $gkey]
set none [lrepeat [llength $EXPRS] {}]
check "J2184-P8 an expression of two signals is not a value of a device whose name holds a\
 bracket: gm over id of a plain device, a sum, a difference, a product, the same inside a\
 block and under an instance of a bus, written with and without blanks and parentheses: the\
 question answers nothing for each, each row's Save Options cell is blank with its Save\
 ticked, the state holds no such row, and the Command window is told nothing (the answers;\
 the cells; the rows of the state; what the asking answers; sentences told)" \
  [list $p8 $c8 [t_ans ase::bracket_save_rows $st] $a8 [t_heard {*will hold nothing*}]] [list $none $none {} {} 0]
ase::session_update $gkey $s0
catch {ase::ui::bus_saves_say $gkey}

## a real simulator on a deck
set NG {}
if {[info exists ::env(XSCHEM_T2184_NGSPICE)] && [file executable $::env(XSCHEM_T2184_NGSPICE)]} {
  set NG $::env(XSCHEM_T2184_NGSPICE)
} else {
  set NG [lindex [auto_execok ngspice] 0]
}
if {$NG eq {}} {
  puts "skip: J2184-P7 no ngspice on PATH and none named by XSCHEM_T2184_NGSPICE, so the row that asks a simulator what it saves of a device whose name holds a bracket did not run"
} else {
  set d [file normalize [file join $scratch real_bracket]]
  file mkdir $d
  ## the simulator reads this in its run directory: two threads, whatever the machine has
  t_wr [file join $d .spiceinit] "set num_threads=2\n"
  t_wr [file join $d deck.spice] "** bracket2184\nvdd d 0 1.8\nvg g 0 1.2\nxb\[1\] d g 0 sub\nxb\[0\] d g 0 sub\nxd1 d g 0 sub\nm9\[1\] d g 0 0 nm w=1u l=1u\nm9\[0\] d g 0 0 nm w=1u l=1u\nm8 d g 0 0 nm w=1u l=1u\n.subckt sub d g s\nm1 d g s s nm w=1u l=1u\n.ends\n.model nm nmos level=1\n.save v(d)\n.save @m.xb\[1\].m1\[gm\]\n.save @m.xb\[1\].m1\[vth\]\n.save @m.xd1.m1\[gm\]\n.save @m.xd1.m1\[vth\]\n.save @m9\[1\]\[id\]\n.save @m9\[0\]\[gm\]\n.save @m8\[id\]\n.save @m8\[gm\]\n.op\n.end\n"
  set rc [catch {exec sh -c "cd '$d' && exec timeout 120 '$NG' -b -r out.raw deck.spice" > [file join $d run.log] 2>@1} e]
  set vars {}
  if {[file exists [file join $d out.raw]]} {
    set in 0
    set f [::open [file join $d out.raw] rb] ; set raw [read $f] ; ::close $f
    foreach l [split $raw \n] {
      if {[string match {Variables:*} $l]} { set in 1 ; continue }
      if {[string match {Values:*} $l] || [string match {Binary:*} $l]} { set in 0 }
      if {$in && [regexp {^\s+\d+\s+(\S+)\s} $l -> v]} { lappend vars [string tolower $v] }
    }
  }
  puts "say: real simulator ($NG) on a deck -> the results hold: [lsort -unique $vars]"
  set p7 {}
  foreach v {@m.xd1.m1[gm] @m.xd1.m1[vth] @m8[id] @m8[gm] @m.xb[1].m1[gm] @m.xb[1].m1[vth] @m9[1][id] @m9[0][gm]} {
    ## (the results name a current `i(@m8[id])` and a voltage `v(@m.xd1.m1[vth])`: in any wrapper)
    set has 0
    foreach got $vars { if {[string first $v $got] >= 0} { set has 1 } }
    lappend p7 $has
  }
  check "J2184-P7 a real simulator on a deck with a block placed as a bus (xb\[1\], xb\[0\]) beside one\
 under a name of its own (xd1), and a device placed as a bus (m9\[1\], m9\[0\]) beside one under a\
 name of its own (m8), a save line for each value: the results DO hold gm and vth of the\
 device under xd1 and id and gm of m8, and do NOT hold gm or vth of the device under xb\[1\],\
 nor id of m9\[1\], nor gm of m9\[0\] (the results were written; the four under names of their\
 own; the four with a bracket)" \
    [list [expr {[llength $vars] > 0}] [lrange $p7 0 3] [lrange $p7 4 7]] {1 {1 1 1 1} {0 0 0 0}}
}

if {!$HAVEX} {
  puts "skip: J2184-U1 J2184-U2 J2184-U3 J2184-U4 J2184-U5 the click on a row's Save, the row's cell and its tip, Netlist > Recreate in the session window (no DISPLAY)"
} else {
sb_window
# the outputs of the session, set as a state holds them, and its panes painted
proc outs {rows} {
  global gkey
  set st [ase::session_state $gkey] ; dict set st outputs $rows
  ase::session_update $gkey $st ; ase::ui::populate $gkey ; update
}
# the table of a tab of the Outputs pane, shown
proc tab_tv {tab} {
  global gkey gtop
  ase::ui::outputs_tab $gkey $tab ; update
  return $gtop.body.[expr {$tab eq {saves} ? {saves} : {outs}}].tv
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
# the tip the cell `col` of the row `item` owes with the pointer in its middle
proc cell_tip {tv item col} {
  update
  set b [$tv bbox $item $col]
  if {[llength $b] != 4} { return NO-CELL }
  lassign $b x y w h
  return [ase::ui::cell_tip_text $tv [expr {$x + $w / 2}] [expr {$y + $h / 2}]]
}
proc t_save {i} { global gkey ; return [ase::state_get [lindex [ase::state_get [ase::session_state $gkey] outputs] $i] save 0] }

## ── U1: a row of Measures ─────────────────────────────────────────────────────────
outs [list [row v(in) 0] [row $GM 0] [row $OWN 0] [row $DBI 0]]
set tv [tab_tv measures]
set c0 [$tv set 1 saveopts]
t_hear
set cl [click_cell $tv 1 save]
check "J2184-U1 in the Measures tab, the Save of the row @m.xb\[1\].m1\[gm\] ticked by a click: the\
 Save is on, the sentence is said ONCE in the Command window, as a row of Measures, and the\
 row's Save Options cell reads the sentence, the whole of it in the cell's tip; the cell of\
 the device under names of its own is blank (the cell before; the click landed; the row's\
 Save; said; sentences in all; the cell; its tip is the whole sentence; the other cell)" \
  [list $c0 [expr {[llength $cl] == 2}] [t_save 1] [t_said $SENT_GM] [t_heard {*will hold nothing*}] \
        [expr {[$tv set 1 saveopts] eq $CELL_GM}] [expr {[cell_tip $tv 1 saveopts] eq $CELL_GM ? 1 : [cell_tip $tv 1 saveopts]}] \
        [$tv set 2 saveopts]] \
  {{} 1 1 1 1 1 1 {}}

## ── U2: a row of Saves ────────────────────────────────────────────────────────────
set tvs [tab_tv saves]
t_hear
set cl [click_cell $tvs 3 save]
check "J2184-U2 in the Saves tab, the Save of the row i(@m9\[1\]\[id\]) (a device placed as a bus)\
 ticked by a click: said ONCE, as a row of Saves; its Save Options cell reads the sentence,\
 the whole of it in the cell's tip; the row of the voltage beside it is blank (the click\
 landed; the row's Save; said; sentences in all; the cell; its tip; the other cell)" \
  [list [expr {[llength $cl] == 2}] [t_save 3] [t_said $SENT_DBI] [t_heard {*will hold nothing*}] \
        [expr {[$tvs set 3 saveopts] eq $CELL_DBI}] [expr {[cell_tip $tvs 3 saveopts] eq $CELL_DBI ? 1 : [cell_tip $tvs 3 saveopts]}] \
        [$tvs set 0 saveopts]] \
  {1 1 1 1 1 1 {}}

## ── U3: unticked, ticked again ────────────────────────────────────────────────────
t_hear
click_cell $tvs 3 save
set c3a [list [t_save 3] [$tvs set 3 saveopts] [t_heard {*will hold nothing*}]]
click_cell $tvs 3 save
check "J2184-U3 the Save of that row unticked by a click: the cell is blank again and nothing is\
 said; ticked again: the sentence is said again, once, and the cell reads it (unticked: the\
 Save, the cell, said; after the new tick: said, the cell)" \
  [list $c3a [t_said $SENT_DBI] [expr {[$tvs set 3 saveopts] eq $CELL_DBI}]] {{0 {} 0} 1 1}

## ── U4: Netlist > Recreate, a count, both kinds ───────────────────────────────────
t_hear
set rc4 [catch {ase::ui::do_netlist_recreate $gkey} e4] ; update
set n4a [t_heard {*will hold nothing*}]
outs [list [row v(in) 1] [row $VTH 1] [row {@m9[0][gm]} 1] [row {@m.xb[0].m1[gm]} 1] [row $BUS 1]]
t_hear
catch {ase::ui::do_netlist_recreate $gkey} ; update
set n4 [t_heard {*will hold nothing*}]
set one4 [t_said "ase: 3 Measures rows will hold nothing ($VTH and 2 more): [t_tail {xb[1]}]"]
set bus4 [t_heard "ase: the Saves row [string map {[ \\[ ] \\]} $BUS] will hold nothing: the simulator saves no current of a device under an instance of a bus*"]
catch {ase::ui::do_netlist_recreate $gkey} ; update
check "J2184-U4 Simulation > Netlist > Recreate with the two rows ticked and already said: nothing\
 is said again. A state with three new rows of this kind and one row of issue 2129, all\
 ticked (none said yet), Recreate: TWO sentences, issue 2129's own for its row and ONE for the\
 three, naming the first and counting the others; Recreate again: nothing more (Recreate\
 raised; said at the first Recreate; sentences at the second; the one with the count; issue\
 2129's; sentences after the third)" \
  [list $rc4 $n4a $n4 $one4 $bus4 [t_heard {*will hold nothing*}]] {0 0 2 1 1 2}

## ── U5: a device under names of its own (a guard) ─────────────────────────────────
outs [list [row v(in) 0] [row $OWN 0] [row {i(@m8[id])} 0]]
set tv [tab_tv measures]
t_hear
click_cell $tv 1 save
set u5 [list [t_save 1] [$tv set 1 saveopts]]
set tvs [tab_tv saves]
click_cell $tvs 2 save
lappend u5 [t_save 2] [$tvs set 2 saveopts] [t_heard {*will hold nothing*}]
check "J2184-U5 (a guard) a device under names of its own: its gm ticked in the Measures tab and\
 its current ticked in the Saves tab: nothing is said and both cells are blank (the Save\
 and the cell of each; sentences)" $u5 {1 {} 1 {} 0}
}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
