# Issue 2297: A REPLAYED LINE THAT WOULD OPEN THE SHEET IN FRONT A SECOND TIME ASKS FIRST.
# `xschem load_new_window {<file>}` (also with `-window`) and `xschem load -gui {<file>}`
# make a new tab or window. Where the window in front already shows <file>, a hand is asked
# `Already open` first (issue 1954); a line of a log given to Tools > `Replay action log...`
# was not, and made a SECOND view of the sheet with no word: the lines after it were carried
# out in the new view, and the first view stood without them.
# Now such a line of a replayed file is asked as a hand is, the rule the tree already has
# where ANOTHER window shows the file: at OK the replay goes on as before, at Cancel it
# stops with the sentence of a line that made no tab. A script that calls the command itself
# is not asked, as before.
# Each case runs in a SECOND xschem on this suite's display, the box stood in for and counted.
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
set scratch [test_scratch replayed_second_view_2297]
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
  puts "skip: R2297-V1 to R2297-V8 the box `Already open` in a second xschem on the display (no display)"
} else {
  set k 0
  foreach {line} [list "xschem load_new_window {[file join $FX tb.sch]}" "xschem load_new_window -window {[file join $FX tb.sch]}" "xschem load -gui {[file join $FX tb.sch]}"] {
    incr k
    wfile [file join $FX view$k.log] "$line\nxschem wire 0 0 50 0"
    set short [string map [list $FX/ {}] $line]
    set r [child v${k}c 0 "set ::answer cancel\nset r \[replay_action_log_run \[file join \$fx view$k.log\]\]\nrep \"door \$r \[ends\]\"\nleave"]
    check "R2297-V[expr {2*$k-1}] a log whose line is `$short`, given to the door in an xschem whose window in front shows that file: THE BOX `Already open` IS ASKED (it was not, and a second view was made with no word); Cancel: no second view, the replay stops there and the wire of the next line is not drawn (status; the report)" \
      $r [list 0 [list "door 0 places 1 level 0 front .drw tb.sch sheets {tb.sch:0:0} boxes 1/0/0"]]
    set r [child v${k}o 0 "set ::answer ok\nset r \[replay_action_log_run \[file join \$fx view$k.log\]\]\nrep \"door \$r \[ends\]\"\nleave"]
    check "R2297-V[expr {2*$k}] the same log, the box answered OK: the second view is made and the replay goes on, as before (status; the report)" \
      $r [list 0 [list "door 1 places 2 level 0 front .x1.drw tb.sch sheets {tb.sch:0:0 tb.sch:1:1} boxes 1/0/0"]]
  }
  set r [child v7 0 "set ::answer cancel\nxschem load_new_window \$tb\nxschem wire 0 0 50 0\nrep \"script \[ends\]\"\nleave"]
  check "R2297-V7 a guard: a script that calls the command itself is not asked and makes its second view, as before (status; the report)" \
    $r [list 0 [list "script places 2 level 0 front .x1.drw tb.sch sheets {tb.sch:0:0 tb.sch:1:1} boxes 0/0/0"]]
  set r [child v8 0 "set ::answer cancel\nwfile \[file join \$d other.log\] \"xschem load_new_window {\$t2}\\nxschem wire 0 0 50 0\"\nset r \[replay_action_log_run \[file join \$d other.log\]\]\nrep \"door \$r \[ends\]\"\nleave"]
  check "R2297-V8 a guard: a replayed line that opens a file no window shows asks nothing and makes its tab, as before (status; the report)" \
    $r [list 0 [list "door 1 places 2 level 0 front .x1.drw t2.sch sheets {tb.sch:0:0 t2.sch:1:1} boxes 0/0/0"]]
}
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: R2297-Z no second xschem was started (no display)"
} else {
  check "R2297-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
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
