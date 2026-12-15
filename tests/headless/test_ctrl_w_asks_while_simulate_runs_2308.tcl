## test_ctrl_w_asks_while_simulate_runs_2308.tcl -- issue 2308 (doc/claude/issues/2308-*.md; the
## card `look-ctrl-w-on-a-tab-whose-simulate-run-is-under-way-closes-unasked`, its first
## thing only).
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ctrl_w_asks_while_simulate_runs_2308
##
## WHAT THE USER MET. Since issue 2200 Ctrl+w on a bench whose ASE-L run is under way asks as
## Quit does. A run started with the editor's own Simulate button was not asked about: the
## tab closed at once, the run went on, and Quit's box and the Simulate mark then named the
## sheet the main window had taken. Now the key puts up the same box for the Simulate run of
## the tab it is pressed in (tab_runs_under_way, src/xschem.tcl): `Let it finish` keeps the
## tab, so the run keeps its bench and its button.
##
##   S2308-N*  no run under way; and without a display (both arms)
##   S2308-A*  the bench alone in the main window: the box in the key's words, `Let it
##             finish` (the run keeps its button: a second press of Simulate stops it),
##             `Stop it and close` (the simulator is ended, one sentence, the sheet closes);
##             a wire in hand at the key stays in hand; Delete, `u` and the redo after it
##   S2308-B*  two tabs: a tab on another sheet closes as before; the run's tab is the one
##             that closes, whatever tab is in front at the answer; an edit made while the
##             box is up is asked about; which run is a tab's; a run of ASE-L and a run of
##             the button on one tab are named and stopped together; the same sheet in two
##             tabs: the tab that started the run asks; a tab (or a window) that took a
##             closed tab's place is not asked about the run of the sheet that stood there
##   S2308-M*  the sheet worked on during a run in the background (the Delete key, a move,
##             a click, a save, File > Save as): the Simulate mark stays, one press stops
##             the one simulator; a simulator in a terminal window, a window with no run
##             and the press after the run's end are as they were
##   S2308-F*  a property form up at the key: a close the form refuses is refused before
##             the box of the run (a Simulate run and a run of ASE-L; a typed value and
##             an unsaved sheet); the orders that stay
##   S2308-C*  the main window's close button on a tab is as it was
##   S2308-E*  the box follows the run: the run ends by itself under the box
##   S2308-P*  a window of its own: the box belongs to it
##   S2308-L*  the session log (--logdir): `Let it finish` leaves no live line of a close
##
## The simulator of the Simulate button is a stand-in that lasts for as long as a file is
## there (with a bound) and writes a last line only when it ends by itself; the bench, its
## ASE-L session and the helpers are the fixture of issue 2122. Every wait is a poll with a
## bound. Seen red on the code before the cure:
## doc/claude/left_1915_batch/receipts/R15-E-fix.md.
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH ctrlw2308
source [file join $here run_doors_fixture_2122.tcl]

proc t_done {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
proc t_sheet {} { return [file tail [xschem get schname]] }
## the sheets the editor's tabs and windows show, sorted (a Waveforms window holds none)
proc t_sheets {} {
  set out {}
  foreach e [xschem windows] {
    if {![catch {window_is_viewer [lindex $e 0]} v] && $v} { continue }
    lappend out [file tail [lindex $e 4]]
  }
  return [lsort $out]
}
## a file of this suite's own scratch folder is removed, and no other
proc t_rm {p} {
  global scratch
  if {$scratch eq {} || $p eq {} || [string first "$scratch/" $p] != 0} { error "t_rm: not a file of the scratch folder: {$p}" }
  file delete $p
}

## ── THE STAND-IN FOR THE SIMULATOR OF THE Simulate BUTTON ───────────────────────────
## it writes its process number, lasts while the file $HOLDF is there (at most a minute),
## and writes its last line only when it ends by itself
set PIDF [file join $scratch edsim.pid]
set DONE [file join $scratch edsim.done]
set HOLDF [file join $scratch edsim.hold]
set EDSIM [t_wr [file join $scratch edsim.sh] "#!/bin/sh\necho \$\$ > \$1\nn=0\nwhile \[ -f \$3 \] && \[ \$n -lt 600 \]; do sleep 0.1; n=`expr \$n + 1`; done\necho done > \$2\n" 0755]
proc t_sim_alive {pid} { return [expr {$pid ne {} && [file exists /proc/$pid] ? 1 : 0}] }
## the pid the stand-in wrote, once it has written it
proc t_sim_pid {} {
  t_until {expr {[file exists $::PIDF] && [file size $::PIDF] > 0}} 20000
  return [string trim [t_rd $::PIDF]]
}
## the stand-in is let go and every run of a Simulate button ends
proc t_sim_release {} {
  catch {t_rm $::HOLDF}
  return [t_until {expr {![llength [simulate_runs_under_way]]}} 30000]
}
## the Simulate runs under way, as {window cell} pairs
proc t_sim_runs {} {
  set out {}
  foreach r [simulate_runs_under_way] { lappend out [lrange $r 1 2] }
  return $out
}

if {[catch {

## ── N: NOTHING UNDER WAY, AND NO DISPLAY (both arms) ────────────────────────────────
check "S2308-N1 no run under way: no run is this tab's, and the key's door is not held" \
  [list [t_ans tab_runs_under_way] [t_ans tab_run_close_ask]] {{} 1}
if {!$HAVEX} {
  ## Without a display the Simulate button notes no run (it has no button to mark). A
  ## background command noted as this window's Simulate run stands in for one.
  t_wr $HOLDF held
  set id [t_ans execute 0 $EDSIM $PIDF $DONE $HOLDF]
  set ::tctx::.drw_simulate_id $id
  set pid [t_sim_pid]
  set mine [t_ans tab_runs_under_way]
  set rc [catch {close_schematic_window} r]
  check "S2308-N2 WITHOUT A DISPLAY, a background run noted as this window's Simulate run: it is this tab's run (one entry, of the button, of this window, named by the sheet), and the door of the key closes the sheet as it always did: no error, no box can be shown, the sheet left is the untitled one, the simulator goes on (the run's entry; raised; the sheet left; the simulator alive)" \
    [list $mine $rc [string match untitled*.sch [t_sheet]] [t_sim_alive $pid]] \
    [list [list [list {} $id button .drw bench]] 0 1 1]
  set ended [t_sim_release]
  check "S2308-N3 the stand-in let go ends by itself, with its last line, and no run is left" \
    [list $ended [file exists $DONE] [llength [simulate_runs_under_way]]] {1 1 0}
  xschem load $SCH
  puts "skip: S2308-A1 S2308-A2 S2308-A3 S2308-A4 S2308-A5 S2308-A6 S2308-B1 S2308-B2 S2308-B3 S2308-B4 S2308-B5 S2308-B6 S2308-B7 S2308-B8 S2308-M1 S2308-M2 S2308-M3 S2308-M4 S2308-M5 S2308-M6 S2308-M7 S2308-M8 S2308-F1 S2308-F2 S2308-F3 S2308-F4 S2308-F5 S2308-F6 S2308-C1 S2308-E1 S2308-P1 S2308-L1 S2308-L2 S2308-L3 S2308-Z1 the box at Ctrl+w during a run of the Simulate button (no DISPLAY: there is no key, no button and no box)"
} else {
  puts "skip: S2308-N2 S2308-N3 the door of the key with no display (this arm has one; rows A and B ask)"

  set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
  set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
  catch {wm geometry . 900x600+20+20} ; update
  t_windows ; catch {xschem new_schematic switch $cv}
  rename ::exit ::t_real_exit
  proc ::exit {args} { incr ::t_exits }
  set ::t_exits 0
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {args} { lappend ::t_asked [string range [lindex $args 0] 0 40] ; return {} }
  set ::t_asked {}
  t_said_on
  set B .aserunquit
  ## the Simulate button starts the stand-in, in the background
  set_sim_defaults
  set sim0 [array get ::sim spice,*]
  set ::sim(spice,default) 0
  set ::sim(spice,0,cmd) "$EDSIM $PIDF $DONE $HOLDF"
  set ::sim(spice,0,fg) 0 ; set ::sim(spice,0,st) 0
  ## the Simulate button pressed in window `w`; answers the simulator's process number
  proc t_sim_start {w} {
    t_wr $::HOLDF held
    catch {t_rm $::PIDF} ; catch {t_rm $::DONE}
    catch {xschem new_schematic switch $w} ; update
    catch {xschem set netlist_type spice}
    simulate_from_button ; update
    return [t_sim_pid]
  }
  ## the box as a user finds it: title, buttons, whole on the screen, what it says
  proc t_box {} {
    global B
    if {![t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 5000]} { return NO-BOX }
    update
    set inview [expr {[winfo viewable $B] && [winfo rootx $B] >= 0 && [winfo rooty $B] >= 0
      && [winfo rootx $B] + [winfo width $B] <= [winfo screenwidth .]
      && [winfo rooty $B] + [winfo height $B] <= [winfo screenheight .] ? 1 : 0}]
    set txt [string map [list \n { }] [$B.msg cget -text]]
    set door other
    if {[regexp {Let it finish: nothing is closed and the simulation goes on\. Close again when it has ended; nothing closes by itself\.} $txt]
        && [regexp {Stop it and close: the simulation is stopped first, as a second press of the Simulate button stops it: it writes no more results\. Then the schematic closes as it does at any other time\.$} $txt]} { set door key }
    return [list [wm title $B] [$B.btns.finish cget -text] [$B.btns.close cget -text] $inview \
      [regexp {^A simulation is running: “bench” \(started with the Simulate button\)\.} $txt] $door]
  }
  set BOXKEY [list {A simulation is running} {Let it finish} {Stop it and close} 1 1 key]
  set STOPSAID {Simulation of “bench” (started with the Simulate button) stopped: this run was ended with Stop it and close, at Ctrl+W.}
  set ENDKEY {No simulation is running any more, so the question of Ctrl+W is gone; the question itself stopped nothing and closed nothing (to close the schematic, click its sheet and press Ctrl+W).}
  ## Ctrl+w as the editor gets it: a KeyPress of `w` with Ctrl down, in window `w`
  proc t_ctrlw {w} { xschem callback $w 2 400 300 119 0 0 4 ; update }
  ## every Simulate run ended, the box gone, one tab: the bench, with nothing unsaved
  proc t_fresh {} {
    global B SCH
    t_sim_release
    catch {destroy $B} ; catch {update}
    set guard 0
    while {[llength [t_sheets]] > 1 && [incr guard] < 12} {
      foreach e [xschem windows] {
        set w [lindex $e 0]
        if {$w eq {.drw} || (![catch {window_is_viewer $w} v] && $v)} { continue }
        catch {xschem new_schematic switch $w} ; catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $w {}} ; catch {update}
      }
    }
    catch {xschem new_schematic switch .drw} ; catch {xschem set_modify 0}
    ## (a sheet that is in the window already is not asked for again: that door goes to it)
    if {[xschem get schname] ne $SCH} { xschem load $SCH ; update }
    catch {xschem unselect_all}
    set ::t_asked {} ; set ::T_SAID {} ; set ::t_exits 0
  }
  ## the other sheet in the main window's first tab, the bench in a second tab, in front:
  ## sets cv to the bench's window
  proc t_two_tabs {} {
    global SCH OTHER cv
    t_fresh
    puts "say: two tabs: the other sheet into the first tab"
    xschem load $OTHER ; update
    puts "say: two tabs: the bench into a second tab"
    xschem new_schematic create {} $SCH ; update
    set cv [xschem get current_win_path]
    catch {xschem set readonly 0}
    puts "say: two tabs: [t_sheets], the bench in $cv"
  }
  ## how long a row waits for what `Stop it and close` does: not at all long where no box came
  proc t_w {} { global B ; return [expr {[winfo exists $B] ? 30000 : 1500}] }
  set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
  proc loglines {} {
    set f [open $::LOG r] ; set d [read $f] ; close $f
    set out {}
    foreach l [split [string trimright $d \n] \n] { if {![string match {#=*} $l]} { lappend out $l } }
    return $out
  }
  ## the live lines of a slice of the log that close something
  proc closes {lines} {
    set out {}
    foreach l $lines {
      if {[string match {#*} $l]} { continue }
      if {[regexp {^(xschem exit|close_schematic_window|xschem new_schematic destroy|quit_xschem)} $l]} { lappend out $l }
    }
    return $out
  }
  ## a line typed in the Command window itself, Return pressed
  proc ciw_type_2308 {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e
    if {![winfo exists $e]} { return no-command-window }
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end
    $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return
    event generate $e <KeyRelease> -keysym Return
    update
    set how typed
    if {[llength $::ciw_history] == $n} { ciw_exec ; set how typed-and-run-by-its-proc }
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return $how
  }
  ## the session saved, so that no `Save State?` stands beside the rows
  catch {ase::ui::save_state $gkey}

  ## ── A: THE BENCH ALONE IN THE MAIN WINDOW ─────────────────────────────────────────
  t_fresh
  set cv .drw
  xschem select instance V1 ; update
  set sel0 [xschem selected_set]
  set a0 [list [t_sheets] [xschem get modified]]
  set pid [t_sim_start $cv]
  set live [list [t_sim_alive $pid] [t_sim_runs] [t_ans set ::tctx::.drw_simulate]]
  set n0 0 ; if {$LOG ne {}} { set n0 [llength [loglines]] }
  t_ctrlw $cv
  set box [t_box]
  puts "note: S2308-A1 the box, as said: [string map [list \n { }] [t_ans $B.msg cget -text]]"
  t_ctrlw $cv
  set twice [list [llength [lsearch -all -inline -glob [winfo children .] .aserunquit*]] [t_box]]
  check "S2308-A1 THE BENCH ALONE IN THE MAIN WINDOW, nothing unsaved, a run started with its Simulate button under way, Ctrl+w on the sheet: nothing is closed; the box `A simulation is running` comes up whole on the screen, names the sheet and the button, and says in the words of this door that the run is stopped as a second press of the button stops it and that the schematic closes; a second Ctrl+w leaves the one box (the bench before: one sheet, unmarked; the run: the simulator alive, listed for this window and this sheet, the button's mark; the box; the second press; the sheet; nothing asked about a save; the simulator alive)" \
    [list $a0 $live $box $twice [t_sheet] $::t_asked [t_sim_alive $pid]] \
    [list {bench.sch 0} [list 1 {{.drw bench}} orange] $BOXKEY [list 1 $BOXKEY] bench.sch {} 1]
  catch {$B.btns.finish invoke} ; update
  t_settle 300
  check "S2308-A2 `Let it finish`: the box goes, the bench stays on the screen with what was selected still selected and nothing marked unsaved, the run goes on and keeps its button (still listed for this window, the mark as it was), nothing was asked or ended (the box; the sheet; sheets; the simulator alive; the run; the mark; the selection as before, one device; unsaved; asked; exits)" \
    [list [winfo exists $B] [t_sheet] [t_sheets] [t_sim_alive $pid] [t_sim_runs] [t_ans set ::tctx::.drw_simulate] \
      [expr {[xschem selected_set] eq $sel0}] [llength $sel0] [xschem get modified] $::t_asked $::t_exits] \
    [list 0 bench.sch bench.sch 1 {{.drw bench}} orange 1 1 0 {} 0]
  if {$LOG eq {}} {
    puts "skip: S2308-L1 S2308-L2 S2308-L3 the session log is not open on this run (they run with --logdir)"
  } else {
    set new [lrange [loglines] $n0 end]
    puts "note: S2308-L1 the session log's lines of the Simulate press, the two presses of Ctrl+w and `Let it finish`: $new"
    check "S2308-L1 THE SESSION LOG after Ctrl+w answered `Let it finish`: no live line of a close stands (a replay closes nothing the session kept)" \
      [closes $new] {}
    set n0 [llength [loglines]]
    set how [ciw_type_2308 close_schematic_window]
    set tbox [t_box]
    catch {$B.btns.finish invoke} ; update
    t_settle 300
    set new [lrange [loglines] $n0 end]
    check "S2308-L2 `close_schematic_window` TYPED IN THE COMMAND WINDOW during the run, `Let it finish`: the box comes up, nothing is closed, and the typed line is a comment in the session log, not a live line (typed; the box; the sheet; live lines of a close; the comment)" \
      [list [string match typed* $how] $tbox [t_sheet] [closes $new] [lsearch -all -inline -glob $new {# declined: close_schematic_window*}]] \
      [list 1 $BOXKEY bench.sch {} {{# declined: close_schematic_window}}]
  }
  ## one press further: the run kept its button, so a second press of Simulate stops it
  catch {xschem new_schematic switch $cv} ; update
  catch {simulate_from_button} ; update
  set stopped [t_until {expr {![llength [simulate_runs_under_way]]}} 30000]
  set a3 [list $stopped [t_sim_alive $pid] [file exists $DONE]]
  t_ctrlw $cv
  t_settle 300
  check "S2308-A3 ONE PRESS FURTHER: after `Let it finish` a second press of the Simulate button stops the run, as it does at any other time (the run kept its bench and its button): the simulator is ended before its end; with no run under way Ctrl+w then closes the schematic at once, with no box (stopped; the simulator alive; its last line written; the box; the sheet left is the untitled one; asked; exits)" \
    [list $a3 [winfo exists $B] [string match untitled*.sch [t_sheet]] $::t_asked $::t_exits] \
    [list {1 0 0} 0 1 {} 0]

  t_fresh
  set pid [t_sim_start $cv]
  set n0 0 ; if {$LOG ne {}} { set n0 [llength [loglines]] }
  t_ctrlw $cv
  set box [t_box]
  set w [t_w]
  catch {$B.btns.close invoke}
  set ended [t_until {expr {![llength [simulate_runs_under_way]] && [string match untitled*.sch [t_sheet]]}} $w]
  update
  if {$LOG ne {}} {
    set new [lrange [loglines] $n0 end]
    puts "note: S2308-L3 the session log's lines of Ctrl+w and `Stop it and close` on the one sheet: $new"
    check "S2308-L3 THE SESSION LOG after `Stop it and close` on the one sheet of the main window: one live line of the close that was made, the one Ctrl+w writes there at any other time (the live lines of a close)" \
      [closes $new] {{xschem exit}}
  }
  check "S2308-A4 Ctrl+w again during a run, `Stop it and close`: the simulator is ended before its end (it wrote no last line), one sentence in the Command window names the sheet, the button and the door; then the schematic closes as Ctrl+w closes it at any other time (the sheet left is the untitled one), with no other question, and xschem is not ended (the box; ended; the simulator alive; its last line written; the sentence, times; the sheet; asked; exits)" \
    [list $box $ended [t_sim_alive $pid] [file exists $DONE] [t_said_n $STOPSAID] [string match untitled*.sch [t_sheet]] $::t_asked $::t_exits] \
    [list $BOXKEY 1 0 0 1 1 {} 0]

  ## something in hand: a wire begun on the sheet before the key (the key `w`, then Escape)
  t_fresh
  set pid [t_sim_start $cv]
  xschem callback $cv 2 400 300 119 0 0 0 ; update
  set u1 [xschem get ui_state]
  t_ctrlw $cv
  set box [t_box]
  catch {$B.btns.finish invoke} ; update
  t_settle 200
  set u2 [xschem get ui_state]
  xschem callback $cv 2 400 300 65307 0 0 0 ; update
  set u3 [xschem get ui_state]
  check "S2308-A5 SOMETHING IN HAND: a wire begun on the sheet (the key `w`), then Ctrl+w during the Simulate run: the box comes before anything is given up; `Let it finish`: the wire is in hand as it was and nothing was drawn; Escape then ends it (a wire in hand; the box; in hand after the answer as before; after Escape; the sheet; unsaved; the simulator alive)" \
    [list [expr {$u1 != 0}] $box [expr {$u2 == $u1}] $u3 [t_sheet] [xschem get modified] [t_sim_alive $pid]] \
    [list 1 $BOXKEY 1 0 bench.sch 0 1]

  ## one key further on the sheet after `Let it finish`: the Delete key takes WHAT was selected
  ## before the key (the source V1, and nothing else), `u` gives it back, the redo takes it again
  proc t_has {name} { return [expr {[catch {xschem getprop instance $name name} r] ? 0 : ($r eq $name)}] }
  t_fresh
  set pid [t_sim_start $cv]
  catch {xschem set readonly 0}
  xschem unselect_all ; xschem select instance V1 ; update
  set n0 [xschem get instances]
  t_ctrlw $cv
  set box [t_box]
  catch {$B.btns.finish invoke} ; update
  t_settle 200
  set k0 [list [t_has V1] [xschem get instances]]
  xschem callback $cv 2 400 300 65535 0 0 0 ; update
  set k1 [list [t_has V1] [t_has l1] [expr {$n0 - [xschem get instances]}]]
  xschem callback $cv 2 400 300 117 0 0 0 ; update
  set k2 [list [t_has V1] [expr {$n0 - [xschem get instances]}]]
  xschem callback $cv 2 400 300 85 0 0 1 ; update
  set k3 [list [t_has V1] [expr {$n0 - [xschem get instances]}]]
  xschem callback $cv 2 400 300 117 0 0 0 ; update
  set k4 [list [t_has V1] [expr {$n0 - [xschem get instances]}] [t_sheet] [t_sim_alive $pid]]
  catch {xschem set_modify 0} ; catch {xschem unselect_all}
  check "S2308-A6 ONE KEY FURTHER ON THE SHEET: the source V1 selected, Ctrl+w during the Simulate run, `Let it finish`; then the Delete key deletes V1 and nothing else, `u` gives it back, the redo (Shift+u) takes it again, `u` gives it back: the sheet is the bench as it was and the run goes on (the box; after the answer: V1 there, the devices; after Delete: V1 there, the label l1 there, devices fewer; after `u`; after the redo; after `u`: V1 there, devices fewer, the sheet, the simulator alive)" \
    [list $box $k0 $k1 $k2 $k3 $k4] \
    [list $BOXKEY [list 1 $n0] {0 1 1} {1 0} {0 1} {1 0 bench.sch 1}]

  ## ── B: TWO TABS ──────────────────────────────────────────────────────────────────
  ## the bench in the main window's first tab with its run, another sheet in a second tab
  t_fresh
  xschem new_schematic create {} $OTHER ; update
  set wo [xschem get current_win_path]
  set pid [t_sim_start $cv]
  xschem new_schematic switch $wo ; update
  t_ctrlw $wo
  t_settle 300
  check "S2308-B1 TWO TABS, the bench's Simulate run under way, Ctrl+w ON THE TAB OF ANOTHER SHEET: no box, that tab closes as before, the bench's tab and its run are as they were (a second tab; the box; the sheets left; the simulator alive; the run; asked)" \
    [list [expr {$wo ne $cv}] [winfo exists $B] [t_sheets] [t_sim_alive $pid] [t_sim_runs] $::t_asked] \
    [list 1 0 bench.sch 1 {{.drw bench}} {}]

  ## the bench in a SECOND tab now, its run started there; the first tab shows the other sheet
  t_two_tabs
  set b0 [list [expr {$cv ne {.drw}}] [t_sheets]]
  set pid [t_sim_start $cv]
  set mine [t_ans tab_runs_under_way]
  xschem new_schematic switch .drw ; update
  set none [t_ans tab_runs_under_way]
  xschem new_schematic switch $cv ; update
  check "S2308-B4 WHICH RUN IS A TAB'S: with the Simulate run of the second tab under way, that tab answers its run (one entry, of the button, of that window, named by its sheet), the tab of the other sheet answers none (the bench in a second tab; the entries; their kind, window and sheet; the other tab's answer)" \
    [list $b0 [llength $mine] [lrange [lindex $mine 0] 2 4] $none] \
    [list {1 {bench.sch other.sch}} 1 [list button $cv bench] {}]
  t_ctrlw $cv
  set box [t_box]
  set held [list [t_sheets] [t_sheet]]
  xschem new_schematic switch .drw ; update
  set front [t_sheet]
  set w [t_w]
  catch {$B.btns.close invoke}
  set ended [t_until {expr {![llength [simulate_runs_under_way]] && [t_sheets] ne {bench.sch other.sch}}} $w]
  update
  check "S2308-B2 Ctrl+w ON THE TAB WHOSE SIMULATE RUN IS UNDER WAY (a second tab): the box, and both tabs stay; then THE OTHER TAB IS BROUGHT IN FRONT while the box is up, and `Stop it and close`: the simulator is ended and THE RUN'S TAB is the one that closes, not the tab in front (the box; the tabs while it is up, the bench in front; the other sheet in front at the answer; ended; the simulator alive; the sheets left; the sentence, times; asked; exits)" \
    [list $box $held $front $ended [t_sim_alive $pid] [t_sheets] [t_said_n $STOPSAID] $::t_asked $::t_exits] \
    [list $BOXKEY {{bench.sch other.sch} bench.sch} other.sch 1 0 other.sch 1 {} 0]

  ## the same state; an edit is made on the bench while the box is up
  t_two_tabs
  set pid [t_sim_start $cv]
  t_ctrlw $cv
  set box [t_box]
  if {[xschem get current_win_path] eq $cv} { catch {xschem wire 2000 2000 2100 2000} ; update }
  set ::t_asked {}
  set w [t_w]
  catch {$B.btns.close invoke}
  set asked [t_until {expr {[llength $::t_asked] >= 1}} $w]
  update
  check "S2308-B3 Ctrl+w during the Simulate run of a second tab, and while the box is up the sheet is EDITED; `Stop it and close`: the simulator is ended, and the close goes on with the question Ctrl+w always asks about an unsaved sheet; Cancel there: the tab stays with its edit (the box; asked, once; the simulator alive; the sheets; the sheet in front and its mark; exits)" \
    [list $box $asked [llength $::t_asked] [t_sim_alive $pid] [t_sheets] [t_sheet] [xschem get modified] $::t_exits] \
    [list $BOXKEY 1 1 0 {bench.sch other.sch} bench.sch 1 0]
  catch {xschem undo} ; catch {xschem set_modify 0}

  ## the bench in TWO tabs (the question `Already open` answered OK by a stand-in); the run is
  ## started in the second one
  t_fresh
  rename ::already_open_question ::t_aoq_2308
  proc ::already_open_question {args} { return ok }
  xschem new_schematic create {} $SCH ; update
  rename ::already_open_question {} ; rename ::t_aoq_2308 ::already_open_question
  set cv [xschem get current_win_path]
  set twice [list [expr {$cv ne {.drw}}] [t_sheets]]
  set pid [t_sim_start $cv]
  t_ctrlw $cv
  set box [t_box]
  catch {$B.btns.finish invoke} ; update
  t_settle 200
  check "S2308-B6 THE SAME SHEET IN TWO TABS, the Simulate run started in the second: Ctrl+w on that tab asks all the same: the run is told by the window that started it, and its button would go with the tab; `Let it finish`: both tabs stay, the run goes on (a second tab on the bench; the box; the sheets; the run, of that window; the simulator alive)" \
    [list $twice $box [t_sheets] [t_sim_runs] [t_sim_alive $pid]] \
    [list {1 {bench.sch bench.sch}} $BOXKEY {bench.sch bench.sch} [list [list $cv bench]] 1]

  ## a tab that TAKES THE PLACE of the run's tab: the other sheet in the first tab, the bench
  ## with its run in the second; the first tab is closed (the main window takes the bench),
  ## and a new tab on the other sheet gets the place the run was started in
  proc t_new_place {} {
    global B OTHER cv
    set pid [t_sim_start $cv]
    xschem new_schematic switch .drw ; update
    t_ctrlw .drw
    t_settle 400
    set first [list [winfo exists $B] [t_sheets]]
    xschem new_schematic create {} $OTHER ; update
    set nw [xschem get current_win_path]
    set shows [file tail [xschem get schname]]
    set mine [t_ans tab_runs_under_way]
    set ::T_SAID {}
    t_ctrlw $nw
    set box none
    if {[t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 1500]} {
      set box [string range [string map [list \n { }] [$B.msg cget -text]] 0 40]
      ## the answer that would end a simulation
      catch {$B.btns.close invoke}
      t_until [list expr "!\[file exists /proc/$pid\]"] 8000
    }
    t_settle 500
    return [list $first [expr {$nw eq $cv}] $shows [llength $mine] $box [t_sim_alive $pid] [t_sheets] [t_said_n {Simulation of *stopped*}]]
  }
  t_two_tabs
  set r [t_new_place]
  check "S2308-B7 A TAB THAT TOOK A CLOSED TAB'S PLACE IS NOT ASKED ABOUT ANOTHER SHEET'S RUN: the other sheet in the first tab, the bench with its Simulate run in the second; Ctrl+w on the first tab closes it (no box) and the main window takes the bench; a new tab on the other sheet gets the place the run was started in; Ctrl+w there: no run is that tab's, no box, nothing is stopped, nothing is said of a stop, and the tab closes as it does at any other time (the first tab's close: the box, the sheets left; the new tab has the run's old place; it shows the other sheet; runs that are its own; the box at its key; the bench's simulator alive; the sheets left; a stop said, times)" \
    $r [list {0 bench.sch} 1 other.sch 0 none 1 bench.sch 0]
  ## the same with windows of their own in place of tabs
  t_fresh
  set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update
  xschem load $OTHER ; update
  xschem new_schematic create {} $SCH ; update
  set cv [xschem get current_win_path]
  catch {xschem set readonly 0}
  set wins [list $::tabbed_interface [expr {[winfo toplevel $cv] ne {.}}]]
  set r [t_new_place]
  t_fresh
  set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
  set cv .drw
  check "S2308-B8 THE SAME WITH WINDOWS OF THEIR OWN: the other sheet in the main window, the bench with its Simulate run in a second window; Ctrl+w on the main window's sheet closes it and the main window takes the bench; a new window on the other sheet gets the place the run was started in; Ctrl+w there: no box, nothing is stopped, the window closes (no tabs, the bench in a window of its own; the main window's close: the box, the sheets left; the new window has the run's old place; it shows the other sheet; runs that are its own; the box at its key; the bench's simulator alive; the sheets left; a stop said, times)" \
    [list $wins $r] [list {0 1} [list {0 bench.sch} 1 other.sch 0 none 1 bench.sch 0]]

  ## ── M: THE SHEET WORKED ON WHILE ITS SIMULATE RUN IS UNDER WAY ─────────────────────
  ## the Simulate entry's mark in the menu bar, and what the window keeps beside it
  proc t_mark {} {
    set m ? ; catch {set m [[xschem get top_path].menubar entrycget Simulate -background]}
    set v ? ; catch {set v [set ::tctx::[xschem get current_win_path]_simulate]}
    return [list $m $v]
  }
  ## ONE press of Simulate in window `w` while the run of the simulator `pid` is under way:
  ## {a second simulator was started; the first is alive; the runs listed}
  proc t_press {w pid} {
    catch {t_rm $::PIDF}
    catch {xschem new_schematic switch $w} ; update
    catch {simulate_from_button} ; update
    set second [t_until {expr {[file exists $::PIDF] && [file size $::PIDF] > 0}} 1500]
    t_until [list expr "!\[file exists /proc/$pid\]"] [expr {$second ? 300 : 8000}]
    set ::t_pid2 {} ; if {$second} { set ::t_pid2 [string trim [t_rd $::PIDF]] }
    return [list $second [t_sim_alive $pid] [t_sim_runs]]
  }
  ## every stand-in is let go (none is ended by a signal of this suite); by pid, which is alive
  proc t_left {args} {
    catch {t_rm $::HOLDF}
    set out {}
    foreach p $args {
      if {$p ne {}} { t_until [list expr "!\[file exists /proc/$p\]"] 10000 }
      lappend out [t_sim_alive $p]
    }
    t_until {expr {![llength [simulate_runs_under_way]]}} 5000
    return $out
  }
  ## the middle of a device on the canvas, in pixels
  proc t_at {name} {
    regexp {Instance: (\S+) (\S+) (\S+) (\S+)} [xschem instance_bbox $name] -> x1 y1 x2 y2
    set z [xschem get zoom]
    return [list [expr {int((($x1 + $x2) / 2.0 + [xschem get xorigin]) / $z)}] [expr {int((($y1 + $y2) / 2.0 + [xschem get yorigin]) / $z)}]]
  }
  set RUNS {{.drw bench}}
  t_fresh
  set cv .drw
  catch {xschem set readonly 0}
  set pid [t_sim_start $cv]
  set m0 [t_mark]
  xschem unselect_all ; xschem select instance V1 ; update
  xschem callback $cv 2 400 300 65535 0 0 0 ; update
  set m1 [list [t_has V1] [xschem get modified] [t_mark] [t_sim_runs]]
  set pr [t_press $cv $pid]
  set left [t_left $pid $::t_pid2]
  xschem callback $cv 2 400 300 117 0 0 0 ; update
  set back [t_has V1]
  catch {xschem unselect_all} ; catch {xschem set_modify 0}
  check "S2308-M1 THE SHEET EDITED WHILE ITS SIMULATE RUN IS UNDER WAY, the source V1 deleted with the Delete key: the Simulate entry stays orange and the window keeps saying that its run is under way; ONE press of Simulate then stops that ONE simulator and starts none; no simulator is left alive; `u` gives V1 back (the mark and what the window keeps, after the press of Simulate; after the Delete key: V1 there, unsaved, the mark, the run listed; the one press: a second simulator started, the first alive, runs listed; alive after all were let go, by pid: the first, a second; V1 there after `u`)" \
    [list $m0 $m1 $pr $left $back] [list {orange orange} [list 0 1 {orange orange} $RUNS] {0 0 {}} {0 0} 1]

  t_fresh
  set pid [t_sim_start $cv]
  xschem unselect_all ; xschem select instance V1 ; update
  set b0 [xschem instance_bbox V1]
  xschem callback $cv 2 400 300 109 0 0 0 ; update
  xschem callback $cv 6 460 300 0 0 0 0 ; update
  xschem callback $cv 4 460 300 0 1 0 0 ; update
  xschem callback $cv 5 460 300 0 1 0 256 ; update
  set m1 [list [expr {[xschem instance_bbox V1] ne $b0}] [xschem get modified] [t_mark] [t_sim_runs]]
  set pr [t_press $cv $pid]
  set left [t_left $pid $::t_pid2]
  xschem callback $cv 2 400 300 117 0 0 0 ; update
  set back [expr {[xschem instance_bbox V1] eq $b0}]
  catch {xschem unselect_all} ; catch {xschem set_modify 0}
  check "S2308-M2 THE SAME AFTER A MOVE: V1 moved with the key `m` and a click during the run: the mark stays, one press of Simulate stops the one simulator, none is left alive, `u` puts V1 back (after the move: V1 moved, unsaved, the mark and what the window keeps, the run listed; the one press: a second simulator started, the first alive, runs listed; alive after all were let go: the first, a second; V1 back after `u`)" \
    [list $m1 $pr $left $back] [list [list 1 1 {orange orange} $RUNS] {0 0 {}} {0 0} 1]

  ## nothing is edited: a click on the source selects it, and the engine refreshes what it
  ## shows beside the devices (the step a click that back-annotates ends in, here by its command)
  t_fresh
  set pid [t_sim_start $cv]
  xschem unselect_all ; update
  lassign [t_at V1] px py
  xschem callback $cv 4 $px $py 0 1 0 0 ; update
  xschem callback $cv 5 $px $py 0 1 0 256 ; update
  set m1 [list [expr {[lsearch -exact [xschem selected_set] V1] >= 0}] [xschem get modified] [t_mark]]
  catch {xschem set_modify -2} ; update
  set m2 [t_mark]
  set pr [t_press $cv $pid]
  set left [t_left $pid $::t_pid2]
  catch {xschem unselect_all}
  check "S2308-M3 NOTHING EDITED, A CLICK ON THE SOURCE during the run (it selects V1), then the engine's refresh of the values it shows beside the devices (`xschem set_modify -2`, the step a click that back-annotates ends in): the mark stays both times, one press of Simulate stops the one simulator (after the click: V1 selected, unsaved, the mark and what the window keeps; after the refresh; the one press: a second simulator started, the first alive, runs listed; alive after all were let go: the first, a second)" \
    [list $m1 $m2 $pr $left] [list {1 0 {orange orange}} {orange orange} {0 0 {}} {0 0}]

  ## the sheet edited AND SAVED during the run (the other sheet of the fixture: no session is its own)
  t_fresh
  xschem load $OTHER ; update
  catch {xschem set readonly 0}
  set pid [t_sim_start $cv]
  set m0 [list [t_mark] [t_sim_runs]]
  catch {xschem wire 2000 2000 2100 2000} ; update
  set rc [catch {xschem save} msg] ; update
  set m1 [list $rc [xschem get modified] [t_mark] [t_sim_runs]]
  set pr [t_press $cv $pid]
  set left [t_left $pid $::t_pid2]
  catch {xschem undo} ; catch {xschem save} ; update
  check "S2308-M4 THE SHEET EDITED AND SAVED WHILE ITS SIMULATE RUN IS UNDER WAY (a wire drawn, File > Save's command): the mark stays orange, the run stays this window's and stays listed (Quit and Ctrl+w still ask about it), and one press of Simulate stops the one simulator (after the press of Simulate: the mark and what the window keeps, the run listed; after the save: raised, unsaved, the mark, the run listed; the one press: a second simulator started, the first alive, runs listed; alive after all were let go: the first, a second)" \
    [list $m0 $m1 $pr $left] [list [list {orange orange} {{.drw other}}] [list 0 0 {orange orange} {{.drw other}}] {0 0 {}} {0 0}]

  ## a simulator in a terminal window: the entry's command starts with the `terminal` setting,
  ## which is a stand-in here (it opens no window and lasts as the other stand-in does). Such
  ## a run is not listed and no door asks about it, and an edit and a save do what they do in
  ## a window with no run
  t_fresh
  set term0 $::terminal ; set cmd0 $::sim(spice,0,cmd)
  set EDTERM [t_wr [file join $scratch edterm.sh] "#!/bin/sh\necho \$\$ > '$PIDF'\nn=0\nwhile \[ -f '$HOLDF' \] && \[ \$n -lt 600 \]; do sleep 0.1; n=`expr \$n + 1`; done\necho done > '$DONE'\n" 0755]
  set ::terminal $EDTERM
  set ::sim(spice,0,cmd) {$terminal -e {sh -c true}}
  puts "say: before the press with a terminal entry: DISPLAY [expr {[info exists ::env(DISPLAY)] ? $::env(DISPLAY) : {}}]"
  set pid [t_sim_start $cv]
  set m0 [list [t_sim_alive $pid] [t_mark] [t_sim_runs]]
  xschem unselect_all ; xschem select instance V1 ; update
  xschem callback $cv 2 400 300 65535 0 0 0 ; update
  set m1 [list [t_has V1] [lindex [t_mark] 0] [expr {[lindex [t_mark] 1] eq {orange}}] [info exists ::tctx::${cv}_simulate_id]]
  set pr [t_press $cv $pid]
  set left [t_left $pid $::t_pid2]
  xschem callback $cv 2 400 300 117 0 0 0 ; update
  catch {xschem unselect_all} ; catch {xschem set_modify 0}
  ## ...and the sheet saved with the terminal open (the other sheet of the fixture)
  t_fresh
  xschem load $OTHER ; update
  catch {xschem set readonly 0}
  set pid [t_sim_start $cv]
  catch {xschem wire 2000 2000 2100 2000} ; update
  set rc [catch {xschem save} msg] ; update
  set s1 [list $rc [t_mark] [info exists ::tctx::${cv}_simulate_id]]
  set pr2 [t_press $cv $pid]
  set left2 [t_left $pid $::t_pid2]
  catch {xschem undo} ; catch {xschem save} ; update
  set ::terminal $term0 ; set ::sim(spice,0,cmd) $cmd0
  set bg $::simulate_bg
  check "S2308-M5 A SIMULATOR IN A TERMINAL WINDOW (the entry's command starts with the terminal setting; the terminal program is a stand-in that opens no window) IS AS IT ALWAYS WAS: such a run is not listed, an edit takes the Simulate mark off, and one press of Simulate then opens a NEW terminal and leaves the open one alone; a save takes the mark off and forgets the run's id, and one press then opens a new terminal too (the stand-in is a program; after the press of Simulate: the terminal alive, the mark and what the window keeps, runs listed; after the Delete key: V1 there, the mark, the window says orange, the id kept; the one press: a second terminal started, the first alive, runs listed; alive after all were let go: the first, the second; after a wire and a save: raised, the mark and what the window keeps, the id kept; the one press: a second terminal started, the first alive, runs listed; alive after all were let go)" \
    [list [file executable $EDTERM] $m0 $m1 $pr $left $s1 $pr2 $left2] \
    [list 1 [list 1 {orange orange} {}] [list 0 $bg 0 1] {1 1 {}} {0 0} [list 0 [list $bg $bg] 0] {1 1 {}} {0 0}]

  ## a window with no run under way is as it was: an edit takes the mark of the last run off
  t_fresh
  set pid [t_sim_start $cv]
  t_sim_release ; t_settle 300
  set g0 [t_mark]
  xschem unselect_all ; xschem select instance V1 ; update
  xschem callback $cv 2 400 300 65535 0 0 0 ; update
  set g1 [t_mark]
  xschem callback $cv 2 400 300 117 0 0 0 ; update
  catch {xschem unselect_all} ; catch {xschem set_modify 0}
  t_two_tabs
  set pid [t_sim_start $cv]
  xschem new_schematic switch .drw ; update
  set h0 [t_mark]
  catch {xschem wire 2000 2000 2100 2000} ; update
  set h1 [t_mark]
  catch {xschem undo} ; catch {xschem set_modify 0}
  xschem new_schematic switch $cv ; update
  set h2 [t_mark]
  set bg $::simulate_bg
  check "S2308-M6 A WINDOW WITH NO RUN UNDER WAY IS AS IT WAS: after a run that ended by itself the mark says how it ended, and an edit takes that mark off; with the run of a second tab under way, the first tab's mark is the plain one before and after an edit there, and back on the run's tab the mark is orange (the mark and what the window keeps: after a run that ended by itself; after the Delete key; the tab beside the run's, before an edit and after it; back on the run's tab)" \
    [list $g0 $g1 $h0 $h1 $h2] [list {Green Green} [list $bg $bg] [list $bg $bg] [list $bg $bg] {orange orange}]

  ## File > Save as under another name during the run (the other sheet of the fixture): the
  ## run stays the window's; a Save as that failed leaves everything as it was
  t_fresh
  xschem load $OTHER ; update
  catch {xschem set readonly 0}
  set pid [t_sim_start $cv]
  set AS [file join $scratch saveas_2308.sch]
  set rc [catch {xschem saveas $AS schematic} msg] ; update
  set a1 [list $rc [file exists $AS] [t_sheet] [t_mark] [t_sim_runs] [llength [t_ans tab_runs_under_way]]]
  t_ctrlw $cv
  set box [t_box]
  catch {$B.btns.finish invoke} ; update
  t_settle 300
  set a2 [list [lrange $box 0 3] [lindex $box 5] [t_sheet] [t_sim_alive $pid]]
  ## (no press where the key closed the tab: the press would be another sheet's)
  set ::t_pid2 {}
  set pr {the key closed the tab}
  if {[t_sheet] eq {saveas_2308.sch}} { set pr [t_press $cv $pid] }
  set left [t_left $pid $::t_pid2]
  t_fresh
  xschem load $OTHER ; update
  catch {xschem set readonly 0}
  set pid [t_sim_start $cv]
  set RO [file join $scratch saveas_refused_2308]
  file mkdir $RO ; file attributes $RO -permissions 0555
  set ::t_alerts {}
  rename ::alert_ ::t_alert_2308 ; proc ::alert_ {args} { lappend ::t_alerts [lindex $args 0] ; return 1 }
  rename ::tk_messageBox ::t_mbox_2308 ; proc ::tk_messageBox {args} { lappend ::t_alerts $args ; return ok }
  set rc2 [catch {xschem saveas [file join $RO refused.sch] schematic} msg] ; update
  rename ::alert_ {} ; rename ::t_alert_2308 ::alert_ ; rename ::tk_messageBox {} ; rename ::t_mbox_2308 ::tk_messageBox
  file attributes $RO -permissions 0755
  set f1 [list [file exists [file join $RO refused.sch]] [expr {[llength $::t_alerts] > 0}] [t_sheet] [t_mark] [t_sim_runs] [llength [t_ans tab_runs_under_way]]]
  set pr2 [t_press $cv $pid]
  set left2 [t_left $pid $::t_pid2]
  check "S2308-M7 File > Save as UNDER ANOTHER NAME WHILE THE SHEET'S SIMULATE RUN IS UNDER WAY (`xschem saveas <file> schematic`): the run stays this window's under the new name: the mark stays orange, the run stays listed, Ctrl+w asks (the box, nothing closed), and one press of Simulate stops the one simulator. A Save as that FAILED (a folder that takes no file) leaves the name, the mark and the run as they were (after the Save as: raised, the file there, the sheet, the mark and what the window keeps, the run listed, runs of this tab; Ctrl+w: the box's title and buttons, its door, the sheet, the simulator alive; the one press: a second simulator started, the first alive, runs listed; alive after all were let go: the first, a second; the Save as that failed: the file there, something said, the sheet, the mark, the run listed, runs of this tab; the one press; alive after all were let go)" \
    [list $a1 $a2 $pr $left $f1 $pr2 $left2] \
    [list [list 0 1 saveas_2308.sch {orange orange} {{.drw saveas_2308}} 1] [list [lrange $BOXKEY 0 3] key saveas_2308.sch 1] {0 0 {}} {0 0} \
          [list 0 1 other.sch {orange orange} {{.drw other}} 1] {0 0 {}} {0 0}]

  ## the press after the run's END, on a sheet that was edited during the run: one simulator
  ## is started, as it always was (nothing is live then, and the mark of the ended run is no
  ## mark of a run under way)
  t_fresh
  catch {xschem set readonly 0}
  set pid [t_sim_start $cv]
  xschem unselect_all ; xschem select instance V1 ; update
  xschem callback $cv 2 400 300 65535 0 0 0 ; update
  set e0 [list [t_has V1] [t_mark]]
  t_sim_release ; t_settle 300
  set e1 [list [t_sim_alive $pid] [t_mark] [t_sim_runs] [info exists ::tctx::${cv}_simulate_id]]
  t_wr $::HOLDF held
  set pr [t_press $cv $pid]
  set e2 [list [lindex $pr 0] [t_sim_alive $::t_pid2] [t_mark] [t_sim_runs]]
  set pid2 $::t_pid2
  set left [t_left $pid $pid2]
  xschem callback $cv 2 400 300 117 0 0 0 ; update
  set back [t_has V1]
  catch {xschem unselect_all} ; catch {xschem set_modify 0}
  check "S2308-M8 THE PRESS AFTER THE RUN'S END, the sheet edited during the run (the Delete key on V1): the run ends by itself and the mark says how it ended; ONE press of Simulate then starts ONE simulator, which is the window's run (orange, listed); none is left alive; `u` gives V1 back (after the Delete key: V1 there, the mark; after the end: the simulator alive, the mark, runs listed, the id kept; the one press: a simulator started, it is alive, the mark, runs listed; alive after all were let go: the first, the next; V1 there after `u`)" \
    [list $e0 $e1 $e2 $left $back] \
    [list {0 {orange orange}} [list 0 {Green Green} {} 0] [list 1 1 {orange orange} $RUNS] {0 0} 1]

  ## ── F: A PROPERTY FORM UP AT THE KEY ──────────────────────────────────────────────
  ## the steps are run while the form of V1 (the key `q`) is up; the form is then left by Cancel
  set ::t_fn 0
  proc t_form_poll {tok} {
    if {$tok ne $::t_ftok || $::t_fdone ne {}} { return }
    if {[winfo exists .dialog] && [winfo viewable .dialog]} {
      set ::t_fdone BUSY
      catch {update}
      if {[catch {uplevel #0 $::t_fsteps} m]} { set ::t_frec "the steps raised: [string range $m 0 200]" }
      catch { if {[winfo exists .dialog]} { slickprop::cancel } }
      catch { if {[winfo exists .dialog]} { destroy .dialog } }
      set ::t_fdone left
      return
    }
    if {[clock milliseconds] - $::t_ft0 < 15000} { after 40 [list t_form_poll $tok] } else { set ::t_fdone NO-FORM }
  }
  proc t_with_form {steps} {
    global cv
    set ::t_fdone {} ; set ::t_ft0 [clock milliseconds] ; set ::t_fsteps $steps ; set ::t_frec {}
    set ::t_ftok [incr ::t_fn]
    xschem unselect_all ; xschem select instance V1
    after 40 [list t_form_poll $::t_ftok]
    catch {xschem callback $cv 2 300 300 113 0 0 0}
    set t0 [clock milliseconds]
    while {$::t_fdone in {{} BUSY} && [clock milliseconds] - $t0 < 60000} { catch {update} ; after 20 }
    return $::t_fdone
  }
  ## is the run of the case's kind under way
  proc t_frun {} { return [expr {$::t_kind eq {S} ? [llength [simulate_runs_under_way]] : [t_running]}] }
  ## with the form up: a value typed in it, or a wire drawn behind it; the run started;
  ## Ctrl+w; where the box of the run comes, `Stop it and close` is pressed
  set F_STEPS {
    if {$::t_how eq {typed}} {
      catch {set e $::slickprop::cur(entry,value) ; $e delete 0 end ; $e insert 0 7}
    } elseif {$::t_how eq {unsaved}} {
      catch {xschem wire 2000 2000 2100 2000}
    }
    catch {update}
    set ::t_fpid {}
    if {$::t_kind eq {S}} {
      set ::t_fpid [t_sim_start $cv]
    } else {
      t_hold ; catch {xschem new_schematic switch $cv} ; t_callkey $cv ; update ; t_until {t_running} 60000
    }
    set live [t_frun]
    set ::T_SAID {} ; set ::t_asked {}
    t_ctrlw $cv
    set box [t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 1500]
    if {$box && $::t_how ne {none}} {
      catch {$B.btns.close invoke}
      t_until {expr {![t_frun]}} 15000
      t_settle 600
    }
    set ::t_frec [list $live $box [t_frun] [expr {$::t_fpid eq {} ? {-} : [t_sim_alive $::t_fpid]}] \
      [string trim [xschem get statusmsg]] [t_sheets] [winfo exists .dialog] [llength $::t_asked] [t_said_n {Simulation of *stopped*}]]
    catch { if {[winfo exists $B]} { $B.btns.finish invoke } }
  }
  set fn 0
  foreach {kind how line} [list \
      S typed   {Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)} \
      S unsaved {Close the form `Edit Properties` first: nothing was closed (Close)} \
      A typed   {Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)} \
      A unsaved {Close the form `Edit Properties` first: nothing was closed (Close)}] {
    incr fn
    set ::t_kind $kind ; set ::t_how $how
    t_two_tabs
    set r [t_with_form $F_STEPS]
    catch {xschem undo} ; catch {xschem set_modify 0}
    catch {t_release}
    set what [expr {$kind eq {S} ? {A RUN OF THE SIMULATE BUTTON} : {A RUN OF THE BENCH'S ASE-L SESSION}}]
    set held [expr {$how eq {typed} ? {a value typed in it and nothing unsaved} : {nothing typed in it and a wire drawn on the sheet behind it}}]
    check "S2308-F$fn A PROPERTY FORM UP AT THE KEY, $what under way, the form of V1 with $held, Ctrl+w: the close that the form refuses is refused FIRST, in the form's own line of that refusal; the box of the run does not come and NOTHING IS STOPPED for a close that cannot happen (how the case ended; with the form up: the run under way; the box; the run under way after the key; the simulator alive; the status line; the sheets; the form up; asked about a save; a stop said, times)" \
      [list $r $::t_frec] [list left [list 1 0 1 [expr {$kind eq {S} ? 1 : {-}}] $line {bench.sch other.sch} 1 0 0]]
  }
  ## the order that stays: a form up that holds nothing, and no form with an unsaved sheet
  set ::t_kind S ; set ::t_how none
  t_two_tabs
  set r [t_with_form $F_STEPS]
  check "S2308-F5 A FORM UP THAT HOLDS NOTHING (nothing typed, nothing unsaved), the Simulate run under way, Ctrl+w: the form refuses nothing, so the box of the run comes as before; `Let it finish` (how the case ended; the run under way; the box; the run under way after it; the simulator alive; a line of a refused close in the status line; the sheets; the form up; asked; a stop said)" \
    [list $r [lrange $::t_frec 0 3] [string match {*nothing was closed*} [lindex $::t_frec 4]] [lrange $::t_frec 5 end]] \
    [list left {1 1 1 1} 0 {{bench.sch other.sch} 1 0 0}]
  t_two_tabs
  set pid [t_sim_start $cv]
  catch {xschem new_schematic switch $cv} ; update
  catch {xschem wire 2000 2000 2100 2000} ; update
  set marked0 [list [t_sheet] [xschem get modified]]
  set ::t_asked {}
  t_ctrlw $cv
  set box [t_box]
  set asked0 [llength $::t_asked]
  catch {$B.btns.finish invoke} ; update
  t_settle 200
  ## (the mark is read in the run's tab, whatever tab the pointer made current meanwhile)
  catch {xschem new_schematic switch $cv} ; update
  check "S2308-F6 NO FORM, AN UNSAVED SHEET, the Simulate run under way, Ctrl+w: the order is as it was: the box of the run first, and nothing is asked about the unsaved sheet before its answer; `Let it finish`: nothing was asked at all (before the key: the sheet, unsaved; the box; asked while it is up; asked after `Let it finish`; the sheets; the bench's tab: the sheet, unsaved; the simulator alive)" \
    [list $marked0 $box $asked0 [llength $::t_asked] [t_sheets] [list [t_sheet] [xschem get modified]] [t_sim_alive $pid]] \
    [list {bench.sch 1} $BOXKEY 0 0 {bench.sch other.sch} {bench.sch 1} 1]
  catch {xschem undo} ; catch {xschem set_modify 0}

  ## ── C: THE MAIN WINDOW'S CLOSE BUTTON ON A TAB IS AS IT WAS ──────────────────────
  t_two_tabs
  set pid [t_sim_start $cv]
  catch {xschem wire 2000 2000 2100 2000} ; update
  set ::t_asked {}
  catch {main_window_close} ; update
  t_settle 300
  check "S2308-C1 THE MAIN WINDOW'S CLOSE BUTTON with the run's tab in front and an unsaved edit on it: as before, no box about the run; the question about the unsaved sheet, Cancel: the tab stays, the run goes on (the box; asked, once; the sheets; the mark; the simulator alive)" \
    [list [winfo exists $B] [llength $::t_asked] [t_sheets] [xschem get modified] [t_sim_alive $pid]] \
    [list 0 1 {bench.sch other.sch} 1 1]
  catch {xschem undo} ; catch {xschem set_modify 0}
  set ::t_asked {}

  ## ── E: THE BOX FOLLOWS THE RUN ────────────────────────────────────────────────────
  ## the run of row C1 is still under way in the second tab
  set ::T_SAID {}
  t_ctrlw $cv
  set box [t_box]
  set rel [t_sim_release]
  set gone [t_until [list expr "!\[winfo exists $B\]"] 8000]
  t_settle 500
  check "S2308-E1 THE SIMULATE RUN ENDS BY ITSELF UNDER THE BOX OF Ctrl+w: the box goes by itself as `Let it finish` takes it away, nothing closes, the run ended with its last line, and the Command window is told once that the question is gone (the box; the run ended; the box gone; its last line written; the sheets; the sentence, times; asked; exits)" \
    [list $box $rel $gone [file exists $DONE] [t_sheets] [t_said_n $ENDKEY] $::t_asked $::t_exits] \
    [list $BOXKEY 1 1 1 {bench.sch other.sch} 1 {} 0]

  ## ── B5: A RUN OF ASE-L AND A RUN OF THE BUTTON ON ONE TAB ─────────────────────────
  ## the bench's tab holds the session's bench: its run key starts the session's run (held),
  ## and its Simulate button starts the stand-in
  t_two_tabs
  set pid [t_sim_start $cv]
  t_hold
  catch {xschem new_schematic switch $cv}
  t_callkey $cv ; update
  set aselive [t_until {t_running} 60000]
  catch {xschem new_schematic switch $cv} ; update
  set both [t_ans tab_runs_under_way]
  t_ctrlw $cv
  set up [t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 5000]
  set txt {} ; catch {set txt [string map [list \n { }] [$B.msg cget -text]]}
  puts "note: S2308-B5 the box, as said: $txt"
  catch {$B.btns.close invoke}
  set ended [t_until {expr {![t_running] && ![llength [simulate_runs_under_way]] && [t_sheets] ne {bench.sch other.sch}}} 20000]
  update
  check "S2308-B5 A RUN OF THE BENCH'S ASE-L SESSION AND A RUN OF THE SIMULATE BUTTON, both of this tab, Ctrl+w: ONE box counts and names both, each stopped its own way; `Stop it and close` stops both and the tab closes (the session's run under way; the tab's runs; the box; it counts two and names the sheet twice, once with the button; each its own way; ended; the session's run; the simulator alive; the sheets left; exits)" \
    [list $aselive [llength $both] $up \
      [regexp {^2 simulations are running: “bench” \(ASE-L window [0-9]+\), “bench” \(started with the Simulate button\)\.} $txt] \
      [regexp {a run of ASE-L as Simulation > Stop stops it \(its log closes as stopped\), a run started with the Simulate button as a second press of that button stops it\. They write no more results\. Then the schematic closes as it does at any other time\.$} $txt] \
      $ended [t_running] [t_sim_alive $pid] [t_sheets] $::t_exits] \
    [list 1 2 1 1 1 1 0 0 other.sch 0]
  catch {file delete $SLOWRUN}

  ## ── P: A WINDOW OF ITS OWN ────────────────────────────────────────────────────────
  ## the other sheet in the main window, the bench alone in a window of its own
  t_fresh
  xschem load $OTHER ; update
  xschem new_schematic create_window {} $SCH ; update
  t_settle 500
  set cv {}
  foreach e [xschem windows] {
    set w [lindex $e 0]
    if {[winfo exists $w] && [winfo toplevel $w] ne {.} && [file tail [lindex $e 4]] eq {bench.sch}} { set cv $w }
  }
  if {$cv eq {}} { error "fixture: no window of its own on the bench: [xschem windows]" }
  set wtop [winfo toplevel $cv]
  raise $wtop ; update
  event generate $cv <Motion> -warp 1 -x 60 -y 60 ; update ; t_settle 200
  set pid [t_sim_start $cv]
  set runs [t_sim_runs]
  t_ctrlw $cv
  set box [t_box]
  set tr {} ; catch {set tr [wm transient $B]}
  set over 0
  catch {
    set cx [expr {[winfo rootx $B] + [winfo width $B] / 2}] ; set cy [expr {[winfo rooty $B] + [winfo height $B] / 2}]
    set over [expr {$cx >= [winfo rootx $wtop] && $cx <= [winfo rootx $wtop] + [winfo width $wtop]
      && $cy >= [winfo rooty $wtop] && $cy <= [winfo rooty $wtop] + [winfo height $wtop] ? 1 : 0}]
  }
  catch {$B.btns.finish invoke} ; update
  t_settle 300
  check "S2308-P1 THE BENCH ALONE IN A WINDOW OF ITS OWN, the run of that window's Simulate button under way, Ctrl+w in that window: the box belongs to THAT window and stands over it, whole on the screen; `Let it finish`: the window stays, the run goes on (a window of its own; the run, of that window; the box; the window it belongs to; its middle is over that window; the sheets; the simulator alive)" \
    [list [expr {$wtop ne {.}}] $runs $box [expr {$tr eq $wtop}] $over [t_sheets] [t_sim_alive $pid]] \
    [list 1 [list [list $cv bench]] $BOXKEY 1 1 {bench.sch other.sch} 1]

  set rel [t_sim_release]
  t_fresh
  set litter {}
  catch {set litter [glob -nocomplain -directory [test_startup_dir] -tails *~.sch *~.sym]}
  check "S2308-Z1 the stand-in let go ends; no run is left; nothing was raised in the background; xschem was never ended; no autosave file is left in the folder xschem was started in" \
    [list $rel [llength [simulate_runs_under_way]] $::BG $::t_exits $litter] [list 1 0 {} 0 {}]
  array set ::sim $sim0
  rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save
  rename ::exit {} ; rename ::t_real_exit ::exit
  catch {ase::ui::close $gkey}
  set ::tabbed_interface $tabs0 ; catch {setup_tabbed_interface} ; update
}

} err]} {
  catch { if {[info commands ::t_real_exit] ne {}} { rename ::exit {} ; rename ::t_real_exit ::exit } }
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {t_rm $HOLDF}
catch {file delete $SLOWRUN}
t_done
