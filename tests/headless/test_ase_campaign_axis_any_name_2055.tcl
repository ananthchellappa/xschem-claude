## test_ase_campaign_axis_any_name_2055.tcl -- issue 2055: a campaign axis may carry
## any name the bench has, a column name of the table included.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_axis_any_name_2055
##
## WHAT THE USER MET. A campaign with an axis whose variable is called `exit` ran;
## `Re-run Point` was refused with `the campaign's table was run with = at its point
## 1 and the campaign has =1 there now`: the sentence of a table run with other axis
## values, and nothing had been changed. The readers of the table looked for the
## first column called `exit`, which was the axis.
## Rows A read the index file ON DISK and the points' own measurement files (both
## arms); rows D press in the windows.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name axis2055
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
## one axis per name, each over `vals`
proc t_axes {names vals} {
  set ax {}
  foreach n $names { lappend ax [list kind var name $n values $vals] }
  return [dict create enabled 1 axes $ax]
}
## a campaign run to its end in a new run directory, every measurement `v`
proc t_ran {name sweep {v 5}} {
  global SIM NL gkey MEASV MEAS2 TALLY HOLDF
  set d [t_newdir $name]
  set st [t_bench $d $sweep [t_meas vavg]]
  t_wr $MEASV $v ; catch {file delete $MEAS2} ; catch {file delete $HOLDF}
  t_ans ase::campaign_run $SIM $st $NL {} $gkey
  catch {file delete $TALLY}
  return $d
}
## the value a point's OWN measurement file holds for `vavg`, read here and not by
## the product
proc t_measfile {rundir k} {
  set t [t_rd [file join $rundir campaign [format shard-%04d $k] bench_ase.meas]]
  if {![regexp -line {^vavg = (\S+)$} $t -> v]} { return NOVALUE }
  return $v
}

if {[catch {

## ── A: THE INDEX FILE ON DISK (both arms) ───────────────────────────────────────
## A1: THE CARD'S CASE. An axis called `exit`, a campaign of two points, the first
## point run again with nothing changed.
set R1 [t_ran a1 [t_axes exit {1 2}]]
set a1before [t_index $R1]
t_wr $MEASV 9
set a1 [t_ans ase::campaign_rerun $SIM [ase::session_state $gkey] $NL 0 $gkey]
check "A1 a campaign over an axis whose variable is called exit ran (two points); nothing changed;\
 the first point run again: it runs, its row holds the new figure (the one its own measurement file\
 holds: 9), the other row is as it was (its file holds 5), and the axis column keeps its values (the\
 table before; the answer; the table after; the two points' own files)" \
  [list $a1before [t_how $a1] [t_index $R1] [t_measfile $R1 1] [t_measfile $R1 2]] \
  [list {{shard exit exit raw vavg} {shard-0001 1 0 shard-0001/bench_ase.raw 5} {shard-0002 2 0 shard-0002/bench_ase.raw 5}} \
        {done 0} \
        {{shard exit exit raw vavg} {shard-0001 1 0 shard-0001/bench_ase.raw 9} {shard-0002 2 0 shard-0002/bench_ase.raw 5}} 9 5]

## A2: THE REFUSAL THAT IS TRUE STILL REFUSES, AND NAMES THE AXIS. The axis values
## changed since the table ran: refused before anything is written or run, with the
## values of the axis called `exit`.
set was2 [t_rd [file join $R1 campaign index.tsv]]
catch {file delete $TALLY}
set st [t_bench $R1 [t_axes exit {50 60}] [t_meas vavg]]
set a2 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "A2 the same table, the axis called exit given other values since: Re-run Point is refused in\
 the words of issue 1985, which name the axis and both values; the table on disk as it was, no deck\
 handed over" \
  [list [string match "RAISED:ase: the campaign's table was run with exit=1 at its point 1 and the campaign has exit=50 there now,*" $a2] \
        [expr {[t_rd [file join $R1 campaign index.tsv]] eq $was2}] [t_points]] {1 1 0}
set st [t_bench $R1 [t_axes rload {1 2}] [t_meas vavg]]
set a2b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "A2b ...and the axis renamed since (exit then, rload now): refused as a table run over another\
 axis, both named" \
  [string match "RAISED:ase: the campaign's table was run over exit and the campaign is over rload now,*" $a2b] 1

## A3: TWO AXES, ONE OF THEM CALLED `exit`, FIRST AND LAST. Four points; the third run again.
foreach {tag names} {first {exit rload} last {rload exit}} {
  set R3 [t_ran a3$tag [t_axes $names {1 2}]]
  t_wr $MEASV 9
  set a3 [t_ans ase::campaign_rerun $SIM [ase::session_state $gkey] $NL 2 $gkey]
  check "A3 ($tag) two axes, [join $names { and }], four points; the third point run again: it runs, its\
 row holds the new figure and the other three theirs, every axis value in its place" \
    [list [t_how $a3] [t_index $R3]] \
    [list {done 0} [list [concat shard $names {exit raw vavg}] \
       {shard-0001 1 1 0 shard-0001/bench_ase.raw 5} {shard-0002 1 2 0 shard-0002/bench_ase.raw 5} \
       {shard-0003 2 1 0 shard-0003/bench_ase.raw 9} {shard-0004 2 2 0 shard-0004/bench_ase.raw 5}]]
}

## A4: A POINT THAT DID NOT START AND A POINT STOPPED WHILE IT RAN STAY SO over an axis
## called `exit` (the table as a failed start and an orderly stop leave it).
set STOP3 "# stopped while it ran (shown as not run): shard-0003"
set R4 [t_ran a4 [t_axes exit {1 2 3}]]
set rows4 [t_index $R4]
set txt "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\n$STOP3\n"
append txt "[join [lindex $rows4 0] \t]\n[join [lindex $rows4 1] \t]\n"
append txt "[join {shard-0002 2 -1 - -} \t]\n[join {shard-0003 3 - - -} \t]\n"
t_wr [file join $R4 campaign index.tsv] $txt
set a4 [t_ans ase::campaign_rerun $SIM [ase::session_state $gkey] $NL 0 $gkey]
check "A4 a table over the axis exit whose second point did not start (-1, no results file) and whose\
 third was stopped while it ran; the first point run again: the second row still reads -1 and no\
 results file, the third -, and the third is still named as stopped" \
  [list [t_how $a4] [lrange [t_index $R4] 2 3] [t_stopline $R4]] \
  [list {done 0} {{shard-0002 2 -1 - -} {shard-0003 3 - - -}} [list $STOP3]]

## A5: A STOP WHILE THE FIRST POINT RUNS, over an axis called `exit`: the row of the
## stopped point keeps its axis value, reads `-` from the exit code on, and is named.
set R5 [t_newdir a5]
set st [t_bench $R5 [t_axes exit {7 8}] [t_meas vavg]]
t_wr $MEASV 5 ; t_wr $HOLDF 1 ; catch {file delete $TALLY}
t_when_point { global gkey R5 ; ase::campaign_stop $gkey ; ase::campaign_stop_note ; return [list [lindex [t_index $R5] 1] [t_stopline $R5]] }
set a5 [t_ans ase::campaign_run $SIM $st $NL {} $gkey]
catch {file delete $HOLDF}
check "A5 a campaign over the axis exit (values 7 and 8) stopped while its first point runs: the table\
 as the stop writes it at once keeps the point's axis value 7 and reads - from the exit code on, and\
 names the point as stopped; so does the table the campaign leaves" \
  [list $::t_pressed [lindex [t_index $R5] 1] [t_stopline $R5]] \
  [list [list {shard-0001 7 - - -} [list "# stopped while it ran (shown as not run): shard-0001"]] \
        {shard-0001 7 - - -} [list "# stopped while it ran (shown as not run): shard-0001"]]

## A6: THE FAMILY. Names that are words of the language or of the table, or carry a
## blank, a bracket, a dollar sign, a dot, a dash, a hash: each a campaign of two
## points, the first run again. (Of these only `exit` failed before this issue; the
## others are held here so that the cure of one does not cost another.)
set bad {}
set k 0
foreach nm {raw shard set list name point {a b} {x[1]} {$v} a.b - {#x} EXIT} {
  incr k
  set R6 [t_ran a6_$k [t_axes [list $nm] {1 2}]]
  t_wr $MEASV 9
  set a6 [t_ans ase::campaign_rerun $SIM [ase::session_state $gkey] $NL 0 $gkey]
  set exp [list [list shard $nm exit raw vavg] {shard-0001 1 0 shard-0001/bench_ase.raw 9} {shard-0002 2 0 shard-0002/bench_ase.raw 5}]
  if {[t_how $a6] ne {done 0} || [t_index $R6] ne $exp} { lappend bad [list $nm [t_how $a6] [t_index $R6]] }
}
check "A6 an axis called raw, shard, set, list, name, point, a name with a blank, a bracket, a dollar\
 sign, a dot, a dash, a hash, EXIT: for each the first of two points run again runs and the other row\
 is as it was (the names that did not)" $bad {}

## A7: A MEASUREMENT CALLED LIKE A COLUMN (`exit`, `raw`) stands behind the table's own
## columns and does not move them.
set R7 [t_newdir a7]
set st [t_bench $R7 [t_axes exit {1 2}] [t_meas {exit raw}]]
t_wr $MEASV 5 ; catch {file delete $HOLDF}
t_ans ase::campaign_run $SIM $st $NL {} $gkey
catch {file delete $TALLY}
set a7 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "A7 an axis called exit AND measurements called exit and raw: the first point run again runs, and\
 both rows keep their exit codes and results files" \
  [list [t_how $a7] [lindex [t_index $R7] 0] [lrange [lindex [t_index $R7] 1] 0 3] [lrange [lindex [t_index $R7] 2] 0 3]] \
  [list {done 0} {shard exit exit raw exit raw} {shard-0001 1 0 shard-0001/bench_ase.raw} {shard-0002 2 0 shard-0002/bench_ase.raw}]

## A8: A TABLE WRITTEN BEFORE THIS CHANGE over an axis called `exit` is the same text
## (the file's shape did not change): it takes the re-run as A1's does.
set R8 [t_newdir a8]
set st [t_bench $R8 [t_axes exit {1 2}] [t_meas vavg]]
t_wr $MEASV 5
t_ans ase::campaign_run $SIM $st $NL {} $gkey
catch {file delete $TALLY}
check "A8 the table of a campaign over the axis exit, as the file is written: the two comment lines,\
 the header, a row per point (the shape it had before this issue)" \
  [t_rd [file join $R8 campaign index.tsv]] \
  "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\nshard\texit\texit\traw\tvavg\nshard-0001\t1\t0\tshard-0001/bench_ase.raw\t5\nshard-0002\t2\t0\tshard-0002/bench_ase.raw\t5\n"

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: D1 D2 Re-run Point pressed in Campaign Results of a campaign over the axis exit: the rows as the table shows them, the line above the table, the status (no DISPLAY)"
} else {
  set GRUN [t_ran grun [t_axes exit {1 2}]]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set RES $gtop.campres
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  proc t_stat {} { global gtop ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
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
  check "D1 Campaign Results of a campaign of two points over the axis exit: both rows with the axis\
 value, the exit code and the results file, and the line above the table counts 2 of 2 points run" \
    [list [t_tvrow 0] [t_tvrow 1] [t_line]] \
    [list {shard-0001 1 0 shard-0001/bench_ase.raw 5} {shard-0002 2 0 shard-0002/bench_ase.raw 5} \
          "The run written WHEN: 2 of 2 points ran, 0 failed."]
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  t_wr $MEASV 9 ; catch {file delete $TALLY}
  set d2 [t_ans ase::ui::campres_rerun $gkey] ; update
  check "D2 the first row, Re-run Point: the point runs (one deck handed over), the first row shows its\
 new figure and the second is as it was, the line above the table counts 2 of 2, the status reads\
 Ready on green, nothing was raised" \
    [list [t_how $d2] [t_points] [t_tvrow 0] [t_tvrow 1] [t_line] [t_stat] $::t_bg] \
    [list {done 0} 1 {shard-0001 1 0 shard-0001/bench_ase.raw 9} {shard-0002 2 0 shard-0002/bench_ase.raw 5} \
          "The run written WHEN: 2 of 2 points ran, 0 failed." {{Status: Ready} Green} {}]
  catch {destroy $RES}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
