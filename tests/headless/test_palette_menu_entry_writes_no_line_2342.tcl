## test_palette_menu_entry_writes_no_line_2342.tcl -- issue 2342: opening the Command
## palette by its menu entry writes no line into the session log.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_palette_menu_entry_writes_no_line_2342
##
## WHAT WAS MET. A pick of Help > `Command palette` wrote the entry's command
## (`command_palette`, with the window's name where the window is not the main one) into
## the session log. Given again, that line leaves the palette up with nobody at it, and
## where no display is the replay stops there. The palette's key writes no line, and what
## the palette then runs writes its own.
##
## The wrapper of every menu pick writes the entry's command where nothing else was written,
## unless its one switch (`menu_pick_begins_gesture`) says the pick only begins something
## whose result is the line. The palette's entry is under that switch.
##
## N  every arm: the switch answers for the palette's entry and as before for the others.
## P  with a display and the session log (`--logdir`): the pick brings the palette up and
##    writes no live line; an entry run from that palette writes what it writes when the
##    palette was opened by its command; the palette's key writes no line; the lines the
##    session wrote, given again, leave no palette up.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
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
source [file join $here scratch.tcl]
set ::autosave_backup 0
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc sw {cmd} { if {[catch {::menu_pick_begins_gesture $cmd} r]} { return "raised: $r" } ; return $r }
check "N1-2342 the switch of a pick that writes no line answers 1 for the palette's entry (the main\
 window's and a second window's), and as before for a gesture's entry (1) and for entries\
 that act or only look like it (0)" \
  [list [sw {command_palette }] [sw {command_palette .x1}] [sw command_palette] [sw {xschem wire}] \
        [sw {xschem netlist -erc}] [sw {command_palette_other}] [sw {command_palette . ; xschem redraw}]] \
  {1 1 1 1 0 0 0}
check "N2-2342 the switch answers 1 for the Help menu's entries that only show a window to read (`about`,\
 the two help texts opened read-only), and 0 for a text window of another file, for a help\
 text opened to be edited and for a command that goes on after `about`" \
  [list [sw about] [sw {textwindow "/a dir/share/xschem.help" ro}] [sw {textwindow "/x/keys.help" ro}] \
        [sw {textwindow "/x/y.spice" ro}] [sw {textwindow "/x/keys.help"}] [sw {about ; xschem redraw}]] \
  {1 1 1 0 0 0}

if {!$GUI} {
  puts "skip: P1-2342 P2-2342 P3-2342 P4-2342 P5-2342 a pick of the menu bar (no display: no menu is built)"
  t_finish
}

## the entry of the Help menu, by its label
proc t_entry {label} {
  set q [list .menubar]
  while {[llength $q]} {
    set m [lindex $q 0] ; set q [lrange $q 1 end]
    catch {uplevel #0 [$m cget -postcommand]}
    set n [$m index end] ; if {$n eq {none}} continue
    for {set i 0} {$i <= $n} {incr i} {
      set ty [$m type $i]
      if {$ty eq {cascade}} { set sm [$m entrycget $i -menu] ; if {$sm ne {} && [winfo exists $sm]} { lappend q $sm } ; continue }
      if {$ty eq {command} && [$m entrycget $i -label] eq $label} { return [list $m $i] }
    }
  }
  return {}
}
lassign [t_entry {Command palette}] PM PI
check "P0-2342 Help > `Command palette` is an entry of the menu bar, and the switch answers 1 for its own command" \
  [list [expr {$PM ne {}}] [expr {$PM ne {} ? [sw [$PM entrycget $PI -command]] : {no entry}}]] {1 1}

set LOG {}
catch {set LOG [xschem get actionlog_filename]}
if {$LOG eq {} || ![file exists $LOG]} {
  puts "skip: P1-2342 P2-2342 P3-2342 P4-2342 P5-2342 the session log is off on this arm (run_suites.sh --logdir runs them)"
  t_finish
}
proc t_size {} { return [file size $::LOG] }
## the live lines (no comment) written from a byte on
proc t_new {from} {
  set fd [open $::LOG r] ; seek $fd $from ; set d [read $fd] ; close $fd
  set o {}
  foreach l [split $d \n] { set l [string trim $l] ; if {$l ne {} && [string index $l 0] ne {#}} { lappend o $l } }
  return $o
}
## run one entry of the palette that is up: a row of this suite's own, as a Return runs it
proc t_run {script} {
  set ::palette_rows [list [dict create id t2342.own command $script]]
  catch {.cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set 0}
  catch {palette_run} ; catch {update}
}
set saved_mal $::menu_action_log
set ::menu_action_log 1
catch {destroy .cmd_palette}
## a command the engine writes into the log itself: from the palette only such a command
## leaves a line (palette_run writes none of its own)
set OWN {xschem select_all}
## something for it to select (it writes its line only then)
catch {xschem wire 2000 2000 2100 2000} ; catch {xschem unselect_all}

## the palette opened by its command, as the key opens it: what an entry run there writes
set s0 [t_size]
catch {command_palette .} ; catch {update}
t_run $OWN
set by_command [t_new $s0]
catch {xschem unselect_all} ; catch {xschem set_modify 0}
puts "note: an entry run from the palette writes [llength $by_command] live line(s): $by_command"

## the pick of the menu's entry
set s1 [t_size]
catch {$PM invoke $PI} ; catch {update}
set up [winfo exists .cmd_palette]
set pick_lines [t_new $s1]
check "P1-2342 a pick of Help > `Command palette` brings the palette up and writes no live line into\
 the session log ({the palette is up; the lines})" \
  [list $up $pick_lines] {1 {}}

t_run $OWN
set by_pick [t_new $s1]
check "P2-2342 an entry run from the palette the pick opened writes what it writes from a palette\
 opened by its command, and that is at least one line ({the same lines; one or more})" \
  [list [expr {$by_pick eq $by_command}] [expr {[llength $by_command] >= 1}]] {1 1}
catch {xschem unselect_all} ; catch {xschem set_modify 0}

## the palette's key
catch {destroy .cmd_palette}
set s2 [t_size]
focus -force .drw ; catch {update}
event generate .drw <Control-Shift-Key-P> ; catch {update}
set upk [winfo exists .cmd_palette]
check "P3-2342 the palette's key Ctrl-Shift-P brings the palette up and writes no line, as before" \
  [list $upk [t_new $s2]] {1 {}}
catch {destroy .cmd_palette}

## the lines of the pick and of the entry run from it, given again: no palette is left up
set left {}
foreach l $by_pick {
  catch {destroy .cmd_palette}
  catch {uplevel #0 $l} ; catch {update}
  if {[winfo exists .cmd_palette]} { lappend left $l }
}
catch {xschem unselect_all} ; catch {xschem set_modify 0}
catch {destroy .cmd_palette}
check "P4-2342 the lines the session wrote from the pick to the entry's end, given again, leave no\
 palette up ({how many lines were given; the lines that left one})" \
  [list [expr {[llength $by_pick] >= 1}] $left] {1 {}}

## the Help menu's entries that only show a window to read: the window comes up, no line
proc t_tops {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu}} { lappend o $w } } ; return $o }
proc t_look_close {before} { foreach w [t_tops] { if {$w ni $before} { lappend ::t_new_up $w ; catch {destroy $w} } } }
proc t_look_pick {label} {
  lassign [t_entry $label] m i
  if {$m eq {}} { return {{no entry}} }
  set before [t_tops] ; set s [t_size] ; set ::t_new_up {}
  ## a window that waits for its own close would hold the pick: the closer is set first
  after 600 [list t_look_close $before]
  catch {$m invoke $i}
  set ::t_done 0 ; after 900 {set ::t_done 1} ; vwait ::t_done
  return [list [expr {[llength $::t_new_up] >= 1}] [t_new $s]]
}
check "P5-2342 a pick of Help > `Help`, of Help > `Keys` and of Help > `About XSCHEM` brings its window up\
 and writes no live line into the session log ({a window came up; the lines} of each)" \
  [list [t_look_pick Help] [t_look_pick Keys] [t_look_pick {About XSCHEM}]] {{1 {}} {1 {}} {1 {}}}

set ::menu_action_log $saved_mal
t_finish
