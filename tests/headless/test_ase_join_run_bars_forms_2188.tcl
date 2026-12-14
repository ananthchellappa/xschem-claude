## test_ase_join_run_bars_forms_2188.tcl -- THE JOIN OF THE TWELFTH ROUND AT THE ASE-L WINDOW
## (issues 2188, 2179 to 2182, 2183 to 2186, 2177, 2174, 2162): what the title bar, the
## status bar, the line over the status bar and the Measurements rows read when the work
## of those items meets in ONE session, driven by the window's own buttons behind a
## stand-in simulator.
##
## Run:  tests/headless/run_suites.sh [--logdir] test_ase_join_run_bars_forms_2188
##
## Receipt  doc/claude/left_1915_batch/receipts/R12-JOIN-JA.md
## Fixture  campaign_point_fixture_2016.tcl, meas_file_fixture_2179.tcl; the bench gains a
##          block one level down (the trip of issue 2177)
##
## Bands (a display; without one the suite skips itself)
##   JA-T  AFTER A RUN, WHAT THE BARS AND THE MEASUREMENTS ROWS NAME (issue 2188 with 2181
##         and 2177). A saved result is selected; its folder stands or is moved away; then
##         Simulation > `Netlist and Run`, `Run Campaign` and `Re-run Point`, each from the
##         bench and from a sheet one level down. A plain run and a campaign take the view
##         back to the last run; a point run again leaves the selection. The control rows
##         run the same doors over a scratch copy of ase::result_view_reset without the
##         question of issue 2188 and must read the other way. Rows `AS IT STANDS` pin
##         what is measured where a card is open and nothing is built (the receipt).
##   JA-S  THE SENTENCES OVER THE STATUS BAR, ONE AFTER ANOTHER (issues 2182, 2185, 2188,
##         2174): the table that cannot be written, the form that is out of date, the
##         selected result out of reach, the way down pressed while a point runs.
##   JA-C  Choose Analyses AND Load State WITH Campaign Results UP (issues 2185, 2181).
##   JA-P  A NET PICKED ON THE SHEET FOR AN OUTPUTS ROW, the crosshair on and off (issue
##         2162), and the forms that show the row.
##
## REGISTERED IN `dcases` (it needs a display).
source [file join [file dirname [info script]] scratch.tcl]
set suite_name join2188
if {![info exists ::has_x] || !$::has_x || [info commands winfo] eq {}} {
  puts "skip: JA-T JA-S JA-C JA-P need a display (the session window, its forms, the real buttons and a real click on the sheet)"
  puts "RESULT: SKIP (no X: the ASE-L session window and its forms)"
  flush stdout
  exit 0
}
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]
source [file join [file dirname [info script]] meas_file_fixture_2179.tcl]

## the bench gains a block, so a sheet one level down exists
set BSYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"
set BSCH "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\nN 100 -100 100 -30 {}\nN 100 30 100 100 {}\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\n"
file mkdir [file join $scratch glib jblk schematic] [file join $scratch glib jblk symbol]
t_wr [file join $scratch glib jblk schematic jblk.sch] $BSCH
t_wr [file join $scratch glib jblk symbol jblk.sym] $BSYM
t_wr [file join $scratch glib bench schematic bench.sch] "${GSCH}C {glib/jblk} 800 -300 0 0 {name=x1}\nC {devices/lab_pin} 760 -300 0 0 {name=l5 lab=A}\nC {devices/lab_pin} 840 -300 2 0 {name=l6 lab=GND}\n"

## every sentence the Command window is told, by ASE-L and by the viewer
set ::said {}
rename ::ase::echo ::ase::echo_join2188
proc ::ase::echo {msg args} { lappend ::said $msg ; return [::ase::echo_join2188 $msg {*}$args] }
rename ::wviewer::echo ::wviewer::echo_join2188
proc ::wviewer::echo {msg args} { lappend ::said $msg ; return [::wviewer::echo_join2188 $msg {*}$args] }
proc t_saidn {pat} { set n 0 ; foreach l $::said { if {[string match $pat $l]} { incr n } } ; return $n }
proc t_saideq {text} { set n 0 ; foreach l $::said { if {$l eq $text} { incr n } } ; return $n }
set ::t_bg {}
proc ::bgerror {msg} { lappend ::t_bg $msg }
proc note {name got} { puts "note: $name = {$got}" ; flush stdout }

if {[catch {

set RUN [t_newdir jrun]
t_bench2 $RUN [t_axis {1 2}] [list [t_m pre max]]
t_wr $MEASTXT "ASE-MEAS\npre = 5.0e+00\n"
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
ase::ui::design_window $gkey ; update
set ::descend_readonly 0
set IP [file join $RUN campaign index.tsv]
set LIVE "ase: results: last run."
set STALE [t_ans ase::ui::chana_stale_why]

## does each bar name the saved result; the status word; the line over the status bar
proc t_names {} {
  global gtop
  update
  return [list [string match {*keepres*} [wm title $gtop]] [string match {*keepres*} [$gtop.status.state cget -text]]]
}
proc t_word {} { global gtop ; update ; return [$gtop.status.stat cget -text] }
proc t_line {} { global gkey ; update ; return [t_ans ase::ui::status_why_up $gkey] }
## the Value cells of the Measurements form
proc t_measrows {} {
  global gtop gkey
  if {![winfo exists $gtop.meas]} { catch {ase::ui::measurements_dialog $gkey} ; update }
  set o {}
  catch { foreach it [$gtop.meas.rows children {}] { lappend o [lindex [$gtop.meas.rows item $it -values] end] } }
  return $o
}
proc t_idle {} {
  t_until {expr {[ase::session_getattr $::gkey run_id {}] eq {} && ![ase::ui::campres_running $::gkey] && ![ase::ui::camp_rerunning $::gkey]}} 30000
  update ; after 150 ; update
}
proc t_where {} { return "[xschem get currsch]:[file tail [xschem get schname]]" }
proc t_idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i } }
  return -1
}
proc t_down {} {
  global gkey
  ase::ui::design_window $gkey ; update
  xschem unselect_all ; xschem select instance [t_idx x1] fast ; xschem descend -fallback ; xschem unselect_all ; update
}
proc t_up {} { while {[xschem get currsch] > 0} { xschem go_back } ; update }
## THE DOORS, each by the widget a hand presses (the run key from a sheet: the proc its
## menu entry and its key are bound to)
proc t_plain {{sheet 0}} {
  global gtop
  if {$sheet} {
    ase::ui::run_for_current [xschem get current_win_path] ; update ; after 50 ; update
  } else {
    set m $gtop.mb.sim ; $m invoke [$m index [ase::ui::lbl_netlist_and_run]]
  }
  update ; t_idle
}
proc t_camp {} {
  global gtop gkey
  if {![winfo exists $gtop.camp]} { ase::ui::campaign_dialog $gkey ; t_until [list winfo ismapped $gtop.camp] 8000 ; update }
  $gtop.camp.btns2.run invoke ; update ; t_idle
}
proc t_rerun {} {
  global gtop gkey
  if {![winfo exists $gtop.campres]} { ase::ui::campaign_results $gkey ; t_until [list winfo ismapped $gtop.campres] 8000 ; update }
  catch {ase::ui::campres_refresh $gkey} ; update
  $gtop.campres.tv selection set [lindex [$gtop.campres.tv children {}] 0] ; update
  $gtop.campres.btns.rerun invoke ; update ; t_idle
}
proc t_press {door sheet} {
  switch -- $door {
    plain { t_plain $sheet }
    camp  { t_camp }
    rerun { t_rerun }
  }
}
## the analyses of the bench; the form Choose Analyses opened, changed, its OK
proc t_ans_rows {} { return [ase::state_get [ase::session_state $::gkey] analyses] }
proc t_setans {rows} { global gkey ; ase::session_update $gkey [dict replace [ase::session_state $gkey] analyses $rows] }
proc t_chopen {} { global gkey gtop ; ase::ui::choose_analyses $gkey ; update ; return [winfo exists $gtop.chana] }
proc t_chchange {} { global gtop ; $gtop.chana.enable invoke ; update }
proc t_chok {} { global gtop ; $gtop.chana.btns.proceed invoke ; update ; return [winfo exists $gtop.chana] }
proc t_chcancel {} { global gtop ; catch {$gtop.chana.btns.cancel invoke} ; update }
## the schematic window's status line as it is recorded
proc t_sline {} { return [string trim [xschem get statusmsg]] }

## ISSUE 2188'S QUESTION IN AND OUT: a scratch copy of the one proc, in memory
set KBODY [info body ase::result_view_reset]
set NOKBODY [string map [list {$was ne {} || $painted ne {} || $force} {$was ne {} || $force}] $KBODY]
proc t_khunk {on} { proc ::ase::result_view_reset {key {force 0}} [expr {$on ? $::KBODY : $::NOKBODY}] }
check "JA-T0 fixture: the proc that takes the view back at a launch asks what the window last painted (the scratch copy without that question is another text)" \
  [expr {$NOKBODY ne $KBODY}] 1

## the saved result, once (its measurement reads 5), and a campaign, so a point can be run again
t_plain
t_ans ase::saved_save $gkey keepres {} {} 0
set sdir {}
foreach e [t_ans ase::saved_list $gkey] { catch { if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq {keepres}} { set sdir [dict get $e dir] } } }
set sraw [file join $sdir [file tail [ase::live_rawpath $gkey]]]
set away [file join $scratch away_keepres]
t_camp
check "JA-T0 fixture: a plain run, its results saved as `keepres`, a campaign of two points run to its end: Ready, no line, the table holds both points" \
  [list [file isfile $sraw] [t_word] [t_line] [llength [t_index $RUN]]] {1 {Status: Ready} {} 3}

## one scene: the last run reads 6, `keepres` (5) is selected, the folder is moved or not,
## the sheet is one level down or not, the door is pressed (a new run would read 7)
proc t_select {} {
  global gkey sraw
  t_ans ase::ui::rsel_arm $gkey $sraw op saved
  set c [t_ans ase::ui::rsel_commit $gkey] ; update
  return $c
}
proc t_scene {door folder k sheet} {
  global gtop gkey sdir sraw away MEASTXT LIVE
  t_khunk 1
  t_up
  if {[file exists $away]} { file rename $away $sdir }
  t_wr $MEASTXT "ASE-MEAS\npre = 6.0e+00\n"
  t_plain
  t_select
  set b0 [list [t_names] [t_measrows]]
  if {$folder eq {moved}} { file rename $sdir $away }
  if {$sheet} { t_down }
  set w0 [t_where]
  t_wr $MEASTXT "ASE-MEAS\npre = 7.0e+00\n"
  t_khunk $k
  set ::said {}
  t_press $door $sheet
  set got [list $b0 [t_names] [t_measrows] [file tail [ase::result_view $gkey]] [t_saideq $LIVE] \
                [expr {[lindex [ase::result_sel_get $gkey] 1] eq $sraw}] [t_word] [t_line] $w0 [t_where]]
  t_khunk 1
  t_up
  if {[file exists $away]} { file rename $away $sdir }
  return $got
}
## {the bars and the Measurements row before} {the bars after} {the row after} {the view}
## {times `results: last run` was said} {the pick is still the saved result} word line
## {sheet before} {sheet after}
set B0 {{1 1} 5.0e+00}
set HOME0 {0:bench.sch 0:bench.sch}
set HOME1 {1:jblk.sch 1:jblk.sch}
foreach {door name back new} {
  plain {Simulation > `Netlist and Run`} 1 7.0e+00
  camp  {`Run Campaign`}                1 6.0e+00
} {
  foreach folder {standing moved} {
    check "JA-T1 `keepres` selected (both bars name it, its Measurements row reads 5), its folder $folder, $name: the view goes back to the last run as at every launch: NEITHER bar names `keepres`, the Measurements row reads the last run's figure, `results: last run` is said ONCE, the status reads Ready with no line" \
      [t_scene $door $folder 1 0] [list $B0 {0 0} $new {} 1 0 {Status: Ready} {} {*}$HOME0]
    check "JA-T2 ...the same from a sheet ONE LEVEL DOWN (the trip to the bench and home, issue 2177): the bars and the row read the same, and the editor is home on that sheet" \
      [t_scene $door $folder 1 1] [list $B0 {0 0} $new {} 1 0 {Status: Ready} {} {*}$HOME1]
  }
}
## a point run again is not a launch that takes the view back: fenced as it stands
check "JA-T3 `keepres` selected, its folder standing, `Re-run Point`: the selection STAYS (a point run again writes the table, not the session's last run): both bars name `keepres`, the Measurements row reads its 5, nothing is said of the view" \
  [t_scene rerun standing 1 0] [list $B0 {1 1} 5.0e+00 keepres 0 1 {Status: Ready} {} {*}$HOME0]
check "JA-T3 ...the same from a sheet one level down: the same, home on that sheet" \
  [t_scene rerun standing 1 1] [list $B0 {1 1} 5.0e+00 keepres 0 1 {Status: Ready} {} {*}$HOME1]
## the folder moved away under a point run again, AS IT STANDS (older; not built: the
## receipt's open card, and the rule of what the title follows is the user's, issue 2139):
## the press repaints the status bar, which loses the name, and not the title bar or the
## Measurements rows. Whichever option of that card is built turns these two rows.
foreach sheet {0 1} {
  check "JA-T4 AS IT STANDS (an open card, not built): `keepres` selected, its folder MOVED AWAY, `Re-run Point` (sheet level $sheet): the pick stays the saved result and nothing is said of the view; the STATUS BAR stops naming `keepres` while the TITLE BAR goes on naming it and the Measurements row keeps the saved result's 5; Ready, no line, the editor home on its sheet" \
    [lrange [t_scene rerun moved 1 $sheet] 1 end] [list {1 0} 5.0e+00 {} 0 1 {Status: Ready} {} {*}[expr {$sheet ? $HOME1 : $HOME0}]]
}
## THE CONTROL: the same doors over the scratch copy without issue 2188's question
check "JA-T5 CONTROL, the scratch copy of the proc WITHOUT the question of issue 2188, the folder moved away, Simulation > `Netlist and Run`: the title bar goes on naming `keepres` over the new run (the status bar does not), and nothing is said: rows JA-T1 can see that question" \
  [lrange [t_scene plain moved 0 0] 1 4] [list {1 0} 7.0e+00 {} 0]
check "JA-T5 CONTROL, the same copy, the folder moved away, `Run Campaign`: the Measurements row goes on reading the saved result's 5 under bars that name no saved result, and nothing is said" \
  [lrange [t_scene camp moved 0 0] 1 4] [list {0 0} 5.0e+00 {} 0]
check "JA-T5 CONTROL: the folder standing, the two copies read alike (the question changes nothing there)" \
  [expr {[t_scene plain standing 0 0] eq [t_scene plain standing 1 0] && [t_scene camp standing 0 0] eq [t_scene camp standing 1 0]}] 1

## A RUN THAT FAILS, WHERE NO WAVEFORMS WINDOW HOLDS THE SAVED RESULT'S CURVES: the launch
## went well, so the view is taken back as at every launch. Issue 2188's Open 6 is built by
## issue 2277: after a failed run the bars name the saved result again WHILE ITS CURVES ARE
## WHAT THE WAVEFORMS WINDOW HOLDS (tests/headless/test_sel_file_away_2277.tcl, rows K2277-F).
## This scene has a Measurements row alone and draws nothing, so the row holds as it stood.
t_wr [file join $BIN failsim] "#!/bin/sh\nexit 3\n" 0755
catch {ase::sim_register join2188fail [file join $BIN failsim]}
proc t_sim {name} { global gkey ; set st [ase::session_state $gkey] ; dict set st sim_entry [list name $name] ; ase::session_update $gkey $st }
set f6 {}
foreach folder {standing moved} {
  t_khunk 1 ; t_up
  if {[file exists $away]} { file rename $away $sdir }
  t_sim meas2179
  t_plain
  t_select
  set b0 [t_names]
  if {$folder eq {moved}} { file rename $sdir $away }
  t_sim join2188fail
  set ::said {}
  t_plain
  lappend f6 [list $b0 [t_names] [t_word] [file tail [ase::result_view $gkey]] [t_saideq $LIVE]]
  if {[file exists $away]} { file rename $away $sdir }
}
t_sim meas2179
check "JA-T6 NO WAVEFORMS WINDOW (issue 2277 names the saved result again only while the viewer holds its curves): `keepres` selected, its folder standing and then moved away, Simulation > `Netlist and Run` of a simulator that FAILS: after it NEITHER bar names `keepres` in either state, the status reads Error, the view is the last run and `results: last run` was said once" \
  $f6 [list {{1 1} {0 0} {Status: Error} {} 1} {{1 1} {0 0} {Status: Error} {} 1}]

## ── S: THE SENTENCES OVER THE STATUS BAR ─────────────────────────────────────────
t_khunk 1
t_up
t_wr $MEASTXT "ASE-MEAS\npre = 6.0e+00\n"
t_plain
set PRIV [expr {![catch {set f [::open [t_wr [file join $scratch ro_probe] x 0444] w] ; ::close $f}]}]
if {$PRIV} {
  puts "skip: JA-S1 JA-S2 a read-only file can be written here (a privileged user): the table's file cannot be made unwritable"
} else {
  ## S1: the table turns read-only WHILE the point runs again (issue 2182's sentence), then
  ## the form out of date (issue 2185's), then that sentence's own fact
  set HSENT "ase: the campaign's table $IP cannot be written, so how its points ended is not filed in it: make that file writable, then run the point, or the campaign, again"
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point { global IP ; file attributes $IP -permissions 0444 ; return held }
  set ::said {}
  t_rerun
  catch {file delete $HOLDF}
  set s1a [list [t_line] [t_word] [t_saideq $HSENT]]
  t_chopen ; t_chchange
  t_setans {{type tran enabled 1 stop 5u step 10n}}
  set ::said {}
  set s1b [list [t_chok] [t_line] [t_word] [t_saideq $STALE] [t_ans_rows]]
  set s1c [list [t_chopen] [t_line] [t_word]]
  t_chcancel
  check "JA-S1 `Re-run Point`, and while its simulator runs the table's file is made read-only: ONE sentence over the status bar names the table and its cure (issue 2182), said once. Then Choose Analyses changed, the bench's analyses written by a script, its `OK`: the form closes, NOTHING of it is written, and its one sentence stands over the bar in the other's place, said once (issue 2185; the later one is not swallowed). Then the opening that sentence asks for: it goes down with its own fact, and the table's sentence, whose fact still stands, is up again" \
    [list $s1a $s1b $s1c] \
    [list [list $HSENT {Status: Error} 1] [list 0 $STALE {Status: Error} 1 {{type tran enabled 1 stop 5u step 10n}}] [list 1 $HSENT {Status: Error}]]
  file attributes $IP -permissions 0644
  t_wr $MEASTXT "ASE-MEAS\npre = 8.0e+00\n"
  t_rerun
  check "JA-S1 ...the cure of the table's sentence followed (the file writable, `Re-run Point`): the point runs, the line goes down with the run, the status reads Ready and the table holds the point's new figure" \
    [list [t_line] [t_word] [lindex [t_index $RUN] 1]] [list {} {Status: Ready} {shard-0001 1 0 shard-0001/bench_ase.raw 8.0e+00}]
  ## S2: the other order
  t_chopen ; t_chchange
  t_setans {{type tran enabled 1 stop 6u step 10n}}
  set ::said {}
  t_chok
  set s2a [list [t_line] [t_saideq $STALE]]
  file attributes $IP -permissions 0444
  set ::said {}
  t_rerun
  set hpre [t_line]
  set s2b [list [expr {$hpre ne $STALE && [string match "ase: the table's file $IP cannot be written*" $hpre]}] [t_saideq $hpre] [t_word]]
  set s2c [list [t_ans ase::ui::chana_stale_lift $gkey] [expr {[t_line] eq $hpre}]]
  t_chopen ; t_chcancel
  lappend s2c [expr {[t_line] eq $hpre}]
  file attributes $IP -permissions 0644
  t_rerun
  check "JA-S2 THE OTHER ORDER: the form's sentence first (said once), then `Re-run Point` over a table that is read-only: the table's refusal stands in its place, said once. The form's own take-down (asked, and the opening it names) does NOT take the table's sentence down. The file made writable, `Re-run Point`: the point runs, Ready, no line, and the form's sentence does not come back" \
    [list $s2a $s2b $s2c [t_line] [t_word]] [list [list $STALE 1] {1 1 {Status: Error}} {0 1 1} {} {Status: Ready}]
}
## S3: the selected result out of reach (issue 2188) while the form's sentence stands
t_select
t_chopen ; t_chchange
t_setans {{type tran enabled 1 stop 7u step 10n}}
t_chok
set s3a [list [t_names] [t_line] [t_word]]
file rename $sdir $away
set gone [t_ans ase::ui::reload_sel_gone $gkey]
set ::said {}
set r [t_ans ase::ui::sel_away_say $gkey $gone [ase::live_rawfile $gkey] tran]
set s3b [list $r [t_saidn "wviewer: the selected result 'keepres' is gone: keepres is no longer in [file dirname $sdir]; the last run was read instead:*"] \
              [llength $::said] [t_names] [t_line] [t_word]]
set ::said {}
t_plain
set s3c [list [t_saideq $LIVE] [t_names] [t_line] [t_word] [t_ans ase::ui::viewaway_is $gkey]]
file rename $away $sdir
check "JA-S3 `keepres` selected, the form's sentence over the bar (both bars name `keepres`, Error). Its folder moved away and a door that read the last run in its place says so (the one call those doors make): ONE line in the Command window, both bars stop naming `keepres`, and the form's sentence and its Error STAY (the title's rule and the bar's line are two things). Then a run that ends: `results: last run` once, Ready, the line down, the mark off" \
  [list $s3a $s3b $s3c] \
  [list [list {1 1} $STALE {Status: Error}] [list 1 1 1 {0 0} $STALE {Status: Error}] [list 1 {0 0} {} {Status: Ready} 0]]
## S4: a way down pressed while a point runs again (issue 2174's held line, on the sheet),
## the form's sentence said during that point, Session > Load State asked during it
set B_POINT {Not going down: a point of a campaign is being run again. Wait for it to end, then go down again.}
t_chopen ; t_chchange
ase::ui::design_window $gkey ; update
t_wr $HOLDF 1 ; catch {file delete $TALLY}
t_when_point {
  global gkey STALE
  update
  xschem unselect_all ; xschem select instance [t_idx x1] fast ; catch {xschem descend} ; xschem unselect_all ; update
  set sheet [list [t_sline] [t_where]]
  t_setans {{type tran enabled 1 stop 8u step 10n}}
  set ::said {}
  set form [list [t_chok] [t_line] [t_word] [t_saideq $STALE] [t_ans_rows]]
  set ::said {}
  set ls [t_ans ase::ui::do_load_state_from $gkey [file normalize [xschem cellview_path glib/bench ngspice_state1]]]
  set busy [t_line]
  return [list $sheet $form [list $ls [expr {$busy ne $STALE && [string match {ase: a point of this session's campaign is being run again*} $busy]}] [t_saideq $busy] [t_word] [t_ans_rows]]]
}
t_rerun
catch {file delete $HOLDF}
check "JA-S4 WHILE A POINT RUNS AGAIN (the real button, the simulator held): a way down pressed on the bench is refused and its line is held on the sheet's status line (issue 2174); the form's `OK`, out of date, writes nothing and says its sentence once over the bar under a status that stays Running (issue 2185); Session > Load State asked then is refused with its own sentence, which stands over the form's (said once), the bench as it was" \
  $::t_pressed \
  [list [list $B_POINT 0:bench.sch] [list 0 $STALE {Status: Running} 1 {{type tran enabled 1 stop 8u step 10n}}] [list 0 1 1 {Status: Running} {{type tran enabled 1 stop 8u step 10n}}]]
check "JA-S4 ...THE POINT ENDS: the sheet's status line no longer holds the refusal (it came down with its cause; it was held until then, as the row above read it), the bar reads Ready with no line, the editor is on the bench, the table holds both points" \
  [list [expr {[t_sline] eq $B_POINT}] [t_line] [t_word] [t_where] [llength [t_index $RUN]]] [list 0 {} {Status: Ready} 0:bench.sch 3]

## ── C: Choose Analyses AND Load State WITH Campaign Results UP ───────────────────
t_setans {{type tran enabled 1 stop 4u step 10n} {type ac enabled 0 start 1 stop 1e6 points 5}}
catch {ase::ui::populate $gkey} ; update
t_chopen ; t_chchange
set other [lindex [t_index $RUN] 2]
t_wr $MEASTXT "ASE-MEAS\npre = 9.0e+00\n"
t_wr $HOLDF 1 ; catch {file delete $TALLY}
t_when_point {
  global gkey gtop STALE IP
  update
  set during [t_rd $IP]
  t_setans {{type tran enabled 1 stop 4u step 10n}}
  set a0 [t_ans_rows]
  set ::said {}
  set up [t_chok]
  return [list [winfo exists $gtop.campres] $up [t_line] [t_word] [t_saideq $STALE] [expr {[t_ans_rows] eq $a0}] [expr {[t_rd $IP] eq $during}]]
}
t_rerun
catch {file delete $HOLDF}
check "JA-C1 Campaign Results up, Choose Analyses up with a change, `Re-run Point`; while the point runs the bench's analyses are written by a script and the form's `OK` is pressed: the form closes, its one sentence, Running stays, the bench's analyses are the script's, and the table's file is byte for byte what it was at that moment (a form that is out of date writes nothing)" \
  $::t_pressed [list 1 0 $STALE {Status: Running} 1 1 1]
check "JA-C1 ...the point ends: the table holds the point's own new figure and the other point as it was, Ready, no line" \
  [list [lrange [t_index $RUN] 1 end] [t_word] [t_line]] \
  [list [list {shard-0001 1 0 shard-0001/bench_ase.raw 9.0e+00} $other] {Status: Ready} {}]

## ── P: A NET PICKED ON THE SHEET FOR AN OUTPUTS ROW ──────────────────────────────
proc t_sx {u} { expr {int(($u + [xschem get xorigin]) / [xschem get zoom])} }
proc t_sy {v} { expr {int(($v + [xschem get yorigin]) / [xschem get zoom])} }
proc t_outs {} { return [lmap r [ase::state_get [ase::session_state $::gkey] outputs] {ase::state_get $r expr}] }
set keepx [list $::draw_crosshair $::use_cursor_for_selection]
set tm 5000
set pk {}
foreach {tag on ucs} {on 1 1 off 0 0} {
  ase::session_update $gkey [dict replace [ase::session_state $gkey] outputs {}]
  catch {ase::ui::populate $gkey} ; update
  set ::draw_crosshair $on ; set ::use_cursor_for_selection $ucs
  ## zoomed in on the wire, so that four units are many pixels (out of a click's own reach)
  ase::ui::design_window $gkey ; update ; xschem zoom_box 380 -360 520 -240 ; update
  catch {xschem unhilight_all} ; update
  set armed [ase::ui::select_on_design $gkey {save 1 plot 1}] ; update
  ## the arrow four units off the bench's wire; the snap point (where the crosshair is drawn) on it
  set X 447 ; set Y -296
  incr tm 3000
  event generate .drw <Motion> -x [t_sx $X] -y [t_sy $Y] -time $tm ; update
  set snap [list [xschem get mousex_snap] [xschem get mousey_snap]]
  event generate .drw <ButtonPress-1> -x [t_sx $X] -y [t_sy $Y] -time [incr tm 40] ; update
  event generate .drw <ButtonRelease-1> -x [t_sx $X] -y [t_sy $Y] -time [incr tm 40] ; update
  set picked [t_outs]
  catch {ase::ui::sod_end $gkey} ; update
  catch {xschem unhilight_all} ; update
  ## the forms that show the row: the Outputs pane (issue 2184's cell) and the Measurements form
  set cells {}
  foreach tv [list $gtop.body.outs.tv $gtop.body.saves.tv] {
    catch { foreach it [$tv children {}] { lappend cells [$tv item $it -values] } }
  }
  note "JA-P1 crosshair $tag: the rows of the Outputs pane after the pick" $cells
  lappend pk [list $armed $snap $picked [string match {*net1*} $cells] [llength [t_measrows]] [xschem selected_set]]
}
set ::draw_crosshair [lindex $keepx 0] ; set ::use_cursor_for_selection [lindex $keepx 1]
check "JA-P1 Outputs > pick on the design, the sheet zoomed in, the arrow four units off the bench's wire (out of a click's own reach of it), a real click, the crosshair ON (drawn at the snap point, the user's settings) and then OFF: each time the snap point is on the wire and the click takes the net under it as ONE Outputs row; the Outputs pane shows the row, the Measurements form keeps its row, nothing is selected on the sheet" \
  $pk [list [list 1 {450 -300} v(net1) 1 1 {}] [list 1 {450 -300} v(net1) 1 1 {}]]

## ── C2, LAST (it loads another state): Load State with the two forms up ──────────
if {![winfo exists $gtop.campres]} { ase::ui::campaign_results $gkey ; update }
set idx0 [t_rd $IP]
set SF [file join $scratch other.state]
set st2 [ase::session_state $gkey]
dict set st2 analyses {{type tran enabled 1 stop 9u step 10n}}
ase::state_save $SF $st2
t_chopen ; t_chchange
set ::said {}
set lr [t_ans ase::ui::do_load_state_from $gkey $SF]
update
check "JA-C2 Campaign Results up, Choose Analyses up with a change, Session > Load State of a state with other analyses: the state is loaded, the form closes at that moment with its one sentence (it held a change), the bench's analyses are the loaded ones, the table's file is byte for byte what it was and Campaign Results is still up" \
  [list $lr [winfo exists $gtop.chana] [t_saideq $STALE] [t_line] [t_ans_rows] [expr {[t_rd $IP] eq $idx0}] [winfo exists $gtop.campres]] \
  [list 1 0 1 $STALE {{type tran enabled 1 stop 9u step 10n}} 1 1]

check "JA no background error" $::t_bg {}
catch {ase::ui::close_window $gkey}
catch {ase::session_close $gkey}
update

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
