# Issue 2298: A REPLAYED LOG STARTS NO SIMULATOR OF THE EDITOR, STOPS NONE AND WRITES NO NETLIST.
# The editor's own doors write live lines into the session log: the menu bar's `Netlist`
# (`xschem netlist -erc`; the keys write `xschem netlist ...` too), the menu bar's `Simulate`
# (`simulate_from_button`), `xschem simulate` typed in the Command window, and Tools > `OP
# Analyzer` (`opaw::key`). Given again, each was carried out: the netlist written anew in the
# netlist folder, the editor's simulator started over what stood there (or, with a
# simulation under way, STOPPED: the menu bar's `Simulate` stops a run that is on), the
# analyzer's own simulator started. ASE-L's run lines were already held (issue 2257).
# Now a line of a log that is being given again does none of it: it says one sentence in the
# Command window that names the entry to press, and the replay door's end sentence counts it
# under its own kind (issue 2299). The same command by hand, from a script or from a proc
# runs as before.
# Each case runs in a SECOND xschem on this suite's display. The simulator's start
# (`execute`), the stop (`kill_running_cmds`) and the analyzer's window (`opaw::open_on`) are
# stood in for and counted: nothing is started by this suite. The netlist is the product's.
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
set scratch [test_scratch replay_holds_editor_2298]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: tb.sch (a resistor R1), t2.sch (R2), t3.sch (R3), a bench tbb.sch with a block
# x1 (cell blk) and a resistor xr. The scratch folder is new and empty at every run.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch fx] ; file mkdir $FX
wfile [file join $FX tb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
wfile [file join $FX t2.sch] "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
wfile [file join $FX t3.sch] "$head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}"
set f [open [file join $FX library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $FX"
close $f

# A SECOND XSCHEM on tb.sch (a fresh one), on this suite's display where there is one. <log>:
# 1 it writes a session log into <folder>/logdir. Its undo folders are made under its own
# folder. Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {}
proc child {tag log body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set tbb [file join $fx tbb.sch]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
# the boxes, each counted and answered by a stand-in: `Already open` (::answer), every other
# message box (::manswer: the close's question), `save file?` (::sanswer: yes, no, {} for Cancel)
set ::boxes 0 ; set ::answer cancel
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
set ::mboxes 0 ; set ::manswer ok
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { incr ::mboxes ; return $::manswer }
set ::sboxes 0 ; set ::sanswer yes
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return $::sanswer }
# the Load form: counted, answered with ::formfile ({}: the form is left)
set ::forms 0 ; set ::formfile {}
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { incr ::forms ; return $::formfile }
# a pick in a menu of the menu bar, by the entry's label: 1 where the entry was found
proc menu_pick {menu label} {
  set last [$menu index end]
  for {set k 0} {$k <= $last} {incr k} {
    if {![catch {$menu entrycget $k -label} l] && $l eq $label} { $menu invoke $k ; update ; return 1 }
  }
  return 0
}
# a step of this file is script text, which the questions asked of a hand alone do not ask: a
# pick is marked as a hand's with the mark the Command window sets for a typed line
proc as_hand {script} { set was [typed_mark_on] ; set c [catch {uplevel #0 $script} r] ; typed_mark_off $was ; return $r }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# where the session stands: the count of windows and tabs, the level, the tab in front with its
# sheet, every tab's sheet with its wires and its unsaved mark, the boxes asked (`Already
# open` / other message boxes / `save file?`)
proc ends {} {
  set front [xschem get current_win_path] ; set o {}
  foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o "[file tail $n]:[xschem get wires]:[xschem get modified]" }
  xschem new_schematic switch $front
  return "places [llength [xschem windows]] level [xschem get currsch] front $front [file tail [xschem get schname]] sheets {$o} boxes $::boxes/$::mboxes/$::sboxes"
}
# every tab but the first is let go without a question at the end; where there is no display
# every tab but the first is closed, and on every arm the first is in front at the end, so
# that this xschem takes every undo folder it made with it
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  if {![info exists ::has_x] || !$::has_x} {
    foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { catch { xschem new_schematic switch $w ; xschem new_schematic destroy $w } } }
  }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load [file join $fx tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable]]
  if {!$::GUI} { lappend cmd --nogui }
  lappend cmd --pipe -q
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a child's log: its live lines, and the comments of a line that did not run (the fixture's
# folder cut from them); the answers' comments are left out
proc loglines {tag} {
  set o {}
  set lf [logfile $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list $::FX/ {} [file join $::scratch $tag]/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# not saved)} $l]} { lappend o $l }
  }
  return $o
}
# the session's lines typed last: a wire where the session stands, its report, its end
set SESS "ciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends\]\"\nleave"
# a log given again through the door in a fresh xschem: the door's answer, where it stands
set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave"
# what a child's Command window is told of a replay, kept in ::said (the folders cut from it)
set SAIDPRE "set ::said {}\ncatch {rename ::ciw_echo ::ciw_echo_child}\nproc ::ciw_echo {args} { if {\[string match {# replay*} \[lindex \$args 0\]\]} { lappend ::said \[string map \[list \$::fx/ {} \$::d/ {} \[file dirname \$::d\]/ {}\] \[lindex \$args 0\]\] } ; catch {::ciw_echo_child {*}\$args} }\n"
proc session_end {r} { return [string map {{session } {}} [lindex [lindex $r 1] end]] }
proc replay_end {r} { return [string map {{door 1 } {}} [lindex [lindex $r 1] end]] }

if {[catch {
if {!$GUI} {
  puts "skip: R2298-E1 to R2298-E11 the menu bar and the Command window in a second xschem on the display (no display)"
} else {
  # the stand-ins of a child: the simulator's start, the stop, the analyzer's window, what the
  # Command window is told; the netlist folder is the child's own
  set PRE "set ::netlist_dir \[file join \$d sim\] ; file mkdir \$::netlist_dir ; set ::local_netlist_dir 0\nset ::starts 0 ; set ::kills 0 ; set ::opens 0 ; set ::said {}\n"
  append PRE "catch {rename ::execute ::execute_child}\nproc ::execute {args} { incr ::starts ; return 1 }\n"
  # the simulator's command is one that needs no terminal; it is never run (the start is stood in for)
  append PRE "set_sim_defaults\nset sdef \$sim(spice,default)\nset sim(spice,\$sdef,cmd) {true}\nset sim(spice,\$sdef,fg) 0\nset sim(spice,\$sdef,st) 0\n"
  append PRE "catch {rename ::kill_running_cmds ::kill_running_cmds_child}\nproc ::kill_running_cmds {args} { incr ::kills ; return 1 }\n"
  append PRE "catch {rename ::ciw_echo ::ciw_echo_child}\nproc ::ciw_echo {args} { if {\[string match {# replay*} \[lindex \$args 0\]\]} { lappend ::said \[string map \[list \$::fx/ {} \[file dirname \$::d\]/ {}\] \[lindex \$args 0\]\] } ; catch {::ciw_echo_child {*}\$args} }\n"
  append PRE "proc tally {} { return \"starts \$::starts kills \$::kills opens \$::opens netlists \[llength \[glob -nocomplain -directory \$::netlist_dir *.spice\]\]\" }\n"
  set SIM {# replay: the simulation was not started: a replay starts no simulation. Press Simulate in the menu bar to run it.}
  set NET {# replay: the netlist was not written: a replay writes no netlist. Press Netlist in the menu bar to write it.}
  set STOP {# replay: the simulation that is running was not stopped: a replay stops no simulation. Press Simulate in the menu bar to stop it.}
  set OPA {# replay: the OP Analyzer was not opened: a replay starts no simulator. Select the transistor and press Tools > OP Analyzer.}
  proc trimmed {lines} { set o {} ; foreach l $lines { set l [string trim $l] ; if {$l ne {}} { lappend o $l } } ; return $o }

  set r [child e1 1 "${PRE}rep \"netlist \[menu_pick .menubar {Netlist}\] simulate \[menu_pick .menubar {Simulate}\]\"\nciw_type {xschem simulate}\nupdate\nrep \"session \[tally\]\"\nleave"]
  check "R2298-E1 THE SESSION (a guard: what the editor's doors write): the menu bar's `Netlist`, the menu bar's `Simulate`, `xschem simulate` typed: the netlist is written, the simulator started twice, and the log holds the three live lines (status; the report; the log's lines, trimmed)" \
    [list [lindex $r 0] [lindex $r 1] [trimmed [loglines e1]]] \
    [list 0 [list {netlist 1 simulate 1} {session starts 2 kills 0 opens 0 netlists 1}] [list {xschem netlist -erc} simulate_from_button {xschem simulate}]]
  set END "# replay of {e1/logdir/[file tail [logfile e1]]}: 2 simulations of the editor were not started (press Simulate in the menu bar to run them); 1 netlist was not written. A replay starts no simulation, stops none and writes no netlist. The results in the run directory are those of earlier runs, not of this replay."
  set r [child e2 0 "${PRE}set r \[replay_action_log_run \$from\]\nupdate\nrep \"door \$r \[tally\]\"\nrep \$::said\nleave" [logfile e1]]
  check "R2298-E2 THAT LOG GIVEN AGAIN through the door in a fresh xschem: NO simulator is started and NO netlist is written (2 starts and a netlist before); each line says its sentence with the entry to press, and the door's end sentence counts them by kind (status; the report: the door's answer and the tally, then what the Command window was told)" \
    $r [list 0 [list {door 1 starts 0 kills 0 opens 0 netlists 0} [list $NET $SIM $SIM "# replayed action log {e1/logdir/[file tail [logfile e1]]}" $END]]]
  set r [child e3 0 "${PRE}ciw_type \"replay_action_log {\$from}\"\nupdate\nrep \"typed \[tally\]\"\nrep \$::said\nleave" [logfile e1]]
  check "R2298-E3 the same log given by `replay_action_log <file>` typed in the Command window: the same (status; the report)" \
    $r [list 0 [list {typed starts 0 kills 0 opens 0 netlists 0} [list $NET $SIM $SIM $END]]]

  # a simulation under way (the window's mark of a run that is on): the menu bar's `Simulate` stops it
  set ON "set tctx::\[xschem get current_win_path\]_simulate orange ; set tctx::\[xschem get current_win_path\]_simulate_id 7\n"
  wfile [file join $FX stop.log] "simulate_from_button"
  set r [child e4 0 "${PRE}${ON}set r \[replay_action_log_run \[file join \$fx stop.log\]\]\nupdate\nrep \"door \$r \[tally\]\"\nrep \$::said\nleave"]
  check "R2298-E4 a log whose line is the menu bar's `Simulate`, given again WHILE A SIMULATION IS UNDER WAY: the run is NOT stopped (the line stopped it), the sentence, the end sentence (status; the report)" \
    $r [list 0 [list {door 1 starts 0 kills 0 opens 0 netlists 0} [list $STOP "# replayed action log {stop.log}" "# replay of {stop.log}: 1 stop was not carried out. A replay starts no simulation, stops none and writes no netlist."]]]
  set r [child e5 0 "${PRE}${ON}simulate_from_button\nrep \"hand \[tally\]\"\nleave"]
  check "R2298-E5 a guard: the same command outside a replay stops the run, as before (status; the report)" \
    $r [list 0 [list {hand starts 0 kills 1 opens 0 netlists 0}]]

  # Tools > `OP Analyzer` on a selected transistor (the selection and the window stood in for)
  set OP "proc ::rdw::_selected_instance {} { return {one M1} }\nproc ::opaw::open_on {name} { incr ::opens ; return {} }\n"
  wfile [file join $FX opa.log] "opaw::key"
  set r [child e6 0 "${PRE}${OP}set r \[replay_action_log_run \[file join \$fx opa.log\]\]\nupdate\nrep \"door \$r \[tally\]\"\nrep \$::said\nleave"]
  check "R2298-E6 a log whose line is Tools > `OP Analyzer`, given again with a transistor selected: the analyzer is NOT opened (it was, and started its simulator), the sentence, the end sentence (status; the report)" \
    $r [list 0 [list {door 1 starts 0 kills 0 opens 0 netlists 0} [list $OPA "# replayed action log {opa.log}" "# replay of {opa.log}: 1 OP Analyzer window was not opened. A replay starts no simulation, stops none and writes no netlist."]]]
  set r [child e7 0 "${PRE}${OP}opaw::key\nrep \"hand \[tally\]\"\nleave"]
  check "R2298-E7 a guard: the same command outside a replay opens the analyzer, as before (status; the report)" \
    $r [list 0 [list {hand starts 0 kills 0 opens 1 netlists 0}]]
  # whoever the caller is while the door carries out its file: a proc the file defined, `namespace eval`
  set BOTH "1 simulation of the editor was not started (press Simulate in the menu bar to run it); 1 netlist was not written. A replay starts no simulation, stops none and writes no netlist. The results in the run directory are those of earlier runs, not of this replay."
  wfile [file join $FX proc.log] "proc my_flow {} { xschem netlist -erc ; simulate }\nmy_flow"
  wfile [file join $FX nseval.log] "namespace eval :: {xschem netlist -erc}\nnamespace eval :: simulate_from_button"
  foreach {n file what} [list \
      E8 proc.log {a proc that a line of the log defines and calls, which writes the netlist and starts the simulation (the row read a started simulation and a written netlist here as its pass: what the file sets going while the door runs it is held, whoever the caller is)} \
      E9 nseval.log {the netlist and the menu bar's `Simulate` inside `namespace eval`}] {
    set r [child [string tolower $n] 0 "${PRE}set r \[replay_action_log_run \[file join \$fx $file\]\]\nupdate\nrep \"door \$r \[tally\]\"\nrep \$::said\nleave"]
    check "R2298-$n a log given again: $what: NO netlist is written and NO simulation is started (both were), a sentence each, the end sentence (status; the report)" \
      $r [list 0 [list {door 1 starts 0 kills 0 opens 0 netlists 0} [list $NET $SIM "# replayed action log {$file}" "# replay of {$file}: $BOTH"]]]
  }
  # the product's own reads of the netlister (`-noalert`: the cell view's table, the OP annotation's
  # save block) are not the designer's netlist: through the door they are whole, as before
  wfile [file join $FX cellview.log] "cellview"
  set r [child e10 0 "${PRE}set r \[replay_action_log_run \[file join \$fx cellview.log\]\]\nupdate\nrep \"door \$r window \[winfo exists .cv\] netlists \[llength \[glob -nocomplain -directory \$::netlist_dir *.spice\]\]\"\nrep \$::said\ncatch {destroy .cv}\nleave"]
  check "R2298-E10 a guard: `cellview` as a line of a log given again is carried out whole: its window, and the netlist its traversal writes (a read of the product's own, `-noalert`): not held, as before (status; the report)" \
    $r [list 0 [list {door 1 window 1 netlists 1} [list "# replayed action log {cellview.log}"]]]
  wfile [file join $FX oracle.log] "set ::t_oracle \[op_annot::_oracle_run \[file join \$::netlist_dir oracle.spice\]\]"
  set r [child e11 0 "${PRE}catch {op_annot::_assert_saveable}\nset r \[replay_action_log_run \[file join \$fx oracle.log\]\]\nupdate\nrep \"door \$r deck \[file exists \[file join \$::netlist_dir oracle.spice\]\]\"\nrep \$::said\nleave"]
  check "R2298-E11 a guard: the OP annotation's save block's own netlist (`op_annot::_oracle_run`, the one place it is issued; `-noalert`) as a line of a log given again writes its deck: not held, as before (status; the report)" \
    $r [list 0 [list {door 1 deck 1} [list "# replayed action log {oracle.log}"]]]
}
# WITH NO COMMAND WINDOW (a second xschem with --nogui, on every arm) a held line's sentence and the end
# sentence go to stderr
wfile [file join $FX batch.log] "simulate_from_button\nxschem netlist -erc"
set bdir [file join $scratch batch] ; file mkdir $bdir ; file mkdir [file join $bdir tmp]
lappend ::children batch
wfile [file join $bdir child.tcl] "set ::XSCHEM_TMP_DIR {[file join $bdir tmp]}\nset ::XSCHEM_LIBRARY_DEFS {[file join $FX library.defs]} ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}\nset ::netlist_dir {[file join $bdir sim]} ; file mkdir \$::netlist_dir ; set ::local_netlist_dir 0\nxschem load {[file join $FX tb.sch]}\nset r \[replay_action_log_run {[file join $FX batch.log]}\]\nputs \"DOOR \$r netlists \[llength \[glob -nocomplain -directory \$::netlist_dir *.spice\]\]\"\nexit 0"
set bst 0
if {[catch {exec timeout 60 [info nameofexecutable] --nogui --pipe -q --nolog --script [file join $bdir child.tcl] > [file join $bdir out.txt] 2> [file join $bdir err.txt] < /dev/null}]} { set bst [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
set berr {} ; foreach l [split [rbin [file join $bdir err.txt]] \n] { if {[string match {# replay*} $l]} { lappend berr [string map [list $FX/ {}] $l] } }
set bout {} ; foreach l [split [rbin [file join $bdir out.txt]] \n] { if {[string match {DOOR *} $l]} { lappend bout $l } }
check "R2298-B1 WITH NO COMMAND WINDOW (a second xschem with --nogui gives a log of the menu bar's `Simulate` and `Netlist` to the door): nothing is started, no netlist is written, and stderr holds the two lines' sentences and the end sentence, said when the door comes back: the script ends with no `update` (the netlist was silently not written: nothing said why; the end sentence waited for an idle moment that such a script never reaches) (status; the door's line on stdout; the sentences on stderr)" \
  [list $bst $bout $berr] \
  [list 0 [list {DOOR 1 netlists 0}] [list {# replay: the simulation was not started: a replay starts no simulation. Press Simulate in the menu bar to run it.} {# replay: the netlist was not written: a replay writes no netlist. Press Netlist in the menu bar to write it.} "# replay of {batch.log}: 1 simulation of the editor was not started (press Simulate in the menu bar to run it); 1 netlist was not written. A replay starts no simulation, stops none and writes no netlist. The results in the run directory are those of earlier runs, not of this replay."]]
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: R2298-Z no second xschem was started (no display)"
} else {
  check "R2298-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
    [list $left [expr {[llength $::children] > 0}]] [list {} 1]
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
