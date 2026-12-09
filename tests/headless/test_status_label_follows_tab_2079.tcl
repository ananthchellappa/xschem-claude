## test_status_label_follows_tab_2079.tcl -- issue 2079: at a tab switch the status label
## is painted from the record of the tab that comes in front.
##
## Run:  tests/headless/run_suites.sh test_status_label_follows_tab_2079
##
## WHAT THE USER MET. The schematic window has ONE status label for all its tabs, and
## each tab keeps a record of its own line. After a switch to another tab the label
## kept the line of the tab that was left (its sentence, its pointer readout) until
## the pointer moved in the sheet.
##
## THE USER'S CHOICE (8 December 2026): "At a tab switch the label is painted from the
## record of the tab that comes in front."
##
## Rows L read the label as the user does (`.statusbar.1 cget -text`) after each way a
## tab comes in front: a click on the tab, the keys, a new tab, the close of a tab.
## They need the label and tabs, so a display; without one every row is a `skip:`.
## Each row compares the label with the record of the tab in front as read at that
## moment (`xschem get statusmsg`), so a pointer that rests over the sheet of a display
## nobody watches cannot change the verdict, and with the line of the tab that was
## left, which the label must no longer show.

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
set scratch [test_scratch statuslabel2079]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc cur {} { xschem get current_win_path }
proc rec {} { xschem get statusmsg }
proc lbl {} { if {[winfo exists .statusbar.1]} { return [.statusbar.1 cget -text] } ; return NO-LABEL }
## {the label reads the record of the tab in front; the label still reads `left`}
proc t_read {left} { set l [lbl] ; return [list [expr {$l eq [rec]}] [expr {$l eq $left}]] }

if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set ONE [t_wr [file join $scratch one.sch] "$head\nN 0 0 100 0 {lab=A}\n"]
set TWO [t_wr [file join $scratch two.sch] "$head\nN 0 0 100 0 {lab=B}\n"]
set LA {the first tab says this}
set LB {the second tab says that}
set LB2 {the second tab says one thing more}

if {!$GUI} {
  foreach b {L1 L2 L3 L4 L5 L6 L7} {
    puts "skip: $b the status label after a tab comes in front (no display: there is no label and there are no tabs)"
  }
} else {
  set tabs0 $::tabbed_interface
  set ::tabbed_interface 1
  setup_tabbed_interface ; update
  xschem load $ONE ; update
  set W1 [cur]
  xschem load_new_window $TWO ; update
  set W2 [cur]
  xschem statusmsg -hold $LB
  xschem new_schematic switch $W1 ; update
  xschem statusmsg -hold $LA
  set before [list [expr {$W2 ne $W1 && [string match {.x*.drw} $W2]}] [lbl] [rec]]

  ## L1: a click on the other tab's button
  catch {.tabs.x[string range $W2 2 end-4] invoke} ; update
  check "L1 two tabs, each with a line of its own; a click on the second tab: the label reads\
 the second tab's line, not the line of the tab that was left (before: two tabs, the label,\
 the record; after: the tab in front; the label is the record of the tab in front; the label\
 is still the first tab's line; the label)" \
    [list $before [cur] [t_read $LA] [lbl]] [list [list 1 $LA $LA] $W2 {1 0} $LB]

  ## L2: back, after the second tab said one thing more
  xschem statusmsg -hold $LB2
  catch {.tabs.x0 invoke} ; update
  if {[cur] ne $W1} { xschem new_schematic switch $W1 ; update }
  check "L2 the second tab says one thing more, then a click on the first tab: the label reads\
 the first tab's line again" \
    [list [cur] [t_read $LB2] [lbl]] [list $W1 {1 0} $LA]

  ## L3: the keys that switch tabs (Ctrl-Right, Ctrl-Left), as the canvas's binding hands them over
  catch {xschem callback .drw 2 300 300 65363 0 0 4} ; update
  set a [list [cur] [t_read $LA] [lbl]]
  catch {xschem callback .drw 2 300 300 65361 0 0 4} ; update
  check "L3 Ctrl-Right brings the next tab in front and the label reads its line; Ctrl-Left\
 brings the first one back and the label reads the first tab's line" \
    [list $a [cur] [t_read $LB2] [lbl]] [list [list $W2 {1 0} $LB2] $W1 {1 0} $LA]

  ## L4: a new tab (the ` + ` of the tab row): it has said nothing yet
  catch {.tabs.add invoke} ; update
  set W3 [cur]
  check "L4 the ` + ` of the tab row makes a new tab: the label reads that tab's record, which\
 holds nothing of the first tab's line" \
    [list [expr {$W3 ne $W1 && $W3 ne $W2}] [t_read $LA]] [list 1 {1 0}]

  ## L5: the close of the tab in front: the tab that comes in front has its line
  xschem statusmsg -hold {the third tab's line}
  xschem set_modify 0
  xschem new_schematic destroy $W3 {} ; update
  set front [cur]
  check "L5 the tab in front is closed: the label reads the line of the tab that comes in\
 front, not the closed tab's" \
    [list [expr {$front ne $W3}] [t_read {the third tab's line}]] [list 1 {1 0}]

  ## L6: a line with a brace is painted as it is
  xschem new_schematic switch $W1 ; update
  set BR "The netlist lacks R1: stray \{ in ns"
  xschem statusmsg -hold $BR
  xschem new_schematic switch $W2 ; update
  xschem new_schematic switch $W1 ; update
  check "L6 a line with a brace in the first tab's record, away to the second tab and back:\
 the label reads the line as it is" \
    [list [rec] [lbl]] [list $BR $BR]

  ## L7: the paint writes neither the record nor its hold; a switch that does not draw
  ## (a look at another tab without showing it) leaves the label alone
  xschem statusmsg -hold $LA
  set h0 [xschem get statusmsg_hold]
  xschem new_schematic switch $W2 {} 0
  set visit [list [cur] [lbl]]
  xschem new_schematic switch $W1 {} 0
  check "L7 a look at the other tab that does not show it (a switch that does not draw) leaves\
 the label on the line of the tab in view, and the record and its hold are as they were" \
    [list $visit [cur] [lbl] [rec] [expr {[xschem get statusmsg_hold] eq $h0}]] [list [list $W2 $LA] $W1 $LA $LA 1]

  xschem set_modify 0
  xschem new_schematic switch $W2 ; xschem set_modify 0
  xschem new_schematic destroy $W2 {} ; update
  set ::tabbed_interface $tabs0
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
