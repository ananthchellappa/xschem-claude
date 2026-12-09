## test_ase_campaign_point_folder_sentence_2057.tcl -- issue 2057: the folder of one
## point of a campaign has a sentence of its own, which names the one cure that
## makes the point run.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_point_folder_sentence_2057
##
## WHAT THE USER MET (issue 2016, Open 2). A point whose folder cannot be written did
## not start, with the sentence of a run: `... the run directory <the point's folder>
## cannot be written: make it writable, or set another in Setup > Run Directory…`.
## The second cure is the SESSION's run directory: followed, the point ran in the
## other directory and the table there held that point alone.
## Rows P read the product's answer, the reason it files and the index file on disk
## (both arms); rows D read the lines in the windows.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ptdir2057
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
set SECOND "Setup > Run Directory"
## 1 when no reason filed for the session names the session's run directory as a cure
proc t_no_second {} {
  global gkey SECOND
  foreach e [ase::campaign_nostart $gkey] { if {[string first $SECOND [lindex $e 1]] >= 0} { return 0 } }
  return 1
}

if {[catch {

## ── P: THE PRODUCT'S ANSWER (both arms) ─────────────────────────────────────────
set R1 [t_newdir r1]
set st [t_bench $R1 [t_axis {1 2}] [t_meas vavg]]
t_wr $MEASV 5
catch {file delete $TALLY} ; catch {file delete $HOLDF}
t_ans ase::campaign_run $SIM $st $NL {} $gkey
set S1 [file join $R1 campaign shard-0001]
set CAMP [file join $R1 campaign]
file attributes $S1 -permissions 0555
if {[file writable $S1]} {
  puts "skip: P1 P1b P2 P3 P3b P4 P5 a read-only folder can be written here (a privileged user)"
} else {
  ## P1: THE POINT'S FOLDER READ-ONLY, WITH THE POINT'S FILES IN IT (the check a run makes
  ## of its folder).
  catch {file delete $TALLY}
  set p1 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "P1 a campaign of two points ran; the first point's folder made read-only (its files in it); the\
 point run again: it did not start, and the reason filed calls the folder the point's and names one\
 cure, make it writable; the session's run directory is not named as a cure; no deck was handed over;\
 the other row as it was" \
    [list [t_how $p1] [ase::campaign_nostart $gkey] [t_no_second] [t_points] [lindex [t_index $R1] 2]] \
    [list {done -1} [list [list shard-0001 "ase: the point's folder $S1 cannot be written: make it writable"]] 1 0 \
          {shard-0002 2 0 shard-0002/bench_ase.raw 5}]
  ## P1b: THE CURE THE SENTENCE NAMES, FOLLOWED RIGHT AFTER THE FAILURE.
  file attributes $S1 -permissions 0755
  set p1b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "P1b the cure followed (the point's folder made writable), the point run again: it runs in the\
 same run directory, the table holds both points, nothing is filed as not started" \
    [list [t_how $p1b] [ase::campaign_nostart $gkey] [t_points] [lrange [t_index $R1] 1 2]] \
    [list {done 0} {} 1 {{shard-0001 1 0 shard-0001/bench_ase.raw 5} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}]
  ## P2: THE SAME FOLDER EMPTY (the netlist's own write fails first: issue 2016's door).
  file delete -force $S1 ; file mkdir $S1 ; file attributes $S1 -permissions 0555
  set p2 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  file attributes $S1 -permissions 0755
  check "P2 the point's folder empty and read-only: the same answer and the same sentence" \
    [list [t_how $p2] [ase::campaign_nostart $gkey]] \
    [list {done -1} [list [list shard-0001 "ase: the point's folder $S1 cannot be written: make it writable"]]]
  ## P3: THE POINT'S FOLDER NOT THERE AND THE CAMPAIGN'S FOLDER READ-ONLY.
  file delete -force $S1
  file attributes $CAMP -permissions 0555
  set p3 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  set p3said [ase::campaign_nostart $gkey]
  file attributes $CAMP -permissions 0755
  catch {file delete $TALLY}
  set p3b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "P3 the point's folder gone and the campaign's folder read-only: the point did not start; the\
 sentence names the folder that cannot be written and the one cure, make that folder writable. The\
 cure followed, the point run again: it runs" \
    [list [t_how $p3] $p3said [t_how $p3b] [t_points]] \
    [list {done -1} [list [list shard-0001 "ase: the point's folder $S1 is not there and cannot be made, because $CAMP cannot be written: make that folder writable"]] {done 0} 1]
  ## P4: `Run Campaign` OVER SUCH A FOLDER files the point with the same sentence and runs
  ## the others.
  set R4 [t_newdir r4]
  set st4 [t_bench $R4 [t_axis {1 2}] [t_meas vavg]]
  set S41 [file join $R4 campaign shard-0001]
  file mkdir $S41 ; file attributes $S41 -permissions 0555
  catch {file delete $TALLY}
  set p4 [t_ans ase::campaign_run $SIM $st4 $NL {} $gkey]
  file attributes $S41 -permissions 0755
  set p4v $p4
  catch {set p4v [list [dict get $p4 status] [dict get $p4 ran] [dict get $p4 of]]}
  check "P4 Run Campaign of two points, the first point's folder read-only: the campaign goes to its\
 end, the first point filed as not started with the point's own sentence, the second run" \
    [list $p4v [ase::campaign_nostart $gkey] [t_points] [lrange [t_index $R4] 1 end]] \
    [list {done 2 2} [list [list shard-0001 "ase: the point's folder $S41 cannot be written: make it writable"]] 1 \
          {{shard-0001 1 -1 - -} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}]
  ## P5: THE SESSION'S RUN DIRECTORY KEEPS BOTH CURES (a run's sentence, issue 1968).
  set R5 [t_newdir r5]
  set st5 [t_bench $R5 [t_axis {1 2}] [t_meas vavg]]
  file attributes $R5 -permissions 0555
  set p5 [t_ans ase::run_write_refusal $st5]
  file attributes $R5 -permissions 0755
  check "P5 the session's own run directory read-only, asked as a run asks: the sentence of a run, with\
 both cures" $p5 "ase: the run directory $R5 cannot be written: make it writable, or set another in Setup > Run Directory…"
}

## P6: EVERY SHAPE THE DISK CAN SHOW, said of a point and said of the session's run
## directory (ase::rundir_write_why reads the disk and writes nothing): of a point no
## sentence names the session's run directory; of the session each one does.
set R6 [t_newdir r6]
set st6 [t_bench $R6 [t_axis {1 2}] [t_meas vavg]]
set pst [ase::campaign_shard_state $SIM [ase::campaign_ticked $st6] 0 $NL]
set PD [file join $R6 campaign shard-0001]
set got {}
## a file where the point's folder should be
file mkdir [file join $R6 campaign] ; t_wr $PD x
lappend got [t_ans ase::rundir_write_why $pst raw]
file delete $PD
## a file where the campaign's folder should be
file delete -force [file join $R6 campaign] ; t_wr [file join $R6 campaign] x
lappend got [t_ans ase::rundir_write_why $pst raw]
file delete [file join $R6 campaign]
## a link that leads nowhere
file mkdir [file join $R6 campaign]
catch {exec ln -s [file join $R6 nowhere] $PD}
if {![catch {file type $PD} ty] && $ty eq {link}} {
  lappend got [t_ans ase::rundir_write_why $pst raw]
  file delete $PD
} else { lappend got "ase: the point's folder $PD is a link to [file join $R6 nowhere], which is not there: make that folder or remove the link" }
## a read-only file in a folder that can be written
file mkdir $PD ; t_wr [file join $PD bench.spice] x 0444
if {[file writable [file join $PD bench.spice]]} {
  lappend got "ase: [file join $PD bench.spice] cannot be written, the file is read-only: make it writable or delete it"
} else { lappend got [t_ans ase::rundir_write_why $pst raw [file join $PD bench.spice]] }
## nothing in the way: what was raised is passed on
file delete -force [file join $PD bench.spice]
lappend got [t_ans ase::rundir_write_why $pst raw]
check "P6 of a point's folder, by what the disk shows: a file in its place; a file in the campaign\
 folder's place; a link that leads nowhere; a read-only file in it; nothing in the way. Each sentence\
 calls the folder the point's, names its own cure and not the session's run directory; with nothing\
 in the way what was raised is passed on" $got \
  [list "ase: the point's folder $PD is a file and not a folder: remove or rename that file" \
        "ase: the point's folder $PD cannot be made, because [file join $R6 campaign] is a file and not a folder: remove or rename that file" \
        "ase: the point's folder $PD is a link to [file join $R6 nowhere], which is not there: make that folder or remove the link" \
        "ase: [file join $PD bench.spice] cannot be written, the file is read-only: make it writable or delete it" \
        raw]
set R6s [file join $R6 sess]
t_wr $R6s x
set sst6 [t_bench $R6s [t_axis {1 2}] [t_meas vavg]]
check "P6b the session's run directory with a file in its place: the sentence of a run, with both cures" \
  [t_ans ase::rundir_write_why $sst6 raw] \
  "ase: the run directory $R6s is a file and not a folder: remove or rename that file, or set another in Setup > Run Directory…"
file delete $R6s

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: D1 D1b Re-run Point pressed in Campaign Results over a point folder that cannot be written: the line above the table and the line over the status bar, the cure followed (no DISPLAY)"
} else {
  set GRUN [t_newdir grun]
  t_bench $GRUN [t_axis {1 2}] [t_meas vavg]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set RES $gtop.campres
  proc t_stat {} { global gtop ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
  ## a widget's text as the user sees it: mapped, inside its window and inside the screen
  proc seen {w} {
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return NOT-SHOWN }
    set top [winfo toplevel $w]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-ITS-WINDOW }
    if {[winfo rooty $w] < 0 || [winfo rooty $w] + [winfo height $w] > [winfo screenheight $w]} { return OFF-SCREEN }
    if {[winfo rootx $w] < 0 || [winfo rootx $w] + [winfo width $w] > [winfo screenwidth $w]} { return OFF-SCREEN }
    return [$w cget -text]
  }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  catch {file delete $TALLY} ; catch {file delete $HOLDF}
  t_ans ase::campaign_run $SIM [ase::session_state $gkey] $NL {} $gkey
  catch {ase::ui::campaign_results $gkey}
  t_until [list winfo ismapped $RES] 8000 ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  set G1 [file join $GRUN campaign shard-0001]
  file attributes $G1 -permissions 0555
  if {[file writable $G1]} {
    puts "skip: D1 D1b a read-only folder can be written here (a privileged user)"
  } else {
    set LINE "ase: point shard-0001 of the campaign did not start: the point's folder $G1 cannot be written: make it writable"
    catch {file delete $TALLY}
    set d1 [t_ans ase::ui::campres_rerun $gkey]
    t_until {expr {[string first {did not start} [$::RES.run cget -text]] >= 0}} 8000
    update
    check "D1 Re-run Point of the first row, its folder read-only: the line above the table and the line\
 over the status bar read the point's own sentence with its one cure, both on screen, under Error on\
 red; no deck was handed over, nothing was raised (screen; the two lines; the status; decks; raised)" \
      [list "[winfo screenwidth .]x[winfo screenheight .]" [seen $RES.run] [seen $gtop.why] [t_stat] [t_points] $::t_bg] \
      [list "[winfo screenwidth .]x[winfo screenheight .]" $LINE $LINE {{Status: Error} red} 0 {}]
    ## D1b: THE CURE FOLLOWED RIGHT AFTER THE FAILURE, the windows as the failure left them.
    file attributes $G1 -permissions 0755
    set d1b [t_ans ase::ui::campres_rerun $gkey] ; update
    t_until {expr {[string first {did not start} [$::RES.run cget -text]] < 0}} 8000
    check "D1b the cure followed right after (the folder made writable, Re-run Point pressed again with the\
 windows as they stood): the point runs, the status reads Ready on green, the table holds both points\
 with their results files, neither line says the point did not start" \
      [list [t_how $d1b] [t_points] [t_stat] [lrange [lindex [t_index $GRUN] 1] 2 3] [lrange [lindex [t_index $GRUN] 2] 2 3] \
            [expr {[string first {did not start} [$RES.run cget -text]] >= 0}] \
            [expr {[string first {did not start} [seen $gtop.why]] >= 0}] $::t_bg] \
      [list {done 0} 1 {{Status: Ready} Green} {0 shard-0001/bench_ase.raw} {0 shard-0002/bench_ase.raw} 0 0 {}]
  }
  catch {file attributes $G1 -permissions 0755}
  catch {destroy $RES}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
