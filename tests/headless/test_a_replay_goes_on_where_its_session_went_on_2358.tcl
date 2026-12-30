# test_a_replay_goes_on_where_its_session_went_on_2358.tcl -- issue 2358: A REPLAY GOES ON WHERE
# ITS SESSION WENT ON. Four lines of the session log at which a replay stopped (or stood at a
# box) where the session had gone on:
#
# 1. A MARKER SET IN A WAVEFORMS WINDOW (the key `m` over a waveform). The engine wrote the
#    line `xschem graph_marker add_at ...`, which names no window. Given again it was carried
#    out in whatever window was in front: in a Waveforms window (read-only for its whole life)
#    it was refused with `schematic is read-only`, and the replay stopped. Now the viewer
#    writes the marker's line itself, with its window's name (wviewer::marker_line,
#    src/wave_viewer.tcl): the marker is set where that window is there, and where it is not
#    (a replay starts no simulation) the line is passed with a note and the replay goes on.
# 2. THE CLOSE OF A WAVEFORMS WINDOW: File > `Close Window` and the window's corner wrote the
#    engine's line `xschem new_schematic destroy <place>`. Given again in a fresh xschem,
#    which holds no Waveforms window, that line stopped the replay (or closed the schematic
#    window of that name). Now, whatever road the window goes by, the log gets the viewer's
#    own line (`wviewer::close <name>`), once, which is passed with a note where the window
#    is not open.
# 3. A WINDOW WHOSE NAME DIFFERS IN A FRESH START: a schematic tab or window made after a
#    Waveforms window had taken a place. Its line ends with the word `sheet`; where the place
#    of its name shows that sheet and no other tab or window does, the line PROVES its place.
#    A LOG THAT DOES NOT SAY WHICH NAME THE TAB OR WINDOW GOT (a log written before issue
#    2363) stops at such a window's line as it did (the name is not open here, or shows
#    another sheet), and says so: no line is carried to another window than the one of its
#    name (rows `N2b`, `N8b`, `B3b`). A log that says it (issue 2363: the line `xschem
#    new_schematic made <name>` right after the making line) is carried to the tab or window
#    the replay made at that line, and ends as the session did (rows `N2`, `N7`, `N8`, `N9`,
#    `P2`, `R5c`, `R6b`; issue 2363's own suite holds the rest).
# 4. AFTER A LINE THE REPLAY PASSES (1 and 2: there it goes on where it stopped before) A LINE
#    THAT NAMES A WINDOW NEEDS ITS PROOF: a window's line is carried out only where it proves
#    its place; a line of a place alone, a close, `detach` and `switch_no_tcl_ctx` only where
#    the place is proven (a line that goes to the main window `.drw` goes by its name: that
#    name is never another window's); a line that goes by the order of the places or of the visits
#    (`xschem exit`, `destroy_all`, `switch previous`, next_tab, prev_tab) only where one
#    schematic tab or window is open. Else the line is not carried out and the replay stops
#    with one sentence. Up to the first passed line every line goes by its name, as it always
#    did (also where that closes another window than the session closed: rows `P2b`, `P3`).
#    AN ANSWERED CLOSE IS NOT BUILT HERE: a close whose box was answered writes the line it
#    wrote, and given again it asks its box (rows `B`); the word `force` after a close line's
#    place is no word of the command: such a line asks its box, typed or from a script.
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on the display
# (the windows, the keys and the boxes are the display's): without a display the rows print a
# `skip:` line. The sessions are driven by REAL keys and a REAL pointer (the X server's own:
# tests/headless/real_keys.py) with the tabs on and the Cadence key file sourced; a log is
# given again in one more fresh xschem, on the files as they were, through the door's own
# runner (replay_action_log_run). No sheet of the tree is saved: the sheets are files written
# into this suite's scratch folder.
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
set scratch [test_scratch replay_goes_on_2358]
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
# (O2358_WHY=<a file> in the environment: every child's status, report and log are added to it)
proc why {s} {
  if {![info exists ::env(O2358_WHY)] || $::env(O2358_WHY) eq {}} { return }
  set f [open $::env(O2358_WHY) a] ; puts $f $s ; close $f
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
  why "== $pair/$tag: status $st\n   report: [join $rep "\n           "]\n   log: [expr {$log ? [join [loglines $pair $tag 1] "\n        "] : {(none)}}]"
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
set PASSED_M {# replay: this line was passed: wviewer::marker ms/tbv/s1 add_at 0 0 0 <point> <x> <y>: the Waveforms window it names is not open here, so it did nothing. Open that window (a run or a plot of the session), then give the line by hand.}
set PASSED_C {# replay: this line was passed: wviewer::close ms/tbv/s1: the Waveforms window it names is not open here, so it did nothing.}
set END1 {# replay of LOG: 1 line of a Waveforms window was passed (that window is not open here).}
set SHORT1 {The replay did not carry out 1 request; see the Command window}

# ── WITHOUT A DISPLAY (every arm): a log with a marker's line and a close's line of a Waveforms
# window that is not open, then a wire: the replay ends at exit 0 with both notes in its output ──
if {[catch {
  fixture x
  set ::child_nogui 1
  set r [child x n 1 0 "proc wfile {p body} { set f \[open \$p w\]; puts \$f \$body; close \$f }\nwfile \[file join \$d x.log\] \"wviewer::marker no/such/view add_at 0 0 0 10 2.5e-09 0.25\\nwviewer::close no/such/view\\nxschem wire 0 0 100 0\"\nset rc \[catch {replay_action_log_run \[file join \$d x.log\]} a\]\nrep \"door raised \$rc answer {\$a} wires \[xschem get wires\]\"\nxschem set_modify 0\nexit 0"]
  set ::child_nogui 0
  set out [rbin [file join $scratch x n out.txt]]
  check "O2358-X1 WITH NO DISPLAY a log that holds a marker's line and a close's line of a Waveforms window that is not open, then a wire, IS GIVEN AGAIN TO ITS END: the door answers 1, the wire is drawn, xschem ends at status 0, and its output holds the note of each line that was passed and the end sentence with their count (status; the report; the two notes in the output; the end sentence in the output)" \
    [list [lindex $r 0] [lindex $r 1] \
          [regexp -all -line {^# replay: this line was passed: wviewer::(marker|close) no/such/view} $out] \
          [regexp -all -line {^# replay of \{[^\}]*x\.log\}: 2 lines of a Waveforms window were passed \(that window is not open here\)\.$} $out]] \
    [list 0 [list {door raised 0 answer {1} wires 1}] 2 1]
} e]} { puts "FAIL: suite ABORTED (no display) -> $e : FAIL" ; puts $::errorInfo ; incr fail ; set ::child_nogui 0 }

if {!$GUI} {
  puts "skip: O2358-M to O2358-B every row but O2358-X1 and O2358-Z is a second xschem on the display, driven by real keys (no display: the windows, the keys and the boxes are the display's)"
} elseif {[catch {
  # ── 1. A MARKER SET IN A WAVEFORMS WINDOW ──
  fixture mk
  set r [child mk s 1 1 "${KEYS}set v \[vdata\]\nrep \"key \[vkey m\] markers \[markers\]\"\n$WORK"]
  check "O2358-M1 THE SESSION: a Waveforms window with a waveform, the real pointer over it and THE REAL KEY `m`: one marker; then in the sheet a real click on R1, the real Delete key, the real key `u`. THE MARKER'S LINE IS THE VIEWER'S OWN AND NAMES ITS WINDOW (it was the engine's `xschem graph_marker add_at ...`, which names none) (status; the report's first two lines; the log's lines)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 0 1] [loglines mk s]] \
    [list 0 [list {real keys 1} {key ok markers 1}] [list {wviewer::marker ms/tbv/s1 add_at 0 0 0 <point> <x> <y>} {xschem select_at <place>} {xschem delete}]]
  fixture mk
  set r2 [child mk r 1 0 $AGAIN [logfile mk s]]
  check "O2358-M2 THAT LOG GIVEN AGAIN in a fresh xschem, WHICH HOLDS NO WAVEFORMS WINDOW: the marker's line is PASSED WITH A NOTE, the replay goes on to its end and ends as the session did, also one key further on; the note and the end sentence are in the Command window and the short line where the designer looks says the count (it was carried out by the sheet in front, with no word) (status; the door's answer; the notes and the short line; the end against the session's, and after `u`)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [lindex [lindex $r2 1] 1] [expr {[sess $r2] eq [sess $r]}]] \
    [list 0 {door raised 0 answer {1} boxes {}} "notes {[list $PASSED_M $END1]} status {$SHORT1}" 1]
  fixture mk
  set r3 [child mk v 1 0 "vdata\nxschem new_schematic switch .drw\nset a \[again\]\nrep \"door \$a markers \[markers\] notes {\[notes\]}\"\nleave" [logfile mk s]]
  check "O2358-M3 THAT LOG GIVEN AGAIN WHERE THE WAVEFORMS WINDOW IS OPEN (the sheet in front): THE MARKER IS SET IN THE WAVEFORMS WINDOW as in the session, and nothing is passed (the line was carried out by the sheet: no marker) (status; the report)" \
    $r3 [list 0 [list {door raised 0 answer {1} boxes {} markers 1 notes {}}]]
  fixture mk
  set r4 [child mk c 1 0 "set a \[again\]\nvdata\nrep \"before the cure: markers \[markers\]\"\nciw_type \[string map {<point> 10 <x> 2.5e-09 <y> 0.25} {wviewer::marker ms/tbv/s1 add_at 0 0 0 <point> <x> <y>}\]\nupdate\nrep \"after the line by hand: markers \[markers\]\"\nleave" [logfile mk s]]
  check "O2358-M4 THE CURE THE NOTE NAMES, FOLLOWED: after the replay the Waveforms window is opened and the passed line is typed in the Command window: the marker is set (status; the report)" \
    $r4 [list 0 [list {before the cure: markers 0} {after the line by hand: markers 1}]]

  # ── the family: every line a Waveforms window writes, alone in a file, given again where its window is not open ──
  set FAM {
    {wviewer::reload no/such/view} {wviewer::overlay_latest no/such/view} {wviewer::add_graph no/such/view}
    {wviewer::new_subwin no/such/view} {wviewer::close_subwin no/such/view 0} {wviewer::clear_target_subwin no/such/view}
    {wviewer::keep_strips {0} no/such/view} {wviewer::set_plot_mode append no/such/view} {wviewer::set_target_strip 0 no/such/view}
    {wviewer::move_strip 0 1 no/such/view} {wviewer::move_trace 0 0 1 no/such/view} {wviewer::move_traces {{0 0}} 1 no/such/view}
    {wviewer::move_trace_to_new_strip 0 0 no/such/view} {wviewer::split_strip 0 no/such/view} {wviewer::undo no/such/view}
    {wviewer::redo no/such/view} {wviewer::clear_all no/such/view} {wviewer::grid_toggle 1 no/such/view}
    {wviewer::grid_toggle_subwin 1 no/such/view} {wviewer::set_text_size 12 no/such/view {}} {wviewer::rawbar_load no/such/view /no/such/file.raw}
    {wviewer::browser_descend_path no/such/view x1} {wviewer::signals_to_schematic no/such/view {} {} {} {}} {wviewer::browser_toggle 1 no/such/view}
    {wviewer::delete_all_markers no/such/view} {wviewer::delete_empty_strips no/such/view} {wviewer::delete_items {0} {} {} no/such/view}
    {wviewer::set_wave_hilights {} no/such/view} {wviewer::set_case_mode no/such/view sensitive} {wviewer::fit no/such/view}
    {wviewer::zoom_step no/such/view in 0 100 100 x} {wviewer::zoom_to no/such/view {{0 0 1e-9 {} {}}}} {wviewer::pan_x no/such/view left 0}
    {wviewer::apply_range no/such/view 0 {} {} 0 1 pan} {wviewer::axes_apply no/such/view 0 {x1 0 x2 1}} {wviewer::set_axis_scale no/such/view 0 x 1}
    {wviewer::select_tab 1 no/such/view} {wviewer::new_tab no/such/view} {wviewer::close_tab 1 no/such/view} {wviewer::close no/such/view}
    {wviewer::paste_payload {} {} {} no/such/view {} kind2} {xschem graph_axis_zoom 0 x 0 1e-9}
    {wviewer::marker no/such/view add_at 0 0 0 10 2.5e-09 0.25} {wviewer::marker no/such/view anchor 1 0 12 3e-09 0.3}
    {wviewer::marker no/such/view label 1 10 10} {wviewer::marker no/such/view delete 1}
  }
  set OLDM {
    {xschem graph_marker add_at 0 0 0 10 2.5e-09 0.25} {xschem graph_marker anchor 1 0 12 3e-09 0.3}
    {xschem graph_marker label 1 10 10} {xschem graph_marker delete 1} {xschem graph_marker delete -all 0}
  }
  set FBODY "proc wfile {p body} { set f \[open \$p w\]; puts \$f \$body; close \$f }\nset stops {} ; set n 0\nforeach l \$::lines {\n  set f \[file join \$d one.log\]\n  wfile \$f \$l\n  incr n\n  set a \[catch {replay_action_log_run \$f} r\]\n  if {\$a != 0 || \$r != 1} { lappend stops \$l }\n}\nrep \"lines \$n stopped at {\$stops}\"\nrep \"session \[ends\]\"\nleave"
  foreach {tag ro what} {w 0 {a sheet that can be edited} ro 1 {A READ-ONLY SHEET (where the engine's marker lines were refused with `schematic is read-only` and the replay stopped)}} {
    fixture fam$tag
    set r [child fam$tag n 1 0 "set ::lines {$FAM}\nxschem set readonly $ro\n$FBODY"]
    check "O2358-F[string toupper $tag] THE FAMILY, in a fresh xschem on $what: every line a Waveforms window writes into the log (strips, waveforms, zoom, pan, axes, tabs, markers, the close), each alone in a file and given again where its window is not open: NONE STOPS THE REPLAY and the sheet is as it was (status; the count of lines and the lines that stopped; the sheet)" \
      $r [list 0 [list "lines [llength $FAM] stopped at {}" {session places 1 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0}}]]
  }
  fixture famold
  set r [child famold n 1 0 "set ::lines {$OLDM}\nxschem set readonly 1\n$FBODY"]
  check "O2358-FO A GUARD, A LOG OF BEFORE: the engine's own marker lines (`xschem graph_marker ...`, which name no window), given again on a read-only sheet, STOP as they did: every one (status; the count of lines and the lines that stopped; the sheet)" \
    $r [list 0 [list "lines [llength $OLDM] stopped at {[list {*}$OLDM]}" {session places 1 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0}}]]

  # ── 2. THE CLOSE OF A WAVEFORMS WINDOW ──
  foreach {door how what} [list \
      key "rep \"key \[vkey Control_L+q\]\"" {THE REAL KEY Ctrl-q in the Waveforms window} \
      menu "wviewer::close_window_door \$::vk menu" {File > `Close Window` of the Waveforms window (the entry's own command)} \
      corner "eval \[wm protocol \[wviewer::window_for \$::vk\] WM_DELETE_WINDOW\]" {the corner of the Waveforms window (the script the window manager's close button runs)} \
      script "wviewer::close \$::vk" {a script's call of the viewer's close (`wviewer::close <name>`, the call the ASE-L window's close makes too)} \
      engine "xschem new_schematic destroy \[dict get \[dict get \$::wviewer::windows \$::vk\] win_path\]" {the engine's close of the window's place by another road (`xschem new_schematic destroy <place>`, from a script)}] {
    set D [string toupper [string index $door 0]]
    fixture cl$door
    set r [child cl$door s 1 1 "${KEYS}set v \[vdata 0\]\n$how\nupdate\nrep \"viewer there \[vthere\]\"\n$WORK"]
    check "O2358-C${D}1 THE SESSION: a Waveforms window as a run's end opens it, closed by $what; then work in the sheet. THE CLOSE'S LINE IS THE VIEWER'S OWN, ONCE, AND NO LINE NAMES THE WINDOW'S PLACE (it was the engine's `xschem new_schematic destroy .x1.drw`) (status; the window is gone; the log's lines)" \
      [list [lindex $r 0] [lsearch -exact [lindex $r 1] {viewer there 0}] [loglines cl$door s]] \
      [list 0 [expr {$door eq {key} ? 2 : 1}] [list {wviewer::close ms/tbv/s1} {xschem select_at <place>} {xschem delete}]]
    fixture cl$door
    set r2 [child cl$door r 1 0 $AGAIN [logfile cl$door s]]
    check "O2358-C${D}2 THAT LOG GIVEN AGAIN in a fresh xschem (no Waveforms window): the close is PASSED WITH A NOTE and the replay goes on to its end, as the session did, also one key further on (it stopped at the close's line: no window of that name) (status; the door's answer; the notes and the short line; the end against the session's, and after `u`)" \
      [list [lindex $r2 0] [lindex [lindex $r2 1] 0] [lindex [lindex $r2 1] 1] [expr {[sess $r2] eq [sess $r]}]] \
      [list 0 {door raised 0 answer {1} boxes {}} "notes {[list $PASSED_C $END1]} status {$SHORT1}" 1]
  }
  fixture clmenu
  set r3 [child clmenu o 1 0 "vdata 0\nxschem new_schematic switch .drw\nset a \[again\]\nrep \"door \$a viewer there \[vthere\] notes {\[notes\]}\"\nleave" [logfile clmenu s]]
  check "O2358-CM3 THAT LOG GIVEN AGAIN WHERE THE WAVEFORMS WINDOW IS OPEN: the close CLOSES IT, as before, and nothing is passed (status; the report)" \
    $r3 [list 0 [list {door raised 0 answer {1} boxes {} viewer there 0 notes {}}]]
  # the viewer's close with a second schematic window made after it. Each of these sessions
  # begins with a wire typed for the main sheet, before the Waveforms window is opened: a
  # designer's session has a run's lines before the window a run opens, and a window made
  # under the pointer before the session's first line gets a line of its own in front of its
  # door's line (issue 2358's file, Limits), which is not what these rows are about
  set NC "${KEYS}type_in .drw {xschem wire 400 400 500 400}\nset v \[vdata 0\]\nplace\nmain_front\nrep \"key \[key_at .drw 60 60 Control_L+n\] front \[front\]\"\nset w2 \[front\]\nplace\ninto \$w2\nciw_type \"xschem load {\$t2}\"\nupdate\nwviewer::close_window_door \$::vk menu\nupdate\ninto \$w2\nrep \"second \[front\] viewer there \[vthere\]\"\nciw_type {xschem wire 0 200 100 200}\nupdate\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
  fixture nc
  set r [child nc s 1 1 $NC]
  fixture nc
  set r2 [child nc r 1 0 "set a \[again\]\nrep \"door \$a\"\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave" [logfile nc s]]
  check "O2358-CN1 A SECOND SCHEMATIC WINDOW MADE (Ctrl-n, a real key) AFTER THE WAVEFORMS WINDOW, the Waveforms window closed, a wire in the second window; THAT LOG GIVEN AGAIN in a fresh xschem KEEPS THE SECOND WINDOW AND DRAWS THE WIRE THERE, as the session did (the close's line named the place the second window has in a fresh xschem: it closed that window, and the wire was drawn in the main window's sheet, with no word) (the two statuses; the session's end; the door's answer; the replay's end against the session's)" \
    [list [lindex $r 0] [lindex $r2 0] [last $r] [lindex [lindex $r2 1] 0] [expr {[last $r2] eq [last $r]}]] \
    [list 0 0 {session places 2 front t2.sch level 0 sheets {tb.sch:1:{R1}:{}:1 t2.sch:1:{R2}:{}:1} bg {}} {door raised 0 answer {1} boxes {}} 1]

  # ── 3. A WINDOW WHOSE NAME DIFFERS IN A FRESH START ──
  proc stopq {s} { return "stop {# replay STOPPED in LOG: $s}" }
  # a report without the folders of its sheets and the name of its log
  proc tl {x} { regsub -all {STOPPED in \{[^\}]*\}} $x {STOPPED in LOG} x ; regsub -all {[^ \{\}]*/((tb|t[234]|untitled(-[0-9]+)?)\.sch)} $x {\1} x ; return $x }
  proc stopd {s} { return "door raised 0 answer {0} boxes {} stopped {# replay STOPPED in LOG: $s}" }
  proc notopen {w} { return "xschem new_schematic switch $w: no tab or window of that name is open here, so the lines after this one would land on another sheet. Nothing was changed by this line. Open the tabs as the session that wrote the log had them, then give the log again." }
  proc another {w here was} { return "xschem new_schematic switch $w: the tab of that name holds $here here, and held $was in the session that wrote the log, so the lines after this one would be carried out on another sheet. Nothing was changed by this line. Open the tabs as the session that wrote the log had them, then give the log again." }
  proc unproven {line why} { return "$line: the line was not carried out. The replay has gone on at a line of a Waveforms window that could not be given again, so a tab or window can have another name here than in the session that wrote the log, and $why. Nothing was closed, drawn or changed by this line. Do this step yourself in the tab or window it was meant for, then give the lines after this one by hand." }
  proc noline {w here} { return "$w shows $here here, and nothing proves that it is the window the session had at that name: this line carries no proof of its window (it names no sheet with the word `sheet`: a close, a line of the place alone, or a line of a log written before sheets were named), and no line of the log before it has proven $w" }
  proc byorder {line n} { return "$line: the line was not carried out. The replay has gone on at a line of a Waveforms window that could not be given again, so the tabs and windows can stand in another order here than in the session that wrote the log, and this line goes by that order with $n schematic tabs or windows open here. Nothing was closed or changed by this line. Do this step yourself in the tab or window it was meant for, then give the lines after this one by hand." }
  set NM "${KEYS}type_in .drw {xschem wire 400 400 500 400}\nset v \[vdata 0\]\nplace\nmain_front\nrep \"key \[key_at .drw 60 60 Control_L+n\] front \[front\]\"\nset w2 \[front\]\nplace\ninto \$w2\nciw_type \"xschem load {\$t2}\"\nupdate\nciw_type {xschem wire 0 100 100 100}\ninto .drw\nrep \"main \[front\]\"\nciw_type {xschem wire 300 300 400 300}\ninto \$w2\nrep \"second \[front\]\"\nciw_type {xschem wire 0 200 100 200}\nupdate\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
  set NAGAIN "set a \[again\]\nrep \"door \$a\"\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
  fixture nm
  set r [child nm s 1 1 $NM]
  check "O2358-N1 THE SESSION: a Waveforms window first (it takes the place `.x1`), then a second schematic window by the real key Ctrl-n (its place is `.x2.drw`), a sheet loaded and a wire there, a wire in the main window, a wire in the second window again. THE WINDOWS' LINES END WITH THE WORD `sheet`, and the line of the door that made the window is followed by the name the window got (`xschem new_schematic made .x2.drw`, issue 2363) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines nm s]] \
    [list 0 [list {real keys 1} {key ok front .x2.drw} {main .drw} {second .x2.drw} {session places 2 front t2.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:2:{R2}:{}:1} bg {}}] \
          [list {xschem wire 400 400 500 400} {xschem new_schematic create_window {}} {xschem new_schematic made .x2.drw} {xschem load {t2.sch}} {xschem wire 0 100 100 100} {xschem new_schematic switch .drw tb.sch sheet} {xschem wire 300 300 400 300} {xschem new_schematic switch .x2.drw t2.sch sheet} {xschem wire 0 200 100 200}]]
  fixture nm
  set r2 [child nm r 1 0 $NAGAIN [logfile nm s]]
  check "O2358-N2 THAT LOG GIVEN AGAIN in a fresh xschem, where the second window has the name `.x1.drw`: THE REPLAY GOES ON TO ITS END, AS THE SESSION DID: the log says which name the window got, and the second window's lines are carried to the window the replay made at that line (issue 2363; before it, the replay stopped at the second window's line: its name is not open here) (status; the door's answer; the end; the end against the session's)" \
    [list [lindex $r2 0] [tl [lindex [lindex $r2 1] 0]] [last $r2] [expr {[last $r2] eq [last $r]}]] \
    [list 0 {door raised 0 answer {1} boxes {}} {session places 2 front t2.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:2:{R2}:{}:1} bg {}} 1]
  fixture nm
  set r2 [child nm b 1 0 $NAGAIN [unmade nm s]]
  check "O2358-N2b A LOG OF BEFORE (the same log without the line that says which name the window got, as the code before issue 2363 wrote it), given again in a fresh xschem: THE REPLAY STOPS AT THE SECOND WINDOW'S LINE (its name is not open here), as it did; the lines before it are carried out in their own windows and the wire after it is drawn nowhere (status; the door's answer; the end)" \
    [list [lindex $r2 0] [tl [lindex [lindex $r2 1] 0]] [last $r2]] \
    [list 0 [stopd [notopen .x2.drw]] {session places 2 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:1:{R2}:{}:1} bg {}}]
  # a line whose name is not open, where one window, two windows and no window show its sheet; a line of before
  set LINE "proc wfile {p body} { set f \[open \$p w\]; puts \$f \$body; close \$f }\n"
  set GIVE "set rc \[catch {replay_action_log_run \$::from} a\]\nupdate\nrep \"door raised \$rc answer {\$a} boxes {}\"\nrep \"stop {\[stopline\]}\"\nrep \"session \[ends\]\"\nleave"
  fixture n1
  set r [child n1 a 1 0 "${LINE}xschem new_schematic create_window {} \$t2\nupdate\nxschem new_schematic switch .drw\nwfile \[file join \$d l.log\] \"xschem new_schematic switch .x7.drw {\$t2} sheet\\nxschem wire 0 300 100 300\"\nset from \[file join \$d l.log\]\n$GIVE"]
  check "O2358-N3 A WINDOW'S LINE WITH THE WORD `sheet` WHOSE NAME IS NOT OPEN, ONE WINDOW SHOWS ITS SHEET: THE REPLAY STOPS, no window comes in front and the line after it is carried out nowhere (no line is carried to another window than the one of its name) (status; the report)" \
    [tl $r] [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [notopen .x7.drw]] {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  fixture n2
  set r [child n2 a 1 0 "${LINE}xschem new_schematic create_window {} \$t2\nxschem new_schematic create_window 1 \$t2\nupdate\nxschem new_schematic switch .drw\nwfile \[file join \$d l.log\] \"xschem new_schematic switch .x7.drw {\$t2} sheet\\nxschem wire 0 300 100 300\"\nset from \[file join \$d l.log\]\n$GIVE"]
  check "O2358-N4 THE SAME LINE WHERE TWO WINDOWS SHOW THAT SHEET: the replay stops the same way (status; the report)" \
    [tl $r] [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [notopen .x7.drw]] {session places 3 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  fixture n3
  set r [child n3 a 1 0 "${LINE}wfile \[file join \$d l.log\] \"xschem new_schematic switch .x7.drw {\$t2} sheet\\nxschem wire 0 300 100 300\"\nset from \[file join \$d l.log\]\n$GIVE"]
  check "O2358-N5 THE SAME LINE WHERE NO WINDOW SHOWS THAT SHEET: the replay stops the same way (status; the report)" \
    [tl $r] [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [notopen .x7.drw]] {session places 1 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0}}]]
  fixture n4
  set r [child n4 a 1 0 "${LINE}xschem new_schematic create_window {} \$t2\nupdate\nxschem new_schematic switch .drw\nwfile \[file join \$d l.log\] \"xschem new_schematic switch .x7.drw {\$t2}\\nxschem wire 0 300 100 300\"\nset from \[file join \$d l.log\]\n$GIVE"]
  check "O2358-N6 A GUARD, A LOG OF BEFORE (the window's line WITHOUT the word), one window shows its sheet: THE REPLAY STOPS AS IT DID, with the sentence it had, and the wire is drawn nowhere (status; the report)" \
    $r [list 0 [list {door raised 0 answer {0} boxes {}} {stop {# replay STOPPED in {l.log}: xschem new_schematic switch .x7.drw: no tab or window of that name is open here, so the lines after this one would land on another sheet. Nothing was changed by this line. Open the tabs as the session that wrote the log had them, then give the log again.}} {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  # the tabs' own writer: a tab made after the Waveforms window, the tab changed by its real key
  set NT "${KEYS}type_in .drw {xschem wire 400 400 500 400}\nset v \[vdata 0\]\nplace\nmain_front\n.tabs.add invoke\nupdate\nset w2 \[front\]\nrep \"tab \[front\]\"\nciw_type \"xschem load {\$t2}\"\nupdate\nciw_type {xschem wire 0 100 100 100}\nrep \"key \[key_at .drw 60 60 Shift_L+Tab\]\"\nrep \"main \[front\]\"\nciw_type {xschem wire 300 300 400 300}\nrep \"key \[key_at .drw 60 60 Shift_L+Tab\]\"\nrep \"second \[front\]\"\nciw_type {xschem wire 0 200 100 200}\nupdate\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
  fixture nt
  set r [child nt s 1 1 $NT]
  fixture nt
  set r2 [child nt r 1 0 $NAGAIN [logfile nt s]]
  check "O2358-N7 THE SAME WITH A TAB (the tab bar's `+`) MADE AFTER THE WAVEFORMS WINDOW, and the real key that goes to the next tab (Shift-Tab), twice: the tabs' lines end with the word `sheet`, and that log given again in a fresh xschem (where the tab's name is `.x1.drw`) GOES ON TO ITS END AS THE SESSION DID: the log says which name the tab got (issue 2363; before it, the replay stopped at the tab's line) (the two statuses; the session's fronts; the tabs' lines of the log; the door's answer; the end against the session's)" \
    [list [lindex $r 0] [lindex $r2 0] [lrange [lindex $r 1] 1 5] [lsearch -all -inline -glob [loglines nt s] {xschem new_schematic switch *}] [tl [lindex [lindex $r2 1] 0]] [expr {[last $r2] eq [last $r]}]] \
    [list 0 0 [list {tab .x2.drw} {key ok} {main .drw} {key ok} {second .x2.drw}] [list {xschem new_schematic switch .drw tb.sch sheet} {xschem new_schematic switch .x2.drw t2.sch sheet}] {door raised 0 answer {1} boxes {}} 1]

  # ── 3b. THE NAME IS OPEN AND SHOWS ANOTHER SHEET: two windows, and two tabs, made after the Waveforms window ──
  proc nolog {x} { regsub -all {STOPPED in \{[^\}]*\}} $x {STOPPED in LOG} x ; return $x }
  set SWX2 {xschem new_schematic switch .x2.drw t2.sch sheet}
  set SWX3 {xschem new_schematic switch .x3.drw t3.sch sheet}
  set FW [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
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
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture fw
  set r [child fw s 1 1 $FW]
  fixture fw
  set r2 [child fw r 1 0 $NAGAIN [logfile fw s]]
  set sw [lsearch -all -inline -glob [loglines fw s] {xschem new_schematic switch .x*}]
  check "O2358-N8 TWO WINDOWS MADE AFTER THE WAVEFORMS WINDOW (the real key Ctrl-n, twice), work in each, then in the first again and in the second again: in a fresh xschem the first window's name is OPEN AND SHOWS THE SECOND'S SHEET. THAT LOG GIVEN AGAIN GOES ON TO ITS END AS THE SESSION DID: the log says which name each window got, and each window's lines are carried to the window the replay made at the line that named it (issue 2363; before it, the replay stopped at that line: the tab of that name holds another sheet) (the two statuses; the session's windows; the two windows' lines of the log; the door's answer; the end against the session's)" \
    [list [lindex $r 0] [lindex $r2 0] [lrange [lindex $r 1] 1 2] $sw [tl [lindex [lindex $r2 1] 0]] [expr {[last $r2] eq [last $r]}] [last $r]] \
    [list 0 0 [list {key ok front .x2.drw} {key ok front .x3.drw}] [list $SWX2 $SWX3] {door raised 0 answer {1} boxes {}} 1 {session places 3 front t3.sch level 0 sheets {tb.sch:1:{R1}:{}:1 t2.sch:2:{R2}:{}:1 t3.sch:2:{R3}:{}:1} bg {}}]
  fixture fw
  set r3 [child fw b 1 0 $NAGAIN [unmade fw s]]
  check "O2358-N8b A LOG OF BEFORE (the same log without the lines that say which name each window got), given again in a fresh xschem, where the first window's name is open and shows the second's sheet: THE REPLAY STOPS AT THAT LINE, as it did: the tab of that name holds another sheet (no line is carried to another window than the one of its name) (status; the door's answer; the end against the session's)" \
    [list [lindex $r3 0] [tl [lindex [lindex $r3 1] 0]] [expr {[last $r3] eq [last $r]}]] \
    [list 0 [stopd [another .x2.drw t3.sch t2.sch]] 0]
  set FT [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
set v [vdata 0]
place
main_front
.tabs.add invoke
update
rep "tab [front]"
type_in .drw "xschem load {$t2}"
update
type_in .drw {xschem wire 0 100 100 100}
.tabs.add invoke
update
rep "tab [front]"
type_in .drw "xschem load {$t3}"
update
type_in .drw {xschem wire 0 100 100 100}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 0 200 100 200}
rep "key [key_at .drw 60 60 Shift_L+Tab] front [front]"
type_in .drw {xschem wire 0 200 100 200}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture ft
  set r [child ft s 1 1 $FT]
  fixture ft
  set r2 [child ft r 1 0 $NAGAIN [logfile ft s]]
  set sw [lsearch -all -inline -glob [loglines ft s] {xschem new_schematic switch .x*}]
  check "O2358-N9 THE SAME WITH TWO TABS (the tab bar's `+`, twice) MADE AFTER THE WAVEFORMS WINDOW, the tab changed by its real key (Shift-Tab): THAT LOG GIVEN AGAIN in a fresh xschem, where the first tab's name is open and shows the second's sheet, GOES ON TO ITS END AS THE SESSION DID: the log says which name each tab got (issue 2363; before it, the replay stopped at the first tab's line) (the two statuses; the session's tabs; the two tabs' lines of the log; the door's answer; the end against the session's)" \
    [list [lindex $r 0] [lindex $r2 0] [lrange [lindex $r 1] 1 5] $sw [tl [lindex [lindex $r2 1] 0]] [expr {[last $r2] eq [last $r]}] [last $r]] \
    [list 0 0 [list {tab .x2.drw} {tab .x3.drw} {key ok front .drw} {key ok front .x2.drw} {key ok front .x3.drw}] [list $SWX2 $SWX3] {door raised 0 answer {1} boxes {}} 1 {session places 3 front t3.sch level 0 sheets {tb.sch:1:{R1}:{}:1 t2.sch:2:{R2}:{}:1 t3.sch:2:{R3}:{}:1} bg {}}]
  fixture n5
  set r [child n5 a 1 0 "${LINE}xschem new_schematic create_window {} \$t2\nupdate\nxschem new_schematic switch .drw\nwfile \[file join \$d l.log\] \"xschem new_schematic switch .x1.drw {\$t3} sheet\\nxschem wire 0 300 100 300\"\nset from \[file join \$d l.log\]\n$GIVE"]
  check "O2358-N10 A WINDOW'S LINE WITH THE WORD `sheet` WHOSE NAME IS OPEN AND SHOWS ANOTHER SHEET, NO WINDOW SHOWS ITS SHEET: the replay stops with the sentence it had, and the wire is drawn nowhere (status; the report)" \
    [tl $r] [list 0 [list {door raised 0 answer {0} boxes {}} [stopq [another .x1.drw t2.sch t3.sch]] {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]

  # ── 4. A CLOSE LINE AT THE REPLAY'S DOOR ──
  set EXITQ {t2.sch: UNSAVED data: want to exit?}
  set PAGAIN "set a \[again\]\nupdate\nrep \"door \$a\"\nrep \"short {\[shortline\]}\"\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
  set PGIVE "set rc \[catch {replay_action_log_run \$::from} a\]\nupdate\nrep \"door raised \$rc answer {\$a} boxes {}\"\nrep \"stop {\[stopline\]}\"\nrep \"short {\[shortline\]}\"\nrep \"session \[ends\]\"\nleave"
  # three saved windows after a Waveforms window, the second closed by its corner with the third in front
  set P1 [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
type_in .drw {xschem save}
set v [vdata 0]
place
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
type_in $w2 {xschem save}
type_in .drw {xschem wire 300 300 400 300}
type_in .drw {xschem save}
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w3 [front]
place
type_in $w3 "xschem load {$t3}"
update
type_in $w3 {xschem wire 0 100 100 100}
type_in $w3 {xschem save}
into $w3
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e] front [front] boxes {[boxes_up]}"
update
type_in $w3 {xschem wire 0 200 100 200}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture p1
  set r [child p1 s 1 1 $P1]
  fixture p1
  set r2 [child p1 r 1 0 $PAGAIN [logfile p1 s]]
  check "O2358-P1 THREE SAVED WINDOWS AFTER A WAVEFORMS WINDOW (the bench, a second and a third by the real key Ctrl-n), the SECOND closed by its corner while the THIRD is in front (no box: it is saved), a wire in the third: the log holds the close's line with that window's place and no window's line for it (the session's status; its windows and the close; the close's line; the session's end)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 3] [lsearch -all -inline -glob [loglines p1 s] {xschem new_schematic destroy*}] [last $r]] \
    [list 0 [list {key ok front .x2.drw} {key ok front .x3.drw} {door 0 front .x3.drw boxes {}}] [list {xschem new_schematic destroy .x2.drw}] {session places 2 front t3.sch level 0 sheets {tb.sch:2:{R1}:{}:0 t3.sch:2:{R3}:{}:1} bg {}}]
  check "O2358-P2 THAT LOG GIVEN AGAIN in a fresh xschem, where that place is the THIRD window: the log says which name each window got, so THE CLOSE LINE IS CARRIED TO THE WINDOW THE REPLAY MADE FOR THAT NAME: the SECOND window is closed, as in the session, and the wire after it goes into the third (issue 2363; before it, the close closed the third window with no word: row `P2b`) (status; the door's answer; the short line; the end; the end against the session's)" \
    [list [lindex $r2 0] [nolog [lindex [lindex $r2 1] 0]] [lindex [lindex $r2 1] 1] [last $r2] [expr {[last $r2] eq [last $r]}]] \
    [list 0 {door raised 0 answer {1} boxes {}} {short {}} {session places 2 front t3.sch level 0 sheets {tb.sch:2:{R1}:{}:0 t3.sch:2:{R3}:{}:1} bg {}} 1]
  fixture p1
  set r2 [child p1 b 1 0 $PAGAIN [unmade p1 s]]
  check "O2358-P2b A LIMIT, AS BEFORE THE ITEM, FOR A LOG OF BEFORE (the same log without the lines that say which name each window got, as the code before issue 2363 wrote it), given again in a fresh xschem, where that place is the THIRD window. No window's line of the log names that place, so nothing shows that its name is another window here: THE CLOSE LINE IS CARRIED OUT BY ITS NAME, as it always was: it closes the third window, the second stays open and the wire after it goes into the bench, with no word (status; the door's answer; the short line; the end)" \
    [list [lindex $r2 0] [nolog [lindex [lindex $r2 1] 0]] [lindex [lindex $r2 1] 1] [last $r2]] \
    [list 0 {door raised 0 answer {1} boxes {}} {short {}} {session places 2 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1 t2.sch:1:{R2}:{}:0} bg {}}]
  # an older log: a run's line, a second window, the Waveforms window's close as the engine wrote it
  fixture p3
  set r [child p3 a 1 0 "${LINE}wfile \[file join \$d l.log\] \"xschem wire 400 400 500 400\\nase::ui::do_run ms/tbv/s1\\nxschem new_schematic create_window {}\\nxschem load {\$t2}\\nxschem new_schematic destroy .x1.drw\\nxschem wire 0 200 100 200\"\nset from \[file join \$d l.log\]\n$PGIVE"]
  check "O2358-P3 A LIMIT, AS BEFORE THE ITEM: AN OLDER LOG (a run's line, a second window by Ctrl-n, the Waveforms window closed: the engine's `xschem new_schematic destroy .x1.drw`, a wire in the second window), given again in a fresh xschem where `.x1.drw` is the SECOND SCHEMATIC WINDOW: the log names no sheet for that place, so the close line is carried out by its name, as it always was: the schematic window is closed and the wire goes into the bench (status; the report)" \
    $r [list 0 [list {door raised 0 answer {1} boxes {}} {stop {}} {short {}} {session places 1 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1}}]]
  # an older log of two schematic windows and no Waveforms window
  fixture p4
  set r [child p4 a 1 0 "${LINE}wfile \[file join \$d l.log\] \"xschem new_schematic create_window {}\\nxschem load {\$t2}\\nxschem new_schematic destroy .x1.drw\\nxschem new_schematic switch .drw {\$tb}\\nxschem wire 300 300 400 300\"\nset from \[file join \$d l.log\]\n$PGIVE"]
  check "O2358-P4 A GUARD, AN OLDER LOG OF TWO SCHEMATIC WINDOWS AND NO WAVEFORMS WINDOW (no line of the viewer or of ASE-L, no word `sheet`): the close is carried out as it was and the replay ends as its session did (status; the report)" \
    $r [list 0 [list {door raised 0 answer {1} boxes {}} {stop {}} {short {}} {session places 1 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1}}]]
  # a string of the log whose second physical line begins `ase::` is no line of ASE-L
  fixture p5
  set r [child p5 a 1 0 "${LINE}wfile \[file join \$d l.log\] \"xschem new_schematic create_window {}\\nxschem load {\$t2}\\nset o2358_note {two lines:\\nase::ui::do_run x}\\nxschem new_schematic destroy .x1.drw\\nxschem new_schematic switch .drw {\$tb}\\nxschem wire 300 300 400 300\"\nset from \[file join \$d l.log\]\n$PGIVE"]
  check "O2358-P5 A LOG WHOSE STRING HOLDS A SECOND PHYSICAL LINE THAT BEGINS `ase::`, two schematic windows, the second closed: nothing stops, the replay ends as its session did (status; the report)" \
    $r [list 0 [list {door raised 0 answer {1} boxes {}} {stop {}} {short {}} {session places 1 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1}}]]
  # three sessions as they were measured (their lines, with this suite's sheets): the window is
  # closed, the run's line and the wire after it are carried out, the wire in the bench
  foreach {n pair what log end} [list \
      P6 p6 {A WINDOW MADE, WORKED IN, SAVED AND CLOSED, THE SESSION'S RUN COMING LATER} \
        "xschem new_schematic create_window {}\\nxschem load {\$t2}\\nxschem wire 240 -590 410 -590\\nxschem save\\nxschem new_schematic destroy .x1.drw\\nase::ui::do_run ms/tbv/s1\\nxschem wire 180 -320 290 -320" \
        {tb:0:1 t2:1:1} \
      P7 p7 {A WINDOW MADE AND CLOSED AT ONCE, THE RUN LATER} \
        "xschem new_schematic create_window {}\\nxschem new_schematic destroy .x1.drw\\nase::ui::do_run ms/tbv/s1\\nxschem wire 180 -320 290 -320" \
        {tb:0:1 t2:0:1} \
      P8 p8 {A WINDOW MADE BEFORE THE RUN, DESCENDED INTO A BLOCK, THE HAND BACK TO IT BY A LINE OF THE PLACE ALONE, CLOSED} \
        "xschem new_schematic create_window {}\\nxschem load {\$t4}\\nxschem select instance x1\\nxschem descend -inst x1\\nxschem new_schematic switch .drw {\$tb} sheet\\nase::ui::do_run ms/tbv/s1\\nxschem new_schematic switch .x1.drw\\nxschem go_back 0\\nxschem new_schematic destroy .x1.drw\\nxschem wire 180 -320 290 -320" \
        {tb:0:1 t2:0:1}] {
    fixture $pair
    set r [child $pair a 1 0 "${LINE}wfile \[file join \$d l.log\] \"$log\"\nset from \[file join \$d l.log\]\n$PGIVE"]
    check "O2358-$n $what (a log with a run's line): THE CLOSE LINE IS CARRIED OUT BY ITS NAME and the replay ends as its session did, the last wire in the bench (it stopped at the close line) (status; the report; the files on the disk)" \
      [list [lindex $r 0] [lindex $r 1] [disk $pair]] \
      [list 0 [list {door raised 0 answer {1} boxes {}} {stop {}} {short {}} {session places 1 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1}}] $end]
  }
  # a place whose line went by its own name, a descent in it, its close while descended
  fixture p9
  set r [child p9 a 1 0 "${LINE}wfile \[file join \$d l.log\] \"xschem new_schematic create_window {}\\nxschem load {\$t4}\\nxschem new_schematic switch .drw {\$tb} sheet\\nxschem wire 300 300 400 300\\nxschem new_schematic switch .x1.drw {\$t4} sheet\\nxschem select instance x1\\nxschem descend -inst x1\\nrep \\\"descended level \\\[xschem get currsch\\\] in \\\[file tail \\\[xschem get schname\\\]\\\]\\\"\\nxschem new_schematic destroy .x1.drw\\nxschem new_schematic switch .drw {\$tb} sheet\\nxschem wire 0 200 100 200\"\nset from \[file join \$d l.log\]\n$PGIVE"]
  check "O2358-P9 A PLACE WHOSE WINDOW'S LINE WENT BY ITS OWN NAME, THEN A DESCENT IN IT, THEN ITS CLOSE while it shows the block's sheet: THE CLOSE IS CARRIED OUT and the replay goes on (the sheet the place shows is not what is asked) (status; the report)" \
    $r [list 0 [list {descended level 1 in blk.sch} {door raised 0 answer {1} boxes {}} {stop {}} {short {}} {session places 1 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1}}]]
  # ── 4b. NO LINE IS CARRIED TO ANOTHER WINDOW THAN THE ONE OF ITS NAME; AFTER A LINE THE REPLAY
  #        PASSES, A LINE THAT NAMES A WINDOW NEEDS ITS PROOF ──
  # `giv`: a fresh xschem on the bench, <pre> carried out there, then the log <lines> given at
  # the door. The passed line is the close of a Waveforms window that is not open here.
  proc giv {pair pre lines} {
    fixture $pair
    return [child $pair a 1 0 "${::LINE}${pre}wfile \[file join \$d l.log\] \"[string map [list \n \\n] [string trim $lines]]\"\nset from \[file join \$d l.log\]\n$::PGIVE"]
  }
  set SHORTW {The replay stopped at a line that names a window; see the Command window}
  set SHORTO {The replay stopped at a line that names no window; see the Command window}
  set DONE {door raised 0 answer {1} boxes {}}
  set STOPPED {door raised 0 answer {0} boxes {}}
  set TWO "xschem new_schematic create_window {} \$t2\nupdate\nxschem new_schematic create_window {} \$t3\nupdate\nxschem new_schematic switch .drw\n"
  # a session of three windows after a Waveforms window, its lines: the third's window's line
  # names a place that is not open in a fresh xschem
  set r [giv r2a {} {
xschem wire 400 400 500 400
xschem new_schematic create_window {}
xschem load {$t2}
xschem wire 0 100 100 100
xschem new_schematic switch .drw {$tb} sheet
xschem wire 300 300 400 300
xschem new_schematic create_window {}
xschem load {$t3}
xschem wire 0 100 100 100
xschem new_schematic switch .drw {$tb} sheet
xschem wire 310 310 410 310
xschem new_schematic switch .x3.drw {$t3} sheet
xschem wire 0 150 100 150
xschem new_schematic destroy .x2.drw
xschem wire 0 200 100 200}]
  check "O2358-R2a THREE WINDOWS AFTER A WAVEFORMS WINDOW, the third's window's line, then the close of the second with no window's line of it: THE REPLAY STOPS AT THE THIRD'S WINDOW'S LINE (its name is not open here), as before the item; the three windows stay, nothing is closed and the wire after the line is drawn nowhere (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [notopen .x3.drw]] {short {}} {session places 3 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1 t2.sch:1:{R2}:{}:1 t3.sch:1:{R3}:{}:1}}]]
  set r [giv r2b "${TWO}xschem new_schematic create_window {} \$t4\nupdate\nxschem new_schematic switch .drw\n" {
xschem new_schematic switch .x4.drw {$t4} sheet
xschem wire 0 150 100 150
xschem new_schematic destroy .x2.drw
xschem wire 0 200 100 200}]
  check "O2358-R2b THE SAME WITH FOUR WINDOWS (the log's fourth is the third here): the replay stops at the window's line, the four windows stay and no wire is drawn (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [notopen .x4.drw]] {short {}} {session places 4 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t3.sch:0:{R3}:{}:0 t4.sch:0:{x1}:{}:0}}]]
  # two never-saved windows after a run (the plot had taken a place in the session)
  set r [giv r3a {} {
ase::ui::do_run ms/tbv/s1
xschem new_schematic create_window {}
xschem wire 0 100 100 100
xschem new_schematic switch .drw {$tb} sheet
xschem wire 300 300 400 300
xschem new_schematic switch .x2.drw untitled.sch sheet
xschem wire 0 150 100 150
xschem new_schematic create_window {}
xschem wire 0 100 100 100
xschem new_schematic switch .x2.drw untitled.sch sheet
xschem wire 0 200 100 200
xschem new_schematic destroy .x2.drw}]
  check "O2358-R3a TWO NEVER-SAVED WINDOWS AFTER A RUN'S PLOT, the hand back to the first by its window's line: THE REPLAY STOPS AT THAT LINE (its name is not open here), as before the item; no second window is made and no wire of the first is drawn in another sheet (status; the report)" \
    [list [lindex $r 0] [tl [lrange [lindex $r 1] 0 2]] [regsub -all {untitled(-[0-9]+)?\.sch} [tl [lindex [lindex $r 1] 3]] U]] \
    [list 0 [list $STOPPED [stopq [notopen .x2.drw]] {short {}}] {session places 2 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1 U:1:{}:{}:1}}]
  set r [giv r3b "xschem new_schematic create_window {}\nupdate\nxschem new_schematic create_window {}\nupdate\nxschem new_schematic switch .drw\n" {
wviewer::close ms/tbv/s1
xschem new_schematic switch .x2.drw untitled.sch sheet
xschem wire 0 200 100 200}]
  check "O2358-R3b AFTER A PASSED LINE, A WINDOW'S LINE OF A NEVER-SAVED SHEET WHERE TWO WINDOWS HERE SHOW A NEVER-SAVED SHEET (the one of its name is one of them): THE LINE PROVES NOTHING AND IS NOT CARRIED OUT, the replay stops with the sentence that says so, no wire is drawn and both windows stay (status; the report)" \
    [list [lindex $r 0] [tl [lrange [lindex $r 1] 0 2]] [regsub -all {untitled(-[0-9]+)?\.sch} [tl [lindex [lindex $r 1] 3]] U]] \
    [list 0 [list $STOPPED [stopq [unproven {xschem new_schematic switch .x2.drw untitled.sch sheet} "2 tabs or windows here show untitled.sch, the sheet that .x2.drw showed in the session that wrote the log"]] "short {$SHORTW}"] {session places 3 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 U:0:{}:{}:0 U:0:{}:{}:0}}]
  set r [giv r10 {} {
xschem new_schematic create_window {}
xschem wire 0 100 100 100
xschem new_schematic create_window {}
xschem wire 0 110 100 110
xschem new_schematic switch .x1.drw untitled.sch sheet
xschem wire 0 120 100 120
xschem new_schematic switch .x2.drw untitled-1.sch sheet
xschem wire 0 130 100 130}]
  check "O2358-R10 TWO NEVER-SAVED WINDOWS VISITED IN TURN, NO PASSED LINE: every window's line goes by its name and the replay ends as its session did, two wires in each (status; the report)" \
    [list [lindex $r 0] [tl [lrange [lindex $r 1] 0 2]] [regsub -all {untitled(-[0-9]+)?\.sch} [tl [lindex [lindex $r 1] 3]] U]] \
    [list 0 [list $DONE {stop {}} {short {}}] {session places 3 front U level 0 sheets {tb.sch:0:{R1}:{}:0 U:2:{}:{}:1 U:2:{}:{}:1}}]
  # a window's line whose name is another window here, then a line of that place alone
  set r [giv r4 $TWO {
xschem new_schematic switch .x2.drw {$t2} sheet
xschem wire 0 300 100 300
xschem new_schematic switch .x2.drw
xschem wire 5 5 50 5
xschem new_schematic destroy .x2.drw}]
  check "O2358-R4 A WINDOW'S LINE WHOSE NAME IS ANOTHER WINDOW HERE (its sheet stands at another place), THEN A LINE OF THAT PLACE ALONE AND A WIRE: THE REPLAY STOPS AT THE FIRST LINE, as before the item; no wire is drawn in any sheet and the three windows stay (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [another .x2.drw t3.sch t2.sch]] {short {}} {session places 3 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t3.sch:0:{R3}:{}:0}}]]
  # after a passed line: a window made, worked in and closed at once (no window's line of it)
  set r [giv r5a {} {
wviewer::close ms/tbv/s1
xschem new_schematic create_window {}
xschem load {$t2}
xschem wire 0 100 100 100
xschem save
xschem new_schematic destroy .x1.drw
xschem wire 0 200 100 200}]
  check "O2358-R5a AFTER A PASSED LINE, A WINDOW MADE, WORKED IN, SAVED AND CLOSED AT ONCE (no window's line of it): THE CLOSE IS NOT CARRIED OUT, the replay stops with the sentence, the window stays with its wire and the wire after the close is drawn nowhere (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [unproven {xschem new_schematic destroy .x1.drw} [noline .x1.drw t2.sch]]] "short {$SHORTW}" {session places 2 front t2.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:1:{R2}:{}:0}}]]
  set r [giv r5b {} {
wviewer::close ms/tbv/s1
xschem new_schematic create_window {}
xschem load {$t2}
xschem new_schematic switch .drw {$tb} sheet
xschem wire 300 300 400 300
xschem new_schematic switch .x1.drw {$t2} sheet
xschem new_schematic destroy .x1.drw
xschem wire 0 200 100 200}]
  check "O2358-R5b THE SAME WITH A WINDOW'S LINE OF IT CARRIED OUT AT ITS OWN NAME BEFORE THE CLOSE (its place shows that sheet and no other window does): THE CLOSE IS CARRIED OUT and the replay goes on, the wire after it in the bench; the short line counts the passed line (status; the report)" \
    [tl $r] [list 0 [list $DONE {stop {}} {short {The replay did not carry out 1 request; see the Command window}} {session places 1 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1}}]]
  # run, plot, a window, the plot closed, one more window (it takes the plot's place in the
  # session, the next free place here), closed at once
  set r [giv r6 {} {
ase::ui::do_run ms/tbv/s1
xschem new_schematic create_window {}
xschem load {$t2}
wviewer::close ms/tbv/s1
xschem new_schematic create_window {}
xschem load {$t3}
xschem new_schematic destroy .x1.drw
xschem wire 0 200 100 200}]
  check "O2358-R6 A RUN, ITS PLOT, A WINDOW, THE PLOT CLOSED, ONE MORE WINDOW CLOSED AT ONCE (its name is the first window's here): THE CLOSE IS NOT CARRIED OUT, both windows stay open and the wire after it is drawn nowhere (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [unproven {xschem new_schematic destroy .x1.drw} [noline .x1.drw t2.sch]]] "short {$SHORTW}" {session places 3 front t3.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t3.sch:0:{R3}:{}:0}}]]
  # the logs of rows `R5a` and `R6` as the code writes them since issue 2363, each making line
  # followed by the name its window got in the session: the close is carried to the window
  # the replay made at that line
  set r [giv r5c {} {
wviewer::close ms/tbv/s1
xschem new_schematic create_window {}
xschem new_schematic made .x1.drw
xschem load {$t2}
xschem wire 0 100 100 100
xschem save
xschem new_schematic destroy .x1.drw
xschem wire 0 200 100 200}]
  check "O2358-R5c THE LOG OF ROW `R5a` WITH THE LINE THAT SAYS WHICH NAME THE WINDOW GOT (issue 2363): the replay made that window itself at the line before, so THE CLOSE IS CARRIED OUT, with no window's line of it, and the replay goes on, the wire after it in the bench; the short line counts the passed line (status; the report)" \
    [tl $r] [list 0 [list $DONE {stop {}} {short {The replay did not carry out 1 request; see the Command window}} {session places 1 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1}}]]
  set r [giv r6b {} {
ase::ui::do_run ms/tbv/s1
xschem new_schematic create_window {}
xschem new_schematic made .x2.drw
xschem load {$t2}
wviewer::close ms/tbv/s1
xschem new_schematic create_window {}
xschem new_schematic made .x1.drw
xschem load {$t3}
xschem new_schematic destroy .x1.drw
xschem wire 0 200 100 200}]
  check "O2358-R6b THE LOG OF ROW `R6` WITH THE LINES THAT SAY WHICH NAME EACH WINDOW GOT (issue 2363; the session's `.x1.drw` is the second window made, which is `.x2.drw` here): THE CLOSE IS CARRIED TO THAT WINDOW: the one that shows t3.sch is closed, the first made stays open and the replay goes on (status; the report)" \
    [tl $r] [list 0 [list $DONE {stop {}} {short {The replay did not carry out 1 request; see the Command window}} {session places 2 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1 t2.sch:0:{R2}:{}:0}}]]
  # `xschem exit` in the main window with a second window open
  set ONE "xschem new_schematic create_window {} \$t2\nupdate\nxschem new_schematic switch .drw\n"
  set r [giv r7a $ONE {
wviewer::close ms/tbv/s1
xschem new_schematic switch .drw {$tb} sheet
xschem exit
xschem wire 0 300 100 300}]
  check "O2358-R7a AFTER A PASSED LINE, `xschem exit` IN THE MAIN WINDOW WITH A SECOND WINDOW OPEN (it takes a sheet into the main window by the order of the places): NOT CARRIED OUT, the replay stops with the sentence, both sheets stay where they were and no wire is drawn (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [byorder {xschem exit} 2]] "short {$SHORTO}" {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  set r [giv r7b $ONE {
xschem new_schematic switch .drw {$tb} sheet
xschem exit
xschem wire 0 300 100 300}]
  check "O2358-R7b THE SAME LOG WITH NO PASSED LINE: carried out: the main window is cleared, the second window stays with its sheet (issue 2422) and the wire goes into the main window (status; the report)" \
    [tl $r] [list 0 [list $DONE {stop {}} {short {}} {session places 2 front untitled.sch level 0 sheets {untitled.sch:1:{}:{}:1 t2.sch:0:{R2}:{}:0}}]]
  # a proven place is closed and its name used again
  set r [giv r8a {} {
xschem new_schematic create_window {}
xschem load {$t2}
xschem new_schematic switch .drw {$tb} sheet
xschem new_schematic switch .x1.drw {$t2} sheet
xschem new_schematic destroy .x1.drw
xschem new_schematic create_window {}
xschem load {$t3}
wviewer::close ms/tbv/s1
xschem new_schematic destroy .x1.drw
xschem wire 0 200 100 200}]
  check "O2358-R8a A PLACE PROVEN BY ITS WINDOW'S LINE, CLOSED BY ITS CLOSE LINE, THE NAME USED AGAIN BY A NEW WINDOW, THEN A PASSED LINE AND A CLOSE OF THAT NAME: no proof is left of the first window, so THE CLOSE IS NOT CARRIED OUT and the new window stays (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [unproven {xschem new_schematic destroy .x1.drw} [noline .x1.drw t3.sch]]] "short {$SHORTW}" {session places 2 front t3.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t3.sch:0:{R3}:{}:0}}]]
  set r [giv r8b {} {
xschem new_schematic create {}
xschem load {$t2}
xschem new_schematic switch .drw {$tb} sheet
xschem new_schematic switch .x1.drw {$t2} sheet
xschem exit
xschem new_schematic create {}
xschem load {$t3}
wviewer::close ms/tbv/s1
xschem new_schematic destroy .x1.drw
xschem wire 0 200 100 200}]
  check "O2358-R8b THE SAME WITH A TAB CLOSED BY ITS WINDOW'S LINE AND `xschem exit`, the name used again by a new tab: no proof is left, THE CLOSE IS NOT CARRIED OUT and the new tab stays (status; the report)" \
    [tl $r] [list 0 [list $STOPPED [stopq [unproven {xschem new_schematic destroy .x1.drw} [noline .x1.drw t3.sch]]] "short {$SHORTW}" {session places 2 front t3.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t3.sch:0:{R3}:{}:0}}]]
  # after a passed line: a line of a place alone, and the lines that go by the order
  foreach {n line stop short} [list \
      R11a {xschem new_schematic switch .x1.drw} [unproven {xschem new_schematic switch .x1.drw} [noline .x1.drw t2.sch]] $SHORTW \
      R11b {xschem new_schematic switch previous} [byorder {xschem new_schematic switch previous} 3] $SHORTO \
      R11c {xschem destroy_all} [byorder {xschem destroy_all} 3] $SHORTO \
      R11d {xschem new_schematic destroy_all} [byorder {xschem new_schematic destroy_all} 3] $SHORTO \
      R11e {next_tab} [byorder next_tab 3] $SHORTO] {
    set r [giv [string tolower $n] $TWO "wviewer::close ms/tbv/s1\n$line\nxschem wire 0 300 100 300"]
    check "O2358-$n AFTER A PASSED LINE, WITH THREE SCHEMATIC WINDOWS OPEN, THE LINE `$line` (a place no line has proven, or a line that goes by the order of the places or of the visits): NOT CARRIED OUT, the replay stops with the sentence, the three windows stay and no wire is drawn (status; the report)" \
      [tl $r] [list 0 [list $STOPPED [stopq $stop] "short {$short}" {session places 3 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t3.sch:0:{R3}:{}:0}}]]
  }

  # the main window's name is never another window's: a line of `.drw` with no sheet goes by
  # its name also after a passed line; any other place with no sheet carries no proof
  set FRONT2 "xschem new_schematic create_window {} \$t2\nupdate\n"
  set PASSED1 {The replay did not carry out 1 request; see the Command window}
  foreach {n line} [list R13a {xschem new_schematic switch .drw {$tb}} R13b {xschem switch .drw}] {
    set r [giv [string tolower $n] $FRONT2 "wviewer::close ms/tbv/s1\n$line\nxschem wire 0 300 100 300"]
    check "O2358-$n AFTER A PASSED LINE, A LINE OF THE MAIN WINDOW WITH NO WORD `sheet` (`$line`: an older log's line, the short form), a second window in front: THE LINE IS CARRIED OUT BY ITS NAME, as before the item, and the wire after it is drawn in the main window's sheet (status; the report)" \
      [tl $r] [list 0 [list $DONE {stop {}} "short {$PASSED1}" {session places 2 front tb.sch level 0 sheets {tb.sch:1:{R1}:{}:1 t2.sch:0:{R2}:{}:0}}]]
  }
  foreach {n line} [list R13c {xschem new_schematic switch .x1.drw {$t2}} R13d {xschem switch .x1.drw}] {
    set r [giv [string tolower $n] $ONE "wviewer::close ms/tbv/s1\n$line\nxschem wire 0 300 100 300"]
    check "O2358-$n THE SAME LINE FOR ANOTHER PLACE (`$line`): NOT CARRIED OUT; the sentence quotes the line as the log has it, says what the place shows here and that the line carries no proof of its window; no wire is drawn (status; the report)" \
      [tl $r] [list 0 [list $STOPPED [stopq [unproven [string map {{{$t2}} t2.sch} $line] [noline .x1.drw t2.sch]]] "short {$SHORTW}" {session places 2 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  }
  # two windows on one saved sheet
  foreach {n w} {R12a .x1.drw R12b .x2.drw} {
    set r [giv [string tolower $n] "xschem new_schematic create_window {} \$t2\nxschem new_schematic create_window 1 \$t2\nupdate\nxschem new_schematic switch .drw\n" "wviewer::close ms/tbv/s1\nxschem new_schematic switch $w {\$t2} sheet\nxschem wire 0 300 100 300"]
    check "O2358-$n AFTER A PASSED LINE, TWO WINDOWS HERE SHOW ONE SAVED SHEET, A WINDOW'S LINE OF $w: NOT CARRIED OUT, with the sentence of two; no wire is drawn (status; the report)" \
      [tl $r] [list 0 [list $STOPPED [stopq [unproven "xschem new_schematic switch $w t2.sch sheet" "2 tabs or windows here show t2.sch, the sheet that $w showed in the session that wrote the log"]] "short {$SHORTW}" {session places 3 front tb.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:0:{R2}:{}:0 t2.sch:0:{R2}:{}:0}}]]
  }
  # a Quit with the Waveforms window up: the log's last lines, and that log given again
  fixture qv
  set r [child qv s 1 1 "${KEYS}set v \[vdata 0\]\nrep \"viewer there \[vthere\]\"\nmain_front\nquit_xschem"]
  fixture qv
  set r2 [child qv r 1 0 "set a \[again\]\nrep \"door \$a\"\nleave" [logfile qv s]]
  check "O2358-Q1 A QUIT WITH THE WAVEFORMS WINDOW UP (File > `Quit Xschem`, its command): the session ends at status 0 and its log's last lines are these; THAT LOG GIVEN AGAIN in a fresh xschem (status; the session's report; the log's lines; the second status and report)" \
    [list [lindex $r 0] [lindex $r 1] [loglines qv s] [lindex $r2 0] [lindex $r2 1]] \
    [list 0 [list {real keys 1} {viewer there 1}] [list {xschem exit closewindow force}] 0 {}]

  # ── 5. AN ANSWERED CLOSE WRITES THE LINE IT WROTE, AND GIVEN AGAIN IT ASKS ITS BOX ──
  set SECOND "${KEYS}rep \"key \[key_at .drw 60 60 Control_L+n\] front \[front\]\"\nset w2 \[front\]\nplace\ninto \$w2\nciw_type \"xschem load {\$t2}\"\nupdate\nciw_type {xschem wire 0 100 100 100}\n"
  set TAB "${KEYS}.tabs.add invoke\nupdate\nset w2 \[front\]\nrep \"tab \[front\]\"\nciw_type \"xschem load {\$t2}\"\nupdate\nciw_type {xschem wire 0 100 100 100}\n"
  # a log of before: the close's own line, over the unsaved wire
  fixture old
  set r [child old a 1 0 "${LINE}wfile \[file join \$d l.log\] \"xschem new_schematic create_window {}\\nxschem load {\$t2}\\nxschem wire 0 100 100 100\\nxschem new_schematic destroy .x1.drw\\nxschem wire 5 5 50 5\"\nset from \[file join \$d l.log\]\nset a \[again\]\nrep \"door \$a\"\nrep \"session \[ends\]\"\nleave"]
  check "O2358-B1 A CLOSE'S LINE OVER AN UNSAVED WIRE, GIVEN AGAIN: the replay asks its box; answered Cancel there, it stops, the window stays with its wire and the line after it is carried out nowhere (status; the report)" \
    $r [list 0 [list "door raised 0 answer {0} boxes {{{$EXITQ} Escape}} stopped {# replay STOPPED in {a/l.log}: xschem new_schematic destroy .x1.drw: closed no tab or window (the close was not carried out). No later line was carried out: this xschem is not as the session was.}" {session places 2 front t2.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:1:{R2}:{}:1}}]]
  # after a Waveforms window: two windows with an unsaved wire each, the second closed by its
  # corner with the third in front, the box answered OK
  set B2 [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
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
type_in $w2 {xschem wire 0 150 100 150}
main_front
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w3 [front]
place
type_in $w3 "xschem load {$t3}"
update
type_in $w3 {xschem wire 0 100 100 100}
into $w3
answer_next Return
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e] front [front]"
update
rep "asked {$::asked}"
type_in $w3 {xschem wire 0 200 100 200}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  fixture b2
  set r [child b2 s 1 1 $B2]
  fixture b2
  set r2 [child b2 r 1 0 $PAGAIN [logfile b2 s]]
  check "O2358-B2 AFTER A WAVEFORMS WINDOW, TWO WINDOWS WITH AN UNSAVED WIRE EACH, the SECOND closed by its corner while the THIRD is in front, its box answered OK by the real key Return: THE CLOSE WRITES THE LINE IT WROTE, with no word after its place (the session's status; its windows, the close, the box and its answer; the close's line; the session's end)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 4] [lsearch -all -inline -glob [loglines b2 s] {xschem new_schematic destroy*}] [last $r]] \
    [list 0 [list {key ok front .x2.drw} {key ok front .x3.drw} {door 0 front .x3.drw} "asked {{{$EXITQ} Return}}"] [list {xschem new_schematic destroy .x2.drw}] {session places 2 front t3.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t3.sch:2:{R3}:{}:1} bg {}}]
  check "O2358-B3 THAT LOG GIVEN AGAIN in a fresh xschem, where the second window has another name: the log says which name each window got, so the close's line is carried to the window the replay made for that name, AND IT ASKS ITS BOX over the unsaved wires, as a close line does wherever it is carried out; answered Cancel there, the replay stops: NO WINDOW IS CLOSED AND NO UNSAVED WORK GOES, the windows stay with their wires (issue 2363; before it, the replay stopped at the second window's line, with no box: row `B3b`) (status; the door's answer, the box and the stop; the short line; the end)" \
    [list [lindex $r2 0] [tl [lindex [lindex $r2 1] 0]] [lindex [lindex $r2 1] 1] [last $r2]] \
    [list 0 "door raised 0 answer {0} boxes {{{$EXITQ} Escape}} stopped {# replay STOPPED in LOG: xschem new_schematic destroy .x2.drw (carried to .x1.drw, the name the session's .x2.drw has here): closed no tab or window (the tab of that name is not in front). No later line was carried out: this xschem is not as the session was.}" {short {}} {session places 3 front t3.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:2:{R2}:{}:1 t3.sch:1:{R3}:{}:1} bg {}}]
  fixture b2
  set r2 [child b2 b 1 0 $PAGAIN [unmade b2 s]]
  check "O2358-B3b A LOG OF BEFORE (the same log without the lines that say which name each window got), given again in a fresh xschem, where the second window has another name: NO WINDOW IS CLOSED AND NO UNSAVED WORK GOES; the replay stops at the second window's line (its name is not open here), before the close's line and with no box, as it did; the windows stay with their wires (status; the door's answer and the sentence; the short line; the end)" \
    [list [lindex $r2 0] [tl [lindex [lindex $r2 1] 0]] [lindex [lindex $r2 1] 1] [last $r2]] \
    [list 0 [stopd [notopen .x2.drw]] {short {}} {session places 2 front tb.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:1:{R2}:{}:1} bg {}}]
  # the word `force` after a close line's place is no word of the command: the box is asked
  foreach {n make how what} [list \
      B4 $SECOND "ciw_type \"xschem new_schematic destroy \$w2 force\"" {TYPED IN THE COMMAND WINDOW for a second window} \
      B5 $TAB    "ciw_type \"xschem new_schematic destroy \$w2 force\"" {TYPED IN THE COMMAND WINDOW for a second tab} \
      B6 $SECOND "xschem new_schematic destroy \$w2 force" {CALLED FROM A SCRIPT for a second window} \
      B10 "${LINE}$SECOND" {wfile [file join $d f.tcl] "xschem new_schematic destroy $w2 force" ; source [file join $d f.tcl]} {IN A SOURCED FILE for a second window} \
      B11 "${LINE}$SECOND" {proc closeit {} { xschem new_schematic destroy $::w2 force } ; wfile [file join $d l.log] closeit ; replay_action_log_run [file join $d l.log]} {IN A PROCEDURE THAT A LINE OF A REPLAYED FILE CALLS, for a second window} \
      B12 $SECOND {after idle [list xschem new_schematic destroy $w2 force] ; update} {AT AN IDLE MOMENT (`after idle`) for a second window}] {
    set pair [string tolower $n]
    fixture $pair
    set r [child $pair a 1 0 "${make}answer_next Escape\ncatch {$how}\nupdate\nrep \"asked {\$::asked}\"\nrep \"session \[ends\]\"\nleave"]
    check "O2358-$n `xschem new_schematic destroy <place> force`, $what that holds an unsaved wire: THE BOX IS ASKED, as for the line without the word; answered Cancel, the window stays with its wire (status; the box and its answer; the end)" \
      [list [lindex $r 0] [lrange [lindex $r 1] end-1 end]] \
      [list 0 [list "asked {{{$EXITQ} Escape}}" {session places 2 front t2.sch level 0 sheets {tb.sch:0:{R1}:{}:0 t2.sch:1:{R2}:{}:1}}]]
  }
  # in a log that shows a Waveforms window, a close line whose place IS the window the log
  # named is carried out: its own box is asked over the unsaved wire. The Waveforms window is
  # opened AFTER the second window here, so the places are the same in a fresh xschem.
  set B7 [string map [list @KEYS@ $KEYS] {@KEYS@type_in .drw {xschem wire 400 400 500 400}
rep "key [key_at .drw 60 60 Control_L+n] front [front]"
set w2 [front]
place
type_in $w2 "xschem load {$t2}"
update
type_in $w2 {xschem wire 0 100 100 100}
set v [vdata 0]
place
type_in .drw {xschem wire 300 300 400 300}
type_in $w2 {xschem wire 0 150 100 150}
into .drw
rep "front [front]"
answer_next Return
rep "door [catch {eval [wm protocol [winfo toplevel $w2] WM_DELETE_WINDOW]} e]"
update
rep "asked {$::asked}"
type_in .drw {xschem wire 0 200 100 200}
update
rep "session [ends] bg {$::bgerrs}"
leave}]
  set OKAGAIN "answer_next Return 400\nset rc \[catch {replay_action_log_run \$::from} a\]\nif {\$::an_id ne {}} { after cancel \$::an_id }\nupdate\nrep \"door raised \$rc answer {\$a} boxes {\$::asked}\"\nrep \"session \[ends\] bg {\$::bgerrs}\"\nleave"
  fixture b7
  set r [child b7 s 1 1 $B7]
  fixture b7
  set r2 [child b7 r 1 0 $NAGAIN [logfile b7 s]]
  fixture b7
  set r3 [child b7 q 1 0 $OKAGAIN [logfile b7 s]]
  check "O2358-B7 A SECOND WINDOW, THEN A WAVEFORMS WINDOW (the places are the same in a fresh xschem), work in the second window again, then its corner while the main window is in front, its box answered OK by the real key Return: the log names that window's sheet for its place and holds the close's line as it was (the session's status; its report; the window's line and the close's line; the session's end)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 4] [lsearch -all -inline -glob [loglines b7 s] {xschem new_schematic *.x1.drw*}] [last $r]] \
    [list 0 [list {key ok front .x1.drw} {front .drw} {door 0} "asked {{{$EXITQ} Return}}"] [list {xschem new_schematic switch .x1.drw t2.sch sheet} {xschem new_schematic destroy .x1.drw}] {session places 1 front tb.sch level 0 sheets {tb.sch:3:{R1}:{}:1} bg {}}]
  # (the stop's reason is the older code's for a close line of a place that is not in front
  # while the tabs are on: it says `the tab of that name is not in front` also where the place
  # is a window and the box was answered Cancel)
  check "O2358-B8 THAT LOG GIVEN AGAIN in a fresh xschem, the place is the window the log named: THE CLOSE'S LINE IS CARRIED OUT AND ASKS ITS BOX over the unsaved wires; answered Cancel there, the replay stops, the window stays with its wires and the line after it is carried out nowhere (status; the door's answer, the box and the stop; the end)" \
    [list [lindex $r2 0] [nolog [lindex [lindex $r2 1] 0]] [last $r2]] \
    [list 0 "door raised 0 answer {0} boxes {{{$EXITQ} Escape}} stopped {# replay STOPPED in LOG: xschem new_schematic destroy .x1.drw: closed no tab or window (the tab of that name is not in front). No later line was carried out: this xschem is not as the session was.}" {session places 2 front t2.sch level 0 sheets {tb.sch:2:{R1}:{}:1 t2.sch:2:{R2}:{}:1} bg {}}]
  check "O2358-B9 THAT LOG GIVEN AGAIN, the box answered OK as in the session: the window is closed and the replay ends as the session did (status; the door's answer and the box; the end against the session's)" \
    [list [lindex $r3 0] [lindex [lindex $r3 1] 0] [expr {[last $r3] eq [last $r]}]] \
    [list 0 "door raised 0 answer {1} boxes {{{$EXITQ} Return}}" 1]
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
check "O2358-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; with a display the count of children is not 0)" \
  [list $left [expr {!$GUI || [llength $::children] > 0}]] [list {} 1]

# the pointer back where this suite found it (here, after the rows' own `catch`, so that a
# row that failed or a suite that stopped early leaves it there too)
if {$GUI && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
  catch {exec python3 [file join $here real_keys.py] $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
  update
}
if {$::home_is_test} {
  check "O2358-Y THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
  puts "skip: O2358-Y the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
