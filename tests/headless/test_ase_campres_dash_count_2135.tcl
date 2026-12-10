## test_ase_campres_dash_count_2135.tcl -- issue 2135: the press that turns cells of the
## campaign's table to `-` keeps its count with the table, and the line above the table
## of every session window on that run directory reads it.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_campres_dash_count_2135
##
## WHAT THE USER MET. A measurement's name given to another thing reads `-` in the
## campaign's table until its point runs again (issue 2056), and one sentence per
## press says so in the Command window. The line above the table said nothing, in
## the pressing window and in a second session window on the same run directory,
## whose cells changed under the user's eyes (issue 2088).
## Rows M2135-C read the table's file ON DISK and the reader of its count (both
## arms); rows M2135-D press in two session windows and read the lines above their
## tables.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name dash2135
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
proc t_m {name {kind avg} {target v(a)}} {
  return [dict create name $name kind $kind enabled 1 analysis op target $target]
}
## a campaign over rload (values `vals`) with the measurements `meas`, run to its end
## in a new run directory; every point's measurement file reads `v` under vavg
proc t_ran {name meas {v 5} {vals {1 2}}} {
  global SIM NL gkey MEASV MEAS2 MEAS3 TALLY HOLDF
  set d [t_newdir $name]
  set st [t_bench $d [t_axis $vals] $meas]
  t_wr $MEASV $v ; catch {file delete $MEAS2} ; catch {file delete $MEAS3} ; catch {file delete $HOLDF}
  t_ans ase::campaign_run $SIM $st $NL {} $gkey
  catch {file delete $TALLY}
  return $d
}
## the comment lines of the table's file ON DISK (read here, not by the product)
proc t_hash {rundir} {
  set o {}
  foreach l [split [t_rd [file join $rundir campaign index.tsv]] "\n"] {
    if {[string index $l 0] eq {#}} { lappend o $l }
  }
  return $o
}
## the count line of the table's file ON DISK, {} when it has none
proc t_cline {rundir} {
  set o {}
  foreach l [t_hash $rundir] { if {[string match {*meaning changed*} $l]} { lappend o $l } }
  return $o
}
proc t_count {rundir} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  return [t_ans ase::campaign_index_changed $st]
}
## what the Command window was told about cells that read -, passed on as it was
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc t_said {} {
  set o {}
  foreach l $::t_echo { if {[string match {*definition changed*} $l]} { lappend o $l } }
  return $o
}
set HEAD2 [list "# ASE-L campaign index -- one row per point, run or not" "# a '-' in exit or raw means that point produced nothing"]
set MARK "# points that read - under a measurement whose meaning changed since they ran:"
set CHG1 "ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement read - in the table: press Re-run Point on that row, or Run Campaign"

if {[catch {

## ── C: THE TABLE'S FILE ON DISK (both arms) ─────────────────────────────────────
## C1: THE CARD'S CASE. A campaign of two points; the measurement's name given to
## another thing; the first point run again.
set R1 [t_ran c1 [list [t_m vavg avg]]]
set c1before [list [t_hash $R1] [t_count $R1]]
set st [t_bench $R1 [t_axis {1 2}] [list [t_m vold avg] [t_m vavg max]]]
t_wr $MEASV 7 ; set ::t_echo {}
set c1 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M2135-C1 a campaign of two points ran with vavg (an average): its table holds the two comment\
 lines it always held and no count. vavg renamed vold and a maximum given the name vavg; the first\
 point run again: the second row reads - under vavg, the table's file holds one more comment line with\
 the count 1, the reader of the count answers 1, and the Command window was told its sentence once" \
  [list $c1before [t_how $c1] [lindex [t_index $R1] 2] [t_hash $R1] [t_count $R1] [t_said]] \
  [list [list $HEAD2 0] {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw - -} \
        [concat $HEAD2 [list "$MARK 1"]] 1 [list $CHG1]]

## C2: THE COUNT GOES WHEN THE POINT HAS RUN AGAIN. The cure followed: the other point.
set ::t_echo {}
set c2 [t_ans ase::campaign_rerun $SIM $st $NL 1 $gkey]
check "M2135-C2 the cure followed, the second point run again: its row holds a figure, the count line\
 is gone from the file (the two comment lines as before), the reader answers 0, nothing is said" \
  [list [t_how $c2] [lindex [t_index $R1] 2] [t_hash $R1] [t_count $R1] [t_said]] \
  [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw - 7} $HEAD2 0 {}]

## C3: THREE POINTS: the count follows every press.
set R3 [t_ran c3 [list [t_m vavg avg]] 5 {1 2 3}]
set st [t_bench $R3 [t_axis {1 2 3}] [list [t_m vavg max]]]
t_wr $MEASV 7
set c3 {}
foreach k {0 1 2} {
  t_ans ase::campaign_rerun $SIM $st $NL $k $gkey
  lappend c3 [list [t_cline $R3] [t_count $R3]]
}
check "M2135-C3 a campaign of three points, vavg given another definition under its name; the points\
 run again one after the other: the count line reads 2, then 1, then is gone (the line of the file and\
 the reader's answer after each press)" \
  $c3 [list [list [list "$MARK 2"] 2] [list [list "$MARK 1"] 1] {{} 0}]

## C4: A PRESS THAT IS REFUSED LEAVES THE FILE, COUNT INCLUDED, AS IT WAS.
set R4 [t_ran c4 [list [t_m vavg avg]]]
set st [t_bench $R4 [t_axis {1 2}] [list [t_m vavg max]]]
t_wr $MEASV 7
t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
set was4 [t_rd [file join $R4 campaign index.tsv]]
catch {file delete $TALLY}
set st4 [t_bench $R4 [t_axis {50 60}] [list [t_m vavg max]]]
set c4 [t_ans ase::campaign_rerun $SIM $st4 $NL 1 $gkey]
check "M2135-C4 a table with the count 1; the axis given other values since: Re-run Point is refused\
 (the table is not this campaign's), no deck handed over, and the file is as it was, byte for byte:\
 the count still reads 1" \
  [list [string match "RAISED:ase: the campaign's table was run with rload=1 at its point 1*" $c4] [t_points] \
        [expr {[t_rd [file join $R4 campaign index.tsv]] eq $was4}] [t_count $R4]] {1 0 1 1}

## C5: RUN CAMPAIGN WRITES A NEW TABLE: no count.
set st [t_bench $R4 [t_axis {1 2}] [list [t_m vavg max]]]
t_wr $MEASV 8
t_ans ase::campaign_run $SIM $st $NL {} $gkey
catch {file delete $TALLY}
check "M2135-C5 the same table, the campaign run again (the sentence's other cure): every cell holds a\
 figure, the file holds its two comment lines and no count" \
  [list [lrange [t_index $R4] 1 2] [t_hash $R4] [t_count $R4]] \
  [list {{shard-0001 1 0 shard-0001/bench_ase.raw 8} {shard-0002 2 0 shard-0002/bench_ase.raw 8}} $HEAD2 0]

## C6: A TABLE WRITTEN BEFORE THIS ISSUE, AND A COUNT LINE THAT DOES NOT READ AS IT IS
## WRITTEN: no count. (A file made here, with the lines a table of before holds.)
set R6 [t_newdir c6]
t_bench $R6 [t_axis {1 2}] [list [t_m vavg avg]]
file mkdir [file join $R6 campaign]
set rows6 "shard\trload\texit\traw\tvavg\nshard-0001\t1\t0\t-\t-\nshard-0002\t2\t0\t-\t-\n"
set c6 {}
foreach extra [list {} "$MARK x\n" "$MARK 0\n" "$MARK 08\n" "$MARK -1\n" "$MARK 1 2\n" "$MARK\n" "$MARK 3\n"] {
  t_wr [file join $R6 campaign index.tsv] "[join $HEAD2 \n]\n$extra$rows6"
  lappend c6 [t_count $R6]
}
t_wr [file join $R6 campaign index.tsv] "[join $HEAD2 \n]\n$rows6$MARK 4\n"
lappend c6 [t_count $R6]
check "M2135-C6 a table as it was written before this issue (no count line) reads no count; so does a\
 count line that holds a word, 0, 08, a negative number, two numbers, nothing; a line with 3 reads 3;\
 a line behind the header (not in the comment block) is not read" \
  $c6 {0 0 0 0 0 0 0 3 0}

## C7: THE LINE OF THE STOPPED POINTS AND THE COUNT STAND TOGETHER, each read by its own reader.
set st7 [t_bench $R6 [t_axis {1 2 3}] [list [t_m vavg avg]]]
set tx [t_ans ase::campaign_index_text $SIM [ase::campaign_ticked $st7] \
  {{shard-0001 1 0 - -} {shard-0002 2 0 - -} {shard-0003 3 - - -}} {shard-0003} 1]
t_wr [file join $R6 campaign index.tsv] $tx
check "M2135-C7 a table with a point named as stopped while it ran AND a count: both comment lines are\
 in the file (the stopped points first), each is read by its reader, and the rows are read as before" \
  [list [lrange [split $tx "\n"] 0 3] [t_count $R6] [t_ans ase::campaign_index_stopped $st7] [llength [t_index $R6]]] \
  [list [concat $HEAD2 [list "# stopped while it ran (shown as not run): shard-0003" "$MARK 1"]] 1 shard-0003 4]
check "M2135-C8 the text of a table with no count is, byte for byte, the text of before this issue (the\
 two comment lines, the header, a row per point)" \
  [t_ans ase::campaign_index_text $SIM [ase::campaign_ticked $st7] {{shard-0001 1 0 - -}}] \
  "[join $HEAD2 \n]\nshard\trload\texit\traw\tvavg\nshard-0001\t1\t0\t-\t-\n"

## C9: TWO SESSIONS OF ONE BENCH ON ONE RUN DIRECTORY, each with its own measurements:
## the count is the WRITER's, whoever reads it.
set R9 [t_ran c9 [list [t_m vavg avg]]]
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
proc t_second {rundir meas} {
  global gkey2
  set s [ase::session_state $gkey2]
  dict set s rundir $rundir
  dict set s analyses {{type op enabled 1}}
  dict set s sim_entry {name camp2016}
  dict set s sweep [t_axis {1 2}]
  dict set s measurements $meas
  ase::session_update $gkey2 $s
  return $s
}
set st2 [t_second $R9 [list [t_m vavg max]]]
t_wr $MEASV 7
set c9 [t_ans ase::campaign_rerun $SIM $st2 $NL 0 $gkey2]
check "M2135-C9 a second session of the bench on the same run directory, whose vavg is a maximum, runs\
 the first point again: the second row reads - under vavg, the file holds the count 1, and BOTH sessions\
 read 1 from it (the first session's vavg is still the average the second row ran with: by its own\
 measurements it would count none)" \
  [list [t_how $c9] [lindex [t_index $R9] 2] [t_cline $R9] [t_ans ase::campaign_index_changed [ase::session_state $gkey2]] \
        [t_ans ase::campaign_index_changed [ase::session_state $gkey]]] \
  [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw -} [list "$MARK 1"] 1 1]

## C10: THE COUNT IS IN THE FILE FROM THE PRESS'S FIRST WRITE, the one that turns the
## cells: read while the simulator holds the point.
set R10 [t_ran c10 [list [t_m vavg avg]]]
set st [t_bench $R10 [t_axis {1 2}] [list [t_m vavg max]]]
t_wr $MEASV 7 ; t_wr $HOLDF 1 ; catch {file delete $TALLY}
t_when_point { global R10 ; return [list [lrange [t_index $R10] 1 2] [t_cline $R10]] }
set c10 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
catch {file delete $HOLDF}
check "M2135-C10 vavg given another definition, the first point run again, read WHILE the simulator\
 runs it: its own row reads - (it is being run again), the second row reads - under vavg, and the\
 file holds the count 1 already; after the point the count is the same" \
  [list $::t_pressed [t_how $c10] [t_cline $R10]] \
  [list [list {{shard-0001 1 - - -} {shard-0002 2 0 shard-0002/bench_ase.raw -}} [list "$MARK 1"]] {done 0} [list "$MARK 1"]]

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: M2135-D1 to M2135-D7 two session windows on one run directory, Re-run Point after a measurement's name was given to another thing: the line above the table in both windows, the cure followed, a refusal in front, where Close stands (no DISPLAY)"
} else {
  set JRUN [t_ran jrun [list [t_m vavg avg]]]
  t_second $JRUN [list [t_m vavg avg]]
  ase::open_state glib bench ngspice_state1
  ase::open_state glib bench ngspice_state2
  update
  set gtop [ase::ui::window_for $gkey]
  set top2 [ase::ui::window_for $gkey2]
  if {$gtop eq {} || ![winfo exists $gtop] || $top2 eq {} || ![winfo exists $top2]} { error "fixture: no session windows" }
  set RES $gtop.campres
  set RES2 $top2.campres
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  proc t_line {w} {
    set t [$w.run cget -text]
    regsub {written [-0-9]+ [:0-9]+:} $t {written WHEN:} t
    return $t
  }
  proc t_tv {w} {
    set o {}
    foreach it [$w.tv children {}] { lappend o [$w.tv item $it -values] }
    return $o
  }
  catch {ase::ui::campaign_results $gkey} ; catch {ase::ui::campaign_results $gkey2}
  t_until [list winfo ismapped $RES] 8000 ; t_until [list winfo ismapped $RES2] 8000 ; update
  set OWN "The run written WHEN: 2 of 2 points ran, 0 failed."
  set ONE "1 point reads -: press Re-run Point on that row, or Run Campaign (a measurement's meaning changed since it ran)."
  set d1before [list [t_line $RES] [t_line $RES2]]
  ## where a Campaign Results window stands and how high it is, its smallest size, where
  ## its table and its Close button stand, how high the table and the line above it are
  ## (not its width: the table's columns follow their cells, and a `-` is narrower than a figure)
  proc t_where {w} {
    update ; after 400 ; update ; update idletasks
    regexp {^[0-9]+x([0-9]+)([-+][0-9]+)([-+][0-9]+)$} [wm geometry $w] -> h x y
    return [list height $h at $x $y minsize [wm minsize $w] table [winfo rooty $w.tv] [winfo height $w.tv] \
              Close [winfo rooty $w.btns.close] line [winfo height $w.run]]
  }
  ## the join with issue 2133: a Campaign Results window made anew may be put beside the other one while
  ## that rule still looks (ase::ui::campres_aside_arm sets the mark, ase::ui::campres_aside_end drops it);
  ## where the windows stand is read after that, so a move of that rule is not taken for a move by the count
  t_until [list expr {![info exists ::ase::ui::dlg($::gkey,campres,aside)] && ![info exists ::ase::ui::dlg($::gkey2,campres,aside)]}] 4000
  set p0 [t_where $RES] ; set tip0 [ase::ui::tip_text $RES.run 1 1]
  ## the definition changes in the FIRST window's session only
  t_bench $JRUN [t_axis {1 2}] [list [t_m vavg max]]
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  t_wr $MEASV 7 ; catch {file delete $TALLY} ; set ::t_echo {}
  set d1 [t_ans ase::ui::campres_rerun $gkey] ; update
  t_until [list expr {[string match {*meaning changed*} [$::RES2.run cget -text]]}] 4000
  check "M2135-D1 two session windows on one run directory, each with its Campaign Results (the line\
 above each table: 2 of 2 points ran). vavg is given another definition in the first window's session;\
 Re-run Point there on row 1: the second row reads - under vavg in BOTH tables, and the line above the\
 table reads, in both windows, the table's own line and behind it that 1 point reads - and the cure;\
 the Command window was told its sentence once" \
    [list $d1before [t_how $d1] [lindex [t_tv $RES] 1] [lindex [t_tv $RES2] 1] [t_line $RES] [t_line $RES2] [t_said]] \
    [list [list $OWN $OWN] {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw -} {shard-0002 2 0 shard-0002/bench_ase.raw -} \
          "$OWN $ONE" "$OWN $ONE" [list $CHG1]]
  set p1 [t_where $RES] ; set tip1 [ase::ui::tip_text $RES.run 1 1]
  ## where the buttons are with the longer line (the window is no taller than the screen)
  update idletasks
  set by [expr {[winfo rooty $RES.btns.close] + [winfo height $RES.btns.close]}]
  check "M2135-D2 with the longer line above the table the Close button of Campaign Results is in view:\
 its lower edge is on the screen (the edge, the screen's height: [list $by [winfo screenheight $RES]])" \
    [expr {$by > 0 && $by <= [winfo screenheight $RES]}] 1
  ## D3: A REASON TAKES THE WHOLE LINE; the count comes back behind the table's own line.
  $RES.tv selection set {} ; update
  t_ans ase::ui::campres_rerun $gkey ; update
  set d3a [t_line $RES] ; set p3a [t_where $RES]
  $RES.tv selection set [lindex [$RES.tv children {}] 1] ; update
  t_until [list expr {[string match {The run written*} [$::RES.run cget -text]]}] 4000
  check "M2135-D3 no row selected, Re-run Point: the line reads the reason alone (select a point in the\
 table first), no count in front of it or behind it; a point clicked: the line is the table's own\
 again with the count behind it" \
    [list $d3a [t_line $RES]] [list {ase: select a point in the table first} "$OWN $ONE"]
  set p3b [t_where $RES]
  ## D4: THE CURE FOLLOWED in the first window: row 2 run again.
  t_wr $MEASV 7 ; catch {file delete $TALLY} ; set ::t_echo {}
  set d4 [t_ans ase::ui::campres_rerun $gkey] ; update
  t_until [list expr {![string match {*meaning changed*} [$::RES2.run cget -text]]}] 4000
  check "M2135-D4 the cure followed, row 2 selected and Re-run Point: both rows hold figures in both\
 tables, and the line above each table is the table's own again, with no count; nothing is said in the\
 Command window" \
    [list [t_how $d4] [t_tv $RES] [t_tv $RES2] [t_line $RES] [t_line $RES2] [t_said]] \
    [list {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw 7}} \
          {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw 7}} $OWN $OWN {}]
  set p4 [t_where $RES]
  check "M2135-D7 the window, the table and the button row stand where they stood (the window's place\
 and height, its smallest size, the table's place and height, the Close button's place, the height of\
 the line above the table: $p0) when the count comes, while a reason holds the line, when the count is\
 back behind the table's own line, and when it has gone; while the count stands the line's tip holds\
 the whole line where its words are cut, and without the count no tip is owed" \
    [list [expr {$p1 eq $p0}] [expr {$p3a eq $p0}] [expr {$p3b eq $p0}] [expr {$p4 eq $p0}] $tip0 \
          [expr {[regsub {written [-0-9]+ [:0-9]+:} $tip1 {written WHEN:}] eq "$OWN $ONE"}] \
          [ase::ui::tip_text $RES.run 1 1]] {1 1 1 1 {} 1 {}}
  ## D5: THE SECOND WINDOW PRESSES (its vavg is still the average): the count is its press's.
  $RES2.tv selection set [lindex [$RES2.tv children {}] 0] ; update
  t_wr $MEASV 9 ; catch {file delete $TALLY}
  set d5 [t_ans ase::ui::campres_rerun $gkey2] ; update
  t_until [list expr {[string match {*meaning changed*} [$::RES.run cget -text]]}] 4000
  check "M2135-D5 Re-run Point on row 1 in the SECOND window, whose vavg is still an average: the second\
 row (run under the maximum) reads - in both tables, and both lines read the count 1 of that press" \
    [list [t_how $d5] [lindex [t_tv $RES] 1] [lindex [t_tv $RES2] 1] [t_line $RES] [t_line $RES2]] \
    [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw -} {shard-0002 2 0 shard-0002/bench_ase.raw -} "$OWN $ONE" "$OWN $ONE"]
  ## D6: A WINDOW OPENED LATER reads the count from the file.
  set d6m [list [info exists ::ase::ui::linecut($RES.run)] [info exists ::ase::ui::linebase($RES.run)]]
  catch {destroy $RES} ; update
  lappend d6m [info exists ::ase::ui::linecut($RES.run)] [info exists ::ase::ui::linebase($RES.run)]
  catch {ase::ui::campaign_results $gkey}
  t_until [list winfo ismapped $RES] 8000 ; update
  check "M2135-D6 Campaign Results of the first window closed and opened again: its line reads the count\
 the table's file holds; the marks the line's label carried while the count stood (cut, and the line\
 without the count) are gone with the window that was closed; nothing was raised in the whole of D" \
    [list [t_line $RES] $d6m $::t_bg] [list "$OWN $ONE" {1 1 0 0} {}]
  catch {destroy $RES} ; catch {destroy $RES2}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
