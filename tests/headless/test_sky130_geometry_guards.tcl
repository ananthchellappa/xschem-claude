# tests/headless/test_sky130_geometry_guards.tcl -- a size property of a sky130_fd_pr
# instance holds only what the process can build and the models can simulate (issue 1788).
#
# One table says what that is: sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt,
# read by sky130_limits.tcl beside it. This suite holds the table against where its numbers
# come from, and each of its readers against the table:
#
#   T   the table itself
#       T1  every MOSFET model of the table with a width range has model bins, and their
#           envelope is a full rectangle: no size inside it is without a bin
#       T1b the fixed sizes of the 1.8 V ESD device are its model's bins, one each
#       T2  the table's MOSFET limits are those bins' outer edges (a fixed length lies
#           inside them)
#       T3  a length marked `unread` is one the model's wrapper sets itself
#       T4  the bundled model library, read through its include lines, defines the model
#           of every symbol
#       T5  the layout generator's limits (the PDK's Magic tech file), where this machine
#           has the PDK; else a skip
#       T6  every model of the table is the model of a symbol (no line guards nothing)
#       T7  every symbol's own defaults are inside the table: a new instance starts legal
#       T8  every symbol that has limits names the checker in drc=, with each token the
#           table limits
#       T9  a finger count's line stands before the line of the width it divides
#   E   an edit (xschem apply_properties, as the form's Apply; xschem setprop):
#       a value out of range is set back with one CIW line, in the edit's undo step;
#       E15 to E18 are the finger count: more fingers than fit, a count that is not a
#       whole number, a count that is a parameter, and a sweep that holds the clamp to
#       the standing check
#   R   what a rule allows, as the form's hover line says it (every kind)
#   L   the standing check: an instance that is out of range as it stands is named when
#       its sheet is checked (load, after an edit) and when its cell is netlisted (SPICE
#       and Spectre), each line of a netlist run naming the cell; netlisting goes on
#   M   the model's name against the model library in use
#   F   the real property form (display arm): the list to pick from, the sizes of a
#       device that comes in fixed sizes, the greyed fixed value, the hover line, and
#       the netlist's lines in the CIW
#
# Rows E6 and E13 hold behaviour the tree had before issue 1788 and that the rework
# must keep (the per-finger minimum, the correction in the edit's undo step).
#
# Run: tests/headless/run_suites.sh --nogui test_sky130_geometry_guards   (T, E, L, M)
#      tests/headless/run_suites.sh test_sky130_geometry_guards           (and F)

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set no_recent_files 1
set ::update_recent_files 0
set ::autosave_backup 0
set scr [test_scratch sky130_guards]

if {[catch {uplevel #0 [list source [file join $repo sky130A/sky130_procs.tcl]]} e]} {
  puts "note: sourcing sky130_procs.tcl: $e"
}
set LIB    [file join $repo sky130A xschem_libs sky130_fd_pr]
set MODELS [file join $repo sky130A models libs.tech combined]
proc slurp {f} { set fd [open $f r] ; set s [read $fd] ; close $fd ; return $s }
proc symf {cell} { return [file join $::LIB $cell symbol $cell.sym] }

# ------------------------------------------------------------------ the table, raw
# {models token rule values} per line, read here independently of sky130_limits::load
set TABLE {}
foreach line [split [slurp [file join $LIB sky130_geometry_limits.txt]] \n] {
  regsub {#.*$} $line {} line
  set w [regexp -all -inline {\S+} $line]
  if {[llength $w] >= 3} { lappend TABLE [list [split [lindex $w 0] ,] [lindex $w 1] [lindex $w 2] [lrange $w 3 end]] }
}
# the table's rule for <model> <token>: {rule values}, {} if none
proc rule_of {model tok} {
  foreach row $::TABLE {
    lassign $row models t rule vals
    if {$t ne $tok} continue
    foreach m $models { if {[string match $m $model]} { return [list $rule $vals] } }
  }
  return {}
}
# every symbol of the library: cell -> its template as a property string
set TEMPLATE [dict create]
foreach f [lsort [glob -directory $LIB */symbol/*.sym]] {
  set t [slickprop::template_of $f]
  if {$t ne {}} { dict set TEMPLATE [file rootname [file tail $f]] $t }
}
proc tpl {cell tok} { return [xschem get_tok [dict get $::TEMPLATE $cell] $tok] }

# ------------------------------------------------------------------ T1 .. T3: the bins
# the .model bins of a text, {lmin lmax wmin wmax} in microns each
proc bins {txt} {
  set out {}
  foreach chunk [lrange [split [string map [list "\n.model " \x01 "\n.MODEL " \x01] "\n$txt"] \x01] 1 end] {
    set b {}
    foreach k {lmin lmax wmin wmax} {
      if {![regexp -nocase "(?:^|\[^a-z_\])$k\\s*=\\s*(\[-+0-9.eE\]+)" $chunk -> v]} { set b {} ; break }
      lappend b [expr {$v * 1e6}]
    }
    if {[llength $b] == 4} { lappend out $b }
  }
  return $out
}
# the model file of a MOSFET model and its bins: {file bins}. The bins are in the file
# that holds the model's subcircuit, or in its *_base sibling
proc fet_bins {model} {
  foreach f [glob -directory [file join $::MODELS continuous models_fet] *.spice] {
    set txt [slurp $f]
    if {![regexp -nocase -line "^\\.subckt\\s+sky130_fd_pr__$model\\s" $txt]} continue
    set b [bins $txt]
    if {![llength $b]} {
      set base [file rootname $f]_base.spice
      if {[file exists $base]} { set b [bins [slurp $base]] }
    }
    return [list $f $b]
  }
  return {{} {}}
}
proc envelope {b} {
  set lmin 1e9 ; set lmax 0 ; set wmin 1e9 ; set wmax 0
  foreach x $b {
    lassign $x a c d e
    if {$a < $lmin} { set lmin $a } ; if {$c > $lmax} { set lmax $c }
    if {$d < $wmin} { set wmin $d } ; if {$e > $wmax} { set wmax $e }
  }
  return [list $lmin $lmax $wmin $wmax]
}
# sizes inside the envelope that no bin holds (0 for a full rectangle)
proc holes {b} {
  set ls {} ; set ws {}
  foreach x $b { lassign $x a c d e ; lappend ls $a $c ; lappend ws $d $e }
  set ls [lsort -real -unique $ls] ; set ws [lsort -real -unique $ws]
  set n 0
  for {set i 0} {$i < [llength $ls] - 1} {incr i} {
    for {set j 0} {$j < [llength $ws] - 1} {incr j} {
      set l [expr {([lindex $ls $i] + [lindex $ls [expr {$i + 1}]]) / 2.0}]
      set w [expr {([lindex $ws $j] + [lindex $ws [expr {$j + 1}]]) / 2.0}]
      set in 0
      foreach x $b { lassign $x a c d e ; if {$l >= $a && $l < $c && $w >= $d && $w < $e} { set in 1 ; break } }
      if {!$in} { incr n }
    }
  }
  return $n
}
proc near {a b tol} { return [expr {abs($a - $b) <= $tol}] }

# the MOSFET models of the table whose width is a range (a `sizes` device is row T1b's)
set FETS {}
foreach row $TABLE {
  lassign $row models tok rule vals
  if {$tok ne {W} || $rule eq {sizes}} continue
  foreach m $models {
    if {[string match *fet* $m] && [lsearch -exact $FETS $m] < 0} { lappend FETS $m }
  }
}
set t1 {} ; set t2 {} ; set t3 {}
foreach m $FETS {
  lassign [fet_bins $m] f b
  if {![llength $b]} { lappend t1 "$m: no bins found" ; continue }
  if {[holes $b]} { lappend t1 "$m: [holes $b] sizes of its envelope have no bin" }
  lassign [envelope $b] lmin lmax wmin wmax
  lassign [rule_of $m W] wr wv
  lassign [rule_of $m L] lr lv
  switch -- $wr {
    fingers {
      if {![near [lindex $wv 0] $wmin 1e-6] || ![near [lindex $wv 1] $wmax 1e-6]} {
        lappend t2 "$m W [lrange $wv 0 1] is not the bins' $wmin $wmax"
      }
    }
    range {
      # the bins' edges, rounded inward: the bottom up to a tenth of a micron, the top
      # down to a whole one
      set lo [format %.6g [expr {ceil($wmin * 10.0 - 1e-6) / 10.0}]]
      set hi [format %.6g [expr {floor($wmax + 1e-6)}]]
      if {[format %.6g [lindex $wv 0]] ne $lo || [format %.6g [lindex $wv 1]] ne $hi} {
        lappend t2 "$m W [lrange $wv 0 1] is not the bins' $wmin $wmax rounded inward ($lo $hi)"
      }
    }
    default { lappend t2 "$m has no W rule" }
  }
  switch -- $lr {
    range {
      if {![near [lindex $lv 0] $lmin 1e-6] || ![near [lindex $lv 1] $lmax 1e-6]} {
        lappend t2 "$m L [lrange $lv 0 1] is not the bins' $lmin $lmax"
      }
    }
    fixed {
      if {[lindex $lv 0] < $lmin - 1e-9 || [lindex $lv 0] > $lmax + 1e-9} {
        lappend t2 "$m L fixed [lindex $lv 0] is outside the bins' $lmin $lmax"
      }
      if {[lsearch -exact $lv unread] >= 0} {
        # the wrapper's transistor takes its length from a library parameter, never from
        # a parameter called l (the instance's)
        set txt [slurp $f]
        set ok 0
        foreach line [split $txt \n] {
          if {![regexp -nocase {^\s*m\S*\s} $line]} continue
          if {[regexp -nocase {\sl\s*=\s*[\{']?l[\}']?(\s|$)} $line]} { set ok -1 ; break }
          if {[regexp -nocase {\sl\s*=\s*[a-z_]\w+} $line]} { set ok 1 }
        }
        if {$ok != 1} { lappend t3 "$m: its wrapper reads the instance's L ($ok)" }
      }
    }
    default { lappend t2 "$m has no L rule" }
  }
}
check {T1 every MOSFET model of the table with a width range has model bins, and no size inside their envelope is without one} \
  [list [expr {[llength $FETS] > 15}] $t1] {1 {}}
# T1b: a device that comes in fixed sizes. Its model file is one the library includes
# from libs.ref; every size of the table is inside one bin of it, and every bin holds one
set t1b {}
set nsized 0
foreach row $TABLE {
  lassign $row models tok rule vals
  if {$rule ne {sizes}} continue
  foreach m $models {
    incr nsized
    set f [file join $repo sky130A models libs.ref sky130_fd_pr spice sky130_fd_pr__$m.pm3.spice]
    if {![file readable $f]} { lappend t1b "$m: no model file $f" ; continue }
    set b [bins [slurp $f]]
    set used {}
    foreach pair [lrange $vals 1 end] {
      lassign [split $pair /] w l
      set hit {}
      set i 0
      foreach x $b {
        lassign $x lmin lmax wmin wmax
        if {$l >= $lmin && $l < $lmax && $w >= $wmin && $w < $wmax} { lappend hit $i }
        incr i
      }
      if {[llength $hit] != 1} { lappend t1b "$m $pair is in [llength $hit] bins" }
      lappend used {*}$hit
    }
    if {[lsort -unique $used] ne [lsort -integer -unique $used] || [llength [lsort -unique $used]] != [llength $b]} {
      lappend t1b "$m: [llength $b] bins, [llength [lsort -unique $used]] of them hold a size of the table"
    }
  }
}
check {T1b the fixed sizes of a device that comes in sizes are its model's bins: each size inside exactly one, every bin with one} \
  [list $nsized $t1b] {1 {}}
check {T2 the table's MOSFET limits are the bins' outer edges (a width in fingers and a length exactly; a plain width range rounded inward, the bottom to a tenth and the top to a whole micron); a fixed length lies inside them} $t2 {}
check {T3 a length the table marks `unread` is set by the model's own wrapper from a library parameter} \
  [list [expr {[llength [lsearch -all -inline -index 3 $TABLE *unread*]] > 0}] $t3] {1 {}}

# ------------------------------------------------------------------ T4: models that exist
set ::SKYWATER_MODELS $MODELS
set names [sky130_limits::library_names]
set lacking {}
dict for {cell t} $TEMPLATE {
  set m [xschem get_tok $t model]
  if {$m ne {} && ![dict exists $names sky130_fd_pr__[string tolower $m]]} { lappend lacking $cell }
}
check {T4 the bundled model library, read through its include lines (it includes models from outside its own folder: the varactors, the fringe capacitors, the 1.8 V ESD device), defines the model of every symbol} \
  [list [expr {[dict size $names] > 300}] [dict exists $names sky130_fd_pr__cap_var_lvt] \
        [dict exists $names sky130_fd_pr__esd_nfet_01v8] $lacking] {1 1 1 {}}

# ------------------------------------------------------------------ T5: the layout generator
set magic {}
foreach root [list [expr {[info exists ::env(PDK_ROOT)] ? $::env(PDK_ROOT) : {}}] [file join [test_real_home] pdk]] {
  if {$root eq {}} continue
  set f [file join $root sky130A libs.tech magic sky130A.tcl]
  if {[file readable $f]} { set magic $f ; break }
}
if {$magic eq {}} {
  puts "skip: T5 -- no PDK on this machine (sky130A/libs.tech/magic/sky130A.tcl under \$PDK_ROOT or ~/pdk): the table's layout numbers are not compared with the generator's"
} else {
  set mtxt [slurp $magic]
  # the generator's limit <key> of a device, {} if it states none
  proc gen {dev key} {
    global mtxt
    if {![regexp "proc sky130::sky130_fd_pr__${dev}_defaults \\{\\} \\{(.*?)\n\\}" $mtxt -> body]} { return {} }
    if {![regexp "(?:^|\\s)$key\\s+(\[0-9.\]+)" $body -> v]} { return {} }
    return [expr {double($v)}]
  }
  set t5 {}
  proc same {what a b} {
    if {$a eq {} || $b eq {} || abs($a - $b) > 1e-9} { uplevel 1 [list lappend t5 "$what: table $a, generator $b"] }
  }
  foreach m {cap_mim_m3_1 cap_mim_m3_2 cap_var_lvt cap_var_hvt res_generic_po res_generic_nd res_generic_pd
             res_generic_l1 res_generic_m1 res_generic_m2 res_generic_m3 res_generic_m4 res_generic_m5} {
    same "$m W min" [lindex [lindex [rule_of $m W] 1] 0] [gen $m wmin]
    same "$m L min" [lindex [lindex [rule_of $m L] 1] 0] [gen $m lmin]
  }
  foreach m {cap_mim_m3_1 cap_mim_m3_2} {
    same "$m W max" [lindex [lindex [rule_of $m W] 1] 1] [gen $m wmax]
    same "$m L max" [lindex [lindex [rule_of $m L] 1] 1] [gen $m lmax]
  }
  foreach m {nfet_g5v0d16v0 pfet_g5v0d16v0} {
    same "$m W per finger" [lindex [lindex [rule_of $m W] 1] 0] [gen $m wmin]
  }
  same "res_iso_pw W" [lindex [lindex [rule_of res_iso_pw W] 1] 0] [gen res_iso_pw wmin]
  same "res_iso_pw L min" [lindex [lindex [rule_of res_iso_pw L] 1] 0] [gen res_iso_pw lmin]
  # the well resistor's longest: the generator states none; the KLayout deck's pwres.4 does
  set deck [file join [file dirname [file dirname $magic]] klayout drc sky130A.lydrc]
  set kl {}
  if {[file readable $deck]} { regexp {pwres\.4 : max\. pwell resistor length : ([0-9.]+)um} [slurp $deck] -> kl }
  if {$kl eq {}} {
    puts "skip: T5 (one term) -- no KLayout deck beside the Magic file: the well resistor's longest is not compared"
  } else {
    same "res_iso_pw L max" [lindex [lindex [rule_of res_iso_pw L] 1] 1] $kl
  }
  foreach fam {res_high_po res_xhigh_po} {
    set widths {}
    foreach w {0p35 0p69 1p41 2p85 5p73} {
      same "${fam}_$w L min" [lindex [lindex [rule_of ${fam}_$w L] 1] 0] [gen ${fam}_$w lmin]
      same "${fam}_$w one width" [gen ${fam}_$w wmin] [gen ${fam}_$w wmax]
      lappend widths [format %.6g [gen ${fam}_$w wmin]]
    }
    if {$widths ne [lindex [rule_of $fam W] 1]} { lappend t5 "$fam: the table's widths [lindex [rule_of $fam W] 1], the generators' $widths" }
  }
  check {T5 the table's layout limits are the generator's: every resistor and capacitor minimum, the MiM plates' maximum, the 16 V devices' finger, the fixed well resistor (its longest from the KLayout deck), the five poly widths} $t5 {}
}

# ------------------------------------------------------------------ T6 .. T8: the symbols
set models_used {}
dict for {cell t} $TEMPLATE { lappend models_used [xschem get_tok $t model] }
set orphan {}
foreach row $TABLE {
  foreach m [lindex $row 0] {
    if {[string index $m end] eq {*}} continue
    if {[lsearch -exact $models_used $m] < 0 && [lsearch -exact $orphan $m] < 0} { lappend orphan $m }
  }
}
check {T6 every model of the table is some symbol's model, but nfet_01v8_esd, the combined library's second model of the 1.8 V ESD device, which no symbol names} \
  $orphan {nfet_01v8_esd}

set bad {} ; set undrc {} ; set nruled 0
dict for {cell t} $TEMPLATE {
  set model [xschem get_tok $t model]
  set d [devlim::spec $cell $model]
  if {![llength $d]} continue
  incr nruled
  foreach m [devlim::violations new $cell $model $t] { lappend bad "$cell: $m" }
  set drc [xschem get_tok [slurp [symf $cell]] drc]
  if {![regexp {sky130_(fet_)?drc} [slurp [symf $cell]]]} { lappend undrc "$cell: no checker in drc=" ; continue }
  set drcline {}
  regexp -line {^drc=.*$} [slurp [symf $cell]] drcline
  foreach rule [dict get $d rules] {
    set tok [lindex $rule 0]
    if {[xschem get_tok $t $tok] ne {} && ![string match "*@$tok\\\\*" $drcline]} { lappend undrc "$cell: drc= does not pass $tok" }
  }
  if {[string match {*sky130_fet_drc *} $drcline]} {
    # by position: name, symbol, model, W, L, then the fingers (or 1)
    if {![regexp {sky130_fet_drc \S*@name\S* \S*@symname\S* \S*@model\S* \S*@W\S* \S*@L\S* (\S*@nf\S*|1)"} $drcline]} {
      lappend undrc "$cell: the MOSFET checker's arguments are not name symbol model W L nf"
    }
  } else {
    # by name: each size after its own name
    foreach {- tok val} [regexp -all -inline {(?: )([A-Za-z]+) \S*@([A-Za-z]+)} [regsub {^.*@model\S*} $drcline {}]] {
      if {$tok ne $val} { lappend undrc "$cell: drc= passes @$val as $tok" }
    }
  }
}
check {T7 every symbol's own defaults are inside the table: a new instance starts legal} \
  [list [expr {$nruled > 60}] $bad] {1 {}}
check {T8 every symbol that has limits names the checker in drc= and passes it each token the table limits} $undrc {}
# T9: devlim::corrections takes the rules in order, so a count must be put right before
# the width it divides is judged
set t9 {}
set seen_w {}
foreach row $TABLE {
  lassign $row models tok rule vals
  foreach m $models {
    if {$rule eq {fingers}} { lappend seen_w $m/[lindex $vals 2] }
    if {($rule eq {whole} || $rule eq {count}) && [lsearch -exact $seen_w $m/$tok] >= 0} { lappend t9 "$m $tok" }
  }
}
check {T9 no finger count's line stands after the line of the width it divides} $t9 {}
# T10: the resistors' own provider (sky130_res.tcl, which a symbol can load by itself in a
# session that read no workarea rc) keeps `ns` a whole number where the table is not
# loaded, and stands aside where it is: devlim takes the first provider that answers
set t10 [list [sky130_res_limits res_high_po res_high_po]]
rename sky130_limits::spec sky130_limits::spec_hidden
lappend t10 [sky130_res_limits res_high_po res_high_po] [sky130_res_limits nfet_01v8 nfet_01v8]
rename sky130_limits::spec_hidden sky130_limits::spec
check {T10 the resistor file's own rule for ns answers only where the limits table is not loaded} \
  $t10 {{} {unit {} rules {{ns 1 1000 {} count}}} {}}

# ------------------------------------------------------------------ E: an edit
set ::ciw {}
proc ::ciw_echo {line {tag {}}} { lappend ::ciw $line }
# what the form's Apply has set before it calls xschem apply_properties
set ::user_wants_copy_cell 0
set ::no_change_attrs 0
proc place {cell props} {
  xschem clear force schematic
  xschem instance [symf $cell] 0 0 0 0 $props
  xschem set_modify 0
  set ::ciw {}
}
# edit the tokens <args> (tok value ...) of instance 0 as the form's Apply does; answers
# {the tokens' values afterwards, the clamp's sentences}
proc edit {args} {
  set old [xschem getprop instance 0]
  set new $old
  foreach {t v} $args { set new [xschem subst_tok $new $t $v] }
  set ::symbol [xschem getprop instance 0 cell::name]
  set id [xschem instance_id [xschem getprop instance 0 name]]
  set ::devlim::last {}
  xschem apply_properties current $id $new $old 1
  set vals {}
  foreach {t v} $args { lappend vals [xschem getprop instance 0 $t] }
  return [list $vals $::devlim::last]
}
set RH {name=R1 W=0.35 L=1 model=res_high_po spiceprefix=X mult=1 ns=1}
set NF {name=M1 W=1 L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}

place res_high_po $RH
check {E1 a precision resistor's W typed off the five widths is set to the nearest, with one sentence naming them} \
  [edit W 1] {0.69 {{R1 (res_high_po): W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73; W set to 0.69}}}
place res_high_po $RH
check {E2 a width on the list is kept, a width between two widths goes to the nearer, one exactly half way to the smaller, a parameter is left as typed} \
  [list [edit W 2.85] [edit W 4.2] [lindex [edit W 1.05] 0] [lindex [edit W 2.13] 0] [edit W wres]] \
  {{2.85 {}} {2.85 {{R1 (res_high_po): W=4.2 is not one of 0.35, 0.69, 1.41, 2.85, 5.73; W set to 2.85}}} 0.69 1.41 {wres {}}}
place res_high_po {name=R1 W=1 L=1 model=res_high_po spiceprefix=X mult=1 ns=1}
check {E3 an old sheet's W=1 is left alone by an edit of L (only the token edited is judged), and L below the minimum is set to it} \
  [list [edit L 0.2] [xschem getprop instance 0 W]] {{0.5 {{R1 (res_high_po): L=0.2 is below the minimum 0.5; L set to 0.5}}} 1}
place res_iso_pw {name=R1 W=2.65 L=30 model=res_iso_pw spiceprefix=X mult=1 ns=1}
check {E4 the well resistor: W is fixed, L stays between its two ends} \
  [list [edit W 5] [edit L 3] [edit L 300]] \
  {{2.65 {{R1 (res_iso_pw): W=5, and W is fixed at 2.65; W set to 2.65}}} {26.5 {{R1 (res_iso_pw): L=3 is below the minimum 26.5; L set to 26.5}}} {265 {{R1 (res_iso_pw): L=300 is above the maximum 265; L set to 265}}}}
place nfet_01v8 $NF
check {E5 a MOSFET's whole width above the top bin is set to it although every finger is legal: the simulator picks the bin on the whole width} \
  [edit W 2000 nf 4] {{1010 4} {{M1 (nfet_01v8): W=2000 is above the maximum 1010; W set to 1010}}}
place nfet_01v8 $NF
check {E6 fingers below the minimum inside a legal whole width: W is raised to the minimum times the fingers} \
  [edit W 1.2 nf 4] {{1.68 4} {{M1 (nfet_01v8): W/nf=0.3 is below the minimum 0.42 per finger; W set to 1.68}}}
place nfet_01v8_nf $NF
check {E7 an _nf cell, whose W is one finger: the fingers together above the top bin bring W down; one finger below the minimum goes up} \
  [list [edit W 500 nf 4] [edit W 0.3]] \
  {{{252.5 4} {{M1 (nfet_01v8): W=500 is above 252.5, the most each of 4 fingers can be for 1010 in all; W set to 252.5}}} {0.42 {{M1 (nfet_01v8): W=0.3 is below the minimum 0.42; W set to 0.42}}}}
place nfet_03v3_nvt {name=M1 W=1 L=0.5 nf=1 mult=1 model=nfet_03v3_nvt spiceprefix=X}
check {E8 the 3.3 V native device has a short top bin: L=2 is set to 0.908, W=200 to 101} \
  [lindex [edit L 2 W 200] 0] {0.908 101}
place nfet_01v8_esd {name=M1 W=20.35 L=0.165 nf=1 mult=1 model=esd_nfet_01v8 spiceprefix=X}
check {E9 the 1.8 V ESD cell comes in three sizes: a width and length that are none of them become the nearest, both at once, with one sentence; a width inside a size's bin stands} \
  [list [edit W 2 L 0.3] [edit W 40.312 L 0.165]] \
  {{{5.4 0.18} {{M1 (esd_nfet_01v8): W=2 L=0.3 is not a size this device has (20.35/0.165, 40.31/0.165, 5.4/0.18 as W/L); W set to 5.4, L set to 0.18}}} {{40.312 0.165} {}}}
place nfet_01v8_esd {name=M1 W=20.35 L=lp nf=1 mult=1 model=esd_nfet_01v8 spiceprefix=X}
set a [edit W 999]
place nfet_01v8_esd {name=M1 W=20.35 nf=1 mult=1 model=esd_nfet_01v8 spiceprefix=X}
set b [edit W 5.4]
lappend b [xschem getprop instance 0 L]
check {E9c a size with one half a parameter: a width that is in no size goes to the nearest one that is, the parameter stays; a size whose length is not written at all (it would take the symbol's default): the length of the size the width names is written} \
  [list $a [xschem get_tok {W=20.35 L=lp} L] $b] \
  {{40.31 {{M1 (esd_nfet_01v8): W=999 is in no size this device has (20.35/0.165, 40.31/0.165, 5.4/0.18 as W/L); W set to 40.31}}} lp {5.4 {{M1 (esd_nfet_01v8): W=5.4 has no L written with it, and the two are one size (20.35/0.165, 40.31/0.165, 5.4/0.18 as W/L); L set to 0.18}} 0.18}}
place nfet_g5v0d10v5_esd {name=M1 W=21.5 L=0.55 nf=1 mult=1 model=esd_nfet_g5v0d10v5 spiceprefix=X}
check {E9b a 5 V ESD cell: the length is the cell's, the width stays in its one bin} \
  [lindex [edit L 0.3 W 2] 0] {0.55 17.5}
place nfet_20v0 {name=M1 W=40 L=0.5 mult=1 model=nfet_20v0 spiceprefix=X}
check {E10 a 20 V device: W below its bin is set to its minimum, L is fixed} \
  [lindex [edit W 10 L 2] 0] {20 0.5}
place cap_mim_m3_1 {name=C1 model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
check {E11 a MiM plate typed above or below its limits is set to them} \
  [list [lindex [edit W 31.6 L 1] 0] [llength $::devlim::last]] {{30 2} 2}
place cap_var_lvt {name=C1 model=cap_var_lvt W=1 L=0.5 VM=1 spiceprefix=X}
check {E12 a varactor and a generic poly resistor: their layout minimums} \
  [list [lindex [edit W 0.5 L 0.1] 0] \
        [expr {[place res_generic_po {name=R1 W=1 L=2 model=res_generic_po spiceprefix=X mult=1 ns=1}] eq {}}] \
        [lindex [edit W 0.2 L 1] 0]] {{1 0.18} 1 {0.33 1.65}}
place nfet_01v8 $NF
edit W 0.2
set after [xschem getprop instance 0 W]
xschem undo
check {E13 the correction is part of the edit's undo step: one undo gives the instance back} \
  [list $after [xschem getprop instance 0 W]] {0.42 1}
place res_high_po $RH
set ::devlim::last {}
xschem setprop instance 0 W 1
check {E14 xschem setprop goes through the same rule} \
  [list [xschem getprop instance 0 W] [llength $::devlim::last]] {0.69 1}

# E15: more fingers than the device can have. No width is right for that count, so the
# count comes down to what fits and the width into what that leaves.
place nfet_g5v0d16v0 {name=M1 W=1000 L=0.7 nf=1 mult=1 model=nfet_g5v0d16v0 spiceprefix=X}
set a [edit nf 250]
lappend a [xschem getprop instance 0 W] [devlim::violations M1 nfet_g5v0d16v0 nfet_g5v0d16v0 [xschem getprop instance 0]]
place nfet_01v8_nf {name=M1 W=0.42 L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
set b [edit nf 3000]
lappend b [xschem getprop instance 0 W] [devlim::violations M1 nfet_01v8_nf nfet_01v8 [xschem getprop instance 0]]
check {E15 a finger count beyond what fits (16 V: 250 fingers of 5 in 1010; an _nf cell: 3000 of 0.42) comes down to the most that fit, the width goes where that leaves it, in one sentence, and the standing check has nothing to say of the result} \
  [list $a $b] \
  {{202 {{M1 (nfet_g5v0d16v0): nf=250 is more fingers than fit: at least 5 each and at most 1010 in all allows 202; nf set to 202, W set to 1010}} 1010 {}} {2404 {{M1 (nfet_01v8): nf=3000 is more fingers than fit: at least 0.42 each and at most 1010 in all allows 2404; nf set to 2404}} 0.42 {}}}
place nfet_01v8 {name=M1 W=wp L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
set a [edit nf 5000]
lappend a [xschem getprop instance 0 W]
place nfet_g5v0d16v0 {name=M1 W=1010 L=0.7 nf=250 mult=1 model=nfet_g5v0d16v0 spiceprefix=X}
set b [edit W 15]
lappend b [xschem getprop instance 0 nf] [llength [devlim::violations M1 nfet_g5v0d16v0 nfet_g5v0d16v0 [xschem getprop instance 0]]]
check {E15b too many fingers is said, and the count brought down, also where the width is a parameter (which stays); E15c an old sheet's count that no width can satisfy is not rewritten by an edit of the width alone: the width typed stands, and the standing check still names the count} \
  [list $a $b] \
  {{2404 {{M1 (nfet_01v8): nf=5000 is more fingers than fit: at least 0.42 each and at most 1010 in all allows 2404; nf set to 2404}} wp} {15 {} 250 1}}
# E16: a finger count that is a number but not a whole one is made one (a width of 10, so
# that no finger of it comes out below the minimum and the row reads the count alone)
place nfet_01v8 {name=M1 W=10 L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
check {E16 a finger count of 2.5 becomes 3, of 0 becomes 1, each with a sentence; 4 stands} \
  [list [edit nf 2.5] [edit nf 0] [edit nf 4]] \
  {{3 {{M1 (nfet_01v8): nf=2.5 must be a whole number >= 1; nf set to 3}}} {1 {{M1 (nfet_01v8): nf=0 must be a whole number >= 1; nf set to 1}}} {4 {}}}
# E17: a finger count that is a parameter of the cell is left as typed; the width is
# still held to what holds for any count
place nfet_01v8 $NF
check {E17 a finger count that is a parameter is left as typed, and with it a width above the top bin or below one finger's minimum is still set back; a count written 08 is eight fingers, stays as typed, and the one sentence is the width's} \
  [list [edit nf nfp] [lindex [edit W 5000] 0] [lindex [edit W 0.1] 0] [edit nf 08 W 2]] \
  {{nfp {}} 1010 0.42 {{08 3.36} {{M1 (nfet_01v8): W/nf=0.25 is below the minimum 0.42 per finger; W set to 3.36}}}}
# E17b: the standing check reads the same counts and numbers the same way. (It stopped
# with a Tcl error on a count written 08: Tcl takes a leading 0 for octal.)
check {E17b the standing check on a finger count written 08: eight fingers, judged, no error; a width written 08 or 010 is eight or ten microns; a number in quotes with blanks around it is quoted in the sentence without them} \
  [list [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v8 2 0.15 08]] \
        [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v8 10 0.15 08]] \
        [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v8 08 0.15 1]] \
        [devlim::to_um 010 {}] [devlim::to_um 08 {}] [devlim::to_um 1e400 {}] \
        [devlim::violations M1 nfet_01v8 nfet_01v8 {W=" 0.3 " L=0.15 nf=1}]] \
  {{M1 (nfet_01v8): W/nf=0.25 is below the minimum 0.42 per finger} {} {} 10.0 8.0 {} {{M1 (nfet_01v8): W=0.3 is below the minimum 0.42}}}
# E18: whatever is typed, what the clamp leaves is what the standing check accepts
set e18 {}
set e18n 0
foreach {cell props} [list \
    nfet_01v8      $NF \
    nfet_01v8_nf   $NF \
    nfet_g5v0d16v0 {name=M1 W=10 L=0.7 nf=1 mult=1 model=nfet_g5v0d16v0 spiceprefix=X} \
    nfet_03v3_nvt  {name=M1 W=1 L=0.5 nf=1 mult=1 model=nfet_03v3_nvt spiceprefix=X}] {
  set model [xschem get_tok $props model]
  foreach w {0.1 0.42 1 5 50 100.5 101 252.5 300 1010 1010.004 2000 99999} {
    foreach n {1 2 3 7 100 202 203 240 241 2404 2405 100000 08 2.5 0 nfp} {
      place $cell $props
      edit W $w nf $n
      incr e18n
      set v [devlim::violations M1 $cell $model [xschem getprop instance 0]]
      if {[llength $v]} { lappend e18 "$cell W=$w nf=$n -> [xschem getprop instance 0 W] [xschem getprop instance 0 nf]: $v" }
    }
  }
}
check {E18 a sweep of widths and finger counts (whole, written 08, not whole, zero, a parameter) over four kinds of MOSFET: after every edit the standing check has nothing to say, and says it without an error} \
  [list [expr {$e18n > 800}] $e18] {1 {}}

# ------------------------------------------------------------------ R: what a rule allows
proc says {cell model tok} {
  set d [devlim::spec $cell $model]
  foreach rule [dict get $d rules] { if {[lindex $rule 0] eq $tok} { return [devlim::rule_text $rule [dict get $d unit]] } }
  return {}
}
check {R1 the hover line of each kind of rule: a range, one open end, a list, a fixed value, a width in fingers, an _nf cell's finger, a count, a finger count, a device's sizes} \
  [list [says nfet_01v8 nfet_01v8 L] [says res_high_po res_high_po L] [says res_high_po res_high_po W] \
        [says res_iso_pw res_iso_pw W] [says nfet_01v8 nfet_01v8 W] [says nfet_01v8_nf nfet_01v8 W] \
        [says res_high_po res_high_po ns] [says nfet_01v8 nfet_01v8 nf] [says nfet_01v8_esd esd_nfet_01v8 W]] \
  [list {0.15 um to 20.2 um} {at least 0.5 um} {one of 0.35, 0.69, 1.41, 2.85, 5.73 um} {fixed at 2.65 um} \
        {each finger (W/nf) at least 0.42 um, the whole width at most 1010 um} \
        {at least 0.42 um, all fingers together (W x nf) at most 1010 um} \
        {a whole number from 1 to 1000} {a whole number, 1 or more} \
        {W and L together, one of 20.35/0.165, 40.31/0.165, 5.4/0.18 um}]

# ------------------------------------------------------------------ L: the standing check
# a sheet with one instance outside each kind of rule, and legal ones
proc sheet_of_all {} {
  xschem clear force schematic
  set y 0
  foreach {cell props} {
    res_high_po    {name=R1 W=1 L=23.5 model=res_high_po spiceprefix=X mult=1 ns=1}
    res_high_po    {name=R2 W=0.69 L=5 model=res_high_po spiceprefix=X mult=1 ns=1}
    cap_mim_m3_1   {name=C1 model=cap_mim_m3_1 W=31.6 L=10 MF=1 spiceprefix=X}
    nfet_01v8      {name=M1 W=1.2 L=0.15 nf=4 mult=1 model=nfet_01v8 spiceprefix=X}
    nfet_01v8      {name=M2 W=2000 L=0.15 nf=4 mult=1 model=nfet_01v8 spiceprefix=X}
    nfet_01v8      {name=M3 W=wn L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
    nfet_20v0      {name=M4 W=40 L=1 mult=1 model=nfet_20v0 spiceprefix=X}
    res_iso_pw     {name=R3 W=2.65 L=2.65 model=res_iso_pw spiceprefix=X mult=1 ns=1}
  } {
    xschem instance [symf $cell] 0 $y 0 0 $props
    incr y 200
  }
  xschem unselect_all
  xschem set_modify 0
  set ::ciw {}
}
set ALL {
  {R1 (res_high_po): W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73}
  {C1 (cap_mim_m3_1): W=31.6 is above the maximum 30}
  {M1 (nfet_01v8): W/nf=0.3 is below the minimum 0.42 per finger}
  {M2 (nfet_01v8): W=2000 is above the maximum 1010}
  {M4 (nfet_20v0): L=1, and L is fixed at 0.5}
  {R3 (res_iso_pw): L=2.65 is below the minimum 26.5}
}
unset -nocomplain ::SKYWATER_MODELS
sheet_of_all
set before [xschem getprop instance 0]
check {L1 the check of a sheet names every instance outside its limits, once each, and no legal or parameterised one; nothing on the sheet is changed} \
  [list [xschem drc_check] $::devlim::drc_lines [expr {[xschem getprop instance 0] eq $before}] [xschem get modified]] \
  [list 1 [lrange $ALL 0 end] 1 0]
xschem clear force schematic
xschem instance [symf res_high_po] 0 0 0 0 $RH
xschem instance [symf nfet_01v8] 0 200 0 0 $NF
check {L2 a sheet of legal instances gives no line} [list [xschem drc_check] $::devlim::drc_lines] {0 {}}

# L3: a hierarchy. The cell `inner` holds an illegal resistor; `outer` an illegal capacitor
# and an instance of inner. Netlisting outer names both, each with its cell.
set fd [open [file join $scr inner.sym] w]
puts $fd "v {xschem version=3.4.5 file_version=1.2}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n}\nV {}\nS {}\nE {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}"
close $fd
xschem clear force schematic
xschem instance [symf res_high_po] 0 0 0 0 {name=R7 W=1 L=5 model=res_high_po spiceprefix=X mult=1 ns=1}
xschem saveas [file join $scr inner.sch] schematic
xschem clear force schematic
xschem instance [file join $scr inner.sym] 0 0 0 0 {name=x1}
xschem instance [symf cap_mim_m3_1] 300 0 0 0 {name=C5 model=cap_mim_m3_1 W=31.6 L=10 MF=1 spiceprefix=X}
xschem saveas [file join $scr outer.sch] schematic
set ::netlist_dir $scr
xschem set netlist_name outer.spice
set ::devlim::netlist_drc stale
set ::ciw {}
xschem netlist
set nl [expr {[file exists [file join $scr outer.spice]] ? [slurp [file join $scr outer.spice]] : {}}]
check {L3 netlisting a hierarchy names the instances outside their limits in every cell it writes, each line with its cell; the netlist is written with both devices in it} \
  [list $::devlim::netlist_drc \
        [regexp {sky130_fd_pr__cap_mim_m3_1 W=31.6} $nl] [regexp {sky130_fd_pr__res_high_po W=1 L=5} $nl]] \
  [list {{outer: C5 (cap_mim_m3_1): W=31.6 is above the maximum 30} {inner: R7 (res_high_po): W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73}} 1 1]
xschem clear force schematic
xschem instance [symf res_high_po] 0 0 0 0 $RH
xschem saveas [file join $scr clean.sch] schematic
xschem set netlist_name clean.spice
xschem netlist
check {L4 a netlist of legal instances collects nothing (the list of the run before is emptied)} $::devlim::netlist_drc {}

# L7: an edit is followed by the check of the instance edited
place res_high_po {name=R1 W=1 L=5 model=res_high_po spiceprefix=X mult=1 ns=1}
set ::devlim::drc_lines stale
edit L 3
check {L7 after an edit made as the form makes it, the instance's standing line is there (its old W, which the edit of L left alone)} \
  $::devlim::drc_lines {{R1 (res_high_po): W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73}}

# L5: the Spectre netlister makes the same check
xschem load [file join $scr outer.sch]
set was_type [xschem get netlist_type]
xschem set netlist_type spectre
xschem set netlist_name outer.scs
set ::devlim::netlist_drc stale
xschem netlist
set l5 $::devlim::netlist_drc
xschem set netlist_type $was_type
check {L5 a Spectre netlist of the hierarchy names the same two instances, each with its cell} $l5 \
  {{outer: C5 (cap_mim_m3_1): W=31.6 is above the maximum 30} {inner: R7 (res_high_po): W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73}}
# L6: loading a sheet checks it, without anything asking
set ::devlim::drc_lines stale
xschem load [file join $scr outer.sch]
check {L6 a sheet that is loaded is checked by the load itself: its line is there, without its cell (the sheet is the one on screen)} \
  $::devlim::drc_lines {{C5 (cap_mim_m3_1): W=31.6 is above the maximum 30}}
xschem clear force schematic

# ------------------------------------------------------------------ M: the model's name
set ::SKYWATER_MODELS $MODELS
check {M1 a model the library in use does not define is named; one it defines gives no line, written with the prefix, in capitals or as the symbol's default; a model that is a parameter of the cell is not judged} \
  [list [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]] \
        [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v8 1 0.15 1]] \
        [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 sky130_fd_pr__nfet_01v8 1 0.15 1]] \
        [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 NFET_01V8 1 0.15 1]] \
        [string trim [sky130_drc C1 sky130_fd_pr/cap_var_lvt cap_var_lvt W 1 L 0.5]] \
        [string trim [sky130_drc C1 sky130_fd_pr/vpp_cap [tpl vpp_cap model]]] \
        [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 @modeln 1 0.15 1]]] \
  [list {M1 (nfet_01v9): the model library in use has no model of this name, so a simulation stops on it} {} {} {} {} {} {}]
unset ::SKYWATER_MODELS
check {M2 with no model library named (no workarea rc read) nothing is said about a model's name} \
  [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]] {}
# M3: a line that a model is missing has to be true, so a library that cannot be read
# whole says nothing. Two small libraries: one complete, one that includes a file that
# is not there.
file mkdir [file join $scr lib_whole more] [file join $scr lib_part]
set fd [open [file join $scr lib_whole sky130.lib.spice] w]
puts $fd ".lib tt\n.include \"more/a.spice\"\n.endl\n.lib ff\n.include more/a.spice\n.endl"
close $fd
set fd [open [file join $scr lib_whole more a.spice] w]
puts $fd ".subckt sky130_fd_pr__nfet_01v8 d g s b\n.ends\n.model sky130_fd_pr__res_x.3 r"
close $fd
set fd [open [file join $scr lib_part sky130.lib.spice] w]
puts $fd ".subckt sky130_fd_pr__nfet_01v8 d g s b\n.ends\n.include \"../not_there/x.spice\""
close $fd
set ::SKYWATER_MODELS [file join $scr lib_whole]
set m3 [list [lsort [dict keys [sky130_limits::library_names]]] \
             [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]]]
set ::SKYWATER_MODELS [file join $scr lib_part]
lappend m3 [dict size [sky130_limits::library_names]] [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]]
set ::SKYWATER_MODELS [file join $scr no_such_library]
lappend m3 [dict size [sky130_limits::library_names]] [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]]
# a library larger than the reader takes (the limit brought down to a few bytes for the row)
set ::SKYWATER_MODELS $MODELS
set keep_bytes $sky130_limits::max_bytes
set sky130_limits::max_bytes 100
array unset sky130_limits::names_of
lappend m3 [dict size [sky130_limits::library_names]] [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]]
set sky130_limits::max_bytes $keep_bytes
array unset sky130_limits::names_of
check {M3 a library is read from its top file through its include lines, a binned model's name without its bin; one that includes a file that is not there, one that is not there, and one larger than the reader takes say nothing about any model} \
  $m3 [list {sky130_fd_pr__nfet_01v8 sky130_fd_pr__res_x} \
            {M1 (nfet_01v9): the model library in use has no model of this name, so a simulation stops on it} 0 {} 0 {} 0 {}]
# M4: a model added to the library in use is found once the list is ten seconds old
set ::SKYWATER_MODELS [file join $scr lib_whole]
sky130_limits::library_names
set fd [open [file join $scr lib_whole more a.spice] a]
puts $fd ".subckt sky130_fd_pr__nfet_01v9 d g s b\n.ends"
close $fd
set m4 [list [string length [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]]]]
# (the list's age is set back by hand rather than waited for)
set top [file normalize [file join $::SKYWATER_MODELS sky130.lib.spice]]
set sky130_limits::names_of($top) [list [expr {[clock seconds] - 11}] [lindex $sky130_limits::names_of($top) 1]]
lappend m4 [string trim [sky130_fet_drc M1 sky130_fd_pr/nfet_01v8 nfet_01v9 1 0.15 1]]
check {M4 a model added to the library in use is still reported within ten seconds of the list being read, and found after} \
  [list [expr {[lindex $m4 0] > 0}] [lindex $m4 1]] {1 {}}
set ::SKYWATER_MODELS $MODELS

# ------------------------------------------------------------------ F: the real form
set f_rows {F1 F2 F3 F4 F5 F6 F7 F8}
if {[catch {winfo exists .}]} {
  puts "skip: [join $f_rows {, }] -- the instance property form is a Tk dialog and this arm has no Tk; the display arm (dcases) runs them"
} else {
  proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
  proc close_form {} {
    catch {while {[winfo exists .dialog]} { catch {slickprop::cancel}; catch {destroy .dialog}; update }}
  }
  proc form_on {cell props} {
    close_form
    xschem clear force schematic
    xschem instance [symf $cell] 0 0 0 0 $props
    xschem set_modify 0
    xschem unselect_all
    xschem select instance 0
    xschem edit_prop
    settle
    set ::ciw {}
    return [winfo exists .dialog]
  }
  proc ent {tok} { return $::slickprop::cur(entry,$tok) }
  proc lab_of {tok} { regsub {\.e([0-9]+)$} [ent $tok] {.l\1} l ; return $l }
  proc tip_of {tok} { return [bind [lab_of $tok] <Enter>] }
  proc type_into {tok value} {
    set e [ent $tok]
    focus -force $e ; settle
    $e delete 0 end
    $e insert 0 $value
  }
  proc tab_out {tok} { tk::TabToWindow [tk_focusNext [ent $tok]] ; settle }
  proc warnings {} {
    set out {}
    foreach l $::ciw { if {[string match {warning: *} $l]} { lappend out $l } }
    return $out
  }

  form_on res_high_po $RH
  set b {} ; catch {set b $::slickprop::cur(pick,W)}
  set labels {}
  if {$b ne {} && [winfo exists $b.m]} {
    for {set i 0} {$i <= [$b.m index end]} {incr i} { lappend labels [$b.m entrycget $i -label] }
  }
  check {F1 the W field of a precision resistor has a button that drops the five widths; L has none} \
    [list [expr {$b ne {} && [winfo ismapped $b]}] $labels [info exists ::slickprop::cur(pick,L)]] \
    {1 {0.35 0.69 1.41 2.85 5.73} 0}
  proc r_row {} { return [[lindex $::slickprop::cur(readouts) 0 0] cget -text] }
  set r0 [r_row]
  if {$b ne {}} { $b.m invoke 2 ; settle }
  check {F2 a width picked from the list is in the field as if typed: it is the form's one change, and the R row has moved with it} \
    [list [[ent W] get] [slickprop::collect_changes] [expr {$r0 ne {} && [r_row] ne $r0}]] \
    {1.41 {W 1.41} 1}
  type_into W 1
  tab_out W
  check {F3 a width typed off the list and the field left: the nearest width is in the field, with one CIW line} \
    [list [[ent W] get] [warnings]] \
    {0.69 {{warning: R1 (res_high_po): W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73; W set to 0.69}}}
  check {F4 the hover line of a limited field says what it may hold, after the cell's own text} \
    [list [string match {*Width of one segment*Allowed: one of 0.35, 0.69, 1.41, 2.85, 5.73 um*} [tip_of W]] \
          [string match {*Allowed: at least 0.5 um*} [tip_of L]]] {1 1}
  close_form

  form_on res_iso_pw {name=R1 W=2.65 L=30 model=res_iso_pw spiceprefix=X mult=1 ns=1}
  set fixed [list [[lab_of W] cget -text] [[ent W] cget -state] [[ent W] get] [[ent L] cget -state]]
  close_form
  form_on res_iso_pw {name=R1 W=5 L=30 model=res_iso_pw spiceprefix=X mult=1 ns=1}
  lappend fixed [[lab_of W] cget -text] [[ent W] cget -state]
  type_into W 4
  tab_out W
  lappend fixed [[ent W] get]
  check {F5 a fixed value the instance holds is greyed and says so; an old sheet's other value is a live field, and any edit of it becomes the fixed value} \
    $fixed {{W (fixed)} disabled 2.65 normal W normal 2.65}
  close_form

  form_on nfet_01v8 $NF
  set t1 [string match {*Allowed: each finger (W/nf) at least 0.42 um, the whole width at most 1010 um*} [tip_of W]]
  close_form
  form_on nfet_20v0 {name=M1 W=40 L=0.5 mult=1 model=nfet_20v0 spiceprefix=X}
  check {F6 a MOSFET's W says both ends of its rule; a 20 V device's L is greyed} \
    [list $t1 [[lab_of L] cget -text] [[ent L] cget -state]] {1 {L (fixed)} disabled}
  close_form

  form_on nfet_01v8_esd {name=M1 W=20.35 L=0.165 nf=1 mult=1 model=esd_nfet_01v8 spiceprefix=X}
  set b {} ; catch {set b $::slickprop::cur(pick,W)}
  set labels {}
  if {$b ne {} && [winfo exists $b.m]} {
    for {set i 0} {$i <= [$b.m index end]} {incr i} { lappend labels [$b.m entrycget $i -label] }
    $b.m invoke 2 ; settle
  }
  check {F7 a device that comes in fixed sizes: the button beside W lists the sizes, picking one fills W and L, and L's hover line says the same rule} \
    [list $labels [[ent W] get] [[ent L] get] [info exists ::slickprop::cur(pick,L)] \
          [string match {*Allowed: W and L together, one of 20.35/0.165, 40.31/0.165, 5.4/0.18 um*} [tip_of L]]] \
    {{{W 20.35   L 0.165} {W 40.31   L 0.165} {W 5.4   L 0.18}} 5.4 0.18 0 1}
  close_form

  # F8: with a window the netlist's lines are warnings in the CIW
  xschem load [file join $scr outer.sch]
  set ::netlist_dir $scr
  xschem set netlist_name outer.spice
  set ::ciw {}
  xschem netlist
  check {F8 netlisting the hierarchy with a window puts one warning line per instance in the CIW, each with its cell} \
    [warnings] {{warning: outer: C5 (cap_mim_m3_1): W=31.6 is above the maximum 30} {warning: inner: R7 (res_high_po): W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73}}
  xschem clear force schematic
  xschem set_modify 0
}

puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
