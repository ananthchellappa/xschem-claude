## Issue 2430: TWO OF THE FORMS THAT PUT A THING IN HAND, UP IN ONE WINDOW. Create Instance's
## symbol was in hand, the key of Add Wire Label was typed and a name typed there: the symbol
## stayed on the sheet as a device nobody had put down and no undo step held. The thing that is
## asked last is the one in hand now; the other goes with nothing left behind, and its form's
## line says that its placing is paused. File:
## doc/claude/issues/2430-two-forms-up-in-one-window-leave-a-device-nobody-placed.md
##
## Rows, G on every arm, the rest where there is a display:
## G  the engine's own commands, no form: a symbol, a net label, a graph or the other kind of form
##    preview in hand, then a label's or a pin's `-place`; given up: the sheet is what it was.
## P  every ordered pair of the three forms; the form of before still up, hidden, or closed:
##    in hand, the lines, one click, a second click; `u` until nothing changes.
## E  the same pairs, the second thing given up by Escape; the first form's field edited again.
## O  the second form opened with nothing typed in it, and closed again: the first one's thing
##    stays in hand. Escape typed on the sheet then gives both up, and a click arms nothing.
## T  the second form asked in another tab. W  in a window of its own: each keeps its own.
## F  a form's thing in hand and the key of a wire, with F3's options form; and the other way.
## C  Ctrl + the middle button with the label form's label in hand and the Add Pin form up.
## L  with the session log on: the log of the pair, given again, makes the same sheet.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
  flush stdout
}
proc t_finish {} {
  global fail npass
  foreach f {ciform addlabel addpin} { catch {destroy .$f} }
  catch { foreach e [xschem windows] { catch { xschem new_schematic switch [lindex $e 0] ; xschem abort_operation ; xschem set_modify 0 } } }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set S [test_scratch forms_2430]
set GUI [expr {[info commands winfo] ne {} && ![catch {winfo exists .drw} r] && $r}]
proc wfile {p body} { file mkdir [file dirname $p] ; set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc ::store_geom {args} {}
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx]
set DEV [file join $FX tlib dev symbol dev.sym]
wfile $DEV "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=X1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}"
wfile [file join $FX library.defs] "DEFINE tlib [file join $FX tlib]"
set ::XSCHEM_LIBRARY_DEFS [file join $FX library.defs]
foreach n {A B} {
  set ::F$n [file join $FX sheet$n.sch]
  wfile [set ::F$n] "$head\nN 100 -100 200 -100 {lab=NET$n}\nC {devices/res.sym} 100 -70 0 0 {name=R$n value=1k}"
}
## what is on the sheet: a device by its name, a label or a pin by the name it carries, a text
proc sheet {} {
  set o {}
  for {set i 0} {$i < [xschem get instances]} {incr i} {
    set l [xschem getprop instance $i lab]
    lappend o [expr {$l ne {} ? "<$l>" : [xschem getprop instance $i name]}]
  }
  if {[xschem get rects 2]} { lappend o graphs:[xschem get rects 2] }
  return $o
}
proc in_hand {} { return [expr {([xschem get ui_state] & (8192 | 16384 | 32768 | 32)) != 0}] }
## `u` until nothing changes: how many steps there were, and the sheet at their end
proc undo_all {} {
  set n 0
  while {$n < 9} { set b [sheet] ; xschem undo ; if {[sheet] eq $b} break ; incr n }
  return [list $n [sheet]]
}
## the engine's own arms, as a form gives them
proc arm {what} {
  switch -exact -- $what {
    symbol { xschem place_symbol $::DEV name=a1 }
    netlabel { xschem net_label 1 }
    graph  { xschem add_graph }
    label  { set ::label_new_name a1 ; set ::label_new_overbar 0 ; xschem add_wire_label -place }
    pin    { set ::pin_new_name a1 ; set ::pin_new_dir inout ; set ::pin_new_overbar 0 ; xschem add_sch_pin -place }
  }
}
xschem load $FA

# ── G: the engine's own commands ──
foreach {first second want} {
  symbol label <a1>  symbol pin <a1>  netlabel label <a1>  netlabel pin <a1>  graph label <a1>  graph pin <a1>  label symbol a1  pin symbol a1  label pin <a1>  pin label <a1>
} {
  xschem load $FA ; xschem abort_operation ; xschem set_modify 0
  arm $first ; set g1 [sheet] ; arm $second ; set g2 [sheet]
  xschem abort_operation
  check "G1-2430 $first in hand, then a $second by the engine's own command: one thing more than before is on the sheet; given up, the sheet is what it was, unmarked, and no undo step was left (at the second; given up, in hand, marked; steps)" \
    [list $g2 [sheet] [in_hand] [xschem get modified] [lindex [undo_all] 0]] [list "RA $want" RA 0 0 0]
}
if {!$GUI} {
  puts "skip: P1-2430 to L1-2430 the forms, by their keys and clicks on the sheet (no display: each form is a window)"
  t_finish
}

# ── the forms, as a hand uses them ──
bind .drw <Key-i> {xschem create_instance; break}
array set K {ciform i addlabel l addpin p}
array set KIND {ciform {Create Instance} addlabel {Add Wire Label} addpin {Add Pin}}
proc settle {} { for {set i 0} {$i < 4} {incr i} { update ; after 15 } ; update }
set ::P {200 200} ; set ::ck 100000
proc key {k {cv .drw}} {
  focus -force $cv ; settle ; lassign $::P x y
  event generate $cv <KeyPress-$k> -x $x -y $y ; settle
  event generate $cv <KeyRelease-$k> -x $x -y $y ; settle
}
## the pointer onto the point ($x, $y) of the sheet in front
proc onto {x y {cv .drw}} {
  set X [expr {int(round(($x+[xschem get xorigin])/[xschem get zoom]))}]
  set Y [expr {int(round(($y+[xschem get yorigin])/[xschem get zoom]))}]
  event generate $cv <Motion> -x [expr {$X+25}] -y [expr {$Y+15}] ; settle
  event generate $cv <Motion> -x $X -y $Y ; settle
  set ::P [list $X $Y]
}
proc click {{cv .drw} {b 1} {state 0}} {
  lassign $::P x y ; incr ::ck 2000
  event generate $cv <ButtonPress-$b> -x $x -y $y -state $state -time $::ck ; settle
  event generate $cv <ButtonRelease-$b> -x $x -y $y -state [expr {$state | (128 << $b)}] -time [expr {$::ck+60}] ; settle
}
## the form's fields say its thing `n` (a key released in the field)
proc typed {F n} {
  if {$F eq {ciform}} {
    set ::ciform::lib tlib ; set ::ciform::cell dev ; set ::ciform::view symbol ; set ::ciform::instname $n
    set e .ciform.f.ecell
  } else { set ::${F}::name $n ; set e .$F.f.ename }
  focus -force $e ; settle ; event generate $e <KeyRelease-a> ; settle
}
proc start {F n {cv .drw}} { key $::K($F) $cv ; typed $F $n }
## what the form's line says: placing, paused, or its text
proc says {F} {
  if {![winfo exists .$F]} { return none }
  set t [.$F.status cget -text]
  if {[string match "placement paused (another action took over) -- edit the [expr {$F eq {ciform} ? {cell} : {name}}] or reopen to resume" $t]} { return paused }
  if {[string match {placing *} $t]} { return placing }
  return $t
}
proc thing {F n} { return [expr {$F eq {ciform} ? $n : "<$n>"}] }
proc fresh {} {
  foreach f {ciform addlabel addpin} { catch {destroy .$f} }
  set ::ciform::cell {} ; set ::ciform::instname {}
  foreach e [xschem windows] { catch { xschem new_schematic switch [lindex $e 0] ; xschem abort_operation ; xschem set_modify 0 } }
  catch {xschem new_schematic switch $::WA}
  foreach e [xschem windows] {
    set w [lindex $e 0] ; if {$w eq $::WA} continue
    catch { xschem new_schematic switch $w ; xschem new_schematic destroy $w {} ; update }
  }
  catch {xschem new_schematic switch $::WA}
  xschem load $::FA ; xschem set_modify 0 ; settle ; xschem zoom_full ; settle ; onto 150 -100
}
set WA [xschem get current_win_path]
wm geometry . 700x600+0+0 ; settle
set PAIRS {ciform addlabel ciform addpin addlabel ciform addpin ciform addlabel addpin addpin addlabel}

# ── P: every ordered pair, the first form up, hidden, closed ──
foreach {a b} $PAIRS {
  foreach how {up hidden closed} {
    fresh
    start $a a1
    if {$how eq {hidden}} { wm withdraw .$a ; settle }
    key $K($b)
    if {$how eq {closed}} { destroy .$a ; settle }
    typed $b b1
    set r1 [list [sheet] [says $a] [says $b] [xschem get modified]]
    click ; set r2 [sheet]
    onto 170 -40 ; click ; set r3 [sheet]
    xschem abort_operation ; settle
    # Create Instance goes on with its next symbol after each click, the other two are at their list's end
    if {$b eq {ciform}} { set e2 {RA b1 b2} ; set e3 {RA b1 b2 b3} ; set n 2 } else { set e2 [list RA <b1>] ; set e3 $e2 ; set n 1 }
    check "P1-2430 $KIND($a)'s thing in hand, then $KIND($b)'s, the first form $how: only the second one's is on the sheet and in hand, the first form's line says it is paused, the sheet is not marked; a click puts the second one's down, a click beside it nothing of the first one's; `u` walks the clicks alone (in hand, lines, marked; a click; a second click; steps and the sheet at their end; the first form's line)" \
      [list $r1 $r2 $r3 [undo_all] [says $a]] \
      [list [list [list RA [thing $b b1]] [expr {$how eq {closed} ? {none} : {paused}}] placing 0] $e2 $e3 [list $n RA] [expr {$how eq {closed} ? {none} : {paused}}]]
  }
}

# ── E: the second thing given up; the first form taken up again ──
foreach {a b} $PAIRS {
  fresh
  start $a a1 ; start $b b1
  typed $a a2
  set r1 [list [sheet] [says $a] [says $b]]
  typed $b b2
  set r2 [list [sheet] [says $a] [says $b]]
  key Escape
  set r3 [list [sheet] [in_hand] [xschem get modified] [says $a] [winfo exists .$b]]
  click
  check "E1-2430 $KIND($a), $KIND($b), the first form's field edited, then the second one's: the thing asked last is the one in hand each time and the other form says it is paused; Escape on the sheet: nothing left on it, unmarked, no undo step, and a click then puts nothing down" \
    [list $r1 $r2 $r3 [sheet] [in_hand] [lindex [undo_all] 0]] \
    [list [list [list RA [thing $a a2]] placing paused] [list [list RA [thing $b b2]] paused placing] [list RA 0 0 paused 0] RA 0 0]
}

# ── O: the second form opened with nothing typed ──
foreach {a b} $PAIRS {
  fresh
  start $a a1
  key $K($b) ; set r1 [list [sheet] [in_hand] [says $a]]
  destroy .$b ; settle ; set r2 [list [sheet] [in_hand] [says $a]]
  key $K($b) ; key Escape
  set r3 [list [sheet] [in_hand] [says $a] [xschem get modified]]
  click ; set r4 [list [sheet] [in_hand]]
  check "O1-2430 $KIND($a)'s thing in hand, $KIND($b) opened with nothing typed in it: the thing stays in hand, also when that form is closed again; opened again and Escape typed on the sheet: nothing in hand, the line says so, and a click arms and puts down nothing" \
    [list $r1 $r2 $r3 $r4] [list [list [list RA [thing $a a1]] 1 placing] [list [list RA [thing $a a1]] 1 placing] [list RA 0 paused 0] [list RA 0]]
}

# ── T: another tab; W: a window of its own ──
proc read_in {w} {
  set c [xschem get current_win_path]
  if {$c ne $w} { xschem new_schematic switch $w {} 0 }
  set r [list [sheet] [in_hand] [xschem get modified]]
  if {$c ne $w} { xschem new_schematic switch $c {} 0 }
  return $r
}
foreach {a b} $PAIRS {
  if {!$::tabbed_interface} { puts "skip: T1-2430 $KIND($a), $KIND($b) in two tabs (the tabs are off here)" ; continue }
  fresh
  start $a a1
  xschem new_schematic create {} $FB ; settle
  set tb [xschem get current_win_path]
  xschem zoom_full ; settle ; onto 150 -100
  key $K($b) ; typed $b b1
  set r1 [list [read_in $tb] [read_in $WA] [says $a] [says $b]]
  tab_by_hand new_schematic switch $WA ; settle
  onto 150 -100 ; settle
  set r2 [list [xschem get current_win_path] [read_in $WA] [says $a]]
  click ; set r3 [read_in $WA]
  tab_by_hand new_schematic switch $tb ; settle
  xschem abort_operation ; settle ; xschem new_schematic switch $WA ; settle
  check "T1-2430 $KIND($a)'s thing in hand in the first tab, $KIND($b)'s asked in a second one: in hand in the second tab alone, the first form says it is paused; the first tab in front again: nothing in hand, unmarked, a click puts nothing down, no undo step (the second tab; the first; the lines; back in the first: current, sheet, line; after a click; steps)" \
    [list $r1 $r2 $r3 [lindex [undo_all] 0]] \
    [list [list [list [list RB [thing $b b1]] 1 0] {RA 0 0} paused placing] [list $WA {RA 0 0} paused] {RA 0 0} 0]
}
if {$::tabbed_interface} {
  fresh
  start addlabel b0 ; start ciform a1
  xschem new_schematic create {} $FB ; settle
  set tb [xschem get current_win_path]
  xschem zoom_full ; settle ; onto 150 -100
  key l
  set r1 [list [read_in $tb] [says ciform] [says addlabel]]
  tab_by_hand new_schematic switch $WA ; settle ; onto 150 -100
  set r2 [list [read_in $WA] [says ciform]]
  click ; set r3 [read_in $WA]
  check "T2-2430 both forms up in the first tab, the symbol in hand there, and Add Wire Label's key typed in a second tab with a name still in its field: the label is in hand in the second tab; the first tab in front again: the symbol is gone and none is armed, unmarked, a click puts nothing down, no undo step" \
    [list $r1 $r2 $r3 [lindex [undo_all] 0]] {{{{RB <b0>} 1 0} paused placing} {{RA 0 0} paused} {RA 0 0} 0}
}
fresh
start ciform a1
xschem new_schematic create_window {} $FB ; settle
foreach e [xschem windows] { if {[lindex $e 0] ne $WA} { set wb [lindex $e 0] } }
xschem new_schematic switch $wb {} 0 ; xschem zoom_full ; settle
start addlabel b1 $wb
check "W1-2430 Create Instance's symbol in hand in the main window, Add Wire Label asked in a window of its own: each window holds its own thing, as before (that window; the main one; the lines)" \
  [list [read_in $wb] [read_in $WA] [says ciform] [says addlabel]] {{{RB <b1>} 1 0} {{RA a1} 1 0} placing placing}

# ── F: the key of a wire and F3's options form ──
foreach a {ciform addlabel addpin} {
  fresh
  start $a a1
  key w
  set r1 [list [sheet] [xschem get command_active] [says $a]]
  key F3 ; set r2 [winfo exists .cmdopt]
  onto 170 -40 ; click
  set r3 [list [sheet] [in_hand] [says $a]]
  xschem abort_operation ; settle
  key w ; key F3 ; set r4 [list [xschem get command_active] [winfo exists .cmdopt]]
  typed $a a2 ; onto 150 -100
  set r5 [list [sheet] [xschem get command_active] [winfo exists .cmdopt] [says $a]]
  xschem abort_operation ; settle
  check "F1-2430 $KIND($a)'s thing in hand, then the key of a wire and F3: the wire is under way with its options form, the form of before says it is paused, and the click that ends the wire's piece puts nothing of the form's in hand; a wire with its options form, then the form's field edited: the wire is given up, its options form is gone, the form's thing is in hand" \
    [list $r1 $r2 $r3 $r4 $r5] [list {RA wire paused} 1 {RA 0 paused} {wire 1} [list [list RA [thing $a a2]] move 0 placing]]
}

fresh
start ciform a1
xschem place_symbol $DEV name=z1 ; settle
set r1 [list [sheet] [says ciform]]
click
check "F2-2430 Create Instance's symbol in hand, then a symbol by the engine's own command: that one alone is in hand and the form says it is paused; the click puts it down and arms nothing of the form's" \
  [list $r1 [sheet] [in_hand]] {{{RA z1} paused} {RA z1} 0}

# ── C: Ctrl + the middle button is the Add Pin form's own ──
fresh
start addpin a1 ; start addlabel b1
set d $::addpin::dir
click .drw 2 4
check "C1-2430 Add Pin up and paused, Add Wire Label's name in hand: Ctrl + the middle button (the type of the pin in hand) leaves the label in hand and the pin form as it was" \
  [list [sheet] [in_hand] [says addpin] [says addlabel] [expr {$::addpin::dir eq $d}]] {{RA <b1>} 1 paused placing 1}

# ── L: the session log ──
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
proc picture {} {
  set o {}
  for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [lrange [xschem instance_coord $i] 0 5] [xschem getprop instance $i lab] }
  return $o
}
if {$LOG eq {} || ![file exists $LOG]} {
  puts "skip: L1-2430 the session log of each pair, given again, makes the same sheet (no session log: run with --logdir)"
} else {
  foreach {a b} $PAIRS {
    fresh
    set m [string length [rfile $LOG]]
    start $a a1 ; start $b b1 ; click ; key Escape
    set was [picture]
    set lines {}
    foreach l [split [string range [rfile $LOG] $m end] \n] { if {$l ne {} && [string index $l 0] ne {#}} { lappend lines $l } }
    fresh
    foreach l $lines { uplevel #0 $l }
    set n 0 ; foreach l $lines { if {[string match {*a1*} $l]} { incr n } }
    check "L1-2430 $KIND($a), $KIND($b), one click, Escape: the lines of the session log given again make the same sheet, and none names the thing nobody put down (the same; more than the resistor is on it; lines that name it)" \
      [list [expr {[picture] eq $was}] [llength [sheet]] $n] {1 2 0}
  }
}
fresh
t_finish
