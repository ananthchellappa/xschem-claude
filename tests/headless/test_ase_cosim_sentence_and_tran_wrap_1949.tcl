# test_ase_cosim_sentence_and_tran_wrap_1949.tcl -- issue 1949: the sentence
# for a co-simulation supply that was given and passed over also stands in the
# ASE-L session window, over the status bar; the status line of Choose Analyses
# wraps, so a long value no longer widens the form.
#
# The user's answers of 2026-12-07: "The sentence also in the ASE-L window. Over
# the status bar, as the other notices of this round" and "The form's status
# line wraps. The form keeps its width and grows by a line".
#
#   SC  core, both arms: ase::cosim_supply_why (what the session window asks).
#       ONE RULE: the line is about the last deck written for a run of that
#       session window; it ends at the window's next run, at a Load State in
#       it, at any change of the supply's text in it, and does not come back
#       before a deck says it again. Only the window whose run it was.
#   SW  on a display: the session window. The deck of a co-simulation is
#       rendered with the session's own state (what Netlist and Run does first),
#       then the status changes as a run's does: the sentence over the status
#       bar, inside the window, wrapped; the status word the run's; the cure
#       followed in Variables > Edit...; a door's refusal over it; a bench with
#       no co-simulation; the notice of issue 1938 standing too; a second
#       session window on the same bench; Load State of five kinds of state;
#       the cure typed under another entry's refusal.
#   TW  on a display: Choose Analyses. A stop time of 45 characters and one of
#       200 with no blank: the form's width, the lines of its status line, OK
#       and Cancel in view; back to its height when the sentence goes; the form
#       dragged short; the same line under the form of another analysis.
#   RS, RD, SB  on a display: the status lines of Results > Select..., of
#       Results > Delete... and of the browser of Save State wrap, and the
#       dialogs keep their width and their height, on dialogs made as tall as
#       the screen.
#       `skip:` without a display.
#
# Runs on both arms. NO ROW WAITS A FIXED TIME: the form rows poll with a bound.
# The simulator is not started: SW renders the deck and changes the status.
set ::autosave_backup 0
set fail 0
set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }
proc pcall {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR:$r" }
  return $r
}

set no_recent_files 1
set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch asecosim1949]

set ::said {}
if {[info commands ::ciw_echo] ne {}} { rename ::ciw_echo ::ciw_echo_orig_1949 }
proc ::ciw_echo {line {tag {}}} { lappend ::said [list $tag $line] }
proc said_like {pat} {
  set o {}
  foreach e $::said { if {[string match $pat [lindex $e 1]]} { lappend o [lindex $e 1] } }
  return $o
}

if {[catch {

set sim [pcall {ase::default_simulator}]
set render [pcall {ase::backend_hook $sim render_deck}]
# a netlist with one co-simulation model, and the same bench with none
set cnl "* issue 1949\nvdd vdd 0 dc 1.8\na1 \[ a \] \[ q \] counter\nr1 a 0 1k\n.model counter d_cosim simulation=\"./counter.so\" delay=0\n.GLOBAL GND\n.end\n"
set pnl "* issue 1949\nvdd vdd 0 dc 1.8\nr1 vdd 0 1k\n.GLOBAL GND\n.end\n"
set SVAR "ASE: the design variable VDD holds '3.3V', which cannot be read as a plain number, so the default bridge models of the co-simulation use 1.8 V. Give VDD a plain number such as 3.3 (Variables > Edit…)."
set SVS "ASE: the co-simulation supply '0x10' cannot be read as a number, so the default bridge models use 1.8 V. It is the `vsupply` of the line `cosim` in this bench's .state file, which no form edits: write a plain number such as 3.3 there, or take `vsupply` out and give the bench a design variable named VDD (Variables > Edit…)."

# ============================================================================
# the bench of every row: one cell, three state views of it (two are opened as
# session windows on a display; the third is only a file to load), and a cell
# with a long name for the browser of Save State
# ============================================================================
set GSCH "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nC {devices/vsource} 600 -300 0 0 {name=V1 value=1}\n"
set LONGCELL a_cell_with_a_long_name_for_the_hint_of_the_browser_of_save_state_1949
foreach c [list bench $LONGCELL] {
  file mkdir [file join $scratch glib $c schematic]
  set f [::open [file join $scratch glib $c schematic $c.sch] w]
  puts -nonewline $f $GSCH
  ::close $f
}
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set GRUN [file join $scratch run]
file mkdir $GRUN
# the session's bench with `vdd` in its variable VDD (and, `vs` given, a `vsupply`)
proc k_set {key vdd {vs -}} {
  set st [ase::session_state $key]
  dict set st rundir $::GRUN
  dict set st analyses {{type op enabled 1} {type tran enabled 1 step 1u stop 2m}}
  set c [dict create build never trace 0 attach 0]
  if {$vs ne {-}} { dict set c vsupply $vs }
  dict set st cosim $c
  dict set st variables [list [dict create name VDD value $vdd] {name CL value 1p}]
  dict set st pre_commands {}
  ase::session_update $key $st
}
foreach {n vdd} {1 3.3V 2 3.3 3 3.3V 4 3.3V 5 3.3V} {
  library_new_view glib bench ngspice_state$n ngspice_state$n
  set gpath$n [file normalize [xschem cellview_path glib/bench ngspice_state$n]]
  if {[set gpath$n] eq {}} { error "fixture: state view $n did not resolve" }
  set k$n [ase::session_key glib bench ngspice_state$n]
  ase::session_open [set k$n] [set gpath$n]
  k_set [set k$n] $vdd
}
set gkey $k1
# the files Load State is given: the second view holds a plain VDD, the third
# the text, the fourth the text and bridges of its own, the fifth the text and
# `cosim bridges 0`, and a state of another cell (no co-simulation) the text
set st [ase::session_state $k4]
dict set st pre_commands [list [dict create cmd {pre_set auto_bridge_d_in = ( ".model my_adc adc_bridge( in_low = 1 in_high = 2 )" "auto_bridge%d [ %s ] [ %s ] my_adc" )}]]
ase::session_update $k4 $st
set st [ase::session_state $k5]
dict set st cosim [dict create build never trace 0 attach 0 bridges 0]
ase::session_update $k5 $st
library_new_view glib $LONGCELL ngspice_state1 ngspice_state1
set gpath6 [file normalize [xschem cellview_path glib/$LONGCELL ngspice_state1]]
set k6 [ase::session_key glib $LONGCELL ngspice_state1]
ase::session_open $k6 $gpath6
k_set $k6 3.3V
foreach k [list $k2 $k3 $k4 $k5 $k6] { ase::session_save $k }
foreach k [list $k3 $k4 $k5 $k6] { ase::session_close $k }

# ============================================================================
# SC* -- what the session window asks of core
# ============================================================================
proc cstate {cell vars {vs -}} {
  set st [ase::state_default]
  dict set st design [dict create lib aselib cell $cell view schematic]
  dict set st rundir $::scratch
  dict set st analyses {{type op enabled 0} {type tran enabled 1 step 1n stop 1u}}
  set c [dict create build never trace 0 attach 0]
  if {$vs ne {-}} { dict set c vsupply $vs }
  dict set st cosim $c
  dict set st variables $vars
  return $st
}
proc deck {st nl} {
  if {[catch {$::render $st $nl} d]} { return "ERR:$d" }
  return [regexp -all {out_high = } $d]
}
proc k_deck {key nl} { deck [ase::session_state $key] $nl }
# a run of the session: its deck written, and the run started on it (what
# ase::ui::run_started does with the deck's sentence)
proc k_run {key nl} {
  set d [k_deck $key $nl]
  pcall {ase::cosim_supply_take $key}
  return $d
}
proc why {key} { pcall {ase::cosim_supply_why $key} }
check "SC0 the window takes what its run's deck said where the run starts: ase::ui::run_started calls ase::cosim_supply_take, and Load State ends the record (ase::ui::load_state_commit)" \
  [list [string match *cosim_supply_take* [info body ase::ui::run_started]] [string match *cosim_supply* [info body ase::ui::load_state_commit]]] {1 1}
set w0 [why $k1]
set d1 [k_run $k1 $cnl]
check "SC1 before any run of a session nothing stands for it; after a run whose deck gave the default bridges 1.8 V in the place of a design variable VDD of '3.3V', the sentence stands for its window, in the Command window's words" \
  [list $w0 $d1 [why $k1]] [list {} 1 $SVAR]
k_set $k1 3.3 ; set w2a [why $k1]
k_set $k1 3.3V ; set w2b [why $k1]
set d2 [k_run $k1 $cnl] ; set w2c [why $k1]
k_set $k1 {5 volts} ; set w2d [why $k1]
k_set $k1 3.3V
check "SC2 ...the line is about that deck and ends with any change of the supply's text: the variable given a plain number, nothing; the first text typed back, still nothing (it does not come back before a deck says it again); the next run's deck says it again; another text that is no number ends it too" \
  [list $w2a $w2b $d2 $w2c $w2d] [list {} {} 1 $SVAR {}]
set d3a [k_run $k1 $cnl]
set d3 [k_run $k2 $cnl] ; set w3 [list [why $k2] [why $k1]]
set d3b [k_run $k2 $pnl] ; set w3b [list [why $k2] [why $k1]]
check "SC3 the notice is the session's, not the design's: a run of a second state of the same bench (a plain VDD), with a co-simulation or without one, says nothing for that session and leaves the first one's standing (it ended the first one's record)" \
  [list $d3 $w3 $d3b $w3b] [list 1 [list {} $SVAR] 0 [list {} $SVAR]]
set d4 [k_run $k1 $pnl] ; set w4 [why $k1]
set d4b [k_run $k1 $cnl] ; set w4b [why $k1]
check "SC4 a session whose last run had no co-simulation is told nothing whatever its variable VDD holds; its next run with the default bridges and the text has the sentence back" \
  [list $d4 $w4 $d4b $w4b] [list 0 {} 1 $SVAR]
k_set $k1 3.3V 0x10 ; set w5a [why $k1] ; set d5 [k_run $k1 $cnl] ; set w5 [why $k1]
k_set $k1 3.3V ; set w5b [why $k1]
check "SC5 the `vsupply` of the state file's line `cosim` the same way: typed, it ends the line of the deck before; the next run has its own sentence, naming the file's line and the two cures; taken out again, nothing" \
  [list $w5a $d5 $w5 $w5b] [list {} 1 $SVS {}]
check "SC6 the Command window has its sentence once for the decks rendered, the same words" \
  [said_like {ASE: the design variable VDD holds '3.3V'*}] [list $SVAR]
set d7a [k_run $k1 $cnl]
set d7 [deck [cstate nosession1949 {{name VDD value 3.3V}}] $pnl]
set w7 [why $k1]
set d7b [k_run $k1 $cnl]
ase::session_update $k2 [ase::session_state $k1]
set w7b [list [why $k1] [why $k2]]
k_set $k2 3.3
check "SC7 only the window whose run the deck was written for: a deck written for no run (a campaign's point, a golden) leaves the line as it stood; and a second session that holds the very same text, and never ran on it, is told nothing (it was told with the first)" \
  [list $d7a $d7 $w7 $d7b $w7b] [list 1 0 $SVAR 1 [list $SVAR {}]]
# the rows of the window start from a session whose last run had no co-simulation
k_run $k1 $pnl

# ============================================================================
# SW*, TW* -- on a display
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: SW1 SW2 SW3 SW4 SW5 SW6 SW7 SW8 SW9 SW10 TW1 TW2 TW3 TW4 TW5 TW6 RS1 RD1 SB1 every row reads the session window or a dialog on a display (no DISPLAY)"
} else {
  # until the window has stood still for a while, bounded
  proc f_wait {top} {
    update
    set last {} ; set same 0
    for {set i 0} {$i < 200 && $same < 10} {incr i} {
      after 20 ; update
      if {![winfo exists $top]} { return }
      set now [list [wm geometry $top] [winfo reqheight $top]]
      if {$now eq $last} { incr same } else { set same 0 ; set last $now }
    }
  }
  proc f_mapped {top} {
    for {set i 0} {$i < 250 && ![winfo ismapped $top]} {incr i} { after 20 ; update }
    f_wait $top
  }
  # 1 when `w` is the window found at its own centre, and its lower edge is on the screen
  proc f_seen {w} {
    if {![winfo exists $w] || ![winfo ismapped $w]} { return 0 }
    set x [expr {[winfo rootx $w] + [winfo width $w] / 2}]
    set y [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    return [expr {[winfo containing $x $y] eq $w
      && [winfo rooty $w] + [winfo height $w] <= [winfo screenheight $w]
      && [winfo rootx $w] + [winfo width $w] <= [winfo screenwidth $w]}]
  }
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  f_mapped $gtop

  # what the session window shows: {status word, its colour, the sentence over
  # the status bar, that line inside the window and no wider than it, found at
  # its own centre}
  proc s_shows {} {
    f_wait $::gtop
    set w $::gtop.why
    set in 0 ; set seen 0
    if {[winfo exists $w] && [winfo ismapped $w]} {
      set in [expr {[winfo rooty $w] >= [winfo rooty $::gtop]
        && [winfo rooty $w] + [winfo height $w] <= [winfo rooty $::gtop] + [winfo height $::gtop]
        && [winfo width $w] <= [winfo width $::gtop]
        && [$w cget -wraplength] > 0 && [$w cget -wraplength] <= [winfo width $::gtop]}]
      set seen [f_seen $w]
    }
    return [list [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] \
              [ase::ui::status_why_text $::gkey] $in $seen]
  }
  # the deck of the session's bench as it is now, as Netlist and Run renders it
  proc s_deck {nl} { k_run $::gkey $nl }
  # the line standing again: the text in VDD, a run of the co-simulation
  proc s_arm {} {
    k_set $::gkey 3.3V
    s_deck $::cnl
    ase::ui::set_status $::gkey ok
    return [lindex [s_shows] 2]
  }
  # Variables > Edit... on the row named VDD, `v` typed as its value, OK
  proc s_edit {v {nm VDD}} {
    set i 0
    foreach r [ase::state_get [ase::session_state $::gkey] variables] {
      if {[ase::state_get $r name] eq $nm} { break }
      incr i
    }
    ase::ui::variable_editor $::gkey $i
    update
    set w $::gtop.edvar
    if {![winfo exists $w]} { return "no editor" }
    $w.value delete 0 end
    $w.value insert 0 $v
    ase::ui::variable_editor_ok $::gkey
    update
    foreach r [ase::state_get [ase::session_state $::gkey] variables] {
      if {[ase::state_get $r name] eq $nm} { return [ase::state_get $r value] }
    }
    return {}
  }

  ase::ui::set_status $gkey idle
  set sh0 [s_shows]
  set dk1 [s_deck $cnl]
  ase::ui::set_status $gkey running
  set sh1 [s_shows]
  check "SW1 a bench whose design variable VDD holds '3.3V', its co-simulation's deck rendered and the run started: the sentence stands over the status bar, inside the session window and no wider than it, where nothing stood (it was in the Command window alone, under the other windows); the status word is the run's, Running" \
    [list [lrange $sh0 2 2] $dk1 [lindex $sh1 0] [lrange $sh1 2 4]] [list {{}} 1 {Status: Running} [list $SVAR 1 1]]
  ase::ui::set_status $gkey ok
  set sh2 [s_shows]
  ase::ui::set_status $gkey fail
  set sh2f [s_shows]
  ase::ui::set_status $gkey ok
  check "SW2 ...it stands through the run's end, under the word and the colour the run gave: the green Ready of a run that ended well, the red Error of one that failed" \
    [list [lrange $sh2 0 2] [lrange $sh2f 0 2]] [list [list {Status: Ready} Green $SVAR] [list {Status: Error} red $SVAR]]
  set e3 [s_edit 5V]
  set sh3 [s_shows]
  check "SW3 Variables > Edit... with another text that is no plain number (5V): the sentence of the last deck, which quoted 3.3V, goes (the next run says the new one), and the status word is untouched" \
    [list $e3 [lindex $sh3 0] [lindex $sh3 2]] [list 5V {Status: Ready} {}]
  set a4 [s_arm]
  set e4 [s_edit 3.3]
  set sh4 [s_shows]
  check "SW4 the cure the sentence names, followed: Variables > Edit..., VDD given 3.3, OK: the sentence is gone from over the status bar and the status word is what the run left" \
    [list $a4 $e4 [lindex $sh4 0] [lindex $sh4 2]] [list $SVAR 3.3 {Status: Ready} {}]
  set dk5 [s_deck $cnl]
  ase::ui::set_status $gkey running
  set sh5 [s_shows]
  ase::ui::set_status $gkey ok
  set e5 [s_edit 3.3V]
  set sh5b [s_shows]
  check "SW5 ...and the next run of the cured bench says nothing; the text typed back in the form after it, with no new run: still nothing (the line is the last deck's, and that deck took the supply), the status word untouched" \
    [list $dk5 [lrange $sh5 0 2] $e5 [lindex $sh5b 0] [lindex $sh5b 2]] [list 1 {{Status: Running} orange {}} 3.3V {Status: Ready} {}]
  # a door's refusal over the notice, an edit of the bench under it
  set dk6 [s_deck $cnl]
  ase::ui::set_status $gkey ok
  set sh6 [s_shows]
  ase::ui::door_refused $gkey "ase: a door that did nothing, for this row"
  ase::ui::populate $gkey
  set sh6b [s_shows]
  ase::ui::set_status $gkey ok
  set sh6c [s_shows]
  set dk6p [s_deck $pnl]
  ase::ui::set_status $gkey ok
  set sh6d [s_shows]
  check "SW6 with the text back and a deck that passed it over the sentence stands again; a door's refusal said over it is not taken down or written over by an edit of the bench; the next change of the status has the notice back; and a deck of the bench with no co-simulation in it ends it" \
    [list $dk6 [lindex $sh6 2] [lindex $sh6b 0] [lindex $sh6b 2] [lindex $sh6c 2] $dk6p [lrange $sh6d 0 2]] \
    [list 1 $SVAR {Status: Error} "ase: a door that did nothing, for this row" $SVAR 0 {{Status: Ready} Green {}}]

  # the notice of issue 1938 standing too: its reason kept for the sheet as its
  # capture keeps it (set here, not by an edited sheet: no schematic is touched)
  set dp7 [ase::ui::design_path $gkey]
  set dk7 [s_deck $cnl]
  dict set ::ase::op_cards_whyd $dp7 "ASE: the reason of issue 1938, for this row."
  ase::ui::set_status $gkey ok
  set sh7 [s_shows]
  dict unset ::ase::op_cards_whyd $dp7
  ase::ui::set_status $gkey ok
  set sh7b [s_shows]
  set e7 [s_edit 3.3]
  set sh7c [s_shows]
  check "SW7 with the notice of a netlist written without its device OP save cards standing too, the one line over the status bar holds both sentences, that one first, inside the window; when its cause ends the supply's stands alone; and the supply's cure then leaves nothing" \
    [list [expr {$dp7 ne {}}] $dk7 [lindex $sh7 2] [lrange $sh7 3 4] [lindex $sh7b 2] $e7 [lindex $sh7c 2]] \
    [list 1 1 "ASE: the reason of issue 1938, for this row.\n$SVAR" {1 1} $SVAR 3.3 {}]

  # two session windows on one bench (the second reader's M2 and S-L1)
  set a8 [s_arm]
  ase::open_state glib bench ngspice_state2
  update
  set btop [ase::ui::window_for $k2]
  if {$btop eq {} || ![winfo exists $btop]} { error "fixture: no second session window" }
  f_mapped $btop
  # the second window holds the very same text, and the FIRST one runs
  ase::session_update $k2 [ase::session_state $gkey]
  ase::ui::populate $k2
  set dk8a [s_deck $cnl]
  ase::ui::set_status $gkey ok
  ase::ui::populate $k2
  f_wait $btop
  set sh8a [list [ase::ui::status_why_text $k2] [lindex [s_shows] 2]]
  # the second window with a plain VDD runs its own co-simulation
  k_set $k2 3.3
  set dk8 [k_run $k2 $cnl]
  ase::ui::set_status $k2 running
  ase::ui::set_status $k2 ok
  f_wait $btop
  set sh8b [list [$btop.status.stat cget -text] [ase::ui::status_why_text $k2]]
  set e8c [s_edit 2p CL]
  set sh8c [s_shows]
  set v8 {}
  foreach r [ase::state_get [ase::session_state $gkey] variables] {
    if {[ase::state_get $r name] eq {VDD}} { set v8 [ase::state_get $r value] }
  }
  wm withdraw $btop
  update
  check "SW8 a second session window on the same bench. Holding the very same text while the FIRST window runs, then edited: it shows no line (no deck was written for it; it was told with the first), the first shows its own. With a plain VDD it runs its own co-simulation: no line there; then another variable is edited in the first window (Variables > Edit..., CL): the first window's sentence still stands, its VDD still the text" \
    [list $a8 $dk8a $sh8a $dk8 $sh8b $e8c [lindex $sh8c 2] $v8] [list $SVAR 1 [list {} $SVAR] 1 {{Status: Ready} {}} 2p $SVAR 3.3V]

  # Load State (the road of Session > Load State after its dialog's OK), each
  # time over a line that stands
  set l9 {}
  foreach {tag path} [list plain $gpath2 text $gpath3 own-bridges $gpath4 bridges-0 $gpath5 other-bench $gpath6] {
    if {$tag eq {other-bench}} { ase::ui::do_load_state_from $gkey $gpath3 }
    set armed [expr {[s_arm] eq $SVAR}]
    set ok [ase::ui::do_load_state_from $gkey $path]
    lappend l9 [list $tag $armed $ok [lindex [s_shows] 2]]
  }
  ase::ui::do_load_state_from $gkey $gpath3
  set sh9z [lindex [s_shows] 2]
  check "SW9 Session > Load State over the standing sentence ends it, whatever the loaded state holds: a plain VDD; the same text (the line is the last deck's: the next run says it again); the text with bridges of the state's own; the text with `cosim bridges 0`; the text in a state of another bench with no co-simulation (each of the last three read `the default bridge models ... use 1.8 V` until the next run); and loading the first again brings nothing back" \
    [list $l9 $sh9z] [list {{plain 1 1 {}} {text 1 1 {}} {own-bridges 1 1 {}} {bridges-0 1 1 {}} {other-bench 1 1 {}}} {}]

  # the cure typed while a refusal of another entry stands over the notice
  set a10 [s_arm]
  ase::ui::entry_refused $gkey "ase: select a point in the table first"
  set sh10 [s_shows]
  set e10 [s_edit 3.3]
  set sh10b [s_shows]
  ase::ui::entry_done $gkey
  set sh10c [s_shows]
  # ...and with no cure typed, the lift gives the notice back
  set a10d [s_arm]
  ase::ui::entry_refused $gkey "ase: select a point in the table first"
  ase::ui::entry_done $gkey
  set sh10d [s_shows]
  k_set $gkey 3.3V
  ase::ui::populate $gkey
  check "SW10 a refusal of another entry said over the notice (Re-run Point with no point), the cure typed under it (Variables > Edit..., 3.3), the refusal lifted: nothing comes back (the sentence came back quoting '3.3V' with VDD at 3.3), the status word the one that stood; with no cure typed, the lift gives the notice back" \
    [list $a10 [lrange $sh10 0 2] $e10 [lindex $sh10b 2] [lindex $sh10c 0] [lindex $sh10c 2] $a10d [lindex $sh10d 0] [lindex $sh10d 2]] \
    [list $SVAR [list {Status: Error} red "ase: select a point in the table first"] 3.3 "ase: select a point in the table first" {Status: Ready} {} $SVAR {Status: Ready} $SVAR]

  # ------------------------------------------------------------------ TW
  # {width, height} of the dialog; {lines of the status line, the line inside
  # the dialog, the line found at its own centre}
  proc t_line {cw} {
    set s $cw.status
    set lh [font metrics [$s cget -font] -linespace]
    return [list [expr {[winfo reqheight $s] / $lh}] \
      [expr {[winfo x $s] >= 0 && [winfo x $s] + [winfo width $s] <= [winfo width $cw]
             && [winfo reqwidth $s] <= [winfo width $s]}] [f_seen $s]]
  }
  # type `v` in the field `fld` and press OK: {dialog up, width, height, status
  # text, {lines inside seen}, OK in view, Cancel in view}
  proc t_ok {cw v {fld stop}} {
    if {![winfo exists $cw]} { return {0 {} {} {} {} 0 0} }
    $cw.form.$fld delete 0 end
    $cw.form.$fld insert 0 $v
    $cw.btns.proceed invoke
    f_wait $cw
    if {![winfo exists $cw]} { return {0 {} {} {} {} 0 0} }
    return [list 1 [winfo width $cw] [winfo height $cw] [$cw.status cget -text] [t_line $cw] \
              [f_seen $cw.btns.proceed] [f_seen $cw.btns.cancel]]
  }
  proc t_stop {} {
    foreach r [ase::state_get [ase::session_state $::gkey] analyses] {
      if {[ase::state_get $r type] eq {tran}} { return [ase::state_get $r stop] }
    }
    return {}
  }
  proc t_says {v} { return "This tran analysis needs 'Stop time (s)' to be above 0, and '$v' is not." }
  set V45 -0.[string repeat 0 41]1
  set V200 -[string repeat 9 199]
  catch {ase::ui::chana_cancel $gkey}
  ase::ui::choose_analyses $gkey tran
  set cw $gtop.chana
  f_mapped $cw
  set tw0 [winfo width $cw] ; set th0 [winfo height $cw]
  set tl0 [t_line $cw] ; set ts0 [$cw.status cget -text]
  set t1 [t_ok $cw $V45]
  check "TW1 Choose Analyses on tran, a stop time of [string length $V45] characters, OK: the form keeps the width it had ($tw0 px; it grew to hold the sentence on one line), the status line says the sentence whole on more than one line inside the form, the form is taller, and OK and Cancel are in view" \
    [list [lindex $t1 0] [expr {[lindex $t1 1] == $tw0}] [lindex $t1 3] [expr {[lindex $t1 4 0] > 1}] [lrange [lindex $t1 4] 1 2] \
          [expr {[lindex $t1 2] > $th0}] [lrange $t1 5 6] [t_stop]] \
    [list 1 1 [t_says $V45] 1 {1 1} 1 {1 1} 2m]
  set t2 [t_ok $cw $V200]
  check "TW2 a stop time of 200 characters with no blank in it: the form keeps its width, the line breaks the value where the form ends and stands whole inside it, and OK and Cancel are in view on this screen ([winfo screenwidth .]x[winfo screenheight .])" \
    [list [lindex $t2 0] [expr {[lindex $t2 1] == $tw0}] [lindex $t2 3] [expr {[lindex $t2 4 0] > 2}] [lrange [lindex $t2 4] 1 2] [lrange $t2 5 6]] \
    [list 1 1 [t_says $V200] 1 {1 1} {1 1}]
  set t3 [t_ok $cw 0]
  check "TW3 the sentence goes (a stop time of 0, OK: a sentence of one line): the form is back at the width and the height it opened with, the line on one line, as the line it opened with was" \
    [list [lindex $t3 0] [lrange $t3 1 2] [lindex $t3 3] [lindex $t3 4 0] [lindex $tl0 0] [lrange $t3 5 6]] \
    [list 1 [list $tw0 $th0] [t_says 0] 1 1 {1 1}]
  set t4 [t_ok $cw 5u]
  check "TW4 the cure followed: a stop time of 5u, OK: the form closes and the session holds 5u" \
    [list [lindex $t4 0] [t_stop]] {0 5u}
  catch {ase::ui::chana_cancel $gkey}

  # the form dragged short: its rows scroll (issue 1925), the buttons stay
  ase::ui::choose_analyses $gkey tran
  f_mapped $cw
  set th5 [expr {[winfo height $cw] - 110}]
  wm geometry $cw [winfo width $cw]x$th5
  f_wait $cw
  set tw5 [winfo width $cw]
  set t5 [t_ok $cw $V200]
  set t5b [t_ok $cw 0]
  check "TW5 the form dragged 110 px short, then the stop time of 200 characters, OK: the form keeps the width and the height the user gave it, the sentence stands whole inside it on more than one line, and OK and Cancel are in view; a sentence of one line after it is on one line" \
    [list [lindex $t5 0] [expr {[lindex $t5 1] == $tw5}] [expr {[lindex $t5 2] == $th5}] [lindex $t5 3] [expr {[lindex $t5 4 0] > 2}] \
          [lrange [lindex $t5 4] 1 2] [lrange $t5 5 6] [lindex $t5b 4 0] [lrange $t5b 5 6]] \
    [list 1 1 1 [t_says $V200] 1 {1 1} {1 1} 1 {1 1}]
  catch {ase::ui::chana_cancel $gkey}

  # the same line under the forms of the other analyses. Each field in turn
  # with the Tran form's bound (a number of 200 characters); then every field
  # at once with a text of 200 characters that is no number, for the form's
  # own sentence that quotes what it cannot read
  set X200 [string repeat x 200]
  set sib {} ; set quoted {}
  foreach ty {tran ac dc noise} {
    catch {ase::ui::chana_cancel $gkey}
    if {[catch {ase::ui::choose_analyses $gkey $ty}]} { lappend sib [list $ty "no form"] ; continue }
    f_mapped $cw
    set flds {}
    foreach c [winfo children $cw.form] {
      if {[winfo class $c] in {Entry TEntry} && [winfo ismapped $c]} { lappend flds [winfo name $c] }
    }
    set bad {}
    foreach fld [concat $flds {{}}] {
      if {![winfo exists $cw]} {
        ase::ui::choose_analyses $gkey $ty
        f_mapped $cw
      }
      set ::ase::ui::dlg($gkey,anen) 1
      set wb [winfo width $cw]
      if {$fld eq {}} {
        foreach g [lrange $flds 1 end] { $cw.form.$g delete 0 end ; $cw.form.$g insert 0 $X200 }
        set fld [lindex $flds 0]
        set r [t_ok $cw $X200 $fld]
        if {$ty ne {dc}} { lappend quoted [expr {[string first $X200 [lindex $r 3]] >= 0 && [lindex $r 4 0] > 1}] }
      } else {
        set was [$cw.form.$fld get]
        set r [t_ok $cw $V200 $fld]
        if {[lindex $r 0]} { $cw.form.$fld delete 0 end ; $cw.form.$fld insert 0 $was }
      }
      if {[lindex $r 0]} {
        puts "note: TW6 $ty $fld: [string map [list $V200 <200-digits> $X200 <200-letters>] [lindex $r 3]]"
        if {[lindex $r 1] != $wb || [lrange [lindex $r 4] 1 2] ne {1 1} || [lrange $r 5 6] ne {1 1}} {
          lappend bad [list $fld [lindex $r 1] $wb [lindex $r 4] [lrange $r 5 6] [string range [lindex $r 3] 0 60]]
        }
      }
    }
    lappend sib [list $ty [expr {[llength $flds] > 0}] $bad]
  }
  catch {ase::ui::chana_cancel $gkey}
  check "TW6 every form of Choose Analyses shares that line: a value of 200 characters in each field of the tran, ac, dc and noise forms in turn, then a text of 200 letters in all of them at once, OK: whatever the form answers, it keeps its width, its status line stands whole inside it, and OK and Cancel are in view" \
    $sib {{tran 1 {}} {ac 1 {}} {dc 1 {}} {noise 1 {}}}
  check "TW6 ...and the tran, ac and noise forms then quote the 200 letters they cannot read, on more than one line (the dc form of this bench asks for its component first, in a short sentence: the `note:` lines)" $quoted {1 1 1}

  # ------------------------------------------------------------------ RS, RD, SB
  # A DIALOG THAT FILLS THE SCREEN WHEN IT OPENS, as the user's Results Select
  # does with their fonts at 1366x768: before it is on screen its lists are
  # made taller until the dialog asks for the screen's height less 70 px.
  # Answers the height it then has on screen and its lower edge's room.
  proc tall {top} {
    wm withdraw $top
    set ls {}
    set q [list $top]
    while {[llength $q]} {
      set q [lassign $q w]
      if {[winfo class $w] in {Treeview Listbox}} { lappend ls $w }
      foreach c [winfo children $w] { if {[winfo toplevel $c] eq $top} { lappend q $c } }
    }
    update idletasks
    set want [expr {[winfo screenheight .] - 70}]
    for {set i 0} {$i < 80 && [winfo reqheight $top] < $want} {incr i} {
      foreach l $ls { $l configure -height [expr {[$l cget -height] + 1}] }
      update idletasks
    }
    wm deiconify $top
    f_mapped $top
    return [list [expr {[winfo height $top] >= [winfo screenheight .] - 140}] \
              [expr {[winfo rooty $top] + [winfo height $top] <= [winfo screenheight .]}]]
  }
  # Results > Select...: a path that does not exist, with a long file name, Return
  catch {ase::ui::rsel_close $gkey}
  set rw [ase::ui::rsel_dialog $gkey]
  set rtall [tall $rw]
  set rw0 [winfo width $rw] ; set rh0 [winfo height $rw]
  set RLONG /nowhere/[string repeat result_ 24]of_the_last_run.raw
  proc r_try {rw path} {
    $rw.path.e delete 0 end
    $rw.path.e insert 0 $path
    ase::ui::rsel_commit $::gkey
    f_wait $rw
    return [list [winfo width $rw] [$rw.status cget -text] [t_line $rw] [f_seen $rw.btns.select] [f_seen $rw.btns.close] [winfo height $rw]]
  }
  set r1 [r_try $rw $RLONG]
  set r1b [r_try $rw /nowhere/x.raw]
  check "RS1 Results > Select... on a dialog that fills the screen when it opens (${rw0}x$rh0 on [winfo screenwidth .]x[winfo screenheight .]), a path that does not exist with a file name of [string length [file tail $RLONG]] characters, Return: the dialog keeps its width (it grew to the sentence's and Close left the screen) AND its height (with the width held it grew down, and Select and Close went under the screen's edge), the sentence names the file on more than one line inside the dialog, Select and Close are in view; a short name after it: one line, the same size" \
    [list $rtall [expr {[lindex $r1 5] == $rh0 && [lindex $r1b 5] == $rh0}] [expr {[lindex $r1 0] == $rw0}] [string match "No such result file*" [lindex $r1 1]] [expr {[string first [file tail $RLONG] [lindex $r1 1]] >= 0}] \
          [expr {[lindex $r1 2 0] > 1}] [lrange [lindex $r1 2] 1 2] [lrange $r1 3 4] \
          [expr {[lindex $r1b 0] == $rw0}] [lindex $r1b 2 0] [lrange $r1b 3 4]] \
    [list {1 1} 1 1 1 1 1 {1 1} {1 1} 1 1 {1 1}]
  catch {ase::ui::rsel_close $gkey}

  # Results > Delete...: a saved result that cannot be deleted (the folder that
  # holds the saved results is read-only), Delete, OK in the box that asks
  # (issue 1968: the line says that the delete failed, with the cure; it said
  # `Save failed: error deleting ...`)
  set RDN [string repeat saved_ 5]result
  set rdraw [pcall {ase::run_lock_key [ase::session_state $gkey]}]
  catch { set f [open $rdraw w] ; puts $f "a results file, for the row" ; close $f }
  set rd_save [pcall {ase::saved_save $gkey $RDN {} {} 0}]
  set rd_root [pcall {ase::saved_root $gkey}]
  catch {ase::ui::rdel_close $gkey}
  ase::ui::rdel_dialog $gkey
  set dw [ase::ui::rdel_win $gkey]
  set dtall [tall $dw]
  set dw0 [winfo width $dw] ; set dh0 [winfo height $dw]
  set tv $dw.saved.list.tv
  $tv selection set [$tv children {}]
  set rd_n [ase::ui::rdel_names $gkey]
  catch {file attributes $rd_root -permissions 0555}
  set rd_can [file writable $rd_root]
  ase::ui::rdel_delete $gkey
  update
  if {[winfo exists $gtop.confirm]} { $gtop.confirm.btns.proceed invoke }
  f_wait $dw
  catch {file attributes $rd_root -permissions 0755}
  set rd [list [winfo width $dw] [$dw.status cget -text] [t_line $dw] [f_seen $dw.btns.delete] [f_seen $dw.btns.close] [winfo height $dw]]
  if {$rd_can} {
    puts "skip: RD1 -- the folder of the saved results stays writable after its permissions are taken (root, or a file system without them): no delete fails here"
  } else {
    check "RD1 Results > Delete..., a saved result whose folder cannot be removed (the folder of the saved results is read-only), Delete, OK, on a dialog that fills the screen when it opens: the dialog keeps its width ($dw0 px; it grew to hold the folder's whole path on one line) and its height, the sentence names the result on more than one line inside the dialog, and Delete and Close are in view" \
      [list $dtall [expr {[lindex $rd 5] == $dh0}] [dict get $rd_save ok] $rd_n [expr {[lindex $rd 0] == $dw0}] [string match {Delete failed: * could not be removed and is still there, because the folder of the saved results, *, cannot be written: make that folder writable, then press Delete again.} [lindex $rd 1]] \
            [expr {[string first $RDN [lindex $rd 1]] >= 0}] [expr {[lindex $rd 2 0] > 1}] [lrange [lindex $rd 2] 1 2] [lrange $rd 3 4]] \
      [list {1 1} 1 1 $RDN 1 1 1 1 {1 1} {1 1}]
  }
  catch {ase::ui::rdel_close $gkey}

  # Session > Save State, Browse...: a library and its cells clicked in turn
  ase::ui::save_state_dialog $gkey
  update
  ase::ui::saveas_browse $gkey
  set bw [ase::ui::saveas_browse_win $gkey]
  if {$bw eq {}} { error "fixture: no browser of Save State" }
  set btall [tall $bw]
  set bw0 [winfo width $bw] ; set bh0 [winfo height $bw]
  proc b_click {bw col name} {
    set lb $bw.pw.$col.lb
    set i [lsearch -exact [$lb get 0 end] $name]
    if {$i < 0} { return "no $name in {[$lb get 0 end]}" }
    $lb selection clear 0 end
    $lb selection set $i
    event generate $lb <<ListboxSelect>>
    f_wait $bw
    return [list [winfo width $bw] [winfo height $bw] [lindex [t_line $bw] 0] [lrange [t_line $bw] 1 2] [f_seen $bw.b.ok] [f_seen $bw.b.cancel]]
  }
  set b1 [b_click $bw lib glib]
  set b2 [b_click $bw cell $LONGCELL]
  set b2t [$bw.status cget -text]
  set b3 [b_click $bw cell bench]
  check "SB1 Session > Save State, Browse..., on a browser that fills the screen when it opens: a library clicked, then a cell with a name of [string length $LONGCELL] characters, then another cell: the browser keeps the width and the height it opened with at every click ($bw0 px; it changed its width at each), the hint names the cell on more than one line inside the browser, and OK and Cancel are in view" \
    [list $btall [lrange $b1 0 1] [lrange $b2 0 1] [expr {[string first $LONGCELL $b2t] >= 0}] [expr {[lindex $b2 2] > 1}] [lrange $b2 3 5] [lrange $b3 0 1] [lrange $b3 3 5]] \
    [list {1 1} [list $bw0 $bh0] [list $bw0 $bh0] 1 1 {{1 1} 1 1} [list $bw0 $bh0] {{1 1} 1 1}]
  catch {destroy $bw}
  catch {ase::ui::saveas_cancel $gkey}
}

} err]} {
  puts "FAIL: the suite stopped on an error: $err : FAIL"
  puts $::errorInfo
  incr fail
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
