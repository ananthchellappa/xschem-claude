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
##    no live line of the session log at any door (the comment of a door that did nothing);
##    the cure each wording of the sentence names first is followed
## D  what the Space key does where it makes no stubs for another reason: as before
## E  Symbol > `Place net wire label` with an instance selected, by a real pointer
## F  the other commands that place one of these symbols
## G  a session with a library path and no library.defs: as before
## P  a verb answers for itself: a sentence of another command said in its form's wait
## L  a typed line of several commands that holds a list door: the others stay live
## K  a library `devices` whose file has no name of its library: never worse than the walk;
##    a library of cell folders wins over a copy the walk finds
## R  the session log of a session that found no symbol, given again where it is found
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
  catch {own_rm [file join $::O cwd]} ; catch {own_rm [file join $::O cwd2]} ; catch {own_rm [file join $::O cwd3]} ; catch {own_rm [file join $::O reg]}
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
# a library `devices` that is a FLAT folder (<folder>/<cell>.sym) outside the library path
set FLAT [file join $O libs flat]
file mkdir $FLAT
foreach n {lab_pin lab_show res} { file copy -force [file join $repo xschem_library devices $n.sym] [file join $FLAT $n.sym] }
wfile [file join $O reg flat.defs] "DEFINE devices $FLAT"
# two libraries `devices` of cell folders: `labels` holds the resistor and the three labels
# and no pin; `noshow` lacks the label lab_show alone
foreach {reg cells} {labels {res lab_pin lab_wire lab_show} noshow {res lab_pin lab_wire}} {
  foreach n $cells {
    file mkdir [file join $O libs $reg $n symbol]
    file copy -force [file join $NEW $n symbol $n.sym] [file join $O libs $reg $n symbol $n.sym]
  }
  wfile [file join $O reg $reg.defs] "DEFINE devices [file join $O libs $reg]"
}
# a third start folder: the walk finds a copy of lab_pin.sym there
file mkdir [file join $O cwd3 walk]
file copy -force [file join $repo xschem_library devices lab_pin.sym] [file join $O cwd3 walk lab_pin.sym]
# a sheet whose resistors come from the library `parts` (for a registry with no `devices`)
set SHEET3 [file join $O cwd sheet3.sch]
wfile $SHEET3 "$head\nC {parts/res.sym} 100 -70 0 0 {name=R1 value=1k}\nC {parts/res.sym} 300 -70 0 0 {name=R2 value=1k}\nN 500 -100 600 -100 {lab=W}"
# a sheet with a resistor and the suite's own block (for the session that is given again)
set SHEET4 [file join $O cwd sheet4.sch]
wfile $SHEET4 "$head\nC {devices/res.sym} 100 -70 0 0 {name=R1 value=1k}\nC {$BLK} 300 -200 0 0 {name=x1}\nN 500 -100 600 -100 {lab=W}"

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
# a session that has the stock library path AND a registry (what a configuration file that
# names a library.defs file and nothing else makes), standing in a folder outside the tree
proc session_both {defs {cwd cwd}} {
  global O stock
  catch {xschem abort_operation}
  cd [file join $O $cwd]
  set ::library_registry_defs_only 0
  set ::XSCHEM_LIBRARY_DEFS [file join $O reg $defs.defs]
  uplevel #0 [list set XSCHEM_LIBRARY_PATH $stock(path)]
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
check "C2-2384 THE SENTENCE IS SAID, ONCE, in the Command window (on stderr where there is none) and short on the status line: it names the command, the file, that nothing was placed, the library devices of the registry, and two ways out, first the one that takes nothing away (the folder on the library path), then the cell put into that library; it does not tell a registry that has a library devices to point it elsewhere" \
  [list [expr {[said_count {The symbol file 'lab_pin.sym' was not found}] - $n0}] \
        [said_count "Add pin stubs + labels: nothing was placed. The symbol file 'lab_pin.sym' was not found: the library 'devices' of the library registry ([file join $O libs devices]) does not hold it, and neither does a folder of the library path. Add the folder that holds lab_pin.sym to XSCHEM_LIBRARY_PATH, or put the cell 'lab_pin' into that library, then do it again."] \
        [said_count {Make the line DEFINE devices}] \
        [status_says {Not done (Add pin stubs + labels): add the folder of 'lab_pin.sym' to XSCHEM_LIBRARY_PATH, or the cell to the library devices}]] \
  {1 1 0 1}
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
  [list $rc $res [expr {[state] eq $s0}] [expr {[said_count {The symbol file 'lab_pin.sym' was not found}] - $n0}] [status_says {Not done (Add pin stubs + labels): add the folder of 'lab_pin.sym'}]] {0 {} 1 1 1}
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
  # EVERY DOOR. A line typed in the Command window, or the menu's entry, with R1 selected:
  # whether anything changed, the live lines the log gained, and its comments (the Command
  # window writes a typed line's result as a comment of its own, `#= ...`, which is left out)
  proc typed2384 {line} { .ciw.c.e delete 1.0 end ; .ciw.c.e insert end $line ; ciw_exec ; catch {update} }
  proc entry2384 {menu label} { catch {$menu invoke $label} ; catch {update} }
  proc door2384 {script} {
    catch {xschem abort_operation} ; xschem unselect_all ; xschem select instance R1 ; catch {update}
    set l0 [rfile $::LOG] ; set s0 [state]
    uplevel #0 $script
    lassign [live_gained $l0] live comments
    set c {} ; foreach l $comments { if {![string match {#=*} $l]} { lappend c $l } }
    return [list [expr {[state] eq $s0}] $live $c]
  }
  fresh
  # (a net is highlighted: the three list entries have a list to write)
  xschem unselect_all ; xschem select wire 0 ; xschem hilight ; xschem unselect_all ; catch {update}
  set ::pin_new_name PINX ; set ::pin_new_dir in ; set ::label_new_name NETX ; set ::label_new_vjust 0
  set c13 {} ; set x13 {}
  foreach {script line} {
    {typed2384 {xschem attach_labels}}                                            {xschem attach_labels}
    {entry2384 .menubar.sym {Attach net labels to component instance}}            {xschem attach_labels}
    {typed2384 {xschem make_sch}}                                                 {xschem make_sch}
    {entry2384 .menubar.sym {Make schematic from symbol}}                         {xschem make_sch}
    {typed2384 {xschem print_hilight_net 0}}                                      {xschem print_hilight_net 0}
    {entry2384 .menubar.sym.list {Create pins from highlight nets}}               {xschem print_hilight_net 0}
    {entry2384 .menubar.sym.list {Create labels from highlight nets}}             {xschem print_hilight_net 4}
    {entry2384 .menubar.sym.list {Create labels from highlight nets with 'i' prefix}} {xschem print_hilight_net 2}
    {typed2384 {xschem show_unconnected_pins}}                                    {xschem show_unconnected_pins}
    {entry2384 .menubar.hilight {Show labels on unconnected instance pins}}       {xschem show_unconnected_pins}
    {typed2384 {xschem add_sch_pin -place}}                                       {xschem add_sch_pin -place}
    {typed2384 {xschem add_wire_label -place}}                                    {xschem add_wire_label -place}
    {typed2384 {create_pins}}                                                     {create_pins}
  } {
    lappend c13 [door2384 $script]
    lappend x13 [list 1 {} [list "# declined: $line"]]
  }
  # the list helpers typed with the namespace before their name: the same door
  set c13b {} ; set x13b {}
  foreach n {create_pins add_lab_no_prefix add_lab_prefix} {
    lappend c13b [door2384 [list typed2384 ::$n]]
    lappend x13b [list 1 {} [list "# declined: ::$n"]]
  }
  xschem unhilight ; catch {update}
  set k 0
  foreach got $c13 want $x13 {
    incr k
    if {$got ne $want} { note "note: C13-2384 door $k: got {$got} want {$want}" }
  }
  check "C13-2384 EVERY OTHER DOOR, THE SYMBOL IN NO LIBRARY, AN INSTANCE SELECTED, typed in the Command window and by the menu's entry (Attach net labels to component instance, Make schematic from symbol, the three list entries of highlight nets, Show labels on unconnected instance pins, the two forms' commands, the list helper by its name): nothing is changed, the selection is as it was, and each leaves the comment of a door that did nothing, never a live line" \
    $c13 $x13
  check "C13b-2384 THE LIST HELPERS TYPED WITH A LEADING :: (::create_pins, ::add_lab_no_prefix, ::add_lab_prefix), THE SYMBOL IN NO LIBRARY: nothing is changed, and the typed line is the comment of a door that did nothing, as it is typed, never a live line" \
    $c13b $x13b
  # the keys of three of them, as a hand presses them
  if {$KEYS} {
    proc key2384 {chord} {
      catch {xschem abort_operation} ; xschem unselect_all ; xschem select instance R1 ; catch {update}
      set l0 [rfile $::LOG] ; set s0 [state] ; set n0 [said_count {was not found}]
      catch {ciw_echo {a line of something else}}
      realkey $chord {expr {[seen] ne $::w0}} 1200
      set same [expr {[state] eq $s0}]
      # (a line typed after the key: whatever the key's own line waited for has come by now)
      typed2384 {set ::after_key_2384 1}
      lassign [live_gained $l0] live comments
      set c {} ; foreach l $comments { if {![string match {#=*} $l]} { lappend c $l } }
      return [list $same [expr {[said_count {was not found}] - $n0}] $live $c]
    }
    fresh
    set c14 [list [key2384 Shift_L+h] [key2384 Control_L+l] [key2384 Control_L+p]]
    check "C14-2384 THE REAL KEYS Shift+H, Ctrl+L AND Ctrl+P, THE SYMBOL IN NO LIBRARY: nothing is changed, each says its sentence once, and the session log gains no line of the key, live or comment (the one live line is the row's own, typed after the key)" \
      $c14 [list [list 1 1 {{set ::after_key_2384 1}} {}] [list 1 1 {{set ::after_key_2384 1}} {}] [list 1 1 {{set ::after_key_2384 1}} {}]]
    # the control: with the pins found the key Ctrl+L does its work and its line is in the log
    # (the block is the suite's own: the schematic is written into the suite's folder)
    session found ; fresh $SHEET2
    own_rm [file join $O cwd blk.sch]
    xschem unselect_all ; xschem select instance x1 ; catch {update}
    set l0 [rfile $LOG]
    realkey Control_L+l {file exists [file join $::O cwd blk.sch]} 1500
    set c14b [file exists [file join $O cwd blk.sch]]
    typed2384 {set ::after_key_2384 1}
    lappend c14b [lsearch -all -inline -glob [lindex [live_gained $l0] 0] {xschem make_sch*}]
    own_rm [file join $O cwd blk.sch]
    session nofile
    check "C14b-2384 THE CONTROL: with the pins found the real Ctrl+L writes the schematic and its line is in the session log" $c14b {1 {{xschem make_sch}}}
  } else {
    puts "skip: C14-2384 C14b-2384 the real keys Shift+H, Ctrl+L and Ctrl+P with the symbol in no library, and the control (python3 and the X server's XTEST are needed)"
  }
  # a call by a script writes no line at all
  fresh ; xschem select instance R1
  set l0 [rfile $LOG]
  foreach cmd {{xschem attach_labels} {xschem show_unconnected_pins} {xschem make_sch} {xschem add_sch_pin -place} {xschem add_wire_label -place}} { catch {uplevel #0 $cmd} }
  check "C15-2384 THE SAME COMMANDS BY A SCRIPT, THE SYMBOL IN NO LIBRARY: the session log gains no line, live or comment" [live_gained $l0] {{} {}}
  # how a session ended: the instances, the wires, the hand, the references, the selection,
  # and whether the schematic of the suite's block was written
  proc end2384 {} {
    return [list [xschem get instances] [xschem get wires] [expr {[xschem get ui_state] & ~8}] [refs] [lsort [xschem selected_set]] [file exists [file join $::O cwd blk.sch]]]
  }
  # A VERB ANSWERS FOR ITSELF. `xschem attach_labels 1` brings the form of Attach up and
  # waits at it inside its core. While it waits a script asks for an input pin, whose symbol
  # this session finds nowhere (the sentence is said), and then, with a registry that lacks
  # every label, for the stubs (a verb of the same boundary that does nothing for want of its
  # symbol, inside the other's wait). The form is answered OK: the labels are attached, and
  # the typed line is the LIVE line of what was done.
  # (a timer answers the form; a second timer is the bound of the wait: it closes a form that
  # is still up, and the row then says BOUND)
  session labels ; fresh
  xschem unselect_all ; xschem select instance R2 ; catch {update}
  set l0 [rfile $LOG] ; set i0 [xschem get instances] ; set n0 [said_count {was not found}]
  set ::p1 {}
  after 300 {
    lappend ::p1 [winfo exists .dialog]
    catch {xschem net_label 2}
    set ::XSCHEM_LIBRARY_DEFS [file join $::O reg nofile.defs]
    catch {xschem add_pin_stubs}
    set ::XSCHEM_LIBRARY_DEFS [file join $::O reg labels.defs]
  }
  after 1000 {catch {.dialog.but.ok invoke}}
  set bound [after 8000 {lappend ::p1 BOUND ; catch {destroy .dialog}}]
  typed2384 {xschem attach_labels 1}
  after cancel $bound
  lassign [live_gained $l0] live comments
  set c {} ; foreach l $comments { if {![string match {#=*} $l]} { lappend c $l } }
  check "P1-2384 xschem attach_labels 1 TYPED, ITS THREE LABELS FOUND, AND WHILE ITS FORM WAITS A SCRIPT ASKS FOR A PIN WHOSE SYMBOL IS FOUND NOWHERE AND FOR STUBS WHOSE LABEL IS FOUND NOWHERE; THE FORM ANSWERED OK: the two labels are attached, and the typed line is a LIVE line of the session log, no comment of a door that did nothing (the other commands' sentences are not this verb's answer)" \
    [list $::p1 [expr {[xschem get instances] - $i0}] [lrange [refs] end-1 end] $live $c [expr {[said_count {was not found}] - $n0}]] \
    [list 1 2 {devices/lab_pin devices/lab_pin} {{xschem attach_labels 1}} {} 2]
  # THE MIRROR: the outer verb does nothing for want of its symbol (this registry lacks the
  # label lab_show), and before it returns another verb is carried out that does its work
  # (the stubs of R1: their label lab_pin is found), here by a trace on the proc that says
  # the outer verb's sentence. The stubs are made and their line is live; the outer verb's
  # line is not.
  session noshow ; fresh
  xschem unselect_all ; xschem select instance R2 ; catch {update}
  set l0 [rfile $LOG] ; set i0 [xschem get instances] ; set w0 [xschem get wires] ; set n0 [said_count {was not found}]
  proc inner2384 {args} {
    trace remove execution own_symbol_missing_say leave inner2384
    xschem unselect_all ; xschem select instance R1 ; catch {xschem add_pin_stubs}
  }
  trace add execution own_symbol_missing_say leave inner2384
  typed2384 {xschem attach_labels}
  catch {trace remove execution own_symbol_missing_say leave inner2384}
  lassign [live_gained $l0] live comments
  check "P2-2384 THE MIRROR: xschem attach_labels TYPED WHERE ONE OF ITS LABELS IS FOUND NOWHERE, AND BEFORE IT RETURNS THE STUBS OF ANOTHER INSTANCE ARE ASKED FOR AND MADE: two stubs are there and their line is live; the outer verb attached nothing and its line is no live line" \
    [list [expr {[xschem get instances] - $i0}] [expr {[xschem get wires] - $w0}] [lsearch -all -inline -glob $live {xschem attach_labels*}] [lsearch -all -inline -glob $live {xschem add_pin_stubs*}] [expr {[said_count {was not found}] - $n0}]] \
    [list 2 2 {} {{xschem add_pin_stubs}} 1]
  # A TYPED LINE OF SEVERAL COMMANDS THAT HOLDS ONE OF THE LIST DOORS, THE SYMBOL IN NO
  # LIBRARY. The door did nothing; the line's other commands did their work. The line is
  # taken apart: the other commands are live lines, the door is its comment, and no comment
  # names a helper the line does not hold. The log of that session, given again where the
  # symbol is found, ends as the session ended.
  session nofile ; fresh
  xschem unselect_all ; xschem select wire 0 ; xschem hilight ; xschem unselect_all ; catch {update}
  set l0 [rfile $LOG] ; set l1 {}
  foreach line {
    {xschem wire 0 540 100 540; xschem print_hilight_net 0; xschem wire 0 560 100 560}
    {xschem print_hilight_net 4; xschem wire 0 570 100 570}
    {xschem wire 0 575 100 575; xschem print_hilight_net 2}
  } {
    set la [rfile $LOG]
    typed2384 $line
    lassign [live_gained $la] live comments
    set c {} ; foreach l $comments { if {![string match {#=*} $l]} { lappend c $l } }
    lappend l1 [list $live $c]
  }
  xschem unhilight ; catch {update}
  check "L1-2384 THREE LINES TYPED IN THE COMMAND WINDOW, EACH A WIRE OR TWO AND ONE OF xschem print_hilight_net 0, 4, 2, THE SYMBOL IN NO LIBRARY: every wire's command is a LIVE line of the session log, and the door is the comment of a door that did nothing, under its own name" \
    $l1 [list [list {{xschem wire 0 540 100 540} {xschem wire 0 560 100 560}} {{# declined: xschem print_hilight_net}}] \
              [list {{xschem wire 0 570 100 570}} {{# declined: xschem print_hilight_net}}] \
              [list {{xschem wire 0 575 100 575}} {{# declined: xschem print_hilight_net}}]]
  set end1 [end2384]
  set frag [string range [rfile $LOG] [string length $l0] end]
  wfile [file join $O cwd again.tcl] $frag
  session found ; fresh
  set rc [catch {uplevel #0 [list source [file join $O cwd again.tcl]]} res] ; catch {update}
  set end2 [end2384]
  catch {xschem abort_operation}
  own_rm [file join $O cwd again.tcl]
  check "L2-2384 THE LOG OF THOSE THREE LINES, GIVEN AGAIN WHERE THE SYMBOL IS FOUND, ENDS AS THE SESSION ENDED: the four wires are there, and nothing the session never had" \
    [list $rc $end2] [list 0 $end1]
  # THE WHOLE SESSION GIVEN AGAIN WHERE THE SYMBOL IS FOUND. A session that found no symbol:
  # every door once, by a typed line or its entry, each with the instance selected that it
  # would act on (the selection typed too, so that it is in the log). What the log gained is
  # then given to a session that finds the symbol, on the same sheet: it ends as the first
  # session ended. A door's live line would attach labels, write a schematic (into the
  # suite's folder: the block is the suite's own) or take a pin or a label in hand there.
  session nofile ; fresh $SHEET4
  own_rm [file join $O cwd blk.sch]
  set l0 [rfile $LOG]
  foreach line {
    {xschem select instance R1} {xschem attach_labels} {xschem show_unconnected_pins} {xschem add_pin_stubs}
    {xschem add_sch_pin -place} {xschem add_wire_label -place} {xschem net_label 0} {xschem net_label 3}
    {place_reload_launcher} {create_pins} {xschem unselect_all} {xschem select instance x1} {xschem make_sch}
  } { typed2384 $line }
  entry2384 .menubar.sym {Make schematic from symbol}
  typed2384 {xschem unselect_all} ; typed2384 {xschem select instance R1}
  foreach label {{Attach net labels to component instance} {Add pin stubs + labels} {Place net wire label} {Place schematic input port}} { entry2384 .menubar.sym $label }
  entry2384 .menubar.hilight {Show labels on unconnected instance pins}
  catch {update}
  set end1 [end2384]
  set frag [string range [rfile $LOG] [string length $l0] end]
  wfile [file join $O cwd again.tcl] $frag
  # the live lines of the fragment: the session's own selections, and nothing of a door. A
  # door's live line is the row's red as it stands and is NOT given again: two live
  # `xschem make_sch` would stop at the product's question about the schematic that is there.
  set nlive 0 ; set doors {}
  foreach l [split $frag \n] {
    if {$l eq {} || [string index $l 0] eq {#}} continue
    incr nlive
    if {![string match {xschem select *} $l] && ![string match {xschem unselect_all*} $l]} { lappend doors $l }
  }
  set rc 0 ; set res {} ; set end2 {not given again}
  if {$doors eq {}} {
    session found ; fresh $SHEET4
    set rc [catch {uplevel #0 [list source [file join $O cwd again.tcl]]} res] ; catch {update}
    set end2 [end2384]
    catch {xschem abort_operation}
  }
  own_rm [file join $O cwd blk.sch] ; own_rm [file join $O cwd again.tcl]
  if {$rc} { note "note: R1-2384 the log given again raised: $res" }
  note "note: R1-2384 the session's log held $nlive live lines, [llength $doors] of them not its own selections; it ended {$end1}; given again {$end2}"
  check "R1-2384 THE LOG OF A SESSION THAT FOUND NO SYMBOL, GIVEN AGAIN WHERE THE SYMBOL IS FOUND, ENDS AS THE SESSION ENDED: no live line of a door in it, the same instances, wires and selection, nothing in hand, no schematic written (a live line of one door would have attached labels, written a schematic, or taken a pin or a label in hand)" \
    [list $doors $rc $end2] [list {} 0 $end1]
  session nofile ; fresh ; xschem select instance R1
} else {
  puts "skip: C9-2384 C10-2384 C11-2384 C12-2384 C13-2384 C13b-2384 C14-2384 C15-2384 P1-2384 P2-2384 L1-2384 L2-2384 R1-2384 what the session log holds of the commands typed in the Command window, of the menu's entries and of the keys, and that log given again (the session log and a display are needed: run with --logdir)"
}
# the two cures the sentence names, followed in the state the refusal leaves
uplevel #0 [list set XSCHEM_LIBRARY_PATH [file join $repo xschem_library devices]]
space
set c7 [list [xschem get instances] [xschem get wires]]
pan_end
check "C7-2384 THE CURE THE SENTENCE NAMES FIRST WHERE THE REGISTRY HAS A LIBRARY devices, FOLLOWED AS WRITTEN: the folder that holds lab_pin.sym is added to XSCHEM_LIBRARY_PATH, and the same press makes the stubs" $c7 {4 3}
session other
fresh $SHEET3
xschem select instance R1
set n0 [said_count "no library.defs file defines a library 'devices'"]
space
set c8 [list [xschem get instances] [xschem get wires] [expr {[said_count "no library.defs file defines a library 'devices'"] - $n0}]]
pan_end
uplevel #0 [list set XSCHEM_LIBRARY_PATH [file join $repo xschem_library devices]]
space
lappend c8 [xschem get instances] [xschem get wires]
pan_end
check "C8-2384 THE CURE THE SENTENCE NAMES FIRST WHERE NO library.defs FILE DEFINES devices, FOLLOWED AS WRITTEN: the press does nothing and says that wording; the folder that holds lab_pin.sym is added to XSCHEM_LIBRARY_PATH, and the same press makes the stubs" \
  $c8 {2 1 1 4 3}
session nofile
fresh
xschem select instance R1
file mkdir [file join $O libs devices lab_pin symbol]
file copy -force [file join $NEW lab_pin symbol lab_pin.sym] [file join $O libs devices lab_pin symbol lab_pin.sym]
space
set c8b [list [xschem get instances] [xschem get wires] [lrange [refs] 2 end]]
pan_end
own_rm [file join $O libs devices lab_pin]
check "C8b-2384 THE SECOND WAY OUT OF THE FIRST WORDING: the cell lab_pin is put into the registry's library devices, and the same press makes the stubs, saved as devices/lab_pin" \
  $c8b [list 4 3 {devices/lab_pin devices/lab_pin}]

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
        [status_says {Not done (Place net wire label): add the folder of 'lab_wire.sym'}]] {1 1 1}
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
set n0 [said_count {was not found}] ; set n1 [said_count {Attach net labels to component instance: nothing was placed.}]
catch {ciw_echo {a line of something else}}
catch {xschem attach_labels}
set f8 [list [expr {[state] eq $s0}] [expr {[said_count {was not found}] - $n0}] [expr {[said_count {Attach net labels to component instance: nothing was placed.}] - $n1}]]
check "F8-2384 Attach net labels to component instance, THE SYMBOLS IN NO LIBRARY: nothing is attached and ONE sentence is said for the three labels it needs" $f8 {1 1 1}
fresh $SHEET2 ; xschem select instance x1
set n0 [said_count {was not found}] ; set n1 [said_count {Make schematic from symbol: no schematic was written.}]
catch {ciw_echo {a line of something else}}
catch {xschem make_sch}
set f9 [list [file exists [file join $O cwd blk.sch]] [expr {[said_count {was not found}] - $n0}] [expr {[said_count {Make schematic from symbol: no schematic was written.}] - $n1}]]
own_rm [file join $O cwd blk.sch]
check "F9-2384 Make schematic from symbol, THE PINS IN NO LIBRARY: no schematic is written and ONE sentence is said for the four pins it needs" $f9 {0 1 1}
# Highlight > `Show labels on unconnected instance pins` shares the core of the entry above
fresh ; xschem select instance R1 ; set s0 [state]
set n0 [said_count {was not found}] ; set n1 [said_count {Show labels on unconnected instance pins: nothing was placed.}]
set n2 [said_count {Attach net labels to component instance: nothing was placed.}]
catch {ciw_echo {a line of something else}}
catch {xschem show_unconnected_pins}
check "F13-2384 Show labels on unconnected instance pins, AN INSTANCE SELECTED, THE SYMBOLS IN NO LIBRARY: nothing is changed and the instance is still selected (the command asks for its symbols before it touches the selection), and ONE sentence is said, under that entry's own name" \
  [list [expr {[state] eq $s0}] [expr {[said_count {was not found}] - $n0}] \
        [expr {[said_count {Show labels on unconnected instance pins: nothing was placed.}] - $n1}] \
        [expr {[said_count {Attach net labels to component instance: nothing was placed.}] - $n2}]] {1 1 1 0}
session found
fresh ; xschem select instance R1
catch {xschem show_unconnected_pins}
check "F14-2384 THE SAME ENTRY WITH THE SYMBOLS FOUND THROUGH THE REGISTRY does what it did: a label on each of the four open pins of the sheet, an instance of devices/lab_show, and the selection let go" \
  [list [xschem get instances] [lsort -unique [lrange [refs] 2 end]] [lsort [xschem selected_set]]] {6 devices/lab_show {}}
session nofile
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

# ── K: a library `devices` whose file has no name of its library; one whose file has ──
# A cell of a flat folder has no name of its library to be saved under (an instance of it
# is saved under the file's path on this machine), so the walk's file is taken where the
# walk finds one, as before the registry was asked. A cell folder has that name: its file
# is taken whatever the walk finds.
session stock
set WALK0 [rel_sym_path [find_file_first lab_pin.sym]]
session_both flat
set k1 [list [expr {[ask lab_pin.sym] eq [find_file_first lab_pin.sym]}] [expr {[ask lab_pin.sym] ne [file join $FLAT lab_pin.sym]}] \
             [expr {[abs_sym_path devices/lab_pin.sym] eq [file join $FLAT lab_pin.sym]}]]
fresh ; xschem select instance R1
catch {xschem add_pin_stubs}
lappend k1 [xschem get instances] [lrange [refs] 2 end] [lsort -unique [saved_refs]]
check "K1-2384 THE STOCK LIBRARY PATH AND A REGISTRY WHOSE devices IS A FLAT FOLDER THAT IS NOT ON THAT PATH: the lookup answers the walk's file (the registry's own answer is the flat folder's), the stubs are made, and the sheet is saved as a session with no registry saves it" \
  $k1 [list 1 1 1 4 [list $WALK0 $WALK0] [lsort -unique [list $WALK0 devices/res.sym]]]
session flat
set k2 [list [ask lab_pin.sym] [llength [find_file_first lab_pin.sym]]]
fresh ; xschem select instance R1
catch {xschem add_pin_stubs}
lappend k2 [xschem get instances] [xschem get wires] [lrange [refs] 2 end]
check "K2-2384 A REGISTRY ONLY, ITS devices A FLAT FOLDER, STANDING WHERE THE WALK FINDS NOTHING: the flat folder's file is taken, the stubs are made, and each label is an instance of that file by its path (a flat library gives no shorter name)" \
  $k2 [list [file join $FLAT lab_pin.sym] 0 4 3 [list [file join $FLAT lab_pin.sym] [file join $FLAT lab_pin.sym]]]
session flat cwd2
check "K3-2384 THE SAME REGISTRY, STANDING WHERE THE WALK FINDS ONE OF THE FILES: that file is answered with the walk's, the other with the flat folder's" \
  [list [ask lab_show.sym] [ask lab_pin.sym]] [list [file join $O cwd2 walk lab_show.sym] [file join $FLAT lab_pin.sym]]
session found cwd3
set k4 [list [expr {[ask lab_pin.sym] eq [file join $NEW lab_pin symbol lab_pin.sym]}] [find_file_first lab_pin.sym]]
fresh ; xschem select instance R1
catch {xschem add_pin_stubs}
lappend k4 [xschem get instances] [lrange [refs] 2 end] [lsort -unique [saved_refs]]
check "K4-2384 A REGISTRY WHOSE devices HOLDS THE FILE AS A CELL FOLDER, STANDING WHERE THE WALK FINDS ANOTHER COPY OF IT: the registry's file is answered (the walk's copy is there and is not taken), the stubs are made, and each label is saved under the name of its library, devices/lab_pin" \
  $k4 [list 1 [file join $O cwd3 walk lab_pin.sym] 4 {devices/lab_pin devices/lab_pin} {devices/lab_pin devices/res.sym}]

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
  set body [info body own_symbol_path]
  set mut [string map [list "\{\$named eq \{\}\}" {{0}}] $body]
  proc own_symbol_path {name {what {}} {done {nothing was placed}}} $mut
  session_both flat
  set m5 [ask lab_pin.sym]
  proc own_symbol_path {name {what {}} {done {nothing was placed}}} $body
  check "M5-2384 MUTANT, THE WALK NOT ASKED WHERE THE REGISTRY'S LIBRARY IS A FLAT FOLDER: the session with the stock library path answers the flat folder's file (the row K1's reason)" \
    [list [expr {$mut ne $body}] $m5] [list 1 [file join $FLAT lab_pin.sym]]
  set body [info body own_symbol_missing_say] ; set args_ {name what lib {done {nothing was placed}}}
  set mut [string map [list {incr ::own_symbol_missing_said} {}] $body]
  proc own_symbol_missing_say $args_ $mut
  session nofile ; fresh
  xschem unselect_all ; xschem select wire 0 ; xschem hilight ; xschem unselect_all ; xschem select instance R1 ; catch {update}
  set m6 {}
  if {$LOG ne {} && $GUI} {
    set l0 [rfile $LOG]
    typed2384 {xschem print_hilight_net 0}
    set m6 [lindex [live_gained $l0] 0]
  }
  xschem unhilight ; catch {update}
  proc own_symbol_missing_say $args_ $body
  if {$LOG ne {} && $GUI} {
    check "M6-2384 MUTANT, THE SENTENCE NOT COUNTED: a typed xschem print_hilight_net 0 that did nothing is a LIVE line of the session log again (the row C13's reason at the list entries)" \
      [list [expr {$mut ne $body}] $m6] [list 1 {{xschem print_hilight_net 0}}]
  } else {
    puts "skip: M6-2384 the mutant that does not count the sentence, read in the session log (the session log and a display are needed: run with --logdir)"
  }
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
