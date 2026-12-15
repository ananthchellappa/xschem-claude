# Issue 2299: THE REPLAY DOOR'S END SENTENCE NAMES EACH KIND WITH ITS OWN WORDS AND COUNT.
# The door counts what a replay did not carry out and says one sentence at its end. Since a
# replay starts no simulation, stops none and writes no netlist (issues 2257, 2298), what it
# counts is mostly lines it HELD, and the one sentence said of all of them ("requests were
# refused ... because a simulation was already running ... when that simulation has ended")
# was untrue for those. Now the count is kept by kind and the sentence names each kind that
# was counted: simulations of ASE-L and of the editor that were not started (each with the
# entry that runs it), stops not carried out, netlists not written, OP Analyzer windows not
# opened, lines held back because a simulation was running in their run directory, requests
# refused because a simulation was already running; and, where a simulation was not
# started, that the results in the run directory are those of earlier runs.
# This suite drives the count's own procs in this xschem (no second one, no display needed):
#   K1  every sentence that ASE-L's code hands to the count (the literals of
#       ase::ui::replay_held_said in src/ase_window.tcl, read from the tree's own text) is
#       counted under one of the four kinds of a held line, none as a refusal
#   K2  every kind at once: the sentence, word for word, singular and plural
#   K3  nothing counted: nothing said
#   K4 K5  refusals alone, held lines alone: no word of the rule, no word of the results
# The doors themselves are driven by test_replay_holds_editor_simulate_and_netlist_2298 (the
# editor's lines) and test_replay_says_refused_run_lines_2195 (ASE-L's run lines).
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]

# what the Command window is told, kept here
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::t_ciw_echo_was }
proc ::ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
# one count of the door, from its start to its end sentence: `script` runs in between
proc counted {script} {
  set ::said {}
  set id [replay_runs_begin]
  uplevel #0 $script
  set kinds $::replay_runs(kinds)
  replay_runs_door_ended $id x.log
  update
  set o {} ; foreach l $::said { if {[string match {# replay of *} $l]} { lappend o $l } }
  return [list $kinds $o]
}

if {[catch {
  # K1: ASE-L's own sentences, as the tree's text holds them
  set f [open [file join $repo src ase_window.tcl] r] ; set txt [read $f] ; close $f
  set msgs {}
  foreach {m lit} [regexp -all -inline -line {ase::ui::replay_held_said \S+ "(ase: [^"]*)"\s*$} $txt] { lappend msgs $lit }
  foreach {m lit} [regexp -all -inline -line {set msg "(ase: [^"]*a replay st[^"]*)"} $txt] { lappend msgs $lit }
  set r [counted [list foreach m_ $msgs {ase::ui::replay_held_said {} $m_}]]
  set kinds [lindex $r 0] ; set total 0
  dict for {k n} $kinds { incr total $n }
  check "K1 EVERY SENTENCE ASE-L HANDS TO THE COUNT IS COUNTED UNDER ITS KIND: the sentences that src/ase_window.tcl gives to ase::ui::replay_held_said (read from the tree's text) are each counted, as a simulation not started, a stop not carried out, a netlist not written or a line held back; none as a refusal (sentences were found; all were counted; the kinds, sorted; a refusal among them)" \
    [list [expr {[llength $msgs] > 0}] [expr {$total == [llength $msgs]}] [lsort [dict keys $kinds]] [dict exists $kinds refused]] \
    [list 1 1 {held netlist run stop} 0]

  # K2: every kind at once
  set r [counted {
    replay_run_refused run ; replay_run_refused run ; replay_run_refused sim
    replay_run_refused stop ; replay_run_refused netlist ; replay_run_refused netlist ; replay_run_refused opa
    replay_run_refused held ; replay_run_refused ; replay_run_refused
  }]
  check "K2 EVERY KIND AT ONCE: one sentence names each kind with its count and its own words, the entry to press where there is one, the rule, and whose the results in the run directory are (the kinds counted; the sentence)" \
    $r [list {run 2 sim 1 stop 1 netlist 2 opa 1 held 1 refused 2} [list "# replay of {x.log}: 2 simulations of ASE-L were not started (their lines above say what to press); 1 simulation of the editor was not started (press Simulate in the menu bar to run it); 1 stop was not carried out; 2 netlists were not written; 1 OP Analyzer window was not opened; 1 line was held back because a simulation was running in its run directory; 2 requests were refused because a simulation was already running (give them again by hand when that simulation has ended). A replay starts no simulation, stops none and writes no netlist. The results in the run directory are those of earlier runs, not of this replay."]]

  check "K3 NOTHING COUNTED: nothing is said (the kinds; the sentences)" [counted {}] [list {} {}]
  check "K4 A REFUSAL ALONE (a simulation was already running): its own words, no word of the rule and none of the results (the kinds; the sentence)" \
    [counted {replay_run_refused}] [list {refused 1} [list "# replay of {x.log}: 1 request was refused because a simulation was already running (give it again by hand when that simulation has ended)."]]
  check "K5 LINES HELD BACK ALONE: their own words (the kinds; the sentence)" \
    [counted {replay_run_refused held ; replay_run_refused held}] [list {held 2} [list "# replay of {x.log}: 2 lines were held back because a simulation was running in their run directory."]]
  check "K6 a count that is not open counts nothing (the total after a call outside a door)" \
    [list [replay_run_refused run] $::replay_runs(refused) $::replay_runs(counting)] [list {} 0 0]
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
