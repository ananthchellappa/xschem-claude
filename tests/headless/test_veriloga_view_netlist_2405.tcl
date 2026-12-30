# issue 2405: a cell that has a symbol and a Verilog-A view and no schematic netlists from
# that view (veriloga_block_ask() and spice_block_netlist() in src/spice_netlist.c;
# veriloga_block_netlist and its helpers in src/library_defs.tcl).
#
# Such a cell was written into a SPICE netlist as its `.subckt` line followed at once by
# `.ends`, with no word, and the simulator ran the empty box.
#   V2405-P*  the view's text is read as the compiler reads it: the module, its ports with
#             ranges and directions, its parameters; comments, strings and attributes are no
#             code; included files, macros, `ifdef, aliasparam, a function's own arguments
#   V2405-L*  the view is found: a nested library of a registry file, a flat folder of the
#             search path, a `.vams` file, a view folder that holds another file too
#   V2405-N*  the netlist: the `.subckt` line as before, one device, one model, the load line
#             once for a compiled cell; the compiled file is in the netlist folder and is made
#             again only when it must be                              (needs the compiler)
#   V2405-S*  simulations whose answer depends on it: a value set on an instance reaches the
#             module; every bit of a bus pin is on the right bit of its port
#                                                       (need the compiler and a simulator)
#   V2405-D*  the doors with no setup: the editor's Simulate, an ASE-L run of a fresh state
#   V2405-R*  the refusals: one `Error:` line that names the cell and the cure, no subcircuit
#             in the file, the netlist counted as failed
#   V2405-K*  what does not move: a cell that has a schematic, the four other formats, a
#             netlist made for LVS (byte for byte what the code before wrote); the tree's
#             fixture folder holds no new file
#   V2405-U*  a block that no placement netlists from (every placement names a schematic of
#             its own, or is left out) is what the code before wrote, hierarchical and flat;
#             a block that came up before its use was met is cured by a second netlist
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_veriloga_view_netlist_2405
#
# The golden netlists were written by the code before this issue: V2405_GOLD_OUT=<folder>
# makes this suite write the netlists of the build under test there and compare nothing.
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
# a call of a proc that the code before does not have answers {ERR <message>}: each row fails on its own
proc safe {args} { if {[catch {uplevel 1 $args} r]} { return [list ERR $r] } ; return $r }
# the same for a whole script: what it reads from an answer of such a proc fails with it
# a key of a dict; {} where there is no such dict or key (the code before has no such reader)
proc dg {d k} { if {[catch {dict get $d $k} r]} { return {} } ; return $r }
proc try_ {script} { if {[catch {uplevel 1 $script} r]} { return [list ERR $r] } ; return $r }
proc put {f text} { file mkdir [file dirname $f] ; set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
# a file's text ({} for a file that is not there), its time (0), and a time given to it
proc get {f} { if {[catch {set fd [open $f] ; set t [read $fd] ; close $fd}]} { return {} } ; return $t }
proc mt {f} { if {[catch {file mtime $f} t]} { return 0 } ; return $t }
proc setmt {f t} { catch {file mtime $f $t} }
# every file under a folder, sorted, for "nothing new is in this folder"
proc tree_of {dir} {
  set r {}
  foreach f [glob -nocomplain -directory $dir *] {
    if {[file isdirectory $f]} { set r [concat $r [tree_of $f]] } else { lappend r $f }
  }
  return [lsort $r]
}

set D [test_scratch vaview2405]
set F [file normalize [file join [file dirname [info script]] fixtures veriloga_view]]
set GOLD [file join $F gold]
set gold_out {}
if {[info exists ::env(V2405_GOLD_OUT)] && $::env(V2405_GOLD_OUT) ne {}} { set gold_out $::env(V2405_GOLD_OUT) }
set tree_before [tree_of $F]

# ---- the libraries: the tree's (vlib) and one made here (slib), both by registry; a flat
# folder on the search path
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
# a symbol of type subcircuit: pins {name dir} down the left side
proc symbol_text {pins params} {
  set fmt "@name @pinlist @symname" ; set tpl "name=x1"
  foreach p $params { lassign $p n v ; append fmt " $n=@$n" ; append tpl " $n=$v" }
  set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"$fmt\"\ntemplate=\"$tpl\"\n}\nV {}\nS {}\nF {}\nE {}\n"
  set y 0
  foreach p $pins {
    lassign $p n d
    append t [format "B 5 %g %g %g %g {name=%s dir=%s}\n" -82.5 [expr {$y - 2.5}] -77.5 [expr {$y + 2.5}] $n $d]
    incr y 20
  }
  return $t
}
# a bench for a cell of slib: a source of 1.5 V on `in`, the cell's pins on nets of their own name
proc bench_text {cell pins inst} {
  set t $::HEAD
  append t "C {devices/vsource.sym} -300 0 0 0 {name=V1 value=1.5}\n"
  append t "C {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\n"
  append t "C {devices/lab_pin.sym} -300 -30 0 0 {name=l1 lab=in}\n"
  append t "C {slib/$cell.sym} 0 0 0 0 {name=x1 $inst}\n"
  set y 0 ; set k 1
  foreach p $pins {
    lassign $p n d
    append t "C {devices/lab_pin.sym} -80 $y 0 0 {name=l[incr k] lab=$n}\n"
    incr y 20
  }
  return $t
}
# a cell of slib: symbol, Verilog-A view (or none: {}), a bench tb_<cell>
proc mkcell {cell pins params va {inst {}}} {
  global D
  put $D/slib/$cell/symbol/$cell.sym [symbol_text $pins $params]
  if {$va ne {}} { put $D/slib/$cell/veriloga/$cell.va $va }
  put $D/slib/tb_$cell/schematic/tb_$cell.sch [bench_text $cell $pins $inst]
}
put $D/library.defs "DEFINE slib slib\n"
file mkdir $D/flat   ;# a folder of the search path is one that is there when the path is set
set XSCHEM_LIBRARY_DEFS $F/library.defs:$D/library.defs
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH:$D/flat

# the netlist of a bench: {text answer messages}; text with the tree's and the suite's own
# folders written as <F> and <D>, so that two copies of the tree write the same bytes
proc plain {t} { return [string map [list $::F <F> $::D <D>] $t] }
proc netlist_of {sch type {dir {}} {name {}}} {
  global D
  if {$dir eq {}} { set dir $D/net }
  if {$name eq {}} { set name [file rootname [file tail $sch]]_$type.net }
  file mkdir $dir
  if {[catch {xschem load $sch} e]} { return [list {} "LOAD: $e" {}] }
  set ::netlist_dir $dir
  xschem set netlist_type $type
  xschem set netlist_name $name
  catch {file delete $dir/$name}
  set msg [safe xschem netlist -noalert -messages]
  xschem set netlist_name $name   ;# (a netlist takes the name off again)
  set ans [safe xschem netlist -noalert]
  xschem set netlist_type spice
  set t {}
  catch {set t [get $dir/$name]}
  return [list $t $ans $msg]
}
proc lines_of {text pat} { return [lsearch -all -inline -glob [split $text \n] $pat] }
proc bench {cell} { return $::F/vlib/tb_$cell/schematic/tb_$cell.sch }
proc sbench {cell} { return $::D/slib/tb_$cell/schematic/tb_$cell.sch }

set VAMP [get $F/vlib/vamp/veriloga/vamp.va]
set cc {} ; catch {set cc [auto_execok [expr {[info exists ::veriloga_compiler] && $::veriloga_compiler ne {} ? $::veriloga_compiler : {openvaf-r}}]]}
set have_cc [expr {$cc ne {}}]
# the simulators of this machine: `ngspice` of PATH, and /usr/bin/ngspice where that is another program
set sims {}
set p [auto_execok ngspice]
if {$p ne {}} { lappend sims [lindex $p 0] }
if {[file executable /usr/bin/ngspice]} {
  set same 0
  foreach s $sims { catch { if {[exec readlink -f $s] eq [exec readlink -f /usr/bin/ngspice]} { set same 1 } } }
  if {!$same} { lappend sims /usr/bin/ngspice }
}
set have_to [expr {[auto_execok timeout] ne {}}]
# an operating point of a netlist: the netlist as it is, an `op` and `print all` behind it, as
# ASE-L puts its block of commands behind a netlist; {name value ...} of what was printed
proc op_of {sim netlist tag} {
  global D have_to
  file mkdir $D/sim
  put $D/sim/.spiceinit "set num_threads=2\n"
  regsub {\n\.end\s*$} $netlist "\n" t
  append t ".control\nop\nprint all\n.endc\n.end\n"
  put $D/sim/$tag.cir $t
  set cmd [list $sim -b $D/sim/$tag.cir]
  if {$have_to} { set cmd [concat [list timeout 120] $cmd] }
  set here [pwd]
  cd $D/sim
  set rc [catch {exec {*}$cmd < /dev/null 2>@1} out]
  cd $here
  set r [dict create]
  foreach l [split $out \n] {
    if {[regexp {^(\S+) = (\S+)\s*$} $l -> n v] && [string is double -strict $v]} { dict set r $n [format %.6g $v] }
  }
  dict set r :out $out
  return $r
}
proc vals {d names} {
  set r {}
  foreach n $names { lappend r [expr {[dict exists $d $n] ? [dict get $d $n] : {-}}] }
  return $r
}

# ================================================================================ P: the text
set m [safe veriloga_modules $VAMP]
check {V2405-P1 the module of vamp.va: its name, its ports in the header's order with their directions, its parameters} \
  [try_ {list [dict get [lindex $m 0] name] [dict get [lindex $m 0] ports] [dict get [lindex $m 0] params]}] \
  {vamp {{in input {} {}} {out output {} {}}} {gain offset inside}}
set m [safe veriloga_modules [get $F/vlib/vcode/veriloga/vcode.va]]
check {V2405-P2 the module of vcode.va: a bus port has its range as written, [3:0] and [0:2]} \
  [try_ {dict get [lindex $m 0] ports}] {{in input {} {}} {D output 3 0} {E output 0 2}}
set t "module ansi #(parameter real g = 1.0, parameter integer n = 2) (input a, output \[1:0\] b, c, inout electrical d);\n analog begin end\nendmodule\n"
set m [safe veriloga_modules $t]
check {V2405-P3 a header that declares its ports and parameters itself} \
  [try_ {list [dict get [lindex $m 0] ports] [dict get [lindex $m 0] params]}] \
  {{{a input {} {}} {b output 1 0} {c output 1 0} {d inout {} {}}} {g n}}
set t "// module ghost(x); endmodule\n/* module ghost2(y);\n endmodule */\nmodule real1(p, q);\n  inout p, q; // inout zz;\n  electrical p, q;\n"
append t "  (* desc=\"see http://x.y/z; parameter real fake = 1;\" *) parameter real r1 = 1.0 from (0:inf), r2 = 2.0;\n"
append t "  localparam real lp = 3.0;\n  parameter integer k = (r1 == 1) ? 2 : 3;\n  analog begin \$strobe(\"// parameter real s = 1;\"); end\nendmodule\n"
set m [safe veriloga_modules $t]
check {V2405-P4 comments, strings and attributes are no code: one module, two ports, the parameters r1, r2 and k} \
  [try_ {list [llength $m] [dict get [lindex $m 0] name] [dict get [lindex $m 0] ports] [dict get [lindex $m 0] params]}] \
  {1 real1 {{p inout {} {}} {q inout {} {}}} {r1 r2 k}}
set t "module one(a); inout a; electrical a; endmodule\nmodule two(b, c); input \[N-1:0\] b; output c; endmodule\n"
set m [safe veriloga_modules $t]
check {V2405-P5 two modules in one text, and a range that is no two numbers is marked} \
  [try_ {list [dict get [lindex $m 0] name] [dict get [lindex $m 1] name] [dict get [lindex $m 1] ports]}] \
  {one two {{b input ? ?} {c output {} {}}}}

# ---- the text as the compiler reads it (R448): an included file, macros, `ifdef, aliasparam,
# a function of the module
put $D/pp/pp1.va "`include \"disciplines.vams\"\n`include \"pp1_decl.vams\"\n`define W 1\nmodule pp1(in, d);\n  input in; output \[`W:0\] d;\n  electrical in; electrical \[`W:0\] d;\n  `PP1_PARAMS\n`ifdef PP1_MORE\n  parameter real more = 1.0;\n`else\n  parameter real less = 1.0;\n`endif\n  aliasparam gain = g;\n  analog function real twice;\n    input in; real in;\n    begin twice = 2*in; end\n  endfunction\n  analog begin V(d\[0\]) <+ g*V(in); V(d\[1\]) <+ twice(h)*V(in); end\nendmodule\n"
put $D/pp/pp1_decl.vams "`define PP1_PARAMS parameter real g = 2.0; parameter real h = 1.0;\n"
set rd [safe veriloga_read $D/pp/pp1.va]
set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
check {V2405-P6 parameters from a macro of an included file, a range written with a macro, the branch of an `ifdef the compiler takes, a second name of a parameter; a function's own `input` is no direction of a port} \
  [list [dg $rd bad] [dg $m name] [dg $m ports] [dg $m params] [dg $m alias] [dg $m bad]] \
  [list {} pp1 {{in input {} {}} {d output 1 0}} {g h less} {gain g} {}]
check {V2405-P7 the files that were read, each with its size: the view, the standard header that is not beside it (passed over), the included file} \
  [lmap f [dg $rd files] {list [file tail [lindex $f 0]] [lindex $f 1] [regexp {^([0-9a-f]{8}|-)$} [lindex $f 2]]}] \
  [list [list pp1.va [file size $D/pp/pp1.va] 1] {disciplines.vams -1 1} [list pp1_decl.vams [file size $D/pp/pp1_decl.vams] 1]]
put $D/pp/pp2.va "module pp2(a);\n  inout a; electrical a;\n`ifdef __OPENVAF__\n  parameter real g = 1.0;\n`endif\n`ifdef __XYCE__\n  parameter real x = 1.0;\n`else\n  parameter real nx = 1.0;\n`endif\n  analog I(a) <+ V(a);\nendmodule\n"
# what the reader says of a view with a list of the compiler's own macros (- : the default list)
proc params_with {macros view} {
  set keep {} ; catch {set keep [list $::veriloga_compiler_macros]}
  unset -nocomplain ::veriloga_compiler_macros
  if {$macros ne {-}} { set ::veriloga_compiler_macros $macros }
  set rd [safe veriloga_read $view]
  set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
  unset -nocomplain ::veriloga_compiler_macros
  if {[llength $keep]} { set ::veriloga_compiler_macros [lindex $keep 0] }
  return [list [dg $rd bad] [dg $m params]]
}
check {V2405-P8 a test of a name of two underscores is refused nowhere: a name of the list veriloga_compiler_macros is defined (by default the compiler's own), any other name only where the text defines it; a designer's own list is followed} \
  [list [params_with - $D/pp/pp2.va] [params_with {} $D/pp/pp2.va] [params_with {__XYCE__} $D/pp/pp2.va]] \
  {{{} {g nx}} {{} nx} {{} x}}
put $D/pp/pp5.va "module pp5(a);\n  inout a; electrical a;\n`ifdef PP5_MORE parameter real g = 1.0; `endif\n  analog I(a) <+ V(a);\nendmodule\n"
put $D/pp/pp6.va "`include \"pp1_decl.vams\" module pp6(a);\n  inout a; electrical a;\n  analog I(a) <+ V(a);\nendmodule\n"
check {V2405-P10 other text behind a directive on its line (an `ifdef with its lines and its end on one line; a module behind an `include) is not read: the file, the line and the cure} \
  [list [dg [safe veriloga_read $D/pp/pp5.va] bad] [lrange [dg [safe veriloga_read $D/pp/pp6.va] bad] 0 1] [lindex [dg [safe veriloga_read $D/pp/pp6.va] bad] 3]] \
  [list [list $D/pp/pp5.va 3 "holds other text behind the directive `ifdef (or no name for it): the netlister does not read that line as the compiler does" "Put the directive on a line of its own"] \
        [list $D/pp/pp6.va 1] "Put the directive on a line of its own"]
put $D/pp/pp7_decl.vams "`ifndef __PP7_DECL__\n`define __PP7_DECL__\n`define PP7_P parameter real r = 1k;\n`endif\n"
put $D/pp/pp7.va "`include \"constants.vams\"\n`include \"disciplines.vams\"\n`include \"pp7_decl.vams\"\n`include \"pp7_decl.vams\"\nmodule pp7(a, b);\n  inout a, b; electrical a, b;\n  `PP7_P\n  localparam real vt = `P_K * 300.0 / `P_Q;\n  analog I(a,b) <+ V(a,b) / r;\nendmodule\n"
set rd [safe veriloga_read $D/pp/pp7.va]
set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
put $D/pp/pp8.va "module pp8(a, b);\n  inout a, b; electrical a, b;\n  parameter real r = 1k;\n  localparam real vt = `P_K * 300.0 / `P_Q;\n  analog I(a,b) <+ V(a,b) / r;\nendmodule\n"
set rd8 [safe veriloga_read $D/pp/pp8.va]
set m8 [lindex [safe veriloga_modules [dg $rd8 text] [dg $rd8 marks] [dg $rd8 std]] 0]
check {V2405-P11 the guard of an included file (a name of two underscores that the file itself defines) is the text's own, and a constant of a standard header that was passed over is a number in a localparam too; without that header the same constant is a macro no file defines} \
  [list [dg $rd bad] [dg $m params] [dg $m bad] [lrange [dg $m8 bad] 0 1] [lindex [dg $m8 bad] 3]] [list {} r {} [list $D/pp/pp8.va 4] P_K]
put $D/pp/pp9.va "module pp9(a);\n  inout a; electrical a;\n  parameter real g = 1.0;\n  analog begin\n`ifdef __VAMS_COMPACT_MODELING__\n    I(a) <+ g*V(a);\n`else\n    I(a) <+ g*V(a);\n`endif\n  end\nendmodule\n"
set rd [safe veriloga_read $D/pp/pp9.va]
set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
put $D/pp/pp10.va "module pp10(a);\n  inout a; electrical a;\n  analog begin\n`ifdef __VAMS_COMPACT_MODELING__\n    if (V(a) > 0) begin\n`else\n    begin\n`endif\n      I(a) <+ V(a);\n    end\n  end\nendmodule\n"
check {V2405-P12 a test of the compiler's own macro around a statement of the analog block, and around a line that opens a block: read as the compiler reads it, nothing refused} \
  [list [dg $rd bad] [dg $m params] [dg $m bad] [dg [safe veriloga_read $D/pp/pp10.va] bad]] [list {} g {} {}]
# R519: a string is one piece of a macro call's argument
put $D/pp/pp11.va "`include \"disciplines.vams\"\n`define PQ(nam, def, uni, des) (* units = uni, desc = des *) parameter real nam = def;\nmodule pp11(a, b);\n  inout a, b; electrical a, b;\n  `PQ(ra, 1.0, \"Ohm\", \"first, with a comma\")\n  `PQ(rb, 2.0, \"Ohm\", \"a lone ) bracket\")\n  `PQ(rc, 3.0, \"Ohm\", \"a lone \[ bracket\")\n  `PQ(rd, 4.0, \"Ohm\", \"an escaped \\\" quote, and a comma\")\n  `PQ(re, 5.0, \"\", \"\")\n  analog I(a, b) <+ V(a, b) / (ra + rb + rc + rd + re);\nendmodule\n"
set rd [safe veriloga_read $D/pp/pp11.va]
set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
check {V2405-P13 a string in the arguments of a macro call is one piece: a comma, a lone closing bracket, a lone opening bracket and an escaped quote inside it cut and count nothing; every parameter behind such a call is read} \
  [list [dg $rd bad] [dg $m params] [dg $m bad]] [list {} {ra rb rc rd re} {}]
put $D/pp/pp17.va "`define PP17_BUS(msb, lsb) \[msb:lsb\]\n`define PP17_P(nam, def) parameter real nam = def;\nmodule pp17(d);\n  output `PP17_BUS(010, 00) d; electrical `PP17_BUS(010, 00) d;\n  `PP17_P(g, 1.50)\n  analog V(d\[0\]) <+ g;\nendmodule\n"
set rd [safe veriloga_read $D/pp/pp17.va]
set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
check {V2405-P19 an argument of a macro call is put in as it is written: a range written 010 is ten, and 1.50 stays 1.50 in the text} \
  [list [dg $rd bad] [dg $m ports] [dg $m params] [regexp {parameter real g = 1\.50;} [dg $rd text]]] [list {} {{d output 10 0}} g 1]
# R556: every number of a range is decimal, as the compiler reads it: a zero in front is no
# octal mark. The texts are compiled further down (row N32).
set WIDE {
  w1 {`define W 010} {[`W-1:0]} 9
  w4 {`define BUS(n) [n-1:0]} {`BUS(010)} 9
  w8 {`define W 08} {[`W-1:0]} 7
  w0 {} {[0010-1:0]} 9
  wn {`define BUS(n) [n-1:0]} {`BUS(08)} 7
}
set got {} ; set want {}
foreach {tag defs rng top} $WIDE {
  put $D/pp/$tag.va "`include \"disciplines.vams\"\n$defs\nmodule ${tag}(d);\n  inout $rng d; electrical $rng d;\n  analog V(d\[0\]) <+ 1.0;\nendmodule\n"
  set rd [safe veriloga_read $D/pp/$tag.va]
  lappend got [lindex [dg [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0] ports] 0]
  lappend want [list d inout $top 0]
}
put $D/pp/wb.va "module wb(d);\n  inout \[8'd10-1:0\] d;\n  analog V(d\[0\]) <+ 1.0;\nendmodule\n"
set rd [safe veriloga_read $D/pp/wb.va]
lappend got [lindex [dg [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0] ports] 0]
lappend want {d inout ? ?}
check {V2405-P20 a number of a range with zeros in front is decimal inside a sum too: 010-1 is nine, 08-1 is seven, 0010-1 is nine, from a macro's text and from a macro's argument; a based number (8'd10) is not worked out and the range is marked} $got $want
# R520: a string is read before a directive is looked for
put $D/pp/pp12.va "module pp12(a);\n  inout a; electrical a;\n  (* desc = \"set by `define PP12_X in the deck\" *) parameter real g = 1.0;\n`ifdef PP12_X\n  parameter real x = 1.0;\n`endif\n  analog begin\n    \$strobe(\"to see more, uncomment \\\"`define PP12_Y\\\" in the file\");\n    I(a) <+ g*V(a);\n  end\nendmodule\n"
set rd [safe veriloga_read $D/pp/pp12.va]
set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
check {V2405-P14 a directive's word inside a string (of an attribute, of a $strobe) is text: nothing is refused, and no macro is defined by it} \
  [list [dg $rd bad] [dg $m params] [dg $m bad]] [list {} g {}]
# R524: the refusals of the reader that had no row
put $D/pp/pp13.va "module pp13(a);\n  inout a; electrical a;\n  parameter real g = 1.0; `ifdef PP13_X\n  parameter real x = 1.0;\n`endif\n  analog I(a) <+ g*V(a);\nendmodule\n"
check {V2405-P15 a directive behind other text of its line (not in a string) is not read: the file, the line and the cure} \
  [dg [safe veriloga_read $D/pp/pp13.va] bad] \
  [list $D/pp/pp13.va 3 "holds the directive `ifdef behind other text of its line: the netlister does not read what follows it as the compiler does" "Put the directive on a line of its own"]
put $D/pp/pp14.va "`define PP14_X 1\n`undef PP14_X parameter\nmodule pp14(a);\n  inout a; electrical a;\n  analog I(a) <+ V(a);\nendmodule\n"
check {V2405-P16 other text behind an `undef on its line is not read: the file, the line and the cure} \
  [dg [safe veriloga_read $D/pp/pp14.va] bad] \
  [list $D/pp/pp14.va 2 "holds other text behind the directive `undef: the netlister does not read that line as the compiler does" "Put the directive on a line of its own"]
put $D/pp/pp15.va "`include \"pp15_a.vams\"\nmodule pp15(a);\n  inout a; electrical a;\n  analog I(a) <+ V(a);\nendmodule\n"
put $D/pp/pp15_a.vams "`include \"pp15.va\"\n"
check {V2405-P17 a file that includes a file that is being read already (itself, through another) is refused, not read without end: the file, the line and the cure} \
  [dg [safe veriloga_read $D/pp/pp15.va] bad] \
  [list $D/pp/pp15_a.vams 1 "includes \"pp15.va\", a file that is being read already" "Take that include out"]
put $D/pp/pp16.va "`include \"pp16_a.vams\"\nmodule pp16(a);\n  inout a; electrical a;\n  analog I(a) <+ V(a);\nendmodule\n"
put $D/pp/pp16_a.vams "`define PP16_X 1\n"
catch {file attributes $D/pp/pp16_a.vams -permissions 0000}
if {[file readable $D/pp/pp16_a.vams]} {
  skip {V2405-P18} {the row needs a file this user cannot read (it runs as a user whom no permission stops)}
} else {
  set b [dg [safe veriloga_read $D/pp/pp16.va] bad]
  check {V2405-P18 an included file that cannot be read is refused: the file and the cure} \
    [list [lrange $b 0 1] [string match {cannot be read (*} [lindex $b 2]] [lindex $b 3]] [list [list $D/pp/pp16_a.vams 0] 1 "Make the file readable"]
}
catch {file attributes $D/pp/pp16_a.vams -permissions 0644}
put $D/pp/pp3.va "module pp3(a);\n  inout a; electrical a;\n  `NOWHERE\n  analog I(a) <+ V(a);\nendmodule\n"
set rd [safe veriloga_read $D/pp/pp3.va]
set m [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0]
put $D/pp/pp4.va "module pp4(a);\n  inout a; electrical a;\n  analog I(a) <+ `NOWHERE * V(a);\nendmodule\n"
set rd4 [safe veriloga_read $D/pp/pp4.va]
set m4 [lindex [safe veriloga_modules [dg $rd4 text] [dg $rd4 marks] [dg $rd4 std]] 0]
check {V2405-P9 a macro no file defines: marked where a port or a parameter can be declared (file and line), not inside the analog block} \
  [list [lrange [dg $m bad] 0 1] [dg $m4 bad]] [list [list $D/pp/pp3.va 3] {}]

# ================================================================================ L: the view
check {V2405-L1 a nested library of a registry file: the view of the symbol vlib/vamp.sym} \
  [safe cellview_sibling_path vlib/vamp.sym veriloga] $F/vlib/vamp/veriloga/vamp.va
put $D/flat/famp.sym [symbol_text {{in in} {out out}} {{gain 2} {offset 0}}]
put $D/flat/famp.va [string map {vamp famp} $VAMP]
set t $HEAD
append t "C {devices/vsource.sym} -300 0 0 0 {name=V1 value=1.5}\nC {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\n"
append t "C {devices/lab_pin.sym} -300 -30 0 0 {name=l1 lab=in}\nC {famp.sym} 0 0 0 0 {name=x1 gain=5}\n"
append t "C {devices/lab_pin.sym} -80 0 0 0 {name=l2 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l3 lab=out}\n"
put $D/flat/tb_famp.sch $t
check {V2405-L2 a flat folder of the search path: the file beside the symbol} \
  [safe cellview_sibling_path famp.sym veriloga] $D/flat/famp.va
mkcell vext {{in in} {out out}} {{gain 2}} {}
put $D/slib/vext/veriloga/vext.vams [string map {vamp vext} $VAMP]
check {V2405-L3 a view written as a .vams file is the cell's Verilog-A view} \
  [safe cellview_sibling_path slib/vext.sym veriloga] $D/slib/vext/veriloga/vext.vams
mkcell vtwo {{in in} {out out}} {{gain 2}} [string map {vamp vtwo} $VAMP]
put $D/slib/vtwo/veriloga/vtwo.osdi "a file of another kind beside the view's own\n"
check {V2405-L4 a view folder that holds another file beside <cell>.va still gives the .va} \
  [safe cellview_sibling_path slib/vtwo.sym veriloga] $D/slib/vtwo/veriloga/vtwo.va
check {V2405-L5 the compiled file is named after library and cell, in the netlist folder} \
  [safe veriloga_compiled_file $F/vlib/vamp/veriloga/vamp.va $D/net] $D/net/vlib__vamp.osdi

# ================================================================================ K: what does not move
# written by the code before (V2405_GOLD_OUT), compared here
mkcell vboth {{in in} {out out}} {{gain 2} {offset 0}} [string map {vamp vboth} $VAMP] gain=3
set t $HEAD
append t "C {devices/ipin.sym} -100 0 0 0 {name=p1 lab=in}\nC {devices/opin.sym} 200 0 0 0 {name=p2 lab=out}\n"
append t "C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=in}\n"
append t "C {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=out}\n"
put $D/slib/vboth/schematic/vboth.sch $t
set golds {}
foreach type {verilog vhdl spectre tedax} { lappend golds [list tb_vamp_$type [bench vamp] $type 0] }
lappend golds [list tb_vamp_lvs [bench vamp] spice 1]
lappend golds [list tb_vboth_spice [sbench vboth] spice 0]
set kn 0
foreach g $golds {
  lassign $g gname sch type lvs
  incr kn
  if {$lvs} { set ::lvs_netlist 1 }
  set r [netlist_of $sch $type $D/gold $gname.net]
  set ::lvs_netlist 0
  set txt [plain [lindex $r 0]]
  if {$gold_out ne {}} { put $gold_out/$gname.net $txt ; continue }
  set want {}
  catch {set want [get $GOLD/$gname.net]}
  check "V2405-K$kn the netlist $gname is byte for byte what the code before wrote ([string length $want] bytes)" \
    [expr {$want ne {} && $txt eq $want}] 1
}
# ---- R449: a block that NO placement netlists from is written as the code before wrote it,
# hierarchical and flat: a cell with a Verilog-A view and no schematic whose only placement
# names a schematic of its own (kia), or is left out of the netlist (kig); the same with a
# view that does not compile (kic). The compiler is never asked.
mkcell kbody {{in in} {out out}} {{gain 2}} {}
put $D/slib/kbody/schematic/kbody.sch $t
mkcell kia {{in in} {out out}} {{gain 2}} [string map {vamp kia} $VAMP] schematic=slib/kbody.sch
mkcell kig {{in in} {out out}} {{gain 2}} [string map {vamp kig} $VAMP] spice_ignore=true
mkcell kic {{in in} {out out}} {{gain 2}} "module kic(in, out);\n  this is no Verilog-A\n" schematic=slib/kbody.sch
set usaid {}
set un 0
foreach c {kia kig kic} {
  foreach flat {0 1} {
    set gname tb_${c}_[expr {$flat ? {flat} : {hier}}]
    incr un
    set ::flat_netlist $flat
    set r [netlist_of [sbench $c] spice $D/ugold $gname.net]
    set ::flat_netlist 0
    set txt [plain [lindex $r 0]]
    lappend usaid [list $gname [lindex $r 1] [plain [lsearch -all -inline -regexp [split [lindex $r 2] \n] {^(Error|Warning: Symbol)}]]]
    if {$gold_out ne {}} { put $gold_out/$gname.net $txt ; continue }
    set want {}
    catch {set want [get $GOLD/$gname.net]}
    check "V2405-U$un the netlist $gname, whose cell's own block no placement uses, is byte for byte what the code before wrote ([string length $want] bytes)" \
      [expr {$want ne {} && $txt eq $want}] 1
  }
}
if {$gold_out ne {}} {
  put $gold_out/unused_said.txt "[join $usaid \n]\n"
  puts "V2405_GOLD_OUT: the netlists of this build are in $gold_out ; nothing was compared"
  exit 0
}
check {V2405-U7 and for each the netlister answers and says what the code before answered and said} \
  [expr {"[join $usaid \n]\n" eq [get $GOLD/unused_said.txt]}] 1
check {V2405-U8 nothing was compiled for them, and no compiler's words were kept} [glob -nocomplain -tails -directory $D/ugold *.osdi*] {}
check {V2405-K7 the cell that has a schematic too is netlisted from it: no compiled device, no load line, nothing compiled} \
  [list [llength [lines_of [get $D/gold/tb_vboth_spice.net] {N1 *}]] [llength [lines_of [get $D/gold/tb_vboth_spice.net] {pre_osdi*}]] \
        [llength [lines_of [get $D/gold/tb_vboth_spice.net] {R1 in out 1k*}]] [llength [glob -nocomplain $D/gold/*.osdi]]] {0 0 1 0}

# ================================================================================ R: refusals that need no compiler
# each: the Error line, how many Error lines, the `.subckt` lines of the cell in the file, the answer
proc refusal {sch cell {dir {}}} {
  set r [netlist_of $sch spice $dir]
  lassign $r text ans msg
  set errs [lines_of $msg {Error: *}]
  return [list [lindex $errs 0] [llength $errs] [llength [lines_of $text ".subckt $cell *"]] $ans \
            [llength [lines_of $text "* the subcircuit $cell is NOT written*"]]]
}
set PRE "Error: Symbol slib/%s.sym: cell '%s' has no schematic and a Verilog-A view ($D/slib/%s/veriloga/%s.va)"
proc pre {cell} { return [format $::PRE $cell $cell $cell $cell] }
set END {No subcircuit is written for '%s'.}

mkcell rport {{in in} {out out}} {{gain 2}} [string map {{module rport(in, out)} {module rport(in, out, ref)} {electrical in, out;} {electrical in, out, ref; inout ref;}} [string map {vamp rport} $VAMP]]
check {V2405-R1 a port that is no pin: one Error line that names the cell, the port and the cure; no subcircuit; the netlist answers 1} \
  [refusal [sbench rport] rport] \
  [list "[pre rport], and port 'ref' of module 'rport' is no pin of the symbol. Give the symbol a pin of that name and width, or take the port out of the view, then netlist again. [format $END rport]" 1 0 1 1]
mkcell rpin {{in in} {out out} {extra inout}} {{gain 2}} [string map {vamp rpin} $VAMP]
check {V2405-R2 a pin that is no port: one Error line that names the cell, the pin and the cure; no subcircuit} \
  [refusal [sbench rpin] rpin] \
  [list "[pre rpin], and the symbol's pin 'extra' is no port of module 'rpin'. Give the module a port of that name and width, or take the pin off the symbol, then netlist again. [format $END rpin]" 1 0 1 1]
mkcell rname {{in in} {out out}} {{gain 2}} [string map {vamp other} $VAMP]
check {V2405-R3 no module of the cell's name: one Error line that names the cell, what the view holds and the cure; no subcircuit} \
  [refusal [sbench rname] rname] \
  [list "[pre rname] that holds no module named 'rname' (it holds: other). Name the module as the cell, then netlist again. [format $END rname]" 1 0 1 1]
mkcell rwide {{in in} {{D[3:0]} out}} {} "module rwide(in, D);\n input in;\n output \[7:0\] D;\n electrical in;\n electrical \[7:0\] D;\n analog begin end\nendmodule\n"
check {V2405-R4 a bus port wider than its pin: one Error line that names the port's bit that is no pin} \
  [refusal [sbench rwide] rwide] \
  [list "[pre rwide], and port 'D\[7:0\]' of module 'rwide' (its bit 4) is no pin of the symbol. Give the symbol a pin of that name and width, or take the port out of the view, then netlist again. [format $END rwide]" 1 0 1 1]
mkcell rrange {{in in} {{D[3:0]} out}} {} "module rrange(in, D);\n parameter integer N = 4;\n input in;\n output \[N-1:0\] D;\n electrical in;\n electrical \[N-1:0\] D;\n analog begin end\nendmodule\n"
check {V2405-R5 a range that is not two plain numbers: one Error line that names the port and the cure} \
  [refusal [sbench rrange] rrange] \
  [list "[pre rrange], and the range of port 'D' of module 'rrange' is not written as two plain numbers: its bits cannot be put on the symbol's pins. Write the range in numbers (\[3:0\]), then netlist again. [format $END rrange]" 1 0 1 1]
# a flat netlist
set ::flat_netlist 1
check {V2405-R16 a flat netlist cannot hold the cell: one Error line that names the cell and the entry to untick; no subcircuit} \
  [lrange [refusal [bench vamp] vamp $D/flatnl] 0 3] \
  [list "Error: Symbol vlib/vamp.sym: cell 'vamp' has no schematic and a Verilog-A view ($F/vlib/vamp/veriloga/vamp.va), and a flat netlist cannot hold it: the device and the model of a compiled module are not flattened. Untick Options > Netlist format / Symbol mode > Flat netlist, then netlist again. [format $END vamp]" 1 0 1]
set ::flat_netlist 0
# the compiler is not there
set keep_cc {} ; catch {set keep_cc $::veriloga_compiler}
set ::veriloga_compiler no_such_compiler_2405
set VPRE "Error: Symbol vlib/vamp.sym: cell 'vamp' has no schematic and a Verilog-A view ($F/vlib/vamp/veriloga/vamp.va)"
check {V2405-R6 the compiler is not found: one Error line that names the cell, the compiler and the variable that names it; no subcircuit} \
  [refusal [bench vamp] vamp $D/nocc] \
  [list "$VPRE, and the compiler 'no_such_compiler_2405' was not found on PATH. Install it, or name the compiler in the Tcl variable veriloga_compiler (in your xschemrc), then netlist again. [format $END vamp]" 1 0 1 1]
check {V2405-R7 a refusal leaves no compiled file and no part of one in the netlist folder} \
  [lsort [glob -nocomplain -tails -directory $D/nocc *]] {tb_vamp_spice.net}
check {V2405-R8 the refusal is in the text of the ERC window, as the netlister's other errors are} \
  [llength [lines_of [safe xschem get infowindow_text] "$VPRE, and the compiler*"]] 1
# ASE-L: ase::run's netlist step (ase::netlist_in_place) ends with the netlister's sentence
xschem load [bench vamp]
set st [safe ase::state_default]
catch {
  dict set st design {lib vlib cell tb_vamp view schematic}
  dict set st rundir $D/aseno
}
set arc [catch {ase::run $st} amsg]
check {V2405-R17 an ASE-L run of the bench ends at the netlist with the netlister's sentence: no simulator is started, no log of a run is written} \
  [list $arc [string match "$VPRE, and the compiler 'no_such_compiler_2405' was not found on PATH. Install it,*" $amsg] \
        [glob -nocomplain -tails -directory $D/aseno *_ase.log *_ase.spice]] {1 1 {}}
# a compiler that fails, and one that does not end: stand-ins, so that the rows run on every machine
put $D/bin/failcc "#!/bin/sh\nfor k in 1 2 3 4 5 6 7 8 9; do echo \"stand-in error line \$k\" >&2; done\nexit 1\n"
put $D/bin/slowcc "#!/bin/sh\nsleep 20\n"
catch {file attributes $D/bin/failcc -permissions 0755 ; file attributes $D/bin/slowcc -permissions 0755}
set ::veriloga_compiler $D/bin/failcc
set r [netlist_of [bench vamp] spice $D/failcc]
set msg [split [lindex $r 2] \n]
set k [lsearch -glob $msg "Error: *"]
check {V2405-R9 a compile that fails: one Error line that names the cell, the cure and the file of the compiler's whole words, then its first six lines of nine, indented} \
  [list [lindex $msg $k] [lrange $msg [expr {$k + 1}] [expr {$k + 6}]] [llength [lsearch -all -glob $msg {*stand-in error line*}]] \
        [llength [lines_of [lindex $r 0] {.subckt vamp *}]] [lindex $r 1]] \
  [list "$VPRE that does not compile. Correct the view, then netlist again. [format $END vamp] The compiler ($D/bin/failcc) said (all of it: $D/failcc/vlib__vamp.osdi.log):" \
     [list {    stand-in error line 1} {    stand-in error line 2} {    stand-in error line 3} {    stand-in error line 4} {    stand-in error line 5} {    stand-in error line 6}] 6 0 1]
check {V2405-R18 the file it names holds all nine lines, and nothing of Tcl's own} \
  [list [llength [lsearch -all -glob [split [get $D/failcc/vlib__vamp.osdi.log] \n] {stand-in error line ?}]] [regexp {child process} [get $D/failcc/vlib__vamp.osdi.log]] [regexp {child process} [lindex $r 2]]] {9 0 0}
# a compiler that leaves a part of its file and fails (R451)
put $D/bin/partcc "#!/bin/sh\necho part > \"\$3\"\necho \"stand-in: gave up\" >&2\nexit 1\n"
catch {file attributes $D/bin/partcc -permissions 0755}
set ::veriloga_compiler $D/bin/partcc
set r [netlist_of [bench vamp] spice $D/partcc]
check {V2405-R19 a compiler that fails after it wrote a part of its file: no part and no compiled file is left, the answer is 1} \
  [list [lsort [glob -nocomplain -tails -directory $D/partcc *]] [lindex $r 1]] {{tb_vamp_spice.net vlib__vamp.osdi.log} 1}
if {$have_to} {
  set ::veriloga_compiler $D/bin/slowcc
  set ::veriloga_compile_timeout 1
  set t0 [clock milliseconds]
  check {V2405-R10 a compile that does not end is stopped: one Error line that names the time and its variable} \
    [lrange [refusal [bench vamp] vamp $D/slowcc] 0 3] \
    [list "$VPRE, and the compiler '$D/bin/slowcc' did not end in time (the Tcl variable veriloga_compile_timeout: 1 s). Correct the view or set a longer time, then netlist again. [format $END vamp]" 1 0 1]
  check {V2405-R11 and the netlist came back within ten seconds of a compiler that sleeps twenty} \
    [expr {[clock milliseconds] - $t0 < 10000}] 1
  set ::veriloga_compile_timeout 120
} else {
  skip {V2405-R10, V2405-R11} {2 rows need the program `timeout`, which bounds the compile}
}
if {$keep_cc eq {}} { unset -nocomplain ::veriloga_compiler } else { set ::veriloga_compiler $keep_cc }

# ================================================================================ N, S, D: with the compiler
if {!$have_cc} {
  skip {V2405-N1 to V2405-N34, V2405-S1 to V2405-S17, V2405-D1, V2405-D2, V2405-R12 to V2405-R15, V2405-R20 to V2405-R29, V2405-U9 to V2405-U12} \
    "the rows that compile a view need the compiler openvaf-r on PATH (or the one ::veriloga_compiler names)"
} else {
  set r [netlist_of [bench vamp] spice]
  lassign $r text ans msg
  set body [lrange [split $text \n] [lsearch -glob [split $text \n] {.subckt vamp *}] end]
  check {V2405-N1 the bench of vamp: the .subckt line with the multiplier's 1, the view's comment, ONE device that takes the multiplier, ONE model with the symbol's parameters that the module has, .ends} \
    [lrange $body 0 4] \
    [list {.subckt vamp in out  gain=2 offset=0 m={1}} "* the Verilog-A view of cell vamp: $F/vlib/vamp/veriloga/vamp.va" \
       {N1 in out vamp_va m={m}} {.model vamp_va vamp gain={gain} offset={offset}} {.ends}]
  check {V2405-N2 the load line stands once, between the marker lines, with the whole path of the compiled file in the netlist folder} \
    [list [lines_of $text {pre_osdi*}] [string first "**** begin user architecture code\n.control\npre_osdi $D/net/vlib__vamp.osdi\n.endc\n**** end user architecture code\n" $text] ] \
    [list [list "pre_osdi $D/net/vlib__vamp.osdi"] [expr {[string first {**** begin user architecture code} $text]}]]
  check {V2405-N3 the netlist answers 0 and no Error line is said} [list $ans [llength [lines_of $msg {Error:*}]]] {0 0}
  check {V2405-N4 the instance lines are what they were: a value set on an instance, and the symbol's own} \
    [lines_of $text {x? in o? vamp *}] {{x1 in o1 vamp gain=3 offset=0} {x2 in o2 vamp gain=2 offset=0}}
  set vv $F/vlib/vamp/veriloga/vamp.va
  check {V2405-N5 the compiled file and its note are in the netlist folder: the note holds the view with its size and a sum of its text, the standard header it passed over, and on its last line the compiler with its size and time} \
    [list [file isfile $D/net/vlib__vamp.osdi] [regexp "^[string map {. \\.} $vv]\t[file size $vv]\t\[0-9a-f\]{8}\ndisciplines.vams\t-1\t-\ncompiler\t/\[^\t\n\]+\t\[0-9\]+\t\[0-9\]+\n\$" [get $D/net/vlib__vamp.osdi.from]]] {1 1}
  # made again only when it must be (R447): by what the files hold, not by their times
  setmt $D/net/vlib__vamp.osdi [expr {[mt $vv] - 10}]
  set t1 [mt $D/net/vlib__vamp.osdi]
  netlist_of [bench vamp] spice
  check {V2405-N6 a compiled file whose view holds what it held is not made again, whatever the two files' times} [expr {$t1 > 0 && [mt $D/net/vlib__vamp.osdi] == $t1}] 1
  put $D/net/vlib__vamp.osdi.from "/another/folder/vamp.va\t[file size $vv]\t00000000\ndisciplines.vams\t-1\t-\n"
  setmt $D/net/vlib__vamp.osdi [expr {[mt $vv] + 10}]
  set t1 [mt $D/net/vlib__vamp.osdi]
  netlist_of [bench vamp] spice
  check {V2405-N8 a compiled file made from another file of that name is made again} \
    [list [expr {[mt $D/net/vlib__vamp.osdi] != $t1}] [lindex [split [get $D/net/vlib__vamp.osdi.from] \t] 0]] [list 1 $vv]
  # a view that takes a value from a file it includes
  set VINC "`include \"disciplines.vams\"\n`include \"vinc_k.vams\"\nmodule vinc(in, out);\n  input in; output out; electrical in, out;\n  parameter real gain = 2.0;\n  analog V(out) <+ `VINC_K * gain * V(in);\nendmodule\n"
  mkcell vinc {{in in} {out out}} {{gain 2}} $VINC
  set vk $D/slib/vinc/veriloga/vinc_k.vams
  set vo $D/net/slib__vinc.osdi
  put $vk "`define VINC_K 10.0\n"
  set r [netlist_of [sbench vinc] spice]
  set vinc_first [list [lindex $r 1] [file isfile $vo]]
  file copy -force $vo $D/vinc_10.osdi
  put $vk "`define VINC_K 100.0\n"
  setmt $vo [expr {[clock seconds] + 1000}]
  set t1 [mt $vo]
  set r [netlist_of [sbench vinc] spice]
  set vinc_net [lindex $r 0]
  check {V2405-N7 an included file changed, the view untouched and the compiled file newer than both: made again, and the note holds the file as it is now} \
    [list $vinc_first [expr {[mt $vo] != $t1}] [lindex [split [string trim [get $vo.from]] \n] 2] [lindex $r 1]] \
    [list {0 1} 1 "$vk\t[file size $vk]\t[safe veriloga_sum [get $vk]]" 0]
  # the view put back as an older file of the same size
  put $D/slib/vinc/veriloga/vinc.va [string map {{gain = 2.0} {gain = 4.0}} $VINC]
  setmt $D/slib/vinc/veriloga/vinc.va 1000000000
  setmt $vo [expr {[clock seconds] + 1000}]
  set t1 [mt $vo]
  set r [netlist_of [sbench vinc] spice]
  check {V2405-N16 the view put back as an older file of the same size and another text: made again} \
    [list [expr {[mt $vo] != $t1}] [lindex $r 1]] {1 0}
  # nothing changed: nothing is compiled (the compiled file keeps the time it is given here)
  set keep2 {} ; catch {set keep2 $::veriloga_compiler}
  setmt $vo [expr {[clock seconds] - 500}]
  set t1 [mt $vo]
  set a3 {}
  foreach k {1 2 3} { lappend a3 [lindex [netlist_of [sbench vinc] spice] 1] }
  check {V2405-N17 three netlists with nothing changed compile nothing: each answers 0 and the compiled file is the file it was} \
    [list $a3 [expr {[mt $vo] == $t1}]] {{0 0 0} 1}
  # R523: the note names the compiler. Two stand-ins that count their runs and hand on to the compiler
  proc runs_of {f} { return [llength [split [string trim [get $f]] \n]] }
  foreach k {1 2} {
    put $D/bin/cc$k "#!/bin/sh\necho run >> $D/bin/cc$k.runs\nexec [lindex $cc 0] \"\$@\"\n"
    catch {file attributes $D/bin/cc$k -permissions 0755}
    setmt $D/bin/cc$k [expr {[clock seconds] - 1000}]
  }
  set ::veriloga_compiler $D/bin/cc1
  set got {}
  lappend got [lindex [netlist_of [sbench vinc] spice] 1] [runs_of $D/bin/cc1.runs]
  lappend got [lindex [netlist_of [sbench vinc] spice] 1] [runs_of $D/bin/cc1.runs]
  setmt $D/bin/cc1 [expr {[clock seconds] - 900}]
  lappend got [lindex [netlist_of [sbench vinc] spice] 1] [runs_of $D/bin/cc1.runs]
  set ::veriloga_compiler $D/bin/cc2
  lappend got [lindex [netlist_of [sbench vinc] spice] 1] [runs_of $D/bin/cc1.runs] [runs_of $D/bin/cc2.runs]
  check {V2405-N29 the compiled file is made again when the compiler is another program (once), not at the next netlist, again when that program's file has another time (an update), and again for a second program; the note's last line names the compiler in use with its size and time} \
    [list $got [lindex [split [string trim [get $vo.from]] \n] end]] \
    [list {0 1 0 1 0 2 0 2 1} "compiler\t$D/bin/cc2\t[file size $D/bin/cc2]\t[mt $D/bin/cc2]"]
  # R522: the read of a view is kept while none of its files moves
  set ::nread 0
  proc count_read args { incr ::nread }
  catch {trace add execution veriloga_read enter count_read}
  mkcell vkeep {{in in} {out out}} {{gain 2}} [string map {vinc vkeep VINC VKEEP} $VINC]
  set kk $D/slib/vkeep/veriloga/vkeep_k.vams
  set ko $D/net/slib__vkeep.osdi
  put $kk "`define VKEEP_K 10.0\n"
  foreach f [list $D/slib/vkeep/veriloga/vkeep.va $kk] { setmt $f [expr {[clock seconds] - 100}] }
  set got {}
  lappend got [lindex [netlist_of [sbench vkeep] spice] 1] $::nread
  lappend got [lindex [netlist_of [sbench vkeep] spice] 1] $::nread
  check {V2405-N30 a view whose files have not moved is read once: four netlists, one read} $got {0 1 0 1}
  # the included file changed: same size, another time (now)
  put $kk "`define VKEEP_K 20.0\n"
  set t1 [mt $ko] ; setmt $ko [expr {$t1 - 50}] ; set t1 [mt $ko]
  set n0 $::nread
  set a [lindex [netlist_of [sbench vkeep] spice] 1]
  check {V2405-N31 an included file changed with the same size is seen by its time: read again and compiled again; and a file changed less than two seconds ago is not trusted, so the netlist behind it reads once more} \
    [list $a [expr {$::nread - $n0}] [expr {[mt $ko] != $t1}] [lindex [split [string trim [get $ko.from]] \n] 2]] \
    [list 0 2 1 "$kk\t[file size $kk]\t[safe veriloga_sum [get $kk]]"]
  catch {trace remove execution veriloga_read enter count_read}
  set ::veriloga_compiler $D/bin/failcc
  # the included file gone: refused with the file and the line
  file rename -force $vk $vk.away
  check {V2405-R20 an included file that is gone: one Error line that names the file, the line and the cure; no subcircuit} \
    [lrange [refusal [sbench vinc] vinc] 0 3] \
    [list "[pre vinc], and $D/slib/vinc/veriloga/vinc.va, line 2, includes the file \"vinc_k.vams\", which is not found beside it or beside the view. Put the file there, then netlist again. [format $END vinc]" 1 0 1]
  file rename -force $vk.away $vk
  if {$keep2 eq {}} { unset -nocomplain ::veriloga_compiler } else { set ::veriloga_compiler $keep2 }
  set r [netlist_of [sbench vinc] spice]
  check {V2405-R21 the cure followed (the file put back): the subcircuit is written and the answer is 0} \
    [list [llength [lines_of [lindex $r 0] {.subckt vinc *}]] [lindex $r 1]] {1 0}
  # R448: parameters from a macro of an included file, a second name, a range of a macro
  mkcell vpp {{in in} {{d[1:0]} out}} {{gain 3} {h 2}} [string map {pp1 vpp PP1 VPP} [get $D/pp/pp1.va]]
  put $D/slib/vpp/veriloga/vpp_decl.vams [string map {PP1 VPP} [get $D/pp/pp1_decl.vams]]
  set r [netlist_of [sbench vpp] spice]
  set vpp_net [lindex $r 0]
  check {V2405-N18 the cell whose parameters come from a macro of an included file: both reach the model, `gain` by the module's own name `g`; nothing is said to be lost; the bus of a range written with a macro is on its bits} \
    [list [lines_of [lindex $r 0] {.model *}] [lines_of [lindex $r 0] {N1 *}] [llength [lines_of [lindex $r 2] {Warning: Symbol*}]] [lindex $r 1]] \
    {{{.model vpp_va vpp g={gain} h={h}}} {{N1 in d[0] d[1] vpp_va m={m}}} 0 0}
  mkcell rown {{in in} {out out}} {{gain 2} {extra 1}} [string map {vamp rown {parameter real offset} "`ifdef __OPENVAF__\n  parameter real extra = 1.0;\n`endif\n  parameter real offset"} $VAMP]
  set r [netlist_of [sbench rown] spice]
  check {V2405-R22 a view that tests the compiler's own macro where a parameter is declared is netlisted as the compiler reads it: the parameter of that branch reaches the model line, nothing is refused and nothing is said of it} \
    [list [lines_of [lindex $r 0] {.model *}] [llength [lines_of [lindex $r 2] {Error:*}]] [llength [lines_of [lindex $r 2] {*extra*}]] [lindex $r 1]] \
    {{{.model rown_va rown gain={gain} extra={extra}}} 0 0 0}
  set ::veriloga_compiler_macros {}
  set r [netlist_of [sbench rown] spice]
  unset -nocomplain ::veriloga_compiler_macros
  check {V2405-R23 with the list of the compiler's macros emptied the netlister takes the other branch: the symbol's `extra` is said to be no parameter of the module} \
    [list [lines_of [lindex $r 0] {.model *}] [llength [lines_of [lindex $r 2] {Warning: Symbol slib/rown.sym: extra is a parameter of the symbol and no parameter of module 'rown'*}]] [lindex $r 1]] \
    {{{.model rown_va rown gain={gain}}} 1 0}
  # R450: the sentences
  mkcell rstr {{in in} {out out}} {{gain 2} {label abc}} [string map {vamp rstr {parameter real offset} "parameter string label = \"x\";\n  parameter real offset"} $VAMP]
  check {V2405-R24 a string parameter that the symbol sets: one Error line (a subcircuit cannot hand a string down) with the cure; no subcircuit} \
    [lrange [refusal [sbench rstr] rstr] 0 3] \
    [list "[pre rstr], and parameter 'label' of module 'rstr' is a string: a SPICE subcircuit cannot hand a string down, and ngspice ends on the symbol's 'label'. Take 'label' off the symbol (the module's own value then holds), then netlist again. [format $END rstr]" 1 0 1]
  mkcell rcp {{in in} {out out}} {{gain 2} {GAIN 5}} [string map {vamp rcp {parameter real offset} "parameter real GAIN = 1.0;\n  parameter real offset"} $VAMP]
  check {V2405-R25 two parameters that differ only in the case of their letters: one Error line that names both; no subcircuit} \
    [lrange [refusal [sbench rcp] rcp] 0 3] \
    [list "[pre rcp], and the parameters 'gain' and 'GAIN' of module 'rcp' differ only in the case of their letters: ngspice reads the two as ONE name, and one value would be lost. Rename one of them in the view and on the symbol, then netlist again. [format $END rcp]" 1 0 1]
  mkcell rcpin {{IN in} {out out}} {{gain 2}} [string map {vamp rcpin} $VAMP]
  set r [netlist_of [sbench rcpin] spice]
  check {V2405-R26 a pin and a port that differ only in the case of their letters: the Error line names both spellings} \
    [list [lindex [lines_of [lindex $r 2] {Error: Symbol*}] 0] [llength [lines_of [lindex $r 2] {Error: Symbol*}]] [llength [lines_of [lindex $r 0] {.subckt rcpin *}]] [lindex $r 1]] \
    [list "[pre rcpin], and port 'in' of module 'rcpin' is no pin of the symbol (the symbol has the pin 'IN': names are compared as written, and 'in' is another name). Give the symbol a pin of that name and width, or take the port out of the view, then netlist again. [format $END rcpin]" 1 0 1]
  mkcell vcase {{in in} {out out}} {{Gain 3}} [string map {vamp vcase} $VAMP]
  set r [netlist_of [sbench vcase] spice]
  check {V2405-N19 a parameter of the symbol that the module has in other letters: the Warning names both spellings} \
    [list [lines_of [lindex $r 2] {Warning: Symbol*}] [lindex $r 1]] \
    [list [list "Warning: Symbol slib/vcase.sym: Gain is a parameter of the symbol and no parameter of module 'vcase' ($D/slib/vcase/veriloga/vcase.va): a value set for it on an instance reaches nothing. The module has 'gain' (the symbol writes 'Gain'): names are compared as written."] 0]
  mkcell vfun {{in in} {out out}} {{gain 2}} [string map {vamp vfun {analog begin} "analog function real twice;\n    input out; real out;\n    begin twice = 2*out; end\n  endfunction\n  analog begin"} $VAMP]
  set r [netlist_of [sbench vfun] spice]
  check {V2405-N20 a function of the module whose argument has the name of a port: its `input` is no direction of the port, nothing is said} \
    [list [llength [lines_of [lindex $r 2] {Warning: Symbol*}]] [llength [lines_of [lindex $r 0] {N1 in out vfun_va m=*}]] [lindex $r 1]] {0 1 0}
  # a pin that the symbol's format leaves out: the sentence, and its cure followed
  set st [string map [list "@name @pinlist @symname" "@name @@in @@out @symname"] [symbol_text {{in in} {out out} {aux inout}} {{gain 2}}]]
  put $D/slib/rfmt/symbol/rfmt.sym $st
  put $D/slib/rfmt/veriloga/rfmt.va [string map {vamp rfmt} $VAMP]
  put $D/slib/tb_rfmt/schematic/tb_rfmt.sch [bench_text rfmt {{in in} {out out}} {}]
  check {V2405-R27 a pin that the symbol's format leaves off the subcircuit line: one Error line that names the pin and two cures; no subcircuit} \
    [lrange [refusal [sbench rfmt] rfmt] 0 3] \
    [list "[pre rfmt], and the symbol's pin 'aux' is not on the subcircuit line (the symbol's 'format' leaves it out), so it cannot reach the module. Give the pin spice_ignore=true if it is to stay out of the netlist, or put it into the symbol's 'format' and give the module a port of its name, then netlist again. [format $END rfmt]" 1 0 1]
  put $D/slib/rfmt/symbol/rfmt.sym [string map {{name=aux dir=inout} {name=aux dir=inout spice_ignore=true}} $st]
  set r [netlist_of [sbench rfmt] spice]
  set rfmt_net [lindex $r 0]
  check {V2405-R28 its first cure followed (spice_ignore=true on the pin): the subcircuit is written and the answer is 0} \
    [list [lines_of [lindex $r 0] {N1 *}] [lindex $r 1]] {{{N1 in out rfmt_va m={m}}} 0}
  # a symbol that names a schematic of its own that is not there, and whose cell has a view
  mkcell vnamed {{in in} {out out}} {{gain 2}} [string map {vamp vnamed} $VAMP]
  put $D/slib/vnamed/symbol/vnamed.sym [string map [list "template=" "schematic=slib/vgone.sch\ntemplate="] [get $D/slib/vnamed/symbol/vnamed.sym]]
  set r [netlist_of [sbench vnamed] spice]
  set w [lindex [lines_of [lindex $r 2] {Warning: Symbol slib/vnamed.sym: the schematic it names*}] 0]
  set w1 {Warning: Symbol slib/vnamed.sym: the schematic it names (slib/vgone.sch) is not there (}
  set w2 "slib/vgone.sch); the cell's Verilog-A view ($D/slib/vnamed/veriloga/vnamed.va) is its body."
  check {V2405-N22 a symbol that names a schematic of its own that is not there, of a cell with a view: the view is its body and one Warning says which schematic is missing} \
    [list [string range $w 0 [expr {[string length $w1] - 1}]] [string range $w end-[expr {[string length $w2] - 1}] end] \
          [llength [lines_of [lindex $r 0] {N1 in out vnamed_va m={m}}]] [lindex $r 1]] \
    [list $w1 $w2 1 0]
  # a netlist folder whose path the simulator cannot read in the load line
  check {V2405-R29 a netlist folder with an apostrophe in its path: one Error line that names the folder and the cure; no subcircuit} \
    [lrange [refusal [bench vamp] vamp "$D/it's"] 0 3] \
    [list "$VPRE, and the netlist folder's path ($D/it's) holds a character that ngspice cannot read in the line that loads the compiled file (an apostrophe, a dollar, a semicolon; a bracket together with a blank). Set a netlist folder without it (Simulation > Set netlist Dir), then netlist again. [format $END vamp]" 1 0 1]
  # R449: the cell's own block comes up before a placement that uses it is met (the top sheet
  # places it only with a schematic of its own; a subcircuit placed after it holds a plain one)
  mkcell klate {{in in} {out out}} {{gain 2}} [string map {vamp klate} $VAMP]
  put $D/slib/kwrapl/symbol/kwrapl.sym [symbol_text {{in in} {out out}} {}]
  put $D/slib/kwrapl/schematic/kwrapl.sch "${HEAD}C {devices/ipin.sym} -300 0 0 0 {name=p1 lab=in}\nC {devices/opin.sym} -300 40 0 0 {name=p2 lab=out}\nC {slib/klate.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\n"
  set t "${HEAD}C {devices/vsource.sym} -300 0 0 0 {name=V1 value=1.5}\nC {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\nC {devices/lab_pin.sym} -300 -30 0 0 {name=l1 lab=in}\n"
  append t "C {slib/klate.sym} 0 0 0 0 {name=x1 schematic=slib/kbody.sch}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l2 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l3 lab=o1}\n"
  append t "C {slib/kwrapl.sym} 0 200 0 0 {name=x2}\nC {devices/lab_pin.sym} -80 200 0 0 {name=l4 lab=in}\nC {devices/lab_pin.sym} -80 220 0 0 {name=l5 lab=o2}\n"
  put $D/slib/tb_late/schematic/tb_late.sch $t
  xschem load $D/slib/tb_late/schematic/tb_late.sch
  file mkdir $D/late
  set ::netlist_dir $D/late
  xschem set netlist_type spice
  xschem set netlist_name tb_late.net
  set a1 [safe xschem netlist -noalert]
  set e1 [lines_of [xschem get infowindow_text] {Error: Symbol slib/klate.sym*}]
  set late_net [get $D/late/tb_late.net]
  check {V2405-U9 the cell's own block came up before a placement that uses it was met: the netlister runs its pass once more by itself, and the FIRST netlist answers 0 with no Error line of the cell, the device in the cell's subcircuit and one load line} \
    [list $a1 $e1 [llength [lines_of $late_net {N1 in out klate_va m={m}}]] [llength [lines_of $late_net {.subckt klate *}]] [llength [lines_of $late_net {pre_osdi *}]]] {0 {} 1 1 1}
  # the batch form: a program of its own for one netlist
  put $D/late/rc.tcl "set XSCHEM_LIBRARY_PATH [list $XSCHEM_LIBRARY_PATH]\nset XSCHEM_LIBRARY_DEFS [list $XSCHEM_LIBRARY_DEFS]\n"
  file mkdir $D/lateb
  set bcode 0
  if {[catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $D/late/rc.tcl -x -q -n -s -o $D/lateb -N tb_late_b.net $D/slib/tb_late/schematic/tb_late.sch >& $D/lateb/run.log}]} {
    set bcode [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : $::errorCode}]
  }
  set bnet [get $D/lateb/tb_late_b.net]
  check {V2405-U10 the same sheet netlisted by a program of its own (xschem -x -q -n -s): it exits 0 and its file holds the device in the cell's subcircuit} \
    [list $bcode [llength [lines_of $bnet {N1 in out klate_va m={m}}]] [llength [lines_of $bnet {.subckt klate *}]]] {0 1 1}
  # the top sheet's own placement of the cell switched off, a subcircuit placed after it uses it
  put $D/slib/tb_late2/schematic/tb_late2.sch [string map [list {name=x1 schematic=slib/kbody.sch} {name=x1 spice_ignore=true} "C {devices/lab_pin.sym} -80 20 0 0 {name=l3 lab=o1}\n" {}] $t]
  xschem load $D/slib/tb_late2/schematic/tb_late2.sch
  set ::netlist_dir $D/late
  xschem set netlist_type spice
  xschem set netlist_name tb_late2.net
  set a2 [safe xschem netlist -noalert]
  set e2 [lines_of [xschem get infowindow_text] {Error*}]
  set late2_net [get $D/late/tb_late2.net]
  check {V2405-U11 the top sheet's placement of the cell switched off (spice_ignore=true) and a subcircuit placed after it that uses the cell: the first netlist answers 0 and the cell's subcircuit holds the device} \
    [list $a2 $e2 [llength [lines_of $late2_net {N1 in out klate_va m={m}}]] [llength [lines_of $late2_net {.subckt klate *}]]] {0 {} 1 1}
  # two windows by turns: nothing is remembered from one netlist to the next
  if {![info exists ::has_x] || !$::has_x} {
    skip {V2405-U12} {the row opens a second window: it needs a display (the display arm runs it)}
  } else {
    set w1 [xschem get current_win_path]
    xschem load $D/slib/tb_late/schematic/tb_late.sch
    xschem new_schematic create_window {} [sbench vinc]
    set w2 [xschem get current_win_path]
    set turns {}
    foreach w [list $w1 $w2 $w1 $w2 $w1] {
      xschem new_schematic switch $w
      set nm [file rootname [file tail [xschem get schname]]]_w.net
      set ::netlist_dir $D/late
      xschem set netlist_type spice
      xschem set netlist_name $nm
      catch {file delete $D/late/$nm}
      set a [safe xschem netlist -noalert]
      set tx [get $D/late/$nm]
      lappend turns [list $a [llength [lines_of $tx {N1 in out *_va m={m}}]]]
    }
    xschem new_schematic switch $w2 ; xschem set modified 0
    xschem new_schematic destroy $w2 {}
    xschem new_schematic switch $w1
    check {V2405-U12 two windows by turns, the sheet of that order in one and another bench in the other: every netlist answers 0 and holds its device} \
      [list [expr {$w1 ne $w2}] $turns] {1 {{0 1} {0 1} {0 1} {0 1} {0 1}}}
  }
  # a view as designers write them: the standard headers, an included file with a guard of its
  # own, a constant of the standard header outside a parameter
  mkcell vcst {{in in} {out out}} {{gain 2}} "`include \"constants.vams\"\n`include \"disciplines.vams\"\n`include \"vcst_decl.vams\"\nmodule vcst(in, out);\n  input in; output out; electrical in, out;\n  `VCST_P\n  localparam real one = `P_K / `P_K;\n  analog V(out) <+ one * gain * V(in);\nendmodule\n"
  put $D/slib/vcst/veriloga/vcst_decl.vams "`ifndef __VCST_DECL__\n`define __VCST_DECL__\n`define VCST_P parameter real gain = 2.0;\n`endif\n"
  set r [netlist_of [sbench vcst] spice]
  set vcst_net [lindex $r 0]
  check {V2405-N23 a view with the standard headers, an included file guarded by a name of two underscores and a constant of the header in a localparam: netlisted, the parameter of the included file on the model line, nothing refused} \
    [list [lines_of [lindex $r 0] {.model *}] [llength [lines_of [lindex $r 2] {Error:*}]] [lindex $r 1]] {{{.model vcst_va vcst gain={gain}}} 0 0}
  # R496: a test of a macro only the compiler knows, around a statement of the analog block
  mkcell vown {{in in} {out out}} {{gain 2}} [string map [list vamp vown "    V(out) <+ inside * gain * V(in) + offset;\n" "`ifdef __VAMS_COMPACT_MODELING__\n    V(out) <+ inside * gain * V(in) + offset;\n`else\n    V(out) <+ inside * gain * V(in) + offset;\n`endif\n"] $VAMP]
  set r [netlist_of [sbench vown] spice]
  set vown_net [lindex $r 0]
  check {V2405-N24 a view that tests a macro only the compiler knows around a statement of its analog block: netlisted, nothing refused} \
    [list [regexp {`ifdef __VAMS_COMPACT_MODELING__} [get $D/slib/vown/veriloga/vown.va]] [llength [lines_of [lindex $r 0] {N1 in out vown_va m={m}}]] [llength [lines_of [lindex $r 2] {Error:*}]] [lindex $r 1]] {1 1 0 0}
  # R518: a parameter of the module named as the simulator's multiplier
  mkcell vmp {{in in} {out out}} {{gain 2} {m 1}} "`include \"disciplines.vams\"\nmodule vmp(in, out);\n  input in; output out; electrical in, out;\n  parameter real gain = 2.0;\n  parameter real m = 1.0;\n  analog V(out) <+ m * gain * V(in);\nendmodule\n"
  set r [netlist_of [sbench vmp] spice]
  set VMPW "module 'vmp' has a parameter named 'm' ($D/slib/vmp/veriloga/vmp.va), and ngspice takes that name for the multiplier."
  check {V2405-N25 a module with a parameter of its own named m: its device line carries no multiplier, its .subckt line declares the symbol's m in braces and the model line hands it to the module (issue 2424); ONE Warning says what an m does on the symbol, on a placement and on a block around the cell, and the cure} \
    [list [lines_of [lindex $r 2] {Warning: Symbol slib/vmp.sym*}] [lines_of [lindex $r 0] {N1 *}] [lines_of [lindex $r 0] {.subckt vmp *}] [lines_of [lindex $r 0] {.model *}] [lindex $r 1]] \
    [list [list "Warning: Symbol slib/vmp.sym: $VMPW An m set on the symbol or on a placement of this cell is the module's 'm' and multiplies nothing, and an m set on a block around this cell (m=2) changes that value. Rename the parameter in the view and on the symbol; both then work."] {{N1 in out vmp_va}} {{.subckt vmp in out  gain=2 m={1}}} {{.model vmp_va vmp gain={gain} m={m}}} 0]
  # R519, R520: the names the reader takes are the names the COMPILER put into the compiled file
  # (a parameter's name stands in that file as a string of its own)
  proc in_osdi {file names} {
    set b {} ; catch {set fd [open $file rb] ; set b [read $fd] ; close $fd}
    set r {}
    foreach n $names { lappend r [expr {[string first "\0$n\0" $b] >= 0}] }
    return $r
  }
  mkcell vstr {{a inout} {b inout}} {{ra 1} {rd 4}} [string map {pp11 vstr} [get $D/pp/pp11.va]]
  set r [netlist_of [sbench vstr] spice]
  check {V2405-N26 the view whose macro calls hold strings with a comma, a lone bracket and an escaped quote: the symbol's parameters reach the model line, none is said to be lost, and the compiled file holds every name the reader took (and not a name no parameter has)} \
    [list [lines_of [lindex $r 0] {.model *}] [llength [lines_of [lindex $r 2] {Warning: Symbol slib/vstr.sym*}]] [in_osdi $D/net/slib__vstr.osdi {ra rb rc rd re rf}] [lindex $r 1]] \
    {{{.model vstr_va vstr ra={ra} rd={rd}}} 0 {1 1 1 1 1 0} 0}
  # R556: the widths of row P20, compiled: the reader's highest bit is the compiler's (a
  # terminal's name stands in the compiled file as a string of its own), and the true symbol netlists
  set got {} ; set want {}
  foreach {tag defs rng top} $WIDE {
    mkcell $tag [list [list "d\[$top:0\]" inout]] {} [get $D/pp/$tag.va]
    set r [netlist_of [sbench $tag] spice]
    lappend got [list [lindex $r 1] [llength [lindex [lines_of [lindex $r 0] {N1 *}] 0]] [in_osdi $D/net/slib__$tag.osdi [list "d\[$top\]" "d\[[expr {$top + 1}]\]"]]]
    lappend want [list 0 [expr {$top + 4}] {1 0}]
  }
  check {V2405-N32 the widths written with zeros in front, compiled: for each the symbol with the compiler's own width netlists (answer 0, a device line with every bit), the compiled file holds the reader's highest bit and not the bit above it} $got $want
  # the compiler is ASKED which names it defines itself: a parameter on each side of a test of
  # every name of the list, and of two names that are not on it
  unset -nocomplain ::veriloga_compiler_macros
  safe veriloga_read $D/pp/pp2.va
  set asked {} ; catch {set asked $::veriloga_compiler_macros}
  set tx "`include \"disciplines.vams\"\nmodule vask(a);\n  inout a; electrical a;\n" ; set k 0 ; set sides {} ; set want_reader {}
  foreach n [concat $asked {__XYCE__ __NGSPICE__}] {
    append tx "`ifdef $n\n  parameter real yes_$k = 1.0;\n`else\n  parameter real no_$k = 1.0;\n`endif\n"
    lappend sides yes_$k no_$k
    lappend want_reader [expr {$n in $asked ? "yes_$k" : "no_$k"}]
    incr k
  }
  append tx "  analog I(a) <+ V(a);\nendmodule\n"
  mkcell vask {{a inout}} {} $tx
  set r [netlist_of [sbench vask] spice]
  set rd [safe veriloga_read $D/slib/vask/veriloga/vask.va]
  set got_reader [dg [lindex [safe veriloga_modules [dg $rd text] [dg $rd marks] [dg $rd std]] 0] params]
  set by_reader {} ; foreach n $sides { lappend by_reader [expr {$n in $got_reader}] }
  check {V2405-N27 the compiler asked: of a test of each name of veriloga_compiler_macros and of two other names of two underscores, the compiled file holds the parameter of exactly the side the reader took (the list's names defined, the others not)} \
    [list [llength $asked] [expr {$got_reader eq $want_reader}] [expr {[in_osdi $D/net/slib__vask.osdi $sides] eq $by_reader}] [lindex $r 1]] {2 1 1 0}
  # ---- R446: the multiplier of a placement
  set VG "`include \"disciplines.vams\"\nmodule CELL(a);\n  inout a; electrical a;\n  parameter real gg = 1e-3;\n  analog I(a) <+ gg*V(a);\nendmodule\n"
  foreach {c ps} {vg {{gg 1e-3} {m 1}} vgu {{gg 1e-3} {M 1}} vgn {{gg 1e-3}}} { mkcell $c {{a inout}} $ps [string map [list CELL $c] $VG] }
  put $D/slib/vgw/symbol/vgw.sym [symbol_text {{a inout}} {{m 1}}]
  put $D/slib/vgw/schematic/vgw.sch "${HEAD}C {devices/iopin.sym} -200 0 0 0 {name=p1 lab=a}\nC {slib/vg.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=a}\n"
  set t "${HEAD}C {devices/vsource.sym} -600 0 0 0 {name=V1 value=1}\nC {devices/gnd.sym} -600 30 0 0 {name=l0 lab=0}\nC {devices/lab_pin.sym} -600 -30 0 0 {name=l1 lab=in}\n"
  set x 0 ; set k 1
  foreach {net sym inst} {m1 vg {name=x1} m2 vg {name=x2 m=2} m3 vg {name=x3 m=3} mu vgu {name=x4 M=2} mw vgw {name=x5 m=2} mv vg {name=x6[1..0] m=2} mn vgn {name=x7}} {
    append t "C {devices/res.sym} $x 0 0 0 {name=R[incr k] value=1k}\n"
    append t "C {devices/lab_pin.sym} $x -30 0 0 {name=l[incr k] lab=in}\n"
    append t "C {devices/lab_pin.sym} $x 30 0 0 {name=l[incr k] lab=$net}\n"
    append t "C {slib/$sym.sym} $x 200 0 0 {$inst}\n"
    append t "C {devices/lab_pin.sym} [expr {$x - 80}] 200 0 0 {name=l[incr k] lab=$net}\n"
    incr x 200
  }
  put $D/slib/tb_vmul/schematic/tb_vmul.sch $t
  set r [netlist_of [sbench vmul] spice]
  set vmul_net [lindex $r 0]
  set got {}
  foreach l [split $vmul_net \n] { if {[regexp {^(x[0-9]+ m|\.subckt vg|N1 a )} $l]} { lappend got [string trimright $l] } }
  check {V2405-N21 a multiplier on a placement (m, M, on a vector, on the subcircuit around the cell, none): the placements' lines as they were, every subcircuit of a view declares m={1} and its device takes m={m}} \
    [list $got [lindex $r 1]] \
    [list {{x1 m1 vg gg=1e-3} {x2 m2 vg gg=1e-3 m=2} {x3 m3 vg gg=1e-3 m=3} {x4 mu vgu gg=1e-3 M=2} {x5 mw vgw m=2} {x61 mv vg gg=1e-3 m=2} {x60 mv vg gg=1e-3 m=2} {x7 mn vgn gg=1e-3} {.subckt vg a  gg=1e-3 m={1}} {N1 a vg_va m={m}} {.subckt vgu a  gg=1e-3 m={1}} {N1 a vgu_va m={m}} {.subckt vgw a} {.subckt vgn a  gg=1e-3 m={1}} {N1 a vgn_va m={m}}} 0]
  set t "${HEAD}C {devices/vsource.sym} -300 0 0 0 {name=V1 value=1.5}\nC {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\nC {devices/lab_pin.sym} -300 -30 0 0 {name=l1 lab=in}\n"
  append t "C {slib/vmp.sym} 0 0 0 0 {name=x1 m=2}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l2 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l3 lab=out}\n"
  append t "C {devices/res.sym} 300 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 300 -30 0 0 {name=l4 lab=in}\nC {devices/lab_pin.sym} 300 30 0 0 {name=l5 lab=mk}\n"
  append t "C {slib/vg.sym} 300 200 0 0 {name=x2 m=2}\nC {devices/lab_pin.sym} 220 200 0 0 {name=l6 lab=mk}\n"
  put $D/slib/tb_vmp2/schematic/tb_vmp2.sch $t
  set r [netlist_of [sbench vmp2] spice]
  set vmp2_net [lindex $r 0]
  check {V2405-N28 the module with its own m beside a cell without one, both placed with m=2: the first cell's device line carries no multiplier, the second keeps m={m} and its .subckt line declares m={1}} \
    [list [lines_of $vmp2_net {N1 *}] [lines_of $vmp2_net {.subckt v*}] [lindex $r 1]] \
    {{{N1 in out vmp_va} {N1 a vg_va m={m}}} {{.subckt vmp in out  gain=2 m={1}} {.subckt vg a  gg=1e-3 m={1}}} 0}
  # issue 2424: the values the module's own m gets: vmh sets m=0.5 on its symbol (the module's is 7),
  # vmhn sets none, vmho is a block that holds vmh placed with m=3
  set VMH "`include \"disciplines.vams\"\nmodule CELL(in, out);\n  input in; output out; electrical in, out;\n  parameter real gain = 2.0;\n  parameter real m = 7.0;\n  analog V(out) <+ m * gain * V(in);\nendmodule\n"
  mkcell vmh  {{in in} {out out}} {{gain 2} {m 0.5}} [string map {CELL vmh} $VMH]
  mkcell vmhn {{in in} {out out}} {{gain 2}} [string map {CELL vmhn} $VMH]
  put $D/slib/vmho/symbol/vmho.sym [symbol_text {{in in} {out out}} {{m 1}}]
  put $D/slib/vmho/schematic/vmho.sch "${HEAD}C {devices/ipin.sym} -200 0 0 0 {name=p1 lab=in}\nC {devices/opin.sym} -200 20 0 0 {name=p2 lab=out}\nC {slib/vmh.sym} 0 0 0 0 {name=x1 m=3}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\n"
  proc vmh_sheet {tag placed} {
    set t "${::HEAD}C {devices/vsource.sym} -300 0 0 0 {name=V1 value=1}\nC {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\nC {devices/lab_pin.sym} -300 -30 0 0 {name=l1 lab=in}\n"
    set x 0 ; set k 1
    foreach {net sym inst} $placed {
      append t "C {slib/$sym.sym} $x 0 0 0 {$inst}\nC {devices/lab_pin.sym} [expr {$x - 80}] 0 0 0 {name=l[incr k] lab=in}\nC {devices/lab_pin.sym} [expr {$x - 80}] 20 0 0 {name=l[incr k] lab=$net}\n"
      incr x 200
    }
    put $::D/slib/tb_$tag/schematic/tb_$tag.sch $t
    return [netlist_of [sbench $tag] spice]
  }
  set r [vmh_sheet vmh3 {none vmh {name=x1} half vmh {name=x2 m=0.5} three vmh {name=x3 m=3} bare vmhn {name=x4 m=3} down vmho {name=x5}}]
  set vmh_net [lindex $r 0]
  check {V2405-N33 (issue 2424) the symbol's m=0.5 is declared in braces and handed to the module; where the symbol sets no m nothing is declared or handed down, and the Warning says so} \
    [list [lines_of $vmh_net {.subckt vmh* in out *gain*}] [lines_of $vmh_net {.model *}] [lines_of $vmh_net {N1 *}] [llength [lsearch -all -glob [lines_of [lindex $r 2] {Warning: Symbol slib/vmhn.sym*}] {*A multiplier set on a placement of this cell (m=2) does not reach it, and the module's own 'm' is not handed down and keeps the module's value.*}]] [lindex $r 1]] \
    {{{.subckt vmh in out  gain=2 m={0.5}} {.subckt vmhn in out  gain=2}} {{.model vmh_va vmh gain={gain} m={m}} {.model vmhn_va vmhn gain={gain}}} {{N1 in out vmh_va} {N1 in out vmhn_va}} 1 0}
  # a value of m that holds blanks, in braces and in apostrophes, read whole: a module with its own
  # m (vmhb, vmhq) and one without (vmhg)
  foreach {c v} {vmhb {\\"\{0.25 * 2\}\\"} vmhq {\\"'0.25 * 2'\\"}} { mkcell $c {{in in} {out out}} [list [list m $v] {gain 2}] [string map [list CELL $c] $VMH] }
  mkcell vmhg {{in in} {out out}} [list [list m {\\"\{0.25 * 2\}\\"}] {gain 2}] [string map {CELL vmhg {parameter real m = 7.0} {parameter real k = 1.0} {m * gain} {k * gain}} $VMH]
  set r [vmh_sheet vmh5 {braced vmhb {name=x1} quoted vmhq {name=x2} other vmhb {name=x3 m=3} plain vmhg {name=x4}}]
  set vmhb_net [lindex $r 0]
  check {V2405-N34 (issue 2424) a value of m with blanks in it goes whole: declared as the symbol writes it for a module with its own m, taken off for one without} \
    [list [lmap l [lines_of $vmhb_net {.subckt vmh*}] { regsub -all { +} $l { } }] [lindex $r 1]] \
    {{{.subckt vmhb in out gain=2 m={0.25 * 2}} {.subckt vmhq in out gain=2 m='0.25 * 2'} {.subckt vmhg in out gain=2 m={1}}} 0}
  set vmho_net [lindex [vmh_sheet vmh4 {around vmho {name=x1 m=2}}] 0]
  set r [netlist_of [bench vcode] spice]
  check {V2405-N9 the bench of vcode: every bus port lowest index first on the device line, whichever way pin and range are written} \
    [list [lines_of [lindex $r 0] {.subckt vcode *}] [lines_of [lindex $r 0] {N1 *}]] \
    {{{.subckt vcode in D[3] D[2] D[1] D[0] E[0] E[1] E[2]  step=1 m={1}}} {{N1 in D[0] D[1] D[2] D[3] E[0] E[1] E[2] vcode_va m={m}}}}
  set vcode_net [lindex $r 0]
  set ::bus_replacement_char {<>}
  set r [netlist_of [bench vcode] spice $D/busrep]
  set ::bus_replacement_char {}
  check {V2405-N14 with other characters for the brackets of a bus the device line names the nodes of the .subckt line} \
    [list [lines_of [lindex $r 0] {.subckt vcode *}] [lines_of [lindex $r 0] {N1 *}]] \
    {{{.subckt vcode in D<3> D<2> D<1> D<0> E<0> E<1> E<2>  step=1 m={1}}} {{N1 in D<0> D<1> D<2> D<3> E<0> E<1> E<2> vcode_va m={m}}}}
  set r [netlist_of [bench vwrap] spice]
  check {V2405-N10 the cell inside another subcircuit that is used twice: one subcircuit of it and ONE load line} \
    [list [llength [lines_of [lindex $r 0] {.subckt vamp *}]] [llength [lines_of [lindex $r 0] {pre_osdi *}]] [lindex $r 1]] {1 1 0}
  set vwrap_net [lindex $r 0]
  set ::split_files 1
  netlist_of [bench vwrap] spice $D/split
  set ::split_files 0
  check {V2405-N15 with a file for each block the cell's own file holds its subcircuit and its load line} \
    [list [llength [lines_of [get $D/split/vamp.spice] {N1 in out vamp_va m={m}}]] [lines_of [get $D/split/vamp.spice] {pre_osdi *}]] \
    [list 1 [list "pre_osdi $D/split/vlib__vamp.osdi"]]
  mkcell vmore {{in in} {out out}} {{gain 2} {offset 0} {color 7} {m 1}} [string map {vamp vmore} $VAMP]
  set r [netlist_of [sbench vmore] spice]
  check {V2405-N11 a parameter of the symbol that the module does not have: on the .subckt line, not on the model line, and one Warning says it reaches nothing; `m` is the simulator's own} \
    [list [lines_of [lindex $r 0] {.model *}] [lines_of [lindex $r 2] {Warning: Symbol*}] [lindex $r 1]] \
    [list {{.model vmore_va vmore gain={gain} offset={offset}}} \
       [list "Warning: Symbol slib/vmore.sym: color is a parameter of the symbol and no parameter of module 'vmore' ($D/slib/vmore/veriloga/vmore.va): a value set for it on an instance reaches nothing."] 0]
  set r [netlist_of $D/flat/tb_famp.sch spice]
  check {V2405-N12 a flat folder of the search path: the same body, the compiled file named after the folder and the cell} \
    [list [lines_of [lindex $r 0] {N1 *}] [lines_of [lindex $r 0] {pre_osdi *}] [lindex $r 1]] \
    [list {{N1 in out famp_va m={m}}} [list "pre_osdi $D/net/flat__famp.osdi"] 0]
  set famp_net [lindex $r 0]
  set r [netlist_of [sbench vext] spice]
  set vext_ok [list [llength [lines_of [lindex $r 0] {N1 in out vext_va m={m}}]] [lindex $r 1]]
  set r [netlist_of [sbench vtwo] spice]
  check {V2405-N13 a .vams view and a view folder with another file in it netlist the same way} \
    [list $vext_ok [llength [lines_of [lindex $r 0] {N1 in out vtwo_va m={m}}]] [lindex $r 1]] {{1 0} 1 0}
  # a compile error of the compiler itself, and the cure followed
  mkcell rsyn {{in in} {out out}} {{gain 2}} [string map {vamp rsyn {V(out) <+} {V(out) <+ <+}} $VAMP]
  set r [netlist_of [sbench rsyn] spice $D/rsyn]
  set msg [split [lindex $r 2] \n]
  set k [lsearch -glob $msg "Error: *"]
  check {V2405-R12 a view that does not compile: one Error line that names the cell and the cure, the compiler's own lines after it, no subcircuit, the answer 1} \
    [list [lindex $msg $k] [regexp {^    \S} [lindex $msg [expr {$k + 1}]]] [llength [lines_of [lindex $r 2] {Error: *}]] \
          [llength [lines_of [lindex $r 0] {.subckt rsyn *}]] [lindex $r 1]] \
    [list "[pre rsyn] that does not compile. Correct the view, then netlist again. [format $END rsyn] The compiler ([expr {[info exists ::veriloga_compiler] && $::veriloga_compiler ne {} ? $::veriloga_compiler : {openvaf-r}}]) said (all of it: $D/rsyn/slib__rsyn.osdi.log):" 1 1 0 1]
  check {V2405-R13 and it leaves no compiled file and no part of one: the netlist and the compiler's words} [lsort [glob -nocomplain -tails -directory $D/rsyn *]] {slib__rsyn.osdi.log tb_rsyn_spice.net}
  put $D/slib/rsyn/veriloga/rsyn.va [string map {vamp rsyn} $VAMP]
  set r [netlist_of [sbench rsyn] spice $D/rsyn]
  check {V2405-R14 the cure followed (the view corrected, the netlist made again): the subcircuit is written, the answer is 0 and the file of the compiler's words is gone} \
    [list [llength [lines_of [lindex $r 0] {.subckt rsyn *}]] [llength [lines_of [lindex $r 0] {N1 in out rsyn_va m={m}}]] [lindex $r 1] [file exists $D/rsyn/slib__rsyn.osdi.log]] {1 1 0 0}
  # the compiled file cannot be written
  file mkdir $D/nowrite/vlib__vamp.osdi
  check {V2405-R15 the compiled file cannot be written into the netlist folder: one Error line that names the file and the cure} \
    [lrange [refusal [bench vamp] vamp $D/nowrite] 0 3] \
    [list "$VPRE, and its compiled file cannot be written into the netlist folder ($D/nowrite/vlib__vamp.osdi). Set a netlist folder that can be written (Simulation > Set netlist Dir), then netlist again. [format $END vamp]" 1 0 1]
  set refused_net [get $D/nowrite/tb_vamp_spice.net]

  # ------------------------------------------------------------------------------ S
  if {![llength $sims]} {
    skip {V2405-S1 to V2405-S17} {the rows that simulate need ngspice (on PATH or /usr/bin/ngspice)}
  }
  set sn 0
  foreach ngs $sims {
    incr sn
    set d [op_of $ngs [get $D/net/tb_vamp_spice.net] vamp$sn]
    check "V2405-S1 ($ngs) a value set on an instance reaches the module: 1.5 V in, gain=3 on x1 and the symbol's 2 on x2" \
      [vals $d {o1 o2}] {4.5 3}
    set d [op_of $ngs $vcode_net vcode$sn]
    check "V2405-S2 ($ngs) every bit of the bus D\[3:0\] is on its own bit of the port: bit k holds (k+1) * 0.5 V" \
      [vals $d {q[0] q[1] q[2] q[3]}] {0.5 1 1.5 2}
    check "V2405-S3 ($ngs) and of the bus E\[0:2\], written the other way round: bit k holds (k+1) * 5 V" \
      [vals $d {r[0] r[1] r[2]}] {5 10 15}
    set d [op_of $ngs [string map [list {N1 in D[0] D[1] D[2] D[3] } {N1 in D[3] D[2] D[1] D[0] }] $vcode_net] vcodex$sn]
    check "V2405-S4 ($ngs) the answer depends on the order: with the bits of D the other way round on the device line bit 0 holds 2 V" \
      [vals $d {q[0] q[3]}] {2 0.5}
    set d [op_of $ngs $vwrap_net vwrap$sn]
    check "V2405-S5 ($ngs) the cell inside another subcircuit that is used twice: gains 3 and 4 with an offset of 0.25, inputs 1 V and 2 V" \
      [vals $d {a1 a2 b1 b2}] {3 4.25 6 8.25}
    set d [op_of $ngs $famp_net famp$sn]
    check "V2405-S6 ($ngs) the cell of a flat folder: gain=5 at 1.5 V" [vals $d {out}] {7.5}
    set d [op_of $ngs $refused_net refused$sn]
    check "V2405-S7 ($ngs) a netlist whose view was refused is not simulated as an empty box: the simulator stops at the instance" \
      [list [vals $d {o1 o2}] [regexp -nocase {unknown subckt|could not find a valid modelname|no such subcircuit|unknown subcircuit} [dict get $d :out]]] {{- -} 1}
    set d [op_of $ngs $vmul_net vmul$sn]
    check "V2405-S8 ($ngs) the multiplier reaches the compiled device, once: a conductance of 1 mS behind 1 k from 1 V; no m, m=2, m=3, M=2, inside a subcircuit placed with m=2, a vector of two with m=2, a cell no placement gives an m" \
      [vals $d {m1 m2 m3 mu mw mv mn}] {0.5 0.333333 0.25 0.333333 0.333333 0.2 0.5}
    set d [op_of $ngs $vinc_net vinc$sn]
    check "V2405-S9 ($ngs) the compiled file follows the included file: 1.5 V, gain 2, the file's factor now 100" [vals $d {out}] {300}
    set d [op_of $ngs $vpp_net vpp$sn]
    check "V2405-S10 ($ngs) parameters from a macro of an included file reach the module: gain=3 by its second name, h=2 through the function that doubles it, at 1.5 V" \
      [vals $d {d[0] d[1]}] {4.5 6}
    set d [op_of $ngs $vcst_net vcst$sn]
    check "V2405-S12 ($ngs) that view simulates: gain 2 at 1.5 V" [vals $d {out}] {3}
    set d [op_of $ngs $vown_net vown$sn]
    check "V2405-S13 ($ngs) the view that tests a compiler's macro around a statement simulates: gain 2 at 1.5 V" [vals $d {out}] {3}
    set d [op_of $ngs $vmp2_net vmp2$sn]
    check "V2405-S14 ($ngs) the deck of a module with its own parameter m loads and simulates, its m the 2 of its placement (2 * 2 * 1.5 V), and the cell beside it keeps its multiplier: 2 mS behind 1 k from 1.5 V" \
      [vals $d {out mk}] {6 0.5}
    set d [op_of $ngs $vmh_net vmh$sn]
    check "V2405-S15 ($ngs) (issue 2424) the m the module works with, at gain 2 and 1 V: the symbol's 0.5 with no m on the placement, m=0.5, m=3, the module's own 7 where the symbol sets none, m=3 inside a block" \
      [vals $d {none half three bare down}] {1 1 6 14 6}
    set d [op_of $ngs $vmho_net vmho$sn]
    check "V2405-S16 ($ngs) (issue 2424) what the Warning says: an m=2 on a block around the cell changes the cell's m=3, to 2 with no ngbehavior set" [vals $d {around}] {4}
    set d [op_of $ngs $vmhb_net vmhb$sn]
    check "V2405-S17 ($ngs) (issue 2424) a symbol's m of 0.25 * 2 in braces and in apostrophes is 0.5 for the module, a placement's m=3 is 3, and a cell without an m of its own simulates beside them" \
      [vals $d {braced quoted other plain}] {1 1 6 2}
    set d [op_of $ngs $rfmt_net rfmt$sn]
    check "V2405-S11 ($ngs) the cell whose pin stays out of the netlist (spice_ignore=true) simulates: gain 2 at 1.5 V" [vals $d {out}] {3}
  }

  # ------------------------------------------------------------------------------ D
  if {[auto_execok ngspice] eq {}} {
    skip {V2405-D1, V2405-D2} {2 rows need ngspice on PATH (the editor's Simulate and ASE-L start it by that name)}
  } else {
    # the editor's Simulate: a copy of the bench with an analysis of its own, the batch entry
    put $D/door/tb_vamp_sim.sch "[get [bench vamp]]C {devices/code_shown.sym} 400 -100 0 0 {name=s1 only_toplevel=false value=\".op\n\"}\n"
    xschem load $D/door/tb_vamp_sim.sch
    set ::netlist_dir $D/door
    xschem set netlist_type spice
    xschem set netlist_name {}
    set ans [xschem netlist -noalert]
    set_sim_defaults
    set keep_def $sim(spice,default) ; set keep_fg $sim(spice,2,fg)
    set sim(spice,default) 2 ; set sim(spice,2,fg) 1
    catch {file delete $D/door/tb_vamp_sim.raw}
    set got [try_ {
      simulate
      xschem raw read $D/door/tb_vamp_sim.raw op
      list [format %.6g [xschem raw value o1 0]] [format %.6g [xschem raw value o2 0]]
    }]
    catch {xschem raw clear}
    set sim(spice,default) $keep_def ; set sim(spice,2,fg) $keep_fg
    check {V2405-D1 the editor's Simulate of the bench, nothing set up: the result file holds 4.5 V and 3 V} [list $ans $got] {0 {4.5 3}}
    # ASE-L: a state made fresh for the bench, the bench on the sheet as a designer has it
    # (with a window ase::netlist asks for that; with none it loads the sheet itself)
    xschem load [bench vamp]
    set st [ase::state_default]
    dict set st design {lib vlib cell tb_vamp view schematic}
    dict set st rundir $D/run
    dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0}}
    dict set st outputs {{name o1 expr v(o1) save 1 plot 0} {name o2 expr v(o2) save 1 plot 0}}
    set got {}
    if {[catch {
      ase::netlist $st
      set ec [ase::wait [ase::run $st]]
      set res [ase::last_result]
      set got [list $ec [format %.6g [dict get $res o1]] [format %.6g [dict get $res o2]]]
    } e]} { set got "ERR $e" }
    check {V2405-D2 an ASE-L run of a state made fresh for the bench, with no pre-command: 4.5 V and 3 V, the compiled file in the run directory} \
      [list [ase::state_get $st pre_commands] $got [file isfile $D/run/vlib__vamp.osdi]] {{} {0 4.5 3} 1}
  }
}

check {V2405-K8 the fixture folder of the tree holds what it held: no compiled file, no simulator output} \
  [expr {[tree_of $F] eq $tree_before}] 1

set floor 53
if {$have_to} { incr floor 2 }
if {$have_cc} { incr floor 49 ; incr floor [expr {14 * [llength $sims]}] ; if {[auto_execok ngspice] ne {}} { incr floor 2 } }
if {$npass + $fail < $floor} {
  puts "FAIL: V2405-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
