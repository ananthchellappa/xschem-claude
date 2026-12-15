# test_zero_length_wire_in_file_2331.tcl -- issue 2331 (doc/claude/issues/2331-*.md):
#
#   A SHEET FILE THAT HOLDS A WIRE OF ZERO LENGTH SHOWS THE CONNECTION DOTS OF THE WIRES THAT
#   ARE THERE.
#   A wire line whose two ends are one point (a hand edit, an importer) is dropped when the
#   sheet is read: check_collapsing_objects() (src/move.c). The table that finds the wires of
#   a place holds them by their number, and the drop moves the numbers. When the table had
#   been built before the drop (a symbol whose shown text names a pin's net asks for the nets
#   while the sheet is still being read) nothing said it was out of date: the dots were counted
#   against a wire that is gone and against wires that are others, a dot stood at a plain
#   corner or was missing at a junction, and the count ran two bytes past its block of memory
#   (valgrind; the receipt has the logs). The function says so itself now.
#
#   D*  the dots of a sheet read from a file with such a line are the dots of the same sheet
#       without it: the line first among the wires, last, on a plain corner; a second load, a
#       reload, a load that keeps the undo list with autotrim_wires on (the quiet walk of a
#       netlist asked from ASE-L reads a sheet that way)
#   H*  what holds on both sides of the cure: the wire is dropped, the sheet is not marked as
#       changed, the netlist and the saved file are those of the sheet without the line, a
#       load with autotrim_wires on
#   K*  a move that brings a wire's end onto its other end drops the wire; undo and redo
#
# The dots are read from the SVG export, which draws them from the same counts as the window
# (update_conn_cues(), src/check.c). Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R15-Z-fix.md.
set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
proc ::bgerror {msg} { puts "BGERROR: $msg : FAIL" ; incr ::fail }
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set scr [test_scratch zlw_2331]
set ::autosave_backup 0
proc slurp {f} { set fd [open $f r] ; fconfigure $fd -translation binary ; set s [read $fd] ; close $fd ; return $s }
proc spit {f s} { set fd [open $f w] ; fconfigure $fd -translation binary ; puts -nonewline $fd $s ; close $fd }

# The wires of the fixture, in the file's order: a plain corner at 200,0; a junction at
# 100,300 (a wire's end on another's middle); a second junction at 1300,0, far enough to lie
# in another cell of the table than the first four wires.
set WIRES {
  {0 0 200 0} {200 0 200 200}
  {0 300 300 300} {100 300 100 500}
  {1200 0 1500 0} {1300 0 1300 300}
}
# The library's net-name label on the first wire's end: its symbol holds a SHOWN text that
# names its pin's net (`@#0:net_name`), which is what asks for the nets (and so for the wire
# table) while the sheet is being read. A resistor beside it, for the netlist to hold a line
# (its own net-name texts are hidden, and a hidden text asks nothing).
set DEVICES {
  {C {devices/lab_show.sym} 0 0 0 0 {name=l1}}
  {C {devices/res.sym} 600 300 0 0 {name=R1 value=1k}}
}
proc sheet {wires} {
  global DEVICES
  set s "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
  foreach w $wires { append s "N $w {}\n" }
  foreach d $DEVICES { append s "$d\n" }
  return $s
}
# the fixture <tag>: its own folder, the cell always named z.sch (so the netlists compare)
proc fixture {tag wires} {
  global scr
  set d [file join $scr $tag] ; file mkdir $d
  set f [file join $d z.sch]
  spit $f [sheet $wires]
  return $f
}
# the places of the connection dots of the sheet in the window, in the sheet's own units, each
# place once, as the SVG export draws them in a view that holds every wire of the fixture
# (the same view for every sheet: a full zoom follows the width of the label's text)
proc dots {} {
  global scr
  set f [file join $scr dots.svg]
  if {[file exists $f]} { file delete $f }
  xschem zoom_box -100 -100 1600 600
  if {[catch {xschem print svg $f} e]} { return "ERR:$e" }
  if {![file exists $f]} { return nofile }
  set z [xschem get zoom] ; set xo [xschem get xorigin] ; set yo [xschem get yorigin]
  set r {}
  foreach {m cx cy} [regexp -all -inline {<circle class="l1" [^>]*cx="([^"]+)" cy="([^"]+)"} [slurp $f]] {
    lappend r "[expr {round($cx * $z - $xo)}],[expr {round($cy * $z - $yo)}]"
  }
  return [lsort -unique $r]
}
# the wires of the window that have no length
proc zero_wires {} {
  set n 0
  for {set i 0} {$i < [xschem get wires]} {incr i} {
    lassign [xschem wire_coord $i] x1 y1 x2 y2
    if {$x1 == $x2 && $y1 == $y2} { incr n }
  }
  return $n
}
# 1 when the window holds a wire with these ends
proc has_wire {x1 y1 x2 y2} {
  for {set i 0} {$i < [xschem get wires]} {incr i} {
    lassign [xschem wire_coord $i] a b c d
    if {$a == $x1 && $b == $y1 && $c == $x2 && $d == $y2} { return 1 }
  }
  return 0
}
proc netlist_of {tag} {
  global scr
  set ::netlist_dir [file join $scr nl_$tag] ; file mkdir $::netlist_dir
  if {[catch {xschem netlist} e]} { return "ERR:$e" }
  set f [file join $::netlist_dir z.spice]
  if {![file exists $f]} { return nofile }
  # the line that names the sheet's own path is the only one that may differ
  set r {}
  foreach ln [split [slurp $f] \n] { if {![string match {*sch_path*} $ln]} { lappend r $ln } }
  return [join $r \n]
}

if {[catch {
  set nw [llength $WIRES]
  set F0 [fixture f0 $WIRES]
  set F1 [fixture f1 [linsert $WIRES 0 {100 100 100 100}]]
  set F2 [fixture f2 [linsert $WIRES end {200 0 200 0}]]
  set F3 [fixture f3 [linsert $WIRES 3 {100 300 100 300}]]
  set ::autotrim_wires 0

  # ---- the sheet without such a line: what the dots are
  xschem load $F0
  set D0 [dots]
  check "Z2331-D0 the sheet with no wire of zero length (autotrim_wires 0): six wires, and the export draws a dot at the two junctions (100,300 and 1300,0), none at the plain corner" \
    [list [xschem get wires] $D0] [list $nw {100,300 1300,0}]
  set N0 [netlist_of f0]
  set S0 [file join $scr saved0.sch]
  xschem saveas $S0 schematic

  # ---- the line first among the wires: every wire behind it moves one number down
  xschem load $F1
  set w1 [xschem get wires] ; set m1 [xschem get modified]
  check "Z2331-D1 the same sheet read from a file whose FIRST wire line has no length: the dots are those of the sheet without the line (before the cure the far junction had no dot: its other wire was looked for under the number of the wire behind it)" \
    [dots] $D0
  check "Z2331-H1 that load: the wire of zero length is dropped (six wires, none without length) and the sheet is not marked as changed" \
    [list $w1 [zero_wires] $m1] [list $nw 0 0]
  check "Z2331-H2 that sheet's netlist is the netlist of the sheet without the line, byte for byte (the line of the sheet's own path left out), and it names the resistor" \
    [list [expr {[netlist_of f1] eq $N0}] [regexp -line {^R1 } $N0]] {1 1}
  set S1 [file join $scr saved1.sch]
  xschem saveas $S1 schematic
  check "Z2331-H3 that sheet saved under another name is, byte for byte, the sheet without the line saved the same way, and holds six wire lines" \
    [list [expr {[slurp $S1] eq [slurp $S0]}] [regexp -all -line {^N } [slurp $S1]]] [list 1 $nw]

  # ---- the line last, on the plain corner
  xschem load $F2
  check "Z2331-D2 the line LAST among the wires, its point on the plain corner: no dot at the corner (before the cure the wires counted the wire that was gone: a dot stood at the corner and one at the first wire's free end)" \
    [list [dots] [xschem get wires] [xschem get modified]] [list $D0 $nw 0]

  # ---- the line in the middle, on a junction
  xschem load $F3
  check "Z2331-D3 the line in the middle of the wires, its point on a junction: the dots are those of the sheet without it" \
    [list [dots] [xschem get wires]] [list $D0 $nw]

  # ---- the same file read a second time in the session, and read again
  xschem load $F1
  xschem load $F0
  xschem load $F1
  set a [dots]
  xschem reload
  check "Z2331-D4 the file with the line first, loaded again after another sheet and then read again (`xschem reload`): the dots of the sheet without the line, both times" \
    [list $a [dots] [xschem get wires]] [list $D0 $D0 $nw]

  # ---- autotrim_wires on: a load that keeps the undo list does not tidy the wires
  set ::autotrim_wires 1
  xschem load $F0
  set T0 [dots] ; set tw0 [xschem get wires]
  xschem load -noundoreset $F0
  set Q0 [dots] ; set qw0 [xschem get wires]
  xschem load $F1
  check "Z2331-H4 autotrim_wires 1, an ordinary load: the dots and the wire count of the sheet without the line read the same way (the wires are tidied at that load, which makes the table anew; the same before the cure)" \
    [list [dots] [xschem get wires] [llength $T0]] [list $T0 $tw0 2]
  xschem load -noundoreset $F1
  check "Z2331-D5 autotrim_wires 1, a load that keeps the undo list (`xschem load -noundoreset`, as the quiet way back up of a netlist's walk reads a sheet): no tidying there, and the dots are still those of the sheet without the line" \
    [list [dots] [xschem get wires] [llength $Q0]] [list $Q0 $qw0 2]
  set ::autotrim_wires 0

  # ---- a move that collapses a wire
  xschem load $F0
  xschem unselect_all
  xschem select_inside 190 190 210 210 stretch
  xschem move_objects 0 -200
  set a [list [has_wire 200 0 200 200] [zero_wires] [dots]]
  xschem undo
  set b [list [has_wire 200 0 200 200] [xschem get wires] [dots]]
  xschem redo
  check "Z2331-K1 the end 200,200 of the corner's second wire moved onto its other end: that wire is gone, no wire is left without length, the two junctions keep their dots; undo gives the wire back (six wires, the same dots), redo takes it again" \
    [list $a $b [has_wire 200 0 200 200] [zero_wires] [dots]] [list [list 0 0 $D0] [list 1 $nw $D0] 0 0 $D0]
  xschem undo
  catch {xschem set_modify 0}
} e]} {
  puts "FAIL: the suite raised: $e :: [string range $::errorInfo 0 400] : FAIL" ; incr fail
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
