## test_ase_meas_note_anew_2180.tcl -- issue 2180: the note under the Measurements form
## is written anew at every click of a row and when a field of the row's kind is left.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_meas_note_anew_2180
##
## WHAT THE USER MET. (1) Before the bench's first netlist the sentence of issue 2136
## hangs on the sheet the editor is on. With the row `vbg` shown and its note empty
## (the editor on another window), the pointer taken over the schematic window and
## the row `vbg` clicked again: the note stayed empty, until another row was clicked
## and then `vbg`. (2) With the sentence standing at a row, its `Signal` emptied and
## the field left: the sentence still stood where the row's own refusal belongs; and
## after `Signal` was typed the refusal still stood, until the row was shown again.
## Row H2180-N1 asks the entry of the click with no form up (both arms); rows H2180-F
## click and type in the form.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name note2180
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]
source [file join [file dirname [info script]] meas_file_fixture_2179.tcl]

set RUN [t_newdir run]
set SA [list [t_m a avg] [t_m top max]]
proc t_line {name later} {
  return "ase: $later reads v($name), and behind a measurement called $name the simulator takes that for\
 this measurement's result, not for the net $name (it then reads - or a figure of this measurement): to read the net there, give this\
 measurement another name"
}

if {[catch {

check "H2180-N1 the entry of a click on a row of the Measurements form, asked with no form up: nothing\
 is done and nothing is raised" \
  [t_ans ase::ui::meas_row_clicked $gkey] {}

if {!$GUI} {
  puts "skip: H2180-F1 to H2180-F5 the Measurements form: a click on the row already shown writes its note anew; the note after the Signal field is emptied, typed and left (no DISPLAY)"
} else {
  set BSCH [file join $scratch glib bench schematic bench.sch]
  t_wr [file join $scratch other.sch] [string map {lab=A lab=Q} $GSCH]
  ## before the bench's first netlist, ANOTHER sheet in the editor
  t_bench2 $RUN {} $SA 0
  xschem load [file join $scratch other.sch]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  t_bench2 $RUN {} $SA 0
  set MW [ase::ui::measurements_dialog $gkey 0]
  t_until [list winfo ismapped $MW] 8000 ; update
  proc t_note {} { global MW ; return [$MW.note cget -text] }
  ## the lower edge of the form's OK button against the screen: 1 when it is in view
  proc t_okview {} {
    global MW
    update idletasks
    set todo [list $MW]
    while {[llength $todo]} {
      set todo [lassign $todo w]
      if {[winfo class $w] in {Button TButton} && [$w cget -text] eq {OK}} {
        set y [expr {[winfo rooty $w] + [winfo height $w]}]
        return [expr {[winfo ismapped $w] && $y > 0 && $y <= [winfo screenheight $w]}]
      }
      foreach c [winfo children $w] { lappend todo $c }
    }
    return NO-OK-BUTTON
  }
  ## a click of the first mouse button on row `i` of the form's list, each press two
  ## seconds after the last (two presses with no time between them are a double click)
  set ::t_time 100000
  proc t_click {i} {
    global MW
    set tv $MW.rows
    set it [lindex [$tv children {}] $i]
    $tv see $it ; update
    lassign [$tv bbox $it] x y w h
    set px [expr {$x + 30}] ; set py [expr {$y + $h / 2}]
    incr ::t_time 2000
    event generate $tv <Enter> -x $px -y $py
    event generate $tv <Motion> -x $px -y $py
    event generate $tv <ButtonPress-1> -x $px -y $py -time $::t_time
    event generate $tv <ButtonRelease-1> -x $px -y $py -time [expr {$::t_time + 80}]
    update
    return [$tv selection]
  }
  set f1a [list [$MW.form.name get] [t_note] [dict size $::ase::netlist_facts_slot]]
  ## the pointer's visit to the schematic window: the editor is on the bench's sheet
  xschem load $BSCH
  set f1b [t_note]
  set sel [t_click 0]
  t_until {expr {[t_note] ne {}}} 3000
  check "H2180-F1 before the bench's first netlist, the editor on another sheet: the row a is shown and\
 its note is empty (no netlist is in hand). The bench's sheet in the editor again, nothing clicked: the\
 note is still empty. A CLICK on the row a, which is the row already shown: the note reads the\
 sentence, naming top; the row is still the one selected and shown, and the OK button is in view" \
    [list $f1a $f1b $sel [$MW.form.name get] [t_note] [t_okview]] \
    [list {a {} 0} {} 0 a [t_line a "'top' below"] 1]
  set g0 [wm geometry $MW]
  t_click 0
  check "H2180-F2 the same row clicked once more: the note reads the same sentence, and the form stands\
 where it stood with the size it had" \
    [list [t_note] [expr {[wm geometry $MW] eq $g0}]] [list [t_line a "'top' below"] 1]
  ## the editor back on the other sheet (the pointer over another window): the click
  ## writes what is true at that moment
  xschem load [file join $scratch other.sch]
  t_click 0
  t_until {expr {[t_note] eq {}}} 3000
  set f3a [t_note]
  xschem load $BSCH
  t_click 1
  t_until [list expr {[$::MW.form.name get] eq {top}}] 4000
  set f3b [list [$MW.form.name get] [t_note]]
  check "H2180-F3 with another sheet in the editor again, the row a clicked: its note is empty (the\
 nets are not known there); a click on ANOTHER row shows that row, as it always did (top: no note)" \
    [list $f3a $f3b] [list {} {top {}}]
  ase::ui::meas_cancel $gkey ; update

  ## ANOTHER FIELD THAN NAME IS LEFT (a netlist in hand)
  t_bench2 $RUN {} $SA 1
  set MW [ase::ui::measurements_dialog $gkey 0]
  t_until [list winfo ismapped $MW] 8000 ; update
  set E $MW.form.ftarget
  proc t_into {e} { focus -force $e ; update ; t_until [list expr "\[focus\] eq {$e}"] 4000 }
  proc t_out {e} {
    focus [tk_focusNext $e] ; update
    t_until [list expr "\[focus\] ne {$e}"] 4000 ; update
  }
  set f4a [list [$MW.form.name get] [winfo exists $E] [t_note]]
  set g4 [wm geometry $MW]
  t_into $E
  $E delete 0 end
  event generate $E <KeyRelease> -keysym BackSpace ; update
  set f4key [t_note]
  t_out $E
  set f4b [t_note]
  check "H2180-F4 a netlist in hand, the row a shown: the sentence stands. Its Signal emptied: nothing\
 is said at the key; the field LEFT for the next field of the form: the note is the row's own\
 refusal (it needs a value for Signal), alone; the form stands where it stood" \
    [list $f4a $f4key [string match {*needs a value for Signal*} $f4b] [string match {*takes that for*} $f4b] \
          [expr {[wm geometry $MW] eq $g4}]] \
    [list [list a 1 [t_line a "'top' below"]] [t_line a "'top' below"] 1 0 1]
  t_into $E
  $E insert 0 v(a)
  t_out $E
  check "H2180-F5 Signal typed again and the field left: the refusal is gone and the sentence stands\
 again; the working copy holds the Signal; the OK button is in view and nothing was raised in the\
 whole of F" \
    [list [t_note] [dict get [lindex [ase::ui::meas_rows $gkey] 0] target] [t_okview] $::t_bg] \
    [list [t_line a "'top' below"] v(a) 1 {}]
  ase::ui::meas_cancel $gkey ; update
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
