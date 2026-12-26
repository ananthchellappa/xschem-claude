## test_simulate_callback_in_its_own_window_2377.tcl -- issue 2377: what follows a Simulate
## (the commands the caller gave for the simulator's end) runs in the window that asked, or
## is not run and says so.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_simulate_callback_in_its_own_window_2377
##
## WHAT WAS MET. `simulate <commands>` (the form src/xschemrc shows: read the results, redraw)
## carried its commands out in whatever window was current when the simulator ended: with the
## pointer in another window by then the other sheet got them, commands that write a netlist
## wrote the other sheet's netlist, and with the window of the press closed they ran on a
## third sheet. Nothing was said.
##
## N  every arm, one window: the commands run in it as before (in the background, in the
##    foreground while the window waits, given as a proc's name, after a way down); a press
##    with nothing to follow; commands that raise; the window shows another sheet at the end:
##    not run, one sentence (on stderr where there is no Command window; in Cadence mode);
##    a window's count read from outside; a run of ASE-L is not on this road.
## A  two windows: asked in one, the other one current at the end (a script's switch, and a
##    REAL pointer that walks into the other window): the commands see the window and the
##    sheet of the press, a netlist they write is that sheet's, the settings a window keeps for
##    itself are the asking window's, and afterwards the other window is current again with
##    its own settings. The Simulate mark as before. Commands that raise, that make a window
##    current themselves, that close their own window.
## T  tabs: the tab that was in front is in front again, also from a window of its own and
##    where the commands drew in the tab they visited; the order of the tabs last in front; a
##    tab detached to a window while its simulator ran.
## R  not run, one sentence, no file: the window of the press closed; it shows another sheet;
##    the window that is current is in the middle of a command; the window of the press is.
##    A simulator in the foreground whose window is not the current one at its end.
##    The sentence with the Command window closed.
## K  a File > Save as during the run: the sheet of the press under its new name; two
##    presses in one window; a simulator in a terminal window.
## W  a Waveforms window current at the end.
## L  with the session log on: no line of the switch there or back, and the lines of a
##    Simulate as before.
##
## The simulator is a stand-in that lasts while a file is there (with a bound); no simulator
## is run. Every wait is a poll with a bound.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
  flush stdout
}
proc t_finish {} {
  global fail npass
  catch {t_rm $::HOLD}
  catch { foreach e [xschem windows] { catch { xschem new_schematic switch [lindex $e 0] ; xschem set semaphore 0 ; xschem set_modify 0 } } }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set S [test_scratch simcb_2377]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body {perm 0644}} { set f [open $p w]; puts $f $body; close $f; file attributes $p -permissions $perm }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
## a file of this suite's own scratch folder is removed, and no other
proc t_rm {p} {
  if {[string length $::S] < 9 || [string first "$::S/" $p] != 0} { error "t_rm: not a file of the scratch folder: {$p}" }
  if {[file exists $p]} { file delete $p }
}
proc ::store_geom {args} {}
proc have {p} { return [expr {[llength [info procs $p]] > 0}] }
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    catch {update}
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20
  }
  return 0
}

# THE FIXTURE: sheets of one resistor each, a bench with one block, in the suite's own folder
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
set SIM [file join $S sim] ; file mkdir $SIM
foreach n {A B C D} {
  wfile [file join $FX sheet$n.sch] "$head\nN 100 -100 200 -100 {lab=NET$n}\nC {devices/res.sym} 100 -70 0 0 {name=R$n value=1k}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=p1 lab=GND$n}\nC {devices/lab_pin.sym} 200 -100 0 1 {name=p2 lab=NET$n}"
  set F$n [file join $FX sheet$n.sch]
}
wfile [file join $FX blk2377.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}"
wfile [file join $FX blk2377.sch] "$head\nC {devices/iopin.sym} 0 0 0 0 {name=p1 lab=P}\nC {devices/res.sym} 100 -70 0 0 {name=RK value=1k}"
wfile [file join $FX bench.sch] "$head\nC {[file join $FX blk2377.sym]} 0 0 0 0 {name=x1}\nC {devices/res.sym} 300 -70 0 0 {name=RT value=1k}"
set FT [file join $FX bench.sch]
set ::netlist_dir $SIM ; set ::local_netlist_dir 0
proc made {} { return [lsort [glob -nocomplain -tails -directory $::SIM *.spice]] }
proc clear_made {} {
  foreach f [glob -nocomplain -directory $::SIM *.spice] { t_rm $f }
  # the Info window a netlist may show is the product's for the whole session: hidden, never destroyed
  catch {if {[winfo exists .infotext]} { wm withdraw .infotext }}
}
proc cur {} { return [xschem get current_win_path] }
proc front {} { return [xschem get drw_front_win] }
proc sheet {} { return [file tail [xschem get schname]] }
proc ctxs {} { set o {} ; foreach e [xschem windows] { lappend o [lindex $e 0] } ; return $o }
proc names_in {f} { set o {} ; foreach l [split [rfile $f] \n] { if {[regexp {^R[A-Z]\M} $l m]} { lappend o $m } } ; return [lsort $o] }

# THE STAND-IN FOR THE SIMULATOR: it lasts while the file $HOLD is there (at most a minute)
set HOLD [file join $S sim.hold]
set SIMSH [file join $S standin.sh]
wfile $SIMSH "#!/bin/sh\nn=0\nwhile \[ -f \"\$1\" \] && \[ \$n -lt 600 \]; do sleep 0.1; n=`expr \$n + 1`; done\necho simulated" 0755
proc t_sim_set {fg} {
  global sim
  set_sim_defaults
  set sim(spice,default) 0
  set sim(spice,0,cmd) [list $::SIMSH $::HOLD]
  set sim(spice,0,name) standin2377
  set sim(spice,0,fg) $fg
  set sim(spice,0,st) 0
}
## Simulate with `cb` to follow, in the window that is current; the stand-in is held
proc t_run {cb {how simulate}} {
  wfile $::HOLD held
  t_sim_set 0
  set ::seen {}
  uplevel #0 [list $how $cb]
  set ::t_id $::execute(id)
  return $::t_id
}
## the stand-in is let go; 1 when the run's end was carried out
proc t_end {} {
  t_rm $::HOLD
  return [t_until [list expr "!\[info exists ::execute(pipe,$::t_id)\]"] 30000]
}
## what the commands of the rows note: the window and the sheet they see
set CB {lappend ::seen [list [xschem get current_win_path] [file tail [xschem get schname]]]}

# WHAT WAS SAID: the Command window's pane where there is one, and stderr (kept, and passed on)
set ::t_err {}
rename puts t_puts0
proc puts {args} {
  if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::t_err [lindex $args 1] }
  uplevel 1 [linsert $args 0 t_puts0]
}
proc pane {} {
  if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} { return {} }
  return [.ciw.l.t get 1.0 end]
}
proc t_mark {} { set ::t_m_pane [string length [pane]] ; set ::t_m_err [llength $::t_err] }
## the sentences of commands not run since the mark: {where sentence} pairs
proc t_heard {} {
  set o {}
  foreach l [split [string range [pane] $::t_m_pane end] \n] { if {[string match {*were not run*} $l]} { lappend o [list pane $l] } }
  foreach l [lrange $::t_err $::t_m_err end] { if {[string match {*were not run*} $l]} { lappend o [list stderr $l] } }
  return $o
}
## the one sentence heard, as {how-many where has-reason has-cure}
proc t_one {reason cure} {
  set h [t_heard]
  set l [lindex $h 0 1]
  return [list [llength $h] [lindex $h 0 0] [expr {[string first $reason $l] >= 0}] [expr {[string first $cure $l] >= 0}]]
}
## where a sentence is heard now: the Command window's pane where there is one, else stderr
proc t_where {} { return [expr {[llength [info commands winfo]] && [winfo exists .ciw.l.t] ? {pane} : {stderr}}] }
set SAYS_RESULTS { (for its results: Waves > Load first analysis found).}

xschem load $FA
catch {update}
set WA [cur]

# ── N: every arm, one window ──
t_mark
set id [t_run $CB]
set went [t_end]
check "N1-2377 ONE WINDOW ALONE, THE SIMULATOR IN THE BACKGROUND: the commands given to Simulate run once at its end, in the one window on its sheet, the run's window is on record as before, and nothing is said (started; ended; what the commands saw; the window on record; sentences)" \
  [list [expr {$id >= 0}] $went $::seen $::execute(win_path,last) [t_heard]] [list 1 1 [list [list $WA sheetA.sch]] $WA {}]

t_mark
set id [t_run {}]
set went [t_end]
check "N2-2377 A PRESS WITH NOTHING TO FOLLOW is as before: the run ends, its exit code is on record, nothing is said, the window is the current one (ended; exit code; sentences; current)" \
  [list $went $::execute(exitcode,last) [t_heard] [cur]] [list 1 0 {} $WA]

t_sim_set 1
set ::seen {} ; set ::sem {}
t_mark
set id [uplevel #0 [list simulate "$CB ; lappend ::sem \[xschem get semaphore\]"]]
check "N3-2377 THE SIMULATOR IN THE FOREGROUND, ONE WINDOW: the window waits for it, and the commands run in it at the end while it still carries the mark of that wait, as before; the mark is off afterwards and nothing is said (what the commands saw; the count while they ran; the count after; sentences)" \
  [list $::seen $::sem [xschem get semaphore] [t_heard]] [list [list [list $WA sheetA.sch]] 1 0 {}]
t_sim_set 0

proc t_cbproc {} { lappend ::seen [list proc [xschem get current_win_path] [file tail [xschem get schname]]] }
wfile $HOLD held ; set ::seen {}
t_sim_set 0
xschem simulate t_cbproc
set ::t_id $::execute(id)
set went [t_end]
check "N4-2377 `xschem simulate <name of a proc>`: the proc runs at the simulator's end in the one window, as before" \
  [list $went $::seen] [list 1 [list [list proc $WA sheetA.sch]]]

# commands that raise: what they raise comes up as a background error, as before, and the
# end of the run is carried out all the same
set ::bg {}
if {[llength [info procs ::bgerror]]} { rename ::bgerror ::t_bgerror0 }
proc ::bgerror {msg} { lappend ::bg $msg ; set ::bg_code $::errorCode ; set ::bg_info $::errorInfo }
set id [t_run "$CB ; error boom2377"]
t_rm $HOLD
set went [t_until {expr {[llength $::bg] > 0}} 30000]
check "N5-2377 COMMANDS THAT RAISE: they ran in the one window, what they raised is raised as before (a background error), and the end of the run is carried out all the same: its records are taken away (a background error; what they saw; the error; the run's pipe, text and step still on record)" \
  [list $went $::seen $::bg [list [info exists ::execute(pipe,$id)] [info exists ::execute(data,$id)] [info exists ::execute(callback,$id)]]] [list 1 [list [list $WA sheetA.sch]] boom2377 {0 0 0}]
# (where the end was not carried out the record is taken away here, for the rows that follow)
foreach k [list pipe,$id data,$id callback,$id status,$id cmd,$id win_path,$id] { catch {unset ::execute($k)} }

## A press in the foreground that does not come back by itself is ended by a timer, which
## takes the records of the runs away (the wait ends there) and notes that it had to.
proc t_rescue_arm {ms} {
  set ::t_rescued 0
  set ::t_rescue_id [after $ms {set ::t_rescued 1 ; foreach k [array names ::execute pipe,*] { unset ::execute($k) }}]
}
proc t_rescue_off {} { catch {after cancel $::t_rescue_id} }

set ::bg {} ; set ::seen {}
catch {t_rm $HOLD}
t_sim_set 1
t_rescue_arm 6000
catch {uplevel #0 [list simulate "$CB ; error boom2377fg"]}
t_rescue_off
set id $::execute(id)
t_until {expr {[llength $::bg] > 0}} 5000
check "N11-2377 A SIMULATOR IN THE FOREGROUND AND COMMANDS THAT RAISE: the press comes back by itself, its window is free, the run's record is taken away, and what the commands raised is shown as before (came back by itself; what they saw; the count after; the record left; the error)" \
  [list [expr {!$::t_rescued}] $::seen [xschem get semaphore] [info exists ::execute(pipe,$id)] $::bg] [list 1 [list [list $WA sheetA.sch]] 0 0 boom2377fg]
catch {xschem set semaphore 0}

# a step handed to `execute` by another caller (the way a run of ASE-L hands its own)
set ::bg {} ; set ::seen {}
set ::execute(callback) {lappend ::seen other-caller ; error boom2377other}
set id [execute 0 sh -c {echo other}]
set went [t_until [list expr "!\[info exists ::execute(pipe,$id)\]"] 6000]
t_until {expr {[llength $::bg] > 0}} 5000
check "N15-2377 ANOTHER CALLER'S STEP THAT RAISES (handed to `execute` the way a run of ASE-L hands its own): the end of that run is carried out too: its records are taken away and the error is shown as before (the run's record gone; what the step did; the step still on record; the error)" \
  [list $went $::seen [info exists ::execute(callback,$id)] $::bg] [list 1 other-caller 0 boom2377other]
foreach k [list pipe,$id data,$id callback,$id status,$id cmd,$id win_path,$id] { catch {unset ::execute($k)} }

# what the commands raised carries its own record: its code, and the trace of the commands' own lines
set ::bg {} ; set ::bg_code {} ; set ::bg_info {} ; set ::seen {}
proc t_raise2377 {} { error boom2377code {} {T2377 7} }
t_sim_set 0
set id [t_run "$CB ; t_raise2377"]
t_rm $HOLD
t_until {expr {[llength $::bg] > 0}} 30000
check "N16-2377 WHAT THE COMMANDS RAISED IS RAISED WITH ITS OWN RECORD, as before: the error's code, and a trace that names the commands' own line (the error; its code; the trace names the proc the commands called)" \
  [list $::bg $::bg_code [expr {[string first t_raise2377 $::bg_info] >= 0}]] [list boom2377code {T2377 7} 1]
foreach k [list pipe,$id data,$id callback,$id status,$id cmd,$id win_path,$id] { catch {unset ::execute($k)} }
t_sim_set 1

set ::bg {} ; set ::seen {}
t_mark
t_rescue_arm 6000
catch {uplevel #0 [list simulate "$CB ; return ; lappend ::seen behind-the-return"]}
t_rescue_off
set id $::execute(id)
catch {update}
check "N12-2377 A `return` IN THE COMMANDS ends the commands and nothing else: what stood before it ran, what stands behind it did not, the press in the foreground comes back by itself, its window is free, the run's record is taken away, and nothing is said (came back by itself; what ran; the count after; the record left; sentences; errors)" \
  [list [expr {!$::t_rescued}] $::seen [xschem get semaphore] [info exists ::execute(pipe,$id)] [t_heard] $::bg] [list 1 [list [list $WA sheetA.sch]] 0 0 {} {}]
catch {xschem set semaphore 0}
t_sim_set 0

# the documented shape (src/xschemrc): `$execute(...)` and a variable of the caller's own are
# read by their bare names, and a variable is set
set ::bg {}
set ::t2377_rawfile /a/b2377.raw ; catch {unset ::t2377_got}
set id [t_run {set t2377_got [list $t2377_rawfile $execute(exitcode,last) [info level] [string trim $execute(data,last)]]}]
set went [t_end]
catch {update}
check "N13-2377 THE DOCUMENTED SHAPE OF THE COMMANDS (src/xschemrc: `\$execute(data,last)` and a variable of the caller's own, read by their bare names): they run at the top level, where those names are in reach, and a variable they set is the caller's afterwards (ended; the caller's variable, the exit code, the level, the simulator's text; errors)" \
  [list $went [expr {[info exists ::t2377_got] ? $::t2377_got : {not set}}] $::bg] [list 1 [list /a/b2377.raw 0 0 simulated] {}]

# the order at the run's end: the Simulate mark, the relay of the simulator's lines, the commands
proc t_order_mark {args} { lappend ::t_order mark }
proc t_order_relay {args} { lappend ::t_order relay }
set id [t_run {lappend ::t_order commands}]
set ::t_order {}
trace add execution set_simulate_button enter t_order_mark
trace add execution relay_sim_case_collisions enter t_order_relay
set went [t_end]
trace remove execution set_simulate_button enter t_order_mark
trace remove execution relay_sim_case_collisions enter t_order_relay
check "N14-2377 THE ORDER AT THE RUN'S END is the one it was: the Simulate mark, the relay of the simulator's own lines, then the commands (ended; the order)" \
  [list $went $::t_order] [list 1 {mark relay commands}]
rename ::bgerror {}
if {[llength [info procs ::t_bgerror0]]} { rename ::t_bgerror0 ::bgerror }

xschem load $FT ; catch {update}
set id [t_run $CB]
xschem select instance x1 fast
xschem descend
set lvl [xschem get currsch]
t_mark
set went [t_end]
check "N6-2377 A WAY DOWN DURING THE RUN: the window still shows the sheet of the press at its top level, so the commands run there, one level down, as before, and nothing is said (the level; ended; what they saw; sentences)" \
  [list $lvl $went $::seen [t_heard]] [list 1 1 [list [list $WA blk2377.sch]] {}]
xschem go_back
xschem load $FA ; catch {update}

clear_made
set id [t_run "$CB ; xschem netlist -noalert"]
xschem load $FC ; catch {update}
t_mark
set went [t_end]
check "N7-2377 THE WINDOW SHOWS ANOTHER SHEET AT THE END (another sheet was loaded into it while the simulator ran): the commands are NOT run (no netlist is written), and one sentence says so, why, and what to do: in the Command window, on stderr where there is none (ended; what the commands saw; netlists; the sentence: how many, where, its reason, its way out)" \
  [list $went $::seen [made] [t_one "were not run: the window that started it shows another sheet now ('sheetC.sch')." "Bring 'sheetA.sch' back into a window, then press Simulate there once more, or give there by hand the commands that were to follow$SAYS_RESULTS"]] \
  [list 1 {} {} [list 1 [t_where] 1 1]]
clear_made
xschem load $FA ; catch {update}

set ::cadence_compat0 0 ; catch {set ::cadence_compat0 $::cadence_compat}
set ::autotrim0 0 ; catch {set ::autotrim0 $::autotrim_wires}
set ::cadence_compat 1
set id [t_run $CB]
xschem load $FC ; catch {update}
t_mark
set went [t_end]
set h [lindex [t_heard] 0 1]
set ::cadence_compat $::cadence_compat0
catch {set ::autotrim_wires $::autotrim0}
check "N8-2377 IN CADENCE MODE the sentence does not name the Waves entry, which is turned off there (ended; sentences; names Waves; ends with the commands)" \
  [list $went [llength [t_heard]] [expr {[string first Waves $h] >= 0}] [string match {*or give there by hand the commands that were to follow.} $h]] {1 1 0 1}
xschem load $FA ; catch {update}

check "N9-2377 `xschem get semaphore <window>` reads the count of the tab or window of that name without making it current: the current one's own count, and -1 for a name that is not open" \
  [list [xschem get semaphore $WA] [xschem get semaphore] [xschem get semaphore .x77.drw]] {0 0 -1}

check "N10-2377 A RUN OF ASE-L IS NOT ON THIS ROAD: it hands the run's end its own step, which finds its session's window itself, and the step of a run is carried out as it was handed over (ASE-L's step; ASE-L calls no step of Simulate; the run's end adds none)" \
  [list [expr {[string first {ase::run_done} [info body ase::run_deck]] >= 0}] [expr {[string first {simulate_callback} [info body ase::run_deck]] < 0}] [expr {[string first {simulate_callback} [info body execute_fileevent]] < 0}]] {1 1 1}

# ── two windows ──
set WB {}
if {$GUI} {
  xschem new_schematic create_window {} $FB ; update
  foreach w [ctxs] { if {$w ne $WA} { set WB $w } }
}
if {$WB eq {}} {
  puts "skip: A1-2377 to L2-2377 two windows, a Waveforms window, tabs, the refusals with a second window, a Save as, the session log (no display: no second window is made)"
  t_finish
}
if {![winfo exists .ciw]} { catch {ciw_create} ; update }
set TB [winfo toplevel $WB]
proc lay {top geo} { catch {wm geometry $top $geo} ; update ; after 150 ; update }
lay . 760x460+40+40 ; lay $TB 760x460+900+40
raise . ; raise $TB ; update ; after 300 ; update
proc warp_to {X Y} {
  event generate . <Motion> -warp 1 -x [expr {$X - [winfo rootx .]}] -y [expr {$Y - [winfo rooty .]}]
  update
}
proc walk_to {X Y} {
  lassign [winfo pointerxy .] x0 y0
  set n [expr {int(max(abs($X-$x0), abs($Y-$y0)) / 40) + 1}]
  for {set i 1} {$i <= $n} {incr i} { warp_to [expr {$x0 + ($X-$x0)*$i/$n}] [expr {$y0 + ($Y-$y0)*$i/$n}] }
  update ; after 40 ; update
}
proc under {} { return [winfo containing {*}[winfo pointerxy .]] }
proc centre {w} { return [list [expr {[winfo rootx $w] + [winfo width $w]/2}] [expr {[winfo rooty $w] + [winfo height $w]/2}]] }
## the pointer into a window's drawing area, as a hand moves it: that window is current then
proc into {cv} {
  catch {if {[winfo exists .infotext] && [winfo ismapped .infotext]} { wm withdraw .infotext ; update }}
  lassign [centre $cv] x y
  if {[under] eq $cv} { warp_to [expr {[winfo screenwidth .] - 3}] [expr {[winfo screenheight .] - 3}] }
  warp_to $x $y ; walk_to [expr {$x + 30}] $y
  t_until [list expr "\[xschem get current_win_path\] eq {$cv}"] 3000
}
proc go {w} { if {[cur] ne $w} { xschem new_schematic switch $w } ; catch {update} }
foreach w [list $WA $WB] { go $w ; set ::netlist_dir $SIM ; set ::local_netlist_dir 0 }
## THE STATE A GROUP OF ROWS BEGINS WITH, whatever the rows before left (a row that is red must
## not leave the next one standing at a question about a sheet that is open twice): no stand-in
## at work, every tab and window but the main one closed unasked, the main window free and on
## sheetA, and a window of its own made anew on sheetB
proc t_reset {} {
  catch {t_rm $::HOLD}
  catch {t_rm $::HOLD2}
  t_until {expr {![llength [array names ::execute pipe,*]]}} 8000
  catch {xschem set semaphore 0}
  catch {xschem new_schematic switch $::WA}
  foreach w [ctxs] {
    if {$w eq $::WA} { continue }
    catch { xschem new_schematic switch $w ; xschem set semaphore 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} ; update }
  }
  catch { xschem new_schematic switch $::WA ; xschem set semaphore 0 ; xschem set_modify 0 }
  if {[sheet] ne {sheetA.sch}} { xschem load $::FA }
  catch {update}
  xschem new_schematic create_window {} $::FB ; update
  set ::WB {} ; foreach w [ctxs] { if {$w ne $::WA} { set ::WB $w } }
  set ::TB [winfo toplevel $::WB]
  lay $::TB 760x460+900+40 ; raise $::TB ; update ; after 300 ; update
  xschem new_schematic switch $::WB ; set ::netlist_dir $::SIM ; set ::local_netlist_dir 0
  clear_made
  catch {xschem statusmsg {}}
}
set HOLD2 [file join $S sim2.hold]

# ── A: asked in one window, the other one current at the end ──
into $WA
set c0 [cur]
set id [t_run $CB simulate_from_button]
into $WB
set c1 [cur] ; set u1 [under]
t_mark
set went [t_end]
check "A1-2377 A REAL POINTER: Simulate asked in the main window (the form of src/xschemrc: `simulate_from_button <commands>`), the pointer walks into the other window's drawing area while the simulator runs, the simulator ends: the commands run in the window that ASKED, on its sheet; the other window is the current one again afterwards, and nothing is said (current at the press; current after the walk; under the pointer; ended; what the commands saw; current after; sentences)" \
  [list $c0 $c1 $u1 $went $::seen [cur] [t_heard]] [list $WA $WB $WB 1 [list [list $WA sheetA.sch]] $WB {}]
set mb $::simulate_bg ; catch {set mb [set ::tctx::${WB}_simulate]}
check "A2-2377 THE Simulate MARK is as before: the window that asked carries the mark of a run that ended well, the other window none" \
  [list [set ::tctx::${WA}_simulate] [expr {$mb eq $::simulate_bg}]] {Green 1}

go $WA ; clear_made
set id [t_run "$CB ; xschem netlist -noalert"]
go $WB
set went [t_end]
set nl [made]
check "A3-2377 COMMANDS THAT WRITE A NETLIST: asked in the main window, the other window current at the end: the netlist written is the one of the sheet of the press, under its name, with its device, and none of the other sheet (ended; netlists; devices; current after)" \
  [list $went $nl [expr {$nl eq {sheetA.spice} ? [names_in [file join $SIM sheetA.spice]] : {}}] [cur]] [list 1 sheetA.spice RA $WB]
clear_made

go $WA ; set ::flat_netlist 1
go $WB ; set ::flat_netlist 0
go $WA
set ::own {}
set id [t_run {lappend ::own $::flat_netlist}]
go $WB
set went [t_end]
set b1 $::flat_netlist
go $WA ; set a1 $::flat_netlist ; set ::flat_netlist 0
check "A4-2377 THE SETTINGS A WINDOW KEEPS FOR ITSELF: the commands read the asking window's value, and after the way back the window that was current reads its own again, the asking window still its own (read by the commands; the other window after; the asking window after)" \
  [list $went $::own $b1 $a1] {1 1 0 1}

go $WB
set id [t_run $CB]
go $WA
set went [t_end]
check "A5-2377 THE OTHER WAY ROUND: asked in the window of its own, the main window current at the end: the commands run in the window of its own; the main window is current again (ended; what they saw; current after)" \
  [list $went $::seen [cur]] [list 1 [list [list $WB sheetB.sch]] $WA]

set ::bg {}
if {[llength [info procs ::bgerror]]} { rename ::bgerror ::t_bgerror0 }
proc ::bgerror {msg} { lappend ::bg $msg }
go $WA
set id [t_run "$CB ; error boom2377"]
go $WB
t_rm $HOLD
set went [t_until {expr {[llength $::bg] > 0}} 30000]
check "A6-2377 COMMANDS THAT RAISE, ASKED IN THE OTHER WINDOW: they ran in the window that asked, what they raised is raised as before, and the window that was current is current again (a background error; what they saw; the error; current after)" \
  [list $went $::seen $::bg [cur]] [list 1 [list [list $WA sheetA.sch]] boom2377 $WB]
rename ::bgerror {}
if {[llength [info procs ::t_bgerror0]]} { rename ::t_bgerror0 ::bgerror }
catch {unset ::execute(pipe,$id)}

go $WA
set ::third {}
set id [t_run "$CB ; xschem new_schematic create_window {} [list $FD] ; set ::third \[xschem get current_win_path\]"]
go $WB
set went [t_end]
check "A7-2377 COMMANDS THAT MAKE A WINDOW CURRENT THEMSELVES (they open a window for a third sheet): they ran in the window that asked, and the window they made stays the current one, as with one window alone (ended; what they saw; a third window; current after)" \
  [list $went $::seen [expr {$::third ni [list {} $WA $WB]}] [expr {[cur] eq $::third}]] [list 1 [list [list $WA sheetA.sch]] 1 1]
catch { go $::third ; xschem set_modify 0 ; xschem new_schematic destroy $::third {} ; update }

go $WB
set id [t_run "$CB ; xschem set_modify 0 ; xschem new_schematic destroy $WB {}"]
go $WA
t_rm $HOLD
set went [t_until [list expr "\[lsearch -exact \[ctxs\] {$WB}\] < 0"] 30000]
catch {update} ; after 200 ; catch {update}
check "A8-2377 COMMANDS THAT CLOSE THEIR OWN WINDOW: they ran in it, it is closed, and the window that was current is the current one (closed; what they saw; current after; the windows left)" \
  [list $went $::seen [cur] [ctxs]] [list 1 [list [list $WB sheetB.sch]] $WA [list $WA]]
catch {unset ::execute(pipe,$id)}
catch {t_until [list expr "!\[info exists ::execute(pipe,$id)\]"] 3000}

# a copy rides the pointer in the window that is current at the end: it rides on afterwards
t_reset
go $WB
xschem select_all
set n0 [xschem get instances]
xschem callback $WB 2 300 200 99 0 0 0
set u0 [expr {([xschem get ui_state] & 64) != 0}]
go $WA
set went0 [expr {[cur] eq $WA}]
set id [t_run $CB]
go $WB
set went [t_end]
set u1 [expr {([xschem get ui_state] & 64) != 0}]
set c1 [cur]
xschem callback $WB 2 300 200 65307 0 0 0
set u2 [expr {([xschem get ui_state] & 64) != 0}]
check "A9-2377 A COPY RIDES THE POINTER IN THE WINDOW THAT IS CURRENT AT THE END: the commands run in the window that asked, the other window is current again and the copy still rides the pointer there; Escape gives it up and nothing was put down (a copy in hand; ended; what the commands saw; current after; still in hand; given up; the devices as before)" \
  [list $u0 $went $::seen [expr {$c1 eq $WB}] $u1 $u2 [expr {[xschem get instances] == $n0}]] [list 1 1 [list [list $WA sheetA.sch]] 1 1 0 1]
xschem unselect_all ; xschem set_modify 0

t_reset

# ── R: not run, one sentence ──
go $WB ; clear_made
set id [t_run "$CB ; xschem netlist -noalert"]
xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update
set left [ctxs] ; set c0 [cur]
xschem statusmsg {}
t_mark
set went [t_end]
check "R1-2377 THE WINDOW OF THE PRESS IS CLOSED BEFORE THE SIMULATOR ENDS: the commands are not run on the sheet that is left (no netlist is written), and one sentence in the Command window says so, why, and what to do (the windows left; ended; what the commands saw; netlists; the sentence: how many, where, its reason, its way out; current)" \
  [list $left $went $::seen [made] [t_one "the simulation of 'sheetB.sch' has ended, and the commands that were to follow it were not run: the window that started it is closed." "Open 'sheetB.sch' again, then press Simulate there once more, or give there by hand the commands that were to follow$SAYS_RESULTS"] [cur]] \
  [list [list $WA] 1 {} {} {1 pane 1 1} $c0]
set st {} ; catch {set st [xschem get statusmsg]}
check "R2-2377 AND ITS SHORT FORM STANDS IN THE STATUS LINE OF THE WINDOW THE DESIGNER IS IN: what was not run first, the sheet's name last, so that a narrow window cuts the name and not the message" \
  $st "Simulate: the commands to follow were not run; see the Command window ('sheetB.sch')"
set r10 {} ; catch {set r10 [xschem::short_say {t2377 a later short form}]}
set st {} ; catch {set st [xschem get statusmsg]}
check "R10-2377 THAT SHORT FORM GIVES WAY TO A LATER ONE, as every short form does while it is held (where the later one was written; the status line)" \
  [list $r10 $st] [list status {t2377 a later short form; see the Command window}]
xschem statusmsg {}
clear_made
xschem statusmsg {}

t_reset
go $WB
set id [t_run "$CB ; xschem netlist -noalert"]
xschem load $FC ; update
go $WA
t_mark
set went [t_end]
check "R3-2377 THE WINDOW OF THE PRESS SHOWS ANOTHER SHEET AND IS NOT THE CURRENT ONE: not run, no netlist, one sentence that names the sheet it shows now; the window that is current stays current (ended; what the commands saw; netlists; the sentence; current)" \
  [list $went $::seen [made] [t_one "were not run: the window that started it shows another sheet now ('sheetC.sch')." "Bring 'sheetB.sch' back into a window, then press Simulate there once more"] [cur]] \
  [list 1 {} {} {1 pane 1 1} $WA]
go $WB ; xschem load $FB ; update

go $WA ; clear_made
set id [t_run "$CB ; xschem netlist -noalert"]
go $WB
xschem set semaphore 1
t_mark
set went [t_end]
set heard [t_one "were not run: a command is under way in the window in front ('sheetB.sch'), so the window that started the simulation could not be made the current one." "Let that command end (close its dialog, or wait for it), then go to the window of 'sheetA.sch' and press Simulate there once more"]
set c1 [cur] ; set s1 [xschem get semaphore]
xschem set semaphore 0
check "R4-2377 THE WINDOW THAT IS CURRENT IS IN THE MIDDLE OF A COMMAND AT THE END: it cannot be left, so the commands are not run there (no netlist is written), and one sentence says so and names the way out; the window stays current and as busy as it was (ended; what the commands saw; netlists; the sentence; current; its count)" \
  [list $went $::seen [made] $heard $c1 $s1] [list 1 {} {} {1 pane 1 1} $WB 1]
clear_made

t_reset
go $WA
set id [t_run "$CB ; xschem netlist -noalert"]
xschem set semaphore 1
xschem new_schematic create_window {} $FD ; update
set WD [cur]
t_mark
set went [t_end]
set heard [t_one "were not run: a command is under way in the window that started it." "Let that command end (close its dialog, or wait for it), then go to the window of 'sheetA.sch' and press Simulate there once more"]
set c1 [cur] ; set s1 [xschem get semaphore $WA]
go $WA ; xschem set semaphore 0
catch { go $WD ; xschem set_modify 0 ; xschem new_schematic destroy $WD {} ; update }
check "R5-2377 THE WINDOW OF THE PRESS IS IN THE MIDDLE OF A COMMAND AND ANOTHER WINDOW IS CURRENT (a window was made while a command was under way there): the window of the press is not gone to, the commands are not run, one sentence; the new window stays current and the window of the press as busy as it was (a new window; ended; what the commands saw; netlists; the sentence; current; the count of the window of the press)" \
  [list [expr {$WD ni [list $WA $WB]}] $went $::seen [made] $heard [expr {$c1 eq $WD}] $s1] [list 1 1 {} {} {1 pane 1 1} 1 1]
clear_made

# a simulator in the foreground: its window waits, a window is made meanwhile and is current at the end
t_reset
go $WA
t_sim_set 1
set ::seen {} ; set ::fgcur {} ; set ::fgsem {}
wfile $HOLD held
after 400 [list apply {{fd hold} {
  catch {xschem new_schematic create_window {} $fd}
  catch {update}
  set ::fgcur [xschem get current_win_path]
  t_rm $hold
}} $FD $HOLD]
t_mark
set id [uplevel #0 [list simulate "$CB ; lappend ::fgsem \[xschem get semaphore\]"]]
set c1 [cur] ; set sA [xschem get semaphore $WA]
t_sim_set 0
check "R6-2377 A SIMULATOR IN THE FOREGROUND WHOSE WINDOW IS NOT THE CURRENT ONE AT ITS END (it waits; a window that was made meanwhile is current): the commands run in the window that asked, under the mark of its wait as before; afterwards the other window is current again, the mark is off, and nothing is said (another window current while it waited; what the commands saw; the count while they ran; the same window current after; the count of the window that asked; sentences)" \
  [list [expr {$::fgcur ni [list {} $WA $WB]}] $::seen $::fgsem [expr {$c1 eq $::fgcur}] $sA [t_heard]] [list 1 [list [list $WA sheetA.sch]] 1 1 0 {}]
catch { go $::fgcur ; xschem set_modify 0 ; xschem new_schematic destroy $::fgcur {} ; update }

# a Waveforms window (a window marked as one, with the viewer's own record of it) is current and in
# the middle of a command at the end: the sentence names it as that, not as a sheet with no name
t_reset
set r8 {no window}
if {[catch {
  go $WA
  xschem new_schematic create_window {} {} ; update
  set WV {} ; foreach w [ctxs] { if {$w ni [list $WA $WB]} { set WV $w } }
  go $WV ; xschem set wave_viewer 1
  dict set ::wviewer::windows t2377 [dict create top [winfo toplevel $WV] win_path $WV]
  go $WA
  set id [t_run $CB]
  go $WV
  xschem set semaphore 1
  t_mark
  set went [t_end]
  set r8 [list [window_is_viewer $WV] $went $::seen [t_one "were not run: a command is under way in the Waveforms window, so the window that started the simulation could not be made the current one." "then go to the window of 'sheetA.sch' and press Simulate there once more"] [expr {[cur] eq $WV}]]
  xschem set semaphore 0
  dict unset ::wviewer::windows t2377
  xschem set wave_viewer 0
} err]} { set r8 "raised: $err" }
check "R8-2377 A WAVEFORMS WINDOW IS CURRENT AND IN THE MIDDLE OF A COMMAND AT THE END (a window marked as one): the commands are not run and the sentence names the Waveforms window (a Waveforms window; ended; what the commands saw; the sentence; current)" \
  $r8 [list 1 1 {} {1 pane 1 1} 1]

# a Waveforms window took the place of the window of the press, which was closed
t_reset
set r9 {no window}
if {[catch {
  go $WB
  set id [t_run $CB]
  xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update
  go $WA
  xschem new_schematic create_window {} {} ; update
  set WV {} ; foreach w [ctxs] { if {$w ne $WA} { set WV $w } }
  go $WV ; xschem set wave_viewer 1
  dict set ::wviewer::windows t2377 [dict create top [winfo toplevel $WV] win_path $WV]
  go $WA
  t_mark
  set went [t_end]
  set r9 [list [expr {$WV eq $WB}] [window_is_viewer $WV] $went $::seen [t_one "were not run: the window that started it is closed." "Open 'sheetB.sch' again"]]
  dict unset ::wviewer::windows t2377
  go $WV ; xschem set wave_viewer 0
} err]} { set r9 "raised: $err" }
check "R9-2377 A WAVEFORMS WINDOW TOOK THE PLACE OF THE CLOSED WINDOW OF THE PRESS (a window marked as one, under the same name): it is not the window of the press: the commands are not run and the sentence says the window is closed (the same name; a Waveforms window; ended; what the commands saw; the sentence)" \
  $r9 [list 1 1 1 {} {1 pane 1 1}]

# the Command window closed (it is withdrawn, the pane stays)
t_reset
go $WB
set id [t_run $CB]
xschem load $FC ; update
wm withdraw .ciw ; update
xschem statusmsg {}
t_mark
set went [t_end]
set heard [t_heard]
set st {} ; catch {set st [xschem get statusmsg]}
check "R7-2377 WITH THE COMMAND WINDOW CLOSED the sentence is in its pane, where it is read when the window is opened again, and its short form is in the status line of the window the designer is in (ended; sentences; where; the status line)" \
  [list $went [llength $heard] [lindex $heard 0 0] $st] [list 1 1 pane "Simulate: the commands to follow were not run; see the Command window ('sheetB.sch')"]
xschem statusmsg {}

# ── K: a File > Save as during the run ──
t_reset
set FK [file join $FX sheetK.sch]
file copy -force $FB $FK
go $WB ; xschem load $FK ; update
set id [t_run $CB]
set FK2 [file join $FX sheetK2.sch]
xschem saveas $FK2 schematic
update
set shows [sheet]
go $WA
t_mark
set went [t_end]
check "K1-2377 A File > Save as THAT WORKED DURING THE RUN: the window shows the sheet of the press under its new name, so the commands run there, and nothing is said (the name it shows; ended; what the commands saw; sentences; current after)" \
  [list $shows $went $::seen [t_heard] [cur]] [list sheetK2.sch 1 [list [list $WB sheetK2.sch]] {} $WA]
# a second press in the same window on another sheet while the first simulator still runs:
# the first run's commands are not carried to the other sheet
go $WB
wfile $HOLD held ; t_sim_set 0 ; set ::seen {}
set id1 [uplevel #0 [list simulate "lappend ::seen first ; $CB"]]
xschem load $FB ; update
wfile $HOLD2 held
set sim(spice,0,cmd) [list $SIMSH $HOLD2]
set id2 [uplevel #0 [list simulate "lappend ::seen second ; $CB"]]
set sim(spice,0,cmd) [list $SIMSH $HOLD]
go $WA
t_mark
t_rm $HOLD
set went1 [t_until [list expr "!\[info exists ::execute(pipe,$id1)\]"] 30000]
set seen1 $::seen ; set heard1 [llength [t_heard]]
t_rm $HOLD2
set went2 [t_until [list expr "!\[info exists ::execute(pipe,$id2)\]"] 30000]
check "K2-2377 TWO PRESSES IN ONE WINDOW, THE SHEET CHANGED BETWEEN THEM: the first simulator's commands are not run on the second sheet (one sentence), the second simulator's run on it (the first ended; what ran by then; sentences by then; the second ended; what ran in all)" \
  [list $went1 $seen1 $heard1 $went2 $::seen] [list 1 {} 1 1 [list second [list $WB sheetB.sch]]]

# a simulator the editor takes for one in a terminal window (its command begins with the word of
# the terminal setting): the note of the press does not follow a Save as there
t_reset
set FK3 [file join $FX sheetK3.sch]
file copy -force $FB $FK3
go $WB ; xschem load $FK3 ; update
set term0 $::terminal
set ::terminal $SIMSH
set id [t_run $CB]
set FK4 [file join $FX sheetK4.sch]
catch {xschem saveas $FK4 schematic} ; update
set shows [sheet]
go $WA
t_mark
set went [t_end]
set ::terminal $term0
check "K3-2377 A SIMULATOR IN A TERMINAL WINDOW AND A Save as DURING ITS RUN: the window's note of the press does not follow the new name there, so the commands are not run and one sentence names the sheet the window shows now (the name it shows; ended; what the commands saw; the sentence; current)" \
  [list $shows $went $::seen [t_one "were not run: the window that started it shows another sheet now ('sheetK4.sch')." "Bring 'sheetK3.sch' back into a window, then press Simulate there once more"] [cur]] [list sheetK4.sch 1 {} {1 pane 1 1} $WA]

# ── W: a Waveforms window current at the end ──
# (a window that is a Waveforms window to the editor: the mark of its context, as
# wviewer::open leaves it; no session is opened and nothing is simulated)
t_reset
set w1 {no window}
if {[catch {
  go $WA
  xschem new_schematic create_window {} {} ; update
  set WV {} ; foreach w [ctxs] { if {$w ni [list $WA $WB]} { set WV $w } }
  go $WV ; xschem set wave_viewer 1
  go $WA
  set id [t_run $CB]
  go $WV
  set c0 [cur] ; set v0 [xschem get wave_viewer]
  set went [t_end]
  set w1 [list [expr {$WV ne {}}] [expr {$c0 eq $WV}] $v0 $went $::seen [expr {[cur] eq $WV}]]
  go $WV ; xschem set wave_viewer 0
} err]} { set w1 "raised: $err" }
check "W1-2377 A WAVEFORMS WINDOW CURRENT AT THE END (a window marked as one): the commands run in the window that asked, and the Waveforms window is the current one again (a window; current before; a Waveforms window; ended; what the commands saw; current after)" \
  $w1 [list 1 1 1 1 [list [list $WA sheetA.sch]] 1]

# ── T: tabs ──
t_reset
if {![info exists ::tabbed_interface] || !$::tabbed_interface} {
  puts "skip: T1-2377 to T5-2377 the tab that was in front is in front again (the tabs are off here)"
} else {
  go $WA
  xschem new_schematic create {} $FC ; update
  set WC [cur]
  set ::netlist_dir $SIM ; set ::local_netlist_dir 0
  xschem new_schematic create {} $FD ; update
  set WE [cur]
  go $WA ; update
  set id [t_run $CB]
  go $WC ; update
  go $WE ; update
  set q1 [tab_queue LIST]
  set f0 [front]
  # (the Command window was the window the designer made active last, as after a typed line)
  set law0 {} ; catch {set law0 $::last_active_window}
  set ::last_active_window 1
  t_mark
  set went [t_end]
  set act [regexp -all {activated} [string range [pane] $::t_m_pane end]]
  set law1 $::last_active_window
  catch {set ::last_active_window $law0}
  check "T1-2377 TABS: asked in the first tab, the third tab in front at the end (the second was in front before it): the commands run in the tab that asked; the third tab is current and in front again, and the order in which the tabs were last in front is as it was, so the key of the tab before still goes to the second; the Command window gets no line of a window made active, and the window the designer made active last is still on record (three tabs; the tab in front before; ended; what the commands saw; current after; in front after; the order kept; the tab before; lines of a window made active; the window on record)" \
    [list [expr {[llength [lsort -unique [list $WA $WC $WE]]] == 3}] [expr {$f0 eq $WE}] $went $::seen [expr {[cur] eq $WE}] [expr {[front] eq $WE}] [expr {[tab_queue LIST] eq $q1}] [expr {[tab_queue PREVIOUS] eq $WC}] $act $law1] [list 1 1 1 [list [list $WA sheetA.sch]] 1 1 1 1 0 1]
  catch { go $WE ; xschem set_modify 0 ; xschem new_schematic destroy $WE {} ; update }

  go $WA ; update
  set id [t_run $CB]
  go $WC ; update
  into $WB
  set c0 [cur] ; set f0 [front]
  set went [t_end]
  check "T2-2377 TABS AND A WINDOW OF ITS OWN: asked in the first tab, the second tab in front, the window of its own current at the end: the commands run in the tab that asked; the window of its own is current again and the second tab is still the one in front (current before; in front before; ended; what the commands saw; current after; in front after)" \
    [list [expr {$c0 eq $WB}] [expr {$f0 eq $WC}] $went $::seen [expr {[cur] eq $WB}] [expr {[front] eq $WC}]] [list 1 1 1 [list [list $WA sheetA.sch]] 1 1]

  go $WA ; update
  set id [t_run "$CB ; xschem redraw"]
  go $WC ; update
  into $WB
  set went [t_end]
  check "T3-2377 THE SAME, THE COMMANDS REDRAW (the form of src/xschemrc ends with a redraw): the tab they drew is not left in front; the second tab is in front again and the window of its own current (ended; what the commands saw; current after; in front after)" \
    [list $went $::seen [expr {[cur] eq $WB}] [expr {[front] eq $WC}]] [list 1 [list [list $WA sheetA.sch]] 1 1]

  go $WC ; update
  set id [t_run $CB]
  xschem new_schematic detach $WC ; update ; after 300 ; update
  set TC {.} ; catch {set TC [winfo toplevel $WC]}
  go $WA ; update
  set went [t_end]
  check "T4-2377 A TAB DETACHED TO A WINDOW OF ITS OWN WHILE ITS SIMULATOR RAN: the commands run in that window, on its sheet; the main window is current again (a window of its own; ended; what the commands saw; current after)" \
    [list [expr {$TC ne {.}}] $went $::seen [cur]] [list 1 1 [list [list $WC sheetC.sch]] $WA]
  catch { go $WC ; xschem set_modify 0 ; xschem new_schematic destroy $WC {} ; update }
  go $WA
}

# ── S: the first tab or window is closed while the run of the second is under way ──
## the window's own number (it stays with the sheet where the engine gives the sheet another place)
proc t_num {w} { set n {} ; foreach e [xschem windows] { if {[lindex $e 0] eq $w} { set n [lindex $e 5] } } ; return $n }
proc t_places {num} {
  set o {}
  foreach e [xschem windows] { lappend o [list [lindex $e 0] [file tail [lindex $e 4]] [expr {[lindex $e 5] eq $num}]] }
  return $o
}
t_reset
catch { go $WB ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update }
go $WA ; update
if {![info exists ::tabbed_interface] || !$::tabbed_interface} {
  puts "skip: S1-2377 S3-2377 S4-2377 S5-2377 the first tab closed while the second tab's simulator runs; a tab at the place of a closed one (the tabs are off here)"
} else {
  xschem new_schematic create {} $FB ; update
  set W2 [cur]
  set ::netlist_dir $SIM ; set ::local_netlist_dir 0
  clear_made
  set n2 [t_num $W2]
  set id [t_run "$CB ; xschem netlist -noalert"]
  go $WA ; update
  xschem set_modify 0
  t_mark
  # File > Close schematic in the first tab: nothing is asked (it has no run and no edit)
  close_schematic_entry ; update
  set left [t_places $n2]
  set went [t_end]
  check "S1-2377 TABS, THE FIRST TAB CLOSED WHILE THE SECOND TAB'S SIMULATOR RUNS (Simulate with commands in the second tab, the first tab brought in front and closed by File > Close schematic: the sheet of the press is given the first place and its old name is gone): the commands run on the sheet of the press, in the window that shows it, its netlist is written, and nothing is said (the second tab is another one; what is open after the close, with the number of the press; ended; what the commands saw; the netlist written; sentences)" \
    [list [expr {$W2 ne $WA}] $left $went $::seen [made] [t_heard]] [list 1 [list [list $WA sheetB.sch 1]] 1 [list [list $WA sheetB.sch]] sheetB.spice {}]
  clear_made

  # the control: the window of the press itself is closed
  go $WA ; update
  xschem new_schematic create {} $FC ; update
  set W3 [cur]
  set id [t_run "$CB ; xschem netlist -noalert"]
  xschem set_modify 0 ; xschem new_schematic destroy $W3 {} ; update
  t_mark
  set went [t_end]
  check "S3-2377 THE CONTROL: THE TAB OF THE PRESS ITSELF IS CLOSED: the commands are not run, no netlist is written, and the sentence says the window is closed (ended; what the commands saw; the netlist written; one sentence, in the pane, with the reason and the way out)" \
    [list $went $::seen [made] [t_one "were not run: the window that started it is closed." "Open 'sheetC.sch' again"]] [list 1 {} {} {1 pane 1 1}]
  clear_made

  # a tab made at the place of the closed one, showing another sheet
  go $WA ; update
  xschem new_schematic create {} $FC ; update
  set W3 [cur]
  set id [t_run "$CB ; xschem netlist -noalert"]
  xschem set_modify 0 ; xschem new_schematic destroy $W3 {} ; update
  go $WA ; update
  xschem new_schematic create {} $FD ; update
  set W4 [cur]
  t_mark
  set went [t_end]
  check "S4-2377 A TAB AT THE PLACE OF THE CLOSED TAB OF THE PRESS, SHOWING ANOTHER SHEET, is not the window of the press: the commands are not run and the sentence says the window is closed (the same name; ended; what the commands saw; the netlist written; one sentence, in the pane, with the reason and the way out)" \
    [list [expr {$W4 eq $W3}] $went $::seen [made] [t_one "were not run: the window that started it is closed." "Open 'sheetC.sch' again"]] [list 1 1 {} {} {1 pane 1 1}]
  clear_made
  catch { go $W4 ; xschem set_modify 0 ; xschem new_schematic destroy $W4 {} ; update }

  # a tab made at the place of the closed one, showing the sheet of the press again
  go $WA ; update
  xschem new_schematic create {} $FC ; update
  set W3 [cur]
  set id [t_run "$CB ; xschem netlist -noalert"]
  xschem set_modify 0 ; xschem new_schematic destroy $W3 {} ; update
  go $WA ; update
  xschem new_schematic create {} $FC ; update
  set W4 [cur]
  t_mark
  set went [t_end]
  check "S5-2377 CLOSED STAYS CLOSED: the tab of the press closed and the same sheet opened again in a tab at its place: that tab is another window, the commands are not run in it, and the sentence says the window is closed and that the sheet is open in another window, where Simulate is pressed once more; it does not say to open the sheet again (the same name; ended; what the commands saw; the netlist written; one sentence, in the pane, with the reason and the way out; it does not say `Open ... again`)" \
    [list [expr {$W4 eq $W3}] $went $::seen [made] [t_one "were not run: the window that started it is closed." "'sheetC.sch' is open in another window now: press Simulate there once more, or give there by hand"] [lindex [t_one "x" "Open 'sheetC.sch' again"] 3]] [list 1 1 {} {} {1 pane 1 1} 0]
  clear_made
  catch { go $W4 ; xschem set_modify 0 ; xschem new_schematic destroy $W4 {} ; update }
  go $WA ; update
}

# two windows, the tabs turned off: the main window's sheet closed while the other window's simulator runs
t_reset
catch { go $WB ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update }
go $WA ; update
set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set s2 {}
if {[catch {
  set ::tabbed_interface 0 ; setup_tabbed_interface ; update
  xschem new_schematic create {} $FB ; update
  set W2 [cur]
  set T2 [winfo toplevel $W2]
  set ::netlist_dir $SIM ; set ::local_netlist_dir 0
  clear_made
  set n2 [t_num $W2]
  set id [t_run "$CB ; xschem netlist -noalert"]
  go $WA ; update
  xschem set_modify 0
  t_mark
  close_schematic_entry ; update
  set left [t_places $n2]
  set went [t_end]
  set s2 [list [expr {$T2 ne {.}}] $left $went $::seen [made] [t_heard]]
} err]} { set s2 "raised: $err" }
check "S2-2377 TWO WINDOWS, THE TABS TURNED OFF, THE MAIN WINDOW'S SHEET CLOSED WHILE THE OTHER WINDOW'S SIMULATOR RUNS (File > Close schematic in the main window: the sheet of the press is taken into the main window and its own window goes): the commands run on the sheet of the press, in the window that shows it, its netlist is written, and nothing is said (the press was in a window of its own; what is open after the close, with the number of the press; ended; what the commands saw; the netlist written; sentences)" \
  $s2 [list 1 [list [list $WA sheetB.sch 1]] 1 [list [list $WA sheetB.sch]] sheetB.spice {}]
clear_made
catch {
  foreach w [ctxs] { if {$w ne $WA} { go $w ; xschem set_modify 0 ; xschem new_schematic destroy $w {} ; update } }
  go $WA ; update
  set ::tabbed_interface $tabs0 ; setup_tabbed_interface ; update
}

# a save under another name AND the first tab or window closed, in one run, in either order
foreach {row how order} {S6 tabs save-then-close S7 tabs close-then-save S8 windows save-then-close S9 windows close-then-save} {
  t_reset
  catch { go $WB ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update }
  go $WA ; update
  set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
  set r {}
  if {$how eq {tabs} && !$tabs0} { puts "skip: $row-2377 a save under another name and the first tab closed in one run (the tabs are off here)" ; continue }
  if {[catch {
    if {$how eq {windows}} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
    set FP [file join $FX press$row.sch] ; file copy -force $FB $FP
    set FN [file join $FX renamed$row.sch]
    xschem new_schematic create {} $FP ; update
    set W2 [cur]
    set ::netlist_dir $SIM ; set ::local_netlist_dir 0
    clear_made
    set n2 [t_num $W2]
    set id [t_run "$CB ; xschem netlist -noalert"]
    if {$order eq {save-then-close}} { xschem saveas $FN schematic ; update }
    go $WA ; update ; xschem set_modify 0
    close_schematic_entry ; update
    if {$order eq {close-then-save}} { xschem saveas $FN schematic ; update }
    set left [t_places $n2]
    t_mark
    set went [t_end]
    set r [list [expr {$W2 ne $WA}] $left $went $::seen [made] [t_heard]]
  } err]} { set r "raised: $err" }
  check "$row-2377 A SAVE UNDER ANOTHER NAME AND THE FIRST [expr {$how eq {tabs} ? {TAB} : {WINDOW'S SHEET}}] CLOSED DURING ONE RUN ($how, $order; Simulate with commands in the second [expr {$how eq {tabs} ? {tab} : {window}}]): the commands run in the window of the press, on the sheet under its new name: the netlist of the new name is written and none of the old one, and nothing is said (the press was in another place; what is open at the end, with the number of the press; ended; what the commands saw; the netlist written; sentences)" \
    $r [list 1 [list [list $WA renamed$row.sch 1]] 1 [list [list $WA renamed$row.sch]] renamed$row.spice {}]
  clear_made
  catch {
    foreach w [ctxs] { if {$w ne $WA} { go $w ; xschem set_modify 0 ; xschem new_schematic destroy $w {} ; update } }
    go $WA ; update
    set ::tabbed_interface $tabs0 ; setup_tabbed_interface ; update
  }
}
t_reset
check "S10-2377 NO NOTE OF A PRESS IS LEFT BEHIND when its run has ended, under a window's name or under a window's number, also where the window of the press was closed during the run (the notes kept by number; the notes kept by name)" \
  [list [lsort [array names ::simulate_callback_note]] [lsort [info vars ::tctx::*_simulate_press]]] [list {} {}]

# ── L: the session log ──
t_reset
set logf {} ; catch {set logf [xschem get actionlog_filename]}
if {$logf eq {} || ![file exists $logf]} {
  puts "skip: L1-2377 L2-2377 the session log holds no line of the switch there or back (no session log: run with --logdir)"
} else {
  proc loglines {from} {
    set o {}
    foreach l [lrange [split [string trimright [rfile $::logf] \n] \n] $from end] { if {![string match {#*} $l] && $l ne {}} { lappend o $l } }
    return $o
  }
  proc logn {} { return [llength [split [string trimright [rfile $::logf] \n] \n]] }
  go $WA ; update
  set n0 [logn]
  set id [t_run $CB]
  go $WB
  set went [t_end]
  set l1 [loglines $n0]
  check "L1-2377 THE SESSION LOG HOLDS NO LINE OF THE SWITCH TO THE WINDOW THAT ASKED OR OF THE WAY BACK, and a Simulate writes what it wrote: commands that write no line themselves, asked in one window, the other current at the end (ended; what they saw; the live lines from the press to the end)" \
    [list $went $::seen $l1] [list 1 [list [list $WA sheetA.sch]] {}]
  # (a window's line ends with the word `sheet` in an xschem where a Waveforms window took a place)
  set sw [expr {![catch {xschem get wave_viewer_was_open} wo] && $wo eq {1} ? { sheet} : {}}]
  # a line of work in the other window first: the log has that window in front
  go $WB ; update ; clear_made
  xschem netlist -noalert
  go $WA ; update ; clear_made
  set n0 [logn]
  set id [t_run "xschem netlist -noalert"]
  go $WB
  set went [t_end]
  set l2 [loglines $n0]
  set nl [made] ; clear_made
  set n1 [logn]
  xschem netlist -noalert
  set l3 [loglines $n1]
  clear_made
  check "L2-2377 COMMANDS THAT WRITE A LINE (a netlist), the log having the other window in front: their line stands behind the line of the window they ran in, and the next line of work in the other window behind that window's line, so the log given again writes the same sheets' netlists (ended; the netlist written; the lines of the commands; the lines of the work after)" \
    [list $went $nl $l2 $l3] [list 1 sheetA.spice [list "xschem new_schematic switch $WA $FA$sw" {xschem netlist}] [list "xschem new_schematic switch $WB $FB$sw" {xschem netlist}]]
}

t_finish
