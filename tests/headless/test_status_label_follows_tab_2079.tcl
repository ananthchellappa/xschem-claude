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
##
## Band S (the join of the tenth round): the sentences the round's other items say from
## inside a door (issues 2028, 2038, 2039, 2042, 2048), each raised in one tab by its real
## door, then away to the other tab and back. Green on the merged code; seen red with the
## paint taken out of switch_tab(), create_new_tab() and destroy_tab(): the other tab
## showed the sentence as its own, and back in the first tab the label read the other
## tab's line.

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
  puts "skip: S the new sentences of the round's other items, each in its own tab (no display: there is no label and there are no tabs)"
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

  ## ── BAND S (the join J_UR of the tenth round): THE NEW SENTENCES OF THE ROUND'S OTHER
  ## ITEMS, EACH IN ITS OWN TAB. Rows L say a line by hand (`xschem statusmsg -hold`); a
  ## door of the editor says its sentence from inside a command, some of them after a way
  ## down or up, a save or a walk, and what must hold is the same: the sentence is in the
  ## record of the tab the door was used in, the label shows it there, it is NOT shown in
  ## the other tab, and a sentence said in the other tab meanwhile is not lost.
  ## One table: the item and issue, the sentence (a pattern: the items' own suites pin the
  ## words), the door. Each is raised in the first tab by its real door, then the other
  ## tab is brought in front by a click on its tab, says a line of its own, and the first
  ## tab is clicked again. The writers reached: door_gave_up_say() (issue 2028), the short
  ## form after `Yes` (issue 2038), the walk's end (issue 2039, xschem::field_say), the
  ## way up's short form (issue 2042), undo_say() (issue 2048). With D-2039 the other
  ## tab's line is the one item D says in the tab in FRONT about a form of another tab
  ## (hi_descend_other_tab_say). Items B and C say no sentence in the status line.
  set ab0 $::autosave_backup ; set dr0 {} ; catch {set dr0 $::descend_readonly}
  set ::autosave_backup 1
  set ::descend_readonly 0
  set ::BSYM [t_wr [file join $scratch blk.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"]
  set ::BLKT "$head\nN 100 -100 100 100 {lab=A}\n"
  set ::TBT "$head\nC {$::BSYM} 500 0 0 0 {name=x1}\nC {$::BSYM} 700 0 0 0 {name=x3}\nC {$::BSYM} 900 0 0 0 {name=x9 schematic=[file join $scratch gone.sch]}\n"
  set ::BLK [file join $scratch blk.sch]
  set ::TB [file join $scratch tb.sch]
  set ::TBB [file join $scratch tb~.sch]
  proc b_idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
      if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
  }
  proc b_del {nm} { xschem unselect_all ; xschem select instance [b_idx $nm] ; xschem delete ; xschem unselect_all }
  proc b_down {nm} { xschem unselect_all ; xschem select instance [b_idx $nm] ; xschem descend ; xschem unselect_all }
  ## the first tab on the bench as the fixture wrote it, nothing in hand, nothing beside it
  proc b_fresh {} {
    global W1 scratch
    if {[cur] ne $W1} { xschem new_schematic switch $W1 ; update }
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    catch {xschem abort_operation}
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }
    t_wr $::TB $::TBT ; t_wr $::BLK $::BLKT
    xschem clear force
    xschem load $::TB
    xschem unselect_all
  }
  ## the boxes a door can ask stand in for the length of the band (each answers Yes / OK)
  set ::b_asks 0
  rename ::ask_save ::b_real_ask_save
  proc ::ask_save {args} { incr ::b_asks ; return yes }
  foreach b {alert_ tk_messageBox} {
    if {[llength [info commands ::$b]]} {
      rename ::$b ::b_real_$b
      proc ::$b {args} { incr ::b_asks ; return ok }
    }
  }
  ## away to the other tab and back: {the door said its sentence; the label showed it; the
  ## other tab showed its own record and nothing of the sentence; the other tab's new line
  ## stood in its record and label; back in the first tab the label and the record read
  ## the sentence; the other tab then still reads its own line; and the first tab again}
  proc b_away_back {id pat} {
    global W1 W2
    set s [rec] ; set l1 [lbl]
    catch {.tabs.x[string range $W2 2 end-4] invoke} ; update
    if {[cur] ne $W2} { xschem new_schematic switch $W2 ; update }
    set o [list [lbl] [rec]]
    if {$id eq {D-2039}} {
      hi_descend_other_tab_say x1 $W1 $::TB
      set mine [rec]
    } else {
      set mine "the other tab's own line, said while $id stood in the first tab"
      xschem statusmsg -hold $mine
    }
    set o1 [list [lbl] [rec]]
    catch {.tabs.x0 invoke} ; update
    if {[cur] ne $W1} { xschem new_schematic switch $W1 ; update }
    set b [list [lbl] [rec]]
    xschem new_schematic switch $W2 ; update
    set o2 [list [lbl] [rec]]
    xschem new_schematic switch $W1 ; update
    puts "say: $id the first tab {$s}; the other tab {$mine}"
    return [list [string match $pat $s] [expr {$l1 eq $s}] \
      [expr {[lindex $o 0] ne $s && [lindex $o 1] ne $s && [lindex $o 0] eq [lindex $o 1]}] \
      [expr {$o1 eq [list $mine $mine] && $mine ne $s && $mine ne {}}] \
      [expr {$b eq [list $s $s]}] [expr {$o2 eq [list $mine $mine]}] [expr {[lbl] eq $s && [rec] eq $s}]]
  }
  set DOORS [list \
    A-2028 {Move given up, as Escape does*} {a move in hand, then File > Save} {
      xschem wire 2000 2000 2100 2000 ; xschem unselect_all
      xschem select instance [b_idx x3]
      xschem callback .drw 2 300 300 109 0 0 0
      if {!([xschem get ui_state] & 32)} { xschem move_objects start 700 0 }
      xschem callback .drw 6 340 330 0 0 0 0
      xschem save
    } \
    D-2038 {Opened the cell's own schematic, blk.sch:*} {the way down into a block whose `schematic` names a file that is not there, answered Yes} {
      xschem unselect_all ; xschem select instance [b_idx x9]
      xschem descend -fallback
    } \
    D-2039 {Search: no instance 'xnone' on tb.sch; the walk ends here and nothing was selected.} {a walk down a path whose first name is on no instance} {
      descend_hierarchy xnone.m3
    } \
    E-2042 {See the Command window: 'tb.sch' shows this * own edits; its autosave file is not this *} {the way up after the bench's autosave file was written by something else} {
      b_del x3 ; b_down x1
      t_wr $::TBB "$::TBT\nC {$::BSYM} 1100 0 0 0 {name=x77}\n"
      xschem go_back 1
    } \
    H-2048 {Undo: nothing to take back after going down and up: *} {Delete on the bench, down, an edit saved in the block, up, u} {
      b_del x3 ; b_down x1
      xschem wire 2000 2000 2100 2000 ; xschem save
      xschem go_back ; xschem unselect_all
      xschem undo
    }]
  foreach {id pat how door} $DOORS {
    set r {the door raised}
    if {[catch {
      b_fresh
      uplevel #0 $door
      catch {update}
      set r [b_away_back $id $pat]
    } e]} { set r "the door raised: $e" }
    check "S $id the sentence of ${how}, said in the first tab; the other tab clicked, a line said\
 there, the first tab clicked again: the sentence was said and shown, the other tab never showed\
 it, its own line stood there, and back in the first tab the label and the record read the\
 sentence again; the other tab's line is not lost" $r {1 1 1 1 1 1 1}
  }
  catch {b_fresh}
  xschem set_modify 0 ; xschem clear force
  foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }
  rename ::ask_save {} ; rename ::b_real_ask_save ::ask_save
  foreach b {alert_ tk_messageBox} {
    if {[llength [info commands ::b_real_$b]]} { rename ::$b {} ; rename ::b_real_$b ::$b }
  }
  set ::autosave_backup $ab0 ; if {$dr0 ne {}} { set ::descend_readonly $dr0 }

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
