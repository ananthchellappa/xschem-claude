## test_compare_with_no_file_gives_up_2343.tcl -- issue 2343: a compare whose file cannot be
## opened is given up with one sentence.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_compare_with_no_file_gives_up_2343
##
## WHAT THE USER MET. A new tab (`untitled.sch`, never saved), a wire, Highlight > `Set
## schematic to compare and compare with`, Cancel in the chooser. With no file chosen the
## sheet is compared with its own file, and that file is not there: the box `Unable to open
## file` came up, and came up again at every redraw, without end, because the compare stayed
## switched on. With the box up the frame's close button and `No` at its question ended
## xschem by a fault, and the other tab's unsaved edit was never asked about.
##
## The fixture: fa.sch (saved, a wire drawn in it and not saved) in the first tab, a new tab
## with no file and a wire in front. The chooser is this suite's (it answers nothing: a
## Cancel). Rows C1 to C5, T, L and G1 count the boxes with a stand-in of the box's proc;
## rows C6 and G2 to G4 run the product's own box: where one comes it is answered OK a
## bounded number of times, and the door of the row is taken while the first one is up.
##
## N  without a display: the command is refused as before (it draws).
## C  with a display: the entry's pick with the chooser cancelled, on the sheet with no
##    file: no box, one sentence, the compare off, the tab's own sheet in front; the menu's
##    tick on that sheet; a file named that is not there; the same road on the saved sheet,
##    as before (it is compared with its saved file); a compare with a file that is there;
##    the frame's button and `No` after the pick leave xschem alive, and the other tab's
##    unsaved edit is asked about.
## T  presses in a row on the sheet with no file (the entry, the menu's tick, the command
##    typed): each one says the sentence and leaves the tick off, in the tab it is made in.
## L  with a session log: the line the entry's pick leaves, given again in a second xschem,
##    ends as the session did.
## V  a compare that is made, in a window whose netlist format is Verilog: the format's word
##    is as it was after it.
## G  a name that only the load can try (a generator's, not there): no box; Ctrl-w and the
##    frame's button close the tab after its own question, xschem lives and the other tab's
##    unsaved edit is asked about; the suite's own exit comes with no box up.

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
set scratch [test_scratch compare2343]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc t_rd {path} { set f [::open $path r] ; set d [read $f] ; ::close $f ; return $d }
## the sentences, as the product says them
proc SAYW {file} { return "Compare schematics: nothing is compared, because the file $file cannot be opened. Choose a file that is there (Highlight > Set schematic to compare and compare with), or save this sheet first to compare it with its saved file." }
set SAYS {Choose a file that is there, or save this sheet first: nothing is compared (Compare schematics)}

if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FA [t_wr [file join $scratch fa.sch] "$head\nN -200 100 -100 100 {lab=WIRE_A}\n"]
set NOFILE [file join $scratch nothere.sch]
set NOGEN "[file join $scratch no_generator_here.tcl](1)"
set fa0 [t_rd $FA]

if {!$GUI} {
  set rc [catch {xschem compare_schematics $NOFILE} e]
  check "N1-2343 without a display the command is refused as before, and the compare is not switched on ({raised; it names a display; compare_sch})" \
    [list $rc [string match {*display*} $e] [expr {[info exists ::compare_sch] ? $::compare_sch : 0}]] {1 1 0}
  puts "skip: C0-2343 C1-2343 C1b-2343 C2-2343 C3-2343 C4-2343 C5-2343 C6-2343 C7-2343 T1-2343 T2-2343 L1-2343 V1-2343 G1-2343 G2-2343 G3-2343 G4-2343 a compare draws into the window (no display)"
} else {
  catch {wm geometry . 900x600+20+20} ; update
  proc t_desc {w} { set r [list $w] ; foreach c [winfo children $w] { set r [concat $r [t_desc $c]] } ; return $r }
  proc t_btn {top labels} {
    foreach w [t_desc $top] {
      if {[catch {$w cget -text} t] || [lsearch -exact {Button TButton} [winfo class $w]] < 0} continue
      if {[lsearch -exact $labels $t] >= 0} { $w invoke ; return 1 }
    }
    return 0
  }
  proc menu_pick {top label} {
    set n [.menubar index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne $top} continue
      set m [.menubar entrycget $i -menu] ; catch {uplevel #0 [$m cget -postcommand]}
      set k [$m index end]
      for {set j 0} {$j <= $k} {incr j} {
        if {[$m type $j] eq {command} && [$m entrycget $j -label] eq $label} { $m invoke $j ; return picked }
      }
    }
    return no-entry
  }
  proc t_clean {} {
    set ::compare_sch 0
    catch {destroy .alert} ; catch {destroy .dialog}
    catch {xschem set semaphore 0} ; catch {xschem abort_operation}
    set guard 0
    while {[llength [xschem windows]] > 1 && [incr guard] < 12} {
      foreach e [xschem windows] {
        set w [lindex $e 0]
        if {$w eq {.drw}} { continue }
        catch {xschem new_schematic switch $w}
        catch {xschem set semaphore 0} ; catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $w {}} ; catch {update}
      }
    }
    catch {xschem new_schematic switch .drw} ; catch {xschem set semaphore 0}
    catch {xschem unselect_all} ; catch {xschem set_modify 0}
  }
  set tabs0 $::tabbed_interface
  set ::tabbed_interface 1
  setup_tabbed_interface ; update
  ## the chooser: this suite's, a Cancel
  set ::t_choosers 0
  rename ::load_file_dialog ::t_real_load_file_dialog
  proc ::load_file_dialog {args} { incr ::t_choosers ; return {} }
  ## the question of a close: the row's answer
  set ::t_asked {} ; set ::t_answer {}
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::t_asked [lindex [split $ask \n] 0]
    set ::tctx::rcode $::t_answer
    return $::t_answer
  }
  ## the sentences the Command window is told
  set ::t_ciw {}
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {$tag in {error note} && ![string match {#*} $line]} { lappend ::t_ciw $line }
    ::t_ciw_real $line $tag
    return
  }
  ## the box: a stand-in that counts and comes back at once (rows C1 to C5)
  set ::t_alerts 0
  rename ::alert_ ::t_real_alert
  proc ::alert_ {args} { incr ::t_alerts ; return }
  proc t_redraws {n} { for {set i 0} {$i < $n} {incr i} { catch {xschem redraw} ; catch {update} } }
  ## fa.sch with an unsaved wire in the first tab; a new tab with no file and a wire in front
  proc t_setup {} {
    global FA
    t_clean
    xschem load $FA ; catch {update}
    xschem wire 500 500 600 500 ; xschem unselect_all
    xschem new_schematic create ; catch {update}
    set ::cv [xschem get current_win_path]
    xschem wire 300 400 380 400 ; xschem unselect_all
    set ::t_alerts 0 ; set ::t_ciw {} ; set ::t_asked {} ; set ::t_choosers 0
    catch {xschem statusmsg -hold {the line of the row}}
  }
  ## {boxes; sentences in the Command window; the status line; compare_sch; the file set to
  ## compare with; the sheet in front; its wires; its unsaved mark}
  proc t_now {} {
    return [list $::t_alerts $::t_ciw [xschem get statusmsg] $::compare_sch [xschem get sch_to_compare] \
      [file tail [xschem get schname]] [xschem get wires] [xschem get modified]]
  }

  t_setup
  set own [xschem get schname]
  check "C0-2343 the fixture: the tab in front has no file, a wire and an unsaved mark ({its file is there; the sheet; wires; unsaved})" \
    [list [file exists $own] [file tail $own] [xschem get wires] [xschem get modified]] {0 untitled.sch 1 1}
  set p [menu_pick Highlight {Set schematic to compare and compare with}]
  set at_once $::compare_sch
  catch {update}
  t_redraws 3
  check "C1b-2343 the tick is off as soon as that pick comes back, before any redraw" $at_once 0
  check "C1-2343 the entry picked on a sheet with no file, the chooser cancelled, three redraws: no box, one\
 sentence, the compare is off and no file is set, and the tab's own sheet is in front with\
 its wire ({picked; choosers asked; {boxes; sentences; the status line; compare_sch; the file\
 to compare with; the sheet in front; wires; unsaved}})" \
    [list $p $::t_choosers [t_now]] [list picked 1 [list 0 [list [SAYW $own]] $SAYS 0 {} untitled.sch 1 1]]

  set ::compare_sch 0 ; set ::t_alerts 0 ; set ::t_ciw {}
  catch {xschem statusmsg -hold {the line of the row}}
  set ::compare_sch 1
  t_redraws 3
  check "C2-2343 the compare switched on by the menu's tick on that sheet, three redraws: no box, the\
 sentence once, the tick is off again ({boxes; sentences; the status line; compare_sch})" \
    [lrange [t_now] 0 3] [list 0 [list [SAYW $own]] $SAYS 0]

  ## presses in a row on that sheet: {the tick; sentences so far} after each
  proc tick_pick {} {
    set n [.menubar index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne {Highlight}} continue
      set m [.menubar entrycget $i -menu] ; catch {uplevel #0 [$m cget -postcommand]}
      set k [$m index end]
      for {set j 0} {$j <= $k} {incr j} {
        if {[$m type $j] eq {checkbutton} && [$m entrycget $j -label] eq {Compare schematics}} { $m invoke $j ; catch {update} ; return picked }
      }
    }
    return no-entry
  }
  proc t_seen {} { return [list $::compare_sch [llength $::t_ciw]] }
  set ::compare_sch 0 ; set ::t_alerts 0 ; set ::t_ciw {} ; set seen {}
  menu_pick Highlight {Set schematic to compare and compare with} ; lappend seen [t_seen]
  set tp [tick_pick] ; lappend seen [t_seen]
  tick_pick ; lappend seen [t_seen]
  catch {xschem compare_schematics} ; lappend seen [t_seen]
  tick_pick ; lappend seen [t_seen]
  catch {xschem compare_schematics {}} ; lappend seen [t_seen]
  check "T1-2343 six presses in a row on the sheet with no file (the entry with the chooser cancelled; the\
 menu's tick, twice; the command typed with the chooser cancelled; the tick; the command with\
 an empty name): each one says the sentence once more and leaves the tick off, and no box\
 comes ({the tick's entry; {the tick; sentences so far} after each press; boxes})" \
    [list $tp $seen $::t_alerts] [list picked {{0 1} {0 2} {0 3} {0 4} {0 5} {0 6}} 0]

  ## a give-up in one tab, then the tick in another tab with no file: said there too
  set ::compare_sch 0 ; set ::t_ciw {}
  catch {xschem compare_schematics}
  xschem new_schematic create ; catch {update}
  catch {xschem statusmsg -hold {the line of the row}}
  set own2 [xschem get schname]
  tick_pick
  check "T2-2343 the command given up in one tab, then the menu's tick in another new tab with no file:\
 the sentence is said for that tab's sheet, in its status line too, and the tick is off\
 ({the tabs' sheets differ; sentences; the status line; the tick})" \
    [list [expr {$own2 ne $own}] $::t_ciw [xschem get statusmsg] $::compare_sch] \
    [list 1 [list [SAYW $own] [SAYW $own2]] $SAYS 0]
  catch {xschem set_modify 0} ; catch {xschem new_schematic destroy [xschem get current_win_path] {}} ; catch {update}
  catch {xschem new_schematic switch $::cv} ; catch {update}

  ## the line the entry's pick leaves in the session log, given again in a second xschem with
  ## the chooser cancelled as here: the same end
  set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
  if {$LOG eq {} || ![file exists $LOG]} {
    puts "skip: L1-2343 this xschem writes no session log (the row runs with --logdir)"
  } else {
    set ::compare_sch 0 ; set ::t_alerts 0 ; set ::t_ciw {} ; set ::t_choosers 0
    catch {xschem log_action "# row L1"}
    set n0 [file size $LOG]
    menu_pick Highlight {Set schematic to compare and compare with} ; catch {update}
    set here_end [list $::compare_sch [xschem get sch_to_compare] $::t_alerts [llength $::t_ciw] $::t_choosers]
    set f [::open $LOG r] ; seek $f $n0 ; set gained [read $f] ; ::close $f
    set lines {} ; foreach l [split $gained \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend lines $l } }
    set seg [t_wr [file join $scratch l1_given_again.log] $gained]
    set out [file join $scratch l1.out]
    set pr [t_wr [file join $scratch l1_probe.tcl] [string map [list @SEG@ $seg @OUT@ $out] {
set ::l_boxes 0 ; set ::l_said 0 ; set ::l_choosers 0
catch {rename ::alert_ {}} ; proc ::alert_ {args} { incr ::l_boxes ; return }
catch {rename ::load_file_dialog {}} ; proc ::load_file_dialog {args} { incr ::l_choosers ; return {} }
catch {rename ::ciw_echo ::l_ciw_real}
proc ::ciw_echo {line {tag {}}} { if {[string match {Compare schematics: nothing is compared*} $line]} { incr ::l_said } ; return }
proc l_go {} {
  set rc [catch {replay_action_log_run {@SEG@}} e] ; catch {update}
  set f [open {@OUT@} w]
  puts -nonewline $f [list $rc [file tail [xschem get schname]] [list $::compare_sch [xschem get sch_to_compare] $::l_boxes $::l_said $::l_choosers]]
  close $f
  exit 0
}
after 600 l_go
}]]
    set rcf [t_wr [file join $scratch l1_rc] "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\n"]
    file delete -force $out
    set was [pwd] ; set hadpwd [info exists ::env(PWD)] ; if {$hadpwd} { set pwd0 $::env(PWD) }
    cd $scratch ; set ::env(PWD) $scratch
    catch {exec timeout 120 [info nameofexecutable] --nolog --norecent --rcfile $rcf --script $pr >& [file join $scratch l1.log]}
    cd $was ; if {$hadpwd} { set ::env(PWD) $pwd0 } else { unset -nocomplain ::env(PWD) }
    set there nofile ; if {[file exists $out]} { set there [t_rd $out] }
    ## issue 2364: a compare that was given up did nothing, so the entry leaves the comment of
    ## a door that did nothing and no live line; given again, that log asks for no file
    set decl {} ; foreach l [split $gained \n] { if {[string match {# declined:*} $l]} { lappend decl $l } }
    check "L1-2343 the entry picked on the sheet with no file, the chooser cancelled: the session log gains no\
 live line, only the comment of a door that did nothing, and that log given again in a second\
 xschem (a sheet with no file) asks for no file and ends as here: the tick off, no file set,\
 no box ({the lines gained beside comments; the comment; {the tick; the file; boxes;\
 sentences; choosers} here; {raised; the sheet; the same five} in the second xschem})" \
      [list $lines $decl $here_end $there] \
      [list {} [list {# declined: compare_schematics_ask}] {0 {} 0 1 1} [list 0 untitled.sch {0 {} 0 0 0}]]
  }

  set ::compare_sch 0 ; set ::t_alerts 0 ; set ::t_ciw {}
  set rc [catch {xschem compare_schematics $NOFILE} r]
  catch {update}
  t_redraws 2
  check "C3-2343 a file named that is not there: no box, the sentence once with that file's name, the\
 answer -1, nothing compared ({raised; the answer; boxes; sentences; compare_sch; the file to\
 compare with; the sheet in front; wires})" \
    [list $rc $r $::t_alerts $::t_ciw $::compare_sch [xschem get sch_to_compare] [file tail [xschem get schname]] [xschem get wires]] \
    [list 0 -1 0 [list [SAYW $NOFILE]] 0 {} untitled.sch 1]

  set ::t_alerts 0 ; set ::t_ciw {}
  set rc [catch {xschem compare_schematics $FA} r]
  catch {update}
  check "C4-2343 a compare with a file that is there works after it: differences found, no box, no\
 sentence, the file is set ({raised; the answer; boxes; sentences; the file to compare with;\
 the sheet in front})" \
    [list $rc $r $::t_alerts $::t_ciw [xschem get sch_to_compare] [file tail [xschem get schname]]] \
    [list 0 1 0 {} $FA untitled.sch]
  catch {xschem unselect_all}

  ## a compare that is made, in a window whose netlist format is Verilog
  set nt0 $::netlist_type
  catch {xschem set netlist_type verilog} ; catch {update}
  set ntb $::netlist_type
  set ::t_alerts 0 ; set ::t_ciw {}
  set rc [catch {xschem compare_schematics $FA} r]
  catch {update}
  check "V1-2343 a window whose netlist format is Verilog, a compare with a file that is there: the format's\
 word reads verilog after it, as before it ({raised; the answer; the word before; the word\
 after; boxes; sentences})" \
    [list $rc $r $ntb $::netlist_type $::t_alerts $::t_ciw] [list 0 1 verilog verilog 0 {}]
  catch {xschem set netlist_type $nt0} ; catch {update}
  catch {xschem unselect_all}

  ## a name that only the load can try: a generator's, not there
  set ::compare_sch 0 ; set ::t_alerts 0 ; set ::t_ciw {}
  catch {xschem statusmsg -hold {the line of the row}}
  set nt0 $::netlist_type
  set rc [catch {xschem compare_schematics $NOGEN} r]
  set ::compare_sch 1
  t_redraws 3
  check "G1-2343 a generator's name that is not there, then the tick and three redraws: no box, the sentence\
 with that name and once more for the tick (the sheet's own name then), the answer -1, the\
 compare off, no file set, the tab's own sheet in front with its wire, the netlist format as\
 it was ({raised; the answer; {boxes; sentences; the status line; compare_sch; the file; the\
 sheet; wires; unsaved}; the format is as before})" \
    [list $rc $r [t_now] [expr {$::netlist_type eq $nt0}]] \
    [list 0 -1 [list 0 [list [SAYW $NOGEN] [SAYW $own]] $SAYS 0 {} untitled.sch 1 1] 1]
  set ::compare_sch 0 ; catch {xschem unselect_all}

  ## the same road on the saved sheet: with no file chosen it is compared with its saved file
  xschem new_schematic switch .drw ; catch {update}
  set ::compare_sch 0 ; set ::t_alerts 0 ; set ::t_ciw {} ; set ::t_choosers 0
  set p [menu_pick Highlight {Set schematic to compare and compare with}]
  catch {update}
  t_redraws 2
  check "C5-2343 the same road on the saved sheet is as before: compared with its saved file, the compare\
 on, no box, no sentence ({picked; choosers asked; boxes; sentences; compare_sch; the file to\
 compare with; the sheet in front; wires})" \
    [list $p $::t_choosers $::t_alerts $::t_ciw $::compare_sch [xschem get sch_to_compare] [file tail [xschem get schname]] [xschem get wires]] \
    [list picked 1 0 {} 1 $FA fa.sch 2]
  set ::compare_sch 0 ; catch {xschem unselect_all}

  ## the product's own box from here on: one that comes is answered OK, at most six times, and
  ## the frame's button is pressed while the first one is up
  rename ::alert_ {} ; rename ::t_real_alert ::alert_
  set ::t_boxes 0 ; set ::t_stop 0 ; set ::t_door1 {}
  proc t_door1 {} {
    if {$::t_door1 ne {}} { return }
    set ::t_door1 pressed
    set ::t_asked {} ; set ::t_answer no
    catch {main_window_close} ; catch {update}
    set ::t_door1 [list [xschem get ntabs] $::t_asked]
  }
  proc t_watch {} {
    if {$::t_stop} { return }
    after 120 t_watch
    if {[winfo exists .alert] && [winfo ismapped .alert]} {
      incr ::t_boxes
      t_door1
      if {$::t_boxes > 6} { set ::compare_sch 0 }
      catch {t_btn .alert OK}
    }
  }
  t_setup
  after 120 t_watch
  set p [menu_pick Highlight {Set schematic to compare and compare with}]
  catch {update}
  t_redraws 2
  t_door1
  set ::t_stop 1
  set front [list [file tail [xschem get schname]] [xschem get wires] [xschem get modified]]
  set ::t_asked {} ; set ::t_answer {}
  catch {main_window_close} ; catch {update}
  check "C6-2343 the entry picked on the sheet with no file, then the frame's close button and `No`: no box\
 came, the tab with no file is closed after its own question, xschem lives, the other tab is\
 in front with its unsaved wire, and the button pressed again asks about that tab ({picked;\
 boxes; {tabs beside the first; the question} at the first press; {the sheet in front; wires;\
 unsaved}; the question at the second press; tabs beside the first})" \
    [list $p $::t_boxes $::t_door1 $front $::t_asked [xschem get ntabs]] \
    [list picked 0 [list 0 [list {Schematic "untitled.sch" has unsaved changes.}]] {fa.sch 2 1} \
          [list {Schematic "fa.sch" has unsaved changes.}] 0]

  ## the roads of a generator's name that is not there, with the product's own box: the door is
  ## taken while the first box is up where one comes, else after the redraws
  proc t_door1 {} {
    if {$::t_door1 ne {}} { return }
    set ::t_door1 pressed
    set ::t_asked {} ; set ::t_answer no
    catch {$::t_door} ; catch {update}
    set ::t_door1 [list [xschem get ntabs] $::t_asked]
  }
  proc t_road {door} {
    global NOGEN
    set ::t_door $door ; set ::t_boxes 0 ; set ::t_stop 0 ; set ::t_door1 {}
    t_setup
    after 120 t_watch
    catch {xschem compare_schematics $NOGEN}
    set ::compare_sch 1
    t_redraws 2
    t_door1
    set ::t_stop 1 ; set ::compare_sch 0
    return [list $::t_boxes $::t_door1 [list [file tail [xschem get schname]] [xschem get wires] [xschem get modified]]]
  }
  set r [t_road close_schematic_window]
  check "G2-2343 a generator's name that is not there, the tick, then Ctrl-w's own proc and `No`: no box came,\
 the tab with no file is closed after its own question and the other tab is in front with its\
 unsaved wire ({boxes; {tabs beside the first; the question}; {the sheet in front; wires;\
 unsaved}})" \
    $r [list 0 [list 0 [list {Schematic "untitled.sch" has unsaved changes.}]] {fa.sch 2 1}]
  set r [t_road main_window_close]
  set ::t_asked {} ; set ::t_answer {}
  catch {main_window_close} ; catch {update}
  check "G3-2343 the same with the frame's close button and `No`: no box came, the tab with no file is closed\
 after its own question, xschem lives, and the button pressed again asks about the other tab\
 ({boxes; {tabs beside the first; the question}; {the sheet in front; wires; unsaved}}; the\
 question at the second press; tabs beside the first)" \
    [list $r $::t_asked [xschem get ntabs]] \
    [list [list 0 [list 0 [list {Schematic "untitled.sch" has unsaved changes.}]] {fa.sch 2 1}] \
          [list {Schematic "fa.sch" has unsaved changes.}] 0]

  check "C7-2343 the saved file is as it was" [expr {[t_rd $FA] eq $fa0}] 1

  ## the suite's own exit, asked for before a compare of that name: where a box stood in the
  ## compare, the exit came from inside it
  t_setup
  set ::t_stop 1
  after 500 {
    check "G4-2343 the suite's own exit comes half a second after a compare of a generator's name that is not\
 there was asked for: no box is up then, and the exit ends the run as an exit (a box up; the\
 answer of the compare)" [list [expr {[winfo exists .alert] && [winfo ismapped .alert]}] $::t_g4] {0 -1}
    catch {t_clean}
    t_finish
  }
  set ::t_g4 unanswered
  catch {xschem compare_schematics $NOGEN} ::t_g4
  set ::compare_sch 1
  t_redraws 2
  set ::compare_sch 0
  vwait ::t_never
}

} err]} { puts "FAIL: the suite stopped: $err : FAIL" ; incr fail }
t_finish
