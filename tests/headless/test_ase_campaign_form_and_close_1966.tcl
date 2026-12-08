# test_ase_campaign_form_and_close_1966.tcl -- issue 1966: the Campaign form keeps
# its two button rows in view, a box that asks comes above the form, and the main
# window's close button asks `Save State?`.
#
# The user's answers of 7 December 2026: "The form keeps its buttons in view at
# that size", "A box that asks comes above the form" and "The close button asks
# `Save State?`, as File > `Quit Xschem` does".
#
#   CE  both arms: `xschem get close_ends`, what the close button asks first.
#   CF  on a display: the Campaign form dragged short, given back, and made to
#       grow in a small room of the screen: where OK, Cancel, Run Campaign and
#       Stop are, by the pixels of the buttons.
#   BX  on a display: a box of tk_messageBox, and the editor's own question about
#       unsaved edits, with the Campaign form holding the keyboard: the box is
#       above the form (under a window manager that maps a new window under the
#       window with the keyboard; with none the rows hold on the code before too).
#   CB  on a display: the close button of the main window with an unsaved session:
#       `Save State?` first, Cancel leaves everything, No goes on to the editor's
#       question, whose Cancel leaves the session window too; no unsaved session,
#       no question. `exit` is a stand-in that counts, so the close can be read.
#       `skip:` without a display.
#
# The simulator is a stand-in script and is not started; every wait is a poll
# with a bound.
set ::autosave_backup 0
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
set scratch [test_scratch campform1966]
catch {test_sim_registry_isolate}

## a product proc's answer, or what it raised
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

if {[catch {

## ── THE STAND-IN SIMULATOR ─────────────────────────────────────────────────────
## It counts the decks it was handed. A point (a deck in a folder `shard-NNNN`) takes
## the seconds the file `slow` names; an ordinary run of the bench lasts for as long
## as the file `slowrun` is there (a minute at most), so a row ends it when it has
## pressed. A
## point for which the folder `errors` holds a file of its name (or the file `all`)
## prints that file as its output and ends with exit code 1; `@DIR@` in it stands for
## the point's own folder. A run that ends well writes the canned results file where
## the deck's `write` line says and, when the file `measv` names a value, a
## measurement `vavg` of that value beside it.
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set TALLY [file join $scratch tally.txt]
set SLOWF [file join $scratch slow]
set SLOWRUN [file join $scratch slowrun]
set MEASV [file join $scratch measv]
set ERRD [file join $scratch errors]
file mkdir $ERRD
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
d=`dirname "$deck"`
sid=`basename "$d"`
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*) pt=1 ;; *) pt=0 ;; esac
if [ $pt = 1 ] && [ -f @SLOWF@ ]; then sleep `cat @SLOWF@`; fi
hold=0
if [ $pt = 0 ]; then case "$deck" in */bench_ase.spice) hold=1 ;; esac; fi
if [ $hold = 1 ] && [ -f @SLOWRUN@ ]; then
  n=0
  while [ -f @SLOWRUN@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done
fi
ef=
if [ $pt = 1 ]; then
  if [ -f @ERRD@/$sid ]; then ef=@ERRD@/$sid; elif [ -f @ERRD@/all ]; then ef=@ERRD@/all; fi
fi
if [ -n "$ef" ]; then
  sed -e "s|@DIR@|$d|g" "$ef"
  exit 1
fi
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
if [ -f @MEASV@ ]; then printf 'ASE-MEAS\nvavg = %s\n' "`cat @MEASV@`" > "$d/bench_ase.meas"; fi
echo CAMP1966-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF @SLOWRUN@ $SLOWRUN \
                    @MEASV@ $MEASV @ERRD@ $ERRD] $STUB] 0755
catch {ase::sim_register camp1966 [file join $BIN campsim]}
catch {ase::sim_select camp1966}
## how many decks the simulator was handed: {of points, of ordinary runs of the
## bench}. A deck that is neither (the capability probe's) is not a run.
proc t_tally {} {
  global TALLY
  set p 0 ; set o 0
  if {[file isfile $TALLY]} {
    foreach l [split [string trim [t_rd $TALLY]] "\n"] {
      if {$l eq {}} { continue }
      if {[string match {*shard-*} $l]} { incr p } \
      elseif {[file tail $l] eq {bench_ase.spice}} { incr o } \
      else { set ::t_other([file tail $l]) 1 }
    }
  }
  return [list $p $o]
}
proc t_errors {pairs} {
  global ERRD
  foreach f [glob -nocomplain -directory $ERRD *] { file delete $f }
  foreach {name line} $pairs { t_wr [file join $ERRD $name] "$line\n" }
}

## ── THE BENCH ──────────────────────────────────────────────────────────────────
set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 400 -300 500 -300 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {devices/gnd} 510 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 450 -330 0 0 {name=lA lab=A}
}
file mkdir [file join $scratch glib bench schematic]
t_wr [file join $scratch glib bench schematic bench.sch] $GSCH
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
proc t_bench {rundir sweep {meas {}}} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name camp1966}
  dict set st sweep $sweep
  dict set st measurements $meas
  ase::session_update $gkey $st
  return $st
}
proc t_axis {vals} { return [dict create enabled 1 axes [list [list kind var name rload values $vals]]] }
set MEAS [list [dict create name vavg kind avg enabled 1 analysis op target v(a)]]
set NL "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"
proc t_newdir {name} {
  global scratch
  set d [file join $scratch $name]
  file delete -force $d ; file mkdir $d
  return $d
}
## the rows of the index file as it is ON DISK: read here, not by the product
proc t_index {rundir} {
  set t [t_rd [file join $rundir campaign index.tsv]]
  set o {}
  foreach l [split [string trimright $t "\n"] "\n"] {
    if {[string index $l 0] eq {#}} { continue }
    lappend o [split $l "\t"]
  }
  return [lrange $o 1 end]
}
## everything the Command window is told, while `script` runs
proc t_echoed {script} {
  set ::t_echo {}
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
  set rc [catch {uplevel #0 $script} r]
  rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
  if {$rc} { return "RAISED:$r" }
  return $r
}
## of what was echoed, the lines that say a failure or a stop, the run directory as <RUN>
proc t_said {rundir} {
  set o {}
  foreach l $::t_echo {
    if {[string match {*fail*} $l] || [string match {*stopped*} $l]
        || [string match {ase: simulation finished*} $l]} {
      lappend o [string map [list $rundir <RUN>] $l]
    }
  }
  return $o
}
## the comment lines of the index file ON DISK that name stopped points
proc t_index_stopline {rundir} {
  set o {}
  foreach l [split [t_rd [file join $rundir campaign index.tsv]] "\n"] {
    if {[string match {#*stopped*} $l]} { lappend o $l }
  }
  return $o
}
## columns shard, exit, raw and the measurement of every row of the index on disk
proc t_cols {rundir} {
  set o {}
  foreach r [t_index $rundir] { lappend o [list [lindex $r 0] [lindex $r 2] [lindex $r 3] [lindex $r 4]] }
  return $o
}
## runs `script` once, when the simulator of point `k` (1-based) of the campaign
## under way runs. On code that cannot say which simulator runs, when the stand-in
## was handed that point's deck.
proc t_when_point {k script} {
  set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
  proc ::t_press {} [string map [list @K@ $k @SCRIPT@ $script] {
    if {$::t_pressed ne {}} { return }
    set ok [expr {[lindex [t_tally] 0] >= @K@}]
    if {$ok && ![catch {ase::campaign_under_way} u]} {
      set ok [expr {$u ne {} && [dict get $u at] == @K@ - 1 && [dict get $u sim]}]
    }
    if {$ok} {
      set ::t_pressed [t_ans apply {{} {@SCRIPT@}}]
      if {$::t_pressed eq {}} { set ::t_pressed NOTHING }
      return
    }
    if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press }
  }]
  after 30 ::t_press
}
## the last line of a point's log ON DISK, its seconds left out
proc t_foot {rundir sid} {
  set t [string trimright [t_rd [file join $rundir campaign $sid bench_ase.log]] "\n"]
  set l [lindex [split $t "\n"] end]
  regsub {after [0-9.]+ s} $l {after T s} l
  return $l
}
proc t_res {r} {
  set o {}
  foreach k {status ran of stopped} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
set SIM ngspice

## ── CE: WHAT THE CLOSE BUTTON ASKS FIRST ───────────────────────────────────────
check "CE1 with one window open, `xschem exit closewindow` would end xschem: `xschem get close_ends` is 1" \
  [t_ans xschem get close_ends] 1
## issue 1997: a close that ends xschem takes Quit's road (quit_xschem, stood in for here: the
## real one would end the suite) and tells its caller that nothing is left to do
set ::t_quits 0
rename ::quit_xschem ::t_real_quit_xschem
proc ::quit_xschem {args} { incr ::t_quits ; return }
check "CE2 the close button's own question, when the close ends xschem: it hands the close to File > Quit Xschem's road (quit_xschem, once), answers that nothing is left to do, and no box of a campaign is up" \
  [list [t_ans session_close_ask] $::t_quits [expr {[info commands winfo] ne {} && [winfo exists .asecampquit]}]] {0 1 0}
rename ::quit_xschem {} ; rename ::t_real_quit_xschem ::quit_xschem

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: CE3 CF1 CF2 CF2b CF5 CF6 CF3 CF4 BX1 BX2 BX3 BX4 CB1 CB1b CB2 CB3 CB6 CB7 CB8 CB9 CB10 CB4 CB5 the Campaign form's buttons, the box above the form, the close button's Save State? (no DISPLAY)"
} else {
  set GRUN [t_newdir grun]
  t_bench $GRUN [t_axis {1 2 3 4}] $MEAS
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  catch {ase::ui::camp_cancel $gkey}
  ase::ui::campaign_dialog $gkey
  t_until [list winfo ismapped $gw] 8000
  update
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }

  ## a second tab beside the main window's sheet: the close button closes a tab
  set ce3a [t_ans xschem new_schematic create {} {} {}] ; update
  set ce3w [xschem get current_win_path]
  set ce3 [t_ans xschem get close_ends]
  catch {xschem new_schematic switch .drw}
  set ce3b [t_ans xschem get close_ends]
  catch {xschem new_schematic switch $ce3w}
  catch {xschem new_schematic destroy [xschem get current_win_path] {}} ; update
  catch {xschem new_schematic switch .drw}
  check "CE3 with a second tab open the close button closes a tab and xschem stays: close_ends is 0 in the tab and in the main window's sheet, and 1 again when the tab is gone" \
    [list [expr {$ce3w ne {.drw}}] $ce3 $ce3b [t_ans xschem get close_ends]] {1 0 0 1}

  ## ── CF: THE FORM'S BUTTONS ───────────────────────────────────────────────────
  ## 1 for each of OK, Cancel, Run Campaign, Stop that is drawn whole inside the
  ## form's own window and on the screen (by the pixels of the button)
  proc t_inform {} {
    global gw
    update
    set o {}
    set fy0 [winfo rooty $gw] ; set fy1 [expr {$fy0 + [winfo height $gw]}]
    foreach b [list $gw.btns.proceed $gw.btns.cancel $gw.btns2.run $gw.btns2.stop] {
      set y0 [winfo rooty $b] ; set y1 [expr {$y0 + [winfo height $b]}]
      lappend o [expr {[winfo viewable $b] && $y0 >= $fy0 && $y1 <= $fy1
                       && $y1 <= [winfo screenheight .] ? 1 : 0}]
    }
    return $o
  }
  proc t_inform_is {want} { return [expr {[t_inform] eq $want}] }
  check "CF1 the form as it opens: OK, Cancel, Run Campaign and Stop are whole inside it" [t_inform] {1 1 1 1}
  set h0 [winfo height $gw]
  ## shorter than the table of the axes can give back, so rows must scroll
  set short [expr {$h0 - [winfo height $gw.ax.tv] - 90}]
  wm geometry $gw [winfo width $gw]x$short ; update
  t_until [list expr "\[winfo height $gw\] == $short"] 5000
  t_until {t_inform_is {1 1 1 1}} 5000
  check "CF2 the form dragged shorter than its rows by the table's height and 90 lines more: the four buttons are still whole inside it (the rows above them scroll)" \
    [list [expr {[winfo height $gw] == $short}] [t_inform]] {1 {1 1 1 1}}
  ## the wheel over a row of the short form scrolls the rows above the buttons
  set wy0 [winfo rooty $gw.sd]
  foreach i {1 2 3} { event generate $gw.sd.l <Button-5> ; update }
  t_until [list expr "\[winfo rooty $gw.sd\] < $wy0"] 3000
  check "CF2b the wheel turned down over the short form: the rows above the buttons move up, the four buttons stay" \
    [list [expr {[winfo rooty $gw.sd] < $wy0}] [t_inform]] {1 {1 1 1 1}}
  ## the second pass: while the form scrolls, the seed row's sentence is whole (it takes
  ## lines; nothing of it is under the form's scrollbar or cut by it), the form's
  ## scrollbar is no Tab stop, and the wheel over the table of the axes is the table's
  proc t_seed_whole {} {
    global gw
    update
    set l $gw.sd.why ; set sb $gw.fitsb
    if {![winfo exists $sb] || ![winfo ismapped $sb]} { return NOSCROLLBAR }
    return [expr {[winfo rootx $l] + [winfo width $l] <= [winfo rootx $sb]
                  && [winfo width $l] >= [winfo reqwidth $l] ? 1 : 0}]
  }
  t_until {expr {[t_seed_whole] eq {1}}} 4000
  check "CF5 while the short form scrolls: the sentence of the seed row has the width its text asks for and ends left of the form's scrollbar; the scrollbar is not a Tab stop" \
    [list [t_seed_whole] [t_ans $gw.fitsb cget -takefocus]] {1 0}
  set wy1 [winfo rooty $gw.sd]
  foreach i {1 2 3} { event generate $gw.ax.tv <Button-4> ; update }
  after 300 ; update
  check "CF6 the wheel turned up over the table of the axes while the form is scrolled down: the form does not move (the wheel there is the table's)" \
    [list [expr {$wy1 < $wy0}] [expr {[winfo rooty $gw.sd] == $wy1}]] {1 1}
  wm geometry $gw {} ; update
  t_until [list expr "\[winfo height $gw\] >= $h0"] 5000
  t_until {t_inform_is {1 1 1 1}} 5000
  check "CF3 the drag given back: the form has its rows' height again, the four buttons whole, and the seed row's sentence on one line again" \
    [list [expr {[winfo height $gw] >= $h0}] [t_inform] [$gw.sd.why cget -wraplength]] {1 {1 1 1 1} 0}
  ## the note grows by the product's own road (the form with no axis has one
  ## sentence, with an axis the notes of its campaign) where the room of the
  ## screen ends 30 lines under the form as it stands (a small screen)
  set ::ase::ui::dlg($gkey,camp,axes) {}
  catch {ase::ui::camp_sync $gkey} ; update
  wm geometry $gw {} ; update
  t_until [list expr "\[winfo height $gw\] == \[winfo reqheight $gw\]"] 5000
  set hA [winfo reqheight $gw]
  set ::t_Y1 [expr {[winfo rooty $gw] + [winfo height $gw] + 30}]
  set roombody [info body ase::ui::fit_room]
  proc ase::ui::fit_room {top} { return [list [winfo vrooty $top] $::t_Y1] }
  set ::ase::ui::dlg($gkey,camp,axes) [list {kind temp values {27 30}}]
  catch {ase::ui::camp_sync $gkey} ; update
  set hB [winfo reqheight $gw]
  proc t_inroom {} {
    global gw
    update
    set b $gw.btns.proceed
    return [expr {[winfo rooty $b] + [winfo height $b] <= $::t_Y1 ? 1 : 0}]
  }
  t_until {t_inroom} 6000
  check "CF4 the note grows by the notes of a campaign where the screen's room ends 30 lines under the form: the form asks for more than that, OK still ends inside the room, and the four buttons are whole inside the form" \
    [list [expr {$hB > $hA + 30}] [t_inroom] [t_inform]] {1 1 {1 1 1 1}}
  proc ase::ui::fit_room {top} $roombody
  wm geometry $gw {} ; update

  ## ── BX: A BOX THAT ASKS, WITH THE FORM HOLDING THE KEYBOARD ──────────────────
  ## answers the box `path` with its button `btn` when the box is above the form,
  ## or after a bound; ::t_box is what was read: {mapped, above the form}
  proc t_box_poll {path btn t0} {
    global gw
    if {![winfo exists $path] || ![winfo ismapped $path]} {
      if {[clock milliseconds] - $t0 < 15000} { after 40 [list t_box_poll $path $btn $t0] }
      return
    }
    set above [t_ans wm stackorder $path isabove $gw]
    if {$above ne {1} && [clock milliseconds] - $t0 < 4000} {
      after 40 [list t_box_poll $path $btn $t0] ; return
    }
    set ::t_box [list 1 $above]
    catch {$path.$btn invoke}
  }
  proc t_formlast {} { global gw ; raise $gw ; focus -force $gw ; update ; after 200 ; update }
  t_formlast
  set ::t_box NOBOX
  after 40 [list t_box_poll .__tk__messagebox cancel [clock milliseconds]]
  set bx1 [t_ans tk_messageBox -type okcancel -parent . -message {a question of the editor}]
  check "BX1 a box of tk_messageBox while the Campaign form holds the keyboard: the box is above the form, and its answer comes back" \
    [list $::t_box $bx1] {{1 1} cancel}
  catch {xschem set_modify 1}
  t_formlast
  set ::t_box NOBOX
  after 40 [list t_box_poll .__tk__messagebox cancel [clock milliseconds]]
  set bx2 [t_ans xschem ask_unsaved]
  check "BX2 the editor's own question about unsaved edits (the one every close asks), the form holding the keyboard: above the form; Cancel answers 0 and the sheet keeps its edit" \
    [list $::t_box $bx2 [xschem get modified]] {{1 1} 0 1}
  catch {xschem set_modify 0}
  ## the second pass: ANOTHER PROGRAM holds the keyboard, its window over most of the
  ## screen; a box of xschem comes from a timer, where that window is. The other program says in a file
  ## whether anything stands over its window.
  set wish [auto_execok wish]
  if {$wish eq {}} {
    puts "skip: BX3 BX4 a box while another program holds the keyboard (no wish to be the other program)"
  } else {
    set OVIS [file join $scratch other.vis] ; set OSTOP [file join $scratch other.stop]
    catch {file delete $OVIS $OSTOP}
    t_wr [file join $scratch other.tcl] [string map [list @VIS@ $OVIS @STOP@ $OSTOP] {
      wm title . {ANOTHER PROGRAM}
      wm geometry . [expr {[winfo screenwidth .] - 300}]x[expr {[winfo screenheight .] - 300}]+100+100
      pack [entry .e -width 40] -padx 20 -pady 20
      proc say {s} { set f [open {@VIS@} w] ; puts $f $s ; close $f }
      bind . <Visibility> {if {"%W" eq "."} {say %s}}
      proc tick {} { if {[file exists {@STOP@}]} exit ; after 100 tick }
      update ; raise . ; focus -force .e ; tick
      after 60000 exit
    }]
    set opipe [open "|$wish [file join $scratch other.tcl]" r]
    proc t_ovis {} { global OVIS ; return [string trim [t_rd $OVIS]] }
    ## the other program is up, nothing over its window, and xschem has lost the keyboard
    t_until {expr {[t_ovis] eq {VisibilityUnobscured} && [focus -displayof .] eq {}}} 15000
    set bx3a [list [t_ovis] [focus -displayof .]]
    after 50 {catch {alert_ {a sentence from a job in the background} +400+400 1 0}}
    t_until {winfo exists .alert} 5000
    t_until {expr {[winfo exists .alert] && [winfo ismapped .alert]}} 5000
    ## the events of a second and a half: a raise the product made would have come
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 1500} { update ; after 40 }
    check "BX3 another program holds the keyboard and an Alert of xschem comes from a timer where that program's window is: the Alert is up and nothing stands over the other program's window" \
      [list $bx3a [expr {[winfo exists .alert] && [winfo ismapped .alert]}] [t_ovis]] \
      [list {VisibilityUnobscured {}} 1 VisibilityUnobscured]
    ## the other program goes; the Campaign form takes the keyboard: the waiting box comes above it
    t_wr $OSTOP stop
    catch {close $opipe}
    t_formlast
    set bx4 0
    if {[winfo exists .alert]} { set bx4 [t_until [list expr "\[wm stackorder .alert isabove $gw\]"] 6000] }
    check "BX4 the other program gone and the Campaign form clicked: the Alert that was waiting comes above the form" $bx4 1
    catch {destroy .alert}
    catch {xschem set semaphore 0}
    update
  }

  ## ── CB: THE CLOSE BUTTON ─────────────────────────────────────────────────────
  rename ::exit ::t_real_exit
  proc ::exit {args} { lappend ::t_exits $args }
  ## the boxes that come up at a close, each answered with the next of `answers`
  ## ({box button} pairs by kind: s = Save State?, e = the editor's question)
  ## the `Save State?` box of any session window that is up, or nothing
  set ::t_tops [list $gtop]
  proc t_askbox {} {
    foreach t $::t_tops { if {[winfo exists $t.askclose]} { return $t.askclose } }
    return {}
  }
  proc t_close_poll {t0} {
    if {![llength $::t_answers]} { return }
    set a [t_askbox] ; set m .__tk__messagebox
    if {$a ne {} && [winfo ismapped $a]} {
      ## read at the second sighting: the box has then taken the keyboard
      if {![info exists ::t_sight($a)]} { set ::t_sight($a) 1 ; after 150 [list t_close_poll $t0] ; return }
      unset ::t_sight($a)
      set inview [expr {[winfo viewable $a] && [winfo rootx $a] >= 0 && [winfo rooty $a] >= 0
        && [winfo rootx $a] + [winfo width $a] <= [winfo screenwidth .]
        && [winfo rooty $a] + [winfo height $a] <= [winfo screenheight .] ? 1 : 0}]
      lappend ::t_seen [wm title $a]
      lappend ::t_view [list $inview [string match $a* [focus]]]
      set b [lindex $::t_answers 0] ; set ::t_answers [lrange $::t_answers 1 end]
      catch {$a.btns.$b invoke}
    } elseif {$a ne {} && [clock milliseconds] - $t0 > 6000} {
      ## a box that is there and was never mapped: nobody could answer it
      lappend ::t_seen UNSEEN ; set ::t_answers {}
      catch {destroy $a}
      return
    } elseif {[winfo exists $m] && [winfo ismapped $m]} {
      lappend ::t_seen UNSAVED
      set b [lindex $::t_answers 0] ; set ::t_answers [lrange $::t_answers 1 end]
      catch {$m.$b invoke}
    } elseif {[winfo exists .dialog.f1.b1] && [winfo ismapped .dialog]} {
      ## issue 1997: the sheet's question at the close button is the box `Ask Save`
      lappend ::t_seen ASKSAVE
      set b [lindex $::t_answers 0] ; set ::t_answers [lrange $::t_answers 1 end]
      catch {.dialog.f1.[dict get {yes b1 cancel b2 no b3} $b] invoke}
    }
    if {[clock milliseconds] - $t0 < 15000} { after 60 [list t_close_poll $t0] }
  }
  ## File > Quit Xschem, its boxes answered the same way
  proc t_quit {answers} {
    set ::t_seen {} ; set ::t_exits {} ; set ::t_answers $answers ; set ::t_view {}
    after 60 [list t_close_poll [clock milliseconds]]
    catch {quit_xschem}
    update
    set ::t_answers {}
    return [list $::t_seen [llength $::t_exits]]
  }
  proc t_close {answers} {
    set ::t_seen {} ; set ::t_exits {} ; set ::t_answers $answers ; set ::t_view {}
    after 60 [list t_close_poll [clock milliseconds]]
    uplevel #0 [wm protocol . WM_DELETE_WINDOW]
    update
    set ::t_answers {}
    return [list $::t_seen [llength $::t_exits]]
  }
  proc t_state {} {
    global gtop gkey gw
    return [list [winfo exists $gtop] [t_ans ase::session_dirty $gkey] [winfo exists $gw] [xschem get modified]]
  }
  t_bench $GRUN [t_axis {1 2}] $MEAS
  set cb0 [t_state]
  ## the main window clicked last, as the press of its close button leaves it
  raise . ; focus -force . ; update ; after 200 ; update
  set so0 [wm stackorder .]
  set cb1 [t_close {cancel}]
  set so1 [t_until [list expr "\[wm stackorder .\] eq {$so0}"] 4000]
  check "CB1 the close button with an unsaved session and a clean sheet: `Save State?` is asked; Cancel: xschem is not ended, the session window, its unsaved mark and the Campaign form are as they were, and the windows are stacked as they were (the main window still above the session window)" \
    [list $cb0 $cb1 [t_state] $so1 [t_ans wm stackorder . isabove $gtop]] {{1 1 1 0} {{{Save State?}} 0} {1 1 1 0} 1 1}
  ## the close button has another script with the tabbed interface the other way
  set tab0 $::tabbed_interface
  set ::tabbed_interface [expr {!$tab0}] ; setup_tabbed_interface ; update
  set cb1b [t_close {cancel}]
  set ::tabbed_interface $tab0 ; setup_tabbed_interface ; update
  check "CB1b the same with the tabbed interface switched the other way (the close button's other script): `Save State?` is asked, Cancel leaves everything" \
    [list $cb1b [t_state]] {{{{Save State?}} 0} {1 1 1 0}}
  catch {xschem set_modify 1}
  set cb2 [t_close {no cancel}]
  check "CB2 the same with an unsaved edit on the sheet (issue 1997: Quit's order): the sheet's `Ask Save` first, No; then `Save State?`, Cancel: xschem is not ended, and the session window, its unsaved mark, the form and the sheet's edit are all as they were" \
    [list $cb2 [t_state]] {{{ASKSAVE {Save State?}} 0} {1 1 1 1}}
  set cb3 [t_close {no no}]
  check "CB3 No at the sheet's `Ask Save` and No at `Save State?`: xschem is ended, once" $cb3 {{ASKSAVE {Save State?}} 1}
  catch {xschem set_modify 0}
  ## the closing pass: THE SESSION WINDOW MINIMIZED. The box was a transient of the
  ## session window and was never mapped: nothing came up and xschem took no click.
  wm iconify $gtop ; update
  t_until [list expr "\[wm state $gtop\] eq {iconic}"] 5000
  set cb6 [t_close {cancel}]
  check "CB6 the session window minimized, the close button: `Save State?` comes up, whole on the screen, with the keyboard; Cancel: xschem is not ended, the session window is still minimized and unsaved" \
    [list $cb6 $::t_view [wm state $gtop] [t_ans ase::session_dirty $gkey]] [list {{{Save State?}} 0} {{1 1}} iconic 1]
  set cb7 [t_quit {cancel}]
  check "CB7 the same at File > Quit Xschem: the box comes up, whole on the screen, with the keyboard; Cancel: xschem is not ended, the session window still minimized" \
    [list $cb7 $::t_view [wm state $gtop]] [list {{{Save State?}} 0} {{1 1}} iconic]
  ## a second session on the bench, unsaved, minimized too
  set gtop2 {}
  catch {
    library_new_view glib bench ngspice_state2 ngspice_state2
    set gkey2 [ase::session_key glib bench ngspice_state2]
    ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
    ase::open_state glib bench ngspice_state2
    update
    set gtop2 [ase::ui::window_for $gkey2]
    set st2 [ase::session_state $gkey2]
    dict set st2 rundir $GRUN ; dict set st2 analyses {{type op enabled 1}}
    ase::session_update $gkey2 $st2
  }
  if {$gtop2 eq {} || ![winfo exists $gtop2] || [t_ans ase::session_dirty $gkey2] ne {1}} {
    puts "skip: CB8 CB9 CB10 two unsaved sessions, both minimized (the fixture gave no second unsaved session window)"
  } else {
    set ::t_tops [list $gtop $gtop2]
    wm iconify $gtop2 ; update
    t_until [list expr "\[wm state $gtop2\] eq {iconic}"] 5000
    set cb8 [t_close {no cancel}]
    check "CB8 two unsaved sessions, both windows minimized, the close button: one `Save State?` for each, each whole on the screen with the keyboard; No, then Cancel: xschem is not ended, both windows still minimized and unsaved" \
      [list $cb8 $::t_view [wm state $gtop] [wm state $gtop2] [t_ans ase::session_dirty $gkey] [t_ans ase::session_dirty $gkey2]] \
      [list {{{Save State?} {Save State?}} 0} {{1 1} {1 1}} iconic iconic 1 1]
    set cb9 [t_quit {cancel}]
    check "CB9 the same two at File > Quit Xschem: the first question comes up in view with the keyboard; Cancel: xschem is not ended" \
      [list $cb9 $::t_view [wm state $gtop] [wm state $gtop2]] [list {{{Save State?}} 0} {{1 1}} iconic iconic]
    set cb10 [t_close {no no}]
    check "CB10 No at both questions of the close button: xschem is ended, once" $cb10 {{{Save State?} {Save State?}} 1}
    catch {ase::ui::close $gkey2} ; update
    set ::t_tops [list $gtop]
  }
  wm deiconify $gtop ; update
  t_until [list expr "\[wm state $gtop\] eq {normal} && \[winfo ismapped $gtop\]"] 5000
  ## no unsaved session: the window's own close (Save State? No) closes it
  after 60 [list t_close_poll [clock milliseconds]]
  set ::t_seen {} ; set ::t_answers {no}
  catch {ase::ui::close_request $gkey} ; update
  set ::t_answers {}
  set cb4 [t_close {cancel cancel}]
  check "CB4 with no session window open and a clean sheet the close button asks nothing and ends xschem" \
    [list [winfo exists $gtop] $cb4] {0 {{} 1}}
  rename ::exit {} ; rename ::t_real_exit ::exit
  check "CB5 nothing raised in the background" $::t_bg {}
}

} err]} {
  catch { if {[info commands ::t_real_exit] ne {}} { rename ::exit {} ; rename ::t_real_exit ::exit } }
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
