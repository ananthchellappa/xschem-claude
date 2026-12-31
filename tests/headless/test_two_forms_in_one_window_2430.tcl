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
##    stays in hand. Escape typed on the sheet then gives both up.
## T  the second form asked in another tab. W  in a window of its own: each keeps its own.
## F  a form's thing in hand and the key of a wire, with F3's options form; and the other way.
## R  Create Instance comes back by itself when the command that took over has ended: a paste, a
##    graph, a net label, a list of names, a name taken back; not while a name is left, not after
##    Escape or Close, not in a wire command that goes on, not under a held button; its line.
##    R7 to R9: only in the sheet where it was in hand, never while a form waits for its answer.
## Q  a sheet that is read-only: each form's line says so, and no error box comes.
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
## a block with a sheet of its own below it
wfile [file join $FX tlib sub symbol sub.sym] [string map [list "template=\"name=X1\"" "template=\"name=XS\"\nschematic=[file join $FX tlib sub schematic sub.sch]"] [rfile $DEV]]
wfile [file join $FX tlib sub schematic sub.sch] "$head\nC {devices/res.sym} 100 -70 0 0 {name=RI value=1k}"
set FC [file join $FX sheetC.sch]
wfile $FC "$head\nN 100 -100 200 -100 {lab=NETC}\nC {[file join $FX tlib sub symbol sub.sym]} 100 -70 0 0 {name=XS}"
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
## the pointer moves a little over the sheet, no button down
proc stir {} { onto 175 -45 ; onto 170 -40 }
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
proc start_by_cmd {} { xschem create_instance ; settle ; typed ciform a1 }
## what the form's line says: placing, paused, or its text
proc says {F} {
  if {![winfo exists .$F]} { return none }
  set t [.$F.status cget -text]
  set key [dict get {ciform i addlabel l addpin p} $F]
  if {$t eq "placement paused -- press $key or edit the [expr {$F eq {ciform} ? {cell} : {name}}] to go on"} { return paused }
  if {$t eq "placement paused -- click in the sheet or press i to go on"} { return click }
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
    # and Create Instance as the first form has its symbol in hand again once the other's list is at its end
    set left [expr {$how eq {closed} ? {none} : {paused}}] ; set end $left
    if {$b eq {ciform}} {
      set e2 {RA b1 b2} ; set e3 {RA b1 b2 b3} ; set n 2
    } elseif {$a eq {ciform} && $how ne {closed}} {
      set e2 {RA <b1> a1} ; set e3 {RA <b1> a1 a2} ; set n 2 ; set end placing
    } else { set e2 [list RA <b1>] ; set e3 $e2 ; set n 1 }
    check "P1-2430 $KIND($a)'s thing in hand, then $KIND($b)'s, the first form $how: only the second one's is on the sheet and in hand, the first form's line says it is paused, the sheet is not marked; a click puts the second one's down, and Create Instance as the first form then has its symbol in hand by itself, a label or pin form nothing; the next click; `u` walks the clicks alone (in hand, lines, marked; a click; a second click; steps and the sheet at their end; the first form's line)" \
      [list $r1 $r2 $r3 [undo_all] [says $a]] \
      [list [list [list RA [thing $b b1]] $left placing 0] $e2 $e3 [list $n RA] $end]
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
  check "E1-2430 $KIND($a), $KIND($b), the first form's field edited, then the second one's: the thing asked last is the one in hand each time and the other form says it is paused; Escape on the sheet: nothing left on it, unmarked, no undo step, and nothing comes by itself; a click then puts nothing down (it brings Create Instance's symbol in hand, as that form's line says)" \
    [list $r1 $r2 $r3 [sheet] [in_hand] [xschem get modified]] \
    [list [list [list RA [thing $a a2]] placing paused] [list [list RA [thing $b b2]] paused placing] [list RA 0 0 [expr {$a eq {ciform} ? {click} : {paused}}] 0] \
      {*}[expr {$a eq {ciform} ? [list {RA a2} 1 0] : [list RA 0 0]}]]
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
  check "O1-2430 $KIND($a)'s thing in hand, $KIND($b) opened with nothing typed in it: the thing stays in hand, also when that form is closed again; opened again and Escape typed on the sheet: nothing in hand, the line says so, and a click puts down nothing (it brings Create Instance's symbol in hand, as that form's line says)" \
    [list $r1 $r2 $r3 $r4] [list [list [list RA [thing $a a1]] 1 placing] [list [list RA [thing $a a1]] 1 placing] [list RA 0 [expr {$a eq {ciform} ? {click} : {paused}}] 0] [expr {$a eq {ciform} ? [list {RA a1} 1] : [list RA 0]}]]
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
  click ; set r3 [read_in $WA] ; xschem abort_operation ; settle
  tab_by_hand new_schematic switch $tb ; settle
  xschem abort_operation ; settle ; xschem new_schematic switch $WA ; settle
  check "T1-2430 $KIND($a)'s thing in hand in the first tab, $KIND($b)'s asked in a second one: in hand in the second tab alone, the first form says it is paused; the first tab in front again: nothing in hand, unmarked; a click puts nothing down (it ends the second form's placing in the other tab, and Create Instance then has its symbol in hand again); no undo step (the second tab; the first; the lines; back in the first: current, sheet, line; after a click; steps)" \
    [list $r1 $r2 $r3 [lindex [undo_all] 0]] \
    [list [list [list [list RB [thing $b b1]] 1 0] {RA 0 0} paused placing] [list $WA {RA 0 0} paused] [expr {$a eq {ciform} ? {{RA a1} 1 0} : {RA 0 0}}] 0]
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
  click ; set r3 [read_in $WA] ; xschem abort_operation ; settle
  check "T2-2430 both forms up in the first tab, the symbol in hand there, and Add Wire Label's key typed in a second tab with a name still in its field: the label is in hand in the second tab; the first tab in front again: the symbol is gone and none is armed while the label is in hand, unmarked; a click there ends the label's placing and brings the symbol in hand, nothing put down, no undo step" \
    [list $r1 $r2 $r3 [lindex [undo_all] 0]] {{{{RB <b0>} 1 0} paused placing} {{RA 0 0} paused} {{RA a1} 1 0} 0}
}
if {$::tabbed_interface} {
  fresh
  start ciform a1
  xschem new_schematic create {} $FB ; settle
  set tb [xschem get current_win_path]
  xschem zoom_full ; settle ; onto 150 -100
  key l ; typed addlabel b1 ; click
  set r1 [list [read_in $tb] [read_in $WA] [says ciform]]
  tab_by_hand new_schematic switch $WA ; settle
  check "T3-2430 the label put down in the second tab: nothing of Create Instance's comes in hand there; its own tab in front again: its symbol is in hand (the second tab's things, the first's; the line; the first tab)" \
    [list $r1 [read_in $WA] [says ciform]] {{{{RB <b1>} 0 1} {RA 0 0} paused} {{RA a1} 1 0} placing}
}
foreach how {Escape Close} {
  if {!$::tabbed_interface} break
  fresh
  start ciform a1
  xschem new_schematic create {} $FB ; settle
  set tb [xschem get current_win_path]
  xschem zoom_full ; settle ; onto 150 -100
  key l ; typed addlabel b1
  if {$how eq {Escape}} { key Escape } else { .addlabel.b.close invoke ; settle }
  stir ; set r1 [read_in $tb]
  tab_by_hand new_schematic switch $WA ; settle ; onto 170 -40
  set r2 [list [read_in $WA] [says ciform]]
  click
  check "T4-2430 the label of the second tab given up there by $how: nothing comes in hand in that tab; the first tab in front again: Create Instance's symbol is in hand and the first click puts it down (the second tab; the first; after the click the first two things)" \
    [list $r1 $r2 [lrange [sheet] 0 1]] {{RB 0 0} {{{RA a1} 1 0} placing} {RA a1}}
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
  check "F1-2430 $KIND($a)'s thing in hand, then the key of a wire and F3: the wire is under way with its options form, the form of before says it is paused, and the click that ends the wire's piece ends the command: Create Instance has its symbol in hand again, a label or pin form nothing; a wire with its options form, then the form's field edited: the wire is given up, its options form is gone, the form's thing is in hand" \
    [list $r1 $r2 $r3 $r4 $r5] [list {RA wire paused} 1 [expr {$a eq {ciform} ? {{RA a1} 1 placing} : {RA 0 paused}}] {wire 1} [list [list RA [thing $a a2]] move 0 placing]]
}

fresh
start ciform a1
xschem place_symbol $DEV name=z1 ; settle
set r1 [list [sheet] [says ciform]]
click
check "F2-2430 Create Instance's symbol in hand, then a symbol by the engine's own command: that one alone is in hand and the form says it is paused; the click puts it down and the form's symbol is in hand again" \
  [list $r1 [sheet] [in_hand] [says ciform]] {{{RA z1} paused} {RA z1 a1} 1 placing}

# ── R: Create Instance comes back by itself ──
foreach {what script} {
  {a copy of a device pasted} {xschem unselect_all ; xschem select instance 0 ; xschem copy ; start ciform a1 ; xschem paste ; settle ; onto 170 -40 ; click}
  {a graph} {start ciform a1 ; xschem add_graph ; settle ; onto 170 -40 ; click}
  {a net label by its own command} {start ciform a1 ; xschem net_label 1 ; settle ; onto 170 -40 ; click}
  {a list of two names in Add Wire Label} {start ciform a1 ; start addlabel "b1 b2" ; click ; lappend mid [sheet] ; onto 180 -100 ; click}
  {a letter typed in Add Wire Label and taken back} {start ciform a1 ; start addlabel b ; typed addlabel {}}
  {a letter typed in Add Pin and taken back} {start ciform a1 ; start addpin b ; typed addpin {}}
} {
  fresh ; set mid {}
  eval $script
  set devs {lsearch -all -inline -not [sheet] graphs:*}
  set r1 [list [in_hand] [says ciform] [lindex [eval $devs] end]]
  onto 230 -40 ; click
  check "R1-2430 Create Instance's symbol in hand, then $what: that done, the symbol is in hand again with no act, and the next click puts it down and the next one is in hand (in hand, the line, the last thing on the sheet; after the click the last two)" \
    [list $r1 [lrange [eval $devs] end-1 end]] {{1 placing a1} {a1 a2}}
}
fresh
start ciform a1 ; start addlabel "b1 b2" ; click ; stir
check "R2-2430 the second form still has a name to put down: it is in hand, and Create Instance stays paused while the pointer moves" \
  [list [sheet] [says ciform] [says addlabel]] {{RA <b1> <b2>} paused placing}
foreach how {Escape Close} {
  fresh
  start ciform a1 ; start addlabel b1
  if {$how eq {Escape}} { key Escape } else { .addlabel.b.close invoke ; settle }
  stir
  set r1 [list [sheet] [in_hand] [says ciform] [xschem get modified]]
  click ; set r2 [list [sheet] [in_hand] [says ciform] [xschem get modified]]
  check "R3-2430 the label in hand given up by $how: nothing comes by itself while the pointer moves, and Create Instance's line names the way; a click in the sheet brings its symbol in hand and puts nothing down" \
    [list $r1 $r2] {{RA 0 click 0} {{RA a1} 1 placing 0}}
}
fresh
set was $::persistent_command ; set ::persistent_command 1
start ciform a1 ; key w ; onto 170 -40 ; click ; onto 230 -40 ; click ; stir
set r1 [list [xschem get command_active] [says ciform] [sheet]]
key Escape
check "R4-2430 a wire command that goes on after each piece: Create Instance stays paused while it does; Escape ends both, as before, and nothing is left in hand" \
  [list $r1 [winfo exists .ciform] [in_hand] [sheet]] {{wire paused RA} 0 0 RA}
set ::persistent_command $was
fresh
start ciform a1 ; xschem add_graph ; settle ; onto 170 -40
lassign $::P x y ; incr ::ck 2000
event generate .drw <ButtonPress-1> -x $x -y $y -time $::ck ; settle
event generate .drw <Motion> -x [expr {$x+2}] -y $y -state 256 ; settle
set r1 [in_hand]
event generate .drw <ButtonRelease-1> -x $x -y $y -state 256 -time [expr {$::ck+60}] ; settle
check "R5-2430 the symbol does not come in hand under a button that is held: with the graph's button down, and after it is let go (in hand under the button; after)" \
  [list [sheet] [in_hand]] {{RA a1 graphs:1} 1}
## the line of a paused form: the key as it is bound now, the menu entry where there is none
fresh
start ciform a1 ; set w0 [winfo width .ciform] ; key w
set r1 [list [.ciform.status cget -text] [expr {[winfo width .ciform] <= $w0}]]
fresh
bind .drw <Key-i> {} ; bind .drw <Alt-Key-j> {xschem create_instance; break}
start_by_cmd
key w ; set r2 [list [.ciform.status cget -text] [expr {[winfo width .ciform] <= $w0}]]
fresh
bind .drw <Alt-Key-j> {}
start_by_cmd
key w ; set r3 [list [.ciform.status cget -text] [expr {[winfo width .ciform] <= $w0}]]
bind .drw <Key-i> {xschem create_instance; break}
check "R6-2430 the paused line names the key that asks the form again as it is bound now, or the menu entry where no key does, and the form is no wider for it (the key i; another key; none)" \
  [list $r1 $r2 $r3] {{{placement paused -- press i or edit the cell to go on} 1} {{placement paused -- press Alt-J or edit the cell to go on} 1} {{placement paused -- use Edit > Create Instance to go on} 1}}

## the symbol in hand in the sheet `f`, then a wire of one piece whose command goes on
proc wired {f} {
  fresh ; set ::persistent_command 1
  xschem load $f ; xschem set_modify 0 ; settle ; xschem zoom_full ; settle ; onto 150 -100
  start ciform a1 ; key w ; onto 170 -40 ; click ; onto 230 -40 ; click
}
## the wire command ended with nothing given up: the form still waits
proc wire_over {} { xschem abort_operation ; xschem abort_operation ; settle ; set ::ciform::waits 1 }
proc after_it {} { stir ; set r [list [in_hand] [says ciform]] ; click ; return [concat $r [in_hand] [list [sheet]]] }
foreach {what from script back sheetnow} {
  {another file loaded} FA {xschem load $FB} {xschem load $FA} RB
  {the way down into a block} FC {wire_over ; xschem unselect_all ; xschem select instance 0 ; xschem set_modify 0 ; xschem descend} {xschem go_back} RI
  {a new sheet} FA {xschem clear force} {xschem load $FA} {}
  {a new sheet after a new sheet, of the same name} {} {xschem clear force} {xschem load $FA} {}
} {
  if {$from ne {}} { wired [set $from] }
  if {$from eq {}} { fresh ; set ::persistent_command 1 ; xschem clear force ; settle ; onto 150 -100 ; start ciform a1 ; key w ; onto 170 -40 ; click ; onto 230 -40 ; click }
  set was_ [says ciform]
  eval $script ; settle ; set w [xschem get command_active]
  set r1 [concat [after_it] [list $w]]
  xschem set_modify 0 ; eval $back ; xschem set_modify 0 ; settle
  set r2 [after_it]
  check "R7-2430 Create Instance waits for a wire command, then $what: no symbol comes in hand there, nor at a click, nor in the sheet of before when it is back; the form stays up and its line says how to go on (the line while it waited; there: in hand, line, in hand after a click, sheet, the command that is active; back: the first three)" \
    [list $was_ $r1 [lrange $r2 0 2]] [list paused [list 0 paused 0 $sheetnow {}] {0 paused 0}]
}
wired $FC ; wire_over ; xschem unselect_all ; xschem select instance 0
xschem set_modify 0 ; xschem descend ; settle ; stir ; start_by_cmd ; set was_ [list [sheet] [xschem get currsch]]
key w ; onto 170 -40 ; click ; wire_over ; xschem set_modify 0
xschem go_back ; settle
check "R7-2430 the symbol in hand below, a wire there, then the way up: no symbol comes in the sheet above, nor at a click (below: the sheet, the level; above: in hand, line, in hand after a click)" [concat $was_ [lrange [after_it] 0 2]] {{RI a1} 1 0 paused 0}
if {$::tabbed_interface} {
  fresh ; set ::persistent_command 1
  xschem new_schematic create {} $FB ; settle ; set tb [xschem get current_win_path]
  xschem zoom_full ; settle ; onto 150 -100
  start ciform a1 ; key w ; onto 170 -40 ; click ; wire_over
  xschem set_modify 0 ; xschem new_schematic destroy $tb {} ; settle
  check "R7-2430 the tab of the symbol closed while it waits: none comes in the tab that is left, nor at a click" [lrange [after_it] 0 2] {0 paused 0}
}
## the forms that wait: the Descend form, and one that has the grab
## The display's own pointer off the window first. A suite before this one on the same display can
## leave it over the sheet; a form closed above it then brings the pointer into the sheet, and the symbol with
## it, before R8 moves the pointer itself.
event generate . <Motion> -x 1500 -y 900 -warp 1 ; settle
set ::seen {}
wired $FC
wire_over ; xschem unselect_all ; xschem select instance 0
proc in_form {} {
  if {![winfo exists .hi_descend]} { lappend ::seen noform ; return }
  catch {grab release .hi_descend} ; stir ; lappend ::seen [in_hand] [says ciform] ; destroy .hi_descend
}
after 300 in_form
hi_descend ; settle ; lappend ::seen [in_hand] ; stir ; lappend ::seen [in_hand] [says ciform]
check "R8-2430 the Descend form is up while Create Instance waits: no symbol comes in hand behind it; the form given up, the symbol comes with the pointer (behind the form: in hand, line; after it)" \
  $::seen {0 paused 0 1 placing}
wired $FA ; wire_over
toplevel .gt ; settle ; catch {grab set .gt} ; formplace::follow 1 ; settle ; set r1 [in_hand]
destroy .gt ; settle ; stir
check "R9-2430 a form that has the grab is up: no symbol comes in hand; it does once that form is gone" [list $r1 [in_hand]] {0 1}
set ::persistent_command $was

# ── Q: a read-only sheet ──
set ::boxes {}
proc bgerror {m} { lappend ::boxes $m }
foreach a {ciform addlabel addpin} {
  fresh ; set ::boxes {}
  start $a a1 ; xschem abort_operation ; xschem unselect_all ; xschem set readonly 1
  onto 170 -40 ; if {$a eq {ciform}} { click }
  typed $a a2 ; set r1 [list [.$a.status cget -text] [in_hand] [sheet]]
  click ; set r2 [list [in_hand] [sheet] $::boxes]
  xschem set readonly 0
  typed $a a3 ; set r3 [list [in_hand] [says $a]]
  check "Q1-2430 $KIND($a) in a sheet that is read-only: its line says so, nothing is in hand, no error box at a key or at a click; made editable, the next key puts its thing in hand (line, in hand, sheet; after a click, boxes; made editable)" \
    [list $r1 $r2 $r3] {{{not placing: sheetA.sch is read-only (Edit > Make Editable)} 0 RA} {0 RA {}} {1 placing}}
}
fresh ; set ::boxes {}
xschem load $FC ; settle ; xschem zoom_full ; settle ; onto 150 -100
start ciform a1 ; xschem abort_operation ; xschem unselect_all ; xschem select instance 0 ; xschem descend ; xschem set readonly 1 ; settle
onto 170 -40 ; click
check "Q2-2430 Create Instance open, the way down into a block's sheet that is read-only, a click there: no box, its line says why (line; boxes; sheet)" \
  [list [.ciform.status cget -text] $::boxes [sheet]] {{not placing: sub.sch is read-only (Edit > Make Editable)} {} RI}
xschem set readonly 0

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
    start $a a1 ; start $b b1 ; click ; onto 170 -40 ; if {$a eq {ciform}} { click } ; key Escape
    set was [picture]
    set lines {}
    foreach l [split [string range [rfile $LOG] $m end] \n] { if {$l ne {} && [string index $l 0] ne {#}} { lappend lines $l } }
    fresh
    foreach l $lines { uplevel #0 $l }
    set n 0 ; foreach l $lines { if {[string match {*a1*} $l]} { incr n } }
    check "L1-2430 $KIND($a), $KIND($b), a click for each thing put down, Escape: the lines of the session log given again make the same sheet, and none names a thing nobody put down (the same; the things on it; lines that name the first form's)" \
      [list [expr {[picture] eq $was}] [llength [sheet]] $n] [expr {$a eq {ciform} ? {1 3 1} : {1 2 0}}]
  }
}
fresh
t_finish
