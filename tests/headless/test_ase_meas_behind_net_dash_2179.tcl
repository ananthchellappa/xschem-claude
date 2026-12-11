## test_ase_meas_behind_net_dash_2179.tcl -- issue 2179: the row behind a measurement
## called like its net shows no figure, on every simulator, and its cell says why.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_meas_behind_net_dash_2179
##
## WHAT THE USER MET. `vbg` = the average of `v(vbg)`, and behind it `top` = the
## maximum of `v(vbg)`. The simulator keeps a measurement's result as a vector called
## by the measurement's name, so behind `vbg` the row `top` reads the measurement: the
## user's build gives it no value, and a stock ngspice 45.2 gives it THE AVERAGE under
## the name `top`, in the Measures tab and in the campaign's table, its Distribution
## and its Scatter, under a green `Ready`. Now such a row has no figure on either: `-`,
## and the cause with the cure in its cell.
## Rows H2179-N ask the finder, rows H2179-R the reader of what a run measured over the
## lines each simulator files (no simulator is started: the lines are those measured
## on the bench `tb_bandgap`, in the issue file), rows H2179-C the campaign's table ON
## DISK behind a stand-in simulator that files a stock one's lines; rows H2179-G read
## the Campaign Results window.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name dash2179
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]
source [file join [file dirname [info script]] meas_file_fixture_2179.tcl]

set RUN [t_newdir run]
proc t_st {meas {nets 1}} { global RUN ; return [t_bench2 $RUN {} $meas $nets] }
proc t_sd {meas i {nets 1}} { return [t_ans ase::meas_name_shadowed ngspice [t_st $meas $nets] $i] }
proc t_res {meas text {nets 1}} { return [t_ans ase::meas_results ngspice [t_st $meas $nets] $text] }
## the answer of the reader for one row: {verdict value why}
proc t_row {res name} {
  foreach e $res { if {[lindex $e 0] eq $name} { return [lrange $e 1 end] } }
  return NOROW
}

if {[catch {

## ── N: THE FINDER, FROM THE READING ROW'S SIDE (both arms) ─────────────────────────
check "H2179-N1 the card's rows on a bench that has the net a: pre = the maximum of v(a), a = the average\
 of v(a), top = the maximum of v(a), e = v(a)+v(a) (an Expression over other measurements): the row\
 that reads a measurement in front of it as its net is top, and that measurement is a; pre stands in\
 front of it, a is the measurement itself, and e is left as it is (for that kind the measurement is\
 what v(a) is for)" \
  [list [t_sd $CARD 0] [t_sd $CARD 1] [t_sd $CARD 2] [t_sd $CARD 3]] {{} {} a {}}
check "H2179-N2 what the cell of such a row says in place of a figure: a dash, the measurement in\
 front, what the simulator takes v( ) for behind it, and the cure" \
  [t_ans ase::meas_name_shadowed_line a] $WHY
set off0 [list [dict replace [t_m a avg] enabled 0] [t_m top max]]
set off1 [list [t_m a avg] [dict replace [t_m top max] enabled 0]]
check "H2179-N3 the neighbours that keep their figure: a name that is NO net of the bench (m1 = the\
 average of v(a); d = the maximum of v(m1) uses the measurement); the measurement switched off (v(a)\
 behind it is the net); the row itself switched off; a row that reads another net, a net whose name\
 only starts like it, or the measurement by its bare name; a place that is no row" \
  [list [t_sd [list [t_m m1 avg] [t_m d max v(m1)]] 1] [t_sd $off0 1] [t_sd $off1 1] \
        [t_sd [list [t_m a avg] [t_m top max v(b)]] 1] [t_sd [list [t_m a avg] [t_m top max v(a2)]] 1] \
        [t_sd [list [t_m a avg] [t_p e 2*a]] 1] [t_sd $CARD 9] [t_sd $CARD -1] [t_sd $CARD x]] \
  {{} {} {} {} {} {} {} {} {}}
check "H2179-N4 capitals aside: behind a measurement typed A, a row whose Signal reads V(a): found, and the\
 measurement is named as it was typed; a Signal with a blank inside, V( a ), is not judged (no simulator gives a\
 figure for it, in front of the measurement or behind it)" \
  [list [t_sd [list [t_m A avg] [t_m top max V(a)]] 1] [t_sd [list [t_m A avg] [t_m top max {V( a )}]] 1] \
        [string match {- (behind the measurement 'A', v(A) is *} [t_ans ase::meas_name_shadowed_line A]]] {A {} 1}
## the finder asked from both sides gives one answer: a row is named behind a
## measurement exactly when that measurement is the first one in front that names it
set n5bad {}
foreach L [list $CARD $off0 $off1 [list [t_m m1 avg] [t_m d max v(m1)]] \
                [list [t_m a avg] [t_p e 2*v(a)] [t_m top max] [t_m low min]] \
                [list [t_m top max] [t_m a avg] [t_m low min]]] {
  set st [t_st $L]
  set n [llength $L]
  for {set i 0} {$i < $n} {incr i} {
    set want {}
    for {set j 0} {$j < $i} {incr j} {
      if {[lsearch -exact [ase::meas_name_shadows ngspice $st $j] [dict get [lindex $L $i] name]] >= 0} {
        set want [dict get [lindex $L $j] name] ; break
      }
    }
    set got [t_ans ase::meas_name_shadowed ngspice $st $i]
    if {$got ne $want} { lappend n5bad "[lmap r $L {dict get $r name}] row $i: $got (want $want)" }
  }
}
check "H2179-N5 six lists, every row: the finder asked from the reading row's side names a measurement\
 exactly where the Measurements form's finder (issue 2136) names that row behind it (the rows that\
 answer otherwise)" $n5bad {}
## no netlist in hand: the netlist file the run left in its run directory
set n6a [list [t_sd $CARD 2 0] [dict size $::ase::netlist_facts_slot]]
t_wr [file join $RUN bench.spice] $NL
set n6b [list [t_sd $CARD 2 0] [dict size $::ase::netlist_facts_slot]]
t_wr [file join $RUN bench.spice] "* bench\nv1 b 0 1\nr1 b 0 1k\n.end\n"
set n6c [t_sd $CARD 2 0]
file delete [file join $RUN bench.spice]
set gone [file join $scratch nosuchrun]
set stg [t_bench2 $gone {} $CARD 0]
set n6d [list [t_ans ase::meas_name_shadowed ngspice $stg 2] [file exists $gone]]
check "H2179-N6 no netlist of the bench in hand and none in the run directory (the nets are not known):\
 nothing is found and nothing is netlisted; with the netlist file a run leaves in its run directory\
 (bench.spice, the net a): found, still nothing netlisted; that file holding another net: nothing; a\
 run directory that is not there: nothing, and no folder is made" \
  [list $n6a $n6b $n6c $n6d] {{{} 0} {a 0} {} {{} 0}}

## ── R: WHAT A RUN MEASURED, ROW BY ROW (both arms) ────────────────────────────────
set rs [t_res $CARD $STOCK]
check "H2179-R1 the lines a STOCK ngspice files for the card's rows (top = 1.161189e+00, the average\
 that a measures, where the net's maximum 1.341345e+00 is meant): the row top has NO figure and its\
 answer is the cause with the cure; pre, a and e read what was filed" \
  $rs [list {pre ok 1.341345e+00 {}} {a ok 1.161189e+00 {}} [list top failed {} $WHY] {e ok 2.322378e+00 {}}]
check "H2179-R2 the lines the USER'S BUILD files (no line for top): the same answer for top, word for\
 word, so both simulators read alike" \
  [list [t_row [t_res $CARD $FORK] top] [t_row [t_res $CARD $FORK] pre]] \
  [list [list failed {} $WHY] {ok 1.34623e+00 {}}]
check "H2179-R3 the cells: the Measures tab's and the Measurements form's Value cell of the row top\
 read the dash with the cause after a run; the run's report says it under the row's name" \
  [list [t_ans ase::ui::meas_tab_value [lindex $rs 2] {} 1 1] [t_ans ase::ui::meas_value_cell [lindex $rs 2] 1] \
        [lsearch -exact [t_ans ase::meas_report ngspice [t_st $CARD] $STOCK] "top: $WHY"]] \
  [list $WHY $WHY 2]
set CURE [list [t_m pre max] [t_m a_avg avg] [t_m top max] [t_p e v(a)+v(a)]]
check "H2179-R4 the cure followed and the bench run again (the measurement called a_avg; a stock one\
 then files the net's maximum under top): top reads that figure" \
  [t_row [t_res $CURE "ASE-MEAS\npre = 1.341345e+00\na_avg = 1.161189e+00\ntop = 1.341345e+00\n"] top] \
  {ok 1.341345e+00 {}}
check "H2179-R5 what read a figure before reads it still: a row behind a measurement whose name is no\
 net (d = the maximum of v(m1)); a row behind a measurement switched off; the card's rows where no\
 nets are known (no netlist in hand or in the run directory: what the simulator filed is shown)" \
  [list [t_row [t_res [list [t_m m1 avg] [t_m d max v(m1)]] "ASE-MEAS\nm1 = 5\nd = 5\n"] d] \
        [t_row [t_res $off0 "ASE-MEAS\ntop = 7\n"] top] [t_row [t_res $CARD $STOCK 0] top]] \
  {{ok 5 {}} {ok 7 {}} {ok 1.161189e+00 {}}}
## the run's own list (its snapshot) beside today's: the cure followed, not run yet
set ran [t_st $CARD]
set r6a [t_row [t_ans ase::meas_shown ngspice [t_st $CARD] $ran $STOCK] top]
set r6b [t_row [t_ans ase::meas_shown ngspice [t_st $CURE] $ran $STOCK] top]
set MOVED [list [t_m pre max] [t_m top max] [t_m a avg] [t_p e v(a)+v(a)]]
set r6c [t_row [t_ans ase::meas_shown ngspice [t_st $MOVED] $ran $STOCK] top]
set r6d [t_row [t_ans ase::meas_shown ngspice [t_st $MOVED] $ran $STOCK] pre]
check "H2179-R6 after the run, with the list as it ran: top reads the dash with the cause. The cure\
 followed and NOT run yet (the measurement renamed a_avg; or top moved in front of a): the figure the\
 run filed under top is the measurement's, not this row's as it stands now: top reads `not run`,\
 never that figure; pre, which did not change, keeps its own" \
  [list $r6a $r6b $r6c $r6d] [list [list failed {} $WHY] {notrun {} {}} {notrun {} {}} {ok 1.341345e+00 {}}]

## ── C: THE CAMPAIGN'S TABLE ON DISK (both arms) ───────────────────────────────────
## the Command window's sentences about cells that read -, passed on as they were
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc t_said {} {
  set o {}
  foreach l $::t_echo { if {[string match {*definition changed*} $l]} { lappend o $l } }
  return $o
}
set R1 [t_ran2 c1 $CARD $STOCK]
set st1 [t_bench2 $R1 [t_axis {1 2}] $CARD]
check "H2179-C1 a campaign of two points with the card's rows, every point's file holding a stock\
 simulator's lines (the fixture: the campaign ended, the bench's net a is known, each point's file\
 holds top = 1.161189e+00): the table's file reads - under top in both rows, and the figures of pre,\
 a and e" \
  [list [t_how $::t_ran2] [expr {[lsearch -exact [ase::output_known_nodes $st1] a] >= 0}] \
        [regexp -line {^top = 1\.161189e\+00$} [t_rd [file join $R1 campaign shard-0002 bench_ase.meas]]] \
        [t_index $R1]] \
  [list {done NONE} 1 1 \
        [list {shard rload exit raw pre a top e} \
              {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00 1.161189e+00 - 2.322378e+00} \
              {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 1.161189e+00 - 2.322378e+00}]]
check "H2179-C2 that dash is no cell of a changed meaning: the table's file holds its two comment\
 lines and no count, the reader of the count answers 0, and the Command window was told nothing of a\
 changed definition" \
  [list [t_hash $R1] [t_ans ase::campaign_index_changed $st1] [t_said]] [list $HEAD2 0 {}]
## a table written before this issue holds the figure: it is read as it is, and
## written anew only by a press that runs a point
set IDX [file join $R1 campaign index.tsv]
t_wr $IDX [string map [list "1.161189e+00\t-\t" "1.161189e+00\t1.161189e+00\t"] [t_rd $IDX]]
set was [t_rd $IDX]
set c3a [list [lindex [t_ans ase::campaign_index_read $st1] 1] [expr {[t_rd $IDX] eq $was}]]
set ::t_echo {}
set c3 [t_ans ase::campaign_rerun ngspice $st1 $NL 0 $gkey]
check "H2179-C3 a table's file written BEFORE (the figure under top in both rows): reading it gives the\
 rows as the file holds them and leaves the file byte for byte; Re-run Point on the first row writes\
 the table anew: - under top in both rows, no count and no sentence" \
  [list $c3a [t_how $c3] [lrange [t_index $R1] 1 end] [t_hash $R1] [t_said]] \
  [list [list {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00 1.161189e+00 1.161189e+00 2.322378e+00} 1] {done 0} \
        [list {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00 1.161189e+00 - 2.322378e+00} \
              {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 1.161189e+00 - 2.322378e+00}] $HEAD2 {}]
## what read a figure before reads it still, in the table too
set R4 [t_ran2 c4 [list [t_m m1 avg] [t_m d max v(m1)]] "ASE-MEAS\nm1 = 5\nd = 5\n"]
check "H2179-C4 a row behind a measurement whose name is no net (m1; d = the maximum of v(m1)): the\
 table holds its figure" \
  [lindex [t_index $R4] 1] {shard-0001 1 0 shard-0001/bench_ase.raw 5 5}
## the cure followed: the row moved in FRONT of the measurement, one point run again
set R5 [t_ran2 c5 $CARD $STOCK]
set st5 [t_bench2 $R5 [t_axis {1 2}] $MOVED]
t_wr $MEASTXT "ASE-MEAS\npre = 1.341345e+00\ntop = 1.341345e+00\na = 1.161189e+00\ne = 2.322378e+00\n"
set ::t_echo {}
set c5 [t_ans ase::campaign_rerun ngspice $st5 $NL 0 $gkey]
check "H2179-C5 top moved in FRONT of a after the campaign, the first point run again: its row reads\
 the net's maximum under top; the second row, which ran with top behind a, reads - under top (its\
 file holds the average under that name) and keeps pre, a and e; the table counts that one point" \
  [list [t_how $c5] [lrange [t_index $R5] 1 end] [lindex [t_hash $R5] end]] \
  [list {done 0} \
        [list {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00 1.341345e+00 1.161189e+00 2.322378e+00} \
              {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00 - 1.161189e+00 2.322378e+00}] "$MARK 1"]

## ── G: THE CAMPAIGN RESULTS WINDOW ────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: H2179-G1 and H2179-G2 the Campaign Results window (the table's cells under the row behind, its Distribution and its Scatter) and the tip of the Measurements form's Value cell (no DISPLAY)"
} else {
  t_bench2 $R1 [t_axis {1 2}] $CARD
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  t_bench2 $R1 [t_axis {1 2}] $CARD
  catch {ase::ui::campaign_results $gkey}
  set RW $gtop.campres
  t_until [list winfo ismapped $RW] 8000 ; update
  set cells {}
  foreach it [$RW.tv children {}] { lappend cells [lindex [$RW.tv item $it -values] 6] }
  ## the Distribution and the Scatter of the column top: no figure of the average
  set shown {}
  foreach cb [list $RW.hist.col $RW.sc.y] {
    set k [lsearch -exact [$cb cget -values] top]
    if {$k >= 0} { $cb current $k ; event generate $cb <<ComboboxSelected>> ; update }
    lappend shown [expr {$k >= 0}]
  }
  update
  set stats [regsub -all {\s+} [$RW.hist.s.stats cget -text] { }]
  set dots 0 ; set labels {}
  foreach id [$RW.sc.c find all] {
    if {[$RW.sc.c type $id] eq {oval}} { incr dots }
    if {[$RW.sc.c type $id] eq {text}} { lappend labels [$RW.sc.c itemcget $id -text] }
  }
  check "H2179-G1 Campaign Results over that table: both cells under top read -; the lists beside Column\
 and Y offer top, and with top picked no figure of the average is shown: the Distribution says that the\
 column holds no numbers, the Scatter draws no point, and neither holds 1.16; nothing was raised" \
    [list $cells $shown $stats $dots [string match {*1.16*} "$stats $labels"] $::t_bg] \
    [list {- -} {1 1} {This column holds no numbers.} 0 0 {}]
  catch {destroy $RW}
  ## the Value cell of the Measurements form's list is cut where the column ends: the
  ## pointer rested on it shows the whole cause, as in the Measures tab
  t_bench2 $R1 {} $CARD
  catch {ase::ui::measurements_dialog $gkey}
  set MW $gtop.meas
  t_until [list winfo ismapped $MW.rows] 8000 ; update
  $MW.rows set 2 value $WHY ; update
  set tips {}
  foreach col {value name} {
    lassign [$MW.rows bbox 2 $col] bx by bw bh
    event generate $MW.rows <Motion> -x [expr {$bx + 5}] -y [expr {$by + $bh / 2}] ; update
    lappend tips [expr {[info exists ::ase::ui::tip($MW.rows,txt)] ? $::ase::ui::tip($MW.rows,txt) : {NO TIP ARMED}}]
  }
  set cut [expr {[font measure [ase::ui::cell_font $MW.rows] $WHY] > [$MW.rows column value -width]}]
  catch {ase::ui::tip_cancel $MW.rows}
  check "H2179-G2 the Measurements form's list with the cause in the Value cell of the row top (the cell is\
 cut where the column ends): the pointer over that cell arms the tip with the whole cause; over the\
 row's Name, which fits, no tip; nothing was raised" \
    [list $cut $tips $::t_bg] [list 1 [list $WHY {}] {}]
  ## ...and the tip as it is PAINTED: the pointer rests on the cell, and the balloon
  ## that comes up is read from the screen
  lassign [$MW.rows bbox 2 value] bx by bw bh
  raise $MW ; update
  event generate $MW.rows <Motion> -warp 1 -x [expr {$bx + 7}] -y [expr {$by + $bh / 2}] ; update
  after 200 ; update
  event generate $MW.rows <Motion> -warp 1 -x [expr {$bx + 9}] -y [expr {$by + $bh / 2}] ; update
  t_until [list winfo exists $MW.rows.balloon] 4000 ; update
  set seen {NO BALLOON}
  if {[winfo exists $MW.rows.balloon]} {
    set seen {}
    foreach c [concat [list $MW.rows.balloon] [winfo children $MW.rows.balloon]] {
      if {![catch {$c cget -text} tx] && $tx ne {}} { set seen [string map [list "\n" { }] $tx] ; break }
    }
  }
  check "H2179-G3 the pointer rested on that cell: the balloon that comes up on screen holds the whole cause\
 (read from the balloon's own label, line breaks aside)" \
    [list [regsub -all {\s+} $seen { }] [winfo exists $MW.rows.balloon]] [list [regsub -all {\s+} $WHY { }] 1]
  catch {ase::ui::tip_cancel $MW.rows}
  catch {destroy $MW}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
