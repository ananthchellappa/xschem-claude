## test_wait_marks_same_window_1963.tcl -- issue 1963: a wait marks and unmarks the
## SAME window as busy.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_wait_marks_same_window_1963
##
## WHAT THE USER MET (the rehearsal of the sixth round's look steps). A campaign ran
## from inside a block; while it ran a sheet was opened in another tab; after the
## campaign the first tab was stuck: Ctrl-e did nothing and said nothing, File >
## `Quit Xschem` closed nothing, a click on the other tab did not switch. The way out
## was a line nobody would guess (`xschem set semaphore 0`).
##
## WHY. A proc that waits with the event loop open marked "the current window" busy
## before the wait and unmarked "the current window" after it. Work in another tab in
## between made these two different windows: the first stayed busy for good, the other
## went below zero.
##
## THE USER'S CHOICE (7 December 2026): "The mark is put on and taken off the same
## window, whatever is current. With a test that does the tab work during a campaign."
##
## Rows M need no window (both arms): the mark and its token. Rows T do the tab work
## during a wait and then do what the user does next in the first tab (Ctrl-e, a click
## on the other tab); they need tabs, so a display. The simulator is a stand-in
## script; every wait is a poll with a bound.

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
set scratch [test_scratch waitmarks1963]
catch {test_sim_registry_isolate}
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
proc t_rd {path} {
  if {![file isfile $path]} { return NOFILE }
  set f [::open $path r] ; set t [read $f] ; ::close $f
  return $t
}
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}
proc sem {} { xschem get semaphore }
proc cur {} { xschem get current_win_path }

if {[catch {

## ── M: THE MARK AND ITS TOKEN (no window needed) ───────────────────────────────
set s0 [sem]
set tk1 [t_ans xschem wait_mark]
set s1 [sem]
set u1 [t_ans xschem wait_unmark $tk1]
set s2 [sem]
set u2 [t_ans xschem wait_unmark $tk1]
set s3 [sem]
check "M1 `xschem wait_mark` raises the window's count by one and answers a token above 0;\
 `xschem wait_unmark <token>` lowers it and answers 1; the same token a second time\
 answers 0 and lowers nothing" \
  [list [expr {[string is integer -strict $tk1] && $tk1 > 0}] [expr {$s1 - $s0}] $u1 [expr {$s2 - $s0}] $u2 [expr {$s3 - $s0}]] \
  {1 1 1 0 0 0}
check "M2 a token that is not out (0, a negative number, one never given) answers 0 and\
 the count is not lowered, so it never goes below what it was" \
  [list [t_ans xschem wait_unmark 0] [t_ans xschem wait_unmark -3] [t_ans xschem wait_unmark 2000000] [expr {[sem] - $s0}]] \
  {0 0 0 0}
set ta [t_ans xschem wait_mark] ; set tb [t_ans xschem wait_mark]
set sn [sem]
set ua [t_ans xschem wait_unmark $ta] ; set ub [t_ans xschem wait_unmark $tb]
check "M3 two waits, one inside the other, given back in the other order: two tokens, the\
 count up by two and back where it was" \
  [list [expr {$ta ne $tb}] [expr {$sn - $s0}] $ua $ub [expr {[sem] - $s0}]] {1 2 1 1 0}

## ── THE STAND-IN SIMULATOR (a point takes the seconds the file `slow` names) ───
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set TALLY [file join $scratch tally.txt]
set SLOWF [file join $scratch slow]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*) if [ -f @SLOWF@ ]; then sleep `cat @SLOWF@`; fi ;; esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo WAIT1963-STUB-RAN
exit 0
}
t_wr [file join $BIN waitsim] [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF] $STUB] 0755
catch {ase::sim_register wait1963 [file join $BIN waitsim]}
catch {ase::sim_select wait1963}
proc t_points {} {
  global TALLY
  set p 0
  if {[file isfile $TALLY]} {
    foreach l [split [string trim [t_rd $TALLY]] "\n"] { if {[string match {*shard-*} $l]} { incr p } }
  }
  return $p
}

## ── THE SHEETS: `top` holds the block x1 (sub); `other` is opened in another tab ─
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB sub.sch] "$head\nN 0 0 100 0 {lab=A}\n"
set TOP [t_wr [file join $scratch top.sch] "$head\nN -200 100 -100 100 {lab=A}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=x1}\n"]
set OTHER [t_wr [file join $scratch other.sch] "$head\nN 0 0 100 0 {lab=B}\n"]
set THIRD [t_wr [file join $scratch third.sch] "$head\nN 0 0 100 0 {lab=C}\n"]

## ── THE BENCH OF THE CAMPAIGN (a state view; the netlist is handed in) ─────────
set GSCH "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nN 400 -300 500 -300 {lab=A}\n"
file mkdir [file join $scratch glib bench schematic]
t_wr [file join $scratch glib bench schematic bench.sch] $GSCH
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED
library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
proc t_bench {rundir vals} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name wait1963}
  dict set st sweep [dict create enabled 1 axes [list [list kind var name rload values $vals]]]
  ase::session_update $gkey $st
  return $st
}
set NL "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"
proc t_newdir {name} {
  global scratch
  set d [file join $scratch $name]
  file delete -force $d ; file mkdir $d
  return $d
}
## runs `script` once, while the simulator of point `k` (1-based) of the campaign runs
proc t_when_point {k script} {
  set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
  proc ::t_press {} [string map [list @K@ $k @SCRIPT@ $script] {
    if {$::t_pressed ne {}} { return }
    set ok [expr {[t_points] >= @K@}]
    if {$ok && ![catch {ase::campaign_under_way} u]} {
      set ok [expr {$u ne {} && [dict get $u at] == @K@ - 1 && [dict get $u sim]}]
    }
    if {$ok} {
      set ::t_pressed BUSY
      set ::t_pressed [t_ans apply {{} {@SCRIPT@}}]
      if {$::t_pressed eq {}} { set ::t_pressed NOTHING }
      return
    }
    if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press }
  }]
  after 30 ::t_press
}
proc t_res {r} {
  set o {}
  foreach k {status ran of} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
## the count of window `w`, read there, and back to the window that was current
proc sem_of {w} {
  set c [cur]
  if {$c eq $w} { return [sem] }
  if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} { return CANNOT-SWITCH }
  set s [sem]
  xschem new_schematic switch $c
  return $s
}
## the user's next actions in the first tab: a click on its tab, Ctrl-e, a click on
## the other tab and back. Answers {the window current after the click on the first
## tab, the level after Ctrl-e, the window current after the click on the other tab}.
proc t_next {first other} {
  catch {xschem new_schematic switch $first} ; update
  set a [cur]
  catch {focus -force $first} ; update
  event generate $first <Control-Key-e> ; update
  t_until {[xschem get currsch] == 0} 1500
  set lev [xschem get currsch]
  catch {xschem new_schematic switch $other} ; update
  set b [cur]
  catch {xschem new_schematic switch $first} ; update
  return [list $a $lev $b]
}
## every window but the first closed, the first one on `top` inside its block, free
proc t_reset {} {
  global TOP
  catch {xschem set semaphore 0}
  catch {xschem new_schematic switch .drw} ; catch {xschem set semaphore 0}
  set guard 0
  while {[cur] ne {.drw} && [incr guard] < 8} {
    catch {xschem set semaphore 0} ; catch {xschem set_modify 0}
    catch {xschem new_schematic destroy [cur] {}} ; update
    catch {xschem new_schematic switch .drw}
  }
  foreach w [array names ::t_made] {
    if {![catch {xschem new_schematic switch $w}] && [cur] eq $w} {
      catch {xschem set semaphore 0} ; catch {xschem set_modify 0}
      catch {xschem new_schematic destroy $w {}} ; update
    }
    catch {xschem new_schematic switch .drw} ; catch {xschem set semaphore 0}
  }
  array unset ::t_made
  xschem load $TOP ; update
  xschem unselect_all
  xschem select instance x1
  xschem descend ; update
  return [list [cur] [xschem get currsch] [sem]]
}

if {!$GUI} {
  foreach b {T1 T2 T3 T4 T5 T6 T7 T8 T9} {
    puts "skip: $b the tab work during a wait and the user's next action in the first tab (no display: there are no tabs to open a sheet in)"
  }
} else {
  set tabs0 $::tabbed_interface
  set ::tabbed_interface 1
  setup_tabbed_interface ; update
  array set ::t_made {}

  ## T1: THE USER'S CARD. The first tab is inside the block x1; a campaign of three
  ## points runs; while the second point is simulated a sheet is opened in a new tab,
  ## and that tab stays in front until the point has ended (as the file dialog of
  ## File > Open holds it).
  set start [t_reset]
  set R1 [t_newdir r1]
  set st [t_bench $R1 {1 2 3}]
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 2 {
    xschem load_new_window $::OTHER ; update
    set w [cur] ; set ::t_made($w) 1
    t_until {[set u [ase::campaign_under_way]] ; expr {$u eq {} || ![dict get $u sim] || [dict get $u at] != 1}} 15000
    return $w
  }
  set r1 [t_ans ase::campaign_run ngspice $st $NL]
  set W2 $::t_pressed
  check "T1 the first tab is inside a block, a campaign of three points runs, and a sheet is\
 opened in a new tab while the second point is simulated: the campaign runs its three points" \
    [list $start [expr {$W2 ne {.drw} && [string match {.*} $W2]}] [t_res $r1]] [list {.drw 1 0} 1 {done 3 3}]
  check "T1b after the campaign neither window is left marked busy: the first tab's count is\
 0 and the other tab's is 0 (it was 1 and -1)" \
    [list [sem_of .drw] [sem_of $W2]] {0 0}
  check "T1c what the user does next in the first tab: a click on its tab brings it to the\
 front, Ctrl-e goes up to the top sheet, and a click on the other tab switches to it" \
    [t_next .drw $W2] [list .drw 0 $W2]

  ## T2: THE TAB THE CAMPAIGN WAITS IN IS CLOSED WHILE THE POINT RUNS. Nothing is
  ## written into a window that is no longer there, nor into the one that is current
  ## by then.
  t_reset
  xschem load_new_window $THIRD ; update
  set W3 [cur] ; set ::t_made($W3) 1
  set R2 [t_newdir r2]
  set st [t_bench $R2 {1 2 3}]
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 2 {
    set w [cur]
    xschem set_modify 0
    xschem new_schematic destroy $w {} ; update
    t_until {[set u [ase::campaign_under_way]] ; expr {$u eq {} || ![dict get $u sim] || [dict get $u at] != 1}} 15000
    return [list $w [cur]]
  }
  set r2 [t_ans ase::campaign_run ngspice $st $NL]
  check "T2 the campaign is started in a second tab and that tab is closed while a point is\
 simulated: the campaign runs its three points, and the window that is left is not marked\
 (its count is 0, not -1)" \
    [list [expr {$W3 ne {.drw}}] $::t_pressed [t_res $r2] [cur] [sem]] [list 1 [list $W3 .drw] {done 3 3} .drw 0]
  xschem load_new_window $OTHER ; update
  set W4 [cur] ; set ::t_made($W4) 1
  check "T2b and the first tab then works: Ctrl-e goes up, the tabs switch" \
    [t_next .drw $W4] [list .drw 0 $W4]

  ## T3: A RUN THAT IS WAITED FOR (ase::wait), a sheet opened in a new tab meanwhile.
  t_reset
  set id [execute 0 sh -c {sleep 1}]
  after 150 { xschem load_new_window $::OTHER ; update ; set ::W5 [cur] ; set ::t_made($::W5) 1 }
  set ::W5 {}
  ase::wait $id
  check "T3 a run that is waited for (ase::wait) with a sheet opened in a new tab meanwhile:\
 neither window is left marked, and the first tab goes up and switches" \
    [list [expr {$::W5 ne {} && $::W5 ne {.drw}}] [sem_of .drw] [sem_of $::W5] [t_next .drw $::W5]] \
    [list 1 0 0 [list .drw 0 $::W5]]

  ## T4: THE FOREGROUND WAIT OF THE EDITOR (execute_wait), the same tab work.
  t_reset
  after 150 { xschem load_new_window $::OTHER ; update ; set ::W6 [cur] ; set ::t_made($::W6) 1 }
  set ::W6 {}
  execute_wait 0 sh -c {sleep 1}
  check "T4 the editor's own foreground wait (execute_wait) with a sheet opened in a new tab\
 meanwhile: neither window is left marked, and the first tab goes up and switches" \
    [list [expr {$::W6 ne {} && $::W6 ne {.drw}}] [sem_of .drw] [sem_of $::W6] [t_next .drw $::W6]] \
    [list 1 0 0 [list .drw 0 $::W6]]

  ## T6: THE FILE DIALOG OF File > Open, which holds no grab, is up in the first tab;
  ## File > Create new window/tab is used meanwhile; the dialog is cancelled.
  t_reset
  set ::W7 {}
  proc ::t_dlg {t0} {
    if {[winfo exists .load] && [winfo ismapped .load]} {
      xschem new_schematic create ; update
      set ::W7 [cur] ; set ::t_made($::W7) 1
      after 100 {catch {.load.buttons_bot.cancel invoke}}
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 30 [list ::t_dlg $t0] } else { catch {.load.buttons_bot.cancel invoke} }
  }
  after 30 [list ::t_dlg [clock milliseconds]]
  catch {load_file_dialog {Load file} *.sch INITIALLOADDIR}
  update
  check "T6 the file dialog of File > Open is up in the first tab (it holds no grab), a new\
 tab is made with File > Create new window/tab, and the dialog is cancelled: neither window\
 is left marked, and the first tab goes up and switches" \
    [list [expr {$::W7 ne {} && $::W7 ne {.drw}}] [sem_of .drw] [sem_of $::W7] [t_next .drw $::W7]] \
    [list 1 0 0 [list .drw 0 $::W7]]

  ## T7 to T9 (the second reading: by hand in the user's form each of these left the
  ## first tab stuck with no campaign): THREE FORMS OF THE EDITOR THAT HOLD NO GRAB.
  ## The form up in the first tab, File > Create new window/tab, then the form's own
  ## button.
  proc t_form_row {open win press} {
    t_reset
    set ::WD {}
    proc ::t_dlg2 {t0 win press} {
      if {[winfo exists $win] && [winfo ismapped $win]} {
        xschem new_schematic create ; update
        set ::WD [cur] ; set ::t_made($::WD) 1
        after 100 [list catch $press]
        return
      }
      if {[clock milliseconds] - $t0 < 15000} { after 30 [list ::t_dlg2 $t0 $win $press] } else { catch {destroy $win} }
    }
    after 30 [list ::t_dlg2 [clock milliseconds] $win $press]
    catch {uplevel #0 $open}
    ## (a form that does not wait itself has come back already: wait for its end here)
    t_until [list apply {{win} {expr {$::WD ne {} && ![winfo exists $win]}}} $win] 20000
    update
    return [list [expr {$::WD ne {} && $::WD ne {.drw}}] [sem_of .drw] [sem_of $::WD] [t_next .drw $::WD]]
  }
  set r7 [t_form_row property_search .dialog {.dialog.but.cancel invoke}]
  check "T7 Tools > Search is up in the first tab, a new tab is made with File > Create new\
 window/tab, and the form's Cancel is pressed: neither window is left marked, and the first\
 tab goes up and switches" $r7 [list 1 0 0 [list .drw 0 $::WD]]
  set r8 [t_form_row simconf .sim {.sim.bottom.cancel invoke}]
  check "T8 Simulation > Configure simulators and tools, the same tab work, its Cancel:\
 neither window is left marked, and the first tab goes up and switches" \
    $r8 [list 1 0 0 [list .drw 0 $::WD]]
  set r9 [t_form_row color_dim .dim {.dim.ok invoke}]
  check "T9 View > Dim colors, the same tab work, its OK: neither window is left marked, and\
 the first tab goes up and switches" $r9 [list 1 0 0 [list .drw 0 $::WD]]

  ## T5: NO TAB WORK AT ALL: as before.
  t_reset
  set R5 [t_newdir r5]
  set st [t_bench $R5 {1 2}]
  catch {file delete $SLOWF} ; catch {file delete $TALLY}
  set r5 [t_ans ase::campaign_run ngspice $st $NL]
  check "T5 a campaign with no tab work: its points run, the window is free after it and\
 Ctrl-e goes up" \
    [list [t_res $r5] [sem] [lrange [t_next .drw .drw] 0 1]] \
    {{done 2 2} 0 {.drw 0}}

  t_reset
  catch {xschem go_back} ; update
  set ::tabbed_interface $tabs0
  catch {setup_tabbed_interface} ; update
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {xschem set_modify 0}
t_finish
