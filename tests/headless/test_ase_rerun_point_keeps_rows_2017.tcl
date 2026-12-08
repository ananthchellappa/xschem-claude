## test_ase_rerun_point_keeps_rows_2017.tcl -- issue 2017: `Re-run Point` after a
## measurement was added, renamed or removed keeps the other rows' exit codes and
## results files.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_rerun_point_keeps_rows_2017
##
## WHAT THE USER MET (issue 1985, Open 8). A campaign of two points ran; a
## measurement was added or renamed since; the first row, `Re-run Point`: the point
## ran, and the other row had lost its exit code and its results file from the table
## (it read `-` there; the files stayed on disk). Nothing was said.
## Rows K read the index file on disk (both arms); rows D press in the windows.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name rerun2017
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
## a campaign over `vals` with the measurement `vavg`, run to its end in a new run
## directory; every point's measurement reads `v`
proc t_ran {name vals {v 5}} {
  global SIM NL gkey MEASV MEAS2 TALLY HOLDF
  set d [t_newdir $name]
  set st [t_bench $d [t_axis $vals] [t_meas vavg]]
  t_wr $MEASV $v ; catch {file delete $MEAS2} ; catch {file delete $HOLDF}
  t_ans ase::campaign_run $SIM $st $NL {} $gkey
  catch {file delete $TALLY}
  return $d
}
set STOP3 "# stopped while it ran (shown as not run): shard-0003"

if {[catch {

## ── K: THE INDEX FILE ON DISK (both arms) ───────────────────────────────────────
## K1: A MEASUREMENT ADDED. The first point run again, held: while its simulator runs
## the other row on disk keeps its exit code and results file; when the point has
## ended too. The new column reads `-` in the row that was not run again (its run
## never took that measurement) and the value in the row that was.
set R1 [t_ran k1 {1 2}]
set k1before [t_index $R1]
set st [t_bench $R1 [t_axis {1 2}] [t_meas {vavg vtwo}]]
t_wr $MEASV 7 ; t_wr $MEAS2 1 ; t_wr $HOLDF 1
t_when_point { global R1 ; return [lrange [t_index $R1] 1 end] }
set k1 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
catch {file delete $HOLDF}
check "K1 a campaign of two points ran with one measurement; a second measurement added; the first\
 point run again. Before: both rows with exit code 0 and their results files. While the simulator\
 runs: the point's row reads -, the other row keeps its exit code, its results file and its\
 measurement, - in the new column. After: the point's new figures in both columns, the other row\
 as it was (the table as it was; the rows meanwhile; the answer; the table after)" \
  [list $k1before $::t_pressed [t_how $k1] [t_index $R1]] \
  [list {{shard rload exit raw vavg} {shard-0001 1 0 shard-0001/bench_ase.raw 5} {shard-0002 2 0 shard-0002/bench_ase.raw 5}} \
        {{shard-0001 1 - - - -} {shard-0002 2 0 shard-0002/bench_ase.raw 5 -}} {done 0} \
        {{shard rload exit raw vavg vtwo} {shard-0001 1 0 shard-0001/bench_ase.raw 7 7} {shard-0002 2 0 shard-0002/bench_ase.raw 5 -}}]

## K2: A MEASUREMENT RENAMED. The other row keeps its exit code and results file; the
## renamed column reads `-` there (the point's own files hold the value under the
## earlier name).
set R2 [t_ran k2 {1 2}]
set st [t_bench $R2 [t_axis {1 2}] [t_meas vmean]]
set k2 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "K2 the measurement renamed since the campaign ran, the first point run again: the other row\
 keeps its exit code and its results file, and reads - under the new name" \
  [list [t_how $k2] [lindex [t_index $R2] 0] [lindex [t_index $R2] 2]] \
  [list {done 0} {shard rload exit raw vmean} {shard-0002 2 0 shard-0002/bench_ase.raw -}]

## K3: A MEASUREMENT REMOVED. The column is gone; the other row keeps the rest.
set R3 [t_ran k3 {1 2}]
set st [t_bench $R3 [t_axis {1 2}] {}]
set k3 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "K3 the measurement removed since the campaign ran, the first point run again: its column is\
 gone and the other row keeps its exit code and its results file" \
  [list [t_how $k3] [t_index $R3]] \
  [list {done 0} {{shard rload exit raw} {shard-0001 1 0 shard-0001/bench_ase.raw} {shard-0002 2 0 shard-0002/bench_ase.raw}}]

## K4: A POINT THAT DID NOT START AND A POINT THAT WAS STOPPED STAY SO. A table of three
## points as a failed start and an orderly stop leave it: the second row `-1` with no
## results file, the third `-` and named as stopped. A measurement added, the first
## point run again: the second row was filled from what its folder held, and the
## third lost its name.
set R4 [t_ran k4 {1 2 3}]
set IP4 [file join $R4 campaign index.tsv]
set rows4 [t_index $R4]
set txt "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\n$STOP3\n"
append txt "[join [lindex $rows4 0] \t]\n[join [lindex $rows4 1] \t]\n"
append txt "[join {shard-0002 2 -1 - -} \t]\n[join {shard-0003 3 - - -} \t]\n"
t_wr $IP4 $txt
set st [t_bench $R4 [t_axis {1 2 3}] [t_meas {vavg vtwo}]]
set k4 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "K4 a table whose second point did not start (-1, no results file) and whose third was stopped\
 while it ran; a measurement added, the first point run again: the second row still reads -1 and no\
 results file, the third - , and the third is still named as stopped" \
  [list [t_how $k4] [lrange [t_index $R4] 2 3] [t_stopline $R4]] \
  [list {done 0} {{shard-0002 2 -1 - - -} {shard-0003 3 - - - -}} [list $STOP3]]

## K5: THE EIGHTH ROUND'S TWO REFUSALS STILL REFUSE, a measurement added or not: a table
## of a larger campaign, and a table run with other axis values. Nothing is written
## and no deck is handed over.
set R5 [t_ran k5 {1 2 3}]
set was5 [t_rd [file join $R5 campaign index.tsv]]
set st [t_bench $R5 [t_axis {1 2}] [t_meas {vavg vtwo}]]
set k5a [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
set st [t_bench $R5 [t_axis {50 60 70}] [t_meas {vavg vtwo}]]
set k5b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "K5 a measurement added AND the campaign made smaller, or its axis values changed: refused as\
 before, in the words of issue 1985, the table on disk as it was, no deck handed over" \
  [list [string match "RAISED:ase: the campaign's table has 3 points and the campaign has 2 now,*" $k5a] \
        [string match "RAISED:ase: the campaign's table was run with rload=1 at its point 1 and the campaign has rload=50 there now,*" $k5b] \
        [expr {[t_rd [file join $R5 campaign index.tsv]] eq $was5}] [t_points]] {1 1 1 0}

## K6: A TABLE OF FEWER POINTS THAN THE CAMPAIGN takes a re-run as it did (issue 1985,
## Limits); with a measurement added its rows keep their exit codes too, and the
## campaign's further point reads `-`.
set R6 [t_ran k6 {1 2}]
set st [t_bench $R6 [t_axis {1 2 3}] [t_meas {vavg vtwo}]]
set k6 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "K6 a table of two points, the campaign enlarged to three and a measurement added, the first\
 point run again: it runs, the second row keeps its exit code and results file, the third reads -" \
  [list [t_how $k6] [lrange [t_index $R6] 2 3]] \
  [list {done 0} {{shard-0002 2 0 shard-0002/bench_ase.raw 5 -} {shard-0003 3 - - - -}}]

## K7: A TABLE WRITTEN BEFORE THIS CHANGE, WITH THE CAMPAIGN'S OWN MEASUREMENTS, reads as
## it did: the other row keeps its figures (what the code before did too).
set R7 [t_ran k7 {1 2}]
set st [t_bench $R7 [t_axis {1 2}] [t_meas vavg]]
t_wr $MEASV 9
set k7 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "K7 nothing changed since the campaign ran, the first point run again: its new figure, the\
 other row as it was" \
  [list [t_how $k7] [lrange [t_index $R7] 1 2]] \
  [list {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw 9} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}]

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: D1 D2 Re-run Point pressed in Campaign Results after a measurement was added: the other row as the table shows it, the line above the table, the status (no DISPLAY)"
} else {
  set GRUN [t_ran grun {1 2}]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set RES $gtop.campres
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  proc t_stat {} { global gtop ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
  ## the cells of row `k` of the table as the window shows them
  proc t_tvrow {k} {
    global RES
    set it [lindex [$RES.tv children {}] $k]
    return [$RES.tv item $it -values]
  }
  proc t_line {} {
    global RES
    set t [$RES.run cget -text]
    regsub {written [-0-9]+ [:0-9]+:} $t {written WHEN:} t
    return $t
  }
  catch {ase::ui::campaign_results $gkey}
  t_until [list winfo ismapped $RES] 8000 ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  set d1before [list [t_tvrow 1] [t_line]]
  ## the measurement added in the session, as the Measurements table's OK leaves it
  t_bench $GRUN [t_axis {1 2}] [t_meas {vavg vtwo}]
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  t_wr $MEASV 7 ; t_wr $MEAS2 1 ; t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point { update ; return [list [t_tvrow 1] [lindex [t_tvrow 0] 2]] }
  set d1 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $HOLDF}
  check "D1 Campaign Results of a campaign of two points; a measurement added; the first row, Re-run\
 Point, held. Before: the second row with its exit code and results file. While the simulator runs:\
 the second row as the table shows it keeps both (and reads - in the new column), the first row's\
 exit code reads -. After: the second row the same, the line above the table counts 2 of 2 points\
 run, the status reads Ready on green, nothing was raised" \
    [list $d1before $::t_pressed [t_how $d1] [t_tvrow 1] [t_line] [t_stat] $::t_bg] \
    [list [list {shard-0002 2 0 shard-0002/bench_ase.raw 5} "The run written WHEN: 2 of 2 points ran, 0 failed."] \
          [list {shard-0002 2 0 shard-0002/bench_ase.raw 5 -} -] {done 0} \
          {shard-0002 2 0 shard-0002/bench_ase.raw 5 -} "The run written WHEN: 2 of 2 points ran, 0 failed." \
          {{Status: Ready} Green} {}]
  check "D2 ...and the first row as the table shows it holds the point's new figures in both\
 measurement columns" [t_tvrow 0] {shard-0001 1 0 shard-0001/bench_ase.raw 7 7}
  catch {destroy $RES}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
