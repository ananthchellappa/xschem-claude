# tests/headless/test_ase_global_unit_rule_2322.tcl -- ISSUE 2322: THE TAB
# `Global` OF ASE-L'S Simulation > `Options…` SHOWS THE UNIT AND THE RULE THAT
# THE EXECUTABLE ITSELF STATES.
#
# WHAT IS BUILT. An ngspice that answers `ngspice --features` states, for each
# option, a unit (`option.<name>.unit`) and, where what runs is not what is
# set, one sentence (`option.<name>.rule`). Where the executable that will run
# gives such an answer, a row of the tab shows that unit in its label, beside
# the field, and the field's tool-tip quotes that sentence as the executable
# prints it. The DEFAULT in the field is found as before, by the small deck
# that is started as a run is. An executable without the switch shows the tab
# as it was: the unit and the sentences of the adapter's own table, and so
# does a row whose option the answer does not describe at all. The executable
# asked is the one a run of the session starts, with two sessions too, and a
# simulator picked for the session while the form is up is asked as the first.
#
# WHAT THIS FILE HOLDS
#   A   what an answer states for an option, from the answer as text, and
#       what the two real executables answer                        (every arm)
#   G   the tab: its labels, its fields, its tool-tips, how often the
#       executable is asked, on stand-ins and on the real executables (a display)
#
# A STAND-IN HERE IS A WRAPPER: asked `--features` it prints an answer of this
# file; started any other way it IS a real ngspice of this machine (the deck
# that finds the defaults runs for real).
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_global_unit_rule_2322
#
# SEEN RED: the receipt doc/claude/left_1915_batch/receipts/R15-T-fix.md names
# the rows that were red on the code before the issue and the ones that hold
# what must stay.

set fail 0; set npass 0
proc say {line} {
  puts $line
  if {[info exists ::env(T2322_OUT)] && $::env(T2322_OUT) ne {}} {
    catch {set fd [open $::env(T2322_OUT) a] ; puts $fd $line ; close $fd}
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
set scratch [test_scratch gur2322]
set ::autosave_backup 0
set SIM ngspice
set NAMES {reltol abstol vntol chgtol trtol gmin method maxord itl1 itl4 gminsteps srcsteps}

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

# ---- the answers -------------------------------------------------------------
# the lines the stand-ins of this file carry for the tab's twelve options. The
# real executable is compared with what it prints itself at the run (rows A8,
# A9 and G18), not with these.
set RULE(reltol) {a transient under accuracy=liberal runs 10 times the value, up to 0.01, and under accuracy=conservative a tenth of it}
set RULE(trtol)  {a value above 1, the default too, runs as 1 in a circuit that holds a code model, or as the variable xtrtol says when that is set}
set RULE(method) {a transient under accuracy=conservative runs gear unless a method is given}
set RULE(maxord) {a value above 2 runs as 2: a transient has the orders 1 and 2}
set RULE(itl1)   {a value below 100 runs as 100}
set RULE(itl4)   {a value below 100 runs as 100}
array set UNIT {abstol A vntol V chgtol C gmin S}
proc answer_text {{units {}} {rules {}} {more {}}} {
  set l [list format=1 version=77 capability.accuracy=2 capability.defas=1]
  foreach n $::NAMES {
    lappend l option.$n.type=real
    if {[dict exists $units $n]} { lappend l option.$n.unit=[dict get $units $n] }
    if {[dict exists $rules $n]} { lappend l option.$n.rule=[dict get $rules $n] }
  }
  lappend l option.accuracy.type=word option.accuracy.words=conservative,moderate,liberal option.accuracy.default=moderate
  foreach x $more { lappend l $x }
  return "[join $l "\n"]\n"
}
set ANS      [answer_text [array get UNIT] [array get RULE]]
# another unit for reltol, none for abstol; no rule for itl4 and trtol
set ANS_ODD  [answer_text {reltol X1 vntol V chgtol C gmin S} \
                [list reltol $RULE(reltol) method $RULE(method) maxord $RULE(maxord) itl1 $RULE(itl1)]]
# no unit and no rule at all
set ANS_NONE [answer_text]
# a default of its own for reltol, which is not the one a run starts with
set ANS_DFLT [answer_text [array get UNIT] [array get RULE] {option.reltol.default=0.5}]
# a unit of forty characters and a rule of two thousand
set U40 [string repeat u 40]
set R2000 [string repeat {a word } 285]end
set ANS_LONG [answer_text [list abstol $U40] [list itl4 $R2000]]
# text that Tcl would act on if it were evaluated
set ANS_TEXT [answer_text [list abstol {[exit]}] [list itl4 {$::env(HOME) [exit] {x} runs.}]]
# an answer that ends at a line end after the default of abstol: it describes
# reltol and abstol, and says nothing at all of the ten options after them
set ANS_CUT "format=1\nversion=77\ncapability.accuracy=2\ncapability.defas=1\noption.reltol.type=real\noption.reltol.default=0.001\noption.reltol.rule=$RULE(reltol)\noption.abstol.type=real\noption.abstol.default=1e-12\n"
# an answer that describes every option, without the unit line of abstol and
# without the rule line of itl4
set ANS_GAP [answer_text {vntol V chgtol C gmin S} \
               [list reltol $RULE(reltol) trtol $RULE(trtol) method $RULE(method) maxord $RULE(maxord) itl1 $RULE(itl1)]]

set P ::ase::backend::ngspice::features_parse
proc answer_of {text {exe /opt/x/ngspice}} {
  set a [s_ans $::P $text]
  catch {dict set a exe $exe}
  return $a
}
proc stated {f name} { return [s_ans ase::opt_stated $f $name] }
proc units_of {f} { set o {} ; foreach n $::NAMES { set u [dget [stated $f $n] unit] ; if {$u ne {}} { lappend o $n $u } } ; return $o }
proc rules_of {f} { set o {} ; foreach n $::NAMES { set u [dget [stated $f $n] rule] ; if {$u ne {}} { lappend o $n } } ; return $o }
proc stated_of {f} { set o {} ; foreach n $::NAMES { lappend o [dget [stated $f $n] stated] } ; return [lsort -unique $o] }

# the real executables: the stock one, and one that has the switch (asked HERE,
# by this suite's own start of it, not through the code under test)
set STOCK /usr/bin/ngspice
if {[info exists ::env(T2322_STOCK)] && $::env(T2322_STOCK) ne {}} { set STOCK $::env(T2322_STOCK) }
set HASSTOCK [expr {[file executable $STOCK] && ![file isdirectory $STOCK]}]
set CANDS {}
if {[info exists ::env(T2322_NGSPICE)] && $::env(T2322_NGSPICE) ne {}} { lappend CANDS $::env(T2322_NGSPICE) }
lappend CANDS [file join [test_real_home] .local bin ngspice] \
              [file join [test_real_home] dev ngspice-ver_55 build-ver_55 stage bin ngspice]
proc own_answer {exe} {
  if {[auto_execok timeout] eq {}} { return {} }
  if {[catch {exec timeout -k 2 10 $exe --features < /dev/null 2> /dev/null} out]} { return {} }
  return $out
}
set SWEXE {} ; set SWTEXT {}
foreach c $CANDS {
  if {![file executable $c] || [file isdirectory $c]} { continue }
  set t [own_answer $c]
  if {[regexp {^format=1\n} $t]} { set SWEXE $c ; set SWTEXT $t ; break }
}
say "note: stock ngspice [expr {$HASSTOCK ? $STOCK : {(none)}}]; an ngspice that answers --features: [expr {$SWEXE ne {} ? $SWEXE : {(none)}}]"

# ============================================================================
# SECTION A -- WHAT AN ANSWER STATES FOR AN OPTION
# ============================================================================
if {[catch {
set fa [answer_of $ANS]
check {A1 an answer that states them: the unit of abstol, vntol, chgtol and gmin and no other; a rule for reltol, trtol, method, maxord, itl1 and itl4 and no other; every option is stated} \
  [list [units_of $fa] [rules_of $fa] [stated_of $fa]] \
  {{abstol A vntol V chgtol C gmin S} {reltol trtol method maxord itl1 itl4} 1}
check {A2 the rule is the executable's sentence as it prints it, and the answer names the file} \
  [list [dget [stated $fa itl4] rule] [dget [stated $fa maxord] rule] [dget [stated $fa reltol] exe]] \
  [list $RULE(itl4) $RULE(maxord) /opt/x/ngspice]
set fn [answer_of $ANS_NONE]
check {A3 an answer that states no unit and no rule: every option is stated, with nothing: the answer's silence is its statement} \
  [list [units_of $fn] [rules_of $fn] [stated_of $fn]] {{} {} 1}
set fo [answer_of $ANS_ODD]
check {A4 an answer that states another unit and fewer rules is read as it is} \
  [list [units_of $fo] [rules_of $fo]] {{reltol X1 vntol V chgtol C gmin S} {reltol method maxord itl1}}
check {A5 nothing believed, for each reason, and a later format: no option is stated} \
  [list [stated_of [dict create known 0 why notasked]] [stated_of [dict create known 0 why status exe /x]] \
        [stated_of [dict create known 0 why deadline]] [stated_of [dict create known 0 why noswitch]] \
        [stated_of [answer_of "hello\n"]] [stated_of [answer_of "format=2\noption.abstol.unit=A\n"]] \
        [units_of [answer_of "format=2\noption.abstol.unit=A\n"]] [stated_of {}]] \
  {0 0 0 0 0 0 {} 0}
set fl [answer_of $ANS_LONG]
check {A6 a unit of forty characters is shown at twelve and an ellipsis, a rule of two thousand at four hundred and an ellipsis} \
  [list [dget [stated $fl abstol] unit] [string length [dget [stated $fl itl4] rule]] \
        [string index [dget [stated $fl itl4] rule] end]] \
  [list "[string repeat u 12]…" 401 "…"]
set ft [answer_of $ANS_TEXT]
check {A7 a unit and a rule are text: brackets, a dollar sign and braces come back as they are, a closing full stop of the rule is taken off} \
  [list [dget [stated $ft abstol] unit] [dget [stated $ft itl4] rule]] \
  [list {[exit]} {$::env(HOME) [exit] {x} runs}]
set fc [answer_of $ANS_CUT]
set fg [answer_of $ANS_GAP]
check {A11 an answer that ends before an option (no line of it at all) does not state that option, so the adapter's table speaks for it; an option the answer describes, with its unit or its rule line left out, is stated with nothing there} \
  [list [lmap n $NAMES {dget [stated $fc $n] stated}] [units_of $fc] [rules_of $fc] \
        [stated_of $fg] [dget [stated $fg abstol] unit] [dget [stated $fg itl4] rule] [units_of $fg]] \
  [list {1 1 0 0 0 0 0 0 0 0 0 0} {} reltol 1 {} {} {vntol V chgtol C gmin S}]

check {A12 the line of meaning of maxord says what a transient runs: the orders 1 and 2, and none above} \
  [dget [s_ans ase::global_options $SIM] maxord help] {Highest integration order of a transient: 1 or 2}
## the deck of the defaults is asked of the program a run of the STATE starts:
## two states that chose two programs (each a file that answers nothing), with
## either one in force; what is in force is the same after each ask
set dos {}
foreach n {a b} {
  set p [spit [file join $scratch dos_$n] "#!/bin/sh\nexit 1\n"]
  file attributes $p -permissions 0755
  ase::sim_register gur_dos_$n $p -nospiceinit 1
  set dst($n) [s_ans ase::sim_choice_set [dict create simulator $SIM] entry gur_dos_$n]
}
foreach inforce {gur_dos_b gur_dos_a} {
  ase::sim_select $inforce
  foreach n {a b} { lappend dos [file tail [dget [s_ans ase::opt_defaults_of_session $SIM $dst($n)] exe]] [ase::sim_selected] }
}
catch {ase::sim_clear}
check {A13 two states that chose two programs: each state's ask goes to its own program, whichever is in force, and what is in force is left as it was} \
  $dos {dos_a gur_dos_b dos_b gur_dos_b dos_a gur_dos_a dos_b gur_dos_a}

if {$SWEXE eq {}} {
  say "skip: A8 A9 -- no ngspice on this machine answers --features (tried: $CANDS)"
} else {
  ## what the executable prints AT THIS RUN, read by this suite's own grep of
  ## its text (a build of the simulator that words a sentence anew, or states
  ## one more, is no fault of xschem: no literal of this file is held to it)
  set ownu {} ; set ownr {} ; set desc {}
  foreach n $NAMES {
    set d [regexp -line "^option\\.$n\\.type=" $SWTEXT] ; lappend desc $d
    if {!$d} { continue }
    if {[regexp -line "^option\\.$n\\.unit=(.*)\$" $SWTEXT -> u] && $u ne {}} { lappend ownu $n $u }
    if {[regexp -line "^option\\.$n\\.rule=(.*)\$" $SWTEXT -> r] && $r ne {}} { lappend ownr $n [string trimright [string trim $r] .] }
  }
  set fr [s_ans ase::sim_features_at ngspice $SWEXE {}]
  set gotr {} ; foreach n $NAMES { set r [dget [stated $fr $n] rule] ; if {$r ne {}} { lappend gotr $n $r } }
  check "A8 the executable that has the switch ($SWEXE), asked by the product: the units and the rules it reads are the lines the executable prints" \
    [list [units_of $fr] $gotr] [list $ownu $ownr]
  check {A9 and an option is stated exactly where that answer describes it (its `type` line, read here)} \
    [lmap n $NAMES {dget [stated $fr $n] stated}] $desc
  say "note: A9 at this run $SWEXE prints for the tab's options the units {$ownu} and a rule for {[dict keys $ownr]}"
}
if {!$HASSTOCK} {
  say "skip: A10 -- no stock ngspice at $STOCK"
} else {
  set fs [s_ans ase::sim_features_at ngspice $STOCK {}]
  check "A10 the stock ngspice ($STOCK), asked by the product: it has no such switch, and no option is stated" \
    [list [dget $fs known] [stated_of $fs] [units_of $fs] [rules_of $fs]] {0 0 {} {}}
}
} aerr]} { check {A0 section A ran to the end} "RAISED:$aerr" {} }

# ============================================================================
# SECTION G -- THE TAB (a display)
# ============================================================================
# the real ngspice a wrapper runs the deck with: the stock one, else the one
# that has the switch
set REAL [expr {$HASSTOCK ? $STOCK : $SWEXE}]
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: G1..G28 -- no display on this arm: the form is not made (what an answer states is section A)"
} elseif {$REAL eq {}} {
  say "skip: G1..G28 -- no ngspice on this machine to run the deck that finds the defaults (tried $STOCK and $CANDS)"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
# a wrapper: `--features` as the last word is answered from a file (no file:
# status 1 and nothing, as an ngspice without the switch); any other start is
# the real ngspice. Each start is noted beside the wrapper.
proc wrap {name {answer {}} {real {}}} {
  if {$real eq {}} { set real $::REAL }
  set p [file join $::scratch $name]
  set s "#!/bin/sh\nlast=; for w in \"\$@\"; do last=\$w; done\n"
  append s "if \[ \"\$last\" = \"--features\" \]; then\n  echo f >> '$p.starts'\n"
  if {$answer ne {}} { append s "  cat '[spit $p.answer $answer]'\n  exit 0\n" } else { append s "  exit 1\n" }
  append s "fi\necho d >> '$p.starts'\n"
  if {$real eq {none}} { append s "exit 1\n" } else { append s "exec '$real' \"\$@\"\n" }
  spit $p $s
  file attributes $p -permissions 0755
  return $p
}
proc asks {p} { return [regexp -all -line {^f$} [slurp $p.starts]] }
proc decks {p} { return [regexp -all -line {^d$} [slurp $p.starts]] }
set ::usen 0
proc use {exe} {
  catch {ase::sim_clear}
  incr ::usen
  ase::sim_register gur2322_$::usen $exe -nospiceinit 1
  ase::sim_select gur2322_$::usen
  return gur2322_$::usen
}
set sch_text "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
file mkdir [file join $scratch aselib gur_ui schematic]
spit [file join $scratch aselib gur_ui schematic gur_ui.sch] $sch_text
spit [file join $scratch library.defs] "DEFINE aselib [file join $scratch aselib]\n"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set w_ans [wrap w_ans $ANS]
use $w_ans
ase::sim_caps_clear
ase::opt_defaults_forget
library_new_view aselib gur_ui ngspice_state1 ngspice_state1
set ukey [ase::session_key aselib gur_ui ngspice_state1]
check {G1 the fixture bench opens} [ase::open_state aselib gur_ui ngspice_state1] 1
settle
set top [ase::ui::window_for $ukey]
set W $top.simopt
proc set_rows {rows} {
  set st [ase::session_state $::ukey]
  dict set st analyses $rows
  ase::session_update $::ukey $st
  ase::ui::populate $::ukey
  settle
}
proc open_form {} {
  catch {destroy $::W}
  $::top.mb.sim invoke "Options…"
  settle
}
proc labels {} { set o {} ; foreach n $::NAMES { lappend o [$::W.gl.l_$n cget -text] } ; return $o }
proc fields {} { set o {} ; foreach n $::NAMES { lappend o [$::W.gl.e_$n get] } ; return $o }
proc tip {n} { return [ase::ui::gopt_tip_text $::ukey $n] }
proc alltips {} { set o {} ; foreach n $::NAMES { lappend o [tip $n] } ; return [join $o "\n"] }
proc says {n} { return [regexp -all "states for $n:" [tip $n]] }
set ROWS0 [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
set ROWSW [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u accuracy conservative}]
set LAB_TODAY {reltol {abstol (A)} {vntol (V)} {chgtol (C)} trtol {gmin (S)} method maxord itl1 itl4 gminsteps srcsteps}
set FLD_TODAY {0.001 1e-12 1e-6 1e-14 {7 (1 with a code model)} 1e-12 trap 2 100 {10 (runs as 100)} 1 1}
set OLD_ITL {ngspice runs an iteration limit below 100 as 100.}
set OLD_TRT {With an XSPICE code model (an A device) in the circuit ngspice runs trtol as 1, also for a value above 1 set here.}

## --- an executable that states them ------------------------------------------
set_rows $ROWS0
set a0 [asks $w_ans]
open_form
set d1 [decks $w_ans]
check {G2 the opening of the form asks the executable what it has ONCE, on a bench that holds no word of an analysis} \
  [expr {[asks $w_ans] - $a0}] 1
check {G3 the labels carry the units the executable states, the fields the defaults the deck found} \
  [list [labels] [fields]] [list $LAB_TODAY $FLD_TODAY]
check {G4 the tool-tip of itl4 quotes the executable's own sentence, names the file, and no longer says the adapter's} \
  [list [expr {[string first "\n$w_ans states for itl4: $RULE(itl4)." [tip itl4]] > 0}] \
        [expr {[string first $OLD_ITL [tip itl4]] >= 0}]] {1 0}
check {G5 the same for trtol, and for itl1, maxord, reltol and method, of which the tab said nothing before} \
  [list [expr {[string first "\n$w_ans states for trtol: $RULE(trtol)." [tip trtol]] > 0}] \
        [expr {[string first $OLD_TRT [tip trtol]] >= 0}] \
        [expr {[string first "\n$w_ans states for itl1: $RULE(itl1)." [tip itl1]] > 0}] \
        [expr {[string first "\n$w_ans states for maxord: $RULE(maxord)." [tip maxord]] > 0}] \
        [expr {[string first "\n$w_ans states for reltol: $RULE(reltol)." [tip reltol]] > 0}] \
        [expr {[string first "\n$w_ans states for method: $RULE(method)." [tip method]] > 0}]] {1 0 1 1 1 1}
set GLOSS {A code model is an XSPICE device (an A device on the sheet).}
check {G5b right after the executable's sentence the tip of trtol says one line of xschem's own, which names the device as a sheet shows it; no other tip says it} \
  [list [expr {[string first "\n$w_ans states for trtol: $RULE(trtol).\n$GLOSS\n" "[tip trtol]\n"] > 0}] \
        [regexp -all {an A device} [alltips]]] {1 1}
check {G6 each of the six tips says its sentence once; the tips of the other six say none} \
  [list [says reltol] [says trtol] [says method] [says maxord] [says itl1] [says itl4] \
        [says abstol] [says vntol] [says chgtol] [says gmin] [says gminsteps] [says srcsteps]] \
  {1 1 1 1 1 1 0 0 0 0 0 0}
## a value typed: the sentence is about the option, so it stays
ase::ui::gopt_put $ukey itl1 50
check {G7 with 50 typed for itl1 the tip still quotes the sentence (a value below 100 runs as 100), once} \
  [list [says itl1] [string match {itl1 is set here to 50.*} [tip itl1]]] {1 1}
$W.tabs.a invoke ; settle ; $W.tabs.g invoke ; settle
foreach n $NAMES { tip $n }
check {G8 the tab switched away and back, and every tip read: the executable was not asked again, and no deck ran} \
  [list [expr {[asks $w_ans] - $a0}] [expr {[decks $w_ans] - $d1}]] {1 0}
$W.btns.close invoke ; settle
open_form
check {G9 the form opened again: no start at all (what the program said is kept)} \
  [list [expr {[asks $w_ans] - $a0}] [expr {[decks $w_ans] - $d1}] [labels]] [list 1 0 $LAB_TODAY]

## the session's simulator picked while the form is up, at the door a user has
## (Setup > Simulators…, `Use this one`: the handler of that box)
set w_odd [wrap w_odd $ANS_ODD]
set LAB_ODD {{reltol (X1)} abstol {vntol (V)} {chgtol (C)} trtol {gmin (S)} method maxord itl1 itl4 gminsteps srcsteps}
catch {ase::sim_clear}
ase::sim_register gur2322_a $w_ans -nospiceinit 1
ase::sim_register gur2322_b $w_odd -nospiceinit 1
proc pick {name {key {}}} {
  if {$key eq {}} { set key $::ukey }
  set ::ase::ui::simuse($key) $name
  ase::ui::simdlg_use $key
  settle
}
pick gur2322_a
open_form
set lab_a [labels]
ase::ui::gopt_put $ukey itl1 50
set a2 [asks $w_ans] ; set d2 [decks $w_ans]
pick gur2322_b
set g22 [list $lab_a [labels] [says itl4] [expr {[string first "\n$w_odd states for maxord: $RULE(maxord)." [tip maxord]] > 0}] \
           [asks $w_odd] [expr {[decks $w_odd] > 0}] [$W.gl.e_itl1 get] [$W.gl.e_itl4 get]]
$W.tabs.a invoke ; settle ; $W.tabs.g invoke ; settle
lappend g22 [asks $w_odd]
pick gur2322_a
lappend g22 [labels] [says itl4] [expr {[asks $w_ans] - $a2}] [expr {[decks $w_ans] - $d2}] [$W.gl.e_itl1 get] [$W.gl.e_itl4 get]
check {G22 another simulator picked for the session while the form is up: the program picked is asked once (its deck and the question), the labels, the tips and the fields that show a default follow it, and what was typed stays; a tab switch asks nothing more; the first one picked again is shown from what is kept, with no start} \
  $g22 [list $LAB_TODAY $LAB_ODD 0 1 1 1 50 10 1 $LAB_TODAY 1 0 0 50 {10 (runs as 100)}]
ase::session_update $ukey [dict remove [ase::session_state $ukey] sim_entry]
use $w_ans

## --- with a word chosen for the transient (issue 2333's sentence) ---------------
set_rows $ROWSW
open_form
check {G10 with accuracy=conservative chosen for the transient the tips of reltol and method say the executable's sentence ONCE, behind the line that names the analysis; itl4's is as without the word} \
  [list [says reltol] [says method] [says itl4] \
        [regexp -all {runs with accuracy=conservative} [tip reltol]] [regexp -all {runs with accuracy=conservative} [tip method]] \
        [regexp -all {runs with accuracy=conservative} [tip itl4]]] {1 1 1 1 1 0}
set_rows $ROWS0

## --- an executable that states other things ---------------------------------------
use $w_odd
open_form
check {G11 another unit for reltol and none for abstol: the labels follow the executable, and the adapter's table fills no gap} \
  [labels] {{reltol (X1)} abstol {vntol (V)} {chgtol (C)} trtol {gmin (S)} method maxord itl1 itl4 gminsteps srcsteps}
check {G12 no rule stated for itl4 and trtol: the fields show the bare defaults, and the tips say no sentence of a rule, the executable's or the adapter's} \
  [list [$W.gl.e_itl4 get] [$W.gl.e_trtol get] [says itl4] [says trtol] \
        [expr {[string first $OLD_ITL [tip itl4]] >= 0}] [expr {[string first $OLD_TRT [tip trtol]] >= 0}] [says maxord]] \
  {10 7 0 0 0 0 1}
set gloss_odd [regexp -all {an A device on the sheet} [alltips]]
## an answer that does not describe an option at all
set w_cut [wrap w_cut $ANS_CUT]
use $w_cut
open_form
check {G23 an answer that ends after abstol (it describes reltol and abstol and no other option): those two rows are the answer's (a rule for reltol, no unit beside abstol), and every other row is as for an executable without the switch: the adapter's unit, its words behind the figure, its sentence} \
  [list [labels] [$W.gl.e_itl4 get] [$W.gl.e_trtol get] [says reltol] \
        [expr {[string first "\n$OLD_ITL" [tip itl4]] > 0}] [expr {[string first "\n$OLD_TRT" [tip trtol]] > 0}] [says itl4]] \
  [list {reltol abstol {vntol (V)} {chgtol (C)} trtol {gmin (S)} method maxord itl1 itl4 gminsteps srcsteps} \
        {10 (runs as 100)} {7 (1 with a code model)} 1 1 1 0]
set w_gap [wrap w_gap $ANS_GAP]
use $w_gap
open_form
check {G24 an answer that describes every option, without the unit line of abstol and the rule line of itl4: its silence stands, no unit beside abstol, the bare default for itl4 and no sentence, the adapter's neither} \
  [list [lindex [labels] 1] [$W.gl.e_itl4 get] [says itl4] [expr {[string first $OLD_ITL [tip itl4]] >= 0}] [says itl1]] {abstol 10 0 0 1}
set w_long [wrap w_long $ANS_LONG]
use $w_long
open_form
check {G13 a unit of forty characters and a rule of two thousand: the label is cut, the form is no wider than the screen, OK and Cancel are in it, and no line of the wrapped tip is wider than the screen} \
  [list [$W.gl.l_abstol cget -text] [expr {[winfo width $W] <= [winfo screenwidth $W]}] \
        [expr {[winfo rootx $W.btns.close] + [winfo width $W.btns.close] <= [winfo rootx $W] + [winfo width $W]}] \
        [expr {[tcl::mathfunc::max {*}[lmap l [split [ase::ui::tip_wrapped $W.gl.e_itl4 [tip itl4]] "\n"] {font measure fixed $l}]] <= [winfo screenwidth $W]}]] \
  [list "abstol ([string repeat u 12]…)" 1 1 1]
set w_dflt [wrap w_dflt $ANS_DFLT]
use $w_dflt
open_form
check {G14 an answer whose own default of reltol is 0.5: the field shows what the deck found, 0.001 (a start-up file can change a default, and the bare answer does not know that file)} \
  [list [$W.gl.e_reltol get] [lindex [split [tip reltol] "\n"] 0]] \
  [list 0.001 "This is the default of reltol: 0.001 (asked from $w_dflt)."]

## --- an executable without the switch: the tab as it was ----------------------------
set w_no [wrap w_no]
use $w_no
set a1 [asks $w_no]
open_form
check {G15 a real ngspice behind a wrapper that has no such switch: labels, fields and the two sentences are the adapter's, as before the issue, and no tip says `states for`} \
  [list [labels] [fields] \
        [expr {[string first "\n$OLD_ITL" [tip itl4]] > 0}] [expr {[string first "\n$OLD_TRT" [tip trtol]] > 0}] \
        [regexp -all {states for} [alltips]]] \
  [list $LAB_TODAY $FLD_TODAY 1 1 0]
check {G15b the line about a code model follows a sentence of the executable alone: it is not said where the executable states no rule for trtol, nor for one without the switch (the adapter's own sentence names the device there)} \
  [list $gloss_odd [regexp -all {an A device on the sheet} [alltips]]] {0 0}
check {G21 and it was asked what it has once at that opening} [expr {[asks $w_no] - $a1}] 1
set tips_no [string map [list $w_no EXE] [alltips]]
$W.btns.close invoke ; settle
open_form
check {G16 opened again: it is not asked again (what the program said, no such switch, is kept), and the tab is the same} \
  [list [expr {[asks $w_no] - $a1}] [labels] [expr {[string map [list $w_no EXE] [alltips]] eq $tips_no}]] [list 1 $LAB_TODAY 1]
## a program that gives no listing to the deck is not asked the question either
set w_dead [wrap w_dead $ANS none]
use $w_dead
open_form
check {G17 a program that gives the deck no listing is not asked what it has (no second wait for one program at one opening): documented defaults, the adapter's units} \
  [list [asks $w_dead] [labels] [lindex [split [tip abstol] "\n"] 0]] \
  [list 0 $LAB_TODAY "This is the default of abstol: 1e-12, ngspice's documented default ($w_dead could not be asked)."]

## --- two sessions, each with its own simulator --------------------------------------
## A (the bench of the rows above) picks a program without the switch whose
## entry skips start-up files; B, a second state of the cell, picks one that
## states the lines and whose entry reads them. Both run in one folder, whose
## start-up file sets reltol.
catch {destroy $W}
library_new_view aselib gur_ui ngspice_state2 ngspice_state1
set bkey [ase::session_key aselib gur_ui ngspice_state2]
check {G25 a second session of the bench opens beside the first} [ase::open_state aselib gur_ui ngspice_state2] 1
settle
set rd2 [file join $scratch two_run] ; file mkdir $rd2
spit [file join $rd2 .spiceinit] "option reltol=1e-5\n"
foreach k [list $ukey $bkey] {
  set st [ase::session_state $k] ; dict set st rundir $rd2 ; dict set st analyses $ROWS0
  ase::session_update $k $st
}
settle
set w_sa [wrap w_sa] ; set w_sb [wrap w_sb $ANS]
catch {ase::sim_clear}
ase::sim_register gur2322_sa $w_sa -nospiceinit 1
ase::sim_register gur2322_sb $w_sb -nospiceinit 0
# one opening of a session's form: {which of the two programs ran the deck (A's,
# B's), the questions put to A's and to B's} {the field reltol} {the programs
# the tip of itl4 names} {the entry in force after it}
proc opening {key} {
  set was [list [decks $::w_sa] [decks $::w_sb] [asks $::w_sa] [asks $::w_sb]]
  set t [ase::ui::window_for $key]
  catch {destroy $t.simopt}
  $t.mb.sim invoke "Options…"
  settle
  set tip [ase::ui::gopt_tip_text $key itl4]
  set files {}
  foreach {tag p} [list A $::w_sa B $::w_sb] { if {[string first $p $tip] >= 0} { lappend files $tag } }
  set now [list [decks $::w_sa] [decks $::w_sb] [asks $::w_sa] [asks $::w_sb]]
  set started [list [expr {[lindex $now 0] > [lindex $was 0]}] [expr {[lindex $now 1] > [lindex $was 1]}] \
                 [expr {[lindex $now 2] - [lindex $was 2]}] [expr {[lindex $now 3] - [lindex $was 3]}]]
  set r [list $started [$t.simopt.gl.e_reltol get] $files [ase::sim_selected]]
  catch {destroy $t.simopt}
  return $r
}
pick gur2322_sa $ukey
pick gur2322_sb $bkey
set o1a [opening $ukey]
set o1b [opening $bkey]
pick gur2322_sa $ukey
set o2b [opening $bkey]
set o2a [opening $ukey]
check {G26 two sessions, B picked its simulator last: the form of A asks A's program (the deck and the question) and its tip names A's file alone; the form of B asks B's; what is in force is left as it was} \
  [list [lindex $o1a 0] [lindex $o1a 2] [lindex $o1a 3] [lindex $o1b 0] [lindex $o1b 2] [lindex $o1b 3]] \
  [list {1 0 1 0} A gur2322_sb {0 1 0 1} B gur2322_sb]
check {G27 A picked last: each form still names its own session's program alone, and nothing is started (what each program said is kept)} \
  [list [lindex $o2b 0] [lindex $o2b 2] [lindex $o2b 3] [lindex $o2a 0] [lindex $o2a 2] [lindex $o2a 3]] \
  [list {0 0 0 0} B gur2322_sa {0 0 0 0} A gur2322_sa]
check {G28 the figure in the field is the one a run of that session starts with, in both orders: A's entry skips the start-up file of the run folder (0.001), B's reads it (1e-5)} \
  [list [lindex $o1a 1] [lindex $o1b 1] [lindex $o2b 1] [lindex $o2a 1]] {0.001 1e-5 1e-5 0.001}
catch {ase::ui::close $bkey}
ase::session_update $ukey [dict remove [dict remove [ase::session_state $ukey] sim_entry] rundir]
settle

## --- the real executables -----------------------------------------------------------
if {$SWEXE eq {}} {
  say "skip: G18 -- no ngspice on this machine answers --features"
} else {
  use $SWEXE
  open_form
  ## what the executable prints is read HERE, at the run, by this suite's own
  ## start of it: the tab is held to that, and to no literal of this file
  set now [own_answer $SWEXE]
  set explab {} ; set exptip {} ; set gottip {} ; set i -1
  foreach n $NAMES {
    incr i
    if {![regexp -line "^option\\.$n\\.type=" $now]} {
      ## an option it does not describe: the adapter's label, no sentence of the executable
      lappend explab [lindex $LAB_TODAY $i] ; lappend exptip 0 ; lappend gottip [says $n]
      continue
    }
    set u {} ; set r {}
    regexp -line "^option\\.$n\\.unit=(.*)\$" $now -> u
    set u [s_ans ase::opt_stated_text $u 12]
    lappend explab [expr {$u eq {} ? $n : "$n ($u)"}]
    regexp -line "^option\\.$n\\.rule=(.*)\$" $now -> r
    set r [s_ans ase::opt_stated_text [string trimright [string trim $r] .] 400]
    if {$r ne {}} {
      lappend exptip 1 ; lappend gottip [expr {[string first "\n$SWEXE states for $n: $r." [tip $n]] > 0 && [says $n] == 1}]
    } else {
      lappend exptip 0 ; lappend gottip [says $n]
    }
  }
  check "G18 the real executable that has the switch ($SWEXE): each label carries the unit that executable prints at this run, and each tip quotes, once, the sentence it prints for that option, where it prints one" \
    [list [expr {$now ne {}}] [labels] $gottip] [list 1 $explab $exptip]
  set quoted {} ; foreach n $NAMES x $exptip { if {$x} { lappend quoted $n } }
  say "note: G18 at this run the labels are {[labels]}; a sentence is quoted for {$quoted}"
}
if {!$HASSTOCK} {
  say "skip: G19 -- no stock ngspice at $STOCK"
} else {
  use $STOCK
  open_form
  check "G19 the real stock ngspice ($STOCK): the tab as before the issue" \
    [list [labels] [fields] [expr {[string first "\n$OLD_ITL" [tip itl4]] > 0}] [regexp -all {states for} [alltips]]] \
    [list $LAB_TODAY $FLD_TODAY 1 0]
}
catch {destroy $W}
check {G20 no gesture of this section raised a background error} $::bgerrs {}
catch {interp bgerror {} $oldbg}
catch {ase::ui::close $ukey}
catch {ase::sim_clear}
update
} gerr]} { check {G0 section G ran to the end} "RAISED:$gerr" {} }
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
