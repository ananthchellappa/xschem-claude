# test_tab_line_that_makes_none_stops_replay_2252.tcl -- issue 2252 (its first part): at a
# replay of the session log a line that should make a tab and makes none stops the replay,
# and the session's own press that made none is no live line.
#
# `xschem new_schematic create {} <file>`, `xschem load_new_window <file>`, on a display
# `xschem load -gui <file>`, and the door's own line `open_sub_schematic <name>` each make a
# tab. Where the file is already open (`Already open` answered Cancel; without a display it is
# not opened a second time) or the instance is not there, no tab came of the line, it answered
# as ever and the replay went on with fewer tabs than the session had. Now, while Tools >
# `Replay action log...` runs a file, such a line of the file raises one sentence and the
# replay stops there (replay_tab_stop(), src/scheduler.c; tab_door_run,
# src/xschem.tcl). A press of the SESSION that made no tab tells its wrapper so
# (tab_made_none, src/xschem.tcl): the line is its comment, and where `create` went to the tab
# that shows the file, that tab's own line is written.
#
# Every row is a SECOND XSCHEM (a fresh one), on this suite's display where there is one and
# without a display else; the box `Already open` is answered by a stand-in that counts.
#   K1  the door, `xschem new_schematic create {} <file>` whose file is open in a tab, Cancel
#   K2  the same for `xschem load_new_window <file>`
#   K3  on a display: the same for `xschem load -gui <file>`
#   K4  the door's line `open_sub_schematic <name>` whose instance is not on the sheet
#   K5  guards: each line where the file is not open makes its tab and the replay goes on
#   K6  guards: the same file given to `source` is not stopped; a proc that calls the command
#       from a line of the door's file is not stopped
#   K7  the cure the sentence names, followed right after the stop
#   T1  on a display, the session: `xschem new_schematic create {} <file>` typed, the file
#       open in a tab, Cancel: the log holds the line of the tab that came in front
#   T2  that log given again in a fresh xschem: no box, the session's end
#   T3  the session: `xschem load_new_window <file>` and `xschem load -gui <file>` typed,
#       Cancel: each is its comment
#   T4  that log given again in a fresh xschem: no box, the session's end
# THE REPAIR PASS (rulings14_C1.md: the log says what the session did, the replay asks what
# happened, of the windows and never of an answer):
#   K8  the doors' own lines `open_sub_schematic <name>` and `hi_descend_newwin <name> ...`
#       stop the replay at EVERY refusal that makes no tab: a device that is no block, a
#       block whose schematic is not there, one that cannot be read, a view that is gone
#   K9  the same at a full house
#   K10 guards: the two doors' lines that make their tab are carried out
#   K11 the stop's sentence is short enough for four lines of the Command window's pane
#   T5..T12 on a display, the session: a typed line that makes one tab and not another is
#       written one line per file (or taken apart at the door), each by its own fate, and
#       its replay ends as the session
#   T13 T14 a typed `open_sub_schematic <name>` that makes no tab is its comment
#   L1..L4 the Library Manager's Open given up at `Already open` writes the comment, taken it
#       writes its line; each log given again ends as its session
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
set scratch [test_scratch tab_line_none_2252]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: tb.sch (a resistor R1) and t2.sch (a resistor R2)
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch fx] ; file mkdir $FX   ;# the scratch folder is new and empty at every run: nothing is deleted here
wfile [file join $FX tb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
wfile [file join $FX t2.sch] "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
wfile [file join $FX t3.sch] "$head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
# the repair pass: a bench with a block x1 (cell blk), a resistor xr, a block xn whose schematic
# is not there (cell nosch), a block xu whose schematic cannot be read (cell ublk); and a
# library tlib with the cell foo, for the Library Manager
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
foreach c {blk nosch ublk} { wfile [file join $FX $c.sym] $SYM }
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX ublk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
file attributes [file join $FX ublk.sch] -permissions 0000
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}\nC {colib/nosch.sym} 500 400 0 0 {name=xn}\nC {colib/ublk.sym} 500 600 0 0 {name=xu}"
file mkdir [file join $FX tlib foo schematic]
wfile [file join $FX tlib foo schematic foo.sch] "$head\nC {devices/res} 200 0 0 0 {name=R9 value=9k}"
set f [open [file join $FX library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $FX"
puts $f "DEFINE tlib [file join $FX tlib]"
close $f
set T2 [file join $FX t2.sch]

# A SECOND XSCHEM on tb.sch. <log>: 1 it writes a session log into <folder>/logdir. On this
# suite's display where there is one. Returns {status, report lines}.
proc child {tag log body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set foo [file join $fx tlib foo schematic foo.sch]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
# the last pass (ruling N3): this xschem's undo folders are made under its own folder, so that
# the suite's end can say by name that none is left
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
# the box `Already open`: counted, answered with ::answer
set ::boxes 0 ; set ::answer cancel
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# where the session stands: the tabs beside the first, the tab in front with its sheet and its
# wires, the boxes asked
proc ends {} { return "tabs [xschem get ntabs] front [xschem get current_win_path] [file tail [xschem get schname]] wires [xschem get wires] boxes $::boxes" }
# the same with the count of windows and tabs and the level
proc ends2 {} { return "places [llength [xschem windows]] level [xschem get currsch] [ends]" }
# the Library Manager's Open on the cell foo of the library tlib, its `New window` box ticked
proc lib_open {} {
  if {![winfo exists .libmgr]} { library_manager ; update idletasks }
  foreach {col txt} {lib tlib cell foo} { .libmgr.pw.$col.lb selection set $txt ; .libmgr.pw.$col.lb focus $txt ; libmgr::on_$col }
  set libmgr::new_window 1
  libmgr::open_view
  update
}
# give <lines> to the door; reports its answer, where the session stands and the door's own first line
proc door {lines} {
  wfile [file join $::d lines.log] [join [concat [list {# xschem action log}] $lines] \n]
  set ::said {}
  set had [llength [info procs ::ciw_echo]]
  if {$had} { rename ::ciw_echo ::ciw_echo_2252 }
  proc ::ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
  set c [catch {replay_action_log_run [file join $::d lines.log]} r]
  rename ::ciw_echo {}
  if {$had} { rename ::ciw_echo_2252 ::ciw_echo }
  rep "door $c $r [ends]"
  # (a stop's sentence names the log by its whole path where the line has room for it and by its
  # last two names where not: here always by the two, or the answer hangs on how long the
  # path of this folder is, down to the digits of the process number in it)
  set in [format {STOPPED in %c} 123]
  rep [string map [list $in$::d/ $in[file tail $::d]/ $::d/ {} $::fx/ {}] [lsearch -inline -glob $::said {# repl*}]]
  set ::stoplen [string length [lsearch -inline -glob $::said {# repl*}]]
}
# every tab but the first is let go without a question at the end
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  # the last pass (ruling N3): where there is no display every tab but the first is closed, and
  # on every arm the first is in front at the end, so that this xschem takes every undo folder
  # it made with it (the child that drew on the bench and ended with another tab in front left
  # the bench's folder where there is no display; on a display the exit takes them all)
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
set ::children {}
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
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:)} $l]} { lappend o $l }
  }
  return $o
}
# the second tab the xschem that is given the log already has: t2.sch in .x1.drw, the bench in front
set OPEN "xschem new_schematic create {} \$t2\nxschem new_schematic switch .drw\nset ::boxes 0\n"
set BOX [expr {$GUI ? 1 : 0}]   ;# without a display the box is not asked: the sheet is not opened a second time
set TAIL "No later line was carried out: this xschem is not as the session was."
set WHY "the sheet is already open"
set NONE "made no tab or window"

if {[catch {

# ── the door: a line that makes no tab ──
set r [child k1 0 "${OPEN}door \[list \"xschem new_schematic create {} \$t2\" {xschem wire 100 100 200 100}\]\nleave"]
check "K2252-1 THE DOOR, `xschem new_schematic create {} <file>` whose file is open in a tab (`Already open` answered Cancel on a display; without one the sheet is not opened a second time), then a wire's line: the door answers 0 and the wire is drawn NOWHERE; no tab was made; the tab that shows the file is in front, where `create` went before the stop (it answered 1 and drew the wire there) (status; the door's answer and where the session stands; the door's first line)" \
  $r [list 0 [list "door 0 0 tabs 1 front .x1.drw t2.sch wires 0 boxes $BOX" "# replay STOPPED in {k1/lines.log}: xschem new_schematic create {fx/t2.sch}: $NONE ($WHY). $TAIL"]]
set r [child k2 0 "${OPEN}door \[list \"xschem load_new_window \$t2\" {xschem wire 100 100 200 100}\]\nleave"]
check "K2252-2 the same for `xschem load_new_window <file>`: the door answers 0, the bench stays in front and has no wire (it answered 1 and drew the wire on the bench) (status; the report)" \
  $r [list 0 [list "door 0 0 tabs 1 front .drw tb.sch wires 0 boxes 1" "# replay STOPPED in {k2/lines.log}: xschem load_new_window {fx/t2.sch}: $NONE ($WHY). $TAIL"]]
if {$GUI} {
  set r [child k3 0 "${OPEN}door \[list \"xschem load -gui \$t2\" {xschem wire 100 100 200 100}\]\nleave"]
  check "K2252-3 ON A DISPLAY the same for `xschem load -gui <file>` in a window that holds a sheet (it opens in a new tab there): the door answers 0, the bench stays in front and has no wire (status; the report)" \
    $r [list 0 [list "door 0 0 tabs 1 front .drw tb.sch wires 0 boxes 1" "# replay STOPPED in {k3/lines.log}: xschem load -gui {fx/t2.sch}: $NONE ($WHY). $TAIL"]]
} else {
  puts "skip: K2252-3 `xschem load -gui <file>` makes a tab only on a display (no display: it loads into the window)"
}
set r [child k4 0 "door \[list {open_sub_schematic xnone} {xschem wire 100 100 200 100}\]\nleave"]
check "K2252-4 the door's own line `open_sub_schematic <name>` where no instance of that name is on the sheet: the door answers 0, the bench has no wire (it answered 1 and drew the wire on the bench) (status; the report)" \
  $r [list 0 [list "door 0 0 tabs 0 front .drw tb.sch wires 0 boxes 0" "# replay STOPPED in {k4/lines.log}: open_sub_schematic xnone: $NONE (no instance of that name is on this sheet). $TAIL"]]

# ── guards: a line that makes its tab ──
set got {}
foreach line [list "xschem new_schematic create {} \$t2" "xschem load_new_window \$t2"] {
  set r [child k5_[llength $got] 0 "door \[list \"$line\" {xschem wire 100 100 200 100}\]\nleave"]
  lappend got $r
}
check "K2252-5 guards: `xschem new_schematic create {} <file>` and `xschem load_new_window <file>` where the file is NOT open make their tab, and the replay goes on: the door answers 1, the wire is drawn in the new tab (each: status; the report)" \
  $got [lrepeat 2 [list 0 [list "door 0 1 tabs 1 front .x1.drw t2.sch wires 1 boxes 0" "# replayed action log {lines.log}"]]]
if {$GUI} {
  set r [child k5_gui 0 "door \[list \"xschem load -gui \$t2\" {xschem wire 100 100 200 100}\]\nleave"]
  check "K2252-5b a guard, on a display: `xschem load -gui <file>` where the file is not open makes its tab, the door answers 1, the wire is drawn there" \
    $r [list 0 [list "door 0 1 tabs 1 front .x1.drw t2.sch wires 1 boxes 0" "# replayed action log {lines.log}"]]
}
set r [child k6 0 "${OPEN}wfile \[file join \$d src.log\] \"xschem load_new_window \$t2\\nxschem wire 100 100 200 100\"\nset c \[catch {uplevel #0 \[list source \[file join \$d src.log\]\]} m\]\nrep \"source \$c \[ends\]\"\nproc t2252_p {} { return \[xschem load_new_window \$::t2\] }\ndoor \[list {t2252_p} {xschem wire 300 300 400 300}\]\nleave"]
check "K2252-6 guards: the same line in a file given to `source` is not stopped (it runs to its end and the wire is drawn on the bench, as before); and a proc that calls the command from a line of the door's file is not stopped (the door answers 1, the second wire is drawn) (status; the report)" \
  $r [list 0 [list "source 0 tabs 1 front .drw tb.sch wires 1 boxes 1" "door 0 1 tabs 1 front .drw tb.sch wires 2 boxes 2" "# replayed action log {lines.log}"]]

# ── the cure the sentence names, followed right after the stop ──
set r [child k7 0 "${OPEN}door \[list \"xschem load_new_window \$t2\" {xschem wire 100 100 200 100}\]\nxschem new_schematic switch .x1.drw\nxschem new_schematic destroy .x1.drw\nrep \"the tab of the file closed: tabs \[xschem get ntabs\]\"\ndoor \[list \"xschem load_new_window \$t2\" {xschem wire 100 100 200 100}\]\nleave"]
check "K2252-7 THE SHEETS PUT AS THE SESSION HAD THEM right after a stop at the log's FIRST tab line (the sentence names no cure: a stop further down the log has carried out lines that this does not take back): the tab that shows the file is brought in front and closed, and the same log is given again: the door answers 1, the line makes its tab and the wire is drawn there (status; the report: the stop, the close, the second replay)" \
  [list [lindex $r 0] [lrange [lindex $r 1] 0 0] [lrange [lindex $r 1] 2 end]] \
  [list 0 [list "door 0 0 tabs 1 front .drw tb.sch wires 0 boxes 1"] [list {the tab of the file closed: tabs 0} "door 0 1 tabs 1 front .x1.drw t2.sch wires 1 boxes 1" "# replayed action log {lines.log}"]]

# ── the repair pass: the doors' own lines at every refusal that makes no tab (ruling W3) ──
set DOORS "xschem load \[file join \$fx tbb.sch\]\n"
# (each door starts with nothing selected, as a replay's first line does: a refused door leaves
# its block selected, and the replay has stopped there)
set r [child k8 0 "${DOORS}foreach l \[list {open_sub_schematic xr} {open_sub_schematic xn} {open_sub_schematic xu} \[list hi_descend_newwin xn \[list schematic schematic \[file join \$fx gone.sch\]\] tab 1 edit\] \[list hi_descend_newwin xn \[list schematic schematic \[file join \$fx gone.sch\]\] window 1 edit\]\] { if {!(\[info exists ::has_x\] && \$::has_x) && \[lindex \$l 3\] eq {window}} continue ; xschem unselect_all ; door \[list \$l {xschem wire 100 100 200 100}\] }\nleave"]
set got {} ; set stops {}
foreach {a b} [lindex $r 1] { set why {} ; lappend got $a ; lappend stops [regexp "^# replay STOPPED in \\{k8/lines.log\\}: (open_sub_schematic x.|hi_descend_newwin xn): $NONE \\((\[^()\]+)\\)\\. $TAIL\$" $b -> ln why] ; lappend stops $why }
check "K2252-8 THE DOORS' OWN LINES, EVERY REFUSAL THAT MAKES NO TAB: `open_sub_schematic <name>` where the name is a device that is no block, a block whose schematic is not there, a block whose schematic cannot be read; `hi_descend_newwin <name> <view> tab ...` and `... window ...` where the view's file is gone and the cell has no schematic of its own; each followed by a wire's line: each time the door answers 0, no tab or window is made and the bench has NO wire (each answered 1 and the wire was drawn on the bench) (status; the reports: five on a display, four without one, where the form's `New window` is not driven)" \
  [list [lindex $r 0] $got] [list 0 [lrepeat [expr {$GUI ? 5 : 4}] "door 0 0 tabs 0 front .drw tbb.sch wires 0 boxes 0"]]
check "K2252-8b each of these stops is the one sentence: the line by its first two words, that no tab or window was made, a reason in words, that no later line was carried out and that this xschem is not as the session was; no reason is a token of the program (each: the sentence's shape, 1; its reason)" \
  $stops [lrange [list 1 {it is no block here} 1 {the block's schematic is not there} 1 {the block's file could not be read} 1 {the block's schematic is not there} 1 {the block's schematic is not there}] 0 [expr {$GUI ? 9 : 7}]]
set r [child k9 0 "${DOORS}for {set i 0} {\$i < 25 && !\[hi_descend_house_full\]} {incr i} { xschem new_schematic create }\nxschem new_schematic switch .drw\nrep \"full \[hi_descend_house_full\]\"\ndoor \[list {open_sub_schematic x1} {xschem wire 100 100 200 100}\]\nrep \"places \[llength \[xschem windows\]\]\"\nset n0 \[llength \[xschem windows\]\]\ndoor \[list \[list hi_descend_newwin x1 \[list schematic schematic \[file join \$fx blk.sch\]\] tab 1 edit\] {xschem wire 100 100 200 100}\]\nrep \"places as before \[expr {\[llength \[xschem windows\]\] == \$n0}\]\"\nleave"]
check "K2252-9 AT A FULL HOUSE (every place for a tab taken) the two doors' lines stop the replay too: the door answers 0, no place is made, the bench has no wire, and the sentence says that every place is taken (it answered 1 and the wire was drawn on the bench) (status; the report)" \
  [list [lindex $r 0] [lindex [lindex $r 1] 0] [regexp {^door 0 0 tabs [0-9]+ front \.drw tbb\.sch wires 0 boxes 0$} [lindex [lindex $r 1] 1]] [lindex [lindex $r 1] 2] [regexp {^door 0 0 tabs [0-9]+ front \.drw tbb\.sch wires 0 boxes 0$} [lindex [lindex $r 1] 4]] [lindex [lindex $r 1] 5] [lindex [lindex $r 1] 6]] \
  [list 0 {full 1} 1 "# replay STOPPED in {k9/lines.log}: open_sub_schematic x1: $NONE (every place is taken). $TAIL" 1 "# replay STOPPED in {k9/lines.log}: hi_descend_newwin x1: $NONE (every place is taken). $TAIL" {places as before 1}]
set got {}
foreach {tag line} [list k10a {open_sub_schematic x1} k10b "\[list hi_descend_newwin x1 \[list schematic schematic \[file join \$fx blk.sch\]\] tab 1 edit\]"] {
  set r [child $tag 0 "${DOORS}door \[list [expr {$tag eq {k10a} ? "{$line}" : $line}] {xschem wire 100 100 200 100}\]\nrep \[ends2\]\nleave"]
  lappend got [list [lindex $r 0] [lindex [lindex $r 1] 0] [lindex [lindex $r 1] 2]]
}
check "K2252-10 guards: the two doors' lines where the block is a block make their tab and the replay goes on: the door answers 1, the wire is drawn in the new tab, one level down in the block (each: status; the door's report; places, level and where the session stands)" \
  $got [lrepeat 2 [list 0 "door 0 1 tabs 1 front .x1.drw blk.sch wires 1 boxes 0" "places 2 level 1 tabs 1 front .x1.drw blk.sch wires 1 boxes 0"]]
set r [child k11 0 "${OPEN}door \[list \"xschem load_new_window \$t2\" {xschem wire 100 100 200 100}\]\nrep \"len \$::stoplen room \[replay_stop_room\]\"\nrep \[replay_stop_line /tmp/Xschem.log.3 \[replay_stop_sentence {xschem load_new_window -window} /a/b/c/d/sky130_tests/tb_bandgap/schematic/tb_bandgap.sch {made no tab or window} {the sheet is already open}\]\]\nrep \[replay_stop_line /home/user/work/area/logs/session_20261213_180007_12345.log \[replay_stop_sentence {xschem new_schematic create} /a/b/c/d/sky130_tests/tb_bandgap/schematic/tb_bandgap.sch {made no tab or window} {the sheet is already open}\]\]\nrep \[replay_stop_line /tmp/x.log {Error: this is another stop}\]\nleave"]
set long [lindex [lindex $r 1] 4]
check "K2252-11 THE STOP'S LINE HOLDS FOUR LINES OF THE COMMAND WINDOW'S PANE (the reader's F9: 519 to 534 characters with real file names, nine lines, its first line scrolled out): the door's whole line is at most 240 characters with the fixture's long paths and with a workarea's (a file is named by its last two path parts where the whole path does not fit, the log too: the log first); a stop that is not this issue's keeps its line (the lengths 1; the line with a workarea's file and a short log; with a long log; another stop's line)" \
  [list [lindex $r 0] [expr {[scan [lindex [lindex $r 1] 2] {len %d} n] == 1 && $n <= 240}] [lindex [lindex $r 1] 3] [expr {[string length $long] <= 240}] [string match "# replay STOPPED in {logs/session_20261213_180007_12345.log}: xschem new_schematic create {schematic/tb_bandgap.sch}: *" $long] [lindex [lindex $r 1] 5]] \
  [list 0 1 "# replay STOPPED in {/tmp/Xschem.log.3}: xschem load_new_window -window {schematic/tb_bandgap.sch}: $NONE ($WHY). $TAIL" 1 1 "# replay STOPPED in {/tmp/x.log}: Error: this is another stop"]

# ── the session's own press that made no tab (a display, a session log) ──
if {!$GUI} {
  puts "skip: K2252-T1 T2 T3 T4 the session's own lines typed in the Command window of a second xschem on the display (no display)"
} else {
  set r [child t1 1 "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem new_schematic switch .drw}\nset ::boxes 0\nciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends\]\"\nleave"]
  check "K2252-T1 THE SESSION, on a display: a tab made by a typed `xschem new_schematic create {} <file>`, the bench brought in front, the same line typed AGAIN and `Already open` answered Cancel (the tab that shows the file comes in front), then a wire: the log holds the first line live, and for the second press the LINE OF THE TAB THAT CAME IN FRONT, with its sheet (it held the typed line live a second time, which asked the box again at a replay) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines t1]] \
    [list 0 {{session tabs 1 front .x1.drw t2.sch wires 1 boxes 1}} [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw} "xschem new_schematic switch .x1.drw t2.sch" {xschem wire 100 100 200 100}]]
  set r [child t2 0 "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave" [logfile t1]]
  check "K2252-T2 THAT LOG GIVEN AGAIN in a fresh xschem through the door: NO BOX is asked and nothing stops: the door answers 1 and the session's end is there: one tab beside the first, the tab of the file in front with the wire (it asked `Already open` once) (status; the report)" \
    $r [list 0 {{door 1 tabs 1 front .x1.drw t2.sch wires 1 boxes 0}}]
  set r [child t3 1 "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem new_schematic switch .drw}\nset ::boxes 0\nciw_type \"xschem load_new_window \$t2\"\nciw_type \"xschem load -gui \$t2\"\nciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends\]\"\nleave"]
  check "K2252-T3 THE SESSION: `xschem load_new_window <file>` and `xschem load -gui <file>` typed while the file is open in a tab, each answered Cancel (the bench stays in front), then a wire on the bench: each line is its COMMENT in the log (each was a live line, which asked the box again at a replay) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines t3]] \
    [list 0 {{session tabs 1 front .drw tb.sch wires 1 boxes 2}} [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw} "# declined: xschem load_new_window t2.sch" "# declined: xschem load -gui t2.sch" {xschem wire 100 100 200 100}]]
  set r [child t4 0 "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave" [logfile t3]]
  check "K2252-T4 THAT LOG GIVEN AGAIN in a fresh xschem through the door: no box, nothing stops, the session's end: one tab beside the first, the bench in front with the wire (it asked `Already open` twice) (status; the report)" \
    $r [list 0 {{door 1 tabs 1 front .drw tb.sch wires 1 boxes 0}}]

  # ── the repair pass: a typed line that makes one tab and not another (ruling W1) ──
  set PRE "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem new_schematic switch .drw}\nset ::boxes 0\n"
  set SESS "ciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends2\]\"\nleave"
  set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends2\]\"\nleave"
  set HEAD [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw}]
  foreach {n tag typed lines end} [list \
    T5  t5  "xschem load_new_window \$t2 \$t3" [list "# declined: xschem load_new_window t2.sch" "xschem load_new_window t3.sch"] "places 3 level 0 tabs 2 front .x2.drw t3.sch wires 1" \
    T7  t7  "xschem load_new_window \$t2 ; xschem load_new_window \$t3" [list "# declined: xschem load_new_window t2.sch" "xschem load_new_window t3.sch"] "places 3 level 0 tabs 2 front .x2.drw t3.sch wires 1" \
    T9  t9  "xschem load -gui \$t2 \$t3" [list "# declined: xschem load -gui t2.sch" "xschem load -gui t3.sch"] "places 3 level 0 tabs 2 front .x2.drw t3.sch wires 1" \
    T11 t11 "xschem load_new_window \$t3 \$t2" [list "xschem load_new_window t3.sch" "# declined: xschem load_new_window t2.sch"] "places 3 level 0 tabs 2 front .x2.drw t3.sch wires 1" \
    T15 t15 "xschem load_new_window \$t2 \$t3 ; xschem wire 0 0 50 0" [list "# declined: xschem load_new_window t2.sch" "xschem load_new_window t3.sch" {xschem wire 0 0 50 0}] "places 3 level 0 tabs 2 front .x2.drw t3.sch wires 2" \
    T17 t17 "xschem wire 0 0 50 0 ; xschem load_new_window \$t3 \$t2" [list {xschem wire 0 0 50 0} "xschem load_new_window t3.sch" "# declined: xschem load_new_window t2.sch"] "places 3 level 0 tabs 2 front .x2.drw t3.sch wires 1"] {
    set r [child $tag 1 "${PRE}ciw_type \"$typed\"\n$SESS"]
    check "K2252-$n THE SESSION, a typed line that makes ONE tab and not another: `[string map {\$ {}} $typed]` with t2 open in a tab and its `Already open` answered Cancel, t3's tab made, then a wire in it: the log holds ONE LINE FOR EACH FILE BY ITS OWN FATE, the file given up as its comment and the file that made its tab as its live line (the whole line was one comment, and its replay drew the wire on the bench) (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag]] \
      [list 0 [list "session $end boxes 1"] [concat $HEAD $lines [list {xschem wire 100 100 200 100}]]]
    set r [child ${tag}r 0 $AGAIN [logfile $tag]]
    check "K2252-${n}r THAT LOG GIVEN AGAIN in a fresh xschem through the door: no box, nothing stops, and it ends as the session ended: three places, t3's tab in front with the wire (status; the report)" \
      $r [list 0 [list "door 1 $end boxes 0"]]
  }
  set r [child t13 1 "ciw_type {open_sub_schematic xnone}\nciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends2\]\"\nleave"]
  check "K2252-T13 THE SESSION, the door's line typed for a name that is not on the sheet: no tab is made, and the log holds the line as its COMMENT (it held the live line, which now would stop the replay of this session's own log) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines t13]] \
    [list 0 [list "session places 1 level 0 tabs 0 front .drw tb.sch wires 1 boxes 0"] [list {# declined: open_sub_schematic xnone} {xschem wire 100 100 200 100}]]
  set r [child t14 0 $AGAIN [logfile t13]]
  check "K2252-T14 THAT LOG GIVEN AGAIN in a fresh xschem through the door: not stopped, the wire on the bench as in the session (status; the report)" \
    $r [list 0 [list "door 1 places 1 level 0 tabs 0 front .drw tb.sch wires 1 boxes 0"]]

  # ── the repair pass: the Library Manager's Open (ruling W4) ──
  set r [child l1 1 "ciw_type \"xschem new_schematic create {} \$foo\"\nciw_type {xschem new_schematic switch .drw}\nset ::boxes 0\nlib_open\n$SESS"]
  check "K2252-L1 THE SESSION, THE LIBRARY MANAGER'S `Open` (its `New window` box ticked) on a cell whose sheet is open in a tab, `Already open` answered Cancel, then a wire on the bench: the log holds the door as its COMMENT (it held the live line `xschem load_new_window -window {<file>}`, at which the replay of this session's own log now stopped) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [lsearch -all -inline -not -glob [loglines l1] {xschem library_manager*}]] \
    [list 0 [list "session places 2 level 0 tabs 1 front .drw tb.sch wires 1 boxes 1"] [list "xschem new_schematic create {} tlib/foo/schematic/foo.sch" {xschem new_schematic switch .drw} "# declined: xschem load_new_window -window {tlib/foo/schematic/foo.sch}" {xschem wire 100 100 200 100}]]
  set r [child l2 0 $AGAIN [logfile l1]]
  check "K2252-L2 THAT LOG GIVEN AGAIN in a fresh xschem through the door: no box, not stopped, the wire on the bench as in the session (status; the report)" \
    $r [list 0 [list "door 1 places 2 level 0 tabs 1 front .drw tb.sch wires 1 boxes 0"]]
  set r [child l3 1 "lib_open\nrep \"opened \[ends2\]\"\n$SESS"]
  set made [lindex [lindex $r 1] 0]
  check "K2252-L3 a guard, the Library Manager's `Open` TAKEN (the sheet not open): a window is made with the cell's sheet, a wire is drawn in it, and the log holds the door's live line (status; that a place was made with the sheet in front; the log's lines)" \
    [list [lindex $r 0] [regexp {^opened places 2 level 0 tabs [01] front \.x1\.drw foo\.sch wires 0 boxes 0$} $made] [lsearch -all -inline -not -glob [loglines l3] {xschem library_manager*}]] \
    [list 0 1 [list "xschem load_new_window -window {tlib/foo/schematic/foo.sch}" {xschem wire 100 100 200 100}]]
  set r2 [child l4 0 $AGAIN [logfile l3]]
  check "K2252-L4 THAT LOG GIVEN AGAIN in a fresh xschem through the door ends as the session ended (the session's last report; the second xschem's)" \
    [list [lindex $r2 0] [string map {{door 1 } {}} [lindex [lindex $r2 1] 0]]] [list 0 [string map {{session } {}} [lindex [lindex $r 1] 1]]]

  # ── the repair pass: File > `Open recent` (ruling W4) ──
  set RECENT "set tctx::recentfile \[list \$t2\]\nsetup_recent_menu {}\nupdate\nrep \"entry \[.menubar.file.recent entrycget 0 -label\]\"\n.menubar.file.recent invoke 0\nupdate\n"
  set r [child l5 1 "${PRE}${RECENT}$SESS"]
  check "K2252-L5 THE SESSION, File > `Open recent` on a file that is open in a tab, `Already open` answered Cancel, then a wire on the bench: the log holds the entry as its COMMENT (the entry's own command stood there live, and its replay stopped at it) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines l5]] \
    [list 0 [list {entry t2.sch} "session places 2 level 0 tabs 1 front .drw tb.sch wires 1 boxes 1"] [concat $HEAD [list "# declined: by_hand {xschem load -gui -readonly {t2.sch}}" {xschem wire 100 100 200 100}]]]
  set r [child l6 0 $AGAIN [logfile l5]]
  check "K2252-L6 THAT LOG GIVEN AGAIN in a fresh xschem through the door: no box, not stopped, the wire on the bench as in the session (status; the report)" \
    $r [list 0 [list "door 1 places 2 level 0 tabs 1 front .drw tb.sch wires 1 boxes 0"]]
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# ── the last pass (ruling N3): nothing of this suite's xschems is left behind ──
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
check "K2252-Z NOTHING OF THIS SUITE'S XSCHEMS IS LEFT: each second xschem makes its undo folders under its own folder and ends with the first tab in front (where there is no display: with every other tab closed first), so that it takes them all with it (one that drew on the bench and ended with another tab in front left the bench's undo folder in /tmp where there is no display) (the folders left, by child; the count of children is not 0)" \
  [list $left [expr {[llength $::children] > 0}]] [list {} 1]

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
