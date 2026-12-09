## test_ase_rerun_point_empty_folder_2016.tcl -- issue 2016: `Re-run Point` (and a
## campaign's point) whose folder takes no netlist did not start, and says so with
## the cure, whatever the folder holds.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_rerun_point_empty_folder_2016
##
## WHAT THE USER MET. `Re-run Point` of a point whose folder held no file and could
## not be written said the system's own words over the status bar and above the
## table (`couldn't open ".../campaign/shard-0001/bench.spice": permission denied`),
## with no cure. With the point's files in the folder the seventh round's sentence
## was said (issue 1968): `ase: point shard-0001 of the campaign did not start: the
## run directory ... cannot be written: make it writable, or set another in Setup >
## Run Directory...`. The same failure, two readings. (Since issue 2057 the sentence
## of a point's folder is its own: `the point's folder ... cannot be written: make it
## writable`, and the rows below read that.)
## Rows C read the product's answer and the index file on disk (both arms); rows D
## press in the windows.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name rerun2016
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

## what a re-run answered: {status exit}, or what it raised
proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
## issue 2057: a point's folder has a sentence of its own, which names the one cure
## that makes the point run; "or set another in Setup > Run Directory…" is the
## session's run directory and is no longer said of a point

if {[catch {

## ── C: THE PRODUCT'S ANSWER AND THE INDEX FILE ON DISK (both arms) ──────────────
set R1 [t_newdir r1]
set st [t_bench $R1 [t_axis {1 2}] [t_meas vavg]]
t_wr $MEASV 5
catch {file delete $TALLY} ; catch {file delete $HOLDF}
t_ans ase::campaign_run $SIM $st $NL {} $gkey
set S1 [file join $R1 campaign shard-0001]
set CAMP [file join $R1 campaign]
set c0 [lrange [t_index $R1] 1 end]
file delete -force $S1 ; file mkdir $S1 ; file attributes $S1 -permissions 0555
if {[file writable $S1]} {
  puts "skip: C1 C1b C2 C3 C3b C4 C5 C6 a read-only folder can be written here (a privileged user)"
} else {
  set SAID1 "ase: the point's folder $S1 cannot be written: make it writable"
  ## C1: THE POINT'S FOLDER EMPTY AND READ-ONLY. The point did not start; the reason is
  ## the sentence with the cure; no deck was handed over; the row reads as a point that
  ## did not start, the other row as it was.
  catch {file delete $TALLY}
  set c1 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "C1 a campaign of two points ran; the first point's folder emptied and made read-only; the\
 point run again: it did not start (exit code -1), the reason filed for the session is the\
 sentence with its cure, no deck was handed to the simulator, the row reads -1 and no results\
 file, the other row as it was" \
    [list [lindex $c0 1] [t_how $c1] [ase::campaign_nostart $gkey] [t_points] [lrange [t_index $R1] 1 end]] \
    [list {shard-0002 2 0 shard-0002/bench_ase.raw 5} {done -1} [list [list shard-0001 $SAID1]] 0 \
          {{shard-0001 1 -1 - -} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}]
  ## C1b: THE CURE FOLLOWED RIGHT AFTER THE FAILURE: the folder made writable, the point
  ## run again.
  file attributes $S1 -permissions 0755
  set c1b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "C1b the cure followed (the folder made writable), the point run again: it runs, its row\
 names its results file, nothing is filed as not started" \
    [list [t_how $c1b] [ase::campaign_nostart $gkey] [t_points] [lindex [t_index $R1] 1]] \
    [list {done 0} {} 1 {shard-0001 1 0 shard-0001/bench_ase.raw 5}]
  ## C2: THE SAME FOLDER WITH THE POINT'S FILES IN IT (the seventh round's case) READS
  ## THE SAME.
  file attributes $S1 -permissions 0555
  set c2 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  file attributes $S1 -permissions 0755
  check "C2 the folder read-only with the point's files in it: the same answer and the same sentence" \
    [list [t_how $c2] [ase::campaign_nostart $gkey]] [list {done -1} [list [list shard-0001 $SAID1]]]
  ## C3: THE POINT'S FOLDER NOT THERE AND THE CAMPAIGN'S FOLDER READ-ONLY (the folder
  ## cannot be made): raised `can't create directory`. In a run directory whose point
  ## folder has a path of 120 characters or more, as a workarea's has: the sentence
  ## names two paths, and THE LINE THE WINDOWS SHOW (ase::ui::camp_nostart_line: the
  ## Campaign form's note, the line above the table, the line over the status bar) cut
  ## the cure off its end. The paths lose their middles there and the cure stays whole;
  ## what the Command window is told (the reason core files) is whole.
  set pad [expr {120 - [string length [file join $scratch r3 campaign shard-0001]]}]
  set R3 [t_newdir r3[string repeat x [expr {$pad > 0 ? $pad : 0}]]]
  set st3 [t_bench $R3 [t_axis {1 2}] [t_meas vavg]]
  t_ans ase::campaign_run $SIM $st3 $NL {} $gkey
  set S3 [file join $R3 campaign shard-0001] ; set CAMP3 [file join $R3 campaign]
  file delete -force $S3
  file attributes $CAMP3 -permissions 0555
  set c3 [t_ans ase::campaign_rerun $SIM $st3 $NL 0 $gkey]
  file attributes $CAMP3 -permissions 0755
  set WHOLE3 "ase: the point's folder $S3 is not there and cannot be made, because $CAMP3 cannot be written: make that folder writable"
  set shown3 [t_ans ase::ui::camp_nostart_line $gkey]
  set HEAD3 "ase: point shard-0001 of the campaign did not start: "
  set TAIL3 " cannot be written: make that folder writable (the Command window has the whole reason)"
  check "C3 the point's folder gone and the campaign's folder read-only, the point folder's path of 120\
 characters or more: the point did not start; the reason filed (what the Command window is told) is\
 whole, with both paths and the cure; the line the windows show keeps the cure whole and the start and\
 the end of the point's folder, shortens a path in its middle, says that the Command window has the\
 whole reason, and its reason is no longer than the windows' limit (the path's length; the answer;\
 the reason filed; the line's start; its end; a path shortened; the folder's end kept; the limit held)" \
    [list [expr {[string length $S3] >= 120}] [t_how $c3] [ase::campaign_nostart $gkey] \
          [string equal -length [string length "${HEAD3}the point's folder /"] "${HEAD3}the point's folder /" $shown3] \
          [expr {[string range $shown3 end-[expr {[string length $TAIL3] - 1}] end] eq $TAIL3}] \
          [expr {[string first "…" [string range $shown3 0 end-[string length $TAIL3]]] >= 0}] \
          [expr {[string first "campaign/shard-0001 is not there and cannot be made, because /" $shown3] >= 0}] \
          [expr {[string length $shown3] - [string length $HEAD3] - [string length " (the Command window has the whole reason)"] <= [ase::ui::camp_nostart_max]}]] \
    [list 1 {done -1} [list [list shard-0001 $WHOLE3]] 1 1 1 1 1]
  ## C3b: THE SAME WITH BLANKS IN THE PATH (a folder's name can hold one). The shortening
  ## went by words and left such a path whole, so the cure was cut off again. No campaign
  ## is run here: the table's file is there, the point's folder is not, the campaign's
  ## folder is read-only.
  set R3b [t_newdir "r3 with blanks in its name [string repeat {and more } 10]end"]
  set st3b [t_bench $R3b [t_axis {1 2}] [t_meas vavg]]
  set CAMP3b [file join $R3b campaign]
  file mkdir $CAMP3b ; t_wr [file join $CAMP3b index.tsv] {}
  file attributes $CAMP3b -permissions 0555
  set c3b [t_ans ase::campaign_rerun $SIM $st3b $NL 0 $gkey]
  file attributes $CAMP3b -permissions 0755
  set shown3b [t_ans ase::ui::camp_nostart_line $gkey]
  check "C3b the same failure in a run directory whose path holds blanks and is longer still: the line the windows show keeps the cure whole and says that the Command window has the whole reason (the path's length; a blank in it; the answer; the line's end; a path shortened; the point's name kept)" \
    [list [expr {[string length [file join $CAMP3b shard-0001]] >= 150}] [expr {[string first { } $CAMP3b] >= 0}] [t_how $c3b] \
          [expr {[string range $shown3b end-[expr {[string length $TAIL3] - 1}] end] eq $TAIL3}] \
          [expr {[string first "\u2026" [string range $shown3b 0 end-[string length $TAIL3]]] >= 0}] \
          [expr {[string first "shard-0001 is not there and cannot be made, because /" $shown3b] >= 0}]] \
    {1 1 {done -1} 1 1 1}
  ## C4: THE POINT'S NETLIST READ-ONLY IN A FOLDER THAT CAN BE WRITTEN. It said the system's
  ## words (`couldn't open ... permission denied`). The sentence with the cure is RAISED
  ## now: nothing is filed as not started and the table on disk is put back as it stood
  ## (issue 1985: the point's earlier results are still there). The cure followed (the
  ## file deleted, as the sentence says): the point runs.
  t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
  set NLF [file join $S1 bench.spice]
  set had [file isfile $NLF]
  set idx4 [t_rd [file join $CAMP index.tsv]]
  catch {file attributes $NLF -permissions 0444}
  set c4 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  set c4said [ase::campaign_nostart $gkey]
  set same4 [expr {[t_rd [file join $CAMP index.tsv]] eq $idx4}]
  catch {file attributes $NLF -permissions 0644} ; file delete -force $NLF
  set c4b [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  check "C4 the point's netlist read-only in a folder that can be written: the sentence that names the\
 file and the cure is raised (no line of the system's), nothing is filed as not started, the table on\
 disk is as it stood; the file deleted as it says: the point runs" \
    [list $had $c4 $c4said $same4 [t_how $c4b]] \
    [list 1 "RAISED:ase: $NLF cannot be written, the file is read-only: make it writable or delete it" {} 1 {done 0}]
  ## C6: A LINK THAT LEADS NOWHERE STANDS WHERE THE POINT'S FOLDER SHOULD BE (a disk that is
  ## not mounted reads like this). It said `couldn't open ...: no such file or
  ## directory` and a campaign ended there. The point is filed as not started with a
  ## sentence, a campaign runs its other points, and the cure followed (the link
  ## removed) runs the point.
  set R6 [t_newdir r6]
  set st6 [t_bench $R6 [t_axis {1 2 3}] [t_meas vavg]]
  set S62 [file join $R6 campaign shard-0002]
  file mkdir [file join $R6 campaign]
  ## (Tcl's own `file link` makes no link to a folder that is not there)
  catch {exec ln -s [file join $R6 nowhere] $S62}
  set linked [expr {![catch {file type $S62} ty] && $ty eq {link}}]
  if {!$linked} {
    puts "skip: C6 no symbolic link can be made here"
  } else {
    catch {file delete $TALLY}
    set c6 [t_ans ase::campaign_run $SIM $st6 $NL {} $gkey]
    set c6v $c6
    catch {set c6v [list [dict get $c6 status] [dict get $c6 ran] [dict get $c6 of]]}
    set c6said [ase::campaign_nostart $gkey]
    set c6decks [t_points]
    set c6rows {}
    foreach r [lrange [t_index $R6] 1 end] { lappend c6rows [lrange $r 0 3] }
    file delete $S62
    set c6b [t_ans ase::campaign_rerun $SIM $st6 $NL 1 $gkey]
    check "C6 Run Campaign of three points, a link to a folder that is not there in the second point's\
 place: the campaign goes to its end, the second point filed as not started with the sentence, the\
 first and the third run; the link removed as the sentence says, the point run again: it runs" \
      [list $c6v $c6said $c6decks $c6rows [t_how $c6b]] \
      [list {done 3 3} [list [list shard-0002 "ase: the point's folder $S62 is a link to [file join $R6 nowhere], which is not there: make that folder or remove the link"]] 2 \
            {{shard-0001 1 0 shard-0001/bench_ase.raw} {shard-0002 2 -1 -} {shard-0003 3 0 shard-0003/bench_ase.raw}} {done 0}]
  }
  ## C5: RUN CAMPAIGN OVER SUCH A FOLDER. The campaign ended at that point with the raw
  ## words and ran no point behind it; the same folder with files in it cost that
  ## point alone.
  set R5 [t_newdir r5]
  set st5 [t_bench $R5 [t_axis {1 2}] [t_meas vavg]]
  set S51 [file join $R5 campaign shard-0001]
  file mkdir $S51 ; file attributes $S51 -permissions 0555
  catch {file delete $TALLY}
  set c5 [t_ans ase::campaign_run $SIM $st5 $NL {} $gkey]
  file attributes $S51 -permissions 0755
  set c5v $c5
  catch {set c5v [list [dict get $c5 status] [dict get $c5 ran] [dict get $c5 of]]}
  check "C5 Run Campaign of two points, the first point's folder empty and read-only: the campaign\
 goes to its end, the first point filed as not started with the sentence, the second run" \
    [list $c5v [ase::campaign_nostart $gkey] [t_points] [lrange [t_index $R5] 1 end]] \
    [list {done 2 2} [list [list shard-0001 "ase: the point's folder $S51 cannot be written: make it writable"]] 1 \
          {{shard-0001 1 -1 - -} {shard-0002 2 0 shard-0002/bench_ase.raw 5}}]
}

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: D1 D1b D2 D3 Re-run Point pressed in Campaign Results over an empty read-only point folder, the cure followed, the second session window (no DISPLAY)"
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
  library_new_view glib bench ngspice_state2 ngspice_state2
  set gkey2 [ase::session_key glib bench ngspice_state2]
  ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
  ase::open_state glib bench ngspice_state2 ; update
  set gtop2 [ase::ui::window_for $gkey2]
  catch {file delete $TALLY} ; catch {file delete $HOLDF}
  t_ans ase::campaign_run $SIM [ase::session_state $gkey] $NL {} $gkey
  catch {ase::ui::campaign_results $gkey}
  t_until [list winfo ismapped $RES] 8000 ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  $RES.tv selection set [lindex [$RES.tv children {}] 0] ; update
  set G1 [file join $GRUN campaign shard-0001]
  file delete -force $G1 ; file mkdir $G1 ; file attributes $G1 -permissions 0555
  if {[file writable $G1]} {
    puts "skip: D1 D1b D2 D3 a read-only folder can be written here (a privileged user)"
  } else {
    set LINE "ase: point shard-0001 of the campaign did not start: the point's folder $G1 cannot be written: make it writable"
    set stat2 [$gtop2.status.stat cget -text]
    catch {file delete $TALLY}
    set d1 [t_ans ase::ui::campres_rerun $gkey]
    t_until {expr {[string first {did not start} [$::RES.run cget -text]] >= 0}} 8000
    update
    ## D1: IN THE WINDOWS. The line above the table and the line over the status bar
    ## say the sentence with its cure, on screen, under `Status: Error` on red.
    check "D1 Re-run Point of the first row, its folder empty and read-only: the line above the table\
 and the line over the status bar read the sentence with its cure, both on screen, the status reads\
 Error on red, the button is still on screen, no deck was handed over, nothing was raised\
 (screen; the two lines; the status; the button; decks; raised)" \
      [list "[winfo screenwidth .]x[winfo screenheight .]" [seen $RES.run] [seen $gtop.why] [t_stat] \
            [expr {[seen $RES.btns.rerun] ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] [t_points] $::t_bg] \
      [list "[winfo screenwidth .]x[winfo screenheight .]" $LINE $LINE {{Status: Error} red} 1 0 {}]
    check "D2 the second session window on the same bench reads the status word it read, and nothing\
 over its status bar" \
      [list [expr {[$gtop2.status.stat cget -text] eq $stat2}] \
            [expr {[string first {did not start} [seen $gtop2.why]] >= 0}]] {1 0}
    ## D1b: THE CURE FOLLOWED RIGHT AFTER THE FAILURE, with the windows as the failure
    ## left them (the row is not selected anew): the folder made writable, the button.
    file attributes $G1 -permissions 0755
    set d1b [t_ans ase::ui::campres_rerun $gkey] ; update
    t_until {expr {[string first {did not start} [$::RES.run cget -text]] < 0}} 8000
    set row1 [lindex [t_index $GRUN] 1]
    check "D1b the cure followed right after (the folder made writable, Re-run Point pressed again with\
 the windows as they stood): the point runs, the status reads Ready on green, the row names its\
 results file, neither line says the point did not start" \
      [list [t_how $d1b] [t_points] [t_stat] [lrange $row1 2 3] \
            [expr {[string first {did not start} [$RES.run cget -text]] >= 0}] \
            [expr {[string first {did not start} [seen $gtop.why]] >= 0}] $::t_bg] \
      [list {done 0} 1 {{Status: Ready} Green} {0 shard-0001/bench_ase.raw} 0 0 {}]
  }
  ## D3: RUN CAMPAIGN IN THE FORM OVER A POINT WHOSE NETLIST FILE IS READ-ONLY (in a folder
  ## that can be written): the campaign ends there, and what ended it was in the
  ## Command window alone, under `Status: Error` with nothing over the status bar.
  if {![file writable $G1]} {
    puts "skip: D3 a read-only folder cannot be made writable again here"
  } else {
    set NLG [file join $G1 bench.spice]
    if {![file isfile $NLG]} { t_wr $NLG "* the point's earlier netlist\n" }
    file attributes $NLG -permissions 0444
    if {[file writable $NLG]} {
      puts "skip: D3 a read-only file can be written here (a privileged user)"
    } else {
      catch {ase::ui::camp_cancel $gkey}
      ase::ui::campaign_dialog $gkey
      t_until [list winfo ismapped $gtop.camp] 8000 ; update
      catch {file delete $TALLY}
      set d3 [t_ans ase::ui::camp_run $gkey] ; update
      set SAID3 "ase: $NLG cannot be written, the file is read-only: make it writable or delete it"
      check "D3 Run Campaign in the form, the first point's netlist file read-only in a folder that can\
 be written: the campaign ends there with Error on red, and the sentence with its cure stands over\
 the status bar, on screen, and as the first line of the form's note (the answer; the status; the\
 line over the bar; the note's first line; decks handed over)" \
        [list [expr {[dict exists $d3 status] ? [dict get $d3 status] : $d3}] [t_stat] [seen $gtop.why] \
              [lindex [split [$gtop.camp.note cget -text] "\n"] 0] [t_points]] \
        [list raised {{Status: Error} red} $SAID3 [string range $SAID3 5 end] 0]
      catch {file attributes $NLG -permissions 0644}
      catch {ase::ui::camp_cancel $gkey}
    }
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
