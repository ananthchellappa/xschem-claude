## test_opa_process_corner_2337.tcl -- the OP Analyzer in a corner in which the
## PDK draws its PROCESS terms at random (sky130's mc): the row sigma(dVGS) has
## no figure there and says why, a search for it is refused with one sentence,
## the two commands answer the same, and the window says that the device's own
## rows are one random draw (issue 2337).
##
##   tests/headless/run_suites.sh [--nogui|--logdir] test_opa_process_corner_2337
##
## Band T reads model text and needs nothing. Band S needs a real ngspice,
## `stdbuf`, `mkfifo` and the sky130 models of this tree, and runs once per
## simulator it finds (the one ASE-L would run, the stock one in /usr/bin when
## that is another program, and the one OPA_TEST_NGSPICE names). Band W needs a
## display. Where one of those is missing each row prints a `skip:` line that
## names it.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc skip {name why} { puts "skip: $name -- $why" }
proc relerr {a b} {
  if {![string is double -strict $a] || ![string is double -strict $b] || $b == 0} { return 1e9 }
  return [expr {abs($a - $b) / abs($b)}]
}
## Are all of these figures there? (a row that reads a distance asks this
## first, as a term of its own)
proc there {args} {
  foreach a $args { if {![string is double -strict $a]} { return 0 } }
  return 1
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch opa_process_corner_2337]
if {[info commands ::opa::new] eq {}} {
  source [file join $repo src opserver.tcl]
  source [file join $repo src opa.tcl]
}
set ::opa::solve_timeout_ms 60000
set ::opa::cache_root [file join $scratch saved_decks]

## ------------------------------------------------------------ the fixtures
set C [file join $repo sky130A models libs.tech combined]
set LIB [file join $C sky130.lib.spice]
set NFET [file join $C continuous models_fet sky130_fd_pr__nfet_01v8.spice]
set PFET [file join $C continuous models_fet sky130_fd_pr__pfet_01v8.spice]
## A model library that reads only what the two MOS models of this suite need.
## `secs` is a list of {section, what it sets the switch of the mismatch terms
## to, what it sets the switch of the process terms to}.
proc write_lib {path secs} {
  global C NFET PFET
  set f [open $path w]
  foreach {sec mm pr} $secs {
    puts $f ".lib $sec"
    foreach p [list MC_MM_SWITCH=$mm MC_PR_SWITCH=$pr corner_factor=1 process_mc_factor=1 mismatch_factor=1] { puts $f ".param $p" }
    foreach inc [list continuous/parameters_fet_tt.spice continuous/parameters_res_nom.spice \
                     continuous/parameters_cap_nom.spice continuous/models_global.spice] {
      puts $f ".include [file join $C $inc]"
    }
    puts $f ".include $NFET"
    puts $f ".include $PFET"
    puts $f ".include [file join $C corners tt.spice]"
    puts $f ".endl"
  }
  close $f
}
set have_text [expr {[file exists $NFET] && [file exists $PFET] && [file exists $LIB]}]
set tiny [file join $scratch fets.lib.spice]
set allpr [file join $scratch all_process.lib.spice]
set order [file join $scratch order.lib.spice]
set odd [file join $scratch odd.lib.spice]
if {$have_text} {
  write_lib $tiny {tt 0 0 mc 0 1 tt_mm 1 0 both 1 1}
  ## every corner draws the process terms
  write_lib $allpr {mc 0 1 mc2 0 1}
  ## the first other corner draws the mismatch, the next one the process
  ## terms, the last one nothing
  write_lib $order {mc 0 1 hot_mm 1 0 mc2 0 1 plain 0 0}
  ## the process switch given by a name in braces
  write_lib $odd {mc 0 {{sw_on}} tt 0 0}
}
set initfile [file join $scratch spiceinit]
set f [open $initfile w]; puts $f "set num_threads=2"; close $f

set FMT "@spiceprefix@name @pinlist sky130_fd_pr__@model L=@L W=@W\n+ nf=@nf ad=@ad as=@as pd=@pd ps=@ps\n+ nrd=@nrd nrs=@nrs sa=@sa sb=@sb sd=@sd \n+ mult=@mult m=@mult"
set PROPS [dict create \
  ad {"expr('int((@nf + 1)/2) * @W / @nf * 0.29')"} as {"expr('int((@nf + 2)/2) * @W / @nf * 0.29')"} \
  pd {"expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"} ps {"expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"} \
  nrd {"expr('0.29 / @W ')"} nrs {"expr('0.29 / @W ')"} sa 0 sb 0 sd 0]
set T [opa::tokenize_format $FMT]
## (a deck with a seed, as every bench's has)
proc ctx_fet {dir lib sec {over {}}} {
  global T PROPS initfile
  set c [dict create inst M1 cell sky130_fd_pr/nfet_01v8 type nmos sgn 1 \
    model sky130_fd_pr__nfet_01v8 devpath m.xm1.msky130_fd_pr__nfet_01v8 \
    knobs [list {W len 4} {L len 0.5} {nf count 1} {mult count 1}] \
    kv [dict get $T kv] props $PROPS head [list ".lib $lib $sec" ".options seed=1"] \
    pre {} temp 27 exe ngspice args {} dir $dir corner $sec initfile $initfile notes {} \
    bias [list vgs 0.65 vds 0.9 vbs 0] sim {} simnote {no simulation} \
    limits {W {0.42 1010 nf} L {0.15 20.2 {}}} grid 0.005 imax_per_w 2e-3 \
    toplist {id gm gds vgs vth vds vdss}]
  return [dict merge $c $over]
}
proc out {id name} {
  set o [opa::outputs $id]
  return [expr {[dict exists $o $name] ? [dict get $o $name] : {}}]
}
## The procs these rows ask, each behind a catch: on code that has none of
## them a row says so and the next row still runs.
proc first_line {r} { return "error: [lindex [split $r \n] 0]" }
proc drawn {ctx plan} { if {[catch {opa::_mm_drawn $ctx $plan} r]} { return [first_line $r] }; return $r }
proc process {ctx} { if {[catch {opa::_mm_process $ctx} r]} { return [first_line $r] }; return $r }
proc switch_of {ctx} { if {[catch {opa::_mm_switch $ctx} r]} { return [first_line $r] }; return $r }
proc safe {script} { if {[catch {uplevel 1 $script} r]} { return [first_line $r] }; return $r }
## What the window says of the device's own rows where the process terms are
## drawn, and where the model's mismatch is (the words of issue 2316).
proc sentence {corner cure} {
  set s "The model"
  if {$corner ne {}} { set s "In the corner $corner the model" }
  append s " draws its process terms at random: every row is for one such draw of this transistor, not for the typical one"
  if {$cure ne {}} { append s "; the corner $cure makes no draw" }
  return $s
}
proc sentence_mm {corner cure rows} {
  set s "In the corner $corner the model draws its mismatch at random: $rows is for one such draw of this transistor, not for the typical one"
  if {$cure ne {}} { append s "; the corner $cure makes no draw" }
  return $s
}
## What the row of the matched pair says there: the words in the figure's
## place, the sentence of the tip, and what a search for the row is told.
set WORDS {not in this corner}
proc why {corner cure} {
  set s "the model"
  if {$corner ne {}} { set s "in the corner $corner the model" }
  append s " draws its process terms at random, and the transistors this row is worked out from would take such draws too: the row is not worked out in such a corner"
  if {$cure ne {}} { append s "; the corner $cure gives the figure" }
  return $s
}
proc refusal {corner cure} {
  set s "sigma(dVGS) cannot be the target in [expr {$corner ne {} ? "the corner $corner" : {this corner}}], which draws the process terms at random"
  if {$cure ne {}} { append s ": choose the corner $cure" }
  return $s
}
## The same where a `.param` line of the head sets the switch and the
## simulator follows that line. Such a line is a design variable of the ASE-L
## state: the variable is named, not a corner; the two tips say the way out in
## whole, the refusal, which has one line of the window, its first step, and
## the sentence that says why, which is the note of the command op_analyze,
## the way out without the window (a command has none to open again).
set WORDS_LINE {not with this variable}
set WAY_OUT {delete it or set it to 0, run again, then open this window again}
proc line_sentence {line what rows} {
  return "By the design variable `$line` the model draws its $what at random: $rows is for one such draw of this transistor, not for the typical one; $::WAY_OUT"
}
proc line_why {line} {
  return "by the design variable `$line` the model draws its process terms at random, and the transistors this row is worked out from would take such draws too: the row is not worked out with such a variable; delete it or set it to 0, then run again"
}
proc line_refusal {line} {
  return "sigma(dVGS) cannot be the target with the design variable `$line`: delete it or set it to 0"
}
## The one paragraph the tip of the operating point has where the process terms
## are drawn: the sentence about the device's own rows (`core`, with no way
## out), the missing row and why, and the way out (`tail`).
proc paragraph {core both tail} {
  set s "$core, and sigma(dVGS) is not worked out, as [expr {$both ? {the process terms are drawn too} : {its two transistors would take such draws too}}]"
  if {$tail ne {}} { append s "; $tail" }
  return $s
}
proc tip_of {ctx plan} { if {[catch {opa::_mm_tip $ctx $plan} r]} { return [first_line $r] }; return $r }

## ------------------------------------------------- T: the corner, read as text
set T_ROWS {T1 T2 T3 T4 T5 T6 T8 T7}
if {!$have_text} {
  foreach r $T_ROWS { skip $r "needs the sky130 models of this tree" }
} else {
  check {T1 the tree's sky130 library: its corner mc sets the switch of the process terms to 1 and the one of the mismatch terms to 0; its corner tt sets both to 0} \
    [list [switch_of [dict create head [list ".lib $LIB mc"]]] [switch_of [dict create head [list ".lib $LIB tt"]]]] \
    {{0 1} {0 0}}
  set p1 [opa::mm_scan [ctx_fet [file join $scratch t2] $tiny tt]]
  set none [dict create n 0 short x why y]
  check {T2 the sentence about the device's own rows: in the tree's corner mc it speaks of the process terms and names the corner tt as the one that makes no draw; it is said whatever the scan of the model found; in tt there is none} \
    [list [drawn [ctx_fet [file join $scratch t2a] $LIB mc] $p1] [drawn [ctx_fet [file join $scratch t2b] $LIB mc] $none] \
          [drawn [ctx_fet [file join $scratch t2c] $LIB tt] $p1]] \
    [list [sentence mc tt] [sentence mc tt] {}]
  check {T3 where the model's mismatch is drawn the words of that corner stand as they were: in a corner that draws the mismatch alone "every row but sigma(dVGS)", in one that draws both "every row"} \
    [list [drawn [ctx_fet [file join $scratch t3a] $tiny tt_mm] $p1] [drawn [ctx_fet [file join $scratch t3b] $tiny both] $p1]] \
    [list [sentence_mm tt_mm tt {every row but sigma(dVGS)}] [sentence_mm both tt {every row}]]
  check {T4 the row of the matched pair in the corner mc: the words that stand in the figure's place, the sentence of the tip with the corner that gives the figure, and what a search for the row is told; the same in a corner that draws both; nothing of it in tt and in a corner that draws the mismatch alone} \
    [list [process [ctx_fet [file join $scratch t4a] $LIB mc]] [process [ctx_fet [file join $scratch t4b] $tiny both]] \
          [process [ctx_fet [file join $scratch t4c] $tiny tt]] [process [ctx_fet [file join $scratch t4d] $tiny tt_mm]]] \
    [list [list $WORDS [why mc tt] [refusal mc tt]] [list $WORDS [why both tt] [refusal both tt]] {} {}]
  set cn [ctx_fet [file join $scratch t5c] $tiny mc]
  dict set cn corner {}
  check {T5 the corner that is named gives the figure: never one that draws the mismatch or the process terms (the next one that draws nothing is named); where every corner draws, the sentences end without a corner; with no corner's name they begin without one} \
    [list [process [ctx_fet [file join $scratch t5a] $order mc]] [drawn [ctx_fet [file join $scratch t5a] $order mc] $p1] \
          [process [ctx_fet [file join $scratch t5b] $allpr mc]] [drawn [ctx_fet [file join $scratch t5b] $allpr mc] $p1] \
          [process $cn] [drawn $cn $p1]] \
    [list [list $WORDS [why mc plain] [refusal mc plain]] [sentence mc plain] \
          [list $WORDS [why mc {}] [refusal mc {}]] [sentence mc {}] \
          [list $WORDS [why {} tt] [refusal {} tt]] [sentence {} tt]]
  ## A line of the bench that sets a switch counts at its own place in the
  ## head, as a library's line does: the last setting in the order of the text
  ## is the one the simulator follows (rows S8 measure that on each simulator).
  proc with_head {dir sec head} {
    global tiny
    set c [ctx_fet [file join $::scratch $dir] $tiny $sec]
    dict set c head $head
    return $c
  }
  set c_after1  [with_head t6a tt [list ".lib $tiny tt" ".options seed=1" ".param MC_PR_SWITCH=1"]]
  set c_before1 [with_head t6b tt [list ".param MC_PR_SWITCH=1" ".lib $tiny tt" ".options seed=1"]]
  set c_after0  [with_head t6c mc [list ".lib $tiny mc" ".options seed=1" ".param MC_PR_SWITCH=0"]]
  set c_before0 [with_head t6d mc [list ".param MC_PR_SWITCH=0" ".lib $tiny mc" ".options seed=1"]]
  set c_name    [with_head t6e tt [list ".lib $tiny tt" ".param sw=1" ".param MC_PR_SWITCH=sw"]]
  set c_mm1     [with_head t6f tt [list ".lib $tiny tt" ".param MC_MM_SWITCH=1"]]
  set c_mm0     [with_head t6g tt_mm [list ".param MC_MM_SWITCH=0" ".lib $tiny tt_mm"]]
  set c_brace   [with_head t6i tt [list ".lib $tiny tt" ".param MC_PR_SWITCH={1 - 1}"]]
  set c_quote   [with_head t6j tt [list ".lib $tiny tt" ".param MC_PR_SWITCH='1 - 1'"]]
  set c_bothvar [with_head t6k tt_mm [list ".lib $tiny tt_mm" ".param MC_PR_SWITCH=1"]]
  check {T6 a `.param` line of the head (a design variable of the bench) that sets the process switch, read at its place in the head: AFTER the corner's line and set to 1 in tt, the row has the words of a variable, the three sentences name the design variable, the two for the tips say the way out in whole and the refusal says to delete it or set it to 0; BEFORE the corner's line it counts for nothing (tt: nothing said); a line that sets it to 0 after the line of the corner mc: nothing said; the same line before it: the corner mc as ever} \
    [list [process $c_after1] [drawn $c_after1 $p1] [process $c_before1] [drawn $c_before1 $p1] \
          [process $c_after0] [drawn $c_after0 $p1] [process $c_before0] [drawn $c_before0 $p1]] \
    [list [list $WORDS_LINE [line_why MC_PR_SWITCH=1] [line_refusal MC_PR_SWITCH=1]] [line_sentence MC_PR_SWITCH=1 {process terms} {every row}] {} {} \
          {} {} [list $WORDS [why mc tt] [refusal mc tt]] [sentence mc tt]]
  check {T6b nothing is said where the process switch is no plain number: in a library (a name in braces) and in a line of the head after the corner's (a name); the mismatch switch set to 1 by a line of the head after the line of the corner tt: the sentence of a mismatch draw, naming the design variable; set to 0 by a line before the line of a mismatch corner: that corner's sentence as ever; a value in braces or in quotes that holds blanks is taken whole and is no plain number: the switch reads as set, not as on, and nothing is said} \
    [list [process [ctx_fet [file join $scratch t6h] $odd mc]] [drawn [ctx_fet [file join $scratch t6h] $odd mc] $p1] \
          [process $c_name] [drawn $c_name $p1] [process $c_mm1] [drawn $c_mm1 $p1] [drawn $c_mm0 $p1] \
          [list [switch_of $c_brace] [process $c_brace] [drawn $c_brace $p1]] [list [switch_of $c_quote] [process $c_quote] [drawn $c_quote $p1]]] \
    [list {} {} {} {} {} [line_sentence MC_MM_SWITCH=1 mismatch {every row but sigma(dVGS)}] [sentence_mm tt_mm tt {every row but sigma(dVGS)}] \
          {{0 ?} {} {}} {{0 ?} {} {}}]
  check {T8 the one paragraph the tip of the operating point has where the process terms are drawn: the sentence about the device's own rows, the missing row with its reason, and the way out, in the tree's corner mc, in a corner that draws both, with a design variable in tt, and with one in a corner that draws the mismatch (the variable is named where the way out is said); none in tt and in a corner that draws the mismatch alone} \
    [list [tip_of [ctx_fet [file join $scratch t8a] $LIB mc] $p1] [tip_of [ctx_fet [file join $scratch t8b] $tiny both] $p1] [tip_of $c_after1 $p1] [tip_of $c_bothvar $p1] \
          [tip_of [ctx_fet [file join $scratch t8c] $tiny tt] $p1] [tip_of [ctx_fet [file join $scratch t8d] $tiny tt_mm] $p1]] \
    [list [paragraph [sentence mc {}] 0 {the corner tt makes no draw and gives the figure}] \
          [paragraph [sentence_mm both {} {every row}] 1 {the corner tt makes no draw and gives the figure}] \
          [paragraph "By the design variable `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this transistor, not for the typical one" 0 $WAY_OUT] \
          [paragraph [sentence_mm tt_mm {} {every row}] 1 [string map [list {delete it} {delete the design variable `MC_PR_SWITCH=1`}] $WAY_OUT]] {} {}]
  ## the engine with no simulator: what the row's note carries in the corner
  ## mc, and what a search for the row is told
  set id [opa::new [ctx_fet [file join $scratch nosrv] $tiny mc]]
  set r_connect [safe {opa::_mm_connect $id}]
  set ::opa::A($id,state) ready
  set ::opa::A($id,out) [dict create id 4.04e-6]
  set note [safe {opa::mm_note $id}]
  set told [list [catch {opa::design_on $id dvgs_sigma W 2e-3} e] $e [dict get [opa::design $id] on]]
  check {T7 an analyzer in the corner mc: no second ngspice is started for the row, the row's note has the words, the sentence that says why and the sentence about the device's own rows; the tip's one paragraph is there; the words stand in the row; a search for the row with a value is refused with the sentence that names the corner tt, and design mode stays off} \
    [list $r_connect [safe {dict get $::opa::A($id,mm) srv}] $note [safe {opa::mm_tip $id}] [safe {opa::row_note $id dvgs_sigma}] $told] \
    [list {} {} [list $WORDS [why mc tt] [sentence mc tt]] [paragraph [sentence mc {}] 0 {the corner tt makes no draw and gives the figure}] $WORDS [list 1 [refusal mc tt] 0]]
  catch {opa::destroy $id}
}

## -------------------------------------------------- S: on a real simulator
set exes {}
catch {
  set s [ase::sim_status ngspice]
  if {[dict get $s ok]} { lappend exes [file normalize [lindex [auto_execok [dict get $s exe]] 0]] }
}
if {![llength $exes] && [auto_execok ngspice] ne {}} { lappend exes [file normalize [lindex [auto_execok ngspice] 0]] }
proc real_file {p} {
  for {set i 0} {$i < 20 && ![catch {file readlink $p} t]} {incr i} { set p [file join [file dirname $p] $t] }
  return [file normalize $p]
}
foreach cand [list /usr/bin/ngspice [expr {[info exists ::env(OPA_TEST_NGSPICE)] ? $::env(OPA_TEST_NGSPICE) : {}}]] {
  if {$cand eq {} || ![file executable $cand]} { continue }
  set same 0
  foreach e $exes { if {[real_file $e] eq [real_file $cand]} { set same 1 } }
  if {!$same} { lappend exes [file normalize $cand] }
}
set S_ROWS {S1 S2 S3 S4 S5 S6 S7 S8}
set have_srv [expr {[auto_execok stdbuf] ne {} && [auto_execok mkfifo] ne {} && $have_text}]
if {!$have_srv || ![llength $exes]} {
  foreach r $S_ROWS { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models of this tree" }
} else {
  if {[llength $exes] < 2} { skip S1.2 "a second simulator: only [lindex $exes 0] is here (the stock /usr/bin/ngspice is the same program or is missing)" }
  proc dz {id key} { return [dict get [opa::design $id] $key] }
  set n 0
  foreach exe $exes {
    incr n
    set P "S%s.$n ([file tail [file dirname [file dirname $exe]]]/[file tail $exe])"
    ## the typical device, for the figures the rows below are held against
    set id [opa::new [ctx_fet [file join $scratch s${n}t] $tiny tt [list exe $exe]]]
    opa::connect $id
    opa::wait $id
    set id_tt [out $id id]
    set sg_tt [out $id dvgs_sigma]
    opa::destroy $id
    set id [opa::new [ctx_fet [file join $scratch s${n}a] $tiny mc [list exe $exe]]]
    opa::connect $id
    set st [opa::wait $id]
    set note [safe {opa::mm_note $id}]
    set idmc [out $id id]
    check "[format $P 1] nfet 4/0.5 in the corner mc: the analyzer is ready; the row of the matched pair has no figure, in its place the words; the tip's sentence says why and names the corner tt; the note carries the sentence about the device's own rows; the drain current is there and is not the typical device's (not the current of tt to six figures)" \
      [list $st [out $id dvgs_sigma] [safe {opa::cell $id dvgs_sigma now}] [safe {opa::row_note $id dvgs_sigma}] $note \
            [there $idmc $id_tt] [expr {[relerr $idmc $id_tt] > 1e-6}]] \
      [list ready {} {} $WORDS [list $WORDS [why mc tt] [sentence mc tt]] 1 1]
    ## a search for the row: refused before it starts
    set w0 [dict get [opa::inputs $id] W]
    set st0 [opa::status $id]
    set r1 [list [catch {opa::design_on $id dvgs_sigma W 2e-3} e] $e]
    set r2 [list [catch {opa::design_on $id dvgs_sigma W} e] $e]
    set r3 [list [catch {opa::design_on $id dvgs_sigma W*L 2e-3} e] $e]
    opa::wait $id
    check "[format $P 2] in the corner mc a search for sigma(dVGS) is refused before it starts, with a value, without one and with the knob W*L, each time with the sentence that names the corner tt; design mode is off, no search waits, the width and the status line are as they were" \
      [list $r1 $r2 $r3 [dz $id on] [opa::design_pending $id] [expr {[dict get [opa::inputs $id] W] == $w0}] [expr {[opa::status $id] eq $st0}]] \
      [list [list 1 [refusal mc tt]] [list 1 [refusal mc tt]] [list 1 [refusal mc tt]] 0 {} 1 1]
    ## another row is searched for as ever
    set r4 [catch {opa::design_on $id gm W 60e-6} e]
    set st [opa::wait $id]
    check "[format $P 3] in the corner mc another row is the target as ever: gm = 60u with the knob W is searched for and found (met, or the next W is past it), within one per cent; the row of the matched pair still has the words and no figure" \
      [list $r4 $st [expr {[dz $id how] in {met grid}}] [expr {[relerr [dz $id reached] 60e-6] < 0.01}] [out $id dvgs_sigma] [safe {opa::row_note $id dvgs_sigma}]] \
      [list 0 ready 1 1 {} $WORDS]
    opa::design_off $id
    opa::wait $id
    ## (the width the search left goes back to the one the analyzer opened with)
    opa::set_input $id W 4
    opa::wait $id
    ## the corner tt chosen: the figure; mc again: the words
    opa::set_corner $id tt
    set st [opa::wait $id]
    set sg1 [out $id dvgs_sigma]
    set plain [safe {opa::mm_note $id}]
    opa::set_corner $id mc
    set st2 [opa::wait $id]
    check "[format $P 4] the corner tt chosen in that analyzer: the row has its figure (the one of an analyzer opened in tt, to six figures), its words, and the note its two elements; mc chosen again: no figure and the words" \
      [list $st [there $sg1 $sg_tt] [expr {[relerr $sg1 $sg_tt] < 1e-6}] $plain $st2 [out $id dvgs_sigma] [safe {opa::row_note $id dvgs_sigma}]] \
      [list ready 1 1 {{2 FETs eq size} {}} ready {} $WORDS]
    opa::destroy $id
    ## a search that is on in tt, and the corner mc chosen
    set id [opa::new [ctx_fet [file join $scratch s${n}c] $tiny tt [list exe $exe]]]
    opa::connect $id
    opa::wait $id
    set r5 [catch {opa::design_on $id dvgs_sigma W 3e-3} e]
    opa::wait $id
    set how_tt [dz $id how]
    set w_tt [dict get [opa::inputs $id] W]
    opa::set_corner $id mc
    set st [opa::wait $id]
    set got [list [dz $id on] [expr {[dict get [opa::inputs $id] W] == $w_tt}] [opa::status $id] [out $id dvgs_sigma]]
    opa::set_corner $id tt
    set st2 [opa::wait $id]
    check "[format $P 5] a search for sigma(dVGS) = 3m with the knob W, on in the corner tt (found: met, or the next W is past it); the corner mc chosen: design mode goes off, the width stays where the search left it, the status line after the solve is the sentence that names the corner tt, and the row has no figure; tt chosen again: design mode stays off and the row has its figure" \
      [list $r5 [expr {$how_tt in {met grid}}] $st $got $st2 [dz $id on] [there [out $id dvgs_sigma]]] \
      [list 0 1 ready [list 0 1 [refusal mc tt] {}] ready 0 1]
    opa::destroy $id
    ## the two commands
    set ctx [ctx_fet [file join $scratch s${n}k] $tiny mc [list exe $exe]]
    set a1 [safe {opa::cmd_run analyze $ctx [opa::cmd_words {M1 output=sigma(dVGS),id quiet=1}]}]
    set lines [safe {opa::cmd_lines analyze $a1}]
    set d1 [list [catch {opa::cmd_run design $ctx [opa::cmd_words {M1 measure=sigma(dVGS) target=2m knob=W quiet=1}]} e] $e]
    catch {opa::cmd_forget}
    set ctx [ctx_fet [file join $scratch s${n}l] $tiny tt [list exe $exe]]
    set a2 [safe {opa::cmd_run analyze $ctx [opa::cmd_words {M1 corner=mc output=sigma(dVGS) quiet=1}]}]
    set d2 [list [catch {opa::cmd_run design $ctx [opa::cmd_words {M1 corner=mc measure=sigma(dVGS) target=2m knob=W quiet=1}]} e] $e]
    set a3 [safe {opa::cmd_run analyze $ctx [opa::cmd_words {M1 output=sigma(dVGS) quiet=1}]}]
    catch {opa::cmd_forget}
    set said "sigma(dVGS) has no figure: [why mc tt]"
    check "[format $P 6] the commands in the corner mc: op_analyze asked for the row answers no figure for it, the drain current, and one note with the tip's sentence; its lines show `sigma(dVGS) = ?` and the note; op_design with that row as its measure is refused with the sentence of the search; both the same with corner=mc given on a device of the corner tt; in tt op_analyze answers the figure and no note" \
      [list [safe {dict get $a1 outputs dvgs_sigma}] [there [safe {dict get $a1 outputs id}]] [safe {dict get $a1 notes}] \
            [lsearch -exact $lines "  note: $said"] [string match {*sigma(dVGS) = ?*} [lindex $lines end]] $d1 \
            [safe {dict get $a2 outputs dvgs_sigma}] [safe {dict get $a2 notes}] $d2 \
            [there [safe {dict get $a3 outputs dvgs_sigma}]] [safe {dict get $a3 notes}]] \
      [list {} 1 [list $said] 1 1 [list 1 [refusal mc tt]] {} [list $said] [list 1 [refusal mc tt]] 1 {}]
    ## both kinds of draw switched on: the row has no figure there either, and
    ## the sentence of that corner is the one it was
    set id [opa::new [ctx_fet [file join $scratch s${n}b] $tiny both [list exe $exe]]]
    opa::connect $id
    set st [opa::wait $id]
    set nb [safe {opa::mm_note $id}]
    opa::set_corner $id tt_mm
    set st2 [opa::wait $id]
    set sgm [out $id dvgs_sigma]
    check "[format $P 7] the mismatch and the process terms both switched on: the row has no figure and the words, its sentence names the corner tt, and the sentence about the device's own rows is the one of a mismatch corner that speaks of every row; a corner that draws the mismatch alone chosen: the row has its figure (the one of tt, to six figures) and its words" \
      [list $st [lrange $nb 0 1] [lindex $nb 2] $st2 [there $sgm $sg_tt] [expr {[relerr $sgm $sg_tt] < 1e-6}] [safe {opa::row_note $id dvgs_sigma}]] \
      [list ready [list $WORDS [why both tt]] [sentence_mm both tt {every row}] ready 1 1 {2 FETs eq size}]
    opa::destroy $id
    ## a line of the bench that sets the process switch to 1 in the corner tt:
    ## after the corner's line the simulator follows it, before that line it
    ## does not (the drain current tells which)
    set ca [ctx_fet [file join $scratch s${n}la] $tiny tt [list exe $exe]]
    dict set ca head [list ".lib $tiny tt" ".options seed=1" ".param MC_PR_SWITCH=1"]
    set id [opa::new $ca]
    opa::connect $id
    set st [opa::wait $id]
    set la [list $st [out $id dvgs_sigma] [safe {opa::mm_note $id}] [there [out $id id] $idmc] [expr {[relerr [out $id id] $idmc] < 1e-6}]]
    set rl [list [catch {opa::design_on $id dvgs_sigma W 2e-3} e] $e]
    opa::destroy $id
    set cf [ctx_fet [file join $scratch s${n}lb] $tiny tt [list exe $exe]]
    dict set cf head [list ".param MC_PR_SWITCH=1" ".lib $tiny tt" ".options seed=1"]
    set id [opa::new $cf]
    opa::connect $id
    set st2 [opa::wait $id]
    set lb [list $st2 [there [out $id dvgs_sigma] $sg_tt] [expr {[relerr [out $id dvgs_sigma] $sg_tt] < 1e-6}] [safe {opa::mm_note $id}] \
                 [there [out $id id] $id_tt] [expr {[relerr [out $id id] $id_tt] < 1e-6}]]
    opa::destroy $id
    check "[format $P 8] the corner tt and, after its line, a `.param` line of the head (a design variable of the bench) that sets the process switch to 1: the drain current is the one of the corner mc to six figures (the simulator follows the line), the row has no figure, the words of a variable, and the sentences name the design variable; a search for the row is refused with the variable's sentence; the same line BEFORE the corner's line: the current and the row's figure are the ones of tt to six figures, and nothing is said" \
      [list $la $rl $lb] \
      [list [list ready {} [list $WORDS_LINE [line_why MC_PR_SWITCH=1] [line_sentence MC_PR_SWITCH=1 {process terms} {every row}]] 1 1] \
            [list 1 [line_refusal MC_PR_SWITCH=1]] [list ready 1 1 {{2 FETs eq size} {}} 1 1]]
  }
}

## ----------------------------------------------------- W: in the window
set W_ROWS {W1 W2 W3 W4 W5 W6 W7 W8 W9}
if {[catch {winfo exists .}] || [info commands ::opaw::key] eq {}} {
  foreach r $W_ROWS { skip $r "needs a display (the window): run on the display arm" }
} elseif {!$have_srv || ![llength $exes]} {
  foreach r $W_ROWS { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models of this tree" }
} else {
  set ::netlist_dir $scratch
  source [file join $repo sky130A cadence_style_rc]
  update
  ## the bench's models: a library that reads only what its nfet_01v8_lvt needs
  set tinyw [file join $scratch nfet_lvt.lib.spice]
  set f [open $tinyw w]
  foreach {sec mm pr} {tt 0 0 tt_mm 1 0 mc 0 1 both 1 1} {
    puts $f ".lib $sec"
    foreach p [list MC_MM_SWITCH=$mm MC_PR_SWITCH=$pr corner_factor=1 process_mc_factor=1 mismatch_factor=1] { puts $f ".param $p" }
    foreach inc [list continuous/parameters_fet_tt.spice continuous/parameters_res_nom.spice continuous/parameters_cap_nom.spice \
                      continuous/models_global.spice continuous/models_fet/sky130_fd_pr__nfet_01v8_lvt.spice corners/tt.spice] {
      puts $f ".include [file join $C $inc]"
    }
    puts $f ".endl"
  }
  close $f
  set ::ASE_DEFAULT_MODELS [list [list file $tinyw section tt]]
  ## (nothing of the bench is edited or saved)
  set ab $::autosave_backup
  set ::autosave_backup 0
  wm geometry . {}
  xschem load [file join $repo sky130A xschem_libs sky130_tests_ase tb_ft_test schematic tb_ft_test.sch]
  update
  proc settle {} { update; set r [opa::wait [opaw::id]]; update; return $r }
  proc pick {corner} {
    set cb $::opaw::W(.opa,corner)
    $cb set $corner
    event generate $cb <<ComboboxSelected>>
    return [settle]
  }
  proc info_first {} { return [lindex [split [$::opaw::W(.opa,info) cget -text] ·] 0] }
  xschem select instance M_DUT
  set id [opaw::key]
  set st [settle]
  set tv $::opaw::W(.opa,tv)
  set vals_tt [$tv item dvgs_sigma -values]
  set info_tt [info_first]
  set st2 [pick mc]
  set vals [$tv item dvgs_sigma -values]
  set tip [split [opaw::tip_text $tv] \n]
  check {W1 the corner mc chosen in the window's corner box: the row sigma(dVGS) shows no figure and the words `not in this corner`; the tip of the operating point has four paragraphs, the last of them the one that says the draw, the missing row with its reason and the corner tt; it has none on how the figure is worked out; in tt the row had its figure and its words} \
    [list $st [regexp {^[0-9.]+m$} [lindex $vals_tt 0]] [lindex $vals_tt 3] $st2 [lindex $vals 0] [lindex $vals 3] \
          [llength $tip] [lindex $tip end] [lsearch -glob $tip {No figure there now*}] [lsearch -regexp $tip {^(Both drains|Gate tied)}]] \
    [list ready 1 {2 FETs eq size} ready {} $WORDS 4 "[paragraph [sentence mc {}] 0 {the corner tt makes no draw and gives the figure}]." -1 -1]
  set info_mc [info_first]
  set itip_mc [opaw::tip_text $::opaw::W(.opa,info)]
  set st3 [pick tt]
  check {W2 in the corner mc the info line names the corner with the mark of a draw beside it, and the info line's own tip is the sentence about the process terms; the corner tt chosen, the mark and that tip are gone} \
    [list $info_tt $info_mc $itip_mc $st3 [info_first] [opaw::tip_text $::opaw::W(.opa,info)]] \
    [list {tt  } {mc (one random draw)  } "[sentence mc tt]." ready {tt  } {}]
  ## a search for the row, asked for in the corner mc
  pick mc
  set W0 [$::opaw::W(.opa,entry,W) get]
  opaw::set_as_target .opa dvgs_sigma
  update
  set said1 $::opaw::W(.opa,status)
  set state1 [list $::opaw::W(.opa,dzon) [dict get [opa::design [opaw::id]] on] [.opa.dz.res cget -text] [expr {[.opa.dz.stop cget -state] ne {disabled}}]]
  set ::opaw::W(.opa,status) {}
  ## (the Target box, with the row named in the Design row's list)
  .opa.dz.on invoke
  update
  set said2 $::opaw::W(.opa,status)
  set fits [expr {[font measure OpaFont [refusal mc tt]] <= [winfo width .opa.status]}]
  check {W3 in the corner mc `Set sigma(dVGS) as target` starts no search: the status line says the sentence that names the corner tt, the Target box is not ticked, design mode is off, the Design row says nothing and its button cannot be pressed; the Target box ticked with that row in the list: the same sentence, and the box is not ticked; the sentence is whole in the status line; the width is as it was} \
    [list $said1 $state1 $said2 $::opaw::W(.opa,dzon) $fits [expr {[$::opaw::W(.opa,entry,W) get] eq $W0}]] \
    [list [refusal mc tt] {0 0 {} 0} [refusal mc tt] 0 1 1]
  ## a search that is on, and the corner mc chosen in the box
  pick tt
  opaw::set_as_target .opa dvgs_sigma
  settle
  set on_tt [list $::opaw::W(.opa,dzon) [dict get [opa::design [opaw::id]] on]]
  set st4 [pick mc]
  check {W4 the row is the target in the corner tt (the box ticked, design mode on); the corner mc chosen in the corner box: the Target box is not ticked any more, design mode is off, and the status line says the sentence that names the corner tt} \
    [list $on_tt $st4 $::opaw::W(.opa,dzon) [dict get [opa::design [opaw::id]] on] $::opaw::W(.opa,status)] \
    [list {1 1} ready 0 0 [refusal mc tt]]
  ## another row is the target in the corner mc, and sigma(dVGS) is chosen in
  ## the Design row's target list
  opaw::set_as_target .opa gm
  settle
  set on_gm [list $::opaw::W(.opa,dzon) [dict get [opa::design [opaw::id]] target]]
  set ::opaw::W(.opa,status) {}
  .opa.dz.target current [lsearch -exact [.opa.dz.target cget -values] sigma(dVGS)]
  event generate .opa.dz.target <<ComboboxSelected>>
  settle
  check {W5 in the corner mc with gm as the target: sigma(dVGS) chosen in the Design row's target list starts no search for it: the status line says the sentence that names the corner tt, and the Design row names gm again, still the target} \
    [list $on_gm $::opaw::W(.opa,status) [.opa.dz.target get] $::opaw::W(.opa,dzon) [dict get [opa::design [opaw::id]] target]] \
    [list {1 gm} [refusal mc tt] gm 1 gm]
  ## the tip of the operating point one text size up, as it is shown: how tall
  ## it is and whether it stands above the table, in a corner that draws the
  ## mismatch alone, in mc and in a corner that draws both
  opa::design_off [opaw::id]
  settle
  .opa.tb.aa invoke
  settle
  proc tip_shown {tv} {
    opaw::tip_show $tv
    update
    set t $::opaw::tip_win
    set r [list [winfo reqheight $t.l] [expr {[winfo rooty $t] + [winfo reqheight $t] <= [winfo rooty $tv]}]]
    opaw::tip_off $tv
    update
    return $r
  }
  foreach c {tt_mm mc both} {
    pick $c
    update idletasks
    lassign [tip_shown $tv] th($c) above($c)
  }
  puts "note: the tip at text size [font configure OpaFont -size] on a screen [winfo screenwidth .]x[winfo screenheight .]: tt_mm $th(tt_mm) high (above the table: $above(tt_mm)), mc $th(mc) ($above(mc)), both $th(both) ($above(both))"
  check {W6 the tip of the operating point, one text size up: in the corner mc and in a corner that draws both it is no taller than in a corner that draws the mismatch alone, and it stands where that one stands (above the table, or not)} \
    [list [expr {$th(mc) <= $th(tt_mm)}] [expr {$th(both) <= $th(tt_mm)}] [expr {$above(mc) == $above(tt_mm)}] [expr {$above(both) == $above(tt_mm)}]] \
    {1 1 1 1}
  event generate .opa.tb.aa <Control-Button-1>
  event generate .opa.tb.aa <ButtonRelease-1>
  settle
  opaw::close
  ## a design variable that sets the process switch, in the window: with no
  ## ASE-L session the analyzer reads the default state, which gets the
  ## variable for the time of this row
  rename ::ase::state_default ::ase::state_default_as_it_is
  proc ::ase::state_default {} {
    set s [::ase::state_default_as_it_is]
    dict lappend s variables [list name MC_PR_SWITCH value 1]
    return $s
  }
  set w7 [list [catch {
    xschem unselect_all
    xschem select instance M_DUT
    opaw::key
    set st7 [settle]
    set tv $::opaw::W(.opa,tv)
    set vals7 [$tv item dvgs_sigma -values]
    set tip7 [split [opaw::tip_text $tv] \n]
    set itip7 [opaw::tip_text $::opaw::W(.opa,info)]
    opaw::set_as_target .opa dvgs_sigma
    update
    set said7 $::opaw::W(.opa,status)
    list $st7 [lindex $vals7 0] [lindex $vals7 3] [llength $tip7] [lindex $tip7 end] $itip7 $said7 \
         [expr {[font measure OpaFont $said7] <= [winfo width .opa.status] - 4}] $::opaw::W(.opa,dzon) [dict get [opa::design [opaw::id]] on]
  } r7] $r7]
  rename ::ase::state_default {}
  rename ::ase::state_default_as_it_is ::ase::state_default
  check {W7 a design variable that sets the process switch, in the window (the corner tt): the row sigma(dVGS) shows no figure and the words of a variable; the tip of the operating point has four paragraphs, the last the one paragraph with the way out in whole; the info line's own tip is the sentence with the way out in whole; `Set sigma(dVGS) as target` starts no search: the status line has the one sentence of a variable, whole in view, the Target box is not ticked and design mode is off} \
    $w7 \
    [list 0 [list ready {} $WORDS_LINE 4 "[paragraph "By the design variable `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this transistor, not for the typical one" 0 $WAY_OUT]." \
               "[line_sentence MC_PR_SWITCH=1 {process terms} {every row}]." [line_refusal MC_PR_SWITCH=1] 1 0 0]]
  catch {opaw::close}
  ## the names' column of the table, where the row has words and no figure:
  ## what the row's name has of the width it needs (its place in its cell is
  ## read off the table itself), and the column's width against its heading's
  proc names_col {} {
    update
    set tv $::opaw::W(.opa,tv)
    $tv see dvgs_sigma
    update
    set n 0
    set box [$tv bbox dvgs_sigma #0]
    if {[llength $box] == 4} {
      lassign $box bx by bw bh
      for {set x $bx} {$x < $bx + $bw} {incr x} {
        if {[string match *text [$tv identify element $x [expr {$by + $bh / 2}]]]} { incr n }
      }
    }
    set cw [$tv column #0 -width]
    set name [$tv item dvgs_sigma -text]
    set head [$tv heading #0 -text]
    set words [lindex [$tv item dvgs_sigma -values] 3]
    puts "note: text size [font configure OpaFont -size], the window [winfo width .opa] wide: the names' column is $cw wide; `$name` has $n of the [font measure OpaMono $name] it needs; `$head` needs [font measure OpaBold $head]; the words' column is [$tv column note -width] wide for the [font measure OpaMono $words] of `$words`"
    return [list [expr {$n >= [font measure OpaMono $name]}] [expr {$cw >= [font measure OpaBold $head]}]]
  }
  proc size_down {} {
    event generate .opa.tb.aa <Control-Button-1>
    event generate .opa.tb.aa <ButtonRelease-1>
    settle
  }
  rename ::ase::state_default ::ase::state_default_as_it_is
  proc ::ase::state_default {} {
    set s [::ase::state_default_as_it_is]
    dict lappend s variables [list name MC_PR_SWITCH value 1]
    return $s
  }
  set w8 [list [catch {
    xschem unselect_all
    xschem select instance M_DUT
    opaw::key
    settle
    set got [list [lindex [$::opaw::W(.opa,tv) item dvgs_sigma -values] 3] [names_col]]
    foreach step {up up} { .opa.tb.aa invoke; settle; lappend got [names_col] }
    foreach step {down down} { size_down }
    ## made narrower by hand
    wm geometry .opa 820x[winfo height .opa]
    for {set i 0} {$i < 40 && [winfo width .opa] != 820} {incr i} { after 50; update }
    settle
    lappend got [names_col] [expr {[$::opaw::W(.opa,tv) column note -width] < [font measure OpaMono $WORDS_LINE]}]
    set got
  } r8] $r8]
  rename ::ase::state_default {}
  rename ::ase::state_default_as_it_is ::ase::state_default
  check {W8 a design variable that sets the process switch, in the window as it opens: the row sigma(dVGS) has the words of a variable, the names' column shows the row's name whole and is as wide as its heading needs; so it is one text size up and two; the window made narrower by hand: the name is whole, the column has its heading's width, and the words' column has given way (it is narrower than its words)} \
    $w8 [list 0 [list $WORDS_LINE {1 1} {1 1} {1 1} {1 1} 1]]
  catch {opaw::close}
  set w9 [list [catch {
    xschem unselect_all
    xschem select instance M_DUT
    opaw::key
    settle
    pick mc
    set got [list [lindex [$::opaw::W(.opa,tv) item dvgs_sigma -values] 3] [names_col]]
    foreach step {up up} { .opa.tb.aa invoke; settle; lappend got [names_col] }
    foreach step {down down} { size_down }
    set got
  } r9] $r9]
  check {W9 the corner mc chosen in the window as it opens: the row sigma(dVGS) has the words `not in this corner`, the names' column shows the row's name whole and is as wide as its heading needs; so it is one text size up and two} \
    $w9 [list 0 [list $WORDS {1 1} {1 1} {1 1}]]
  catch {opaw::close}
  set ::autosave_backup $ab
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"; exit 0
} else { puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
