# test_form_given_up_is_no_live_line_2329.tcl -- issue 2329: A FORM THAT DID NOTHING IS NO LIVE
# LINE OF THE SESSION LOG.
#
# 1. THE DESCEND FORM GIVEN UP OR REFUSED. Edit > `Push schematic` brings the Descend form up.
#    With `Cancel` (in a free window, and while the form of another command waits), and with
#    `New tab` or `New window` then `OK` refused in a window that is busy, the wrapper of every
#    menu pick (::menu_invoke_logged, src/action_registry.tcl) wrote the entry's command
#    (`hi_descend`) as a live line, because nothing else had been written. Given again, that
#    line brought the form up and the replay waited there: what came after it in the session
#    was never reached. Now the form tells the wrapper that it did nothing
#    (hi_descend_dialog, src/xschem.tcl: door_press_declined), and the log holds the comment
#    `# declined: hi_descend`, the form of a door that did nothing; a line typed in the Command
#    window becomes its comment. The form's key writes no line, as before.
# 2. THE FORM OF THE KEY `i` (Create Instance). `xschem create_instance` wrote itself as a live
#    line before its form came up. Given again in a fresh xschem that line left the form up,
#    which the session had closed. Now the line of the form's opening is a comment
#    (`# form opened: xschem create_instance`, the `create_instance` branch of the dispatcher,
#    src/scheduler.c); what the form puts on the sheet keeps the lines it had.
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on the display (the
# forms are the display's): without a display the rows print a `skip:` line. No sheet of the
# tree is saved: the sheets are files written into this suite's scratch folder, and a log is
# given again in one more fresh xschem, through the door's own runner (replay_action_log_run).
#
#   D1 D2   Edit > `Push schematic`, `Cancel`, then the Delete key; that log given again
#   D3 D4   the same while the form of another command waits (the header's `Text input`)
#   D5 D6   `New tab` then `OK`, refused in a busy window, then Delete; given again
#   D7      `New window` then `OK`, refused in a busy window
#   D8      a guard: the form's key, the form given up: no line and no comment
#   D9 D10  `hi_descend` typed in the Command window, the form given up; given again
#   D11     a guard: `OK` with `Current window` goes down and writes the way down's own line
#   D12     a guard: `OK` with `Current window` in a busy window: the engine's comment alone
#   D13     a guard: `OK` with `New tab` in a free window: the door's own line
#   D14     Edit > `Push schematic` in a window busy with two commands (no form comes)
#   D15     one key further on: the form given up, Delete, `u`; given again
#   I1 I2   `xschem create_instance` as the key `i` runs it, the form closed with nothing
#           picked, then Delete; that log given again ends with no form up
#   I3 I4   the form, a symbol picked and put down, Escape; given again: the same symbol at the
#           same place and no form up
#   I5 I6   Edit > `Create Instance`, and the line typed in the Command window: the same
#           comment, once, and no live line
#   I7      the xschem that wrote the log gives it again itself: no symbol stays on the
#           pointer
#   I8      one key further on: a symbol put down, Escape, `u`; given again
#   D16-D21 the other roads on which the form does nothing, each with its log given again: a
#           full house, the autosave file that cannot be written, Escape, the form's window
#           closed, the two typed lines of two commands
#   P1-P6   Edit > `Push schematic` where the selection holds no block: the pick it arms
#           writes no line (::menu_pick_begins_gesture, src/action_registry.tcl); P5 a
#           session that ends with the pick armed, as it is; P6 a guard
#   K1-K13  AT THE END OF A REPLAY THE KEYBOARD IS WHERE THE REPLAY WAS STARTED FROM
#           (replay_kb_back, src/xschem.tcl): each row waits past the last late hand-back,
#           then reads where the keyboard is, and a real key (tests/headless/real_keys.py)
#           says where it goes. K9: a real click into another window after the run's end
#           keeps the keyboard there. K6, K11, K12, K13 are guards: nothing is handed back
#           while a form waits, while a grab stands, when the window is gone, when the
#           keyboard is in another program.
#   K14-K18 a second tab in front (the tabs share one canvas), a log that makes the tab itself;
#           guards: a log that ends in a window of its own, a second window with tabs off
#   K19     the designer at work in another program during a long run: nothing is handed back
#   K20     an input that comes before the file's lines run (the door's question over unsaved
#           work, answered by a stand-in with no box) is no work elsewhere
#   K21     that question in its own box, answered by a real click: the keyboard is back in the
#           sheet (the editor cannot say where the keyboard is when the box has just gone)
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
set scratch [test_scratch form_given_up_2329]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2329_WHY=<a file> in the environment: every row's report and log lines are added to it)
proc why {s} {
  if {![info exists ::env(A2329_WHY)] || $::env(A2329_WHY) eq {}} { return }
  set f [open $::env(A2329_WHY) a] ; puts $f $s ; close $f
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
# the fixture's files as this suite wrote them: the last row reads them again
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]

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
catch {rename ::already_open_question {}}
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
  proc replay_kb_give {home} { set ::kbin 1 ; set r 0 ; catch {set r [replay_kb_give_real $home]} ; unset ::kbin ; incr ::kbmoved $r ; return $r }
  # is the keyboard ever asked for with -force inside a hand-back
  set ::kbforced 0
  trace add execution focus enter {apply {{cmd op} { if {[info exists ::kbin] && [lindex $cmd 1] eq {-force}} { incr ::kbforced } }}}
  rename replay_kb_back replay_kb_back_real
  proc replay_kb_back {args} { incr ::kbcalls ; replay_kb_back_real {*}$args }
}
# (instruments, for a row's red: A2329_NOKB=1 no hand-back at all, as before the issue;
# A2329_NOIDLE=1 the late hand-backs do not ask whether the designer did something)
if {[info exists ::env(A2329_NOKB)] && $::env(A2329_NOKB) == 1} { proc replay_kb_back_real {args} {} }
if {[info exists ::env(A2329_NOIDLE)] && $::env(A2329_NOIDLE) == 1} { proc replay_kb_back_late {home t0} { catch {replay_kb_give $home} } }
proc kbtimers {} { set n 0 ; foreach id [after info] { if {[string match *replay_kb* [after info $id]]} { incr n } } ; return $n }
# a log given again from the sheet, then the wait past the last late hand-back; answers what the
# door answered, and leaves the log's size at the run's end in ::n1
# a bench of this child's own (a real key that lands on a sheet must not reach the fixture)
proc ownbench {} { file copy -force [file join $::fx tbb.sch] [file join $::d own.sch] ; xschem load [file join $::d own.sch] ; update ; xschem zoom_full ; update }
proc kbrun {} {
  set c .drw ; catch { if {[winfo exists [xschem get current_win_path]]} { set c [xschem get current_win_path] } }
  focus -force $c ; update ; pause 300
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
# another program with a window of its own on the display; what keys it got
proc other_open {} {
  set ::other [open {|wish} w+] ; fconfigure $::other -buffering line
  puts $::other {wm title . {another program} ; wm geometry . 240x120+30+30 ; wm attributes . -topmost 1 ; set ::got {} ; bind . <Key> {append ::got %K} ; update ; puts ready ; flush stdout}
  gets $::other line ; pause 500
}
proc other_got {} { puts $::other {puts "got $::got" ; flush stdout} ; gets $::other line ; catch {puts $::other exit} ; catch {close $::other} ; return $line }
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
  puts "skip: T2329-D1 to T2329-P6 the Descend form, the form of the key `i` and the keyboard after a replay in a second xschem on the display (no display: the forms and the keyboard are the display's)"
} elseif {[catch {
  set NOX1 "session level 0 places 1 devices {[devs $BENCH $XR]} selected {} in hand 0 forms {}"
  set ALL3 "session level 0 places 1 devices {[devs $BENCH $BLK $XR]} selected {x1} in hand 0 forms {}"

  # ── the Descend form given up in a free window ──
  set r [child d1 1 "click_at 500 0\nform_answer cancel\nset p \[bar_pick edit {Push schematic}\]\nrep \"the entry was there \$p, the form came \$::formcame, selected {\[selx\]}\"\ndelete_key\n$SESS"]
  check "T2329-D1 THE SESSION: the block clicked, Edit > `Push schematic`, `Cancel` in the Descend form, the Delete key: the block is gone, and the log holds the click, THE COMMENT OF A FORM THAT DID NOTHING (`# declined: hi_descend`; it was the live line `hi_descend`) and the Delete (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines d1]] \
    [list 0 [list {the entry was there 1, the form came 1, selected {x1}} $NOX1] [list {xschem select_at <place>} {# declined: hi_descend} {xschem delete}]]
  set r2 [child d2 0 $AGAIN [logfile d1]]
  check "T2329-D2 THAT LOG GIVEN AGAIN in a fresh xschem REACHES THE DELETE and ends as the session did; no Descend form comes up and waits (the replay stood at the form: what came after it was never reached) (status; the door's answer; its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
    [list 0 {door raised 0 answer {1} stood at {}} 1]

  # ── the same while the form of another command waits ──
  set r [child d3 1 "click_at 500 0\nafter 400 {\n  form_answer cancel\n  set p \[bar_pick edit {Push schematic}\]\n  rep \"while {\[forms\]} waits: the entry was there \$p, the form came \$::formcame, selected {\[selx\]}\"\n  after 200 {catch {destroy \[text_form\]}}\n}\nupdate_schematic_header\nupdate\ndelete_key\n$SESS"]
  check "T2329-D3 THE SESSION, WHILE THE HEADER'S `Text input` WAITS: Edit > `Push schematic`, `Cancel`, the other form closed, the Delete key: the same comment, and no live line `hi_descend` (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines d3]] \
    [list 0 [list {while {{Text input}} waits: the entry was there 1, the form came 1, selected {x1}} $NOX1] [list {xschem select_at <place>} {# declined: hi_descend} {xschem delete}]]
  set r2 [child d4 0 $AGAIN [logfile d3]]
  check "T2329-D4 THAT LOG GIVEN AGAIN reaches the Delete and ends as the session did (status; the door's answer; its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
    [list 0 {door raised 0 answer {1} stood at {}} 1]

  # ── `New tab` / `New window` then OK, refused in a busy window ──
  foreach {n tag dest label} {D5 d5 new_tab {New tab} D7 d7 new_window {New window}} {
    set r [child $tag 1 "click_at 500 0\nset mark \[xschem wait_mark\]\nafter 400 {\n  form_answer $dest\n  set p \[bar_pick edit {Push schematic}\]\n  rep \"while {\[forms\]} waits in a window marked busy: the entry was there \$p, the form came \$::formcame, the busy sentence said \[said {this window is busy with it, so nothing was opened (Descend)}\], places \[llength \[xschem windows\]\], `Already open` asked \$::boxes\"\n  after 200 {catch {destroy \[text_form\]}}\n}\nupdate_schematic_header\nxschem wait_unmark \$mark\nupdate\ndelete_key\n$SESS"]
    check "T2329-$n THE SESSION, IN A BUSY WINDOW (a run's mark and the header's `Text input`): Edit > `Push schematic`, `$label` then `OK`: refused with the busy sentence, nothing opened; then the window free again and the Delete key: the log holds the comment `# declined: hi_descend` and no live line `hi_descend` (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag]] \
      [list 0 [list {while {{Text input}} waits in a window marked busy: the entry was there 1, the form came 1, the busy sentence said 1, places 1, `Already open` asked 0} $NOX1] [list {xschem select_at <place>} {# declined: hi_descend} {xschem delete}]]
    if {$n eq {D5}} {
      set r2 [child d6 0 $AGAIN [logfile d5]]
      check "T2329-D6 THAT LOG GIVEN AGAIN reaches the Delete and ends as the session did (status; the door's answer; its end against the session's)" \
        [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
        [list 0 {door raised 0 answer {1} stood at {}} 1]
    }
  }

  # ── a guard: the form's key ──
  set r [child d8 1 "click_at 500 0\nform_answer cancel\ncatch {by_hand {hi_descend}}\nrep \"the form came \$::formcame, selected {\[selx\]}\"\ndelete_key\n$SESS"]
  check "T2329-D8 (guard) THE FORM'S KEY (what its binding runs: `by_hand {hi_descend}`), `Cancel`, the Delete key: no wrapper writes a key, so the log holds the click and the Delete, no line and no comment of the form, as before (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines d8]] \
    [list 0 [list {the form came 1, selected {x1}} $NOX1] [list {xschem select_at <place>} {xschem delete}]]

  # ── the line typed in the Command window ──
  set r [child d9 1 "click_at 500 0\nform_answer cancel\nciw_type hi_descend\nrep \"the form came \$::formcame, selected {\[selx\]}\"\nfocus -force .drw ; update\ndelete_key\n$SESS"]
  check "T2329-D9 `hi_descend` TYPED IN THE COMMAND WINDOW, `Cancel` in the form, the Delete key: the typed line is its comment (it was a live line) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines d9]] \
    [list 0 [list {the form came 1, selected {x1}} $NOX1] [list {xschem select_at <place>} {# declined: hi_descend} {xschem delete}]]
  set r2 [child d10 0 $AGAIN [logfile d9]]
  check "T2329-D10 THAT LOG GIVEN AGAIN reaches the Delete and ends as the session did (status; the door's answer; its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
    [list 0 {door raised 0 answer {1} stood at {}} 1]

  # ── guards: the form answered OK ──
  set r [child d11 1 "click_at 500 0\nform_answer current\nset p \[bar_pick edit {Push schematic}\]\nrep \"the form came \$::formcame, level \[xschem get currsch\] in \[file tail \[xschem get schname\]\]\"\nleave"]
  set l [loglines d11]
  check "T2329-D11 (guard) `OK` with `Current window` in a free window goes down, and the log holds the way down's own line and no comment of the form, as before (status; the report; the first line; a line of the way down; a comment or a live line of the form)" \
    [list [lindex $r 0] [lindex $r 1] [lindex $l 0] [expr {[lsearch -glob $l {xschem descend*}] >= 0}] [lsearch -all -inline -glob $l {*hi_descend*}]] \
    [list 0 [list {the form came 1, level 1 in blk.sch}] {xschem select_at <place>} 1 {}]
  set r [child d12 1 "click_at 500 0\nset mark \[xschem wait_mark\]\nform_answer current\nset p \[bar_pick edit {Push schematic}\]\nxschem wait_unmark \$mark\nrep \"the form came \$::formcame, level \[xschem get currsch\]\"\ndelete_key\n$SESS"]
  check "T2329-D12 (guard) `OK` with `Current window` IN A BUSY WINDOW: the engine's comment alone, as before, and no second comment of the form (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines d12]] \
    [list 0 [list {the form came 1, level 0} $NOX1] [list {xschem select_at <place>} {# declined: xschem descend} {xschem delete}]]
  set r [child d13 1 "click_at 500 0\nform_answer new_tab\nset p \[bar_pick edit {Push schematic}\]\nrep \"the form came \$::formcame, places \[llength \[xschem windows\]\], level \[xschem get currsch\] in \[file tail \[xschem get schname\]\]\"\nleave"]
  set l [loglines d13]
  check "T2329-D13 (guard) `OK` with `New tab` in a free window makes the tab, and the log holds the door's own line and no comment of the form, as before (status; the report; a line of the door; a comment or a bare line of the form)" \
    [list [lindex $r 0] [lindex $r 1] [expr {[lsearch -glob $l {hi_descend_newwin x1 *}] >= 0}] [lsearch -all -inline -regexp $l {(^|: )hi_descend$}]] \
    [list 0 [list {the form came 1, places 2, level 1 in blk.sch}] 1 {}]

  set r [child d14 1 "click_at 500 0\nset sem0 \[xschem get semaphore\]\nxschem set semaphore \[expr {\$sem0 + 2}\]\nform_answer cancel\nset p \[bar_pick edit {Push schematic}\]\nxschem set semaphore \$sem0\nrep \"the entry was there \$p, the form came \$::formcame\"\ndelete_key\n$SESS"]
  check "T2329-D14 Edit > `Push schematic` IN A WINDOW BUSY WITH TWO COMMANDS: no form comes, as before, and the log holds the comment `# declined: hi_descend` (it was the live line `hi_descend`) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines d14]] \
    [list 0 [list {the entry was there 1, the form came 0} $NOX1] [list {xschem select_at <place>} {# declined: hi_descend} {xschem delete}]]

  # ── one key further on: the Delete taken back by `u` ──
  set r [child d15 1 "click_at 500 0\nform_answer cancel\nset p \[bar_pick edit {Push schematic}\]\ndelete_key\nundo_key\n$SESS"]
  set r2 [child d16 0 $AGAIN [logfile d15]]
  check "T2329-D15 ONE KEY FURTHER ON: the form given up, Delete, then the key `u`: the block is back, the log ends with the undo's line after the comment and the Delete, and THAT LOG GIVEN AGAIN in a fresh xschem ends as the session did and stands at no form (status of both; the log's lines; the block on the sheet at the session's end; the door's answer; its end against the session's)" \
    [list [lindex $r 0] [lindex $r2 0] [loglines d15] [string match {*{x1 colib/blk.sym 500 0 0 0}*} [last $r]] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
    [list 0 0 [list {xschem select_at <place>} {# declined: hi_descend} {xschem delete} {xschem undo}] 1 {door raised 0 answer {1} stood at {}} 1]

  # ── the form of the key `i` ──
  set NOR1 "session level 0 places 1 devices {[devs $BLK $XR]} selected {} in hand 0 forms {}"
  set r [child i1 1 "click_at 200 0\nxschem create_instance\nupdate\nrep \"the form is up \[winfo exists .ciform\], selected {\[selx\]}, in hand \[expr {\[xschem get ui_state\] & ~8}\]\"\nciform::canvas_escape\nupdate\ndelete_key\n$SESS"]
  check "T2329-I1 THE SESSION: a resistor clicked, `xschem create_instance` as the key `i` runs it, the form closed by its Escape with nothing picked, the Delete key: the resistor is gone, and the log holds the click, THE FORM'S OPENING AS A COMMENT (it was the live line `xschem create_instance`) and the Delete (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines i1]] \
    [list 0 [list {the form is up 1, selected {R1}, in hand 0} $NOR1] [list {xschem select_at <place>} {# form opened: xschem create_instance} {xschem delete}]]
  set r2 [child i2 0 $AGAIN [logfile i1]]
  check "T2329-I2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session did, WITH NO FORM UP (it ended with the form Create Instance up, which the session had closed) (status; the door's answer; its end; the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [last $r2] [last $r]] \
    [list 0 {door raised 0 answer {1} stood at {}} $NOR1 $NOR1]

  set NEW {{x2} {blk.sym} 640 -260 0 0}
  set PUT "session level 0 places 1 devices {[devs $BENCH $BLK $XR $NEW]} selected {} in hand 0 forms {}"
  set r [child i3 1 "xschem create_instance\nupdate\nciform::set_lcv colib blk symbol\nupdate\nhover_at 640 -260\nrep \"a symbol is on the pointer: \[expr {(\[xschem get ui_state\] & 8192) != 0}\]\"\nclick_at 640 -260\nciform::after_drop 1\nupdate\nhover_at 700 -100\nciform::canvas_escape\n$SESS"]
  set l [loglines i3]
  check "T2329-I3 THE SESSION: the form, a symbol picked in it and put down by a click, Escape: the symbol is on the sheet, no form is up, and the log's first line is the comment of the form's opening and no line of it is the live `xschem create_instance` (status; the report; the first line; live lines of the form's opening)" \
    [list [lindex $r 0] [lindex $r 1] [lindex $l 0] [lsearch -all -inline -exact $l {xschem create_instance}]] \
    [list 0 [list {a symbol is on the pointer: 1} $PUT] {# form opened: xschem create_instance} {}]
  set r2 [child i4 0 $AGAIN [logfile i3]]
  check "T2329-I4 THAT LOG GIVEN AGAIN in a fresh xschem puts THE SAME SYMBOL AT THE SAME PLACE and ends as the session did, with no form up (status; the door's answer; its end; the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [last $r2] [last $r]] \
    [list 0 {door raised 0 answer {1} stood at {}} $PUT $PUT]

  set r [child i8 1 "xschem create_instance\nupdate\nciform::set_lcv colib blk symbol\nupdate\nhover_at 640 -260\nclick_at 640 -260\nciform::after_drop 1\nupdate\nhover_at 700 -100\nciform::canvas_escape\nupdate\nundo_key\n$SESS"]
  set r2 [child i9 0 $AGAIN [logfile i8]]
  check "T2329-I8 ONE KEY FURTHER ON: a symbol put down through the form, Escape, then the key `u`: the symbol is taken back, and THAT LOG GIVEN AGAIN in a fresh xschem ends as the session did, with no form up (status of both; the symbol on the sheet at the session's end; the log's last line; the door's answer; its end against the session's)" \
    [list [lindex $r 0] [lindex $r2 0] [string match {*{x2 blk.sym 640 -260 0 0}*} [last $r]] [lindex [loglines i8] end] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
    [list 0 0 0 {xschem undo} {door raised 0 answer {1} stood at {}} 1]

  set r [child i5 1 "click_at 200 0\nset p \[bar_pick edit {Create Instance}\]\nupdate\nrep \"the entry was there \$p, the form is up \[winfo exists .ciform\]\"\nciform::canvas_escape\nupdate\ndelete_key\n$SESS"]
  check "T2329-I5 Edit > `Create Instance`, the form closed with nothing picked, the Delete key: the same comment, once, and no live line (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines i5]] \
    [list 0 [list {the entry was there 1, the form is up 1} $NOR1] [list {xschem select_at <place>} {# form opened: xschem create_instance} {xschem delete}]]

  set r [child i6 1 "click_at 200 0\nciw_type {xschem create_instance}\nupdate\nrep \"the form is up \[winfo exists .ciform\]\"\nciform::canvas_escape\nupdate\nfocus -force .drw ; update\ndelete_key\n$SESS"]
  check "T2329-I6 `xschem create_instance` TYPED IN THE COMMAND WINDOW, the form closed with nothing picked, the Delete key: the same comment, once, and no live line (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines i6]] \
    [list 0 [list {the form is up 1} $NOR1] [list {xschem select_at <place>} {# form opened: xschem create_instance} {xschem delete}]]

  # the xschem that wrote the log gives it again itself (a copy of its file): the form
  # remembers the cell it had
  set r [child i7 1 "xschem create_instance\nupdate\nciform::set_lcv colib blk symbol\nupdate\nhover_at 640 -260\nclick_at 640 -260\nciform::after_drop 1\nupdate\nhover_at 700 -100\nciform::canvas_escape\nupdate\nfile copy \[xschem get actionlog_filename\] \[file join \$d own.log\]\nset from \[file join \$d own.log\]\nset a \[again\]\nupdate\nrep \"door \$a ; a symbol is on the pointer \[expr {(\[xschem get ui_state\] & 8192) != 0}\], forms {\[forms\]}, devices \[xschem get instances\]\"\ncatch {ciform::canvas_escape}\nleave"]
  check "T2329-I7 THE XSCHEM THAT WROTE THE LOG GIVES IT AGAIN ITSELF (a symbol picked in the form and put down, Escape; then a copy of its own log through the door's runner): no symbol stays on the pointer and no form is up (the form came up again with the cell it remembered and took that symbol in hand) (status; the report)" \
    [list [lindex $r 0] [lindex $r 1]] \
    [list 0 [list {door raised 0 answer {1} stood at {} ; a symbol is on the pointer 0, forms {}, devices 5}]]

  # ── the keyboard at the end of a replay: a log given again from the sheet, the wait past
  #    the last late hand-back, then a real key ──
  set WIRE {xschem wire 0 300 100 300}
  wfile [file join $scratch k_lm.log] "xschem library_manager\n$WIRE"
  wfile [file join $scratch k_view.log] "xschem select instance x1\nxschem view_prop\n$WIRE"
  wfile [file join $scratch k_tcl.log] "tclcmd\n$WIRE"
  wfile [file join $scratch k_stop.log] "xschem library_manager\nerror {a line that raises}\n$WIRE"
  wfile [file join $scratch k_last.log] "$WIRE\nxschem library_manager"
  wfile [file join $scratch k_text.log] "$WIRE\nxschem place_text"
  wfile [file join $scratch k_grab.log] "$WIRE\ntoplevel .gg\ntkwait visibility .gg\ngrab .gg\nfocus -force .gg"
  wfile [file join $scratch k_gone.log] "$WIRE\ndestroy .libmgr"
  wfile [file join $scratch k_inner.log] $WIRE
  set KSTD "ownbench\nrep \"real keys \[rk_ok\] ; at the start the keyboard is in {\[kb\]}\"\nrep \"\[kbrun\] ; started from {\$::kb0}\"\nrep \"\[kbend\]\"\nrep \"\[wkey\] ; wires \[xschem get wires\] ; errors {\$::bgerrs} ; asked with -force \$::kbforced\"\nleave"
  proc kexp {win {wires 1} {ans {raised 0 answer {1}}}} {
    return [list "$ans ; started from {.drw}" "keyboard {.drw} ; windows up {$win} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" "a real key w reached the sheet 1 ; wires $wires ; errors {} ; asked with -force 0"]
  }
  proc krep {r} { set o [lrange [lindex $r 1] 1 end] ; regsub {hand-backs that moved it [1-9][0-9]*} [lindex $o 1] {hand-backs that moved it 1} x ; return [lreplace $o 1 1 $x] }
  foreach {n tag logname what win} {
    K1 k1 k_lm.log {the Library Manager's opening and a wire} .libmgr
    K2 k2 k_view.log {the opening of `View data` (the window manager gives it the keyboard when it is mapped) and a wire} .view2
    K3 k3 k_tcl.log {the opening of `Execute TCL command` and a wire} .tclcmd
    K5 k5 k_last.log {a wire and, as its LAST line, the Library Manager's opening} .libmgr
  } {
    set r [child $tag 1 $KSTD [file join $scratch $logname]]
    check "T2329-$n A LOG GIVEN AGAIN FROM THE SHEET THAT HOLDS $what: the window is up after the replay, THE KEYBOARD IS BACK IN THE SHEET and a real key `w` reaches the sheet (it went into that window); no timer of the hand-back is left, the session log gained no line from it (status; the door's answer and where it was started from; where the keyboard is past the last late hand-back; the real key)" \
      [list [lindex $r 0] [krep $r]] [list 0 [kexp $win]]
  }
  set r [child k4 1 $KSTD [file join $scratch k_stop.log]]
  check "T2329-K4 A REPLAY THAT STOPS AT A LINE (the Library Manager's opening, then a line that raises): the keyboard is back in the sheet too (status; the report)" \
    [list [lindex $r 0] [krep $r]] [list 0 [kexp .libmgr 0 {raised 0 answer {0}}]]

  # a form that waits keeps the keyboard while it waits
  set r [child k6 1 "after 900 {\n  rep \"while the form of the log's last line waits: it is up \[expr {\[titled {Enter text}\] ne {}}\], the keyboard is in it \[string match \[titled {Enter text}\]* \[kb\]\], the hand-back was called \$::kbcalls times\"\n  catch {destroy \[titled {Enter text}\]}\n}\n$KSTD" [file join $scratch k_text.log]]
  set o [lindex $r 1]
  check "T2329-K6 (guard) A LOG WHOSE LAST LINE LEAVES A FORM WAITING (`xschem place_text`): the form keeps the keyboard while it waits (the run has not ended: nothing is handed back yet); once it is closed the keyboard is in the sheet and a real key `w` reaches it (status; while it waits; the door's answer; where the keyboard is at the end; the real key)" \
    [list [lindex $r 0] [lindex $o 1] [lindex $o 2] [regsub {hand-backs that moved it [0-9]+} [lindex $o 3] {hand-backs that moved it N}] [lindex $o 4]] \
    [list 0 {while the form of the log's last line waits: it is up 1, the keyboard is in it 1, the hand-back was called 0 times} {raised 0 answer {1} ; started from {.drw}} "keyboard {.drw} ; windows up {} ; hand-backs that moved it N ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key w reached the sheet 1 ; wires 1 ; errors {} ; asked with -force 0}]

  # a typed start gives the keyboard back to the Command window's line
  set r [child k7 1 "ownbench\nxschem library_manager\nupdate\ncatch {destroy .libmgr}\nupdate\nciw_type \"replay_action_log_run \$from\"\nset n1 \[file size \[xschem get actionlog_filename\]\]\nrep \"\[kbend\]\"\nleave" [file join $scratch k_lm.log]]
  check "T2329-K7 THE REPLAY TYPED IN THE COMMAND WINDOW: the keyboard is back in the Command window's line, where it was typed, and the Library Manager is up (status; the report)" \
    [list [lindex $r 0] [regsub {hand-backs that moved it [1-9][0-9]*} [last $r] {hand-backs that moved it 1}]] \
    [list 0 "keyboard {.ciw.c.e} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end"]

  # a replay that is a line of another replay: the run around it hands back, once
  set r [child k8a 1 "ciw_type \"replay_action_log_run \$from\"\nupdate\nrep \"wires \[xschem get wires\]\"\nleave" [file join $scratch k_inner.log]]
  set r2 [child k8b 0 "set ::kbcalls 0\nrep \"\[kbrun\] ; the hand-back was called \$::kbcalls times ; wires \[xschem get wires\]\"\nleave" [logfile k8a]]
  check "T2329-K8 A REPLAY THAT IS A LINE OF ANOTHER REPLAY (a session that typed the door; its log given again): the inner run hands nothing back, the run around it does, once (status of both; the session's wires; the door's line in the session's log; the report)" \
    [list [lindex $r 0] [lindex $r2 0] [last $r] [llength [lsearch -all -glob [loglines k8a] {replay_action_log_run *}]] [last $r2]] \
    [list 0 0 {wires 1} 1 {raised 0 answer {1} ; the hand-back was called 1 times ; wires 1}]

  # the late hand-backs never rob the designer
  set CIWXY "raise .ciw ; update ; pause 300\nset cx \[expr {\[winfo rootx .ciw.c.e\] + \[winfo width .ciw.c.e\] / 2}\] ; set cy \[expr {\[winfo rooty .ciw.c.e\] + \[winfo height .ciw.c.e\] / 2}\]\n"
  set r [child k9 1 "ownbench\n${CIWXY}rep \"\[kbrun\] ; at the run's end the keyboard is in {\[kb\]}\"\nafter 200 \[list rk m:\$cx,\$cy b:1\]\nrep \"\[kbend\]\"\nrk k:comma ; pause 250\nrep \"a real key `,` typed then went into the Command window's line: \[string match *,* \[.ciw.c.e get 1.0 end\]\]\"\nleave" [file join $scratch k_lm.log]]
  check "T2329-K9 A REAL CLICK INTO ANOTHER WINDOW OF XSCHEM 200 ms AFTER THE RUN'S END (the Command window's line) KEEPS THE KEYBOARD THERE: the late hand-backs stand down when a key, a button or a move of the designer came since the run's end, and a key typed then goes where the designer clicked (status; the report)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [regsub {hand-backs that moved it [1-9][0-9]*} [lindex [lindex $r 1] 1] {hand-backs that moved it 1}] [last $r]] \
    [list 0 {raised 0 answer {1} ; at the run's end the keyboard is in {.drw}} "keyboard {.ciw.c.e} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key `,` typed then went into the Command window's line: 1}]
  set r [child k10 1 "ownbench\n${CIWXY}rep \"\[kbrun\] ; at the run's end the keyboard is in {\[kb\]}\"\nafter 200 {focus -force .ciw.c.e}\nrep \"\[kbend\]\"\nleave" [file join $scratch k_lm.log]]
  check "T2329-K10 THE KEYBOARD MOVED TO ANOTHER WINDOW 200 ms AFTER THE RUN'S END WITH NO KEY, BUTTON OR MOVE OF THE DESIGNER (a script's `focus`, as a window manager gives the keyboard to a window it maps late): a late hand-back brings it back to the sheet (status; the report)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [regsub {hand-backs that moved it [1-9][0-9]*} [last $r] {hand-backs that moved it N}]] \
    [list 0 {raised 0 answer {1} ; at the run's end the keyboard is in {.drw}} "keyboard {.drw} ; windows up {.libmgr} ; hand-backs that moved it N ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end"]

  # nothing while a grab stands; nothing for a window that is gone; nothing taken from another program
  set r [child k11 1 "ownbench\nrep \"\[kbrun\]\"\nrep \"\[kbend\]\"\ncatch {grab release .gg}\nleave" [file join $scratch k_grab.log]]
  check "T2329-K11 A WINDOW HOLDS THE GRAB AT THE RUN'S END (the log's last lines make one): nothing is handed back while it stands: the keyboard is in that window past the last late hand-back (status; the report)" \
    [list [lindex $r 0] [lindex $r 1]] \
    [list 0 [list {raised 0 answer {1}} "keyboard {.gg} ; windows up {.gg} ; hand-backs that moved it 0 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end"]]
  set r [child k12 1 "ownbench\nxschem library_manager\nupdate ; pause 400\nfocus -force .libmgr.pw.lib.lb ; update ; pause 300\nset home \[kb\]\nset rc \[catch {replay_action_log_run \$from} a\]\nset ::n1 \[file size \[xschem get actionlog_filename\]\]\nrep \"started from the Library Manager's list \[expr {\$home eq {.libmgr.pw.lib.lb}}\] ; raised \$rc answer {\$a}\"\nrep \"\[kbend\] ; errors {\$::bgerrs}\"\nleave" [file join $scratch k_gone.log]]
  check "T2329-K12 THE WINDOW THE REPLAY WAS STARTED FROM IS GONE AT ITS END (started with the keyboard in the Library Manager's list; the log's last line closes that window): the hand-back does nothing, no timer is left and nothing raises (status; the report)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [regsub {^keyboard \{[^\}]*\} ; } [last $r] {}]] \
    [list 0 {started from the Library Manager's list 1 ; raised 0 answer {1}} "windows up {} ; hand-backs that moved it 0 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end ; errors {}"]
  if {[auto_execok wish] eq {}} {
    puts "skip: T2329-K13 the keyboard in another program when the replay is started (no `wish` here to be that program)"
  } else {
    set r [child k13 1 "ownbench\nset p \[open {|wish} w+\] ; fconfigure \$p -buffering line\nputs \$p {wm title . {another program} ; wm geometry . 200x100+40+40 ; update ; after 300 ; focus -force . ; update ; puts ready ; flush stdout}\ngets \$p line\npause 500\nset home \[kb\]\nset rc \[catch {replay_action_log_run \$from} a\]\nset ::n1 \[file size \[xschem get actionlog_filename\]\]\nrep \"another program holds the keyboard when the replay is started: xschem's own answer is {\$home} ; raised \$rc answer {\$a}\"\nrep \"\[kbend\]\"\ncatch {puts \$p exit} ; catch {close \$p}\nleave" [file join $scratch k_lm.log]]
    check "T2329-K13 THE KEYBOARD IS IN ANOTHER PROGRAM WHEN THE REPLAY IS STARTED: the hand-back does nothing at all: it moves no keyboard and leaves no timer (status; the report)" \
      [list [lindex $r 0] [lindex [lindex $r 1] 0] [regsub {^keyboard \{[^\}]*\} ; } [last $r] {}]] \
      [list 0 {another program holds the keyboard when the replay is started: xschem's own answer is {} ; raised 0 answer {1}} "windows up {.libmgr} ; hand-backs that moved it 0 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end"]
  }

  # ── tabs share one canvas: the sheet in front has no window of its own ──
  wfile [file join $scratch k_view2.log] "xschem select instance R1\nxschem view_prop\n$WIRE"
  wfile [file join $scratch k_tab.log] "xschem new_schematic create {} [file join $FX blk.sch]\nxschem library_manager\n$WIRE"
  wfile [file join $scratch k_win.log] "xschem select instance x1\nhi_descend_newwin x1 {schematic schematic [file join $FX blk.sch]} window 1 edit\nxschem library_manager\n$WIRE"
  set KREST "rep \"\[kbrun\] ; started from {\$::kb0}\"\nrep \"\[kbend\]\"\nrep \"\[wkey\] ; the sheet in front \[file tail \[xschem get schname\]\] in \[xschem get current_win_path\], a window of that name is there \[winfo exists \[xschem get current_win_path\]\]\"\nleave"
  set TAB2 "ownbench\nxschem new_schematic create {} \[file join \$fx blk.sch\]\nupdate ; pause 300\n"
  foreach {n tag pre logname what exp} [list \
    K14 k14 $TAB2 k_lm.log {A SECOND TAB IN FRONT, a log with the Library Manager's opening} \
      [list {raised 0 answer {1} ; started from {.drw}} "keyboard {.drw} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key w reached the sheet 1 ; the sheet in front blk.sch in .x1.drw, a window of that name is there 0}] \
    K15 k15 $TAB2 k_view2.log {A SECOND TAB IN FRONT, a log with the opening of `View data`} \
      [list {raised 0 answer {1} ; started from {.drw}} "keyboard {.drw} ; windows up {.view2} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key w reached the sheet 1 ; the sheet in front blk.sch in .x1.drw, a window of that name is there 0}] \
    K16 k16 "ownbench\n" k_tab.log {A LOG THAT MAKES THE TAB ITSELF and then opens the Library Manager} \
      [list {raised 0 answer {1} ; started from {.drw}} "keyboard {.drw} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key w reached the sheet 1 ; the sheet in front blk.sch in .x1.drw, a window of that name is there 0}] \
    K17 k17 "ownbench\n" k_win.log {(guard) A LOG THAT ENDS IN A WINDOW OF ITS OWN (the block opened in a new window, then the Library Manager): the keyboard goes to THAT window's sheet, not to the one the run was started from} \
      [list {raised 0 answer {1} ; started from {.drw}} "keyboard {.x1.drw} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key w reached the sheet 1 ; the sheet in front blk.sch in .x1.drw, a window of that name is there 1}] \
    K18 k18 "ownbench\nset ::tabbed_interface 0\nxschem new_schematic create {} \[file join \$fx blk.sch\]\nupdate ; pause 300\n" k_lm.log {(guard) TABS OFF, A SECOND WINDOW IN FRONT, a log with the Library Manager's opening: the keyboard is back in that window's own canvas} \
      [list {raised 0 answer {1} ; started from {.x1.drw}} "keyboard {.x1.drw} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key w reached the sheet 1 ; the sheet in front blk.sch in .x1.drw, a window of that name is there 1}] \
  ] {
    set r [child $tag 1 "$pre$KREST" [file join $scratch $logname]]
    check "T2329-$n $what: THE KEYBOARD IS BACK IN THE SHEET IN FRONT and a real key `w` reaches it (the tabs share one canvas, and the sheet in front has no window of its own there) (status; the door's answer and where it was started from; where the keyboard is past the last late hand-back; the real key and the sheet in front)" \
      [list [lindex $r 0] [lreplace [lindex $r 1] 1 1 [regsub {hand-backs that moved it [1-9][0-9]*} [lindex [lindex $r 1] 1] {hand-backs that moved it 1}]]] [list 0 $exp]
  }

  # ── the designer at work elsewhere during a long run: nothing is handed back ──
  wfile [file join $scratch k_long.log] "xschem library_manager\nafter 1500\n$WIRE"
  if {[auto_execok wish] eq {}} {
    puts "skip: T2329-K19 real keys typed into another program during a long replay (no `wish` here to be that program)"
  } else {
    set r [child k19 1 "ownbench\nother_open\nfocus -force .drw ; update ; pause 300\nset s0 \$::enable_stretch\nexec python3 \$::RK \$::env(DISPLAY) run w:400 m:150,90 b:1 w:300 k:x w:1300 k:y &\nset rc \[catch {replay_action_log_run \$from} a\]\nset ::n1 \[file size \[xschem get actionlog_filename\]\]\nrep \"raised \$rc answer {\$a}\"\nrep \"\[kbend\]\"\nrep \"the other program got the key typed there \[string match {got x*} \[other_got\]\] ; the setting the key `y` switches on a sheet is as it was \[expr {\$::enable_stretch eq \$s0}\]\"\nleave" [file join $scratch k_long.log]]
    check "T2329-K19 A REPLAY THAT RUNS A SECOND AND A HALF, AND DURING IT A REAL CLICK INTO ANOTHER PROGRAM AND A REAL KEY THERE, one more key after the run's end: NOTHING IS HANDED BACK (the designer was at work elsewhere): the keyboard stays where the log's window took it, no key lands on the sheet, no setting changes, the session log gains no line (status; the report)" \
      [list [lindex $r 0] [lindex $r 1]] \
      [list 0 [list {raised 0 answer {1}} "keyboard {.libmgr.pw.lib.lb} ; windows up {.libmgr} ; hand-backs that moved it 0 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {the other program got the key typed there 1 ; the setting the key `y` switches on a sheet is as it was 1}]]
  }

  # ── an input that comes before the file's lines run is no work done elsewhere ──
  set r [child k20 1 "ownbench\nciw_type {xschem wire 0 200 100 200} ; update\nproc ::ask_save {args} { incr ::sboxes ; pause 500 ; rk m:300,300 ; return yes }\nxschem library_manager\nupdate\ncatch {destroy .libmgr}\nupdate\nciw_type \"replay_action_log_run \$from\"\nset n1 \[file size \[xschem get actionlog_filename\]\]\nrep \"the door asked its question over unsaved work \$::sboxes time(s) ; \[kbend\]\"\nleave" [file join $scratch k_lm.log]]
  check "T2329-K20 THE REPLAY TYPED OVER UNSAVED WORK, THE DOOR'S QUESTION ANSWERED BY A STAND-IN (no box is made: the stand-in waits half a second, moves the real pointer and answers `yes`): an input that came before the file's lines began to run is no work done elsewhere during the run: the keyboard is handed back to the Command window's line (the box itself is the next row's) (status; the report)" \
    [list [lindex $r 0] [regsub {hand-backs that moved it [1-9][0-9]*} [last $r] {hand-backs that moved it 1}]] \
    [list 0 "the door asked its question over unsaved work 1 time(s) ; keyboard {.ciw.c.e} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end"]

  # ── the same question in its own box, answered by a real click ──
  set r [child k21 1 "ownbench\nciw_type {xschem wire 0 200 100 200} ; update\nrename ::ask_save {} ; rename ::ask_save_child ::ask_save\nproc ::tk_getOpenFile {args} { return \$::from }\nfocus -force .drw ; update ; rk m:400,300 ; pause 300\nset ::kb0 \[kb\] ; set ::boxup 0 ; set ::kbat ?\nproc replay_kb_back {args} { set ::kbat \[kb\] ; replay_kb_back_real {*}\$args }\nafter 1500 {set ::boxup \[winfo exists .dialog.f1.b1\] ; catch {exec python3 \$::RK \$::env(DISPLAY) run w:500 m:\[expr {\[winfo rootx .dialog.f1.b1\] + \[winfo width .dialog.f1.b1\] / 2}\],\[expr {\[winfo rooty .dialog.f1.b1\] + \[winfo height .dialog.f1.b1\] / 2}\] b:1 &}}\nset p \[bar_pick tools {Replay action log...}\]\nset ::n1 \[file size \[xschem get actionlog_filename\]\]\nrep \"started from {\$::kb0} ; the entry was there \$p ; the box stood when the click came \$::boxup ; at the run's end the editor says the keyboard is in {\$::kbat}\"\nrep \"\[kbend\]\"\nrep \"\[wkey\]\"\nleave" [file join $scratch k_lm.log]]
  check "T2329-K21 THE MENU'S DOOR OVER UNSAVED WORK, ITS QUESTION IN ITS OWN BOX, ANSWERED BY A REAL CLICK ON `Yes` TWO SECONDS LATER: the keyboard is back in the sheet and a real key `w`, typed with no click before it, reaches the sheet (when the box goes the editor cannot say for a moment where the keyboard is: the hand-back stopped there and the Library Manager kept it) (status; where it was started from and the box; where the keyboard is past the last late hand-back; the real key)" \
    [list [lindex $r 0] [lreplace [lindex $r 1] 1 1 [regsub {hand-backs that moved it [1-9][0-9]*} [lindex [lindex $r 1] 1] {hand-backs that moved it 1}]]] \
    [list 0 [list {started from {.drw} ; the entry was there 1 ; the box stood when the click came 1 ; at the run's end the editor says the keyboard is in {}} "keyboard {.drw} ; windows up {.libmgr} ; hand-backs that moved it 1 ; its timers still waiting 0 ; the log grew by 0 bytes since the run's end" {a real key w reached the sheet 1}]]

  # ── the other roads on which the form does nothing ──
  set HAND {in hand [expr {[xschem get ui_state] & ~8}]}
  set DTAIL [list {xschem select_at <place>} {# declined: hi_descend} {xschem delete}]
  set DTAIL0 [list {xschem select_at <place>} {xschem delete}]
  set WL {xschem wire 0 300 100 300}
  foreach {n tag what body said lines} [list \
    D16 road16 {A FULL HOUSE (the bench and nineteen tabs): `New tab` then `OK`, refused} {
for {set i 0} {$i < 19} {incr i} { tab_add_by_hand ; update }
ciw_type {xschem new_schematic switch .drw} ; update
click_at 500 0
form_answer new_tab
set p [bar_pick edit {Push schematic}]
rep "the house is full [hi_descend_house_full]: the entry was there $p, the form came $::formcame, level [xschem get currsch], selected {[selx]}"
delete_key
} {the house is full 1: the entry was there 1, the form came 1, level 0, selected {x1}} $DTAIL \
    D17 road17 {THE BENCH EDITED AND ITS AUTOSAVE FILE'S NAME TAKEN BY A FOLDER: `New tab` then `OK`, refused} {
file mkdir [file join $fx tbb~.sch]
set ::autosave_backup 1
ciw_type {xschem wire 0 300 100 300} ; update
click_at 500 0
form_answer new_tab
set p [bar_pick edit {Push schematic}]
rep "the entry was there $p, the form came $::formcame, level [xschem get currsch], places [llength [xschem windows]], selected {[selx]}"
delete_key
set ::autosave_backup 0
catch {file delete [file join $fx tbb~.sch]}
} {the entry was there 1, the form came 1, level 0, places 1, selected {x1}} [linsert $DTAIL 0 $WL] \
    D18 road18 {THE KEY Escape IN THE FORM} {
click_at 500 0
after 500 { if {[winfo exists .hi_descend]} { incr ::formcame ; focus -force .hi_descend ; update ; event generate .hi_descend <Key-Escape> } }
set p [bar_pick edit {Push schematic}]
rep "the entry was there $p, the form came $::formcame, level [xschem get currsch], selected {[selx]}"
delete_key
} {the entry was there 1, the form came 1, level 0, selected {x1}} $DTAIL \
    D19 road19 {THE FORM'S WINDOW CLOSED} {
click_at 500 0
after 500 { if {[winfo exists .hi_descend]} { incr ::formcame ; destroy .hi_descend } }
set p [bar_pick edit {Push schematic}]
rep "the entry was there $p, the form came $::formcame, level [xschem get currsch], selected {[selx]}"
delete_key
} {the entry was there 1, the form came 1, level 0, selected {x1}} $DTAIL \
    D20 road20 {`hi_descend ; xschem wire 0 300 100 300` TYPED ON ONE LINE, `Cancel`: the comment, then the wire as a line of its own} {
click_at 500 0
form_answer cancel
ciw_type {hi_descend ; xschem wire 0 300 100 300}
rep "the form came $::formcame, wires [wl], selected {[selx]}"
focus -force .drw ; update
delete_key
} {the form came 1, wires {0 300 100 300}, selected {x1}} [linsert $DTAIL 2 $WL] \
    D21 road21 {`xschem wire 0 300 100 300 ; hi_descend` TYPED ON ONE LINE, `Cancel`: the wire's line, then the comment} {
click_at 500 0
form_answer cancel
ciw_type {xschem wire 0 300 100 300 ; hi_descend}
rep "the form came $::formcame, wires [wl], selected {[selx]}"
focus -force .drw ; update
delete_key
} {the form came 1, wires {0 300 100 300}, selected {x1}} [linsert $DTAIL 1 $WL] \
  ] {
    set r [child $tag 1 "$body$SESS"]
    set r2 [child ${tag}b 0 $AGAIN [logfile $tag]]
    set l [loglines $tag]
    check "T2329-$n $what, then the Delete key: the log holds the comment `# declined: hi_descend` and no live line of the form, and THAT LOG GIVEN AGAIN in a fresh xschem stands at no form and ends as the session did (status of both; the report; the log's last lines; a live line of the form in the log; the door's answer; its end against the session's)" \
      [list [lindex $r 0] [lindex $r2 0] [lindex [lindex $r 1] 0] [lrange $l end-[expr {[llength $lines] - 1}] end] [lsearch -all -inline -regexp $l {(^|; )hi_descend( ;|$)}] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
      [list 0 0 $said $lines {} {door raised 0 answer {1} stood at {}} 1]
  }

  # ── Edit > `Push schematic` where the selection holds no block: the pick it arms ──
  set ESC "xschem callback .drw 2 50 50 65307 0 0 0 ; update\n"
  foreach {n tag what body said lines same} [list \
    P1 p1 {NOTHING SELECTED: Edit > `Push schematic` arms the pick; the block clicked, `Cancel` in the form, a resistor clicked, the Delete key} "
set p \[bar_pick edit {Push schematic}\]
rep \"the entry was there \$p, $HAND\"
form_answer cancel
click_at 500 0
pause 900
rep \"the form came \$::formcame, $HAND, selected {\[selx\]}\"
click_at 200 0
delete_key
" {{the entry was there 1, in hand 65536} {the form came 1, in hand 0, selected {}}} [list {xschem select_at <place>} {xschem delete}] 1 \
    P2 p2 {NOTHING SELECTED: the pick, the block clicked, `OK` with `Current window`, a wire typed} "
set p \[bar_pick edit {Push schematic}\]
rep \"the entry was there \$p, $HAND\"
form_answer current
click_at 500 0
pause 900
rep \"the form came \$::formcame, level \[xschem get currsch\], $HAND\"
ciw_type {xschem wire 0 0 70 0}
" {{the entry was there 1, in hand 65536} {the form came 1, level 1, in hand 0}} [list {xschem descend -inst x1 1 -mode edit} {xschem wire 0 0 70 0}] 1 \
    P3 p3 {NOTHING SELECTED: the pick, the key Escape, the block clicked, the Delete key} "
set p \[bar_pick edit {Push schematic}\]
rep \"the entry was there \$p, $HAND\"
${ESC}rep \"after Escape $HAND\"
click_at 500 0
delete_key
" {{the entry was there 1, in hand 65536} {after Escape in hand 0}} $DTAIL0 1 \
    P4 p4 {A WIRE SELECTED (a selection that holds no block): the pick is armed too; the Delete key takes the wire, Escape ends the pick} "
ciw_type {xschem wire 0 300 100 300} ; update
click_at 50 300
set p \[bar_pick edit {Push schematic}\]
rep \"the entry was there \$p, the form came \$::formcame, $HAND, selected {\[selx\]}, wires {\[wl\]}\"
delete_key
rep \"after the Delete key: wires {\[wl\]}, $HAND\"
${ESC}" {{the entry was there 1, the form came 0, in hand 65536, selected {{wire 0 1}}, wires {{0 300 100 300}}} {after the Delete key: wires {}, in hand 65536}} [list $WL {xschem select_at <place>} {xschem delete}] 1 \
    P5 p5 {(a limit, as it is) THE SESSION ENDS WITH THE PICK ARMED: no line of the press is in the log, so the log given again ends with nothing in hand} "
ciw_type {xschem wire 0 300 100 300} ; update
set p \[bar_pick edit {Push schematic}\]
rep \"the entry was there \$p, $HAND\"
" {{the entry was there 1, in hand 65536}} [list $WL] 0 \
    P6 p6 {(guard) THE BLOCK SELECTED, `OK` with `Current window`, a wire typed: the lines of before} "
click_at 500 0
form_answer current
set p \[bar_pick edit {Push schematic}\]
rep \"the form came \$::formcame, level \[xschem get currsch\], $HAND\"
ciw_type {xschem wire 0 0 70 0}
" {{the form came 1, level 1, in hand 0}} [list {xschem select_at <place>} {xschem unselect_all} {xschem descend -inst x1 1 -mode edit} {xschem wire 0 0 70 0}] 1 \
  ] {
    set r [child $tag 1 "$body$SESS"]
    set r2 [child ${tag}b 0 $AGAIN [logfile $tag]]
    check "T2329-$n $what: THE PICK OF THE ENTRY WRITES NO LINE (it was the live line `hi_descend`, which given again armed a pick nobody ends); what the pick leads to has its own line (status of both; the report; the log's lines; the door's answer; its end is the session's)" \
      [list [lindex $r 0] [lindex $r2 0] [lrange [lindex $r 1] 0 end-1] [loglines $tag] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
      [list 0 0 $said $lines {door raised 0 answer {1} stood at {}} $same]
  }
} err]} {
  puts "FAIL: T2329 raised: $err : FAIL" ; incr fail
}

# (with A2329_WHY set) sessions run for their lines alone, no check: what the log holds and
# what that log given again does, for the roads this issue's Limits name
if {$GUI && [info exists ::env(A2329_WHY)] && $::env(A2329_WHY) ne {}} {
  catch {
    set ARM "xschem create_instance\nupdate\nciform::set_lcv colib blk symbol\nupdate\nhover_at 640 -260\n"
    why "#### a symbol left on the pointer at the session's end, and that log given again"
    child w1 1 "${ARM}rep \"session \[stands\]\"\nleave"
    child w2 0 $AGAIN [logfile w1]
    why "#### a symbol picked in the form and given up by Escape, and that log given again"
    child w3 1 "${ARM}ciform::canvas_escape\n$SESS"
    child w4 0 $AGAIN [logfile w3]
    why "#### Edit > Push schematic with nothing selected (a pick is armed), the block clicked, Cancel in the form, Delete; given again"
    child w5 1 "set p \[bar_pick edit {Push schematic}\]\nrep \"armed: in hand \[expr {\[xschem get ui_state\] & ~8}\]\"\nform_answer cancel 900\nclick_at 500 0\npause 1800\nrep \"the form came \$::formcame, selected {\[selx\]}\"\nclick_at 200 0\ndelete_key\n$SESS"
    child w6 0 $AGAIN [logfile w5]
    why "#### `xschem create_instance` typed in the Command window, the form closed, Delete"
    child w7 1 "click_at 200 0\nciw_type {xschem create_instance}\nupdate\nciform::canvas_escape\nupdate\nfocus -force .drw ; update\ndelete_key\n$SESS"
    why "#### `xschem library_manager`, and that log given again"
    child w8 1 "xschem library_manager\nupdate\nrep \"session \[stands\]\"\nleave"
    child w9 0 $AGAIN [logfile w8]
    why "#### a line typed in the Command window while the Descend form waits (by a script: the form holds the pointer and the keys), then Cancel, Delete; given again"
    child w10 1 "click_at 500 0\nafter 400 {\n  ciw_type {xschem wire 0 0 50 0}\n  rep \"typed while {\[forms\]} waits: wires \[xschem get wires\]\"\n  after 300 {catch {.hi_descend.b.cancel invoke}}\n}\nset p \[bar_pick edit {Push schematic}\]\nfocus -force .drw ; update\ndelete_key\nrep \"wires \[xschem get wires\]\"\n$SESS"
    child w11 0 "set a \[again\]\nrep \"door \$a wires \[xschem get wires\]\"\nrep \"session \[stands\]\"\nleave" [logfile w10]
  } e
  why "#### the sessions for their lines alone ended: $e"
}

# nothing of this suite is left behind: no second xschem's undo folder, no autosave file
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
if {!$GUI && ![llength $::children]} {
  puts "skip: T2329-Z nothing left behind by the second xschems (none was started: no display)"
} else {
  check "T2329-Z nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheets, and the fixture's files are what this suite wrote" $left {}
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
