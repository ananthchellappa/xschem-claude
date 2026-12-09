## test_ase_campaign_nostart_ase_once_2058.tcl -- issue 2058: the Command window's line
## for a point of a campaign that did not start says `ase:` once.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_nostart_ase_once_2058
##
## WHAT THE USER MET. `ase: campaign shard-0001 did not start: ase: the run directory
## ... cannot be written: ...`: `ase:` at the head of the line and again in front of
## the reason. The lines in view (over the status bar, above the table, in the
## Campaign form's note) said it once.
## Rows O read what the Command window is told (ase::echo, passed on as it was) and
## the reason the product files; they run on both arms. Row D reads the Command
## window's own text.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name once2058
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
## what the Command window was told, passed on as it was
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
## the lines told that say a point did not start
proc t_nostart_lines {} {
  set o {}
  foreach l $::t_echo { if {[string first {did not start} $l] >= 0} { lappend o $l } }
  return $o
}
## how often `ase:` stands in the first line of `l`
proc t_ase_count {l} { return [regexp -all {ase:} [lindex [split $l "\n"] 0]] }

if {[catch {

## ── O: WHAT THE COMMAND WINDOW IS TOLD (both arms) ──────────────────────────────
set R1 [t_newdir r1]
set st [t_bench $R1 [t_axis {1 2}] [t_meas vavg]]
t_wr $MEASV 5
catch {file delete $TALLY} ; catch {file delete $HOLDF}
t_ans ase::campaign_run $SIM $st $NL {} $gkey
set S1 [file join $R1 campaign shard-0001]
file attributes $S1 -permissions 0555
if {[file writable $S1]} {
  puts "skip: O1 O2 O3 a read-only folder can be written here (a privileged user)"
} else {
  ## O1: Re-run Point, the point's folder read-only with its files in it (the refusal of
  ## the run's own check).
  set ::t_echo {}
  set o1 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  set l1 [t_nostart_lines]
  check "O1 Re-run Point of a point whose folder is read-only: the Command window is told one line that\
 the point did not start, with ase: once, at its head; the reason filed for the windows is the\
 sentence as it was raised (the answer; the lines; how often ase: stands in the line; the reason)" \
    [list [t_how $o1] $l1 [t_ase_count [lindex $l1 0]] [ase::campaign_nostart $gkey]] \
    [list {done -1} [list "ase: campaign shard-0001 did not start: the point's folder $S1 cannot be written: make it writable"] 1 \
          [list [list shard-0001 "ase: the point's folder $S1 cannot be written: make it writable"]]]
  ## O2: the same folder empty (the netlist's own write: the other place that says the line).
  file attributes $S1 -permissions 0755
  file delete -force $S1 ; file mkdir $S1 ; file attributes $S1 -permissions 0555
  set ::t_echo {}
  set o2 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
  set l2 [t_nostart_lines]
  check "O2 the same with the point's folder empty: one line, ase: once" \
    [list [t_how $o2] $l2 [t_ase_count [lindex $l2 0]]] \
    [list {done -1} [list "ase: campaign shard-0001 did not start: the point's folder $S1 cannot be written: make it writable"] 1]
  ## O3: Run Campaign over that folder: one line for the point, ase: once; the other
  ## point runs.
  set ::t_echo {} ; catch {file delete $TALLY}
  set o3 [t_ans ase::campaign_run $SIM $st $NL {} $gkey]
  set l3 [t_nostart_lines]
  file attributes $S1 -permissions 0755
  check "O3 Run Campaign of two points over that folder: one line says that the first point did not\
 start, ase: once; the second point runs" \
    [list $l3 [t_ase_count [lindex $l3 0]] [t_points]] \
    [list [list "ase: campaign shard-0001 did not start: the point's folder $S1 cannot be written: make it writable"] 1 1]
}
catch {file attributes $S1 -permissions 0755}

## O4: ANOTHER REASON A POINT DOES NOT START: the simulator's file is not a program that
## can be run (every point of the campaign then). Each point's line says ase: once.
set R4 [t_newdir r4]
set st4 [t_bench $R4 [t_axis {1 2}] [t_meas vavg]]
file attributes [file join $BIN campsim] -permissions 0644
set ::t_echo {}
set o4 [t_ans ase::campaign_run $SIM $st4 $NL {} $gkey]
file attributes [file join $BIN campsim] -permissions 0755
set l4 [t_nostart_lines]
set heads {} ; set counts {}
foreach l $l4 { lappend heads [string range $l 0 59] ; lappend counts [t_ase_count $l] }
check "O4 Run Campaign of two points with a simulator that cannot be run: a line per point, each with\
 ase: once and the reason right behind did not start: (the lines' starts; how often ase: stands)" \
  [list $heads $counts] \
  [list [list "ase: campaign shard-0001 did not start: REFUSED — The file /" "ase: campaign shard-0002 did not start: REFUSED — The file /"] {1 1}]

## O5: THE REASON'S OWN WORDS ARE NOT TOUCHED BEYOND ITS HEAD (pure).
check "O5 the reason as the line carries it: ase: at its head is left off; a reason of several lines\
 keeps the lines behind the first as they are; a reason with no ase: at its head is as it was" \
  [list [ase::campaign_reason_bare "ase: the folder cannot be written"] \
        [ase::campaign_reason_bare "ase: first line\nase: second line"] \
        [ase::campaign_reason_bare "couldn't open \"x\": no space left on device"] \
        [ase::campaign_reason_bare "the phrase: ase: stands later"]] \
  [list "the folder cannot be written" "first line\nase: second line" \
        "couldn't open \"x\": no space left on device" "the phrase: ase: stands later"]

## O6: THE LINE IN VIEW SAYS IT ONCE, AS IT DID (the windows' line is made from the
## reason filed; it is not this issue's and must not lose its own ase:).
set R6 [t_newdir r6]
set st6 [t_bench $R6 [t_axis {1 2}] [t_meas vavg]]
set S61 [file join $R6 campaign shard-0001]
file mkdir $S61 ; file attributes $S61 -permissions 0555
if {[file writable $S61]} {
  puts "skip: O6 a read-only folder can be written here (a privileged user)"
} else {
  t_ans ase::campaign_rerun $SIM $st6 $NL 0 $gkey
  file attributes $S61 -permissions 0755
  if {[info commands ::ase::ui::camp_nostart_line] eq {}} {
    puts "skip: O6 the windows' line (no window code in this arm)"
  } else {
    set v6 [t_ans ase::ui::camp_nostart_line $gkey]
    check "O6 the line the windows show for that point: ase: once, at its head" \
      [list $v6 [t_ase_count $v6]] \
      [list "ase: point shard-0001 of the campaign did not start: the point's folder $S61 cannot be written: make it writable" 1]
  }
}
catch {file attributes $S61 -permissions 0755}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
