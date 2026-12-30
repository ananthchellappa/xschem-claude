# test_ctrl_s_over_a_graph_saves_2421.tcl -- issue 2421: with the pointer over a graph on a
# sheet, Ctrl-S saves the sheet and, with the Cadence keys, Ctrl-R runs the simulation.
#
# The graph took both keys. Ctrl-S swapped its two vertical cursors where both were shown and
# did nothing else; Ctrl-R did nothing; nothing was said (chord_is_the_sheets(), src/callback.c).
#
# Every key is a KeyPress sent to the drawing area through its own binding, the pointer's place
# with it. First with the stock keys, then with the Cadence keys (src/cadence_style_rc).
#   S0 S1 S2  Ctrl-S over the graph, no cursor shown, one, both: the file is written, the cursors stay
#   F1        a control: Ctrl-S beside the graph
#   P1        a guard: the plain s over the graph (stock: the swap; Cadence: the sheet's wire)
#   O1 O2     a read-only sheet; an untitled sheet: what happens beside the graph happens over it
#   G1        graph_use_ctrl_key set: Ctrl-S is the graph's, as before (and beside the graph it saves)
#   V1        a Waveform Viewer's canvas: Ctrl-S swaps, nothing is saved
#   U1        a row of the user's for Ctrl-S over a graph runs its own action
#   R1 R2     Ctrl-R over the graph (stock: no key; Cadence: the question of the simulation); with
#             graph_use_ctrl_key set it does nothing, as before
#   W1        the typed command xschem swap_cursors is another way to the swap
#   M1        a guard: Ctrl-F over the graph is still the graph's zoom
#   B1        a busy window: Ctrl-S over the graph saves nothing, as beside it
#   B2        a user's row of the ASE-L run for Ctrl-S on the sheet, a busy window: the sentence over
#             the graph as beside it
#   D1 D2     Ctrl-S and Ctrl-R while the mouse holds a cursor of the graph, an object selected: the
#             key does nothing and the drag goes on to its release (a save would end it half way)
if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X; real key events on a canvas)"; flush stdout; exit 0 }
source [file join [file dirname [info script]] scratch.tcl]
set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set scratch [file normalize [test_scratch ctrl_s_graph_2421]]
set sch [file join $scratch bench.sch]
set raw [file join $scratch bench.raw]
set f [open $sch w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
puts $f "B 2 0 -400 800 0 {flags=graph\ny1=0\ny2=20\nypos1=0\nypos2=2\ndivy=5\nsubdivy=1\nunity=1\nx1=0\nx2=4e-9\ndivx=5\nsubdivx=1\nnode=\"v(a)\"\ncolor=4\ndataset=-1\nunitx=1\nlogx=0\nlogy=0}"
puts $f "N 0 200 800 200 {lab=a}"
close $f
set PRISTINE [read [set f [open $sch]]] ; close $f
set f [open $raw w]
puts $f "Title: t\nDate: x\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 5\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\nValues:"
for {set i 0} {$i<5} {incr i} { puts $f "$i\t[expr {$i*1e-9}]\n\t[expr {$i*$i}]\n" }
close $f

# the boxes and forms are counted, never shown
set ::boxes {}
proc ::tk_messageBox {args} { set i [lsearch -exact $args -message] ; lappend ::boxes [lindex $args [expr {$i+1}]] ; return cancel }
proc ::save_file_dialog {args} { lappend ::boxes save_as ; return {} }
proc ::save_as_cellview_dialog {args} { lappend ::boxes save_as ; return {} }
proc ::alert_ {args} { return 1 }
# what the run of ASE-L says, read and passed on
set ::said {}
rename ::ase::echo ::ase::echo_2421
proc ::ase::echo {args} { lappend ::said [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::echo_2421]} ; return 1 }

wm geometry . 1100x800+0+0 ; update
proc at {x y} { set z [xschem get zoom] ; list [expr {int(($x+[xschem get xorigin])/$z)}] [expr {int(($y+[xschem get yorigin])/$z)}] }
set PT(over)   {400 -200}
set PT(beside) {400 100}
proc key {where ks state} {
  lassign [at {*}$::PT($where)] x y
  focus -force .drw ; update
  event generate .drw <Motion> -x $x -y $y -state 0
  event generate .drw <KeyPress> -keysym $ks -state $state -x $x -y $y
  event generate .drw <KeyRelease> -keysym $ks -state $state -x $x -y $y
  update
}
# the sheet as it is on disk, edited; the raw file read; `n` cursors shown
proc fresh {n {name bench.sch}} {
  set ::sch [file join $::scratch $name]
  xschem abort_operation ; xschem set semaphore 0 ; xschem set_modify 0
  set f [open $::sch w] ; puts -nonewline $f $::PRISTINE ; close $f
  xschem load $::sch ; xschem set readonly 0
  xschem raw clear ; xschem raw read $::raw tran
  xschem zoom_full ; update
  foreach c {1 2} { xschem cursor $c 0 }
  if {$n > 0} { xschem cursor 1 1 ; xschem set cursor1_x 1e-9 }
  if {$n > 1} { xschem cursor 2 1 ; xschem set cursor2_x 3e-9 }
  xschem wire 0 150 800 150 ; update
  set ::boxes {}
}
proc curs {} { return [list [expr {[xschem get graph_flags] & 6}] [xschem get cursor1_x] [xschem get cursor2_x]] }
proc on_disk {} { set f [open $::sch] ; set t [read $f] ; close $f ; return [regexp -all -line {^N } $t] }
# what the sheet is: unsaved, wires in the file, the cursors
proc st {} { return [list [xschem get modified] [on_disk] [curs]] }

# the pixel at which button 1 takes the cursor A, pressed there
proc grab {} {
  set y [lindex [at 0 -200] 1] ; focus -force .drw ; update
  for {set x [lindex [at 0 0] 0]} {$x < [lindex [at 800 0] 0]} {incr x 3} {
    incr ::tm 700 ; event generate .drw <Motion> -x $x -y $y -state 0 -time $::tm
    incr ::tm 700 ; event generate .drw <ButtonPress> -button 1 -x $x -y $y -time $::tm
    if {[xschem get graph_flags] & 16} { return [list $x $y] }
    event generate .drw <ButtonRelease> -button 1 -x $x -y $y -state 256 -time $::tm ; update
  }
  return {0 0}
}
# {the drag is live, the cursor A moved with it, saved wires} after the key; the same after the release
# outside the graph
proc drag_key {ks} {
  fresh 2 ; xschem unselect_all ; xschem select wire 0 ; lassign [grab] x y
  event generate .drw <Motion> -x [incr x 30] -y $y -state 256 ; update ; set a [xschem get cursor1_x]
  event generate .drw <KeyPress> -keysym $ks -state 260 -x $x -y $y
  event generate .drw <KeyRelease> -keysym $ks -state 260 -x $x -y $y ; update
  event generate .drw <Motion> -x [incr x 30] -y $y -state 256 ; update ; set b [xschem get cursor1_x]
  set r [list [expr {([xschem get ui_state] & 32768) != 0}] [expr {$a > 1e-9 && $b > $a}] [on_disk] $::boxes]
  set y [lindex [at 0 100] 1]
  event generate .drw <Motion> -x $x -y $y -state 256
  event generate .drw <ButtonRelease> -button 1 -x $x -y $y -state 256 ; update
  lappend r [expr {([xschem get ui_state] & 32768) != 0}] [expr {[xschem get graph_flags] & 0x36}]
  return $r
}
set tm 1000

foreach prof {stock Cadence} {
  if {$prof eq {Cadence}} { source [file join $repo src cadence_style_rc] ; update }
  set graph_use_ctrl_key 0
  set c(0) {0 0 0} ; set c(1) {2 1e-09 0} ; set c(2) {6 1e-09 3e-09} ; set sw {6 3e-09 1e-09}
  foreach n {0 1 2} what {{no cursor shown} {one cursor shown} {both cursors shown}} {
    fresh $n ; set b [st]
    # (a cursor that is not shown keeps the value of before: it is read, not claimed)
    set cb [curs] ; key over s 4
    check "S$n.$prof Ctrl-S over the graph, $what: the sheet is saved, the cursors stay" \
      [list [lrange $b 0 1] [st] [lindex $cb 0]] [list {1 1} [list 0 2 $cb] [lindex $c($n) 0]]
  }
  fresh 2 ; key beside s 4
  check "F1.$prof Ctrl-S beside the graph: the same" [st] [list 0 2 $c(2)]

  fresh 2 ; key over s 0
  check "P1.$prof the plain s over the graph is what it was: [expr {$prof eq {stock} ? {the two cursors change places} : {it begins a wire of the sheet}}]" \
    [list [st] [expr {[xschem get ui_state] & 1}] $::boxes] [expr {$prof eq {stock} ? [list [list 1 1 $sw] 0 {}] : [list [list 1 1 $c(2)] 1 {}]}]
  xschem abort_operation

  foreach w {over beside} {
    fresh 2 ; xschem set readonly 1 ; xschem statusmsg {} ; key $w s 4
    set ro($w) [list [st] [string match {NOT saved: Edit > Make Editable first*} [xschem get statusmsg]]]
    fresh 2 untitled.sch ; key $w s 4
    set un($w) [list [st] $::boxes]
  }
  check "O1.$prof a read-only sheet: nothing is saved over the graph, and the status line says what it says beside it" \
    [list $ro(over) $ro(beside)] [list [list [list 1 1 $c(2)] 1] [list [list 1 1 $c(2)] 1]]
  check "O2.$prof an untitled sheet: Ctrl-S over the graph asks for the name, as beside it" \
    [list $un(over) $un(beside)] [list [list [list 1 1 $c(2)] save_as] [list [list 1 1 $c(2)] save_as]]

  set graph_use_ctrl_key 0 ; fresh 2 ; set graph_use_ctrl_key 1 ; key over s 4 ; set g1 [st] ; key beside s 4
  check "G1.$prof graph_use_ctrl_key set: over the graph Ctrl-S swaps the cursors and saves nothing, beside it it saves" \
    [list $g1 [st]] [list [list 1 1 $sw] [list 0 2 $sw]]
  set graph_use_ctrl_key 0

  fresh 2 ; xschem set wave_viewer 1 ; key over s 4 ; set v1 [st] ; xschem set wave_viewer 0
  check "V1.$prof on a Waveform Viewer's canvas Ctrl-S swaps the cursors and saves nothing" $v1 [list 1 1 $sw]

  fresh 2 ; set z0 [xschem get zoom] ; xschem bind key 115 ctrl graph view.zoom_in ; key over s 4
  check "U1.$prof a row of the user's for Ctrl-S over a graph runs its own action, nothing is saved" \
    [list [st] [expr {[xschem get zoom] < $z0}]] [list [list 1 1 $c(2)] 1]
  xschem bind key 115 ctrl graph graph.forward idle

  set ask {} ; if {$prof eq {Cadence}} { set ask [list {Run circuit simulation?}] }
  fresh 2 ; key over r 4 ; set r1 [list $::boxes [st]] ; set ::boxes {} ; key beside r 4 ; lappend r1 $::boxes
  check "R1.$prof Ctrl-R over the graph: [expr {$prof eq {stock} ? {no key here, over the graph or beside it} : {the question of the simulation comes, as beside it}}]" \
    $r1 [list $ask [list 1 1 $c(2)] $ask]
  fresh 2 ; set graph_use_ctrl_key 1 ; key over r 4 ; set graph_use_ctrl_key 0
  check "R2.$prof graph_use_ctrl_key set: Ctrl-R over the graph does nothing, as before" [list $::boxes [st]] [list {} [list 1 1 $c(2)]]

  fresh 2 ; xschem swap_cursors
  check "W1.$prof the typed command xschem swap_cursors swaps them" [st] [list 1 1 $sw]

  fresh 2 ; xschem setprop rect 2 0 x2 2e-9 ; set z0 [xschem get zoom] ; key over f 4
  check "M1.$prof Ctrl-F over the graph is still the graph's full zoom" \
    [list [expr {[xschem getprop rect 2 0 x2] == 4e-9}] [expr {[xschem get zoom] == $z0}] $::boxes] {1 1 {}}

  fresh 2 ; xschem set semaphore 2 ; key over s 4 ; set b1 [st] ; xschem set semaphore 0
  check "B1.$prof a window in the middle of a command: Ctrl-S over the graph does nothing" $b1 [list 1 1 $c(2)]

  # (the sentence is said once a second for a key held down: hence the wait)
  xschem bind key 115 ctrl canvas ase.netlist_and_run
  foreach w {over beside} { fresh 2 ; after 1300 {set ::waited 1} ; vwait ::waited ; xschem set semaphore 2 ; set ::said {} ; key $w s 4 ; set b2($w) [regexp -all {the editor is busy} $::said] ; xschem set semaphore 0 }
  xschem unbind key 115 ctrl canvas
  check "B2.$prof Ctrl-S made the key of the ASE-L run, the window in the middle of a command: `the editor is busy` is said over the graph as beside it" \
    [list $b2(over) $b2(beside)] {1 1}

  foreach {row ks chord} {D1 s Ctrl-S D2 r Ctrl-R} {
    check "$row.$prof $chord while the mouse holds a cursor of the graph, a wire selected: nothing is done and the drag goes on, to its release beside the graph" \
      [drag_key $ks] {1 1 1 {} 0 6}
  }
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
