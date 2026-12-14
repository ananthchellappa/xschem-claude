# test_way_down_that_stays_stops_replay_2253.tcl -- issue 2253: at a replay of the session log
# a way down that does not go down stops the replay.
#
# `xschem descend -inst <name>` is the line a way down writes, and it is written only where
# the session went down. Given again where the instance of that name is no block (or its
# schematic is not there) it answered 0 and the replay went on: the lines meant for the sheet
# below were carried out on the sheet above. Now, while Tools > `Replay action log...` runs a
# file, such a line of the file raises one sentence and the replay stops there (the `descend`
# branch of the dispatcher, src/scheduler.c). The command typed by hand, called by a proc or
# a script, and a file given to `source`, answer 0 as before. A way down typed by name in the
# Command window that did not go down is written into the session's log as its comment
# (descend_inst_no_go, src/xschem.tcl), so that the session's own log does not stop.
#
#   W1  the door, a line of a way down into a device that is no block, then a wire's line:
#       the door answers 0, the wire is not drawn, the window stays at its level
#   W2  the sentence, word for word (the Command window's line)
#   W3  the same where the block's schematic is not there
#   W4  a guard: a way down that goes down is carried out, and the lines after it too
#   W5  a guard: the command called by a script answers 0 and does not raise; a proc that
#       calls it from a line of the door's file is not stopped
#   W6  a guard: the same file given to `source`, and to `replay_action_log` by a script:
#       not stopped, as before
#   W7  what is selected after the stop: the device the line names (as before the stop)
#   M1  measured again: a script's `xschem apply_properties selected` after a second load
#   P1  IN TWO PROCESSES: a second xschem with a session log goes down into the block and
#       draws a wire there; its log given to a FRESH xschem on a bench where that name is no
#       block: the door answers 0 and the bench has no wire
#   P2  a guard: that log given to a fresh xschem on the bench as the session had it ends as
#       the session ended
#   T1  on a display: `xschem descend -inst R1` TYPED in the Command window on a device that
#       is no block: the log holds the line as its comment
#   T2  that log given again in a fresh xschem through the door: not stopped
#   T3  a guard: a way down typed by name that goes down is the engine's live line, as before
#   T4  the Limit: a typed line of two commands whose way down did not go down stays whole and
#       live, and stops the replay of that session's own log at that line
# Every second xschem runs under `timeout`; a stall is a red (its status).
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch way_down_stays_2253]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: tb.sch with a resistor R1 and a block x1 of the cell blk (blk.sch holds a
# resistor R1); tb2.sch, the same bench where the name x1 is a resistor; tb3.sch, where x1 is
# a block whose schematic is not there (the cell nosch has a symbol only)
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set FX [file join $scratch fx] ; file mkdir $FX   ;# the scratch folder is new and empty at every run: nothing is deleted here
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX nosch.sym] $SYM
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tb.sch]  "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}"
wfile [file join $FX tb2.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 500 0 0 0 {name=x1 value=1k}"
wfile [file join $FX tb3.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/nosch.sym} 500 0 0 0 {name=x1}"
# the repair pass (ruling W2): tb4.sch, where x1 is a block whose schematic is there and cannot be read
wfile [file join $FX ublk.sym] $SYM
wfile [file join $FX ublk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
file attributes [file join $FX ublk.sch] -permissions 0000
wfile [file join $FX tb4.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/ublk.sym} 500 0 0 0 {name=x1}"
set f [open [file join $FX library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $FX"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $FX library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set LINES [file join $scratch lines.log]

proc home {} {
  set g 0
  while {[xschem get currsch] > 0 && [incr g] < 9} { xschem set_modify 0 ; xschem go_back 0 }
  xschem set_modify 0
}
proc fresh {{bench tb.sch}} {
  home
  xschem clear force
  xschem load [file join $::FX $bench]
  xschem unselect_all
}
# where the window stands and what it holds: level, sheet, wires
proc at {} { return [list [xschem get currsch] [file tail [xschem get schname]] [xschem get wires]] }
# the names of the selected instances
proc selnames {} {
  set o {}
  for {set i 0} {$i < [xschem get instances]} {incr i} {
    if {[xschem getprop instance $i name] ne {} && [lsearch -exact [xschem selected_set] [xschem getprop instance $i name]] >= 0} { lappend o [xschem getprop instance $i name] }
  }
  return $o
}
# give <lines> to the door; returns {raised, answer, what the door said in the Command window}
proc door {lines} {
  wfile $::LINES [join [concat [list {# xschem action log}] $lines] \n]
  set ::said {}
  set had [llength [info procs ::ciw_echo]]
  if {$had} { rename ::ciw_echo ::ciw_echo_2253 }
  proc ::ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
  set c [catch {replay_action_log_run $::LINES} r]
  rename ::ciw_echo {}
  if {$had} { rename ::ciw_echo_2253 ::ciw_echo }
  return [list $c $r $::said]
}
set SECOND "# (lines before the failing one have already been applied; undo is per line)"
set TAIL "No later line was carried out: this xschem is not as the session was."
# the last pass (ruling N2): where the window IS one level down on an empty sheet the session may have stood
# there too, so the sentence ends with what is true in both cases
set TAIL2 "No later line was carried out: nothing is drawn on a sheet that could not be loaded."
set LINES2 [file join {*}[lrange [file split $LINES] end-1 end]]   ;# the log as the stop's line names it

# A SECOND XSCHEM. <bench>: the sheet of the fixture it loads. <log>: 1 it writes a session
# log into <folder>/logdir. <gui>: 1 on this suite's display. Returns {status, report lines}.
proc child {tag bench log body {from {}} {gui 0}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  set pre [string map [list @DIR@ $dir @FX@ $::FX @BENCH@ $bench @FROM@ $from] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $d sim] ; file mkdir $::netlist_dir
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
proc at {} { return [list [xschem get currsch] [file tail [xschem get schname]] [xschem get wires]] }
xschem load [file join $fx {@BENCH@}]
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable]]
  if {!$gui} { lappend cmd --nogui }
  lappend cmd --pipe -q
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a child's log: its live lines, and the comments of a line that did not run and of an answer
proc loglines {tag} {
  set o {}
  set lf [logfile $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|#= |#! )} $l]} { lappend o $l }
  }
  return $o
}
set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r at \[at\] bench modified \[xschem get modified\]\"\nxschem set_modify 0\nexit 0"

if {[catch {

# ── the door in this xschem ──
fresh
set r [door [list {xschem descend -inst R1} {xschem wire 100 100 200 100}]]
check "W2253-1 THE DOOR, a line of a way down into a device that is no block, then a wire's line: the door answers 0, the wire is NOT drawn on the sheet above, the window stays at its level on its sheet (it answered 1 and drew the wire on the bench) (raised; the door's answer; level, sheet and wires)" \
  [list [lindex $r 0] [lindex $r 1] [at]] [list 0 0 {0 tb.sch 0}]
check "W2253-2 the door's two lines in the Command window: the first names the line, says that the window did not go one level down and why IN WORDS (no token of the program), that no later line was carried out and that this xschem is not as the session was; it names no cure; the log is named by its last two path parts where its whole path does not leave the line within four lines of the pane; the second line is the door's own" \
  [lindex $r 2] \
  [list "# replay STOPPED in {[expr {[string length $LINES] > 63 ? $LINES2 : $LINES}]}: xschem descend -inst R1: the window did not go one level down (it is no block here). $TAIL" $SECOND]
check "W2253-7 after the stop the device the line names is what is selected, as it was after this line before the stop was built (the line selects its instance before it goes down); nothing else is" \
  [selnames] {R1}
xschem unselect_all
fresh tb3.sch
set r [door [list {xschem descend -inst x1} {xschem wire 100 100 200 100}]]
check "W2253-3 the same where the name IS a block and its schematic is not there: the door answers 0 and the wire is not drawn; the window is left one level down on an empty sheet of the block's name (older: a log's line carries no `-fallback`), and the sentence says THAT, in words (raised; the answer; the wires; the sentence)" \
  [list [lindex $r 0] [lindex $r 1] [xschem get wires] [regsub {^# replay STOPPED in \{[^{}]*\}: } [lindex [lindex $r 2] 0] {}]] \
  [list 0 0 0 "xschem descend -inst x1: the window is one level down on an empty sheet (the block's sheet could not be loaded). $TAIL2"]
home
fresh
set ::t2253_lvl -1
set r [door [list {xschem descend -inst x1} {set ::t2253_lvl [xschem get currsch]} {xschem wire 100 100 200 100} {set ::t2253_w [xschem get wires]} {xschem set_modify 0} {xschem go_back}]]
check "W2253-4 a guard: a way down that goes down is carried out and the lines after it run on the sheet below: the door answers 1, the wire was drawn one level down, the window is back on the bench without it (raised; the answer; the level and the wires at the wire's line; level, sheet and wires at the end)" \
  [list [lindex $r 0] [lindex $r 1] $::t2253_lvl $::t2253_w [at]] [list 0 1 1 1 {0 tb.sch 0}]
fresh
set c [catch {xschem descend -inst R1} m]
proc t2253_down {} { return [xschem descend -inst R1] }
set r [door [list {set ::t2253_p [t2253_down]} {xschem wire 100 100 200 100}]]
check "W2253-5 a guard: the command called by a script answers 0 and does not raise, as before; and a proc that calls it from a line of the door's file is not stopped (the proc's own call answers 0, the door answers 1, the next line's wire is drawn) (raised and answer by the script; the door's answer; the proc's answer; the wires)" \
  [list $c $m [lindex $r 1] $::t2253_p [xschem get wires]] [list 0 0 1 0 1]
fresh
wfile $LINES "# xschem action log\nxschem descend -inst R1\nxschem wire 100 100 200 100"
set c1 [catch {uplevel #0 [list source $LINES]} m1]
set w1 [xschem get wires]
fresh
set c2 [catch {replay_action_log $LINES} m2]
check "W2253-6 a guard: the same file given to `source`, and to `replay_action_log` by a script, is not stopped: each runs to its end as before and the wire is drawn (raised; the wires: for `source`, for `replay_action_log`)" \
  [list $c1 $w1 $c2 [xschem get wires]] [list 0 1 0 1]
fresh

# ── measured again with this issue: a script's `xschem apply_properties selected` after a second load ──
set got {}
foreach turn {first second} {
  fresh tb2.sch
  xschem select instance R1 ; xschem select instance x1
  set a [xschem apply_properties selected [xschem instance_id R1] {name=R1 value=5k} {name=R1 value=1k} 1]
  lappend got [list $a [xschem getprop instance R1 value] [xschem getprop instance x1 value]]
}
check "W2253-M1 MEASURED AGAIN (the card's second thing): a script's `xschem apply_properties selected` with two devices selected by `xschem select instance`, after the first load and after a SECOND load (`xschem clear force`, `xschem load`): each time the call answers 1 and BOTH devices take the value (it answered 0 after the second load and wrote nothing; issue 2226 made the command read the selection as it stands) (each: the answer, the two values)" \
  $got [lrepeat 2 {1 5k 5k}]
fresh

# ── in two processes ──
set r [child p_session tb.sch 1 "xschem descend -inst x1\nxschem wire 100 100 200 100\nxschem log_action {xschem wire 100 100 200 100}\nrep \"session at \[at\]\"\nxschem set_modify 0\nexit 0"]
set LOGP [logfile p_session]
check "W2253-P0 the session (a second xschem with a session log): it goes down into the block x1 and draws a wire there; its log holds the way down's line and the wire's (status; the report; the log's lines)" \
  [list [lindex $r 0] [lindex $r 1] [loglines p_session]] [list 0 {{session at 1 blk.sch 1}} {{xschem descend -inst x1} {xschem wire 100 100 200 100}}]
set r [child p_again_other tb2.sch 0 $AGAIN $LOGP]
check "W2253-P1 THAT LOG GIVEN TO A FRESH XSCHEM ON A BENCH WHERE THE NAME x1 IS NO BLOCK (a resistor of that name): the door answers 0, the window stays on the bench, and the bench has NO wire and is not modified (the door answered 1 and the wire meant for the block was drawn on the bench) (status; the report)" \
  $r [list 0 {{door 0 at 0 tb2.sch 0 bench modified 0}}]
set r [child p_again_same tb.sch 0 $AGAIN $LOGP]
check "W2253-P2 a guard: that log given to a fresh xschem on the bench as the session had it ends as the session ended: one level down in the block, with the wire (status; the report)" \
  $r [list 0 {{door 1 at 1 blk.sch 1 bench modified 1}}]

# ── the session's own typed line (a display, a second xschem with a session log) ──
if {!$GUI} {
  puts "skip: W2253-T1 T2 T3 T4 a way down typed by name in the Command window of a second xschem on the display (no display)"
} else {
  set r [child t_typed tb.sch 1 "ciw_type {xschem descend -inst R1}\nupdate\nrep \"session at \[at\]\"\nxschem set_modify 0\nexit 0" {} 1]
  check "W2253-T1 ON A DISPLAY, `xschem descend -inst R1` TYPED in the Command window on a device that is no block: it answers 0 and the window stays, as before; the session's log holds the line as its COMMENT and its answer (it held the live line, which would stop the replay of this session's own log) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines t_typed]] [list 0 {{session at 0 tb.sch 0}} {{# declined: xschem descend -inst R1} {#= 0}}]
  set r [child t_again tb.sch 0 $AGAIN [logfile t_typed]]
  check "W2253-T2 THAT LOG GIVEN AGAIN in a fresh xschem through the door: not stopped: the door answers 1 and the window is where the session ended, on the bench (status; the report)" \
    $r [list 0 {{door 1 at 0 tb.sch 0 bench modified 0}}]
  set r [child t_down tb.sch 1 "ciw_type {xschem descend -inst x1}\nupdate\nrep \"session at \[at\]\"\nxschem set_modify 0\nexit 0" {} 1]
  check "W2253-T3 a guard: a way down typed by name that GOES DOWN writes the engine's live line, as before (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines t_down]] [list 0 {{session at 1 blk.sch 0}} {{xschem descend -inst x1} {#= 1}}]
  set r [child t_two tb.sch 1 "ciw_type {xschem wire 100 100 200 100 ; xschem descend -inst R1}\nupdate\nrep \"session at \[at\]\"\nxschem set_modify 0\nexit 0" {} 1]
  set r2 [child t_two_again tb.sch 0 $AGAIN [logfile t_two]]
  check "W2253-T4 THE LIMIT, pinned: a typed line of TWO commands whose way down did not go down stays whole and live in the log, as before; given again through the door, its wire is drawn and the replay STOPS at that line, where the session went on (the safe side; the issue's Limits) (the session's status, report and log; the second xschem's status and report)" \
    [list [lindex $r 0] [lindex $r 1] [loglines t_two] $r2] \
    [list 0 {{session at 0 tb.sch 1}} {{xschem wire 100 100 200 100 ; xschem descend -inst R1} {#= 0}} [list 0 {{door 0 at 0 tb.sch 1 bench modified 1}}]]
  # ── the repair pass (ruling W2): the LEVEL is asked, not the answer ──
  set r [child t_lf tb4.sch 1 "ciw_type {xschem descend -inst x1}\nciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session at \[at\]\"\nxschem set_modify 0\nexit 0" {} 1]
  check "W2253-T5 THE SESSION, a way down typed by name into a block whose schematic file is there and CANNOT BE READ: the command answers 0, but the window IS one level down on an empty sheet of the block's name, and the wire typed next is drawn there. The log holds the way down as a LIVE line (it was `# declined:`, and the replay drew the wire on the bench, one level too high) (status; the report; the log's lines without the answers)" \
    [list [lindex $r 0] [lindex $r 1] [lsearch -all -inline -not -glob [loglines t_lf] {#[=!] *}]] [list 0 {{session at 1 ublk.sch 1}} {{xschem descend -inst x1} {xschem wire 100 100 200 100}}]
  set r [child t_lf_r tb4.sch 0 "set ::said {}\nrename ::ciw_echo ::ciw_echo_real\nproc ::ciw_echo {args} { lappend ::said \[lindex \$args 0\] ; return }\nset r \[replay_action_log_run \$from\]\nrep \"door \$r at \[at\]\"\nrep \[regsub {^# replay STOPPED in \\{\[^{}\]*\\}: } \[lsearch -inline -glob \$::said {# replay STOPPED*}\] {}\]\nxschem set_modify 0\nexit 0" [logfile t_lf] 1]
  check "W2253-T6 THAT LOG GIVEN AGAIN in a fresh xschem where the block's file still cannot be read: the wire is NOT drawn on the bench: the replay stops at the way down with the window one level down on the empty sheet, and the sentence says so in words (no `load-failed`) (status; the door's answer and where the window stands; the sentence)" \
    $r [list 0 [list {door 0 at 1 ublk.sch 0} "xschem descend -inst x1: the window is one level down on an empty sheet (the block's sheet could not be loaded). $TAIL2"]]
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { home }
catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
