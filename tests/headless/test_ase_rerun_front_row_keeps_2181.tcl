## test_ase_rerun_front_row_keeps_2181.tcl -- issue 2181: at `Re-run Point` after a
## measurement's meaning changed, a row in FRONT of it that reads the net keeps its
## figure.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_rerun_front_row_keeps_2181
##
## WHAT THE USER MET. `pre` = the maximum of `v(vbg)`, then `vbg` = the average of
## `v(vbg)`. The Kind of `vbg` changed and `Re-run Point` pressed on one row: the other
## point read `-` under `vbg` (right: it ran with the other meaning) AND under `pre`,
## which stands in front of `vbg`, reads the net, did not change and held a right
## figure. A row reads a measurement only where that measurement stands in front of
## it (the simulator gets the rows of an analysis in stored order).
## Rows H2181-J ask the proc that judges a measurement against a point's record
## (pure, both arms); rows H2181-P press through the product behind a stand-in
## simulator and read the table's file ON DISK.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name front2181
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]
source [file join [file dirname [info script]] meas_file_fixture_2179.tcl]

## the record a point holds after it ran with `rows` (made here, not by the product:
## the name in lower case, the first row of a name, the enabled rows)
proc t_rec {rows} {
  set o [dict create]
  foreach r $rows {
    if {[dict exists $r enabled] && [dict get $r enabled] eq {0}} { continue }
    set n [string tolower [dict get $r name]]
    if {![dict exists $o $n]} { dict set o $n [ase::campaign_meas_def $r] }
  }
  return $o
}
## what the judge answers for the names of `exp` when a point ran with `before` and
## the measurements are `after` now (5: the cell is shown; -: it is not)
proc t_judge {before after exp} {
  set rec [t_rec $before]
  set got {}
  foreach {n e} $exp {
    set row {}
    foreach r $after { if {[dict get $r name] eq $n} { set row $r ; break } }
    set a [t_ans ase::campaign_point_def_how $rec $row $after ngspice]
    lappend got $n [expr {$a eq {same} ? 5 : ($a in {changed absent} ? {-} : $a)}]
  }
  return $got
}
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc t_said {} {
  set o {}
  foreach l $::t_echo { if {[string match {*definition changed*} $l]} { lappend o $l } }
  return $o
}
set CHG1 "ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement read - in the table: press Re-run Point on that row, or Run Campaign"
set CHG1M "ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement (and under one made of it) read - in the table: press Re-run Point on that row, or Run Campaign"
set AMIN [list [t_m pre max] [t_m a min] [t_m top max] [t_p e v(a)+v(a)]]

if {[catch {

## ── J: THE JUDGE (both arms) ─────────────────────────────────────────────────────
check "H2181-J1 the card's rows: pre = the maximum of v(a) in FRONT of a measurement called a, top and e\
 = v(a)+v(a) behind it; a from an average to a minimum: pre keeps its figure (it read the net, and\
 does so now); a, top and e do not" \
  [t_judge $CARD $AMIN {pre 5 a - top - e -}] {pre 5 a - top - e -}
check "H2181-J2 the measurement behind the row renamed (the cure of issue 2179), taken away, or\
 switched off: pre keeps its figure each time; a measurement of that name ADDED behind a row that reads\
 the net: that row keeps its figure too" \
  [list [t_judge $CARD [list [t_m pre max] [t_m a_avg avg] [t_m top max] [t_p e v(a)+v(a)]] {pre 5 a_avg - top - e -}] \
        [t_judge [list [t_m pre max] [t_m a avg]] [list [t_m pre max]] {pre 5}] \
        [t_judge [list [t_m pre max] [t_m a avg]] [list [t_m pre max] [dict replace [t_m a avg] enabled 0]] {pre 5}] \
        [t_judge [list [t_m pre max]] [list [t_m pre max] [t_m a avg]] {pre 5 a -}]] \
  {{pre 5 a_avg - top - e -} {pre 5} {pre 5} {pre 5 a -}}
check "H2181-J3 a measurement that stood BEHIND the row when the point ran and stands in FRONT of it\
 now, or the other way round, nothing else changed: the row does not keep its figure (in front it is\
 read, behind it is not); one of that name added in FRONT of the row: the same" \
  [list [t_judge [list [t_m pre max] [t_m a avg]] [list [t_m a avg] [t_m pre max]] {a 5 pre -}] \
        [t_judge [list [t_m a avg] [t_m top max]] [list [t_m top max] [t_m a avg]] {top - a 5}] \
        [t_judge [list [t_m pre max]] [list [t_m a avg] [t_m pre max]] {pre -}]] \
  {{a 5 pre -} {top - a 5} {pre -}}
check "H2181-J4 what follows a row in front follows it still: c = 2*pre behind pre, and a behind both,\
 a changed: pre and c keep their figures; pre itself changed: pre and c do not, a does" \
  [list [t_judge [list [t_m pre max] [t_p c 2*pre] [t_m a avg]] [list [t_m pre max] [t_p c 2*pre] [t_m a min]] {pre 5 c 5 a -}] \
        [t_judge [list [t_m pre max] [t_p c 2*pre] [t_m a avg]] [list [t_m pre min] [t_p c 2*pre] [t_m a avg]] {pre - c - a 5}]] \
  {{pre 5 c 5 a -} {pre - c - a 5}}
check "H2181-J5 the measurement behind the row reads ANOTHER analysis than the row (the rows of another\
 analysis go to the simulator in the order of the analyses, not of the list): it is followed as it\
 was, and the row does not keep its figure; a measurement in front of the row that did not change: the\
 row behind it keeps what it had" \
  [list [t_judge [list [t_m pre max] [dict replace [t_m a avg] analysis ac]] \
                 [list [t_m pre max] [dict replace [t_m a min] analysis ac]] {pre - a -}] \
        [t_judge [list [t_m a avg] [t_m top max]] [list [t_m a avg] [t_m top max] [t_m low min v(b)]] {a 5 top 5}]] \
  {{pre - a -} {a 5 top 5}}

## ── P: THROUGH THE PRODUCT (both arms) ───────────────────────────────────────────
set R1 [t_ran2 p1 $CARD $STOCK]
set p1before [lrange [t_index $R1] 1 end]
set st [t_bench2 $R1 [t_axis {1 2}] $AMIN]
t_wr $MEASTXT "ASE-MEAS\npre = 1.341345e+00\na = 1.1e+00\ntop = 1.1e+00\ne = 2.2e+00\n"
set ::t_echo {}
set p1 [t_ans ase::campaign_rerun ngspice $st $NL 0 $gkey]
check "H2181-P1 a campaign of two points with the card's rows (the fixture: both rows hold pre\
 1.341345e+00). The Kind of a changed from an average to a minimum, the first point run again: the\
 second row KEEPS 1.341345e+00 under pre and reads - under a, top and e; the table counts one point,\
 and the Command window is told its sentence once" \
  [list [lindex $p1before 1] [t_how $p1] [lrange [t_index $R1] 1 end] [lindex [t_hash $R1] end] [t_said]] \
  [list {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 1.161189e+00 - 2.322378e+00} {done 0} \
        [list {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00 1.1e+00 - 2.2e+00} \
              {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 - - -}] "$MARK 1" [list $CHG1M]]
set ::t_echo {}
set p2 [t_ans ase::campaign_rerun ngspice $st $NL 1 $gkey]
check "H2181-P2 the cure followed, the second point run again: its row holds the figures of its new\
 run, the count is gone from the table's file and nothing more is said" \
  [list [t_how $p2] [lindex [t_index $R1] 2] [t_hash $R1] [t_said]] \
  [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 1.1e+00 - 2.2e+00} $HEAD2 {}]
## the count of issue 2135 with only the row in front and the changed measurement
set R3 [t_ran2 p3 [list [t_m pre max] [t_m a avg]] "ASE-MEAS\npre = 1.341345e+00\na = 1.161189e+00\n" {1 2 3}]
set st3 [t_bench2 $R3 [t_axis {1 2 3}] [list [t_m pre max] [t_m a min]]]
t_wr $MEASTXT "ASE-MEAS\npre = 1.341345e+00\na = 1.1e+00\n"
set ::t_echo {}
set p3 [t_ans ase::campaign_rerun ngspice $st3 $NL 0 $gkey]
check "H2181-P3 three points, the rows pre and a alone, a changed, the first point run again: the two\
 other rows keep pre and read - under a; the table counts those two points, and the sentence speaks\
 of the changed measurement alone (no cell of one made of it reads -)" \
  [list [t_how $p3] [lrange [t_index $R3] 1 end] [lindex [t_hash $R3] end] \
        [string match {*2 other points*} [lindex [t_said] 0]] [string match {*made of it*} [lindex [t_said] 0]] [llength [t_said]]] \
  [list {done 0} \
        [list {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00 1.1e+00} \
              {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 -} \
              {shard-0003 3 0 shard-0003/bench_ase.raw 1.341345e+00 -}] "$MARK 2" 1 0 1]
## a table written before this issue holds - under pre: read as it is, never rewritten
## at a read; the next press that runs a point builds the rows anew
set R4 [t_ran2 p4 [list [t_m pre max] [t_m a avg]] "ASE-MEAS\npre = 1.341345e+00\na = 1.161189e+00\n"]
set st4 [t_bench2 $R4 [t_axis {1 2}] [list [t_m pre max] [t_m a min]]]
set IDX [file join $R4 campaign index.tsv]
t_wr $IDX "[join $HEAD2 \n]\n$MARK 1\nshard\trload\texit\traw\tpre\ta\nshard-0001\t1\t0\tshard-0001/bench_ase.raw\t1.341345e+00\t1.1e+00\nshard-0002\t2\t0\tshard-0002/bench_ase.raw\t-\t-\n"
set was [t_rd $IDX]
set p4a [list [lindex [t_ans ase::campaign_index_read $st4] 2] [t_ans ase::campaign_index_changed $st4] [expr {[t_rd $IDX] eq $was}]]
t_wr $MEASTXT "ASE-MEAS\npre = 1.341345e+00\na = 1.1e+00\n"
set p4 [t_ans ase::campaign_rerun ngspice $st4 $NL 0 $gkey]
check "H2181-P4 a table's file as it was written BEFORE (the second row reads - under pre and under a,\
 the count 1): reading it gives that row and that count and leaves the file byte for byte; the first\
 point run again: the table is written anew and the second row holds pre again" \
  [list $p4a [t_how $p4] [lindex [t_index $R4] 2] [lindex [t_hash $R4] end]] \
  [list [list {shard-0002 2 0 shard-0002/bench_ase.raw - -} 1 1] {done 0} \
        {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 -} "$MARK 1"]

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
