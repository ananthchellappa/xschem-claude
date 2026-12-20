## test_tab_menu_reads_its_own_tab_2366.tcl -- issue 2366: the entries `Open sim. dir. term.`
## and `Open symbol` / `Open schematic` of a tab's menu read the tab the menu was put up for.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_tab_menu_reads_its_own_tab_2366
##
## WHAT THE USER MET. Two tabs, each with a netlist folder of its own; a right click on the
## tab that is NOT in front, `Open sim. dir. term.`: the terminal came up in the folder of the
## tab in FRONT. With the setting `search_schematic` at 1, `Open symbol` of that menu offered
## and opened the symbol of the cell in FRONT.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display,
## under `timeout`. The menu is put up by the proc a right click on a tab runs, and an entry
## is picked by its own button. The terminal is never started: the procs that start a program
## are stood in for and record the folder they were given. The fixture is this suite's.
##
## T  the menu of a tab that is not in front, both settings: the folder of the terminal, the
##    other view that is offered and opened
## F  the menu of the tab in front, both settings: as before
## W  the menu of a tab while a tab in a window of its own is the current place
## K  the menu's other entries on a tab that is not in front: as before
## B  the look at a tab that is not in front cannot be made (the window in front is busy;
##    the Edit form of a text is up): no terminal, one sentence; `Open symbol` for the tab's
##    own cell
## G  a netlist folder that is not there, for a tab not in front and for the tab in front:
##    one sentence, no terminal, the menu goes
## Q  a netlist folder's name as data
## H  this suite leaves the test home and the X pointer as it found them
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
set S [test_scratch tab_menu_own_tab_2366]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2366_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2366_WHY)] || $::env(A2366_WHY) eq {}} { return }
  set f [open $::env(A2366_WHY) a] ; puts $f $s ; close $f
}

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. Every second xschem has a home of
## its own inside its own folder, and this suite's own xschem keeps no window places. The
## listing is taken of a TEST home only; the top-level file `lane.display` is a whole
## regression's own (its display lane writes it while a suite runs) and is left out.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      if {$d eq $home && [file tail $p] eq {lane.display}} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch { set f [open $p r] ; fconfigure $f -translation binary ; set h [format %08x [zlib crc32 [read $f]]] ; close $f }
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

# THE FIXTURE: three cells ea, eb, ec in one folder, each a schematic and a symbol
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
foreach c {ea eb ec} {
  wfile [file join $FX $c.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
  wfile [file join $FX $c.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 40 0 {}"
}
# (ea carries a text, for the row that puts its Edit form up)
wfile [file join $FX ea.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nT {a note} 300 -100 0 0 0.4 0.4 {}"
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]\nDEFINE colib $FX"
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# A SECOND XSCHEM on this suite's display with a session log of its own. Answers {status,
# report lines}. `ss` is the setting `search_schematic` of its session.
set ::children {}
proc child {tag ss body} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home] ; file mkdir [file join $dir logdir]
  foreach nd {nd_a nd_b nd_c} { file mkdir [file join $dir $nd] }
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @SS@ $ss @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set ss {@SS@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range [string map [list \n { }] $m] 0 80] }
proc pause {ms} { set ::paused 0 ; after $ms {set ::paused 1} ; vwait ::paused }
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/}] $s] }
proc tabs {} { set o {} ; catch { foreach {w n} [xschem tab_list] { lappend o [list $w [file tail $n]] } } ; return $o }
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_since {n0} {
  set o {}
  set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
  foreach l [split $new \n] { if {[string trim $l] ne {}} { lappend o [cut [string trim $l]] } }
  return $o
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { return ok }
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { return no }
# no program is started: what would start one records the folder it was given
set ::calls {}
rename execute execute_child ; proc execute {args} { lappend ::calls [list execute [cut $args] in [file tail [pwd]]] ; return 0 }
rename textwindow textwindow_child ; proc textwindow {args} { lappend ::calls [list textwindow [cut $args]] }
rename simulate_no_terminal snt_child ; proc simulate_no_terminal {args} { lappend ::calls [list terminal in [cut [lindex $args end]]] ; return 0 }
proc editor_exists {} { return 0 }
rename alert_ alert_child ; proc alert_ {args} { lappend ::calls [list alert [lindex $args 0]] }
set terminal xterm
# the three sheets: ea in the main window's own tab, eb and ec in tabs of their own, each tab
# with a netlist folder of its own
xschem load [file join $fx ea.sch] ; update
xschem new_schematic create 1 [file join $fx eb.sch] ; update
set tb [xschem get current_win_path]
set netlist_dir [file join $d nd_b] ; set search_schematic $ss
xschem new_schematic create 1 [file join $fx ec.sch] ; update
set tc [xschem get current_win_path]
set netlist_dir [file join $d nd_c] ; set search_schematic $ss
xschem new_schematic switch .drw ; update
set ta .drw
set netlist_dir [file join $d nd_a] ; set search_schematic $ss
update
# the tab's button, by the window its command names
proc tabbtn {win} { foreach b [winfo children .tabs] { if {![catch {$b cget -command} c] && [lindex $c 3] eq $win} { return $b } } ; return {} }
# the menu of the tab of `win` is put up and its entry `n` picked by its own button. Answers
# {raised; the entry's text; what a program's start was given; the lines the log gained; the
# tabs; the place in front}
proc pick {win n} {
  set ::calls {} ; set ::picked {no menu}
  set n0 [log_size]
  set b [tabbtn $win]
  if {$b eq {}} { return [list {no button for} $win] }
  after 500 [list apply {{n} {
    if {![winfo exists .ctxmenu]} { return }
    if {![winfo exists .ctxmenu.b$n]} { set ::picked {no such entry} ; destroy .ctxmenu ; return }
    set ::picked [.ctxmenu.b$n cget -text] ; .ctxmenu.b$n invoke
  }} $n]
  set dead [after 8000 {catch {destroy .ctxmenu}}]
  set rc [catch {tab_context_menu $b} e]
  after cancel $dead
  update ; pause 300
  return [list $rc $::picked $::calls [log_since $n0] [tabs] [xschem get current_win_path]]
}
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env HOME=[file join $dir home] timeout 150 [info nameofexecutable] --pipe -q --norecent --rcfile $::RC \
    --logdir [file join $dir logdir] --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null]
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag: status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-700 end]"
  return [list $st $rep]
}
proc line_of {r key} { foreach l [lindex $r 1] { if {[lindex $l 0] eq $key} { return $l } } ; return {} }
set THREE {{.drw ea.sch} {.x1.drw eb.sch} {.x2.drw ec.sch}}

if {!$GUI} {
  puts "skip: T-2366 F-2366 W-2366 K-2366 B-2366 G-2366 Q-2366 the menu of a tab put up in a second xschem on the display (no display: the tab bar and its menu are the display's)"
} elseif {[catch {
  foreach ss {0 1} {
    ## T: ea in front, the menu of eb's tab
    set r [child t_$ss $ss {
rep [list term {*}[pick $tb 4]]
rep [list other {*}[pick $tb 6]]
rep [list bg $::bgerrs]
leave
}]
    check "T-2366-term-$ss THE MENU OF A TAB THAT IS NOT IN FRONT, `Open sim. dir. term.` (search_schematic $ss): the terminal is asked for in the netlist folder of THAT tab, and the tab in front stays in front ({status; raised; the entry; what the start was given; the lines gained; the tabs; in front})" \
      [list [lindex $r 0] [lrange [line_of $r term] 1 end]] \
      [list 0 [list 0 {Open sim. dir. term.} {{terminal in <d>/nd_b} {execute {0 xterm} in nd_b}} {} $THREE .drw]]
    check "T-2366-other-$ss THE SAME MENU, `Open symbol` (search_schematic $ss): the symbol of THAT tab's cell is opened in a tab of its own, which gets its line ({status; raised; the entry; what a start was given; the lines gained; the tabs; in front; errors in the background})" \
      [list [lindex $r 0] [lrange [line_of $r other] 1 end] [lindex [line_of $r bg] 1]] \
      [list 0 [list 0 {Open symbol} {} {{xschem new_schematic create 1 <fx>/eb.sym}} [concat $THREE {{.x3.drw eb.sym}}] .x3.drw] {}]
    ## F: ea in front, the menu of its own tab
    set r [child f_$ss $ss {
rep [list term {*}[pick $ta 4]]
rep [list other {*}[pick $ta 6]]
leave
}]
    check "F-2366-$ss THE MENU OF THE TAB IN FRONT (search_schematic $ss) is as before: the terminal in its netlist folder, the symbol of its cell ({status; `Open sim. dir. term.`: what the start was given, in front; `Open symbol`: the lines gained, the tabs})" \
      [list [lindex $r 0] [lrange [line_of $r term] 3 3] [lindex [line_of $r term] 6] [lrange [line_of $r other] 4 5]] \
      [list 0 {{{terminal in <d>/nd_a} {execute {0 xterm} in nd_a}}} .drw [list {{xschem new_schematic create 1 <fx>/ea.sym}} [concat $THREE {{.x3.drw ea.sym}}]]]
    ## W: ec's tab is given a window of its own and that window is the current place; the
    ## menu of eb's tab
    set r [child w_$ss $ss {
xschem new_schematic detach $tc ; update ; pause 300
xschem new_schematic switch $tc ; update
set netlist_dir [file join $d nd_c]
rep [list at [xschem get current_win_path] [file tail [xschem get schname]] [file tail $netlist_dir]]
rep [list term {*}[pick $tb 4]]
rep [list other {*}[pick $tb 6]]
leave
}]
    check "W-2366-$ss WHILE A TAB IN A WINDOW OF ITS OWN IS THE CURRENT PLACE (search_schematic $ss), the menu of another tab reads that tab: the terminal in its netlist folder, the symbol of its cell ({status; the current place before, its sheet, its folder; `Open sim. dir. term.`: what the start was given; `Open symbol`: the last line gained})" \
      [list [lindex $r 0] [lrange [line_of $r at] 1 end] [lindex [line_of $r term] 3] [lindex [lindex [line_of $r other] 4] end]] \
      [list 0 {.x2.drw ec.sch nd_c} {{terminal in <d>/nd_b} {execute {0 xterm} in nd_b}} {xschem new_schematic create 1 <fx>/eb.sym}]
  }
  ## K: the other entries on a tab that is not in front
  set r [child k 0 {
catch {clipboard clear}
pick $tb 1 ; set c {} ; catch {set c [cut [clipboard get]]}
rep [list copy $c]
rep [list dir {*}[pick $tb 2]]
rep [list cterm {*}[pick $tb 3]]
leave
}]
  check "K-2366 THE MENU'S OTHER ENTRIES ON A TAB THAT IS NOT IN FRONT are as before: `Copy filename` its file, `Open directory` and `Open circuit dir. term.` its file's folder ({status; the clipboard; what each start was given})" \
    [list [lindex $r 0] [lindex [line_of $r copy] 1] [lindex [lindex [lindex [line_of $r dir] 3] 0] 1] [lindex [line_of $r cterm] 3]] \
    [list 0 <fx>/eb.sch {0 xdg-open <s>/fx} {{terminal in <s>/fx} {execute {0 xterm} in fx}}]

  ## B, G, Q: the look that cannot be made; a folder that is not there; a folder's name as data
  set PRE2 {
set ::said {} ; rename ciw_echo ciw_echo_child ; proc ciw_echo {args} { lappend ::said [cut [lindex $args 0]] }
# as `pick`, and what stood right after the entry's own command: {the entry; what a start
# was given; {the command raised; the menu still up}; the place in front; what was said}
proc pick2 {win n} {
  set ::calls {} ; set ::picked {no menu} ; set ::menu_up {not read} ; set ::said {}
  set b [tabbtn $win]
  after 500 [list apply {{n} {
    if {![winfo exists .ctxmenu.b$n]} { catch {destroy .ctxmenu} ; return }
    set ::picked [.ctxmenu.b$n cget -text]
    set rc [catch {.ctxmenu.b$n invoke} e]
    set ::menu_up [list $rc [winfo exists .ctxmenu]]
    if {$rc} { lappend ::said "raised: [cut [string range $e 0 44]]" }
  }} $n]
  set dead [after 4000 {catch {destroy .ctxmenu}}]
  catch {tab_context_menu $b}
  after cancel $dead ; update ; pause 200
  return [list $::picked $::calls $::menu_up [xschem get current_win_path] $::said]
}
# the file the entry `Open symbol` of the tab's menu would open, read off its button
proc peek {win} {
  set ::peeked {no entry}
  after 500 { if {[winfo exists .ctxmenu.b6]} { set f {} ; regexp {open \{([^\}]*)\}} [.ctxmenu.b6 cget -command] -> f ; set ::peeked [cut $f] } ; catch {destroy .ctxmenu} }
  set dead [after 4000 {catch {destroy .ctxmenu}}]
  catch {tab_context_menu [tabbtn $win]}
  after cancel $dead ; update
  return $::peeked
}
# the folder of the tab `win` is set while that tab is looked at
proc folder_of {win dir} { set old [xschem get current_win_path] ; xschem new_schematic switch $win ; set ::netlist_dir $dir ; xschem new_schematic switch $old ; update }
}
  set UNREAD {Open sim. dir. term.: no terminal was opened. This window is busy with a form or with a command in hand, so the netlist folder of that tab could not be read. Close the form that is open, or finish the command in hand, then pick again.}
  set r [child busy 1 "$PRE2\n[string map {} {
# the window in front is busy: the busy mark is out, as under a form that waits
set mk [xschem wait_mark]
rep [list busyterm {*}[pick2 $tb 4]]
rep [list busyother [peek $tb]]
xschem wait_unmark $mk
rep [list freeterm {*}[pick2 $tb 4]]
# and under the Edit form of a text of the sheet in front
set ::fsem -1 ; set ::fp {}
xschem unselect_all ; xschem select text 0 ; update
after 700 { set ::fsem [xschem get semaphore] ; set ::fp [pick2 $::tb 4] ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu} && [string match .dialog* $w]} { catch {destroy $w} } } }
set dead2 [after 9000 { catch {destroy .dialog} }]
catch {xschem edit_prop} ; after cancel $dead2 ; update
rep [list formterm [expr {$::fsem > 0}] {*}$::fp]
rep [list bg $::bgerrs]
leave
}]"]
  check "B-2366-1 THE LOOK AT A TAB THAT IS NOT IN FRONT CANNOT BE MADE (the window in front is busy: its busy mark is out), `Open sim. dir. term.`: no terminal is opened in another tab's folder, one sentence names the cure, the menu goes, the tab in front stays ({status; the entry; what a start was given; {the command raised; the menu still up}; in front; what was said})" \
    [list [lindex $r 0] [lrange [line_of $r busyterm] 1 end]] [list 0 [list {Open sim. dir. term.} {} {0 0} .drw [list $UNREAD]]]
  check "B-2366-2 THE SAME UNDER THE EDIT FORM OF A TEXT of the sheet in front (the form up, then the other tab's menu): no terminal, the sentence ({the window busy under the form; the entry; what a start was given; {raised; the menu still up}; in front; what was said})" \
    [lrange [line_of $r formterm] 1 end] [list 1 {Open sim. dir. term.} {} {0 0} .drw [list $UNREAD]]
  check "B-2366-3 ONCE THE WINDOW IS FREE AGAIN the same pick opens the terminal in that tab's folder ({the entry; what a start was given; {raised; the menu still up}; in front; what was said})" \
    [lrange [line_of $r freeterm] 1 end] [list {Open sim. dir. term.} {{terminal in <d>/nd_b} {execute {0 xterm} in nd_b}} {0 0} .drw {}]
  check "B-2366-4 WITH THE LOOK NOT MADE AND search_schematic 1, `Open symbol` is offered for the tab's OWN cell, found from the tab's own file ({the file the entry would open; errors in the background})" \
    [list [lindex [line_of $r busyother] 1] [lindex [line_of $r bg] 1]] [list <fx>/eb.sym {}]

  set r [child gone 0 "$PRE2\n[string map {} {
folder_of $tb [file join $d gone_b]
rep [list goneother {*}[pick2 $tb 4]]
set netlist_dir [file join $d gone_a]
rep [list gonefront {*}[pick2 $ta 4]]
rep [list made [file exists [file join $d gone_a]] [file exists [file join $d gone_b]] [file tail [pwd]]]
# a folder's name is data
set ::PWN 0
set o {}
foreach name [list {na me {b} $PWN [set ::PWN 1]} "un\{bal anced"] {
  set nd [file join $d $name] ; file mkdir $nd
  folder_of $tb $nd
  lappend o [lindex [pick2 $tb 4] 1]
}
rep [list data $o $::PWN]
rep [list bg $::bgerrs]
leave
}]"]
  proc gone_say {dir} { return "Open sim. dir. term.: no terminal was opened. The netlist folder is not there yet: $dir. Make the netlist of that sheet once, then pick again." }
  check "G-2366-1 A TAB WHOSE NETLIST FOLDER IS NOT THERE, its menu from another tab, `Open sim. dir. term.`: one sentence names the folder and the cure, no terminal is started anywhere, nothing raises and the menu goes ({status; the entry; what a start was given; {raised; the menu still up}; in front; what was said})" \
    [list [lindex $r 0] [lrange [line_of $r goneother] 1 end]] [list 0 [list {Open sim. dir. term.} {} {0 0} .drw [list [gone_say <d>/gone_b]]]]
  check "G-2366-2 THE SAME FOR THE TAB IN FRONT, and no folder is made by the pick; the folder xschem works in is as it was ({the entry; what a start was given; {raised; the menu still up}; in front; what was said}; {the two folders are there; the working folder})" \
    [list [lrange [line_of $r gonefront] 1 end] [lrange [line_of $r made] 1 2]] [list [list {Open sim. dir. term.} {} {0 0} .drw [list [gone_say <d>/gone_a]]] {0 0}]
  set n1 {na me {b} $PWN [set ::PWN 1]} ; set n2 "un\{bal anced"
  check "Q-2366 THE NETLIST FOLDER'S NAME IS DATA (a space, braces, a `\$`, brackets with a command; a brace with no partner): the terminal is asked for in that folder, as one word, and nothing of the name ran ({what each start was given; the name's command ran; errors in the background})" \
    [list [lindex [line_of $r data] 1] [lindex [line_of $r data] 2] [lindex [line_of $r bg] 1]] \
    [list [list [list [list terminal in <d>/$n1] [list execute {0 xterm} in $n1]] [list [list terminal in <d>/$n2] [list execute {0 xterm} in $n2]]] 0 {}]
} err]} {
  check "the rows of the display ran to their end" $err {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
check "Z-2366 nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheets, and the fixture's files are what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2366 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2366 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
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
