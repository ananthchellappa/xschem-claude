# test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363.tcl -- issue 2363: A REPLAY GOES
# ON AT A TAB OR WINDOW WHOSE INTERNAL NAME IS SHIFTED.
#
# Tabs and windows are named by their place (`.x1.drw`, `.x2.drw`, in the order they are made).
# A Waveforms window takes a place and no line of the session log opens it (a replay starts no
# simulation), so a schematic tab or window made after it is `.x2.drw` in the session and
# `.x1.drw` in the fresh xschem the log is given to. The replay stopped at that window's line
# (issue 2358). Now THE LOG SAYS WHICH NAME A NEW TAB OR WINDOW GOT: in an xschem where a
# Waveforms window took a place, the line of a door that made a tab or window is followed by
# `xschem new_schematic made <name>` (log_front_due(), log_made_write(), src/util.c). THE
# REPLAY KEEPS THE SESSION'S NAME BESIDE THE NAME HERE (replay_made_line, replay_name_line,
# src/xschem.tcl): an entry is made only where the line right before the `made` line made
# exactly one tab or window here, and it holds the name the engine gave that one. Every later
# line that names that place (a window's line, a line of the place alone, a close, `detach`)
# is carried to the window the entry names; its sheet is still compared, and the replay stops
# with one sentence where the entry's window shows another sheet, where the name was closed,
# where the line before a `made` line made nothing here and the name is used later, and where
# a name the log never named as made is the name of an entry's window here. A name with no
# entry goes as it did (issue 2358). A session that never had a Waveforms window writes its
# log as it did, and a log with no `made` line is given again as it was.
# A LOG THAT GIVES ANOTHER LOG AGAIN (the replay door's own line `replay_action_log_run <file>
# <bytes> <checksum>`) runs that file inside its own replay: THE NAMES ARE KEPT FOR EACH FILE
# UNDER WAY. A line looks in the names of its own file alone, a file's names end with it, and
# a line of an inner log that names a name the outer log holds (or a name that here is a tab
# the outer log made) stops the inner log. A tab made while an inner log runs counts for the
# door's line of the outer log too: a real session writes the name after the door's line
# (rows `XN`, `NA` to `NG`, `NE1`, `NE2`).
#
# Every row but the last two is a SECOND XSCHEM (a fresh one) with a session log of its own,
# on the display: without a display the rows print a `skip:` line. The sessions are driven by
# REAL keys and a REAL pointer (the X server's own: tests/headless/real_keys.py) with the tabs
# on and the Cadence key file sourced; a log is given again in one more fresh xschem, on the
# files as they were, through the door's own runner (replay_action_log_run). No sheet of the
# tree is saved: the sheets are files written into this suite's scratch folder.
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
set scratch [test_scratch replay_name_shifted_2363]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

# THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. A suite shares its home and its
# display with the suites started after it: window places left in the home, and a pointer
# left over a place where the next suite's window comes up, change what that suite sees.
# So: every second xschem of this suite has a HOME OF ITS OWN inside its own folder (`child`);
# this suite's own xschem keeps no window places (`store_geom` below: the one file its own
# windows would write into the home, at their close and at the suite's end); and at its end
# the suite puts the pointer back where it found it (its second xschems move the real one).
# Nothing is put back into the home and nothing is deleted there: nothing is written.
# `home_snap`: every file under the home, {name size hash}, this suite's scratch folder apart;
# `home_diff`: what differs between two of them, by name (+ made, - gone, ~ changed).
# The listing is taken of a TEST home only (the harness's throwaway, or the folder a person
# named for it): run by hand with a person's own home, this suite does not walk that home,
# and its row says `skip:`.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::scratch [file normalize $p]] == 0} continue
      # The regression's own record is not this suite's: in a whole run on two lanes the display lane
      # appends to it, at the top of this home, while the suites of the other lane run (proc
      # t1_lane_spawn, tests/run_regression.tcl). Only that one file is left out of the listing.
      if {$d eq $home && [file tail $p] eq {lane.display}} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch {set h [format %08x [zlib crc32 [rbin $p]]]}
      set z - ; catch {set z [file size $p]}
      lappend o [list $n $z $h]
    }
  }
  return [lsort $o]
}
proc home_diff {a b} {
  set o {}
  foreach e $a { set was([lindex $e 0]) $e }
  foreach e $b {
    set n [lindex $e 0]
    if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
    unset -nocomplain was($n)
  }
  foreach n [lsort [array names was]] { lappend o [list - $n] }
  return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}
# (O2363_WHY=<a file> in the environment: every child's status, report and log are added to it)
proc why {s} {
  if {![info exists ::env(O2363_WHY)] || $::env(O2363_WHY) eq {}} { return }
  set f [open $::env(O2363_WHY) a] ; puts $f $s ; close $f
}

# THE FIXTURE of a pair, in the pair's own folder: tb.sch (a resistor R1), t2.sch (R2).
# `fixture` writes every file as it was (over what a session left); nothing is deleted.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fixture {pair} {
  set fx [file join $::scratch $pair files] ; file mkdir $fx
  wfile [file join $fx tb.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
  wfile [file join $fx t2.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
  wfile [file join $fx t3.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
  # t4.sch holds one block (x1) with a sheet of its own (blk.sch) to descend into
  wfile [file join $fx t4.sch] "$::head\nC {colib/blk} 200 0 0 0 {name=x1}"
  wfile [file join $fx blk.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R9 value=9k}"
  wfile [file join $fx blk.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 -10 20 -10 {}\nL 4 -20 10 20 10 {}\nL 4 -20 -10 -20 10 {}\nL 4 20 -10 20 10 {}"
  set f [open [file join $fx library.defs] w]
  puts $f "DEFINE devices [file join $::repo xschem_libs_newsym devices]"
  puts $f "DEFINE colib $fx"
  close $f
  return $fx
}
# the wires and the devices in each file of a pair's folder, as the disk holds them
proc disk {pair} {
  set o {}
  foreach n {tb t2} {
    set t [rbin [file join $::scratch $pair files $n.sch]]
    lappend o $n:[regexp -all -line {^N } $t]:[regexp -all -line {^C } $t]
  }
  return $o
}

# A SECOND XSCHEM on the pair's tb.sch (a fresh one), on this suite's display. <tabs>: 1 the
# tabs on, 0 separate windows (its own settings file says so, as a designer's does). <log>: 1
# it writes a session log into <folder>/logdir. Its undo folders are made under its own
# folder. Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {} ; set ::child_nogui 0
proc child {pair tag tabs log body {from {}}} {
  set dir [file join $::scratch $pair $tag]
  if {[file exists $dir]} { error "child: the folder of `$pair/$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $pair/$tag
  set fx [file join $::scratch $pair files]
  wfile [file join $dir rc] "set XSCHEM_LIBRARY_DEFS {[file join $fx library.defs]}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset tabbed_interface $tabs"
  set pre [string map [list @DIR@ $dir @FX@ $fx @FROM@ $from @HERE@ $::here @REPO@ $::repo] {
set d {@DIR@}
set fx {@FX@}
# a sheet never saved is named after the folder xschem was started in: this one's own
cd $d
set from {@FROM@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set t4 [file join $fx t4.sch]
set no_recent_files 1 ; set ::autosave_backup 0
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs $m }
proc pause {ms} { set ::paused 0 ; after $ms {set ::paused 1} ; vwait ::paused }
# `Already open` and the Load form are answered by a stand-in; every OTHER box is the
# product's own, answered by a real key (answer_next)
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { return cancel }
set ::formfile {}
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { return $::formfile }
# the Cadence key file, as the user's settings source it
proc cadence_keys {} { uplevel #0 [list source [file join {@REPO@} src cadence_style_rc]] ; update }
# a pick in a menu, by the entry's label: 1 where the entry was found
proc menu_pick {menu label} {
  set last [$menu index end]
  for {set k 0} {$k <= $last} {incr k} {
    if {![catch {$menu entrycget $k -label} l] && $l eq $label} { $menu invoke $k ; update ; return 1 }
  }
  return 0
}
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
proc front {} { return [xschem get current_win_path] }
# REAL keys and a REAL pointer (the X server's own: tests/headless/real_keys.py)
set ::RK [file join {@HERE@} real_keys.py]
proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; update ; return $r }
# the keyboard on widget $w, waited for with a bound (a script's step: it stands for the click
# that gives a window the keyboard); the real pointer to pixel x,y of $w
proc kb_on {w} {
  for {set i 0} {$i < 100} {incr i} {
    catch {raise [winfo toplevel $w]} ; catch {focus -force $w} ; update
    if {[focus -displayof $w] eq $w} { return 1 }
    after 30
  }
  return 0
}
proc ptr {w x y} { rk m:[expr {[winfo rootx $w] + $x}],[expr {[winfo rooty $w] + $y}] w:150 ; update }
# a real key typed in widget $w with the real pointer at its pixel x,y
proc key_at {w x y key} {
  ptr $w $x $y
  if {![kb_on $w]} { return nokeyboard }
  rk k:$key w:250 ; update
  return ok
}
# the pixel of the sheet's place x,y in the window in front; a real click there
proc scr {x y} { return [list [expr {int(($x + [xschem get xorigin]) / [xschem get zoom])}] [expr {int(($y + [xschem get yorigin]) / [xschem get zoom])}]] }
proc click_at {w x y} {
  lassign [scr $x $y] sx sy
  ptr $w $sx $sy
  kb_on $w
  rk b:1 w:250 ; update
}
# THE BOXES, the product's own: which are up, what they ask
proc boxes_up {} {
  set o {}
  if {[winfo exists .dialog]} { lappend o .dialog }
  foreach t [concat . [winfo children .]] {
    set b [expr {$t eq {.} ? {.__tk__messagebox} : "$t.__tk__messagebox"}]
    if {[winfo exists $b]} { lappend o $b }
  }
  return $o
}
proc box_text {w} {
  set t {}
  if {$w eq {.dialog}} { catch {set t [.dialog.l1 cget -text]} } else { catch {set t [$w.msg cget -text]} }
  return [string map [list "\n" { } $::fx/ {} $::d/ {}] $t]
}
# the next box that comes up is answered by the REAL key `key`, once the box is on the
# screen and holds the keyboard; what it asked and the key are noted in ::asked as the key is
# sent (`tries` rounds of 100 ms: a box that never comes is no error). A real key goes where
# the X server has the keyboard, and that may not be the box yet although Tk says so (a window
# manager that is late): while the SAME box still stands (its path, its X window, its text)
# the keyboard is asked for it again and the key is sent again (answer_again; noted in
# ::asked once).
set ::asked {} ; set ::an_id {} ; set ::an_up 0
# the widget of the box `b` that the keyboard is asked for: the one that has it when it is in
# the box, else the one of the box that had it last; never the top-level of Tk's own message
# box, where Return answers nothing (its Return is carried out only in one of its buttons):
# for that box its default button
proc box_kbd {b} {
  set f {} ; catch {set f [focus]}
  if {$f eq {} || [string first $b $f] != 0} { set f $b ; catch {set f [focus -lastfor $b]} }
  if {$f ne $b || $b eq {.dialog}} { return $f }
  foreach c [winfo children $b] {
    if {[winfo class $c] in {Button TButton} && ![catch {$c cget -default} how] && $how eq {active}} { return $c }
  }
  return $b
}
proc answer_next {key {tries 150}} {
  if {$::an_id ne {}} { after cancel $::an_id }
  set ::an_id {}
  set b [lindex [boxes_up] 0]
  if {$b ne {} && [winfo viewable $b]} {
    incr ::an_up
    set f {} ; catch {set f [focus]}
    set in [expr {$f ne {} && [string first $b $f] == 0}]
    if {!$in && $::an_up > 15} { catch {focus -force [box_kbd $b]} ; update idletasks ; set in 1 }
    if {$in} {
      set ::an_up 0
      set same [list $b [winfo id $b] [box_text $b]]
      lappend ::asked [list [box_text $b] $key]
      catch {exec python3 $::RK $::env(DISPLAY) run k:$key}
      set ::an_id [after 100 [list answer_again $same $key 15 4]]
      return
    }
  }
  if {$tries > 0} { set ::an_id [after 100 [list answer_next $key [expr {$tries - 1}]]] }
}
# `looks` rounds of 100 ms after a key: the box gone (or another box in its place) ends it;
# the same box still there after them gets the keyboard and the key again, `left` times; a
# box that stands after the last of them is said in the second xschem's report
proc answer_again {same key looks left} {
  set ::an_id {}
  lassign $same b
  if {![winfo exists $b] || ![winfo viewable $b] || [list $b [winfo id $b] [box_text $b]] ne $same} return
  if {$looks > 0} { set ::an_id [after 100 [list answer_again $same $key [expr {$looks - 1}] $left]] ; return }
  if {$left <= 0} { catch {rep "answer_again: the box {[lindex $same 2]} still stands, the real key $key did not answer it"} ; return }
  catch {focus -force [box_kbd $b]} ; update idletasks
  catch {exec python3 $::RK $::env(DISPLAY) run k:$key}
  set ::an_id [after 100 [list answer_again $same $key 15 [expr {$left - 1}]]]
}
# where the session stands: the window in front with its sheet and its level; every schematic
# window's sheet with its wires, its devices' names, the names selected there and its unsaved
# mark (a Waveforms window is left out: a fresh xschem has none)
proc ends {} {
  set front [front] ; set o {}
  foreach {w n} [xschem tab_list] {
    xschem new_schematic switch $w
    if {[xschem get wave_viewer]} continue
    set sel {} ; catch {set sel [xschem selected_set]}
    set dv {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend dv [xschem getprop instance $i name] }
    lappend o "[file tail $n]:[xschem get wires]:{[lsort $dv]}:{$sel}:[xschem get modified]"
  }
  xschem new_schematic switch $front
  set fs [file tail [xschem get schname]] ; if {[xschem get wave_viewer]} { set fs (viewer) }
  return "places [llength $o] front $fs level [xschem get currsch] sheets {$o}"
}
# A REAL WAVEFORMS WINDOW with one waveform of a results file, opened as the product opens it
# at a run's end (wviewer::open, the results attached, the waveform added: a script's steps);
# the fixture's procs are those of tests/headless/wave_xy_lib.tcl. It is left in front.
set ::scratch [file join $d wv] ; file mkdir $::scratch
source [file join {@HERE@} wave_xy_lib.tcl]
set ::vk {}
proc vdata {{trace 1}} {
  set ::vk [ms_session s1 tbv]
  ms_tran $::ms_raw 10e-9 1.0
  wviewer::open $::vk
  ms_ready $::vk
  wviewer::attach_raw $::vk $::ms_raw tran
  if {$trace} { wviewer::add_trace $::vk 0 v(a) }
  update
  return [ms_drw $::vk]
}
proc vthere {} { return [expr {$::vk ne {} && [wviewer::window_for $::vk] ne {} && [winfo exists [wviewer::window_for $::vk]]}] }
proc markers {} {
  if {![vthere]} { return {no window} }
  set r {} ; catch {set r [wviewer::in_ctx $::vk {xschem graph_marker list}]}
  return [llength $r]
}
# the real pointer over the waveform of strip 0, the keyboard on the plot, the real key
proc vkey {key} {
  lassign [ms_inpix $::vk 0] px py
  set w [ms_drw $::vk]
  ptr $w $px $py
  if {![ms_focus $::vk]} { return nokeyboard }
  ptr $w [expr {$px + 1}] $py
  rk k:$key w:300 ; update
  return ok
}
# is a sentence with these words in the Command window; in the short line of the window in front
proc said {words} {
  if {![winfo exists .ciw.l.t]} { return 0 }
  return [expr {[string first $words [.ciw.l.t get 1.0 end]] >= 0}]
}
# the short line of the window in front where it is a sentence of the replay's ({} where it
# is the window's own line of the pointer's place)
proc shortline {} { set s [xschem get statusmsg] ; if {[string match {The replay*} $s]} { return $s } ; return {} }
# a log given again through the door's runner; a box that comes up and waits is noted (what
# it asks) and answered Cancel by a real Escape, so that the row ends
proc stopline {} {
  set o {}
  if {![winfo exists .ciw.l.t]} { return $o }
  foreach l [split [.ciw.l.t get 1.0 end] \n] { if {[string match {# replay STOPPED*} $l]} { set o [string map [list $::fx/ {} $::d/ {}] $l] } }
  return $o
}
proc again {} {
  answer_next Escape 400
  set rc [catch {replay_action_log_run $::from} r]
  if {$::an_id ne {}} { after cancel $::an_id }
  update
  return "raised $rc answer {$r} boxes {$::asked}[expr {$r eq {1} ? {} : " stopped {[stopline]}"}]"
}
# the windows side by side (the main one, each other schematic window, a Waveforms window
# under them beside the Command window), so that the real pointer is over the one it is sent to
proc place {} {
  set x 720
  foreach {w n} [xschem tab_list] {
    set t [winfo toplevel $w]
    if {$t eq {.} || ![winfo exists $t]} continue
    if {[window_is_viewer $w]} { wm geometry $t 700x380+720+520 } else { wm geometry $t 560x420+$x+0 ; incr x 580 }
  }
  update ; pause 200
}
# the context a canvas shows: the main canvas shows the tab in front
proc shows {c} { if {$c eq {.drw}} { return [xschem get drw_front_win] } ; return $c }
# THE REAL POINTER INTO CANVAS $c, until the window it shows is the one in front (a bound of
# forty rounds, the pointer one pixel further at each, so that it always moves): 1 where it came
proc into {c} {
  for {set i 0} {$i < 40} {incr i} {
    catch {raise [winfo toplevel $c]}
    ptr $c [expr {80 + $i}] 80
    if {[front] eq [shows $c]} { return 1 }
    after 50
  }
  return 0
}
# A REAL CLICK ON A TAB'S BUTTON, until that tab is the one in front (three tries): what the
# pointer was over at the last click where it did not come
proc tab_click {b} {
  set w [lindex [$b cget -command] end]
  set over {}
  for {set i 0} {$i < 3} {incr i} {
    catch {raise .} ; update
    ptr $b [expr {10 + $i}] 8
    set over [winfo containing [winfo pointerx .] [winfo pointery .]]
    rk b:1 w:250 ; update
    if {[front] eq $w} { return ok }
  }
  return "not in front (the pointer was over {$over})"
}
# the main window's own sheet in front by a hand's way: a real click on the tab `Main` where
# another tab is shown, then the real pointer into the main canvas
proc main_front {} {
  if {[winfo exists .tabs.x0] && [xschem get drw_front_win] ne {.drw}} { tab_click .tabs.x0 }
  return [into .drw]
}
# a line typed in the Command window FOR THE WINDOW OF CANVAS $c: the real pointer into that
# canvas and the keyboard to it (as a click there gives it), then the keyboard to the Command
# window, until that window is still the one in front with the keyboard there (five rounds),
# then the line
proc type_in {c cmd} {
  for {set i 0} {$i < 5} {incr i} {
    into $c ; kb_on $c
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    catch {raise .ciw} ; focus -force .ciw.c.e ; update
    if {[front] eq [shows $c]} break
  }
  ciw_type $cmd
}
# what the replay's report says in the Command window: the note of each line that was passed
# and the door's end sentence (the log's name cut from it; a marker's place left out), once
# the door's count is closed (waited for with a bound)
proc notes {} {
  for {set i 0} {$i < 200} {incr i} { update ; if {!$::replay_runs(counting)} break ; after 20 }
  if {![winfo exists .ciw.l.t]} { return {no Command window} }
  set o {}
  foreach l [split [.ciw.l.t get 1.0 end] \n] {
    if {![regexp {^# replay: this line was passed: |^# replay of \{[^\}]*\}: } $l]} continue
    regsub {^# replay of \{[^\}]*\}} $l {# replay of LOG} l
    regsub {add_at (\d+) (\d+) (\d+) \d+ \S+ [^ :]+} $l {add_at \1 \2 \3 <point> <x> <y>} l
    lappend o $l
  }
  return $o
}
# every window is let go without a question at the end, the first in front, so that this
# xschem takes every undo folder it made with it
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  catch { xschem new_schematic switch .drw }
  exit 0
}
catch {wm geometry . 700x480+0+0} ; update
xschem load [file join $fx tb.sch]
update
xschem zoom_full
update
catch {ciw_create} ; catch {wm geometry .ciw 700x260+0+560} ; update
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  # its home is a folder of its own: what a second xschem writes into its home (the places
  # of its windows first of all) stays out of the home this suite shares with other suites
  file mkdir [file join $dir home]
  set cmd [list exec env HOME=[file join $dir home] timeout 90 [info nameofexecutable]]
  if {$::child_nogui} { lappend cmd --nogui }
  lappend cmd --pipe -q --rcfile [file join $dir rc]
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  set outl {} ; catch {set outl [lrange [split [string trim [rbin [file join $dir out.txt]]] \n] end-3 end]}
  why "== $pair/$tag: status $st\n   out: $outl\n   report: [join $rep "\n           "]\n   log: [expr {$log ? [join [loglines $pair $tag 1] "\n        "] : {(none)}}]"
  return [list $st $rep]
}
proc logfile {pair tag} {
  set s [file join $::scratch $pair $tag session.log]
  if {[file exists $s]} { return $s }
  return [lindex [glob -nocomplain -directory [file join $::scratch $pair $tag logdir] *] 0]
}
# a child's log: its live lines and the comments of a line that did not run or that was passed
# (the pair's folder cut from them; a click's line with its place left out); `all`: every
# line but the head's and the window reports'
proc loglines {pair tag {all 0}} {
  set o {}
  set lf [logfile $pair $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list [file join $::scratch $pair files]/ {} [file join $::scratch $pair $tag]/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:|executable:|version:)} $l] || [string match {#=*} $l]} continue
    if {[string match {xschem select_at *} $l]} { set l {xschem select_at <place>} }
    regsub {add_at (\d+) (\d+) (\d+) \d+ \S+ \S+$} $l {add_at \1 \2 \3 <point> <x> <y>} l
    if {$all || [string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# not saved|# passed:)} $l]} { lappend o $l }
  }
  return $o
}
proc last {r} { return [lindex [lindex $r 1] end] }
# a child's log without the lines that say which name a tab or window got (issue 2363): the
# log as the code before that issue wrote it, in the pair's folder
proc unmade {pair tag} {
  set o {}
  foreach l [split [rbin [logfile $pair $tag]] \n] { if {![string match {xschem new_schematic made *} $l]} { lappend o $l } }
  set f [file join $::scratch $pair before.log]
  wfile $f [join $o \n]
  return $f
}

set KEYS "cadence_keys\nrep \"real keys \[rk_ok\]\"\n"
# the work a session goes on with, in the main window's sheet: a real click on R1, the real
# Delete key; the log as it stands then is set aside (session.log: the log that is given
# again); then one key further on, the real key `u`
set WORK "main_front\nclick_at .drw 200 0\nrep \"clicked {\[xschem selected_set\]}\"\nkey_at .drw 60 60 Delete\nrep \"session \[ends\] bg {\$::bgerrs}\"\nfile copy \[xschem get actionlog_filename\] \[file join \$d session.log\]\nkey_at .drw 60 60 u\nrep \"after u \[ends\]\"\nleave"
# a log given again in a fresh xschem: the door's answer and the boxes that stood; its notes;
# where it ends; one key further on, the real key `u`
set AGAIN "set a \[again\]\nrep \"door \$a\"\nrep \"notes {\[notes\]} status {\[xschem get statusmsg\]}\"\nrep \"session \[ends\] bg {\$::bgerrs}\"\nkey_at .drw 60 60 u\nrep \"after u \[ends\]\"\nleave"
proc sess {r} { return [lrange [lindex $r 1] end-1 end] }
# a report without the folders of its sheets and the name of its log
proc tl {x} { regsub -all {STOPPED in \{[^\}]*\}} $x {STOPPED in LOG} x ; regsub -all {[^ \{\}]*/((tb|t[234]|blk|untitled(-[0-9]+)?)\.sch)} $x {\1} x ; return $x }
proc stopd {s} { return "door raised 0 answer {0} boxes {} stopped {# replay STOPPED in LOG: $s}" }
proc stopq {s} { return "stop {# replay STOPPED in LOG: $s}" }
set TAIL {Nothing was closed, drawn or changed by this line. Do this step yourself in the tab or window it was meant for, then give the lines after this one by hand.}
# the sentences of a stop at a line whose name the replay holds
proc gone {line n why} { return "$line: the line was not carried out. $n is the name a tab or window had in the session that wrote the log, and here that tab or window $why. $::TAIL" }
proc other {line n m} { return "$line: the line was not carried out. $n here is the tab or window that the session that wrote the log had at $m (the replay made it at the line that named it), and the log's own $n is not known here. $::TAIL" }
proc sheets {line n h here was} { return "$line: the line was not carried out. $n of the session that wrote the log is $h here (the replay made it at the line that named it), and $h shows $here here where the session's showed $was. $::TAIL" }
proc notopen {w} { return "xschem new_schematic switch $w: no tab or window of that name is open here, so the lines after this one would land on another sheet. Nothing was changed by this line. Open the tabs as the session that wrote the log had them, then give the log again." }
# the `made` lines of a child's log, each with the line before it; the lines that name a place
proc made {pair tag} {
  set o {} ; set was {}
  foreach l [loglines $pair $tag] { if {[string match {xschem new_schematic made *} $l]} { lappend o [list $was $l] } ; set was $l }
  return $o
}
proc named {pair tag w} { return [lsearch -all -inline -glob [loglines $pair $tag] "xschem new_schematic * $w*"] }
# a log with its `made` lines taken out (what the code before this issue wrote), in the pair's folder
proc unmade {pair tag} {
  set o {}
  foreach l [split [rbin [logfile $pair $tag]] \n] { if {![string match {xschem new_schematic made *} $l]} { lappend o $l } }
  set f [file join $::scratch $pair before.log]
  wfile $f [join $o \n]
  return $f
}
set NAGAIN "set a \[again\]\nrep \"door \$a\"\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
set OKAGAIN "answer_next Return 400\nset rc \[catch {replay_action_log_run \$::from} a\]\nif {\$::an_id ne {}} { after cancel \$::an_id }\nupdate\nrep \"door raised \$rc answer {\$a} boxes {\$::asked}\"\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
set LINE "proc wfile {p body} { set f \[open \$p w\]; puts \$f \$body; close \$f }\n"
set GIVE "set rc \[catch {replay_action_log_run \$::from} a\]\nupdate\nrep \"door raised \$rc answer {\$a} boxes {}\"\nrep \"stop {\[stopline\]}\"\nrep \"short {\[shortline\]}\"\nrep \"session \[ends\]\"\nleave"
set SHORTW {short {The replay stopped at a line that names a window; see the Command window}}

# ── A LOG THAT GIVES ANOTHER LOG AGAIN: the bodies of its rows (logs written by hand in the
# second xschem, each door's line with the record of its file, as the door writes it) ──
# `tabw`: every tab with the count of its wires; `stops`: every stop line of the Command window
set NPRE {proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc tabw {} { set fr [xschem get current_win_path] ; set o {} ; foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o $w:[xschem get wires] } ; xschem new_schematic switch $fr ; return $o }
proc stops {} { set o {} ; if {[llength [info commands winfo]] && [winfo exists .ciw.l.t]} { foreach l [split [.ciw.l.t get 1.0 end] \n] { if {[string match {# replay STOPPED*} $l]} { lappend o [string map [list $::d/ {}] $l] } } } ; return $o }
proc doorline {f} { return [replay_door_line $f [replay_log_record $f]] }
set un [file join $d untitled-1.sch]
set inner [file join $d inner.log] ; set mid [file join $d mid.log] ; set outer [file join $d outer.log]
}
set NRUN {set rc [catch {replay_action_log_run $outer} a]
update
rep "door raised $rc answer {$a}"
rep "stops {[stops]}"
rep "tabs {[tabw]}"
rep "names {$::replay_names}"
@END@}
set NEND_NOGUI {foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { catch {xschem new_schematic switch $w ; xschem set_modify 0 ; xschem new_schematic destroy $w} } }
catch {xschem new_schematic switch .drw} ; catch {xschem set_modify 0}
exit 0}
set NEND_GUI {leave}
# the outer log names its own tab after the inner log named a tab of the same name
set NA "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic create\nxschem new_schematic made .x1.drw\nxschem wire 0 0 100 0"
wfile $outer "xschem new_schematic create\nxschem wire 0 100 100 100\n[doorline $inner]\nxschem new_schematic switch .x1.drw {$un}\nxschem wire 0 200 100 200"
}]$NRUN"
# an inner line names a name that the outer log holds
set NB "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x5.drw {$un}\nxschem wire 0 0 100 0"
wfile $outer "xschem new_schematic create\nxschem new_schematic made .x5.drw\n[doorline $inner]\nxschem wire 0 300 100 300"
}]$NRUN"
# an inner file that ends by a stop (a name that is not open here)
set NC "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic create\nxschem new_schematic made .x1.drw\nxschem new_schematic switch .x8.drw {$un}\nxschem wire 0 0 100 0"
wfile $outer "xschem new_schematic create\nxschem wire 0 100 100 100\n[doorline $inner]\nxschem new_schematic switch .x1.drw {$un}\nxschem wire 0 200 100 200"
}]$NRUN"
# three files deep: the middle and the inner log each say `.x7.drw` for a tab of their own
set ND "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic create\nxschem new_schematic made .x7.drw\nxschem wire 0 0 100 0\nxschem new_schematic switch .drw\nxschem new_schematic switch .x7.drw {$un}\nxschem wire 0 50 100 50"
wfile $mid "xschem new_schematic create\nxschem new_schematic made .x7.drw\nxschem wire 0 0 100 0\n[doorline $inner]\nxschem new_schematic switch .x7.drw {$un}\nxschem wire 0 50 100 50\nxschem wire 0 60 100 60"
wfile $outer "xschem new_schematic create\nxschem wire 0 100 100 100\n[doorline $mid]\nxschem new_schematic switch .x1.drw {$un}\nxschem wire 0 200 100 200\nxschem wire 0 210 100 210\nxschem wire 0 220 100 220"
}]$NRUN"
# an inner line names a name that here is the tab the outer log made for another name
set NF "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x1.drw {$un}\nxschem wire 0 0 100 0"
wfile $outer "xschem new_schematic create\nxschem new_schematic made .x5.drw\n[doorline $inner]\nxschem wire 0 300 100 300"
}]$NRUN"
# the outer log's `made` line after the door's line of an inner log that made two tabs
set NG "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic create\nxschem new_schematic create"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner]\nxschem new_schematic made .x9.drw\nxschem new_schematic switch .drw\nxschem new_schematic switch .x9.drw {$un}\nxschem wire 0 300 100 300"
}]$NRUN"
# an inner stop where no log names a tab it made (a name that is not open here)
set NH "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x8.drw {$un}\nxschem wire 0 0 100 0"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner]\nxschem wire 0 200 100 200"
}]$NRUN"
# an inner line that raises an error of its own
set NI "${NPRE}[string map {@X@ {}} {wfile $inner "xschem wire 0 0 100 0\nerror {a line of the log failed}\nxschem wire 0 50 100 50"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner]\nxschem wire 0 200 100 200"
}]$NRUN"
# three files deep, the innermost stops
set NJ "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x8.drw {$un}"
wfile $mid "xschem wire 0 0 100 0\n[doorline $inner]\nxschem wire 0 50 100 50"
wfile $outer "xschem wire 0 100 100 100\n[doorline $mid]\nxschem wire 0 200 100 200"
}]$NRUN"
# an older log's line `replay_action_log_dialog` met by a replay: the chooser (a stand-in) gives a log that stops
set NL "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x8.drw {$un}\nxschem wire 0 0 100 0"
wfile $outer "xschem wire 0 100 100 100\nreplay_action_log_dialog\nxschem wire 0 200 100 200"
set ::chosen $inner ; set ::choosers 0
catch {rename ::tk_getOpenFile ::tk_getOpenFile_child}
proc ::tk_getOpenFile {args} { incr ::choosers ; return $::chosen }
}]$NRUN"
# the door's line with the line its session's replay stopped at (one more word after the record):
# the inner log stops at the line named
set NM "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x8.drw {$un}\nxschem wire 0 0 100 0"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner] 1\nxschem wire 0 200 100 200"
}]$NRUN"
# the inner log stops at another line than the one named
set NN "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x8.drw {$un}\nxschem wire 0 0 100 0"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner] 3\nxschem wire 0 200 100 200"
}]$NRUN"
# the inner log runs to its end where a line is named
set NO "${NPRE}[string map {@X@ {}} {wfile $inner "xschem wire 0 0 100 0"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner] 2\nxschem wire 0 200 100 200"
}]$NRUN"
# three files deep, the innermost stops at the line the middle log's door's line names
set NP "${NPRE}[string map {@X@ {}} {wfile $inner "xschem new_schematic switch .x8.drw {$un}"
wfile $mid "xschem wire 0 0 100 0\n[doorline $inner] 1\nxschem wire 0 50 100 50"
wfile $outer "xschem wire 0 100 100 100\n[doorline $mid]\nxschem wire 0 200 100 200"
}]$NRUN"
# the door given outside a replay (a script's call): what it keeps for its line after the record
set NW "${NPRE}[string map {@X@ {}} {wfile $inner "xschem wire 0 0 100 0\nerror {a line of the log failed}\nxschem wire 0 50 100 50"
wfile $mid "xschem wire 0 60 100 60"
set w {}
set rc [catch {replay_action_log_run $inner} a] ; lappend w [list $rc $a [lrange $::replay_door_rec_last 2 end]]
set rc [catch {replay_action_log_run $mid} a] ; lappend w [list $rc $a [lrange $::replay_door_rec_last 2 end]]
set rec [replay_log_record $inner]
set rc [catch {replay_action_log_run $inner [lindex $rec 0] [lindex $rec 1] 7} a] ; lappend w [list $rc $a [lrange $::replay_door_rec_last 2 end]]
rep "words {$w}"
wfile $outer "xschem wire 0 100 100 100"
}]$NRUN"
# an entry holds the engine's number: the tab the replay made for a name is closed by a
# script's call (not by a line that names it), and a tab is made later at the same place
set NX12 "${NPRE}[string map {@X@ {}} {proc close_front {} { xschem new_schematic destroy [xschem get current_win_path] }
wfile $outer "xschem new_schematic create\nxschem new_schematic made .x5.drw\nclose_front\nxschem new_schematic create\nxschem new_schematic switch .x5.drw\nxschem wire 0 50 100 50"
}]$NRUN"
# the line a file ended at: a file whose line 2 sources a file that fails at ITS line 3 (the
# error's record names two files), and a file whose path holds a double quote
set NX13 "${NPRE}[string map {@X@ {}} {wfile $mid "set a 1\nset b 2\nerror {a line of the sourced file failed}"
wfile $inner "xschem wire 0 0 100 0\nsource {$mid}\nxschem wire 0 50 100 50"
set q [file join $d "in\"ner.log"]
wfile $q "xschem wire 0 60 100 60\nerror {a line of the log failed}"
set w {}
set rc [catch {replay_action_log_run $inner} a] ; lappend w [list $rc $a [lrange $::replay_door_rec_last 2 end]]
set rc [catch {replay_action_log_run $q} a] ; lappend w [list $rc $a [lrange $::replay_door_rec_last 2 end]]
rep "words {$w}"
wfile $outer "xschem wire 0 100 100 100"
}]$NRUN"
# a tab made and closed again by one line of the log, then a `made` line
set NGONE "${NPRE}[string map {@X@ {}} {proc close_front {} { xschem new_schematic destroy [xschem get current_win_path] }
wfile $outer "xschem new_schematic create ; close_front\nxschem new_schematic made .x5.drw\nxschem new_schematic create\nxschem new_schematic switch .x5.drw\nxschem wire 0 50 100 50"
}]$NRUN"
# the boxes that come up one after the other are each answered once by the next REAL key of
# `keys`, once the box is on the screen and holds the keyboard (a box is told from the one
# before by its path, its X window and its text); the same box still standing after its key
# is given the keyboard (box_kbd) and the key again, a bounded number of times; what each
# asked is noted in ::asked
set AKEYS {set ::ak {} ; set ::ak_key {}
proc answer_keys {keys {tries 900} {same {}} {looks 0} {left 4}} {
  set ::ak {}
  set b [lindex [boxes_up] 0]
  set now {} ; if {$b ne {} && [winfo viewable $b]} { catch {set now [list $b [winfo id $b] [box_text $b]]} }
  if {$now ne {} && $now eq $same} {
    if {$looks > 0} { incr looks -1 } elseif {$left > 0} {
      catch {focus -force [box_kbd $b]} ; update idletasks
      catch {exec python3 $::RK $::env(DISPLAY) run k:$::ak_key}
      set looks 15 ; incr left -1
    }
  } elseif {$now ne {} && [llength $keys]} {
    incr ::an_up
    set f {} ; catch {set f [focus]}
    set in [expr {$f ne {} && [string first $b $f] == 0}]
    if {!$in && $::an_up > 15} { catch {focus -force [box_kbd $b]} ; update idletasks ; set in 1 }
    if {$in} {
      set ::an_up 0
      set ::ak_key [lindex $keys 0] ; set keys [lrange $keys 1 end]
      lappend ::asked [list [box_text $b] $::ak_key]
      set first $::ak_key
      catch {exec python3 $::RK $::env(DISPLAY) run k:$first}
      set same $now ; set looks 15 ; set left 4
    }
  }
  if {$tries > 0 && ([llength $keys] || $now ne {})} { set ::ak [after 100 [list answer_keys $keys [expr {$tries - 1}] $same $looks $left]] }
}
proc stops {} { set o {} ; if {[llength [info commands winfo]] && [winfo exists .ciw.l.t]} { foreach l [split [.ciw.l.t get 1.0 end] \n] { if {[string match {# replay STOPPED*} $l]} { lappend o [string map [list $::d/ {}] $l] } } } ; return $o }
}
proc ended2 {f n m} { return "replay_action_log_run {$f}: that log stopped at its line $n, and in the session that wrote this log it stopped at its line $m (its own sentence is above). No later line was carried out: do the rest by hand, from the line after the one that log stopped at here." }
proc ranend {f m} { return "replay_action_log_run {$f}: that log ran to its end here, and in the session that wrote this log it stopped at its line $m (lines of it were carried out here that the session never carried out). No later line was carried out: compare this xschem with the session's, then do the rest by hand." }
proc outerholds {line n} { return "$line: the line was not carried out. This log is being given again by a line of another log, and that other log holds $n as the name of a tab or window of its own session; this log does not say that it made $n, so it cannot be told which tab or window the line means. $::TAIL" }
proc outerhas {line n m} { return "$line: the line was not carried out. This log is being given again by a line of another log, and $n here is the tab or window that the session of that other log had at $m (the replay made it at the line that named it); this log's own $n is not known here. $::TAIL" }
# a report without the record of a door's line (the bytes and the checksum of its file)
proc ended {f n} { return "replay_action_log_run {$f}: that log stopped at its line $n (its own sentence is above). No later line was carried out: do the rest by hand, from the line after the one that log stopped at." }
proc ntail {r} { regsub -all {replay_action_log_run \{[^\}]*/([^/\}]+)\}} $r {replay_action_log_run {\1}} r ; return $r }
proc nrec {r} { regsub -all {(replay_action_log_run \S+) [0-9]+ [0-9a-f]+} $r {\1 <record>} r ; return [tl $r] }

# ── WITHOUT A DISPLAY (every arm): a hand-written log makes a tab, names it as the session had
# it, and goes to it by that name; and the `made` line outside a replay ──
if {[catch {
  fixture x
  set ::child_nogui 1
  set r [child x n 1 0 "${LINE}wfile \[file join \$d x.log\] \"xschem new_schematic create {} {\$t2}\\nxschem new_schematic made .x5.drw\\nxschem new_schematic switch .drw {\$tb} sheet\\nxschem wire 300 300 400 300\\nxschem new_schematic switch .x5.drw {\$t2} sheet\\nxschem wire 0 0 100 0\\nxschem switch .drw\\nxschem wire 300 350 400 350\\nxschem switch .x5.drw\\nxschem wire 0 50 100 50\"\nset rc \[catch {replay_action_log_run \[file join \$d x.log\]} a\]\nrep \"door raised \$rc answer {\$a} front \[xschem get current_win_path\] shows \[file tail \[xschem get schname\]\] wires \[xschem get wires\]\"\nxschem new_schematic switch .drw\nrep \"main wires \[xschem get wires\]\"\nrep \"by hand \[catch {xschem new_schematic made .x9.drw} e\] {\$e} tabs \[llength \[xschem tab_list\]\] entries \[dict size \$::replay_names\]\"\nrep \"no name \[catch {xschem new_schematic made} e\] {\$e}\"\nxschem new_schematic switch .x1.drw\nxschem set_modify 0\nxschem new_schematic destroy .x1.drw\nxschem set_modify 0\nexit 0"]
  set ::child_nogui 0
  check "O2363-X1 WITH NO DISPLAY a log that makes a tab, says that the session had it at `.x5.drw`, goes to the main window and draws there, then names `.x5.drw` and draws, and the same once more by the short lines `xschem switch .drw` and `xschem switch .x5.drw`: THE LINES THAT NAME `.x5.drw` ARE CARRIED TO THE TAB THE REPLAY MADE (`.x1.drw` here) and their wires are drawn there; typed outside a replay the `made` line changes nothing (no name is held: a log's names end with it), and with no name it answers the sentence of a name that is missing (status; the report)" \
    $r [list 0 [list {door raised 0 answer {1} front .x1.drw shows t2.sch wires 2} {main wires 2} {by hand 0 {1} tabs 4 entries 0} {no name 1 {xschem new_schematic made: the name of a tab or window is needed after it (xschem tab_list shows the names). Nothing was changed.}}]]
  # a log that gives another log again (the replay door's own line): the inner log says which
  # name its tab got; the names of a log are that log's alone
  set ::child_nogui 1
  fixture xn
  set r [child xn n 1 0 [string map [list @END@ $::NEND_NOGUI] $::NA]]
  set ::child_nogui 0
  check "O2363-XN WITH NO DISPLAY, A LOG THAT GIVES ANOTHER LOG AGAIN (the door's own line with the inner log's record). The inner log makes a tab and says that its session had it at `.x1.drw`; the outer log made its own tab before, which is `.x1.drw` here, and after the inner log it names `.x1.drw` and draws: THE OUTER LOG'S WIRE IS IN THE OUTER LOG'S OWN TAB (the inner log's name ended with the inner log) (status; the report)" \
    [nrec $r] [list 0 [list {door raised 0 answer {1}} {stops {}} {tabs {.drw:0 .x1.drw:2 .x2.drw:1}} {names {}}]]
  # an inner log that stops ends the log that gave it
  set ::child_nogui 1
  fixture xs
  set r [child xs n 1 0 [string map [list @END@ "rep \"the outer log ended at its line {\$::replay_ended_at}\"\n$::NEND_NOGUI"] $::NH]]
  set ::child_nogui 0
  check "O2363-XS WITH NO DISPLAY, AN INNER LOG THAT STOPS (its first line names a tab that is not open here): THE OUTER LOG STOPS AT THE DOOR'S LINE: the door answers 0 and the outer log's wire after the door's line is drawn nowhere (one wire, the one before it), and the line the outer log ended at is known for the sentence (its line 2, the door's line) (status; the report; no Command window here, so no sentence is read)" \
    [nrec $r] [list 0 [list {door raised 0 answer {0}} {stops {}} {tabs {.drw:1}} {names {}} {the outer log ended at its line {2}}]]
  set ::child_nogui 1
  fixture xt
  set r [child xt n 1 0 [string map [list @END@ "rep \"choosers \$::choosers notes {\$::replay_dialog_file} {\$::replay_dialog_press}\"\n$::NEND_NOGUI"] $::NL]]
  set ::child_nogui 0
  check "O2363-XT WITH NO DISPLAY, A LINE `replay_action_log_dialog` OF A LOG (an older log's line; the chooser is a stand-in that gives the file) WHOSE CHOSEN LOG STOPS: THE LOG THAT HELD THE LINE STOPS THERE TOO: the door answers 0, the wire after that line is drawn nowhere, the chooser was asked once and the dialog's two notes are as they were before it (status; the report)" \
    [nrec $r] [list 0 [list {door raised 0 answer {0}} {stops {}} {tabs {.drw:1}} {names {}} {choosers 1 notes {} {}}]]
  # the door's line that says where its session's replay stopped
  foreach {n body what exp} [list \
      XA $::NM {A DOOR'S LINE THAT NAMES THE LINE ITS SESSION'S REPLAY STOPPED AT (one more word after the record), THE INNER LOG STOPS AT THAT LINE: THE OUTER LOG GOES ON, AS THE SESSION DID: the door answers 1 and the wire after the door's line is drawn (two wires)} \
         [list {door raised 0 answer {1}} {stops {}} {tabs {.drw:2}} {names {}}] \
      XB $::NN {A DOOR'S LINE THAT NAMES ANOTHER LINE THAN THE ONE THE INNER LOG STOPS AT (line 3 named, it stops at its line 1): THE OUTER LOG STOPS AT THE DOOR'S LINE (one wire, the one before it)} \
         [list {door raised 0 answer {0}} {stops {}} {tabs {.drw:1}} {names {}}] \
      XC $::NO {A DOOR'S LINE THAT NAMES A LINE, WHERE THE INNER LOG RUNS TO ITS END (lines ran here that the session never carried out): THE OUTER LOG STOPS AT THE DOOR'S LINE (two wires: the outer log's first and the inner log's)} \
         [list {door raised 0 answer {0}} {stops {}} {tabs {.drw:2}} {names {}}] \
      XD $::NP {THREE LOGS DEEP, THE MIDDLE LOG'S DOOR'S LINE NAMES THE LINE THE INNERMOST STOPS AT: the middle log goes on and so does the outermost (four wires, the door answers 1)} \
         [list {door raised 0 answer {1}} {stops {}} {tabs {.drw:4}} {names {}}] \
      XW $::NW {THE DOOR GIVEN OUTSIDE A REPLAY keeps, for its line, the line its file stopped at after the record (2), nothing where the file ran to its end, and its own line again where it was given with a word (7: taken, compared with nothing)} \
         [list {words {{0 0 2} {0 1 {}} {0 0 2}}} {door raised 0 answer {1}} {stops {}} {tabs {.drw:4}} {names {}}]] {
    set ::child_nogui 1
    fixture [string tolower $n]
    set r [child [string tolower $n] n 1 0 [string map [list @END@ $::NEND_NOGUI] $body]]
    set ::child_nogui 0
    check "O2363-$n WITH NO DISPLAY, $what (status; the report)" [nrec $r] [list 0 $exp]
  }
  # the engine's number of an entry; the line a file ended at
  foreach {n body what exp} [list \
      XE $::NX12 {A TAB THE REPLAY MADE FOR A NAME IS CLOSED BY A SCRIPT'S CALL (no line names it) AND A TAB IS MADE LATER AT THE SAME PLACE: THE LATER TAB IS NOT TAKEN FOR THE SESSION'S (an entry holds the number the engine gave its tab, and a number is never given twice): the line that names the session's tab stops the replay and its wire is drawn nowhere} \
         [list {door raised 0 answer {0}} {stops {}} {tabs {.drw:0 .x1.drw:0}} {names {}}] \
      XQ $::NX13 {THE LINE A FILE ENDED AT, for the door's line: a file whose line 2 sources a file that fails at its own line 3 ended at ITS line 2 (the last file of the error's record), and so did a file whose path holds a double quote} \
         [list {words {{0 0 2} {0 0 2}}} {door raised 0 answer {1}} {stops {}} {tabs {.drw:3}} {names {}}]] {
    set ::child_nogui 1
    fixture [string tolower $n]
    set r [child [string tolower $n] n 1 0 [string map [list @END@ $::NEND_NOGUI] $body]]
    set ::child_nogui 0
    check "O2363-$n WITH NO DISPLAY, $what (status; the report)" [nrec $r] [list 0 $exp]
  }
} e]} { puts "FAIL: suite ABORTED (no display) -> $e : FAIL" ; puts $::errorInfo ; incr fail ; set ::child_nogui 0 }

if {!$GUI} {
  puts "skip: O2363-W to O2363-QJ every row but O2363-X1, O2363-XN, O2363-XS, O2363-XT, O2363-XA to O2363-XE, O2363-XQ, O2363-XW, O2363-Y and O2363-Z is a second xschem on the display, driven by real keys (no display: the windows, the keys and the boxes are the display's)"
} elseif {[catch {
  # ── THE ROAD: a Waveforms window, a second schematic window (Ctrl-n), work there, in the
  # first, there again, the second saved and closed, work in the first ──
  # (each session begins with a wire typed for the main sheet: a window made under the pointer
  # before the session's first line gets a line of its own in front of its door's line, issue
  # 2358's file, which is not what these rows are about)
  set W [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
type_in .drw {xschem wire 300 300 400 300}
type_in $w2 {xschem wire 0 200 100 200}
type_in $w2 {xschem save}
update
into .drw
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e] front [front] boxes {[boxes_up]}"
update
type_in .drw {xschem wire 300 350 400 350}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture w
  set r [child w s 1 1 $W]
  set dsk [disk w]
  check "O2363-W1 THE SESSION: a Waveforms window first (it takes the place `.x1`), then a second schematic window by the real key Ctrl-n (`.x2.drw`), a sheet loaded and a wire there, a wire in the main window, a wire in the second again, the second saved and closed by its corner, a wire in the main window. THE LINE OF THE DOOR THAT MADE THE WINDOW IS FOLLOWED BY THE NAME IT GOT (status; the report's keys; the `made` lines, each with the line before it; the lines that name `.x2.drw`; the end)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 0 2] [made w s] [named w s .x2.drw] [last $r]] \
    [list 0 [list {real keys 1} {key ok front .x2.drw} {door 0 front .drw boxes {}}] [list [list {xschem new_schematic create_window {}} {xschem new_schematic made .x2.drw}]] \
          [list {xschem new_schematic made .x2.drw} {xschem new_schematic switch .x2.drw t2.sch sheet} {xschem new_schematic destroy .x2.drw}] \
          {session places 1 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1} bg {}}]
  fixture w
  set r2 [child w r 1 0 $NAGAIN [logfile w s]]
  check "O2363-W2 THAT LOG GIVEN AGAIN in a fresh xschem, where the second window is `.x1.drw`: THE REPLAY GOES ON TO ITS END AND ENDS AS THE SESSION DID: the lines that name `.x2.drw` are carried to the window the replay made, its sheet is saved with both wires, it is closed, and the last wire is drawn in the main window (the replay stopped at that window's line) (status; the door's answer; the end against the session's; the files on the disk against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}] [expr {[disk w] eq $dsk}] $dsk] \
    [list 0 {door raised 0 answer {1} boxes {}} 1 1 {tb:0:1 t2:2:1}]
  set before [unmade w s]
  fixture w
  set r3 [child w o 1 0 $NAGAIN $before]
  check "O2363-W3 A LOG OF BEFORE (the same log with its `made` line taken out, as the code before wrote it), given again in a fresh xschem: IT DOES WHAT IT DID: the replay stops at the second window's line with the sentence it had, and nothing the session did not do is done (status; the door's answer; the end)" \
    [list [lindex $r3 0] [tl [lindex [lindex $r3 1] 0]] [last $r3]] \
    [list 0 [stopd [notopen .x2.drw]] {session places 2 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:1:{R2}:{}:1} bg {}}]
  fixture w
  set r4 [child w e 1 0 "xschem new_schematic create_window {} \$t3\nupdate\nplace\nxschem new_schematic switch .drw\n$NAGAIN" [logfile w s]]
  check "O2363-W4 THAT LOG GIVEN AGAIN IN AN XSCHEM THAT ALREADY HAS A SECOND WINDOW OPEN (it shows another sheet and holds `.x1.drw` here): the replay ends as the session did and the window that was open before is left as it was (status; the door's answer; the end)" \
    [list [lindex $r4 0] [lindex [lindex $r4 1] 0] [last $r4]] \
    [list 0 {door raised 0 answer {1} boxes {}} {session places 2 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1 t3.sch:0:{R3}:{}:0} bg {}}]
  fixture w
  set r5 [child w v 1 0 "vdata 0\nplace\nxschem new_schematic switch .drw\n$NAGAIN" [logfile w s]]
  check "O2363-W5 THAT LOG GIVEN AGAIN WHERE A WAVEFORMS WINDOW IS OPEN (a plot made before the replay: the second window is `.x2.drw` here as in the session): the replay ends as the session did (status; the door's answer; the end against the session's)" \
    [list [lindex $r5 0] [lindex [lindex $r5 1] 0] [expr {[last $r5] eq [last $r]}]] \
    [list 0 {door raised 0 answer {1} boxes {}} 1]

  # ── THE SAME WITH A TAB ──
  set T [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
.tabs.add invoke
update
rep "tab [front]"
type_in .drw "xschem load {$t2}"
update
type_in .drw {xschem wire 0 100 100 100}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 300 300 400 300}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 0 200 100 200}
type_in .drw {xschem save}
update
rep "key [key_at .drw 60 60 Control_L+w] front [front] boxes {[boxes_up]}"
update
type_in .drw {xschem wire 300 350 400 350}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture t
  set r [child t s 1 1 $T]
  set dsk [disk t]
  check "O2363-T1 THE SAME WITH A TAB (the tab bar's `+`) made after the Waveforms window, the tab changed by its real key (Shift-Tab), saved, and closed by the real key Ctrl-w: the `+`'s line is followed by the name the tab got (status; the report's tabs and keys; the `made` lines, each with the line before it; the lines that name `.x2.drw`; the end)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 4] [made t s] [named t s .x2.drw] [last $r]] \
    [list 0 [list {tab .x2.drw} {key ok front .drw} {key ok front .x2.drw} {key ok front .drw boxes {}}] [list [list {xschem new_schematic create} {xschem new_schematic made .x2.drw}]] \
          [list {xschem new_schematic made .x2.drw} {xschem new_schematic switch .x2.drw t2.sch sheet} {xschem new_schematic switch .x2.drw t2.sch sheet} {xschem new_schematic destroy .x2.drw}] \
          {session places 1 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1} bg {}}]
  fixture t
  set r2 [child t r 1 0 $NAGAIN [logfile t s]]
  check "O2363-T2 THAT LOG GIVEN AGAIN in a fresh xschem, where the tab is `.x1.drw`: the replay goes on to its end and ends as the session did (the replay stopped at the tab's line) (status; the door's answer; the end against the session's; the files on the disk against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}] [expr {[disk t] eq $dsk}]] \
    [list 0 {door raised 0 answer {1} boxes {}} 1 1]

  # ── THE WAVEFORMS WINDOW CLOSED BEFORE THE SECOND WINDOW IS MADE: a freed place ──
  set F [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
wviewer::close_window_door $::vk menu
update
main_front
rep "viewer there [vthere] key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
type_in $w2 {xschem save}
update
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e] front [front] boxes {[boxes_up]}"
update
type_in .drw {xschem wire 300 350 400 350}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture f
  set r [child f s 1 1 $F]
  fixture f
  set r2 [child f r 1 0 $NAGAIN [logfile f s]]
  check "O2363-F1 THE WAVEFORMS WINDOW CLOSED BEFORE THE SECOND WINDOW IS MADE (the second takes the freed place `.x1.drw`, in the session and here), the second worked in, saved and closed at once, a wire in the main window: the making line is followed by the name; THAT LOG GIVEN AGAIN passes the Waveforms window's close and then CLOSES THE SECOND WINDOW WHERE ITS MAKING LINE NAMED IT, and ends as the session did (after a passed line that close was refused: no window's line had proven its place) (the two statuses; the session's key; the `made` lines; the door's answer; the end against the session's; the session's end)" \
    [list [lindex $r 0] [lindex $r2 0] [lindex [lindex $r 1] 1] [made f s] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}] [last $r]] \
    [list 0 0 {viewer there 0 key ok front .x1.drw} [list [list {xschem new_schematic create_window {}} {xschem new_schematic made .x1.drw}]] {door raised 0 answer {1} boxes {}} 1 {session places 1 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1} bg {}}]

  # ── TWO WINDOWS MADE AFTER THE WAVEFORMS WINDOW ──
  set D [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w3 [front]
place
type_in $w3 "xschem load {$t3}"
update
type_in $w3 {xschem wire 0 100 100 100}
type_in $w2 {xschem wire 0 200 100 200}
type_in $w3 {xschem wire 0 200 100 200}
type_in $w2 {xschem wire 0 300 100 300}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture d
  set r [child d s 1 1 $D]
  fixture d
  set r2 [child d r 1 0 $NAGAIN [logfile d s]]
  check "O2363-D1 TWO WINDOWS MADE AFTER THE WAVEFORMS WINDOW (the real key Ctrl-n, twice: `.x2.drw` and `.x3.drw`; here `.x1.drw` and `.x2.drw`), work in each, in the first again, in the second again, in the first again: each making line is followed by its name, and THAT LOG GIVEN AGAIN carries every line to its own window (the session's `.x2.drw` is NOT the `.x2.drw` of this xschem) and ends as the session did (the replay stopped at the first window's line: the tab of that name held the other sheet) (the two statuses; the `made` lines; the door's answer; the end against the session's; the session's end)" \
    [list [lindex $r 0] [lindex $r2 0] [made d s] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}] [last $r]] \
    [list 0 0 [list [list {xschem new_schematic create_window {}} {xschem new_schematic made .x2.drw}] [list {xschem new_schematic create_window {}} {xschem new_schematic made .x3.drw}]] {door raised 0 answer {1} boxes {}} 1 {session places 3 front t2.sch level 0 sheets {tb.sch:1:{R1}:{}:1 t2.sch:3:{R2}:{}:1 t3.sch:2:{R3}:{}:1} bg {}}]

  # ── A WINDOW MADE BEFORE THE WAVEFORMS WINDOW, AND ONE AFTER IT ──
  set B [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
set v [vdata 0]
place
type_in .drw {xschem wire 300 300 400 300}
type_in $w2 {xschem wire 0 200 100 200}
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w3 [front]
place
type_in $w3 "xschem load {$t3}"
update
type_in $w3 {xschem wire 0 100 100 100}
type_in $w2 {xschem wire 0 300 100 300}
type_in $w3 {xschem wire 0 200 100 200}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture b
  set r [child b s 1 1 $B]
  fixture b
  set r2 [child b r 1 0 $NAGAIN [logfile b s]]
  check "O2363-B1 A WINDOW MADE BEFORE THE WAVEFORMS WINDOW (`.x1.drw`, the same name in a fresh xschem) AND ONE AFTER IT (`.x3.drw`; `.x2.drw` here), work in both: THE FIRST MAKING LINE HAS NO NAME LINE (no Waveforms window had taken a place then) and its window goes by its name as it did; the second has one, and THAT LOG GIVEN AGAIN ends as the session did (the two statuses; the session's keys; the `made` lines; the door's answer; the end against the session's; the session's end)" \
    [list [lindex $r 0] [lindex $r2 0] [lsearch -all -inline -glob [lindex $r 1] {key *}] [made b s] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}] [last $r]] \
    [list 0 0 [list {key ok front .x1.drw} {key ok front .x3.drw}] [list [list {xschem new_schematic create_window {}} {xschem new_schematic made .x3.drw}]] {door raised 0 answer {1} boxes {}} 1 {session places 3 front t3.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:3:{R2}:{}:1 t3.sch:2:{R3}:{}:1} bg {}}]

  # ── THE CLOSE OF THE WINDOW WHILE IT HOLDS UNSAVED WORK: its box is asked, as it was ──
  set EXITQ {t2.sch: UNSAVED data: want to exit?}
  set U [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
type_in .drw {xschem wire 300 300 400 300}
into .drw
answer_next Return
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e]"
update
rep "asked {$::asked}"
type_in .drw {xschem wire 300 350 400 350}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture u
  set r [child u s 1 1 $U]
  fixture u
  set r2 [child u r 1 0 $NAGAIN [logfile u s]]
  fixture u
  set r3 [child u q 1 0 $OKAGAIN [logfile u s]]
  check "O2363-U1 THE WINDOW CLOSED BY ITS CORNER WHILE IT HOLDS AN UNSAVED WIRE, its box answered OK by the real key Return: the log holds the close's line as it was. THAT LOG GIVEN AGAIN carries the close to the window the replay made, AND ITS BOX IS ASKED THERE, as it was: answered Cancel (a real Escape) the replay stops with nothing closed; answered OK as in the session it ends as the session did (the three statuses; what the session's box asked; the lines that name `.x2.drw`; the door's answer at Cancel; the end there; the door's answer at OK; the end against the session's)" \
    [list [lindex $r 0] [lindex $r2 0] [lindex $r3 0] [lindex [lindex $r 1] 3] [named u s .x2.drw] [tl [lindex [lindex $r2 1] 0]] [last $r2] [lindex [lindex $r3 1] 0] [expr {[last $r3] eq [last $r]}]] \
    [list 0 0 0 "asked {{{$EXITQ} Return}}" [list {xschem new_schematic made .x2.drw} {xschem new_schematic destroy .x2.drw}] \
          "door raised 0 answer {0} boxes {{{$EXITQ} Escape}} stopped {# replay STOPPED in LOG: xschem new_schematic destroy .x2.drw (carried to .x1.drw, the name the session's .x2.drw has here): closed no tab or window (the tab of that name is not in front). No later line was carried out: this xschem is not as the session was.}" \
          {session places 2 front t2.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:1:{R2}:{}:1} bg {}} "door raised 0 answer {1} boxes {{{$EXITQ} Return}}" 1]

  # ── A SESSION THAT NEVER HAD A WAVEFORMS WINDOW WRITES ITS LOG AS IT DID ──
  set K [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
type_in .drw {xschem wire 300 300 400 300}
type_in $w2 {xschem wire 0 200 100 200}
type_in $w2 {xschem save}
update
into .drw
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e] front [front]"
update
type_in .drw {xschem wire 300 350 400 350}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture k
  set r [child k s 1 1 $K]
  check "O2363-K1 A SESSION THAT NEVER HAD A WAVEFORMS WINDOW (the same road without one): ITS LOG IS AS IT WAS, line for line: no `made` line, no word `sheet` (status; the session's key; every line of the log)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 1] [loglines k s 1]] \
    [list 0 {key ok front .x1.drw} [list {xschem wire 400 400 500 400} {xschem new_schematic create_window {}} {xschem load {t2.sch}} {xschem wire 0 100 100 100} {xschem new_schematic switch .drw tb.sch} {xschem wire 300 300 400 300} {xschem new_schematic switch .x1.drw t2.sch} {xschem wire 0 200 100 200} {xschem save} {xschem new_schematic switch .drw tb.sch} {xschem new_schematic destroy .x1.drw} {xschem wire 300 350 400 350}]]

  # ── THE DOORS THAT MAKE A TAB OR A WINDOW, beside a Waveforms window: each door's line is followed by the name ──
  # (the windows first: they are set side by side while no tab is there)
  set L [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
rep "ctrl-n [key_at .drw 60 60 Control_L+n] front [front]"
place
type_in .drw "xschem new_schematic create_window {} {$t4}"
update
place
rep "create_window front [front]"
main_front
.tabs.add invoke
update
rep "plus front [front]"
type_in .drw "xschem new_schematic create {} {$t2}"
update
rep "create front [front]"
type_in .drw "xschem load_new_window {$t3}"
update
rep "load_new_window front [front]"
key_at .drw 60 60 Shift_L+Tab
type_in .drw {xschem wire 300 300 400 300}
key_at .drw 60 60 Shift_L+Tab
type_in .drw {xschem wire 0 100 100 100}
key_at .drw 60 60 Shift_L+Tab
type_in .drw {xschem wire 0 100 100 100}
key_at .drw 60 60 Shift_L+Tab
type_in .drw {xschem wire 0 100 100 100}
type_in .x2.drw {xschem wire 0 100 100 100}
type_in .x3.drw {xschem wire 0 100 100 100}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  # a never-saved sheet's name counts the never-saved sheets of its xschem, a Waveforms window's among them
  proc nonum {x} { regsub -all {untitled-[0-9]+\.sch} $x {untitled.sch} x ; return $x }
  fixture l
  set r [child l s 1 1 $L]
  check "O2363-L1 THE DOORS THAT MAKE A TAB OR A WINDOW, beside a Waveforms window: the real key Ctrl-n, `xschem new_schematic create_window {} <file>` typed in the Command window, the tab bar's `+`, `xschem new_schematic create {} <file>` and `xschem load_new_window <file>` typed; then a wire in every one of them, the tabs reached by the real key Shift-Tab: THE LINE OF EACH DOOR IS FOLLOWED BY THE NAME ITS TAB OR WINDOW GOT, and every one of the five is named again by its own line (status; the report's fronts; the `made` lines, each with the line before it; the places the tabs' and windows' lines name)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end-1] [made l s] [lsort -unique [lmap l [lsearch -all -inline -glob [loglines l s] {xschem new_schematic switch .x*}] {lindex $l 3}]]] \
    [list 0 [list {ctrl-n ok front .x2.drw} {create_window front .x3.drw} {plus front .x4.drw} {create front .x5.drw} {load_new_window front .x6.drw}] \
          [list [list {xschem new_schematic create_window {}} {xschem new_schematic made .x2.drw}] [list {xschem new_schematic create_window {} {t4.sch}} {xschem new_schematic made .x3.drw}] \
                [list {xschem new_schematic create} {xschem new_schematic made .x4.drw}] [list {xschem new_schematic create {} {t2.sch}} {xschem new_schematic made .x5.drw}] \
                [list {xschem load_new_window {t3.sch}} {xschem new_schematic made .x6.drw}]] \
          {.x2.drw .x3.drw .x4.drw .x5.drw .x6.drw}]
  fixture l
  set r2 [child l r 1 0 $NAGAIN [logfile l s]]
  check "O2363-L2 THAT LOG GIVEN AGAIN in a fresh xschem, where every one of those tabs and windows has another name: every line that names one of the five is carried to the tab or window the replay made at its door's line, and the replay ends as the session did (status; the door's answer; the end against the session's, a never-saved sheet's running number apart; the session's end)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[nonum [last $r2]] eq [nonum [last $r]]}] [nonum [last $r]]] \
    [list 0 {door raised 0 answer {1} boxes {}} 1 {session places 6 front t4.sch level 0 sheets {tb.sch:2:{R1}:{}:1 untitled.sch:1:{}:{}:1 t4.sch:1:{x1}:{}:1 untitled.sch:1:{}:{}:1 t2.sch:1:{R2}:{}:1 t3.sch:1:{R3}:{}:1} bg {}}]

  set L3 [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
type_in .drw {xschem new_schematic create ; xschem new_schematic create}
update
rep "tabs [llength [xschem tab_list]] front [front]"
type_in .drw {xschem wire 0 100 100 100}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture l3
  set r [child l3 s 1 1 $L3]
  check "O2363-L3 ONE TYPED LINE THAT MAKES TWO TABS, beside a Waveforms window: NO NAME IS WRITTEN FOR EITHER (one line of the log cannot say which name belongs to which), and their lines go as they did (status; the report's tabs; the `made` lines; the lines of the log that make a tab)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 1] [made l3 s] [lsearch -all -inline -glob [loglines l3 s] {xschem new_schematic create*}]] \
    [list 0 {tabs 8 front .x3.drw} {} [list {xschem new_schematic create ; xschem new_schematic create}]]

  # ── A TAB MADE BY A STEP THAT WRITES NO LINE (a script's call), beside a Waveforms window ──
  # The log's writer names the ONE tab or window made since the live line before: here the
  # script's tab, after the first live line that follows its making (a wire in the main
  # tab). Given again, that line makes no tab: the name is not followed.
  set S [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
xschem new_schematic create {} $t2
update
rep "script's tab [front]"
xschem new_schematic switch .drw
update
rep "back [front]"
type_in .drw {xschem wire 0 100 100 100}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 300 300 400 300}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 0 200 100 200}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture s
  set r [child s s 1 1 $S]
  check "O2363-S1 A TAB MADE BY A SCRIPT'S CALL (no line of the log), then a wire in the main tab, a wire in the script's tab (Shift-Tab, a real key) and a wire in the main tab again: THE NAME OF THE SCRIPT'S TAB FOLLOWS THE NEXT LIVE LINE (the wire in the main tab): it is the one tab made since the live line before (status; the report; the `made` lines, each with the line before it; the lines that name the tab)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [made s s] [named s s .x2.drw]] \
    [list 0 [list {script's tab .x2.drw} {back .drw} {key ok front .x2.drw} {key ok front .drw} {session places 2 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1 t2.sch:1:{R2}:{}:1} bg {}}] [list [list {xschem wire 0 100 100 100} {xschem new_schematic made .x2.drw}]] \
          [list {xschem new_schematic made .x2.drw} {xschem new_schematic switch .x2.drw t2.sch sheet}]]
  fixture s
  set r2 [child s r 1 0 $NAGAIN [logfile s s]]
  check "O2363-S2 THAT LOG GIVEN AGAIN in a fresh xschem, where no script made a tab: the line before the name's line makes no tab here, so the name is not followed: THE REPLAY STOPS AT THE TAB'S LINE with the sentence, and that tab's wire is drawn nowhere (before this issue it stopped there too: no tab of that name is open) (status; the door's answer; the end)" \
    [list [lindex $r2 0] [tl [lindex [lindex $r2 1] 0]] [last $r2]] \
    [list 0 [stopd [gone {xschem new_schematic switch .x2.drw t2.sch sheet} .x2.drw {was not made by the replay: the line before the line that named it made no tab or window here}]] {session places 1 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1} bg {}}]

  # ── WHERE THE LOG CANNOT PROVE ITS WINDOW THE REPLAY STOPS: hand-written logs ──
  proc giv {pair pre log} {
    fixture $pair
    set body [string map [list \n \\n \" \\\" \[ \\\[ \] \\\] \$ \\\$] $log]
    set body [string map {@T2@ $t2 @T3@ $t3 @TB@ $tb} $body]
    return [tl [child $pair a 1 0 "${::LINE}${pre}wfile \[file join \$d l.log\] \"$body\"\nset from \[file join \$d l.log\]\n$::GIVE"]]
  }
  # a `made` line whose line before made nothing here: no entry, the replay goes on; a line that names it later stops
  set r [giv g1 "xschem new_schematic create_window {} \$t3\nxschem new_schematic create_window {} \$t2\nupdate\nxschem new_schematic switch .drw\n" "xschem wire 0 300 100 300
xschem new_schematic made .x2.drw
xschem wire 0 320 100 320
xschem new_schematic switch .x2.drw {@T2@} sheet
xschem wire 0 340 100 340"]
  check "O2363-G1 A `made` LINE WHOSE LINE BEFORE MADE NO TAB OR WINDOW HERE (the session made that window by a step the log does not hold): no entry is made and the replay goes on; A LATER LINE THAT NAMES IT STOPS THE REPLAY, also where a window of that name is open here and shows that sheet (it is not the session's) (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [gone {xschem new_schematic switch .x2.drw t2.sch sheet} .x2.drw {was not made by the replay: the line before the line that named it made no tab or window here}]] $SHORTW {session places 3 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t3.sch:0:{R3}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  set r [giv g2 {} "xschem new_schematic create_window {} {@T2@}
xschem new_schematic made .x2.drw
xschem new_schematic create_window {} {@T3@}
xschem new_schematic made .x2.drw
xschem wire 0 340 100 340"]
  check "O2363-G2 A SECOND `made` LINE WITH A NAME THE REPLAY STILL HOLDS (the session had closed that window by a step the log does not hold): THE REPLAY STOPS THERE (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq {xschem new_schematic made .x2.drw: the replay stops here. The line before this one made .x2.drw here, and the log says it was .x2.drw in the session that wrote the log; but the replay still has .x1.drw open as the session's .x2.drw: the session had closed that one by a step the log does not hold. Nothing was changed by this line. Close the tab or window the session had closed, then give the lines after this one by hand.}] $SHORTW {session places 3 front t3.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t3.sch:0:{R3}:{}:0}}]]
  set r [giv g3 {} "xschem new_schematic create_window {} {@T2@}
xschem new_schematic made .x2.drw
xschem new_schematic switch .drw {@TB@} sheet
xschem new_schematic destroy .x1.drw
xschem wire 0 340 100 340"]
  check "O2363-G3 A LINE WITH A NAME THE LOG NEVER NAMED AS MADE, WHICH HERE IS THE NAME OF THE WINDOW THE REPLAY MADE FOR ANOTHER NAME (a close of `.x1.drw`, where `.x1.drw` here is the session's `.x2.drw`): THE REPLAY STOPS and that window is not closed (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [other {xschem new_schematic destroy .x1.drw} .x1.drw .x2.drw]] $SHORTW {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  set r [giv g4 {} "xschem new_schematic create_window {} {@T2@}
xschem new_schematic made .x2.drw
xschem new_schematic switch .drw {@TB@} sheet
xschem new_schematic switch .x2.drw {@T3@} sheet
xschem wire 0 340 100 340"]
  check "O2363-G4 A WINDOW'S LINE WHOSE NAME THE REPLAY HOLDS, WHERE THAT WINDOW SHOWS ANOTHER SHEET THAN THE LINE NAMES: THE REPLAY STOPS (the sheet is still compared) (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [sheets {xschem new_schematic switch .x2.drw t3.sch sheet} .x2.drw .x1.drw t2.sch t3.sch]] $SHORTW {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  set r [giv g5 {} "xschem new_schematic create_window {} {@T2@}
xschem new_schematic made .x2.drw
xschem new_schematic destroy .x2.drw
xschem wire 0 320 100 320
xschem new_schematic switch .x2.drw {@T2@} sheet
xschem wire 0 340 100 340"]
  check "O2363-G5 A LINE THAT NAMES A WINDOW THE LOG HAS CLOSED: the close is carried to the window the replay made (it goes), the wire after it is drawn in the main window, and THE LINE THAT NAMES THE CLOSED NAME STOPS THE REPLAY (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [gone {xschem new_schematic switch .x2.drw t2.sch sheet} .x2.drw {was closed by a line of the log before this one}]] $SHORTW {session places 1 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1}}]]
  set r [giv g6 {} "xschem new_schematic create {} {@T2@}
xschem new_schematic made .x2.drw
xschem new_schematic detach .x2.drw
xschem new_schematic switch .x2.drw {@T2@} sheet
xschem wire 0 340 100 340"]
  check "O2363-G6 A TAB MADE A WINDOW OF ITS OWN (`detach`): the line is carried to the tab the replay made, and from there on the log's name for it is not followed: THE NEXT LINE THAT NAMES IT STOPS THE REPLAY (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [gone {xschem new_schematic switch .x2.drw t2.sch sheet} .x2.drw {was made a window of its own by a line of the log before this one, and the log's name is not followed after that}]] $SHORTW {session places 2 front t2.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  set r [giv g7 {} "xschem new_schematic create_window {} {@T3@}
xschem wire 0 300 100 300
xschem new_schematic made .x2.drw
xschem new_schematic switch .drw {@TB@} sheet
xschem new_schematic switch .x2.drw {@T3@} sheet
xschem wire 0 340 100 340"]
  check "O2363-G7 A `made` LINE THAT DOES NOT STAND RIGHT AFTER THE LINE THAT MADE A WINDOW HERE (a line of work stands between): no entry is made for it (an entry is made only for the tab or window the line right before made), and the line that names it later stops the replay (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [gone {xschem new_schematic switch .x2.drw t3.sch sheet} .x2.drw {was not made by the replay: the line before the line that named it made no tab or window here}]] $SHORTW {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t3.sch:1:{R3}:{}:1}}]]
  set r [giv g8 {} "xschem new_schematic create_window {} {@T2@} ; xschem new_schematic create_window {} {@T3@}
xschem new_schematic made .x2.drw
xschem new_schematic switch .drw {@TB@} sheet
xschem new_schematic switch .x2.drw {@T3@} sheet
xschem wire 0 340 100 340"]
  check "O2363-G8 A `made` LINE AFTER A LINE THAT MADE TWO WINDOWS HERE: no entry is made (the line cannot say which of the two it names), and the line that names it later stops the replay (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [gone {xschem new_schematic switch .x2.drw t3.sch sheet} .x2.drw {cannot be told from another one: the line before the line that named it made two or more tabs or windows here}]] $SHORTW {session places 3 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t3.sch:0:{R3}:{}:0}}]]
  # ── A LINE OF THE LOG THAT BRINGS A WAVEFORMS WINDOW WHEN IT IS GIVEN AGAIN (a script's line
  # here, the suite's own way to a Waveforms window; in a session's log it is a line such as
  # ASE-L's Session > `Load State`): the replay counts what the log's writer counts ──
  set r [giv hv1 {} "set v \[vdata 0\]
xschem new_schematic made .x2.drw
xschem new_schematic switch .drw
xschem new_schematic switch .x2.drw
xschem wire -10 -50 60 -50"]
  check "O2363-HV1 A LINE THAT BRINGS A WAVEFORMS WINDOW, THEN A `made` LINE (the session's tab was made by a step the log does not hold): THE WAVEFORMS WINDOW IS NOT TAKEN FOR THE SESSION'S TAB: no entry is made, and the line that names the tab with no sheet (`xschem new_schematic switch .x2.drw`, as typed) STOPS THE REPLAY with the sentence; the main window stays in front and the wire is drawn nowhere (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [gone {xschem new_schematic switch .x2.drw} .x2.drw {was not made by the replay: the line before the line that named it brought a Waveforms window here and made no schematic tab or window}]] $SHORTW {session places 1 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0}}]]
  set r [giv hv2 {} "xschem new_schematic create_window {} {@T2@} ; set v \[vdata 0\]
xschem new_schematic made .x3.drw
xschem new_schematic switch .x3.drw {@T2@} sheet
xschem wire 0 340 100 340"]
  check "O2363-HV2 ONE LINE THAT MAKES A SCHEMATIC WINDOW AND BRINGS A WAVEFORMS WINDOW, THEN A `made` LINE: the line made ONE schematic window here (the Waveforms window is not counted), the entry is made for it, the line that names it is carried there and its wire is drawn there (status; the report)" \
    $r [list 0 [list {door raised 0 answer {1} boxes {}} {stop {}} {short {}} {session places 2 front t2.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:1:{R2}:{}:1}}]]
  set r [giv hv3 {} "set v \[vdata 0\]
xschem new_schematic made .x2.drw
xschem new_schematic switch .drw
xschem new_schematic switch .x2.drw {@T2@} sheet
xschem wire 0 340 100 340"]
  check "O2363-HV3 THE SAME WITH A LINE THAT NAMES THE TAB WITH ITS SHEET (a window's line): THE REPLAY STOPS THERE and the sentence does not say that the replay made the tab (it says that the line before the name's line brought a Waveforms window and made no schematic tab or window) (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [gone {xschem new_schematic switch .x2.drw t2.sch sheet} .x2.drw {was not made by the replay: the line before the line that named it brought a Waveforms window here and made no schematic tab or window}]] $SHORTW {session places 1 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0}}]]
  # the same by the line of ASE-L's Session > `Load State`: a library with a bench, a state on
  # disk that says a Waveforms window is open, and a log as a session with Tools > `Launch ASE-L`
  # and Session > `Load State` writes it; the tab the log names was made in the session by a
  # step the log does not hold
  set LSPRE {set repo [file dirname [file dirname [info nameofexecutable]]]
set glib [file join $d glib]
file mkdir [file join $glib bench schematic]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
wfile [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=LP}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\n"
set f [open [file join $d library.defs] w] ; puts $f "DEFINE glib $glib" ; puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]" ; close $f
set ::XSCHEM_LIBRARY_DEFS [file join $d library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $d shared] ; file mkdir $::netlist_dir
xschem load [file join $glib bench schematic bench.sch]
update
library_new_view glib bench ngspice_state9 ngspice_state1
set sp [file normalize [xschem cellview_path glib/bench ngspice_state9]]
set st [ase::state_load $sp]
dict set st design {lib glib cell bench view schematic}
dict set st rundir [file join $d rd] ; file mkdir [file join $d rd]
dict set st viewer {open 1}
ase::state_save $sp $st
set key [ase::session_key glib bench $::ase::untitled_view]
rep "fixture key $key state [file exists $sp]"
wfile [file join $d l.log] "ase::launch_for_current\n[list ase::ui::load_state_replay $key $sp]\nxschem new_schematic made .x2.drw\nxschem new_schematic switch .drw\nxschem new_schematic switch .x2.drw\nxschem wire -10 -50 60 -50"
set from [file join $d l.log]
set rc [catch {replay_action_log_run $::from} a]
update
rep "door raised $rc answer {$a}"
rep "stop {[stopline]}"
set o {} ; foreach {w n} [xschem tab_list] { lappend o $w } ; rep "tabs {$o}"
rep "session [ends]"
catch {foreach k [dict keys $::ase::sessions] { catch {dict set ::ase::sessions $k saved [ase::session_state $k]} ; catch {ase::ui::close $k} ; catch {ase::session_close $k} }}
leave}
  fixture hv4
  set r [tl [child hv4 a 1 0 "${::LINE}$LSPRE"]]
  regsub { front \S+ level } $r { front * level } r
  check "O2363-HV4 THE SAME BY THE LINE OF ASE-L'S Session > `Load State` (the state says a Waveforms window is open, the line brings it when the log is given again), THEN A `made` LINE AND THE TAB'S NAME AS TYPED: the Waveforms window is not taken for the session's tab, the line that names the tab STOPS THE REPLAY with the sentence, and the wire is drawn nowhere (status; the report)" \
    $r [list 0 [list {fixture key glib/bench/(unsaved) state 1} {door raised 0 answer {0}} [stopq [gone {xschem new_schematic switch .x2.drw} .x2.drw {was not made by the replay: the line before the line that named it brought a Waveforms window here and made no schematic tab or window}]] {tabs {.drw .x1.drw}} {session places 1 front * level 0 sheets {{bench.sch:0:{V1 l1 l2}:{}:0}}}]]
  # ── A LOG THAT GIVES ANOTHER LOG AGAIN (the replay door's own line) ──
  foreach {n body} [list a $NA b $NB c $NC d $ND f $NF g $NG h $NH i $NI j $NJ m $NM n $NN o $NO p $NP gone $NGONE] {
    fixture n$n
    set nr($n) [ntail [nrec [child n$n a 1 0 [string map [list @END@ $NEND_GUI] $body]]]]
    why "== nested $n: $nr($n)"
  }
  check "O2363-NA A LOG THAT GIVES ANOTHER LOG AGAIN, on the display: the inner log says that its session had its tab at `.x1.drw`; the outer log's own tab is `.x1.drw` here: THE OUTER LOG'S LATER WIRE IS IN THE OUTER LOG'S OWN TAB, and no name is left when the replay has ended (status; the report)" \
    $nr(a) [list 0 [list {door raised 0 answer {1}} {stops {}} {tabs {.drw:0 .x1.drw:2 .x2.drw:1}} {names {}}]]
  check "O2363-NB AN INNER LINE THAT NAMES A NAME THE OUTER LOG HOLDS (the outer log made a tab and said it was `.x5.drw`; the inner log, which never said that it made `.x5.drw`, names it and draws): THE INNER LOG STOPS AT THAT LINE with the sentence, its wire is drawn nowhere and nothing is closed; THE OUTER LOG STOPS AT THE DOOR'S LINE with a sentence of its own (the door's line, the inner log's line 1, no later line carried out) and ITS LATER WIRE IS DRAWN NOWHERE (status; the report)" \
    $nr(b) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [outerholds {xschem new_schematic switch .x5.drw untitled-1.sch} .x5.drw]} {# replay STOPPED in LOG: [ended inner.log 1]}}" {tabs {.drw:0 .x1.drw:0}} {names {}}]]
  check "O2363-NC AN INNER LOG THAT ENDS BY A STOP (it made a tab, said it was `.x1.drw`, and then names a tab that is not open here, its line 3): THE OUTER LOG STOPS AT THE DOOR'S LINE: its line that names `.x1.drw` and the wire after it are not carried out (the outer log's first wire alone is in its own tab), both sentences are in the Command window and no name is left (status; the report)" \
    $nr(c) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [notopen .x8.drw]} {# replay STOPPED in LOG: [ended inner.log 3]}}" {tabs {.drw:0 .x1.drw:1 .x2.drw:0}} {names {}}]]
  check "O2363-ND THREE LOGS DEEP: the middle and the inner log each say `.x7.drw` for a tab of their own, the outer log names its own `.x1.drw`: EVERY LOG'S LINES ARE DRAWN IN ITS OWN TAB (the outer's four wires, the middle's three, the inner's two) (status; the report)" \
    $nr(d) [list 0 [list {door raised 0 answer {1}} {stops {}} {tabs {.drw:0 .x1.drw:4 .x2.drw:3 .x3.drw:2}} {names {}}]]
  check "O2363-NF AN INNER LINE THAT NAMES A NAME WHICH HERE IS THE TAB THE OUTER LOG MADE FOR ANOTHER NAME (the outer log's `.x5.drw` is `.x1.drw` here; the inner log names `.x1.drw`): THE INNER LOG STOPS AT THAT LINE with the sentence and its wire is drawn nowhere; THE OUTER LOG STOPS AT THE DOOR'S LINE and its later wire is drawn nowhere (status; the report)" \
    $nr(f) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [outerhas {xschem new_schematic switch .x1.drw untitled-1.sch} .x1.drw .x5.drw]} {# replay STOPPED in LOG: [ended inner.log 1]}}" {tabs {.drw:0 .x1.drw:0}} {names {}}]]
  check "O2363-NG THE OUTER LOG'S `made` LINE AFTER THE DOOR'S LINE OF AN INNER LOG THAT MADE TWO TABS: no entry is made (the door's line made two here), and the outer line that names it stops the replay (status; the report)" \
    $nr(g) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [gone {xschem new_schematic switch .x9.drw untitled-1.sch} .x9.drw {cannot be told from another one: the line before the line that named it made two or more tabs or windows here}]}}" {tabs {.drw:1 .x1.drw:0 .x2.drw:0}} {names {}}]]
  check "O2363-NH AN INNER LOG THAT STOPS WHERE NO LOG NAMES A TAB IT MADE (its first line names a tab that is not open here): THE OUTER LOG STOPS AT THE DOOR'S LINE: the door answers 0, the outer log's wire after the door's line is drawn nowhere (one wire, the one before it), and both sentences are in the Command window (status; the report)" \
    $nr(h) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [notopen .x8.drw]} {# replay STOPPED in LOG: [ended inner.log 1]}}" {tabs {.drw:1}} {names {}}]]
  check "O2363-NI AN INNER LINE THAT RAISES AN ERROR OF ITS OWN (the inner log's line 2; its first wire is drawn, its third is not): THE OUTER LOG STOPS AT THE DOOR'S LINE and its later wire is drawn nowhere (two wires: the inner log's first and the outer log's first) (status; the report)" \
    $nr(i) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: a line of the log failed} {# replay STOPPED in LOG: [ended inner.log 2]}}" {tabs {.drw:2}} {names {}}]]
  check "O2363-NJ THREE LOGS DEEP, THE INNERMOST STOPS: the middle log stops at its door's line and THE OUTERMOST LOG STOPS AT ITS DOOR'S LINE, one sentence a log (the innermost's own, the middle's naming the innermost's line 1, the outermost's naming the middle's line 2); the middle log's and the outermost log's later wires are drawn nowhere (two wires: each one's first) (status; the report)" \
    $nr(j) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [notopen .x8.drw]} {# replay STOPPED in LOG: [ended inner.log 1]} {# replay STOPPED in LOG: [ended mid.log 2]}}" {tabs {.drw:2}} {names {}}]]
  check "O2363-NM A DOOR'S LINE THAT NAMES THE LINE ITS SESSION'S REPLAY STOPPED AT, THE INNER LOG STOPS AT THAT LINE: its stop is said, THE OUTER LOG GOES ON AS THE SESSION DID (the door answers 1, the wire after the door's line is drawn) and no second sentence is said (status; the report)" \
    $nr(m) [list 0 [list {door raised 0 answer {1}} "stops {{# replay STOPPED in LOG: [notopen .x8.drw]}}" {tabs {.drw:2}} {names {}}]]
  check "O2363-NN A DOOR'S LINE THAT NAMES ANOTHER LINE THAN THE ONE THE INNER LOG STOPS AT: THE OUTER LOG STOPS AT THE DOOR'S LINE, its sentence naming both lines (it stopped at its line 1 here, at its line 3 in the session) (status; the report)" \
    $nr(n) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [notopen .x8.drw]} {# replay STOPPED in LOG: [ended2 inner.log 1 3]}}" {tabs {.drw:1}} {names {}}]]
  check "O2363-NO A DOOR'S LINE THAT NAMES A LINE, WHERE THE INNER LOG RUNS TO ITS END: THE OUTER LOG STOPS AT THE DOOR'S LINE with the sentence that the log ran to its end here and stopped at its line 2 in the session; the wire after the door's line is drawn nowhere (status; the report)" \
    $nr(o) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [ranend inner.log 2]}}" {tabs {.drw:2}} {names {}}]]
  check "O2363-NP THREE LOGS DEEP, THE MIDDLE LOG'S DOOR'S LINE NAMES THE LINE THE INNERMOST STOPS AT: the innermost's stop is said once, the middle log and the outermost go on to their ends (four wires, the door answers 1) (status; the report)" \
    $nr(p) [list 0 [list {door raised 0 answer {1}} "stops {{# replay STOPPED in LOG: [notopen .x8.drw]}}" {tabs {.drw:4}} {names {}}]]
  check "O2363-NQ A TAB MADE AND CLOSED AGAIN BY ONE LINE OF THE LOG, THEN A `made` LINE: what the line made is read when the line is back, and nothing it made is here: no entry is made (the sentence: the line before made no tab or window here), and a tab made later at the same place is not the session's: the line that names it stops the replay (status; the report)" \
    $nr(gone) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [gone {xschem new_schematic switch .x5.drw} .x5.drw {was not made by the replay: the line before the line that named it made no tab or window here}]}}" {tabs {.drw:0 .x1.drw:0}} {names {}}]]
  # ── a REAL session beside a Waveforms window whose own tab is `.x2.drw`, and a log of a session of two tabs that names ITS `.x2.drw` ──
  set NKS [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
type_in .drw {xschem save}
set v [vdata 0]
place
main_front
type_in .drw {xschem new_schematic create}
rep "made front [front]"
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 300 300 400 300}
type_in .drw {xschem save}
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc tabw {} { set fr [xschem get current_win_path] ; set o {} ; foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o $w:[xschem get wires] } ; xschem new_schematic switch $fr ; return $o }
set inner [file join $d inner.log]
wfile $inner "xschem new_schematic create\nxschem new_schematic create\nxschem new_schematic switch .x2.drw {[file join $d untitled-1.sch]}\nxschem wire 0 0 100 0"
set ::choosers 0 ; set ::chosen $inner
catch {rename ::tk_getOpenFile ::tk_getOpenFile_child}
proc ::tk_getOpenFile {args} { incr ::choosers ; return $::chosen }
rep "pick [menu_pick .menubar.tools {Replay action log...}] choosers $::choosers front [front] boxes {[boxes_up]}"
update
type_in .drw {xschem wire 0 200 100 200}
update
rep "tabs {[tabw]} front [front] bg {$::bgerrs}"
foreach {w n} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
leave}]
  set NKR "${NPRE}[string map [list @END@ $NEND_GUI] {set rc [catch {replay_action_log_run $::from} a]
update
rep "door raised $rc answer {$a}"
rep "stops {[stops]}"
rep "tabs {[tabw]}"
rep "names {$::replay_names}"
@END@}]"
  fixture nk
  set r [child nk s 1 1 $NKS]
  set kl [nrec [loglines nk s]]
  why "== nested k session: $r\n   log: $kl"
  check "O2363-NK1 A REAL SESSION beside a Waveforms window, with a tab of its own made by a typed line (`.x2.drw`): Tools > `Replay action log...` picked in the menu gives a log of a session of two tabs that names ITS `.x2.drw` and draws there: IN THE SESSION THAT LINE WENT, BY ITS NAME, TO THE SESSION'S OWN TAB (the inner log's wire and the wire drawn by hand after it are both there), and the session's log holds the door's line and, after it, the hand's wire alone (status; the report; the name's line is in the log; the log's last two lines)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [expr {[lsearch -exact $kl {xschem new_schematic made .x2.drw}] >= 0}] [lrange $kl end-1 end]] \
    [list 0 [list {made front .x2.drw} {key ok front .drw} {pick 1 choosers 1 front .x2.drw boxes {}} {tabs {.drw:2 .x1.drw:0 .x2.drw:2 .x3.drw:0 .x4.drw:0} front .x2.drw bg {}}] 1 \
          [list {replay_action_log_run inner.log <record>} {xschem wire 0 200 100 200}]]
  fixture nk
  set r2 [ntail [nrec [child nk r 1 0 $NKR [logfile nk s]]]]
  why "== nested k replay: $r2"
  check "O2363-NK2 THAT LOG GIVEN AGAIN in a fresh xschem, where the session's own tab is `.x1.drw` and the inner log's first tab is `.x2.drw`: THE INNER LOG STOPS AT ITS LINE 3 (the name is one the outer log holds), THE OUTER LOG STOPS AT THE DOOR'S LINE, and THE WIRE THE SESSION DREW BY HAND AFTER IT IS DRAWN NOWHERE (no tab but the main one holds a wire); both sentences are in the Command window (status; the report)" \
    $r2 [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [outerholds {xschem new_schematic switch .x2.drw untitled-1.sch} .x2.drw]} {# replay STOPPED in LOG: [ended inner.log 3]}}" {tabs {.drw:2 .x1.drw:0 .x2.drw:0 .x3.drw:0}} {names {}}]]
  # ── A DOOR'S LINE WITH ITS WORD, WHERE THE LOG IT GIVES IS A SESSION'S OWN LOG (with its quit
  # line): real sessions. Session A beside a Waveforms window: a second window by Ctrl-n, a
  # sheet and an unsaved wire there, wires in the main window, the window closed by its corner
  # (its box answered OK), a wire, File > `Quit Xschem` by its command (the sheets marked
  # saved by a script's call first, so the quit asks nothing). Session B, a fresh xschem:
  # Tools > `Replay action log...` with A's log, the close's box answered Cancel (the replay
  # stops there), a wire by hand in the main window and one in the window that stayed open,
  # the quit. Session C: the same door, the close's box answered OK and the quit line's box
  # of A's log answered Cancel (xschem stays; no stop: the door's line has no word). ──
  set QEND "foreach {w n} \[xschem tab_list\] { catch { xschem new_schematic switch \$w ; xschem set_modify 0 } }\ncatch { xschem new_schematic switch .drw }\nquit_xschem"
  set QA [string map [list @KEYS@ $KEYS @QEND@ $QEND] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
type_in .drw {xschem wire 300 300 400 300}
into .drw
answer_next Return
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e]"
update
rep "asked {$::asked}"
type_in .drw {xschem wire 300 350 400 350}
update
rep "session [ends] bg {$::bgerrs}"
@QEND@}]
  set QPICK {set ::choosers 0 ; set ::chosen $::from
catch {rename ::tk_getOpenFile ::tk_getOpenFile_child}
proc ::tk_getOpenFile {args} { incr ::choosers ; return $::chosen }
}
  set QB [string map [list @KEYS@ $KEYS @AK@ $AKEYS @PICK@ $QPICK @QEND@ $QEND] {@KEYS@@AK@@PICK@answer_keys {Escape}
rep "pick [menu_pick .menubar.tools {Replay action log...}] choosers $::choosers"
if {$::ak ne {}} { after cancel $::ak }
update
rep "asked [llength $::asked] stops {[stops]}"
set w2 {} ; foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { set w2 $w } }
type_in .drw {xschem wire 300 450 400 450}
type_in $w2 {xschem wire 0 200 100 200}
update
rep "session [ends] bg {$::bgerrs}"
@QEND@}]
  set QC [string map [list @KEYS@ $KEYS @AK@ $AKEYS @PICK@ $QPICK @QEND@ $QEND] {@KEYS@@AK@@PICK@answer_keys {Return Escape}
rep "pick [menu_pick .menubar.tools {Replay action log...}] choosers $::choosers"
if {$::ak ne {}} { after cancel $::ak }
update
rep "asked [llength $::asked] stops {[stops]}"
type_in .drw {xschem wire 300 450 400 450}
update
rep "session [ends] bg {$::bgerrs}"
@QEND@}]
  set QR [string map [list @AK@ $AKEYS] {@AK@answer_keys {@ANS@}
set rc [catch {replay_action_log_run $::from} a]
if {$::ak ne {}} { after cancel $::ak }
update
rep "door raised $rc answer {$a} asked [llength $::asked]"
rep "stops {[stops]}"
rep "session [ends] bg {$::bgerrs}"
leave}]
  proc wires_of {r} { return [regsub {front \S+ level \d+ } [last $r] {}] }
  proc ended_at {log line} { set n 0 ; foreach l [split [rbin $log] \n] { incr n ; if {$l eq $line} { return $n } } ; return none }
  fixture q
  set ra [child q a 1 1 $QA]
  set la [logfile q a] ; set lla [loglines q a]
  set nclose [ended_at $la {xschem new_schematic destroy .x2.drw}]
  why "== q/a: $ra\n   log: $lla\n   the close's line is the log's line $nclose"
  check "O2363-QA SESSION A, a session's own log with its quit line: beside a Waveforms window a second window (Ctrl-n), a sheet and an unsaved wire there, the window closed by its corner (its box answered OK), File > `Quit Xschem` by its command: the session ends at status 0, its log holds the close's line and ends with the quit line (status; the close's line is in the log; the log's last line)" \
    [list [lindex $ra 0] [expr {[lsearch -exact $lla {xschem new_schematic destroy .x2.drw}] >= 0}] [lindex $lla end]] [list 0 1 {xschem exit closewindow force}]
  fixture q
  set rb [child q b 1 1 $QB $la]
  set llb [ntail [nrec [loglines q b]]]
  why "== q/b: $rb\n   log: $llb"
  check "O2363-QB SESSION B, a fresh xschem: Tools > `Replay action log...` gives A's log, the close's box is answered Cancel and THE REPLAY STOPS AT THE CLOSE'S LINE; a wire by hand in the main window, one in the window that stayed open, the quit: THE DOOR'S LINE HOLDS, AFTER THE RECORD, THE LINE OF A'S LOG THE REPLAY STOPPED AT (the close's line), then the hand's lines and the quit line (status; one box asked and one stop said; the log's first line; its last two lines)" \
    [list [lindex $rb 0] [tl [lindex [lindex $rb 1] 2]] [string match "replay_action_log_run *[file tail $la] <record> $nclose" [lindex $llb 0]] [lrange $llb end-1 end]] \
    [list 0 "asked 1 stops {{# replay STOPPED in LOG: xschem new_schematic destroy .x2.drw (carried to .x1.drw, the name the session's .x2.drw has here): closed no tab or window (the tab of that name is not in front). No later line was carried out: this xschem is not as the session was.}}" \
          1 [list {xschem wire 0 200 100 200} {xschem exit closewindow force}]]
  set lb [logfile q b]
  fixture q
  set r1 [ntail [nrec [child q c 1 0 [string map {@ANS@ {Escape Escape}} $QR] $lb]]]
  why "== q/c: $r1"
  check "O2363-QC B'S LOG GIVEN AGAIN WITH THE SAME ANSWERS (the close's box Cancel; B's own quit line asks and is answered Cancel): A's log stops at the line the door's line names, the door's line answers 0, AND THE REPLAY GOES ON AND ENDS AS SESSION B DID: both wires drawn by hand are where the session's were (status; the door, two boxes; the one stop; every sheet with its wires against the session's: the window in front is left out, a quit line answered Cancel leaves the window it asked for in front)" \
    [list [lindex $r1 0] [lindex [lindex $r1 1] 0] [llength [lindex [lindex [lindex $r1 1] 1] 1]] [expr {[wires_of $r1] eq [wires_of $rb]}]] [list 0 {door raised 0 answer {0} asked 2} 1 1]
  fixture q
  set r2 [ntail [nrec [child q d 1 0 [string map {@ANS@ {Return Escape Escape}} $QR] $lb]]]
  why "== q/d: $r2"
  check "O2363-QD B'S LOG GIVEN AGAIN WITH OTHER ANSWERS (the close's box OK: A's log goes on PAST the line the door's line names, to its quit line, whose box is answered Cancel: xschem stays): THE DOOR'S LINE STOPS with the sentence that A's log ran to its end here and stopped at that line in the session; NO LATER LINE OF B'S LOG IS CARRIED OUT: the wires B drew by hand are drawn nowhere (the main window holds the three wires of A's log, the window is closed), and no third box is asked (status; the report)" \
    $r2 [list 0 [list {door raised 0 answer {0} asked 2} "stops {{# replay STOPPED in LOG: [ranend [file tail $la] $nclose]}}" {session places 1 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1} bg {}}]]
  fixture q
  set rc3 [child q e 1 1 $QC $la]
  set llc [ntail [nrec [loglines q e]]]
  why "== q/e: $rc3\n   log: $llc"
  check "O2363-QE SESSION C, a fresh xschem: the same door, the close's box answered OK and the box of A's quit line answered Cancel (xschem stays): the replay did not stop at a line, AND THE DOOR'S LINE HOLDS NO WORD after the record; then a wire by hand and the quit (status; two boxes asked and no stop said; the log's first line; its last two lines)" \
    [list [lindex $rc3 0] [lindex [lindex $rc3 1] 2] [string match "replay_action_log_run *[file tail $la] <record>" [lindex $llc 0]] [lrange $llc end-1 end]] \
    [list 0 {asked 2 stops {}} 1 [list {xschem wire 300 450 400 450} {xschem exit closewindow force}]]
  fixture q
  set r3 [ntail [nrec [child q f 1 0 [string map {@ANS@ {Return Escape Escape}} $QR] [logfile q e]]]]
  why "== q/f: $r3"
  check "O2363-QF C'S LOG GIVEN AGAIN WITH THE SAME ANSWERS: a door's line with no word whose log ends at its answered quit line answers 0 and the log that holds it goes on, as before: it ends as session C did, with no stop said (status; the door, three boxes; no stop; every sheet with its wires against the session's)" \
    [list [lindex $r3 0] [lindex [lindex $r3 1] 0] [lindex [lindex $r3 1] 1] [expr {[wires_of $r3] eq [wires_of $rc3]}]] [list 0 {door raised 0 answer {0} asked 3} {stops {}} 1]
  # ── the outer `made` after the door's line: a REAL session (Tools > `Replay action log...` beside a Waveforms window) ──
  # ── A DOOR'S LINE WITH A WORD, AND AN INNER LOG THAT ENDS AT A QUIT LINE THAT IS NOT CARRIED
  # OUT: the sentence says where the quit line stands against the line the word names ──
  # a refused `xschem exit force` (the sheet in front held unsaved work before the replay
  # began) as the inner log's line 2; the door's line names the line 3, 2 or 1
  set NFORCE "${NPRE}[string map {@X@ {}} {xschem wire 0 300 100 300
wfile $inner "xschem wire 0 0 100 0\nxschem exit force\nerror {a line of the log failed}\nxschem wire 0 50 100 50"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner] @W@\nxschem wire 0 200 100 200"
}]$NRUN"
  foreach w {3 2 1} {
    fixture qf$w
    set qf($w) [ntail [nrec [child qf$w a 1 0 [string map [list @END@ $NEND_GUI @W@ $w] $NFORCE]]]]
    why "== refused exit force, the word $w: $qf($w)"
  }
  check "O2363-QG A DOOR'S LINE WITH A WORD, THE INNER LOG ENDS AT A REFUSED `xschem exit force` BEFORE THE LINE THE WORD NAMES (the word 3, the refused line 2): THE DOOR'S LINE STOPS and its sentence names both lines: that log stopped at its line 2, and at its line 3 in the session; it does not say that the log ran to its end or that a line was carried out that the session never carried out; the outer wire after the door's line is drawn nowhere (status; the report)" \
    $qf(3) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [ended2 inner.log 2 3]}}" {tabs {.drw:3}} {names {}}]]
  check "O2363-QH THE SAME WHERE THE REFUSED LINE IS THE LINE THE WORD NAMES (the word 2): the log stopped at the line its session's replay stopped at: the door's line is met, the door says nothing more and THE OUTER LOG GOES ON: its wire after the door's line is drawn (status; the report)" \
    $qf(2) [list 0 [list {door raised 0 answer {1}} {stops {}} {tabs {.drw:4}} {names {}}]]
  check "O2363-QI THE SAME WHERE THE REFUSED LINE STANDS AFTER THE LINE THE WORD NAMES (the word 1): the log went on past that line: THE DOOR'S LINE STOPS with the sentence as it was: that log ran to its end here, and stopped at its line 1 in the session; the outer wire is drawn nowhere (status; the report)" \
    $qf(1) [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [ranend inner.log 1]}}" {tabs {.drw:3}} {names {}}]]
  # a quit line that asks (`xschem exit closewindow force`), answered Cancel by a real key so
  # that xschem stays, as the inner log's line 2; the door's line names the line 3
  set NASKED "answer_next Escape 400\n${NPRE}[string map {@X@ {}} {wfile $inner "xschem wire 0 0 100 0\nxschem exit closewindow force\nerror {a line of the log failed}"
wfile $outer "xschem wire 0 100 100 100\n[doorline $inner] 3\nxschem wire 0 200 100 200"
}]$NRUN"
  fixture qj
  set qj [ntail [nrec [child qj a 1 0 [string map [list @END@ "if {\$::an_id ne {}} { after cancel \$::an_id }\nrep \"asked \[llength \$::asked\]\"\nleave"] $NASKED]]]]
  why "== asked quit line before the word's line: $qj"
  check "O2363-QJ A DOOR'S LINE WITH A WORD, THE INNER LOG ENDS AT A QUIT LINE THAT ASKS AND IS ANSWERED Cancel (xschem stays), BEFORE THE LINE THE WORD NAMES (the word 3, the quit line 2): THE DOOR'S LINE STOPS and its sentence names both lines; the outer wire after the door's line is drawn nowhere; one box was asked (status; the report)" \
    $qj [list 0 [list {door raised 0 answer {0}} "stops {{# replay STOPPED in LOG: [ended2 inner.log 2 3]}}" {tabs {.drw:2}} {names {}} {asked 1}]]
  set NES [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
type_in .drw {xschem save}
set v [vdata 0]
place
main_front
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
set inner [file join $d inner.log]
wfile $inner "xschem new_schematic create {} {$t2}\nxschem wire 0 100 100 100"
set ::choosers 0 ; set ::chosen $inner
catch {rename ::tk_getOpenFile ::tk_getOpenFile_child}
proc ::tk_getOpenFile {args} { incr ::choosers ; return $::chosen }
rep "pick [menu_pick .menubar.tools {Replay action log...}] choosers $::choosers front [front] boxes {[boxes_up]}"
update
type_in .drw {xschem wire 0 200 100 200}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 300 300 400 300}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 0 300 100 300}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture ne
  set r [child ne s 1 1 $NES]
  check "O2363-NE1 A REAL SESSION beside a Waveforms window: Tools > `Replay action log...` picked in the menu (the chooser is a stand-in that gives the file), the log it gives again makes a tab and draws there; then a wire in that tab, in the main tab and in that tab again (Shift-Tab, a real key): THE DOOR'S OWN LINE IS FOLLOWED BY THE NAME OF THE TAB THE INNER LOG MADE (status; the report; the log's lines, the record of the door's line apart)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [nrec [loglines ne s]]] \
    [list 0 [list {pick 1 choosers 1 front .x2.drw boxes {}} {key ok front .drw} {key ok front .x2.drw} {session places 2 front t2.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:3:{R2}:{}:1} bg {}}] \
          [list {xschem wire 400 400 500 400} {xschem save} {replay_action_log_run inner.log <record>} {xschem new_schematic made .x2.drw} {xschem wire 0 200 100 200} {xschem new_schematic switch .drw tb.sch sheet} {xschem wire 300 300 400 300} {xschem new_schematic switch .x2.drw t2.sch sheet} {xschem wire 0 300 100 300}]]
  fixture ne
  set r2 [child ne r 1 0 $NAGAIN [logfile ne s]]
  check "O2363-NE2 THAT LOG GIVEN AGAIN in a fresh xschem, where the tab the inner log makes is `.x1.drw`: the tab made while the inner log runs counts for the door's line of the outer log, so the outer log's name is kept for it, its lines are carried there and the replay ends as the session did (status; the door's answer; the end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
    [list 0 {door raised 0 answer {1} boxes {}} 1]
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
check "O2363-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; with a display the count of children is not 0)" \
  [list $left [expr {!$GUI || [llength $::children] > 0}]] [list {} 1]

# the pointer back where this suite found it (here, after the rows' own `catch`, so that a
# row that failed or a suite that stopped early leaves it there too)
if {$GUI && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
  catch {exec python3 [file join $here real_keys.py] $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
  update
}
if {$::home_is_test} {
  check "O2363-Y THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
  puts "skip: O2363-Y the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
