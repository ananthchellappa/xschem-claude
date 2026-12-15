# Issue 2295: A TYPED OPEN OF SEVERAL FILES IN AN UNTOUCHED WINDOW WRITES EVERY FILE'S LINE.
# `xschem load -gui <A> <B>` typed in the Command window of a window that holds an untouched
# `untitled.sch` puts A into that window and makes a tab for B. The engine wrote its own line
# for A (`xschem load {<A>}`) and nothing for B, and the Command window adds the typed line
# only where nothing was written: the session's log held A alone. Given again, that log made
# one tab fewer and the lines after it were carried out on A.
# Now every further file of such a line that made its tab or window is written as its own
# live line, the form the tree writes for a file of several that made its tab (`xschem load
# -gui {<B>}`: given again in a window that holds A, it makes its tab).
# The same suite holds File > `Open selected symbol in new window` (`xschem
# symbol_in_new_window`): a line of it that opens nothing (every place taken) stops a replay
# with the one sentence of a line that made no tab, and the session's own press that opened
# nothing leaves its comment.
# Each case runs in a SECOND xschem on this suite's display: a session whose log is read, and
# a fresh xschem that is given that log again and must end as the session ended.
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
set scratch [test_scratch typed_load_two_2295]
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
  puts "skip: R2295-F1 to R2295-Y3 the Command window and the tabs in a second xschem on the display (no display)"
} else {
  # an untouched window: the sheet cleared with no question, nothing drawn
  set UNT "xschem clear force\nrep \"start \[file tail \[xschem get schname\]\] modified \[xschem get modified\]\"\n"
  foreach {n line lines} [list \
      F1 "xschem load -gui {\$t2} {\$t3}" [list "xschem load {t2.sch}" "xschem load -gui {t3.sch}" {xschem wire 100 100 200 100}] \
      F3 "xschem load {\$t2} {\$t3}" [list "xschem load {t2.sch}" "xschem load -gui {t3.sch}" {xschem wire 100 100 200 100}]] {
    set tag [string tolower $n]
    set r [child $tag 1 "${UNT}ciw_type \"$line\"\nupdate\n$SESS"]
    check "R2295-$n THE SESSION: in an untouched window `[string map {\\ {}} $line]` typed in the Command window, then a wire: the first file is in the window, the second in a tab with the wire, and THE LOG HOLDS A LINE FOR EACH FILE (it held the first file's line alone; a plain load typed there is given `-gui` by the Command window) (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag]] \
      [list 0 [list {start untitled.sch modified 0} "session places 2 level 0 front .x1.drw t3.sch sheets {t2.sch:0:0 t3.sch:1:1} boxes 0/0/0"] $lines]
    set n2 [string map {F1 F2 F3 F4} $n] ; set tag2 [string tolower $n2]
    set r2 [child $tag2 0 "${UNT}set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave" [logfile $tag]]
    check "R2295-$n2 THAT LOG GIVEN AGAIN in a fresh xschem with an untouched window ends as the session ended: two places, the wire on the second file (status; the report)" \
      $r2 [list 0 [list {start untitled.sch modified 0} "door 1 places 2 level 0 front .x1.drw t3.sch sheets {t2.sch:0:0 t3.sch:1:1} boxes 0/0/0"]]
  }
  # three files: a line for each
  set r [child f5 1 "${UNT}ciw_type \"xschem load -gui {\$t2} {\$t3} {\$tb}\"\nupdate\n$SESS"]
  check "R2295-F5 three files: the first in the window, a tab and a line for each of the other two (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines f5]] \
    [list 0 [list {start untitled.sch modified 0} "session places 3 level 0 front .x2.drw tb.sch sheets {t2.sch:0:0 t3.sch:0:0 tb.sch:1:1} boxes 0/0/0"] \
      [list "xschem load {t2.sch}" "xschem load -gui {t3.sch}" "xschem load -gui {tb.sch}" {xschem wire 100 100 200 100}]]
  set r2 [child f6 0 "${UNT}set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave" [logfile f5]]
  check "R2295-F6 THAT LOG GIVEN AGAIN ends as the session ended (status; the report)" \
    $r2 [list 0 [list {start untitled.sch modified 0} "door 1 places 3 level 0 front .x2.drw tb.sch sheets {t2.sch:0:0 t3.sch:0:0 tb.sch:1:1} boxes 0/0/0"]]

  # ── File > `Open selected symbol in new window` that opens nothing ──
  # a full house: tabs made until none can be made (the count is the product's own)
  set FULL "xschem load \$tbb\nset made 0\nwhile {\$made < 40} { set b \[llength \[xschem windows\]\] ; catch {xschem new_schematic create} ; if {\[llength \[xschem windows\]\] == \$b} break ; incr made }\nxschem new_schematic switch .drw\nrep \"house \[expr {\$made > 0}\] front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\]\"\n"
  set r [child y1 1 "${FULL}set p0 \[llength \[xschem windows\]\]\nciw_type {xschem select instance x1}\nciw_type {xschem symbol_in_new_window}\nciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session made \[expr {\[llength \[xschem windows\]\] - \$p0}\] front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\] wires \[xschem get wires\]\"\nleave"]
  check "R2295-Y1 THE SESSION at a full house: the block selected, `xschem symbol_in_new_window` typed (nothing is opened, the sentence is said), then a wire: the log holds the door as its COMMENT (it held the live line, which made a tab the session never had when the log was given again with a place free) (status; the report; the log's lines from the door on)" \
    [list [lindex $r 0] [lindex $r 1] [lrange [loglines y1] end-1 end]] \
    [list 0 [list {house 1 front .drw tbb.sch} {session made 0 front .drw tbb.sch wires 1}] [list {# declined: xschem symbol_in_new_window} {xschem wire 100 100 200 100}]]
  wfile [file join $FX sym.log] "xschem select instance x1\nxschem symbol_in_new_window\nxschem wire 100 100 200 100"
  set r [child y2 0 "${FULL}set p0 \[llength \[xschem windows\]\]\nset r \[replay_action_log_run \[file join \$fx sym.log\]\]\nrep \"door \$r made \[expr {\[llength \[xschem windows\]\] - \$p0}\] front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\] wires \[xschem get wires\]\"\nleave"]
  check "R2295-Y2 A LOG WHOSE LINE OPENED THE SYMBOL, given again at a full house: the replay STOPS at that line (it went on, and drew the next line's wire on the bench) (status; the report)" \
    $r [list 0 [list {house 1 front .drw tbb.sch} {door 0 made 0 front .drw tbb.sch wires 0}]]
  set r [child y3 0 "xschem load \$tbb\nset r \[replay_action_log_run \[file join \$fx sym.log\]\]\nrep \"door \$r \[ends\]\"\nleave"]
  check "R2295-Y3 a guard: with a place free the same log opens the symbol in its tab and goes on, as before (status; the report)" \
    $r [list 0 [list "door 1 places 2 level 0 front .x1.drw blk.sym sheets {tbb.sch:0:0 blk.sym:1:1} boxes 0/0/0"]]
}
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: R2295-Z no second xschem was started (no display)"
} else {
  check "R2295-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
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
