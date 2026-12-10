## test_ase_campres_picks_apart_2134.tcl -- issue 2134: an axis called like a column of the
## campaign's table and that column are told apart in the lists Column, X and Y of
## Campaign Results, and each picks its own column.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campres_picks_apart_2134
##
## WHAT THE USER MET. A campaign over a design variable called `exit`: the table's
## headings read `shard exit exit raw` (the axis, then the exit code of each point).
## The lists beside Column, X and Y read `shard`, `exit`, `exit`, `raw`, and whichever
## `exit` was picked the Distribution read `n = 2 of 2 mean 1.5`: the axis. The exit
## codes could not be picked.
## Rows M2134-A read the names and the columns with no window (both arms); rows
## M2134-D pick in the window as a user does (the list's entry by its place, then the
## list's own event) and read what the window shows.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name picks2134
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

## one axis per name, each over `vals`
proc t_axes {names vals} {
  set ax {}
  foreach n $names { lappend ax [list kind var name $n values $vals] }
  return [dict create enabled 1 axes $ax]
}
## a campaign run to its end in a new run directory, every measurement `v`
proc t_ran {name sweep {meas {}} {v 5}} {
  global SIM NL gkey MEASV MEAS2 TALLY HOLDF
  set d [t_newdir $name]
  set st [t_bench $d $sweep [t_meas $meas]]
  t_wr $MEASV $v ; catch {file delete $MEAS2} ; catch {file delete $HOLDF}
  t_ans ase::campaign_run $SIM $st $NL {} $gkey
  catch {file delete $TALLY}
  return $d
}
proc t_names {hdr} { return [t_ans ase::ui::campres_pick_names $hdr] }
## the column a pick name reads, from the rows of the table ON DISK (read here)
proc t_col {rundir pick} {
  return [t_ans apply {{rows pick} { ase::stat_column [ase::ui::campres_pick_rows $rows] $pick }} [t_index $rundir] $pick]
}

if {[catch {

## ── A: THE NAMES AND THE COLUMNS (both arms) ────────────────────────────────────
check "M2134-A1 the card's header, shard exit exit raw (an axis called exit): the lists name the axis\
 exit (axis) and the exit codes exit; shard and raw as they are" \
  [t_names {shard exit exit raw}] {shard {exit (axis)} exit raw}
check "M2134-A2 an axis called raw, and one called shard, each beside a measurement vavg: the axis is\
 told apart, the table's own column keeps its name" \
  [list [t_names {shard raw exit raw vavg}] [t_names {shard shard exit raw vavg}]] \
  [list {shard {raw (axis)} exit raw vavg} {shard {shard (axis)} exit raw vavg}]
check "M2134-A3 a measurement called exit, one called raw, one called shard, behind an axis rload: each\
 is told apart as a measurement" \
  [list [t_names {shard rload exit raw exit}] [t_names {shard rload exit raw raw}] [t_names {shard rload exit raw shard}]] \
  [list {shard rload exit raw {exit (measurement)}} {shard rload exit raw {raw (measurement)}} \
        {shard rload exit raw {shard (measurement)}}]
check "M2134-A4 an axis and a measurement of one name (temp), and an axis called exit beside a\
 measurement called exit: every one of them has a name of its own" \
  [list [t_names {shard temp exit raw temp}] [t_names {shard exit exit raw exit}]] \
  [list {shard {temp (axis)} exit raw {temp (measurement)}} {shard {exit (axis)} exit raw {exit (measurement)}}]
check "M2134-A5 two axes of one name, and a header that is not a campaign's (no exit beside raw): told\
 apart by their place, counted from 1" \
  [list [t_names {shard a a exit raw}] [t_names {x y x}]] \
  [list {shard {a (axis) (column 2)} {a (axis) (column 3)} exit raw} {{x (column 1)} y {x (column 3)}}]
check "M2134-A6 a header whose names all differ is the header itself (nothing changes for a table with\
 no such clash), and so is an empty one" \
  [list [t_names {shard rload temp exit raw vavg vmax}] [t_names {}]] \
  [list {shard rload temp exit raw vavg vmax} {}]

## the card's campaign: an axis called exit over 1 and 2, no measurement
set R1 [t_ran a7 [t_axes exit {1 2}]]
check "M2134-A7 a campaign of two points over the axis exit (values 1 and 2), as its table is on disk:\
 the pick exit (axis) reads the axis values and the pick exit the exit codes of the points" \
  [list [lindex [t_index $R1] 0] [t_col $R1 {exit (axis)}] [t_col $R1 exit] [t_col $R1 raw]] \
  [list {shard exit exit raw} {1 2} {0 0} {shard-0001/bench_ase.raw shard-0002/bench_ase.raw}]
check "M2134-A8 ...and the window opens on the bench's own data: Column on the axis, by its pick name\
 (the exit codes are the table's own column, not the bench's data)" \
  [t_ans ase::ui::campres_default_col $gkey] {exit (axis)}
set R9 [t_ran a9 [t_axes exit {1 2}] {exit vavg} 7]
check "M2134-A9 an axis called exit and measurements called exit and vavg (each point measured 7): the\
 three exit columns are read apart, and the window opens on the last measurement, X on the axis" \
  [list [lindex [t_index $R9] 0] [t_col $R9 {exit (axis)}] [t_col $R9 exit] [t_col $R9 {exit (measurement)}] \
        [t_ans ase::ui::campres_default_col $gkey] [t_ans ase::ui::campres_default_xy $gkey]] \
  [list {shard exit exit raw exit vavg} {1 2} {0 0} {- -} vavg {{exit (axis)} vavg}]
set R10 [t_ran a10 [t_axes rload {1 2}] vavg 7]
check "M2134-A10 a table with no clash (axis rload, measurement vavg): the picks are the header's names\
 and the defaults those of before" \
  [list [t_names [lindex [t_index $R10] 0]] [t_col $R10 rload] [t_ans ase::ui::campres_default_col $gkey] \
        [t_ans ase::ui::campres_default_xy $gkey]] \
  [list {shard rload exit raw vavg} {1 2} vavg {rload vavg}]

## ── E: TWO AXES CALLED exit AND raw SIDE BY SIDE, in the session's own campaign ────
## the place of the table's own columns is the one behind the campaign's axes
## (ase::ui::campres_rows asks it with the campaign's number of axes)
proc t_axes2 {pairs} {
  set ax {}
  foreach {n vals} $pairs { lappend ax [list kind var name $n values $vals] }
  return [dict create enabled 1 axes $ax]
}
set RE [t_ran e1 [t_axes2 {exit {3 4} raw {5 6}}] vavg 7]
set rowsE [t_ans ase::ui::campres_rows $gkey]
set hdrE [lindex $rowsE 0]
set lineE [t_ans ase::ui::campres_run_line $gkey $rowsE]
regsub {written [-0-9]+ [:0-9]+:} $lineE {written WHEN:} lineE
check "M2134-E1 a campaign of this session over the axes exit (3, 4) and raw (5, 6), four points that\
 ended well, one measurement: the table's header on disk; the lists name the two AXES as such and keep\
 the bare names for the exit codes and the results files; each pick reads its own column of the file;\
 the window opens on the measurement against the first axis; the line above the table counts no\
 failed point" \
  [list [lindex [t_index $RE] 0] [t_names $hdrE] \
        [lsort [t_col $RE {exit (axis)}]] [lsort [t_col $RE {raw (axis)}]] [t_col $RE exit] [t_col $RE vavg] \
        [t_ans ase::ui::campres_default_col $gkey] [t_ans ase::ui::campres_default_xy $gkey $rowsE] $lineE] \
  [list {shard exit raw exit raw vavg} {shard {exit (axis)} {raw (axis)} exit raw vavg} \
        {3 3 4 4} {5 5 6 6} {0 0 0 0} {7 7 7 7} vavg {{exit (axis)} vavg} \
        {The run written WHEN: 4 of 4 points ran, 0 failed.}]
set RX [t_ran e2 [t_axes2 {x {1 2} exit {3 4} raw {5 6}}]]
set rowsX [t_ans ase::ui::campres_rows $gkey]
set lineX [t_ans ase::ui::campres_run_line $gkey $rowsX]
regsub {written [-0-9]+ [:0-9]+:} $lineX {written WHEN:} lineX
check "M2134-E2 the same behind a third axis x in front and with no measurement (eight points): the\
 lists, each pick's column, what the window opens on (its last axis, as\
 before, not the exit codes), the line" \
  [list [lindex [t_index $RX] 0] [t_names [lindex $rowsX 0]] \
        [lsort -unique [t_col $RX x]] [lsort -unique [t_col $RX {exit (axis)}]] [lsort -unique [t_col $RX {raw (axis)}]] \
        [lsort -unique [t_col $RX exit]] [t_ans ase::ui::campres_default_col $gkey] $lineX] \
  [list {shard x exit raw exit raw} {shard x {exit (axis)} {raw (axis)} exit raw} \
        {1 2} {3 4} {5 6} 0 {raw (axis)} {The run written WHEN: 8 of 8 points ran, 0 failed.}]
check "M2134-E3 a table with that header and NO campaign known for it (the header alone, as a file\
 opened from elsewhere gives it): the older guess stands, the first exit that raw follows is taken\
 for the table's own columns" \
  [list [t_names {shard exit raw exit raw other}]] [list {shard exit raw {exit (measurement)} {raw (measurement)} other}]

## ── D: THE WINDOW ──────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: M2134-D1 to M2134-D7 the lists Column, X and Y of Campaign Results over an axis called exit, raw, shard: what they read, what a pick shows, the headings, the exported file (no DISPLAY)"
} else {
  t_ran grun [t_axes exit {1 2}]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set RES $gtop.campres
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  ## the user's pick: the entry of a list by its place, then the list's own event
  proc t_pick {cb k} {
    $cb current $k
    event generate $cb <<ComboboxSelected>>
    update
    return [$cb get]
  }
  proc t_stats {} { global RES ; return [regsub -all {\s+} [$RES.hist.s.stats cget -text] { }] }
  ## the labels the Scatter writes at the ends of its axes, in the order it writes
  ## them: the low and the high end of X, then the high and the low end of Y
  proc t_sclabels {} {
    global RES
    set o {}
    foreach it [$RES.sc.c find all] {
      if {[$RES.sc.c type $it] eq {text}} { lappend o [$RES.sc.c itemcget $it -text] }
    }
    return $o
  }
  ## the headings of the table as they are drawn, by the column's place
  proc t_heads {} {
    global RES
    set o {}
    set n [llength [$RES.tv cget -columns]]
    for {set i 1} {$i <= $n} {incr i} { lappend o [$RES.tv heading #$i -text] }
    return $o
  }
  catch {ase::ui::campaign_results $gkey}
  t_until [list winfo ismapped $RES] 8000 ; update
  check "M2134-D1 Campaign Results of the card's campaign (an axis called exit, two points): the lists\
 beside Column, X and Y each read shard, exit (axis), exit, raw; the rows are those of the table" \
    [list [$RES.hist.col cget -values] [$RES.sc.x cget -values] [$RES.sc.y cget -values] \
          [$RES.tv item [lindex [$RES.tv children {}] 1] -values]] \
    [list {shard {exit (axis)} exit raw} {shard {exit (axis)} exit raw} {shard {exit (axis)} exit raw} \
          {shard-0002 2 0 shard-0002/bench_ase.raw}]
  set p1 [t_pick $RES.hist.col 1] ; set s1 [t_stats]
  set p2 [t_pick $RES.hist.col 2] ; set s2 [t_stats]
  check "M2134-D2 Column, the second entry picked: it reads exit (axis) and the Distribution reads the\
 axis (n = 2 of 2, mean 1.5, min 1, max 2). The third entry picked: it reads exit and the Distribution\
 reads the exit codes of the two points (mean 0, min 0, max 0)" \
    [list $p1 [string match {n = 2 of 2 mean 1.5 * min 1 max 2 *} $s1] $p2 [string match {n = 2 of 2 mean 0 * min 0 max 0 *} $s2] $s2] \
    [list {exit (axis)} 1 exit 1 $s2]
  t_pick $RES.sc.x 1 ; t_pick $RES.sc.y 2
  set l1 [t_sclabels]
  t_pick $RES.sc.x 2 ; t_pick $RES.sc.y 1
  set l2 [t_sclabels]
  check "M2134-D3 the Scatter, X the axis exit and Y the exit codes: its X axis runs from 1 to 2 and its\
 Y axis stands at 0; X and Y the other way round: X at 0, Y from 1 to 2 (the labels at the ends of the\
 axes: X low, X high, Y high, Y low; then which list reads what)" \
    [list $l1 $l2 [$RES.sc.x get] [$RES.sc.y get]] [list {1 2 0 0} {0 0 2 1} exit {exit (axis)}]
  check "M2134-D4 the table's headings stay the names the index has (shard exit exit raw: each heading\
 as it is drawn, by the column's place), and so does the first line of an exported file; nothing was\
 raised" \
    [list [t_heads] [t_ans apply {{} {
        global gkey scratch
        set p [file join $scratch exported.tsv]
        ase::ui::campres_export_to $gkey $p
        return [lindex [split [t_rd $p] "\n"] 0]
      }}] $::t_bg] \
    [list {shard exit exit raw} "shard\texit\texit\traw" {}]
  ## the family: an axis called raw, an axis called shard, a measurement called exit
  set bad {}
  foreach {tag sweep meas names pick want} [list \
      raw   [t_axes raw {3 4}]   {}     {shard {raw (axis)} exit raw}                 1 {n = 2 of 2 mean 3.5 *} \
      shard [t_axes shard {3 4}] {}     {shard {shard (axis)} exit raw}               1 {n = 2 of 2 mean 3.5 *} \
      meas  [t_axes rload {3 4}] exit   {shard rload exit raw {exit (measurement)}}   4 {This column holds no numbers.} \
      meas2 [t_axes rload {3 4}] exit   {shard rload exit raw {exit (measurement)}}   2 {n = 2 of 2 mean 0 *}] {
    t_ran g$tag $sweep $meas 7
    catch {ase::ui::campres_refresh $gkey} ; update
    set got [list [$RES.hist.col cget -values]]
    t_pick $RES.hist.col $pick
    lappend got [string match $want [t_stats]]
    if {$got ne [list $names 1]} { lappend bad [list $tag $got [t_stats]] }
  }
  check "M2134-D5 the same rule for the other names: an axis called raw, an axis called shard (values 3\
 and 4: picked, the Distribution reads mean 3.5), a measurement called exit behind the axis rload (picked,\
 it reads that measurement's cells, which hold no number here; the exit codes picked, 0): the cases\
 that did not" $bad {}
  t_ran gplain [t_axes rload {1 2}] vavg 7
  catch {ase::ui::campres_refresh $gkey} ; update
  set p6 [t_pick $RES.hist.col 4]
  check "M2134-D6 a table with no clash (axis rload, measurement vavg): the lists read the header's\
 names, and vavg picked reads the measured 7; nothing was raised in the whole of D" \
    [list [$RES.hist.col cget -values] $p6 [string match {n = 2 of 2 mean 7 *} [t_stats]] $::t_bg] \
    [list {shard rload exit raw vavg} vavg 1 {}]
  set d7 [info exists ::ase::ui::linecut($RES.run)]
  catch {destroy $RES} ; update
  check "M2134-D7 the window closed: the mark that the label of the line above the table carried\
 (whether its text is cut) is gone with the label, so a window made again starts with none" \
    [list $d7 [info exists ::ase::ui::linecut($RES.run)] [info exists ::ase::ui::linebase($RES.run)]] {1 0 0}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
