# tests/headless/test_ase_meas_tab_follows_v_2235.tcl -- issue 2235: the
# Measures tab follows a name inside `v( )` when a measurement of that name
# stands in front of the row.
#
# The user's card
# (`older-the-measures-tab-keeps-an-expressions-old-figure-after-the-measurement-it-reads-through-v-was-given-another`,
# answered `build`): "Follow a name inside `v( )` when a measurement of that
# name stands in front of the row. As the campaign's table does."  What was
# seen: a run with `m1` = Average of `v(a)` and `d` = Expression `2*v(m1)`;
# then `m1` made a Minimum and the bench NOT run again: the Measures tab showed
# `not measured in this run` under `m1` and the OLD figure under `d`, which was
# computed from the old `m1`.
#
# Issue    doc/claude/issues/2235-*.md
# Code     src/ase.tcl ase::meas_standing, ase::meas_v_front (the one rule
#          both readers ask through ase::meas_shown); the readers:
#          src/ase_window.tcl ase::ui::meas_tab_rows (the Measures tab),
#          ase::ui::meas_results_list (the Value column of the Measurements
#          form)
# Fixture  no simulator is started: a run directory as a finished run leaves
#          it (the measurement file, the run's own list of measurements), made
#          here as in test_ase_meas_in_measures_1768.
#
# Bands (both arms unless said)
#   MV1  the finder: which measurements in front a row reads through `v( )`.
#        THESE ROWS PROVE THE FINDER ALONE: on the code before the issue they
#        are red only because the proc is not there, which proves nothing of
#        the tab. What the tab and the form show is proved from MV2 on.
#   MV2  the card: `m1` given another meaning, not run again
#   MV3  the same cause beside it: a chain of rows, a row of another Kind,
#        capitals and blanks, the measurement switched off
#   MV4  what keeps its figure, as before: the neighbours that are not built
#   MV5  the Value column of the Measurements form reads the same
#   MV6  the row that reads the measurement AS ITS NET (issue 2179) keeps its
#        own sentence
#   MV7  the bench run again: the figures are back
#   MV8  (display) the session window: the Kind changed in the Measurements
#        form, OK, and the cells of the Measures tab
#   MV9  what the row reads NOW and did not IN THE RUN: both names of
#        `v(a,b)` in an Expression, a measurement moved in front, added in
#        front or switched on since the run
#   MV10 the row that reads the bench's NET, then and now, keeps its figure:
#        the measurement switched off in the run and now, one of another
#        analysis, one measured on a spectrum
#   MV11 the run's row is found by the ROW and what it read is asked of the
#        run's own copy: a switched-off row of the same name in front, a row
#        whose stored text is not letter for letter the run's; the bench run
#        again
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ase_meas_tab_follows_v_2235
#   tests/headless/run_suites.sh test_ase_meas_tab_follows_v_2235

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} {
    if {[catch {uplevel 1 $args} r]} { return "ERR:[string map [list \{ ( \} )] $r]" }
    return $r
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
set no_recent_files 1
set ::mv_bg {}
proc bgerror {msg} { lappend ::mv_bg $msg }
set scratch [test_scratch ase_meas_tab_follows_v_2235]

proc wr {path text} {
    file mkdir [file dirname $path]
    set f [open $path w]
    puts -nonewline $f $text
    close $f
    return $path
}

# =============================================================================
# THE FIXTURE
# =============================================================================
set SIM ngspice
set AN [list {type tran enabled 1 step 2u stop 3m} {type op enabled 1} {type ac enabled 1 start 1 stop 1e6 points 5}]
set H_TRAN [lindex [ase::analysis_handles [dict create analyses $AN]] 0]
set H_AC [lindex [ase::analysis_handles [dict create analyses $AN]] 2]
set NR [ase::ui::lbl_meas_notrun]
## a measurement of the transient over a Signal, and an Expression over other
## measurements
proc m {name kind {target v(a)} args} { return [list name $name kind $kind target $target analysis tran id $::H_TRAN {*}$args] }
proc p {name expr} { return [list name $name kind param expr $expr analysis tran id $::H_TRAN] }
## the same two on the AC analysis; a row switched off
proc mac {name kind {target v(a)}} { return [list name $name kind $kind target $target analysis ac id $::H_AC] }
proc pac {name expr} { return [list name $name kind param expr $expr analysis ac id $::H_AC] }
proc off {row} { return [linsert $row end enabled 0] }
proc fx_state {dir cell meas} {
    set st [ase::state_default]
    dict set st design [dict create lib L2235 cell $cell view schematic]
    dict set st rundir $dir
    dict set st analyses $::AN
    dict set st outputs {}
    dict set st measurements $meas
    return $st
}
## an ASCII results file: a transient of one net
proc mkraw {path} {
    set b "Title: 2235 fixture\nDate: Thu Jan  1 00:00:00 2026\n"
    append b "Plotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 3\n"
    append b "Variables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\nValues:\n"
    for {set i 0} {$i < 3} {incr i} { append b "$i\t[expr {$i * 1e-9}]\n\t[expr {1.0 + $i}]\n\n" }
    wr $path $b
}
## A run directory as a finished run leaves it. `ranmeas`: the measurements of
## the run's own list; `sidecar`: the measurement file's text; `nets` 1: the
## bench's netlist lies beside it (its one net is `a`), so the bench's nets are
## known to the reader of what a run measured.
set T0 [expr {[clock seconds] - 7200}]
proc mkrun {dir cell ranmeas sidecar {nets 0}} {
    global T0
    foreach f [glob -nocomplain -directory $dir ${cell}_ase.* $cell.spice] { file delete -force $f }
    file mkdir $dir
    file mtime [wr [file join $dir ${cell}_ase.spice] "* deck\n.end\n"] $T0
    if {$nets} { file mtime [wr [file join $dir $cell.spice] "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"] $T0 }
    set raw [file join $dir ${cell}_ase.raw]
    mkraw $raw
    file mtime $raw [expr {$T0 + 20}]
    file mtime [wr [file join $dir ${cell}_ase.log] "run\n\n=== exit 0 after 1.00 s ===\n"] [expr {$T0 + 21}]
    file mtime [wr [file join $dir ${cell}_ase.meas] $sidecar] [expr {$T0 + 15}]
    file mtime [wr [file join $dir ${cell}_ase.runstate] [ase::state_serialize [fx_state $dir $cell $ranmeas]]] [expr {$T0 + 1}]
    return $dir
}
## a session on <scratch>/<sub>; returns its key
proc mksession {sub cell meas} {
    set d [file normalize [file join $::scratch $sub]]
    set sp [file join $::scratch $sub.state]
    ase::state_save $sp [fx_state $d $cell $meas]
    set key L2235/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sp
    return $key
}
proc sess_meas {key rows} {
    set st [ase::session_state $key]
    dict set st measurements $rows
    ase::session_update $key $st
}
## what the Measures tab shows: its Value per row, in order
proc tab {key} { return [lmap r [ase::ui::meas_tab_rows $key] {lindex $r 2}] }
## the Value column of the Measurements form for the session's own list
proc form {key} { return [lmap e [ase::ui::meas_results_list $key] {ase::ui::meas_value_cell $e [ase::ui::meas_ran $key]}] }
## a run of the list `ran` that filed `side`; then the list is made `now` and
## the bench is NOT run again: {the tab after the run, the tab now, the form now}
set ::mv_n 0
proc after_edit {ran side now {nets 0}} {
    incr ::mv_n
    set d [file normalize [file join $::scratch r$::mv_n]]
    mkrun $d tb $ran $side $nets
    set key [mksession r$::mv_n tb $ran]
    set t0 [tab $key]
    sess_meas $key $now
    set out [list $t0 [tab $key] [form $key]]
    catch {ase::session_close $key}
    return $out
}
## the names ase::meas_v_front answers for the last row of the list `now`
## (or for its row called `who`) against a run of the list `ran`; `-` is its
## word for "the row reads a measurement now that it did not read in the run"
proc front {ran now {who {}}} {
    set st [fx_state /nowhere tb $now]
    set rs [fx_state /nowhere tb $ran]
    set row [lindex $now end]
    foreach r $now { if {$who ne {} && [ase::meas_name $r] eq $who} { set row $r } }
    return [lmap q [pcall ase::meas_v_front $::SIM $st $rs $row] {expr {$q eq {-} ? {-} : [ase::meas_name $q]}}]
}
set SIDE "ASE-MEAS\nm1 = 5\nd = 10\n"
set CARD_RAN [list [m m1 avg] [p d 2*v(m1)]]
set CARD_NOW [list [m m1 min] [p d 2*v(m1)]]

# =============================================================================
# MV1 -- THE FINDER
# =============================================================================
group MV1 {
    check "MV1 fixture: the simulator's catalogue holds the Kinds of the card (an Average, a Minimum, a Maximum over a Signal; an Expression over other measurements), and each answers with one number" \
        [lmap k {avg min max param} {ase::meas_kind_yields $SIM $k}] {number number number number}
    check "MV1 the card's rows: d = 2*v(m1) behind the measurement m1 reads that measurement; a row that names it bare (2*m1) is not this finder's (it is followed as a word, as before)" \
        [list [front $CARD_RAN $CARD_NOW] [front [list [m m1 avg] [p d 2*m1]] [list [m m1 min] [p d 2*m1]]]] {m1 {}}
    check "MV1 capitals and blanks aside (`2*V( m1 )` behind a measurement typed M1); two names in one text, each once; a Signal that is `v(m1)` whole (a Maximum of it)" \
        [list [front [list [m M1 avg] [p d {2*V( m1 )}]] [list [m M1 min] [p d {2*V( m1 )}]]] \
              [front [list [m m1 avg] [m m2 avg] [p d v(m1)+v(m2)-v(m1)]] [list [m m1 avg] [m m2 avg] [p d v(m1)+v(m2)-v(m1)]]] \
              [front [list [m m1 avg] [m top max v(m1)]] [list [m m1 min] [m top max v(m1)]]]] {M1 {m1 m2} m1}
    check "MV1 not answered: the measurement BEHIND the row; one that is gone or was given another name; another net; the row's own name" \
        [list [front [list [p d 2*v(m1)] [m m1 avg]] [list [p d 2*v(m1)] [m m1 min]] d] \
              [front $CARD_RAN [list [p d 2*v(m1)]]] \
              [front $CARD_RAN [list [m m1x avg] [p d 2*v(m1)]]] \
              [front [list [m m1 avg] [p d 2*v(a)]] [list [m m1 min] [p d 2*v(a)]]] \
              [front [list [m m1 avg] [p d 2*v(d)]] [list [m m1 min] [p d 2*v(d)]]]] {{} {} {} {} {}}
    check "MV1 not answered: another function around the name (`vdb(m1)`, `i(m1)`, `xv(m1)`), a longer name (`v(m10,a)`, `v(a,xm1)`)" \
        [lmap e {2*vdb(m1) 2*i(m1) 2*xv(m1) 2*v(m10,a) 2*v(a,xm1)} {front [list [m m1 avg] [p d $e]] [list [m m1 min] [p d $e]]}] {{} {} {} {} {}}
    check "MV1 both names of `v(a,b)` in an Expression (`2*v(m1,a)`, `2*v(a,m1)`, `V( m1 , m2 )`); not in a plain row's Signal (the simulator gives `v(m1,a)` there no figure with or without the measurement)" \
        [list [front [list [m m1 avg] [p d 2*v(m1,a)]] [list [m m1 min] [p d 2*v(m1,a)]]] \
              [front [list [m m1 avg] [p d 2*v(a,m1)]] [list [m m1 min] [p d 2*v(a,m1)]]] \
              [front [list [m m1 avg] [m m2 avg] [p d {V( m1 , m2 )}]] [list [m m1 avg] [m m2 avg] [p d {V( m1 , m2 )}]]] \
              [front [list [m m1 avg] [m top max v(m1,a)]] [list [m m1 min] [m top max v(m1,a)]]]] {m1 m1 {m1 m2} {}}
    check "MV1 `-` (the row reads it now and did not in the run): a measurement added in front since the run; moved in front since; switched on since" \
        [list [front [list [p d 2*v(m1)]] [list [m m1 avg] [p d 2*v(m1)]]] \
              [front [list [p d 2*v(m1)] [m m1 avg]] [list [m m1 avg] [p d 2*v(m1)]]] \
              [front [list [off [m m1 avg]] [p d 2*v(m1)]] [list [m m1 avg] [p d 2*v(m1)]]]] {- - -}
    set FFT [list name sp kind fft target v(a) analysis tran id $H_TRAN]
    check "MV1 not answered, the simulator does not read it at the row: switched off in the run and now; the row on another analysis (a plain row and an Expression); the measurement measured on a spectrum. Answered: switched off SINCE the run" \
        [list [front [list [off [m m1 avg]] [p d 2*v(m1)]] [list [off [m m1 min]] [p d 2*v(m1)]]] \
              [front [list [m m1 avg] [mac g max v(m1)]] [list [m m1 min] [mac g max v(m1)]]] \
              [front [list [m m1 avg] [pac h 2*v(m1)]] [list [m m1 min] [pac h 2*v(m1)]]] \
              [front [list $FFT [m m1 max v(a) on sp] [m top max v(m1)]] [list $FFT [m m1 min v(a) on sp] [m top max v(m1)]]] \
              [front $CARD_RAN [list [off [m m1 avg]] [p d 2*v(m1)]]]] {{} {} {} {} m1}
}

# =============================================================================
# MV2 -- THE CARD
# =============================================================================
group MV2 {
    lassign [after_edit $CARD_RAN $SIDE $CARD_NOW] t0 t1
    check "MV2 fixture: after the run the Measures tab shows the run's figures, 5 under m1 and 10 under d" $t0 {5 10}
    check "MV2 THE CARD: m1 an Average made a Minimum, the bench not run again: `not measured in this run` under m1 AND under d = 2*v(m1) (d kept the figure 10, computed from the old m1)" \
        $t1 [list $NR $NR]
    lassign [after_edit [list [m m1 avg] [p d 2*m1]] $SIDE [list [m m1 min] [p d 2*m1]]] t0 t1
    check "MV2 control: with d = 2*m1 (no `v( )`) both read `not measured in this run`, as before" $t1 [list $NR $NR]
    lassign [after_edit $CARD_RAN $SIDE $CARD_RAN] t0 t1
    check "MV2 control: nothing changed since the run: both keep their figures" $t1 {5 10}
    lassign [after_edit $CARD_RAN $SIDE [list [m m1 avg] [p d 3*v(m1)]]] t0 t1
    check "MV2 control: d itself edited: `not measured in this run` under d alone, as before" $t1 [list 5 $NR]
}

# =============================================================================
# MV3 -- THE SAME CAUSE BESIDE IT
# =============================================================================
group MV3 {
    set S3 "ASE-MEAS\nm1 = 5\nd = 10\ne = 30\n"
    lassign [after_edit [list [m m1 avg] [p d 2*v(m1)] [p e 3*d]] $S3 [list [m m1 min] [p d 2*v(m1)] [p e 3*d]]] t0 t1
    check "MV3 a row made of d (e = 3*d) follows it: all three read `not measured in this run` (d and e kept 10 and 30)" \
        [list $t0 $t1] [list {5 10 30} [list $NR $NR $NR]]
    lassign [after_edit [list [m m1 avg] [p d 2*v(m1)] [p e 3*v(d)]] $S3 [list [m m1 min] [p d 2*v(m1)] [p e 3*v(d)]]] t0 t1
    check "MV3 ...and a row that reads d through `v( )` in turn (e = 3*v(d))" $t1 [list $NR $NR $NR]
    lassign [after_edit [list [m m1 avg] [m top max v(m1)]] "ASE-MEAS\nm1 = 5\ntop = 5\n" [list [m m1 min] [m top max v(m1)]]] t0 t1
    check "MV3 a row of another Kind whose Signal is the measurement (top = the Maximum of v(m1), where m1 is no net of the bench): `not measured in this run` under both (top kept its figure)" \
        [list $t0 $t1] [list {5 5} [list $NR $NR]]
    lassign [after_edit [list [m M1 avg] [p d {2*V( m1 )}]] $SIDE [list [m M1 min] [p d {2*V( m1 )}]]] t0 t1
    check "MV3 capitals and blanks aside: M1 and `2*V( m1 )`" $t1 [list $NR $NR]
    lassign [after_edit $CARD_RAN $SIDE [list [linsert [m m1 avg] end enabled 0] [p d 2*v(m1)]]] t0 t1
    check "MV3 m1 switched off since the run: m1 says it is off and d reads `not measured in this run` (it kept 10: the next run gives it no measurement m1 to read)" \
        $t1 [list [ase::ui::lbl_meas_off] $NR]
}

# =============================================================================
# MV4 -- WHAT KEEPS ITS FIGURE, AS BEFORE
# =============================================================================
group MV4 {
    set got {}
    foreach {ran now} [list \
        [list [p d 2*v(m1)] [m m1 avg]]   [list [p d 2*v(m1)] [m m1 min]] \
        $CARD_RAN                         [list [m m1x avg] [p d 2*v(m1)]] \
        $CARD_RAN                         [list [p d 2*v(m1)]] \
        [list [m m1 avg] [p d 2*v(a)]]    [list [m m1 min] [p d 2*v(a)]] \
        [list [m m1 avg] [p d 2*vdb(m1)]] [list [m m1 min] [p d 2*vdb(m1)]] \
        [list [m m1 avg] [p d 2*i(m1)]]   [list [m m1 min] [p d 2*i(m1)]]] {
        lassign [after_edit $ran "ASE-MEAS\nm1 = 5\nd = 10\n" $now] t0 t1
        set i [lsearch -exact [lmap r $now {ase::meas_name $r}] d]
        lappend got [lindex $t1 $i]
    }
    check "MV4 d keeps the run's figure where it is not made of the changed measurement by this rule: m1 stands BEHIND d; m1 was given another name; m1 is gone; d reads another net; d reads it through `vdb( )` or `i( )`" \
        $got {10 10 10 10 10 10}
    lassign [after_edit [list [m a avg] [p d 2*v(a)]] "ASE-MEAS\na = 3\nd = 6\n" [list [p d 2*v(a)] [m a avg]] 1] t0 t1
    check "MV4 a measurement moved BEHIND d since the run (d then reads no measurement in front of it in today's list, as with one that is gone): d keeps the run's figure, as before" \
        [list $t0 $t1] {{3 6} {6 3}}
}

# =============================================================================
# MV9 -- WHAT THE ROW READS NOW AND DID NOT IN THE RUN
# =============================================================================
group MV9 {
    set S9 "ASE-MEAS\nm1 = 5\nm2 = 4\nd = 1\n"
    set L9 [list [m m1 avg] [m m2 avg v(b)] [p d v(m1,m2)]]
    lassign [after_edit $L9 $S9 [list [m m1 min] [m m2 avg v(b)] [p d v(m1,m2)]]] t0 t1 f1
    check "MV9 d = v(m1,m2) (the simulator files m1 - m2: it reads BOTH measurements): m1 made a Minimum, not run again: `not measured in this run` under m1 and under d, in the tab and in the form (d kept 1)" \
        [list $t0 $t1 $f1] [list {5 4 1} [list $NR 4 $NR] [list $NR 4 $NR]]
    lassign [after_edit $L9 $S9 [list [m m1 avg] [m m2 min v(b)] [p d v(m1,m2)]]] t0 t1 f1
    check "MV9 ...and the second name alike: m2 made a Minimum" [list $t1 $f1] [list [list 5 $NR $NR] [list 5 $NR $NR]]
    lassign [after_edit [list [m m1 avg] [m top max v(m1,a)]] "ASE-MEAS\nm1 = 5\n" [list [m m1 min] [m top max v(m1,a)]]] t0 t1
    check "MV9 control: a plain row whose Signal is `v(m1,a)` had no figure in the run and keeps what it said (not `not measured in this run`)" \
        [list [lindex $t0 0] [expr {[lindex $t0 1] ne {} && [lindex $t0 1] ne $NR}] [lindex $t1 0] [expr {[lindex $t1 1] eq [lindex $t0 1]}]] [list 5 1 $NR 1]
    lassign [after_edit [list [p d 2*v(a)] [m a avg]] "ASE-MEAS\nd = 6\na = 3\n" [list [m a avg] [p d 2*v(a)]] 1] t0 t1 f1
    check "MV9 a measurement MOVED in front of d since the run (d = 2*v(a) was twice the net; the next run makes it twice the average): `not measured in this run` under d, a keeps its figure (d kept 6)" \
        [list $t0 $t1 $f1] [list {6 3} [list 3 $NR] [list 3 $NR]]
    lassign [after_edit [list [p d 2*v(a)]] "ASE-MEAS\nd = 6\n" [list [m a avg] [p d 2*v(a)]] 1] t0 t1 f1
    check "MV9 a measurement ADDED in front of d since the run, under the name d reads: `not measured in this run` under the new row and under d (d kept 6)" \
        [list $t0 $t1 $f1] [list 6 [list $NR $NR] [list $NR $NR]]
    lassign [after_edit [list [p d 2*v(m1)]] "ASE-MEAS\nd = 10\n" $CARD_RAN] t0 t1
    check "MV9 ...the same where the name is no net of the bench (d kept 10)" $t1 [list $NR $NR]
    lassign [after_edit [list [off [m a avg]] [p d 2*v(a)]] "ASE-MEAS\nd = 6\n" [list [m a avg] [p d 2*v(a)]] 1] t0 t1 f1
    check "MV9 a measurement in front switched ON since the run (it was off in the run: d was twice the net): `not measured in this run` under both (d kept 6)" \
        [list $t0 $t1 $f1] [list [list [ase::ui::lbl_meas_off] 6] [list $NR $NR] [list $NR $NR]]
}

# =============================================================================
# MV10 -- THE ROW THAT READS THE BENCH'S NET, THEN AND NOW, KEEPS ITS FIGURE
# =============================================================================
group MV10 {
    lassign [after_edit [list [off [m a avg]] [m top max v(a)] [p e v(a)+v(a)]] "ASE-MEAS\ntop = 3\ne = 6\n" \
                        [list [off [m a min]] [m top max v(a)] [p e v(a)+v(a)]] 1] t0 t1 f1
    check "MV10 a switched off in the run AND now, its Kind edited while off: top = the Maximum of v(a) and e = v(a)+v(a) read the NET then and now and keep 3 and 6, in the tab and in the form" \
        [list $t0 $t1 [lrange $f1 1 2]] [list [list [ase::ui::lbl_meas_off] 3 6] [list [ase::ui::lbl_meas_off] 3 6] {3 6}]
    lassign [after_edit [list [m a avg] [mac g max v(a)] [pac h 2*v(a)]] "ASE-MEAS\na = 5\ng = 0.9\nh = 1.8\n" \
                        [list [m a min] [mac g max v(a)] [pac h 2*v(a)]] 1] t0 t1 f1
    check "MV10 a of the TRANSIENT edited; g = the Maximum of v(a) and h = 2*v(a) on the AC analysis read the net of their own analysis and keep their figures" \
        [list $t0 [lindex $t1 0] [expr {[lrange $t1 1 2] eq [lrange $t0 1 2]}] [expr {[lrange $f1 1 2] eq [lrange $t0 1 2]}]] [list {5 0.9 1.8} $NR 1 1]
    set FFT [list name sp kind fft target v(a) analysis tran id $H_TRAN]
    lassign [after_edit [list $FFT [m a max v(a) on sp] [m top max v(a)]] "ASE-MEAS\na = 0.5\ntop = 3\n" \
                        [list $FFT [m a min v(a) on sp] [m top max v(a)]] 1] t0 t1 f1
    check "MV10 a measured ON a spectrum, edited; top = the Maximum of v(a), a plain row stored behind it, is written in FRONT of it in the deck and keeps 3" \
        [list $t0 $t1 $f1] [list {0.5 3} [list $NR 3] [list {} $NR 3]]
    lassign [after_edit [list [off [m m1 avg]] [m top max v(b)] [p sum1 v(m1)+v(b)]] "ASE-MEAS\ntop = 3\n" \
                        [list [off [m m1 min]] [m top max v(b)] [p sum1 v(m1)+v(b)]]] t0 t1
    check "MV10 m1 no net, off in the run and now, edited: sum1 = v(m1)+v(b) had no figure in the run and keeps what it said of that (not `not measured in this run`). The row is called sum1 and not e: a simulator files its own constant under e" \
        [list [lindex $t0 1] [expr {[lindex $t0 2] ne {} && [lindex $t0 2] ne $NR}] [expr {[lindex $t1 2] eq [lindex $t0 2]}]] {3 1 1}
}

# =============================================================================
# MV5 -- THE VALUE COLUMN OF THE MEASUREMENTS FORM
# =============================================================================
group MV5 {
    lassign [after_edit $CARD_RAN $SIDE $CARD_NOW] t0 t1 f1
    check "MV5 the card in the Value column of the Measurements form: `not measured in this run` under m1 and under d, as in the tab (d kept 10 there too)" \
        [list $f1 [expr {$f1 eq $t1}]] [list [list $NR $NR] 1]
    lassign [after_edit $CARD_RAN $SIDE $CARD_RAN] t0 t1 f1
    check "MV5 control: nothing changed since the run: the form shows the run's figures" $f1 {5 10}
}

# =============================================================================
# MV6 -- THE ROW THAT READS THE MEASUREMENT AS ITS NET KEEPS ITS SENTENCE
# =============================================================================
group MV6 {
    set L  [list [m a avg] [m top max v(a)] [p e v(a)+v(a)]]
    set L2 [list [m a min] [m top max v(a)] [p e v(a)+v(a)]]
    set why [ase::meas_name_shadowed_line a]
    lassign [after_edit $L "ASE-MEAS\na = 5\ntop = 5\ne = 10\n" $L2 1] t0 t1
    check "MV6 fixture: on a bench that has the net a, behind the measurement a the row top = the Maximum of v(a) has no figure and says why (issue 2179); the Expression e = v(a)+v(a) uses the measurement and shows its figure" \
        $t0 [list 5 $why 10]
    check "MV6 a made a Minimum, not run again: top keeps the sentence of issue 2179, word for word, and e reads `not measured in this run` (e kept 10)" \
        $t1 [list $NR $why $NR]
}

# =============================================================================
# MV11 -- THE RUN'S ROW IS FOUND BY THE ROW, AND ASKED OF THE RUN'S OWN COPY
# =============================================================================
group MV11 {
    set OFFL [ase::ui::lbl_meas_off]
    set L [list [off [m d max]] [m m1 avg] [p d 2*v(m1)]]
    lassign [after_edit $L $SIDE $L] t0 t1 f1
    check "MV11 a switched-off row of the ROW'S OWN name in front (d off, a Maximum; m1; d = 2*v(m1)), nothing edited since the run: d shows the run's figure, in the tab and in the form (it read `not measured in this run` after every run)" \
        [list $t0 $t1 $f1] [list [list $OFFL 5 10] [list $OFFL 5 10] [list {} 5 10]]
    set L [list [off [m m1 max]] [m m1 avg] [p d 2*v(m1)]]
    lassign [after_edit $L $SIDE $L] t0 t1 f1
    check "MV11 a switched-off row of the MEASUREMENT'S name in front (m1 off, a Maximum; m1 = Average; d = 2*v(m1)), nothing edited: d shows the run's figure (the same fault)" \
        [list $t0 $t1 $f1] [list [list $OFFL 5 10] [list $OFFL 5 10] [list {} 5 10]]
    lassign [after_edit $L $SIDE [list [off [m m1 max]] [m m1 min] [p d 2*v(m1)]]] t0 t1
    check "MV11 ...and with the m1 that reaches the deck made a Minimum: `not measured in this run` under it and under d (the off row is stepped over, not taken for the measurement)" \
        $t1 [list $OFFL $NR $NR]
    set got {}
    foreach drow [list [linsert [p d 2*v(m1)] end enabled 1] [linsert [p d 2*v(m1)] end memo kept] [p d {2*v(m1) }]] {
        lassign [after_edit $CARD_RAN $SIDE [list [m m1 avg] $drow]] t0 t1 f1
        lappend got [list $t1 $f1]
    }
    check "MV11 the row d stored in another text than the run's copy and the same row by the product's own compare (`enabled 1` written out; a key the compare does not read; a blank behind the Expression's text), m1 untouched: d keeps the run's figure (each read `not measured in this run`)" \
        $got {{{5 10} {5 10}} {{5 10} {5 10}} {{5 10} {5 10}}}
    lassign [after_edit [list [off [m a max]] [p d 2*v(a)]] "ASE-MEAS\nd = 6\n" [list [off [m a max]] [m a avg] [p d 2*v(a)]] 1] t0 t1
    check "MV11 rulings 1 (b) and (c) stand beside a switched-off row of the name: a measurement that reaches the deck ADDED in front since the run: `not measured in this run` under it and under d" \
        $t1 [list $OFFL $NR $NR]
    lassign [after_edit [list [off [m a max]] [p d 2*v(a)] [m a avg]] "ASE-MEAS\nd = 6\na = 3\n" [list [off [m a max]] [m a avg] [p d 2*v(a)]] 1] t0 t1
    check "MV11 ...and MOVED in front since the run: the sentence under d, a keeps its figure" $t1 [list $OFFL 3 $NR]
    set d [file normalize [file join $scratch again1]]
    set RAN1 [list [p d 2*v(a)] [m a avg]]
    set NOW1 [list [m a avg] [p d 2*v(a)]]
    mkrun $d tb $RAN1 "ASE-MEAS\nd = 6\na = 3\n" 1
    set key [mksession again1 tb $RAN1]
    sess_meas $key $NOW1
    set t1 [tab $key]
    mkrun $d tb $NOW1 "ASE-MEAS\na = 3\nd = 8\n" 1
    check "MV11 the bench run again after a measurement was moved in front (ruling 1): the mark is gone and both rows show the new run's figures" \
        [list $t1 [tab $key] [form $key]] [list [list 3 $NR] {3 8} {3 8}]
    catch {ase::session_close $key}
    set L [list [off [m d max]] [m m1 avg] [p d 2*v(m1)]]
    set d [file normalize [file join $scratch again2]]
    mkrun $d tb $L $SIDE
    set key [mksession again2 tb $L]
    set t1 [tab $key]
    mkrun $d tb $L "ASE-MEAS\nm1 = 7\nd = 14\n"
    check "MV11 ...and on the list with the switched-off row of the row's name: after each run d shows that run's figure" \
        [list $t1 [tab $key]] [list [list $OFFL 5 10] [list $OFFL 7 14]]
    catch {ase::session_close $key}
}

# =============================================================================
# MV7 -- THE BENCH RUN AGAIN
# =============================================================================
group MV7 {
    set d [file normalize [file join $scratch again]]
    mkrun $d tb $CARD_RAN $SIDE
    set key [mksession again tb $CARD_RAN]
    sess_meas $key $CARD_NOW
    set t1 [tab $key]
    mkrun $d tb $CARD_NOW "ASE-MEAS\nm1 = 1\nd = 2\n"
    check "MV7 the bench run again with m1 a Minimum: the mark is gone and both rows show the new run's figures" \
        [list $t1 [tab $key] [form $key]] [list [list $NR $NR] {1 2} {1 2}]
    catch {ase::session_close $key}
}

# =============================================================================
# MV8 -- THE SESSION WINDOW (display arm)
# =============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
    puts "skip: MV8 the session window and its Measurements form need a display (the arm without one reads what the tab and the form's Value column show in MV2 to MV7)"
} else {
    group MV8 {
        set d [file normalize [file join $scratch mw]]
        mkrun $d tb $CARD_RAN $SIDE
        set key [mksession mw tb $CARD_RAN]
        set top [ase::ui::open $key L2235 tb mw]
        update
        set mtv $top.body.outs.tv
        check "MV8 fixture: the Measures tab of the session window shows the run's figures under m1 and d" \
            [list [$mtv children {}] [$mtv set m0 value] [$mtv set m1 value]] \
            [list {m0 m1} [ase::format_value 5] [ase::format_value 10]]
        ase::ui::measurements_dialog $key 0
        update
        set mw $top.meas
        check "MV8 fixture: the Measurements form is up on m1, an Average, and its Value column shows the run's figures" \
            [list [pcall $mw.form.name get] [pcall $mw.form.kind get] [$mw.rows set 0 value] [$mw.rows set 1 value]] \
            [list m1 [ase::meas_kind_label $SIM avg] 5 10]
        $mw.form.kind set [ase::meas_kind_label $SIM min]
        event generate $mw.form.kind <<ComboboxSelected>>
        update
        ase::ui::meas_harvest $key
        ase::ui::meas_fill $key
        check "MV8 the Kind of m1 made a Minimum in the form: its Value column reads `not measured in this run` under m1 AND under d (d kept 10); the tab still shows the stored rows until OK" \
            [list [$mw.rows set 0 value] [$mw.rows set 1 value] [$mtv set m0 value] [$mtv set m1 value]] \
            [list $NR $NR [ase::format_value 5] [ase::format_value 10]]
        $mw.btns.proceed invoke
        update
        check "MV8 OK: the form is gone, the state holds the Minimum, and the Measures tab reads `not measured in this run` under m1 AND under d (d kept 10)" \
            [list [winfo exists $mw] [ase::state_get [lindex [ase::meas_rows [ase::session_state $key]] 0] kind] \
                  [$mtv set m0 value] [$mtv set m1 value]] [list 0 min $NR $NR]
        mkrun $d tb [ase::meas_rows [ase::session_state $key]] "ASE-MEAS\nm1 = 1\nd = 2\n"
        ase::ui::populate $key
        update
        check "MV8 the bench run again: both cells show the new run's figures" \
            [list [$mtv set m0 value] [$mtv set m1 value]] [list [ase::format_value 1] [ase::format_value 2]]
        catch {ase::ui::close $key} ; update
        catch {ase::session_close $key}
    }
}

if {[llength $::mv_bg]} { puts "FAIL: background errors -> $::mv_bg : FAIL" ; incr fail }
catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
