## test_ase_campaign_meas_meaning_2056.tcl -- issue 2056: the campaign's table keeps a
## value under a measurement's name only when the name means what it meant when the
## point ran.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_meas_meaning_2056
##
## WHAT THE USER MET (issue 2017, Limits and Open 4). A campaign ran with a
## measurement. The measurement was renamed and a new one given its name (or its
## definition changed under the name), and `Re-run Point` pressed on one row: a row
## that was not run again showed, under that name, the value its own run took under
## it: the EARLIER measurement's value under the new meaning, and nothing marked it.
## Rows M read the index file ON DISK, and the points' own measurement and
## definition files (read here, not by the product), on both arms; rows D press in
## the windows. Rows D2 to D4 are the join with issue 2088 (item W of the same round):
## the Campaign Results of a SECOND session window on the run directory, which that
## issue paints after every point (shown, built in place, minimized), reads - under
## the changed name as the file does, and the sentence is said once per press.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name meas2056
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
## one measurement: its name, what it takes (avg, max, ...) and of which signal
proc t_m {name {kind avg} {target v(a)}} {
  return [dict create name $name kind $kind enabled 1 analysis op target $target]
}
## a campaign of two points over rload (or over `vals`) with the measurements `meas`,
## run to its end in a new run directory; every point's measurement file reads `v`
## under vavg, and under vtwo and vthree when `names` is 2 or 3
proc t_ran {name meas {v 5} {names 1} {vals {1 2}}} {
  global SIM NL gkey MEASV MEAS2 MEAS3 TALLY HOLDF
  set d [t_newdir $name]
  set st [t_bench $d [t_axis $vals] $meas]
  t_wr $MEASV $v ; catch {file delete $MEAS2} ; catch {file delete $MEAS3} ; catch {file delete $HOLDF}
  if {$names >= 2} { t_wr $MEAS2 1 }
  if {$names >= 3} { t_wr $MEAS3 1 }
  t_ans ase::campaign_run $SIM $st $NL {} $gkey
  catch {file delete $TALLY}
  return $d
}
## a measurement made of others: its name and its expression (the form's Kind
## `Expression over other measurements`)
proc t_p {name expr} { return [dict create name $name kind param enabled 1 analysis op expr $expr] }
## the line of point `k` in the table's file ON DISK, as its bytes are
proc t_fileline {rundir k} {
  foreach l [split [t_rd [file join $rundir campaign index.tsv]] "\n"] {
    if {[string match "[format shard-%04d $k]\t*" $l]} { return $l }
  }
  return NOLINE
}
proc t_pt {rundir k} { return [file join $rundir campaign [format shard-%04d $k]] }
## what a point's OWN measurement file holds for `vavg` (read here)
proc t_measfile {rundir k} {
  set t [t_rd [file join [t_pt $rundir $k] bench_ase.meas]]
  if {![regexp -line {^vavg = (\S+)$} $t -> v]} { return NOVALUE }
  return $v
}
## the lines of a point's definitions file behind its comment line (read here)
proc t_defs {rundir k} {
  set t [t_rd [file join [t_pt $rundir $k] measurements.defs]]
  if {$t eq {NOFILE}} { return NOFILE }
  return [lrange [split [string trimright $t "\n"] "\n"] 1 end]
}
## what the Command window was told, passed on as it was
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc t_said {pat} {
  set o {}
  foreach l $::t_echo { if {[string match $pat $l]} { lappend o $l } }
  return $o
}
set AVG {analysis op kind avg target v(a)}
set MAX {analysis op kind max target v(a)}
## the sentence of a press after which cells of other rows read - for a changed definition
## (CHG1M: with a cell of a measurement made of the changed one; CHG1, CHG2: with none such)
set CHG1 "ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement read - in the table: press Re-run Point on that row, or Run Campaign"
set CHG1M "ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement (and under one made of it) read - in the table: press Re-run Point on that row, or Run Campaign"
set CHG2 "ase: 2 other points of the campaign ran before a measurement's definition changed, so their cells under that measurement read - in the table: press Re-run Point on those rows, or Run Campaign"
## pure rows over the proc that judges a measurement against a point's record: a row of
## any kind, the record a point holds after it ran with `rows` (made here, not by the
## product: the name in lower case, the first row of a name, the enabled rows), and
## what the proc answers for the names of `exp` (5: the cell is shown; -: it is not)
proc t_M {name kind args} { return [dict merge [dict create name $name kind $kind enabled 1 analysis op] $args] }
proc t_A {name {sig v(x)}} { return [t_M $name avg target $sig] }
proc t_X {name {sig v(x)}} { return [t_M $name max target $sig] }
proc t_P {name expr} { return [t_M $name param expr $expr] }
proc t_rec {rows} {
  if {![llength [info commands ::ase::campaign_meas_def]]} { return NOPROC }
  set o [dict create]
  foreach r $rows {
    if {[dict exists $r enabled] && [dict get $r enabled] eq {0}} { continue }
    set n [string tolower [dict get $r name]]
    if {![dict exists $o $n]} { dict set o $n [ase::campaign_meas_def $r] }
  }
  return $o
}
proc t_judge {before after exp} {
  global SIM
  set rec [t_rec $before]
  set got {}
  foreach {n e} $exp {
    set row {}
    foreach r $after { if {[dict get $r name] eq $n} { set row $r ; break } }
    set a [t_ans ase::campaign_point_def_how $rec $row $after $SIM]
    lappend got $n [expr {$a eq {same} ? 5 : ($a in {changed absent} ? {-} : $a)}]
  }
  return $got
}
proc t_said_any {} { return [concat [t_said {*no record of what*}] [t_said {*definition changed*}]] }

if {[catch {

## ── M: THE INDEX FILE ON DISK (both arms) ───────────────────────────────────────
## M1: THE CARD'S CASE. The measurement renamed and a new one given its name; the
## first point run again.
set R1 [t_ran m1 [list [t_m vavg avg]]]
set m1defs0 [list [t_defs $R1 1] [t_defs $R1 2]]
set st [t_bench $R1 [t_axis {1 2}] [list [t_m vold avg] [t_m vavg max]]]
t_wr $MEASV 7
set m1 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M1 a campaign of two points ran with the measurement vavg (an average); vavg renamed vold and a\
 new measurement (a maximum) given the name vavg; the first point run again. Each point's folder held\
 the definition it ran with. After: the row that was run again holds its new figure under vavg; the\
 row that was not reads - under vavg, though its own measurement file still holds 5 under that name\
 (the earlier measurement's), and keeps its exit code and results file; its folder still holds the\
 definition it ran with, the first point's the new ones" \
  [list $m1defs0 [t_how $m1] [t_index $R1] [t_measfile $R1 2] [t_defs $R1 2] [t_defs $R1 1]] \
  [list [list [list [list vavg $AVG]] [list [list vavg $AVG]]] {done 0} \
        {{shard rload exit raw vold vavg} {shard-0001 1 0 shard-0001/bench_ase.raw - 7} {shard-0002 2 0 shard-0002/bench_ase.raw - -}} \
        5 [list [list vavg $AVG]] [list [list vold $AVG] [list vavg $MAX]]]

## M2: THE DEFINITION CHANGED UNDER THE SAME NAME (no name came or went).
set R2 [t_ran m2 [list [t_m vavg avg v(a)]]]
set st [t_bench $R2 [t_axis {1 2}] [list [t_m vavg avg v(b)]]]
t_wr $MEASV 7
set m2 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M2 a campaign ran with vavg, the average of one signal; vavg now takes the average of another;\
 the first point run again: its row holds the new figure, the other row reads - under vavg (its file\
 holds 5, taken of the first signal) and keeps its exit code and results file" \
  [list [t_how $m2] [lrange [t_index $R2] 1 2] [t_measfile $R2 2]] \
  [list {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw -}} 5]

## M3: UNTIL ITS POINT RUNS AGAIN. The other point run again under the new definition:
## its row holds its figure.
t_wr $MEASV 8
set m3 [t_ans ase::campaign_rerun $SIM $st $NL 1 $gkey]
check "M3 ...then the second point run again: its row holds the figure of this run (8, as its file\
 does), the first row keeps its 7" \
  [list [t_how $m3] [lrange [t_index $R2] 1 2] [t_measfile $R2 2]] \
  [list {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw 8}} 8]

## M4: THE DEFINITION SET BACK. A value is not lost, it is not shown: with the
## measurement as the point ran it the value stands again.
set R4 [t_ran m4 [list [t_m vavg avg v(a)]]]
set st [t_bench $R4 [t_axis {1 2}] [list [t_m vavg avg v(b)]]]
t_wr $MEASV 7
t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
set m4a [lindex [t_index $R4] 2]
set st [t_bench $R4 [t_axis {1 2}] [list [t_m vavg avg v(a)]]]
t_wr $MEASV 9
set m4 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M4 the definition changed (the second row reads -), then set back as the campaign ran it, the\
 first point run again: the second row shows its 5 again" \
  [list $m4a [t_how $m4] [lrange [t_index $R4] 1 2]] \
  [list {shard-0002 2 0 shard-0002/bench_ase.raw -} {done 0} \
        {{shard-0001 1 0 shard-0001/bench_ase.raw 9} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}]

## M5: WHAT IS NOT A CHANGE OF MEANING keeps the value: the name in other letters'
## case (the simulator folds names), a key that holds nothing, the keys in another
## order, the switch `enabled` written out or left out.
set R5 [t_ran m5 [list [t_m vavg avg v(a)]]]
set st [t_bench $R5 [t_axis {1 2}] [list [dict create target v(a) from {} name VAVG analysis op kind avg]]]
t_wr $MEASV 9
set m5 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M5 the same measurement written with its name in capitals, its keys in another order, one more\
 key that holds nothing and no enabled switch; the first point run again: the second row keeps its 5" \
  [list [t_how $m5] [lrange [t_index $R5] 0 2]] \
  [list {done 0} {{shard rload exit raw VAVG} {shard-0001 1 0 shard-0001/bench_ase.raw 9} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}]

## M6: A TABLE AND POINT FOLDERS WRITTEN BEFORE THIS CHANGE hold no record of what
## their measurements meant. (This row was turned with the rule: a first cut showed
## `-` for such a folder and said a sentence; one press then took every other row's
## figures out of the table's file.) Such a folder is read as it was before: the row
## that was not run again keeps its figure, on disk byte for byte, and nothing is
## said.
set R6 [t_ran m6 [list [t_m vavg avg]]]
foreach k {1 2} { file delete [file join [t_pt $R6 $k] measurements.defs] }
set m6files [lsort [glob -nocomplain -tails -directory [t_pt $R6 2] *]]
set m6read [t_ans ase::campaign_index_read [ase::session_state $gkey]]
set m6line [t_fileline $R6 2]
set st [t_bench $R6 [t_axis {1 2}] [list [t_m vavg avg]]]
t_wr $MEASV 7 ; set ::t_echo {}
set m6 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M6 a campaign folder as the code before this issue left it (no record in the points' folders:\
 the second point's folder holds its netlist, its deck's files and its results). The table read from\
 disk is as it was written. The first point run again, nothing changed: its row holds its new figure;\
 the second row's line in the table's file is byte for byte what it was (its figure 5 kept); nothing\
 is said of records or of definitions" \
  [list [expr {{measurements.defs} ni $m6files && {bench_ase.meas} in $m6files}] $m6read [t_how $m6] \
        [lrange [t_index $R6] 1 2] [expr {[t_fileline $R6 2] eq $m6line}] $m6line [t_said_any]] \
  [list 1 {{shard rload exit raw vavg} {shard-0001 1 0 shard-0001/bench_ase.raw 5} {shard-0002 2 0 shard-0002/bench_ase.raw 5}} \
        {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw 5}} 1 \
        "shard-0002\t2\t0\tshard-0002/bench_ase.raw\t5" {}]

## M7: `Run Campaign` MAKES EVERY ROW TRUE: after a change of meaning the whole
## campaign run again holds the new figure in every row, and every folder the new
## definition.
set R7 [t_ran m7 [list [t_m vavg avg v(a)]]]
set st [t_bench $R7 [t_axis {1 2}] [list [t_m vavg max v(a)]]]
t_wr $MEASV 6
t_ans ase::campaign_run $SIM $st $NL {} $gkey
check "M7 the definition changed and the campaign run again: both rows hold the new figure, both\
 folders the new definition" \
  [list [lrange [t_index $R7] 1 2] [t_defs $R7 1] [t_defs $R7 2]] \
  [list {{shard-0001 1 0 shard-0001/bench_ase.raw 6} {shard-0002 2 0 shard-0002/bench_ase.raw 6}} \
        [list [list vavg $MAX]] [list [list vavg $MAX]]]

## M8: A POINT THAT DID NOT START KEEPS WHAT ITS FOLDER HELD: the definitions there are
## still the ones its results were taken with.
set R8 [t_ran m8 [list [t_m vavg avg v(a)]]]
set S8 [t_pt $R8 1]
file attributes $S8 -permissions 0555
if {[file writable $S8]} {
  puts "skip: M8 a point whose folder cannot be written keeps the definitions its results were taken with: a read-only folder can be written here (a privileged user)"
} else {
  set st [t_bench $R8 [t_axis {1 2}] [list [t_m vavg max v(a)]]]
  set m8 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  file attributes $S8 -permissions 0755
  check "M8 the definition changed, the first point's folder read-only, the point run again: it did not\
 start; its folder holds the results and the definition of the run before, both untouched" \
    [list [t_how $m8] [t_defs $R8 1] [t_measfile $R8 1]] [list {done -1} [list [list vavg $AVG]] 5]
}
catch {file attributes $S8 -permissions 0755}

## M9: A DEFINITIONS FILE THAT DOES NOT READ AS IT WAS WRITTEN is one that says nothing:
## the row reads `-`.
set R9 [t_ran m9 [list [t_m vavg avg]]]
t_wr [file join [t_pt $R9 2] measurements.defs] "not a file of ASE-L \{\n"
set st [t_bench $R9 [t_axis {1 2}] [list [t_m vavg avg]]]
set m9 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M9 the second point's definitions file overwritten with other text, the first point run again:\
 the second row reads - under vavg and keeps its exit code and results file" \
  [list [t_how $m9] [lindex [t_index $R9] 2]] [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw -}]

## M13: THE TABLE OF AN OLD CAMPAIGN, AS THE CODE BEFORE THIS ISSUE WROTE IT (the text
## below is that file, byte for byte; the folders hold no record). The table's file
## is read ON DISK: before the press; after a press that started nothing; while the
## point runs, with the simulator held; after the point has ended. The other row's
## line is the same bytes at each of them.
set OLDTXT "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\nshard\trload\texit\traw\tvavg\tvtwo\nshard-0001\t1\t0\tshard-0001/bench_ase.raw\t5\t5\nshard-0002\t2\t0\tshard-0002/bench_ase.raw\t5\t5\n"
set OLD2 "shard-0002\t2\t0\tshard-0002/bench_ase.raw\t5\t5"
set R13 [t_ran m13 [list [t_m vavg avg] [t_m vtwo max]] 5 2]
foreach k {1 2} { catch {file delete [file join [t_pt $R13 $k] measurements.defs]} }
set IP13 [file join $R13 campaign index.tsv]
set m13was [expr {[t_rd $IP13] eq $OLDTXT}]
t_wr $IP13 $OLDTXT
set st [t_bench $R13 [t_axis {1 2}] [list [t_m vavg avg] [t_m vtwo max]]]
set S13 [t_pt $R13 1]
file attributes $S13 -permissions 0555
if {[file writable $S13]} {
  puts "skip: M13a a press that starts nothing over an old table: a read-only folder can be written here (a privileged user)"
} else {
  set ::t_echo {} ; catch {file delete $TALLY}
  set m13a [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "M13a an old campaign's table (the file's text as the code before wrote it: the campaign just\
 run with the records removed reads those very bytes), the first point's folder read-only, Re-run\
 Point on row 1: the point did not start, no deck was handed over; in the table's file the second\
 row's line is byte for byte what it was, the first row is the one of a point that did not start;\
 nothing is said of records or of definitions" \
    [list $m13was [t_how $m13a] [t_points] [expr {[t_fileline $R13 2] eq $OLD2}] [t_fileline $R13 1] [t_said_any]] \
    [list 1 {done -1} 0 1 "shard-0001\t1\t-1\t-\t-\t-" {}]
}
file attributes $S13 -permissions 0755
t_wr $MEASV 9 ; t_wr $HOLDF 1 ; set ::t_echo {} ; catch {file delete $TALLY}
t_when_point { global R13 ; return [list [t_fileline $R13 1] [t_fileline $R13 2]] }
set m13b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
catch {file delete $HOLDF}
check "M13b ...the folder writable again, Re-run Point on row 1, the simulator held. While it runs: the\
 first row reads - in the file, the second row's line is the same bytes. When the point has ended:\
 the whole file is the old text with the first row's new figures, the second row's line still the\
 same bytes; nothing is said of records or of definitions (the lines meanwhile; the answer; the file;\
 the second row; said)" \
  [list $::t_pressed [t_how $m13b] \
        [expr {[t_rd $IP13] eq [string map [list "shard-0001\t1\t0\tshard-0001/bench_ase.raw\t5\t5" "shard-0001\t1\t0\tshard-0001/bench_ase.raw\t9\t9"] $OLDTXT]}] \
        [expr {[t_fileline $R13 2] eq $OLD2}] [t_said_any]] \
  [list [list "shard-0001\t1\t-\t-\t-\t-" $OLD2] {done 0} 1 1 {}]

## M14: A PRESS THAT STARTS NOTHING LEAVES THE OTHER ROWS AS THE FILE HELD THEM, whatever
## the folders hold: here they hold their records and the definition was changed
## since. Nothing ran, so nothing is judged anew and nothing is said. The press that
## does start then shows `-`, with the sentence once.
set R14 [t_ran m14 [list [t_m vavg avg]]]
set L14 [t_fileline $R14 2]
set st [t_bench $R14 [t_axis {1 2}] [list [t_m vavg max]]]
set S14 [t_pt $R14 1]
file attributes $S14 -permissions 0555
if {[file writable $S14]} {
  puts "skip: M14 a press that starts nothing after a definition changed: a read-only folder can be written here (a privileged user)"
} else {
  set ::t_echo {}
  set m14a [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  set m14aline [expr {[t_fileline $R14 2] eq $L14}]
  set m14asaid [t_said_any]
  file attributes $S14 -permissions 0755
  t_wr $MEASV 7 ; set ::t_echo {}
  set m14b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "M14 a campaign of this code (records in the folders), the definition of vavg changed, the first\
 point's folder read-only, Re-run Point on row 1: it did not start, and the second row's line in the\
 table's file is byte for byte what it was (5), nothing said. The folder made writable, the press\
 again: the point runs, the second row reads - under vavg, and the Command window is told once why\
 and what to press (no word about a measurement made of another: there is none)" \
    [list [t_how $m14a] $m14aline $L14 $m14asaid [t_how $m14b] [lrange [t_index $R14] 1 2] [t_said_any]] \
    [list {done -1} 1 "shard-0002\t2\t0\tshard-0002/bench_ase.raw\t5" {} {done 0} \
          {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw -}} [list $CHG1]]
}
catch {file attributes $S14 -permissions 0755}

## M15: A MEASUREMENT MADE OF ANOTHER (Kind `Expression over other measurements`: vtwo =
## 2*vavg). Its own row does not change when vavg is given another meaning; its
## earlier value stood beside the `-` of vavg.
set R15 [t_ran m15 [list [t_m vavg avg] [t_p vtwo {2*vavg}]] 5 2]
set st [t_bench $R15 [t_axis {1 2}] [list [t_m vavg max] [t_p vtwo {2*vavg}]]]
t_wr $MEASV 7 ; set ::t_echo {}
set m15 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M15 vavg an average and vtwo = 2*vavg; the campaign ran; vavg made a maximum; the first point\
 run again: its row holds its new figures; the second row reads - under vavg AND under vtwo (its own\
 files still hold 5 under both, and its record says vtwo = 2*vavg as today), and keeps its exit code\
 and results file; the sentence once, with its words about a measurement made of the changed one" \
  [list [t_how $m15] [lrange [t_index $R15] 1 2] [t_measfile $R15 2] [lindex [t_defs $R15 2] 1] [t_said_any]] \
  [list {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw 7 7} {shard-0002 2 0 shard-0002/bench_ase.raw - -}} 5 \
        {vtwo {analysis op expr 2*vavg kind param}} [list $CHG1M]]

## M16: THREE MEASUREMENTS AND A SWAP OF TWO: vavg an average, vtwo a maximum, vthree =
## 2*vavg; vavg and vtwo change places.
set R16 [t_ran m16 [list [t_m vavg avg] [t_m vtwo max] [t_p vthree {2*vavg}]] 5 3]
set st [t_bench $R16 [t_axis {1 2}] [list [t_m vavg max] [t_m vtwo avg] [t_p vthree {2*vavg}]]]
t_wr $MEASV 7
set m16 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M16 vavg and vtwo swapped (each got the other's definition), vthree = 2*vavg untouched; the first\
 point run again: the second row reads - under all three" \
  [list [t_how $m16] [lindex [t_index $R16] 2]] [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw - - -}]

## M17: A CHAIN: vtwo = 2*vavg, vthree = vtwo + 1; vavg is given another meaning.
set R17 [t_ran m17 [list [t_m vavg avg] [t_p vtwo {2*vavg}] [t_p vthree {vtwo + 1}]] 5 3]
set st [t_bench $R17 [t_axis {1 2}] [list [t_m vavg max] [t_p vtwo {2*vavg}] [t_p vthree {vtwo + 1}]]]
t_wr $MEASV 7
set m17 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M17 vtwo = 2*vavg and vthree = vtwo + 1; vavg made a maximum; the first point run again: the\
 second row reads - under vavg, under vtwo and under vthree" \
  [list [t_how $m17] [lindex [t_index $R17] 2]] [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw - - -}]

## M17b: WHAT A MEASUREMENT MADE OF ANOTHER KEEPS, AND WHAT IT DOES NOT. A change of a
## measurement it does not name leaves its value; the measurement it names taken
## away leaves no meaning to stand under.
set R17b [t_ran m17b [list [t_m vavg avg] [t_m vtwo max] [t_p vthree {2*vavg}]] 5 3]
set st [t_bench $R17b [t_axis {1 2}] [list [t_m vavg avg] [t_m vtwo min] [t_p vthree {2*vavg}]]]
t_wr $MEASV 7
t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
set m17b1 [lindex [t_index $R17b] 2]
set st [t_bench $R17b [t_axis {1 2}] [list [t_m vtwo min] [t_p vthree {2*vavg}]]]
t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
check "M17b vthree = 2*vavg beside vavg and vtwo; vtwo (which vthree does not name) made a minimum, the\
 first point run again: the second row keeps vavg and vthree and reads - under vtwo. Then vavg removed\
 (vthree still says 2*vavg), the first point run again: the second row reads - under vthree too" \
  [list $m17b1 [lrange [t_index $R17b] 0 0] [lindex [t_index $R17b] 2]] \
  [list {shard-0002 2 0 shard-0002/bench_ase.raw 5 - 5} {{shard rload exit raw vtwo vthree}} {shard-0002 2 0 shard-0002/bench_ase.raw - -}]

## M18: THE SENTENCE: ONCE PER PRESS, with how many points; the cure followed in a row;
## none at a press after which no such cell is in the table.
set R18 [t_ran m18 [list [t_m vavg avg]] 5 1 {1 2 3}]
set st [t_bench $R18 [t_axis {1 2 3}] [list [t_m vavg max]]]
t_wr $MEASV 7 ; set ::t_echo {}
t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
set m18a [t_said_any]
set ::t_echo {}
t_ans ase::campaign_rerun $SIM $st $NL 1 $gkey
set m18b [list [lindex [t_index $R18] 2] [t_said_any]]
set ::t_echo {}
t_ans ase::campaign_rerun $SIM $st $NL 2 $gkey
set m18c [list [lrange [t_index $R18] 1 3] [t_said_any]]
set ::t_echo {}
t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
check "M18 three points ran with vavg an average; vavg made a maximum. Re-run Point on row 1: one line,\
 for the 2 other points. The cure followed, Re-run Point on row 2: that row holds its figure, one\
 line, for the 1 other point. Re-run Point on row 3: every row holds a figure, nothing said. A press\
 more with nothing changed: nothing said" \
  [list $m18a $m18b $m18c [t_said_any]] \
  [list [list $CHG2] [list {shard-0002 2 0 shard-0002/bench_ase.raw 7} [list $CHG1]] \
        [list {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw 7} {shard-0003 3 0 shard-0003/bench_ase.raw 7}} {}] {}]

## M19: ONE BUILD OF THE TABLE JUDGES A MEASUREMENT ONCE. 24 Expressions, each made of the
## two before it, over two measurements: the judgements are COUNTED (the product's own
## count; on a code without it, the entries into the proc that judges, cut short at a
## thousand), never timed. No more of them than measurements times points.
set rows19 [list [t_M s0 avg target v(x)] [t_M s1 max target v(y)] [t_P g0 s0+1] [t_P g1 s1+g0]]
for {set k 2} {$k < 24} {incr k} { lappend rows19 [t_P g$k "g[expr {$k - 1}]+g[expr {$k - 2}]"] }
set rec19 [t_rec $rows19]
set ::t_n 0
proc t_count {args} { if {[incr ::t_n] > 1000} { error "more than a thousand judgements" } }
set JV ::ase::campaign_def_judged
set traced [expr {![info exists $JV]}]
set a19 {} ; set n19 NOPROC ; set rc19 NOPROC
if {[llength [info commands ::ase::campaign_point_def_how]]} {
  if {$traced} { trace add execution ::ase::campaign_point_def_how enter t_count } else { set $JV 0 }
  set rc19 [catch { foreach pt {1 2} { foreach r $rows19 { lappend a19 [ase::campaign_point_def_how $rec19 $r $rows19 $SIM] } } } e19]
  if {$traced} { trace remove execution ::ase::campaign_point_def_how enter t_count ; set n19 $::t_n } else { set n19 [set $JV] }
}
check "M19 26 measurements, 24 of them Expressions each made of the two before it, asked for two points\
 as a table asks: every one answers same, and the judgements counted are no more than measurements\
 times points (asked without a raise; the answers; within the bound)" \
  [list $rc19 [lsort -unique $a19] [expr {$n19 ne {NOPROC} && $n19 <= [llength $rows19] * 2}]] {0 same 1}
if {!$traced} {
  ## ...and through the product: a campaign of two points with those measurements, then
  ## Re-run Point (the table built at the start, at the end, and asked for the sentence)
  set R19 [t_newdir m19]
  set st [t_bench $R19 [t_axis {1 2}] $rows19]
  t_wr $MEASV 5 ; catch {file delete $HOLDF}
  t_ans ase::campaign_run $SIM $st $NL {} $gkey
  set $JV 0
  set m19 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "M19b ...and a campaign of two points with them, Re-run Point on row 1: it runs, and the whole\
 press judged no more than measurements times points" \
    [list [t_how $m19] [expr {[set $JV] <= [llength $rows19] * 2}]] {{done 0} 1}
}

## M20: A RESAMPLE ROW PUT IN FRONT OF A SPECTRUM. The spectrum (vtwo, an FFT) and the row
## on it (vthree, a maximum on vtwo) name no Resample row, yet read what it sets; the
## product's own caution on an FFT sends the designer to add one. The rows not run
## again kept the earlier figure.
set R20 [t_ran m20 [list [t_M vtwo fft target v(a)] [t_M vthree max target mag(v(a)) on vtwo]] 5 3]
set st [t_bench $R20 [t_axis {1 2}] [list [t_M vavg linearize] [t_M vtwo fft target v(a)] [t_M vthree max target mag(v(a)) on vtwo]]]
t_wr $MEASV 7 ; set ::t_echo {}
set m20 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "M20 vtwo an FFT and vthree a maximum on vtwo; the campaign ran; a Resample row (vavg) put in front\
 of them; the first point run again: the second row reads - under the Resample row (its run never took\
 it), under the FFT and under the row on it, and keeps its exit code and results file; the sentence\
 once, with its words about a measurement made of another" \
  [list [t_how $m20] [lindex [t_index $R20] 0] [lindex [t_index $R20] 2] [t_said_any]] \
  [list {done 0} {shard rload exit raw vavg vtwo vthree} {shard-0002 2 0 shard-0002/bench_ase.raw - - -} [list $CHG1M]]

## N1: THE FOLLOWER OF NAMES, 35 CASES (the second reader's, as pure rows: the record a
## point ran with, today's rows, the answer for each name: 5 the cell is shown, - it is
## not). Cases 05, 06 and 07 TURNED when the exclusion of v( ) and i( ) was taken back
## out: the simulator reads `v(a)` as the vector called `a`, and a measurement's result
## is one, so a row that reads `v(a)` behind a measurement `a` is made of it. Where the
## name is a net's all the same, the dash is one too many: a dash more is right there,
## a figure of the old meaning never is. Case 10 follows too (`sin` in front of a
## bracket). Only a row's Kind, Analysis and handle name no measurement (case 24).
set N1 [list \
  "01 c=2*a, a from average to maximum" [list [t_A a] [t_P c 2*a]] [list [t_X a] [t_P c 2*a]] {a - c -} \
  "02 a chain d=c+1" [list [t_A a] [t_P c 2*a] [t_P d c+1]] [list [t_X a] [t_P c 2*a] [t_P d c+1]] {a - c - d -} \
  "03 b, which c does not name, changed" [list [t_A a] [t_X b v(y)] [t_P c 2*a]] [list [t_A a] [t_M b min target v(y)] [t_P c 2*a]] {a 5 b - c 5} \
  "04 a and b swapped, c=2*a" [list [t_A a] [t_X b] [t_P c 2*a]] [list [t_X a] [t_A b] [t_P c 2*a]] {a - b - c -} \
  "05 g = max v(a) beside a measurement a (a dash more is right; a figure of the old meaning never)" [list [t_A a] [t_X g v(a)]] [list [t_X a] [t_X g v(a)]] {a - g -} \
  "06 out and v(out) (a dash more is right; a figure of the old meaning never)" [list [t_A out] [t_X g v(out)]] [list [t_X out] [t_X g v(out)]] {out - g -} \
  "07 i and i(vdd) (a dash more is right; a figure of the old meaning never)" [list [t_A i] [t_A cur i(vdd)]] [list [t_X i] [t_A cur i(vdd)]] {i - cur -} \
  "08 e and the number 1e3" [list [t_A e] [t_P k2 1e3*2]] [list [t_X e] [t_P k2 1e3*2]] {e - k2 5} \
  "09 m and 2m, k and 1k" [list [t_A m] [t_A k v(y)] [t_P r 2m+1k]] [list [t_X m] [t_X k v(y)] [t_P r 2m+1k]] {m - k - r 5} \
  "10 sin, a measurement, and sin( ) the function" [list [t_A sin] [t_A q v(y)] [t_P s2 sin(q)]] [list [t_X sin] [t_A q v(y)] [t_P s2 sin(q)]] {sin - q 5 s2 -} \
  "11 the name in other case: c=2*A" [list [t_A a] [t_P c 2*A]] [list [t_X a] [t_P c 2*A]] {a - c -} \
  "12 the measurement written A, c=2*a" [list [t_A A] [t_P c 2*a]] [list [t_X A] [t_P c 2*a]] {A - c -} \
  "13 a inside a2: c=2*a2, a changed" [list [t_A a] [t_X a2 v(y)] [t_P c 2*a2]] [list [t_X a] [t_X a2 v(y)] [t_P c 2*a2]] {a - a2 5 c 5} \
  "14 gain inside gain_db" [list [t_A gain] [t_X gain_db v(y)] [t_P c gain_db+1]] [list [t_X gain] [t_X gain_db v(y)] [t_P c gain_db+1]] {gain - gain_db 5 c 5} \
  "15 a2 changed, c=2*a2" [list [t_A a] [t_X a2 v(y)] [t_P c 2*a2]] [list [t_A a] [t_M a2 min target v(y)] [t_P c 2*a2]] {a 5 a2 - c -} \
  "16 one that names itself: c=c+1, a changed" [list [t_A a] [t_P c c+1]] [list [t_X a] [t_P c c+1]] {a - c 5} \
  "17 two that name each other and a" [list [t_A a] [t_P c d+a] [t_P d c+1]] [list [t_X a] [t_P c d+a] [t_P d c+1]] {a - c - d -} \
  "18 two that name each other, b changed" [list [t_A a] [t_X b v(y)] [t_P c d+a] [t_P d c+1]] [list [t_A a] [t_M b min target v(y)] [t_P c d+a] [t_P d c+1]] {a 5 b - c 5 d 5} \
  "19 the named one removed" [list [t_A a] [t_P c 2*a]] [list [t_P c 2*a]] {c -} \
  "20 the named one renamed" [list [t_A a] [t_P c 2*a]] [list [t_A a9] [t_P c 2*a]] {c -} \
  "21 the named one switched off" [list [t_A a] [t_P c 2*a]] [list [dict merge [t_A a] {enabled 0}] [t_P c 2*a]] {c -} \
  "22 a find over another's vector" [list [t_M ph cphase target v(out)] [t_M g find target vdb(out) when ph value -180]] [list [t_M ph cphase target v(o2)] [t_M g find target vdb(out) when ph value -180]] {g -} \
  "23 one of another analysis" [list [t_A a] [dict merge [t_P c 2*a] {analysis ac}]] [list [t_X a] [dict merge [t_P c 2*a] {analysis ac}]] {a - c -} \
  "24 a measurement called max beside a row of Kind Maximum" [list [t_A max] [t_X p v(y)]] [list [t_M max min target v(x)] [t_X p v(y)]] {max - p 5} \
  "25 with the plot's name: c=2*tran1.a" [list [t_A a] [t_P c 2*tran1.a]] [list [t_X a] [t_P c 2*tran1.a]] {a - c -} \
  "26 c listed before a (issue 2181: a measurement behind the row is not what it read; the row keeps its figure)" [list [t_P c 2*a] [t_A a]] [list [t_P c 2*a] [t_X a]] {c 5 a -} \
  "27 the middle of a chain changed" [list [t_A a] [t_P c 2*a] [t_P d c+1]] [list [t_A a] [t_P c 3*a] [t_P d c+1]] {a 5 c - d -} \
  "28 braces in the expression" [list [t_A a] [t_P c "{2*a}"]] [list [t_X a] [t_P c "{2*a}"]] {a - c -} \
  "29 a newline in the expression" [list [t_A a] [t_P c "2*\na"]] [list [t_X a] [t_P c "2*\na"]] {a - c -} \
  "30 a newline and an open brace" [list [t_A a] [t_P c "2*\{\na"]] [list [t_X a] [t_P c "2*\{\na"]] {a - c -} \
  "31 a tab and a backslash" [list [t_A a] [t_P c "2*\ta\\"]] [list [t_X a] [t_P c "2*\ta\\"]] {a - c -} \
  "32 a dollar and brackets" [list [t_A a] [t_P c {$a+[a]}]] [list [t_X a] [t_P c {$a+[a]}]] {a - c -} \
  "33 only enabled written otherwise in the named one" [list [t_A a] [t_P c 2*a]] [list [dict remove [t_A a] enabled] [t_P c 2*a]] {a 5 c 5} \
  "34 a digit in the name: 2*x1 over x1" [list [t_A x1] [t_P c 2*x1]] [list [t_X x1] [t_P c 2*x1]] {x1 - c -} \
  "35 a chain of six" [list [t_A a] [t_P b1 a+1] [t_P b2 b1+1] [t_P b3 b2+1] [t_P b4 b3+1] [t_P b5 b4+1]] [list [t_X a] [t_P b1 a+1] [t_P b2 b1+1] [t_P b3 b2+1] [t_P b4 b3+1] [t_P b5 b4+1]] {a - b1 - b5 -}]
set n1bad {}
foreach {tag before after exp} $N1 {
  set got [t_judge $before $after $exp]
  if {$got ne $exp} { lappend n1bad "[lindex $tag 0]: $got (want $exp)" }
}
check "N1 the follower of names, 35 cases, each asked of the proc that judges: a cell is shown only when\
 nothing it is made of changed; a name inside v( ) or i( ) is followed; a row's Kind, Analysis or\
 handle name no measurement; a tab or a newline beside a brace or a backslash hides no name (the\
 cases that answer otherwise)" $n1bad {}

## N2: WHERE A NAME CAN STAND, AND WHERE IT CANNOT. One called tran1 beside a row of the
## analysis tran1 costs it nothing. A measurement called like the net the others
## measure is followed by the rows BEHIND it (a dash more is right there, a figure of
## the old meaning never is), and NOT by the rows in front of it (the first part
## TURNED with issue 2181: the measurement vbg stands last, so a and b in front of it
## read the net, and their figures and those of c and d made of them stand when its
## meaning changes; test_ase_rerun_front_row_keeps_2181 has the rows). And the cases
## that must follow.
set fa [t_M a avg analysis tran id tran1 target v(vbg)] ; set fb [t_M b max analysis tran id tran1 target v(vbg)]
set fc [t_M c param analysis tran id tran1 expr 2*a] ; set fd [t_M d param analysis tran id tran1 expr c+1]
check "N2 a = average, b = maximum of v(vbg), c = 2*a, d = c+1 and BEHIND them one called vbg (a minimum of\
 v(vbg)); vbg made a maximum: a and b stand in front of it and read the net, so they keep their figures,\
 and so do c and d, which follow a; put in FRONT of them, vbg is followed by a and b. A measurement\
 called tran1, changed, beside a row of the analysis tran1: that row keeps its figure. Followed: c = a +\
 v(a) when the measurement a changes; c = 2*a; a find over a measurement's vector" \
  [list [t_judge [list $fa $fb $fc $fd [t_M vbg min analysis tran id tran1 target v(vbg)]] \
                 [list $fa $fb $fc $fd [t_M vbg max analysis tran id tran1 target v(vbg)]] {a 5 b 5 c 5 d 5 vbg -}] \
        [t_judge [list [t_M vbg min analysis tran id tran1 target v(vbg)] $fa $fb $fc $fd] \
                 [list [t_M vbg max analysis tran id tran1 target v(vbg)] $fa $fb $fc $fd] {a - b - c - d - vbg -}] \
        [t_judge [list [t_M tran1 avg analysis tran id tran1 target v(x)] [t_M p max analysis tran id tran1 target v(y)]] \
                 [list [t_M tran1 min analysis tran id tran1 target v(x)] [t_M p max analysis tran id tran1 target v(y)]] {tran1 - p 5}] \
        [t_judge [list [t_A a] [t_P c a+v(a)]] [list [t_X a] [t_P c a+v(a)]] {a - c -}] \
        [t_judge [list [t_A a] [t_P c 2*a]] [list [t_X a] [t_P c 2*a]] {c -}] \
        [t_judge [list [t_M ph cphase target v(out)] [t_M g find target vdb(out) when ph value -180]] \
                 [list [t_M ph cphase target v(o2)] [t_M g find target vdb(out) when ph value -180]] {g -}]] \
  {{a 5 b 5 c 5 d 5 vbg -} {a - b - c - d - vbg -} {tran1 - p 5} {a - c -} {c -} {g -}}

## N4: AN EXPRESSION THAT READS A MEASUREMENT THROUGH v( ). The simulator reads `v(a)` as
## the vector called `a`, and the measurement `a` in front of the row is one: d =
## 2*v(a) is made of the measurement a. (With v( ) left out of the follower the row not
## run again kept twice the old meaning of a.)
check "N4 d = 2*v(a) behind a measurement a, a from average to maximum: d is not the same. e = 2*v(vbg)\
 behind a measurement called vbg (a minimum of v(vbg)), vbg made a maximum: e is not the same. A row\
 that reads i(a) behind a measurement a: not the same" \
  [list [t_judge [list [t_A a] [t_P d 2*v(a)]] [list [t_X a] [t_P d 2*v(a)]] {a - d -}] \
        [t_judge [list [t_M vbg min target v(vbg)] [t_P e 2*v(vbg)]] [list [t_M vbg max target v(vbg)] [t_P e 2*v(vbg)]] {vbg - e -}] \
        [t_judge [list [t_A a] [t_P d 2*i(a)]] [list [t_X a] [t_P d 2*i(a)]] {a - d -}]] \
  {{a - d -} {vbg - e -} {a - d -}}
## ...and through the product: vavg an average, vtwo = 2*v(vavg); vavg made a maximum;
## the first point run again.
set R24 [t_ran m24 [list [t_m vavg avg] [t_p vtwo {2*v(vavg)}]] 5 2]
set st [t_bench $R24 [t_axis {1 2}] [list [t_m vavg max] [t_p vtwo {2*v(vavg)}]]]
t_wr $MEASV 7 ; set ::t_echo {}
set m24 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
check "N4b vavg an average and vtwo = 2*v(vavg); the campaign ran; vavg made a maximum; the first point\
 run again: the second row reads - under vavg AND under vtwo (its file still holds 5 under vtwo, twice\
 the old meaning's figure of the stand-in), and the sentence is said once with its words about a\
 measurement made of the changed one" \
  [list [t_how $m24] [lindex [t_index $R24] 2] [t_said_any]] \
  [list {done 0} {shard-0002 2 0 shard-0002/bench_ase.raw - -} [list $CHG1M]]

## N3: THE RESAMPLE ROWS IN FRONT OF A SPECTRUM, asked of the proc: lin a Resample row, f
## an FFT, m a find on f; h1, h2 two Fourier rows, e = h2*100.
set lin [t_M lin linearize analysis tran id tran1 np 1024] ; set ff [t_M f fft analysis tran id tran1 target v(out)]
set fm [t_M m find analysis tran id tran1 target mag(v(out)) at 1e6 on f]
set h1 [t_M h1 fourier analysis tran id tran1 fund 1e6 target v(out)] ; set h2 [t_M h2 fourier analysis tran id tran1 fund 1e6 target v(o2)]
set he [t_M e param analysis tran id tran1 expr h2*100]
check "N3 the Resample row's points changed: the FFT behind it and the row on the FFT are not the same;\
 the Resample row removed: not the same; one put in front where there was none: not the same; one\
 put BEHIND the FFT: the same; the one in front moved behind: not the same; nothing changed: the\
 same; the FFT's own signal changed: the row on it is not the same; of two Fourier rows the first\
 removed: the second and e = h2*100 are the same" \
  [list [t_judge [list $lin $ff $fm] [list [dict merge $lin {np 2048}] $ff $fm] {f - m -}] \
        [t_judge [list $lin $ff $fm] [list $ff $fm] {f - m -}] \
        [t_judge [list $ff $fm] [list $lin $ff $fm] {f - m -}] \
        [t_judge [list $ff $fm] [list $ff $fm $lin] {f 5 m 5}] \
        [t_judge [list $lin $ff $fm] [list $ff $lin $fm] {f - m -}] \
        [t_judge [list $lin $ff $fm] [list $lin $ff $fm] {lin 5 f 5 m 5}] \
        [t_judge [list $ff $fm] [list [dict merge $ff {target v(o2)}] $fm] {m -}] \
        [t_judge [list $h1 $h2 $he] [list $h2 $he] {h2 5 e 5}]] \
  {{f - m -} {f - m -} {f - m -} {f 5 m 5} {f - m -} {lin 5 f 5 m 5} {m -} {h2 5 e 5}}

## M12: TWO MEASUREMENTS OF ONE NAME (a state written by hand: the Measurements form
## refuses the second). The simulator runs the first row of a name; the second row's
## column showed the first one's value under its own meaning.
set R12 [t_newdir m12]
set st [t_bench $R12 [t_axis {1 2}] [list [t_m vavg avg] [t_m vavg max]]]
t_wr $MEASV 5 ; catch {file delete $HOLDF}
t_ans ase::campaign_run $SIM $st $NL {} $gkey
catch {file delete $TALLY}
check "M12 a campaign with two measurements both called vavg, an average first and a maximum second:\
 the first column holds the value (the simulator ran the first row of the name), the second reads -" \
  [t_index $R12] \
  {{shard rload exit raw vavg vavg} {shard-0001 1 0 shard-0001/bench_ase.raw 5 -} {shard-0002 2 0 shard-0002/bench_ase.raw 5 -}}

## M11: THE DEFINITIONS FILE MADE READ-ONLY BY HAND does not keep an earlier definition
## beside a later run's values: the point's run writes its definitions all the same.
set R11 [t_ran m11 [list [t_m vavg avg]]]
set D11 [file join [t_pt $R11 1] measurements.defs]
catch {file attributes $D11 -permissions 0444}
if {![file isfile $D11]} {
  check "M11 the first point's folder holds its definitions file after the campaign" NOFILE THERE
} elseif {[file writable $D11]} {
  puts "skip: M11 a point's definitions file made read-only: a read-only file can be written here (a privileged user)"
} else {
  set st [t_bench $R11 [t_axis {1 2}] [list [t_m vavg max]]]
  t_wr $MEASV 7
  set m11 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "M11 the first point's definitions file made read-only, the definition changed, the point run\
 again: it runs, its folder holds the definition of this run (not the earlier one beside the new\
 value), and its row holds the new figure" \
    [list [t_how $m11] [t_defs $R11 1] [t_measfile $R11 1] [lindex [t_index $R11] 1]] \
    [list {done 0} [list [list vavg $MAX]] 7 {shard-0001 1 0 shard-0001/bench_ase.raw 7}]
}
catch {file attributes $D11 -permissions 0644}

## M10: TWO SESSIONS OF ONE BENCH SHARE THE RUN DIRECTORY, each with its own measurements
## (the saved states of a bench do). The table is written by the session that runs a
## point last; a value stands under a name only for the session whose definition of
## the name is the one the point ran with.
set R10 [t_ran m10 [list [t_m vavg avg]]]
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
set st2 [ase::session_state $gkey2]
dict set st2 rundir $R10
dict set st2 analyses {{type op enabled 1}}
dict set st2 sim_entry {name camp2016}
dict set st2 sweep [t_axis {1 2}]
dict set st2 measurements [list [t_m vavg max]]
ase::session_update $gkey2 $st2
t_wr $MEASV 7
set m10a [t_ans ase::campaign_rerun $SIM $st2 $NL 0 $gkey2]
set m10rows [lrange [t_index $R10] 1 2]
t_wr $MEASV 8
set m10b [t_ans ase::campaign_rerun $SIM [ase::session_state $gkey] $NL 1 $gkey]
check "M10 a second session of the same bench, on the same run directory, whose vavg is a maximum; it runs the first point again: the second row (run by the first session, as an average) reads - under vavg. The first session then runs the second point again: its row holds its figure, and the first row (run last under the other session's definition) reads -" \
  [list [t_how $m10a] $m10rows [t_how $m10b] [lrange [t_index $R10] 1 2]] \
  [list {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw -}} \
        {done 0} {{shard-0001 1 0 shard-0001/bench_ase.raw -} {shard-0002 2 0 shard-0002/bench_ase.raw 8}}]

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: D1 Re-run Point pressed in Campaign Results after a measurement's name was given to another thing: the other row as the table shows it, the line above the table, the status (no DISPLAY)"
  puts "skip: D2 D3 D4 the join with issue 2088: a second session window's Campaign Results (shown, built in place, minimized) under the name whose definition changed, the sentence once (no DISPLAY)"
} else {
  set GRUN [t_ran grun [list [t_m vavg avg]]]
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
  set d1before [t_tvrow 1]
  ## the session's measurements as the Measurements table's OK leaves them
  t_bench $GRUN [t_axis {1 2}] [list [t_m vold avg] [t_m vavg max]]
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  t_wr $MEASV 7 ; catch {file delete $TALLY}
  set d1 [t_ans ase::ui::campres_rerun $gkey] ; update
  check "D1 Campaign Results of a campaign of two points with vavg; vavg renamed vold and a new\
 measurement given the name vavg; the first row, Re-run Point. Before: the second row with its 5.\
 After: the first row shows its new figure under vavg, the second row shows - under vavg and keeps its\
 exit code and results file, the line above the table counts 2 of 2 points run and says behind that\
 that 1 point reads - (issue 2135: the count the press keeps with the table; until then the line said\
 nothing of it), the status reads Ready on green, nothing was raised" \
    [list $d1before [t_how $d1] [t_tvrow 0] [t_tvrow 1] [t_line] [t_stat] $::t_bg] \
    [list {shard-0002 2 0 shard-0002/bench_ase.raw 5} {done 0} {shard-0001 1 0 shard-0001/bench_ase.raw - 7} \
          {shard-0002 2 0 shard-0002/bench_ase.raw - -} \
          "The run written WHEN: 2 of 2 points ran, 0 failed. 1 point reads -: press Re-run Point on that row, or Run Campaign (a measurement's meaning changed since it ran)." \
          {{Status: Ready} Green} {}]
  catch {destroy $RES}

  ## ── THE JOIN WITH ISSUES 2088 AND 1985 (the Campaign Results of EVERY session window on
  ## the run directory is painted when a point starts again and when it has ended, and a
  ## window that shows no table yet gets it built in place): what a SECOND window's table
  ## reads under the name whose definition changed in the FIRST, and how often the
  ## sentence is said. The second session is row M10's, on the first one's run directory.
  proc t_tv {top} {
    if {![winfo exists $top.campres.tv]} { return NO-TABLE }
    set o {}
    foreach it [$top.campres.tv children {}] { lappend o [$top.campres.tv item $it -values] }
    return $o
  }
  proc t_second {rundir} {
    global gkey2
    set s [ase::session_state $gkey2]
    dict set s rundir $rundir
    dict set s analyses {{type op enabled 1}}
    dict set s sim_entry {name camp2016}
    dict set s sweep [t_axis {1 2}]
    dict set s measurements [list [t_m vavg avg]]
    ase::session_update $gkey2 $s
  }
  ## the window manager that is live, by the root window's own word; {} when none
  proc t_wm {} {
    set r {}
    catch {set r [exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | head -1}]}
    if {![regexp {window id # (0x[0-9a-f]+)} $r -> id]} { return {} }
    return $id
  }
  set FIG5 {{shard-0001 1 0 shard-0001/bench_ase.raw 5} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}
  ## D2: BOTH WINDOWS SHOW THE TABLE. The definition changes in the first window, Re-run
  ## Point there on row 1, read while the simulator is held and after the point.
  set JRUN [t_ran jrun [list [t_m vavg avg]]]
  t_second $JRUN
  ase::open_state glib bench ngspice_state2
  update
  set top2 [ase::ui::window_for $gkey2]
  if {$top2 eq {} || ![winfo exists $top2]} { error "fixture: no second session window" }
  catch {ase::ui::campaign_results $gkey} ; catch {ase::ui::campaign_results $gkey2}
  t_until [list winfo ismapped $RES] 8000 ; t_until [list winfo ismapped $top2.campres] 8000 ; update
  set d2before [list [t_tv $gtop] [t_tv $top2]]
  t_bench $JRUN [t_axis {1 2}] [list [t_m vavg max]]
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  t_wr $MEASV 7 ; catch {file delete $TALLY} ; t_wr $HOLDF 1
  t_when_point { update ; return [list [t_tv $::gtop] [t_tv $::top2]] }
  set ::t_echo {}
  set d2 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $HOLDF}
  ## (the lines above the two tables: printed here; since issue 2135 they read the count the
  ## press keeps with the table, asserted by row M2135-D1 of test_ase_campres_dash_count_2135)
  puts "note: D2 after the press the line above the first window's table reads: [$RES.run cget -text]"
  puts "note: D2 after the press the line above the second window's table reads: [$top2.campres.run cget -text]"
  set DASH1 {{shard-0001 1 - - -} {shard-0002 2 0 shard-0002/bench_ase.raw -}}
  set NEW7 {{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw -}}
  check "D2 (the join with issue 2088) two session windows on one run directory, each with its Campaign\
 Results open over a campaign of two points with vavg (5 in both rows, in both windows); vavg made a\
 maximum in the FIRST window, the first row, Re-run Point there. While the point's simulator runs BOTH\
 tables read - under vavg in the row that is not run again (never its 5, a figure of the earlier\
 meaning); after the point both tables are the file's: the new figure in the first row, - in the second.\
 The Command window is told why ONCE (not once per window), nothing was raised (before; the press;\
 {first window, second window} meanwhile; the first window after; the second after; the file; said)" \
    [list $d2before [t_how $d2] $::t_pressed [t_tv $gtop] [t_tv $top2] [lrange [t_index $JRUN] 1 2] [t_said_any] $::t_bg] \
    [list [list $FIG5 $FIG5] {done 0} [list $DASH1 $DASH1] $NEW7 $NEW7 $NEW7 [list $CHG1] {}]

  ## D3: THE SECOND WINDOW'S Campaign Results SHOWED NO TABLE BEFORE THE CAMPAIGN (it was
  ## opened over a run directory in which none had run) and got its table in place (issue
  ## 2088). The campaign is the Campaign form's Run Campaign of the first window.
  catch {destroy $RES} ; catch {destroy $top2.campres} ; update
  set KRUN [t_newdir krun]
  t_bench $KRUN [t_axis {1 2}] [list [t_m vavg avg]]
  t_second $KRUN
  catch {ase::ui::campaign_results $gkey2} ; update
  t_until [list winfo exists $top2.campres.none] 5000
  set d3none [list [winfo exists $top2.campres.none] [winfo exists $top2.campres.tv]]
  set d3id [winfo id $top2.campres]
  t_wr $MEASV 5 ; catch {file delete $HOLDF} ; catch {file delete $TALLY}
  catch {ase::ui::campaign_dialog $gkey}
  t_until [list winfo ismapped $gtop.camp] 8000 ; update
  set d3c [t_ans ase::ui::camp_run $gkey] ; update
  set d3camp [list [expr {[dict exists $d3c status] ? [dict get $d3c status] : $d3c}] \
                   [t_tv $top2]]
  catch {ase::ui::campaign_results $gkey}
  t_until [list winfo ismapped $RES] 8000 ; update
  t_bench $KRUN [t_axis {1 2}] [list [t_m vavg max]]
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  t_wr $MEASV 7 ; catch {file delete $TALLY}
  set ::t_echo {}
  set d3 [t_ans ase::ui::campres_rerun $gkey] ; update
  check "D3 (the join with issue 2088) the second window's Campaign Results was opened before any campaign\
 ran in the run directory (no table); Run Campaign in the first window's form: the second window holds\
 the table in the window that was there (5 in both rows). vavg made a maximum in the first window, the\
 first row, Re-run Point there: the table that was built in place reads the file's rows, - under vavg in\
 the row not run again; the same window still; told once (no table before; the campaign and the second\
 window's rows after it; the press; the second window after; the file; the same window; said)" \
    [list $d3none $d3camp [t_how $d3] [t_tv $top2] \
          [lrange [t_index $KRUN] 1 2] [expr {[winfo exists $top2.campres] && [winfo id $top2.campres] eq $d3id}] [t_said_any] $::t_bg] \
    [list {1 0} [list done $FIG5] {done 0} $NEW7 $NEW7 1 [list $CHG1] {}]

  ## D4: THE SECOND WINDOW'S Campaign Results MINIMIZED. vavg is given a third meaning and
  ## the SECOND row is run again: the first row's 7 (run as a maximum) must go from the
  ## minimized window's table too.
  if {[t_wm] eq {}} {
    puts "skip: D4 the second window's Campaign Results minimized while a definition changes and a point runs again (no window manager is live: a window is minimized by the window manager)"
  } else {
    wm iconify $top2.campres ; update
    t_until {expr {[wm state $::top2.campres] eq {iconic}}} 3000
    set d4before [t_tv $top2]
    t_bench $KRUN [t_axis {1 2}] [list [t_m vavg min]]
    $RES.tv selection set [lindex [$RES.tv children {}] 1] ; update
    t_wr $MEASV 9 ; catch {file delete $TALLY}
    set ::t_echo {}
    set d4 [t_ans ase::ui::campres_rerun $gkey] ; update
    set NEW9 {{shard-0001 1 0 shard-0001/bench_ase.raw -} {shard-0002 2 0 shard-0002/bench_ase.raw 9}}
    check "D4 (the join with issue 2088) the same with the second window's Campaign Results minimized: vavg\
 made a minimum in the first window, the SECOND row, Re-run Point there. The minimized window's table no\
 longer holds the first row's 7 (run as a maximum): it reads - there and the new figure in the second\
 row, as the file does; it is still minimized; told once (its rows before; the press; its rows after; the\
 file; its state; said)" \
      [list $d4before [t_how $d4] [t_tv $top2] [lrange [t_index $KRUN] 1 2] [wm state $top2.campres] [t_said_any] $::t_bg] \
      [list $NEW7 {done 0} $NEW9 $NEW9 iconic [list $CHG1] {}]
  }
  catch {destroy $gtop.camp} ; catch {destroy $RES} ; catch {destroy $top2.campres}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
