## test_ase_recreate_own_window_1933.tcl -- issue 1933: Simulation > Netlist > Recreate
## reaches the session's own design window, wherever the pointer was last; and a door
## of the session window that does nothing says so in that window.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_recreate_own_window_1933
##
## WHAT THE USER MET. Right after Session > Load State the pointer was last over the
## Waveforms window, which xschem then takes as its current window. Simulation >
## Netlist > `Recreate`, twice: no netlist file, ASE-L's status line read `Status:
## Ready`, and only the Command window said `ase: design <lib>/<cell> is not open in
## this window; open it via Session > Design Window first`.
##
## THE USER'S CHOICE (6 December 2026): "ASE-L netlists its own design window, wherever
## the pointer was last. Recreate goes through the same step that Netlist and Run and
## Run Campaign already take."
##
## THE CARD'S STATE, ON A FIXTURE: the session's design is open in one window and
## ANOTHER window (another sheet) is the current one, which is what a pointer resting
## on any other window leaves behind. Every row W starts from it. Rows H run with no
## display: what a script sees of the door.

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
set scratch [test_scratch recreate1933]
catch {test_sim_registry_isolate}

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}
## what the Command window was told, as {text tag} pairs, since t_hear
set ::t_echo {}
proc t_hear {} { set ::t_echo {} }
proc t_heard {pat} {
  foreach a $::t_echo { if {[string match $pat [lindex $a 0]]} { return 1 } }
  return 0
}

if {[catch {

## ── THE STAND-IN SIMULATOR (rows W5; as in test_ase_run_campaign_checks_1932) ──
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [t_wr [file join $scratch stub.raw] "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"]
set TALLY [file join $scratch tally.txt]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
exit 0
}
t_wr [file join $BIN recsim] [string map [list @RAW@ $RAWF @TALLY@ $TALLY] $STUB] 0755
catch {ase::sim_register rec1933 [file join $BIN recsim]}
catch {ase::sim_select rec1933}
proc t_tally {} {
  global TALLY
  if {![file isfile $TALLY]} { return 0 }
  set f [::open $TALLY r] ; set t [read $f] ; ::close $f
  set n 0
  foreach l [split [string trim $t] "\n"] { if {[string match {*shard-*} $l]} { incr n } }
  return $n
}

## ── THE BENCH AND ANOTHER SHEET ────────────────────────────────────────────────
set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 600 -360 600 -330 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {devices/gnd} 600 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_pin} 600 -360 0 0 {name=lA lab=A}
}
set OSCH "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nN 0 0 100 0 {lab=OTHER}\n"
file mkdir [file join $scratch glib bench schematic]
set BENCH [t_wr [file join $scratch glib bench schematic bench.sch] $GSCH]
file mkdir [file join $scratch glib other schematic]
set OTHER [t_wr [file join $scratch glib other schematic other.sch] $OSCH]
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch shared]
file mkdir $::netlist_dir

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch grun]
file mkdir $GRUN
set st [ase::session_state $gkey]
dict set st rundir $GRUN
dict set st analyses {{type op enabled 1}}
dict set st sim_entry {name rec1933}
ase::session_update $gkey $st
set NLF [file join $GRUN bench.spice]
set dpath [ase::ui::design_path $gkey]

rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }

## ── H: WITH NO DISPLAY TOO ─────────────────────────────────────────────────────
## With no display there is one sheet and no second window, and the netlister reaches
## the design by itself (it always did: the card's state needs a second window, rows
## W). What a script sees of this change is read here: the door answers the path of
## the netlist it wrote, or nothing when it wrote none, and the sentence of a design
## that cannot be found names the design and what to do.
if {[info exists ::has_x] && [info commands winfo] ne {}} {
  puts "skip: H1 H2 the door's answer to a script on the arm with no display (this is the display arm: rows W drive the same door from a second window)"
} else {
  xschem load $OTHER
  file delete -force $NLF
  t_hear
  set h1 [t_ans ase::ui::do_netlist_recreate $gkey]
  check "H1 with the sheet shown not being the session's design, Recreate called by a\
 script writes the design's netlist into the run directory, says where, and answers\
 that path" \
    [list [file isfile $NLF] [expr {$h1 eq $NLF}] \
          [t_heard "ase: netlist written: $NLF"] [t_heard {*is not open in this window*}]] \
    {1 1 1 0}
  file delete -force $NLF
  set st [ase::session_state $gkey]
  set h2design [dict get $st design]
  dict set st design [dict replace $h2design cell gone]
  ase::session_update $gkey $st
  t_hear
  set h2 [t_ans ase::ui::do_netlist_recreate $gkey]
  set st [ase::session_state $gkey]
  dict set st design $h2design
  ase::session_update $gkey $st
  check "H2 with the session naming a cell the libraries do not have, Recreate answers\
 nothing, writes nothing, and the Command window is told which design cannot be found\
 and what to do" \
    [list $h2 [llength [glob -nocomplain -directory $GRUN *.spice]] \
          [t_heard "ase: cannot find the schematic of this session's design glib/gone in the libraries: put its file back, or name the design in Setup > Design\u2026"]] \
    {{} 0 1}
}

## ── W: THE SESSION WINDOW, FROM ANOTHER WINDOW ─────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: W0 W1 W2 W3 W4 W9 W5 W6 W7 W8 the session window's doors with another window current (no DISPLAY)"
} else {
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  ase::ui::design_window $gkey
  update
  set dwin [xschem get current_win_path]
  xschem new_schematic create {} $OTHER
  update
  set owin [xschem get current_win_path]
  set omtime [file mtime $OTHER]
  ## the card's state: the other window is the current one
  proc t_card {} {
    global owin gkey
    catch {xschem new_schematic switch $owin}
    catch {update}
    t_hear
  }
  proc t_status {} { global gtop ; return [$gtop.status.stat cget -text] }
  ## the sentence over the status bar as the user sees it: its text when it is on
  ## screen, inside the session window and wrapped to its width; `{}` with none;
  ## a word that says what is wrong otherwise
  proc t_why {} {
    global gtop
    set w $gtop.why
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
    set y0 [expr {[winfo rooty $w] - [winfo rooty $gtop]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $gtop]} { return OUT-OF-VIEW }
    if {[winfo reqwidth $w] > [winfo width $gtop]} { return NOT-WRAPPED }
    return [$w cget -text]
  }
  proc t_menu {path label} {
    set n [$path index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {[$path type $i] in {separator tearoff}} continue
      if {[$path entrycget $i -label] eq $label} { $path invoke $i ; catch {update} ; return 1 }
    }
    return 0
  }
  ## the other window still holds its sheet, untouched on disk, no autosave beside it
  proc t_other_ok {} {
    global owin OTHER omtime scratch
    set holds 0
    foreach e [xschem windows] {
      if {[lindex $e 0] eq $owin && [file normalize [lindex $e 4]] eq [file normalize $OTHER]} { set holds 1 }
    }
    return [list $holds [expr {[file mtime $OTHER] == $omtime}] \
              [llength [glob -nocomplain -directory [file dirname $OTHER] *~*]]]
  }

  t_card
  check "W0 the card's state on the fixture: the session's design is open in one window\
 and another window, holding another sheet, is the current one" \
    [list [expr {$owin ne $dwin}] [xschem get current_win_path] [expr {[ase::stack_level $dpath] < 0}] \
          [llength [xschem windows]]] [list 1 $owin 1 2]

  ## W1: THE CARD. Simulation > Netlist > Recreate from the menu, twice.
  file delete -force $NLF
  t_card
  set w1m [t_menu $gtop.mb.sim.netlist [ase::ui::lbl_netlist_recreate]]
  set w1a [list [t_until [list file isfile $NLF] 20000] [t_status] [t_why] \
             [t_heard "ase: netlist written: $NLF"] [t_heard {*is not open in this window*}]]
  file delete -force $NLF
  t_card
  t_menu $gtop.mb.sim.netlist [ase::ui::lbl_netlist_recreate]
  set w1b [list [t_until [list file isfile $NLF] 20000] [t_status] [t_why] \
             [t_heard "ase: netlist written: $NLF"] [t_heard {*is not open in this window*}]]
  check "W1 Simulation > Netlist > Recreate with another window current, twice: each\
 time the netlist is in the run directory, the Command window says where it was\
 written and nothing says the design is not open, the status stays Ready with no\
 sentence over it; the other window still holds its sheet, untouched on disk" \
    [list $w1m $w1a $w1b [t_other_ok]] \
    [list 1 {1 {Status: Ready} {} 1 0} {1 {Status: Ready} {} 1 0} {1 1 0}]

  ## W2: Display before any netlist says why in the session window, and names
  ## Recreate; after Recreate it shows the netlist and the sentence is gone.
  file delete -force $NLF
  t_card
  set w2geo0 [list [winfo width $gtop] [winfo height $gtop]]
  t_menu $gtop.mb.sim.netlist Display
  set w2a [list [t_status] [t_why]]
  ## with the line up the status bar is still on the screen, and the window is as
  ## large as it was (the panes give the line its room)
  update idletasks
  set w2scr [list [expr {[winfo rooty $gtop.status] + [winfo height $gtop.status] <= [winfo screenheight .]}] \
               [expr {[list [winfo width $gtop] [winfo height $gtop]] eq $w2geo0}]]
  t_card
  t_menu $gtop.mb.sim.netlist [ase::ui::lbl_netlist_recreate]
  t_until [list file isfile $NLF] 20000
  set w2b [list [t_status] [t_why]]
  t_menu $gtop.mb.sim.netlist Display
  set w2c [list [t_status] [t_why] [expr {[info exists ::viewdata_w] && [winfo exists $::viewdata_w]}]]
  catch {destroy $::viewdata_w}
  check "W2 Display with no netlist in the run directory: Status: Error and, over the\
 status bar, in view and wrapped, the sentence that names the file and Recreate, the\
 status bar still on the screen and the session window no larger than it was;\
 Recreate takes the sentence down and the status back to Ready; Display then shows\
 the netlist" \
    [list $w2a $w2scr $w2b $w2c] \
    [list [list {Status: Error} "ase: no netlist yet: $NLF. Simulation > Netlist > Recreate."] \
          {1 1} {{Status: Ready} {}} {{Status: Ready} {} 1}]

  ## W3: a design that cannot be found. The session names a cell the libraries do
  ## not have (a state file carried to another start, a cell renamed): Recreate
  ## writes nothing and says why in the session window, with what to do; Session >
  ## Design Window, the door every refusal used to point at, says the same; with
  ## the design named again Recreate works and the sentence goes.
  file delete -force $NLF
  set st [ase::session_state $gkey]
  set w3design [dict get $st design]
  dict set st design [dict replace $w3design cell gone]
  ase::session_update $gkey $st
  t_card
  t_menu $gtop.mb.sim.netlist [ase::ui::lbl_netlist_recreate]
  set w3a [list [llength [glob -nocomplain -directory $GRUN *.spice]] [t_status] [t_why]]
  catch {ase::ui::set_status $gkey idle}
  t_card
  t_menu $gtop.mb.session {Design Window}
  set w3b [list [t_status] [t_why]]
  set st [ase::session_state $gkey]
  dict set st design $w3design
  ase::session_update $gkey $st
  t_card
  t_menu $gtop.mb.sim.netlist [ase::ui::lbl_netlist_recreate]
  set w3c [list [t_until [list file isfile $NLF] 20000] [t_status] [t_why]]
  set W3S "ase: cannot find the schematic of this session's design glib/gone in the libraries: put its file back, or name the design in Setup > Design\u2026"
  check "W3 with the session naming a cell the libraries do not have, Recreate writes\
 nothing and the session window says Status: Error and, over the status bar, in view\
 and wrapped, that the schematic of glib/gone cannot be found and what to do; Session >\
 Design Window says the same; with the design named again Recreate writes the netlist\
 and the sentence is gone" \
    [list $w3a $w3b $w3c] \
    [list [list 0 {Status: Error} $W3S] [list {Status: Error} $W3S] {1 {Status: Ready} {}}]

  ## W4: the sentence follows the window. Narrower, it wraps to the new width; and
  ## the next change of the status (a run that starts) takes it down.
  file delete -force $NLF
  t_card
  t_menu $gtop.mb.sim.netlist Display
  set w4a [t_why]
  set w4h [winfo height $gtop]
  wm geometry $gtop 420x$w4h
  t_until [list expr "\[winfo width $gtop\] <= 430"] 5000
  update
  set w4b [list [t_why] 0 0]
  if {[winfo exists $gtop.why]} {
    set w4b [list [t_why] [expr {[$gtop.why cget -wraplength] <= [winfo width $gtop]}] \
               [expr {[winfo height $gtop.why] > [font metrics [$gtop.why cget -font] -linespace] + 6}]]
  }
  ase::ui::set_status $gkey running
  set w4c [list [t_status] [t_why]]
  ase::ui::set_status $gkey idle
  wm geometry $gtop {}
  update
  check "W4 the sentence over the status bar in a session window made narrow: still in\
 view, wrapped to the window's width on more than one line; when the status changes\
 (a run starts) the sentence is taken down" \
    [list [expr {$w4a ne {} && [lindex $w4b 0] eq $w4a}] [lrange $w4b 1 end] $w4c] \
    {1 {1 1} {{Status: Running} {}}}

  ## W9: THE THREE ENTRIES THE SECOND READER FOUND (the close pass), from the card's
  ## state, before any run of this suite. The highlight with no run log and Find in
  ## design with no variable selected say why in the session window, with what to
  ## do. Stop with nothing running leaves the status as it is: nothing failed, and
  ## `Status: Ready` already says that nothing runs; the Command window says so.
  catch {ase::ui::set_status $gkey idle}
  t_card
  t_menu $gtop.mb.results [ase::ui::lbl_hilite_menu]
  set w9a [list [t_status] [t_why]]
  catch {ase::ui::set_status $gkey idle}
  t_card
  t_menu $gtop.mb.variables [ase::ui::lbl_find_in_design]
  set w9b [list [t_status] [t_why]]
  catch {ase::ui::set_status $gkey idle}
  t_card
  t_menu $gtop.mb.sim [ase::ui::lbl_stop]
  set w9c [list [t_status] [t_why] [t_heard {*no simulation running for this session*}]]
  check "W9 with another window current and no run made yet: Results > Highlight\
 Non-Converged Nodes says Status: Error and, over the status bar, that there is no run\
 log and to run the bench first; Variables > Find in design with no variable selected\
 says Status: Error and to select one in the Design Variables pane; Simulation > Stop\
 with nothing running leaves Status: Ready and tells the Command window" \
    [list $w9a $w9b $w9c] \
    [list [list {Status: Error} {ase: this session has no run log to read: run the bench first (Simulation > Netlist and Run)}] \
          [list {Status: Error} "ase: Find in design \u2014 select a variable in the Design Variables pane first"] \
          {{Status: Ready} {} 1}]
  catch {ase::ui::set_status $gkey idle}

  ## W5: Campaign Results > Re-run Point netlists as Run Campaign does. A campaign
  ## is run (two points), the window opened, the second point selected; then, with
  ## the other window current, Re-run Point runs that point again.
  set st [ase::session_state $gkey]
  dict set st sweep {enabled 1 axes {{kind var name myres values {1k 2k}}}}
  ase::session_update $gkey $st
  ase::ui::campaign_dialog $gkey
  t_until [list winfo ismapped $gtop.camp] 8000
  set w5run [t_ans ase::ui::camp_run $gkey]
  update
  ase::ui::campaign_results $gkey
  t_until [list winfo ismapped $gtop.campres] 8000
  update
  set w5n0 [t_tally]
  catch {$gtop.campres.tv selection set 1}
  t_card
  catch {$gtop.campres.btns.rerun invoke}
  update
  set w5st {} ; catch {set w5st [dict get $w5run status]}
  check "W5 Campaign Results > Re-run Point with another window current: the selected\
 point is run again (one more deck of a point handed to the simulator), nothing says\
 the design is not open, and the status has no sentence over it" \
    [list $w5st $w5n0 [t_tally] [t_heard {*is not open in this window*}] [t_why]] \
    {done 2 3 0 {}}
  catch {destroy $gtop.campres}
  catch {ase::ui::camp_cancel $gkey}
  set st [ase::session_state $gkey]
  dict set st sweep {}
  ase::session_update $gkey $st

  ## W7: THE DOORS THAT ALREADY TOOK THE STEP STILL TAKE IT, and a door that fails
  ## for another reason still says so. Netlist and Run from the other window runs
  ## the bench; the netlist is the design's.
  file delete -force $NLF
  catch {file delete $TALLY}
  t_card
  t_menu $gtop.mb.sim [ase::ui::lbl_netlist_and_run]
  set w7 [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [file isfile $::TALLY]}} 60000]
  t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 20000
  check "W7 Netlist and Run with another window current still netlists the design and\
 runs it; the other window still holds its sheet, untouched on disk" \
    [list $w7 [file isfile $NLF] [t_heard {*is not open in this window*}] [t_other_ok]] \
    {1 1 0 {1 1 0}}

  ## W6: Results > Highlight Non-Converged Nodes. The log of the last run is read
  ## through two readers of the form; here they answer one net of the bench, so the
  ## row is about where the door looks for it. What it lights with the design
  ## current is what it must light from the other window.
  set w6node {}
  catch {ase::facts_capture [ase::session_state $gkey] $NLF}
  catch {
    dict for {sc d} [dict get [ase::netlist_facts_cached [ase::session_state $gkey]] nodes] {
      foreach n [dict keys [dict get $d nodes]] {
        if {[string equal -nocase $n a] && $w6node eq {}} { set w6node $n }
      }
    }
  }
  rename ::ase::ui::conv_logtext ::ase::ui::t_conv_logtext_real
  rename ::ase::ui::conv_failing ::ase::ui::t_conv_failing_real
  proc ::ase::ui::conv_logtext {key} { return {a log} }
  proc ::ase::ui::conv_failing {key} { return [list $::w6node] }
  catch {xschem new_schematic switch $dwin} ; catch {update}
  catch {xschem unhilight_all}
  set w6home [t_ans ase::ui::conv_highlight_door $gkey]
  set w6lit {} ; catch {set w6lit [dict get $w6home lit]}
  catch {xschem unhilight_all}
  if {![llength $w6lit]} {
    puts "skip: W6 Highlight Non-Converged Nodes from another window (the fixture's net `$w6node` is not lit with the design current either: [string range $w6home 0 120])"
  } else {
    t_card
    set w6 [t_ans ase::ui::conv_highlight_door $gkey]
    set w6l {} ; catch {set w6l [dict get $w6 lit]}
    check "W6 Results > Highlight Non-Converged Nodes with another window current lights\
 the net it lights with the design current, and nothing says the design is not open" \
      [list [expr {$w6l eq $w6lit}] [t_heard {*is not open in this window*}] [t_why]] {1 0 {}}
    catch {xschem new_schematic switch $dwin} ; catch {xschem unhilight_all}
  }
  rename ::ase::ui::conv_logtext {} ; rename ::ase::ui::t_conv_logtext_real ::ase::ui::conv_logtext
  rename ::ase::ui::conv_failing {} ; rename ::ase::ui::t_conv_failing_real ::ase::ui::conv_failing

  ## W8: every entry of the session window's menus that is a command, invoked from
  ## the card's state: none ends with the Command window told that the design is not
  ## open in this window. (Close is left out: it ends the session. The entries that
  ## ask for a file or a directory get an empty answer.)
  foreach p {tk_chooseDirectory tk_getSaveFile tk_getOpenFile} {
    catch {rename ::$p ::t_real_$p}
    proc ::$p {args} { return {} }
  }
  proc t_entries {m path} {
    set out {}
    set n [$m index end]
    if {$n eq {none}} { return {} }
    for {set i 0} {$i <= $n} {incr i} {
      set t [$m type $i]
      if {$t in {separator tearoff}} continue
      set l [$m entrycget $i -label]
      if {$t eq {cascade}} {
        set sub [$m entrycget $i -menu]
        if {$sub ne {} && [winfo exists $sub]} { set out [concat $out [t_entries $sub "$path > $l"]] }
        continue
      }
      lappend out [list $m $i [string range "$path > $l" 3 end] [$m entrycget $i -state]]
    }
    return $out
  }
  set w8bad {} ; set w8n 0
  foreach e [t_entries $gtop.mb {}] {
    lassign $e m i label state
    if {$label eq {Session > Close} || $state eq {disabled}} { continue }
    set before [winfo children $gtop]
    t_card
    if {[catch {$m invoke $i} err]} { lappend w8bad "$label RAISED $err" }
    catch {update}
    incr w8n
    if {[t_heard {*is not open in this window*}]} { lappend w8bad $label }
    foreach c [winfo children $gtop] {
      if {[lsearch -exact $before $c] < 0 && [winfo class $c] eq {Toplevel}} { catch {destroy $c} }
    }
    catch {update}
  }
  t_until {expr {[ase::ui::run_busy $::gkey] eq {}}} 60000
  foreach p {tk_chooseDirectory tk_getSaveFile tk_getOpenFile} {
    catch {rename ::$p {}} ; catch {rename ::t_real_$p ::$p}
  }
  check "W8 every command of the session window's menus invoked with another window\
 current: none leaves the Command window told that the design is not open in this\
 window (more than thirty entries walked)" \
    [list $w8bad [expr {$w8n > 30}]] {{} 1}
}

} err]} {
  check "X0 the suite ran to its end" "RAISED:$err\n[string range $::errorInfo 0 900]" {}
}
t_finish
