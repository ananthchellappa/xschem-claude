## test_ase_wheel_over_dropdown_1934.tcl -- issue 1934: the mouse wheel over a drop-down
## of an ASE-L window never changes its value.
##
## Run:  tests/headless/run_suites.sh test_ase_wheel_over_dropdown_1934
##
## WHAT THE USER MET. In an ASE-L form that does not scroll, a turn of the wheel with the
## pointer over a drop-down stepped to its next value with no click: the Mode of `sens`
## went from `DC` to `AC` and the rows of the form changed; the Sweep of `ac` went from
## `dec` to `oct`. It is how the toolkit's drop-down behaves.
##
## THE USER'S CHOICE (6 December 2026): "The wheel never changes a drop-down in an ASE-L
## form. A value changes only by a click or the keyboard; each ASE-L dialog's drop-downs
## get a tag, so that the other drop-downs of xschem are not touched."
##
## Every row reads widgets on a display; with none the suite prints one `skip:` line.
##
## D1 is the fence: it opens every window the session window's menus open, every window
## behind a button of those whose label ends in an ellipsis, Choose Analyses on every
## analysis type and the Campaign Results table, and fails on a drop-down that does not
## carry the tag. A dialog added later is met by that walk.
## D2 turns the wheel over every one of them that is on screen; D3 is the card's two by
## name; D4 the keyboard and the click; D5 the list of an opened drop-down; D6 a form
## that scrolls; D7 the drop-downs outside ASE-L; D8 the session window's own.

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
set scratch [test_scratch wheel1934]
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

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D3 D4 D5 D6 D7 D8 D9 the wheel over the drop-downs of ASE-L windows (no DISPLAY)"
  t_finish
}

if {[catch {

## ── THE STAND-IN SIMULATOR, FOR THE CAMPAIGN RESULTS TABLE ─────────────────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [t_wr [file join $scratch stub.raw] "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
exit 0
}
t_wr [file join $BIN whsim] [string map [list @RAW@ $RAWF] $STUB] 0755
catch {ase::sim_register wh1934 [file join $BIN whsim]}
catch {ase::sim_select wh1934}

## ── THE BENCH ──────────────────────────────────────────────────────────────────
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
file mkdir [file join $scratch glib bench schematic]
t_wr [file join $scratch glib bench schematic bench.sch] $GSCH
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
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize [xschem cellview_path glib/bench ngspice_state1]]
set GRUN [file join $scratch grun]
file mkdir $GRUN
set st [ase::session_state $gkey]
dict set st rundir $GRUN
dict set st analyses {{type op enabled 1}}
dict set st sim_entry {name wh1934}
dict set st variables {{name myres value 1k}}
dict set st sweep {enabled 1 axes {{kind var name myres values {1k 2k}}}}
ase::session_update $gkey $st
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }

puts "MEASURE the wheel as this Tk delivers it: Tk [info patchlevel] on [tk windowingsystem];\
 the toolkit's own drop-down answers <Button-4> with {[string trim [bind TCombobox <Button-4>]]},\
 <Button-5> with {[string trim [bind TCombobox <Button-5>]]}, <MouseWheel> with {[string trim [bind TCombobox <MouseWheel>]]}"

## every widget under `w`, toplevels below it included
proc t_walk {w} {
  set out [list $w]
  foreach c [winfo children $w] { set out [concat $out [t_walk $c]] }
  return $out
}
proc t_combos {w} {
  set out {}
  foreach c [t_walk $w] { if {[winfo class $c] eq {TCombobox}} { lappend out $c } }
  return $out
}
proc t_tagged {cb} { return [expr {[lindex [bindtags $cb] 0] eq {AseFitWheel}}] }
## a drop-down a turn of the wheel could change: on screen, not disabled, two values
proc t_live {cb} {
  if {![winfo exists $cb] || ![winfo viewable $cb]} { return 0 }
  if {[$cb instate disabled]} { return 0 }
  return [expr {[llength [$cb cget -values]] > 1}]
}
## one turn each way, as buttons and as <MouseWheel>; what the drop-down then holds
proc t_wheel {cb} {
  foreach ev {<Button-5> <Button-4> <Button-5>} {
    if {[winfo exists $cb]} { catch {event generate $cb $ev} ; catch {update} }
  }
  foreach d {-120 120 -120} {
    if {[winfo exists $cb]} { catch {event generate $cb <MouseWheel> -delta $d} ; catch {update} }
  }
  if {![winfo exists $cb]} { return GONE }
  return [$cb get]
}

## ── D1: THE FENCE ──────────────────────────────────────────────────────────────
foreach p {tk_chooseDirectory tk_getSaveFile tk_getOpenFile} {
  catch {rename ::$p ::t_real_$p}
  proc ::$p {args} { return {} }
}
catch {rename ::tk_messageBox ::t_real_tk_messageBox}
proc ::tk_messageBox {args} { return ok }
proc t_tops {} {
  set out {}
  foreach c [t_walk .] { if {[winfo class $c] eq {Toplevel}} { lappend out $c } }
  return $out
}
set tops0 [t_tops]
## the entries that do something other than open a window of ASE-L
set DENY {Close {Netlist and Run} Run Stop Recreate Display {Select On Design} {Find in design}
          {Find next} {Direct Plot} {Highlight Non-Converged Nodes} {Waveform Viewer} Calculator
          {Design Window}}
proc t_entries {m} {
  set out {}
  set n [$m index end]
  if {$n eq {none}} { return {} }
  for {set i 0} {$i <= $n} {incr i} {
    set t [$m type $i]
    if {$t eq {cascade}} {
      set sub [$m entrycget $i -menu]
      if {$sub ne {} && [winfo exists $sub]} { set out [concat $out [t_entries $sub]] }
    } elseif {$t eq {command}} {
      lappend out [list $m $i [$m entrycget $i -label] [$m entrycget $i -state]]
    }
  }
  return $out
}
## a campaign run first, so that Results… is the table with its three drop-downs
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gtop.camp] 8000
set d1run [t_ans ase::ui::camp_run $gkey]
update
set opened {}
foreach e [t_entries $gtop.mb] {
  lassign $e m i label state
  if {$state eq {disabled} || [lsearch -exact $DENY $label] >= 0} { continue }
  catch {$m invoke $i}
  catch {update}
  lappend opened $label
}
## one level down: the buttons whose label ends in an ellipsis
set pressed {}
foreach top [winfo children $gtop] {
  if {[winfo class $top] ne {Toplevel}} { continue }
  foreach c [t_walk $top] {
    if {![winfo exists $c] || [winfo class $c] ni {Button TButton}} { continue }
    set t {} ; catch {set t [$c cget -text]}
    if {[string index $t end] ne "…"} { continue }
    if {[catch {$c cget -state} s] || $s eq {disabled}} { continue }
    catch {$c invoke}
    catch {update}
    lappend pressed "[winfo name $top]:$t"
  }
}
## Choose Analyses on every analysis type, its drop-downs read each time; and the
## rows a pick brings (a pick of each value of each drop-down of the form)
set bad {} ; set seen {} ; set types {}
catch {set types [ase::analysis_types [ase::ui::chana_sim $gkey]]}
foreach ty $types {
  catch {ase::ui::choose_analyses $gkey $ty}
  catch {update}
  ## the section of the noise sources, where the form has one: opened, and a source
  ## added, which brings the drop-downs of its fields
  if {[winfo exists $gtop.chana.noise.hdr]} {
    catch {$gtop.chana.noise.hdr invoke} ; catch {update}
    catch {$gtop.chana.noise.bar.add invoke} ; catch {update}
  }
  foreach cb [t_combos $gtop] {
    lappend seen $cb
    if {![t_tagged $cb]} { lappend bad "$ty:$cb" }
  }
  foreach cb [t_combos $gtop.chana] {
    if {![winfo exists $cb] || ![t_live $cb]} { continue }
    foreach v [$cb cget -values] {
      if {![winfo exists $cb]} { break }
      catch {$cb set $v ; event generate $cb <<ComboboxSelected>>}
      catch {update}
      foreach c2 [t_combos $gtop.chana] {
        lappend seen $c2
        if {![t_tagged $c2]} { lappend bad "$ty/$v:$c2" }
      }
    }
  }
}
foreach cb [t_combos $gtop] {
  lappend seen $cb
  if {![t_tagged $cb]} { lappend bad $cb }
}
## a window that came up outside the session window and holds a drop-down would not
## be reached by the guard: every ASE-L window is a child of its session's window
set stray {}
foreach t [t_tops] {
  if {[lsearch -exact $tops0 $t] >= 0 || $t eq $gtop || [string match $gtop.* $t]} { continue }
  if {[llength [t_combos $t]]} { lappend stray $t }
}
set seen [lsort -unique $seen]
set d1wins {}
foreach c $seen {
  set n [lindex [split $c .] 2]
  if {[winfo class $gtop.$n] ne {Toplevel}} { set n (main) }
  dict incr d1wins $n
}
puts "MEASURE D1 opened [llength $opened] menu entries, pressed [llength $pressed] buttons with an ellipsis,\
 [llength $types] analysis types; drop-downs met: [llength $seen], by window: $d1wins"
puts "MEASURE D1 pressed: $pressed"
check "D1 every window the session window's menus open, every window behind a button of\
 those whose label ends in an ellipsis, Choose Analyses on every analysis type and after\
 every pick in it, and the Campaign Results table: every drop-down carries the tag in\
 front of its class, none of these windows stands outside the session window, and the\
 walk met the drop-downs of at least eight windows" \
  [list [lsort -unique $bad] $stray \
        [expr {[dict size $d1wins] >= 8}] \
        [expr {[llength $seen] >= 15 && [lsearch -glob $seen *.noise.ed.*] >= 0 && [lsearch -glob $seen *.noise.bar.*] >= 0}] [winfo exists $gtop.campres.hist.col] [winfo exists $gtop.camp]] \
  {{} {} 1 1 1 1}

## ── D2: THE WHEEL OVER EVERY DROP-DOWN THAT IS ON SCREEN ───────────────────────
## issue 2283: the options form opens on its `Global` tab, which holds no drop-down. Its
## `Scope:` drop-down is on the tab `All options`, brought in front here as a click on
## the tab does, so that it is on screen and turned over with the others.
catch {ase::ui::gopt_tab $gkey all} ; catch {update}
set changed {} ; set turned 0
foreach cb [t_combos $gtop] {
  if {![t_live $cb]} { continue }
  set top [winfo toplevel $cb]
  if {[t_ans ase::ui::fit_scrolls $top] eq {1}} { continue }
  set v0 [$cb get]
  set v1 [t_wheel $cb]
  incr turned
  if {$v1 ne $v0} { lappend changed "$cb: {$v0} -> {$v1}" }
}
check "D2 the wheel turned both ways, as buttons 4 and 5 and as <MouseWheel>, over every\
 drop-down on screen in the session window and its dialogs that do not scroll: none\
 changes its value (more than ten were turned over)" \
  [list $changed [expr {$turned > 10}]] {{} 1}

## ── D3: THE CARD'S TWO, BY NAME ────────────────────────────────────────────────
## the drop-down of Choose Analyses that shows `val`
proc t_chana_cb {val} {
  global gtop
  foreach cb [t_combos $gtop.chana] {
    if {[winfo viewable $cb] && [$cb get] eq $val} { return $cb }
  }
  return {}
}
## the rows of the form on screen: its widgets that are mapped
proc t_form_rows {} {
  global gtop
  set o {}
  foreach c [t_walk $gtop.chana] { if {[winfo ismapped $c]} { lappend o $c } }
  return $o
}
catch {ase::ui::choose_analyses $gkey sens}
update
set d3cb [t_chana_cb DC]
set d3rows [t_form_rows]
set d3a NOPICKER
if {$d3cb ne {}} { set d3a [list [t_wheel $d3cb] [expr {[t_form_rows] eq $d3rows}]] }
catch {ase::ui::choose_analyses $gkey ac}
update
set d3cb2 [t_chana_cb dec]
set d3b NOPICKER
if {$d3cb2 ne {}} { set d3b [t_wheel $d3cb2] }
check "D3 Choose Analyses, sens: the wheel over Mode leaves it at DC and the rows of the\
 form as they were; ac: the wheel over Sweep leaves it at dec" [list $d3a $d3b] {{DC 1} dec}

## ── D4: A CLICK AND THE KEYBOARD STILL CHANGE IT ───────────────────────────────
## The keyboard: Down opens the list, Down moves in it, Return takes the row. The
## click: on the drop-down's arrow, then on a row of the list.
catch {ase::ui::choose_analyses $gkey ac}
update
set cb [t_chana_cb dec]
set d4 NOPICKER
if {$cb ne {}} {
  set vals [$cb cget -values]
  set i0 [lsearch -exact $vals dec]
  set want [lindex $vals [expr {$i0 + 1 < [llength $vals] ? $i0 + 1 : $i0 - 1}]]
  set key [expr {$i0 + 1 < [llength $vals] ? {Down} : {Up}}]
  focus -force $cb
  t_until [list expr "\[focus\] eq {$cb}"] 5000
  event generate $cb <KeyPress-Down> ; update
  set lb $cb.popdown.f.l
  set posted [t_until [list winfo ismapped $lb] 5000]
  focus -force $lb ; update
  event generate $lb <KeyPress-$key> ; update
  event generate $lb <KeyPress-Return> ; update
  set d4k [list $posted [expr {[winfo exists $cb] ? [$cb get] : {GONE}}]]
  ## and back by a click
  set cb [t_chana_cb $want]
  set d4c NOPICKER
  if {$cb ne {}} {
    event generate $cb <ButtonPress-1> -x [expr {[winfo width $cb] - 8}] -y 8
    event generate $cb <ButtonRelease-1> -x [expr {[winfo width $cb] - 8}] -y 8
    update
    set lb $cb.popdown.f.l
    t_until [list winfo ismapped $lb] 5000
    lassign [$lb bbox $i0] x y w h
    event generate $lb <Motion> -x [expr {$x + 6}] -y [expr {$y + 6}]
    event generate $lb <ButtonPress-1> -x [expr {$x + 6}] -y [expr {$y + 6}]
    event generate $lb <ButtonRelease-1> -x [expr {$x + 6}] -y [expr {$y + 6}]
    update
    set d4c [expr {[winfo exists $cb] ? [$cb get] : [expr {[t_chana_cb dec] ne {} ? {dec} : {GONE}}]}]
  }
  set d4 [list $d4k $d4c]
  set d4exp [list [list 1 $want] dec]
} else { set d4exp X }
check "D4 the Sweep of ac by the keyboard (Down opens the list, an arrow moves in it,\
 Return takes the row): the value steps to its neighbour; by a click on the arrow and\
 on the row `dec` of the list: back to dec" $d4 $d4exp

## ── D5: THE LIST OF AN OPENED DROP-DOWN STILL SCROLLS WITH THE WHEEL ───────────
## A drop-down of ASE-L with more rows than its list shows at once (the Column of
## Campaign Results, given forty names here), opened; the wheel over the list.
set cb $gtop.campres.hist.col
set d5 NOPICKER
if {[winfo exists $cb]} {
  set had [$cb cget -values] ; set v0 [$cb get]
  set many {} ; for {set i 0} {$i < 40} {incr i} { lappend many row$i }
  $cb configure -values $many
  ttk::combobox::Post $cb
  set lb $cb.popdown.f.l
  t_until [list winfo ismapped $lb] 5000
  update
  set y0 [lindex [$lb yview] 0]
  event generate $lb <Button-5> ; update
  set y1 [lindex [$lb yview] 0]
  event generate $lb <MouseWheel> -delta -120 ; update
  set y2 [lindex [$lb yview] 0]
  ttk::combobox::Unpost $cb
  update
  set d5 [list [expr {$y0 == 0}] [expr {$y1 > $y0 || $y2 > $y0}] [$cb get]]
  $cb configure -values $had
  set d5exp [list 1 1 $v0]
} else { set d5exp X }
check "D5 the list of an opened drop-down (forty rows) scrolls when the wheel turns\
 over it, and the drop-down keeps its value" $d5 $d5exp

## ── D6: A FORM THAT SCROLLS: THE WHEEL OVER A DROP-DOWN SCROLLS THE FORM ───────
catch {ase::ui::choose_analyses $gkey ac}
update
set cw $gtop.chana
t_until [list winfo ismapped $cw] 8000
wm geometry $cw [winfo width $cw]x[expr {[winfo reqheight $cw] - 120}]
set d6s [t_until [list ase::ui::fit_scrolls $cw] 8000]
update
set cb [t_chana_cb dec]
set d6 NOPICKER
if {$cb ne {} && $d6s} {
  set o0 $::ase::ui::fit($cw,off)
  event generate $cb <Button-5> ; update
  set o1 $::ase::ui::fit($cw,off)
  set v1 [expr {[winfo exists $cb] ? [$cb get] : {GONE}}]
  event generate $cb <Button-4> ; update
  set o2 $::ase::ui::fit($cw,off)
  set d6 [list [expr {$o1 > $o0}] [expr {$o2 < $o1}] $v1]
}
check "D6 Choose Analyses made shorter than its form, so that it scrolls: the wheel over\
 the Sweep drop-down scrolls the form down and up again, and Sweep stays at dec" \
  [list $d6s $d6] {1 {1 1 dec}}
catch {wm geometry $cw {}}
update

## ── D7: THE DROP-DOWNS OUTSIDE ASE-L ARE THE TOOLKIT'S ─────────────────────────
## One made here in a window of its own, and one in a window that is not a session's
## but takes its colours from ASE-L's walk, as windows of the Waveform Viewer do:
## neither carries the tag, the class has the toolkit's own wheel binding and no
## option was added for it, and the wheel steps the value as the toolkit does.
set d7class [list [bind TCombobox <Button-4>] [bind TCombobox <Button-5>] [bind TCombobox <MouseWheel>]]
toplevel .t1934
wm geometry .t1934 +40+40
ttk::combobox .t1934.a -state readonly -values {one two three}
.t1934.a set one
frame .t1934.f
ttk::combobox .t1934.f.b -state readonly -values {one two three}
.t1934.f.b set one
pack .t1934.a .t1934.f .t1934.f.b
t_until [list winfo viewable .t1934.f.b] 8000
catch {ase::ui::apply_theme .t1934.f}
update
event generate .t1934.a <Button-5> ; update
event generate .t1934.f.b <Button-5> ; update
check "D7 a drop-down in a window that is not ASE-L's, and one in such a window that was\
 sent through ASE-L's colour walk (as the Waveform Viewer sends windows of its own):\
 neither carries the tag, the wheel steps both to their next value as the toolkit does,\
 and the toolkit's class still has its own wheel bindings, unchanged by this suite's\
 windows" \
  [list [lsearch -exact [bindtags .t1934.a] AseFitWheel] [lsearch -exact [bindtags .t1934.f.b] AseFitWheel] \
        [.t1934.a get] [.t1934.f.b get] \
        [expr {$d7class eq [list [bind TCombobox <Button-4>] [bind TCombobox <Button-5>] [bind TCombobox <MouseWheel>]]}] \
        [expr {[string match *ase::* [join $d7class { }]] || [string match *AseFit* [join $d7class { }]]}]] \
  {-1 -1 two two 1 0}
destroy .t1934

## ── D8: THE MAIN WINDOW'S OWN DROP-DOWN (the plot destination) ─────────────────
set cb $gtop.status.dest
set d8a [list [t_tagged $cb] [$cb get]]
set d8b [t_wheel $cb]
check "D8 the plot destination in the session window's status bar carries the tag, and\
 the wheel over it leaves the destination as it was" \
  [list [lindex $d8a 0] [expr {$d8b eq [lindex $d8a 1]}] \
        [expr {[ase::plot_dest_of [ase::session_state $gkey]] eq [ase::ui::plot_dest_code $d8b]
               || [ase::plot_dest_of [ase::session_state $gkey]] eq {}}]] {1 1 1}

## ── D9: THE THREE PICKERS OF THE CAMPAIGN RESULTS WINDOW, BY NAME ──────────────
set d9 {}
foreach cb [list $gtop.campres.hist.col $gtop.campres.sc.x $gtop.campres.sc.y] {
  if {![winfo exists $cb] || ![t_live $cb]} { lappend d9 "NOT-LIVE:$cb" ; continue }
  set v0 [$cb get]
  lappend d9 [list [t_tagged $cb] [expr {[t_wheel $cb] eq $v0}]]
}
check "D9 Column, X and Y of the Campaign Results window: each carries the tag, and the\
 wheel over it, both ways and both kinds of event, leaves its pick" $d9 {{1 1} {1 1} {1 1}}

foreach p {tk_chooseDirectory tk_getSaveFile tk_getOpenFile tk_messageBox} {
  catch {rename ::$p {}} ; catch {rename ::t_real_$p ::$p}
}

} err]} {
  check "X0 the suite ran to its end" "RAISED:$err\n[string range $::errorInfo 0 900]" {}
}
t_finish
