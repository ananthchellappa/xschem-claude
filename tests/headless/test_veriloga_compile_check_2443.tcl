# issue 2443: Compile and Check of a Verilog-A view: the Library Manager's right-click entry, its
# window, and the command veriloga_check (veriloga_check_begin, veriloga_check_end and
# veriloga_block_netlist in src/library_defs.tcl; libmgr::compile_check and libmgr::vacheck_*
# in src/library_manager.tcl; `xschem veriloga_symbol` in src/spice_netlist.c).
#   C2443-A*  the answers, with a stand-in compiler: good, warnings, errors with file and line,
#             words of a compiler we do not know, none installed, one that hangs
#   C2443-S*  the view against the symbol, in the words Netlist has for the same fault; no symbol
#   C2443-F*  where the compiled file goes; nothing is left in the library or the temporary folder
#   C2443-N*  what does not move: the sheet in the window, the netlist, the refusals of Netlist
#   C2443-E*  the editor's words for a line
#   C2443-R*  the real compiler                          (needs openvaf-r)
#   C2443-G*  the menu entry and the window              (need a display)
# Run: tests/headless/run_suites.sh [--nogui] test_veriloga_compile_check_2443
set ::autosave_backup 0
set ::veriloga_check_on_close 0   ;# the check at an editor's close (issue 2447) has a suite of its own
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
proc tree_of {dir} {
  set r {}
  foreach f [glob -nocomplain -directory $dir *] {
    if {[file isdirectory $f]} { set r [concat $r [tree_of $f]] } else { lappend r $f }
  }
  return [lsort $r]
}
# the lines the last veriloga_check said, that match a pattern
proc said {pat} { if {![info exists ::veriloga_check_said]} { return {} } ; return [lsearch -all -inline -glob $::veriloga_check_said $pat] }
proc has {pat} { return [expr {[llength [said $pat]] > 0}] }
proc runs {} { return [llength [split [string trim [get $::D/bin/runs]] \n]] }

set D [file normalize [test_scratch vacheck2443]]
set tmpwas {} ; catch {set tmpwas $::env(TMPDIR)}
file mkdir $D/tmp $D/net
set ::env(TMPDIR) $D/tmp
set ::netlist_dir $D/net
catch {set ::local_netlist_dir 0}
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc symbol_text {pins params {type subcircuit}} {
  set fmt "@name @pinlist @symname" ; set tpl "name=x1"
  foreach p $params { lassign $p n v ; append fmt " $n=@$n" ; append tpl " $n=$v" }
  set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=$type\nformat=\"$fmt\"\ntemplate=\"$tpl\"\n}\nV {}\nS {}\nF {}\nE {}\n"
  set y 0
  foreach p $pins {
    lassign $p n d
    append t [format "B 5 %g %g %g %g {name=%s dir=%s}\n" -82.5 [expr {$y - 2.5}] -77.5 [expr {$y + 2.5}] $n $d]
    incr y 20
  }
  return $t
}
proc va_text {module ports {body {I(out) <+ V(in);}} {decl {}}} {
  set t "`include \"disciplines.vams\"\nmodule ${module}([join $ports {, }]);\n"
  foreach p $ports { append t "[expr {$p eq {out} ? {output} : {input}}] $p;\nelectrical $p;\n" }
  return "$t${decl}analog begin\n  $body\nend\nendmodule\n"
}
proc mkcell {cell pins params va} {
  global D
  if {[llength $pins]} { put $D/vl/$cell/symbol/$cell.sym [symbol_text $pins $params] }
  put $D/vl/$cell/veriloga/$cell.va $va
}
set IO {{in in} {out out}}
mkcell good $IO {{gain 2}} [va_text good {in out} {I(out) <+ gain*V(in);} "parameter real gain = 1;\n"]
mkcell warn $IO {} [va_text warn {in out}]
mkcell bad  $IO {} [va_text bad {in out}]
mkcell odd  $IO {} [va_text odd {in out}]
mkcell hang $IO {} [va_text hang {in out}]
mkcell nosym {} {} [va_text nosym {in out}]
mkcell wname $IO {} [va_text other {in out}]
mkcell ports {{in in} {out out} {en in} {EXTRA in}} {{gain 2} {tc 1}} [va_text ports {in out bias extra} {} "parameter real gain = 1;\n"]
mkcell width {{in in} {{d[3:0]} in} {out out}} {} "`include \"disciplines.vams\"\nmodule width(in, d, out);\ninput in; input \[1:0\] d; output out;\nelectrical in, out; electrical \[1:0\] d;\nanalog V(out) <+ V(in);\nendmodule\n"
mkcell prim $IO {} [va_text prim {in out}]
put $D/vl/prim/symbol/prim.sym [symbol_text $IO {} primitive]
mkcell sch $IO {} [va_text sch {in out}]
put $D/vl/sch/schematic/sch.sch $HEAD
mkcell alt $IO {} [va_text alt {in out}]
put $D/vl/alt/va_fast/alt.va [va_text alt {in out}]
put "$D/vl/alt/va_fast/alt.osdi" x
put $D/bl/blank/veriloga/blank.va [va_text blank {in out}]
put $D/library.defs "DEFINE vl vl\nDEFINE bl bl\n"
put $D/loose/lone.va [va_text lone {in out}]
put $D/loose/lone.sym [symbol_text $IO {}]
set ::XSCHEM_LIBRARY_DEFS $D/library.defs
set lib_before [tree_of $D/vl]

# the stand-in: writes a compiled file, or says what openvaf-r says, by the view's name
put $D/bin/cc [string map [list @D $D] {#!/bin/sh
echo run >> @D/bin/runs
v=$1 ; o=$3
case "$v" in
*/warn.va) printf '\033[1mwarning[L011]\033[0m: unknown is not standard compliant\n  \033[1m-->\033[0m %s:9:5\n   |\n9 |   I(out) <+ V(in);\n   |   ^^^^^^ here\n   |\n   = note: fine\n\nwarning: `warn.va` generated 1 warning\n\nFinished building warn.va in 0.07s\n' "$v" ;;
*/bad.va) printf "\033[31merror\033[0m: unexpected token ';'; expected '(', identifier, literal, \n'~' or '-'\n --> %s:8:12\n  |\n8 |  x = foo + ;\n  |            ^ unexpected_token\n\nwarning[L004]: macro 'X' was overwritten\n --> /no/such/inc.vams:3:1\n  |\n3 | define X 2\n\nerror: 'foo' was not found in the current scope\n --> %s:9:6\n  |\n9 |  x = foo\n  |      ^^^ not found\n\nerror: could not compile \`bad.va\` due to 2 previous errors; 1 warning emitted\n\n" "$v" "$v" ; exit 65 ;;
*/odd.va) echo 'Segmentation of the moon' ; echo 'no idea where' ; exit 3 ;;
*/nofile.va) exit 0 ;;
*/order.va) for k in 1 2 ; do printf 'warning: w%s\n --> %s:%s:1\n\n' $k "$v" $k ; done ; printf 'error: e\n --> %s:7:1\n\n' "$v" ; exit 1 ;;
*/hang.va) echo 'thinking' ; exec sleep 60 ;;
esac
echo osdi > "$o"
}]
file attributes $D/bin/cc -permissions 0755
set real_cc {} ; catch {set real_cc $::veriloga_compiler}
set real_to {} ; catch {set real_to $::veriloga_compile_timeout}
set ::veriloga_compiler $D/bin/cc

# ---- A: the answers
check {C2443-A1 a good view: no error, the module is named, nothing else is wrong} \
  [list [safe veriloga_check vl/good] [lindex [said *] 0] [has {*error: *}] [has {*warning: *}]] \
  {0 {vl/good veriloga: No errors: module good} 0 0}
check {C2443-A2 it names the file and when it was saved} \
  [has "Checked: $D/vl/good/veriloga/good.va as saved on [clock format [file mtime $D/vl/good/veriloga/good.va] -format {%d %b %Y at %H:%M:%S}]. An edit that is not saved yet is not in it."] 1
check {C2443-A3 a warning is no error, and is said with its line} \
  [list [safe veriloga_check vl/warn] [lindex [said *] 0] [said {*warning: *}]] \
  {0 {vl/warn veriloga: No errors: module warn (1 warning)} {{warn.va, line 9, column 5: warning: unknown is not standard compliant}}}
check {C2443-A4 errors: the count, each with file, line, column and the whole message; the compiler's sum is none of them} \
  [list [safe veriloga_check vl/bad] [lindex [said *] 0] [said {*error: *}] [said {*warning: *}]] \
  [list 2 {vl/bad veriloga: 2 errors, 1 warning} \
     [list "bad.va, line 8, column 12: error: unexpected token ';'; expected '(', identifier, literal, '~' or '-'" \
           "bad.va, line 9, column 6: error: 'foo' was not found in the current scope"] \
     {{/no/such/inc.vams, line 3, column 1: warning: macro 'X' was overwritten}}]
check {C2443-A5 the source line and its mark follow; no colour codes} [list [has {8 |  x = foo + ;}] [has {  |            ^ unexpected_token}] [has "*\x1b*"]] {1 1 0}
check {C2443-A6 the ports are not compared where the text does not compile, and that is said} [has {The ports are compared with the symbol's pins once the view compiles.}] 1
check {C2443-A7 words of a form we do not know are all shown, as one error} \
  [list [safe veriloga_check vl/odd] [has {error: The compiler (*/bin/cc) ended with an error. It said:}] [has {*Segmentation of the moon}] [has {*no idea where}]] {1 1 1 1}
set ::veriloga_compiler no_such_compiler_2443
check {C2443-A8 no compiler: what is missing and how to name another; the ports are compared all the same} \
  [list [safe veriloga_check vl/good] [said {error: *}]] \
  [list 1 [list "error: The view was not compiled, and the compiler 'no_such_compiler_2443' was not found on PATH. Install it, or name the compiler in the Tcl variable veriloga_compiler (in your xschemrc), then check again."]]
check {C2443-A9 ... and a fault of the ports is said beside it} [list [safe veriloga_check vl/wname] [llength [said {error: *}]]] {2 2}
set ::veriloga_compiler $D/bin/cc
if {[auto_execok timeout] ne {}} {
  set ::veriloga_compile_timeout 1
  set t0 [clock milliseconds]
  set got [list [safe veriloga_check vl/hang] [has "error: The view was not compiled, and the compiler '$D/bin/cc' did not end in time (the Tcl variable veriloga_compile_timeout: 1 s). Correct the view or set a longer time, then check again."] [has {*thinking}]]
  check {C2443-A10 a compiler that hangs is ended by the time limit, and that is said} [list $got [expr {[clock milliseconds] - $t0 < 30000}]] {{1 1 1} 1}
  set ::veriloga_compile_timeout 120
} else { skip C2443-A10 {no program `timeout` on PATH} }
check {C2443-A11 no such view, a view of another kind, no such library: a Tcl error} \
  [list [catch {veriloga_check vl/none} e1] $e1 [catch {veriloga_check vl/good symbol} e2] $e2 [catch {veriloga_check nolib/x} e3] $e3] \
  {1 {no Verilog-A view: vl/none veriloga} 1 {no Verilog-A view: vl/good symbol} 1 {no such library: nolib}}
check {C2443-A12 a file by its path, outside every library, against the symbol beside it} \
  [list [safe veriloga_check $D/loose/lone.va] [lindex [said *] 0] [has {*no symbol*}]] {0 {lone.va: No errors: module lone} 0}

mkcell nofile $IO {} [va_text nofile {in out}]
mkcell dotted $IO {} [va_text dotted {in out}]
mkcell dotted.v2 $IO {} [va_text other {in out}]
mkcell order $IO {} [va_text order {in out}]
put $D/vl/nomod/veriloga/nomod.va "// nothing here\n"
put $D/vl/badread/veriloga/badread.va "`define X 1\n`undef X electrical y;\n[va_text badread {in out}]"
check {C2443-A13 a compiler that ends well and makes no file} [list [safe veriloga_check vl/nofile] [has "error: The compiler ($D/bin/cc) ended without an error and made no compiled file."]] {1 1}
check {C2443-A14 a view that holds no module, and no symbol: not "No errors"} [list [safe veriloga_check vl/nomod] [lindex [said *] 0] [has {error: The view holds no module.}]] {1 {vl/nomod veriloga: 1 error} 1}
check {C2443-A15 a view the netlister cannot read, and no symbol: its sentence, with the line} [list [safe veriloga_check vl/badread] [has {error: The netlister cannot read the view: */badread.va, line *then check again.}]] {1 1}
file attributes $D/vl/dotted/symbol/dotted.sym -permissions 0000
if {[file readable $D/vl/dotted/symbol/dotted.sym]} { skip C2443-A16 {this user reads every file} } else {
  check {C2443-A16 a symbol that cannot be read is an error, not a type} [list [safe veriloga_check vl/dotted] [has "error: The symbol ($D/vl/dotted/symbol/dotted.sym) cannot be read*"] [has {*missing*}]] {1 1 0}
}
file attributes $D/vl/dotted/symbol/dotted.sym -permissions 0644
check {C2443-A17 a cell with a dot in its name is that cell, not the one before the dot} [list [safe veriloga_check vl/dotted.v2] [said {error: *}]] \
  {1 {{error: Symbol vl/dotted.v2.sym: cell 'dotted.v2' has a Verilog-A view that holds no module named 'dotted.v2' (it holds: other). Name the module as the cell, then check again.}}}
check {C2443-A18 the errors stand before the warnings} [list [safe veriloga_check vl/order] [lmap l [said {*order.va, line*}] {lindex [split $l :] 1}]] {1 {{ error} { warning} { warning}}}
set lib_before [tree_of $D/vl]

# ---- S: the view against the symbol
check {C2443-S1 a module of another name than the cell} [list [safe veriloga_check vl/wname] [said {error: *}]] \
  {1 {{error: Symbol vl/wname.sym: cell 'wname' has a Verilog-A view that holds no module named 'wname' (it holds: other). Name the module as the cell, then check again.}}}
check {C2443-S2 every port that is no pin and every pin that is no port, a name in other letters named} \
  [list [safe veriloga_check vl/ports] [said {error: *}]] \
  {4 {{error: Symbol vl/ports.sym: cell 'ports' has a Verilog-A view, and port 'bias' of module 'ports' is no pin of the symbol. Give the symbol a pin of that name and width, or take the port out of the view, then check again.} {error: Symbol vl/ports.sym: cell 'ports' has a Verilog-A view, and port 'extra' of module 'ports' is no pin of the symbol (the symbol has the pin 'EXTRA': names are compared as written, and 'extra' is another name). Give the symbol a pin of that name and width, or take the port out of the view, then check again.} {error: Symbol vl/ports.sym: cell 'ports' has a Verilog-A view, and the symbol's pin 'en' is no port of module 'ports'. Give the module a port of that name and width, or take the pin off the symbol, then check again.} {error: Symbol vl/ports.sym: cell 'ports' has a Verilog-A view, and the symbol's pin 'EXTRA' is no port of module 'ports' (the module has the port 'extra': names are compared as written, and 'EXTRA' is another name). Give the module a port of that name and width, or take the pin off the symbol, then check again.}}}
check {C2443-S3 a pin wider than its port: one line for the pin} [list [safe veriloga_check vl/width] [llength [said {error: *}]] [has {*the symbol's pin 'd?3:0?' (its bit 3) is no port of module 'width'*}]] {1 1 1}
put $D/vl/good/symbol/good.sym [symbol_text {{in out} {out out}} {{gain 2} {tc 1}}]
check {C2443-S4 a direction that differs and a parameter that reaches nothing are warnings} \
  [list [safe veriloga_check vl/good] [said {warning: *}]] \
  [list 0 [list "warning: Symbol vl/good.sym: tc is a parameter of the symbol and no parameter of module 'good' ($D/vl/good/veriloga/good.va): a value set for it on an instance reaches nothing." \
     "warning: Symbol vl/good.sym: pin 'in' is 'out' and port 'in' is 'input' ($D/vl/good/veriloga/good.va). Make the two agree."]]
put $D/vl/good/symbol/good.sym [symbol_text $IO {{gain 2}}]
check {C2443-S5 the symbol is read anew: put right, it agrees} [list [safe veriloga_check vl/good] [said {warning: *}]] {0 {}}
check {C2443-S6 no symbol: one line, no error} [list [safe veriloga_check vl/nosym] [said {*no symbol*}]] {0 {{The cell has no symbol: the module's ports were compared with nothing.}}}
check {C2443-S7 a symbol that is no subcircuit: said, not compared} [list [safe veriloga_check vl/prim] [has {The symbol's type is 'primitive'*}]] {0 1}
check {C2443-S8 a cell that has a schematic: Netlist takes that, said} [list [safe veriloga_check vl/sch] [has {The cell has a schematic: Netlist takes that, not this view.}]] {0 1}
set ::flat_netlist 1
check {C2443-S9 the flat netlist option is no fault of the view, and that Netlist refuses it is said} \
  [list [safe veriloga_check vl/good] [has {The option Flat netlist is ticked: Netlist refuses every Verilog-A view while it is.}] [has {*next Netlist*}]] {0 1 0}
set ::flat_netlist 0

# ---- F: the compiled file
file delete -force $D/net ; file mkdir $D/net
safe veriloga_check vl/good
set NEXT {The view is compiled: the next Netlist takes that compile and makes none, unless a file changes before.}
check {C2443-F1 the compile is in the netlist folder, with its note, beside Netlist's own file, and that is said} \
  [list [lmap f [tree_of $D/net] {string range $f [string length $D/net/] end}] [has $NEXT]] {{vl__good.osdi.check/from vl__good.osdi.check/osdi} 1}
put $D/tb.sch "${HEAD}C {vl/good.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/vsource.sym} -300 0 0 0 {name=V1 value=1}\nC {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\nC {devices/lab_pin.sym} -300 -30 0 0 {name=l3 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\n"
xschem load $D/tb.sch
xschem set netlist_type spice
set n [runs]
set rc [safe xschem netlist]
check {C2443-F2 the next Netlist compiles nothing and holds the device} [list $rc [expr {[runs] - $n}] [regexp {N1 in out good_va m=\{m\}} [get $D/net/tb.spice]] [lmap f [tree_of $D/net] {file tail $f}]] {0 0 1 {tb.spice vl__good.osdi vl__good.osdi.from}}
set n [runs]
set got [safe veriloga_check vl/good]
check {C2443-F3 a check compiles each time: the warnings of a file that is up to date are not lost} [list $got [expr {[runs] - $n}]] {0 1}
safe veriloga_check vl/alt va_fast
check {C2443-F4 a view Netlist does not take: compiled aside, not kept, said} \
  [list [has {Netlist does not take this view*}] [llength [glob -nocomplain $D/net/*alt*]] [tree_of $D/tmp] [glob -nocomplain $D/tmp/*]] {1 0 {} {}}
put $D/plain x
set ::netlist_dir $D/plain
check {C2443-F5 a netlist folder that cannot be written: compiled aside, not kept, said, no error} \
  [list [safe veriloga_check vl/good] [has {The netlist folder cannot be written*}] [glob -nocomplain $D/tmp/*]] {0 1 {}}
set ::netlist_dir $D/net
safe veriloga_check vl/bad
check {C2443-F6 a view that no longer compiles leaves no half file} [glob -nocomplain $D/net/*.tmp $D/net/*.tmp/*] {}

# a compile that has read its text and is slow: it writes that text as the compiled file when the
# file `hold` is gone. The stand-in for a netlist of the same time is quick (no `hold` for it).
put $D/bin/slowcc "#!/bin/sh\necho run >> $D/bin/runs\nt=`cat \"\$1\" $D/vl/race/veriloga/*.inc`\ncase \"\$3\" in *.check*) echo in > $D/started ; k=0 ; while \[ -e $D/hold -a \$k -lt 600 \] ; do sleep 0.05 ; k=\$((k+1)) ; done ;; esac\necho \"\$t\" > \"\$3\"\n"
file attributes $D/bin/slowcc -permissions 0755
proc race_va {g} { put $::D/vl/race/veriloga/race.va "`include \"part.inc\"\n[va_text race {in out} "V(out) <+ $g*V(in);"]" }
proc race_inc {g} { put $::D/vl/race/veriloga/part.inc "// part $g\n" }
mkcell race $IO {} {} ; race_va 1 ; race_inc 1
put $D/tbr.sch "${HEAD}C {vl/race.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/vsource.sym} -300 0 0 0 {name=V1 value=1}\nC {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\nC {devices/lab_pin.sym} -300 -30 0 0 {name=l3 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\n"
xschem load $D/tbr.sch
set ::veriloga_compiler $D/bin/slowcc
# a check with $script run between the compiler's reading and its end; answers {errors head}
proc between {script} {
  file delete $::D/started ; put $::D/hold x
  set ctx [veriloga_check_begin vl/race]
  set ch [open "|[dict get $ctx job cmd] 2>@1" r]
  for {set k 0} {$k < 400 && ![file exists $::D/started]} {incr k} { after 25 }
  uplevel #0 $script
  file delete $::D/hold
  set said [read $ch] ; set rc [catch {close $ch}]
  set ::bres [veriloga_check_end $ctx [veriloga_compile_end [dict get $ctx job] $rc $said $::errorCode] $said]
  return [list [dict get $::bres errors] [dict get $::bres head]]
}
proc loads {} { regexp {<\+ ([0-9]+)\*} [get $::D/net/vl__race.osdi] -> g ; regexp {part ([0-9]+)} [get $::D/net/vl__race.osdi] -> h ; return [list [expr {[info exists g] ? $g : {-}}] [expr {[info exists h] ? $h : {-}}]] }
proc next {} { return [expr {[lsearch -glob [dict get $::bres notes] {*next Netlist*}] >= 0}] }
check {C2443-F8 the view edited and netlisted while a check compiles the older text: the netlist's file stays, the window says it} \
  [list [safe between {race_va 3 ; xschem netlist}] [loads] [safe next]] {{1 {race.va was changed while it was checked: check again.}} {3 1} 0}
check {C2443-F9 the same with an included file alone} \
  [list [safe between {race_inc 7 ; xschem netlist}] [loads] [safe next]] {{1 {part.inc was changed while it was checked: check again.}} {3 7} 0}
check {C2443-F10 a Netlist in between with nothing changed: its file is not replaced, the check is good} \
  [list [safe between {file delete $D/net/vl__race.osdi ; xschem netlist ; file stat $D/net/vl__race.osdi st1}] [loads] \
     [expr {![catch {file stat $D/net/vl__race.osdi st2}] && $st1(ino) == $st2(ino)}]] {{0 {No errors: module race}} {3 7} 1}
xschem netlist
race_va 4
set got [safe veriloga_check vl/race]
check {C2443-F11 a check never changes what a netlist written before it loads} [list $got [loads]] {0 {3 7}}
set n [runs] ; xschem netlist
check {C2443-F12 the next Netlist takes the check's compile and makes none} [list [expr {[runs] - $n}] [loads]] {0 {4 7}}
safe veriloga_check vl/race ; race_va 5 ; set n [runs] ; xschem netlist
check {C2443-F13 a check's compile of a text that was edited since is not taken} [list [expr {[runs] - $n}] [loads]] {1 {5 7}}
check {C2443-F14 a text changed and changed back while the compiler read it} \
  [safe between {race_va 6 ; race_va 5 ; file mtime $D/vl/race/veriloga/race.va [expr {[clock seconds] + 5}]}] {1 {race.va was changed while it was checked: check again.}}
race_va 5
put $D/child.tcl "set ::netlist_dir {$D/net}\nset ::local_netlist_dir 0\nset ::XSCHEM_LIBRARY_DEFS {$D/library.defs}\nset ::veriloga_compiler {$D/bin/slowcc}\nxschem load {$D/tbr.sch}\nxschem set netlist_type spice\nxschem netlist\nexit 0\n"
check {C2443-F15 a second program edits and netlists while this one checks: its file stays} \
  [list [safe between {race_va 8 ; catch {exec timeout 60 [info nameofexecutable] --nogui --pipe -q --nolog --script $D/child.tcl < /dev/null 2>@1} ::child}] [loads]] {{1 {race.va was changed while it was checked: check again.}} {8 7}}
## a second check of the view begun while the first compiles (the window's and a typed one): each has
## a folder of its own, so the second's file is made from the text the second read
race_va 9
set got [safe between {race_va 2 ; set ::c2 [veriloga_check_begin vl/race]}]
set rc [catch {eval exec [dict get $::c2 job cmd]} said]
lappend got [safe dict get [veriloga_check_end $::c2 [veriloga_compile_end [dict get $::c2 job] $rc $said $::errorCode] $said] head]
xschem netlist
check {C2443-F19 two checks of one view at a time: each its own answer, and the netlist loads the text of now} \
  [list $got [loads]] {{1 {race.va was changed while it was checked: check again.} {No errors: module race}} {2 7}}
race_va 3 ; safe veriloga_check vl/race ; file attributes $D/net/vl__race.osdi -permissions 0444
if {[file writable $D/net/vl__race.osdi]} { skip C2443-F20 {this user writes write-protected files} } else {
  safe xschem netlist
  check {C2443-F20 a write-protected compiled file is not replaced by a check's} [list [loads] [llength $::veriloga_refused]] {{2 7} 1}
}
file attributes $D/net/vl__race.osdi -permissions 0644
check {C2443-F16 the view removed during the check} [lindex [safe between {file delete $D/vl/race/veriloga/race.va}] 0] 1
check {C2443-F17 ... which is said} [string match {The view is not there any more: *race.va.} [lindex [safe dict get $::bres items] 0 4]] 1
check {C2443-F18 no folder or half file of a check is left} [glob -nocomplain $D/net/*.tmp] {}
file delete -force $D/vl/race
set ::veriloga_compiler $D/bin/cc
xschem load $D/tb.sch
check {C2443-F7 nothing new is in the library} [expr {[tree_of $D/vl] eq $lib_before}] 1

# ---- N: what does not move
set deck [get $D/net/tb.spice]
set was [list [xschem get symbols] [xschem get instances] [xschem get modified] [xschem get current_name]]
safe veriloga_check vl/ports ; safe veriloga_check vl/warn
check {C2443-N1 the sheet in the window: its symbols, its placements, its title and mark} \
  [list [xschem get symbols] [xschem get instances] [xschem get modified] [xschem get current_name]] $was
xschem netlist
check {C2443-N2 the netlist after a check is the netlist before} [expr {$deck ne {} && [get $D/net/tb.spice] eq $deck}] 1
put $D/tb2.sch "${HEAD}C {vl/ports.sym} 0 0 0 0 {name=x1}\n"
xschem load $D/tb2.sch
set ::veriloga_refused {}
check {C2443-N3 Netlist's own refusal is as it was: the first fault, with the path and its last sentence} \
  [list [safe xschem netlist] $::veriloga_refused] \
  [list 1 [list "Error: Symbol vl/ports.sym: cell 'ports' has no schematic and a Verilog-A view ($D/vl/ports/veriloga/ports.va), and port 'bias' of module 'ports' is no pin of the symbol. Give the symbol a pin of that name and width, or take the port out of the view, then netlist again. No subcircuit is written for 'ports'."]]
## a sheet of an old file version holds the window: names there may lack their .sym
put $D/old.sch "C {vl/good} 0 0 0 0 {name=x1}\n"
xschem load $D/old.sch
check {C2443-N4 the check reads the symbol also while a sheet with no version line is in the window} [safe veriloga_check vl/good] 0
xschem load $D/tb.sch

# ---- E: the editor
set keep_ed $::editor
proc ed {e} { set ::editor $e ; return [safe editor_line_args {/a b.va} 8] }
file mkdir $D/ed
foreach e {gvim emacs kate code myedit xterm} { file copy -force $D/bin/cc $D/ed/$e }
check {C2443-E1 editors that take a line get it; another gets the file alone; a terminal is asked about what it runs} \
  [list [ed "$D/ed/gvim -f"] [ed $D/ed/emacs] [ed $D/ed/kate] [ed $D/ed/code] [ed $D/ed/myedit] [ed "$D/ed/xterm -e vim"] [ed "$D/ed/xterm -e mine"]] \
  {{+8 {/a b.va}} {+8 {/a b.va}} {-l 8 {/a b.va}} {-g {/a b.va:8}} {{/a b.va}} {+8 {/a b.va}} {{/a b.va}}}
foreach e {viewnior viewer vim rview} { file copy -force $D/bin/cc $D/ed/$e }
check {C2443-E3 a program whose name only begins as an editor's is not told a line} [lmap e {viewnior viewer vim rview} {llength [ed $D/ed/$e]}] {1 1 2 2}
set ::editor $D/ed/gvim ; set ::exec_got {}
rename execute execute_2443
proc execute {args} { set ::exec_got $args ; return 0 }
safe edit_file {/a b.va} 8 ; set g1 $::exec_got
safe edit_file {/a b.va} ; set g2 $::exec_got
rename execute {} ; rename execute_2443 execute
check {C2443-E2 the editor is started with them, a path with a blank as one word} [list $g1 $g2] [list [list 0 $D/ed/gvim +8 {/a b.va}] [list 0 $D/ed/gvim {/a b.va}]]
set ::editor $keep_ed

# ---- R: the real compiler
if {$real_cc eq {}} { set real_cc openvaf-r }
if {[auto_execok $real_cc] eq {}} {
  skip {C2443-R1 to C2443-R5} "the compiler $real_cc is not on PATH"
} else {
  set ::veriloga_compiler $real_cc
  safe veriloga_check vl/good
  check {C2443-R1 a good view: no error, a compiled file of its own} [list [lindex [said *] 0] [string match {[0-9][0-9][0-9][0-9]*} [safe file size $D/net/vl__good.osdi.check/osdi]]] {{vl/good veriloga: No errors: module good} 1}
  put $D/vl/bad/veriloga/bad.va [va_text bad {in out} "I(out) <+ nope*V(in);\n  I(out) <+ V(in,out,in);"]
  check {C2443-R2 two errors, each with its line} [list [safe veriloga_check vl/bad] [lmap l [said {*: error: *}] {regexp -inline {^bad\.va, line [0-9]+} $l}]] {2 {{{bad.va, line 8}} {{bad.va, line 9}}}}
  put $D/vl/bad/veriloga/part.inc "real x;\nanalog x = nope;\n"
  put $D/vl/bad/veriloga/bad.va "`include \"disciplines.vams\"\nmodule bad(in, out);\ninput in; output out;\nelectrical in, out;\n`include \"part.inc\"\nanalog V(out) <+ x;\nendmodule\n"
  check {C2443-R3 an error of an included file names that file and its line} [list [safe veriloga_check vl/bad] [has {*part.inc, line 2, column *: error: *}]] {1 1}
  put $D/vl/warn/veriloga/warn.va "`define X 1\n`define X 2\n[va_text warn {in out}]"
  check {C2443-R4 a warning of a view that compiles} [list [safe veriloga_check vl/warn] [has {warn.va, line 2, column 1: warning: *}]] {0 1}
  check {C2443-R5 a view of a cell with no symbol} [safe veriloga_check bl/blank] 0
  set ::veriloga_compiler $D/bin/cc
}

# ---- G: the menu entry and the window
if {![info exists ::has_x] || !$::has_x} {
  skip {C2443-G1 to C2443-G18} {no display}
} else {
  proc until {script {ms 20000}} {
    set t [expr {[clock milliseconds] + $ms}]
    while {![uplevel #0 [list expr $script]]} { if {[clock milliseconds] > $t} { return 0 } ; update ; after 20 }
    return 1
  }
  proc body {} { return [expr {[winfo exists .vacheck.f.t] ? [.vacheck.f.t get 1.0 end] : {}}] }
  proc head {} { return [expr {[winfo exists .vacheck.head] ? [.vacheck.head cget -text] : {}}] }
  proc idle {} { return [expr {![info exists ::libmgr::vacheck(run)] || !$::libmgr::vacheck(run)}] }
  proc pick {cell view} { libmgr::locate [list vl $cell $view] ; update ; safe libmgr::compile_check_state ; return [safe .libmgr.mview entrycget {Compile and Check} -state] }
  library_manager ; update
  check {C2443-G1 the entry is live on a Verilog-A view, whatever the view is called, and grey on another} \
    [list [pick good veriloga] [pick alt va_fast] [pick good symbol] [pick sch schematic]] {normal normal disabled disabled}
  pick good veriloga
  set log {}
  rename xschem xschem_2443
  proc xschem {args} { if {[lindex $args 0] eq {log_action} && [string match veriloga* [lindex $args 1]]} { lappend ::log [lindex $args 1] } ; uplevel 1 [list xschem_2443 {*}$args] }
  safe .libmgr.mview invoke {Compile and Check}
  rename xschem {} ; rename xschem_2443 xschem
  check {C2443-G2 the entry: one window, and the answer in it} [list [until {[idle]}] [head] [winfo exists .vacheck]] {1 {No errors: module good} 1}
  check {C2443-G3 the session log gets the command that a replay runs} $log {{veriloga_check vl/good veriloga}}
  check {C2443-G4 the status bar of the Library Manager says it too} [.libmgr.status cget -text] {vl/good veriloga: No errors: module good}
  set tops [llength [winfo children .]]
  safe libmgr::compile_check vl/odd veriloga ; until {[idle]}
  safe libmgr::compile_check vl/ports veriloga ; until {[idle]}
  check {C2443-G5 the next check fills the same window} [list [head] [regexp {moon} [body]] [regexp {port 'bias'} [body]] [expr {[llength [winfo children .]] - $tops}]] {{4 errors} 0 1 0}
  put $D/vl/bad/veriloga/bad.va [va_text bad {in out}]
  set ::editor $D/ed/gvim
  safe libmgr::compile_check vl/bad veriloga ; until {[idle]}
  set btn [safe .vacheck.b.open cget -text]
  rename edit_file edit_file_2443
  proc edit_file {args} { set ::edit_got $args }
  set ::edit_got {} ; catch {.vacheck.b.open invoke}
  rename edit_file {} ; rename edit_file_2443 edit_file
  check {C2443-G6 the button opens the view at the first error (and names the view to check at the close, issue 2447)} [list $btn $::edit_got] [list {Open at Line 8} [list $D/vl/bad/veriloga/bad.va 8 {vl/bad veriloga}]]
  set ::editor $D/ed/myedit
  safe libmgr::compile_check vl/bad veriloga ; until {[idle]}
  check {C2443-G7 an editor that takes no line: the button does not promise one, the text says it} [list [safe .vacheck.b.open cget -text] [regexp {bad\.va, line 8} [body]]] {{Open in Editor} 1}
  set ::editor no_such_editor_2443
  set wins [winfo children .]
  safe edit_file $D/vl/bad/veriloga/bad.va 8
  set t [lindex [lmap w [winfo children .] {if {$w in $wins} continue ; set w}] 0]
  check {C2443-G8 the program's own text window opens at the line} [safe $t.text index insert] 8.0
  catch {destroy $t}
  set ::editor $keep_ed

  # a compiler that hangs: the program is alive, a second press starts nothing
  if {[auto_execok timeout] ne {}} {
    set ::veriloga_compile_timeout 3
    set n [runs]
    set t0 [clock milliseconds]
    safe libmgr::compile_check vl/hang veriloga
    set back [expr {[clock milliseconds] - $t0 < 2500}]
    set alive 0 ; after 200 {set ::alive 1}
    until {$::alive}
    until {[runs] > $::n}
    set mid [list $back $::alive [idle] [head] [safe .vacheck.b.again instate disabled]]
    safe libmgr::compile_check vl/hang veriloga
    safe libmgr::compile_check vl/good veriloga
    set st [.libmgr.status cget -text]
    check {C2443-G9 while the compiler runs the press has returned, the program's timers run, the window says so} $mid {1 1 0 Compiling… 1}
    until {[idle]}
    check {C2443-G10 a second press, on this view or another, starts no second compiler} [list [expr {[runs] - $n}] $st] {1 {one check at a time: vl/hang veriloga is still being compiled}}
    check {C2443-G11 the time limit ends it, and the window can check again} [list [head] [regexp {did not end in time} [body]] [safe .vacheck.b.again instate disabled]] {{1 error} 1 0}
    set ::veriloga_compile_timeout 120
    # without `timeout` on the machine the window's own limit holds
    rename auto_execok auto_execok_2443
    proc auto_execok {n} { if {$n eq {timeout}} { return {} } ; uplevel 1 [list auto_execok_2443 $n] }
    set ::veriloga_compile_timeout 1
    safe libmgr::compile_check vl/hang veriloga
    set ok [until {[idle]}]
    rename auto_execok {} ; rename auto_execok_2443 auto_execok
    check {C2443-G12 also where the machine has no program `timeout`} [list $ok [regexp {did not end in time} [body]]] {1 1}
    set ::veriloga_compile_timeout 120
  } else { skip {C2443-G9 to C2443-G12} {no program `timeout` on PATH} }

  # the buttons are in view with a long text, and in a window dragged small
  put $D/bin/longcc "#!/bin/sh\ni=0\nwhile \[ \$i -lt 60 \] ; do echo \"error: [string repeat {a long word or two } 20]\" ; echo \"  --> \$1:8:1\" ; echo ; i=\$((i+1)) ; done\nexit 1\n"
  file attributes $D/bin/longcc -permissions 0755
  set ::veriloga_compiler $D/bin/longcc
  safe libmgr::compile_check vl/good veriloga ; until {[idle]}
  proc seen {} {
    update
    set r {}
    foreach b {open again close} {
      set w .vacheck.b.$b
      if {![winfo exists $w]} { lappend r none ; continue }
      set y [expr {[winfo rooty $w] + [winfo height $w]}] ; set x [expr {[winfo rootx $w] + [winfo width $w]}]
      lappend r [expr {[winfo ismapped $w] && $y <= [winfo rooty .vacheck] + [winfo height .vacheck] && $y <= [winfo screenheight .]
        && $x <= [winfo rootx .vacheck] + [winfo width .vacheck] && $x <= [winfo screenwidth .]}]
    }
    return $r
  }
  check {C2443-G13 sixty long errors: the buttons are in view, nothing runs off to the right} [list [head] [seen] [safe .vacheck.f.t xview]] {{60 errors} {1 1 1} {0.0 1.0}}
  set w0 [safe winfo width .vacheck]
  catch {wm geometry .vacheck 100x50}
  until {[winfo width .vacheck] < $::w0} 3000
  check {C2443-G14 also in a window dragged as small as it goes} [list [expr {[safe winfo width .vacheck] < $w0}] [seen]] {1 {1 1 1}}
  catch {destroy .vacheck} ; update
  set ::veriloga_compiler $D/bin/cc
  set ::veriloga_compile_timeout 4
  safe libmgr::compile_check vl/hang veriloga ; catch {destroy .vacheck} ; update
  check {C2443-G15 the window closed during a check comes back with the next press, which starts no second compiler} [list [safe libmgr::compile_check vl/hang veriloga] [winfo exists .vacheck] [idle]] {0 1 0}
  check {C2443-G16 ... with what is going on in it} [list [head] [safe wm title .vacheck] [safe .vacheck.b.again instate disabled]] {Compiling… {Compile and Check: vl/hang veriloga} 1}
  until {[idle]}
  set ::veriloga_compile_timeout 120

  put $D/bin/wild "#!/bin/sh\nawk 'BEGIN { for(i = 0; i < 300; i++) printf \"warning: w%d\\n --> x.va:%d:1\\n\\n\", i, i + 1 ; print \"error: the one\\n --> x.va:9:1\" ; for(i = 0; i < 60000; i++) print \"  this goes on and on\" }'\nexit 1\n"
  file attributes $D/bin/wild -permissions 0755
  set ::veriloga_compiler $D/bin/wild
  safe libmgr::compile_check vl/good veriloga ; until {[idle]}
  check {C2443-G17 a compiler run wild: the error is the first line, and each cut is said} \
    [list [head] [string match {*x.va, line 9, column 1: error: the one} [lindex [split [body] \n] 0]] [regexp {and [0-9]+ more lines} [body]] \
       [regexp {and 101 more that are not shown} [body]] [regexp {the rest was dropped} [body]] [expr {[llength [split [body] \n]] < 1000}]] {{1 error, 300 warnings} 1 1 1 1 1}
  # an error of an included file with a long name, and a large font
  put $D/bin/inccc "#!/bin/sh\nprintf 'error: e\\n --> $D/a_very_long_name_of_an_included_file.vams:12345:1\\n\\n'\nexit 1\n"
  file attributes $D/bin/inccc -permissions 0755
  put $D/a_very_long_name_of_an_included_file.vams x
  set ::veriloga_compiler $D/bin/inccc ; set ::editor $D/ed/gvim
  catch {destroy .vacheck} ; update
  set size [font configure TkDefaultFont -size]
  font configure TkDefaultFont -size 20
  safe libmgr::compile_check vl/good veriloga ; until {[idle]}
  set big [list [safe .vacheck.b.open cget -text] [seen]]
  catch {wm geometry .vacheck 100x50} ; update ; after 300 ; lappend big [seen]
  font configure TkDefaultFont -size $size
  check {C2443-G18 a font of 20, an error of an included file: the buttons are in view, also dragged small} $big {{Open at Line 12345} {1 1 1} {1 1 1}}
  set ::editor $keep_ed
  catch {destroy .vacheck}
}
if {$tmpwas eq {}} { unset -nocomplain ::env(TMPDIR) } else { set ::env(TMPDIR) $tmpwas }

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
