# test_tab_bar_doors_write_their_lines_2292.tcl -- issue 2292: the doors of the tab bar write
# their lines into the session log, so that the log replays as the session went.
#
# The tab bar's `+` ran `xschem new_schematic create` with no line: a log of a session that
# made a tab with `+` and then clicked tabs stopped at its first tab line when given again.
# The tab menu's `Close tab` on a tab that is NOT in front wrote the close's line alone
# (`xschem new_schematic destroy <tab>`), which closes only the tab in front: given again it
# closed nothing. On the one tab, answered `OK`, the entry wrote no line at all: the session
# cleared the sheet and a replay kept it. Now `+` writes `xschem new_schematic create` where
# the tab was made and its comment where it was refused (tab_add_by_hand); `Close tab` writes
# the tab's own line before the close's and the line of the tab that is in front after it,
# and on the one tab the line File > `Close schematic` writes (tab_ctx_cmd, tab_close_line).
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on this suite's
# display; without a display the rows print a `skip:` line (the tab bar is the display's).
#   P1 P2  `+`, a wire in the new tab, the bench's tab, the new tab again, a wire: the log; given again
#   P3 P4  `+` at a full house: the comment; given again
#   C1 C2  two tabs, `Close tab` on the tab not in front, a wire: the log; given again
#   C3 C4  the same where that tab holds an edit and the box is answered OK
#   C5 C6  the same answered Cancel: the tab stays
#   C7 C8  the one tab, edited, `Close tab` answered OK: the entry's line; given again
#   C9     the one tab, edited, answered Cancel: the comment
#   G1     a guard: `Close tab` on the tab in front writes what it wrote
#   Y1 Y2  a tab one level down closed by Ctrl-w answered Yes: the tab's line before the save's; given again, the files
#   Y3 Y4  the same answered Yes for the block and Cancel for the bench: the tab's line and the save's alone
#   E1 E2  a close whose walk raises an error holds nothing back: the next close writes its tab's line
#   K1-K6  Ctrl-w on the one tab (top level; one level down; edited, answered No): the line of the clear; given again, a save after it
#   K7     the one tab, edited, answered Cancel: no line of the key
#   K8 K9  the one tab, edited, answered Yes: the tab's line, the save's, the clear's; given again
#   V1-V7  a Waveform Viewer's window beside the one tab, Ctrl-w (nothing unsaved; answered No; Cancel; one level down): the line of the clear; given again
#   V8     a guard: a viewer's window and a second tab: the key closes as it always did
#   V9 V10 the same state, the tab menu's `Close tab`: the entry's line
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
set scratch [test_scratch tab_bar_doors_2292]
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
  puts "skip: R2292-P1 to R2292-V10 the tab bar's `+` and the tab menu's `Close tab` in a second xschem on the display (no display)"
} else {
  # an untitled sheet's file is named by its tail
  proc untitled {lines} { set o {} ; foreach l $lines { regsub -all {\S*/(untitled[^ /]*\.sch)} $l {\1} l ; lappend o $l } ; return $o }
  set TWO "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem new_schematic switch .drw}\nset ::boxes 0\n"
  set HEAD [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw}]

  # ── the tab bar's `+` ──
  set r [child p1 1 ".tabs.add invoke\nupdate\nciw_type {xschem wire 0 0 50 0}\n.tabs.x0 invoke\nupdate\n.tabs.x1 invoke\nupdate\n$SESS"]
  check "R2292-P1 THE SESSION: the tab bar's `+`, a wire in the new tab, a click on the bench's tab, a click on the new tab, a wire there: the log holds the LINE OF THE `+` before the lines of the tab it made (it held no line for it, and the log given again stopped at the first click on that tab) (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [untitled [loglines p1]]] \
    [list 0 "places 2 level 0 front .x1.drw untitled.sch sheets {tb.sch:0:0 untitled.sch:2:1} boxes 0/0/0" [list {xschem new_schematic create} {xschem wire 0 0 50 0} {xschem new_schematic switch .drw tb.sch} {xschem new_schematic switch .x1.drw untitled.sch} {xschem wire 100 100 200 100}]]
  set r2 [child p2 0 $AGAIN [logfile p1]]
  check "R2292-P2 THAT LOG GIVEN AGAIN in a fresh xschem through the door is not stopped and ends as the session ended: the tab the `+` made in front with both wires (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  set r [child p3 1 "for {set i 0} {\$i < 25 && !\[hi_descend_house_full\]} {incr i} { xschem new_schematic create }\nxschem new_schematic switch .drw\nset n0 \[llength \[xschem windows\]\]\n.tabs.add invoke\nupdate\nrep \"full \[hi_descend_house_full\] places as before \[expr {\[llength \[xschem windows\]\] == \$n0}\]\"\nciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session front \[xschem get current_win_path\] wires \[xschem get wires\]\"\nleave"]
  check "R2292-P3 THE SESSION, `+` AT A FULL HOUSE (every place for a tab taken): no tab is made and the log holds the COMMENT of the `+`, then the wire on the bench (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines p3]] \
    [list 0 [list {full 1 places as before 1} {session front .drw wires 1}] [list {# declined: xschem new_schematic create} {xschem wire 100 100 200 100}]]
  set r2 [child p4 0 "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave" [logfile p3]]
  check "R2292-P4 THAT LOG GIVEN AGAIN in a fresh xschem: no tab is made and the wire is on the bench (status; the report)" \
    $r2 [list 0 [list "door 1 places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0"]]

  # ── the tab menu's `Close tab` on a tab that is not in front ──
  set r [child c1 1 "${TWO}tab_ctx_cmd .tabs.x1 close\nupdate\n$SESS"]
  check "R2292-C1 THE SESSION: two tabs, the bench in front, the tab menu's `Close tab` on the OTHER tab, a wire on the bench: the log holds that tab's own line before the close's line and the bench's line after it (it held the close's line alone, which closes only the tab in front) (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines c1]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0" [concat $HEAD [list {xschem new_schematic switch .x1.drw t2.sch} {xschem new_schematic destroy .x1.drw} {xschem new_schematic switch .drw tb.sch} {xschem wire 100 100 200 100}]]]
  set r2 [child c2 0 $AGAIN [logfile c1]]
  check "R2292-C2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the tab closed, the wire on the bench (it ended with the tab still open) (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  set EDITED "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 0 0 50 0}\nciw_type {xschem new_schematic switch .drw}\nset ::boxes 0\n"
  set HEAD2 [list "xschem new_schematic create {} t2.sch" {xschem wire 0 0 50 0} {xschem new_schematic switch .drw}]
  set r [child c3 1 "${EDITED}tab_ctx_cmd .tabs.x1 close\nupdate\n$SESS"]
  check "R2292-C3 THE SESSION, the same where the other tab holds an EDIT and the close's box is answered OK: the tab is closed with its edit dropped; the log holds that tab's line, the close's, the bench's (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines c3]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/1/0" [concat $HEAD2 [list {xschem new_schematic switch .x1.drw t2.sch} {xschem new_schematic destroy .x1.drw} {xschem new_schematic switch .drw tb.sch} {xschem wire 100 100 200 100}]]]
  set r2 [child c4 0 $AGAIN [logfile c3]]
  check "R2292-C4 THAT LOG GIVEN AGAIN in a fresh xschem, the close's box answered OK there too (a second tab's close asks again at a replay, as before): the tab closed, the wire on the bench (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  set r [child c5 1 "${EDITED}set ::manswer cancel\ntab_ctx_cmd .tabs.x1 close\nupdate\n$SESS"]
  check "R2292-C5 THE SESSION, the same answered CANCEL: the tab stays with its edit, the bench is in front again; the log holds no close's line and no line of the other tab (the tab's own line is written with the close's, by the close), the bench's line, the wire (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines c5]] \
    [list 0 "places 2 level 0 front .drw tb.sch sheets {tb.sch:1:1 t2.sch:1:1} boxes 0/1/0" [concat $HEAD2 [list {xschem new_schematic switch .drw tb.sch} {xschem wire 100 100 200 100}]]]
  set r2 [child c6 0 $AGAIN [logfile c5]]
  check "R2292-C6 THAT LOG GIVEN AGAIN in a fresh xschem asks no box and ends as the session ended, the box's count apart (status; the report)" \
    $r2 [list 0 [list "door 1 places 2 level 0 front .drw tb.sch sheets {tb.sch:1:1 t2.sch:1:1} boxes 0/0/0"]]

  # ── the tab menu's `Close tab` on the one tab ──
  set r [child c7 1 "ciw_type {xschem wire 0 0 50 0}\ntab_ctx_cmd .tabs.x0 close\nupdate\nrep \"after the close: \[ends\]\"\n$SESS"]
  check "R2292-C7 THE SESSION, THE ONE TAB, edited, the tab menu's `Close tab` answered OK: the sheet is cleared, and the log holds the line File > `Close schematic` writes for an answered discard, `xschem exit force` (it held no line at all, and the log given again kept the sheet and its edit) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [untitled [loglines c7]]] \
    [list 0 "after the close: places 1 level 0 front .drw untitled.sch sheets {untitled.sch:0:0} boxes 0/1/0" [list {xschem wire 0 0 50 0} {xschem exit force} {xschem wire 100 100 200 100}]]
  set r2 [child c8 0 $AGAIN [logfile c7]]
  check "R2292-C8 THAT LOG GIVEN AGAIN in a fresh xschem asks no box and ends as the session ended: the sheet cleared, the second wire on the empty sheet (status; the door's answer and its end against the session's, the box's count apart)" \
    [list [lindex $r2 0] [string map {{boxes 0/0/0} {boxes 0/1/0}} [lindex [lindex $r2 1] end]]] [list 0 "door 1 [session_end $r]"]
  set r [child c9 1 "ciw_type {xschem wire 0 0 50 0}\nset ::manswer cancel\ntab_ctx_cmd .tabs.x0 close\nupdate\n$SESS"]
  check "R2292-C9 THE SESSION, the one tab, edited, answered CANCEL: the sheet stays, and the log holds the comment of a close that was given up (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines c9]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:2:1} boxes 0/1/0" [list {xschem wire 0 0 50 0} {# declined: xschem exit} {xschem wire 100 100 200 100}]]
  set r [child g1 1 "ciw_type \"xschem new_schematic create {} \$t2\"\nset ::boxes 0\ntab_ctx_cmd .tabs.x1 close\nupdate\n$SESS"]
  check "R2292-G1 `Close tab` on the tab IN FRONT writes that tab's own line before the close's line too (the close writes it, whichever door closes: the close's line alone names no tab) (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines g1]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0" [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .x1.drw t2.sch} {xschem new_schematic destroy .x1.drw} {xschem wire 100 100 200 100}]]

  # ── a tab that came in front by a switch that writes no line (the product's own), then closed ──
  set NOLINE "ciw_type \"xschem new_schematic create {} \$t2\"\nxschem new_schematic switch .drw\nupdate\nset ::boxes 0\n"
  foreach {n how what} [list \
      A1 "as_hand {menu_pick .menubar.file {Close schematic}}\n" {File > `Close schematic`} \
      A3 "tab_ctx_cmd .tabs.x0 close\n" {the tab menu's `Close tab`}] {
    set tag [string tolower $n]
    set r [child $tag 1 "${NOLINE}${how}update\n$SESS"]
    check "R2292-$n THE SESSION: a second tab, the BENCH'S tab brought in front by a switch that writes no line, closed by $what, a wire: the log holds the bench's tab line before the close's line (it held the close's line alone, and the log given again closed the tab in FRONT, the other sheet's, and drew on the bench) (status; where the session ends; the log's lines)" \
      [list [lindex $r 0] [session_end $r] [loglines $tag]] \
      [list 0 "places 1 level 0 front .drw t2.sch sheets {t2.sch:1:1} boxes 0/0/0" [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw tb.sch} {xschem exit} {xschem wire 100 100 200 100}]]
    set n2 [string map {A1 A2 A3 A4} $n]
    set r2 [child [string tolower $n2] 0 $AGAIN [logfile $tag]]
    check "R2292-$n2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the bench's tab closed, the wire on the other sheet (status; the door's answer and its end against the session's)" \
      [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  }
  set r [child a5 1 "ciw_type \"xschem new_schematic create {} \$t2\"\n.tabs.x0 invoke\nupdate\nxschem new_schematic switch .x1.drw\nupdate\nset ::boxes 0\ntab_ctx_cmd .tabs.x1 close\nupdate\n$SESS"]
  check "R2292-A5 THE SESSION, the mirror: the bench clicked, the SECOND tab brought in front by a switch that writes no line and closed by the tab menu's `Close tab`, a wire: the log holds that tab's line before the close's line (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines a5]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0" [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw tb.sch} {xschem new_schematic switch .x1.drw t2.sch} {xschem new_schematic destroy .x1.drw} {xschem wire 100 100 200 100}]]
  set r2 [child a6 0 $AGAIN [logfile a5]]
  check "R2292-A6 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: one tab, the wire on the bench (it ended with two tabs: the close's line closed nothing and said so on stderr alone) (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  # a close's line that closes nothing (a log with no tab line before it: the bench is in front)
  wfile [file join $FX noclose.log] "xschem new_schematic create {} [file join $FX t2.sch]\nxschem new_schematic switch .drw\nxschem new_schematic destroy .x1.drw\nxschem wire 100 100 200 100"
  set r [child a7 0 "${SAIDPRE}set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nrep \[string match {# replay STOPPED in {*noclose.log}: xschem new_schematic destroy .x1.drw: closed no tab or window (the tab of that name is not in front). No later line was carried out: this xschem is not as the session was.} \[lindex \$::said 0\]\]\nleave" [file join $FX noclose.log]]
  check "R2292-A7 A CLOSE'S LINE THAT CLOSES NOTHING STOPS THE REPLAY: a log whose `xschem new_schematic destroy .x1.drw` meets the bench in front: the door answers 0, the tab stays, the wire after it is not drawn, and the Command window is told the one sentence (the line was answered on stderr alone and the replay went on) (status; the report: the door and where it stands; the sentence is the stop's)" \
    $r [list 0 [list "door 0 places 2 level 0 front .drw tb.sch sheets {tb.sch:0:0 t2.sch:0:0} boxes 0/0/0" 1]]

  # ── a tab that stands one level down, brought in front by a switch that writes no line, closed by Ctrl-w ──
  set r [child w1 1 "ciw_type \"xschem new_schematic create {} \$tbb\"\nciw_type {xschem unselect_all} ; ciw_type {xschem select instance x1} ; ciw_type {xschem descend} ; ciw_type {xschem unselect_all}\nciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 300 300 400 300}\nxschem new_schematic switch .x1.drw\nupdate\nset ::boxes 0\nas_hand {close_schematic_window}\nupdate\n$SESS"]
  check "R2292-W1 THE SESSION: a tab one level down in a block, another tab with a wire in front, the block's tab brought in front by a switch that writes no line and closed by Ctrl-w (the close walks it up first), a wire: the log holds THE TAB'S OWN LINE, the place alone, BEFORE THE LINE OF THE WAY UP, and no second one before the close's line (the way up stood first: given again it was carried out in the tab in front) (status; the places left; the log's last four lines)" \
    [list [lindex $r 0] [lrange [session_end $r] 0 1] [lrange [loglines w1] end-3 end]] \
    [list 0 {places 2} [list {xschem new_schematic switch .x1.drw} {xschem go_back 0} {xschem new_schematic destroy .x1.drw} {xschem wire 100 100 200 100}]]
  set r2 [child w2 0 $AGAIN [logfile w1]]
  check "R2292-W2 THAT LOG GIVEN AGAIN in a fresh xschem is not stopped and ends as the session ended: the same tabs, levels, sheets and wires (the replay stopped at the tab's line with three tabs for two, and the wire after it was not drawn) (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  # ── rows that save: the fixture's files are read after each second xschem and put back as they were ──
  set ::KEPT {blk.sch t2.sch tb.sch tbb.sch}
  proc fxget {} { set o {} ; foreach n $::KEPT { lappend o [rbin [file join $::FX $n]] } ; return $o }
  proc fxput {vals} { foreach n $::KEPT v $vals { set f [open [file join $::FX $n] w] ; fconfigure $f -translation binary ; puts -nonewline $f $v ; close $f } }
  proc fxdiff {a b} { set o {} ; foreach n $::KEPT x $a y $b { if {$x ne $y} { lappend o $n } } ; return $o }
  set fx0 [fxget]
  set DOWN "ciw_type {xschem unselect_all} ; ciw_type {xschem select instance x1} ; ciw_type {xschem descend} ; ciw_type {xschem unselect_all}"

  # ── a close that saves at its question: the tab's line stands before the save's ──
  set r [child y1 1 "ciw_type \"xschem new_schematic create {} \$tbb\"\n$DOWN\nciw_type {xschem wire 300 300 400 300}\nciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 500 500 600 600}\nxschem new_schematic switch .x1.drw\nupdate\nset ::boxes 0\nas_hand {close_schematic_window}\nupdate\n$SESS"]
  set fx1 [fxget] ; fxput $fx0
  check "R2292-Y1 THE SESSION: a tab one level down in a block with an edit there, another tab with an unsaved wire in front, the block's tab brought in front by a switch that writes no line, Ctrl-w answered Yes (the block is saved, the tab walks up and closes), a wire: the log holds THE TAB'S OWN LINE BEFORE THE SAVE'S LINE and no second one after it (the save's line stood first: given again it saved the sheet of the tab in front) (status; the places left; the log's last five lines; the fixture's files the session wrote)" \
    [list [lindex $r 0] [lrange [session_end $r] 0 1] [lrange [loglines y1] end-4 end] [fxdiff $fx0 $fx1]] \
    [list 0 {places 2} [list {xschem new_schematic switch .x1.drw} {xschem save} {xschem go_back 0} {xschem new_schematic destroy .x1.drw} {xschem wire 100 100 200 100}] blk.sch]
  set r2 [child y2 0 $AGAIN [logfile y1]]
  set fx2 [fxget] ; fxput $fx0
  check "R2292-Y2 THAT LOG GIVEN AGAIN in a fresh xschem, on the fixture as it was before the session, ends as the session ended AND WRITES THE FILES THE SESSION WROTE, byte for byte: the block, and not the other tab's sheet (status; the door's answer and its end against the session's, the box's count apart; the files that differ from the session's)" \
    [list [lindex $r2 0] [string map {{boxes 0/0/0} {boxes 0/0/1}} [lindex [lindex $r2 1] end]] [fxdiff $fx1 $fx2]] [list 0 "door 1 [session_end $r]" {}]
  # (a block is entered from a bench with an unsaved edit only where the edit is kept aside: the autosave is on in these two)
  set r [child y3 1 "set ::autosave_backup 1\nciw_type \"xschem new_schematic create {} \$tbb\"\nciw_type {xschem wire 700 700 800 700}\n$DOWN\nciw_type {xschem wire 300 300 400 300}\nciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 500 500 600 600}\nxschem new_schematic switch .x1.drw\nupdate\nset ::boxes 0\nproc ::ask_save {args} { incr ::sboxes ; return \[expr {\[string match {*\"blk.sch\"*} \[lindex \$args 0\]\] ? {yes} : {}}\] }\nas_hand {close_schematic_window}\nupdate\n$SESS"]
  set fx1 [fxget] ; fxput $fx0
  check "R2292-Y3 THE SESSION, the same where the bench above the block holds an edit too, answered Yes for the block and CANCEL for the bench: the block is saved and nothing is closed; the log holds the tab's line and the save's, and no line of a way up or of a close (the tab's line alone is harmless: given again it brings that tab in front, where the session had it) (status; where the session ends; the log's last four lines; the files the session wrote)" \
    [list [lindex $r 0] [lrange [session_end $r] 0 6] [lrange [loglines y3] end-3 end] [fxdiff $fx0 $fx1]] \
    [list 0 {places 3 level 1 front .x1.drw blk.sch} [list {xschem wire 500 500 600 600} {xschem new_schematic switch .x1.drw} {xschem save} {xschem wire 100 100 200 100}] blk.sch]
  set r2 [child y4 0 "set ::autosave_backup 1\n$AGAIN" [logfile y3]]
  set fx2 [fxget] ; fxput $fx0
  check "R2292-Y4 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended and writes the files the session wrote (status; the door's answer and its end against the session's, the box's count apart; the files that differ from the session's)" \
    [list [lindex $r2 0] [string map {{boxes 0/0/0} {boxes 0/0/2}} [lindex [lindex $r2 1] end]] [fxdiff $fx1 $fx2]] [list 0 "door 1 [session_end $r]" {}]

  # ── a close whose walk raises an error: the next close of that tab writes the tab's line all the same ──
  set r [child e1 1 "ciw_type \"xschem new_schematic create {} \$tbb\"\n$DOWN\nrename ::hierarchy_carry ::hierarchy_carry_real\nproc ::hierarchy_carry {args} { error {stand-in: the walk failed} }\nrep \"the key: {\[as_hand {close_schematic_window}\]} held {\$::tab_line_way_up_of}\"\nrename ::hierarchy_carry {}\nrename ::hierarchy_carry_real ::hierarchy_carry\nciw_type \"xschem new_schematic create {} \$t2\"\nxschem new_schematic switch .x1.drw\nupdate\nset ::boxes 0\nas_hand {menu_pick .menubar.file {Close schematic}}\nupdate\n$SESS"]
  check "R2292-E1 THE SESSION: a tab one level down, Ctrl-w there while the close's walk raises an error (a stand-in for hierarchy_carry): the error is passed on and nothing is held back for a later close; then a new tab, the first brought in front by a switch that writes no line and closed by File > `Close schematic`, a wire: the log holds THE TAB'S LINE BEFORE THE CLOSE'S LINE (what the failed close held back made the later close write none, and the log given again stopped at the close's line) (status; the report's first line; the log's last five lines)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [lrange [loglines e1] end-4 end]] \
    [list 0 "the key: {stand-in: the walk failed} held {}" [list {xschem new_schematic switch .x1.drw} {xschem new_schematic create {} t2.sch} {xschem new_schematic switch .x1.drw} {xschem new_schematic destroy .x1.drw} {xschem wire 100 100 200 100}]]
  set r2 [child e2 0 $AGAIN [logfile e1]]
  check "R2292-E2 THAT LOG GIVEN AGAIN in a fresh xschem is not stopped and ends as the session ended (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]

  # ── Ctrl-w on the one tab: the line of the clear, and a save after it ──
  set TAIL "ciw_type {xschem wire 100 100 200 100}\nciw_type \"xschem saveas {\[file join \$d after.sch\]} schematic\"\nupdate\nrep \"session \[ends\]\"\nleave"
  # the file the session saved after its close, taken and overwritten, so that the replay's own is read
  proc after_take {tag} { set p [file join $::scratch $tag after.sch] ; set t {no file} ; catch {set t [rbin $p]} ; catch {wfile $p {taken}} ; return $t }
  proc after_read {tag} { set t {no file} ; catch {set t [rbin [file join $::scratch $tag after.sch]]} ; return $t }
  foreach {n n2 what steps boxes lines} [list \
    K1 K2 "at the top level, nothing unsaved" {} 0/0/0 [list {xschem exit} {xschem wire 100 100 200 100} {xschem saveas {after.sch} schematic}] \
    K3 K4 "one level down in a block (the tab walks up first), nothing unsaved" "ciw_type \"xschem new_schematic create {} \$tbb\"\nxschem new_schematic switch .drw\nupdate\nas_hand {close_schematic_window}\nupdate\n$DOWN\n" 0/0/0 [list {xschem new_schematic switch .drw} {xschem go_back 0} {xschem exit} {xschem wire 100 100 200 100} {xschem saveas {after.sch} schematic}] \
    K5 K6 "at the top level, the sheet edited, the close's question answered No" "ciw_type {xschem wire 0 0 50 0}\nset ::sanswer no\n" 0/0/1 [list {xschem wire 0 0 50 0} {xschem exit force} {xschem wire 100 100 200 100} {xschem saveas {after.sch} schematic}] \
  ] {
    set tag [string tolower $n] ; set tag2 [string tolower $n2]
    set r [child $tag 1 "${steps}set ::boxes 0\nas_hand {close_schematic_window}\nupdate\nrep \"after the close: \[ends\]\"\n$TAIL"]
    set fx1 [fxget] ; fxput $fx0
    set a1 [after_take $tag]
    check "R2292-$n THE SESSION, THE ONE TAB, Ctrl-w $what, a wire, a save under a new name: the sheet is cleared, and the log holds THE LINE OF THE CLEAR, the one File > `Close schematic` writes there (it held none, and the log given again drew the wire on the sheet the session had dropped) (status; the report after the close; the log's last lines; the fixture's files the session wrote)" \
      [list [lindex $r 0] [lindex [lindex $r 1] end-1] [lrange [untitled [loglines $tag]] end-[expr {[llength $lines]-1}] end] [fxdiff $fx0 $fx1]] \
      [list 0 "after the close: places 1 level 0 front .drw untitled.sch sheets {untitled.sch:0:0} boxes $boxes" $lines {}]
    set r2 [child $tag2 0 $AGAIN [logfile $tag]]
    set fx2 [fxget] ; fxput $fx0
    check "R2292-$n2 THAT LOG GIVEN AGAIN in a fresh xschem asks no box, ends as the session ended and WRITES NO FILE THE SESSION DID NOT WRITE: the file saved after the close holds what the session's held, the fixture's files are as the session left them (status; the door's answer and its end against the session's, the box's count apart; is the saved file the session's; the files that differ from the session's)" \
      [list [lindex $r2 0] [string map [list {boxes 0/0/0} "boxes $boxes"] [lindex [lindex $r2 1] end]] [expr {$a1 ne {no file} && [after_read $tag] eq $a1}] [fxdiff $fx1 $fx2]] [list 0 "door 1 [session_end $r]" 1 {}]
  }
  set r [child k7 1 "ciw_type {xschem wire 0 0 50 0}\nset ::sanswer {}\nset ::boxes 0\nas_hand {close_schematic_window}\nupdate\n$SESS"]
  check "R2292-K7 THE SESSION, the one tab, edited, the close's question answered CANCEL: the sheet stays with its edit and the log holds no line of the key (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines k7]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:2:1} boxes 0/0/1" [list {xschem wire 0 0 50 0} {xschem wire 100 100 200 100}]]
  set r [child k8 1 "ciw_type {xschem wire 0 0 50 0}\nset ::boxes 0\nas_hand {close_schematic_window}\nupdate\nrep \"after the close: \[ends\]\"\n$TAIL"]
  set fx1 [fxget] ; fxput $fx0
  set a1 [after_take k8]
  check "R2292-K8 THE SESSION, the one tab, edited, the close's question answered YES: the sheet is saved and cleared; the log holds the tab's line with its sheet, the save's line, the line of the clear (status; the report after the close; the log's lines; the fixture's files the session wrote)" \
    [list [lindex $r 0] [lindex [lindex $r 1] end-1] [loglines k8] [fxdiff $fx0 $fx1]] \
    [list 0 "after the close: places 1 level 0 front .drw untitled.sch sheets {untitled.sch:0:0} boxes 0/0/1" [list {xschem wire 0 0 50 0} {xschem new_schematic switch .drw tb.sch} {xschem save} {xschem exit} {xschem wire 100 100 200 100} {xschem saveas {after.sch} schematic}] tb.sch]
  set r2 [child k9 0 $AGAIN [logfile k8]]
  set fx2 [fxget] ; fxput $fx0
  check "R2292-K9 THAT LOG GIVEN AGAIN in a fresh xschem, on the fixture as it was before the session, asks no box, ends as the session ended and writes the files the session wrote, byte for byte (status; the door's answer and its end against the session's, the box's count apart; is the saved file the session's; the files that differ from the session's)" \
    [list [lindex $r2 0] [string map {{boxes 0/0/0} {boxes 0/0/1}} [lindex [lindex $r2 1] end]] [expr {$a1 ne {no file} && [after_read k8] eq $a1}] [fxdiff $fx1 $fx2]] [list 0 "door 1 [session_end $r]" 1 {}]
  # ── a Waveform Viewer's window beside the one tab: the close is the one tab's, and its line is written ──
  # the viewer's window of a saved state of the bench's cell, made in the fixture's library; the main window's sheet in front again
  set VIEW "catch {library_new_view colib tb ngspice_state1 ngspice_state1}\nset vk \[ase::session_key colib tb ngspice_state1\]\nase::session_open \$vk \[file normalize \[xschem cellview_path colib/tb ngspice_state1\]\]\nwviewer::open \$vk\nupdate\nset vwin \[dict get \$::wviewer::windows \$vk win_path\]\nset vtop \[dict get \$::wviewer::windows \$vk top\]\nproc vshows {} { return \"\[winfo exists \$::vtop\] \[window_is_viewer \$::vwin\] \[wm title \$::vtop\]\" }\nxschem new_schematic switch .drw\nupdate\nset v0 \[vshows\]\n"
  set VREP "rep \"after the close: \[ends\] viewer \[expr {\$v0 eq \[vshows\]}\] \[lrange \[vshows\] 0 1\]\"\n"
  # a replay's end against its session's: the replay holds no viewer's window (the place the tab bar lists
  # last, an empty sheet), and its own empty sheet is the first of that name
  proc vend {s} { regsub { untitled\.sch:0:0\}} $s "\}" s ; return [string map {{places 2} {places 1} untitled-1.sch untitled.sch} $s] }
  foreach {n n2 what steps boxes lines} [list \
    V1 V2 "nothing unsaved" {} 0/0/0 [list {xschem exit} {xschem wire 100 100 200 100}] \
    V3 V4 "the sheet edited, the close's question answered No" "ciw_type {xschem wire 0 0 50 0}\nset ::sanswer no\n" 0/0/1 [list {xschem wire 0 0 50 0} {xschem exit force} {xschem wire 100 100 200 100}] \
  ] {
    set tag [string tolower $n] ; set tag2 [string tolower $n2]
    set r [child $tag 1 "$VIEW${steps}set ::boxes 0\nas_hand {close_schematic_window}\nupdate\n$VREP$SESS"]
    check "R2292-$n THE SESSION, A WAVEFORM VIEWER'S WINDOW OPEN BESIDE THE ONE TAB, Ctrl-w with $what, a wire: the sheet is cleared, the viewer's window stays with what it showed, and the log holds THE LINE OF THE CLEAR (the engine counts the viewer's window as a place: the key took the sheet for one of two and wrote nothing) (status; the report after the close; the log's lines)" \
      [list [lindex $r 0] [lindex [lindex $r 1] end-1] [loglines $tag]] \
      [list 0 "after the close: places 2 level 0 front .drw untitled-1.sch sheets {untitled-1.sch:0:0 untitled.sch:0:0} boxes $boxes viewer 1 1 1" $lines]
    set r2 [child $tag2 0 $AGAIN [logfile $tag]]
    check "R2292-$n2 THAT LOG GIVEN AGAIN in a fresh xschem asks no box and ends as the session ended: the cleared sheet with the later wire (status; the door's answer and its end against the session's, the viewer's place and the box's count apart)" \
      [list [lindex $r2 0] [string map [list {boxes 0/0/0} "boxes $boxes"] [lindex [lindex $r2 1] end]]] [list 0 "door 1 [vend [session_end $r]]"]
  }
  set r [child v5 1 "${VIEW}ciw_type {xschem wire 0 0 50 0}\nset ::sanswer {}\nset ::boxes 0\nas_hand {close_schematic_window}\nupdate\n$SESS"]
  check "R2292-V5 THE SESSION, the same, the sheet edited, the close's question answered CANCEL: the sheet stays with its edit and the log holds no line of the key (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines v5]] \
    [list 0 "places 2 level 0 front .drw tb.sch sheets {tb.sch:2:1 untitled.sch:0:0} boxes 0/0/1" [list {xschem wire 0 0 50 0} {xschem wire 100 100 200 100}]]
  set r [child v6 1 "ciw_type \"xschem new_schematic create {} \$tbb\"\nxschem new_schematic switch .drw\nupdate\nas_hand {close_schematic_window}\nupdate\n$VIEW$DOWN\nset ::boxes 0\nas_hand {close_schematic_window}\nupdate\n$VREP$SESS"]
  check "R2292-V6 THE SESSION, the same ONE LEVEL DOWN in a block (the tab walks up first), nothing unsaved: the log holds the tab's line, the way up, THE LINE OF THE CLEAR, the wire (status; the report after the close; the log's last four lines)" \
    [list [lindex $r 0] [lindex [lindex $r 1] end-1] [lrange [loglines v6] end-3 end]] \
    [list 0 "after the close: places 2 level 0 front .drw untitled-1.sch sheets {untitled-1.sch:0:0 untitled.sch:0:0} boxes 0/0/0 viewer 1 1 1" [list {xschem new_schematic switch .drw} {xschem go_back 0} {xschem exit} {xschem wire 100 100 200 100}]]
  set r2 [child v7 0 $AGAIN [logfile v6]]
  check "R2292-V7 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the cleared sheet with the later wire (status; the door's answer and its end against the session's, the viewer's place apart)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [vend [session_end $r]]"]
  set r [child v8 1 "ciw_type \"xschem new_schematic create {} \$t2\"\n${VIEW}rep \"the one tab's close: \[close_one_tab key\]\"\nset ::boxes 0\nas_hand {close_schematic_window}\nupdate\n$SESS"]
  # since issue 2358 a tab's line ends with the word `sheet` in an xschem where a Waveforms
  # window took a place (this row has one); the lines and their order are as they were
  check "R2292-V8 A GUARD, a viewer's window AND a second tab: the one tab's close stands aside, and the key closes the main window's sheet as it always did, with the lines it always wrote (status; the report's first line; the places left; the log's lines)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [lrange [session_end $r] 0 1] [loglines v8]] \
    [list 0 "the one tab's close: 0" {places 2} [list {xschem new_schematic create {} t2.sch} {xschem new_schematic switch .drw tb.sch sheet} {xschem exit} {xschem wire 100 100 200 100}]]
  # the tab menu's `Close tab` in the same state
  set r [child v9 1 "${VIEW}set ::boxes 0\ntab_ctx_cmd .tabs.x0 close\nupdate\n$VREP$SESS"]
  check "R2292-V9 THE SESSION, a viewer's window beside the one tab, the tab menu's `Close tab`, nothing unsaved: the sheet is cleared and the log holds the entry's line (it held none there) (status; the report after the close; the log's lines)" \
    [list [lindex $r 0] [lindex [lindex $r 1] end-1] [loglines v9]] \
    [list 0 "after the close: places 2 level 0 front .drw untitled-1.sch sheets {untitled-1.sch:0:0 untitled.sch:0:0} boxes 0/0/0 viewer 1 1 1" [list {xschem exit} {xschem wire 100 100 200 100}]]
  set r [child v10 1 "${VIEW}ciw_type {xschem wire 0 0 50 0}\nset ::boxes 0\ntab_ctx_cmd .tabs.x0 close\nupdate\n$VREP$SESS"]
  check "R2292-V10 THE SESSION, the same, the sheet edited, the close's box answered OK: the log holds the line of an answered discard (status; the report after the close; the log's lines)" \
    [list [lindex $r 0] [lindex [lindex $r 1] end-1] [loglines v10]] \
    [list 0 "after the close: places 2 level 0 front .drw untitled-1.sch sheets {untitled-1.sch:0:0 untitled.sch:0:0} boxes 0/1/0 viewer 1 1 1" [list {xschem wire 0 0 50 0} {xschem exit force} {xschem wire 100 100 200 100}]]
}
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: R2292-Z no second xschem was started (no display)"
} else {
  check "R2292-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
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
