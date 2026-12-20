# test_tab_menu_save_names_its_tab_2344.tcl -- issue 2344: THE TAB MENU'S ENTRIES THAT ACT ON A
# TAB NAME THAT TAB IN THE SESSION LOG (`Save`, `Open symbol`, `Open schematic`).
#
# 1. `Save` ON A TAB THAT IS NOT IN FRONT. The entry looks at its tab without drawing it, saves,
#    and goes back. The save's line (`xschem save`) saves the tab in front, and the log held it
#    alone, under the line of whatever tab was in front: the session wrote the tab's file, and
#    the log given again wrote ANOTHER sheet's file, with that sheet's unsaved edit, and left
#    the saved tab's edit unsaved. Now the tab's own line (`xschem new_schematic switch <window>
#    <file>`) stands before the save's line and the line of the tab that is in front again
#    after it (tab_ctx_cmd, src/xschem.tcl), as issue 2292 gave the menu's `Close tab`. With a
#    Waveforms window's place in front before the menu, the main window's own place is in front
#    after the Save, with its tab's line, and no line names the viewer's place (as `Close tab`,
#    issue 2328).
# 2. `Open symbol` / `Open schematic` made a tab with the cell's other view (or brought the tab
#    that holds it in front) and wrote no line: the wire and the save made there next were
#    carried out, when the log was given again, in the sheet that was in front before the menu,
#    and THAT sheet's file was written. Now the entry writes the line that makes its tab
#    (`xschem new_schematic create 1 <file>`), or the line of the tab that came in front.
# 3. `Save` ON A TAB THAT IS NOT IN FRONT, IN A WINDOW BUSY WITH ANOTHER COMMAND: the window
#    does not change its tab, and the entry saved the tab in front in the other one's place
#    with nothing said. Now nothing is saved and one sentence names the cure
#    (tab_save_busy_say).
# 4. (issue 2346) IN A LIBRARY THAT KEEPS A CELL'S VIEWS IN FOLDERS (<cell>/schematic/<cell>.sch,
#    <cell>/symbol/<cell>.sym) `Open symbol` opened an empty sheet <cell>.sym in the folder
#    `schematic`, a file that is not there; `Open schematic` the mirror. Now the entry opens the
#    other view's own file where it is there (tab_other_view_file).
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on the display (the
# tab bar is the display's): without a display the rows print a `skip:` line. No sheet of the
# tree is saved: the sheets are files written into this suite's scratch folder, and a log is
# given again on a SECOND COPY of those files.
#   A1     two tabs, both edited, `Save` on the one that is not in front, a wire: the file
#          written, the log
#   A2     A1's log given again on a second copy of the files: the same file is written, the
#          other is untouched, and the replay ends as the session ended
#   A3     a guard: `Save` on the tab in front writes the save's line alone, as before
#   R1 R2  `Save` on a tab that is not in front, read-only with an unsaved edit: nothing is
#          written, the tab's line and the line of the tab in front stand in the log; given again
#   V1 V2  the same as A1 A2 with a Waveforms window's place in front before the menu
#   V3     the viewer's place in front, `Save` on the tab the main window shows
#   M1 M2  a guard: a separate schematic window in front before the menu (there the lines of the
#          windows were written already, issue 2313): each line stands once; given again
#   B1     `Save` on the other tab in a window marked busy (the mark a point of a campaign puts
#          on its window): no file, the sentence, no line of a save
#   F1 F1R `Open symbol` on the tab that is not in front, a wire, a save: the tab made, the file
#          written, the line that makes the tab; given again on a second copy
#   F2 F2R `Open schematic` on a symbol's tab that is not in front; given again
#   F3 F3R the symbol is in a tab already: that tab comes in front, with its line; given again
#   F4     a guard: the symbol's tab is in front already: no line
#   F5 F5R `Open symbol` with a separate schematic window open beside the tabs; given again
#   L1 L1R (issue 2346) a cell whose views are folders: the menu's own road, `Open symbol` opens
#          the symbol's own file, the line names it; given again on a second copy
#   L2     (issue 2346) the mirror: `Open schematic` on such a cell's symbol
#   L3     (issue 2346) a guard: views side by side in one folder, and a cell in folders whose
#          other view is not there, are offered the file they were offered before
#   L5 L6  (issue 2346) the tab of a new cell's still empty schematic: what the menu offers, and
#          the pick
#   L7-L10 (issue 2346) the other view is not there yet: in a library with view folders nothing
#          is opened and one sentence names the door for a new view; in one folder as before
#   L4     (issue 2346) a guard: the other view both beside the tab's own file and in the folder
#          beside: the one beside is offered, as before
#   D1 D2  a guard: `Detach to window` on a tab that is not in front names its tab in its own
#          line; given again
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
set scratch [test_scratch tab_menu_save_2344]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: a folder with tb.sch (a resistor R1), t2.sch (R2), its symbol t2.sym, t3.sch (R3),
# a library `lib` that keeps each cell's views in folders, and its own library list. The
# scratch folder is new and empty at every run. `fixture <name>` makes one more copy of it.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set ::KEPT {t2.sch t2.sym t3.sch tb.sch lib/cella/schematic/cella.sch lib/cella/symbol/cella.sym}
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
  # a library that keeps a cell's views in folders: cella with both views, cellb with a
  # schematic and no symbol, cellc with a symbol and no schematic; celld and celle with the
  # other view BOTH beside the tab's own file and in the folder beside
  foreach {cell view ext body} [list cella schematic .sch "$::head\nC {devices/res} 200 0 0 0 {name=R5 value=5k}" \
      cella symbol .sym $::SYM cellb schematic .sch "$::head\nC {devices/res} 200 0 0 0 {name=R6 value=6k}" cellc symbol .sym $::SYM \
      celld schematic .sch "$::head\nC {devices/res} 200 0 0 0 {name=R7 value=7k}" celld schematic .sym $::SYM celld symbol .sym $::SYM \
      celle symbol .sym $::SYM celle symbol .sch "$::head\nC {devices/res} 200 0 0 0 {name=R8 value=8k}" celle schematic .sch "$::head\nC {devices/res} 200 0 0 0 {name=R9 value=9k}"] {
    file mkdir [file join $dir lib $cell $view]
    wfile [file join $dir lib $cell $view $cell$ext] $body
  }
  # a NEW cell's still EMPTY schematic (a sheet with no device yet): cellf in folders with no
  # symbol, cellg in folders with its symbol in the folder beside; t4 with no symbol and t5
  # with its symbol beside, in one folder
  foreach {cell view ext body} [list cellf schematic .sch $::head cellg schematic .sch $::head cellg symbol .sym $::SYM] {
    file mkdir [file join $dir lib $cell $view]
    wfile [file join $dir lib $cell $view $cell$ext] $body
  }
  wfile [file join $dir t4.sch] $::head ; wfile [file join $dir t5.sch] $::head ; wfile [file join $dir t5.sym] $::SYM
  set f [open [file join $dir library.defs] w]
  puts $f "DEFINE devices [file join $::repo xschem_libs_newsym devices]"
  puts $f "DEFINE colib $dir"
  close $f
  return $dir
}
set FX [fixture fx]
# the sheets of a fixture as they are on disk; the names of those that differ between two readings
proc fxget {dir} { set o {} ; foreach n $::KEPT { lappend o [rbin [file join $dir $n]] } ; return $o }
proc fxput {dir vals} { foreach n $::KEPT v $vals { set f [open [file join $dir $n] w] ; fconfigure $f -translation binary ; puts -nonewline $f $v ; close $f } }
proc fxdiff {a b} { set o {} ; foreach n $::KEPT x $a y $b { if {$x ne $y} { lappend o $n } } ; return $o }
set fx0 [fxget $FX]

# A SECOND XSCHEM on <sheet> of the fixture <fx> (a fresh one), on this suite's display, with a
# session log of its own in <folder>/logdir (<log> 1). Its undo folders are made under its own
# folder. Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {}
proc child {tag log fx sheet body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $fx @FROM@ $from @SHEET@ $sheet] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set t2sym [file join $fx t2.sym]
set cella [file join $fx lib cella schematic cella.sch]
set cellasym [file join $fx lib cella symbol cella.sym]
set cellb [file join $fx lib cellb schematic cellb.sch]
set cellcsym [file join $fx lib cellc symbol cellc.sym]
set celld [file join $fx lib celld schematic celld.sch]
set cellesym [file join $fx lib celle symbol celle.sym]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
set ::DISP [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
# the boxes, each counted and answered by a stand-in: `Already open` (::answer), every other
# message box (::manswer), `save file?` (::sanswer: yes, no, {} for Cancel)
set ::boxes 0 ; set ::answer cancel
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
set ::mboxes 0 ; set ::manswer ok
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { incr ::mboxes ; return $::manswer }
set ::sboxes 0 ; set ::sanswer yes
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return $::sanswer }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# where the session stands: the count of windows and tabs, the level, the place in front with
# its sheet, every place's sheet with its wires and its unsaved mark, the boxes asked
proc ends {} {
  set front [xschem get current_win_path] ; set o {}
  foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o "[file tail $n]:[xschem get wires]:[xschem get modified]" }
  xschem new_schematic switch $front
  return "places [llength [xschem windows]] level [xschem get currsch] front $front [file tail [xschem get schname]] sheets {$o} boxes $::boxes/$::mboxes/$::sboxes"
}
# THE TAB'S MENU BY ITS OWN ROAD: the menu is put up for the tab's button (tab_context_menu, what
# a right click on the tab runs) and its entry `Open symbol` / `Open schematic` is pressed.
# Answers the entry's label, or what was missing. `menu_offers`: the file that entry would
# open, by the entry's own command, with the menu taken down unpressed.
proc menu_pick {tab {press 1}} {
  set ::picked {no menu}
  set a [after 400 [list apply {{press} {
    if {![winfo exists .ctxmenu]} { return }
    if {![winfo exists .ctxmenu.b6]} { set ::picked {no entry} ; destroy .ctxmenu ; return }
    if {$press} { set ::picked [.ctxmenu.b6 cget -text] ; .ctxmenu.b6 invoke ; return }
    regexp {\{open \{(.*)\} [a-z]+\}} [.ctxmenu.b6 cget -command] -> f
    set ::picked "[.ctxmenu.b6 cget -text]: [string map [list $::fx/ {}] $f]" ; destroy .ctxmenu
  }} $press]]
  set b [after 6000 {catch {destroy .ctxmenu}}]
  tab_context_menu $tab
  after cancel $a ; after cancel $b
  update
  return $::picked
}
proc menu_offers {tab} { return [menu_pick $tab 0] }
# the sheet in front: its place, its file under the fixture, its kind, what it holds
proc sheet {} { return "front [xschem get current_win_path] [string map [list $::fx/ {}] [xschem get schname]] kind [xschem get netlist_type] devices [xschem get instances] lines [xschem get lines 4]" }
# is a sentence with these words in the Command window
proc said {words} {
  if {![winfo exists .ciw.l.t]} { return 0 }
  return [expr {[string first $words [.ciw.l.t get 1.0 end]] >= 0}]
}
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load [file join $fx @SHEET@]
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
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a child's log: its live lines, and the comments of a line that did not run (the fixture's
# folder cut from them)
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
# a child's log with the fixture's folder turned into a second copy's, as a file to give again
proc second_copy_log {tag fx2} {
  set p [file join $::scratch ${tag}_on_second_copy.log]
  set f [open $p w] ; fconfigure $f -translation binary
  puts -nonewline $f [string map [list $::FX/ $fx2/] [rbin [logfile $tag]]] ; close $f
  return $p
}
proc session_end {r} { return [string map {{session } {}} [lindex [lindex $r 1] end]] }
# a replay's end against its session's where the replay holds no viewer's window (the place the
# tab bar lists last, an empty sheet)
proc vend {s} {
  regsub { untitled\.sch:0:0\}} $s "\}" s
  if {[regexp {^places (\d+) } $s -> n]} { regsub {^places \d+ } $s "places [expr {$n - 1}] " s }
  return $s
}

if {!$GUI} {
  puts "skip: T2344-A1 to T2344-D2 the tab menu's `Save`, `Open symbol`, `Open schematic` and `Detach to window` in a second xschem on the display (no display: the tab bar is the display's)"
} elseif {[catch {
  # two tabs, each with an unsaved wire, the bench's tab (tb.sch) in front
  set EDITED "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 0 0 50 0}\nciw_type {xschem new_schematic switch .drw}\nciw_type {xschem wire 0 0 60 0}\nupdate\n"
  set HEAD [list "xschem new_schematic create {} t2.sch" {xschem wire 0 0 50 0} {xschem new_schematic switch .drw} {xschem wire 0 0 60 0}]
  set SAVED "update\nrep \"after the Save: front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\] the main window shows \[xschem get drw_front_win\]\"\n"
  set SESS "ciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends\]\"\nleave"
  set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave"

  # ── `Save` on the tab that is not in front ──
  set r [child a1 1 $FX tb.sch "${EDITED}tab_ctx_cmd .tabs.x1 save\n$SAVED$SESS"]
  set fx1 [fxget $FX] ; fxput $FX $fx0
  check "T2344-A1 THE SESSION: two tabs, each with an unsaved wire, the bench's in front, the tab menu's `Save` on the OTHER tab, a wire: that tab's file is written and no other, the bench's tab is in front with its edit unsaved, and the log holds THE SAVED TAB'S LINE BEFORE THE SAVE'S and THE LINE OF THE TAB IN FRONT AGAIN after it (the save's line stood under the bench's lines) (status; the report; the files written; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fx1] [loglines a1]] \
    [list 0 [list {after the Save: front .drw tb.sch the main window shows .drw} {session places 2 level 0 front .drw tb.sch sheets {tb.sch:2:1 t2.sch:1:0} boxes 0/0/0}] {t2.sch} [concat $HEAD [list {xschem new_schematic switch .x1.drw t2.sch} {xschem save} {xschem new_schematic switch .drw tb.sch} {xschem wire 100 100 200 100}]]]
  set FX2 [fixture fx_a2]
  set r2 [child a2 0 $FX2 tb.sch $AGAIN [second_copy_log a1 $FX2]]
  set fx2 [fxget $FX2]
  check "T2344-A2 THAT LOG GIVEN AGAIN in a fresh xschem ON A SECOND COPY OF THE FILES writes THE SAME FILE, byte for byte what the session wrote, leaves the other untouched and ends as the session ended (it wrote the bench's file with the bench's unsaved wire and left the other tab's edit unsaved) (status; the door's answer and its end against the session's; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fx2] [expr {[lindex $fx2 0] eq [lindex $fx1 0]}]] \
    [list 0 "door 1 [session_end $r]" {t2.sch} 1]

  set r [child a3 1 $FX tb.sch "${EDITED}tab_ctx_cmd .tabs.x0 save\n$SAVED$SESS"]
  set fx3 [fxget $FX] ; fxput $FX $fx0
  check "T2344-A3 A GUARD, `Save` ON THE TAB IN FRONT: its file is written and no other, and the log holds the save's line alone after the wire's, no line of a tab, as before (status; where the session ends; the files written; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [fxdiff $fx0 $fx3] [loglines a3]] \
    [list 0 {places 2 level 0 front .drw tb.sch sheets {tb.sch:2:1 t2.sch:1:1} boxes 0/0/0} {tb.sch} [concat $HEAD [list {xschem save} {xschem wire 100 100 200 100}]]]

  # ── a Save that is refused: the tab is read-only with an unsaved edit ──
  set RO "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 0 0 50 0}\nxschem set readonly 1\nciw_type {xschem new_schematic switch .drw}\nciw_type {xschem wire 0 0 60 0}\nupdate\n"
  set r [child r1 1 $FX tb.sch "${RO}tab_ctx_cmd .tabs.x1 save\n$SAVED$SESS"]
  set fx4 [fxget $FX] ; fxput $FX $fx0
  check "T2344-R1 THE SESSION, THE OTHER TAB READ-ONLY WITH AN UNSAVED EDIT, `Save` on it: no file is written, the bench's tab is in front, and the log holds that tab's line, no save's line, and the line of the tab in front again (status; the report; the files written; the log's lines from the tab's line on)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fx4] [lrange [loglines r1] 4 end]] \
    [list 0 [list {after the Save: front .drw tb.sch the main window shows .drw} {session places 2 level 0 front .drw tb.sch sheets {tb.sch:2:1 t2.sch:1:1} boxes 0/0/0}] {} [list {xschem new_schematic switch .x1.drw t2.sch} {xschem new_schematic switch .drw tb.sch} {xschem wire 100 100 200 100}]]
  set FX2 [fixture fx_r2]
  set r2 [child r2 0 $FX2 tb.sch $AGAIN [second_copy_log r1 $FX2]]
  check "T2344-R2 THAT LOG GIVEN AGAIN on a second copy of the files writes no file and ends as the session ended (status; the door's answer and its end against the session's; the files written there)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 [fxget $FX2]]] [list 0 "door 1 [session_end $r]" {}]

  # ── with a Waveforms window's place in front before the menu ──
  # the viewer's window of a saved state of the bench's cell, made in the fixture's library; then ITS place in front.
  # Once a Waveforms window took a place in this xschem a tab's line carries the mark that its sheet proves the
  # window's name at a replay (issue 2358): rows V1 and V3 hold the lines in that form, row V2 gives them again
  set VIEW "catch {library_new_view colib tb ngspice_state1 ngspice_state1}\nset vk \[ase::session_key colib tb ngspice_state1\]\nase::session_open \$vk \[file normalize \[xschem cellview_path colib/tb ngspice_state1\]\]\nwviewer::open \$vk\nupdate\nset vwin \[dict get \$::wviewer::windows \$vk win_path\]\nxschem new_schematic switch .drw\nupdate\n"
  set VFRONT "xschem new_schematic switch \$vwin\nupdate\nrep \"before: the place in front is the viewer's \[expr {\[xschem get current_win_path\] eq \$vwin && \[window_is_viewer \$vwin\]}\]\"\nset ::boxes 0\n"
  set r [child v1 1 $FX tb.sch "$EDITED$VIEW${VFRONT}tab_ctx_cmd .tabs.x1 save\n$SAVED$SESS"]
  set fx5 [fxget $FX] ; fxput $FX $fx0
  check "T2344-V1 THE SESSION, A WAVEFORMS WINDOW'S PLACE IN FRONT before the menu, `Save` on the tab that is not shown, a wire typed: that tab's file is written and no other, THE MAIN WINDOW'S PLACE (the bench's tab) IS IN FRONT after the Save and the wire is on the bench, and the log holds the saved tab's line, the save's, the bench's tab's line and the wire's, no line of the viewer's place (the viewer's place stayed in front, the wire was refused there, and the save's line stood under the bench's lines) (status; the report; the files written; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fx5] [loglines v1]] \
    [list 0 [list {before: the place in front is the viewer's 1} {after the Save: front .drw tb.sch the main window shows .drw} {session places 3 level 0 front .drw tb.sch sheets {tb.sch:2:1 t2.sch:1:0 untitled.sch:0:0} boxes 0/0/0}] {t2.sch} [concat $HEAD [list {xschem new_schematic switch .x1.drw t2.sch sheet} {xschem save} {xschem new_schematic switch .drw tb.sch sheet} {xschem wire 100 100 200 100}]]]
  set FX2 [fixture fx_v2]
  set r2 [child v2 0 $FX2 tb.sch $AGAIN [second_copy_log v1 $FX2]]
  set fx6 [fxget $FX2]
  check "T2344-V2 THAT LOG GIVEN AGAIN in a fresh xschem (no viewer there) on a second copy of the files writes the same file, leaves the other untouched and ends as the session ended (status; the door's answer and its end against the session's, the viewer's place apart; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fx6] [expr {[lindex $fx6 0] eq [lindex $fx5 0]}]] \
    [list 0 "door 1 [vend [session_end $r]]" {t2.sch} 1]
  set r [child v3 1 $FX tb.sch "$EDITED$VIEW${VFRONT}tab_ctx_cmd .tabs.x0 save\n$SAVED$SESS"]
  set fx7 [fxget $FX] ; fxput $FX $fx0
  check "T2344-V3 THE VIEWER'S PLACE IN FRONT, `Save` ON THE TAB THE MAIN WINDOW SHOWS (the bench's): its file is written and no other, the main window's place is in front after it, and the log holds the bench's tab's line before the save's and no second one after it (status; the report's lines after the Save; the files written; the log's lines after the head)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [fxdiff $fx0 $fx7] [lrange [loglines v3] 4 end]] \
    [list 0 [list {after the Save: front .drw tb.sch the main window shows .drw} {session places 3 level 0 front .drw tb.sch sheets {tb.sch:2:1 t2.sch:1:1 untitled.sch:0:0} boxes 0/0/0}] {tb.sch} [list {xschem new_schematic switch .drw tb.sch sheet} {xschem save} {xschem wire 100 100 200 100}]]

  # ── a guard: with a separate schematic window in front before the menu ──
  set SEP "${EDITED}ciw_type {xschem new_schematic create_window {}}\nupdate\nciw_type \"xschem load {\$t3}\"\nupdate\nciw_type {xschem wire 0 0 70 0}\nupdate\n"
  set r [child m1 1 $FX tb.sch "${SEP}rep \"before: front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\]\"\ntab_ctx_cmd .tabs.x1 save\n$SAVED$SESS"]
  set fx8 [fxget $FX] ; fxput $FX $fx0
  check "T2344-M1 A GUARD, A SEPARATE SCHEMATIC WINDOW IN FRONT (a third sheet, edited) beside the two tabs, `Save` on the tab that is not shown, a wire typed: that tab's file is written and no other, the separate window is in front again and the wire is on its sheet, and the log holds the saved tab's line, the save's, the separate window's line and the wire's, EACH ONCE (with a separate schematic window the lines of the windows were written already, issue 2313) (status; the report; the files written; the log's last four lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fx8] [lrange [loglines m1] end-3 end]] \
    [list 0 [list {before: front .x2.drw t3.sch} {after the Save: front .x2.drw t3.sch the main window shows .drw} {session places 3 level 0 front .x2.drw t3.sch sheets {tb.sch:1:1 t2.sch:1:0 t3.sch:2:1} boxes 0/0/0}] {t2.sch} [list {xschem new_schematic switch .x1.drw t2.sch} {xschem save} {xschem new_schematic switch .x2.drw t3.sch} {xschem wire 100 100 200 100}]]
  set FX2 [fixture fx_m2]
  set r2 [child m2 0 $FX2 tb.sch $AGAIN [second_copy_log m1 $FX2]]
  set fx9 [fxget $FX2]
  check "T2344-M2 THAT LOG GIVEN AGAIN on a second copy of the files writes the same file, leaves the others untouched and ends as the session ended (status; the door's answer and its end against the session's; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fx9] [expr {[lindex $fx9 0] eq [lindex $fx8 0]}]] \
    [list 0 "door 1 [session_end $r]" {t2.sch} 1]

  # ── `Save` in a window that is busy with another command: the tab asked for cannot be looked at ──
  set r [child b1 1 $FX tb.sch "${EDITED}set mark \[xschem wait_mark\]\ntab_ctx_cmd .tabs.x1 save\nupdate\nrep \"in the busy window: status {\[xschem get statusmsg\]} the sentence in the Command window \[said {nothing was saved}\]\"\nxschem wait_unmark \$mark\n$SAVED$SESS"]
  set fxb [fxget $FX] ; fxput $FX $fx0
  check "T2344-B1 `Save` ON A TAB THAT IS NOT IN FRONT WHILE THE WINDOW IS BUSY with another command (the mark a point of a campaign puts on its window): the tab cannot be looked at, so NOTHING IS SAVED (the tab in front was saved in its place, with nothing said), one sentence names the cure in the Command window and short in the status line, and the log holds no line of a save (status; the report; the files written; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fxb] [loglines b1]] \
    [list 0 [list {in the busy window: status {NOT saved: let the command under way end, then Save again (this window is busy: 't2.sch')} the sentence in the Command window 1} {after the Save: front .drw tb.sch the main window shows .drw} {session places 2 level 0 front .drw tb.sch sheets {tb.sch:2:1 t2.sch:1:1} boxes 0/0/0}] {} [concat $HEAD [list {xschem wire 100 100 200 100}]]]

  # ── `Open symbol` / `Open schematic`: the entry writes the line that makes its tab ──
  set TWO "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem new_schematic switch .drw}\nupdate\n"
  set OPENED "update\nrep \"after the open: front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\]\"\nciw_type {xschem wire 0 0 70 0}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"
  set r [child f1 1 $FX tb.sch "${TWO}tab_ctx_cmd .tabs.x1 \[list open \$t2sym spice\]\n$OPENED"]
  set fxf [fxget $FX] ; fxput $FX $fx0
  check "T2344-F1 THE SESSION, `Open symbol` on the tab that is not in front, a wire typed, a save: a third tab with the symbol is made and in front, the wire is drawn there, the symbol's file is written and no other, and the log holds THE LINE THAT MAKES THE TAB before the wire's and the save's (it held the wire and the save alone, under the bench's lines) (status; the report; the files written; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fxf] [loglines f1]] \
    [list 0 [list {after the open: front .x2.drw t2.sym} {session places 3 level 0 front .x2.drw t2.sym sheets {tb.sch:0:0 t2.sch:0:0 t2.sym:1:0} boxes 0/0/0}] {t2.sym} [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw} {xschem new_schematic create 1 t2.sym} {xschem wire 0 0 70 0} {xschem save}]]
  set FX2 [fixture fx_f1r]
  set r2 [child f1r 0 $FX2 tb.sch $AGAIN [second_copy_log f1 $FX2]]
  set fxg [fxget $FX2]
  check "T2344-F1R THAT LOG GIVEN AGAIN on a second copy of the files makes the same tabs, writes THE SAME FILE, byte for byte what the session wrote, and leaves the others untouched (no tab was made, the wire was drawn in the bench and the bench's file was written) (status; the door's answer and its end against the session's; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fxg] [expr {[lindex $fxg 1] eq [lindex $fxf 1]}]] \
    [list 0 "door 1 [session_end $r]" {t2.sym} 1]
  set r [child f2 1 $FX tb.sch "ciw_type \"xschem new_schematic create {} \$t2sym\"\nciw_type {xschem new_schematic switch .drw}\nupdate\ntab_ctx_cmd .tabs.x1 \[list open \$t2 symbol\]\n$OPENED"]
  set fxh [fxget $FX] ; fxput $FX $fx0
  check "T2344-F2 THE SESSION, `Open schematic` on a symbol's tab that is not in front, a wire typed, a save: a third tab with the schematic is made and in front, its file is written and no other, and the log holds the line that makes the tab (status; the report; the files written; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fxh] [loglines f2]] \
    [list 0 [list {after the open: front .x2.drw t2.sch} {session places 3 level 0 front .x2.drw t2.sch sheets {tb.sch:0:0 t2.sym:0:0 t2.sch:1:0} boxes 0/0/0}] {t2.sch} [list "xschem new_schematic create {} t2.sym" {xschem new_schematic switch .drw} {xschem new_schematic create 1 t2.sch} {xschem wire 0 0 70 0} {xschem save}]]
  set FX2 [fixture fx_f2r]
  set r2 [child f2r 0 $FX2 tb.sch $AGAIN [second_copy_log f2 $FX2]]
  set fxi [fxget $FX2]
  check "T2344-F2R THAT LOG GIVEN AGAIN on a second copy of the files makes the same tabs and writes the same file (status; the door's answer and its end against the session's; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fxi] [expr {[lindex $fxi 0] eq [lindex $fxh 0]}]] \
    [list 0 "door 1 [session_end $r]" {t2.sch} 1]
  set THREE "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type \"xschem new_schematic create {} \$t2sym\"\n"
  set r [child f3 1 $FX tb.sch "${THREE}ciw_type {xschem new_schematic switch .drw}\nupdate\ntab_ctx_cmd .tabs.x1 \[list open \$t2sym spice\]\n$OPENED"]
  set fxj [fxget $FX] ; fxput $FX $fx0
  check "T2344-F3 THE SESSION, `Open symbol` WHERE THE SYMBOL IS IN A TAB ALREADY: no tab is made, that tab comes in front, and the log holds ITS LINE, as a click on that tab writes it, before the wire's and the save's (status; the report; the files written; the log's lines after the tabs' making)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fxj] [lrange [loglines f3] 2 end]] \
    [list 0 [list {after the open: front .x2.drw t2.sym} {session places 3 level 0 front .x2.drw t2.sym sheets {tb.sch:0:0 t2.sch:0:0 t2.sym:1:0} boxes 0/0/0}] {t2.sym} [list {xschem new_schematic switch .drw} {xschem new_schematic switch .x2.drw t2.sym} {xschem wire 0 0 70 0} {xschem save}]]
  set FX2 [fixture fx_f3r]
  set r2 [child f3r 0 $FX2 tb.sch $AGAIN [second_copy_log f3 $FX2]]
  set fxk [fxget $FX2]
  check "T2344-F3R THAT LOG GIVEN AGAIN on a second copy of the files writes the same file and ends as the session ended (status; the door's answer and its end against the session's; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fxk] [expr {[lindex $fxk 1] eq [lindex $fxj 1]}]] \
    [list 0 "door 1 [session_end $r]" {t2.sym} 1]
  set r [child f4 1 $FX tb.sch "${THREE}update\ntab_ctx_cmd .tabs.x1 \[list open \$t2sym spice\]\n$OPENED"]
  set fxl [fxget $FX] ; fxput $FX $fx0
  check "T2344-F4 A GUARD, THE SYMBOL'S TAB IS IN FRONT ALREADY: the entry changes nothing and writes no line (status; the report; the files written; the log's lines after the tabs' making)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fxl] [lrange [loglines f4] 2 end]] \
    [list 0 [list {after the open: front .x2.drw t2.sym} {session places 3 level 0 front .x2.drw t2.sym sheets {tb.sch:0:0 t2.sch:0:0 t2.sym:1:0} boxes 0/0/0}] {t2.sym} [list {xschem wire 0 0 70 0} {xschem save}]]

  set r [child f5 1 $FX tb.sch "${TWO}ciw_type {xschem new_schematic create_window {}}\nupdate\nciw_type \"xschem load {\$t3}\"\nupdate\nciw_type {xschem new_schematic switch .drw}\nupdate\ntab_ctx_cmd .tabs.x1 \[list open \$t2sym spice\]\n$OPENED"]
  set fxm [fxget $FX] ; fxput $FX $fx0
  check "T2344-F5 THE SESSION, A SEPARATE SCHEMATIC WINDOW OPEN beside the two tabs, the bench's tab in front, `Open symbol` on the other tab, a wire typed, a save: the tab is made, the symbol's file is written and no other, and the line that makes the tab stands once, before the wire's and the save's (status; the report's first line; the files written; the log's last three lines)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [fxdiff $fx0 $fxm] [lrange [loglines f5] end-2 end]] \
    [list 0 {after the open: front .x3.drw t2.sym} {t2.sym} [list {xschem new_schematic create 1 t2.sym} {xschem wire 0 0 70 0} {xschem save}]]
  set FX2 [fixture fx_f5r]
  set r2 [child f5r 0 $FX2 tb.sch $AGAIN [second_copy_log f5 $FX2]]
  set fxn [fxget $FX2]
  check "T2344-F5R THAT LOG GIVEN AGAIN on a second copy of the files makes the same tabs and window, writes the same file and ends as the session ended (status; the door's answer and its end against the session's; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fxn] [expr {[lindex $fxn 1] eq [lindex $fxm 1]}]] \
    [list 0 "door 1 [session_end $r]" {t2.sym} 1]

  # ── a library that keeps a cell's views in folders: the entry opens the view's own file ──
  set STRAY "the stray file \[file exists \[file join \$fx lib cella schematic cella.sym\]\]\[file exists \[file join \$fx lib cella symbol cella.sch\]\]"
  set LOPENED "update\nrep \"after the entry `\$e`: \[sheet\]\"\nciw_type {xschem wire 0 0 70 0}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\] $STRAY\"\nleave"
  set r [child l1 1 $FX tb.sch "ciw_type \"xschem new_schematic create {} \$cella\"\nciw_type {xschem new_schematic switch .drw}\nupdate\nset e \[menu_pick .tabs.x1\]\n$LOPENED"]
  set fxp [fxget $FX] ; fxput $FX $fx0 ; file delete [file join $FX lib cella schematic cella.sym]
  check "T2344-L1 A CELL WHOSE VIEWS ARE FOLDERS (<cell>/schematic/<cell>.sch, <cell>/symbol/<cell>.sym): the tab's menu put up for the block's tab, `Open symbol` pressed, a wire typed, a save: the new tab's file is THE SYMBOL'S OWN FILE in the folder `symbol` and its sheet holds the symbol (it was an empty sheet named <cell>.sym in the folder `schematic`, a file that is not there, and the save wrote a stray symbol there), that file is written and no other, and the line of the tab names it (status; the report; the files written; the log's last three lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fxp] [lrange [loglines l1] end-2 end]] \
    [list 0 [list {after the entry `Open symbol`: front .x2.drw lib/cella/symbol/cella.sym kind symbol devices 0 lines 6} {session places 3 level 0 front .x2.drw cella.sym sheets {tb.sch:0:0 cella.sch:0:0 cella.sym:1:0} boxes 0/0/0 the stray file 00}] {lib/cella/symbol/cella.sym} [list {xschem new_schematic create 1 lib/cella/symbol/cella.sym} {xschem wire 0 0 70 0} {xschem save}]]
  set FX2 [fixture fx_l1r]
  set r2 [child l1r 0 $FX2 tb.sch "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\] $STRAY\"\nleave" [second_copy_log l1 $FX2]]
  set fxq [fxget $FX2]
  check "T2344-L1R THAT LOG GIVEN AGAIN on a second copy of the files makes the same tab, writes the same file, byte for byte, and leaves no stray file (status; the door's answer and its end against the session's; the files written there; the written file against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end] [fxdiff $fx0 $fxq] [expr {[lindex $fxq 5] eq [lindex $fxp 5]}]] \
    [list 0 "door 1 [session_end $r]" {lib/cella/symbol/cella.sym} 1]
  set r [child l2 1 $FX tb.sch "ciw_type \"xschem new_schematic create {} \$cellasym\"\nciw_type {xschem new_schematic switch .drw}\nupdate\nset e \[menu_pick .tabs.x1\]\n$LOPENED"]
  set fxr [fxget $FX] ; fxput $FX $fx0 ; file delete [file join $FX lib cella symbol cella.sch]
  check "T2344-L2 THE MIRROR: the menu put up for the SYMBOL's tab of such a cell, `Open schematic` pressed, a wire typed, a save: the new tab's file is the schematic's own file in the folder `schematic` and its sheet holds the schematic, that file is written and no other, and the line of the tab names it (status; the report; the files written; the log's last three lines)" \
    [list [lindex $r 0] [lindex $r 1] [fxdiff $fx0 $fxr] [lrange [loglines l2] end-2 end]] \
    [list 0 [list {after the entry `Open schematic`: front .x2.drw lib/cella/schematic/cella.sch kind spice devices 1 lines 0} {session places 3 level 0 front .x2.drw cella.sch sheets {tb.sch:0:0 cella.sym:0:0 cella.sch:1:0} boxes 0/0/0 the stray file 00}] {lib/cella/schematic/cella.sch} [list {xschem new_schematic create 1 lib/cella/schematic/cella.sch} {xschem wire 0 0 70 0} {xschem save}]]
  set r [child l3 0 $FX tb.sch "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type \"xschem new_schematic create {} \$t2sym\"\nciw_type \"xschem new_schematic create {} \$cellb\"\nciw_type \"xschem new_schematic create {} \$cellcsym\"\nciw_type {xschem new_schematic switch .drw}\nupdate\nforeach t {.tabs.x1 .tabs.x2 .tabs.x3 .tabs.x4} { rep \[menu_offers \$t\] }\nleave"]
  fxput $FX $fx0
  check "T2344-L3 A GUARD, WHAT THE ENTRY OFFERS ELSEWHERE IS WHAT IT OFFERED: a schematic and a symbol that lie side by side in one folder; a cell in folders whose symbol is not there; one whose schematic is not there: the file beside the tab's own, by its extension (status; the entry and its file for each of the four tabs)" \
    $r [list 0 [list {Open symbol: t2.sym} {Open schematic: t2.sch} {Open symbol: lib/cellb/schematic/cellb.sym} {Open schematic: lib/cellc/symbol/cellc.sch}]]
  set r [child l4 0 $FX tb.sch "ciw_type \"xschem new_schematic create {} \$celld\"\nciw_type \"xschem new_schematic create {} \$cellesym\"\nciw_type {xschem new_schematic switch .drw}\nupdate\nforeach t {.tabs.x1 .tabs.x2} { rep \[menu_offers \$t\] }\nleave"]
  fxput $FX $fx0
  check "T2344-L4 A GUARD, THE FILE BESIDE THE TAB'S OWN WINS WHERE IT IS THERE: a cell whose symbol lies beside its schematic AND in the folder `symbol` beside is offered the one beside, as before; the mirror the same (status; the entry and its file for each of the two tabs)" \
    $r [list 0 [list {Open symbol: lib/celld/schematic/celld.sym} {Open schematic: lib/celle/symbol/celle.sch}]]
  set r [child l5 0 $FX tb.sch "foreach f \[list \[file join \$fx lib cellf schematic cellf.sch\] \[file join \$fx lib cellg schematic cellg.sch\] \[file join \$fx t4.sch\] \[file join \$fx t5.sch\]\] { ciw_type \"xschem new_schematic create {} \$f\" ; rep \"the sheet that came: \[file tail \[xschem get schname\]\] devices \[xschem get instances\] kind \[xschem get netlist_type\]\" }\nciw_type {xschem new_schematic switch .drw}\nupdate\nforeach t {.tabs.x1 .tabs.x2 .tabs.x3 .tabs.x4} { rep \[menu_offers \$t\] }\nleave"]
  fxput $FX $fx0
  check "T2344-L5 THE TAB OF A NEW CELL'S STILL EMPTY SCHEMATIC (no device yet), in a library that keeps a cell's views in folders (with no symbol yet, and with its symbol in the folder beside) and in one folder (the same two): the engine answers `symbol` for such a sheet, and THE TAB'S MENU OFFERS `Open symbol` WITH THE FILE IT OFFERS FOR A SCHEMATIC THAT HOLDS DEVICES (it offered `Open schematic` with the tab's own file, which led nowhere) (status; the four sheets as they came; the entry and its file for each of the four tabs)" \
    $r [list 0 [list {the sheet that came: cellf.sch devices 0 kind symbol} {the sheet that came: cellg.sch devices 0 kind symbol} {the sheet that came: t4.sch devices 0 kind symbol} {the sheet that came: t5.sch devices 0 kind symbol} {Open symbol: lib/cellf/schematic/cellf.sym} {Open symbol: lib/cellg/symbol/cellg.sym} {Open symbol: t4.sym} {Open symbol: t5.sym}]]
  set r [child l6 0 $FX tb.sch "ciw_type \"xschem new_schematic create {} \[file join \$fx lib cellg schematic cellg.sch\]\"\nciw_type {xschem new_schematic switch .drw}\nupdate\nset e \[menu_pick .tabs.x1\]\nrep \"after the entry `\$e`: \[sheet\]\"\nleave"]
  fxput $FX $fx0
  check "T2344-L6 THE PICK ON SUCH A TAB (a cell in folders, its schematic still empty, its symbol in the folder beside): `Open symbol` makes a tab with the cell's own symbol (status; the sheet in front after the pick)" \
    $r [list 0 [list {after the entry `Open symbol`: front .x2.drw lib/cellg/symbol/cellg.sym kind symbol devices 0 lines 6}]]

  # ── the other view is not there yet ──
  set SEEN "rep \"after the entry `\$e`: \[sheet\] ; places \[llength \[xschem windows\]\] ; the Command window names the Symbol menu's entry and then the Library Manager's \[said {Make one with Symbol > `Make symbol from schematic` (with this cell's schematic in front), or in the Library Manager: right-click the cell, then `New view}\], the Library Manager's alone \[said {nothing was opened. Make one in the Library Manager: right-click the cell, then `New view}\] ; the status line names the Symbol menu's entry \[string match {*(Symbol > Make symbol from schematic)*} \[.statusbar.1 cget -text\]\], the Library Manager's \[string match {*(Library Manager: New view*} \[.statusbar.1 cget -text\]\]\"\nleave"
  foreach {n tag f kind what} {
    L7 l7 lib/cellf/schematic/cellf.sch symbol {a new cell's still empty schematic, no symbol yet}
    L8 l8 lib/cellb/schematic/cellb.sch symbol {a schematic that holds a device, no symbol yet}
    L9 l9 lib/cellc/symbol/cellc.sym schematic {a symbol whose cell has no schematic yet}
  } {
    set r [child $tag 1 $FX tb.sch "ciw_type \"xschem new_schematic create {} \[file join \$fx $f\]\"\nciw_type {xschem new_schematic switch .drw}\nupdate\nset e \[menu_pick .tabs.x1\]\n$SEEN"]
    set made [fxdiff $fx0 [fxget $FX]] ; fxput $FX $fx0
    set other [file join [file dirname $f] [file rootname [file tail $f]][expr {$kind eq {symbol} ? {.sym} : {.sch}}]]
    lassign [expr {$kind eq {symbol} ? {1 0} : {0 1}}] sy lm
    check "T2344-$n IN A LIBRARY THAT KEEPS A CELL'S VIEWS IN FOLDERS, $what: `Open $kind` OPENS NOTHING (it made an empty sheet named in the folder of the tab's own view, where a save would have put the new view) and says the one sentence that names the door for a new view (for a symbol the Symbol menu's entry that makes one from the schematic, then the Library Manager's; for a schematic the Library Manager's); the log holds the comment of a door that did nothing (status; the report; the comment; a live line that makes a tab for it; files changed)" \
      [list [lindex $r 0] [lindex $r 1] [lsearch -all -inline -glob [loglines $tag] "# declined: *$other*"] [lsearch -all -inline -glob [loglines $tag] "xschem new_schematic create 1 *$other*"] $made] \
      [list 0 [list "after the entry `Open $kind`: front .drw tb.sch kind spice devices 1 lines 0 ; places 2 ; the Command window names the Symbol menu's entry and then the Library Manager's $sy, the Library Manager's alone $lm ; the status line names the Symbol menu's entry $sy, the Library Manager's $lm"] [list "# declined: xschem new_schematic create 1 $other"] {} {}]
  }
  set r [child l10 1 $FX tb.sch "ciw_type \"xschem new_schematic create {} \[file join \$fx t4.sch\]\"\nciw_type {xschem new_schematic switch .drw}\nupdate\nset e \[menu_pick .tabs.x1\]\n$SEEN"]
  fxput $FX $fx0
  check "T2344-L10 (guard) THE TWO VIEWS IN ONE FOLDER, no symbol yet: `Open symbol` makes the empty sheet beside the tab's own file, as before, and says nothing (status; the report; the line that makes the tab)" \
    [list [lindex $r 0] [lindex $r 1] [lsearch -all -inline -glob [loglines l10] {xschem new_schematic create 1 *t4.sym*}]] \
    [list 0 [list {after the entry `Open symbol`: front .x2.drw t4.sym kind symbol devices 0 lines 0 ; places 3 ; the Command window names the Symbol menu's entry and then the Library Manager's 0, the Library Manager's alone 0 ; the status line names the Symbol menu's entry 0, the Library Manager's 0}] [list {xschem new_schematic create 1 t4.sym}]]

  # ── a guard: the menu's other entry that writes a line names its tab itself ──
  set r [child d1 1 $FX tb.sch "${EDITED}tab_ctx_cmd .tabs.x1 detach\nupdate\nrep \"after the detach: front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\]\"\n$SESS"]
  fxput $FX $fx0
  check "T2344-D1 A GUARD, `Detach to window` ON A TAB THAT IS NOT IN FRONT: the tab becomes a window, the bench's tab stays in front, and the entry's own line names its tab, so no line of a tab is added (status; the report; the log's lines after the head)" \
    [list [lindex $r 0] [lindex $r 1] [lrange [loglines d1] 4 end]] \
    [list 0 [list {after the detach: front .drw tb.sch} {session places 2 level 0 front .drw tb.sch sheets {tb.sch:2:1 t2.sch:1:1} boxes 0/0/0}] [list {xschem new_schematic detach .x1.drw} {xschem wire 100 100 200 100}]]
  set FX2 [fixture fx_d2]
  set r2 [child d2 0 $FX2 tb.sch $AGAIN [second_copy_log d1 $FX2]]
  check "T2344-D2 THAT LOG GIVEN AGAIN on a second copy of the files ends as the session ended (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: T2344-Z no second xschem was started (no display)"
} else {
  check "T2344-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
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
