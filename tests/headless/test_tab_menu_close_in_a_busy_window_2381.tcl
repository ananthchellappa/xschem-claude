# test_tab_menu_close_in_a_busy_window_2381.tcl -- issue 2381: IN A BUSY WINDOW THE TAB MENU'S
# `Close tab` ON A TAB THAT IS NOT IN FRONT CLOSES NOTHING AND SAYS WHY.
#
# A window that is busy with another command (the form of a command waits in it, a point of a
# campaign holds it) does not change its tab. The tab menu's `Close tab` on the tab that is NOT
# in front did not notice: it went on, asked about the sheet IN FRONT and closed THAT tab, with
# its unsaved edit. `Edit netlist` of the same menu showed the netlist of the tab in front. Now
# both do nothing there and say one sentence that names the cure, whole in the Command window
# and short in the status line (tab_busy_say, src/xschem.tcl), and no line is written to the
# session log. What `Close tab` asks and does in a FREE window is as it was; on the tab in
# front of the busy window it is refused too since issue 2449.
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on the display (the
# tab bar is the display's): without a display the rows print a `skip:` line. No sheet of the
# tree is saved: the sheets are files written into this suite's scratch folder.
#   H1 H2  THE HAND'S ROAD: two tabs, each with an unsaved wire; the property form of the wire
#          of the tab in front is up; a REAL right click on the other tab's button and a REAL
#          click on `Close tab` (tests/headless/real_keys.py). Both tabs stand with their
#          edits, nothing is asked, no file is written, the sentence is in both places, the
#          log gets no line. Then the form is closed and the same pick closes the asked tab
#          and asks what it asked before (H1: the box answered OK; H2: Cancel).
#   S1     the same by script in a window marked busy (the mark a point of a campaign puts on
#          its window), then free; R1: that session's log given again on a second copy of the
#          files ends as the session ended
#   S2     `Close tab` on the tab IN FRONT of a busy window is refused as well (issue 2449)
#   S3     the busy window in a session with no Command window: the status line alone
#   N1     `Edit netlist` on the other tab in a busy window shows nothing and says its
#          sentence; the menu's `Save` there says its own (issue 2344); free, `Edit netlist`
#          shows that tab's netlist
#   W1 W2  THE BUSY PLACE IS ANOTHER WINDOW (a tab detached to a window; a second schematic
#          window), its form up, the main window free: `Close tab`, `Edit netlist`, `Save`,
#          `Open symbol` on a tab of the main window, and `Close tab` on its tab in front, do
#          nothing and say the sentence of a press that could not make its window current
#          (bar_press_refused_say, issue 2375), short in the MAIN window's status line; then
#          the form closed and the pick again
#   W3     the same with ANOTHER tab in front of the main window: the short form stands in
#          the status line the main window shows
#   O1     `Open symbol` where the symbol is in a tab already, in a busy window: the sentence
#   K1     the menu put up for a tab that could not be looked at offers the entries of that
#          tab's own kind
#   K2     a guard, a FREE window: the kind is what the look at the tab reads, whatever its
#          file is called (a symbol kept under a name that does not end in .sym)
#   C1-C4  guards, a FREE window: `Close tab` on the tab that is not in front and on the tab
#          in front, with an unsaved edit (Cancel, then OK) and without one
#   Y Z    the test home and the X pointer are left as they were found; nothing of the second
#          xschems is left under their folders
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
set scratch [test_scratch tab_menu_close_busy_2381]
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
after 70000 { catch {rep "STOOD: grab {[grab current]} form [winfo exists .dialog] menu [winfo exists .ctxmenu]"} ; exit 3 }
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
    foreach c [winfo children .ctxmenu] {
      if {[winfo ismapped $c] && [$c cget -text] eq $::pick_label && [$c cget -state] ne {disabled}} { set hit $c ; break }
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
    set o {} ; foreach c [winfo children .ctxmenu] { if {[winfo ismapped $c]} { lappend o [$c cget -text] } }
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
  set cmd [list exec env HOME=[file join $dir home] timeout 90 [info nameofexecutable] --pipe -q]
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
# a child's log with the fixture's folder turned into a second copy's, as a file to give again
proc second_copy_log {tag fx2} {
  set p [file join $::scratch ${tag}_on_second_copy.log]
  set lf [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0]
  set f [open $p w] ; fconfigure $f -translation binary
  puts -nonewline $f [string map [list $::FX/ $fx2/] [rbin $lf]] ; close $f
  return $p
}
proc line_of {r word} { foreach l [lindex $r 1] { if {[string match "$word: *" $l]} { return [string range $l [expr {[string length $word] + 2}] end] } } ; return {} }

set LONG {Close tab of 't2.sch': nothing was closed. This window is busy with another command, so the tab could not be brought up for its close. Let the command under way end (close its dialog, or wait for it), then choose Close tab in the tab's menu again.}
set SHORT {NOT closed: let the command under way end, then Close tab again (this window is busy: 't2.sch')}
set ASKS_T2 {t2.sch: UNSAVED data: want to exit?}
set ASKS_TB {tb.sch: UNSAVED data: want to exit?}
set BOTH {places 2 front .drw tb.sch sheets {tb.sch:1:1 t2.sch:1:1}}
# the lines the close of the tab that is not in front writes (issue 2292): the tab's own, the
# close's, the line of the tab that is in front again
set CLOSED_T2 [list {xschem new_schematic switch .x1.drw t2.sch} {xschem new_schematic destroy .x1.drw} {xschem new_schematic switch .drw tb.sch}]

if {!$GUI} {
  puts "skip: T2381-H1 to T2381-C4 (T2381-W1, T2381-W2, T2381-O1 and T2381-K1 among them) the entries of the tab's menu in a second xschem on the display (no display: the tab bar is the display's)"
} elseif {[catch {
  # ── THE HAND'S ROAD: the property form of a wire up in the tab in front, a real right click on the other tab ──
  set HAND [string map [list @LONG@ $LONG] {
rep "real: [rk_ok]"
edited
logmark
# the wire of the tab in front is selected and its property form is asked for, as the key `q` asks
xschem unselect_all ; xschem select wire 0 ; update
set ::form_n 0
proc form_watch {} {
  if {[winfo exists .dialog] && [winfo viewable .dialog]} {
    rep "form: title {[wm title .dialog]} grab {[grab current]} the window busy [xschem get semaphore]"
    set r [real_pick .tabs.x1 b8]
    update
    rep "busy pick: $r"
    rep "busy: tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] asked {$::mboxes} disk {[disk]} the form still up [winfo exists .dialog] the sentence with its tab's name in the Command window, times [said {@LONG@}] status {[status]} log {[logsince]}"
    # the form is closed by its Cancel, as a hand closes it
    if {[winfo exists .dialog.buttons.cancel]} { .dialog.buttons.cancel invoke } elseif {[winfo exists .dialog]} { destroy .dialog }
    return
  }
  if {[incr ::form_n] > 80} { rep {form: none within its bound} ; return }
  after 100 form_watch
}
after 100 form_watch
set dead2 [after 30000 {rep {form: stood, destroyed} ; catch {destroy .dialog}}]
catch {xschem edit_prop}
after cancel $dead2 ; update
rep "the form closed: the window busy [xschem get semaphore] [ends]"
set ::mboxes {} ; logmark
if {[winfo exists .tabs.x1]} {
  set r [real_pick .tabs.x1 b8]
  update
  rep "free pick: $r"
  rep "free: tabs {[tabs]} asked {$::mboxes} disk {[disk]} log {[logsince]}"
} else {
  rep "free pick: no second tab is left"
  rep "free: tabs {[tabs]}"
}
rep "session: [ends]"
leave
}]
  foreach {n tag ans freeexp endexp} [list \
      H1 h1 ok     [list "tabs {.drw=tb.sch} asked {{$ASKS_T2}} disk {} log {$CLOSED_T2}"] {places 1 front .drw tb.sch sheets {tb.sch:1:1}} \
      H2 h2 cancel [list "tabs {.drw=tb.sch .x1.drw=t2.sch} asked {{$ASKS_T2}} disk {} log {{xschem new_schematic switch .drw tb.sch}}"] $BOTH] {
    set r [child $tag 1 $FX $ans $HAND]
    set made [fxdiff $fx0 [fxget $FX]] ; fxput $FX $fx0
    if {[line_of $r real] ne {1}} {
      puts "skip: T2381-$n the hand's road with a real pointer (this display takes no real clicks: tests/headless/real_keys.py; the child said {[lindex $r 1]})"
      continue
    }
    check "T2381-$n THE HAND'S ROAD, the box would be answered `$ans`: two tabs, each with an unsaved wire, the bench's in front; THE PROPERTY FORM OF THE BENCH'S WIRE IS UP (it holds no grab, the window is busy); A REAL RIGHT CLICK on the other tab's button raises its menu and A REAL CLICK presses `Close tab`: BOTH TABS STAND, the bench's is in front, NOTHING IS ASKED (the box named the sheet IN FRONT, and OK closed that tab with its unsaved wire), no file is written, the form is still up, THE SENTENCE is whole in the Command window and short in the status line, and the log gets no line (status; the form; what the pointer met; the busy window after the pick)" \
      [list [lindex $r 0] [line_of $r form] [line_of $r {busy pick}] [line_of $r busy]] \
      [list 0 {title {Edit Wire properties} grab {} the window busy 1} {under the pointer at the tab 1; menu up, the entry `Close tab` under the pointer 1} "tabs {.drw=tb.sch .x1.drw=t2.sch} front .drw tb.sch asked {} disk {} the form still up 1 the sentence with its tab's name in the Command window, times 1 status {$SHORT} log {}"]
    check "T2381-${n}b THEN THE FORM IS CLOSED by its Cancel: both tabs keep their unsaved marks; THE SAME PICK BY THE SAME REAL CLICKS, in the window that is free now, asks about THE ASKED TAB's sheet as it asked before, and `$ans` there does what it did (OK closes that tab, with the lines of its close; Cancel leaves both) (the window after the form; what the pointer met; the free window after the pick; where the session ends; files written in the whole session)" \
      [list [line_of $r {the form closed}] [line_of $r {free pick}] [line_of $r free] [line_of $r session] $made] \
      [list "the window busy 0 $BOTH" {under the pointer at the tab 1; menu up, the entry `Close tab` under the pointer 1} {*}$freeexp $endexp {}]
  }

  # ── the same by script, in a window marked busy; then free; the log given again ──
  set r [child s1 1 $FX ok [string map [list @LONG@ $LONG] {
edited
logmark
set mark [xschem wait_mark]
tab_ctx_cmd .tabs.x1 close
update
rep "busy: tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] asked {$::mboxes} disk {[disk]} the sentence with its tab's name in the Command window, times [said {@LONG@}] status {[status]} log {[logsince]}"
xschem wait_unmark $mark
rep "unmarked: [ends]"
set ::mboxes {} ; logmark
if {[winfo exists .tabs.x1]} { tab_ctx_cmd .tabs.x1 close ; update }
rep "free: tabs {[tabs]} asked {$::mboxes} disk {[disk]} log {[logsince]}"
ciw_type {xschem wire 100 100 200 100}
update
rep "session: [ends]"
leave
}]]
  set made [fxdiff $fx0 [fxget $FX]] ; fxput $FX $fx0
  check "T2381-S1 `Close tab` ON A TAB THAT IS NOT IN FRONT WHILE THE WINDOW IS BUSY with another command (the mark a point of a campaign puts on its window; the box would be answered OK): the tab cannot be looked at, so NOTHING IS CLOSED AND NOTHING IS ASKED (the tab in front was asked about and closed in its place), one sentence names the cure in the Command window and short in the status line, and the log gets no line; with the mark off both tabs keep their edits, and the same pick closes THE ASKED TAB, asking about its sheet, with the lines of its close (status; the busy window; after the mark; the free pick; where the session ends; files written)" \
    [list [lindex $r 0] [line_of $r busy] [line_of $r unmarked] [line_of $r free] [line_of $r session] $made] \
    [list 0 "tabs {.drw=tb.sch .x1.drw=t2.sch} front .drw tb.sch asked {} disk {} the sentence with its tab's name in the Command window, times 1 status {$SHORT} log {}" $BOTH "tabs {.drw=tb.sch} asked {{$ASKS_T2}} disk {} log {$CLOSED_T2}" {places 1 front .drw tb.sch sheets {tb.sch:2:1}} {}]
  set FX2 [fixture fx_r1]
  set r2 [child r1 0 $FX2 ok "set r \[replay_action_log_run \$from\]\nrep \"door: \$r \[ends\]\"\nleave" [second_copy_log s1 $FX2]]
  check "T2381-R1 THAT SESSION'S LOG GIVEN AGAIN in a fresh xschem on a second copy of the files ends as the session ended, with the bench's tab left and its two wires (the refused pick left no line, so nothing of it is carried out; the log of a session that closed the bench's tab in the other's place left the other tab) and writes no file (status; the door's answer and its end; that end against the session's; the files written there)" \
    [list [lindex $r2 0] [line_of $r2 door] [expr {[line_of $r2 door] eq "1 [line_of $r session]"}] [fxdiff $fx0 [fxget $FX2]]] [list 0 {1 places 1 front .drw tb.sch sheets {tb.sch:2:1}} 1 {}]

  set r [child s2 1 $FX cancel [string map [list @LONG@ $LONG] {
edited
logmark
set mark [xschem wait_mark]
tab_ctx_cmd .tabs.x0 close
update
rep "busy: tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] asked {$::mboxes} disk {[disk]} the sentence with its tab's name in the Command window, times [said {@LONG@}] log {[logsince]}"
xschem wait_unmark $mark
rep "session: [ends]"
leave
}]]
  fxput $FX $fx0
  check "T2381-S2 `Close tab` ON THE TAB IN FRONT of a busy window: nothing is closed and nothing is asked (it asked its box over the command under way; issue 2449), it says no sentence of a tab that could not be brought up, and both tabs keep their edits (status; the busy window; where the session ends)" \
    [list [lindex $r 0] [line_of $r busy] [line_of $r session]] \
    [list 0 "tabs {.drw=tb.sch .x1.drw=t2.sch} front .drw tb.sch asked {} disk {} the sentence with its tab's name in the Command window, times 0 log {}" $BOTH]

  # ── a session with no Command window (a start with no session log): the status line alone ──
  set r [child s3 0 $FX ok {
xschem new_schematic create {} $t2
xschem wire 0 0 50 0
xschem new_schematic switch .drw
xschem wire 0 0 60 0
update
set mark [xschem wait_mark]
tab_ctx_cmd .tabs.x1 close
update
rep "busy: a Command window [winfo exists .ciw.l.t] tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] asked {$::mboxes} disk {[disk]} status {[status]}"
xschem wait_unmark $mark
rep "session: [ends]"
leave
}]
  fxput $FX $fx0
  check "T2381-S3 THE SAME IN A SESSION WITH NO COMMAND WINDOW (a start with no session log): nothing is closed and nothing is asked, and the status line says the short form, the way out first (status; the busy window; where the session ends)" \
    [list [lindex $r 0] [line_of $r busy] [line_of $r session]] \
    [list 0 "a Command window 0 tabs {.drw=tb.sch .x1.drw=t2.sch} front .drw tb.sch asked {} disk {} status {$SHORT}" $BOTH]

  # ── `Edit netlist` on the other tab: the same refused look ──
  set NLONG {Edit netlist of 't2.sch': no netlist was shown. This window is busy with another command, so the tab could not be brought up for its netlist. Let the command under way end (close its dialog, or wait for it), then choose Edit netlist in the tab's menu again.}
  set r [child n1 1 $FX ok [string map [list @NLONG@ $NLONG] {
if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
xschem netlist -noalert
xschem new_schematic create {} $t2
xschem netlist -noalert
xschem new_schematic switch .drw
update
rep "netlists: [lsort [glob -nocomplain -tails -directory [file join $d sim] *]]"
logmark
set mark [xschem wait_mark]
tab_ctx_cmd .tabs.x1 netlist
update
rep "busy: started {$::exe} front [xschem get current_win_path] [file tail [xschem get schname]] the sentence with its tab's name in the Command window, times [said {@NLONG@}] status {[status]} log {[logsince]}"
tab_ctx_cmd .tabs.x1 save
update
rep "busy save: the Save's sentence in the Command window, times [said {Save of 't2.sch': nothing was saved. This window is busy with another command, so the tab could not be brought up for its save. Let the command under way end (close its dialog, or wait for it), then choose Save in the tab's menu again.}] status {[status]} disk {[disk]}"
xschem wait_unmark $mark
set ::exe {}
tab_ctx_cmd .tabs.x1 netlist
update
rep "free: started {$::exe} front [xschem get current_win_path] [file tail [xschem get schname]]"
leave
}]]
  fxput $FX $fx0
  check "T2381-N1 `Edit netlist` ON A TAB THAT IS NOT IN FRONT WHILE THE WINDOW IS BUSY: NO NETLIST IS SHOWN (the editor was started on the netlist of the tab IN FRONT), one sentence names the cure in the Command window and short in the status line, no line in the log; the menu's `Save` there says its own sentence and writes no file, as before (issue 2344); with the mark off `Edit netlist` shows THAT TAB's netlist and the tab in front stays in front (status; the two netlists; the busy window; the Save there; the free window)" \
    [list [lindex $r 0] [line_of $r netlists] [line_of $r busy] [line_of $r {busy save}] [line_of $r free]] \
    [list 0 {t2.spice tb.spice} "started {} front .drw tb.sch the sentence with its tab's name in the Command window, times 1 status {NOT shown: let the command under way end, then Edit netlist again (this window is busy: 't2.sch')} log {}" {the Save's sentence in the Command window, times 1 status {NOT saved: let the command under way end, then Save again (this window is busy: 't2.sch')} disk {}} {started {{0 myeditor t2.spice}} front .drw tb.sch}]

  # ── THE BUSY PLACE IS ANOTHER WINDOW: a window of its own with its form up, the pick in the main window ──
  # the sentence of a press on a window's bars that could not make its window current (issue 2375),
  # with the entry and its tab in the place of the bar's button
  set OLONG {@W@: nothing was done. A command is under way in the other window ('t3.sch'), so the window of this press could not be made the current one. Let that command end there (close its dialog, or wait for it), then press again.}
  set OSHORT {Not done (@W@): let the command under way in the other window ('t3.sch') end, then press again}
  set TWOWIN [string map [list @OLONG@ $OLONG] {
if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
xschem netlist -noalert
ciw_type "xschem new_schematic create {} $::t2"
xschem netlist -noalert
ciw_type {xschem wire 0 0 50 0}
ciw_type "xschem new_schematic create {} $::t2sym"
@OTHER@
ciw_type {xschem wire 0 0 70 0}
ciw_type {xschem new_schematic switch .drw}
ciw_type {xschem wire 0 0 60 0}
update
@FRONT@
# the window of its own is the current one, its wire selected, its property form up (no event
# is carried out between the three: a pointer that rests in another window's sheet makes that
# window current at the next event)
update
xschem new_schematic switch .x3.drw ; xschem unselect_all ; xschem select wire 0
with_form {
  rep "state: current [xschem get current_win_path] [file tail [xschem get schname]] in the window {[xschem get top_path]} busy [expr {[xschem get semaphore] > 0}] the main window shows [xschem get drw_front_win] tabs {[tabs]} places [llength [xschem windows]]"
  logmark
  foreach {key tab label what} {@PICKS@} {
    set ::exe {} ; set ::mboxes {} ; set ::alerts {}
    set e [menu_pick $tab $label]
    update
    rep "$key: entry {$e} places [llength [xschem windows]] current [xschem get current_win_path] asked {$::mboxes} told {$::alerts} started {$::exe} disk {[disk]} said [said [string map [list @W@ $what] {@OLONG@}]] main {[status]} other {[status .x3]} log {[logsince]}"
  }
}
rep "the form closed: busy [xschem get semaphore] [ends] main {[status]}"
# the cure as it is written: the other window's form is closed, the same pick again (with the
# main window's tab the current place, as after the pointer's way across its sheet)
xschem new_schematic switch .drw
set ::mboxes {} ; logmark
set e [menu_pick .tabs.x1 {Close tab}]
update
rep "again: entry {$e} asked {$::mboxes} places [llength [xschem windows]] log {[logsince]}"
leave
}]
  set PICKS5 {
    close    .tabs.x1 {Close tab}    {Close tab of 't2.sch'}
    netlist  .tabs.x1 {Edit netlist} {Edit netlist of 't2.sch'}
    save     .tabs.x1 Save           {Save of 't2.sch'}
    open     .tabs.x1 {Open symbol}  {Open symbol of 't2.sch'}
    front    .tabs.x0 {Close tab}    {Close tab of 'tb.sch'}
  }
  foreach {n tag other how} [list \
      W1 w1 "ciw_type \"xschem new_schematic create {} \$::t3\"\nciw_type {xschem new_schematic switch .drw}\ntab_ctx_cmd .tabs.x3 detach\nupdate\nxschem new_schematic switch .x3.drw\nupdate" {A TAB DETACHED TO A WINDOW OF ITS OWN (the menu's `Detach to window`)} \
      W2 w2 "ciw_type {xschem new_schematic create_window {}}\nupdate\nciw_type \"xschem load {\$::t3}\"\nupdate" {A SECOND SCHEMATIC WINDOW, made as a window}] {
    set r [child $tag 1 $FX cancel [string map [list @OTHER@ $other @FRONT@ {} @PICKS@ $PICKS5] $TWOWIN]]
    set made [fxdiff $fx0 [fxget $FX]] ; fxput $FX $fx0
    set exp {}
    foreach {key what} {close {Close tab of 't2.sch'} netlist {Edit netlist of 't2.sch'} save {Save of 't2.sch'} open {Open symbol of 't2.sch'} front {Close tab of 'tb.sch'}} {
      set label [string range $what 0 [expr {[string first { of } $what] - 1}]]
      lappend exp "entry {$label} places 4 current .x3.drw asked {} told {} started {} disk {} said 1 main {[string map [list @W@ $what] $OSHORT]} other {} log {}"
    }
    set got {} ; foreach key {close netlist save open front} { lappend got [regsub { other \{[^N][^\}]*\} log } [line_of $r $key] { other {} log }] }
    check "T2381-$n THE BUSY PLACE IS ANOTHER WINDOW: $how holds `t3.sch`, is the current place and has THE PROPERTY FORM OF ITS WIRE UP; the main window (tabs `tb.sch` in front, `t2.sch`, `t2.sym`) is free. The tab's menu in the main window, entry by entry, on the tab of `t2.sch`: `Close tab`, `Edit netlist`, `Save`, `Open symbol` (its symbol is in a tab already), then `Close tab` on the tab IN FRONT: nothing is closed, asked, shown, saved or brought in front (the landed code closed THE OTHER WINDOW; the short form stood in the OTHER window's status line and spoke of `this window`), and each time THE SENTENCE OF A PRESS THAT COULD NOT MAKE ITS WINDOW CURRENT is said once, whole in the Command window, naming the other window by its sheet, and SHORT IN THE STATUS LINE OF THE MAIN WINDOW, whose tab bar was pressed; the other window's status line holds no line of a tab's entry; no line in the log (status; the state; the five picks, the other window's own readout left out; files written)" \
      [list [lindex $r 0] [line_of $r state] $got $made] \
      [list 0 {current .x3.drw t3.sch in the window {.x3} busy 1 the main window shows .drw tabs {.drw=tb.sch .x1.drw=t2.sch .x2.drw=t2.sym .x3.drw=t3.sch} places 4} $exp {}]
    check "T2381-${n}b THEN THE OTHER WINDOW'S FORM IS CLOSED: every sheet keeps its wire and its unsaved mark, the short form has come down from the main window's status line (what it said is no longer true), and the same `Close tab` on the tab of `t2.sch` asks about that tab's own sheet as it asked before (Cancel) (after the form, the place in front left out: it follows the pointer; does the main window's status line still hold the short form; the pick again, its line of the place in front left out)" \
      [list [regsub { front [^ ]+ [^ ]+ sheets } [regsub { main \{.*\}$} [line_of $r {the form closed}] {}] { sheets }] [regexp { main \{Not done \(} [line_of $r {the form closed}]] [regsub { log \{.*\}$} [line_of $r again] {}]] \
      [list {busy 0 places 4 sheets {tb.sch:1:1 t2.sch:1:1 t2.sym:0:0 t3.sch:1:1}} 0 "entry {Close tab} asked {{$ASKS_T2}} places 4"]
  }

  # ── the same with ANOTHER TAB IN FRONT of the main window: the short form stands in the status
  #    line the main window SHOWS, the one of the tab in front, not in the first tab's ──
  set r [child w3 1 $FX cancel [string map [list @OTHER@ "ciw_type {xschem new_schematic create_window {}}\nupdate\nciw_type \"xschem load {\$::t3}\"\nupdate" \
      @FRONT@ "xschem new_schematic switch .x1.drw\nupdate" \
      @PICKS@ {
    close    .tabs.x0 {Close tab}    {Close tab of 'tb.sch'}
    save     .tabs.x0 Save           {Save of 'tb.sch'}
    front    .tabs.x1 {Close tab}    {Close tab of 't2.sch'}
  }] $TWOWIN]]
  set made [fxdiff $fx0 [fxget $FX]] ; fxput $FX $fx0
  set exp {}
  foreach {key what} {close {Close tab of 'tb.sch'} save {Save of 'tb.sch'} front {Close tab of 't2.sch'}} {
    set label [string range $what 0 [expr {[string first { of } $what] - 1}]]
    lappend exp "entry {$label} places 4 current .x3.drw asked {} told {} started {} disk {} said 1 main {[string map [list @W@ $what] $OSHORT]} other {} log {}"
  }
  set got {} ; foreach key {close save front} { lappend got [regsub { other \{[^N][^\}]*\} log } [line_of $r $key] { other {} log }] }
  check "T2381-W3 THE SAME WITH ANOTHER TAB IN FRONT OF THE MAIN WINDOW: a second schematic window holds `t3.sch`, is the current place and has the property form of its wire up; the main window shows its SECOND tab, `t2.sch`. `Close tab` and `Save` on the first tab (`tb.sch`, not in front) and `Close tab` on the tab in front: nothing is closed, asked or saved, the sentence is said once in the Command window, and THE SHORT FORM STANDS IN THE STATUS LINE THE MAIN WINDOW SHOWS (a line kept for the first tab, which is not in view, is seen by nobody); no line in the log (status; the state; the three picks, the other window's own readout left out; files written)" \
    [list [lindex $r 0] [line_of $r state] $got $made] \
    [list 0 {current .x3.drw t3.sch in the window {.x3} busy 1 the main window shows .x1.drw tabs {.drw=tb.sch .x1.drw=t2.sch .x2.drw=t2.sym .x3.drw=t3.sch} places 4} $exp {}]

  # ── `Open symbol` / `Open schematic` where the view is in a tab already, in a busy window ──
  set VLONG {@E@ of '@T@': nothing was brought in front. This window is busy with another command, so the tab of '@V@' could not be brought up. Let the command under way end (close its dialog, or wait for it), then choose @E@ in the tab's menu again.}
  set VSHORT {NOT opened: let the command under way end, then @E@ again (this window is busy: '@T@')}
  set r [child o1 1 $FX ok [string map [list @VLONG@ [string map {@E@ {Open symbol} @T@ t2.sch @V@ t2.sym} $VLONG]] {
if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
ciw_type "xschem new_schematic create {} $::t2"
ciw_type "xschem new_schematic create {} $::t2sym"
ciw_type {xschem new_schematic switch .drw}
update
logmark
set mark [xschem wait_mark]
set e [menu_pick .tabs.x1 {Open symbol}]
update
rep "busy: entry {$e} tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] said [said {@VLONG@}] status {[status]} log {[logsince]}"
xschem wait_unmark $mark
set e [menu_pick .tabs.x1 {Open symbol}]
update
rep "free: entry {$e} tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] said [said {@VLONG@}] log {[logsince]}"
leave
}]]
  fxput $FX $fx0
  check "T2381-O1 `Open symbol` ON THE TAB OF A SCHEMATIC WHOSE SYMBOL IS IN A TAB ALREADY, WHILE THE WINDOW IS BUSY: that tab cannot be brought in front, and ONE SENTENCE SAYS SO, whole in the Command window and short in the status line (nothing came in front and nothing was said); no tab is made, no line in the log; with the mark off the same pick brings the symbol's tab in front with its line, as before (status; the busy window; the free window)" \
    [list [lindex $r 0] [line_of $r busy] [line_of $r free]] \
    [list 0 "entry {Open symbol} tabs {.drw=tb.sch .x1.drw=t2.sch .x2.drw=t2.sym} front .drw tb.sch said 1 status {[string map {@E@ {Open symbol} @T@ t2.sch} $VSHORT]} log {}" {entry {Open symbol} tabs {.drw=tb.sch .x1.drw=t2.sch .x2.drw=t2.sym} front .x2.drw t2.sym said 1 log {{xschem new_schematic switch .x2.drw t2.sym}}}]

  # ── the menu put up for a tab that could not be looked at offers the entries of ITS OWN kind ──
  set SCH_OFFERS {{Tab menu} {Copy filename} {Open directory} {Open circuit dir. term.} {Open sim. dir. term.} {Open symbol} {Edit netlist} Save {Close tab} {Detach to window}}
  set SYM_OFFERS {{Tab menu} {Copy filename} {Open directory} {Open circuit dir. term.} {Open sim. dir. term.} {Open schematic} Save {Close tab} {Detach to window}}
  set r [child k1 1 $FX ok [string map [list @VLONG@ [string map {@E@ {Open schematic} @T@ t2.sym @V@ t2.sch} $VLONG]] {
if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
ciw_type "xschem new_schematic create {} $::t2"
ciw_type "xschem new_schematic create {} $::t2sym"
ciw_type {xschem new_schematic switch .drw}
update
rep "free: [list [offers .tabs.x1] [offers .tabs.x2]]"
set mark [xschem wait_mark]
rep "busy: [list [offers .tabs.x1] [offers .tabs.x2]]"
logmark
set e [menu_pick .tabs.x2 {Open schematic}]
update
rep "busy pick: entry {$e} tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] said [said {@VLONG@}] status {[status]} log {[logsince]}"
xschem wait_unmark $mark
# the mirror: the symbol's tab in front and busy, the menu of a schematic's tab
xschem new_schematic switch .x2.drw ; update
set mark [xschem wait_mark]
rep "symbol in front: front [file tail [xschem get schname]] kind [xschem get netlist_type] ; [list [offers .tabs.x1]]"
xschem wait_unmark $mark
leave
}]]
  fxput $FX $fx0
  check "T2381-K1 THE MENU PUT UP FOR A TAB THAT COULD NOT BE LOOKED AT (the window is busy) OFFERS THE ENTRIES OF THAT TAB'S OWN KIND, read from its file: the symbol's tab is offered `Open schematic` and no `Edit netlist`, the schematic's tab `Open symbol` and `Edit netlist`, as in a free window (the symbol's tab was offered the entries of the schematic in front); `Open schematic` picked there, its schematic in a tab already, says the sentence; the mirror, a symbol's tab in front and busy: a schematic's tab is offered a schematic's entries (status; the menus in a free window; in the busy window; the pick; the mirror)" \
    [list [lindex $r 0] [line_of $r free] [line_of $r busy] [line_of $r {busy pick}] [line_of $r {symbol in front}]] \
    [list 0 [list $SCH_OFFERS $SYM_OFFERS] [list $SCH_OFFERS $SYM_OFFERS] "entry {Open schematic} tabs {.drw=tb.sch .x1.drw=t2.sch .x2.drw=t2.sym} front .drw tb.sch said 1 status {[string map {@E@ {Open schematic} @T@ t2.sym} $VSHORT]} log {}" "front t2.sym kind symbol ; [list $SCH_OFFERS]"]

  # ── in a FREE window the kind is what the look reads, whatever the file is called ──
  set r [child k2 1 $FX ok {
if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
ciw_type "xschem new_schematic create {} $::t2"
ciw_type "xschem new_schematic create {} $::t4"
ciw_type {xschem new_schematic switch .drw}
update
rep "free: [list [offers .tabs.x1] [offers .tabs.x2]]"
xschem new_schematic switch .x2.drw ; update
rep "kind: file [file tail [xschem get schname]] kind [xschem get netlist_type]"
leave
}]
  fxput $FX $fx0
  check "T2381-K2 IN A FREE WINDOW THE MENU OFFERS THE ENTRIES OF THE KIND THE LOOK AT ITS TAB READS, WHATEVER THE FILE IS CALLED: a symbol kept under a name that does not end in .sym (`t4.sym.orig`) is offered a symbol's entries (`Open schematic`, no `Edit netlist`), as before; the kind is read from the file's name only where the look could not be made (status; the menus of the schematic's tab and of that tab in a free window; what the engine says of the sheet)" \
    [list [lindex $r 0] [line_of $r free] [line_of $r kind]] \
    [list 0 [list $SCH_OFFERS $SYM_OFFERS] {file t4.sym.orig kind symbol}]

  # ── guards: `Close tab` in a FREE window asks and does what it did ──
  set FREE2 {
edited
foreach a {cancel ok} {
  set ::manswer $a ; set ::mboxes {} ; logmark
  if {[winfo exists @TAB@]} { tab_ctx_cmd @TAB@ close ; update }
  rep "$a: tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] asked {$::mboxes} Ask Save $::sboxes disk {[disk]} log {[logsince]}"
}
rep "session: [ends]"
leave
}
  set r [child c1 1 $FX cancel [string map {@TAB@ .tabs.x1} $FREE2]]
  fxput $FX $fx0
  check "T2381-C1 A GUARD, A FREE WINDOW, `Close tab` ON THE TAB THAT IS NOT IN FRONT, its sheet with an unsaved edit: the box names that tab's sheet; Cancel leaves both tabs and writes the line of the tab in front; OK closes that tab with the lines of its close; no file is written (status; after Cancel; after OK; where the session ends)" \
    [list [lindex $r 0] [line_of $r cancel] [line_of $r ok] [line_of $r session]] \
    [list 0 "tabs {.drw=tb.sch .x1.drw=t2.sch} front .drw tb.sch asked {{$ASKS_T2}} Ask Save 0 disk {} log {{xschem new_schematic switch .drw tb.sch}}" "tabs {.drw=tb.sch} front .drw tb.sch asked {{$ASKS_T2}} Ask Save 0 disk {} log {$CLOSED_T2}" {places 1 front .drw tb.sch sheets {tb.sch:1:1}}]
  set r [child c2 1 $FX cancel [string map {@TAB@ .tabs.x0} $FREE2]]
  fxput $FX $fx0
  check "T2381-C2 A GUARD, A FREE WINDOW, `Close tab` ON THE TAB IN FRONT, its sheet with an unsaved edit: the box names that sheet; Cancel leaves both tabs and writes no line; OK closes it, the other tab's sheet is what the main window shows, with its edit; no file is written (status; after Cancel; after OK; where the session ends)" \
    [list [lindex $r 0] [line_of $r cancel] [line_of $r ok] [line_of $r session]] \
    [list 0 "tabs {.drw=tb.sch .x1.drw=t2.sch} front .drw tb.sch asked {{$ASKS_TB}} Ask Save 0 disk {} log {}" "tabs {.drw=t2.sch} front .drw t2.sch asked {{$ASKS_TB}} Ask Save 0 disk {} log {{xschem new_schematic switch .drw tb.sch} {xschem exit force}}" {places 1 front .drw t2.sch sheets {t2.sch:1:1}}]
  set FREE1 {
ciw_type "xschem new_schematic create {} $::t2"
ciw_type {xschem new_schematic switch .drw}
update
logmark
tab_ctx_cmd @TAB@ close ; update
rep "closed: tabs {[tabs]} front [xschem get current_win_path] [file tail [xschem get schname]] asked {$::mboxes} Ask Save $::sboxes disk {[disk]} log {[logsince]}"
rep "session: [ends]"
leave
}
  set r [child c3 1 $FX cancel [string map {@TAB@ .tabs.x1} $FREE1]]
  fxput $FX $fx0
  check "T2381-C3 A GUARD, A FREE WINDOW, `Close tab` ON THE TAB THAT IS NOT IN FRONT, nothing unsaved: the tab closes with no question, with the lines of its close (status; after the pick; where the session ends)" \
    [list [lindex $r 0] [line_of $r closed] [line_of $r session]] \
    [list 0 "tabs {.drw=tb.sch} front .drw tb.sch asked {} Ask Save 0 disk {} log {$CLOSED_T2}" {places 1 front .drw tb.sch sheets {tb.sch:0:0}}]
  set r [child c4 1 $FX cancel [string map {@TAB@ .tabs.x0} $FREE1]]
  fxput $FX $fx0
  check "T2381-C4 A GUARD, A FREE WINDOW, `Close tab` ON THE TAB IN FRONT, nothing unsaved: the tab closes with no question and the other tab's sheet is what the main window shows (status; after the pick; where the session ends)" \
    [list [lindex $r 0] [line_of $r closed] [line_of $r session]] \
    [list 0 "tabs {.drw=t2.sch} front .drw t2.sch asked {} Ask Save 0 disk {} log {{xschem new_schematic switch .drw tb.sch} {xschem exit}}" {places 1 front .drw t2.sch sheets {t2.sch:0:0}}]
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: T2381-Z no second xschem was started (no display)"
} else {
  check "T2381-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
    [list $left [expr {[llength $::children] > 0}]] [list {} 1]
}

# the pointer back where this suite found it (here, after the rows' own `catch`, so that a
# row that failed or a suite that stopped early leaves it there too)
if {$GUI && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
  catch {exec python3 [file join $here real_keys.py] $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
  update
}
if {!$GUI} {
  puts "skip: T2381-Y what this suite leaves in the test home and where it leaves the pointer (no display: no second xschem was started and no pointer moved)"
} elseif {$::home_is_test} {
  check "T2381-Y THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
  puts "skip: T2381-Y the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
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
