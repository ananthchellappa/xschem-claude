## test_opa_mm_corner_draw_2316.tcl -- the OP Analyzer in a corner in which the
## PDK itself switches its mismatch terms on (sky130's tt_mm and the like): the
## device's own rows are for one random draw there, not for the typical
## device, and the tip of the operating point says so (issue 2316).
##
##   tests/headless/run_suites.sh [--nogui|--logdir] test_opa_mm_corner_draw_2316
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
## Are all of these figures there? (relerr answers a large number for a figure
## that is missing: a row that reads a distance asks this first, as a term of
## its own.)
proc there {args} {
  foreach a $args { if {![string is double -strict $a]} { return 0 } }
  return 1
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch opa_mm_corner_2316]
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
## `secs` is a list of {section, the corner whose parameters it reads, what it
## sets the switch of the mismatch terms to}.
proc write_lib {path nfet secs} {
  global C PFET
  set f [open $path w]
  foreach {sec par mm} $secs {
    puts $f ".lib $sec"
    foreach p [list MC_MM_SWITCH=$mm MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1] { puts $f ".param $p" }
    foreach inc [list continuous/parameters_fet_$par.spice continuous/parameters_res_nom.spice \
                     continuous/parameters_cap_nom.spice continuous/models_global.spice] {
      puts $f ".include [file join $C $inc]"
    }
    puts $f ".include $nfet"
    puts $f ".include $PFET"
    puts $f ".include [file join $C corners $par.spice]"
    puts $f ".endl"
  }
  close $f
}
set have_text [expr {[file exists $NFET] && [file exists $PFET] && [file exists $LIB]}]
set tiny [file join $scratch two_fets.lib.spice]
set allon [file join $scratch all_on.lib.spice]
set odd [file join $scratch odd.lib.spice]
set bare [file join $scratch bare_nfet.spice]
if {$have_text} {
  write_lib $tiny $NFET {tt tt 0 ss ss 0 tt_mm tt 1}
  write_lib $allon $NFET {tt tt 1 ss ss 1}
  write_lib $odd $NFET {tt tt 0 tt_mm tt {{sw_on}}}
  ## the nfet with its draw no longer under the switch
  set f [open $NFET r]; set t [read $f]; close $f
  regsub -all -nocase {\mMC_MM_SWITCH\M} $t 1 t
  set f [open $bare w]; puts -nonewline $f $t; close $f
  set tinyb [file join $scratch bare.lib.spice]
  write_lib $tinyb $bare {tt tt 0 tt_mm tt 1}
  ## the same library with one thing of its corner tt_mm written another way
  proc variant {name from to} {
    global tiny scratch
    set f [open $tiny r]; set t [read $f]; close $f
    set p [file join $scratch $name.lib.spice]
    set f [open $p w]; puts -nonewline $f [string map [list $from $to] $t]; close $f
    return $p
  }
  set on ".param MC_MM_SWITCH=1"
  set cont [variant cont $on ".param zz_none=1\n+ MC_MM_SWITCH=1"]
  set lead0 [variant lead0 $on ".param MC_MM_SWITCH=08"]
  set twice01 [variant twice01 $on ".param MC_MM_SWITCH=0\n.param MC_MM_SWITCH=1"]
  set twice10 [variant twice10 $on ".param MC_MM_SWITCH=1\n.param MC_MM_SWITCH=0"]
  set both [variant both "$on\n.param MC_PR_SWITCH=0" "$on\n.param MC_PR_SWITCH=1"]
  ## a corner file of a designer's own: its sections take the library's
  set mine [file join $scratch my_corners.lib.spice]
  set f [open $mine w]
  puts $f ".lib my_mm\n.lib '$tiny' tt_mm\n.endl\n.lib my_tt\n.lib '$tiny' tt\n.endl"
  close $f
  ## a corner whose section reads a file that sets the switch
  set swfile [file join $scratch switch_on.spice]
  set f [open $swfile w]; puts $f ".param MC_MM_SWITCH=1"; close $f
  set viainc [file join $scratch via_include.lib.spice]
  set f [open $viainc w]
  puts $f ".lib c_draws\n.lib '$tiny' tt\n.include $swfile\n.endl"
  close $f
  ## a mismatch corner under another name; the file's first other corner
  ## draws the process terms, the next one draws nothing
  set named [file join $scratch named.lib.spice]
  write_lib $named $NFET {mc tt 0 tt tt 0 mismatch tt 1}
  set f [open $named r]; set t [read $f]; close $f
  regsub {MC_PR_SWITCH=0} $t {MC_PR_SWITCH=1} t
  set f [open $named w]; puts -nonewline $f $t; close $f
  ## corner files of one's own that set the switch on a line of their own
  ## section and take a corner of the library: the line after, the line before
  set order [file join $scratch order.lib.spice]
  set f [open $order w]
  puts $f ".lib my_tt\n.lib '$tiny' tt\n.endl"
  puts $f ".lib my_a\n.lib '$tiny' tt_mm\n.param MC_MM_SWITCH=0\n.endl"
  puts $f ".lib my_b\n.lib '$tiny' tt\n.param MC_MM_SWITCH=1\n.endl"
  puts $f ".lib my_c\n.param MC_MM_SWITCH=0\n.lib '$tiny' tt_mm\n.endl"
  puts $f ".lib my_d\n.param MC_MM_SWITCH=1\n.lib '$tiny' tt\n.endl"
  close $f
  ## the library's mismatch corner with a file that sets the switch to 0 read
  ## on the line before the one that sets it to 1
  set offfile [file join $scratch switch_off.spice]
  set f [open $offfile w]; puts $f ".param MC_MM_SWITCH=0"; close $f
  set incf [variant incf $on ".include $offfile\n$on"]
  ## a line outside any section that stands after the section it speaks of
  set outside [file join $scratch outside.lib.spice]
  set f [open $outside w]
  puts $f ".lib c\n.param MC_MM_SWITCH=0\n.endl\n.param MC_MM_SWITCH=1\n.lib o\n.param MC_MM_SWITCH=0\n.endl"
  close $f
  ## a file read whole whose only line that reads another stands in a section
  set insec [file join $scratch in_section.spice]
  set f [open $insec w]; puts $f ".lib z\n.include $swfile\n.endl"; close $f
  set whole [file join $scratch whole.lib.spice]
  set f [open $whole w]
  puts $f ".lib c\n.param MC_MM_SWITCH=0\n.include $insec\n.endl\n.lib o\n.param MC_MM_SWITCH=0\n.endl"
  close $f
}
set initfile [file join $scratch spiceinit]
set f [open $initfile w]; puts $f "set num_threads=2"; close $f

set FMT "@spiceprefix@name @pinlist sky130_fd_pr__@model L=@L W=@W\n+ nf=@nf ad=@ad as=@as pd=@pd ps=@ps\n+ nrd=@nrd nrs=@nrs sa=@sa sb=@sb sd=@sd \n+ mult=@mult m=@mult"
set PROPS [dict create \
  ad {"expr('int((@nf + 1)/2) * @W / @nf * 0.29')"} as {"expr('int((@nf + 2)/2) * @W / @nf * 0.29')"} \
  pd {"expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"} ps {"expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"} \
  nrd {"expr('0.29 / @W ')"} nrs {"expr('0.29 / @W ')"} sa 0 sb 0 sd 0]
set T [opa::tokenize_format $FMT]
proc ctx_fet {dir W L lib sec {over {}}} {
  global T PROPS initfile
  set c [dict create inst M1 cell sky130_fd_pr/nfet_01v8 type nmos sgn 1 \
    model sky130_fd_pr__nfet_01v8 devpath m.xm1.msky130_fd_pr__nfet_01v8 \
    knobs [list [list W len $W] [list L len $L] {nf count 1} {mult count 1}] \
    kv [dict get $T kv] props $PROPS head [list ".lib $lib $sec"] \
    pre {} temp 27 exe ngspice args {} dir $dir corner $sec initfile $initfile \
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
proc switch_of {ctx} { if {[catch {opa::_mm_switch $ctx} r]} { return [first_line $r] }; return $r }
proc key_of {d k} { if {[catch {dict get $d $k} r]} { return [first_line $r] }; return $r }
## What the window says of the device's own rows in such a corner.
proc sentence {corner cure {rows {every row but sigma(dVGS)}}} {
  set s "The model"
  if {$corner ne {}} { set s "In the corner $corner the model" }
  append s " draws its mismatch at random: $rows is for one such draw of this transistor, not for the typical one"
  if {$cure ne {}} { append s "; the corner $cure makes no draw" }
  return $s
}

## ------------------------------------------------- T: the corner, read as text
set T_ROWS {T1 T2 T3 T4 T5 T6 T7 T8 T9 T10 T11 T12}
if {!$have_text} {
  foreach r $T_ROWS { skip $r "needs the sky130 models of this tree" }
} else {
  ## every corner of the tree's own library: the ones named ..._mm set the
  ## switch to 1, every other to 0
  set on {}; set offs {}; set wrong {}
  foreach sec [opa::_lib_sections $LIB] {
    set v [lindex [switch_of [dict create head [list ".lib $LIB $sec"]]] 0]
    if {[string match *_mm $sec]} { lappend on $sec; if {$v ne {1}} { lappend wrong $sec=$v } } \
    else { lappend offs $sec; if {$v ne {0}} { lappend wrong $sec=$v } }
  }
  puts "note: T1 read [llength $on] corners named ..._mm and [llength $offs] others in [file tail $LIB]"
  check {T1 in the tree's sky130 library every corner named ..._mm sets the switch of the mismatch terms to 1 and every other corner to 0 (both kinds are there)} \
    [list $wrong [expr {[llength $on] > 0}] [expr {[llength $offs] > 0}]] {{} 1 1}
  set p1 [opa::mm_scan [ctx_fet [file join $scratch t2a] 1 0.15 $tiny tt_mm]]
  set p0 [opa::mm_scan [ctx_fet [file join $scratch t2b] 1 0.15 $tinyb tt_mm]]
  check {T2 the scan of the tree's nfet says that its draw stands under that switch; of the same model with the switch's name taken out of the line, that it does not; the draws it steps are the same} \
    [list [key_of $p1 sw] [key_of $p0 sw] [key_of $p1 n] [key_of $p0 n]] {1 0 1 1}
  set c1 [ctx_fet [file join $scratch t3a] 1 0.15 $tiny tt_mm]
  set c0 [ctx_fet [file join $scratch t3b] 1 0.15 $tiny tt]
  check {T3 the sentence: in the corner tt_mm it names the corner and, as the cure, the corner of the same library that makes no draw; in tt and ss there is none} \
    [list [drawn $c1 $p1] [drawn $c0 $p1] [drawn [ctx_fet [file join $scratch t3c] 1 0.15 $tiny ss] $p1]] \
    [list [sentence tt_mm tt] {} {}]
  check {T4 in the tree's own library the corner ss_mm names ss, and ff_hh_mm names ff_hh} \
    [list [drawn [ctx_fet [file join $scratch t4a] 1 0.15 $LIB ss_mm] $p1] \
          [drawn [ctx_fet [file join $scratch t4b] 1 0.15 $LIB ff_hh_mm] $p1]] \
    [list [sentence ss_mm ss] [sentence ff_hh_mm ff_hh]]
  ## where it is not said
  set cb [ctx_fet [file join $scratch t5a] 1 0.15 $tiny tt_mm]
  dict set cb head [list ".lib $tiny tt_mm" ".param MC_MM_SWITCH=0"]
  set cq [ctx_fet [file join $scratch t5b] 1 0.15 $tiny tt]
  dict set cq head [list ".lib $tiny tt" ".param MC_MM_SWITCH=1"]
  check {T5 nothing is said where the draw does not stand under the switch, where a line of the bench after the corner's line sets the switch to 0, where the switch is no plain number, and where the model was not read; a library whose every corner has the switch on gets the sentence with no corner to go to; a `.param` line of the head (a design variable of the bench) that sets the switch to 1 after the line of a corner that has none: the sentence, naming the design variable and not a corner, with its way out (issue 2337: the simulator follows the last setting in the order of the text)} \
    [list [drawn $c1 $p0] [drawn $cb $p1] [drawn [ctx_fet [file join $scratch t5c] 1 0.15 $odd tt_mm] $p1] \
          [drawn $c1 [dict create n 0 short x why y]] \
          [drawn [ctx_fet [file join $scratch t5d] 1 0.15 $allon tt] $p1] [drawn $cq $p1]] \
    [list {} {} {} {} [sentence tt {}] \
          "By the design variable `MC_MM_SWITCH=1` the model draws its mismatch at random: every row but sigma(dVGS) is for one such draw of this transistor, not for the typical one; delete it or set it to 0, run again, then open this window again"]
  ## what the row's note carries: a third element there, and only there
  set id [opa::new [ctx_fet [file join $scratch nosrv] 1 0.15 $tiny tt]]
  set ::opa::A($id,state) ready
  set ::opa::A($id,out) [dict create id 38.6e-6 dvgs_sigma 6.714e-3]
  set plain [opa::mm_note $id]
  dict set ::opa::A($id,mm) drawn [sentence tt_mm tt]
  set there [opa::mm_note $id]
  set ::opa::A($id,out) [dict create id 38.6e-6]
  dict set ::opa::A($id,mm) short "not worked out"
  dict set ::opa::A($id,mm) why "w"
  set nofig [opa::mm_note $id]
  check {T6 the note of the row: two elements as ever in a plain corner; in such a corner the sentence is a third one, beside the words of the row with its figure and beside the words and the reason of a row without one; the words of the row itself are what they were} \
    [list $plain $there $nofig [opa::row_note $id dvgs_sigma]] \
    [list {{2 FETs eq size} {}} [list {2 FETs eq size} {} [sentence tt_mm tt]] [list {not worked out} w [sentence tt_mm tt]] {not worked out}]
  catch {opa::destroy $id}
  ## a corner as the simulator reads it: through the files a section reads
  check {T7 a corner file of one's own whose section takes the library's mismatch corner: the sentence is said, and the corner of that file that takes the plain one is named; the same where the section reads a file that sets the switch (no corner to go to there); the plain corner of one's own says nothing} \
    [list [drawn [ctx_fet [file join $scratch t7a] 1 0.15 $mine my_mm] $p1] \
          [drawn [ctx_fet [file join $scratch t7b] 1 0.15 $viainc c_draws] $p1] \
          [drawn [ctx_fet [file join $scratch t7c] 1 0.15 $mine my_tt] $p1]] \
    [list [sentence my_mm my_tt] [sentence c_draws {}] {}]
  check {T8 the switch set on a line that continues a .param line, and by 08 (a number, read as text): said; set twice, the last setting holds: 0 then 1 is said, 1 then 0 is not} \
    [list [drawn [ctx_fet [file join $scratch t8a] 1 0.15 $cont tt_mm] $p1] [drawn [ctx_fet [file join $scratch t8b] 1 0.15 $lead0 tt_mm] $p1] \
          [drawn [ctx_fet [file join $scratch t8c] 1 0.15 $twice01 tt_mm] $p1] [drawn [ctx_fet [file join $scratch t8d] 1 0.15 $twice10 tt_mm] $p1]] \
    [list [sentence tt_mm tt] [sentence tt_mm tt] [sentence tt_mm tt] {}]
  ## no untrue word
  set cg [ctx_fet [file join $scratch t9c] 1 0.15 $tiny tt]
  dict set cg head [list ".include $NFET" ".param MC_MM_SWITCH=1"]
  dict set cg corner {}
  set c2 [ctx_fet [file join $scratch t9d] 1 0.15 $tiny tt_mm]
  dict set c2 head [list ".lib $tiny tt_mm" ".lib $tinyb tt_mm"]
  dict set c2 corner {tt_mm, tt_mm}
  set cn [ctx_fet [file join $scratch t9e] 1 0.15 $tiny tt_mm]
  dict set cn corner {}
  check {T9 with the process terms switched on as well the sentence speaks of every row, the row of the matched pair too; a corner that draws the process terms is never named as the way out (the next one that draws nothing is); where a `.param` line of the head alone sets the switch, the design variable is named with its way out (issue 2337); a name is said once; with no corner's name the sentence begins without one} \
    [list [drawn [ctx_fet [file join $scratch t9a] 1 0.15 $both tt_mm] $p1] \
          [drawn [ctx_fet [file join $scratch t9b] 1 0.15 $named mismatch] $p1] [drawn $cg $p1] [drawn $c2 $p1] [drawn $cn $p1]] \
    [list [sentence tt_mm tt {every row}] [sentence mismatch tt] \
          "By the design variable `MC_MM_SWITCH=1` the model draws its mismatch at random: every row but sigma(dVGS) is for one such draw of this transistor, not for the typical one; delete it or set it to 0, run again, then open this window again" \
          [sentence tt_mm tt] [sentence {} tt]]
  ## the order of the text: a line of the section itself holds over what a
  ## file read on an earlier line sets, and not over one read on a later line
  set at {}
  foreach sec {my_a my_b my_c my_d} { lappend at [drawn [ctx_fet [file join $scratch t11$sec] 1 0.15 $order $sec] $p1] }
  lappend at [drawn [ctx_fet [file join $scratch t11i] 1 0.15 $incf tt_mm] $p1]
  check {T11 the switch set on a line of the corner's own section and by a file that section reads, the later line of the text holds: the library's mismatch corner taken and the switch set to 0 on the line after it: nothing said; the plain corner taken and the switch set to 1 after it: said; the switch set to 0 and the mismatch corner taken on the line after it: said; set to 1 and the plain corner taken after it: nothing; a file that sets 0 read and the switch set to 1 on the line after it: said} \
    $at [list {} [sentence my_b my_tt] [sentence my_c my_tt] {} [sentence tt_mm tt]]
  ## where the walk does not keep the order of the text
  check {T12 read by a section's name, a line of the file outside any section counts as earlier than the section's lines although it stands after them (the section sets 0, such a line sets 1: nothing said); of a file read whole by an .include line the lines that read other files are followed in every section of it (the corner sets 0 and then reads a file whose own section reads one that sets 1: said)} \
    [list [drawn [dict create head [list ".lib $outside c"] corner c] $p1] \
          [drawn [dict create head [list ".lib $whole c"] corner c] $p1]] \
    [list {} [sentence c o]]
  ## a model the scan gives words for (it is built from other sub-circuits)
  ## and whose own text draws under the switch: the row keeps the words, the
  ## sentence is said; one whose draw stands in another sub-circuit: not said
  set c20 [dict create model sky130_fd_pr__nfet_20v0 head [list ".lib $LIB tt_mm"] corner tt_mm]
  set c16 [dict create model sky130_fd_pr__nfet_g5v0d16v0 head [list ".lib $LIB tt_mm"] corner tt_mm]
  set p20 [opa::mm_scan $c20]
  set p16 [opa::mm_scan $c16]
  check {T10 the 20 V nfet of the tree's library in tt_mm: the row has the scan's words and no figure, and the sentence is said all the same; in tt it is not; the 16 V nfet, whose draw stands in a sub-circuit of its own that the scan does not read: the words, and nothing said} \
    [list [key_of $p20 short] [key_of $p20 sw] [drawn $c20 $p20] \
          [drawn [dict create model sky130_fd_pr__nfet_20v0 head [list ".lib $LIB tt"] corner tt] $p20] \
          [key_of $p16 short] [drawn $c16 $p16]] \
    [list {mismatch model not read} 1 [sentence tt_mm tt] {} {mismatch model not read} {}]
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
set S_ROWS {S1 S2 S3 S4 S5 S6 S7 S8 S9}
set have_srv [expr {[auto_execok stdbuf] ne {} && [auto_execok mkfifo] ne {} && $have_text}]
if {!$have_srv || ![llength $exes]} {
  foreach r $S_ROWS { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models of this tree" }
} else {
  if {[llength $exes] < 2} { skip S1.2 "a second simulator: only [lindex $exes 0] is here (the stock /usr/bin/ngspice is the same program or is missing)" }
  ## id and vth at one size, after the width went to 8 and came back, after the
  ## length went to 1 and came back, and after the gate voltage went to 0.7 V
  ## and came back
  proc walk {id} {
    set r [list [list [out $id id] [out $id vth]]]
    foreach {name v back} {W 8 4 L 1 0.5 vgs 0.7 0.65} {
      opa::set_input $id $name $v
      opa::wait $id
      opa::set_input $id $name $back
      opa::wait $id
      lappend r [list [out $id id] [out $id vth]]
    }
    return $r
  }
  set n 0
  foreach exe $exes {
    incr n
    set P "S%s.$n ([file tail [file dirname [file dirname $exe]]]/[file tail $exe])"
    set id [opa::new [ctx_fet [file join $scratch s${n}a] 4 0.5 $tiny tt_mm [list exe $exe]]]
    opa::connect $id
    set st [opa::wait $id]
    set note [opa::mm_note $id]
    set sg1 [out $id dvgs_sigma]
    check "[format $P 1] nfet 4/0.5 in the corner tt_mm: the analyzer is ready, the row of the matched pair has its figure and its words, and the note carries the sentence about the device's own rows" \
      [list $st [expr {$sg1 ne {} && $sg1 > 0}] [lrange $note 0 1] [lindex $note 2]] \
      [list ready 1 {{2 FETs eq size} {}} [sentence tt_mm tt]]
    ## which draw, in a deck with no seed (this fixture's; no bench has one):
    ## the drain current and the threshold at the same size and bias are
    ## another draw after a change of a size
    set w [walk $id]
    lassign $w a b c d
    check "[format $P 2] in a deck with no seed, in tt_mm: the figures are there; after the width went to 8 and came back to 4 the drain current and the threshold are another draw (not the figures they were), again after the length went and came back; a change of the gate voltage and back leaves the draw (the same current to nine figures)" \
      [list [there {*}[concat {*}$w]] [expr {[lindex $b 0] ne [lindex $a 0]}] [expr {[lindex $b 1] ne [lindex $a 1]}] \
            [expr {[lindex $c 0] ne [lindex $b 0]}] [expr {[relerr [lindex $d 0] [lindex $c 0]] < 1e-9}]] {1 1 1 1 1}
    ## the corner chosen away and back
    opa::set_corner $id tt
    set st [opa::wait $id]
    set plain [opa::mm_note $id]
    set sg0 [out $id dvgs_sigma]
    set w0 [walk $id]
    ## (Reset to sim puts the corner back to the one the analyzer opened with)
    opa::reset $id
    set st2 [opa::wait $id]
    check "[format $P 3] the corner tt chosen: the sentence is gone and the note has its two elements; there the same walk gives the same current every time (to nine figures); the row of the matched pair is the same figure in both corners; Reset to sim puts the corner tt_mm back, and the sentence is there again" \
      [list $st $plain [there {*}[concat {*}$w0] $sg0 $sg1] [lmap x [lrange $w0 1 end] {expr {[relerr [lindex $x 0] [lindex $w0 0 0]] < 1e-9}}] \
            [expr {[relerr $sg0 $sg1] < 1e-6}] $st2 [list [dict get [opa::ctx $id] corner] [lindex [opa::mm_note $id] 2]]] \
      [list ready {{2 FETs eq size} {}} 1 {1 1 1} 1 ready [list tt_mm [sentence tt_mm tt]]]
    opa::destroy $id
    ## which draw, in a deck with a seed, as every bench's has (the analyzer
    ## puts `.options seed=1` into the head of a bench that sets none): the
    ## same one at every solve, and not the typical device
    set id [opa::new [ctx_fet [file join $scratch s${n}s] 4 0.5 $tiny tt_mm \
                        [list exe $exe head [list ".lib $tiny tt_mm" ".options seed=1"]]]]
    opa::connect $id
    set st [opa::wait $id]
    set note [lindex [opa::mm_note $id] 2]
    set ws [walk $id]
    check "[format $P 5] in a deck with a seed, as every bench has, in tt_mm: the sentence is said; the drain current is the same after every one of those changes (to nine figures), and it is not the typical device's (more than 1 % away from the current in tt)" \
      [list $st $note [there {*}[concat {*}$ws] [lindex $w0 0 0]] [lmap x [lrange $ws 1 end] {expr {[relerr [lindex $x 0] [lindex $ws 0 0]] < 1e-9}}] \
            [expr {[relerr [lindex $ws 0 0] [lindex $w0 0 0]] > 0.01}]] \
      [list ready [sentence tt_mm tt] 1 {1 1 1} 1]
    opa::destroy $id
    ## a corner file of one's own that takes the library's mismatch corner,
    ## with a seed: it draws, and the sentence is said
    set id [opa::new [ctx_fet [file join $scratch s${n}m] 4 0.5 $mine my_mm \
                        [list exe $exe head [list ".lib $mine my_mm" ".options seed=1"]]]]
    opa::connect $id
    set st [opa::wait $id]
    set idm [out $id id]
    check "[format $P 6] a corner file of one's own whose section takes the library's corner tt_mm, in a deck with a seed: the analyzer is ready, the sentence is said and names the plain corner of that file, and the drain current is a draw (the figures are there; more than 1 % away from the current in tt)" \
      [list $st [lindex [opa::mm_note $id] 2] [there $idm [lindex $w0 0 0]] [expr {[relerr $idm [lindex $w0 0 0]] > 0.01}]] \
      [list ready [sentence my_mm my_tt] 1 1]
    opa::destroy $id
    ## the process terms switched on beside the mismatch terms, with a seed:
    ## the sentence speaks of every row; the row of the matched pair, whose
    ## own transistors would take the process draws, shows no figure there
    ## (issue 2337) and has words in its place
    set id [opa::new [ctx_fet [file join $scratch s${n}p] 4 0.5 $both tt_mm \
                        [list exe $exe head [list ".lib $both tt_mm" ".options seed=1"]]]]
    opa::connect $id
    set st [opa::wait $id]
    set sgp [out $id dvgs_sigma]
    check "[format $P 7] the mismatch and the process terms both switched on, in a deck with a seed: the sentence speaks of every row; the row of the matched pair shows no figure there and has words in its place (in tt it had its figure)" \
      [list $st [lindex [opa::mm_note $id] 2] [there $sg0] $sgp [expr {[lindex [opa::mm_note $id] 0] ne {2 FETs eq size} && [lindex [opa::mm_note $id] 0] ne {}}]] \
      [list ready [sentence tt_mm tt {every row}] 1 {} 1]
    opa::destroy $id
    ## the order of the text on a simulator, with a seed: the mismatch corner
    ## taken and the switch set to 0 on the line after it makes no draw; the
    ## plain corner taken and the switch set to 1 on the line after it draws
    set id [opa::new [ctx_fet [file join $scratch s${n}oa] 4 0.5 $order my_a \
                        [list exe $exe head [list ".lib $order my_a" ".options seed=1"]]]]
    opa::connect $id
    set st [opa::wait $id]
    set ida [out $id id]
    check "[format $P 8] a corner of one's own that takes the library's corner tt_mm and sets the switch to 0 on the line after it, in a deck with a seed: the analyzer is ready, the note has its two elements (nothing is said), and the drain current is the typical device's (the figures are there; the current of the corner tt to six figures)" \
      [list $st [llength [opa::mm_note $id]] [there $ida [lindex $w0 0 0]] [expr {[relerr $ida [lindex $w0 0 0]] < 1e-6}]] \
      {ready 2 1 1}
    opa::destroy $id
    set id [opa::new [ctx_fet [file join $scratch s${n}ob] 4 0.5 $order my_b \
                        [list exe $exe head [list ".lib $order my_b" ".options seed=1"]]]]
    opa::connect $id
    set st [opa::wait $id]
    set idb [out $id id]
    check "[format $P 9] a corner of one's own that takes the library's corner tt and sets the switch to 1 on the line after it, in a deck with a seed: the analyzer is ready, the sentence is said and names the plain corner of that file, and the drain current is a draw (the figures are there; more than 1 % away from the current in tt)" \
      [list $st [lindex [opa::mm_note $id] 2] [there $idb [lindex $w0 0 0]] [expr {[relerr $idb [lindex $w0 0 0]] > 0.01}]] \
      [list ready [sentence my_b my_tt] 1 1]
    opa::destroy $id
    ## a model whose draw does not stand under the switch: nothing is said
    set id [opa::new [ctx_fet [file join $scratch s${n}b] 4 0.5 $tinyb tt_mm [list exe $exe]]]
    opa::connect $id
    set st [opa::wait $id]
    check "[format $P 4] the same model with its draw no longer under the switch, in tt_mm: the analyzer is ready and the note has its two elements (nothing is said there)" \
      [list $st [llength [opa::mm_note $id]]] {ready 2}
    opa::destroy $id
  }
}

## ----------------------------------------------------- W: in the window
set W_ROWS {W1 W3 W2}
if {[catch {winfo exists .}] || [info commands ::opaw::key] eq {}} {
  foreach r $W_ROWS { skip $r "needs a display (the window's tip): run on the display arm" }
} elseif {!$have_srv || ![llength $exes]} {
  foreach r $W_ROWS { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models of this tree" }
} else {
  set ::netlist_dir $scratch
  source [file join $repo sky130A cadence_style_rc]
  update
  ## the bench's models: a library that reads only what its nfet_01v8_lvt needs,
  ## with a plain corner and one that switches the mismatch terms on
  set tinyw [file join $scratch nfet_lvt.lib.spice]
  set f [open $tinyw w]
  foreach {sec mm} {tt 0 tt_mm 1} {
    puts $f ".lib $sec"
    foreach p [list MC_MM_SWITCH=$mm MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1] { puts $f ".param $p" }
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
  xschem select instance M_DUT
  set id [opaw::key]
  set st [settle]
  set tv $::opaw::W(.opa,tv)
  set tip_tt [opaw::tip_text $tv]
  ## the corner, chosen in the window's own box
  set cb $::opaw::W(.opa,corner)
  set offered [$cb cget -values]
  $cb set tt_mm
  event generate $cb <<ComboboxSelected>>
  set st2 [settle]
  set tip_mm [opaw::tip_text $tv]
  set vals [$tv item dvgs_sigma -values]
  check {W1 the corner tt_mm chosen in the window's corner box: the tip of the operating point ends with the sentence about the device's own rows, which names the corner tt; in tt the tip did not hold it; the row of the matched pair keeps its figure and its words} \
    [list $st $offered $st2 [lindex [split $tip_mm \n] end] [string first {random} $tip_tt] \
          [regexp {^[0-9.]+m$} [lindex $vals 0]] [lindex $vals 3]] \
    [list ready {tt tt_mm} ready "[sentence tt_mm tt]." -1 1 {2 FETs eq size}]
  ## in view without the pointer on the table: the mark in the info line
  set info_mm [$::opaw::W(.opa,info) cget -text]
  set itip_mm [opaw::tip_text $::opaw::W(.opa,info)]
  $cb set tt
  event generate $cb <<ComboboxSelected>>
  set st3 [settle]
  set info_tt [$::opaw::W(.opa,info) cget -text]
  set itip_tt [opaw::tip_text $::opaw::W(.opa,info)]
  $cb set tt_mm
  event generate $cb <<ComboboxSelected>>
  set st4 [settle]
  check {W3 in the corner tt_mm the info line names the corner with the mark of a draw beside it, and the info line's own tip is the sentence; the corner tt chosen, the mark and that tip are gone; tt_mm chosen again, the mark is back} \
    [list [lindex [split $info_mm \u00b7] 0] $itip_mm $st3 [lindex [split $info_tt \u00b7] 0] $itip_tt $st4 \
          [lindex [split [$::opaw::W(.opa,info) cget -text] \u00b7] 0]] \
    [list {tt_mm (one random draw)  } "[sentence tt_mm tt]." ready {tt  } {} ready {tt_mm (one random draw)  }]
  ## the tip is taller by that sentence: it still lies over nothing of the window
  proc tipbox {tv} {
    ## (a tip already on its way for the table is taken back first: the pointer
    ## of this display may rest on the table, and opaw::tip_show called by hand
    ## forgets a timer that is still to come, which would show a tip later)
    opaw::tip_off $tv
    opaw::tip_show $tv
    update idletasks
    set t $::opaw::tip_win
    if {![winfo exists $t]} { return none }
    scan [wm geometry $t] {%dx%d+%d+%d} gw gh gx gy
    set r [list $gx $gy [expr {$gx + [winfo reqwidth $t.l] + 2}] [expr {$gy + [winfo reqheight $t.l] + 2}]]
    opaw::tip_off $tv
    update idletasks
    return $r
  }
  proc meets {a b} {
    lassign $a ax0 ay0 ax1 ay1
    lassign $b bx0 by0 bx1 by1
    return [expr {$ax0 < $bx1 && $bx0 < $ax1 && $ay0 < $by1 && $by0 < $ay1}]
  }
  proc rootbox {wd} { return [list [winfo rootx $wd] [winfo rooty $wd] [expr {[winfo rootx $wd] + [winfo width $wd]}] [expr {[winfo rooty $wd] + [winfo height $wd]}]] }
  wm geometry .opa +200+60
  update
  set tb [tipbox $tv]
  lassign $tb x0 y0 x1 y1
  if {[winfo rootx .opa] + [winfo width .opa] + 3 + ($x1 - $x0) > [winfo screenwidth .]} {
    skip W2 "needs a screen with room for the tip right of a window at 200,60: this one is [winfo screenwidth .] wide"
  } else {
    check {W2 the tip with that sentence, the window at 200,60 on a screen with room right of it: the tip lies over no part of the Design row and no part of the window, and it is inside the screen} \
      [list [meets $tb [rootbox .opa.dz]] [meets $tb [rootbox .opa]] \
            [expr {$x0 >= 0 && $y0 >= 0 && $x1 <= [winfo screenwidth .] && $y1 <= [winfo screenheight .]}]] {0 0 1}
  }
  opaw::close
  set ::autosave_backup $ab
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"; exit 0
} else { puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
