# tests/headless/test_ase_defas_caution_2324.tcl -- ISSUE 2324: THE CAUTION
# BESIDE `defas` IS SHOWN ONLY WHERE IT HOLDS.
#
# `.options defas` is the default source area of the MOS devices. An ngspice
# before the fork's ver_55 stores it as the default DRAIN area, and the list
# `All options` of ASE-L's Simulation > `Options…` says so in the line under
# the list when the row `defas` is selected (`CAVEAT: …`, the `defect` text of
# the option's entry). An executable that answers `ngspice --features` with
# the line `capability.defas` at a level of 1 or more has the slip mended:
# the caution is not shown for it. Every other executable keeps it: one
# without the switch, one whose answer has no such line or the line at 0, one
# that was not asked or whose answer could not be read.
#
# WHAT THIS FILE HOLDS
#   C   does the defect hold, from an answer as text and from the two real
#       executables                                                 (every arm)
#   V   the line under the list, on stand-ins and on the real executables,
#       by both doors of the form                                    (a display)
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_defas_caution_2324
#
# SEEN RED: the receipt doc/claude/left_1915_batch/receipts/R15-T-fix.md names
# the rows that were red on the code before the issue and the ones that hold
# what must stay.

set fail 0; set npass 0
proc say {line} {
  puts $line
  if {[info exists ::env(T2324_OUT)] && $::env(T2324_OUT) ne {}} {
    catch {set fd [open $::env(T2324_OUT) a] ; puts $fd $line ; close $fd}
  }
}
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {[string range $got 0 900]} (exp {[string range $exp 0 900]}) : FAIL"; incr fail }
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch dfc2324]
set ::autosave_backup 0
set SIM ngspice

proc s_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  set rc [catch {uplevel #0 [linsert $args 0 $cmd]} r]
  if {$rc} { return "RAISED:[lindex [split $r "\n"] 0]" }
  return $r
}
proc dget {d args} {
  if {[catch {dict get $d {*}$args} v]} { return "NOKEY:[lindex $args end]" }
  return $v
}
proc slurp {p} {
  if {![file exists $p]} { return {} }
  set f [open $p r] ; fconfigure $f -translation binary ; set t [read $f] ; close $f
  return $t
}
proc spit {p text} {
  set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f
  return $p
}
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }

set P ::ase::backend::ngspice::features_parse
proc answer_of {text {exe /opt/x/ngspice}} {
  set a [s_ans $::P $text]
  catch {dict set a exe $exe}
  return $a
}
proc ans {lines} { return "[join [concat [list format=1 version=77] $lines] "\n"]\n" }
proc holds {f} { return [s_ans ase::opt_defect_holds ngspice defas $f] }
set DEFECT [dget [s_ans ase::sim_option_entry ngspice defas] defect]
set CAUT "CAVEAT: $DEFECT"

# the real executables (asked HERE, by this suite's own start)
set STOCK /usr/bin/ngspice
if {[info exists ::env(T2324_STOCK)] && $::env(T2324_STOCK) ne {}} { set STOCK $::env(T2324_STOCK) }
set HASSTOCK [expr {[file executable $STOCK] && ![file isdirectory $STOCK]}]
set CANDS {}
if {[info exists ::env(T2324_NGSPICE)] && $::env(T2324_NGSPICE) ne {}} { lappend CANDS $::env(T2324_NGSPICE) }
lappend CANDS [file join [test_real_home] .local bin ngspice] \
              [file join [test_real_home] dev ngspice-ver_55 build-ver_55 stage bin ngspice]
set DEXE {}
foreach c $CANDS {
  if {![file executable $c] || [file isdirectory $c] || [auto_execok timeout] eq {}} { continue }
  if {[catch {exec timeout -k 2 10 $c --features < /dev/null 2> /dev/null} t]} { continue }
  if {[regexp {^format=1\n} $t] && [regexp -line {^capability\.defas=0*[1-9][0-9]*$} $t]} { set DEXE $c ; break }
}
say "note: stock ngspice [expr {$HASSTOCK ? $STOCK : {(none)}}]; an ngspice that states capability.defas at a level of 1 or more: [expr {$DEXE ne {} ? $DEXE : {(none)}}]"

# ============================================================================
# SECTION C -- DOES THE DEFECT HOLD
# ============================================================================
if {[catch {
check {C1 the entry of defas still names the slip, and names the line of an executable's answer that says it is mended} \
  [list [string match {*DRAIN area*} $DEFECT] [s_ans ase::opt_offer ngspice defas] \
        [dget [s_ans ase::sim_option_entry ngspice defas] fixedby]] {1 caveat capability.defas}
check {C2 an executable that states capability.defas at 1, at 2, at 12: the defect does not hold} \
  [list [holds [answer_of [ans capability.defas=1]]] [holds [answer_of [ans capability.defas=2]]] \
        [holds [answer_of [ans capability.defas=12]]]] {0 0 0}
check {C3 the line at 0, empty, a word, a signed or a broken number, or no such line: it holds} \
  [list [holds [answer_of [ans capability.defas=0]]] [holds [answer_of [ans capability.defas=]]] \
        [holds [answer_of [ans capability.defas=yes]]] [holds [answer_of [ans capability.defas=-1]]] \
        [holds [answer_of [ans capability.defas=1.5]]] [holds [answer_of [ans capability.accuracy=2]]] \
        [holds [answer_of [ans {}]]]] {1 1 1 1 1 1 1}
check {C4 nothing believed (not asked, no switch, no answer in time, an answer that is not of the grammar, a later format, no answer at all): it holds} \
  [list [holds [dict create known 0 why notasked]] [holds [dict create known 0 why status exe /x]] \
        [holds [dict create known 0 why deadline]] [holds [answer_of "hello\ncapability.defas=1\n"]] \
        [holds [answer_of "format=1\ncapability.defas=1"]] \
        [holds [answer_of "format=2\ncapability.defas=1\n"]] [holds {}]] {1 1 1 1 1 1 1}
check {C5 an option with no defect has none to hold, and an option the catalogue does not know has none} \
  [list [s_ans ase::opt_defect_holds ngspice reltol [answer_of [ans {}]]] \
        [s_ans ase::opt_defect_holds ngspice scale [dict create known 0 why notasked]] \
        [s_ans ase::opt_defect_holds ngspice no_such_option_2324 {}]] {0 0 0}
if {$DEXE eq {}} {
  say "skip: C6 -- no ngspice on this machine states capability.defas (tried: $CANDS)"
} else {
  check "C6 the real executable that states it ($DEXE), asked by the product: the defect does not hold" \
    [holds [s_ans ase::sim_features_at ngspice $DEXE {}]] 0
}
if {!$HASSTOCK} {
  say "skip: C7 -- no stock ngspice at $STOCK"
} else {
  check "C7 the stock ngspice ($STOCK), asked by the product: it holds" \
    [holds [s_ans ase::sim_features_at ngspice $STOCK {}]] 1
}
} cerr]} { check {C0 section C ran to the end} "RAISED:$cerr" {} }

# ============================================================================
# SECTION V -- THE LINE UNDER THE LIST (a display)
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: V1..V16 -- no display on this arm: the form is not made (whether the defect holds is section C)"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
# a stand-in: `--features` as the last word is answered from a file (no file:
# status 1 and nothing, as an ngspice without the switch); any other start
# ends with status 1 (the deck that finds defaults gets no listing).
proc fake {name {answer {}}} {
  set p [file join $::scratch $name]
  set s "#!/bin/sh\nlast=; for w in \"\$@\"; do last=\$w; done\n"
  append s "if \[ \"\$last\" = \"--features\" \]; then\n  echo f >> '$p.starts'\n"
  if {$answer ne {}} { append s "  cat '[spit $p.answer $answer]'\n  exit 0\n" } else { append s "  exit 1\n" }
  append s "fi\nexit 1\n"
  spit $p $s
  file attributes $p -permissions 0755
  return $p
}
proc asks {p} { return [regexp -all -line {^f$} [slurp $p.starts]] }
set ::usen 0
proc use {exe} {
  catch {ase::sim_clear}
  incr ::usen
  ase::sim_register dfc2324_$::usen $exe -nospiceinit 1
  ase::sim_select dfc2324_$::usen
  return dfc2324_$::usen
}
set sch_text "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
file mkdir [file join $scratch aselib dfc_ui schematic]
spit [file join $scratch aselib dfc_ui schematic dfc_ui.sch] $sch_text
spit [file join $scratch library.defs] "DEFINE aselib [file join $scratch aselib]\n"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set f_one [fake f_one [ans {capability.accuracy=2 capability.defas=1 option.accuracy.type=word option.accuracy.words=conservative,moderate,liberal option.accuracy.default=moderate}]]
use $f_one
ase::sim_caps_clear
ase::opt_defaults_forget
library_new_view aselib dfc_ui ngspice_state1 ngspice_state1
set ukey [ase::session_key aselib dfc_ui ngspice_state1]
check {V1 the fixture bench opens} [ase::open_state aselib dfc_ui ngspice_state1] 1
settle
set top [ase::ui::window_for $ukey]
set W $top.simopt
set st [ase::session_state $ukey]
## a bench with a word of an analysis: the form's opening asks this stand-in
## (it gives the deck no listing) as it asked before the issue
dict set st analyses [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u accuracy moderate}]
ase::session_update $ukey $st
ase::ui::populate $ukey
settle
# the row of one option in the list of every option, selected: the line under the list
proc line_of {name} {
  set ::ase::ui::optsheet($::ukey,needle) $name
  set ::ase::ui::optsheet($::ukey,showall) 1
  ## the form opened from an analysis form lists that analysis' options: the
  ## user picks `Scope` Global to see an option of the whole run
  set ::ase::ui::optsheet($::ukey,scope) [ase::ui::optsheet_global_label]
  ase::ui::optsheet_fill $::ukey
  settle
  set id {}
  foreach g [$::W.tv children {}] {
    foreach c [concat [list $g] [$::W.tv children $g]] {
      if {[lindex [$::W.tv item $c -values] 0] eq $name} { set id $c }
    }
  }
  if {$id eq {}} { return NOROW }
  $::W.tv selection set $id
  settle
  return [$::W.detail cget -text]
}
proc open_global {} {
  catch {destroy $::W}
  $::top.mb.sim invoke "Options…"
  settle
  $::W.tabs.a invoke
  settle
}
proc open_list {} {
  catch {destroy $::W}
  ase::ui::sim_options_dialog $::ukey tran
  settle
}
set HELP {Default MOSfet area of source}

open_global
check {V2 an executable that states capability.defas=1, the form opened by Simulation > Options…: the row defas is listed, and the line under the list is its meaning alone, with no caution} \
  [list [line_of defas] [asks $f_one]] [list $HELP 1]
check {V3 the caution of another option (scale) is said as before} \
  [string match {*CAVEAT: MEASURED on both binaries: .options scale=0.5 does halve*} [line_of scale]] 1
## nothing else of the form or of the Command window names the slip: the row
## stored, its line in the deck preview and what the Command window was told
set ::said {}
rename ::ase::echo ::ase::echo_2324
proc ::ase::echo {args} { lappend ::said $args ; return [uplevel 1 [linsert $args 0 ::ase::echo_2324]] }
ase::ui::set_sim_option $ukey defas 2e-12
settle
set stored [line_of defas]
set prev [$W.prev.t get 1.0 end]
check {V13 defas set for the bench: the line under the list says that it is changed and no caution, the deck preview holds the card, and neither the preview nor the Command window names the slip} \
  [list [string match "$HELP  |  CHANGED from the default 0" $stored] [regexp -line {^ *\.options defas=2e-12$} $prev] \
        [regexp -all {DRAIN} $prev] [regexp -all {DRAIN} $::said]] {1 1 0 0}
ase::ui::set_sim_option $ukey defas {}
settle
rename ::ase::echo {} ; rename ::ase::echo_2324 ::ase::echo
open_list
check {V4 the same form opened on the list from an analysis form (nothing is started there): no caution for defas, from what is kept about the program} \
  [list [line_of defas] [asks $f_one]] [list $HELP 1]

foreach {tag text} [list zero [ans capability.defas=0] absent [ans capability.accuracy=2] \
                         noswitch {} notformat "hello\ncapability.defas=1\n" later "format=2\ncapability.defas=1\n"] {
  set fk [fake f_$tag $text]
  use $fk
  open_global
  check "V5-$tag an executable whose answer is `$tag`: the caution is shown, in the catalogue's words" \
    [line_of defas] "$HELP  |  $CAUT"
}
## the session's simulator changes while the form is up (the session's own
## choice, as a pick in the session window stores it in the state)
catch {ase::sim_clear}
ase::sim_register dfc2324_a $f_one -nospiceinit 1
set f_b [fake f_b [ans capability.defas=1]]
ase::sim_register dfc2324_b $f_b -nospiceinit 1
proc pick {name} {
  ase::session_update $::ukey [ase::sim_choice_set [ase::session_state $::ukey] entry $name]
  settle
}
pick dfc2324_a
open_global
set l1 [line_of defas]
pick dfc2324_b
set l2 [line_of defas]
pick dfc2324_a
set l3 [line_of defas]
check {V6 the session's simulator changed while the form is up: the line is about the program a run of the session would start now: no caution for the one that was asked and states the line, the caution for one nobody asked yet (it is not started for the line), no caution again for the first} \
  [list $l1 $l2 $l3 [asks $f_b]] [list $HELP "$HELP  |  $CAUT" $HELP 0]
## the same change made at the door a user has (Setup > Simulators…, `Use this
## one`: the handler of that box), in a form whose tab Global asked at this
## opening: the program picked is asked as the first was, and the line follows
set f_c [fake f_c [ans capability.defas=1]]
ase::sim_register dfc2324_c $f_c -nospiceinit 1
## two more for the rows after it, registered here: a registration forgets
## what the programs said
set f_d [fake f_d [ans capability.defas=0]]
ase::sim_register dfc2324_d $f_d -nospiceinit 1
set f_e [fake f_e [ans capability.defas=1]]
ase::sim_register dfc2324_e $f_e -nospiceinit 1
proc pick_door {name} {
  set ::ase::ui::simuse($::ukey) $name
  ase::ui::simdlg_use $::ukey
  settle
}
proc row_selected {} { return [lindex [$::W.tv item [lindex [$::W.tv selection] 0] -values] 0] }
pick_door dfc2324_c
set l4 [$W.detail cget -text]
check {V14 a program nobody asked, picked with `Use this one` while the form is up: it is asked once, and the line under the list, with the row defas still selected, shows no caution; selected again, none} \
  [list [asks $f_c] $l4 [line_of defas]] [list 1 $HELP $HELP]
## the form opened on the list, its tab Global never in front: the line under
## the list follows a pick with no click of a row, from what is kept
open_list
set m1 [line_of defas]
pick_door dfc2324_d
set m2 [$W.detail cget -text]
set r2 [row_selected]
pick_door dfc2324_c
check {V15 the form opened on the list, the row defas selected, a program with no caution in force: a pick of a program nobody asked shows the caution at once, with no click of the row and no start of that program, and the row stays selected; the first one picked again, none at once} \
  [list $m1 $m2 $r2 [asks $f_d] [$W.detail cget -text]] [list $HELP "$HELP  |  $CAUT" defas 0 $HELP]
pick_door dfc2324_e
set m4 [$W.detail cget -text]
$W.tabs.g invoke ; settle
$W.tabs.a invoke ; settle
check {V16 a mended program nobody asked, picked in that form: the caution, until the tab Global is brought in front and asks it once; back on the list the line shows no caution, with no click of the row} \
  [list $m4 [asks $f_e] [$W.detail cget -text] [row_selected]] [list "$HELP  |  $CAUT" 1 $HELP defas]
ase::session_update $ukey [dict remove [ase::session_state $ukey] sim_entry]
ase::sim_caps_clear
set f_two [fake f_two [ans capability.defas=1]]
use $f_two
open_list
check {V7 a program nobody asked in this session, the form opened on the list: nothing is started for the line, and the caution is shown} \
  [list [line_of defas] [asks $f_two]] [list "$HELP  |  $CAUT" 0]
set st [ase::session_state $ukey]
dict set st analyses [list {type op enabled 1}]
ase::session_update $ukey $st
ase::ui::populate $ukey
settle
open_global
check {V8 a bench with no word of an analysis and a program that gives the deck no listing: the tab Global does not ask it what it has, and the caution stays} \
  [list [line_of defas] [asks $f_two]] [list "$HELP  |  $CAUT" 0]

if {$DEXE eq {}} {
  say "skip: V9 V10 -- no ngspice on this machine states capability.defas"
} else {
  ase::sim_caps_clear
  use $DEXE
  open_global
  check "V9 the real executable that states it ($DEXE), Simulation > Options…, All options, defas: no caution" [line_of defas] $HELP
  check {V10 and the other cautions of that list are said as before (scale)} \
    [string match {*CAVEAT: MEASURED on both binaries: .options scale=0.5 does halve*} [line_of scale]] 1
}
if {!$HASSTOCK} {
  say "skip: V11 -- no stock ngspice at $STOCK"
} else {
  ase::sim_caps_clear
  use $STOCK
  open_global
  check "V11 the real stock ngspice ($STOCK), the same road: the caution is shown" [line_of defas] "$HELP  |  $CAUT"
}
catch {destroy $W}
check {V12 no gesture of this section raised a background error} $::bgerrs {}
catch {interp bgerror {} $oldbg}
catch {ase::ui::close $ukey}
catch {ase::sim_clear}
update
} verr]} { check {V0 section V ran to the end} "RAISED:$verr" {} }
}

if {$fail} {
  say "RESULT: $fail FAILED ($npass passed)"
} else {
  puts "OVERALL: ok ($npass checks)"
  say "RESULT: ALL PASS ($npass checks)"
}
flush stdout
catch {xschem set modified 0}
exit [expr {$fail ? 1 : 0}]
