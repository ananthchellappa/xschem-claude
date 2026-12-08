## test_ase_campaign_form_follows_1940.tcl -- issue 1940, three things in ASE-L's windows:
##   A. an open Campaign form follows a change of the analyses (its refusal goes and
##      `Run Campaign` comes live without the form being closed);
##   S. the Scatter picture of Campaign Results shows the labels of its two axes whole;
##   E. Export for Optimizer, `Re-run Point` and Find in design say a failure in the
##      session window too (`Status: Error` and the sentence over the status bar).
##
## Run:  tests/headless/run_suites.sh test_ase_campaign_form_follows_1940
##
## WHAT THE USER MET (the second reader of issue 1932, 6 December 2026).
##   A. No analysis enabled, Simulation > `Campaign…` open with an axis: the note read
##      `no analysis is enabled, so every shard would run nothing: enable one in
##      Analyses > Choose…` and `Run Campaign` was greyed. Analyses > Choose…, Enable,
##      OK: the form still said so, with the button greyed, until it was closed and
##      opened again (and `Cancel` there lost an axis not yet stored).
##   S. The two labels of the Scatter's Y axis were cut at the left: `6865` and `5525`
##      where the values are 1.16865 and 1.15525.
##   E. Tools > Export for Optimizer… that wrote nothing said why in the Command window
##      alone and the session window went on reading `Status: Ready`; so did `Re-run
##      Point` with no point selected and a Find in design that could not be done.
##
## THE USER'S CHOICES (6 December 2026): "The open form sees the change of the
## analyses"; "The Scatter's axis labels are shown whole"; "These entries say it in
## the session window too".
##
## Every row reads widgets on a display; with none the suite prints one `skip:` line.
## The simulator is a stand-in script, so no row needs a simulator or a quiet machine.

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
set scratch [test_scratch campfollow1940]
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
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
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

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: A1 A2 A3 A4 A5 A6 A7 A8 S1 S2 S3 S4 S5 S6 S7 S8 E1 E2 E3 E4 E4b E5 E6 E7 E8 E8b E9 R1 B1 B2 B3 B4 B5 X1 X2 X3 X4 Y1 Y2 Y3 Y4 Z1 Z2 Z3 the Campaign form, the Campaign Results window and the session window's status line on a display (no DISPLAY)"
} else {

## ── THE STAND-IN SIMULATOR (as in test_ase_run_campaign_checks_1932) ───────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
## A run can be HELD: while the file `hold` is there the stand-in does not end (it
## writes `started` first), so a row acts during a run for as long as it needs and
## then takes the file away. No row waits a fixed time for a run. (The stand-in gives
## up by itself after two minutes, should a row die.)
set HOLDF [file join $scratch hold]
set STARTF [file join $scratch started]
## ...and it ends with the exit code the file `exitcode` names (a run that fails)
set EXITF [file join $scratch exitcode]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo CAMP1940-STUB-RAN
if [ -f @HOLDF@ ]; then
  echo started > @STARTF@
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.2; n=`expr $n + 1`; done
fi
if [ -f @EXITF@ ]; then exit `cat @EXITF@`; fi
exit 0
}
t_wr [file join $BIN campsim] [string map [list @RAW@ $RAWF @HOLDF@ $HOLDF @STARTF@ $STARTF @EXITF@ $EXITF] $STUB] 0755
catch {ase::sim_register camp1940 [file join $BIN campsim]}
catch {ase::sim_select camp1940}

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
set GRUN [file join $scratch grun]
file mkdir $GRUN
## the bench: a run directory, its analyses, a campaign
proc t_bench {rundir analyses sweep} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses $analyses
  dict set st sim_entry {name camp1940}
  dict set st sweep $sweep
  dict set st variables {{name myres value 1k}}
  dict set st outputs {}
  dict set st measurements {}
  ase::session_update $gkey $st
  return $st
}
set AX_RES {kind var name myres values {1k 2k}}
set NOANA {no analysis is enabled, so every shard would run nothing: enable one in Analyses > Choose…}

rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }

## the design in a window of its own, so that the doors that reach the design find it
xschem load -gui [file join $scratch glib bench schematic bench.sch]
update
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
set gw $gtop.camp
set rw $gtop.campres
proc t_open {} {
  global gkey gw
  catch {ase::ui::camp_cancel $gkey}
  ase::ui::campaign_dialog $gkey
  t_until [list winfo ismapped $gw] 8000
  update
}
proc t_note {} { global gw ; return [split [$gw.note cget -text] "\n"] }
## `normal` when the button can be pressed, `disabled` when it is greyed: a button the
## pointer rests on reads `active`, and where the pointer rests follows the cases run
## before this one
proc t_can {w} { return [expr {[$w cget -state] ne {disabled} ? {normal} : {disabled}}] }
proc t_run_state {} { global gw ; return [t_can $gw.btns2.run] }
proc t_axes {} { global gw ; set o {} ; foreach i [$gw.ax.tv children {}] { lappend o [lindex [$gw.ax.tv item $i -values] 1] } ; return $o }
## is `w` wholly inside its toplevel and its toplevel's lower edge on the screen
proc t_inview {w} {
  update idletasks
  if {![winfo exists $w] || ![winfo ismapped $w]} { return 0 }
  set top [winfo toplevel $w]
  set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
  if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return 0 }
  return [expr {[winfo rooty $w] + [winfo height $w] <= [winfo screenheight $w]}]
}
## the form as the user reads it after a click: is a refusal of the analyses in the
## note, the state of Run Campaign, the axes of the table, the Seed field, and
## whether the form is still up with its buttons in view
proc t_form {} {
  global gw NOANA
  update
  if {![winfo exists $gw]} { return GONE }
  return [list [expr {$NOANA in [t_note]}] [t_run_state] [t_axes] [$gw.sd.e get] \
            [t_inview $gw.btns2.run] [t_inview $gw.btns.proceed] [t_inview $gw.note]]
}
## a click on a cell of the Analyses pane, as a hand makes it
proc t_pane_click {row colname} {
  global gtop
  set tv $gtop.body.ana.tv
  update
  set ci [expr {[lsearch -exact [$tv cget -columns] $colname] + 1}]
  set bb [$tv bbox $row #$ci]
  if {[llength $bb] != 4} { return NOCELL }
  lassign $bb x y w h
  set px [expr {$x + $w / 2}] ; set py [expr {$y + $h / 2}]
  ## two clicks of a row are never one double click: each has a time of its own
  incr ::t_time 5000
  event generate $tv <ButtonPress-1> -x $px -y $py -time $::t_time
  event generate $tv <ButtonRelease-1> -x $px -y $py -time [expr {$::t_time + 50}]
  update
  return ok
}
set ::t_time 100000
proc t_enabled {} {
  global gkey
  set o {}
  foreach a [ase::state_get [ase::session_state $gkey] analyses] {
    lappend o [list [dict get $a type] [ase::state_get $a enabled 0]]
  }
  return $o
}

## the status word and its colour, as the bar shows them
proc t_sc {} { global gtop ; update ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
proc t_why0 {} { global gkey ; return [ase::ui::status_why_text $gkey] }
set IDLE $::ase::ui::idlebg($gkey)

## B1 (the third pass): NOTHING HAS RUN YET. A Find that fails says its sentence
## (Status: Error, red); a Find that answers lifts it: the bar shows what it showed.
t_bench $GRUN {{type op enabled 1}} {}
ase::ui::populate $gkey
update
set b1 [list [t_sc]]
t_ans ase::ui::var_find $gkey 0 no_such_variable
update
lappend b1 [t_sc] [string match {ase: Find in design — no_such_variable is not a variable*} [t_why0]]
$gtop.body.vars.tv selection set 0
t_ans ase::ui::var_find $gkey
update
lappend b1 [t_sc] [t_why0]
check "B1 nothing run yet, the status the resting Ready: a Find that fails reads\
 Status: Error in red with its sentence; a Find that answers: the resting Ready\
 in its colour again, no sentence" \
  $b1 [list [list {Status: Ready} $IDLE] {{Status: Error} red} 1 [list {Status: Ready} $IDLE] {}]

## ── A: THE OPEN FORM FOLLOWS THE ANALYSES ──────────────────────────────────────
## A1: the card. No analysis enabled, the form open; an axis added in the form (not
## stored yet) and a Seed typed. The analysis is enabled by a click in the Analyses
## pane of the session window; the form is read after that click.
t_bench $GRUN {{type op enabled 0}} {}
t_open
set ::ase::ui::dlg($gkey,camp,axes) [list $AX_RES]
ase::ui::camp_sync $gkey
$gw.sd.e insert 0 7
event generate $gw.sd.e <KeyRelease> -keysym 7
set a1_before [t_form]
set a1_click [t_pane_click 0 enable]
set a1_after [t_form]
check "A1 no analysis enabled, the Campaign form open with an axis not stored yet and a\
 Seed typed: the note says to enable one in Analyses > Choose… and Run Campaign is\
 greyed; after a click on the Enable cell of the Analyses pane the form, still open,\
 no longer says so and Run Campaign is live, with the axis and the Seed as they were\
 and the buttons in view" \
  [list $a1_before $a1_click [t_enabled] $a1_after] \
  [list {1 disabled myres 7 1 1 1} ok {{op 1}} {0 normal myres 7 1 1 1}]

## A2: disabled again by the same click: the refusal is back.
t_pane_click 0 enable
check "A2 the analysis disabled again by a click in the pane: the open form says the\
 refusal again and Run Campaign is greyed" \
  [list [t_enabled] [t_form]] [list {{op 0}} {1 disabled myres 7 1 1 1}]

## A3: Analyses > Choose…, the road the note names: the type's Enable box, OK.
set a3 NOCHANA
ase::ui::choose_analyses $gkey op
t_until [list winfo ismapped $gtop.chana] 8000
update
set C $gtop.chana
if {[winfo exists $C.enable]} {
  if {![set [$C.enable cget -variable]]} { $C.enable invoke }
  update
  $C.btns.proceed invoke
  update
  set a3 [list [winfo exists $C] [t_enabled] [t_form]]
}
check "A3 the road the note names: Analyses > Choose…, the Enable box, OK: the dialog\
 closes, the analysis is stored enabled, and the Campaign form, still open, is live" \
  $a3 [list 0 {{op 1}} {0 normal myres 7 1 1 1}]

## A4: the analysis deleted from the pane (the row selected, Delete Selection), then
## one added by a script as the editor stores it.
$gtop.body.ana.tv selection set 0
ase::ui::delete_selection $gkey
set a4_del [list [t_enabled] [t_form]]
set st [ase::session_state $gkey]
dict set st analyses {{type op enabled 1}}
ase::session_update $gkey $st
ase::ui::populate $gkey
check "A4 the one analysis deleted in the pane: the open form says the refusal and Run\
 Campaign is greyed; an analysis added: the form is live again" \
  [list $a4_del [t_enabled] [t_form]] \
  [list {{} {1 disabled myres 7 1 1 1}} {{op 1}} {0 normal myres 7 1 1 1}]

## A5: a state loaded behind the form (Session > Load State's commit): the note is
## that of the bench now loaded; what the form holds is still the user's.
set st [ase::session_state $gkey]
dict set st analyses {{type op enabled 0} {type tran enabled 0 stop 1u}}
ase::ui::load_state_commit $gkey $st
set a5a [list [t_enabled] [t_form]]
dict set st analyses {{type op enabled 0} {type tran enabled 1 stop 1u}}
ase::ui::load_state_commit $gkey $st
check "A5 a state loaded behind the open form with no analysis enabled: the form says\
 the refusal; one loaded with an analysis enabled: the form is live; the axis and the\
 Seed the form holds are the user's still" \
  [list $a5a [t_enabled] [t_form]] \
  [list {{{op 0} {tran 0}} {1 disabled myres 7 1 1 1}} {{op 0} {tran 1}} {0 normal myres 7 1 1 1}]

## A6: what must not change. The run directory's refusal still goes at once, the
## form closed with Cancel stores nothing, and a session with no form open takes a
## change of its analyses as before.
set st [ase::session_state $gkey]
dict set st rundir {}
ase::session_update $gkey $st
ase::ui::populate $gkey
set a6_nord [list [expr {[lsearch -glob [t_note] {this bench names no run directory*Setup > Run Directory*}] >= 0}] [t_run_state]]
ase::ui::set_rundir $gkey $GRUN
set a6_rd [t_form]
$gw.btns.cancel invoke
update
set a6_closed [list [winfo exists $gw] [ase::state_get [ase::session_state $gkey] sweep]]
set a6_follow [t_ans ase::ui::camp_follow $gkey]
ase::ui::toggle_flag $gkey analyses 1 enabled
check "A6 the run directory taken away behind the open form: its refusal comes, with\
 its cure, and Run Campaign is greyed; set again: the form is live; Cancel closes the\
 form and stores no campaign; with no form open a change of the analyses is taken as\
 before" \
  [list $a6_nord $a6_rd $a6_closed $a6_follow [t_enabled]] \
  [list {1 disabled} {0 normal myres 7 1 1 1} {0 {}} 0 {{op 0} {tran 0}}]

## (the form open again on a bench that can run, for the rows below; row A7, the form
## while a campaign of its own runs, is after E7 with the other rows about a run)
t_bench $GRUN {{type op enabled 1}} {}
t_open
set ::ase::ui::dlg($gkey,camp,axes) [list $AX_RES]
ase::ui::camp_sync $gkey

## ── S: THE SCATTER'S LABELS ────────────────────────────────────────────────────
## the labels of the Scatter as the user sees them: for each text of the canvas,
## its words and whether its box is wholly inside the canvas AND inside the window
## (at its smallest size the window is narrower than the canvas and cuts it)
proc t_labels {} {
  global rw
  update
  set c $rw.sc.c
  set cw [winfo width $c] ; set ch [winfo height $c]
  set vis [expr {[winfo rootx $rw] + [winfo width $rw] - [winfo rootx $c]}]
  if {$vis < $cw} { set cw $vis }
  set o {}
  foreach id [$c find all] {
    if {[$c type $id] ne {text}} continue
    lassign [$c bbox $id] x0 y0 x1 y1
    lappend o [list [$c itemcget $id -text] \
                 [expr {$x0 >= 0 && $y0 >= 0 && $x1 <= $cw && $y1 <= $ch}]]
  }
  return [lsort $o]
}
## do two labels of the canvas stand one over the other
proc t_overlap {} {
  global rw
  set c $rw.sc.c
  set bs {}
  foreach id [$c find all] { if {[$c type $id] eq {text}} { lappend bs [$c bbox $id] } }
  set n 0
  for {set i 0} {$i < [llength $bs]} {incr i} {
    for {set j [expr {$i + 1}]} {$j < [llength $bs]} {incr j} {
      lassign [lindex $bs $i] a0 b0 a1 b1 ; lassign [lindex $bs $j] c0 d0 c1 d1
      if {$a0 < $c1 && $c0 < $a1 && $b0 < $d1 && $d0 < $b1} { incr n }
    }
  }
  return $n
}
## where the picture's Y axis stands (the x of the vertical line) and where the X
## axis ends (the right end of the horizontal line)
proc t_axis {} {
  global rw
  set c $rw.sc.c
  set v {} ; set h {}
  foreach id [$c find all] {
    if {[$c type $id] ne {line}} continue
    lassign [$c coords $id] x0 y0 x1 y1
    if {$x0 == $x1} { set v [expr {int($x0)}] } else { set h [expr {int($x1)}] }
  }
  return [list $v $h]
}
proc t_results {axes xcol ycol} {
  global gkey gw rw
  catch {destroy $rw}
  set ::ase::ui::dlg($gkey,camp,axes) $axes
  ase::ui::camp_sync $gkey
  update
  set r [t_ans ase::ui::camp_run $gkey]
  update
  $gw.btns2.res invoke
  t_until [list winfo ismapped $rw] 8000
  update
  set ::ase::ui::dlg($gkey,campres,x) $xcol
  set ::ase::ui::dlg($gkey,campres,y) $ycol
  ase::ui::campres_refresh $gkey
  update
  return [dict get $r status]
}

## S1: the card's values on the Y axis.
set AX_V {kind var name myres values {1.16865 1.15525}}
set s1 [t_results [list $AX_V] exit myres]
check "S1 a campaign whose values are 1.16865 and 1.15525, Results…, Scatter with them\
 on the Y axis: the four labels of the two axes are whole inside the picture, the\
 two of the Y axis with every digit" \
  [list $s1 [t_labels] [t_overlap]] \
  [list done {{0 1} {0 1} {1.15525 1} {1.16865 1}} 0]

## S2: long values on both axes (the form a measurement has in the table), in the
## window as it opens and in the window dragged to its smallest size.
set AX_L {kind var name myres values {-1.16865e-12 -1.15525e-12}}
set s2 [t_results [list $AX_L] myres myres]
set s2_open [list [t_labels] [t_overlap]]
lassign [wm minsize $rw] mw mh
wm geometry $rw ${mw}x${mh}
t_until [list expr "\[winfo width $rw\] <= $mw + 2"] 8000
update
check "S2 values as long as -1.16865e-12 on both axes: the four labels are whole and\
 none stands over another, in the window as it opens and in the window dragged to\
 its smallest size" \
  [list $s2 $s2_open [expr {[winfo width $rw] <= $mw + 2}] [t_labels] [t_overlap]] \
  [list done {{{-1.15525e-12 1} {-1.15525e-12 1} {-1.16865e-12 1} {-1.16865e-12 1}} 0} 1 \
        {{-1.15525e-12 1} {-1.15525e-12 1} {-1.16865e-12 1} {-1.16865e-12 1}} 0]

## S3: a picture too narrow for the two labels of the X axis side by side (narrower
## than the window lets a hand make it): both are whole and apart.
## (the window's smallest size is the product's, set again at every resize: for
## this row alone the suite answers for the proc that sets it)
rename ::ase::ui::campres_bounds ::ase::ui::t_campres_bounds
proc ::ase::ui::campres_bounds {key} { return {} }
wm minsize $rw 1 1
wm geometry $rw 250x${mh}
t_until [list expr "\[winfo width $rw\] <= 252"] 8000
update
check "S3 the Scatter in a picture too narrow for the two long labels of the X axis\
 side by side: the four labels are whole and none stands over another" \
  [list [expr {[winfo width $rw] <= 252}] [t_labels] [t_overlap]] \
  [list 1 {{-1.15525e-12 1} {-1.15525e-12 1} {-1.16865e-12 1} {-1.16865e-12 1}} 0]

rename ::ase::ui::campres_bounds {}
rename ::ase::ui::t_campres_bounds ::ase::ui::campres_bounds

## S4: what must not change. Short labels: the Y axis stands where it stood (44
## pixels from the left) and the picture is drawn for the width the canvas has.
set s4 [t_results [list $AX_RES] exit exit]
set c $rw.sc.c
check "S4 short labels (0 on both axes): the Y axis stands where it stood and the\
 labels are whole" \
  [list $s4 [lindex [t_axis] 0] [t_labels]] {done 44 {{0 1} {0 1} {0 1} {0 1}}}

## S5: the window made wider is not drawn again (the user chose the labels, not the
## width the pictures are drawn for): the picture keeps its width until the next
## repaint, and the next repaint draws it for the canvas. S6: made narrower again,
## the picture is drawn again at once, so that no label is cut at the right.
set ax0 [t_axis]
set g0 [winfo width $rw]
wm geometry $rw [expr {$g0 + 200}]x[winfo height $rw]
t_until [list expr "\[winfo width $rw\] >= $g0 + 190"] 8000
update
set ax1 [t_axis]
ase::ui::campres_refresh $gkey
update
set ax2 [t_axis]
check "S5 the window made wider: the picture keeps the width it was drawn for until\
 the next repaint, which draws it for the wider canvas" \
  [list [expr {$ax1 eq $ax0}] [expr {[lindex $ax2 1] > [lindex $ax0 1] + 150}] \
        [expr {[lindex $ax2 1] <= [winfo width $c]}]] {1 1 1}
wm geometry $rw ${g0}x[winfo height $rw]
t_until [list expr "\[winfo width $rw\] <= $g0 + 2"] 8000
update
check "S6 the window made narrower again: the picture is drawn for the narrower\
 canvas at once (the X axis ends inside it) and the labels are whole" \
  [list [expr {[lindex [t_axis] 1] <= [winfo width $c]}] [t_labels]] {1 {{0 1} {0 1} {0 1} {0 1}}}

## S7: six long-named measurements, the window opened anew in a room of 1366x768
## (the suite answers for the product's two room procs, so the row is the same on
## any screen), then at its smallest size.
foreach p {fit_room fit_room_w} { rename ::ase::ui::$p ::ase::ui::t_$p }
proc ::ase::ui::fit_room {top} { return [list 0 [expr {768 - 48}]] }
proc ::ase::ui::fit_room_w {top} { return [list 0 [expr {1366 - 16}]] }
set ms {}
for {set i 1} {$i <= 6} {incr i} {
  lappend ms [dict create name vout_average_over_the_whole_transient_$i kind avg enabled 1 analysis op target v(a)]
}
set st [ase::session_state $gkey]
dict set st measurements $ms
ase::session_update $gkey $st
set s7 [t_results [list $AX_L] myres myres]
set s7_open [list [expr {[llength [$rw.tv cget -columns]] >= 10}] [expr {[winfo width $rw] <= 1350}] [t_labels] [t_overlap]]
lassign [wm minsize $rw] mw mh
wm geometry $rw ${mw}x${mh}
t_until [list expr "\[winfo width $rw\] <= $mw + 2"] 8000
update
check "S7 six long-named measurements in a room of 1366x768, the window opened anew:\
 the four labels are whole and apart; at the window's smallest size too" \
  [list $s7 $s7_open [t_labels] [t_overlap]] \
  [list done {1 1 {{-1.15525e-12 1} {-1.15525e-12 1} {-1.16865e-12 1} {-1.16865e-12 1}} 0} \
        {{-1.15525e-12 1} {-1.15525e-12 1} {-1.16865e-12 1} {-1.16865e-12 1}} 0]
foreach p {fit_room fit_room_w} { rename ::ase::ui::$p {} ; rename ::ase::ui::t_$p ::ase::ui::$p }
catch {destroy $rw}

## ── E: A FAILURE IS SAID IN THE SESSION WINDOW TOO ─────────────────────────────
proc t_status {} { global gtop ; return [$gtop.status.stat cget -text] }
## the sentence over the status bar as the user sees it: its text when it is on
## screen, inside the session window and wrapped to its width; `{}` with none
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
## the directory chooser answers what the row names
set ::t_dir {}
catch {rename ::tk_chooseDirectory ::t_real_chooseDirectory}
proc ::tk_chooseDirectory {args} { return $::t_dir }
ase::ui::set_status $gkey idle

## E1: Export for Optimizer into the bench's own run directory, which it refuses;
## then into an empty directory, which is the cure the sentence names.
set ::t_dir $GRUN
t_hear
ase::ui::optexport $gkey
update
set e1_say "ase: Export for Optimizer: `[file normalize $GRUN]` is this bench's run directory or inside it, and the next Run would delete and rewrite the exported deck there; choose another directory"
set e1 [list [t_heard $e1_say] [t_status] [expr {[t_why] eq $e1_say}]]
set EXP [file join $scratch export1]
set ::t_dir $EXP
t_hear
ase::ui::optexport $gkey
update
check "E1 Tools > Export for Optimizer… into the bench's run directory: the Command\
 window says why, and so does the session window (Status: Error, the sentence over\
 the status bar, in view and wrapped); the cure it names, another directory: the\
 export is written, the status is Ready again and the line is gone" \
  [list $e1 [t_heard {ase: exported for optimizer to *}] [file isfile [file join $EXP README.txt]] \
        [t_status] [t_why]] \
  [list {1 {Status: Error} 1} 1 1 {Status: Ready} {}]

## E2: the card. An Outputs row and a Measurements row whose names differ in case only.
set st [ase::session_state $gkey]
dict set st outputs {{name VBG expr v(a) plot 0 save 0}}
dict set st measurements {{name vbg kind avg enabled 1 analysis op target v(a)}}
ase::session_update $gkey $st
ase::ui::populate $gkey
set EXP2 [file join $scratch export2]
set ::t_dir $EXP2
t_hear
ase::ui::optexport $gkey
update
set e2_say "ase: Export for Optimizer failed: 'VBG' and the Measurements row 'vbg' are the same name (ngspice ignores case in measurement names); rename one: the optimizer gets one value per name"
set e2 [list [t_heard $e2_say] [t_status] [expr {[t_why] eq $e2_say}] [file exists [file join $EXP2 README.txt]]]
## the cure: rename one
set st [ase::session_state $gkey]
dict set st measurements {{name vbg_avg kind avg enabled 1 analysis op target v(a)}}
ase::session_update $gkey $st
ase::ui::populate $gkey
set e2_still [list [t_status] [expr {[t_why] eq $e2_say}]]
t_hear
ase::ui::optexport $gkey
update
check "E2 Export for Optimizer on a bench with an Outputs row VBG and a Measurements\
 row vbg: nothing is written, the Command window and the session window both say\
 that the two are the same name and to rename one; the measurement renamed, the\
 line stands until the export is asked again, which then writes, with the status\
 Ready and the line gone" \
  [list $e2 $e2_still [t_heard {ase: exported for optimizer to *}] [file isfile [file join $EXP2 README.txt]] \
        [t_status] [t_why]] \
  [list {1 {Status: Error} 1 0} {{Status: Error} 1} 1 1 {Status: Ready} {}]

## E3: a cancelled directory chooser is not a failure and says nothing.
set ::t_dir {}
t_hear
ase::ui::optexport $gkey
update
check "E3 Export for Optimizer with the directory chooser cancelled: nothing is said\
 and the status stays as it was" \
  [list [llength $::t_echo] [t_status] [t_why]] {0 {Status: Ready} {}}

## E4: Re-run Point with no point selected, then with one.
set st [ase::session_state $gkey]
dict set st outputs {} ; dict set st measurements {}
ase::session_update $gkey $st
ase::ui::populate $gkey
t_results [list $AX_RES] exit exit
ase::ui::set_status $gkey idle
catch {$rw.tv selection set {}}
## the line above the table of the Results window, as the user sees it: its words
## when it is inside the window, wrapped to its width
proc t_resline {} {
  global rw
  update idletasks
  if {![winfo exists $rw.run] || ![winfo ismapped $rw.run]} { return NOLINE }
  if {![t_inview $rw.run]} { return OUT-OF-VIEW }
  if {[winfo reqwidth $rw.run] > [winfo width $rw]} { return NOT-WRAPPED }
  return [$rw.run cget -text]
}
set e4_line0 [t_resline]
set e4_h0 [winfo height $rw]
t_hear
$rw.btns.rerun invoke
update
set e4 [list [t_heard {ase: select a point in the table first}] [t_status] [t_why] [t_resline] \
          [expr {[winfo height $rw] == $e4_h0}] [t_inview $rw.btns.rerun]]
## pressed again: the same; then a click on a row gives the line back
$rw.btns.rerun invoke
update
set e4_twice [t_resline]
$rw.tv selection set 1
update
set e4_sel [list [expr {[t_resline] eq $e4_line0}] [string match {The run written *: 2 of 2 points ran, 0 failed.} [t_resline]] \
              [t_status] [t_why]]
t_hear
$rw.btns.rerun invoke
update
check "E4 Re-run Point with no point selected: the Command window and the session\
 window both say to select a point in the table first (Status: Error), and so\
 does the line above the table of the Results window, where the button is, with\
 the window no taller and the button in view; a point selected: that line says\
 again which run this is, and the session window's sentence is gone with the\
 status Ready (its cause is); the button pressed again: the point is re-run" \
  [list $e4 $e4_twice $e4_sel [t_heard {ase: select a point*}] [t_status] [t_why] \
        [string match {The run written *: 2 of 2 points ran, 0 failed.} [t_resline]]] \
  [list {1 {Status: Error} {ase: select a point in the table first} {ase: select a point in the table first} 1 1} \
        {ase: select a point in the table first} {1 1 {Status: Ready} {}} 0 {Status: Ready} {} 1]

## E4b: the refusal on the line, then a repaint of the window (a pick of Column):
## the line is the run's, and a later click on a row leaves it so.
catch {$rw.tv selection set {}}
update
$rw.btns.rerun invoke
update
set e4b0 [t_resline]
ase::ui::campres_refresh $gkey
update
set e4b1 [string match {The run written *} [t_resline]]
$rw.tv selection set 0
update
check "E4b the refusal on the line above the table, then a repaint of the window: the\
 line says which run this is, and a click on a row afterwards leaves it so" \
  [list $e4b0 $e4b1 [string match {The run written *} [t_resline]]] \
  [list {ase: select a point in the table first} 1 1]
ase::ui::set_status $gkey idle

## E5: a Find in design that cannot reach the design. First a Find that answers
## (nothing on the bench uses the variable): an answer is not a failure.
$gtop.body.vars.tv selection set 0
t_hear
set e5_ok [t_ans ase::ui::var_find $gkey]
update
set e5a [list [t_status] [t_why]]
## the session's design named as a cell the libraries do not have: the step that
## opens the design's window says its own sentence, with the cure; Find's is the
## Command window's
set st0 [ase::session_state $gkey]
set st $st0
dict set st design {lib glib cell gone view schematic}
ase::session_update $gkey $st
t_hear
set e5_gone [t_ans ase::ui::var_find $gkey]
update
puts "MEASURE E5 the line for a design the libraries do not have: {[t_why]}"
set e5b [list $e5_gone [t_heard {ase: Find in design — could not reach the design window}] [t_status] \
           [expr {[t_why] eq "ase: cannot find the schematic of this session's design glib/gone in the libraries: put its file back, or name the design in Setup > Design…"}]]
## a second press says the same (the line is the step's, not Find's)
t_hear
t_ans ase::ui::var_find $gkey
update
set e5c [expr {[t_why] eq "ase: cannot find the schematic of this session's design glib/gone in the libraries: put its file back, or name the design in Setup > Design…"}]
## the cure: the design named again; a Find that answers takes the line down
ase::session_update $gkey $st0
t_hear
set e5_back [t_ans ase::ui::var_find $gkey]
update
check "E5 Find in design on a session whose design the libraries do not have: the\
 status is Error and the line over the status bar is the sentence that names the\
 cure (put its file back, or name the design in Setup > Design…), also at a second\
 press; Find's own `could not reach the design window` goes to the Command window;\
 the design named again: Find answers, the status is Ready and the line is gone" \
  [list $e5a $e5b $e5c [t_status] [t_why]] \
  [list {{Status: Ready} {}} {0 1 {Status: Error} 1} 1 {Status: Ready} {}]
puts "MEASURE E5 first find answered {$e5_ok}, after the cure {$e5_back}: [lrange $::t_echo 0 1]"

## E6: a Find that fails with a sentence of its own (a pick mode holds the design
## window) says it over the status bar; ended, Find works and the line goes.
set ::ase::ui::sod(active) $gkey
t_hear
set e6 [t_ans ase::ui::var_find $gkey]
update
set e6_why [t_why]
set e6a [list $e6 [t_status] [string match {ase: Find in design — * is picking on the design; end it with Esc, then ask again} $e6_why] \
           [t_heard $e6_why]]
unset ::ase::ui::sod(active)
t_hear
t_ans ase::ui::var_find $gkey
update
check "E6 Find in design while a pick mode holds the design window: the Command window\
 and the session window both say to end it with Esc and ask again (Status: Error);\
 the mode ended and Find asked again: the status is Ready and the line is gone" \
  [list $e6a [t_status] [t_why]] [list {0 {Status: Error} 1 1} {Status: Ready} {}]

## ── THE SECOND PASS: what the second reader found ─────────────────────────────
## S8: the window dragged narrow, back wide and narrow again. After a repaint at
## the window's width the picture goes to the right end of the canvas; narrow, it
## is drawn for what the window shows; wide again, it is as wide as that repaint
## drew it (it stayed as narrow as the narrowest the window had been); narrow
## again, as at the first narrow.
set s8 [t_results [list $AX_RES] exit exit]
set c $rw.sc.c
set w0 [winfo width $rw] ; set h0 [winfo height $rw]
lassign [wm minsize $rw] mw mh
proc t_walk {w h} {
  global rw
  wm geometry $rw ${w}x${h}
  t_until [list expr "abs(\[winfo width $rw\] - $w) <= 2"] 8000
  update
  return [list [lindex [t_axis] 1] [t_labels]]
}
set s8_e0 [lindex [t_axis] 1]
set s8_n1 [t_walk $mw $h0]
set s8_w [t_walk $w0 $h0]
set s8_n2 [t_walk $mw $h0]
check "S8 the Results window repainted at its width, dragged to its smallest width,\
 back to the width it had and narrow again: narrow, the picture ends inside what\
 the window shows with its labels whole; back wide, it ends where the repaint had\
 drawn it; narrow again, as at the first narrow" \
  [list $s8 [expr {$s8_e0 > [winfo width $c] - 20 || $s8_e0 > 600}] \
        [expr {[lindex $s8_n1 0] < $mw}] [lindex $s8_n1 1] \
        [expr {[lindex $s8_w 0] == $s8_e0}] [lindex $s8_w 1] \
        [expr {$s8_n2 eq $s8_n1}]] \
  {done 1 1 {{0 1} {0 1} {0 1} {0 1}} 1 {{0 1} {0 1} {0 1} {0 1}} 1}
wm geometry $rw ${w0}x${h0}
t_until [list expr "abs(\[winfo width $rw\] - $w0) <= 2"] 8000
update

## E7: `Re-run Point` refused by the campaign's own checks. A point selected, the one
## analysis disabled in the pane, the button: both windows say the refusal WITH its
## cure, in the words Run Campaign says it. A write of the bench that leaves the
## cause (a variable's value) leaves the sentence; the analysis enabled again in
## the pane takes it away in both windows.
ase::ui::set_status $gkey idle
$rw.tv selection set 0
update
set e7_line0 [t_resline]
t_pane_click 0 enable
t_hear
$rw.btns.rerun invoke
update
set E7S "ase: $NOANA"
set e7 [list [t_enabled] [t_heard $E7S] [t_status] [expr {[t_why] eq $E7S}] [expr {[t_resline] eq $E7S}]]
set st [ase::session_state $gkey]
dict set st variables {{name myres value 3k}}
ase::session_update $gkey $st
ase::ui::populate $gkey
update
set e7_kept [list [t_status] [expr {[t_why] eq $E7S}] [expr {[t_resline] eq $E7S}]]
t_pane_click 0 enable
set e7_cured [list [t_enabled] [t_status] [t_why] [expr {[t_resline] eq $e7_line0}]]
check "E7 Re-run Point with a point selected and no analysis enabled: the Command\
 window, the line over the status bar and the line above the table all say that no\
 analysis is enabled and to enable one in Analyses > Choose… (Status: Error); a\
 change of the bench that leaves no analysis enabled leaves the sentence; the\
 analysis enabled in the pane: the status is Ready, the line over the status bar is\
 gone and the line above the table says again which run this is" \
  [list $e7 $e7_kept $e7_cured] \
  [list {{{op 0}} 1 {Status: Error} 1 1} {{Status: Error} 1 1} [list {{op 1}} {Status: Ready} {} 1]]

## E8 (the third pass): TWO REFUSALS OF `Re-run Point` IN A ROW. A point selected;
## the analysis disabled, the button (no analysis); the run directory taken away,
## the button (no run directory, which the checks name first); the run directory
## set again: that sentence goes in both windows and the line above the table is
## the window's own (it went back to `no analysis is enabled` and stayed); the
## analysis enabled, a click on the other point: still the window's own.
proc t_3 {} { return [list [t_status] [t_why] [t_resline]] }
set RDS "ase: this bench names no run directory, so a campaign would build its shards in the directory every other cell shares: set one in Setup > Run Directory…"
ase::ui::campres_refresh $gkey
ase::ui::set_status $gkey idle
$rw.tv selection set 0
update
set L0 [t_resline]
t_pane_click 0 enable
$rw.btns.rerun invoke ; update
set e8 [list [t_3]]
ase::ui::set_rundir $gkey {}
lappend e8 [t_3]
$rw.btns.rerun invoke ; update
lappend e8 [t_3]
ase::ui::set_rundir $gkey $GRUN
lappend e8 [t_3]
t_pane_click 0 enable
lappend e8 [t_3]
$rw.tv selection set 1 ; update
lappend e8 [t_3]
check "E8 a point selected, no analysis enabled, Re-run Point: that refusal in both\
 windows; the run directory taken away: it stays; Re-run Point: the run directory's\
 refusal in both; the run directory set again: Status: Ready, no sentence, and the\
 line above the table says which run this is; the analysis enabled, the other point\
 clicked: the same" \
  [list [string match {The run written *: 2 of 2 points ran, 0 failed.} $L0] $e8] \
  [list 1 [list [list {Status: Error} $E7S $E7S] [list {Status: Error} $E7S $E7S] \
                [list {Status: Error} $RDS $RDS] [list {Status: Ready} {} $L0] \
                [list {Status: Ready} {} $L0] [list {Status: Ready} {} $L0]]]

## E8b: the other order. The run directory taken away, the button; the analysis
## disabled too, the button (the same sentence: the checks name the run directory
## first); the run directory set: lifted, the line the window's own; the button:
## no analysis; the analysis enabled: lifted.
$rw.tv selection set 0 ; update
ase::ui::set_rundir $gkey {}
$rw.btns.rerun invoke ; update
set e8b [list [t_3]]
t_pane_click 0 enable
$rw.btns.rerun invoke ; update
lappend e8b [t_3]
ase::ui::set_rundir $gkey $GRUN
lappend e8b [t_3]
$rw.btns.rerun invoke ; update
lappend e8b [t_3]
t_pane_click 0 enable
lappend e8b [t_3]
check "E8b the other order: no run directory, Re-run Point; no analysis either, Re-run\
 Point: the run directory's refusal both times; the run directory set: lifted, the\
 line above the table the window's own; Re-run Point: no analysis; the analysis\
 enabled: lifted, the line the window's own" \
  $e8b [list [list {Status: Error} $RDS $RDS] [list {Status: Error} $RDS $RDS] \
             [list {Status: Ready} {} $L0] [list {Status: Error} $E7S $E7S] [list {Status: Ready} {} $L0]]

## E9: `select a point` AFTER A REFUSAL OF THE CHECKS, AND THE OTHER WAY ROUND. No
## analysis, a point selected, the button; the point deselected, the button
## (select a point, in both windows); a click on a point: lifted in both, the line
## above the table the window's own and not the earlier refusal; the analysis
## enabled: the same. Then: no point, the button; a click on a point (lifted); the
## analysis disabled, the button (no analysis); the analysis enabled (lifted).
set NOROW {ase: select a point in the table first}
$rw.tv selection set 0 ; update
t_pane_click 0 enable
$rw.btns.rerun invoke ; update
set e9 [list [t_3]]
$rw.tv selection set {} ; update
$rw.btns.rerun invoke ; update
lappend e9 [t_3]
$rw.tv selection set 1 ; update
lappend e9 [t_3]
t_pane_click 0 enable
lappend e9 [t_3]
$rw.tv selection set {} ; update
$rw.btns.rerun invoke ; update
lappend e9 [t_3]
$rw.tv selection set 0 ; update
lappend e9 [t_3]
t_pane_click 0 enable
$rw.btns.rerun invoke ; update
lappend e9 [t_3]
t_pane_click 0 enable
lappend e9 [t_3]
check "E9 no analysis and a point selected, Re-run Point; the point deselected, Re-run\
 Point: select a point, in both windows; a point clicked: lifted in both, the line\
 above the table the window's own; the analysis enabled: the same; then no point,\
 Re-run Point; a point clicked: lifted; the analysis disabled, Re-run Point: no\
 analysis; the analysis enabled: lifted" \
  $e9 [list [list {Status: Error} $E7S $E7S] [list {Status: Error} $NOROW $NOROW] \
            [list {Status: Ready} {} $L0] [list {Status: Ready} {} $L0] \
            [list {Status: Error} $NOROW $NOROW] [list {Status: Ready} {} $L0] \
            [list {Status: Error} $E7S $E7S] [list {Status: Ready} {} $L0]]

## R1: THE STATUS WORD WHILE A SIMULATION RUNS. Netlist and Run through its own
## proc, the stand-in held. The status reads Running. `Re-run Point` with no point:
## the sentence, Status: Error (the user's to decide, issue file Open 2). A Find in
## design that answers lifts the sentence: the status reads Running again, the run
## still under way (it read Ready). Then the same with a click on a point as the
## lifter. The run let go: it ends and the status is the run's own.
catch {file delete $STARTF}
t_wr $HOLDF x
ase::ui::do_run $gkey
set r1_started [t_until {file exists $::STARTF} 60000]
t_until {expr {[$::gtop.status.stat cget -text] eq {Status: Running}}} 20000
set r1 [list $r1_started [t_status]]
catch {$rw.tv selection set {}}
update
$rw.btns.rerun invoke
update
lappend r1 [t_status] [t_why]
$gtop.body.vars.tv selection set 0
t_hear
t_ans ase::ui::var_find $gkey
update
lappend r1 [t_heard {ase: Find in design — myres: no instance of the design*}] [t_status] [t_why] \
           [expr {[ase::ui::run_busy $gkey] ne {}}]
## the other lifter: the refusal again, then a click on a point
catch {$rw.tv selection set {}}
update
$rw.btns.rerun invoke
update
set r1b [list [t_status]]
$rw.tv selection set 0
update
lappend r1b [t_status] [t_why] [expr {[ase::ui::run_busy $gkey] ne {}}]
file delete $HOLDF
set r1_ended [t_until {expr {[ase::ui::run_busy $::gkey] eq {}}} 60000]
t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 20000
check "R1 Netlist and Run, the simulator still running: the status reads Running;\
 Re-run Point with no point: Status: Error and the sentence; a Find in design that\
 answers: the sentence is gone and the status reads Running again, the run still\
 under way; the refusal once more and a click on a point: Running again; the run\
 ends: the status is the run's" \
  [list $r1 $r1b $r1_ended [t_status] [t_why]] \
  [list {1 {Status: Running} {Status: Error} {ase: select a point in the table first} 1 {Status: Running} {} 1} \
        {{Status: Error} {Status: Running} {} 1} 1 {Status: Ready} {}]

## ── B (the third pass): THE BAR GETS BACK WHAT IT SHOWED ────────────────────────
## `Re-run Point` with no point, then a click on a point: the bar after each
proc t_refuse_lift {} {
  global rw
  catch {$rw.tv selection set {}} ; update
  $rw.btns.rerun invoke ; update
  set a [list [t_sc] [t_why]]
  $rw.tv selection set 0 ; update
  return [list $a [t_sc] [t_why]]
}
## a run through Netlist and Run's own proc, to its end
proc t_run {} {
  global gkey
  ase::ui::do_run $gkey
  t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000
  t_until {expr {[ase::session_getattr $::gkey run_id {}] eq {}}} 20000
  update
}
## the session's design named as a cell the libraries have or do not have
set GONE "ase: cannot find the schematic of this session's design glib/gone in the libraries: put its file back, or name the design in Setup > Design…"
proc t_design {cell} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st design [dict replace [ase::state_get $st design] cell $cell]
  ase::session_update $gkey $st
  update
}
## B2: after a run that ended well (R1's: the green Ready).
set b2 [list [t_sc] [t_refuse_lift]]
set ::t_dir $GRUN
ase::ui::optexport $gkey ; update
lappend b2 [t_sc] [expr {[t_why] ne {}}]
set ::t_dir [file join $scratch export3]
ase::ui::optexport $gkey ; update
lappend b2 [t_sc] [t_why]
check "B2 after a run that ended well (the green Ready): Re-run Point with no point\
 reads Status: Error in red with its sentence; a point clicked: the green Ready\
 again; an Export refused and then one that writes: the green Ready again" \
  $b2 [list {{Status: Ready} Green} [list [list {{Status: Error} red} $NOROW] {{Status: Ready} Green} {}] \
            {{Status: Error} red} 1 {{Status: Ready} Green} {}]

## B3: after a run that FAILED (the stand-in ends with exit code 1).
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
set b3 [list [t_sc] [t_refuse_lift]]
t_ans ase::ui::var_find $gkey 0 no_such_variable ; update
lappend b3 [t_sc]
$gtop.body.vars.tv selection set 0
t_ans ase::ui::var_find $gkey ; update
lappend b3 [t_sc] [t_why]
set ::t_dir $GRUN
ase::ui::optexport $gkey ; update
set ::t_dir [file join $scratch export4]
ase::ui::optexport $gkey ; update
lappend b3 [t_sc] [t_why]
## a sentence of issue 1933's own (Session > Design Window, the design not in the
## libraries), the design named again, then Netlist > Display, which works: the
## failed run's Error again. (ISSUE 1948, the user's choice of 7 December 2026: these
## entries put back what the bar showed too; until then this part asserted the
## resting Ready, as before issue 1940. Until the sixth pass it used Find with no
## variable selected, whose sentence is now Find's.)
t_design gone
t_ans ase::ui::design_window $gkey ; update
set b3_1933 [list [t_sc] [expr {[t_why] eq $GONE}]]
t_design bench
ase::ui::view_netlist $gkey ; update
catch {destroy $::viewdata_w}
lappend b3_1933 [t_sc] [t_why]
check "B3 after a run that failed (Status: Error, red): Re-run Point with no point,\
 then a point clicked: Status: Error in red still, no sentence; a Find that fails,\
 then one that answers: the same; an Export refused, then one that writes: the\
 same. A refusal of issue 1933's own (Session > Design Window) and Netlist > Display\
 after it: the failed run's Status: Error in red too (issue 1948)" \
  [list $b3 $b3_1933] \
  [list [list {{Status: Error} red} [list [list {{Status: Error} red} $NOROW] {{Status: Error} red} {}] \
              {{Status: Error} red} {{Status: Error} red} {} {{Status: Error} red} {}] \
        [list {{Status: Error} red} 1 {{Status: Error} red} {}]]

## B4: after a run STOPPED with Simulation > Stop (the stand-in held, then Stop).
catch {file delete $STARTF}
t_wr $HOLDF x
ase::ui::do_run $gkey
set b4_started [t_until {file exists $::STARTF} 60000]
ase::ui::do_stop $gkey
catch {file delete $HOLDF}
t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000
t_until {expr {[ase::session_getattr $::gkey run_id {}] eq {}}} 20000
update
set b4_was [t_sc]
set b4 [t_refuse_lift]
check "B4 after a run stopped with Simulation > Stop: Re-run Point with no point reads\
 Status: Error in red with its sentence; a point clicked: the bar reads what it\
 read after the stop, word and colour" \
  [list $b4_started [expr {[lindex $b4_was 0] ne {Status: Running}}] [lindex $b4 0] \
        [expr {[lindex $b4 1] eq $b4_was}] [lindex $b4 2]] \
  [list 1 1 [list {{Status: Error} red} $NOROW] 1 {}]

## B5: a run UNDER WAY (the stand-in held): the orange Running comes back, and the
## run's own word when it has ended.
catch {file delete $STARTF}
t_wr $HOLDF x
ase::ui::do_run $gkey
set b5_started [t_until {file exists $::STARTF} 60000]
t_until {expr {[$::gtop.status.stat cget -text] eq {Status: Running}}} 20000
set b5 [list $b5_started [t_sc] [t_refuse_lift]]
file delete $HOLDF
t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000
update
lappend b5 [t_sc]
check "B5 a run under way (Status: Running, orange): Re-run Point with no point reads\
 Status: Error in red; a point clicked: Running in orange again; the run ends: the\
 green Ready" \
  $b5 [list 1 {{Status: Running} orange} [list [list {{Status: Error} red} $NOROW] {{Status: Running} orange} {}] \
            {{Status: Ready} Green}]

## ── X (the fourth pass): ANOTHER ENTRY'S SENTENCE UNDER ONE OF THESE ENTRIES' ──
## A netlist that cannot be written (the run directory made read-only, Simulation >
## Netlist > Recreate by its own proc) leaves its sentence over the status bar with
## Status: Error. One of the three entries fails over it and is then lifted: the
## bar shows the netlist's sentence and its Error again, as it did before issue
## 1940 through both steps (it read the resting Ready with no line).
file attributes $GRUN -permissions 0555
t_ans ase::ui::do_netlist_recreate $gkey
update
set NL1 [t_why]
set x1 [list [expr {$NL1 ne {} && $NL1 ni {OUT-OF-VIEW NOT-WRAPPED}}] [t_sc]]
t_ans ase::ui::var_find $gkey 0 no_such_variable
update
lappend x1 [t_sc] [string match {ase: Find in design — no_such_variable is not a variable*} [t_why]]
$gtop.body.vars.tv selection set 0
t_ans ase::ui::var_find $gkey
update
lappend x1 [t_sc] [expr {[t_why] eq $NL1}]
check "X1 a netlist that cannot be written: Status: Error and its sentence; a Find that\
 fails over it: Find's sentence; a Find that answers: Status: Error in red and the\
 netlist's sentence again" \
  $x1 {1 {{Status: Error} red} {{Status: Error} red} 1 {{Status: Error} red} 1}

## X2: the same with an Export that is refused, then one that writes.
set ::t_dir $GRUN
ase::ui::optexport $gkey
update
set x2 [list [t_sc] [string match {ase: Export for Optimizer: *run directory or inside it*} [t_why]]]
set ::t_dir [file join $scratch export6]
ase::ui::optexport $gkey
update
lappend x2 [file isfile [file join $scratch export6 README.txt]] [t_sc] [expr {[t_why] eq $NL1}]
check "X2 over the netlist's sentence, an Export refused for its directory: the\
 Export's sentence; an Export that writes: Status: Error in red and the netlist's\
 sentence again" \
  $x2 {{{Status: Error} red} 1 1 {{Status: Error} red} 1}

## X3: the same with Re-run Point and no point, then a click on a point.
set x3 [t_refuse_lift]
check "X3 over the netlist's sentence, Re-run Point with no point: select a point; a\
 point clicked: Status: Error in red and the netlist's sentence again, and the line\
 above the table the window's own" \
  [list [lindex $x3 0] [lindex $x3 1] [expr {[lindex $x3 2] eq $NL1}] [string match {The run written *} [t_resline]]] \
  [list [list {{Status: Error} red} $NOROW] {{Status: Error} red} 1 1]

## X4: A SENTENCE WHOSE CAUSE IS GONE DOES NOT COME BACK. The run directory can be
## written again and Recreate works: the netlist's sentence goes. A refusal of
## these entries and its lift after that leave the Ready and no line (ISSUE 1948:
## the green Ready of the run that ended well before the netlist failed, which the
## bar showed when that sentence went up; until then the resting Ready). Then
## once more with one of these entries' sentences STANDING over the netlist's when
## the Recreate that works comes: what that Recreate wrote stands, and a later
## refusal and lift do not bring the netlist's sentence back.
file attributes $GRUN -permissions 0755
set x4_nl [t_ans ase::ui::do_netlist_recreate $gkey]
update
set x4 [list [expr {$x4_nl ne {} && [file isfile $x4_nl]}] [t_sc] [t_why] [lrange [t_refuse_lift] 1 2]]
file attributes $GRUN -permissions 0555
t_ans ase::ui::do_netlist_recreate $gkey
update
lappend x4 [expr {[t_why] eq $NL1}]
t_ans ase::ui::var_find $gkey 0 no_such_variable
update
file attributes $GRUN -permissions 0755
t_ans ase::ui::do_netlist_recreate $gkey
update
lappend x4 [t_sc] [t_why] [lrange [t_refuse_lift] 1 2]
check "X4 the run directory writable again, Recreate works: the green Ready of the\
 run before and no sentence; Re-run Point with no point and a click on a point: the\
 same. The netlist failing again, a Find that fails over it, then a Recreate that\
 works: that Ready and no sentence; a refusal and its lift after that: the same" \
  $x4 [list 1 {{Status: Ready} Green} {} [list {{Status: Ready} Green} {}] 1 \
            {{Status: Ready} Green} {} [list {{Status: Ready} Green} {}]]
catch {file attributes $GRUN -permissions 0755}

## ── Y (the fifth pass): THESE ENTRIES LIFT ONLY A SENTENCE OF THEIR OWN ─────────
## With none of theirs standing, a Find that answers, an Export that writes and a
## click on a point leave the word, the colour and the line exactly as they are.
proc t_all {} { return [list [t_sc] [t_why]] }
proc t_findok {} { global gtop gkey ; $gtop.body.vars.tv selection set 0 ; t_ans ase::ui::var_find $gkey ; update }
set ::t_expn 20
proc t_exportok {} {
  global scratch gkey
  set ::t_dir [file join $scratch export[incr ::t_expn]]
  ase::ui::optexport $gkey ; update
  return [file isfile [file join $::t_dir README.txt]]
}
## Y1, Y2: over a netlist error's sentence.
file attributes $GRUN -permissions 0555
t_ans ase::ui::do_netlist_recreate $gkey
update
set y0 [t_all]
t_findok
set y1 [t_all]
set y2w [t_exportok]
set y2 [t_all]
$rw.tv selection set 1 ; update
set y2c [t_all]
file attributes $GRUN -permissions 0755
check "Y1 a netlist that cannot be written (Status: Error, its sentence), then a Find\
 that answers: the word, the colour and the sentence as they were" \
  [list [lindex $y0 0] [expr {[lindex $y0 1] eq $NL1}] [expr {$y1 eq $y0}]] {{{Status: Error} red} 1 1}
check "Y2 ...then an Export that writes, and a click on a point: the same" \
  [list $y2w [expr {$y2 eq $y0}] [expr {$y2c eq $y0}]] {1 1 1}
t_ans ase::ui::do_netlist_recreate $gkey
update
## Y3: over the Error of a run that failed (no sentence).
t_wr $EXITF 1
t_run
catch {file delete $EXITF}
set y3 [list [t_all]]
t_findok ; lappend y3 [t_all]
lappend y3 [t_exportok] [t_all]
$rw.tv selection set 0 ; update
lappend y3 [t_all]
check "Y3 after a run that failed (Status: Error, red, no sentence): a Find that\
 answers, an Export that writes, a click on a point: Status: Error in red still" \
  $y3 {{{{Status: Error} red} {}} {{{Status: Error} red} {}} 1 {{{Status: Error} red} {}} {{{Status: Error} red} {}}}
## Y4 (changed in the sixth pass): over a refusal ANOTHER door put up. The session's
## design is named as a cell the libraries do not have and Session > Design Window
## is asked (its own proc): its sentence. The design named again: a Find that
## answers, an Export that writes and a click on a point leave the word, the
## colour and that sentence as they were.
ase::ui::set_status $gkey idle
t_design gone
t_ans ase::ui::design_window $gkey
update
set y4 [list [t_all]]
t_design bench
t_findok ; lappend y4 [expr {[t_all] eq [lindex $y4 0]}]
lappend y4 [t_exportok] [expr {[t_all] eq [lindex $y4 0]}]
$rw.tv selection set 1 ; update
lappend y4 [expr {[t_all] eq [lindex $y4 0]}]
check "Y4 a refusal another door put up (Session > Design Window, the design not in the\
 libraries); the design named again: a Find that answers, an Export that writes, a\
 click on a point: the word, the colour and that sentence as they were" \
  $y4 [list [list {{Status: Error} red} $GONE] 1 1 1 1]
ase::ui::set_status $gkey idle

## ── Z (the sixth pass): A SENTENCE THE ENTRY PUT UP ITSELF, BY WHICHEVER PROC ────
## Z1: Find in design with no variable selected says so; a variable selected, Find
## answers: the bar is what it was before (it kept Status: Error and the sentence).
$gtop.body.vars.tv selection set {}
set z1 [list [t_all]]
t_ans ase::ui::var_find $gkey
update
lappend z1 [t_all]
t_findok
lappend z1 [t_all]
check "Z1 Find in design with no variable selected: Status: Error and its sentence; a\
 variable selected and Find answers: the bar as it was before, no sentence" \
  $z1 [list [list [list {Status: Ready} $IDLE] {}] \
            [list {{Status: Error} red} "ase: Find in design — select a variable in the Design Variables pane first"] \
            [list [list {Status: Ready} $IDLE] {}]]

## Z2: Export for Optimizer with the design not in the libraries: its step into the
## design says so; the design named again, Export writes: the bar as it was before.
t_design gone
set ::t_dir [file join $scratch export40]
ase::ui::optexport $gkey ; update
set z2 [list [t_all] [file exists [file join $scratch export40 README.txt]]]
t_design bench
lappend z2 [expr {[t_all] eq [lindex $z2 0]}]
ase::ui::optexport $gkey ; update
lappend z2 [file isfile [file join $scratch export40 README.txt]] [t_all]
check "Z2 Export for Optimizer with the design not in the libraries: Status: Error and\
 the step's sentence, nothing written; the design named again: it stands until the\
 Export is asked again, which writes: the bar as it was before, no sentence" \
  $z2 [list [list {{Status: Error} red} $GONE] 0 1 1 [list [list {Status: Ready} $IDLE] {}]]

## Z3: the same for Re-run Point (a point selected).
$rw.tv selection set 0 ; update
t_design gone
$rw.btns.rerun invoke ; update
set z3 [list [t_all]]
t_design bench
$rw.btns.rerun invoke ; update
lappend z3 [t_all]
## SINCE ISSUE 1965 the word after a Re-run Point that ran is the run's own, as after
## Run Campaign: Ready on green while no point of the table failed (it was the bar as
## it stood before the refusal: Re-run Point wrote no word when it ended well).
check "Z3 Re-run Point with the design not in the libraries: the step's sentence; the\
 design named again, Re-run Point re-runs: Ready on green (the table has no failed point), no sentence" \
  $z3 [list [list {{Status: Error} red} $GONE] [list [list {Status: Ready} Green] {}]]

## A7: THE SAME WHILE A CAMPAIGN OF THE FORM RUNS, started by the form's own Run
## Campaign with the stand-in held at its first point. Read from inside the run
## (the button's proc returns when the campaign has ended): the status reads
## Running; a click on the Enable cell of the pane, twice, repaints the form behind
## the run and leaves Run Campaign greyed and Stop live; a Find that fails says its
## sentence (Status: Error), and so does a Find for a variable the session has (the
## editor is busy under a campaign); Simulation > Netlist > Display, which works
## under a campaign, lifts the sentence: the status reads Running again (it read
## Ready). Then the campaign is let go.
t_open
set ::ase::ui::dlg($gkey,camp,axes) [list $AX_RES]
ase::ui::camp_sync $gkey
update
catch {file delete $STARTF}
t_wr $HOLDF x
set ::t_seen {} ; set ::t_t0 [clock milliseconds]
proc ::t_during {} {
  global gkey gw gtop HOLDF STARTF
  if {$::t_seen ne {}} { return }
  if {[info exists ::ase::ui::dlg($gkey,camp,running)] && $::ase::ui::dlg($gkey,camp,running)
      && [file exists $STARTF]} {
    set o [list [t_status]]
    t_pane_click 0 enable
    t_pane_click 0 enable
    lappend o [t_enabled] [t_run_state] [t_can $gw.btns2.stop]
    t_ans ase::ui::var_find $gkey 0 no_such_variable
    update
    lappend o [t_status] [string match {ase: Find in design — no_such_variable is not a variable*} [t_why]]
    ## a Find for a variable of the session cannot be done under a campaign (the
    ## editor is busy with it) and says so; Simulation > Netlist > Display works
    ## under a campaign and lifts the sentence (the entry is invoked in its menu;
    ## the stand-in is held, so there is no race with the campaign)
    $gtop.body.vars.tv selection set 0
    t_ans ase::ui::var_find $gkey
    update
    lappend o [t_status] [string match {ase: Find in design — *the window is busy; ask again when the command under way has ended} [t_why]]
    catch {$gtop.mb.sim.netlist invoke Display}
    update
    catch {destroy $::viewdata_w}
    update
    lappend o [t_status] [t_why]
    set ::t_seen $o
    file delete $HOLDF
    return
  }
  if {[clock milliseconds] - $::t_t0 < 60000} {
    after 30 ::t_during
  } else {
    set ::t_seen TIMEOUT
    file delete $HOLDF
  }
}
after 30 ::t_during
$gw.btns2.run invoke
update
catch {file delete $HOLDF}
check "A7 Run Campaign pressed, the first point still running: the status reads\
 Running; a click on the Enable cell of the pane, twice: Run Campaign stays greyed\
 and Stop live; a Find that fails: Status: Error and its sentence, also for a\
 variable the session has (the window is busy); Simulation > Netlist > Display\
 lifts the sentence: the status reads Running again; the campaign let go: it\
 ends with both points run and Run Campaign live" \
  [list $::t_seen [$gw.btns2.prog cget -text] [t_run_state] [t_can $gw.btns2.stop] [t_status]] \
  [list {{Status: Running} {{op 1}} disabled normal {Status: Error} 1 {Status: Error} 1 {Status: Running} {}} \
        "2 of 2 done \u2014 2 ran, 0 failed" normal disabled {Status: Ready}]

## A8: two sessions, each with its Campaign form open: a change of one bench is
## seen by that session's form and not by the other's.
t_bench $GRUN {{type op enabled 0}} {}
t_open
set ::ase::ui::dlg($gkey,camp,axes) [list $AX_RES]
ase::ui::camp_sync $gkey
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
set st2 [ase::session_state $gkey2]
dict set st2 rundir [file join $scratch grun2]
dict set st2 analyses {{type op enabled 0}}
dict set st2 sim_entry {name camp1940}
dict set st2 sweep [dict create enabled 1 axes [list $AX_RES]]
ase::session_update $gkey2 $st2
ase::open_state glib bench ngspice_state2
update
set gtop2 [ase::ui::window_for $gkey2]
ase::ui::campaign_dialog $gkey2
t_until [list winfo ismapped $gtop2.camp] 8000
update
## Whether each form's Run Campaign CAN BE PRESSED (1) or is greyed (0), not the word of
## its `-state`: a button the pointer rests on reads `active`, and where the pointer
## rests follows the cases run before this one (green alone, red in a whole run).
proc t_two {} {
  global gw gtop2 NOANA
  update
  return [list [expr {$NOANA in [split [$gw.note cget -text] "\n"]}] [expr {[$gw.btns2.run cget -state] ne {disabled}}] \
            [expr {$NOANA in [split [$gtop2.camp.note cget -text] "\n"]}] [expr {[$gtop2.camp.btns2.run cget -state] ne {disabled}}]]
}
set a8a [t_two]
ase::ui::toggle_flag $gkey analyses 0 enabled
set a8b [t_two]
ase::ui::toggle_flag $gkey2 analyses 0 enabled
check "A8 two sessions with no analysis enabled, the Campaign form of each open: an\
 analysis enabled in the first is seen by the first's form alone; one enabled in the\
 second by the second's" \
  [list $a8a $a8b [t_two]] \
  {{1 0 1 0} {0 1 1 0} {0 1 0 1}}
catch {ase::ui::camp_cancel $gkey2}

catch {rename ::tk_chooseDirectory {}}
catch {rename ::t_real_chooseDirectory ::tk_chooseDirectory}
catch {ase::ui::camp_cancel $gkey}
catch {destroy $rw}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
