# test_push_schematic_menu_asks_already_open_2350.tcl -- issue 2350: Edit > `Push schematic`
# ASKS `Already open` BEFORE IT OPENS THE BLOCK BESIDE ITS BENCH, AS THE FORM'S KEY DOES.
#
# The Descend form's `New tab` and `New window` open the block in a tab or window that holds
# the bench above it, so two views come on the bench and their unsaved edits cross; issue 1961
# put the box `Already open` before that, for a request that carries the mark of a door a hand
# uses (already_open_by_hand). The form's key marks its request (hi_descend_keybind_script);
# the entry Edit > `Push schematic` runs the same command and carried no mark: with the block
# selected, the entry, `New tab` or `New window` and `OK` opened the block and asked nothing.
# Now a press of the command that came through the menu's wrapper carries the mark too
# (hi_descend, hi_descend_pressed_in_menu, src/xschem.tcl). The box, its words and what its
# answers do are issue 1961's; the lines of the session log are what they were.
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on the display (the
# form is the display's): without a display the rows print a `skip:` line. The bench holds a
# real unsaved edit (a wire typed in the Command window) when the entry is pressed. The box is
# a stand-in that counts and answers, but for the row that says so. No sheet of the tree is
# saved: the sheets are files written into this suite's scratch folder.
#
#   M1 M2   the entry, `New tab` then `OK`: the box is asked once; `OK` in the box opens the
#           tab; then a wire in the tab and the key `u`; that log given again
#   M3 M4   the same, `Cancel` in the box: nothing is opened, the bench keeps its edit and the
#           selection; then Delete and `u`; that log given again
#   M5 M6   `New window` then `OK`: asked once; `OK` opens the window; `Cancel` opens nothing
#   M7      the real box: its title, and its window closed answers as `Cancel` does
#   M8      a guard: the form's key asks as before
#   M9      a guard: `Current window` asks nothing
#   M10     a guard: the command as script text (a line of a log given again) asks nothing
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
set scratch [test_scratch push_schematic_menu_2350]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2350_WHY=<a file> in the environment: every row's report and log lines are added to it)
proc why {s} {
  if {![info exists ::env(A2350_WHY)] || $::env(A2350_WHY) eq {}} { return }
  set f [open $::env(A2350_WHY) a] ; puts $f $s ; close $f
}

# THE FIXTURE: a bench tbb.sch with a resistor R1 at 200,0, a block x1 (cell blk, with its
# schematic) at 500,0 and a resistor xr; its own library list. The scratch folder is new and
# empty at every run.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch fx] ; file mkdir $FX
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

# A SECOND XSCHEM on the bench (a fresh one), on this suite's display, with a session log of
# its own in <folder>/logdir (<log> 1). Its undo folders are made under its own folder.
# Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {}
proc child {tag log body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from @HERE@ $::here] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
# the boxes, each counted and answered by a stand-in: `Already open` (::answer), every other
# message box (::manswer), `save file?` (::sanswer: yes, no, {} for Cancel)
set ::boxes 0 ; set ::answer ok
catch {rename ::already_open_question ::already_open_question_real}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
set ::mboxes 0 ; set ::manswer ok
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { incr ::mboxes ; return $::manswer }
set ::sboxes 0 ; set ::sanswer no
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return $::sanswer }
catch {ciw_create} ; update
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# the pointer over the sheet's place x,y; a click there: a press and a release of button 1
# handed to the engine's event entry
proc scr {x y} { return [list [expr {int(($x + [xschem get xorigin]) / [xschem get zoom])}] [expr {int(($y + [xschem get yorigin]) / [xschem get zoom])}]] }
proc hover_at {x y} { lassign [scr $x $y] sx sy ; xschem callback [xschem get current_win_path] 6 $sx $sy 0 0 0 0 ; update }
proc click_at {x y} {
  lassign [scr $x $y] sx sy ; set w [xschem get current_win_path]
  xschem callback $w 6 $sx $sy 0 0 0 0
  xschem callback $w 4 $sx $sy 0 1 0 0 ; xschem callback $w 5 $sx $sy 0 1 0 256
  update
}
proc delete_key {} { xschem callback [xschem get current_win_path] 2 50 50 65535 0 0 0 ; update }
proc undo_key {} { xschem callback [xschem get current_win_path] 2 50 50 117 0 0 0 ; update }
# the entry of a menu of the bar by its label, pressed through the menu's own command, as Tk
# presses it; 1 when the entry was there
proc bar_pick {menu label} {
  set m .menubar.$menu ; set last [$m index end]
  for {set i 0} {$i <= $last} {incr i} {
    if {![catch {$m entrycget $i -label} l] && $l eq $label} { $m invoke $i ; update ; return 1 }
  }
  return 0
}
# the Descend form answered <ms> later by its own buttons: `cancel`, or a destination and OK
set ::formcame 0
proc form_answer {how {ms 500}} {
  after $ms [list apply {{how} {
    if {![winfo exists .hi_descend]} { return }
    incr ::formcame
    if {$how eq {cancel}} { .hi_descend.b.cancel invoke ; return }
    set ::hi_descend_dlg_target $how ; set ::hi_descend_dlg_mode edit
    .hi_descend.b.ok invoke
  }} $how]
}
# the form of another command that waits: the one whose title is `Text input`
proc text_form {} {
  foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && ![catch {wm title $w} t] && $t eq {Text input}} { return $w } }
  return {}
}
proc titled {t} {
  foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && ![catch {wm title $w} x] && $x eq $t} { return $w } }
  return {}
}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs $m }
proc forms {} { set o {} ; foreach w {.hi_descend .ciform .mkinst .libmgr .view2 .tclcmd .gg} { if {[winfo exists $w]} { lappend o $w } } ; if {[text_form] ne {}} { lappend o {Text input} } ; return $o }
proc selx {} {
  set o {}
  foreach r [xschem selection] { lassign $r t n c ; lappend o [expr {$t eq {instance} ? [xschem getprop instance $n name] : [list $t $n $c]}] }
  return [lsort $o]
}
# is a sentence with these words in the Command window
proc said {words} {
  if {![winfo exists .ciw.l.t]} { return 0 }
  return [expr {[string first $words [.ciw.l.t get 1.0 end]] >= 0}]
}
# where the session stands: the level, the windows and tabs, every device with its symbol and
# its place, what is selected, what is on the pointer, the forms that are up
proc stands {} {
  set o {}
  for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [string map [list $::fx/ {}] [join [xschem instance_coord $i] { }]] }
  return "level [xschem get currsch] places [llength [xschem windows]] devices {[lsort $o]} selected {[selx]} in hand [expr {[xschem get ui_state] & ~8}] forms {[forms]}"
}
# a log given again through the door's runner; a Descend form that comes up and waits is
# noted and closed, so that the row ends
set ::stood {}
proc watch {} { if {[winfo exists .hi_descend]} { lappend ::stood .hi_descend ; catch {destroy .hi_descend} } ; set ::watch [after 1000 watch] }
proc again {} {
  set ::watch [after 3000 watch]
  set rc [catch {replay_action_log_run $::from} r]
  after cancel $::watch ; update
  return "raised $rc answer {$r} stood at {$::stood}"
}
proc pause {ms} { set ::paused 0 ; after $ms {set ::paused 1} ; vwait ::paused }
# real keys and a real pointer (the X server's own: tests/headless/real_keys.py); where the
# keyboard is; what the hand-back of a replay's end moved; its timers that are still waiting
set ::RK [file join {@HERE@} real_keys.py]
proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; update ; return $r }
proc wl {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] } ; return $o }
proc kb {} { set f {} ; catch {set f [focus]} ; return $f }
set ::kbmoved 0 ; set ::kbcalls 0
if {[llength [info procs replay_kb_give]] && [llength [info procs replay_kb_back]]} {
  rename replay_kb_give replay_kb_give_real
  proc replay_kb_give {home} { set r [replay_kb_give_real $home] ; incr ::kbmoved $r ; return $r }
  rename replay_kb_back replay_kb_back_real
  proc replay_kb_back {args} { incr ::kbcalls ; replay_kb_back_real {*}$args }
}
proc kbtimers {} { set n 0 ; foreach id [after info] { if {[string match *replay_kb* [after info $id]]} { incr n } } ; return $n }
# a log given again from the sheet, then the wait past the last late hand-back; answers what the
# door answered, and leaves the log's size at the run's end in ::n1
proc kbrun {} {
  focus -force .drw ; update ; pause 300
  set ::kb0 [kb]
  set rc [catch {replay_action_log_run $::from} r]
  set ::n1 0 ; catch {set ::n1 [file size [xschem get actionlog_filename]]}
  return "raised $rc answer {[string range $r 0 40]}"
}
proc kbend {} {
  pause 1300
  set grown 0 ; catch {set grown [expr {[file size [xschem get actionlog_filename]] - $::n1}]}
  return "keyboard {[kb]} ; windows up {[forms]} ; hand-backs that moved it $::kbmoved ; its timers still waiting [kbtimers] ; the log grew by $grown bytes since the run's end"
}
proc wkey {} { rk k:w ; pause 250 ; set h [expr {([xschem get ui_state] & ~8) != 0}] ; rk k:Escape ; pause 150 ; return "a real key w reached the sheet $h" }
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load [file join $fx tbb.sch]
update
xschem zoom_full
update
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable] --pipe -q]
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag: status $st\n   report: [join $rep "\n           "]\n   log: [expr {$log ? [join [loglines $tag] "\n        "] : {(none)}}]"
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a child's log: its live lines, and the comments of a line that did not run or of a form (the
# fixture's folder cut from them); a click's line with its place left out
proc loglines {tag} {
  set o {}
  set lf [logfile $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list $::FX/ {} [file join $::scratch $tag]/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string match {xschem select_at *} $l]} { set l {xschem select_at <place>} }
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# form opened:|# not saved)} $l]} { lappend o $l }
  }
  return $o
}
proc last {r} { return [lindex [lindex $r 1] end] }

set BENCH {{R1} {devices/res} 200 0 0 0} ; set BLK {{x1} {colib/blk.sym} 500 0 0 0} ; set XR {{xr} {devices/res} 500 200 0 0}
proc devs {args} { set o {} ; foreach a $args { lappend o [join $a { }] } ; return [lsort $o] }
# a session's end, and that log given again in a fresh xschem
set SESS "update\nrep \"session \[stands\]\"\nleave"
set AGAIN "set a \[again\]\nrep \"door \$a\"\nrep \"session \[stands\]\"\nleave"

if {!$GUI} {
  puts "skip: T2350-M1 to T2350-M10 Edit > `Push schematic` and the Descend form in a second xschem on the display (no display: the form is the display's)"
} elseif {[catch {
  set EDIT "ciw_type {xschem wire 0 300 100 300} ; update\nclick_at 500 0\n"
  set SEE {boxes $::boxes, the form came $::formcame, places [llength [xschem windows]], level [xschem get currsch] in [file tail [xschem get schname]], selected {[selx]}}
  set BENCHSEE {the bench: modified [xschem get modified], wires {[wl]}}
  foreach {n n2 tag dest label} {M1 M2 m1 new_tab {New tab} M5 {} m5 new_window {New window}} {
    set r [child $tag 1 "${EDIT}form_answer $dest\nset p \[bar_pick edit {Push schematic}\]\nrep \"$SEE\"\nciw_type {xschem wire 0 0 70 0}\nundo_key\nrep \"in the place that was opened: wires {\[wl\]}\"\n$SESS"]
    set l [loglines $tag]
    check "T2350-$n THE BENCH WITH AN UNSAVED EDIT, THE BLOCK SELECTED, Edit > `Push schematic`, `$label` then `OK`: THE BOX `Already open` IS ASKED, once (it was not asked: the block was opened with nothing said); answered `OK` the block is opened one level down, and the log holds the door's own line and no line of the entry (status; the report; the door's line; a line or a comment of the entry)" \
      [list [lindex $r 0] [lrange [lindex $r 1] 0 1] [expr {[lsearch -glob $l {hi_descend_newwin x1 *}] >= 0}] [lsearch -all -inline -regexp $l {(^|: )hi_descend$}]] \
      [list 0 [list {boxes 1, the form came 1, places 2, level 1 in blk.sch, selected {}} {in the place that was opened: wires {}}] 1 {}]
    if {$n2 ne {}} {
      set r2 [child ${tag}b 0 $AGAIN [logfile $tag]]
      check "T2350-$n2 THAT LOG GIVEN AGAIN in a fresh xschem asks nothing (script text), opens the same place and ends as the session did (status; the door's answer; its end against the session's)" \
        [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
        [list 0 {door raised 0 answer {1} stood at {}} 1]
    }
  }
  foreach {n n2 tag dest label} {M3 M4 m3 new_tab {New tab} M6 {} m6 new_window {New window}} {
    set r [child $tag 1 "set ::answer cancel\n${EDIT}form_answer $dest\nset p \[bar_pick edit {Push schematic}\]\nrep \"$SEE ; $BENCHSEE\"\ndelete_key\nundo_key\n$SESS"]
    set l [loglines $tag]
    check "T2350-$n THE SAME, `$label` then `OK`, AND `Cancel` IN THE BOX: asked once, nothing is opened, the bench keeps its edit and its selection; then the Delete key and `u`; the log holds the comment of a door that did nothing and no live line of the entry (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex [lindex $r 1] 0] $l] \
      [list 0 {boxes 1, the form came 1, places 1, level 0 in tbb.sch, selected {x1} ; the bench: modified 1, wires {{0 300 100 300}}} [list {xschem wire 0 300 100 300} {xschem select_at <place>} {# declined: hi_descend} {xschem delete} {xschem undo}]]
    if {$n2 ne {}} {
      set r2 [child ${tag}b 0 $AGAIN [logfile $tag]]
      check "T2350-$n2 THAT LOG GIVEN AGAIN in a fresh xschem stands at no form and ends as the session did (status; the door's answer; its end against the session's)" \
        [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
        [list 0 {door raised 0 answer {1} stood at {}} 1]
    }
  }

  # the real box, its window closed
  set r [child m7 1 "rename ::already_open_question {}\nrename ::already_open_question_real ::already_open_question\nrename ::tk_messageBox {}\nrename ::tk_messageBox_child ::tk_messageBox\n${EDIT}form_answer new_tab\nafter 1500 {\n  set b {}\n  foreach w \[winfo children .\] { if {\[string match *__tk__messagebox* \$w\]} { set b \$w } }\n  rep \"the box is up \[expr {\$b ne {}}\], its title {\[expr {\$b ne {} ? \[wm title \$b\] : {}}\]}\"\n  if {\$b ne {}} { eval \[wm protocol \$b WM_DELETE_WINDOW\] }\n}\nset p \[bar_pick edit {Push schematic}\]\nrep \"$SEE ; $BENCHSEE\"\n$SESS"]
  check "T2350-M7 THE REAL BOX: it comes with the title `Already open`; its window closed answers as `Cancel` does: nothing is opened and the bench keeps its edit (status; the box; the report)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 0 1]] \
    [list 0 [list {the box is up 1, its title {Already open}} {boxes 0, the form came 1, places 1, level 0 in tbb.sch, selected {x1} ; the bench: modified 1, wires {{0 300 100 300}}}]]

  # guards
  set r [child m8 1 "${EDIT}form_answer new_tab\ncatch {by_hand {hi_descend}}\nrep \"$SEE\"\nleave"]
  check "T2350-M8 (guard) THE FORM'S KEY (its binding's own call), `New tab` then `OK`: asked once, as before (status; the report)" \
    [list [lindex $r 0] [lindex $r 1]] [list 0 [list {boxes 1, the form came 1, places 2, level 1 in blk.sch, selected {}}]]
  set r [child m9 1 "click_at 500 0\nform_answer current\nset p \[bar_pick edit {Push schematic}\]\nrep \"$SEE\"\nleave"]
  check "T2350-M9 (guard) THE ENTRY, `Current window` then `OK`: the way down in the window itself asks nothing, as before (status; the report)" \
    [list [lindex $r 0] [lindex $r 1]] [list 0 [list {boxes 0, the form came 1, places 1, level 1 in blk.sch, selected {}}]]
  wfile [file join $scratch m10.log] "xschem wire 0 300 100 300\nxschem select instance x1\nhi_descend target=new_tab\n"
  set r [child m10 0 "set rc \[catch {replay_action_log_run \$from} a\]\nrep \"raised \$rc answer {\$a} ; boxes \$::boxes, places \[llength \[xschem windows\]\], level \[xschem get currsch\] in \[file tail \[xschem get schname\]\]\"\nleave" [file join $scratch m10.log]]
  check "T2350-M10 (guard) THE COMMAND AS SCRIPT TEXT (a line of a log given again): not asked, and it gets the tab it got (status; the report)" \
    [list [lindex $r 0] [lindex $r 1]] [list 0 [list {raised 0 answer {1} ; boxes 0, places 2, level 1 in blk.sch}]]
} err]} {
  puts "FAIL: T2350 raised: $err : FAIL" ; incr fail
}

# nothing of this suite is left behind: no second xschem's undo folder, no autosave file
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave*] { lappend left $p }
if {!$GUI && ![llength $::children]} {
  puts "skip: T2350-Z nothing left behind by the second xschems (none was started: no display)"
} else {
  check "T2350-Z nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheets" $left {}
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
