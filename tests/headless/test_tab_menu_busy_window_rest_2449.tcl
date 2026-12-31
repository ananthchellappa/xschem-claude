# test_tab_menu_busy_window_rest_2449.tcl -- issue 2449: THE REMAINING POINTS OF THE TAB'S MENU BESIDE A FORM.
#
#   V1 V2  `Open symbol` WHERE THE VIEW IS IN NO TAB, the property form of a wire up: no tab is
#          made (it was made and came in front, the form stayed up over it), the sentence is
#          said; the form closed, the same pick makes the tab. V1: real clicks on another tab's
#          menu; V2: the menu of the tab in front
#   L1     THE SHORT LINE GOES WHEN ITS WAY OUT WAS FOLLOWED: each refusal's line in the status
#          line comes down when the window is free again; L2: a newer line stays
#   A1     THE ENTRIES ANSWER A SCRIPT: 1 done, 0 not done, in a free and in a busy window
#   K1 K2  THE TAB THE MAIN WINDOW SHOWS STAYS IN FRONT when `Close tab` closes another tab while
#          a detached window is the current one, whatever tab the menu was last put up for
#          (K1: the look by script; K2: by the menu), over every choice of three tabs of four
#   F1 F2  `Close tab` ON THE TAB WHOSE OWN FORM IS UP (a form that waits), real clicks: refused,
#          with nothing unsaved (it closed at once, the form stayed up) and with an unsaved edit
#          (the box came); the form closed, the same pick closes the tab
#   F3 F4  the instance's `Edit Properties`: with a value typed the close is refused with the
#          form's line, which `Cancel` in the form takes down; with nothing typed the form goes
#          with its tab; F5: the form of ANOTHER tab stays up
#   F6     File > `Close schematic` in the same states
#   F7     a tab left with its form up (the tab bar's `+`): its `Close tab` is refused
#   R1 R2  random orders of open, detach, close, form up and down, looks and saves, in one
#          window and with detached windows: no edit goes but by a close that answered 1, no
#          place is without its sheet, a refusal changes nothing, and xschem lives
# Every row is a SECOND XSCHEM on the display (the tab bar is the display's): without one the
# rows print a `skip:` line. No sheet of the tree is saved.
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
set scratch [test_scratch tab_menu_rest_2449]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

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
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

# THE FIXTURE: a folder with tb.sch (a resistor R1), t2.sch (R2), its symbol t2.sym, t3.sch (R3)
# and its own library list. The
# scratch folder is new and empty at every run. `fixture <name>` makes one more copy of it.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set ::KEPT {tb.sch t2.sch t3.sch t2.sym t4.sym.orig}
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
proc fixture {name} {
  set dir [file join $::scratch $name] ; file mkdir $dir
  wfile [file join $dir tb.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
  wfile [file join $dir t2.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
  wfile [file join $dir t3.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
  wfile [file join $dir t2.sym] $::SYM
  wfile [file join $dir t4.sym.orig] $::SYM   ;# a symbol kept under a name that does not end in .sym
  set f [open [file join $dir library.defs] w]
  puts $f "DEFINE devices [file join $::repo xschem_libs_newsym devices]"
  puts $f "DEFINE colib $dir"
  close $f
  return $dir
}
set FX [fixture fx]
proc fxget {dir} { set o {} ; foreach n $::KEPT { lappend o [rbin [file join $dir $n]] } ; return $o }
proc fxput {dir vals} { foreach n $::KEPT v $vals { set f [open [file join $dir $n] w] ; fconfigure $f -translation binary ; puts -nonewline $f $v ; close $f } }
proc fxdiff {a b} { set o {} ; foreach n $::KEPT x $a y $b { if {$x ne $y} { lappend o $n } } ; return $o }
set fx0 [fxget $FX]

# A SECOND XSCHEM on tb.sch of the fixture <fx> (a fresh one), on this suite's display, with a
# session log of its own in <folder>/logdir (<log> 1). <answer> is what the box `UNSAVED data`
# is answered (ok, cancel). Its undo folders and its netlists are made under its own folder.
# Returns {status, report lines}. Every second xschem runs under `timeout`, and ends itself
# before that bound.
set ::children {}
proc child {tag log fx answer body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $fx @FROM@ $from @ANS@ $answer @RK@ [file join $::here real_keys.py]] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set RK {@RK@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set t2sym [file join $fx t2.sym]
set t4 [file join $fx t4.sym.orig]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
file mkdir [file join $d sim] ; set ::netlist_dir [file join $d sim]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# a second xschem that stands ends itself before the bound of its start, and says where it stood
after 100000 { catch {rep "STOOD: grab {[grab current]} form [winfo exists .dialog] menu [winfo exists .ctxmenu] at [expr {[info exists ::at] ? $::at : {}}] "} ; exit 3 }
# the box `<cell>: UNSAVED data: want to exit?` is answered by a stand-in that keeps its words;
# `Ask Save` is counted (no door of these rows asks it)
set ::mboxes {} ; set ::manswer {@ANS@}
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { set m {} ; catch {set m [dict get $args -message]} ; lappend ::mboxes $m ; return $::manswer }
set ::sboxes 0
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return {} }
# what `Edit netlist` starts outside xschem is noted, never started
set ::exe {} ; set ::editor myeditor
catch {rename ::execute ::execute_child}
proc ::execute {args} { lappend ::exe [string map [list $::d/ {}] $args] ; return 0 }
proc ::editor_exists {} { return 1 }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
proc centre {w} { return [list [expr {[winfo rootx $w] + [winfo width $w]/2}] [expr {[winfo rooty $w] + [winfo height $w]/2}]] }
# the tabs there are, in the tab bar's order: read without a look at any tab, so that it reads
# true in a busy window too
proc tabs {} { set o {} ; foreach {w n} [xschem tab_list] { lappend o "$w=[file tail $n]" } ; return $o }
# where the session stands, read with the window FREE: the place in front with its sheet, and
# every tab's sheet with its count of wires and its unsaved mark
proc ends {} {
  set front [xschem get current_win_path] ; set o {}
  foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o "[file tail $n]:[xschem get wires]:[xschem get modified]" }
  xschem new_schematic switch $front
  return "places [llength [xschem windows]] front $front [file tail [xschem get schname]] sheets {$o}"
}
# the sheets of the fixture that are not on disk what they were at the start
set ::disk0 [list [rbin $tb] [rbin $t2] [rbin $t3] [rbin $t2sym]]
proc disk {} { set o {} ; foreach p [list $::tb $::t2 $::t3 $::t2sym] v $::disk0 { if {[rbin $p] ne $v} { lappend o [file tail $p] } } ; return $o }
# is a sentence with these words in the Command window; the status line of the main window
# HOW MANY TIMES a sentence stands in the Command window (a row gives the sentence whole, with
# the name of its tab: said once is 1); the status line of the main window, and of the window <top>
proc said {words} {
  if {![winfo exists .ciw.l.t]} { return 0 }
  set t [.ciw.l.t get 1.0 end] ; set n 0 ; set i 0
  while {[set i [string first $words $t $i]] >= 0} { incr n ; incr i [string length $words] }
  return $n
}
proc status {{top {}}} { set s {} ; catch {set s [$top.statusbar.1 cget -text]} ; return $s }
# THE TAB'S MENU BY ITS OWN ROAD: the menu is put up for the tab's button (tab_context_menu, what
# a right click on the tab runs) and the entry that reads <label> is pressed. Answers the label,
# or what was missing. `offers`: the entries the menu shows, the menu taken down unpressed.
# The menu is LOOKED FOR WITH A BOUND, not at one moment: a machine under load puts it up late,
# and one look that comes too early reads `no menu` where the menu came a moment after. The
# steps are carried out at the second look that finds the menu shown (its entries are placed by
# then); past the bound the menu is taken down, so that the call that waits for it ends.
proc menu_watch {n seen script} {
  if {[winfo exists .ctxmenu] && [winfo viewable .ctxmenu]} {
    if {$seen} { uplevel #0 $script ; return }
    set seen 1
  }
  if {$n >= 80} { catch {destroy .ctxmenu} ; return }
  set ::menu_a [after 100 [list menu_watch [expr {$n + 1}] $seen $script]]
}
proc menu_pick {tab label} {
  set ::picked {no menu} ; set ::pick_label $label
  set ::menu_a [after 200 [list menu_watch 0 0 {
    set hit {}
    foreach ch_ [winfo children .ctxmenu] {
      if {[winfo ismapped $ch_] && [$ch_ cget -text] eq $::pick_label && [$ch_ cget -state] ne {disabled}} { set hit $ch_ ; break }
    }
    if {$hit ne {}} { set ::picked $::pick_label ; $hit invoke } else { set ::picked "no entry `$::pick_label`" ; destroy .ctxmenu }
  }]]
  tab_context_menu $tab
  after cancel $::menu_a
  update
  return $::picked
}
proc offers {tab} {
  set ::offer {no menu}
  set ::menu_a [after 200 [list menu_watch 0 0 {
    set o {} ; foreach ch_ [winfo children .ctxmenu] { if {[winfo ismapped $ch_]} { lappend o [$ch_ cget -text] } }
    set ::offer $o ; destroy .ctxmenu
  }]]
  tab_context_menu $tab
  after cancel $::menu_a ; update
  return $::offer
}
# THE PROPERTY FORM OF THE SELECTED WIRE of the window that is current, as the key `q` asks for
# it; <script> is carried out while the form is up (its call stands until the form goes, so a
# watcher armed before the call looks for the form with a bound), then the form is closed by
# its Cancel, as a hand closes it
proc with_form {script} {
  set ::form_n 0 ; set ::form_script $script
  proc ::form_watch {} {
    if {[winfo exists .dialog] && [winfo viewable .dialog]} {
      if {[catch {uplevel #0 $::form_script} e]} { rep "form: the steps under it raised: $e" }
      if {[winfo exists .dialog.buttons.cancel]} { .dialog.buttons.cancel invoke } elseif {[winfo exists .dialog]} { destroy .dialog }
      return
    }
    if {[incr ::form_n] > 80} { rep {form: none within its bound} ; return }
    after 100 ::form_watch
  }
  after 100 ::form_watch
  set dead [after 30000 {rep {form: stood, destroyed} ; catch {destroy .dialog}}]
  catch {xschem edit_prop}
  after cancel $dead ; update
}
# a box of the editor that only tells something is noted, never put up
set ::alerts {}
catch {rename ::alert_ ::alert_child}
proc ::alert_ {args} { lappend ::alerts [lindex $args 0] ; return }
# the session log's live lines (and the comments of a line that did not run), the fixture's
# folder cut from them; `logmark` notes how many there are, `logsince` gives those added since
proc loglive {} {
  set o {}
  set lf [lindex [glob -nocomplain -directory [file join $::d logdir] *] 0]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list $::fx/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# not saved)} $l]} { lappend o $l }
  }
  return $o
}
proc logmark {} { set ::lognow [llength [loglive]] }
proc logsince {} { return [lrange [loglive] $::lognow end] }
# THE TAB'S MENU BY A HAND: a REAL right click on the tab's button, then a REAL click on the
# menu's entry .ctxmenu.<b>. The menu waits in its own event loop, so the click on its entry is
# made by a watcher that was armed before the right click and looks for the entry with a bound.
# A form or the Command window that lies over the tab's button is moved away first, as a hand
# moves it. Answers what lay under the pointer at the tab and what the watcher met.
proc real_pick {tab b} {
  set ::pick {no menu}
  raise . ; update
  lassign [centre $tab] X Y
  set u [winfo containing $X $Y]
  if {$u ne $tab} {
    foreach w {.dialog .ciw} { if {[winfo exists $w]} { catch {wm geometry $w +200+500} } }
    update ; after 300 ; update ; raise . ; update
    lassign [centre $tab] X Y
    set u [winfo containing $X $Y]
  }
  set ::pick_n 0
  proc ::pick_watch {b} {
    if {[winfo exists .ctxmenu.$b] && [winfo viewable .ctxmenu.$b]} {
      lassign [centre .ctxmenu.$b] x y
      set ::pick "menu up, the entry `[.ctxmenu.$b cget -text]` under the pointer [expr {[winfo containing $x $y] eq ".ctxmenu.$b"}]"
      rk m:$x,$y w:150 b:1 w:150
      return
    }
    if {[incr ::pick_n] > 60} { set ::pick {no menu within its bound} ; return }
    after 100 [list ::pick_watch $b]
  }
  after 100 [list ::pick_watch $b]
  set dead [after 9000 {catch {destroy .ctxmenu}}]
  rk m:$X,$Y w:200 b:3 w:200
  # the right click is carried out here: the menu comes and waits; this goes on when it went
  set n 0 ; while {[incr n] < 100} { update ; after 50 ; if {$::pick ne {no menu} && ![winfo exists .ctxmenu]} break }
  after cancel $dead
  catch {after cancel [list ::pick_watch $b]}
  update
  return "under the pointer at the tab [expr {$u eq $tab}]; $::pick"
}
# two tabs, each with an unsaved wire, the bench's tab (tb.sch) in front
proc edited {} {
  ciw_type "xschem new_schematic create {} $::t2"
  ciw_type {xschem wire 0 0 50 0}
  ciw_type {xschem new_schematic switch .drw}
  ciw_type {xschem wire 0 0 60 0}
  update
}
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load $tb
update
xschem zoom_full
update
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  # its home is a folder of its own: what a second xschem writes into its home (the places
  # of its windows first of all) stays out of the home this suite shares with other suites
  file mkdir [file join $dir home]
  set cmd [list exec env HOME=[file join $dir home] timeout 120 [info nameofexecutable] --pipe -q]
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc line_of {r word} { foreach l [lindex $r 1] { if {[string match "$word: *" $l]} { return [string trim [string range $l [expr {[string length $word] + 2}] end]] } } ; return {} }
# what every row's second xschem reads: the tab the bar marks as the one in front, and the
# state after a step
set U {
proc raised {} { foreach w [winfo children .tabs] { if {[winfo class $w] eq {Button} && [$w cget -background] eq {Palegreen}} { return [$w cget -text] } } ; return {} }
proc up {} { if {[winfo exists .dialog]} { return [wm title .dialog] } ; return {} }
proc place {} { return "tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] form {[up]} asked {$::mboxes} log {[logsince]}" }
# is a refusal's line gone: `gone` (a blank line, or the pointer's readout), else the line
proc blank {} { set s [status] ; return [expr {[string trim $s] eq {} || [string match {mouse = *} $s] ? {gone} : $s}] }
proc wire_picked {} { xschem unselect_all ; xschem select wire 0 ; update }
# the instance's form on R1 of the sheet in front; <typed> 1: another value is typed in it
proc inst_form {typed} {
  xschem unselect_all ; xschem select instance 0 ; update
  xschem edit_prop
  set n 0 ; while {[incr n] < 60 && !([winfo exists .dialog.fnav] && [winfo viewable .dialog])} { update ; after 50 }
  update
  if {$typed} { set e $::slickprop::cur(entry,value) ; $e delete 0 end ; $e insert 0 7k ; update }
}
if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
logmark
}
set VLONG {Open symbol of '@T@': nothing was opened. This window is busy with another command, so no tab was made for '@V@'. Let the command under way end (close its dialog, or wait for it), then choose Open symbol in the tab's menu again.}
set VSHORT {NOT opened: let the command under way end, then Open symbol again (this window is busy: '@T@')}
set FLONG {@E@ of 'tb.sch': nothing was closed. This window is busy with another command, so its sheet is not closed under it. Let the command under way end (close its dialog, or wait for it), then @A@ again.}
set FSHORT {NOT closed: let the command under way end, then @E@ again (this window is busy: 'tb.sch')}
set TWO {.drw=tb.sch .x1.drw=t2.sch}

if {!$GUI} {
  puts "skip: T2449-V1 to T2449-R2 the entries of the tab's menu in a second xschem on the display (no display: the tab bar is the display's)"
} elseif {[catch {
  # ── the other view is in no tab yet ──
  foreach {n tag tab short view last} {V1 v1 .tabs.x1 t2.sch t2.sym .x2.drw=t2.sym  V2 v2 .tabs.x0 tb.sch tb.sym .x2.drw=tb.sym} {
    set r [child $tag 1 $FX cancel "$U[string map [list @TAB@ $tab @LONG@ [string map [list @T@ $short @V@ $view] $VLONG]] {
rep "real: [rk_ok]"
edited
wire_picked ; logmark
with_form {
  rep "pick: [real_pick @TAB@ b6]"
  update
  rep "busy: [place] said [said {@LONG@}] status {[status]} edits [xschem get modified]"
}
rep "free: status [blank] [place]"
real_pick @TAB@ b6 ; update
rep "again: tabs {[tabs]} front [xschem get current_win_path] log {[logsince]}"
leave
}]"]
    fxput $FX $fx0
    if {[line_of $r real] ne {1}} { puts "skip: T2449-$n real clicks (this display takes none)" ; continue }
    check "T2449-$n `Open symbol` WHERE THE SYMBOL IS IN NO TAB YET, THE PROPERTY FORM OF A WIRE UP, real clicks on the menu of $short: NO TAB IS MADE (it was, and came in front of the form's sheet), one sentence says so in the Command window and short in the status line, no line in the log, the form stands over its own sheet; the form closed, the short line has gone and the same pick makes the tab with its line (status; the pick; busy; free; again)" \
      [list [lindex $r 0] [line_of $r pick] [line_of $r busy] [line_of $r free] [line_of $r again]] \
      [list 0 {under the pointer at the tab 1; menu up, the entry `Open symbol` under the pointer 1} \
        "tabs {$TWO} front .drw tb.sch form {Edit Wire properties} asked {} log {} said 1 status {[string map [list @T@ $short] $VSHORT]} edits 1" \
        "status gone tabs {$TWO} front .drw tb.sch form {} asked {} log {}" \
        "tabs {$TWO $last} front .x2.drw log {{xschem new_schematic create 1 $view}}"]
  }

  # ── the short line goes when the window is free ──
  set r [child l1 1 $FX cancel "$U[string map [list] {
edited
ciw_type "xschem new_schematic create {} $::t3" ; ciw_type {xschem new_schematic switch .drw}
foreach {k e} [list close close save save netlist netlist view [list open $t2sym schematic] tab [list open $t3 symbol] term {simterm {} unread} front close] {
  set ::mboxes {}
  set mark [xschem wait_mark]
  set a [tab_ctx_cmd [expr {$k eq {front} ? {.tabs.x0} : {.tabs.x1}}] $e]
  set s [status]
  xschem wait_unmark $mark
  rep "$k: answer $a line {[string range $s 0 22]} then [blank] held [xschem get statusmsg_hold]"
}
set mark [xschem wait_mark] ; tab_ctx_cmd .tabs.x1 close ; xschem statusmsg -hold {a newer line} ; xschem wait_unmark $mark
rep "newer: [blank]"
leave
}]"]
  fxput $FX $fx0
  check "T2449-L1 THE SHORT LINE OF EACH REFUSED ENTRY GOES WHEN THE WINDOW IS FREE AGAIN (it stood until the pointer moved in the sheet), and each refusal ANSWERS 0: `Close tab`, `Save`, `Edit netlist`, `Open` with the view in no tab and in a tab, `Open sim. dir. term.`, `Close tab` on the tab in front" \
    [list [lindex $r 0] [line_of $r close] [line_of $r save] [line_of $r netlist] [line_of $r view] [line_of $r tab] [line_of $r term] [line_of $r front]] \
    [list 0 {answer 0 line {NOT closed: let the com} then gone held 0} {answer 0 line {NOT saved: let the comm} then gone held 0} {answer 0 line {NOT shown: let the comm} then gone held 0} {answer 0 line {NOT opened: let the com} then gone held 0} {answer 0 line {NOT opened: let the com} then gone held 0} {answer 0 line {Close the open form or } then gone held 0} {answer 0 line {NOT closed: let the com} then gone held 0}]
  check "T2449-L2 A NEWER LINE STAYS where the window is free again" [line_of $r newer] {a newer line}

  # ── the entries answer a script, in a free window ──
  set r [child a1 1 $FX cancel "$U[string map [list] {
edited
set o {}
foreach {k t e} [list copy .tabs.x1 copy dir .tabs.x1 dir nonetlist .tabs.x1 netlist cancel .tabs.x1 close cancelfront .tabs.x0 close save .tabs.x1 save close .tabs.x1 close] {
  lappend o $k [tab_ctx_cmd $t $e] ; update
}
xschem new_schematic switch .drw ; xschem netlist -noalert ; lappend o netlist [tab_ctx_cmd .tabs.x0 netlist]
lappend o open [tab_ctx_cmd .tabs.x0 [list open $t2sym schematic]] ; update
xschem new_schematic switch .drw
lappend o found [tab_ctx_cmd .tabs.x0 [list open $t2sym schematic]] ; update
lappend o detach [tab_ctx_cmd .tabs.x[string range [file rootname [lindex [xschem tab_list] 2]] 2 end] detach] ; update
xschem new_schematic switch .drw
set ::manswer ok
lappend o one [tab_ctx_cmd .tabs.x0 close] ; update
lappend o empty [tab_ctx_cmd .tabs.x0 close]
rep "answers: $o"
rep "end: [tabs] boxes [llength $::mboxes]"
leave
}]"]
  fxput $FX $fx0
  check "T2449-A1 EACH ENTRY ANSWERS 1 WHERE IT DID WHAT IT IS FOR, 0 WHERE NOT (an empty text in both cases before): a netlist that is not there and a close answered Cancel are 0; a save, a close, a netlist shown, a tab made, a tab brought in front, a tab detached, the close of the main window's only tab (asked, OK) and of an empty sheet are 1 (status; the answers; what is left)" \
    [list [lindex $r 0] [line_of $r answers] [line_of $r end]] \
    [list 0 {copy 1 dir 1 nonetlist 0 cancel 0 cancelfront 0 save 1 close 1 netlist 1 open 1 found 1 detach 1 one 1 empty 1} {.drw=untitled.sch .x1.drw=t2.sym boxes 3}]

  # ── the tab the main window shows stays in front ──
  foreach {n tag how what} {K1 k1 script {looked at by script} K2 k2 menu {the menu was put up for and left}} {
    set r [child $tag 1 $FX ok "$U[string map [list @HOW@ $how] {
set runs 0 ; set bad {} ; set ans {}
foreach fr {0 1 3 4} { foreach cl {0 1 3 4} { foreach lk {0 1 3 4} {
  if {$fr == $cl || $lk == $cl || $lk == $fr} continue
  foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { xschem new_schematic switch $w ; xschem set_modify 0 ; xschem new_schematic destroy $w } }
  update ; xschem new_schematic switch .drw ; xschem set_modify 0 ; xschem load $::tb
  foreach f [list $t2 $t3 $t2sym $t4] { xschem new_schematic create {} $f }
  update ; xschem new_schematic detach .x2.drw ; update
  set P(0) .drw ; foreach k {1 3 4} { set P($k) .x$k.drw }
  xschem new_schematic switch $P($cl) ; xschem wire 0 0 50 0
  xschem new_schematic switch $P($fr) ; update ; set want [file tail [xschem get schname]]
  xschem new_schematic switch .x2.drw
  # the pointer rests in the detached window's sheet, so that the menu's end brings no other in front
  event generate .x2.drw <Motion> -warp 1 -x 200 -y 200 ; update
  if {{@HOW@} eq {script}} { xschem new_schematic switch $P($lk) {} 0 ; xschem new_schematic switch .x2.drw } else { offers .tabs.x$lk ; xschem new_schematic switch .x2.drw }
  set ::mboxes {}
  set a [tab_ctx_cmd .tabs.x$cl close]
  set now [xschem get current_win_path]
  xschem new_schematic switch [xschem get drw_front_win] ; set got [file tail [xschem get schname]]
  incr runs
  if {$got ne $want} { lappend bad "front $fr closed $cl looked $lk: shows $got for $want" }
  if {$a ne {1} || $now ne {.x2.drw} || [llength $::mboxes] != 1} { lappend ans "answer $a current $now boxes [llength $::mboxes]" }
}}}
rep "runs: $runs"
rep "bad: [llength $bad] [lindex $bad 0]"
rep "ans: [llength $ans] [lindex $ans 0]"
leave
}]"]
    fxput $FX $fx0
    check "T2449-$n `Close tab` ON A TAB THAT IS NOT IN FRONT WHILE A DETACHED WINDOW IS THE CURRENT ONE leaves the tab the main window shows in front, also where a third tab was $what before (the main window then showed THAT tab); the detached window stays the current one, the close answers 1 and asks once (status; how many; the wrong tab shown; another answer or place)" \
      [list [lindex $r 0] [line_of $r runs] [line_of $r bad] [line_of $r ans]] [list 0 24 0 0]
  }

  # ── Close tab on the tab whose own form is up ──
  foreach {n tag edit asked} {F1 f1 0 {} F2 f2 1 {{tb.sch: UNSAVED data: want to exit?}}} {
    set r [child $tag 1 $FX ok "$U[string map [list @EDIT@ $edit @LONG@ [string map {@E@ {Close tab} @A@ {choose Close tab in the tab's menu}} $FLONG]] {
rep "real: [rk_ok]"
edited
if {!@EDIT@} { xschem set_modify 0 }
wire_picked ; logmark
with_form {
  rep "pick: [real_pick .tabs.x0 b8]"
  update
  rep "busy: [place] said [said {@LONG@}] status {[status]}"
}
rep "free: status [blank] edits [xschem get modified] wires [xschem get wires]"
real_pick .tabs.x0 b8 ; update
rep "again: tabs {[tabs]} asked {$::mboxes}"
leave
}]"]
    fxput $FX $fx0
    if {[line_of $r real] ne {1}} { puts "skip: T2449-$n real clicks (this display takes none)" ; continue }
    check "T2449-$n `Close tab` ON THE TAB IN FRONT WITH ITS WIRE'S PROPERTY FORM UP, [expr {$edit ? {an unsaved edit on the sheet} : {nothing unsaved}}], real clicks: NOTHING IS CLOSED OR ASKED (the tab went and the form stayed up over the next tab's sheet), the sentence is said; the form closed, the short line has gone and the same pick closes the tab (status; the pick; busy; free; again)" \
      [list [lindex $r 0] [line_of $r pick] [line_of $r busy] [line_of $r free] [line_of $r again]] \
      [list 0 {under the pointer at the tab 1; menu up, the entry `Close tab` under the pointer 1} \
        "tabs {$TWO} front .drw tb.sch form {Edit Wire properties} asked {} log {} said 1 status {[string map {@E@ {Close tab}} $FSHORT]}" \
        "status gone edits $edit wires 1" "tabs {.drw=t2.sch} asked {$asked}"]
  }

  # ── the instance's form, which does not wait; File > Close schematic ──
  set r [child f3 1 $FX ok "$U[string map [list] {
edited ; xschem set_modify 0
inst_form 1 ; logmark
rep "typed: answer [tab_ctx_cmd .tabs.x0 close] [place] status {[status]} said [said {Close tab of 'tb.sch': nothing was closed, because the form `Edit Properties` holds a change that was not applied. Press OK or Cancel in that form first, then choose Close tab in the tab's menu again.}]"
set n0 [xschem get ntabs]
rep "file: answer [expr {[close_schematic_entry] == $n0}] [place] status {[status]}"
slickprop::cancel ; update
rep "left: status [blank]"
xschem new_schematic switch .x1.drw ; xschem set_modify 0 ; inst_form 1
xschem new_schematic switch .drw ; update
rep "other: answer [tab_ctx_cmd .tabs.x0 close] tabs {[tabs]} form {[up]}"
leave
}]"]
  fxput $FX $fx0
  check "T2449-F3 THE INSTANCE'S FORM HOLDS A TYPED VALUE THAT WAS NOT APPLIED: `Close tab` on its tab, and File > `Close schematic`, close nothing and say the form's line (the value went with no word); Cancel in the form takes the line down (status; the menu's entry; the File menu's; after Cancel)" \
    [list [lindex $r 0] [line_of $r typed] [line_of $r file] [line_of $r left]] \
    [list 0 "answer 0 tabs {$TWO} front .drw tb.sch form {Edit Properties} asked {} log {} status {Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close tab)} said 1" \
      "answer 1 tabs {$TWO} front .drw tb.sch form {Edit Properties} asked {} log {} status {Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close schematic)}" {status gone}]
  check "T2449-F5 THE FORM OF ANOTHER TAB does not stop the close of this one and stays up" [line_of $r other] {answer 1 tabs {.drw=t2.sch} form {Edit Properties}}
  # the line as the engine keeps it, one for each tab (the bar shows the last one said by any)
  set r [child f8 1 $FX ok "$U[string map [list] {
proc line {} { set s [string trim [xschem get statusmsg]] ; return [expr {[string match {mouse = *} $s] ? {} : $s}] }
edited ; xschem set_modify 0 ; xschem new_schematic switch .x1.drw ; xschem set_modify 0 ; xschem new_schematic switch .drw
xschem new_schematic switch .x1.drw ; xschem set_modify 0 ; inst_form 1
xschem new_schematic switch .drw ; update
rep "behind: answer [tab_ctx_cmd .tabs.x1 close] front [xschem get current_win_path] status {[line]}"
slickprop::cancel ; update
rep "left: {[line]}"
rep "gone: answer [tab_ctx_cmd .tabs.x0 close] tabs {[tabs]} status {[line]}"
leave
}]"]
  fxput $FX $fx0
  check "T2449-F8 THE FORM WITH A TYPED VALUE IS OF A TAB BEHIND: its `Close tab` is refused and the line is the one of the tab IN FRONT (it went to the tab behind, unseen); Cancel takes it down, and it does not come up with the other tab, no form up (it did)" \
    [list [line_of $r behind] [line_of $r left] [line_of $r gone]] \
    [list "answer 0 front .drw status {Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close tab)}" "{}" "answer 1 tabs {.drw=t2.sch} status {}"]
  set r [child f9 1 $FX ok "$U[string map [list] {
proc line {} { set s [string trim [xschem get statusmsg]] ; return [expr {[string match {mouse = *} $s] ? {} : $s}] }
edited ; xschem set_modify 0 ; xschem new_schematic switch .x1.drw ; xschem set_modify 0 ; xschem new_schematic switch .drw
inst_form 1
set a [tab_ctx_cmd .tabs.x0 close] ; set b [line]
rep "stale: $a [string match {Press OK*} $b] [tab_ctx_cmd .tabs.x1 close] {[line]} [up]"
leave
}]"]
  fxput $FX $fx0
  check "T2449-F9 A CLOSE THAT GOES THROUGH TAKES DOWN `nothing was closed` of the refusal before it (it stayed)" [line_of $r stale] {0 1 1 {} Edit Properties}
  set r [child f4 1 $FX cancel "$U[string map [list] {
edited
inst_form 0
rep "cancel: answer [tab_ctx_cmd .tabs.x0 close] form {[up]} tabs {[tabs]}"
set ::manswer ok
rep "ok: answer [tab_ctx_cmd .tabs.x0 close] form {[up]} tabs {[tabs]}"
xschem set_modify 0 ; inst_form 0
close_schematic_entry ; update
rep "file: form {[up]} sheet [file tail [xschem get schname]] asked [llength $::mboxes]"
leave
}]"]
  fxput $FX $fx0
  check "T2449-F4 THE INSTANCE'S FORM WITH NOTHING TYPED does not stop the close: the box asks about the sheet's unsaved edit, Cancel leaves the tab and the form, OK closes the tab AND THE FORM WITH IT (it stayed up over the next tab's sheet); File > `Close schematic` the same (status; Cancel; OK; the File menu's entry on the one tab)" \
    [list [lindex $r 0] [line_of $r cancel] [line_of $r ok] [line_of $r file]] \
    [list 0 "answer 0 form {Edit Properties} tabs {$TWO}" {answer 1 form {} tabs {.drw=t2.sch}} {form {} sheet untitled.sch asked 2}]
  set r [child f6 1 $FX ok "$U[string map [list @LONG@ [string map {@E@ {Close schematic} @A@ {choose File > Close schematic}} $FLONG]] {
edited ; wire_picked ; logmark
with_form { set n0 [xschem get ntabs] ; rep "busy: answer [expr {[close_schematic_entry] == $n0}] [place] said [said {@LONG@}] status {[status]}" }
rep "free: status [blank]"
close_schematic_entry ; update
rep "again: tabs {[tabs]} asked {$::mboxes}"
leave
}]"]
  fxput $FX $fx0
  check "T2449-F6 File > `Close schematic` WITH THE FORM OF A WIRE UP closes and asks nothing and says its sentence; the form closed, the line has gone and the entry closes the tab as before (status; busy; free; again)" \
    [list [lindex $r 0] [line_of $r busy] [line_of $r free] [line_of $r again]] \
    [list 0 "answer 1 tabs {$TWO} front .drw tb.sch form {Edit Wire properties} asked {} log {} said 1 status {[string map {@E@ {Close schematic}} $FSHORT]}" {status gone} {tabs {.drw=t2.sch} asked {{tb.sch: UNSAVED data: want to exit?}}}]

  # ── a tab left with its form up ──
  set r [child f7 1 $FX ok "$U[string map [list] {
edited ; wire_picked
with_form {
  .tabs.add invoke ; update
  rep "left: front [xschem get current_win_path] busy [xschem get semaphore]"
  rep "close: answer [tab_ctx_cmd .tabs.x0 close] tabs {[tabs]} current [xschem get current_win_path] main [xschem get drw_front_win] bar [raised] form {[up]} asked {$::mboxes}"
}
rep "free: busy [xschem get semaphore] status [blank] answer [tab_ctx_cmd .tabs.x0 close] asked {$::mboxes}"
leave
}]"]
  fxput $FX $fx0
  check "T2449-F7 A TAB LEFT WITH ITS FORM UP (the tab bar's `+` makes a tab in a busy window): its `Close tab` is refused (it was asked about and closed under its form) and that tab is in front with its form; the form closed, the same entry asks and closes (status; the tab left; the refusal; free)" \
    [list [lindex $r 0] [line_of $r left] [line_of $r close] [line_of $r free]] \
    [list 0 {front .x2.drw busy 0} "answer 0 tabs {$TWO .x2.drw=untitled.sch} current .drw main .drw bar tb.sch* form {Edit Wire properties} asked {}" {busy 0 status gone answer 1 asked {{tb.sch: UNSAVED data: want to exit?}}}]

  # ── random orders ──
  # Each sheet that is opened gets a wire as long as its own number, so a sheet is known by its
  # contents. After every step the places are read one by one: each sheet that was not closed
  # by a close that answered 1 is there once, with its wire and its unsaved mark, and every
  # detached window is still a window. A form that waits is the mark it puts on its window.
  foreach {n tag seed win} {R1 r1 7 0 R2 r2 11 1} {
    set r [child $tag 1 $FX ok "$U[string map [list @SEED@ $seed @WIN@ $win] {
expr {srand(@SEED@)}
proc rnd {n} { return [expr {int(rand()*$n)}] }
set ::next 0 ; array set ::live {} ; set ::marks {} ; set ::bad {} ; array set ::did {}
# the sheet of the current place by the length of its one wire
proc mine {} { if {[xschem get wires] < 1} { return {} } ; lassign [xschem wire_coord 0] x1 y1 x2 y2 ; return [expr {round(abs($x2-$x1))}] }
proc mark_sheet {} { incr ::next ; xschem wire 0 0 [expr {$::next*10}] 0 ; set ::live([expr {$::next*10}]) 1 }
proc freed {} { foreach m $::marks { xschem wait_unmark $m } ; set ::marks {} }
proc look_all {} {
  set o {} ; set back [xschem get current_win_path]
  foreach e [xschem windows] {
    set w [lindex $e 0] ; xschem new_schematic switch $w {} 0
    if {[xschem get current_win_path] ne $w} { lappend o busy ; continue }
    if {![winfo exists [lindex $e 1]]} { lappend o "no window for $w" }
    set m [mine] ; if {$m ne {}} { lappend o $m:[xschem get modified] }
  }
  xschem new_schematic switch $back {} 0
  return [lsort $o]
}
proc want {} { set o {} ; foreach k [array names ::live] { lappend o $k:1 } ; return [lsort $o] }
mark_sheet
set steps 0
for {set i 0} {$i < 220} {incr i} {
  set busy [llength $::marks]
  set l {} ; foreach e [xschem windows] { if {[lindex $e 1] eq {.}} { lappend l [lindex $e 0] } }
  set w [lindex $l [rnd [llength $l]]] ; set b .tabs.x[string range [file rootname $w] 2 end] ; if {$w eq {.drw}} { set b .tabs.x0 }
  set all {} ; foreach e [xschem windows] { lappend all [lindex $e 0] }
  set act [lindex {open open open detach close close front look view up down switch save} [rnd 13]]
  if {$act eq {detach} && !@WIN@} { set act switch }
  incr ::did($act$busy)
  set before [array names ::live] ; set shown [xschem get drw_front_win]
  switch -- $act {
    open   { if {!$busy && [llength $all] < 7} { xschem new_schematic create {} $::t2 ; mark_sheet } }
    detach { if {$w ne {.drw} && !$busy} { tab_ctx_cmd $b detach } }
    front - close {
      if {$act eq {front}} { set w $shown ; set b .tabs.x[string range [file rootname $w] 2 end] ; if {$w eq {.drw}} { set b .tabs.x0 } }
      set key {}
      if {!$busy} { set back [xschem get current_win_path] ; xschem new_schematic switch $w {} 0 ; set key [mine] ; xschem new_schematic switch $back {} 0 }
      set a [tab_ctx_cmd $b close]
      if {$busy && $a ne {0}} { lappend ::bad "step $i: a busy window's close answered $a" }
      if {!$busy && $a ne {1}} { lappend ::bad "step $i: a free window's close answered $a" }
      if {$a eq {1} && $key ne {}} { unset -nocomplain ::live($key) }
    }
    look   { offers $b }
    view   { if {$busy} { set c0 [llength [xschem windows]] ; set a [tab_ctx_cmd $b [list open $::t4 schematic]] ; if {[llength [xschem windows]] != $c0} { lappend ::bad "step $i: a tab was made in a busy window" } } }
    up     { if {!$busy} { lappend ::marks [xschem wait_mark] } }
    down   { freed }
    switch { xschem new_schematic switch [lindex $all [rnd [llength $all]]] }
    save   { if {$busy && $w ne [xschem get current_win_path] && [tab_ctx_cmd $b save] ne {0}} { lappend ::bad "step $i: a busy window saved another tab" } }
  }
  xschem set_modify [xschem get modified]
  update
  incr steps ; set ::at "step $i $act busy $busy tab $w of [llength $all]"
  if {![llength $::marks]} {
    set got [look_all]
    if {$got ne [want]} { lappend ::bad "step $i $act: the sheets {$got} for {[want]}" ; break }
  }
}
freed
rep "steps: $steps closes [expr {[info exists ::did(close0)] && [info exists ::did(front0)] && [info exists ::did(close1)] && [info exists ::did(front1)]}] end [expr {[look_all] eq [want]}]"
rep "bad: [llength $::bad] [lindex $::bad 0]"
leave
}]"]
    fxput $FX $fx0
    check "T2449-$n RANDOM ORDERS [expr {$win ? {WITH DETACHED WINDOWS} : {IN ONE WINDOW}}]: open, close (the tab in front, another), the menu put up and left, `Open` and `Save` in a busy window, a form up and down[expr {$win ? {, detach} : {}}], each sheet with an unsaved wire of its own: no edit goes but by a close that answered 1, every place has its sheet and its window, a busy window closes and opens nothing, and xschem lives (status; the steps; what went wrong)" \
      [list [lindex $r 0] [line_of $r steps] [line_of $r bad] [line_of $r STOOD]] [list 0 {220 closes 1 end 1} 0 {}]
  }
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: T2449-Z no second xschem was started (no display)"
} else {
  check "T2449-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
    [list $left [expr {[llength $::children] > 0}]] [list {} 1]
}

# the pointer back where this suite found it (here, after the rows' own `catch`, so that a
# row that failed or a suite that stopped early leaves it there too)
if {$GUI && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
  catch {exec python3 [file join $here real_keys.py] $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
  update
}
if {!$GUI} {
  puts "skip: T2449-Y what this suite leaves in the test home and where it leaves the pointer (no display: no second xschem was started and no pointer moved)"
} elseif {$::home_is_test} {
  check "T2449-Y THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
  puts "skip: T2449-Y the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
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
