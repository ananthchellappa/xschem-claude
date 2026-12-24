## test_doors_write_their_line_2359.tcl -- issue 2359: doors that open a window or act on
## the sheet wrote no line into the session log.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_doors_write_their_line_2359
##
## WHAT WAS MET. Every line written after a door that opens a window belongs to the new
## window; a log that holds no line for the door, given again, carries those lines out in
## the window the door was pressed in. Three doors wrote none:
##   - the Cadence key file's Ctrl-Shift-N on a block (`cadence::open_inst_sch_readonly`):
##     the block's sheet, read-only, in a new window; and on a `lib/cell` note, where it wrote
##     the read-only line alone: given again, no window came and the PARENT was made read-only;
##   - the key Alt-i (the selected block's symbol in a new window), where the menu's entry
##     and the typed command write `xschem symbol_in_new_window`;
##   - an entry run from the Command palette whose command the engine does not write itself
##     (`xschem zoom_full`, `xschem connected_nets`, `xschem hilight` ...), where a pick of
##     the menu's entry and the key write the entry's command.
##
## A, B  every arm: a child xschem with a session log of its own (`--nogui --logdir`) goes
##       through the door; a second child gives that log again. Read: the log's lines, and
##       where the second child ends (its window, sheet, level, read-only, windows open).
## N     every arm, as A: the same key on a `lib/cell` note; the note's cell already open; every
##       place taken; a note that names no cell. N5, N6 with a display and the session log: the
##       engine's question about a cell already open, answered OK.
## W     with a display and the session log: Ctrl-Shift-N with a Waveforms window open (it
##       takes a window's place, so the new window has another name than in a fresh xschem),
##       and the session's lines given again in a fresh xschem on the display with none.
## C     with a display and the session log (`--logdir`): entries run through the palette's
##       own proc (`palette_run`), the lines read, and the lines given again.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  t_home_row
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]

## ---------------------------------------------------------------------------------------
## The children. T2359_ROLE says what this xschem is: a session that goes through a door
## (its log is read by the suite), or a fresh xschem that is given a session's log again.
## T2359_FIX is the fixture folder, T2359_LOG the log to give again.
## ---------------------------------------------------------------------------------------
proc c_state {} {
  set nw {} ; catch {set nw [llength [xschem windows]]}
  return "CHILD win=[xschem get current_win_path] sheet=[file tail [xschem get schname]]\
 level=[xschem get currsch] ro=[xschem get readonly] nwin=$nw"
}
## every window: {its path, its sheet, its level, read-only, its wires}, the first window first
proc c_all {} {
  set front [xschem get current_win_path]
  set o {}
  foreach e [lsort [xschem windows]] {
    set w [lindex $e 0]
    if {$w ne [xschem get current_win_path]} { xschem new_schematic switch $w }
    lappend o [list $w [file tail [xschem get schname]] [xschem get currsch] [xschem get readonly] [xschem get wires]]
  }
  if {$front ne [xschem get current_win_path]} { xschem new_schematic switch $front }
  return "ALL front=$front [lrange $o 0 2] of [llength $o]"
}
## every window: {its path, how many things are selected there}
proc c_sel {} {
  set front [xschem get current_win_path]
  set o {}
  foreach e [lsort [xschem windows]] {
    set w [lindex $e 0]
    if {$w ne [xschem get current_win_path]} { xschem new_schematic switch $w }
    lappend o [list $w [xschem get lastsel]]
  }
  if {$front ne [xschem get current_win_path]} { xschem new_schematic switch $front }
  return $o
}
## windows made until no place is left
proc c_fill {} {
  for {set k 0} {$k < 60} {incr k} {
    set n0 [llength [xschem windows]]
    catch {xschem new_schematic create}
    if {[llength [xschem windows]] == $n0} break
  }
  xschem new_schematic switch .drw
}
## a wire drawn as a hand draws it, by the engine's own events (6: the pointer moves; 2: a
## key, `w` and Escape; 4: a click): the engine writes its line, which it does not for a
## script's `xschem wire <x1> <y1> <x2> <y2>`
proc c_wire {} {
  set w [xschem get current_win_path]
  xschem callback $w 6 40 300 0 0 0 0
  xschem callback $w 2 40 300 119 0 0 0
  xschem callback $w 6 240 300 0 0 0 0
  xschem callback $w 4 240 300 0 1 0 0
  xschem callback $w 2 240 300 65307 0 0 0
}
## a key on the drawing area, as the engine gets it (2: a key press; 8: Alt)
proc c_key {keysym state} { xschem callback [xschem get current_win_path] 2 0 0 $keysym 0 0 $state }
if {[info exists ::env(T2359_ROLE)] && $::env(T2359_ROLE) ne {}} {
  set role $::env(T2359_ROLE)
  set FIX $::env(T2359_FIX)
  set TOP top.sch
  if {[info exists ::env(T2359_TOP)] && $::env(T2359_TOP) ne {}} { set TOP $::env(T2359_TOP) }
  set ::autosave_backup 0
  set XSCHEM_LIBRARY_PATH $FIX
  set rc [catch {
    switch -- $role {
      csn {
        ## Ctrl-Shift-N of the Cadence key file, by the proc its key is bound to
        source [file join $repo utils cadence_nav.tcl]
        xschem load [file join $FIX top.sch]
        xschem unselect_all ; xschem select instance x1
        cadence::open_inst_sch_readonly
        ## work in the new window: something selected, then let go (the engine's own line)
        xschem select instance 0 ; xschem unselect_all
      }
      csx {
        ## Ctrl-Shift-X of the Cadence key file, by the proc its key is bound to
        source [file join $repo utils cadence_nav.tcl]
        xschem load [file join $FIX top.sch]
        xschem unselect_all ; xschem select instance x1
        cadence::descend_into_inst_newwin_ro
      }
      alti {
        ## the key Alt-i with the block selected
        xschem load [file join $FIX top.sch]
        xschem unselect_all ; xschem select instance x1
        c_key 105 8
        xschem select_all ; xschem unselect_all
      }
      note {
        ## Ctrl-Shift-N on a `lib/cell` note; work in the new window; back in the parent, a wire
        source [file join $repo utils cadence_nav.tcl]
        xschem load [file join $FIX topn.sch]
        xschem unselect_all ; xschem select text 0
        cadence::open_inst_sch_readonly
        xschem select instance 0 ; xschem unselect_all
        xschem new_schematic switch .drw
        c_wire
      }
      noteopen {
        ## the same key twice: at the second press the note's cell is open in a window
        source [file join $repo utils cadence_nav.tcl]
        xschem load [file join $FIX topn.sch]
        xschem unselect_all ; xschem select text 0
        cadence::open_inst_sch_readonly
        xschem new_schematic switch .drw
        cadence::open_inst_sch_readonly
        xschem new_schematic switch .drw
        c_wire
      }
      notefull {
        ## a note that names no cell; then every place taken and the key on the `lib/cell` note
        source [file join $repo utils cadence_nav.tcl]
        xschem load [file join $FIX topn.sch]
        xschem unselect_all ; xschem select text 1
        cadence::open_inst_sch_readonly
        c_fill
        xschem unselect_all ; xschem select text 0
        cadence::open_inst_sch_readonly
        c_wire
      }
      altifull {
        ## the key Alt-i with every place taken, then work in the parent
        xschem load [file join $FIX top.sch]
        c_fill
        xschem unselect_all ; xschem select instance x1
        c_key 105 8
        xschem select_all ; xschem unselect_all
      }
      altitwice {
        ## the key Alt-i, back in the parent, the key again: the window that shows the symbol
        xschem load [file join $FIX top.sch]
        xschem unselect_all ; xschem select instance x1
        c_key 105 8
        xschem new_schematic switch .drw
        c_key 105 8
        xschem select_all ; xschem unselect_all
      }
      replay {
        ## a fresh xschem on the parent sheet, the session's log given again
        xschem load [file join $FIX $TOP]
        xschem unselect_all ; xschem select instance x1
        ## on a display the Command window is up, as in a designer's session: the replay says
        ## its sentences there
        if {[llength [info commands winfo]]} { catch {ciw_create} ; catch {update} }
        set rr [catch {replay_action_log_run $::env(T2359_LOG)} rerr]
        puts "CHILD replay rc=$rr [string range $rerr 0 300]"
        ## what the replay said where a designer looks: the short line of the window in front
        ## and the Command window
        catch {update ; after 300 ; update}
        set short {} ; catch {set short [xschem get statusmsg]}
        set ciw {} ; catch { if {[winfo exists .ciw.l.t]} { set ciw [string trim [.ciw.l.t get 1.0 end]] } }
        puts "SHORT [string map [list \n { }] $short]"
        puts "CIW [string map [list \n { | }] [string range $ciw end-1800 end]]"
      }
    }
  } err]
  if {$rc} { puts "CHILD raised: $err" }
  puts [c_state]
  if {$role in {note noteopen notefull altifull replay}} { catch {puts [c_all]} }
  if {$role eq {replay}} { catch {puts "SEL [c_sel]"} }
  flush stdout
  exit 0
}

source [file join $here scratch.tcl]
set ::autosave_backup 0
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
set S [test_scratch doors2359]

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. A suite shares its home and its
## display with the suites started after it, and the places of windows left in the home
## (`~/.xschem/geometry`; a sheet never saved is kept there as `untitled.sch`, the name every
## later suite's first window has) change where that suite's windows come up. So every child
## has a HOME OF ITS OWN inside its own folder (`t_child`), and this suite's own xschem keeps
## no window places (`store_geom` below). Nothing is put back and nothing is deleted in the
## home: nothing is written. The listing is taken of a TEST home only (the harness's
## throwaway, or the folder a person named for it): a person's own home is not walked.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      # The regression's own record is not this suite's: in a whole run on two lanes the display lane
      # appends to it, at the top of this home, while the suites of the other lane run (proc
      # t1_lane_spawn, tests/run_regression.tcl). Only that one file is left out of the listing.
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
## the row, given at every end of this suite (`t_finish`)
proc t_home_row {} {
  if {!$::home_is_test} {
    puts "skip: H1-2359 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
    return
  }
  check "H1-2359 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
}
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

## the fixture: a parent sheet with one block (x1: its symbol has a schematic view), one
## device with no sheet (x2), a wire on their pins and a wire on nothing
proc t_write {path lines} { set f [open $path w] ; puts $f [join $lines \n] ; close $f }
set FIX [file join $S lib]
file mkdir $FIX
set HEAD "v {xschem version=3.4.4 file_version=1.2}"
t_write [file join $FIX blk.sym] [list $HEAD "G {type=subcircuit\ntemplate=\"name=x1\"}" {V {}} {S {}} {E {}} \
  {B 5 -2.5 -2.5 2.5 2.5 {name=A dir=inout}} {T {@symname} -20 -34 0 0 0.2 0.2 {}}]
t_write [file join $FIX leaf.sym] [list $HEAD "G {type=primitive\ntemplate=\"name=x1\"}" {V {}} {S {}} {E {}} \
  {B 5 -2.5 -2.5 2.5 2.5 {name=A dir=inout}} {T {@symname} -20 -34 0 0 0.2 0.2 {}}]
t_write [file join $FIX blk.sch] [list $HEAD {G {}} {V {}} {S {}} {E {}} {C {leaf.sym} 0 0 0 0 {name=x9}}]
t_write [file join $FIX top.sch] [list $HEAD {G {}} {V {}} {S {}} {E {}} \
  {N 0 0 300 0 {lab=N1}} {N 0 100 300 100 {lab=N2}} \
  {C {blk.sym} 0 0 0 0 {name=x1}} {C {leaf.sym} 300 0 0 0 {name=x2}}]
## the same parent with two notes: the first names a library's cell (the fixture's folder is
## the library `lib`), the second names none
t_write [file join $FIX topn.sch] [list $HEAD {G {}} {V {}} {S {}} {E {}} \
  {T {see lib/blk for the block} 0 -200 0 0 0.4 0.4 {}} {T {just words} 0 -260 0 0 0.4 0.4 {}} \
  {N 0 0 300 0 {lab=N1}} {N 0 100 300 100 {lab=N2}} \
  {C {blk.sym} 0 0 0 0 {name=x1}} {C {leaf.sym} 300 0 0 0 {name=x2}}]

## run one child; answers {its exit status} {what it printed} {the live lines of its log}
proc t_child {role {log {}} {top {}} {gui 0}} {
  set d [file join $::S child_$role[incr ::t_children]]
  file mkdir $d
  set ::env(T2359_ROLE) $role ; set ::env(T2359_FIX) $::FIX ; set ::env(T2359_LOG) $log ; set ::env(T2359_TOP) $top
  # its home is a folder of its own: what a child writes into its home (the places of its
  # windows first of all) stays out of the home this suite shares with other suites
  file mkdir [file join $d home]
  set cmd [list env HOME=[file join $d home] timeout 200 [info nameofexecutable]]
  if {!$gui} { lappend cmd --nogui }   ;# `gui`: a child on this suite's display
  lappend cmd --pipe -q
  if {$log eq {}} { lappend cmd --logdir $d } else { lappend cmd --nolog }
  lappend cmd --script [info script]
  set rc [catch {exec {*}$cmd > [file join $d out.txt] 2>@1} err]
  unset ::env(T2359_ROLE) ; unset ::env(T2359_FIX) ; unset ::env(T2359_LOG) ; unset ::env(T2359_TOP)
  set out {} ; catch { set fd [open [file join $d out.txt]] ; set out [read $fd] ; close $fd }
  set lines {} ; set lf {}
  foreach f [glob -nocomplain -directory $d *.log*] {
    set lf $f
    set fd [open $f]
    foreach l [split [read $fd] \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend lines $l } }
    close $fd
  }
  return [list $rc $out $lines $lf]
}
## the line a child printed about where it ended, and the one about every window
proc t_end {out} { set r {} ; regexp -line {^CHILD win=.*$} $out r ; return $r }
proc t_all {out} { set r {} ; regexp -line {^ALL front=.*$} $out r ; return $r }
set t_children 0
## the lines from the first that matches on
proc t_from {lines pat} { set i [lsearch -glob $lines $pat] ; return [expr {$i < 0 ? {} : [lrange $lines $i end]}] }

## --- A: Ctrl-Shift-N on a block ---------------------------------------------------------
set BLK [file join $FIX blk.sch]
lassign [t_child csn] rc out lines lf
puts "note: the session of Ctrl-Shift-N ended: [t_end $out]"
check "A1-2359 Ctrl-Shift-N on a block (`cadence::open_inst_sch_readonly`), then a selection let go in the\
 new window: the session ended in a second window on the block's sheet, read-only, and its log holds, in\
 this order, the line that makes that window, the read-only line and the line of the work there" \
  [list [t_end $out] [t_from $lines {xschem new_schematic create_window*}]] \
  [list "CHILD win=.x1.drw sheet=blk.sch level=0 ro=1 nwin=2" \
        [list "xschem new_schematic create_window noalert $BLK" {xschem set readonly 1} {xschem unselect_all}]]
lassign [t_child replay $lf] rc2 out2
check "A2-2359 that log given again in a fresh xschem on the parent sheet: no line raised, and it ends in a\
 window other than the first, on the block's sheet, at the top level, read-only, two windows open" \
  [list [regexp -line {^CHILD replay rc=0} $out2] [t_end $out2]] \
  [list 1 "CHILD win=.x1.drw sheet=blk.sch level=0 ro=1 nwin=2"]
lassign [t_child csx] rc out lines
check "A3-2359 Ctrl-Shift-X on the block (`cadence::descend_into_inst_newwin_ro`) writes the line of its own door,\
 once, and ends one level down in a second window, read-only" \
  [list [t_end $out] [llength [lsearch -all -glob $lines {hi_descend_newwin x1 * window * readonly*}]]] \
  [list "CHILD win=.x1.drw sheet=blk.sch level=1 ro=1 nwin=2" 1]

## --- B: the key Alt-i -------------------------------------------------------------------
lassign [t_child alti] rc out lines lf
puts "note: the session of Alt-i ended: [t_end $out]"
check "B1-2359 the key Alt-i on a block, then everything selected and let go in the new window: the session ended\
 in a second window on the block's symbol, and its log holds, in this order, the line the menu's entry writes\
 for this door and the lines of the work there" \
  [list [t_end $out] [t_from $lines {xschem symbol_in_new_window*}]] \
  [list "CHILD win=.x1.drw sheet=blk.sym level=0 ro=0 nwin=2" \
        [list {xschem symbol_in_new_window} {xschem select_all} {xschem unselect_all}]]
lassign [t_child replay $lf] rc2 out2
check "B2-2359 that log given again in a fresh xschem on the parent sheet with the block selected: no line raised,\
 and it ends in a window other than the first, on the block's symbol, two windows open" \
  [list [regexp -line {^CHILD replay rc=0} $out2] [t_end $out2]] \
  [list 1 "CHILD win=.x1.drw sheet=blk.sym level=0 ro=0 nwin=2"]

lassign [t_child altifull] rc out lines
check "B3-2359 the key Alt-i with every place taken opens nothing and writes no line of the door; the work after\
 it in the parent is written ({the session's end; the door's lines; the last lines})" \
  [list [t_end $out] [lsearch -all -inline -glob $lines {xschem symbol_in_new_window*}] [lrange $lines end-1 end]] \
  [list "CHILD win=.drw sheet=top.sch level=0 ro=0 nwin=[lindex [split [t_all $out]] end]" {} {{xschem select_all} {xschem unselect_all}}]
lassign [t_child altitwice] rc out lines lf
lassign [t_child replay $lf] rc2 out2
check "B4-2359 the key Alt-i, then from the parent the key again (the window that shows the symbol comes in front):\
 the door's line is written at each press; given again, the log ends where the session did ({the session's end;\
 how many lines of the door; no line raised; the replay's end})" \
  [list [t_end $out] [llength [lsearch -all -glob $lines {xschem symbol_in_new_window*}]] \
        [regexp -line {^CHILD replay rc=0} $out2] [t_end $out2]] \
  [list "CHILD win=.x1.drw sheet=blk.sym level=0 ro=0 nwin=2" 2 1 "CHILD win=.x1.drw sheet=blk.sym level=0 ro=0 nwin=2"]

## --- N: Ctrl-Shift-N on a `lib/cell` note -----------------------------------------------
set TOPN [file join $FIX topn.sch]
set TWO "ALL front=.drw {.drw topn.sch 0 0 3} {.x1.drw blk.sch 0 1 0} of 2"
lassign [t_child note] rc out lines lf
puts "note: the session of Ctrl-Shift-N on a note ended: [t_all $out]"
check "N1-2359 Ctrl-Shift-N on a `lib/cell` note, a selection let go in the new window, then a wire back in the\
 parent: two windows, the note's cell at the top level and read-only in the second, the parent editable with\
 its wire; the log holds, in this order, the line that makes the window, the read-only line, the line of the\
 work there, the parent's line and the wire's" \
  [list [t_all $out] [lrange [t_from $lines {xschem new_schematic create_window*}] 0 3] \
        [lsearch -glob [t_from $lines {xschem new_schematic create_window*}] {xschem wire *}]] \
  [list $TWO [list "xschem new_schematic create_window noalert $BLK" {xschem set readonly 1} {xschem unselect_all} \
                   "xschem new_schematic switch .drw $TOPN"] 4]
lassign [t_child replay $lf topn.sch] rc2 out2
check "N2-2359 that log given again in a fresh xschem on the parent sheet: no line raised, and it ends as the\
 session did (two windows, the cell's read-only, the parent editable and holding the wire)" \
  [list [regexp -line {^CHILD replay rc=0} $out2] [t_all $out2]] [list 1 $TWO]
lassign [t_child noteopen] rc out lines lf
lassign [t_child replay $lf topn.sch] rc2 out2
puts "note: the note's cell already open: the session ended [t_all $out]"
check "N3-2359 the same key again from the parent, where the note's cell is already open in a window: each press\
 that made a window wrote its two lines, and the log given again ends with the windows the session had, the\
 parent editable with its wire ({windows' lines; read-only lines; no line raised; the replay ends as the session})" \
  [list [llength [lsearch -all -glob $lines {xschem new_schematic create_window noalert*}]] \
        [llength [lsearch -all -exact $lines {xschem set readonly 1}]] \
        [regexp -line {^CHILD replay rc=0} $out2] [expr {[t_all $out] ne {} && [t_all $out] eq [t_all $out2]}]] \
  [list [expr {[lindex [split [t_all $out]] end] - 1}] [expr {[lindex [split [t_all $out]] end] - 1}] 1 1]
lassign [t_child notefull] rc out lines lf
lassign [t_child replay $lf topn.sch] rc2 out2
puts "note: a note with no cell, then every place taken: the session ended [t_all $out]"
check "N4-2359 the key on a note that names no cell, then with every place taken on the `lib/cell` note: no window\
 is made, nothing is made read-only and the key writes no line; the wire drawn after it is written, and the\
 log given again leaves the parent editable with that wire ({the parent in the session; the key's lines; how\
 many lines of a wire; no line raised; the parent after the replay})" \
  [list [lindex [t_all $out] 2] [lsearch -all -inline -regexp $lines {create_window|set readonly}] \
        [llength [lsearch -all -glob $lines {xschem wire *}]] [regexp -line {^CHILD replay rc=0} $out2] [lindex [t_all $out2] 2]] \
  [list {.drw topn.sch 0 0 3} {} 1 1 {.drw topn.sch 0 0 3}]

## --- C: entries run from the Command palette ---------------------------------------------
if {!$GUI} {
  puts "skip: C1-2359 C2-2359 C3-2359 C4-2359 C5-2359 C5b-2359 C6-2359 C7-2359 C8-2359 C9-2359 C10-2359 C11-2359 N5-2359 N6-2359 W1-2359 W2-2359 W3-2359 W4-2359 the Command palette, the question about a cell already open and the key beside a Waveforms window (no display: each of them is a window)"
  t_finish
}
set LOG {}
catch {set LOG [xschem get actionlog_filename]}
if {$LOG eq {} || ![file exists $LOG]} {
  puts "skip: C1-2359 C2-2359 C3-2359 C4-2359 C5-2359 C5b-2359 C6-2359 C7-2359 C8-2359 C9-2359 C10-2359 C11-2359 N5-2359 N6-2359 W1-2359 W2-2359 W3-2359 W4-2359 the session log is off on this arm (run_suites.sh --logdir runs them)"
  t_finish
}
set XSCHEM_LIBRARY_PATH $FIX
proc t_size {} { return [file size $::LOG] }
## what the log gained from a byte on: {the live lines} {the comments}
proc t_gain {from} {
  set fd [open $::LOG r] ; seek $fd $from ; set d [read $fd] ; close $fd
  set live {} ; set com {}
  foreach l [split $d \n] {
    set l [string trim $l]
    if {$l eq {} || [string match {#=*} $l]} continue
    if {[string index $l 0] eq {#}} { lappend com $l } else { lappend live $l }
  }
  return [list $live $com]
}
proc t_new {from} { return [lindex [t_gain $from] 0] }
proc t_row {id} { foreach r $::action_table { if {[dict get $r id] eq $id} { return $r } } ; return {} }
## one entry of the palette, found in the palette's own list by its words and run as a
## Return on it runs it; `row`: an entry of this suite's own in the list's place
proc t_pal {id {row {}}} {
  catch {destroy .cmd_palette}
  command_palette . ; update
  if {$row eq {}} {
    set ::palette_query [dict get [t_row $id] label] ; palette_refilter
    set at -1 ; set i 0
    foreach r $::palette_rows { if {[dict get $r id] eq $id} { set at $i ; break } ; incr i }
    if {$at < 0} { error "the palette does not list $id" }
  } else {
    set ::palette_rows [list $row] ; set at 0
  }
  .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $at ; .cmd_palette.l activate $at
  palette_run ; update
}
## the bench as saved, the block selected, no tab or window more
proc t_fresh {} {
  catch {destroy .cmd_palette}
  catch {xschem abort_operation}
  catch {xschem set_modify 0}
  catch {xschem new_schematic destroy_all force}
  catch {xschem set_modify 0}
  xschem load [file join $::FIX top.sch]
  xschem zoom_full ; xschem unselect_all ; xschem select instance x1 ; update
}
## what the sheet holds: how many instances, how many wires, every instance with its symbol
## and its type
proc t_sheet {} {
  set o {}
  foreach l [split [xschem instance_list] \n] { if {[string trim $l] ne {}} { lappend o [lrange $l 0 2] } }
  return [list [xschem get instances] [xschem get wires] $o]
}
## what a press took in hand, measured on the sheet and not by the state alone (`was`: t_sheet
## before the press): how many instances the sheet gained, the symbol and the type of every
## new one, whether what is selected is the new ones and nothing more, whether a placement is
## under way (STARTMOVE and START_SYMPIN, xschem.h). The state is armed just the same with
## nothing placed where a move starts on what was already selected: the first three say what
## the fourth cannot.
proc t_took {was} {
  set now [t_sheet] ; set new {} ; set names {}
  foreach i [lindex $now 2] {
    if {[lsearch -exact [lindex $was 2] $i] >= 0} continue
    lappend new [list [file tail [lindex $i 1]] [lindex $i 2]] ; lappend names [lindex $i 0]
  }
  set u [xschem get ui_state]
  return [list [expr {[lindex $now 0] - [lindex $was 0]}] $new \
    [expr {[llength $names] > 0 && [lsort [xschem selected_set]] eq [lsort $names] && [xschem get lastsel] == [llength $names]}] \
    [expr {($u & 32) != 0 && ($u & 16384) != 0}]]
}
## what a designer sees at the end: the window in front and its sheet, how many windows,
## what the sheet in front and the first window's sheet hold, the zoom
proc t_state {} {
  set front [xschem get current_win_path]
  set o [list front $front sheet [file tail [xschem get schname]] nwin [llength [xschem windows]] \
              here [list [xschem get instances] [xschem get wires] [xschem get texts]] \
              zoom [format %.5g [xschem get zoom]]]
  if {$front ne {.drw}} { xschem new_schematic switch .drw }
  lappend o first [list [xschem get instances] [xschem get wires]]
  if {$front ne {.drw}} { xschem new_schematic switch $front }
  return $o
}
## a session (the steps) on the bench as saved, then the live lines it wrote given again to
## the bench as saved (the door of Tools > `Replay action log...`): {the lines} {the
## session's end} {the replay's end} {the replay raised}
proc t_session {steps} {
  t_fresh
  set s0 [t_size]
  uplevel #0 $steps ; update
  set sess [t_state]
  set lines [t_new $s0]
  set lf [file join $::S replay_2359.log]
  t_write $lf $lines
  t_fresh
  set rc [catch {replay_action_log $lf} err] ; update
  set rep [t_state]
  return [list $lines $sess $rep $rc]
}
set saved_show [expr {[info exists ::netlist_show] ? $::netlist_show : 0}]

set r [t_session {t_pal tools.select_all_connected_wires_labels_pins ; xschem delete}]
lassign $r lines sess rep rrc
puts "note: C1 the session ended: $sess"
check "C1-2359 an entry that changes the selection (`Select all connected wires/labels/pins`), then a delete: the log\
 holds the entry's line and the delete's; given again, the sheet ends as the session's (the block and the wire\
 on its pin gone, the other device and wire left)" \
  [list $lines [dict get $sess first] [expr {$sess eq $rep}] $rrc] \
  [list {{xschem connected_nets} {xschem delete}} {1 1} 1 0]
if {$sess ne $rep} { puts "      the replay ended: $rep" }

set r [t_session {t_pal file.open_sub_sym ; xschem select_all ; xschem delete}]
lassign $r lines sess rep rrc
puts "note: C2 the session ended: $sess"
check "C2-2359 an entry that opens a tab (`Open selected symbol in new window`), then everything in it deleted: the\
 log holds the door's line first; given again, the first window's sheet holds what it held (two devices, two\
 wires) and the symbol's tab is in front, as in the session" \
  [list $lines [dict get $sess sheet] [dict get $sess nwin] [dict get $sess first] [expr {$sess eq $rep}] $rrc] \
  [list {{xschem symbol_in_new_window} {xschem select_all} {xschem delete}} blk.sym 2 {2 2} 1 0]
if {$sess ne $rep} { puts "      the replay ended: $rep" }

t_fresh
set z0 [dict get [t_state] zoom]
set r [t_session {t_pal view.zoom_in}]
lassign $r lines sess rep rrc
check "C3-2359 an entry of the view (`Zoom In`): the log holds its line; given again, the view ends at the\
 session's zoom, which is not the zoom before" \
  [list $lines [expr {[dict get $sess zoom] ne $z0}] [expr {$sess eq $rep}] $rrc] \
  [list {{xschem zoom_in}} 1 1 0]
if {$sess ne $rep} { puts "      the replay ended: $rep" }

t_fresh
xschem unselect_all
set s0 [t_size]
t_pal edit.select_all
check "C4-2359 an entry whose command the engine writes itself (`Select all`): its line stands in the log once" \
  [t_new $s0] {{xschem select_all}}

## entries that only begin something: no line of the palette's, as before
t_fresh
set s0 [t_size]
set how [lindex [test_dialog_answer {.dim.ok} {t_pal view.dim_colors} 30000] 0]
set form [t_new $s0]
t_fresh
## this press alone happens where the editor's own symbols are found: the tree's own library
## `devices` behind the fixture's folder, which holds none of them (the bench's block and its
## device are still found in the fixture, which comes first). The path is the fixture alone
## again before the next press.
set XSCHEM_LIBRARY_PATH "$FIX:[file join $repo xschem_library devices]"
set found [file tail [own_symbol_path ipin.sym]]
set s0 [t_size]
set b0 [t_sheet]
t_pal sym.place_schematic_input_port
set inhand [t_took $b0]
set hand [t_new $s0]
## the pick let the block's selection go and the pin is given up: the engine owes the line of
## that, written before the next line of the log (start_let_go_note(), save.c). It is brought
## out here, by a comment of this suite's own, and not left to the next row's first line.
set s1 [t_size]
catch {xschem abort_operation}
lappend inhand [expr {[t_sheet] eq $b0}]
xschem log_action {# the pin was given up}
set owed [t_gain $s1]
set XSCHEM_LIBRARY_PATH $FIX
t_fresh
set s0 [t_size]
t_pal help.keybindings_cheatsheet
set up [winfo exists .keybindings_help]
set look [t_new $s0]
catch {destroy .keybindings_help}
t_fresh
set s0 [t_size]
t_pal tools.insert_wire
set gest [t_new $s0]
catch {xschem abort_operation}
check "C5-2359 entries that only begin something leave no live line, as before: a form that waits for its\
 answer (`Dim colors`: {answered; the lines}), a thing that comes in hand (`Place schematic input port`, where\
 the pin's symbol is found: {the file found; {how many instances the sheet gained; the symbol and the type of\
 each; they and nothing more are selected; a placement is under way; after the abort the sheet holds what it\
 held}; the lines; what the log gains once the pin is given up and a comment is written: {the engine's line\
 of the selection the pick let go; that comment}}), a window to read (`Keybindings (from table)`: {up; the lines}), a gesture's start\
 (`Insert wire`: the lines)" \
  [list [list $how $form] [list $found $inhand $hand $owed] [list $up $look] $gest] \
  {{answered {}} {ipin.sym {1 {{ipin.sym ipin}} 1 1 1} {} {{{xschem unselect_all 1 start}} {{# the pin was given up}}}} {1 {}} {}}
## the same entry where the pin's symbol is found nowhere (the fixture's folder alone, with the
## block selected): the entry does nothing. The state alone would not tell: what must not be is
## a move started on the block that was selected.
t_fresh
set found [own_symbol_path ipin.sym]
set s0 [t_size]
set b0 [t_sheet] ; set u0 [xschem get ui_state]
t_pal sym.place_schematic_input_port
set g5 [t_gain $s0]
set took5 [t_took $b0]
set now5 [list [expr {[t_sheet] eq $b0}] [xschem selected_set] [expr {[xschem get ui_state] == $u0}]]
catch {xschem abort_operation}
check "C5b-2359 the same entry where the pin's symbol is found nowhere takes nothing in hand: the sheet and the\
 selection are as they were, no move is started on the block that was selected, the log gains no live line\
 and the entry's command is the comment of a door that did nothing ({the file found; what came in hand, as in\
 the row before; {the sheet as it was; what is selected; the state as it was}; the sheet after an abort as it\
 was; the live lines; the comments})" \
  [list $found $took5 $now5 [expr {[t_sheet] eq $b0}] [lindex $g5 0] [lsearch -all -inline -glob [lindex $g5 1] {# declined:*}]] \
  [list {} {0 {} 0 0} {1 {{x1}} 1} 1 {} [list "# declined: [string trim [dict get [t_row sym.place_schematic_input_port] command]]"]]

t_fresh
set s0 [t_size]
t_pal {} [dict create id t2359.own label {an entry that fails} command {error {no such thing}}]
check "C6-2359 an entry whose command fails leaves a comment and no live line ({the live lines; the comment})" \
  [list [t_new $s0] [lsearch -all -inline -glob [lindex [t_gain $s0] 1] {# failed: error*}]] \
  [list {} [list {# failed: error {no such thing}}]]

t_fresh
set ::netlist_show 0
set s0 [t_size]
set how [lindex [test_dialog_answer {.alert.b1} {t_pal view.toggle_show_netlist} 30000] 0]
set shown $::netlist_show
check "C7-2359 an entry that ticks a setting of the menu bar (`Toggle show netlist window`): the setting's value\
 is the one line, and the entry's own command is not written beside it ({its box answered; the setting; the lines})" \
  [list $how $shown [t_new $s0]] [list answered 1 [list {set ::netlist_show 1}]]
set ::netlist_show $saved_show

## the window interface (the tabs off): the door makes a window of its own
t_fresh
set tabs_was $::tabbed_interface
set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update
set r [t_session {t_pal file.open_sub_sym ; xschem select_all ; xschem delete}]
lassign $r lines sess rep rrc
t_fresh
set ::tabbed_interface $tabs_was ; catch {setup_tabbed_interface} ; update
puts "note: C8 the session ended: $sess"
check "C8-2359 with the tabs off, the entry `Open selected symbol in new window`, then everything in the new\
 window deleted: the log holds the door's line first; given again, the first window's sheet holds what it\
 held and the symbol's window is in front, as in the session" \
  [list [lsearch -all -inline -glob $lines {xschem symbol_in_new_window}] [lrange $lines end-1 end] \
        [dict get $sess sheet] [dict get $sess nwin] [dict get $sess first] [expr {$sess eq $rep}] $rrc] \
  [list {{xschem symbol_in_new_window}} {{xschem select_all} {xschem delete}} blk.sym 2 {2 2} 1 0]
if {$sess ne $rep} { puts "      the replay ended: $rep" }

## every place for a tab taken: the door makes none and says so
t_fresh
set made 0
for {set k 0} {$k < 60} {incr k} {
  set n0 [llength [xschem windows]]
  catch {xschem new_schematic create} ; update
  if {[llength [xschem windows]] == $n0} break
  incr made
}
set full [llength [xschem windows]]
set s0 [t_size]
t_pal file.new_window_tab
set after_n [llength [xschem windows]]
set none [t_gain $s0]
## the house still full: a door that refuses by its own sentence (no tab asked of the engine)
xschem new_schematic switch .drw ; xschem unselect_all ; xschem select instance x1 ; update
set s1 [t_size]
t_pal file.open_sub_sch
set g10 [t_gain $s1]
set n10 [llength [xschem windows]]
t_fresh
check "C9-2359 with every place for a tab taken, the entry `Create new window/tab` makes none and leaves the\
 comment of a door that did nothing, as a pick of the menu's entry does, and no live line (given again, such a\
 line stops a replay where the session went on) ({tabs were made until the house was full; the entry made\
 none; the live lines; the comment})" \
  [list [expr {$made >= 1 && $k < 60}] [expr {$after_n == $full}] [lindex $none 0] \
        [lsearch -all -inline -glob [lindex $none 1] {# declined:*}]] \
  [list 1 1 {} [list "# declined: [string trim [dict get [t_row file.new_window_tab] command]]"]]
check "C10-2359 with every place taken, the entry `Open selected schematic in new window` on the block: the door\
 refuses by its own sentence, makes no tab and leaves its comment and no live line of its own ({no tab made;\
 its live lines; the comment})" \
  [list [expr {$n10 == $full}] [lsearch -all -inline -glob [lindex $g10 0] {*open_sub_schematic*}] \
        [lsearch -all -inline -glob [lindex $g10 1] {# declined:*}]] \
  [list 1 {} [list "# declined: [string trim [dict get [t_row file.open_sub_sch] command]]"]]

## the table's mark: an entry of this suite's own in the list's place, marked and unmarked
t_fresh
set s0 [t_size]
t_pal {} [dict create id t2359.marked label {an entry marked nolog} command {xschem zoom_full} nolog 1]
set marked [t_gain $s0]
set s0 [t_size]
t_pal {} [dict create id t2359.plain label {the same entry unmarked} command {xschem zoom_full} nolog {}]
check "C11-2359 an entry the table marks `nolog` leaves no line of the palette's, where the same command unmarked\
 leaves its line ({marked: the live lines, the comments; unmarked: the live lines})" \
  [list $marked [t_new $s0]] [list {{} {}} {{xschem zoom_full}}]

## Ctrl-Shift-N on the note where its cell is already open in a window: with a display the
## engine asks `Already open`; answered OK, the window comes while the window the key was
## pressed in may be the one in front again
t_fresh
source [file join $repo utils cadence_nav.tcl]
xschem load $TOPN ; xschem zoom_full ; update
xschem unselect_all ; xschem select text 0
cadence::open_inst_sch_readonly ; update
xschem new_schematic switch .drw
xschem unselect_all ; xschem select text 0
set s0 [t_size]
set how [lindex [test_dialog_answer {.__tk__messagebox.ok} {cadence::open_inst_sch_readonly} 30000] 0]
update
set g [t_new $s0]
set wins {}
foreach e [lsort [xschem windows]] {
  set w [lindex $e 0]
  xschem new_schematic switch $w
  lappend wins [list $w [file tail [xschem get schname]] [xschem get currsch] [xschem get readonly]]
}
xschem new_schematic switch .drw
t_fresh
check "N5-2359 Ctrl-Shift-N on the note where its cell is already open in a window, the engine's question `Already\
 open` answered OK: a third window comes on the cell's sheet, read-only at the top level, the key's two lines\
 are written for it, and the window the key was pressed in stays editable ({the question answered; the key's\
 lines; every window: its sheet, level, read-only})" \
  [list $how [lsearch -all -inline -regexp $g {create_window|set readonly}] $wins] \
  [list answered [list "xschem new_schematic create_window noalert $BLK" {xschem set readonly 1}] \
        {{.drw topn.sch 0 0} {.x1.drw blk.sch 0 1} {.x2.drw blk.sch 0 1}}]

## the same as a real key may leave it: after the question the new window is up and the window
## the key was pressed in is in front again (met with a real pointer and real keys, not in
## every session; here the state is made by hand and the key's last step is called,
## cadence::new_window_readonly)
t_fresh
xschem load $TOPN ; xschem zoom_full ; update
set before [cadence::window_paths]
xschem new_schematic create_window noalert $BLK ; update
xschem new_schematic switch .drw
set s0 [t_size]
set new [cadence::new_window_readonly $before]
set g [t_new $s0]
set front [xschem get current_win_path] ; set ro0 [xschem get readonly]
xschem new_schematic switch .x1.drw ; set ro1 [xschem get readonly] ; xschem new_schematic switch .drw
t_fresh
check "N6-2359 the new window is up and the window the key was pressed in is in front again: the key's last step\
 finds the new window by its path, writes its two lines, makes IT read-only and leaves the first window in front\
 and editable ({the window found; the lines; the window in front; read-only: the first window, the new one})" \
  [list $new [lsearch -all -inline -regexp $g {create_window|set readonly}] $front $ro0 $ro1] \
  [list .x1.drw [list "xschem new_schematic create_window noalert $BLK" {xschem set readonly 1}] .drw 0 1]

## --- W: Ctrl-Shift-N with a Waveforms window open ----------------------------------------
## A Waveforms window takes a window's place: the window the key opens has another name in
## the session (`.x2.drw`) than in a fresh xschem that has no Waveforms window (`.x1.drw`).
## The viewer is opened as the product opens it at a run's end, by the procs of
## wave_xy_lib.tcl, read into a namespace of its own (that file has a `check` and counters of
## its own: the counters of this suite are kept over the read).
set keep [list $fail $npass]
set ::scratch [file join $S wv] ; file mkdir $::scratch
namespace eval wvfix { source [file join $::here wave_xy_lib.tcl] }
lassign $keep fail npass
## one session with the viewer up: the thing selected (`sel`), the key, a selection let go in
## the new window, a wire back in the parent, then everything selected in the new window
## again. Answers {the windows before the key} {the new window: its name, sheet, read-only}
## {the parent read-only after the key} {the live lines up to the wire} {every live line}
proc t_wsession {sel} {
  t_fresh
  xschem load $::TOPN ; xschem zoom_full ; update
  set vk [wvfix::ms_session s1 tbv]
  wvfix::ms_tran $::ms_raw 10e-9 1.0
  wviewer::open $vk
  wvfix::ms_ready $vk
  wviewer::attach_raw $vk $::ms_raw tran
  wviewer::add_trace $vk 0 v(a)
  update
  xschem new_schematic switch .drw
  set names {} ; foreach e [lsort [xschem windows]] { lappend names [lindex $e 0] }
  xschem unselect_all ; xschem select {*}$sel
  set s0 [t_size]
  cadence::open_inst_sch_readonly ; update
  set new [list [xschem get current_win_path] [file tail [xschem get schname]] [xschem get readonly]]
  xschem select instance 0 ; xschem unselect_all
  xschem new_schematic switch .drw
  set pro [xschem get readonly]
  c_wire ; update
  set upto [t_new $s0]
  xschem new_schematic switch [lindex $new 0]
  xschem select_all
  set all [t_new $s0]
  catch {wviewer::close $vk} ; catch {ase::session_close $vk} ; update
  t_fresh
  return [list $names $new $pro $upto $all]
}
lassign [t_wsession {instance x1}] names new pro upto all
set lf1 [file join $S w_block_1.log] ; t_write $lf1 $upto
set lf2 [file join $S w_block_2.log] ; t_write $lf2 $all
check "W1-2359 with a Waveforms window open (it holds the place `.x1.drw`), Ctrl-Shift-N on a block: the window that\
 comes has another name than in a session without one, IT is read-only, the parent is not, and the key's two\
 lines stand in the log in order, the window's first ({the windows before the key; the new window: its name,\
 sheet, read-only; the parent read-only; the key's lines})" \
  [list $names $new $pro [lsearch -all -inline -regexp $upto {create_window|set readonly}]] \
  [list {.drw .x1.drw} {.x2.drw blk.sch 1} 0 [list "xschem new_schematic create_window noalert $BLK" {xschem set readonly 1}]]
lassign [t_child replay $lf1 topn.sch 1] rc2 out2
check "W2-2359 that session's lines up to the wire, given again in a fresh xschem on a display with NO Waveforms\
 window: no line raised; the new window comes under its name here (`.x1.drw`), IT is read-only at the top\
 level, the parent stays editable and holds the wire" \
  [list [regexp -line {^CHILD replay rc=0} $out2] [t_all $out2]] [list 1 $TWO]
lassign [t_child replay $lf2 topn.sch 1] rc3 out3
check "W3-2359 the same session with its later lines (the new window brought in front again, which writes its\
 name `.x2.drw`, and everything selected there), given again in a fresh xschem with NO Waveforms window: the\
 replay STOPS at the line that names the window and says so in the Command window; the selection is carried out\
 in NO window, and the lines before it stand as in W2 ({the later lines; the replay's answer; the windows; what\
 is selected in each; the sentence is there})" \
  [list [lrange $all [llength $upto] end] [regexp -inline -line {^CHILD replay rc=\S+ \S+} $out3] [t_all $out3] \
        [regexp -inline -line {^SEL .*$} $out3] \
        [string match {*# replay STOPPED in *: xschem new_schematic switch .x2.drw: no tab or window of that name is\
 open here, so the lines after this one would land on another sheet. Nothing was changed by this line.*} $out3]] \
  [list [list "xschem new_schematic switch .x2.drw $BLK" {xschem select_all}] [list {CHILD replay rc=0 0}] $TWO \
        [list {SEL {.drw 1} {.x1.drw 0}}] 1]
lassign [t_wsession {text 0}] names new pro upto all
set lf3 [file join $S w_note_1.log] ; t_write $lf3 $upto
lassign [t_child replay $lf3 topn.sch 1] rc4 out4
check "W4-2359 the same on a `lib/cell` note with a Waveforms window open: the new window under another name,\
 read-only, the parent not, the key's two lines in order; given again up to the wire in a fresh xschem with no\
 Waveforms window, no line raised and the session's end (the cell's window read-only, the parent editable with\
 the wire)" \
  [list $names $new $pro [lsearch -all -inline -regexp $upto {create_window|set readonly}] \
        [regexp -line {^CHILD replay rc=0} $out4] [t_all $out4]] \
  [list {.drw .x1.drw} {.x2.drw blk.sch 1} 0 [list "xschem new_schematic create_window noalert $BLK" {xschem set readonly 1}] 1 $TWO]

t_fresh
catch {xschem unselect_all} ; catch {xschem set_modify 0}
t_finish
