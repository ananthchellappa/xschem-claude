## test_own_symbols_through_the_registry_2384.tcl -- issue 2384: the editor's own symbols
## (the net labels, the pins, the launcher) are found through the library registry; where one
## is found nowhere the command does nothing and says why.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_own_symbols_through_the_registry_2384
##
## WHAT WAS MET. These symbols were looked up by a walk of the library path alone. A session
## whose libraries come from a library.defs file alone has an empty library path, which
## becomes the folder xschem was started in. Started in a folder outside the tree the walk
## found nothing: the Space key panned in place of making its stubs, `xschem add_pin_stubs`
## added nothing, Symbol > `Place net wire label` took what was selected into the hand (and
## Escape then deleted it), and nothing was said. The registry, which defines the library
## `devices`, was never asked.
##
## The session of this suite is made into each kind of session by what a configuration file
## sets (`session`): the folder it stands in, `library_registry_defs_only`,
## `XSCHEM_LIBRARY_DEFS`, `XSCHEM_LIBRARY_PATH`. The registry is a library.defs of the
## suite's own, in a folder outside the tree.
##
## A  every arm: what the lookup answers, file by file, in each kind of session
## B  the stubs in a session that has only a registry: made, saved with the registry's
##    reference, written into the session log
## C  the file in no library: nothing changes, the sentence is in both places, nothing pans,
##    no line of the session log; the two cures the sentence names are followed
## D  what the Space key does where it makes no stubs for another reason: as before
## E  Symbol > `Place net wire label` with an instance selected, by a real pointer
## F  the other commands that place one of these symbols
## G  a session with a library path and no library.defs: as before
## M  the lookup with one part taken out, each seen by the rows of its reason
## T  a library path written with its qualified name: the limit that stays
## Z  no box of the product came up on any of these roads
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { set l "ok:   $name"; incr npass } \
  else { set l "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
  puts $l
  flush stdout
  # a copy of every row for a run whose own output is not kept (T2384_ROWS names the file)
  if {[info exists ::env(T2384_ROWS)] && $::env(T2384_ROWS) ne {}} {
    catch { set f [open $::env(T2384_ROWS) a] ; puts $f $l ; close $f }
  }
}
proc note {l} {
  puts $l ; flush stdout
  if {[info exists ::env(T2384_ROWS)] && $::env(T2384_ROWS) ne {}} { catch { set f [open $::env(T2384_ROWS) a] ; puts $f $l ; close $f } }
}
# the one delete of this suite: a path that is written out under the suite's own folder
proc own_rm {p} {
  if {[string length $::O] > 8 && [string first $::O/ $p] == 0 && [file exists $p]} { file delete -force $p }
}
proc t_finish {} {
  global fail npass
  catch {session stock}
  catch {xschem abort_operation}
  catch {xschem clear force}
  catch {xschem set_modify 0}
  catch {own_rm [file join $::O cwd]} ; catch {own_rm [file join $::O cwd2]} ; catch {own_rm [file join $::O reg]}
  catch {own_rm [file join $::O libs]} ; catch {own_rm [file join $::O conf]}
  catch {file delete $::O}
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set RK [file join $here real_keys.py]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc ::store_geom {args} {}
# A BOX OF THE PRODUCT WOULD STAND WITH NOBODY AT IT: every one that is asked for is noted
# and answered at once. Row Z1 holds that none was asked for.
set ::boxes {}
if {[llength [info procs alert_]]} {
  rename alert_ alert_2384_product
  proc alert_ {args} { lappend ::boxes [string range [lindex $args 0] 0 80] ; return 1 }
}
proc have {p} { return [expr {[llength [info procs $p]] > 0}] }
proc ask {name args} { if {![have own_symbol_path]} { return {no proc} } ; return [own_symbol_path $name {*}$args] }
set EIGHT {lab_pin lab_wire lab_show ipin opin iopin generic_pin launcher}

# THE FOLDER OUTSIDE THE TREE: the temp folder of the run (never the home, never the tree)
set tmp [expr {[info exists ::env(TMPDIR)] && $::env(TMPDIR) ne {} ? $::env(TMPDIR) : {/tmp}}]
set O [file normalize [file join $tmp own-symbols-2384.[pid]]]
if {[string first $repo/ $O/] == 0} {
  puts "skip: A1-2384 to T2-2384 the temp folder of this run lies inside the tree ($O): no folder outside the tree to start a session in"
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
file mkdir [file join $O cwd] [file join $O cwd2 walk] [file join $O reg] [file join $O libs devices res symbol] [file join $O conf]
set NEW [file join $repo xschem_libs_newsym devices]
# a library `devices` of the suite's own that holds the resistor and none of the eight
file copy -force [file join $NEW res symbol res.sym] [file join $O libs devices res symbol res.sym]
# a copy of one of the eight under the second start folder: what the walk finds there
file copy -force [file join $NEW lab_show symbol lab_show.sym] [file join $O cwd2 walk lab_show.sym]
wfile [file join $O reg found.defs]  "DEFINE devices $NEW"
wfile [file join $O reg nofile.defs] "DEFINE devices [file join $O libs devices]"
wfile [file join $O reg other.defs]  "DEFINE parts [file join $O libs devices]"
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set SHEET [file join $O cwd sheet.sch]
wfile $SHEET "$head\nC {devices/res.sym} 100 -70 0 0 {name=R1 value=1k}\nC {devices/res.sym} 300 -70 0 0 {name=R2 value=1k}\nN 500 -100 600 -100 {lab=W}"
# a block of the suite's own, for Symbol > `Make schematic from symbol`
set BLK [file join $O cwd blk.sym]
wfile $BLK "v {xschem version=3.4.8RC file_version=1.3}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=in}\nB 5 37.5 -2.5 42.5 2.5 {name=Z dir=out}\nL 4 -40 0 40 0 {}"
set SHEET2 [file join $O cwd sheet2.sch]
wfile $SHEET2 "$head\nC {$BLK} 0 0 0 0 {name=x1}"

# THE KINDS OF SESSION. stock: the one the launcher made (a library path, no library.defs).
# Every other name is a registry-only session: the settings a configuration file of that
# kind makes, standing in a folder outside the tree. `defs` names the library.defs files.
set stock(path) $::XSCHEM_LIBRARY_PATH
set stock(only) [expr {[info exists ::library_registry_defs_only] ? $::library_registry_defs_only : 0}]
set stock(has) [info exists ::XSCHEM_LIBRARY_DEFS]
set stock(defs) [expr {$stock(has) ? $::XSCHEM_LIBRARY_DEFS : {}}]
set stock(pwd) [pwd]
proc session {mode {cwd cwd}} {
  global O stock
  catch {xschem abort_operation}
  if {$mode eq {stock}} {
    cd $stock(pwd)
    set ::library_registry_defs_only $stock(only)
    if {$stock(has)} { set ::XSCHEM_LIBRARY_DEFS $stock(defs) } else { unset -nocomplain ::XSCHEM_LIBRARY_DEFS }
    uplevel #0 [list set XSCHEM_LIBRARY_PATH $stock(path)]
    return
  }
  cd [file join $O $cwd]
  set ::library_registry_defs_only 1
  set fs {} ; foreach d $mode { lappend fs [file join $O reg $d.defs] }
  set ::XSCHEM_LIBRARY_DEFS [join $fs :]
  uplevel #0 {set XSCHEM_LIBRARY_PATH {}}
}
proc fresh {{f {}}} {
  if {$f eq {}} { set f $::SHEET }
  catch {xschem abort_operation}
  xschem clear force
  xschem load $f
  catch {update}
  xschem zoom_full
  catch {update}
}
# what the sentence was said into: the Command window where there is one, else stderr
set ::errsaid {}
if {!$GUI} {
  rename puts puts_2384
  proc puts {args} {
    if {[lindex $args 0] eq {stderr}} { append ::errsaid [lindex $args end] "\n" }
    uplevel 1 [linsert $args 0 puts_2384]
  }
}
proc said_text {} {
  if {$::GUI && [winfo exists .ciw.l.t]} { return [.ciw.l.t get 1.0 end] }
  return $::errsaid
}
proc said_count {words} {
  set t [said_text] ; set n 0 ; set i 0
  while {[set i [string first $words $t $i]] >= 0} { incr n ; incr i }
  return $n
}
proc status_says {words} { return [expr {[string first $words [xschem get statusmsg]] >= 0}] }
proc refs {} { set o {} ; foreach {n s t} [join [split [xschem instance_list] \n]] { lappend o $s } ; return $o }
proc state {} {
  return [list inst [xschem get instances] wires [xschem get wires] sel [lsort [xschem selected_set]] hand [expr {[xschem get ui_state] & ~8}] mod [xschem get modified]]
}
# the saved text's symbol references, read from a file written in the suite's folder
set ::nsave 0
proc saved_refs {} {
  set f [file join $::O cwd out[incr ::nsave].sch]
  xschem saveas $f schematic
  set o {}
  foreach l [split [rfile $f] \n] { if {[regexp {^C \{([^\}]*)\}} $l -> r]} { lappend o $r } }
  own_rm $f
  return $o
}
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
proc log_lines {pat} {
  set n 0
  foreach l [split [rfile $::LOG] \n] { if {[string match $pat $l]} { incr n } }
  return $n
}
proc kbd {{w .drw}} {
  catch {wm deiconify [winfo toplevel $w]} ; catch {raise [winfo toplevel $w]}
  for {set k 0} {$k < 100} {incr k} {
    catch {focus -force $w} ; catch {update}
    if {[focus] eq $w} { return 1 }
    after 50
  }
  return [focus]
}
proc ptr {} { event generate .drw <Motion> -warp 1 -x 600 -y 500 ; catch {update} }
# a REAL key, made by the X server; the events it brings are served until `script` answers
# true or the bound is over
# (::w0: the hand, the instances and the sentences said, as they stand when the key is sent)
proc seen {} { return [list [xschem get ui_state] [xschem get instances] [said_count {was not found}]] }
proc realkey {chord {script {expr 0}} {ms 1500}} {
  kbd ; ptr
  set ::w0 [seen]
  set r {} ; catch {exec python3 $::RK $::env(DISPLAY) run k:$chord} r
  set end [expr {[clock milliseconds] + $ms}]
  while {[clock milliseconds] < $end} {
    catch {update}
    if {![catch {uplevel #0 $script} ok] && $ok} break
    after 30
  }
  catch {update} ; after 60 ; catch {update}
  return $r
}
# the Space key as a hand presses it where there is a display and the server's real keys;
# the action the key is bound to, by its command, where there is none
proc space {} {
  if {$::KEYS} {
    realkey space {expr {[seen] ne $::w0}} 1500
  } else {
    xschem add_pin_stubs
  }
}
# a pan the Space key began is ended by a press of the first button
proc pan_end {} {
  if {$::GUI && ([xschem get ui_state] & 512)} {
    event generate .drw <ButtonPress-1> -x 600 -y 500 ; event generate .drw <ButtonRelease-1> -x 600 -y 500 ; catch {update}
  }
}

set KEYS 0
if {$GUI} {
  wm geometry . 1100x800+40+40 ; update
  if {![winfo exists .ciw]} { catch {ciw_create} ; update }
  set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
  set KEYS [string match {real_keys: ok*} $probe]
}

# ── A: what the lookup answers ──
session found
set a {} ; foreach n $EIGHT { lappend a [expr {[ask $n.sym] eq [file join $NEW $n symbol $n.sym]}] }
check "A1-2384 A SESSION THAT HAS ONLY A REGISTRY, STANDING IN A FOLDER OUTSIDE THE TREE: each of the eight files is answered with the file of the registry's library devices (the walk of the start folder finds none of them)" \
  [list $a [llength [find_file_first lab_pin.sym]]] [list {1 1 1 1 1 1 1 1} 0]
session nofile
set a {} ; foreach n $EIGHT { lappend a [ask $n.sym] }
check "A2-2384 THE LIBRARY devices OF THE REGISTRY HOLDS NONE OF THE EIGHT: the answer is empty for each (the place the reference would resolve to is not taken for a file that is not there), and a lookup that names no command says nothing" \
  [list $a [said_count {was not found}]] [list {{} {} {} {} {} {} {} {}} 0]
session nofile cwd2
check "A3-2384 THE SAME, STANDING IN A FOLDER THAT HOLDS ONE OF THE FILES: the walk of the library path is the fall-back, and answers with that file" \
  [list [ask lab_show.sym] [ask lab_pin.sym]] [list [file join $O cwd2 walk lab_show.sym] {}]
session other cwd2
check "A4-2384 A REGISTRY THAT DEFINES NO LIBRARY devices: the walk answers, as before" \
  [list [ask lab_show.sym] [ask lab_pin.sym]] [list [file join $O cwd2 walk lab_show.sym] {}]
set n0 [said_count {was not found}]
set a7 [ask lab_pin.sym {A probe}]
check "A7-2384 THE SAME SESSION, A LOOKUP THAT NAMES ITS COMMAND, THE FILE FOUND NOWHERE: the sentence says that no library.defs file defines a library devices, and names the two settings in the order that suits it" \
  [list $a7 [expr {[said_count {was not found}] - $n0}] \
        [said_count "A probe: nothing was placed. The symbol file 'lab_pin.sym' was not found: no library.defs file defines a library 'devices', and no folder of the library path holds it. Add the folder that holds lab_pin.sym to XSCHEM_LIBRARY_PATH, or define the library 'devices' in a library.defs file that XSCHEM_LIBRARY_DEFS names, then do it again."]] \
  {{} 1 1}
session {nofile found}
set a1 [ask lab_pin.sym]
session {found nofile}
check "A5-2384 TWO library.defs FILES DEFINE devices: the library the registry itself keeps (the file named later) is the one asked, in either order" \
  [list $a1 [ask lab_pin.sym]] [list [file join $NEW lab_pin symbol lab_pin.sym] {}]
session stock
set a {} ; foreach n $EIGHT { lappend a [expr {[ask $n.sym] eq [find_file_first $n.sym] && [ask $n.sym] ne {}}] }
check "A6-2384 A SESSION WITH A LIBRARY PATH AND NO library.defs: each of the eight is answered exactly as the walk answers it" \
  [list $a [expr {[have own_symbol_library] ? [own_symbol_library] : {no proc}}]] [list {1 1 1 1 1 1 1 1} {}]

# ── B: the stubs in a session that has only a registry ──
set how [expr {$KEYS ? {a REAL Space key} : {the key's command (no display, or no real keys on it)}}]
if {!$KEYS} { puts "skip: the REAL Space and Escape keys of rows B1-2384, C1-2384, C4-2384, D1-2384 to D4-2384 and E1-2384 (they need a display, python3 and the X server's XTEST): the rows run with the key's command in their place" }
session found
fresh
xschem select instance R1
set l0 [expr {$LOG ne {} ? [log_lines {xschem add_pin_stubs*}] : 0}]
space
set b [list [xschem get instances] [xschem get wires] [expr {([xschem get ui_state] & 512) != 0}] [lrange [refs] 2 end]]
pan_end
check "B1-2384 $how, AN INSTANCE WITH TWO OPEN PINS SELECTED, THE REGISTRY-ONLY SESSION: two stubs are made, nothing pans, and each label is an instance of the registry's devices/lab_pin" \
  $b [list 4 3 0 {devices/lab_pin devices/lab_pin}]
if {$LOG ne {}} {
  check "B2-2384 THE SESSION LOG holds the line of the stubs that were made" [expr {[log_lines {xschem add_pin_stubs*}] - $l0}] 1
} else {
  puts "skip: B2-2384 C3-2384 C6-2384 E3-2384 the rows that read the session log (this arm has none: run with --logdir)"
}
check "B3-2384 THE SAVED TEXT of that sheet (written into the suite's folder) names the labels as the registry does: devices/lab_pin" \
  [lsort -unique [saved_refs]] {devices/lab_pin devices/res.sym}

# ── C: the file in no library ──
session nofile
fresh
xschem select instance R1
set s0 [state] ; set o0 [list [xschem get xorigin] [xschem get yorigin]]
set l0 [expr {$LOG ne {} ? [rfile $LOG] : {}}]
set n0 [said_count {The symbol file 'lab_pin.sym' was not found}]
space
set c1 [list [expr {[state] eq $s0}] [expr {([xschem get ui_state] & 512) != 0}] [expr {[list [xschem get xorigin] [xschem get yorigin]] eq $o0}]]
pan_end
check "C1-2384 $how, THE LABEL'S SYMBOL IN NO LIBRARY: nothing is changed (the instances, the wires, the selection, the hand, the unsaved mark), and no pan starts" \
  $c1 {1 0 1}
check "C2-2384 THE SENTENCE IS SAID, ONCE, in the Command window (on stderr where there is none) and short on the status line: it names the command, the file, that nothing was placed, the library devices of the registry and the two settings" \
  [list [expr {[said_count {The symbol file 'lab_pin.sym' was not found}] - $n0}] \
        [said_count "Add pin stubs + labels: nothing was placed. The symbol file 'lab_pin.sym' was not found: the library 'devices' of the library registry ([file join $O libs devices]) does not hold it"] \
        [expr {[said_count {XSCHEM_LIBRARY_PATH}] > 0 && [said_count {DEFINE devices}] > 0}] \
        [status_says {Not done: add the folder of 'lab_pin.sym' to XSCHEM_LIBRARY_PATH, or DEFINE devices in library.defs (Add pin stubs + labels)}]] \
  {1 1 1 1}
if {$LOG ne {}} {
  set gained [string range [rfile $LOG] [string length $l0] end]
  set live {} ; foreach l [split $gained \n] { if {$l ne {} && [string index $l 0] ne {#}} { lappend live $l } }
  check "C3-2384 THE SESSION LOG holds no live line of the stubs that were not made" $live {}
}
xschem undo ; catch {update}
check "C4-2384 NO UNDO STEP WAS PUSHED: an undo after it changes nothing" [list [xschem get instances] [xschem get wires]] {2 1}
# the command by a script: its answer is what it was, the sentence is said
fresh
xschem select instance R1
set s0 [state] ; set n0 [said_count {The symbol file 'lab_pin.sym' was not found}]
set l0 [expr {$LOG ne {} ? [rfile $LOG] : {}}]
# (another line has come into the Command window since the sentence was last said, and the
# status line reads something else)
catch {ciw_echo {a line of something else}} ; catch {xschem statusmsg { }}
set rc [catch {xschem add_pin_stubs} res]
check "C5-2384 xschem add_pin_stubs BY A SCRIPT, THE SYMBOL IN NO LIBRARY: its answer is what it was (no error, an empty result), nothing is changed, the sentence is said again, in both places" \
  [list $rc $res [expr {[state] eq $s0}] [expr {[said_count {The symbol file 'lab_pin.sym' was not found}] - $n0}] [status_says {Not done: add the folder of 'lab_pin.sym'}]] {0 {} 1 1 1}
if {$LOG ne {}} {
  set gained [string range [rfile $LOG] [string length $l0] end]
  set live {} ; foreach l [split $gained \n] { if {$l ne {} && [string index $l 0] ne {#}} { lappend live $l } }
  check "C6-2384 THE SESSION LOG holds no live line of that command" $live {}
}
# the same command typed in the Command window, and picked in the Symbol menu
if {$LOG ne {} && $GUI} {
  proc live_gained {l0} {
    set live {} ; set comments {}
    foreach l [split [string range [rfile $::LOG] [string length $l0] end] \n] {
      if {$l eq {}} continue
      if {[string index $l 0] eq {#}} { lappend comments $l } else { lappend live $l }
    }
    return [list $live $comments]
  }
  fresh ; xschem select instance R1
  set l0 [rfile $LOG] ; set s0 [state]
  .ciw.c.e delete 1.0 end ; .ciw.c.e insert end {xschem add_pin_stubs} ; set n [llength $::ciw_history]
  ciw_exec ; catch {update}
  lassign [live_gained $l0] live comments
  check "C9-2384 THE COMMAND TYPED IN THE COMMAND WINDOW, THE SYMBOL IN NO LIBRARY: nothing is changed and the typed line is no live line of the session log: it is there as a comment" \
    [list [expr {[state] eq $s0}] $live [expr {[lsearch -glob $comments {*xschem add_pin_stubs*}] >= 0}]] {1 {} 1}
  fresh ; xschem select instance R1
  set l0 [rfile $LOG] ; set s0 [state]
  catch {.menubar.sym invoke {Add pin stubs + labels}} ; catch {update}
  lassign [live_gained $l0] live comments
  check "C10-2384 Symbol > Add pin stubs + labels, THE SYMBOL IN NO LIBRARY: nothing is changed, and the entry leaves the comment of a door that did nothing in the session log, no live line" \
    [list [expr {[state] eq $s0}] $live $comments] [list 1 {} [list {# declined: xschem add_pin_stubs}]]
  fresh ; xschem select instance R1
  set l0 [rfile $LOG] ; set s0 [state]
  catch {.menubar.simulation.graph invoke {Add waveform reload launcher}} ; catch {update}
  lassign [live_gained $l0] live comments
  check "C11-2384 Simulation > Graphs > Add waveform reload launcher, THE SYMBOL IN NO LIBRARY: nothing is changed, the comment of a door that did nothing, no live line" \
    [list [expr {[state] eq $s0}] $live $comments] [list 1 {} [list {# declined: place_reload_launcher}]]
  fresh ; xschem select instance R1
  set l0 [rfile $LOG] ; set s0 [state]
  .ciw.c.e delete 1.0 end ; .ciw.c.e insert end {xschem net_label 0}
  ciw_exec ; catch {update}
  lassign [live_gained $l0] live comments
  check "C12-2384 xschem net_label 0 TYPED IN THE COMMAND WINDOW, THE SYMBOL IN NO LIBRARY: nothing is changed, and the typed line is no live line of the session log: it is there as a comment" \
    [list [expr {[state] eq $s0}] $live [expr {[lsearch -glob $comments {*xschem net_label 0*}] >= 0}]] {1 {} 1}
} else {
  puts "skip: C9-2384 C10-2384 C11-2384 C12-2384 what the session log holds of the command typed in the Command window and of the menu's entries (the session log and a display are needed: run with --logdir)"
}
# the two cures the sentence names, followed in the state the refusal leaves
uplevel #0 [list set XSCHEM_LIBRARY_PATH [file join $repo xschem_library devices]]
space
set c7 [list [xschem get instances] [xschem get wires]]
pan_end
check "C7-2384 THE CURE THE SENTENCE NAMES FIRST, FOLLOWED AS WRITTEN: the folder that holds lab_pin.sym is added to XSCHEM_LIBRARY_PATH, and the same press makes the stubs" $c7 {4 3}
session nofile
fresh
xschem select instance R1
wfile [file join $O reg nofile.defs] "DEFINE devices $NEW"
space
set c8 [list [xschem get instances] [xschem get wires] [lrange [refs] 2 end]]
pan_end
wfile [file join $O reg nofile.defs] "DEFINE devices [file join $O libs devices]"
check "C8-2384 THE OTHER CURE: the line DEFINE devices of the library.defs file names the library that holds the file, and the same press makes the stubs, saved as devices/lab_pin" \
  $c8 [list 4 3 {devices/lab_pin devices/lab_pin}]

# ── D: the Space key where it makes no stubs for another reason ──
if {$KEYS} {
  session nofile
  fresh
  set n0 [said_count {was not found}]
  xschem unselect_all
  realkey space {expr {[xschem get ui_state] & 512}} 800
  set d1 [list [expr {([xschem get ui_state] & 512) != 0}] [xschem get instances]]
  pan_end
  check "D1-2384 A REAL Space WITH NOTHING SELECTED (the symbol in no library): a pan starts, as before" $d1 {1 2}
  xschem unselect_all ; xschem select wire 0
  realkey space {expr {[xschem get ui_state] & 512}} 800
  set d2 [list [expr {([xschem get ui_state] & 512) != 0}] [xschem get instances] [xschem get wires]]
  pan_end
  check "D2-2384 A REAL Space WITH ONLY A WIRE SELECTED (nothing to stub): a pan starts, as before" $d2 {1 2 1}
  xschem unselect_all ; xschem select instance R1
  xschem set readonly 1
  realkey space {expr {[xschem get ui_state] & 512}} 800
  set d3 [list [expr {([xschem get ui_state] & 512) != 0}] [xschem get instances]]
  pan_end
  xschem set readonly 0
  check "D3-2384 A REAL Space IN A READ-ONLY VIEW, AN INSTANCE SELECTED: a pan starts, as before" $d3 {1 2}
  xschem unselect_all ; xschem select instance R1
  realkey m {expr {[xschem get ui_state] & 32}} 800
  set d4 [expr {([xschem get ui_state] & 32) != 0}]
  realkey space {expr 0} 500
  lappend d4 [expr {([xschem get ui_state] & 32) != 0}] [expr {([xschem get ui_state] & 512) != 0}] [xschem get instances] [xschem get wires]
  xschem abort_operation
  check "D4-2384 A REAL Space WITH A MOVE UNDER WAY (begun by a real m): the key is the move's (its corner mode), the move stays in hand, nothing pans and no stub is made, as before" $d4 {1 1 0 2 1}
  check "D5-2384 NONE OF THE FOUR SAID THE SENTENCE: the symbol is asked only where there are stubs to make" [expr {[said_count {was not found}] - $n0}] 0
} else {
  puts "skip: D1-2384 D2-2384 D3-2384 D4-2384 D5-2384 what a REAL Space key does where it makes no stubs for another reason (a display, python3 and the X server's XTEST are needed)"
}

# ── E: Symbol > `Place net wire label` with an instance selected ──
# the entry by a real pointer where the display and the server's real keys allow: a press on
# `Symbol` in the window's menu bar, then a press on the entry of the menu that comes up
proc bar_of {top} {
  set o {}
  foreach c [winfo children $top] { if {[winfo class $c] eq {Menu} && [$c cget -type] eq {menubar}} { set o $c } }
  return $o
}
proc posted_under {mb} {
  foreach c [winfo children $mb] { if {[winfo class $c] eq {Menu} && [winfo ismapped $c]} { return $c } }
  return {}
}
proc pick_real {casc label} {
  set mb [bar_of .] ; if {$mb eq {}} { return {no bar} }
  set ci -1 ; set n [$mb index end]
  for {set i 0} {$i <= $n} {incr i} { if {[$mb type $i] eq {cascade} && [string trim [$mb entrycget $i -label]] eq $casc} { set ci $i } }
  if {$ci < 0} { return {no cascade} }
  set x [expr {[winfo rootx $mb] + [$mb xposition $ci] + 12}] ; set y [expr {[winfo rooty $mb] + [winfo height $mb]/2}]
  catch {exec python3 $::RK $::env(DISPLAY) run m:$x,$y w:80 b:1}
  set m {}
  for {set k 0} {$k < 40 && $m eq {}} {incr k} { catch {update} ; set m [posted_under $mb] ; if {$m eq {}} { after 50 } }
  if {$m eq {}} { return {no menu} }
  set ei -1 ; set n [$m index end]
  for {set i 0} {$i <= $n} {incr i} { if {[$m type $i] eq {command} && [string trim [$m entrycget $i -label]] eq $label} { set ei $i } }
  if {$ei < 0} { catch {tk::MenuUnpost {}} ; catch {update} ; return {no entry} }
  set ex [expr {[winfo rootx $m] + 40}] ; set ey [expr {[winfo rooty $m] + [$m yposition $ei] + 8}]
  catch {exec python3 $::RK $::env(DISPLAY) run m:$ex,$ey w:120 b:1}
  for {set k 0} {$k < 40 && [posted_under $mb] ne {}} {incr k} { catch {update} ; after 50 }
  catch {update}
  if {[posted_under $mb] ne {}} { catch {tk::MenuUnpost {}} ; catch {update} ; return {menu stayed} }
  return click
}
proc label_road {} {
  fresh
  xschem select instance R2
  set s0 [state]
  set ::road_log0 [expr {$::LOG ne {} ? [rfile $::LOG] : {}}]
  if {$::KEYS} {
    kbd ; ptr
    set how [pick_real {Symbol} {Place net wire label}]
    if {$how ne {click}} { catch {.menubar.sym invoke {Place net wire label}} ; catch {update} }
  } elseif {$::GUI} {
    set how invoke ; catch {.menubar.sym invoke {Place net wire label}} ; catch {update}
  } else {
    set how call ; catch {xschem net_label 0}
  }
  set same [expr {[state] eq $s0}]
  set hand [expr {([xschem get ui_state] & 32) != 0}]
  # (the Escape key by its own command where no real key can be sent)
  if {$::KEYS} { realkey Escape {expr {([xschem get ui_state] & 32) == 0}} 800 } else { xschem escape }
  catch {update}
  return [list $how $same $hand [xschem get instances] [lsort [xschem selected_set]]]
}
session nofile
set n0 [said_count {The symbol file 'lab_wire.sym' was not found}]
set n1 [said_count {Place net wire label: nothing was placed.}]
set e [label_road]
note "note: E1-2384 the entry Symbol > Place net wire label was reached by: [lindex $e 0] (click: a real press on Symbol in the menu bar and a real press on the entry)"
check "E1-2384 Symbol > Place net wire label WITH AN INSTANCE SELECTED, THE LABEL'S SYMBOL IN NO LIBRARY: the instance stands, selected as it was, nothing is in hand, and Escape after it deletes nothing (it rode the pointer, and Escape deleted it)" \
  [lrange $e 1 end] {1 0 2 R2}
check "E2-2384 THE SENTENCE of that entry is said once and names the file lab_wire.sym; the status line carries its short form" \
  [list [expr {[said_count {The symbol file 'lab_wire.sym' was not found}] - $n0}] [expr {[said_count {Place net wire label: nothing was placed.}] - $n1}] \
        [status_says {Not done: add the folder of 'lab_wire.sym'}]] {1 1 1}
if {$LOG ne {}} {
  set gained [string range [rfile $LOG] [string length $::road_log0] end]
  set live {} ; set comments {}
  foreach l [split $gained \n] {
    if {$l eq {} || [string match {xschem abort_operation*} $l] || [string match {xschem escape*} $l]} continue
    if {[string index $l 0] eq {#}} { lappend comments $l } else { lappend live $l }
  }
  check "E3-2384 THE SESSION LOG holds no live line of a placement that was not made (and none of a move or of a delete): the entry leaves the comment of a door that did nothing" \
    [list $live $comments] [list {} [list {# declined: xschem net_label 0}]]
}
# the siblings: the three other labels and ports of the same command, and what places nothing
# for another reason, with something selected: nothing is taken in hand
set e4 {}
foreach t {1 2 3 7} {
  fresh ; xschem select instance R2 ; set s0 [state]
  catch {xschem net_label $t}
  lappend e4 [expr {[state] eq $s0}]
  catch {xschem abort_operation}
}
check "E4-2384 THE SIBLINGS, AN INSTANCE SELECTED, THE SYMBOL IN NO LIBRARY: the pin label, the input port, the output port, and a type that names no label take nothing in hand and change nothing" $e4 {1 1 1 1}
session found
fresh [file join $O cwd blk.sym]
xschem select_all ; set s0 [state]
catch {xschem net_label 0}
set e5 [expr {[state] eq $s0}]
catch {xschem abort_operation}
check "E5-2384 THE SAME ROOT IN A SYMBOL VIEW (an instance cannot be placed there), the symbol found: what is selected is not taken in hand" $e5 1
# with the symbol found the entry is what it was
set e [label_road]
check "E6-2384 THE SAME ENTRY WITH THE SYMBOL FOUND THROUGH THE REGISTRY: the label rides the pointer, the instance that was selected is let go, and Escape takes the label away" \
  [lrange $e 1 end] {0 1 2 {}}
fresh ; xschem select instance R2
catch {xschem net_label 0}
set e7 [list [xschem get instances] [lindex [refs] end] [expr {([xschem get ui_state] & 32) != 0}]]
catch {xschem abort_operation}
check "E7-2384 THE LABEL IN HAND is an instance of the registry's devices/lab_wire" $e7 {3 devices/lab_wire 1}

# ── F: the other commands that place one of these symbols ──
proc place_try {cmd} {
  fresh ; xschem select instance R1 ; set s0 [state]
  catch {uplevel #0 $cmd}
  set r [list [expr {[state] eq $s0}] [xschem get instances] [lindex [refs] end]]
  catch {xschem abort_operation}
  return $r
}
set ::label_new_name NETX ; set ::label_new_vjust 0 ; set ::pin_new_name PINX ; set ::pin_new_dir in
session found
set f1 [list [place_try {xschem add_wire_label -place}] [place_try {xschem add_sch_pin -place}] [place_try {xschem net_label 1}] \
             [place_try {xschem net_label 2}] [place_try {xschem net_label 3}] [place_try {place_reload_launcher}]]
check "F1-2384 THE REGISTRY-ONLY SESSION, BY THE COMMANDS OF THE Add Wire Label FORM, THE Add Pin FORM, THE PIN LABEL, THE TWO PORTS AND THE RELOAD LAUNCHER: each has its symbol in hand, an instance of the registry's library devices" \
  $f1 {{0 3 devices/lab_pin} {0 3 devices/ipin} {0 3 devices/lab_pin} {0 3 devices/ipin} {0 3 devices/opin} {0 3 devices/launcher}}
set ::pin_new_dir out ; set f1b [place_try {xschem add_sch_pin -place}]
set ::pin_new_dir inout ; lappend f1b {*}[place_try {xschem add_sch_pin -place}]
set ::pin_new_dir in
check "F2-2384 THE Add Pin FORM'S OTHER TWO DIRECTIONS: devices/opin and devices/iopin" $f1b {0 3 devices/opin 0 3 devices/iopin}
fresh ; xschem select instance R1
catch {xschem attach_labels}
check "F3-2384 Attach net labels to component instance, THE REGISTRY-ONLY SESSION: a label on each of the two pins, an instance of devices/lab_pin" \
  [list [xschem get instances] [lsort -unique [lrange [refs] 2 end]]] {4 devices/lab_pin}
fresh $SHEET2 ; xschem select instance x1
own_rm [file join $O cwd blk.sch]
catch {xschem make_sch}
set made [expr {[file exists [file join $O cwd blk.sch]] ? [rfile [file join $O cwd blk.sch]] : {}}]
set f4 {} ; foreach l [split $made \n] { if {[regexp {^C \{([^\}]*)\}} $l -> r]} { lappend f4 $r } }
own_rm [file join $O cwd blk.sch]
check "F4-2384 Make schematic from symbol, THE REGISTRY-ONLY SESSION: the schematic it writes (in the suite's folder) names its pins as the registry does" $f4 {devices/ipin devices/opin}
check "F5-2384 pin_label, the label of the reroute helpers: devices/lab_pin" [expr {[have pin_label] ? [pin_label] : {no proc}}] devices/lab_pin
# the two helpers that write a list of nets as pins or as labels: the file they write
set conf0 $::USER_CONF_DIR ; set ::USER_CONF_DIR [file join $O conf]
wfile [file join $O cwd nets.txt] "NETA   ipin\nNETZ   opin"
set ::filetmp [file join $O cwd nets.txt]
fresh
catch {create_pins} ; catch {xschem abort_operation}
set f6 {} ; catch { foreach l [split [rfile [file join $O conf .clipboard.sch]] \n] { if {[regexp {^C \{([^\}]*)\}} $l -> r]} { lappend f6 $r } } }
own_rm [file join $O conf .clipboard.sch]
fresh
catch {add_lab_no_prefix} ; catch {xschem abort_operation}
catch { foreach l [split [rfile [file join $O conf .clipboard.sch]] \n] { if {[regexp {^C \{([^\}]*)\}} $l -> r]} { lappend f6 $r } } }
own_rm [file join $O conf .clipboard.sch]
check "F6-2384 Create pins from highlight nets and Create labels from highlight nets (their procs, by a call): the pins and labels they write are named through the registry's library devices" \
  $f6 {devices/ipin.sym devices/opin.sym devices/lab_pin.sym devices/lab_pin.sym}
# the same commands with the symbol in no library: nothing changes, one sentence each
session nofile
set f7 {}
foreach {cmd file} {{xschem add_wire_label -place} lab_pin {xschem add_sch_pin -place} ipin {xschem net_label 1} lab_pin
                    {xschem net_label 2} ipin {xschem net_label 3} opin {place_reload_launcher} launcher} {
  set n0 [said_count "The symbol file '$file.sym' was not found"]
  set r [place_try $cmd]
  lappend f7 [list [lindex $r 0] [lindex $r 1] [expr {[said_count "The symbol file '$file.sym' was not found"] - $n0}]]
}
check "F7-2384 THE SAME SIX COMMANDS, THE SYMBOL IN NO LIBRARY, AN INSTANCE SELECTED: nothing is changed (the selection stays, nothing is in hand, no undo step), and each says its sentence once" \
  $f7 {{1 2 1} {1 2 1} {1 2 1} {1 2 1} {1 2 1} {1 2 1}}
fresh ; xschem select instance R1 ; set s0 [state]
set n0 [said_count {was not found}]
catch {xschem attach_labels}
set f8 [list [expr {[state] eq $s0}] [expr {[said_count {was not found}] - $n0}] [said_count {Attach net labels to component instance: nothing was placed.}]]
check "F8-2384 Attach net labels to component instance, THE SYMBOLS IN NO LIBRARY: nothing is attached and ONE sentence is said for the three labels it needs" $f8 {1 1 1}
fresh $SHEET2 ; xschem select instance x1
set n0 [said_count {was not found}]
catch {xschem make_sch}
set f9 [list [file exists [file join $O cwd blk.sch]] [expr {[said_count {was not found}] - $n0}] [said_count {Make schematic from symbol: no schematic was written.}]]
own_rm [file join $O cwd blk.sch]
check "F9-2384 Make schematic from symbol, THE PINS IN NO LIBRARY: no schematic is written and ONE sentence is said for the four pins it needs" $f9 {0 1 1}
fresh
set n0 [said_count {was not found}]
catch {create_pins} ; set h1 [expr {[xschem get ui_state] & ~8}] ; catch {xschem abort_operation}
catch {add_lab_no_prefix} ; set h2 [expr {[xschem get ui_state] & ~8}] ; catch {xschem abort_operation}
catch {add_lab_prefix} ; set h3 [expr {[xschem get ui_state] & ~8}] ; catch {xschem abort_operation}
check "F10-2384 THE THREE LIST HELPERS, THE SYMBOL IN NO LIBRARY: no file is written, nothing is in hand, one sentence each" \
  [list [file exists [file join $O conf .clipboard.sch]] $h1 $h2 $h3 [expr {[said_count {was not found}] - $n0}]] {0 0 0 0 3}
set ::USER_CONF_DIR $conf0
# a form that places its symbol anew at every key writes the line once
if {$GUI} {
  fresh
  set n0 [said_count {Add Wire Label: nothing was placed.}]
  foreach nm {N NE NET} { set ::label_new_name $nm ; catch {xschem add_wire_label -place} }
  check "F11-2384 THREE PLACEMENTS OF THE Add Wire Label FORM IN A ROW (a key each), THE SYMBOL IN NO LIBRARY: the Command window gains the sentence once" \
    [expr {[said_count {Add Wire Label: nothing was placed.}] - $n0}] 1
} else {
  puts "skip: F11-2384 the sentence of a form's repeated placement is written once into the Command window (no display: no Command window)"
}
set ::persistent_command 1
set f12 [place_try {xschem net_label 0}]
set ::persistent_command 0
check "F12-2384 WITH persistent_command ON, THE SYMBOL IN NO LIBRARY: the same, nothing is changed" [lrange $f12 0 1] {1 2}

# ── G: a session with a library path and no library.defs ──
session stock
set WALK [rel_sym_path [find_file_first lab_pin.sym]]
fresh
xschem select instance R1
set n0 [said_count {was not found}]
space
set g1 [list [xschem get instances] [xschem get wires] [expr {([xschem get ui_state] & 512) != 0}] [lrange [refs] 2 end]]
pan_end
check "G1-2384 $how IN THE STOCK SESSION: two stubs, and each label is named as the walk of the library path names it" $g1 [list 4 3 0 [list $WALK $WALK]]
check "G2-2384 THE SAVED TEXT of the stock session names the labels as the walk does, and nothing was said" \
  [list [lsort -unique [saved_refs]] [expr {[said_count {was not found}] - $n0}]] [list [lsort -unique [list $WALK devices/res.sym]] 0]
set g3 [list [place_try {xschem net_label 0}] [place_try {xschem net_label 1}] [place_try {xschem net_label 2}] [place_try {xschem net_label 3}] \
             [place_try {xschem add_wire_label -place}] [place_try {xschem add_sch_pin -place}]]
set ex {} ; foreach n {lab_wire lab_pin ipin opin lab_pin ipin} { lappend ex [list 0 3 [rel_sym_path [find_file_first $n.sym]]] }
check "G3-2384 THE STOCK SESSION'S LABELS, PORTS AND FORMS: each has its symbol in hand, named as the walk names it" $g3 $ex
set ::persistent_command 1
set g4 [place_try {xschem net_label 0}]
set ::persistent_command 0
check "G4-2384 THE STOCK SESSION WITH persistent_command ON: the wire label is in hand as before" $g4 [list 0 3 [rel_sym_path [find_file_first lab_wire.sym]]]

# ── M: the lookup with one part taken out ──
proc stubs_made {mode} {
  session $mode ; fresh ; xschem select instance R1 ; set s0 [state]
  set n0 [said_count {was not found}]
  catch {xschem add_pin_stubs}
  return [list [xschem get instances] [expr {[state] eq $s0}] [expr {[said_count {was not found}] - $n0}]]
}
if {[have own_symbol_path] && [have own_symbol_library] && [have own_symbol_missing_say]} {
  set good [list [stubs_made found] [stubs_made nofile]]
  check "M0-2384 THE TWO ROADS THE MUTANTS ARE READ ON, WITH THE LOOKUP WHOLE: stubs in the registry-only session; nothing and one sentence with the file in no library" $good {{4 0 0} {2 1 1}}
  set body [info body own_symbol_library] ; set args_ [info args own_symbol_library]
  proc own_symbol_library {} { return {} }
  set m1 [stubs_made found]
  proc own_symbol_library $args_ $body
  check "M1-2384 MUTANT, THE REGISTRY NOT ASKED: the registry-only session makes no stubs (the row B1's reason)" [lrange $m1 0 0] 2
  set body [info body own_symbol_path]
  set mut [string map [list {[file isfile $r]} {1}] $body]
  proc own_symbol_path {name {what {}} {done {nothing was placed}}} $mut
  set m2 [stubs_made nofile]
  proc own_symbol_path {name {what {}} {done {nothing was placed}}} $body
  check "M2-2384 MUTANT, THE FILE'S BEING THERE NOT CHECKED: with the file in no library the sheet is changed and nothing is said (the rows A2 and C1's reason)" \
    [list [expr {$mut ne $body}] [expr {[lindex $m2 1] == 0}] [lindex $m2 2]] {1 1 0}
  set body [info body own_symbol_missing_say] ; set args_ {name what lib {done {nothing was placed}}}
  proc own_symbol_missing_say {args} { return }
  set m3 [stubs_made nofile]
  proc own_symbol_missing_say $args_ $body
  check "M3-2384 MUTANT, THE SENTENCE DROPPED: nothing is said (the rows C2, E2 and F7's reason)" [lindex $m3 2] 0
  check "M4-2384 THE LOOKUP PUT BACK: the two roads are as they were" [list [stubs_made found] [stubs_made nofile]] $good
} else {
  check "M0-2384 the three procs of the lookup are there" [list [have own_symbol_path] [have own_symbol_library] [have own_symbol_missing_say]] {1 1 1}
}

# ── T: the limit that stays ──
# `trace_set_vars` compares the name of the variable as the writer spelled it. This row
# states what that gives today, so that a change of it shows here.
session stock
set p0 $::pathlist
set ::XSCHEM_LIBRARY_PATH [file join $O cwd2]
set t1 [expr {$::pathlist eq $p0}]
uplevel #0 [list set XSCHEM_LIBRARY_PATH [file join $O cwd2]]
set t2 $::pathlist
session stock
check "T1-2384 THE LIMIT THAT STAYS: a library path written with its qualified name (::XSCHEM_LIBRARY_PATH) leaves the folders of the walk as they were; written with the plain name at the top level it sets them" \
  [list $t1 $t2 [expr {$::pathlist eq $p0}]] [list 1 [list [file join $O cwd2]] 1]

# ── Z ──
check "Z1-2384 NO BOX OF THE PRODUCT came up on any road of this suite (where a symbol is found nowhere the sentence is said, in place of a box that names no file and no cure)" $::boxes {}

session stock
t_finish
