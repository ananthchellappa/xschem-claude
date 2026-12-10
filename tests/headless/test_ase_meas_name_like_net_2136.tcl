## test_ase_meas_name_like_net_2136.tcl -- issue 2136: one sentence in the Measurements
## form when a measurement's name is a net that a later row reads through `v( )`.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_meas_name_like_net_2136
##
## WHAT THE USER MET. `vbg` = the average of `v(vbg)` listed first, `top` = the maximum
## of `v(vbg)`, `e` = `2*v(vbg)`: `top` read `-` and `e` twice the MEASUREMENT `vbg`,
## with nothing said. The simulator keeps a measurement's result as a vector called
## by the measurement's name, and `v(x)` reads a vector called `x`.
## Rows M2136-N ask the finder and the sentence with no window (both arms); rows
## M2136-F type in the Measurements form and read its note. The simulator's own
## reading was measured by hand with the real simulator (the issue file has the
## figures): no row here starts one.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name shadow2136
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]

proc t_m {name kind target {an tran}} {
  return [dict create name $name kind $kind enabled 1 analysis $an target $target]
}
proc t_p {name expr {an tran}} { return [dict create name $name kind param enabled 1 analysis $an expr $expr] }
## the netlist ASE-L has in hand for the bench: its nets are vbg and out
set NETS [file join $scratch bench_nets.spice]
t_wr $NETS "* bench\nv1 vbg 0 1\nr1 vbg out 1k\nr2 out 0 1k\n.end\n"
## the session's bench with a transient and an operating point, and the measurements
## `meas`; `nets` 1: the bench's netlist is in hand, as a netlist made by ASE-L leaves
## it (ase::facts_capture); 0: none is (the nets are not known)
proc t_set {meas {nets 1}} {
  global gkey scratch NETS
  set st [ase::session_state $gkey]
  dict set st rundir [file join $scratch run]
  dict set st analyses {{type tran enabled 1 stop 4u step 10n} {type op enabled 1}}
  dict set st measurements $meas
  ase::session_update $gkey $st
  if {$nets} { ase::facts_capture $st $NETS } else { set ::ase::netlist_facts_slot [dict create] }
  return $st
}
proc t_sh {meas i {nets 1}} { return [t_ans ase::meas_name_shadows ngspice [t_set $meas $nets] $i] }
proc t_line {name later} {
  return "ase: $later reads v($name), and behind a measurement called $name the simulator takes that for\
 this measurement's result, not for the net $name (it then reads - or a figure of this measurement): to read the net there, give this\
 measurement another name"
}
set CARD [list [t_m vbg avg v(vbg)] [t_m top max v(vbg)] [t_p e 2*v(vbg)]]

if {[catch {

## ── N: THE FINDER AND THE SENTENCE (both arms) ──────────────────────────────────
check "M2136-N1 the card's rows on a bench that has the net vbg: vbg the average of v(vbg), then top\
 the maximum of v(vbg) and e = 2*v(vbg), an Expression over other measurements: for vbg the row behind\
 it that reads the net through v(vbg) is top (e is not counted: for that kind the measurement is what\
 v(vbg) is for); for top and for e, none" \
  [list [t_sh $CARD 0] [t_sh $CARD 1] [t_sh $CARD 2]] {top {} {}}
check "M2136-N2 the sentence for it names the first such row and says how many more, the measurement,\
 what the simulator does and the cure; for one row behind, that row alone" \
  [list [t_ans ase::meas_name_shadow_line vbg {top e}] [t_ans ase::meas_name_shadow_line vbg top]] \
  [list [t_line vbg "'top' below (and 1 more)"] [t_line vbg "'top' below"]]
check "M2136-N3 the name is not refused: each of the three rows is judged as before (ok)" \
  [list [lindex [ase::meas_verdict ngspice [t_set $CARD] [lindex $CARD 0]] 0] \
        [lindex [ase::meas_verdict ngspice [t_set $CARD] [lindex $CARD 1]] 0] \
        [lindex [ase::meas_verdict ngspice [t_set $CARD] [lindex $CARD 2]] 0]] {ok ok ok}
check "M2136-N4 the row that reads v(vbg) stands IN FRONT of vbg (it reads the net: measured): nothing\
 is found; nor when the row behind reads another net, a net whose name only starts or ends like it,\
 or the measurement by its bare name" \
  [list [t_sh [list [t_m top max v(vbg)] [t_m vbg avg v(vbg)]] 1] \
        [t_sh [list [t_m vbg avg v(vbg)] [t_m top max v(out)]] 0] \
        [t_sh [list [t_m vbg avg v(vbg)] [t_m top max v(vbg2)] [t_m t2 max v(xvbg)] [t_m t3 max xv(vbg)]] 0] \
        [t_sh [list [t_m vbg avg v(vbg)] [t_p e 2*vbg]] 0]] {{} {} {} {}}
check "M2136-N5 capitals and blanks aside: the measurement called VBG, a row behind whose Signal reads\
 V( vbg ): found, and the sentence writes the name as it was typed" \
  [list [t_sh [list [t_m VBG avg v(vbg)] [t_m top max {V( vbg )}]] 0] \
        [string match {ase: 'top' below reads v(VBG), and behind a measurement called VBG *} [t_ans ase::meas_name_shadow_line VBG top]]] {top 1}
set off0 [list [dict replace [t_m vbg avg v(vbg)] enabled 0] [t_m top max v(vbg)]]
set off1 [list [t_m vbg avg v(vbg)] [dict replace [t_m top max v(vbg)] enabled 0] [t_m low min v(vbg)]]
check "M2136-N6 the measurement switched off (it is not made: v(vbg) behind it is the net): nothing;\
 the row behind switched off: it is not named, the next one is" \
  [list [t_sh $off0 0] [t_sh $off1 0]] {{} low}
check "M2136-N7 the row behind reads another analysis (the operating point, where the transient's\
 measurement is not): nothing; a row behind with no name does not reach the simulator: nothing" \
  [list [t_sh [list [t_m vbg avg v(vbg)] [t_m top max v(vbg) op]] 0] \
        [t_sh [list [t_m vbg avg v(vbg)] [dict remove [t_p e 2*v(vbg)] name]] 0]] {{} {}}
check "M2136-N8 a place that is no row of the list, and a list with one row: nothing, nothing raised" \
  [list [t_sh $CARD 7] [t_sh $CARD -1] [t_sh $CARD x] [t_sh [list [t_m vbg avg v(vbg)]] 0]] {{} {} {} {}}
check "M2136-N9 a name that is NO net of the bench (m1 = the average of v(out); a row behind reads\
 v(m1), as a Maximum or inside an Expression: it uses the measurement, which is right as it stands):\
 nothing is found" \
  [list [t_sh [list [t_m m1 avg v(out)] [t_m d max v(m1)]] 0] \
        [t_sh [list [t_m m1 avg v(out)] [t_p d 2*v(m1)]] 0]] {{} {}}
check "M2136-N10 a real net (vbg) with ONLY an Expression over other measurements behind it: nothing;\
 with an Expression and then a Maximum behind it: the Maximum alone is named" \
  [list [t_sh [list [t_m vbg avg v(vbg)] [t_p e 2*v(vbg)]] 0] \
        [t_sh [list [t_m vbg avg v(vbg)] [t_p e 2*v(vbg)] [t_m top max v(vbg)]] 0]] {{} top}
check "M2136-N11 no netlist of the bench is in hand (the nets are not known): nothing is found for the\
 card's rows, and nothing is netlisted to ask; with the netlist in hand again: top" \
  [list [t_sh $CARD 0 0] [dict size $::ase::netlist_facts_slot] [t_sh $CARD 0 1]] {{} 0 top}

## ── F: THE FORM ────────────────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: M2136-F1 to M2136-F9 the Measurements form: its note under the row called like a net, the name typed and the field left, the name changed, OK, where the buttons stand (no DISPLAY)"
} else {
  t_set $CARD
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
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
  check "M2136-F1 the Measurements form on the card's rows, the row vbg shown: the note under the form\
 reads the one sentence, which names top; the OK button is in view" \
    [list [t_note] [t_okview]] [list [t_line vbg "'top' below"] 1]
  $MW.rows selection set 1 ; update
  t_until [list expr {[$::MW.form.name get] eq {top}}] 4000
  set f2 [t_note]
  $MW.rows selection set 0 ; update
  t_until [list expr {[$::MW.form.name get] eq {vbg}}] 4000
  check "M2136-F2 the row top picked: its note is empty (the sentence stands at the row whose name it\
 is); the row vbg picked again: the sentence again" \
    [list $f2 [t_note]] [list {} [t_line vbg "'top' below"]]
  ## the keyboard is really moved: into the Name field, and out of it to the next
  ## field of the form (a leave that only goes to another window does nothing: F8)
  proc t_enter {} {
    global MW
    focus -force $MW.form.name ; update
    t_until {expr {[focus] eq "$::MW.form.name"}} 4000
  }
  proc t_leave {} {
    global MW
    focus [tk_focusNext $MW.form.name] ; update
    t_until {expr {[focus] ne "$::MW.form.name"}} 4000 ; update
  }
  ## where the form stands and how large it is, where its OK button stands, how high the note is
  proc t_place {} {
    global MW
    update idletasks
    set ok {}
    set todo [list $MW]
    while {[llength $todo]} {
      set todo [lassign $todo w]
      if {[winfo class $w] in {Button TButton} && [$w cget -text] eq {OK}} { set ok [winfo rooty $w] }
      foreach c [winfo children $w] { lappend todo $c }
    }
    return [list [wm geometry $MW] $ok [winfo height $MW.note]]
  }
  set g0 [t_place]
  ## the name typed: another name first, then the net's
  t_enter
  $MW.form.name delete 0 end ; $MW.form.name insert 0 vbg_avg
  t_leave
  set f3a [t_note] ; set g1 [t_place]
  t_enter
  $MW.form.name delete 0 end
  set f3keys {}
  foreach ch {v b g} {
    $MW.form.name insert end $ch
    event generate $MW.form.name <KeyRelease> -keysym $ch ; update
    lappend f3keys [t_note]
  }
  t_leave
  set g2 [t_place]
  check "M2136-F3 the name changed to vbg_avg and the keyboard moved to the next field: the note is\
 empty. The name vbg typed again, key by key: nothing is said at a key; the field left: the sentence,\
 once; the field still holds vbg (the name is not refused) and the OK button is in view" \
    [list $f3a $f3keys [t_note] [$MW.form.name get] [t_okview]] \
    [list {} {{} {} {}} [t_line vbg "'top' below"] vbg 1]
  ## a refusal of the row stands alone
  t_enter
  $MW.form.name delete 0 end
  t_leave
  set f4 [t_note]
  t_enter
  $MW.form.name insert 0 vbg
  t_leave
  check "M2136-F4 the name taken out and the field left: the note is the row's own refusal (a row needs\
 a name), alone; the name typed back: the sentence" \
    [list [expr {$f4 ne {} && ![string match {*takes that for*} $f4]}] [t_note]] [list 1 [t_line vbg "'top' below"]]
  check "M2136-F7 the form does not move and keeps its size at a leave of the Name field: its place and\
 size, the place of its OK button and the height of the note are the same when the sentence goes\
 and when it comes back as they were before the first leave; the sentence that came back stands\
 whole (its tip is not owed)" \
    [list [expr {$g1 eq $g0}] [expr {$g2 eq $g0}] [ase::ui::tip_text $MW.note 1 1]] {1 1 {}}
  ## the keyboard only goes to another window
  t_enter
  $MW.form.name delete 0 end ; $MW.form.name insert 0 zz
  focus -force $gtop ; update
  t_until {expr {[focus] ne "$::MW.form.name"}} 4000 ; update
  set f8 [list [t_note] [t_place] [ase::meas_name [lindex [ase::ui::meas_rows $gkey] 0]]]
  t_enter
  $MW.form.name delete 0 end ; $MW.form.name insert 0 vbg
  t_leave
  check "M2136-F8 a name half changed (zz) and the keyboard taken by ANOTHER window (the session\
 window): nothing is done: the note still reads the sentence, the form stands as it stood and the\
 working copy still holds vbg; back in the form, the name put right and the field left: the sentence" \
    [list $f8 [t_note]] [list [list [t_line vbg "'top' below"] $g0 vbg] [t_line vbg "'top' below"]]
  ase::ui::meas_ok $gkey ; update
  set names {}
  foreach r [ase::meas_rows [ase::session_state $gkey]] { lappend names [ase::meas_name $r] }
  check "M2136-F5 OK: the form closes and the session holds the three measurements under their names,\
 vbg among them (nothing was refused)" \
    [list [winfo exists $MW] $names] [list 0 {vbg top e}]
  ## a list with no such row: the form says nothing
  t_set [list [t_m vbg avg v(vbg)] [t_m top max v(out)]]
  set MW [ase::ui::measurements_dialog $gkey 0]
  t_until [list winfo ismapped $MW] 8000 ; update
  set f6a [t_note]
  ase::ui::meas_cancel $gkey ; update
  ## the sentence COMES at a leave, into a note that was empty
  t_set [list [t_m vbg_avg avg v(vbg)] [t_m top max v(vbg)]]
  set MW [ase::ui::measurements_dialog $gkey 0]
  t_until [list winfo ismapped $MW] 8000 ; update
  set g9 [t_place] ; set f9a [t_note]
  t_enter
  $MW.form.name delete 0 end ; $MW.form.name insert 0 vbg
  t_leave
  set f9 [list [expr {[t_place] eq $g9}] [t_note] [ase::ui::tip_text $MW.note 1 1] [t_okview]]
  $MW.rows selection set 1 ; update
  t_until [list expr {[$::MW.form.name get] eq {top}}] 4000
  $MW.rows selection set 0 ; update
  t_until [list expr {[$::MW.form.name get] eq {vbg}}] 4000
  set f9b [list [t_note] [ase::ui::tip_text $MW.note 1 1] [expr {[lindex [t_place] 2] > [lindex $g9 2]}] [t_okview]]
  ase::ui::meas_cancel $gkey ; update
  check "M2136-F9 a form opened on a row called vbg_avg (its note empty), the name changed to vbg and\
 the field left: the form does not move or grow, the note holds the sentence, of which its first line\
 shows, and the note's tip holds the whole; the OK button is in view. At the next rebuild (another row\
 shown, and this one again) the note takes the height of the sentence and its tip is not owed" \
    [list $f9a $f9 $f9b] \
    [list {} [list 1 [t_line vbg "'top' below"] [t_line vbg "'top' below"] 1] [list [t_line vbg "'top' below"] {} 1 1]]
  check "M2136-F6 a list where no row behind vbg reads v(vbg): the note is empty; the form given up\
 with Cancel; nothing was raised in the whole of F" \
    [list $f6a [winfo exists $MW] $::t_bg] [list {} 0 {}]
}

## ── S: NO NETLIST IN HAND: THE DRAWN SHEET IS ASKED (ase::ui::meas_shadows) ────────
## The bench's own sheet (one net, A) is shown in the editor; then another sheet is.
## Nothing is netlisted: the facts ASE-L holds stay empty through the whole of S.
set BSCH [file join $scratch glib bench schematic bench.sch]
proc t_ui {meas i} { global gkey ; return [t_ans ase::ui::meas_shadows $gkey ngspice [t_set $meas 0] $i] }
set SA [list [t_m a avg v(a)] [t_m top max v(a)]]
t_wr [file join $scratch other.sch] [string map {lab=A lab=Q} $GSCH]
set s0 [t_ui $SA 0]
xschem load $BSCH
check "M2136-S1 before the bench's first netlist (no netlist in hand), the bench's sheet in the editor:\
 a = the average of v(a) and behind it top = the maximum of v(a), on a sheet that has the net A: the\
 drawn sheet is asked and top is found; a name that is no net there (m1, read behind as v(m1)):\
 nothing; only an Expression behind: nothing; no netlist was made for it" \
  [list [expr {[lsearch -exact [t_ans ase::ui::meas_sheet_nets $gkey] A] >= 0}] [t_ui $SA 0] \
        [t_ui [list [t_m m1 avg v(a)] [t_m d max v(m1)]] 0] [t_ui [list [t_m a avg v(a)] [t_p e 2*v(a)]] 0] \
        [dict size $::ase::netlist_facts_slot]] {1 top {} {} 0}
xschem load [file join $scratch other.sch]
check "M2136-S2 ANOTHER sheet in the editor (not the bench's) and no netlist in hand: the sheet is not\
 asked and nothing is found (so it was before the bench's sheet was shown: $s0); the bench's sheet shown\
 again: top" \
  [list [t_ans ase::ui::meas_sheet_nets $gkey] [t_ui $SA 0] $s0 \
        [apply {{} { global BSCH SA ; xschem load $BSCH ; return [t_ui $SA 0] }}]] {{} {} {} top}
check "M2136-S3 a netlist in hand that does NOT hold the net wins over the sheet (its nets are vbg and\
 out): nothing is found for a, though the sheet shown has the net A" \
  [list [t_ans ase::ui::meas_shadows $gkey ngspice [t_set $SA 1] 0]] {{}}
if {!$GUI} {
  puts "skip: M2136-S4 the Measurements form before the bench's first netlist: the sentence under the row called like a net of the drawn sheet; the note's marks gone with the form (no DISPLAY)"
} else {
  t_set $SA 0
  set MW [ase::ui::measurements_dialog $gkey 0]
  t_until [list winfo ismapped $MW] 8000 ; update
  set s4 [list [t_note] [info exists ::ase::ui::linecut($MW.note)]]
  ase::ui::meas_cancel $gkey ; update
  check "M2136-S4 the Measurements form opened before the bench's first netlist, the bench's sheet in the\
 editor, the row a shown: the note reads the sentence, naming top (and the note carries its mark for\
 the tip); the form given up: the mark of its note is gone with it; nothing was raised" \
    [list $s4 [winfo exists $MW] [info exists ::ase::ui::linecut($MW.note)] [info exists ::ase::ui::linebase($MW.note)] $::t_bg] \
    [list [list [t_line a "'top' below"] 1] 0 0 0 {}]
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
