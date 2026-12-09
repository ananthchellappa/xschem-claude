## Issue 2095 -- A SAVES ROW OF A DEVICE'S CURRENT WRITES THE LINE THE SIMULATOR TAKES.
##
## The results name a device's current `i(@<device>[<parameter>])`, and a Saves row can be
## typed that way (it is the name the viewer and the Calculator read). With its Save ticked
## ASE-L wrote `.save i(@m1[id])` into the deck. The simulator does not take that line:
## alone it ends the run with `no data saved`, beside other saves it is ignored without a
## word and the current is missing from the results. Now the card of such a row is the
## name without the wrapper, `.save @m1[id]`; every other spelling of a Saves row is
## written as before.
##
## The rows read the save cards (ase::output_save_cards), the deck as it is rendered, and,
## with a simulator on PATH, the results file of a run started through ase::run_deck.
## No window is needed: registered in hcases (no display) AND dcases (display). Run:
##   tests/headless/run_suites.sh [--nogui] test_ase_save_device_current_2095
##
## RED FIRST, on the code before the repair (the suite run with the unrepaired Tcl):
## Y2095-S1 (no such proc), S2 S3 S5 (the card was `i(@m1[id])`), R1 and R2 (the deck held
## the lines with the wrapper and the results no such current, so the rows had no value).
## Green on both: S4 (the spellings that must stay as they were).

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
set scratch [test_scratch savedevcur2095]
set no_recent_files 1

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text} { set f [::open $path w] ; puts -nonewline $f $text ; ::close $f ; return $path }
proc t_row {expr save} { return [dict create name r expr $expr save $save plot 0] }
proc t_state {rows} {
  set st [ase::state_default]
  dict set st design [dict create lib L2095 cell tb view schematic]
  dict set st rundir [file join $::scratch run]
  dict set st simulator ngspice
  dict set st analyses {{type tran enabled 1 step 0.1n stop 20n}}
  dict set st outputs $rows
  dict set st measurements {}
  return $st
}
## a bench the simulator can run: one transistor that switches
set NETLIST "* 2095\nvdd d 0 1.8\nvg g 0 pulse(0 1.8 0 1n 1n 5n 12n)\nm1 d g 0 0 nm w=1u l=1u\n.model nm nmos level=1\n.end\n"
## the `.save` lines of a deck, in order, without the save-everything leader
proc t_saves {deck} {
  set o {}
  foreach l [split $deck \n] {
    set l [string trim $l]
    if {[regexp -nocase {^\.save\s+(.*)$} $l -> c] && ![string equal -nocase $c all]} { lappend o $c }
  }
  return $o
}

if {[catch {

## ── S1: the spelling of a card (both arms) ───────────────────────────────────────
set s1 {}
foreach sg {i(@m1[id]) I(@m1[id]) i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]) -i(@m1[id]) i(@r1[i])} {
  lappend s1 [t_ans ase::output_card_spelling $sg]
}
## ...and what it leaves as it is (a voltage of a device with its wrapper is a line the
## simulator takes: measured, /home/analog/gbs15/R10/Y/ng/)
set kept 1
foreach sg {v(d) i(vdd) -i(vdd) @m1[id] @m1[gm] vt(d) v(d,g) VBG x1.out i(@m1[id])+1 i(@m1) i(m1[id]) v(@m1[vgs]) i(x1.xm1:d)} {
  if {[t_ans ase::output_card_spelling $sg] ne $sg} { set kept "CHANGED:$sg" }
}
check "Y2095-S1 the card of a device's current typed as the results name it is the name\
 without the wrapper: i(@m1\[id\]) in either case, a device inside a block, the row\
 negated, another device's current; every other spelling is left as it is" \
  [list $s1 $kept] [list [list {@m1[id]} {@m1[id]} {@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]} {@m1[id]} {@r1[i]}] 1]

## ── S2: the cards of a Saves tab (both arms) ─────────────────────────────────────
set st [t_state [list [t_row {i(@m1[id])} 1] [t_row v(d) 1] [t_row {i(@m9[id])} 0]]]
check "Y2095-S2 a Saves row i(@m1\[id\]) with its Save ticked gives the card @m1\[id\]; a row\
 whose Save is not ticked gives none" [t_ans ase::output_save_cards $st] {{@m1[id]} v(d)}

## ── S3: the deck (both arms) ─────────────────────────────────────────────────────
set deck [t_ans ase::backend::ngspice::render_deck $st $NETLIST]
check "Y2095-S3 the deck holds .save @m1\[id\] for that row, beside the other save, and no\
 line with the wrapper" [list [t_saves $deck] [regexp -all -nocase {\.save\s+i\(@} $deck]] {{{@m1[id]} v(d)} 0}

## ── S4: every other spelling is written as before (both arms) ────────────────────
set rows {}
foreach sg {v(d) i(vdd) -i(vdd) @m1[gm] vt(g) v(d,g) v(@m1[vgs]) @m2[id]} { lappend rows [t_row $sg 1] }
lappend rows [t_row i(x1.xm1:d) 1]
check "Y2095-S4 the other spellings are the card they were: a voltage, a source's current,\
 a negated one, a device parameter, an analysis wrapper, a difference, a device's\
 voltage with its wrapper, a device's current without one; a terminal current still\
 makes no save line" \
  [t_ans ase::output_save_cards [t_state $rows]] \
  [list v(d) i(vdd) -i(vdd) {@m1[gm]} v(g) v(d,g) {v(@m1[vgs])} {@m2[id]}]

## ── S5: the same current asked twice is one card; an expression's read (both arms) ─
set st5 [t_state [list [t_row {i(@m1[id])} 1] [t_row {@m1[id]} 1]]]
set s5 [list [t_ans ase::output_save_cards $st5]]
set reads {}
if {[llength [info commands ::calc::eval_text_signals]]} {
  set st5b [t_state [list [t_row v(d) 1] [t_row {i(@m1[id]) 2 *} 0]]]
  set reads [t_ans ase::output_save_cards $st5b]
  lappend s5 [expr {[lsearch -exact $reads {i(@m1[id])}] < 0}]
} else {
  lappend s5 1
}
puts "say: the cards of v(d) ticked beside the expression i(@m1\[id\]) 2 * -> {$reads}"
check "Y2095-S5 the row typed both ways with both Saves ticked is one card; an expression\
 that reads the current never makes a card with the wrapper" $s5 {{{@m1[id]}} 1}

## ── R1: the simulator, through a real launch (both arms; needs ngspice on PATH) ───
set NG [lindex [auto_execok ngspice] 0]
if {$NG eq {}} {
  puts "skip: Y2095-R1 R2 no ngspice on PATH, so the runs that read the results did not run"
} else {
  set d [file normalize [file join $scratch run]]
  file mkdir $d
  ## the simulator reads this in its run directory: two threads, whatever the machine has
  t_wr [file join $d .spiceinit] "set num_threads=2\n"
  set sp [file join $scratch r1.state]
  ase::state_save $sp $st
  set key L2095/tb/r1
  catch {ase::session_close $key}
  ase::session_open $key $sp
  set kept [dict get [lindex [ase::state_get [ase::session_state $key] outputs] 0] expr]
  set nl [t_wr [file join $d tb.spice] $NETLIST]
  set rc [catch {ase::run_deck [ase::session_state $key] $nl} id]
  if {!$rc} { catch {ase::wait $id} }
  set raw [t_ans ase::run_lock_key [ase::session_state $key]]
  set data {}
  if {[file isfile $raw]} { set f [::open $raw r] ; fconfigure $f -translation binary ; set data [::read $f] ; ::close $f }
  set deckf {}
  foreach f [glob -nocomplain -directory $d *_ase.spice] { set g [::open $f r] ; append deckf [::read $g] ; ::close $g }
  puts "say: the launch -> rc=$rc {[string range $id 0 200]} ; failed={[t_ans ase::run_failed $key]} ; raw [file tail $raw] [string length $data] bytes"
  check "Y2095-R1 a state saved with the row and loaded again keeps the row as it was typed; a\
 run of that bench: the deck on the disk holds .save @m1\[id\], the run does not fail,\
 and the results hold the device's current under the name the row has, beside the\
 voltages" \
    [list $kept $rc [t_saves $deckf] [t_ans ase::run_failed $key] \
      [regexp -nocase {\ti\(@m1\[id\]\)\t} $data] [regexp -nocase {\tv\(d\)\t} $data]] \
    [list {i(@m1[id])} 0 [list {@m1[id]} v(d)] {} 1 1]
  catch {ase::session_close $key}

  ## ── R2: the VALUES, for a transistor inside a block (with a multiplier) and a resistor ──
  ## An operating point, so each row reads one number: the transistor of the block carries
  ## 4 times 32.4 uA (a level-1 device at 1.8 V on its gate and drain), the resistor 1.8 V
  ## over 1k.
  set NET2 "* 2095 values\nvdd d 0 1.8\nvg g 0 1.8\nx1 d g 0 sub\n.subckt sub d g s\nm1 d g s s nm w=1u l=1u m=4\n.ends\nr1 d 0 1k\n.model nm nmos level=1\n.end\n"
  set d2 [file normalize [file join $scratch run2]]
  file mkdir $d2
  t_wr [file join $d2 .spiceinit] "set num_threads=2\n"
  set st2 [t_state [list [dict create name idx expr {i(@m.x1.m1[id])} save 1 plot 0] \
    [dict create name ir expr {i(@r1[i])} save 1 plot 0] [dict create name vd expr v(d) save 1 plot 0]]]
  dict set st2 rundir $d2
  dict set st2 analyses {{type op enabled 1}}
  set sp2 [file join $scratch r2.state]
  ase::state_save $sp2 $st2
  set key2 L2095/tb/r2
  catch {ase::session_close $key2}
  ase::session_open $key2 $sp2
  set nl2 [t_wr [file join $d2 tb.spice] $NET2]
  set rc2 [catch {ase::run_deck [ase::session_state $key2] $nl2} id2]
  if {!$rc2} { catch {ase::wait $id2} }
  set deck2 {}
  foreach f [glob -nocomplain -directory $d2 *_ase.spice] { set g [::open $f r] ; append deck2 [::read $g] ; ::close $g }
  set vals {}
  catch {set vals [[ase::backend_hook ngspice result_probe] [ase::session_state $key2] {}]}
  puts "say: the values -> rc=$rc2 failed={[t_ans ase::run_failed $key2]} {$vals}"
  proc t_near {vals name want} {
    if {![dict exists $vals $name]} { return "NO-VALUE:$name" }
    set v [dict get $vals $name]
    if {![string is double -strict $v]} { return "NOT-A-NUMBER:$v" }
    return [expr {abs($v - $want) <= 0.01 * abs($want) ? 1 : "OFF:$v"}]
  }
  check "Y2095-R2 the values of a run: the deck holds the two save lines without the wrapper;\
 the row of a transistor inside a block (4 in parallel) reads 129.6 uA, the row of a\
 resistor 1.8 mA, beside the voltage" \
    [list $rc2 [t_saves $deck2] [t_ans ase::run_failed $key2] \
      [t_near $vals idx 1.296e-4] [t_near $vals ir 1.8e-3] [t_near $vals vd 1.8]] \
    [list 0 [list {@m.x1.m1[id]} {@r1[i]} v(d)] {} 1 1 1]
  catch {ase::session_close $key2}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
