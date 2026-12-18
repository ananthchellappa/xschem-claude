# tests/headless/test_ase_accuracy_preset_2333.tcl -- ISSUE 2333: THE ACCURACY
# OF A TRANSIENT ANALYSIS, ONE WORD OF THREE, IN ASE-L'S TRANSIENT FORM.
#
# WHAT THE USER ASKED. An ngspice of the fork's ver_55 has the option
# `accuracy=conservative|moderate|liberal`, after Spectre's errpreset; the form
# of the transient analysis is to offer it as Cadence's form does, with
# `moderate` as the default.
#
# WHAT IS BUILT. The transient's row of Analyses > `Choose…` has a row
# `Accuracy` with one button per word. `moderate` is the simulator without the
# option and writes nothing, into the state or into the deck. Another word is
# stored with the transient and given in the deck with the `option` command
# above that transient's own lines and taken back after them: with an
# executable that can be asked for the word in force (the option at a level
# of 2 or more) that word is kept and put back; with an earlier one it is put
# back to what the deck's own cards give the option, else to the default. The
# row is offered
# only by an executable that states `capability.accuracy` at a level of 1 or
# more when asked what it has; with any other the row is greyed and says why,
# and a bench that asks for another word than the default is refused at every
# door that writes or shows a deck, in the reason's own sentence, before
# anything is written.
#
# WHAT THIS FILE HOLDS
#   F   what a row offers, from an executable's answer as text       (every arm)
#   S   the default writes nothing; the registry is whole             (every arm)
#   D   the deck's lines, where they stand, and nothing for a bench
#       without the word                                              (every arm)
#   N   not offered: the run is refused before anything is written,
#       and what a stock ngspice does with the line                   (every arm)
#   T   the same option asked for twice by one bench                  (every arm)
#   Q   the executable is asked once, and not at all without a word   (every arm)
#   O   the states of before: no word, no line, nothing started       (every arm)
#   P   that it acts: real runs on an ngspice that has the option     (every arm)
#   U   the form, the Analyses list and the tab `Global`              (a display)
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_accuracy_preset_2333
#
# SEEN RED. The rows that say what this issue adds were red on the code before
# it (the two Tcl files of the commit before, as a share folder). The rows
# that hold what must stay as it was (nothing written, nothing started, the
# other analyses untouched, what a stock simulator does) were green there:
# each has a red neighbour in its section. The rows of section U from U2 on
# were red there together, as one raise; some of them were taken red one by
# one later, by a share folder with one proc changed. The receipt
# (doc/claude/left_1915_batch/receipts/R15-Y2-fix.md) names which.

set fail 0; set npass 0
proc say {line} {
  puts $line
  if {[info exists ::env(T2333_OUT)] && $::env(T2333_OUT) ne {}} {
    catch {set fd [open $::env(T2333_OUT) a] ; puts $fd $line ; close $fd}
  }
}
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {[string range $got 0 700]} (exp {[string range $exp 0 700]}) : FAIL"; incr fail }
}
proc check_true {name got} { check $name [expr {$got ? 1 : 0}] 1 }

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch acc2333]
set ::autosave_backup 0
set SIM ngspice

# a call that cannot raise out of a row: a proc that is not there, or a raise,
# is the row's answer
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

# ---- stand-in executables ---------------------------------------------------
# A shell script in this suite's scratch folder. Asked with `--features` as its
# last word it notes the start beside itself and prints `answer` (a file); with
# no answer file it ends with status 1 and prints nothing, as an ngspice
# without the switch. Started any other way it ends with status 1.
# `exec sleep 30` as `first` makes one that never answers in time (the bound
# on the question ends it); LATE_ONCE makes one that is late the first time.
proc late_once {name} {
  set m [file join $::scratch $name.mark]
  return "if \[ ! -e '$m' \]; then : > '$m'; exec sleep 30; fi"
}
proc fake {name {answer {}} {first {}}} {
  set p [file join $::scratch $name]
  set f [open $p w]
  puts $f "#!/bin/sh"
  puts $f "last=; for w in \"\$@\"; do last=\$w; done"
  puts $f "if \[ \"\$last\" = \"--features\" \]; then"
  puts $f "  echo f >> '$p.starts'"
  ## `first`: a shell line before the answer (a stand-in that is late)
  if {$first ne {}} { puts $f "  $first" }
  if {$answer ne {}} {
    puts $f "  cat '[spit $p.answer $answer]'"
    puts $f "  exit 0"
  } else {
    puts $f "  exit 1"
  }
  puts $f "fi"
  puts $f "echo d >> '$p.starts'"
  puts $f "exit 1"
  close $f
  file attributes $p -permissions 0755
  return $p
}
proc starts {p} { return [regexp -all -line {^f$} [slurp $p.starts]] }
# the simulator in force for the rows that follow
set ::usen 0
proc use {exe} {
  catch {ase::sim_clear}
  incr ::usen
  ase::sim_register acc2333_$::usen $exe -nospiceinit 1
  ase::sim_select acc2333_$::usen
  return acc2333_$::usen
}
# how often an executable was started to be asked, as core counts it
proc nstarts {} {
  if {![info exists ::ase::sim_features_starts]} { return NOCOUNT }
  return $::ase::sim_features_starts
}

# an answer in the executable's own form that states the option
set ANS [join [list format=1 version=77 capability.accuracy=1 capability.tran-temp=1 \
  option.reltol.type=real option.reltol.default=0.001 \
  {option.reltol.rule=a transient under accuracy=liberal runs 10 times the value, up to 0.01, and under accuracy=conservative a tenth of it} \
  option.method.type=word option.method.words=trap,trapezoidal,gear option.method.default=trap \
  {option.method.rule=a transient under accuracy=conservative runs gear unless a method is given} \
  option.accuracy.type=word option.accuracy.words=conservative,moderate,liberal \
  option.accuracy.default=moderate {option.accuracy.description=Preset of the transient analysis} \
  analysis.tran=1] "\n"]\n
# one that has the switch and does not state the option
set ANS_NOCAP [join [list format=1 version=70 capability.tran-temp=1 option.reltol.type=real] "\n"]\n
# one that states other words and another default
set ANS_OTHER [string map {conservative,moderate,liberal strict,usual,loose default=moderate default=usual} $ANS]
# one that states the three words and another default
set ANS_DFL [string map {default=moderate default=liberal} $ANS]
# one that states the option at a higher level
set ANS_LVL2 [string map {capability.accuracy=1 capability.accuracy=2} $ANS]
# the same with a sentence of the option's own
set ACCRULE {with no tmax on the card the largest time step of a transient is tstep or a fiftieth of its span, the smaller, without the option}
set ANS_RULE "${ANS_LVL2}option.accuracy.rule=$ACCRULE\n"
# one that states twelve words, and one whose word is fifty letters long
set ANS_MANY [string map {conservative,moderate,liberal w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,moderate} $ANS]
set W50 [string repeat x 50]
set ANS_LONG [string map [list conservative,moderate,liberal $W50,moderate] $ANS]

# the real executables: the stock one, and one that states the option (asked
# HERE, by this suite's own start of it, not through the code under test)
set STOCK /usr/bin/ngspice
if {[info exists ::env(T2333_STOCK)] && $::env(T2333_STOCK) ne {}} { set STOCK $::env(T2333_STOCK) }
set HASSTOCK [expr {[file executable $STOCK] && ![file isdirectory $STOCK]}]
set CANDS {}
if {[info exists ::env(T2333_NGSPICE)] && $::env(T2333_NGSPICE) ne {}} { lappend CANDS $::env(T2333_NGSPICE) }
lappend CANDS [file join [test_real_home] dev ngspice-ver_55 build-ver_55 stage bin ngspice] \
              [file join [test_real_home] .local bin ngspice]
proc exe_states_accuracy {exe} {
  if {[auto_execok timeout] eq {}} { return 0 }
  if {[catch {exec timeout -k 2 10 $exe -b -n --features < /dev/null 2> /dev/null} out]} { return 0 }
  ## a level of 1 or more, read as digits (a later build states a higher one)
  return [regexp -line {^capability\.accuracy=0*[1-9][0-9]*$} $out]
}
set ACCEXE {}
foreach c $CANDS {
  if {![file executable $c] || [file isdirectory $c]} { continue }
  if {[exe_states_accuracy $c]} { set ACCEXE $c ; break }
}
say "note: stock ngspice [expr {$HASSTOCK ? $STOCK : {(none)}}]; an ngspice that states capability.accuracy at a level of 1 or more: [expr {$ACCEXE ne {} ? $ACCEXE : {(none)}}]"

# ---- benches ----------------------------------------------------------------
# a diode between two RC sections, in seconds: a source that falls and rises
set NL "* preset bench 2333\nv1 in 0 dc 5 ac 1 pulse(5 0 1 1 1 20 50)\nr1 in out 1k\nc1 out 0 1m\nd1 out mid dm\nr2 mid 0 470\nc2 mid 0 2m\n.model dm d(is=1n rs=10 cjo=100u)\n.end\n"
set OPROW {type op enabled 1}
set ACROW {type ac enabled 1 points 2 start 1 stop 100}
proc tran {{word {}} {en 1}} {
  set r [dict create type tran enabled $en step 1 stop 200]
  if {$word ne {}} { dict set r accuracy $word }
  return $r
}
proc bench {tag rows {opts {}}} {
  set st [ase::state_default]
  dict set st design [dict create lib zzlib cell acc view schematic]
  dict set st rundir [file join $::scratch $tag]
  dict set st simulator ngspice
  dict set st options $opts
  dict set st analyses $rows
  return $st
}
proc deck_of {st {nl {}}} {
  if {$nl eq {}} { set nl $::NL }
  return [s_ans ase::backend::ngspice::render_deck $st $nl]
}
# how many lines of a deck give the option, as a card or as a command (the
# deck's other text may hold the word: a title, a folder's name)
proc acc_lines {deck} { return [regexp -all -line {^\.?options? +accuracy=} $deck] }
# the lines of a deck between `.control` and `.endc` that are an analysis or
# name the option
proc ctl_lines {deck} {
  set out {} ; set in 0
  foreach l [split $deck "\n"] {
    if {$l eq {.control}} { set in 1 ; continue }
    if {$l eq {.endc}} { set in 0 }
    if {!$in} { continue }
    if {[regexp {^(op$|ac |tran |option +accuracy=)} $l]} { lappend out $l }
  }
  return $out
}

# the same with the lines that keep the word in force and let the variable go
proc ctl_seq {deck} {
  set out {} ; set in 0
  foreach l [split $deck "\n"] {
    if {$l eq {.control}} { set in 1 ; continue }
    if {$l eq {.endc}} { set in 0 }
    if {!$in} { continue }
    if {[regexp {^(op$|ac |tran |option +accuracy=|set ase_kept_|unset ase_kept_)} $l]} { lappend out $l }
  }
  return $out
}

# ============================================================================
# SECTION F -- WHAT A ROW OFFERS, FROM AN ANSWER AS TEXT
# ============================================================================
if {[catch {
set P ::ase::backend::ngspice::features_parse
proc answer_of {text {exe /opt/x/ngspice}} {
  set a [s_ans $::P $text]
  catch {dict set a exe $exe}
  return $a
}
set FD [s_ans ase::field_descriptor $SIM tran accuracy]
check {F1 the transient's field: one word of three, moderate the default, offered by the line capability.accuracy, the option accuracy} \
  [list [dget $FD kind] [dget $FD values] [dget $FD default] [dget $FD feature] [dget $FD option] [dget $FD rules]] \
  {choice {conservative moderate liberal} moderate capability.accuracy accuracy {reltol method}}
set fa [s_ans ase::preset_facts $FD [answer_of $ANS]]
check {F2 an executable that states the option: offered, its three words, its default, no reason} \
  [list [dget $fa offered] [dget $fa words] [dget $fa default] [dget $fa why]] \
  {1 {conservative moderate liberal} moderate {}}
set fo [s_ans ase::preset_facts $FD [answer_of $ANS_OTHER]]
check {F3 an executable that states other words and another default: the form offers what it states} \
  [list [dget $fo offered] [dget $fo words] [dget $fo default]] {1 {strict usual loose} usual}
set fn [s_ans ase::preset_facts $FD [answer_of $ANS_NOCAP /opt/old/ngspice]]
check {F4 an executable that answers and does not state the option: not offered, the three words, moderate, and the one sentence of ase::feature_why_not as it comes} \
  [list [dget $fn offered] [dget $fn words] [dget $fn default] \
        [expr {[dget $fn why] eq [s_ans ase::feature_why_not [answer_of $ANS_NOCAP /opt/old/ngspice] capability.accuracy]}] \
        [string match {/opt/old/ngspice says what it has and does not state capability.accuracy as a level of 1 or more (it states no such line)*} [dget $fn why]]] \
  {0 {conservative moderate liberal} moderate 1 1}
set fx [s_ans ase::preset_facts $FD [dict create known 0 why noswitch exe /usr/bin/zz]]
check {F5 an executable with no switch: not offered, and the sentence names the file and the cure in Setup > Simulators} \
  [list [dget $fx offered] [string match {/usr/bin/zz gives no readable answer*Setup > Simulators*} [dget $fx why]]] {0 1}
set fj [s_ans ase::preset_facts $FD [answer_of [string map {conservative,moderate,liberal {a b,[exec x],$y,ok-1, ,moderate}} $ANS]]]
check {F6 a words line with things that are no word: only the words are offered, and nothing of the line is evaluated} \
  [list [dget $fj words] [dget $fj default]] {{ok-1 moderate} moderate}
check {F7 a word for a deck is letters, digits, _ and -: a blank, a bracket, a line end, a semicolon are none} \
  [list [s_ans ase::preset_word_ok liberal] [s_ans ase::preset_word_ok {a b}] [s_ans ase::preset_word_ok {[x]}] \
        [s_ans ase::preset_word_ok "a\nb"] [s_ans ase::preset_word_ok {a;b}] [s_ans ase::preset_word_ok {}]] {1 0 0 0 0 0}
set f2 [s_ans ase::preset_facts $FD [answer_of $ANS_LVL2]]
set f0 [s_ans ase::preset_facts $FD [answer_of [string map {capability.accuracy=1 capability.accuracy=0} $ANS] /opt/old/ngspice]]
check {F8 the line's value is a level: an executable that states capability.accuracy=2 offers the row as one that states 1 does, and one that states 0 does not, and says what it states} \
  [list [dget $f2 offered] [dget $f2 words] [dget $f2 default] [dget $f0 offered] \
        [string match {/opt/old/ngspice says what it has and does not state capability.accuracy as a level of 1 or more (it states capability.accuracy=0)*} [dget $f0 why]]] \
  {1 {conservative moderate liberal} moderate 0 1}
} ferr]} { check {F0 section F ran to the end} "RAISED:$ferr" {} }

# ============================================================================
# SECTION S -- THE DEFAULT WRITES NOTHING; THE REGISTRY IS WHOLE
# ============================================================================
if {[catch {
# (issue 2334 put the three fields of the transient's `Dynamic Parameter` under
# this one, and issue 2354 the field of the times at which the devices'
# operating points are kept under those: the field stands behind the
# transient's older fields, and nothing but those four stands behind it)
set s1names [s_ans ase::analysis_field_names $SIM tran]
check {S1 the registry has no complaint about itself, and the field stands behind the transient's older fields: behind it are the three of the Dynamic Parameter part, the times of the operating points, and no other} \
  [list [s_ans ase::analysis_schema_errors $SIM] [lrange $s1names [lsearch -exact $s1names accuracy] end]] \
  {{} {accuracy dynparam param_vec param_step infotimes}}
check {S2 no template spends the field: the tran line of a row with the word is the line without it} \
  [list [s_ans ase::analysis_line $SIM [tran conservative]] [s_ans ase::analysis_line $SIM [tran]]] \
  {{tran 1 200} {tran 1 200}}
set fq [fake s_cap $ANS]
use $fq
ase::sim_caps_clear
check {S3 with nothing asked yet the default is the declared one: moderate is not stored, another word is} \
  [list [s_ans ase::ui::form_is_absent $SIM tran accuracy moderate] [s_ans ase::ui::form_is_absent $SIM tran accuracy MODERATE] \
        [s_ans ase::ui::form_is_absent $SIM tran accuracy conservative] [s_ans ase::ui::form_is_absent $SIM tran accuracy {}]] \
  {1 1 0 1}
set fo2 [fake s_other $ANS_OTHER]
use $fo2
s_ans ase::sim_features $SIM
check {S4 an executable that states another default: ITS default is the word that is not stored, and moderate is stored then} \
  [list [s_ans ase::preset_default $SIM tran accuracy] [s_ans ase::ui::form_is_absent $SIM tran accuracy usual] \
        [s_ans ase::ui::form_is_absent $SIM tran accuracy moderate]] {usual 1 0}
use $fq
} serr]} { check {S0 section S ran to the end} "RAISED:$serr" {} }

# ============================================================================
# SECTION D -- THE DECK
# ============================================================================
if {[catch {
set fq [fake d_cap $ANS]
use $fq
ase::sim_caps_clear
set dk [deck_of [bench d1 [list $OPROW $ACROW [tran conservative]]]]
check {D1 a transient that asks for conservative: the option command stands just above its tran line and moderate is put back after its block; the op and the ac have no such line} \
  [ctl_lines $dk] {op {ac dec 2 1 100} {option accuracy=conservative} {tran 1 200} {option accuracy=moderate}}
set i1 [lsearch -exact [split $dk "\n"] {option accuracy=conservative}]
check {D2 nothing stands between the word and the transient's line} \
  [lindex [split $dk "\n"] [expr {$i1 + 1}]] {tran 1 200}
set dm [deck_of [bench d3 [list $OPROW $ACROW [tran moderate]]]]
set dn [deck_of [bench d3 [list $OPROW $ACROW [tran]]]]
check {D3 moderate writes nothing: the deck of a row that says moderate is, byte for byte, the deck of a row with no word, and neither names the option} \
  [list [expr {$dm eq $dn}] [acc_lines $dm] [string match *.control* $dn]] {1 0 1}
set d2 [deck_of [bench d4 [list [tran conservative] [dict replace [tran liberal] stop 100]]]]
check {D4 two transients with two words in one bench are both served by the one deck: each has its own word above it and moderate after it} \
  [ctl_lines $d2] {{option accuracy=conservative} {tran 1 200} {option accuracy=moderate} {option accuracy=liberal} {tran 1 100} {option accuracy=moderate}}
set d5 [deck_of [bench d5 [list [tran conservative 0] $OPROW]]]
check {D5 a transient that is switched off writes no line} [list [acc_lines $d5] [string match *.control* $d5]] {0 1}
set d6 [deck_of [bench d6 [list [tran Liberal]]]]
check {D6 the word goes into the deck as it is stored (the simulator takes capitals)} \
  [ctl_lines $d6] {{option accuracy=Liberal} {tran 1 200} {option accuracy=moderate}}
use [fake d_other $ANS_OTHER]
set d7 [deck_of [bench d7 [list [tran strict] [tran usual]]]]
check {D7 with an executable that states other words and the default usual: strict is written, usual is not, and usual is what is put back} \
  [ctl_lines $d7] {{option accuracy=strict} {tran 1 200} {option accuracy=usual} {tran 1 200}}
use [fake d_dfl $ANS_DFL]
set d8 [deck_of [bench d8 [list [tran moderate] [tran liberal]]]]
check {D8 with an executable whose default is liberal, moderate is a word like another: it is written and liberal is put back, and a transient that says liberal writes nothing} \
  [ctl_lines $d8] {{option accuracy=moderate} {tran 1 200} {option accuracy=liberal} {tran 1 200}}
use $fq
set dsch [deck_of [bench d9 [list [tran conservative]]] [string map [list ".end\n" ".option accuracy=liberal\n.end\n"] $NL]]
set ls [split $dsch "\n"]
check {D9 a line of the schematic is left where it is and the form's word stands behind it, above the transient: the later one holds} \
  [list [expr {[lsearch -exact $ls {.option accuracy=liberal}] >= 0}] \
        [expr {[lsearch -exact $ls {.option accuracy=liberal}] < [lsearch -exact $ls {option accuracy=conservative}]}]] {1 1}
# what is put back after a transient is what the deck's own lines give the
# option, so a transient after it that is left alone runs as those lines say
proc nl_with {args} { return [string map [list ".end\n" "[join $args "\n"]\n.end\n"] $::NL] }
set two [list [tran conservative] [tran]]
check {D10 beside a line of the schematic that gives the option a word, THAT word is put back after the transient, not the default: a transient after it, left at moderate, runs as the line says} \
  [ctl_lines [deck_of [bench d10 $two] [nl_with {.option accuracy=liberal}]]] \
  {{option accuracy=conservative} {tran 1 200} {option accuracy=liberal} {tran 1 200}}
check {D11 the line is read as the simulator reads it: the later of two lines, in any letters, with blanks round the sign, on a continuation line; and a line in a subcircuit, in a comment or in a command block is none} \
  [list [lindex [ctl_lines [deck_of [bench d11a $two] [nl_with {.option accuracy=liberal} {.OPTIONS reltol=1e-4 Accuracy = Conservative}]]] 2] \
        [lindex [ctl_lines [deck_of [bench d11b [list [tran liberal] [tran]]] [nl_with {.options reltol=1e-4} {+ accuracy=conservative}]]] 2] \
        [lindex [ctl_lines [deck_of [bench d11c $two] [nl_with {.subckt zz a b} {.option accuracy=liberal} {r1 a b 1} {.ends} {* .option accuracy=liberal}]]] 2]] \
  {{option accuracy=conservative} {option accuracy=conservative} {option accuracy=moderate}}
check {D12 a line whose word the executable does not state is not put back (the simulator would refuse it and leave the transient's word standing): the default is} \
  [ctl_lines [deck_of [bench d12 $two] [nl_with {.option accuracy=fast}]]] \
  {{option accuracy=conservative} {tran 1 200} {option accuracy=moderate} {tran 1 200}}
check {D13 the same for a row of the bench's own options: its word is what is put back} \
  [ctl_lines [deck_of [bench d13 [list [tran liberal] [tran]] {{name accuracy value liberal}}]]] \
  {{option accuracy=liberal} {tran 1 200} {option accuracy=liberal} {tran 1 200}}
use [fake d_lvl2 $ANS_LVL2]
set KEEP {set ase_kept_accuracy = $curaccuracy}
set BACK {option accuracy=$ase_kept_accuracy}
set GO {unset ase_kept_accuracy}
check {D14 an executable that states the option at level 2: the word in force is kept in a variable of ASE-L's own, the word is given above the transient, and after it the kept word is put back and the variable let go} \
  [ctl_seq [deck_of [bench d14 [list [tran conservative]]]]] [list $KEEP {option accuracy=conservative} {tran 1 200} $BACK $GO]
# how often the deck's text is read for what its cards give the option
set ::pcw 0
proc pcw_note {args} { incr ::pcw }
trace add execution ::ase::preset_card_word enter pcw_note
set ::pcw 0
set d16 [deck_of [bench d16 $two] [nl_with {.option accuracy=liberal}]]
set n16 $::pcw
use $fq
set ::pcw 0
set d16b [deck_of [bench d16b $two] [nl_with {.option accuracy=liberal}]]
set n16b $::pcw
trace remove execution ::ase::preset_card_word enter pcw_note
check {D16 at level 2 the deck's text is not read: beside a line of the schematic the lines are the same sequence and no word of that line is written behind the transient; at level 1 the same bench has the line's word read and put back} \
  [list [ctl_seq $d16] $n16 [ctl_seq $d16b] [expr {$n16b > 0}]] \
  [list [list $KEEP {option accuracy=conservative} {tran 1 200} $BACK $GO {tran 1 200}] 0 \
        {{option accuracy=conservative} {tran 1 200} {option accuracy=liberal} {tran 1 200}} 1]
use [fake d_lvl2b $ANS_LVL2]
check {D17 two transients with two words at level 2: each keeps the word in force, gives its own, and puts the kept one back before the next} \
  [ctl_seq [deck_of [bench d17 [list [tran conservative] [dict replace [tran liberal] stop 100]]]]] \
  [list $KEEP {option accuracy=conservative} {tran 1 200} $BACK $GO $KEEP {option accuracy=liberal} {tran 1 100} $BACK $GO]
set d18m [deck_of [bench d18 [list $OPROW $ACROW [tran moderate]]]]
check {D18 at level 2 too a transient at moderate, one with no word and one that is switched off write none of it} \
  [list [ctl_seq $d18m] [expr {$d18m eq [deck_of [bench d18 [list $OPROW $ACROW [tran]]]]}] \
        [ctl_seq [deck_of [bench d18c [list [tran conservative 0] $OPROW]]]]] {{op {ac dec 2 1 100} {tran 1 200}} 1 op}
# a transient long enough to get ASE-L's checkpoint loop (its text, no run)
set d19 [split [deck_of [bench d19 [list [dict replace [tran conservative] stop 200000]]]] "\n"]
set i19 {}
foreach l [list $KEEP {option accuracy=conservative} {let cknext = ckstep} {stop after $cktgt} {tran 1 200000} {while ckdone = 0} $BACK $GO] {
  lappend i19 [lsearch -exact $d19 $l]
}
set in19 0
foreach e [lsearch -all -exact $d19 end] { if {$e > [lindex $i19 5] && $e < [lindex $i19 6]} { incr in19 } }
set late19 NOBACK
if {[lindex $i19 6] >= 0} {
  set late19 0
  foreach l [lrange $d19 [lindex $i19 6] end] { if {[regexp {^\s*(resume|while |stop after )} $l]} { incr late19 } }
}
check {D19 a transient with ASE-L's checkpoint loop, at level 2: the keep line and the word stand above the loop's first line, the transient's line and the loop follow in order, the put-back stands behind the loop's closing end, and nothing of the loop comes after it} \
  [list $i19 [expr {[lsearch -exact $i19 -1] < 0 && $i19 eq [lsort -integer $i19]}] [expr {$in19 > 0}] $late19] \
  [list $i19 1 1 0]
use [fake d_long $ANS_LONG]
check {D15 a stated word of fifty letters is written whole (what is clipped is only what a sentence quotes)} \
  [lindex [ctl_lines [deck_of [bench d15 [list [tran $W50]]]]] 0] "option accuracy=$W50"
use $fq
} derr]} { check {D0 section D ran to the end} "RAISED:$derr" {} }

# ============================================================================
# SECTION N -- NOT OFFERED: THE RUN IS REFUSED BEFORE ANYTHING IS WRITTEN
# ============================================================================
if {[catch {
# the executable without the option: a stand-in that has no switch (what an
# installed ngspice has is not this section's to assume; row N11 alone runs
# the stock one)
set NOEXE [fake n_noswitch]
say "note: section N runs on $NOEXE"
use $NOEXE
ase::sim_caps_clear
set st [bench n1 [list $OPROW [tran conservative]]]
set rd [ase::rundir $st]
file mkdir $rd
set nlf [spit [file join $rd acc.spice] $NL]
spit [file join $rd older.txt] "a file of an earlier run\n"
set before [lsort [glob -nocomplain -tails -directory $rd *]]
set n0 [nstarts]
# what a refusal says in the Command window: every line handed to ase::echo
set ::echoed {}
proc echo_note {cmd op} { lappend ::echoed [lindex $cmd 1] }
trace add execution ::ase::echo enter echo_note
set rc [catch {ase::run_deck $st $nlf} err]
set ech1 $::echoed
set after [lsort [glob -nocomplain -tails -directory $rd *]]
set line [lindex [lsearch -all -inline -glob [split $err "\n"] {ase: the tran analysis*}] 0]
set whyw [s_ans ase::preflight_kept_why $err run 0]   ;# read now: it is about the LAST refusal
set NOSW "the tran analysis (tran1) asks for accuracy=conservative: $NOEXE gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again, or choose moderate for Accuracy"
check {N1 a bench that asks for conservative on an executable without the option is refused: one sentence names the transient, the word, the executable's file, the reason in its own words with its cure, and the second cure} \
  [list $rc $line] [list 1 "ase: $NOSW"]
check {N1b the raise is that one sentence, and so is what the Command window gets: the gate's older line about a run that "would have started and produced nothing" is not said for it in either place} \
  [list [llength [split $err "\n"]] [regexp {produced nothing} $err] \
        [llength [lsearch -all -glob $ech1 {ase: the tran analysis*asks for accuracy=conservative*}]] \
        [llength [lsearch -all -glob $ech1 {*produced nothing*}]]] {1 0 1 0}
set ::echoed {}
set rcb [catch {ase::run_deck [bench n1c [list $OPROW [dict replace [tran conservative] stop -5]]] $nlf} errb]
set echc $::echoed
trace remove execution ::ase::echo enter echo_note
check {N1c beside a bound of the form that the door also keeps, the older line is said as before, in the raise and in the Command window} \
  [list $rcb [regexp {asks for accuracy=conservative} $errb] [regexp {so the run would have started and produced nothing for it} $errb] \
        [llength [lsearch -all -glob $echc {*so the run would have started and produced nothing for it*}]]] {1 1 1 1}
set cst $st
dict set cst sweep [dict create enabled 1 axes [list [dict create kind temp values {27 50}]]]
check {N1d a campaign on the bench is refused with the conclusion first and the clause, which ends with its cure, behind it} \
  [lsearch -all -inline -index 0 [s_ans ase::campaign_refusals $SIM $cst] noanalysis] \
  [list [list noanalysis refuse "no point would run: $NOSW" {}]]
check {N2 nothing was written or started: the run folder holds what it held, the older file as it was, and the executable was asked once} \
  [list [expr {$before eq $after}] $after [slurp [file join $rd older.txt]] [expr {[nstarts] - $n0}]] \
  [list 1 {acc.spice older.txt} "a file of an earlier run\n" 1]
check {N3 the sentence for the window says that nothing ran and where to cure it} \
  [regexp {^Not run: the tran analysis \(tran1\) asks for accuracy=conservative: .*, or choose moderate for Accuracy\. Nothing was written or started.* Correct it in Analyses > Choose…$} \
     $whyw] 1
set n1 [nstarts]
set rc2 [catch {ase::run_deck $st $nlf} err2]
check {N4 a second press is refused the same way and starts nothing: what the program said is kept} \
  [list $rc2 [expr {[nstarts] - $n1}] [expr {$err2 eq $err}]] {1 0 1}
check {N5 the state is as it was loaded: the word is still the transient's} \
  [dget [lindex [dget $st analyses] 1] accuracy] conservative
check {N6 the deck itself refuses too, for a caller that reaches it past the door} \
  [expr {[deck_of $st] eq "RAISED:ase: $NOSW; nothing was rendered"}] 1
set stm [bench n7 [list $OPROW [tran moderate]]]
check {N7 the cure the sentence names: with moderate the same bench has no offence and its deck is written, with no line for the option} \
  [list [s_ans ase::door_refusal_clauses $stm] [acc_lines [deck_of $stm]] [string match *.control* [deck_of $stm]]] {{} 0 1}
check {N8 a transient that is switched off is not held against the bench} \
  [list [s_ans ase::door_refusal_clauses [bench n8 [list $OPROW [tran conservative 0]]]]] {{}}
set stw [bench n9 [list [tran {con servative}]]]
check {N9 a stored word that is no word (a state written by hand) is refused in words of its own, and no line of it reaches a deck} \
  [list [s_ans ase::door_refusal_clauses $stw] [string match RAISED:* [deck_of $stw]]] \
  [list [list "the tran analysis (tran1) holds 'con servative' for Accuracy, which is no word the simulator can be given: choose a word for Accuracy"] 1]
check {N25 a stored text with a line end in it is quoted with the line end turned into a blank: the refusal stays one line} \
  [s_ans ase::door_refusal_clauses [bench n25 [list [tran "conser\nvative"]]]] \
  [list "the tran analysis (tran1) holds 'conser vative' for Accuracy, which is no word the simulator can be given: choose a word for Accuracy"]
# an executable that states the option, and a word it does not state
use [fake n_cap $ANS]
ase::sim_caps_clear
set stf [bench n10 [list [tran fast]]]
set e10 [deck_of $stf]
check {N10 a word the executable does not state is refused with the words it states} \
  [string match "RAISED:ase: the tran analysis (tran1) asks for accuracy=fast, and * states only conservative, moderate, liberal for that option: choose one of them for Accuracy; nothing was rendered" $e10] 1
# ---- the place that writes the line, and every reason for which no answer is believed ----
set fa2 [s_ans ase::sim_features $SIM]
check {N12 the place that writes the line checks the word itself: for a word the answer does not state, for any word under an answer that offers nothing and for a text that is no word it raises and names what it was given; the default writes nothing and a stated word in other capitals is written as it is stored} \
  [list [string match {RAISED:ase: the tran analysis holds 'fast' for Accuracy, and no answer of the simulator states that word for accuracy, so no line can be written for it} [s_ans ase::preset_lines $SIM {} [tran fast] $fa2]] \
        [string match {RAISED:ase: the tran analysis holds 'conservative' for Accuracy, and no answer*} [s_ans ase::preset_lines $SIM {} [tran conservative] {known 0 why noexe}]] \
        [string match {RAISED:ase: the tran analysis holds 'a b' for Accuracy, and no answer*} [s_ans ase::preset_lines $SIM {} [tran {a b}] $fa2]] \
        [s_ans ase::preset_lines $SIM {} [tran moderate] {known 0 why noexe}] \
        [dget [s_ans ase::preset_lines $SIM {} [tran Conservative] $fa2] pre]] \
  [list 1 1 1 {pre {} post {}} {{option accuracy=Conservative}}]
rename ase::preset_refusals ase::preset_refusals_kept_2333
proc ase::preset_refusals {args} { return {} }
set e13 [deck_of [bench n13 [list [tran fast]]]]
rename ase::preset_refusals {} ; rename ase::preset_refusals_kept_2333 ase::preset_refusals
check {N13 with the deck's own check taken away the writer's raise is the deck's refusal: no deck comes back, with the line or without it} \
  [expr {$e13 eq "RAISED:ase: the tran analysis holds 'fast' for Accuracy, and no answer of the simulator states that word for accuracy, so no line can be written for it; nothing was rendered"}] 1
# what a sentence quotes is clipped, the check uses the whole word
set wlong "[string repeat x 50]y"
use [fake n_long $ANS_LONG]
ase::sim_caps_clear
s_ans ase::sim_features $SIM
check {N14 a stored word is quoted at forty characters and an ellipsis, and the refusal still tells it from the stated word it begins like} \
  [s_ans ase::door_refusal_clauses [bench n14 [list [tran $wlong]]]] \
  [list "the tran analysis (tran1) asks for accuracy=[string repeat x 40]…, and [file join $scratch n_long] states only [string repeat x 40]…, moderate for that option: choose one of them for Accuracy"]
use [fake n_many $ANS_MANY]
ase::sim_caps_clear
s_ans ase::sim_features $SIM
check {N15 a list of stated words is quoted at its first eight and an ellipsis} \
  [s_ans ase::door_refusal_clauses [bench n15 [list [tran zz]]]] \
  [list "the tran analysis (tran1) asks for accuracy=zz, and [file join $scratch n_many] states only w1, w2, w3, w4, w5, w6, w7, w8, … for that option: choose one of them for Accuracy"]

# no simulator found: no entry, and no ngspice on the PATH
catch {ase::sim_clear}
set savedpath $::env(PATH)
set ebin [file join $scratch emptybin]
file mkdir $ebin
foreach t {sh cat timeout sleep env} {
  set pp [lindex [auto_execok $t] 0]
  if {$pp ne {}} { catch {file link -symbolic [file join $ebin $t] $pp} }
}
set ::env(PATH) $ebin
auto_reset
set nx [catch {
  set stx [bench n16 [list $OPROW [tran conservative]]]
  set rdx [ase::rundir $stx]
  file mkdir $rdx
  set nlx [spit [file join $rdx acc.spice] $NL]
  set bx [lsort [glob -nocomplain -tails -directory $rdx *]]
  set dcl [s_ans ase::door_refusal_clauses $stx]
  set rcx [catch {ase::run_deck $stx $nlx} errx]
  set ax [lsort [glob -nocomplain -tails -directory $rdx *]]
  set dkx [deck_of $stx]
  set edx [file join $scratch export_n16]
  set exx [s_ans ase::optexport $stx $edx [dict create netlist_text $NL]]
  set nfx [llength [glob -nocomplain -directory $edx *]]
  set stp [bench n17 [list $OPROW [tran]]]
  set plain16 [list [s_ans ase::door_refusal_clauses $stp] [acc_lines [deck_of $stp]] [string match *.control* [deck_of $stp]]]
} nxe]
set ::env(PATH) $savedpath
auto_reset
if {$nx} { error $nxe }
set NOEX "the tran analysis (tran1) asks for accuracy=conservative: No simulator program was found, so this is not offered. Choose one in Setup > Simulators…, or choose moderate for Accuracy"
check {N16 no simulator found: the door refuses in that reason's own sentence with both cures, Run raises that one sentence and the run folder holds what it held, the deck is not shown and the export writes no file} \
  [list $dcl [list $rcx $errx] [expr {$bx eq $ax}] $ax [expr {$dkx eq "RAISED:ase: $NOEX; nothing was rendered"}] [regexp {^RAISED:.*asks for accuracy=conservative: No simulator program was found} $exx] $nfx] \
  [list [list $NOEX] [list 1 "ase: $NOEX"] 1 acc.spice 1 1 0]
check {N17 a bench without a word is held by none of it there: no sentence at the door, its deck rendered, no line for the option} $plain16 {{} 0 1}
# the editor chosen as simulator
use [info nameofexecutable]
ase::sim_caps_clear
set edp [dget [s_ans ase::sim_features $SIM] exe]
check {N18 with the editor chosen as simulator the door says the editor's own sentence, not that no program was found} \
  [list [file tail $edp] [s_ans ase::door_refusal_clauses [bench n18 [list $OPROW [tran conservative]]]]] \
  [list [file tail [info nameofexecutable]] [list "the tran analysis (tran1) asks for accuracy=conservative: $edp is xschem itself, not a simulator, so it was not asked what it has and this is not offered with it. Point the entry at a simulator program in Setup > Simulators…, or choose moderate for Accuracy"]]
# no program to bound the question with
set fnc [fake n_nocap $ANS]
use $fnc
ase::sim_caps_clear
rename ::ase::cap_timeout_cmd ::ase::cap_timeout_cmd_2333
proc ::ase::cap_timeout_cmd {} { return {} }
set ncx [catch {
  set stc [bench n19 [list $OPROW [tran conservative]]]
  set dnc [s_ans ase::door_refusal_clauses $stc]
  set enc [deck_of $stc]
} ncxe]
rename ::ase::cap_timeout_cmd {} ; rename ::ase::cap_timeout_cmd_2333 ::ase::cap_timeout_cmd
if {$ncx} { error $ncxe }
set NOCAP "the tran analysis (tran1) asks for accuracy=conservative: $fnc cannot be asked what it has on this machine yet: there is no timeout program to end a question that gets no answer, so this is not offered for now. Install timeout (GNU coreutils), then open this form again to ask it, or choose moderate for Accuracy"
check {N19 with no program to bound the question the executable is not started, and the door and the deck refuse in that reason's sentence} \
  [list $dnc [expr {$enc eq "RAISED:ase: $NOCAP; nothing was rendered"}] [starts $fnc]] [list [list $NOCAP] 1 0]
# the program gives no answer in time
set fslow [fake n_slow $ANS {exec sleep 30}]
use $fslow
ase::sim_caps_clear
update
set sts [bench n20 [list $OPROW [tran conservative]]]
set rds [ase::rundir $sts]
file mkdir $rds
set nls [spit [file join $rds acc.spice] $NL]
set bs [lsort [glob -nocomplain -tails -directory $rds *]]
set s0 [starts $fslow]
set rcs [catch {ase::run_deck $sts $nls} errs]
set MOM "the tran analysis (tran1) asks for accuracy=conservative, and $fslow did not say what it has this time (no answer in time)"
check {N20 an executable that gives no answer in time: the door asks a second time by itself, once, then refuses in the moment's own words with one cure, to press Run again; nothing was written} \
  [list $rcs $errs [expr {[starts $fslow] - $s0}] [expr {$bs eq [lsort [glob -nocomplain -tails -directory $rds *]]}]] \
  [list 1 "ase: $MOM: press Run again" 2 1]
check {N21 the window's sentence for it sends nobody to a form: it ends with that nothing was written or started} \
  [s_ans ase::preflight_kept_why $errs run 0] "Not run: $MOM: press Run again. Nothing was written or started."
update
set s1 [starts $fslow]
check {N22 the deck's own refusal for it says to do it again, after two asks of its own} \
  [list [deck_of $sts] [expr {[starts $fslow] - $s1}]] [list "RAISED:ase: $MOM: do it again; nothing was rendered" 2]
update
# Export for Optimizer and a campaign's start (asked for in the same turn of
# the event loop, so the campaign reads what the export's two asks left)
set edm [file join $scratch export_n24]
set exm [s_ans ase::optexport $sts $edm [dict create netlist_text $NL]]
set cm $sts
dict set cm sweep [dict create enabled 1 axes [list [dict create kind temp values {27 50}]]]
set crm [lsearch -all -inline -index 0 [s_ans ase::campaign_refusals $SIM $cm] noanalysis]
check {N24 every door that is not Run says to do it again: Export for Optimizer, which writes no file, and a campaign's start} \
  [list $exm [llength [glob -nocomplain -directory $edm *]] $crm] \
  [list "RAISED:ase: $MOM: do it again" 0 [list [list noanalysis refuse "no point would run: $MOM: do it again" {}]]]
update
# late once, in time when asked again
set flate [fake n_late $ANS [late_once n_late]]
use $flate
ase::sim_caps_clear
update
set stl [bench n23 [list $OPROW [tran conservative]]]
set rdl [ase::rundir $stl]
file mkdir $rdl
set nll [spit [file join $rdl acc.spice] $NL]
set s0 [starts $flate]
set rcl [catch {ase::wait [ase::run_deck $stl $nll]} errl]
say "note: N23 the run on the stand-in (no simulator behind it) ended rc=$rcl [string range [lindex [split $errl "\n"] 0] 0 120]; deck files in its folder: [llength [glob -nocomplain -directory $rdl *_ase.spice]]"
check {N23 an executable that is late once and answers when asked again: two starts, the run's door holds nothing against the word, and the deck has it} \
  [list [expr {[starts $flate] - $s0}] [regexp {asks for accuracy=} $errl] [s_ans ase::door_refusal_clauses $stl] [ctl_lines [deck_of $stl]]] \
  [list 2 0 {} {op {option accuracy=conservative} {tran 1 200} {option accuracy=moderate}}]
use $NOEXE
ase::sim_caps_clear
# what a stock ngspice does with the line: it is why the run is refused
if {!$HASSTOCK} {
  say "skip: N11 -- no stock ngspice at $STOCK: what an ngspice without the option does with the line was not measured here"
} elseif {[exe_states_accuracy $STOCK]} {
  say "skip: N11 -- $STOCK states capability.accuracy, so it is no ngspice without the option: what such a one does with the line was not measured here"
} else {
  proc stock_points {tag optline} {
    set d [file join $::scratch stock_$tag.cir]
    spit $d "* stock $tag\nv1 in 0 dc 5 pulse(5 0 1 1 1 20 50)\nr1 in out 1k\nc1 out 0 1m\nd1 out mid dm\nr2 mid 0 470\nc2 mid 0 2m\n.model dm d(is=1n rs=10 cjo=100u)\n$optline\n.control\ntran 1 200\nprint length(time)\n.endc\n.end\n"
    set rc [catch {exec timeout -k 5 120 $::STOCK -b $d < /dev/null 2>@1} out]
    set n {}
    regexp -line {^length\(time\) = (\S+)} $out -> n
    return [list $rc $n [regexp -all -nocase accuracy $out]]
  }
  set s0 [stock_points plain {}]
  set s1 [stock_points cons {.option accuracy=conservative}]
  say "note: N11 the stock ngspice: without the line [lindex $s0 1] time points, with it [lindex $s1 1]"
  check {N11 the stock ngspice takes the line, ends with status 0, says not one word about it and gives the time points of a run without it: the result would be of another accuracy with no word} \
    [list [lindex $s0 0] [lindex $s1 0] [lindex $s1 2] [expr {[lindex $s0 1] ne {} && [lindex $s0 1] eq [lindex $s1 1]}]] {0 0 0 1}
}
} nerr]} { check {N0 section N ran to the end} "RAISED:$nerr" {} }

# ============================================================================
# SECTION T -- THE SAME OPTION ASKED FOR TWICE BY ONE BENCH
# ============================================================================
if {[catch {
use [fake t_cap $ANS]
ase::sim_caps_clear
s_ans ase::sim_features $SIM
set tw [bench t1 [list [tran conservative]] {{name accuracy value liberal}}]
check {T1 the transient's word and another word in the bench's options: the run is refused with one sentence that names both places} \
  [s_ans ase::door_refusal_clauses $tw] \
  [list "the tran analysis (tran1) asks for accuracy=conservative with its Accuracy, and the options of this bench ask for accuracy=liberal (Simulation > Options…): take one of the two away"]
check {T2 the same word in both places is no offence} \
  [s_ans ase::door_refusal_clauses [bench t2 [list [tran liberal]] {{name accuracy value liberal}}]] {}
check {T3 a transient left at moderate beside such a row is no offence: ASE-L writes one word, the row's} \
  [list [s_ans ase::door_refusal_clauses [bench t3 [list [tran]] {{name accuracy value liberal}}]] \
        [regexp -all -line {^\.options accuracy=liberal$} [deck_of [bench t3 [list [tran]] {{name accuracy value liberal}}]]]] {{} 1}
check {T4 a row of the options that is for another analysis alone is not held against the transient} \
  [s_ans ase::door_refusal_clauses [bench t4 [list [tran conservative]] {{name accuracy value liberal analysis ac}}]] {}
check {T6 the transient's word and another word on a line of its own verbatim block: refused with one sentence that names both} \
  [s_ans ase::door_refusal_clauses [bench t6 [list [dict replace [tran conservative] x {{option accuracy=liberal}}]]]] \
  [list "the tran analysis (tran1) asks for accuracy=conservative with its Accuracy, and a line of its own verbatim block asks for accuracy=liberal: take one of the two away"]
check {T7 the same word on such a line in other letters, a line about another option, and such a line beside a transient left at moderate are no offence} \
  [list [s_ans ase::door_refusal_clauses [bench t7a [list [dict replace [tran liberal] x {{OPTION Accuracy = Liberal}}]]]] \
        [s_ans ase::door_refusal_clauses [bench t7b [list [dict replace [tran liberal] x {{option reltol=1e-4}}]]]] \
        [s_ans ase::door_refusal_clauses [bench t7c [list [dict replace [tran] x {{option accuracy=liberal}}]]]]] {{} {} {}}
check {T5 the form of Simulation > Options does not list the option: its catalogue has no such row} \
  [s_ans ase::sim_option_entry $SIM accuracy] {}
} terr]} { check {T0 section T ran to the end} "RAISED:$terr" {} }

# ============================================================================
# SECTION Q -- THE EXECUTABLE IS ASKED ONCE, AND NOT AT ALL WITHOUT A WORD
# ============================================================================
if {[catch {
set fq [fake q_cap $ANS]
use $fq
ase::sim_caps_clear
set plain [bench q1 [list $OPROW $ACROW [tran]]]
deck_of $plain
s_ans ase::door_refusal_clauses $plain
s_ans ase::analysis_emit_check $SIM [tran] $plain 2
check {Q1 a bench with no word: its deck, its door and its check start no program} [starts $fq] 0
set word [bench q2 [list $OPROW [tran liberal]]]
s_ans ase::analysis_emit_check $SIM [tran liberal] $word 1
s_ans ase::door_refusal_clauses $word
s_ans ase::ui::form_is_absent $SIM tran accuracy liberal
check {Q2 the check of a row, the door's clauses and the question whether a word is stored read what is kept: with a word and nothing asked yet they start nothing, and hold nothing against the row} \
  [list [starts $fq] [s_ans ase::door_refusal_clauses $word]] {0 {}}
deck_of $word
check {Q3 the deck of a bench with a word asks the executable, once} [starts $fq] 1
deck_of $word ; deck_of $word
s_ans ase::preset_answer_run $SIM $word
check {Q4 and never again while its file is the same: three more decks and a run's door start nothing} [starts $fq] 1
} qerr]} { check {Q0 section Q ran to the end} "RAISED:$qerr" {} }

# ============================================================================
# SECTION O -- THE STATES OF BEFORE
# ============================================================================
if {[catch {
set fq [fake o_cap $ANS]
use $fq
ase::sim_caps_clear
set C [test_corpus_files $repo *.state]
test_corpus_note $C "the committed .state corpus"
set nfiles 0 ; set nrows 0 ; set withkey {} ; set gained {} ; set withline {}
foreach f [dict get $C files] {
  if {[file pathtype $f] ne {absolute}} { set f [file join $repo $f] }
  if {![file isfile $f]} { continue }
  if {[catch {ase::state_load $f} st]} { continue }
  incr nfiles
  set had 0
  foreach r [ase::state_get $st analyses] {
    incr nrows
    if {[dict exists $r accuracy]} { set had 1 }
  }
  if {$had} { lappend withkey [file tail $f] }
  ## what a save of the loaded state writes names the option only where the file did
  if {[regexp -all accuracy [ase::state_serialize $st]] != [regexp -all accuracy [slurp $f]]} { lappend gained [file tail $f] }
  if {[llength [s_ans ase::preset_rows $SIM $st]]} { lappend withline [file tail $f] }
}
say "note: O1 read $nfiles state files with $nrows analysis rows"
check {O1 the states of before were read: at least one file, at least one row} \
  [list [expr {$nfiles > 0}] [expr {$nrows > 0}]] {1 1}
check {O2 none of them holds the key, none asks a run's door for the executable, a save of none of them gains the word, and reading them all started no program} \
  [list $withkey $withline $gained [starts $fq]] {{} {} {} 0}
} oerr]} { check {O0 section O ran to the end} "RAISED:$oerr" {} }

# ============================================================================
# SECTION P -- THAT IT ACTS: REAL RUNS
# ============================================================================
# the blocks of a rawfile, each `{plotname points bytes-without-the-date-line}`
proc raw_blocks {path} {
  set d [slurp $path]
  set at {}
  set i 0
  while {[set j [string first "Title: " $d $i]] >= 0} { lappend at $j ; set i [expr {$j + 7}] }
  set out {}
  for {set k 0} {$k < [llength $at]} {incr k} {
    set a [lindex $at $k]
    set b [expr {$k + 1 < [llength $at] ? [lindex $at [expr {$k + 1}]] - 1 : [string length $d] - 1}]
    set blk [string range $d $a $b]
    set pn {} ; set np {}
    regexp {Plotname: ([^\n]*)\n} $blk -> pn
    regexp {No\. Points:\s*([0-9]+)} $blk -> np
    regsub {Date: [^\n]*\n} $blk {} blk
    lappend out [list $pn $np $blk]
  }
  return $out
}
proc block_of {blocks name} {
  foreach b $blocks { if {[string match $name* [lindex $b 0]]} { return $b } }
  return {}
}
proc real_run {tag rows {opts {}} {nl {}}} {
  if {$nl eq {}} { set nl $::NL }
  set st [bench $tag $rows $opts]
  set rd [ase::rundir $st]
  file mkdir $rd
  set nlf [spit [file join $rd acc.spice] $nl]
  set rc NORUN
  if {[catch {set rc [ase::wait [ase::run_deck $st $nlf]]} e]} { set rc "RAISED:[lindex [split $e "\n"] 0]" }
  set log {}
  foreach f [glob -nocomplain -directory $rd *_ase.log] { append log [slurp $f] }
  set raw [lindex [glob -nocomplain -directory $rd *.raw] 0]
  set blocks {}
  if {$raw ne {}} { set blocks [raw_blocks $raw] }
  return [dict create rc $rc notes [regexp -all -inline -line {^Note: accuracy=[^\n]*$} $log] blocks $blocks]
}
if {$ACCEXE eq {}} {
  say "skip: P1..P10 -- no ngspice that states capability.accuracy at a level of 1 or more (looked at: [join $CANDS {, }]): the real runs with the option were not made"
} else {
if {[catch {
use $ACCEXE
ase::sim_caps_clear
# a moment's refusal (a loaded machine) is not the executable's answer: asked again, with a bound
for {set i 0} {$i < 5} {incr i} {
  set fa [s_ans ase::sim_features $SIM]
  if {[dget $fa known] eq {1}} { break }
  say "note: P the executable did not answer at try [expr {$i + 1}] ([dget $fa why]); asked again"
  update ; after 300
}
set RC [real_run p_cons [list $OPROW $ACROW [tran conservative]]]
set RM [real_run p_mod  [list $OPROW $ACROW [tran moderate]]]
set RN [real_run p_none [list $OPROW $ACROW [tran]]]
set RL [real_run p_lib  [list $OPROW $ACROW [tran liberal]]]
proc np {r} { return [lindex [block_of [dict get $r blocks] {Transient Analysis}] 1] }
say "note: P1 time points on $ACCEXE (a figure of that build, held by no row): conservative [np $RC], moderate [np $RM], no word [np $RN], liberal [np $RL]"
check {P1 the four runs end well} [list [dict get $RC rc] [dict get $RM rc] [dict get $RN rc] [dict get $RL rc]] {0 0 0 0}
check {P2 the simulator's own line names the word in the run's log for conservative and for liberal, and there is none for moderate and for no word} \
  [list [regexp {^Note: accuracy=conservative\M} [lindex [dict get $RC notes] 0]] \
        [regexp {^Note: accuracy=liberal\M} [lindex [dict get $RL notes] 0]] \
        [dict get $RM notes] [dict get $RN notes]] {1 1 {} {}}
check {P3 the transient differs as the table says: conservative has more time points than moderate, liberal fewer, and moderate has those of a run with no word} \
  [list [expr {[np $RC] ne {} && [np $RM] ne {} && [np $RL] ne {}}] [expr {[np $RC] > [np $RM]}] \
        [expr {[np $RM] > [np $RL]}] [expr {[np $RM] eq [np $RN]}]] {1 1 1 1}
proc same_block {a b name} {
  set x [block_of [dict get $a blocks] $name] ; set y [block_of [dict get $b blocks] $name]
  return [expr {$x ne {} && [lindex $x 2] eq [lindex $y 2]}]
}
check {P4 the operating point and the AC analysis of the same run are not touched: their blocks of the result are the same bytes with conservative, with liberal and with no word} \
  [list [same_block $RC $RN {Operating Point}] [same_block $RL $RN {Operating Point}] \
        [same_block $RC $RN {AC Analysis}] [same_block $RL $RN {AC Analysis}]] {1 1 1 1}
set R2 [real_run p_two [list [tran conservative] [dict replace [tran liberal] stop 100]]]
check {P5 two transients with two words in one bench: one run, and each ran with its own word, in order} \
  [list [dict get $R2 rc] [llength [dict get $R2 notes]] \
        [string match {Note: accuracy=conservative:*} [lindex [dict get $R2 notes] 0]] \
        [string match {Note: accuracy=liberal:*} [lindex [dict get $R2 notes] 1]]] {0 2 1 1}
set RS [real_run p_sch [list [tran conservative]] {} [string map [list ".end\n" ".option accuracy=liberal\n.end\n"] $NL]]
set RS0 [real_run p_sch0 [list [tran]] {} [string map [list ".end\n" ".option accuracy=liberal\n.end\n"] $NL]]
check {P6 beside a line of the schematic that says liberal: the form's conservative holds for its transient, and a transient left at moderate runs as the schematic's line says} \
  [list [string match {Note: accuracy=conservative:*} [lindex [dict get $RS notes] 0]] [expr {[np $RS] eq [np $RC]}] \
        [string match {Note: accuracy=liberal:*} [lindex [dict get $RS0 notes] 0]] [expr {[np $RS0] eq [np $RL]}]] {1 1 1 1}
set RO [real_run p_ord [list [tran conservative] [dict replace [tran] stop 100]] {} [nl_with {.option accuracy=liberal}]]
check {P7 and in one run: after the transient that ran with the form's conservative, the next one, left at moderate, runs as the schematic's line says} \
  [list [dict get $RO rc] [llength [dict get $RO notes]] \
        [string match {Note: accuracy=conservative:*} [lindex [dict get $RO notes] 0]] \
        [string match {Note: accuracy=liberal:*} [lindex [dict get $RO notes] 1]]] {0 2 1 1}
# ---- the exact put-back, where the build can be asked for the word in force
set PLVL [s_ans ase::feature_level [s_ans ase::sim_features $SIM] capability.accuracy]
if {[lsearch -exact {0 1} $PLVL] >= 0} {
  say "skip: P8..P10 -- $ACCEXE states capability.accuracy at level $PLVL, so it cannot be asked for the word in force: the runs with the kept word were not made"
} else {
  # the transients of a run, in order
  proc tran_blocks {r} {
    set out {}
    foreach b [dict get $r blocks] { if {[string match {Transient Analysis*} [lindex $b 0]]} { lappend out [lindex $b 2] } }
    return $out
  }
  # three forms of the netlist's own word that the reading of the deck's cards
  # does not take: a file the netlist includes, a command block of the
  # netlist, the word in double quotes
  set incf [spit [file join $scratch accinc.inc] ".option accuracy=liberal\n"]
  set forms [list inc [list ".include $incf"] ctl [list .control {option accuracy=liberal} .endc] quo [list {.option accuracy="liberal"}]]
  set RZ [real_run p_x_none [list [tran] [dict replace [tran] stop 100]]]
  set pacts {} ; set psame {} ; set pdiff {} ; set pok {}
  foreach {tag fl} $forms {
    set nlx [nl_with {*}$fl]
    # X: the first transient has the form's word; Y: the same bench with no word
    set RX [real_run p_x_$tag [list [tran conservative] [dict replace [tran] stop 100]] {} $nlx]
    set RY [real_run p_y_$tag [list [tran] [dict replace [tran] stop 100]] {} $nlx]
    set bx [tran_blocks $RX] ; set by [tran_blocks $RY] ; set bz [tran_blocks $RZ]
    lappend pok [list [dict get $RX rc] [dict get $RY rc] [llength $bx] [llength $by]]
    # the netlist's word acts on a transient left alone (else equal runs say nothing)
    lappend pacts [expr {[llength $by] == 2 && [lindex $by 1] ne [lindex $bz 1]}]
    # the form's word acted on the first transient
    lappend pdiff [expr {[llength $bx] == 2 && [lindex $bx 0] ne [lindex $by 0]}]
    # and the transient behind it is, byte for byte, the one of the bench with no word
    lappend psame [expr {[llength $bx] == 2 && [llength $by] == 2 && [lindex $bx 1] eq [lindex $by 1]}]
  }
  check {P8 three benches whose netlist gives the option its word where the deck's cards are not read for it (an included file, a command block, double quotes), each run with and without a word on the first of two transients: every run ends well with two transients} \
    $pok {{0 0 2 2} {0 0 2 2} {0 0 2 2}}
  check {P9 in each the netlist's word acts on a transient left alone, and the form's word acted on the first transient} \
    [list $pacts $pdiff] {{1 1 1} {1 1 1}}
  check {P10 and the transient behind the one with the form's word is, byte for byte, that of the bench with no word: the netlist's own word holds again} \
    $psame {1 1 1}
}
} perr]} { check {P0 section P ran to the end} "RAISED:$perr" {} }
}

# ============================================================================
# SECTION U -- THE FORM, THE ANALYSES LIST AND THE TAB `Global` (a display)
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: U1..U31 -- no display on this arm: the transient form, the Analyses list and the tab `Global` are not made (what a row offers is section F, what is stored section S)"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
set sch_text "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
file mkdir [file join $scratch aselib acc_ui schematic]
spit [file join $scratch aselib acc_ui schematic acc_ui.sch] $sch_text
spit [file join $scratch library.defs] "DEFINE aselib [file join $scratch aselib]\n"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set uf [fake u_cap $ANS]
use $uf
ase::sim_caps_clear
ase::opt_defaults_forget
library_new_view aselib acc_ui ngspice_state1 ngspice_state1
set ukey [ase::session_key aselib acc_ui ngspice_state1]
check_true {U1 the fixture bench opens} [ase::open_state aselib acc_ui ngspice_state1]
settle
set top [ase::ui::window_for $ukey]
set W $top.chana
set F $W.form
proc set_rows {rows} {
  set st [ase::session_state $::ukey]
  dict set st analyses $rows
  ase::session_update $::ukey $st
  ase::ui::populate $::ukey
  settle
}
proc tran_row {} {
  foreach r [ase::state_get [ase::session_state $::ukey] analyses] {
    if {[ase::state_get $r type] eq {tran}} { return $r }
  }
  return {}
}
proc open_tran {} {
  catch {destroy $::W}
  ase::ui::choose_analyses $::ukey tran
  settle
}
proc radio_states {} {
  set out {}
  foreach c [winfo children $::F.accuracy] { lappend out [$c cget -text] [$c cget -state] }
  return $out
}
proc ana_line {} {
  set tv $::top.body.ana.tv
  foreach it [$tv children {}] {
    if {[lindex [$tv item $it -values] 1] eq {tran}} { return [lindex [$tv item $it -values] 3] }
  }
  return NOROW
}
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
set before_txt [ase::state_serialize [ase::session_state $ukey]]
set s0 [starts $uf]
open_tran
check {U2 the transient form has the row Accuracy: three buttons, all to be pressed, moderate chosen for a row stored with no word} \
  [list [winfo exists $F.accuracy] [$F.laccuracy cget -text] [radio_states] [ase::ui::form_get $ukey accuracy]] \
  {1 Accuracy: {conservative normal moderate normal liberal normal} moderate}
check {U3 the opening asked the executable once} [expr {[starts $uf] - $s0}] 1
set tipt [ase::ui::chana_choice_tip_text $ukey tran accuracy]
check {U4 the tool-tip says what the row is and that Spectre calls it errpreset, the three words and the default as the executable states them, and the executable's own two sentences as it prints them} \
  [list [string match {Accuracy (what Spectre calls errpreset): one of conservative, moderate, liberal for this analysis. moderate is the simulator without the option, and nothing is written for it.*} $tipt] \
        [expr {[string first "$uf states for reltol: a transient under accuracy=liberal runs 10 times the value, up to 0.01, and under accuracy=conservative a tenth of it." $tipt] > 0}] \
        [expr {[string first "$uf states for method: a transient under accuracy=conservative runs gear unless a method is given." $tipt] > 0}] \
        [expr {[string first {It holds for this analysis over a .option accuracy=… line among the netlist's own cards; with moderate chosen here such a line holds.} $tipt] > 0}] \
        [regexp {line of the schematic} $tipt] \
        [expr {[string first {A line in an included file or in a command block is not read for that.} $tipt] > 0}]] {1 1 1 1 0 1}
check {U4b an executable that states no sentence for the option itself: the tool-tip says nothing in its place} \
  [regexp {states for accuracy:} $tipt] 0
check {U5 the tool-tip is bound to the row's label and to each button} \
  [list [expr {[bind $F.laccuracy <Motion>] ne {}}] [expr {[bind $F.accuracy.conservative <Motion>] ne {}}] \
        [expr {[bind $F.accuracy.moderate <Motion>] ne {}}]] {1 1 1}
$W.btns.proceed invoke
settle
check {U6 OK with moderate left as it was writes nothing: the state is, byte for byte, what it was, and the Analyses list shows the line it showed} \
  [list [expr {[ase::state_serialize [ase::session_state $ukey]] eq $before_txt}] [ana_line]] {1 {tran 1n 10u}}
open_tran
$F.accuracy.conservative invoke
$W.btns.proceed invoke
settle
check {U7 conservative chosen and OK: the word is stored with the transient's row, and the Analyses list shows it behind the transient's line} \
  [list [dget [tran_row] accuracy] [ana_line] [winfo exists $W]] {conservative {tran 1n 10u  + accuracy=conservative} 0}
set s1 [starts $uf]
open_tran
check {U8 the form opened again shows the stored word, and the second opening started no program} \
  [list [ase::ui::form_get $ukey accuracy] [expr {[starts $uf] - $s1}]] {conservative 0}
$W.types.ac invoke ; settle
$W.types.tran invoke ; settle
$F.advbtn invoke ; settle
check {U9 a click on another analysis and back, and on Advanced, build the form again and start no program; the word is still shown} \
  [list [ase::ui::form_get $ukey accuracy] [expr {[starts $uf] - $s1}]] {conservative 0}
$F.accuracy.moderate invoke
$W.btns.proceed invoke
settle
check {U10 moderate chosen again and OK: the key is gone, the state is byte for byte the one of before the word, and the list shows no word} \
  [list [dict exists [tran_row] accuracy] [expr {[ase::state_serialize [ase::session_state $ukey]] eq $before_txt}] [ana_line]] \
  {0 1 {tran 1n 10u}}

## the tab `Global` of Simulation > Options
proc global_tips {} {
  catch {destroy $::top.simopt}
  $::top.mb.sim invoke "Options…"
  settle
  set a [ase::ui::gopt_tip_text $::ukey reltol]
  set b [ase::ui::gopt_tip_text $::ukey method]
  set c [ase::ui::gopt_tip_text $::ukey abstol]
  set v [list [$::top.simopt.gl.e_reltol get] [$::top.simopt.gl.e_method get]]
  catch {destroy $::top.simopt}
  update
  return [list $a $b $c $v]
}
lassign [global_tips] g_r0 g_m0 g_a0 g_v0
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u accuracy conservative}]
lassign [global_tips] g_r1 g_m1 g_a1 g_v1
set SAY_R "\nThe tran analysis tran1 of this bench runs with accuracy=conservative (Analyses > Choose\u2026). $uf states for reltol: a transient under accuracy=liberal runs 10 times the value, up to 0.01, and under accuracy=conservative a tenth of it."
set SAY_M "\nThe tran analysis tran1 of this bench runs with accuracy=conservative (Analyses > Choose\u2026). $uf states for method: a transient under accuracy=conservative runs gear unless a method is given."
check {U11 with conservative chosen for the enabled transient the tips of reltol and method hold the executable's own sentence about it, once, and name the analysis and where it was chosen} \
  [list [regexp -all [string map {( \\( ) \\) . \\.} [string trim $SAY_R]] $g_r1] \
        [regexp -all [string map {( \\( ) \\) . \\.} [string trim $SAY_M]] $g_m1]] {1 1}
check {U12 nothing else of the tab moved: with that sentence taken out the two tips are the ones of before, the tip of another option is the one of before, and the fields show what they showed} \
  [list [expr {[string map [list $SAY_R {}] $g_r1] eq $g_r0}] [expr {[string map [list $SAY_M {}] $g_m1] eq $g_m0}] \
        [expr {$g_a1 eq $g_a0}] [expr {$g_v1 eq $g_v0}]] {1 1 1 1}
set_rows [list {type op enabled 1} {type tran enabled 0 step 1n stop 10u accuracy conservative}]
lassign [global_tips] g_r2 g_m2 g_a2 g_v2
check {U13 with that transient switched off the two tips are the ones of before} [list [expr {$g_r2 eq $g_r0}] [expr {$g_m2 eq $g_m0}]] {1 1}

## an executable that states other words
set uo [fake u_other $ANS_OTHER]
use $uo
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
open_tran
check {U14 an executable that states other words and another default: the form offers its words and starts with its default} \
  [list [radio_states] [ase::ui::form_get $ukey accuracy]] {{strict normal usual normal loose normal} usual}
$W.btns.proceed invoke
settle
check {U15 and OK with its default left as it was stores no word} [dict exists [tran_row] accuracy] 0

## not offered: an executable without the switch
set un [fake u_noswitch]
use $un
ase::sim_caps_clear
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
set before_txt [ase::state_serialize [ase::session_state $ukey]]
set sn0 [starts $un]
open_tran
set whyline [s_ans ase::feature_why_not [ase::ui::chana_features $ukey] capability.accuracy]
check {U16 with an executable that gives no answer the row is there, greyed, and shows moderate} \
  [list [radio_states] [ase::ui::form_get $ukey accuracy]] {{conservative disabled moderate disabled liberal disabled} moderate}
## (asked for by `winfo exists` first: a row fails, it does not raise)
set uw $F.whyaccuracy
set uwe [winfo exists $uw]
check {U17 the line under the row says why: the row's name and the one sentence of ase::feature_why_not as it comes, wrapped, inside the form's width} \
  [list $uwe [expr {$uwe && [$uw cget -text] eq "Accuracy: $whyline"}] \
        [string match "$un gives no readable answer when asked what it has*Setup > Simulators*" $whyline] \
        [expr {$uwe && [$uw cget -wraplength] > 0}] \
        [expr {$uwe && [winfo rootx $uw] + [winfo width $uw] <= [winfo rootx $W] + [winfo width $W]}]] {1 1 1 1 1}
check {U18 the tool-tip of the greyed row says the same sentence} \
  [expr {[string first "Accuracy: $whyline" [ase::ui::chana_choice_tip_text $ukey tran accuracy]] > 0}] 1
set b $W.btns.proceed
say "note: U19 the screen is [winfo screenwidth .]x[winfo screenheight .]; OK is at [winfo rootx $b],[winfo rooty $b], [winfo width $b]x[winfo height $b]; the form is [winfo width $W]x[winfo height $W]"
check {U19 with the line under the row the form's buttons are on the screen whole} \
  [list [expr {[winfo rooty $b] >= 0 && [winfo rooty $b] + [winfo height $b] <= [winfo screenheight .]}] \
        [expr {[winfo rootx $W.btns.cancel] + [winfo width $W.btns.cancel] <= [winfo screenwidth .]}]] {1 1}
$F.accuracy.conservative invoke
settle
check {U20 a greyed button cannot be pressed: the word stays moderate, and OK stores nothing} \
  [list [ase::ui::form_get $ukey accuracy] [catch {$W.btns.proceed invoke}] \
        [expr {[ase::state_serialize [ase::session_state $ukey]] eq $before_txt}]] {moderate 0 1}
settle
check {U21 the opening asked that executable once, and a second opening asks nothing} \
  [list [expr {[starts $un] - $sn0}] [expr {[open_tran] eq {} ? [starts $un] - $sn0 : -1}]] {1 1}
catch {destroy $W}

## a state that asks for conservative, with an executable that does not have it
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u accuracy conservative}]
set with_txt [ase::state_serialize [ase::session_state $ukey]]
open_tran
check {U22 the form shows the stored word, greyed and chosen; moderate, the cure the run's door names, is the one button that can be pressed; the state is not changed by the opening; the list shows the word} \
  [list [radio_states] [ase::ui::form_get $ukey accuracy] [expr {[ase::state_serialize [ase::session_state $ukey]] eq $with_txt}] [ana_line]] \
  {{conservative disabled moderate normal liberal disabled} conservative 1 {tran 1n 10u  + accuracy=conservative}}
$W.btns.proceed invoke
settle
check {U23 OK with the word left is refused in the form, in the door's own sentence, and the form stays} \
  [list [winfo exists $W] [string match "This tran analysis (tran1) asks for accuracy=conservative: $un gives no readable answer when asked what it has*, or choose moderate for Accuracy." [expr {[winfo exists $W.status] ? [$W.status cget -text] : {NO STATUS LINE}}]] \
        [expr {[ase::state_serialize [ase::session_state $ukey]] eq $with_txt}]] {1 1 1}
## (asked for first: where OK was not refused the form is gone, and the row
## below fails, it does not raise)
if {[winfo exists $F.accuracy.moderate]} { $F.accuracy.moderate invoke }
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U24 the cure followed: moderate pressed and OK, the word is gone from the row, the form closed, the list shows no word, and the bench has no offence left} \
  [list [dict exists [tran_row] accuracy] [winfo exists $W] [ana_line] [s_ans ase::door_refusal_clauses [ase::session_state $ukey]]] \
  {0 0 {tran 1n 10u} {}}

## asked once per opening where the answer is NOT kept (a stand-in that never
## answers in time: every further ask would be one more start)
set usl [fake u_slow $ANS {exec sleep 30}]
use $usl
ase::sim_caps_clear
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
settle
set q0 [starts $usl]
open_tran
set q1 [expr {[starts $usl] - $q0}]
set qgrey [radio_states]
$F.advbtn invoke ; settle
$F.advbtn invoke ; settle
$W.types.ac invoke ; settle
$W.types.tran invoke ; settle
for {set i 0} {$i < 5} {incr i} { ase::ui::chana_choice_tip_text $ukey tran accuracy ; settle 2 }
for {set i 0} {$i < 3} {incr i} { ase::ui::populate $ukey ; settle 2 }
$W.btns.proceed invoke
settle
check {U26 an executable whose answer is not kept: the opening is one start; Advanced twice, another analysis and back, five tool tips, three fillings of the Analyses list and OK are none; the row is greyed for now and OK is accepted} \
  [list $q1 [expr {[starts $usl] - $q0}] $qgrey [winfo exists $W]] \
  {1 1 {conservative disabled moderate disabled liberal disabled} 0}

## an executable that states the option at level 2
set u2 [fake u_lvl2 $ANS_LVL2]
use $u2
ase::sim_caps_clear
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
open_tran
set l2 [radio_states]
$F.accuracy.liberal invoke
$W.btns.proceed invoke
settle
check {U27 an executable that states capability.accuracy=2: the row is live, a word is stored, and the deck of the bench has it} \
  [list $l2 [dget [tran_row] accuracy] [lindex [ctl_lines [deck_of [ase::session_state $ukey]]] 1]] \
  {{conservative normal moderate normal liberal normal} liberal {option accuracy=liberal}}
## the tool tip with such an executable, and with one that also states a
## sentence for the option itself
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
open_tran
set tip2 [expr {[winfo exists $W] ? [ase::ui::chana_choice_tip_text $ukey tran accuracy] : {NO FORM}}]
if {[winfo exists $W.btns.cancel]} { $W.btns.cancel invoke }
settle
check {U30 with an executable that can be asked for the word in force the tool-tip says that the word in force is put back and the netlist's own word holds wherever it is given, and nothing about a line among the cards} \
  [list [expr {[string first {and the word that was in force is put back after it. With moderate chosen here the netlist's own word holds, wherever the netlist gives it.} $tip2] > 0}] \
        [regexp {among the netlist's own cards} $tip2] [regexp {states for accuracy:} $tip2]] {1 0 0}
set u3 [fake u_rule $ANS_RULE]
use $u3
ase::sim_caps_clear
open_tran
set tip3 [expr {[winfo exists $W] ? [ase::ui::chana_choice_tip_text $ukey tran accuracy] : {NO FORM}}]
if {[winfo exists $W.btns.cancel]} { $W.btns.cancel invoke }
settle
check {U31 an executable that states a sentence for the option itself: the tool-tip quotes it as it is printed, behind the two of reltol and method} \
  [list [expr {[string first "$u3 states for accuracy: $ACCRULE." $tip3] > [string first "$u3 states for method:" $tip3]}] \
        [expr {[string first "$u3 states for method:" $tip3] > [string first "$u3 states for reltol:" $tip3]}] \
        [expr {[string first "$u3 states for reltol:" $tip3] > 0}]] {1 1 1}

## no simulator found: a stored word is shown, and OK is refused
catch {ase::sim_clear}
set savedpath $::env(PATH)
set ::env(PATH) [file join $scratch emptybin]
auto_reset
set ux [catch {
  set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u accuracy conservative}]
  open_tran
  set ne_radio [radio_states]
  set ne_why [expr {[winfo exists $F.whyaccuracy] ? [$F.whyaccuracy cget -text] : {NO LINE}}]
  $W.btns.proceed invoke
  settle
  set ne_up [winfo exists $W]
  set ne_status [expr {[winfo exists $W.status] ? [$W.status cget -text] : {NO STATUS LINE}}]
  ## (a form that is gone is a row that fails, not a raise)
  if {[winfo exists $F.accuracy.moderate]} { $F.accuracy.moderate invoke }
  if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
  settle
  set ne_after [list [winfo exists $W] [dict exists [tran_row] accuracy]]
} uxe]
set ::env(PATH) $savedpath
auto_reset
if {$ux} { error $uxe }
check {U28 no simulator found and a stored word: the form shows it greyed with moderate to be pressed and says that no program was found; OK is refused in the door's sentence and the form stays} \
  [list $ne_radio $ne_why $ne_up $ne_status] \
  [list {conservative disabled moderate normal liberal disabled} \
        "Accuracy: No simulator program was found, so this is not offered. Choose one in Setup > Simulators…." 1 \
        "This tran analysis (tran1) asks for accuracy=conservative: No simulator program was found, so this is not offered. Choose one in Setup > Simulators…, or choose moderate for Accuracy."]
check {U29 the second cure followed there: moderate and OK, the form closes and the word is gone} $ne_after {0 0}
check {U25 no gesture of this section raised a background error} $::bgerrs {}
catch {interp bgerror {} $oldbg}
catch {ase::ui::close $ukey}
catch {ase::sim_clear}
update
} uerr]} { check {U0 section U ran to the end} "RAISED:$uerr" {} }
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
