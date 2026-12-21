## test_ctrl_w_asks_while_bench_runs_2200.tcl -- issue 2200 (doc/claude/issues/2200-*.md; the
## card `ctrl-w-closes-a-benchs-tab-while-its-run-is-under-way-with-no-question`, answered
## `ask`).
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ctrl_w_asks_while_bench_runs_2200
##
## WHAT THE USER MET (issue 2121, Open 4). With nothing unsaved, Ctrl+w on a bench's sheet
## closed it at once, also while the bench's ASE-L run was under way; File > Quit Xschem
## asks in the same state. Now the key shows the box Quit shows while a simulation runs (`A
## simulation is running`, `Let it finish`, `Stop it and close`), where the run under way is
## the run of the bench this tab holds (tab_run_close_ask, src/xschem.tcl).
##
##   S2200-N*  no run under way, and no display: nothing is asked (both arms)
##   S2200-A*  the bench alone in the main window: the box, `Let it finish`, `Stop it and
##             close` (the sheet left is the untitled one, the log names the key)
##   S2200-B*  two tabs: the box on the bench's tab only; a tab on another sheet closes as
##             before; `Stop it and close` closes the tab the key was pressed in, whatever
##             tab is in front by then; an edit made while the box is up is asked about;
##             with two benches running the box names and stops this bench's run alone;
##             the bench in two tabs: no box while the other tab holds it; the bench's
##             sheet closed by another door while the box is up: nothing more closes
##   S2200-C*  the close button on a tab is as it was (no box about the run)
##   S2200-E*  the box follows the run: the run ends by itself under the box (at Ctrl+w and
##             at File > Quit Xschem): the box goes, nothing closes, one sentence; a second
##             run of the bench still under way keeps the box, and its words name the
##             runs that are left
##   S2200-R*  a campaign under way keeps the box
##   S2200-K*  the keyboard after the box takes itself down: back on the sheet when the box
##             held it; left where a hand put it
##   S2200-P*  a window of its own: the box belongs to it and stands over it
##   S2200-L*  the session log (--logdir): `Let it finish` leaves no live line of a close
##
## The simulator is a stand-in that lasts for as long as a file is there (the fixture of
## issue 2122); every wait is a poll with a bound.
## Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-S-fix.md.
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH ctrlw2200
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
proc t_tabs {} { return [llength [xschem windows]] }
## the sheets the editor's tabs and windows show, sorted
proc t_sheets {} {
  set out {}
  foreach e [xschem windows] { lappend out [file tail [lindex $e 4]] }
  return [lsort $out]
}

## a line typed in the Command window itself, Return pressed (a session started with --pipe
## is a script's: the mark of that start is off while the line is typed)
proc ciw_type_2200 {cmd} {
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

if {[catch {

## ── N: NOTHING UNDER WAY, AND NO DISPLAY (both arms) ────────────────────────────────
## N1 is a guard: with no run under way nothing may be asked. On the code before this
## issue it is red only because the procs it calls were not there.
check "S2200-N1 no run under way: no run is this tab's, and the key's door is not held" \
  [list [t_ans tab_runs_under_way] [t_ans tab_run_close_ask]] {{} 1}
if {!$HAVEX} {
  set rc [catch {close_schematic_window} r]
  check "S2200-N2 WITHOUT A DISPLAY the door of the key closes the sheet as it always did: no error, nothing asked, the sheet left is the untitled one" \
    [list $rc [string match untitled*.sch [t_sheet]]] {0 1}
  xschem load $SCH
  puts "skip: S2200-A1 S2200-A2 S2200-A3 S2200-B1 S2200-B2 S2200-B3 S2200-B4 S2200-B5 S2200-B6 S2200-B7 S2200-C1 S2200-E1 S2200-E2 S2200-E3 S2200-E4 S2200-R1 S2200-K1 S2200-K2 S2200-P1 S2200-L1 S2200-L2 S2200-Z1 the box at Ctrl+w during a run of a session window (no DISPLAY: there is no key, no session window and no box)"
} else {
  puts "skip: S2200-N2 the door of the key with no display (this arm has one; rows A and B ask)"

  set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
  set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; update
  t_windows ; catch {xschem new_schematic switch $cv}
  rename ::exit ::t_real_exit
  proc ::exit {args} { incr ::t_exits }
  set ::t_exits 0
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {args} { lappend ::t_asked [string range [lindex $args 0] 0 40] ; return {} }
  set ::t_asked {}
  set B .aserunquit
  ## the box as a user finds it: title, buttons, whole on the screen, what it says
  proc t_box {} {
    global B
    if {![t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 8000]} { return NO-BOX }
    update
    set inview [expr {[winfo viewable $B] && [winfo rootx $B] >= 0 && [winfo rooty $B] >= 0
      && [winfo rootx $B] + [winfo width $B] <= [winfo screenwidth .]
      && [winfo rooty $B] + [winfo height $B] <= [winfo screenheight .] ? 1 : 0}]
    set txt [string map [list \n { }] [$B.msg cget -text]]
    set door other
    if {[regexp {Quit again when it has ended; xschem does not end by itself\.} $txt]} { set door quit }
    if {[regexp {Close again when it has ended; nothing closes by itself\.} $txt]
        && [regexp {Then the window closes as it does at any other time\.} $txt]} { set door close }
    if {[regexp {Close again when it has ended; nothing closes by itself\.} $txt]
        && [regexp {Then the schematic closes as it does at any other time\.$} $txt]} { set door key }
    return [list [wm title $B] [$B.btns.finish cget -text] [$B.btns.close cget -text] $inview \
      [regexp {^A simulation is running: “bench” \(ASE-L window [0-9]+\)\.} $txt] $door]
  }
  set BOXKEY [list {A simulation is running} {Let it finish} {Stop it and close} 1 1 key]
  ## Ctrl+w as the editor gets it: a KeyPress of `w` with Ctrl down, in window `w`
  proc t_ctrlw {w} { xschem callback $w 2 400 300 119 0 0 4 ; update }
  ## a run of the bench started with the run key and held
  proc t_start {} {
    global cv
    t_hold
    catch {xschem new_schematic switch $cv}
    t_callkey $cv ; update
    return [t_until {t_running} 60000]
  }
  ## the Simulation Log window's last line that is not empty
  proc t_last {} {
    global gkey
    set t [ase::ui::log_widget $gkey]
    if {$t eq {}} { return NO-LOG-WINDOW }
    set last {}
    foreach l [split [$t get 1.0 end] "\n"] { if {[string trim $l] ne {}} { set last $l } }
    return $last
  }
  set STOPLINE {=== stopped: this run was ended with Stop it and close, at Ctrl+W ===}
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
  ## the session saved, so that only the run is asked about
  catch {ase::ui::save_state $gkey}

  ## ── A: THE BENCH ALONE IN THE MAIN WINDOW ─────────────────────────────────────────
  set a0 [list [t_tabs] [t_sheet] [xschem get modified]]
  set live [t_start]
  set n0 0 ; if {$LOG ne {}} { set n0 [llength [loglines]] }
  t_ctrlw $cv
  set box [t_box]
  puts "note: S2200-A1 the box, as said: [string map [list \n { }] [t_ans $B.msg cget -text]]"
  t_ctrlw $cv
  set twice [list [llength [lsearch -all -inline -glob [winfo children .] .aserunquit*]] [t_box]]
  check "S2200-A1 THE BENCH ALONE IN THE MAIN WINDOW, nothing unsaved, its run under way, Ctrl+w on the sheet: nothing is closed; the box `A simulation is running` comes up whole on the screen, names the cell and its session window and says, in the words of this door, that the schematic closes; a second Ctrl+w leaves the one box (the bench before: one tab, the bench, unmarked; the run under way; the box; the second press; the sheet; nothing asked about a save; the run goes on)" \
    [list $a0 $live $box $twice [t_sheet] $::t_asked [t_running]] \
    [list {1 bench.sch 0} 1 $BOXKEY [list 1 $BOXKEY] bench.sch {} 1]
  catch {$B.btns.finish invoke} ; update
  t_settle 300
  check "S2200-A2 `Let it finish`: the box goes, the bench stays on the screen, the run goes on, nothing was asked or ended" \
    [list [winfo exists $B] [t_sheet] [t_tabs] [t_running] $::t_asked $::t_exits] [list 0 bench.sch 1 1 {} 0]
  if {$LOG eq {}} {
    puts "skip: S2200-L1 S2200-L2 the session log is not open on this run (they run with --logdir)"
  } else {
    set new [lrange [loglines] $n0 end]
    puts "note: S2200-L1 the session log's lines of the two presses and `Let it finish`: $new"
    check "S2200-L1 THE SESSION LOG after Ctrl+w answered `Let it finish`: no live line of a close stands (a replay closes nothing the session kept)" \
      [closes $new] {}
    ## the door's name typed in the Command window, the box answered `Let it finish`
    set n0 [llength [loglines]]
    set how [ciw_type_2200 close_schematic_window]
    set tbox [t_box]
    catch {$B.btns.finish invoke} ; update
    t_settle 300
    set new [lrange [loglines] $n0 end]
    check "S2200-L2 `close_schematic_window` TYPED IN THE COMMAND WINDOW during the run, `Let it finish`: the box comes up, nothing is closed, and the typed line is a comment in the session log, not a live line (typed; the box; the sheet; live lines of a close; the comment)" \
      [list [string match typed* $how] $tbox [t_sheet] [closes $new] [lsearch -all -inline -glob $new {# declined: close_schematic_window*}]] \
      [list 1 $BOXKEY bench.sch {} {{# declined: close_schematic_window}}]
  }
  set n0 0 ; if {$LOG ne {}} { set n0 [llength [loglines]] }
  t_ctrlw $cv
  set box [t_box]
  catch {$B.btns.close invoke}
  set ended [t_until {expr {![t_running] && [string match untitled*.sch [t_sheet]]}} 30000]
  update
  if {$LOG ne {}} { puts "note: S2200-A3 the session log's lines of Ctrl+w and `Stop it and close`: [lrange [loglines] $n0 end]" }
  check "S2200-A3 Ctrl+w again, `Stop it and close`: the run is stopped as Simulation > Stop stops it, the last line of its Simulation Log names the key, the session window reads Stopped; then the schematic closes as Ctrl+w closes it at any other time (the sheet left is the untitled one), with no other question, and xschem is not ended (the box; ended; the run; the log's last line; the status; the sheet; asked; exits)" \
    [list $box $ended [t_running] [t_last] [$gtop.status.stat cget -text] [string match untitled*.sch [t_sheet]] $::t_asked $::t_exits] \
    [list $BOXKEY 1 0 $STOPLINE {Status: Stopped} 1 {} 0]

  ## ── B: TWO TABS ──────────────────────────────────────────────────────────────────
  ## the bench in the main window's first tab again, another sheet in a second tab
  catch {xschem new_schematic switch .drw}
  xschem load -gui $SCH ; update
  set cv .drw
  xschem new_schematic create {} $OTHER ; update
  set wo [xschem get current_win_path]
  xschem new_schematic switch $cv ; update
  set b0 [list [expr {$wo ne $cv}] [t_sheets]]
  set live [t_start]
  xschem new_schematic switch $wo ; update
  set n0 0 ; if {$LOG ne {}} { set n0 [llength [loglines]] }
  t_ctrlw $wo
  t_settle 300
  if {$LOG ne {}} { puts "note: S2200-B1 the session log's lines of a Ctrl+w that closes a tab at once, as before: [lrange [loglines] $n0 end]" }
  check "S2200-B1 TWO TABS, the bench's run under way, Ctrl+w ON THE TAB OF ANOTHER SHEET: no box, that tab closes as before, the bench's tab and its run are as they were (two tabs: the bench and the other sheet; the run under way; the box; the sheets left; the run goes on; asked)" \
    [list $b0 $live [winfo exists $B] [t_sheets] [t_running] $::t_asked] \
    [list {1 {bench.sch other.sch}} 1 0 bench.sch 1 {}]
  ## the other tab again; Ctrl+w on the bench's tab; while the box is up the bench's sheet is
  ## closed by ANOTHER door (`xschem exit`, the command of File > Close schematic): the main
  ## window's first tab then shows the other sheet. `Stop it and close` closes nothing more.
  xschem new_schematic create {} $OTHER ; update
  set wo [xschem get current_win_path]
  xschem new_schematic switch $cv ; update
  t_ctrlw $cv
  set box [t_box]
  catch {xschem exit} ; update
  set mid [list [t_sheets] [xschem get current_win_path]]
  catch {$B.btns.close invoke}
  set ended [t_until {expr {![t_running]}} 30000]
  t_settle 500
  check "S2200-B6 Ctrl+w ON THE BENCH'S TAB, and while the box is up THE BENCH'S SHEET IS CLOSED BY ANOTHER DOOR (File > Close schematic): the window the key was pressed in then shows the other sheet; `Stop it and close` stops the run and closes NOTHING more: the other sheet stays (the box; after the other door: the sheets, the window; the run ended; the sheets left; asked; exits)" \
    [list $box $mid $ended [t_sheets] $::t_asked $::t_exits] \
    [list $BOXKEY [list other.sch $cv] 1 other.sch {} 0]
  ## the bench in the main window's first tab again, alone, and its run under way
  xschem load $SCH ; update
  set live [t_start]
  ## the other tab again; Ctrl+w on the bench's tab; the OTHER tab brought in front while
  ## the box is up; `Stop it and close`
  xschem new_schematic create {} $OTHER ; update
  set wo [xschem get current_win_path]
  xschem new_schematic switch $cv ; update
  t_ctrlw $cv
  set box [t_box]
  set held [list [t_sheets] [t_sheet]]
  xschem new_schematic switch $wo ; update
  set front [t_sheet]
  catch {$B.btns.close invoke}
  set ended [t_until {expr {![t_running] && [t_sheets] ne {bench.sch other.sch}}} 30000]
  update
  check "S2200-B2 Ctrl+w ON THE BENCH'S TAB: the box, and both tabs stay; then THE OTHER TAB IS BROUGHT IN FRONT while the box is up, and `Stop it and close`: the run is stopped and THE BENCH'S TAB is the one that closes, not the tab in front (the box; the tabs while it is up, the bench in front; the other sheet in front at the answer; ended; the sheets left; the log's last line; asked; exits)" \
    [list $box $held $front $ended [t_sheets] [t_last] $::t_asked $::t_exits] \
    [list $BOXKEY {{bench.sch other.sch} bench.sch} other.sch 1 other.sch $STOPLINE {} 0]
  ## the bench in a second tab now (the main window's first tab shows the other sheet)
  xschem new_schematic create {} $SCH ; update
  set cv [xschem get current_win_path]
  set b3 [list [expr {$cv ne {.drw}}] [t_sheets]]
  set live [t_start]
  catch {xschem set readonly 0}
  t_ctrlw $cv
  set box [t_box]
  catch {xschem wire 2000 2000 2100 2000} ; update
  set ::t_asked {}
  catch {$B.btns.close invoke}
  set asked [t_until {expr {[llength $::t_asked] >= 1}} 30000]
  update
  check "S2200-B3 THE BENCH IN A SECOND TAB, Ctrl+w during its run, and while the box is up the sheet is EDITED; `Stop it and close`: the run is stopped, and the close goes on with the question Ctrl+w always asks about an unsaved sheet; Cancel there: the tab stays with its edit (the bench in a second tab; the run; the box; asked, once; the run; the sheets; the sheet in front and its mark)" \
    [list $b3 $live $box $asked [llength $::t_asked] [t_running] [t_sheets] [t_sheet] [xschem get modified]] \
    [list {1 {bench.sch other.sch}} 1 $BOXKEY 1 1 0 {bench.sch other.sch} bench.sch 1]
  catch {xschem undo} ; catch {xschem set_modify 0}
  ## the tab went down... no block on this bench: a tab that holds the bench on a level above
  ## is told by the same list (`xschem windows`), not driven here
  set ::t_asked {}
  set live [t_start]
  set two [t_ans tab_runs_under_way]
  xschem new_schematic switch .drw ; update
  set none [t_ans tab_runs_under_way]
  xschem new_schematic switch $cv ; update
  check "S2200-B4 WHICH RUN IS A TAB'S: with the run under way, the bench's tab answers its session's run, the tab of the other sheet answers none (the run; one run, of the session; none)" \
    [list $live [llength $two] [lindex $two 0 0] $none] [list 1 1 $gkey {}]
  ## the bench under another spelling of its path, in a third tab
  set lnk [file join $scratch glnk]
  catch {file delete $lnk}
  if {[catch {file link -symbolic $lnk $glib}]} {
    puts "skip: S2200-B7 a linked folder could not be made in the scratch folder"
  } else {
    foreach b {alert_ tk_messageBox} {
      if {[info commands $b] ne {}} { rename $b ${b}_2200 ; proc $b {args} { return ok } }
    }
    xschem new_schematic create {} [file join $lnk bench schematic bench.sch] ; update
    set wl [xschem get current_win_path]
    set via [t_ans tab_runs_under_way]
    puts "note: S2200-B7 the third tab's sheet is spelled [expr {[xschem get schname] eq $SCH ? {as the session's} : {through the link}}]"
    xschem new_schematic switch $cv ; update
    set here [t_ans tab_runs_under_way]
    xschem new_schematic switch $wl ; update
    set three [t_sheets]
    t_ctrlw $wl
    t_settle 300
    set after [list [winfo exists $B] [t_sheets] [t_running]]
    xschem new_schematic switch $cv ; update
    check "S2200-B7 THE BENCH IN TWO TABS (the second opened it under another spelling of its path, through a linked folder), its run under way: while the other tab holds the bench, neither tab's close would take it out of the editor, and Ctrl+w on the second closes it as before, with no box; the tab that is then the only one with the bench answers the run again (a third tab; its answer; the first tab's answer meanwhile; three sheets; after Ctrl+w: no box, the sheets left, the run goes on; the first tab's answer now)" \
      [list [expr {$wl ne $cv && $wl ne {.drw}}] $via $here $three $after [llength [t_ans tab_runs_under_way]]] \
      [list 1 {} {} {bench.sch bench.sch other.sch} [list 0 {bench.sch other.sch} 1] 1]
    foreach b {alert_ tk_messageBox} {
      if {[info commands ${b}_2200] ne {}} { rename $b {} ; rename ${b}_2200 $b }
    }
  }

  ## ── C: THE CLOSE BUTTON ON A TAB IS AS IT WAS ─────────────────────────────────────
  catch {xschem wire 2000 2000 2100 2000} ; update
  set ::t_asked {}
  catch {main_window_close} ; update
  t_settle 300
  check "S2200-C1 THE MAIN WINDOW'S CLOSE BUTTON with the bench's tab in front, an unsaved edit on it and its run under way: as before, no box about the run; the question about the unsaved sheet, Cancel: the tab stays, the run goes on (the box; asked, once; the sheets; the mark; the run)" \
    [list [winfo exists $B] [llength $::t_asked] [t_sheets] [xschem get modified] [t_running]] \
    [list 0 1 {bench.sch other.sch} 1 1]
  catch {xschem undo} ; catch {xschem set_modify 0}

  ## ── B5: TWO BENCHES RUN, EACH IN ITS TAB ──────────────────────────────────────────
  ## a second bench of the same library with a session and a held run of its own
  set SCH2 [file join $glib bench2 schematic bench2.sch]
  file mkdir [file dirname $SCH2]
  t_wr $SCH2 [t_rd $SCH]
  library_new_view glib bench2 ngspice_state1 ngspice_state1
  set k2 [ase::session_key glib bench2 ngspice_state1]
  ase::session_open $k2 [file normalize [xschem cellview_path glib/bench2 ngspice_state1]]
  file mkdir [file join $scratch run_bench2]
  set st [ase::session_state $k2]
  dict set st rundir [file join $scratch run_bench2]
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name g2122}
  foreach f {sweep variables outputs measurements} { dict set st $f {} }
  dict set st save_op_params 0
  ase::session_update $k2 $st
  xschem new_schematic create {} $SCH2 ; update
  set w2 [xschem get current_win_path]
  ase::open_state glib bench2 ngspice_state1 ; update
  catch {ase::ui::save_state $k2}
  catch {xschem new_schematic switch $w2}
  t_callkey $w2 ; update
  set live2 [t_until {expr {[ase::ui::run_busy $::k2] ne {}}} 60000]
  set both [llength [ase::ui::runs_under_way]]
  xschem new_schematic switch $cv ; update
  t_ctrlw $cv
  set box [t_box]
  catch {$B.btns.close invoke}
  set ended [t_until {expr {![t_running] && [lsearch -exact [t_sheets] bench.sch] < 0}} 30000]
  update
  check "S2200-B5 TWO BENCHES RUN, each in its tab; Ctrl+w on the first bench's tab: the box names THAT bench's run alone, and `Stop it and close` stops it alone: the other bench's run goes on, its tab stays (the second run under way; two runs; the box names one simulation, the first bench's; ended; the second bench's run goes on; the sheets left; the first bench's log names the key)" \
    [list $live2 $both $box $ended [expr {[ase::ui::run_busy $k2] ne {}}] [t_sheets] [t_last]] \
    [list 1 2 $BOXKEY 1 1 {bench2.sch other.sch} $STOPLINE]

  ## ── E: THE BOX FOLLOWS THE RUN ────────────────────────────────────────────────────
  ## The run ends by itself while the box is up: the box goes as `Let it finish` takes it
  ## away, nothing is stopped, nothing closes, and one sentence says so in the door's words.
  set ENDKEY {No simulation is running any more, so the question of Ctrl+W is gone; the question itself stopped nothing and closed nothing (to close the schematic, click its sheet and press Ctrl+W).}
  set ENDQUIT {No simulation is running any more, so the question of File > Quit Xschem is gone; the question itself stopped nothing and closed nothing (File > Quit Xschem again quits).}
  set ANYEND {No simulation is running any more, so the question of *}
  proc t_open {} { return [expr {[lsearch -exact [t_sheets] bench.sch] >= 0}] }
  proc t_gone {} { global B ; return [t_until [list expr "!\[winfo exists $B\]"] 6000] }
  xschem new_schematic create {} $SCH ; update
  set cv [xschem get current_win_path]
  t_said_on
  set ::t_asked {}
  set live [t_start]
  t_ctrlw $cv
  set box [t_box]
  t_settle 800
  set still [list [winfo exists $B] [t_running] [t_said_n $ANYEND]]
  set rel [t_release]
  set gone [t_gone]
  t_settle 900
  check "S2200-E1 THE RUN ENDS BY ITSELF UNDER THE BOX OF Ctrl+w: while the run is under way the box stays (two looks of its timer later: the box up, the run under way, nothing said); when the run has ended the box goes by itself, as `Let it finish` takes it away; the bench stays open, nothing was asked, xschem runs, and the Command window is told once, in the key's words, that no simulation is running and that the question closed nothing (the run; the box; two looks later; the run ended; the box gone; the bench open; asked; exits; the sentence, times; any sentence of the kind, times)" \
    [list $live $box $still $rel $gone [t_open] $::t_asked $::t_exits [t_said_n $ENDKEY] [t_said_n $ANYEND]] \
    [list 1 $BOXKEY {1 1 0} 1 1 1 {} 0 1 1]
  set ::T_SAID {}
  set live [t_start]
  catch {quit_xschem} ; update
  set box [t_box]
  set rel [t_release]
  set gone [t_gone]
  t_settle 900
  check "S2200-E2 THE SAME AT File > Quit Xschem: the run ends by itself under Quit's box: the box goes, xschem is not ended, the bench is open, nothing was asked about a save, and the sentence is said once in Quit's words (the run; Quit's box; the run ended; the box gone; the bench open; asked; exits; the sentence, times; any sentence of the kind, times)" \
    [list $live [lindex $box 0] [lindex $box 5] $rel $gone [t_open] $::t_asked $::t_exits [t_said_n $ENDQUIT] [t_said_n $ANYEND]] \
    [list 1 {A simulation is running} quit 1 1 1 {} 0 1 1]
  ## two runs of ONE bench: a second state of it with a run directory of its own
  set k3 [t_session ngspice_state2]
  ase::open_state glib bench ngspice_state2 ; update
  catch {ase::ui::save_state $k3}
  t_hold
  xschem new_schematic switch $cv ; update
  set e1 [catch {ase::ui::do_run_existing $gkey} m1] ; update
  set ::T_SAID {}
  set e3 [catch {ase::ui::do_run $k3} m3] ; update
  set live3 [t_until {expr {[t_running] && [ase::ui::run_busy $::k3] ne {}}} 20000]
  if {!$live3} {
    puts "skip: S2200-E3 two runs of ONE bench at Ctrl+w: the second state of the fixture's bench did not start a run beside the first (the first runs: [t_running]; the second was told: [string range [lindex $::T_SAID end] 0 200]); row S2200-E4 holds the same at File > Quit Xschem with two benches"
    set rel [t_release]
  } else {
    xschem new_schematic switch $cv ; update
    set ::T_SAID {}
    t_ctrlw $cv
    set up [t_until [list winfo exists $B] 8000]
    set two [list [llength [t_ans ase::ui::runquit_runs]] [regexp {^2 simulations are running: } [t_ans $B.msg cget -text]]]
    catch {ase::ui::do_stop $k3}
    set one [t_until {expr {[ase::ui::run_busy $::k3] eq {}}} 30000]
    t_settle 1200
    set kept [list [winfo exists $B] [t_running] [t_said_n $ANYEND] [regexp {^A simulation is running: “bench” \(ASE-L window [0-9]+\)\.} [t_ans $B.msg cget -text]]]
    set rel [t_release]
    set gone [t_gone]
    t_settle 900
    check "S2200-E3 TWO RUNS OF ONE BENCH (two states, two run directories), Ctrl+w: the box is about both; ONE of them ends (stopped in its own window) and THE BOX STAYS while the other is under way, with nothing said, AND ITS WORDS NOW NAME THE ONE RUN THAT IS LEFT; when the other has ended too the box goes and the sentence is said once (both under way; the box; two runs, the box says two; the second ended; then: the box up, the first under way, nothing said, the box says one; the first ended; the box gone; the bench open; the sentence, times; exits)" \
      [list $live3 $up $two $one $kept $rel $gone [t_open] [t_said_n $ENDKEY] $::t_exits] \
      [list 1 1 {2 1} 1 {1 1 0 1} 1 1 1 1 0]
  }
  catch {ase::ui::close $k3}
  ## two runs at File > Quit Xschem, of two benches: one ends, the box stays for the other
  xschem new_schematic switch $w2 ; update
  t_hold
  t_callkey $w2 ; update
  set live2 [t_until {expr {[ase::ui::run_busy $::k2] ne {}}} 60000]
  xschem new_schematic switch $cv ; update
  catch {ase::ui::do_run_existing $gkey} ; update
  set live [t_until {t_running} 60000]
  set ::T_SAID {} ; set ::t_asked {}
  catch {quit_xschem} ; update
  set up [t_until [list winfo exists $B] 8000]
  set two [llength [t_ans ase::ui::runquit_runs]]
  catch {ase::ui::do_stop $k2}
  set one [t_until {expr {[ase::ui::run_busy $::k2] eq {}}} 30000]
  t_settle 1200
  set kept [list [winfo exists $B] [t_running] [t_said_n $ANYEND]]
  set rel [t_release]
  set gone [t_gone]
  t_settle 900
  check "S2200-E4 TWO RUNS UNDER THE BOX (File > Quit Xschem, two benches): ONE of them ends (stopped in its own window) and THE BOX STAYS while the other is under way, with nothing said; when the other has ended too the box goes, xschem is not ended, and the sentence is said once in Quit's words (both under way; the box; two runs; the second ended; then: the box up, the first under way, nothing said; the first ended; the box gone; the bench open; the sentence, times; asked; exits)" \
    [list [list $live2 $live] $up $two $one $kept $rel $gone [t_open] [t_said_n $ENDQUIT] $::t_asked $::t_exits] \
    [list {1 1} 1 2 1 {1 1 0} 1 1 1 1 {} 0]

  ## ── R: A CAMPAIGN UNDER WAY KEEPS THE BOX ─────────────────────────────────────────
  ## While a campaign is under way no run is listed (its own box asks): the box of this run
  ## must not read that as "no simulation is running". The campaign is a stand-in for
  ## ase::campaign_under_way; the bench's run is held all the while.
  xschem new_schematic switch $cv ; update
  set ::T_SAID {} ; set ::t_asked {}
  set live [t_start]
  t_ctrlw $cv
  set box [t_box]
  rename ::ase::campaign_under_way ::ase::t_cuw_real
  proc ::ase::campaign_under_way {} { return [dict create what campaign n 1 at 0 session other sim 1] }
  set listed [llength [t_ans ase::ui::runquit_runs]]
  t_settle 900
  set camp [list $listed [winfo exists $B] [t_running] [t_said_n $ANYEND]]
  rename ::ase::campaign_under_way {} ; rename ::ase::t_cuw_real ::ase::campaign_under_way
  t_settle 700
  check "S2200-R1 THE BOX UP AT Ctrl+w, and A CAMPAIGN COMES UNDER WAY (a stand-in): no run is listed then, for another reason, and THE BOX STAYS with nothing said while the bench's run is under way; the campaign over: the box is still up (the run; the box; during the campaign: runs listed, the box up, the run under way, said; after it: the box up, said)" \
    [list $live $box $camp [list [winfo exists $B] [t_said_n $ANYEND]]] \
    [list 1 $BOXKEY {0 1 1 0} {1 0}]

  ## ── K: THE KEYBOARD AFTER THE BOX TAKES ITSELF DOWN ───────────────────────────────
  ## a key to the widget that holds the keyboard, with the pointer's place
  proc t_fk {k {state 0}} {
    set w [focus] ; if {$w eq {}} { return NO-KEYBOARD }
    set x [expr {[winfo pointerx .] - [winfo rootx $w]}] ; set y [expr {[winfo pointery .] - [winfo rooty $w]}]
    event generate $w <KeyPress> -keysym $k -state $state -x $x -y $y ; update
    if {[winfo exists $w]} { event generate $w <KeyRelease> -keysym $k -state $state -x $x -y $y } ; update
    return $w
  }
  ## K2, the twin: the box of row R1 is still up; a hand gives the keyboard to ANOTHER window
  ## (a click into its entry) while the box is up: the box goes and the keyboard stays there
  toplevel .t2200w ; entry .t2200w.e ; pack .t2200w.e -padx 30 -pady 30
  wm geometry .t2200w +[expr {[winfo rootx $main] + 520}]+[expr {[winfo rooty $main] + 320}] ; update
  t_until {winfo ismapped .t2200w} 5000
  raise .t2200w ; focus -force .t2200w.e ; update ; t_settle 300
  set kb0 [test_keyboard_where .t2200w.e]
  set rel [t_release]
  set gone [t_gone]
  t_settle 600
  check "S2200-K2 THE KEYBOARD GIVEN TO ANOTHER WINDOW BY A HAND while the box is up (a click into its entry): the run ends, the box goes by itself, and THE KEYBOARD STAYS IN THAT WINDOW: the timer takes it from no window a hand gave it to (the keyboard before the run's end; the run ended; the box gone; the keyboard after; the bench open; the sentence, times)" \
    [list $kb0 $rel $gone [focus] [t_open] [t_said_n $ENDKEY]] \
    [list .t2200w.e 1 1 .t2200w.e 1 1]
  ## K1: the keyboard on the sheet, Ctrl+w, the box takes it. Then, as a run's end does with
  ## the Waveforms window, another window comes over the box and is the window manager's
  ## active one for a moment, and the keyboard is back in the box (the order that decides:
  ## a box that is destroyed then leaves the keyboard to that other window). The run ends.
  if {!$HAVEWM} {
    puts "skip: S2200-K1 the keyboard after the box takes itself down, with another window over it (no window manager is live: the keyboard of a destroyed window goes nowhere)"
    destroy .t2200w
  } else {
    ## the widget the bench's sheet is drawn in (a tab's is the main window's)
    set sheet [expr {[winfo exists $cv] ? $cv : {.drw}}]
    ## the windows of the Waveforms viewer stand at the screen's far corner, as a designer
    ## places them beside the schematic (the window manager puts them over it)
    foreach e [xschem windows] {
      set tp [lindex $e 1]
      if {$tp ne {} && $tp ne {.} && [winfo exists $tp]} {
        catch {wm geometry $tp 480x320+[expr {[winfo screenwidth .] - 500}]+[expr {[winfo screenheight .] - 380}]}
      }
    }
    update
    raise $main ; focus -force $sheet ; update ; t_settle 300
    set ::T_SAID {} ; set ::t_asked {}
    set live [t_start]
    focus -force $sheet ; update ; t_settle 200
    t_ctrlw $cv
    set box [t_box]
    raise .t2200w ; focus -force .t2200w.e ; update ; t_settle 300
    focus -force $B.btns.finish ; update ; t_settle 300
    set kb0 [test_keyboard_where $B.btns.finish]
    set rel [t_release]
    set gone [t_gone]
    t_settle 800
    set kb1 [test_keyboard_first $sheet]
    ## a place of the sheet that is in view beside the other windows
    set P {}
    for {set y 30} {$y < [winfo height $sheet] - 20 && $P eq {}} {incr y 50} {
      for {set x 30} {$x < [winfo width $sheet] - 20} {incr x 50} {
        if {[winfo containing [expr {[winfo rootx $sheet] + $x}] [expr {[winfo rooty $sheet] + $y}]] eq $sheet} { set P [list $x $y] ; break }
      }
    }
    if {$P eq {}} {
      set st {} ; foreach w [wm stackorder .] { lappend st "$w [wm geometry $w]" }
      puts "skip: S2200-K1 the keyboard after the box takes itself down (no place of the sheet is in view beside the other windows on this screen; the keyboard was on $kb1; windows, lowest first: $st)"
    } else {
      event generate $sheet <Motion> -warp 1 -x [lindex $P 0] -y [lindex $P 1] ; update ; t_settle 150
      t_fk w ; set u1 [xschem get ui_state] ; set c1 [xschem get current_win_path]
      t_fk Escape ; set u2 [xschem get ui_state]
      t_fk w 4 ; t_settle 500
      puts "note: S2200-K1 the keyboard after the box went: $kb1 (the sheet is drawn in $sheet); `w` there: ui_state $u1 in $c1; the pointer at $P of the sheet"
      check "S2200-K1 THE BOX TAKES ITSELF DOWN WHILE IT HOLDS THE KEYBOARD, another window over it: THE KEYBOARD IS BACK ON THE SHEET it was on when Ctrl+w was pressed; `w` then starts a wire there, Escape ends it, and Ctrl+w, with the pointer on the sheet beside that window, closes the schematic as it does at any other time (the run; the box; the keyboard in the box before the run's end; the run ended; the box gone; the keyboard on the sheet; `w`: a command in hand, in the bench's window; after Escape; the bench open after Ctrl+w; asked; exits; the sentence, times)" \
        [list $live $box $kb0 $rel $gone [expr {$kb1 eq $sheet}] [expr {$u1 != 0}] [expr {$c1 eq $cv}] $u2 [t_open] $::t_asked $::t_exits [t_said_n $ENDKEY]] \
        [list 1 $BOXKEY $B.btns.finish 1 1 1 1 1 0 0 {} 0 1]
    }
    destroy .t2200w
    if {![t_open]} { xschem new_schematic create {} $SCH ; update ; set cv [xschem get current_win_path] }
  }

  ## ── P: A WINDOW OF ITS OWN ────────────────────────────────────────────────────────
  ## the bench's tab closed, the bench alone in a window of its own, its run under way
  xschem new_schematic switch $cv ; update
  xschem set_modify 0
  catch {xschem new_schematic destroy $cv {}} ; update
  set left [t_open]
  xschem new_schematic create_window {} $SCH ; update
  t_settle 500
  ## the new window by what it is (a sheet widget of its own, outside the main window, on the
  ## bench): the editor's current window follows the pointer, which may lie elsewhere
  set cv {}
  foreach e [xschem windows] {
    set w [lindex $e 0]
    if {[winfo exists $w] && [winfo toplevel $w] ne {.} && [file tail [lindex $e 4]] eq {bench.sch}} { set cv $w }
  }
  if {$cv eq {}} { error "fixture: no window of its own on the bench: [xschem windows]" }
  set wtop [winfo toplevel $cv]
  ## the pointer in that window, as a hand has it there when it presses the key
  raise $wtop ; update
  event generate $cv <Motion> -warp 1 -x 60 -y 60 ; update ; t_settle 200
  set live [t_start]
  t_ctrlw $cv
  set box [t_box]
  set tr {} ; catch {set tr [wm transient $B]}
  set cx [expr {[winfo rootx $B] + [winfo width $B] / 2}] ; set cy [expr {[winfo rooty $B] + [winfo height $B] / 2}]
  set over [expr {$cx >= [winfo rootx $wtop] && $cx <= [winfo rootx $wtop] + [winfo width $wtop]
    && $cy >= [winfo rooty $wtop] && $cy <= [winfo rooty $wtop] + [winfo height $wtop] ? 1 : 0}]
  puts "note: S2200-P1 the window of its own $wtop at [winfo geometry $wtop], the box at [winfo geometry $B], the main window at [winfo geometry .]"
  catch {$B.btns.finish invoke} ; update
  t_settle 300
  check "S2200-P1 THE BENCH ALONE IN A WINDOW OF ITS OWN, its run under way, Ctrl+w in that window: the box belongs to THAT window (not to the main window) and stands over it, whole on the screen; `Let it finish`: the window stays, the run goes on (the bench's tab closed first; a window of its own; the run; the box; the window it belongs to; its middle is over that window; the bench open; the run)" \
    [list $left [expr {$wtop ne {.}}] $live $box [expr {$tr eq $wtop}] $over [t_open] [t_running]] \
    [list 0 1 1 $BOXKEY 1 1 1 1]
  catch {file delete $SLOWRUN}
  set rel2 [t_until {expr {[ase::ui::run_busy $::k2] eq {}}} 90000]
  set rel [t_release]
  check "S2200-Z1 the runs let go end; nothing was raised in the background; xschem was never ended" \
    [list $rel $rel2 $::BG $::t_exits] [list 1 1 {} 0]
  catch {ase::ui::close $k2}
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
catch {file delete $SLOWRUN}
t_done
