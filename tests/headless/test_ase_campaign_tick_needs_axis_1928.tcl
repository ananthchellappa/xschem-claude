## test_ase_campaign_tick_needs_axis_1928.tcl -- issue 1928: the box that switches an
## ASE-L campaign on needs an axis.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_tick_needs_axis_1928
##
## WHAT THE USER MET (Simulation > Campaign…). The box `Run this bench as a campaign`
## could be ticked while the campaign had no axis; OK stored the campaign as on with no
## axes; the form opened again showed the box unticked, and OK then stored it as off.
## Deleting the last axis left the box ticked. A campaign counts as switched on only
## when it has an axis (`ase::campaign_enabled`), so the tick said one thing and every
## run did another.
##
## THE USER'S CHOICE (6 December 2026): the tick needs an axis. With no axis the box
## cannot be set, and a sentence in the form says to add an axis first.
##
## Rows N run on both arms (what is stored and what every reader answers, with no
## window). Rows T read the form after a click, an OK and the form opened again; they
## need a display.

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
set scratch [test_scratch camptick1928]
catch {test_sim_registry_isolate}

## a product proc's answer, or what it raised
proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}

if {[catch {

## ── THE BENCH: one source, a state view, a session ─────────────────────────────
set GSCH "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nC {devices/vsource} 600 -300 0 0 {name=V1 value=1}\n"
file mkdir [file join $scratch glib bench schematic]
set f [::open [file join $scratch glib bench schematic bench.sch] w]
puts -nonewline $f $GSCH
::close $f
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch run]
file mkdir $GRUN
set gst [ase::session_state $gkey]
dict set gst rundir $GRUN
dict set gst analyses {{type op enabled 1}}
ase::session_update $gkey $gst

proc t_sweep {} { global gkey ; return [ase::state_get [ase::session_state $gkey] sweep] }
proc t_store {sw} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st sweep $sw
  ase::session_update $gkey $st
}
set AX {kind temp values {27 85}}

## ── N: WITH NO WINDOW ──────────────────────────────────────────────────────────
## N1: the proc behind the form's OK and its Run (`ase::ui::camp_form_state`), asked
## the way a script would: the tick's variable set, no axis.
t_store {}
set ::ase::ui::dlg($gkey,camp,axes) {}
set ::ase::ui::dlg($gkey,camp,enabled) 1
set n1 [ase::state_get [t_ans ase::ui::camp_form_state $gkey] sweep]
set ::ase::ui::dlg($gkey,camp,axes) [list $AX]
set n1b [ase::state_get [t_ans ase::ui::camp_form_state $gkey] sweep]
set ::ase::ui::dlg($gkey,camp,enabled) 0
set n1c [ase::state_get [t_ans ase::ui::camp_form_state $gkey] sweep]
check "N1 the state the form's OK stores, asked by a script with the tick's variable\
 set: with no axis there is no campaign in it; with an axis the campaign is on, and\
 with the variable cleared it is off with its axis kept" \
  [list $n1 $n1b $n1c] \
  [list {} [dict create enabled 1 axes [list $AX]] [dict create enabled 0 axes [list $AX]]]
unset -nocomplain ::ase::ui::dlg($gkey,camp,axes) ::ase::ui::dlg($gkey,camp,enabled)

## N2: a bench ALREADY stored as on with no axes (the older form wrote that) is a
## bench that runs once for every reader: not switched on, no point, nothing the
## campaign's refusals or notes say, and the run takes the ordinary road.
t_store {enabled 1 axes {}}
set n2st [ase::session_state $gkey]
check "N2 a bench stored with the campaign on and no axis: every reader answers as\
 for a bench with no campaign (not switched on, no refusal, no note), and nothing\
 rewrote what is stored" \
  [list [ase::campaign_enabled $n2st] [t_ans ase::campaign_refusals ngspice $n2st] \
        [t_ans ase::campaign_notes ngspice $n2st] [t_sweep]] \
  [list 0 {} {} {enabled 1 axes {}}]

## N3: nothing changes for a campaign that has an axis.
t_store [dict create enabled 1 axes [list $AX]]
set n3on [ase::campaign_enabled [ase::session_state $gkey]]
set n3n [t_ans ase::campaign_count [ase::session_state $gkey]]
t_store [dict create enabled 0 axes [list $AX]]
check "N3 a campaign with an axis is on when stored on (two points over 27 and 85)\
 and off when stored off" \
  [list $n3on $n3n [ase::campaign_enabled [ase::session_state $gkey]]] {1 2 0}
t_store {}

## ── T: THE FORM ────────────────────────────────────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: T1 T2 T3 T4 T5 T6 T7 the Campaign form on a display (no DISPLAY)"
} else {
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  proc t_open {} {
    global gkey gw
    catch {ase::ui::camp_cancel $gkey}
    ase::ui::campaign_dialog $gkey
    for {set i 0} {$i < 250 && ![winfo ismapped $gw]} {incr i} { after 20 ; update }
    update
  }
  ## a click as a hand makes it: a disabled box must not answer one
  proc t_click {w} {
    event generate $w <Enter>
    event generate $w <ButtonPress-1> -x 5 -y 5
    event generate $w <ButtonRelease-1> -x 5 -y 5
    ## OK takes its own dialog down: the button may be gone by now
    if {[winfo exists $w]} { event generate $w <Leave> }
    update
  }
  ## what the user reads of the box: {ticked, can be set}
  proc t_box {} {
    global gkey gw
    return [list [set ::ase::ui::dlg($gkey,camp,enabled)] \
                 [expr {[$gw.on cget -state] ne {disabled}}]]
  }
  proc t_note {} { global gw ; return [$gw.note cget -text] }
  ## an axis through the form's own Add… dialog: Temperature, the list 27 85
  proc t_add_axis {} {
    global gkey gtop gw
    t_click $gw.ax.b.add
    set x $gtop.campax
    for {set i 0} {$i < 250 && ![winfo exists $x.kind]} {incr i} { after 20 ; update }
    set lbl [dict get [ase::campaign_kind_entry ngspice temp] label]
    $x.kind set $lbl
    event generate $x.kind <<ComboboxSelected>>
    update
    $x.src.values delete 0 end
    $x.src.values insert 0 {27 85}
    event generate $x.src.values <KeyRelease>
    update
    t_click $x.btns.proceed
    update
    return [llength [$gw.ax.tv children {}]]
  }
  set CURE "Press [ase::ui::lbl_camp_add] to add one"
  set BOX [ase::ui::lbl_camp_enabled]

  ## T1: no axis. The box does not answer; the form says what to press; OK stores
  ## no campaign; the form opened again reads the same.
  t_store {}
  t_open
  set t1a [t_box]
  t_click $gw.on
  set t1b [t_box]
  set t1n [t_note]
  t_click $gw.btns.proceed
  set t1s [t_sweep]
  t_open
  check "T1 a bench with no campaign: the box is clear and cannot be set, a click on\
 it changes nothing, and the form says to press Add… and names the box; OK stores no\
 campaign; the form opened again shows the same box and the same sentence" \
    [list $t1a $t1b [expr {[string first $CURE $t1n] >= 0}] \
          [expr {[string first $BOX $t1n] >= 0}] $t1s [winfo exists $gw] \
          [t_box] [expr {[t_note] eq $t1n}]] \
    {{0 0} {0 0} 1 1 {} 1 {0 0} 1}

  ## T2: with an axis the box is the user's, as before.
  set t2n [t_add_axis]
  set t2a [t_box]
  set t2note [t_note]
  t_click $gw.on
  set t2b [t_box]
  t_click $gw.btns.proceed
  set t2s [t_sweep]
  t_open
  check "T2 an axis added with Add…: the box can be set and the sentence about\
 pressing Add… is gone; clicked, it is ticked; OK stores the campaign on with its\
 axis, it counts as switched on, and the form opened again shows the box ticked" \
    [list $t2n $t2a [expr {[string first $CURE $t2note] < 0}] $t2b \
          [ase::state_get $t2s enabled] [llength [ase::state_get $t2s axes]] \
          [ase::campaign_enabled [ase::session_state $gkey]] [t_box]] \
    {1 {0 1} 1 {1 1} 1 1 1 {1 1}}

  ## T3: the last axis deleted while the box is ticked.
  $gw.ax.tv selection set [lindex [$gw.ax.tv children {}] 0]
  update
  t_click $gw.ax.b.del
  set t3a [t_box]
  set t3n [t_note]
  t_click $gw.on
  set t3b [t_box]
  t_click $gw.btns.proceed
  set t3s [t_sweep]
  t_open
  check "T3 the last axis deleted while the box is ticked: the box is clear and cannot\
 be set, the form says the box was cleared because a campaign needs an axis and what\
 to press; OK stores no campaign; the form opened again no longer says cleared" \
    [list $t3a [expr {[string first [t_ans ase::ui::lbl_camp_cleared] $t3n] >= 0}] \
          [expr {[string first $CURE $t3n] >= 0}] $t3b $t3s \
          [ase::campaign_enabled [ase::session_state $gkey]] [t_box] \
          [expr {[string first [t_ans ase::ui::lbl_camp_cleared] [t_note]] < 0}]] \
    {{0 0} 1 1 {0 0} {} 0 {0 0} 1}

  ## T4: a bench already stored as on with no axes.
  t_store {enabled 1 axes {}}
  t_open
  set t4a [t_box]
  set t4n [t_note]
  catch {ase::ui::camp_cancel $gkey}
  update
  set t4c [t_sweep]
  t_open
  t_click $gw.btns.proceed
  check "T4 a bench stored with the campaign on and no axis: the form shows the box\
 clear, says the bench is stored that way, runs once and that OK stores the campaign\
 as switched off, and says what to press; Cancel leaves what is stored; OK stores no\
 campaign" \
    [list $t4a [expr {[string first [t_ans ase::ui::lbl_camp_cleared stored] $t4n] >= 0}] \
          [expr {[string first $CURE $t4n] >= 0}] $t4c [t_sweep]] \
    {{0 0} 1 1 {enabled 1 axes {}} {}}

  ## T5: a script that sets the tick's variable with no axis and syncs the form.
  t_open
  set ::ase::ui::dlg($gkey,camp,enabled) 1
  ase::ui::camp_sync $gkey
  update
  set t5a [t_box]
  set t5n [t_note]
  ase::ui::camp_ok $gkey
  update
  check "T5 the tick's variable set by a script with no axis: the form takes it off\
 and says so, and the OK door stores no campaign" \
    [list $t5a [expr {[string first [t_ans ase::ui::lbl_camp_cleared] $t5n] >= 0}] [t_sweep]] \
    {{0 0} 1 {}}

  ## T6: what must not change. A seed typed before any axis is kept by OK (the
  ## campaign stored off); with an axis the box toggles and OK stores each side.
  t_open
  $gw.sd.e delete 0 end
  $gw.sd.e insert 0 4242
  event generate $gw.sd.e <KeyRelease>
  update
  t_click $gw.btns.proceed
  set t6a [t_sweep]
  t_open
  t_add_axis
  t_click $gw.on
  t_click $gw.btns.proceed
  set t6b [t_sweep]
  t_open
  t_click $gw.on
  set t6box [t_box]
  t_click $gw.btns.proceed
  check "T6 a seed typed with no axis is stored with the campaign off; with an axis\
 added and the box ticked OK stores it on with the seed; the box clicked again is\
 clear and can be set, and OK stores the campaign off with its axis and seed kept" \
    [list $t6a [ase::state_get $t6b enabled] [ase::state_get $t6b seed] \
          [llength [ase::state_get $t6b axes]] $t6box \
          [ase::state_get [t_sweep] enabled] [ase::state_get [t_sweep] seed] \
          [llength [ase::state_get [t_sweep] axes]]] \
    {{enabled 0 axes {} seed 4242} 1 4242 1 {0 1} 0 4242 1}
  catch {ase::ui::camp_cancel $gkey}

  ## T7 (review, R4): a tick the USER set comes back with the axis. Ticked, the axis
  ## deleted, another added: the box is ticked again and the note is the ticked
  ## campaign's, so nothing runs without the checks of a ticked campaign. A box the
  ## user cleared stays clear through the same delete and add.
  t_store {}
  t_open
  t_add_axis
  t_click $gw.on
  $gw.ax.tv selection set [lindex [$gw.ax.tv children {}] 0]
  update
  t_click $gw.ax.b.del
  set t7a [t_box]
  t_add_axis
  set t7b [t_box]
  set t7n [t_note]
  t_click $gw.btns.proceed
  set t7s [t_sweep]
  t_open
  t_click $gw.on
  $gw.ax.tv selection set [lindex [$gw.ax.tv children {}] 0]
  update
  t_click $gw.ax.b.del
  t_add_axis
  check "T7 the box ticked, the axis deleted (the box clear and greyed), an axis added\
 again: the box is ticked again, the note says what the campaign will run, and OK\
 stores it on; the same delete and add after the user cleared the box leaves it\
 clear, and it can be set" \
    [list $t7a $t7b [string match {campaign: 2 points*} $t7n] \
          [ase::state_get $t7s enabled] [llength [ase::state_get $t7s axes]] [t_box]] \
    {{0 0} {1 1} 1 1 1 {0 1}}
  catch {ase::ui::camp_cancel $gkey}
}

} terr]} { check {Z0 the rows ran to the end} "RAISED:$terr [string range $::errorInfo 0 600]" {} }

t_finish
