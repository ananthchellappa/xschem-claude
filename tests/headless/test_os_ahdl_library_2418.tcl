# tests/headless/test_os_ahdl_library_2418.tcl -- os_ahdl, the shared library of Verilog-A
# cells beside `devices` (issue 2418).
#
#   A1  every cell of the library is a symbol and a Verilog-A view of its own name, no
#       schematic (one would be netlisted in the view's place); the population is a glob
#   A2  the library.defs beside the library names it
#   B1  each workarea (sky130A, gf180mcuD, ihp-sg13g2) lists os_ahdl, and it is this one folder
#   B2  ... and os_ahdl/adc_8bit placed there resolves to that folder's symbol and view
#   C1  every cell's module has the symbol's pins and takes the symbol's parameters by name
#   N1  a bench with two adc_8bit netlists in each workarea with nothing said, the block's
#       body is the compiled view's device, and the line that loads it is there
#                                                       (needs the compiler)
#   N2  the compile writes nothing into the library: the files under it are the same,
#       name by name and byte by byte
#   S1  a DC sweep of the input steps the code: at every point the eight bits are the nearest
#       code, held at 0 and 255 beyond the ends    (needs the compiler and a simulator)
#   S2  the second converter, vref=512 and levels of 0.2 V and 1.8 V: its parameters arrive
#
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_os_ahdl_library_2418
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}

set fail 0 ; set npass 0 ; set nskip 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
proc skip {names why} { global nskip ; incr nskip ; puts "skip: $names -- $why" }
proc safe {args} { if {[catch {uplevel 1 $args} r]} { return [list ERR $r] } ; return $r }
proc put {f text} { file mkdir [file dirname $f] ; set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { if {[catch {set fd [open $f] ; set t [read $fd] ; close $fd}]} { return {} } ; return $t }
# {file text} of every file under a folder
proc tree_of {dir} {
  set r {}
  foreach f [lsort [glob -nocomplain -directory $dir *]] {
    if {[file isdirectory $f]} { set r [concat $r [tree_of $f]] } else { lappend r $f [get $f] }
  }
  return $r
}

set repo [file normalize [file join [file dirname [info script]] .. ..]]
set LIB [file join $repo xschem_libs_newsym os_ahdl]
set D [test_scratch os_ahdl2418]
set before [tree_of $LIB]

# ---------------------------------------------------------------- A: the library
set cells [lsort [lmap d [glob -nocomplain -type d [file join $LIB *]] {file tail $d}]]
set odd {}
foreach c $cells {
  set views [lsort [lmap d [glob -nocomplain -type d [file join $LIB $c *]] {file tail $d}]]
  if {$views ne {symbol veriloga}} { lappend odd [list $c $views] }
  foreach f [list symbol/$c.sym veriloga/$c.va] {
    if {![file isfile $LIB/$c/$f]} { lappend odd $c/$f }
  }
}
check "A1 the [llength $cells] cells of os_ahdl (adc_8bit among them) each hold a symbol and a Verilog-A view of their own name, and no schematic" \
  [list [expr {{adc_8bit} in $cells}] $odd] {1 {}}

set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
proc libdir {name} {
  foreach p [library_list] { if {[lindex $p 0] eq $name} { return [file normalize [lindex $p 1]] } }
  return {}
}
set ::XSCHEM_LIBRARY_DEFS [file join $repo xschem_libs_newsym library.defs]
check {A2 the library.defs beside the library names it} [libdir os_ahdl] $LIB

# ---------------------------------------------------------------- C: symbol against module
set bad {} ; set n 0
foreach c $cells {
  incr n
  set sym [get $LIB/$c/symbol/$c.sym]
  set pins {}
  foreach {- p} [regexp -all -inline -line {^B 5 .*\{name=(\S+) dir=} $sym] { lappend pins $p }
  set toks {}
  regexp {template="([^"]*)"} $sym -> tpl
  foreach {- t} [regexp -all -inline {(\w+)=} $tpl] { if {$t ne {name}} { lappend toks $t } }
  set m {}
  foreach x [safe veriloga_modules [get $LIB/$c/veriloga/$c.va]] {
    if {![catch {dict get $x name} nm] && $nm eq $c} { set m $x }
  }
  if {$m eq {}} { lappend bad "$c: no module of that name" ; continue }
  set ports {}
  foreach p [dict get $m ports] {
    lassign $p nm - a b
    lappend ports [expr {$a eq {} ? $nm : "$nm\[$a:$b\]"}]
  }
  if {[lsort $pins] ne [lsort $ports] || ![llength $pins]} { lappend bad "$c: pins {$pins} ports {$ports}" }
  foreach t $toks { if {$t ni [dict get $m params]} { lappend bad "$c: the module has no parameter $t" } }
}
check "C1 each of the $n cells: the symbol's pins are the module's ports, the symbol's parameters are the module's" \
  [list [expr {$n > 0}] $bad] {1 {}}

# ---------------------------------------------------------------- the bench
# X1 is the cell as it is placed; X2 has another full scale and other levels
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
append t "C {devices/vsource} -300 30 0 0 {name=VIN value=0}\n"
append t "C {devices/gnd} -300 60 0 0 {name=l0 lab=0}\n"
append t "C {devices/lab_pin} -300 0 0 0 {name=l1 lab=in}\n"
append t "C {os_ahdl/adc_8bit} 0 0 0 0 {name=x1}\n"
append t "C {devices/lab_pin} -100 0 0 0 {name=l2 lab=in}\n"
append t "C {devices/lab_pin} 100 0 0 1 {name=l3 lab=D\[7:0\]}\n"
append t "C {os_ahdl/adc_8bit} 0 200 0 0 {name=x2 vref=512 vlogic_high=1.8 vlogic_low=0.2}\n"
append t "C {devices/lab_pin} -100 200 0 0 {name=l4 lab=in}\n"
append t "C {devices/lab_pin} 100 200 0 1 {name=l5 lab=E\[7:0\]}\n"
put $D/tb_adc.sch $t

set cc [auto_execok [expr {[info exists ::veriloga_compiler] && $::veriloga_compiler ne {} ? $::veriloga_compiler : {openvaf-r}}]]
set deck {}
foreach w {sky130A gf180mcuD ihp-sg13g2} {
  set ::XSCHEM_LIBRARY_DEFS [file join $repo $w xschem_libs library.defs]
  check "B1 $w: the library list holds os_ahdl, and it is the one folder beside devices" [libdir os_ahdl] $LIB
  check "B2 $w: os_ahdl/adc_8bit is that folder's symbol, and its veriloga view that folder's view" \
    [list [file normalize [safe abs_sym_path os_ahdl/adc_8bit]] \
          [file normalize [safe cellview_sibling_path [safe abs_sym_path os_ahdl/adc_8bit] veriloga]]] \
    [list $LIB/adc_8bit/symbol/adc_8bit.sym $LIB/adc_8bit/veriloga/adc_8bit.va]
  if {$cc eq {}} { skip "N1 $w" "no Verilog-A compiler on PATH" ; continue }
  set ::netlist_dir $D/$w
  file mkdir $D/$w
  safe xschem load $D/tb_adc.sch
  xschem set netlist_type spice
  xschem set netlist_name tb.spice
  # the bench loads no output: an `open net` line for each bit is right and not counted
  set said {}
  foreach l [split [safe xschem netlist -noalert -messages] \n] {
    if {$l ne {} && ![string match {---*} $l] && ![string match {Warning: open net:*} $l]} { lappend said $l }
  }
  set net [get $D/$w/tb.spice]
  set body {}
  regexp -nocase {\n\.subckt adc_8bit [^\n]*\n(.*?)\n\.ends} $net -> body
  check "N1 $w: nothing is said of the cell, its body is one device of the compiled view, and the netlist loads the file compiled beside it" \
    [list $said [llength [regexp -all -inline -line {^N1 } $body]] \
          [llength [regexp -all -inline -line {^\.model \S+ adc_8bit } $body]] \
          [regexp -line {^pre_osdi .*os_ahdl__adc_8bit\.osdi$} $net] \
          [file isfile $D/$w/os_ahdl__adc_8bit.osdi]] \
    {{} 1 1 1 1}
  if {$deck eq {}} { set deck $net }
}
if {$cc eq {}} { skip N2 "no Verilog-A compiler on PATH" } else {
  check {N2 the three netlists and their compiles left the library as it was, byte for byte} \
    [expr {[llength $before] > 0 && [tree_of $LIB] eq $before}] 1
}

# ---------------------------------------------------------------- S: the code steps
set sims {}
foreach s [list [lindex [auto_execok ngspice] 0] /usr/bin/ngspice] {
  if {$s eq {} || ![file executable $s]} continue
  set real [file normalize [file join $s __]]
  catch { set real [exec readlink -f $s] }
  if {![dict exists $sims $real]} { dict set sims $real $s }
}
if {$cc eq {}} { skip {S1 S2} "no Verilog-A compiler on PATH" ; set sims {} } \
elseif {![llength $sims]} { skip {S1 S2} "no ngspice on PATH" }
# the code of point v at a converter of full scale vref
proc code_of {v vref} {
  set c [expr {int(floor(256.0 * $v / $vref + 0.5))}]
  return [expr {$c < 0 ? 0 : $c > 255 ? 255 : $c}]
}
set k 0
foreach {real prog} $sims {
  incr k
  set dir $D/sim$k ; file mkdir $dir
  put $dir/.spiceinit "set num_threads=2\n"
  regsub -nocase {\n\.end\s*$} $deck "\n" t
  set vec {}
  foreach b {D E} { for {set i 0} {$i < 8} {incr i} { lappend vec "\"[string tolower $b]\[$i\]\"" } }
  # a quarter of an LSB a step, exact in binary; the ends go past both ends of the scale
  append t ".control\nset wr_singlescale\ndc VIN -2 260 0.25\nwrdata $dir/out.txt [join $vec { }]\n.endc\n.end\n"
  put $dir/tb.cir $t
  set cmd [list $prog -b $dir/tb.cir]
  if {[auto_execok timeout] ne {}} { set cmd [concat {timeout 120} $cmd] }
  set here [pwd] ; cd $dir
  catch {exec {*}$cmd < /dev/null >& $dir/run.log}
  cd $here
  set pts 0 ; set wrong {} ; set wrong2 {} ; set seen {}
  foreach l [split [get $dir/out.txt] \n] {
    set f [regexp -all -inline {\S+} $l]
    if {[llength $f] != 17} continue
    incr pts
    set v [lindex $f 0]
    foreach {first lo hi vref list} {1 0.0 5.0 256.0 wrong 9 0.2 1.8 512.0 wrong2} {
      set c [code_of $v $vref]
      if {$first == 1} { dict set seen $c 1 }
      for {set i 0} {$i < 8} {incr i} {
        set want [expr {($c >> $i) & 1 ? $hi : $lo}]
        if {abs([lindex $f [expr {$first + $i}]] - $want) > 1e-6} { lappend $list "$v bit $i" }
      }
    }
  }
  # 262 V in steps of a quarter: 1049 points
  check "S1 $real: a DC sweep of VIN from -2 V to 260 V: at each of the 1049 points the bits are the nearest code, and all 256 codes come" \
    [list $pts [dict size $seen] [llength $wrong] [lrange $wrong 0 2]] {1049 256 0 {}}
  check "S2 $real: the converter with vref=512, 0.2 V and 1.8 V: half the code, at its own levels" \
    [list $pts [llength $wrong2] [lrange $wrong2 0 2]] {1049 0 {}}
}

set floor [expr {$cc eq {} ? 9 : 13 + [dict size $sims] * 2}]
if {$npass + $fail < $floor} {
  puts "FAIL: FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL" ; incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
