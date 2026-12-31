# issue 2447: a Verilog-A view is compiled and checked each time its editor closes, and a window
# comes up only where there is something to say. Code: edit_file, veriloga_closing,
# veriloga_editor_waits, veriloga_editor_ended, veriloga_text_closed, veriloga_textwindow* in
# src/xschem.tcl; libmgr::compile_check (its $quiet) and libmgr::vacheck_* in
# src/library_manager.tcl; veriloga_compile_begin ($check 2) in src/library_defs.tcl.
#   V2447-C*  the close, with a stand-in editor and a stand-in compiler: the line in the Command
#             window, nothing saved, read-only, the switch, no compiler, a file it includes
#   V2447-Q*  a check that runs already, two views at once, a text that moves meanwhile
#   V2447-B*  editors that come back at once, and one that goes to the background
#   V2447-X*  leaving xschem with an editor open; the session log
#   V2447-G*  the window and the keyboard; the program's own text window     (need a display)
#   V2447-R*  the real compiler                                             (needs openvaf-r)
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_veriloga_check_on_close_2447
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
proc runs {} { return [llength [split [string trim [get $::D/bin/runs]] \n]] }
proc until {script {ms 20000}} {
  set t [expr {[clock milliseconds] + $ms}]
  while {![uplevel #0 [list expr $script]]} { if {[clock milliseconds] > $t} { return 0 } ; update ; after 20 }
  return 1
}
# the event loop, for as long as nothing should happen
proc still {ms} { set t [expr {[clock milliseconds] + $ms}] ; while {[clock milliseconds] < $t} { update ; after 20 } }

set D [file normalize [test_scratch vaclose2447]]
set tmpwas {} ; catch {set tmpwas $::env(TMPDIR)}
file mkdir $D/tmp $D/net $D/go
set ::env(TMPDIR) $D/tmp
set ::netlist_dir $D/net
catch {set ::local_netlist_dir 0}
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
foreach c {good bad slow warn inc} { mkcell $c $IO {} [va_text $c {in out}] }
put $D/vl/inc/veriloga/part.inc "// part\n"
put $D/vl/inc/veriloga/inc.va "`include \"part.inc\"\n[va_text inc {in out}]"
put $D/library.defs "DEFINE vl vl\n"
put $D/loose/lone.va [va_text lone {in out}]
put $D/loose/lone.sym [symbol_text $IO {}]
set ::XSCHEM_LIBRARY_DEFS $D/library.defs

# the stand-in compiler goes by the TEXT: ERROR in it is an error, WARN a warning, SLOW takes a second
put $D/bin/cc [string map [list @D $D] {#!/bin/sh
echo "$1" >> @D/bin/runs
v=$1 ; o=$3
cp "$v" @D/bin/last
if grep -q SLOW "$v" ; then sleep 1 ; fi
if grep -q ERROR "$v" ; then printf 'error: a thing\n --> %s:3:1\n\n' "$v" ; exit 1 ; fi
if grep -q WARN "$v" ; then printf 'warning: a hint\n --> %s:2:1\n\n' "$v" ; fi
echo osdi > "$o"
}]
# the stand-in editor: it stays until go/<file name> is there (at most 60 s); the text of that
# file, when it has one, is what the person saved before leaving
put $D/ed/vim [string map [list @D $D] {#!/bin/sh
for f in "$@" ; do : ; done
b=$(basename "$f") ; n=0
echo "$b" >> @D/ed/opened
while [ ! -e "@D/go/$b" ] && [ $n -lt 600 ] ; do sleep 0.1 ; n=$((n+1)) ; done
if [ -s "@D/go/$b" ] ; then cat "@D/go/$b" > "$f" ; fi
rm -f "@D/go/$b"
}]
put $D/ed/code "#!/bin/sh\nexit 0\n"
put $D/ed/myedit "#!/bin/sh\nexit 0\n"
put $D/ed/mysaver "#!/bin/sh\nfor f in \"\$@\" ; do : ; done\necho '// saved' >> \"\$f\"\n"
# goes to the background with nothing of ours in hand, as a program that detaches does
put $D/ed/gvim "#!/bin/sh\nfor f in \"\$@\" ; do : ; done\nsetsid $D/ed/vim \"\$f\" < /dev/null > /dev/null 2>&1 &\n"
foreach f {bin/cc ed/vim ed/code ed/myedit ed/mysaver ed/gvim} { file attributes $D/$f -permissions 0755 }
set ::veriloga_compiler $D/bin/cc
set ed_was $::editor
set ::editor $D/ed/vim
check {V2447-C0 the check at the close is on as shipped} [safe set ::veriloga_check_on_close] 1

# what the Command window is told
set told {}
if {[llength [info commands libmgr::vacheck_say]]} { rename libmgr::vacheck_say vacheck_say_2447 }
proc libmgr::vacheck_say {line {tag {}}} { lappend ::told $line }
# what the session log is told of a check
set logged {}
rename xschem xschem_2447
proc xschem {args} { if {[lindex $args 0] eq {log_action} && [string match *veriloga* $args]} { lappend ::logged $args } ; uplevel 1 [list xschem_2447 {*}$args] }

proc va {cell} { return $::D/vl/$cell/veriloga/$cell.va }
set ::lcv {}
rename libmgr::current_view current_view_2447
proc libmgr::current_view {} { return $::lcv }
proc opened {} { return [llength [split [string trim [get $::D/ed/opened]] \n]] }
# opened as the Library Manager opens it (its proc), and the editor is there
proc edit {cell {ro 0}} {
  set n [opened]
  set ::lcv [list vl $cell veriloga]
  if {$ro} { safe libmgr::open_view_ro } else { safe libmgr::open_view }
  set ::nopen $n
  return [until {[opened] > $::nopen}]
}
# the person leaves the editor; $text: what they saved before ({}: nothing)
proc leave {f {text {}}} { put $::D/go/.x $text ; file rename -force $::D/go/.x $::D/go/$f }
proc idle {} {
  if {![info exists ::libmgr::vacheck(run)]} { return 1 }
  return [expr {!$::libmgr::vacheck(run) && ![llength [safe set ::libmgr::vacheck(queue)]]}]
}
proc tell {n} { return [until "\[llength \$::told\] >= $n && \[idle\]"] }
proc noui {} { return [expr {![llength [info commands winfo]] || ![winfo exists .vacheck]}] }

# ---- C: the close
edit good
still 300
check {V2447-C1 while the editor is open nothing is checked} [list [runs] $told] {0 {}}
leave good.va "[va_text good {in out}]// edited\n"
tell 1
check {V2447-C2 the editor closed after a save: the view is compiled, one line in the Command window says so, and no window} \
  [list $told [runs] [noui] [regexp {// edited} [get $D/bin/last]]] {{{vl/good veriloga: No errors: module good}} 1 1 1}
check {V2447-C3 the compile is kept as a check's, for the next Netlist} [list [file isfile $D/net/vl__good.osdi.check/osdi] [file isfile $D/net/vl__good.osdi]] {1 0}
set told {}
edit good ; leave good.va ; tell 1
check {V2447-C4 closed with nothing saved: the answer comes without a compile} [list $told [runs]] {{{vl/good veriloga: No errors: module good (nothing changed since it was compiled)}} 1}
set told {}
edit bad ; leave bad.va "[va_text bad {in out}]// ERROR WARN\n" ; tell 1
check {V2447-C5 errors are said in the Command window too, with their count} $told {{vl/bad veriloga: 1 error}}
if {![noui]} { destroy .vacheck }
set told {} ; set n [runs]
edit bad ; leave bad.va ; tell 1
check {V2447-C6 a view with errors is compiled again at the next close, also when nothing was saved} [list $told [expr {[runs] - $n}]] {{{vl/bad veriloga: 1 error}} 1}
if {![noui]} { destroy .vacheck }
set told {} ; set n [runs]
edit good 1 ; leave good.va "[va_text good {in out}]// other\n" ; still 700
check {V2447-C7 opened read-only: no check} [list $told [runs]] [list {} $n]
set ::veriloga_check_on_close 0
edit good ; leave good.va ; still 700
check {V2447-C8 veriloga_check_on_close 0: no check} [list $told [runs]] [list {} $n]
set ::veriloga_check_on_close 1
set ::veriloga_compiler $D/bin/none_such
edit good ; leave good.va ; tell 1 ; edit bad ; leave bad.va ; tell 2
check {V2447-C9 no compiler installed: one line at a close, no window} [list $told [noui]] \
  [list [lmap c {good bad} {string cat "vl/$c veriloga: not checked: the compiler '$D/bin/none_such' was not found on PATH"}] 1]
set ::veriloga_compiler $D/bin/cc
set told {}
safe edit_file $D/loose/lone.va ; leave lone.va ; tell 1
check {V2447-C10 a file of no library, opened by the command edit_file} $told {{lone.va: No errors: module lone}}
set told {}
set ::libmgr::vacheck(ref) vl/inc ; set ::libmgr::vacheck(view) veriloga ; set ::libmgr::vacheck(first) [list $D/vl/inc/veriloga/part.inc 1]
set ::nopen [opened]
safe libmgr::vacheck_open ; until {[opened] > $::nopen} ; leave part.inc "// part ERROR\n" ; tell 1
check {V2447-C11 the check window's Open at Line on a file the view includes: at its close the VIEW is checked} $told {{vl/inc veriloga: No errors: module inc}}
set told {} ; set n [runs]
put $D/note.txt "a text\n" ; safe edit_file $D/note.txt ; leave note.txt ; still 500
check {V2447-C12 another text is not checked} [list $told [runs]] [list {} $n]
set told {}
edit good ; file rename $D/vl/good/veriloga $D/vl/good/away ; leave good.va ; still 700
file delete -force $D/vl/good/veriloga ; file rename $D/vl/good/away $D/vl/good/veriloga
check {V2447-C13 the view removed while its editor was open: nothing is said, nothing raised} $told {}
check {V2447-C14 no check of a close is in the session log: a replay closes no editor} $logged {}

set told {} ; set n [runs]
put $D/vl/inc/veriloga/defs.va "// only definitions\n" ; put $D/loose/defs.va "// only definitions\n"
foreach f [list $D/vl/inc/veriloga/defs.va $D/loose/defs.va] { set ::nopen [opened] ; safe edit_file $f ; until {[opened] > $::nopen} ; leave defs.va ; still 500 }
check {V2447-C15 a file of definitions, no cell's view, opened by edit_file: no check} [list $told [runs]] [list {} $n]
# the library's own folder is a link: by the Library Manager's door and by a path alone (Alt-2)
file link -symbolic $D/lnk $D/vl ; put $D/library.defs "DEFINE vl vl\nDEFINE sl lnk\n"
set told {} ; set ::nopen [opened]
safe libmgr::open_text_view sl good veriloga ; until {[opened] > $::nopen} ; leave good.va ; tell 1 ; set mid $told
set told {} ; set ::nopen [opened]
safe edit_file $D/lnk/bad/veriloga/bad.va ; until {[opened] > $::nopen} ; leave bad.va ; tell 1
check {V2447-C19 a library whose folder is a link: checked by both doors} \
  [list [llength $mid] [string match {sl/good veriloga: No errors: module good*} [lindex $mid 0]] [llength $told] [string match {*: 1 error} [lindex $told 0]]] {1 1 1 1}
put $D/library.defs "DEFINE vl vl\n"
# a compile whose warnings nobody was shown, or that another program made
put $D/tb.sch "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\nC {vl/warn.sym} 0 0 0 0 {name=x1}\nC {vl/slow.sym} 300 0 0 0 {name=x2}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\nC {devices/lab_pin.sym} 220 0 0 0 {name=l4 lab=in}\nC {devices/lab_pin.sym} 220 20 0 0 {name=l5 lab=out2}\nC {devices/vsource.sym} -300 0 0 0 {name=V1 value=1}\nC {devices/gnd.sym} -300 30 0 0 {name=l0 lab=0}\nC {devices/lab_pin.sym} -300 -30 0 0 {name=l3 lab=in}\n"
xschem load $D/tb.sch
xschem set netlist_type spice
set told {}
edit warn ; put [va warn] "[va_text warn {in out}]// WARN\n" ; safe xschem netlist
set mid [file isfile $D/net/vl__warn.osdi] ; set n [runs]
leave warn.va ; tell 1
check {V2447-C16 saved, netlisted with the editor open, then closed: the compile of Netlist is taken, and its warning is said} [list $mid $told [expr {[runs] - $n}]] {1 {{vl/warn veriloga: No errors: module warn (1 warning)}} 0}
if {![noui]} { destroy .vacheck }
set told {} ; set n [runs]
edit warn ; leave warn.va ; tell 1
check {V2447-C17 closed again with nothing saved: the warning is said again, no compile} [list $told [expr {[runs] - $n}]] {{{vl/warn veriloga: No errors: module warn (1 warning)}} 0}
if {![noui]} { destroy .vacheck }
set told {} ; set n [runs] ; unset -nocomplain ::veriloga_compiled_words
edit warn ; leave warn.va ; tell 1
check {V2447-C18 a compile whose words this program does not have (another one made it): compiled again, and the warning is said} [list $told [expr {[runs] - $n}]] {{{vl/warn veriloga: No errors: module warn (1 warning)}} 1}
if {![noui]} { destroy .vacheck }

# ---- Q: one after the other, and the latest text
set told {} ; set n [runs]
edit slow ; edit good
leave slow.va "[va_text slow {in out}]// SLOW\n"
until {$::libmgr::vacheck(run)}
leave good.va "[va_text good {in out}]// second\n"
tell 2
check {V2447-Q1 two views closed at once: both are checked, one after the other} [list $told [expr {[runs] - $n}]] \
  {{{vl/slow veriloga: No errors: module slow} {vl/good veriloga: No errors: module good}} 2}
set told {} ; set n [runs]
edit slow ; leave slow.va "[va_text slow {in out}]// SLOW one\n"
until {$::libmgr::vacheck(run)}
edit slow ; leave slow.va "[va_text slow {in out}]// SLOW two ERROR\n"
tell 1 ; still 300
check {V2447-Q2 closed again while it is checked: one answer, of the latest text} [list $told [expr {[runs] - $n}] [regexp {two ERROR} [get $D/bin/last]]] {{{vl/slow veriloga: 1 error}} 2 1}
if {![noui]} { destroy .vacheck }
set told {} ; set n [runs]
edit slow ; leave slow.va "[va_text slow {in out}]// SLOW three\n"
until {[runs] > $::n}
put [va slow] "[va_text slow {in out}]// SLOW WARN four\n"
tell 1
check {V2447-Q3 the text moved while it was compiled, and no editor is on it: it is checked again} [list $told [expr {[runs] - $n}]] {{{vl/slow veriloga: No errors: module slow (1 warning)}} 2}
if {![noui]} { destroy .vacheck }
set told {} ; set n [runs]
edit slow ; leave slow.va "[va_text slow {in out}]// SLOW five\n"
until {[runs] > $::n}
edit slow
put [va slow] "[va_text slow {in out}]// SLOW ERROR half an edit\n"
until {[idle]} ; still 200
set mid $told
leave slow.va "[va_text slow {in out}]// six\n"
tell 1
check {V2447-Q4 the text moved, and it is open in an editor again: nothing is said of it until that one closes} [list $mid $told] {{} {{vl/slow veriloga: No errors: module slow}}}

# the warnings are said once, whatever overtakes what
put [va slow] "[va_text slow {in out}]// SLOW WARN seven\n"
set told {} ; set n [runs]
edit slow ; leave slow.va ; until {$::libmgr::vacheck(run)}
edit slow ; leave slow.va ; until {[idle]} ; still 300
check {V2447-Q5 closed again with nothing saved while it is checked: one answer, with its warning, one compile} [list $told [expr {[runs] - $n}]] {{{vl/slow veriloga: No errors: module slow (1 warning)}} 1}
if {![noui]} { destroy .vacheck }
put [va slow] "[va_text slow {in out}]// SLOW WARN eight\n"
set told {} ; set n [runs]
edit slow ; leave slow.va ; until {[runs] > $::n}
set rc [safe xschem netlist]
until {[idle]} ; still 300
set mid [list $told [file isfile $D/net/vl__slow.osdi] [regexp vl__slow.osdi [get $D/net/tb.spice]]]
if {![noui]} { destroy .vacheck }
set told {} ; set n [runs]
edit slow ; leave slow.va ; until {[idle] && [llength $::told]} ; still 300
check {V2447-Q6 Netlist while the view is checked: the check says its warning, the netlist loads its own compile, and the next close says the warning without a compile} \
  [list $rc $mid $told [expr {[runs] - $n}] [glob -nocomplain -tails -directory $D/net *tmp*]] \
  {0 {{{vl/slow veriloga: No errors: module slow (1 warning)}} 1 1} {{vl/slow veriloga: No errors: module slow (1 warning)}} 0 {}}
if {![noui]} { destroy .vacheck }
put [va slow] [va_text slow {in out}]
put [va warn] [va_text warn {in out}]

# ---- B: editors that come back at once
set told {} ; set n [runs]
set ::editor "$D/ed/code -n"
set ::lcv {vl good veriloga}
safe libmgr::open_view ; until {[llength $::told]} ; safe libmgr::open_view ; still 700
check {V2447-B1 an editor known to hand the file to a running program: its end is no close; said once, and never `No errors`} \
  [list [llength $told] [string match "*good.va: the editor's command ($D/ed/code -n) ended after * s; the view was not checked. Compile and Check does it;*" [lindex $told 0]] [expr {[runs] - $n}]] {1 1 0}
set told {}
set ::editor $D/ed/myedit
safe libmgr::open_view ; until {[llength $::told]} ; still 300
check {V2447-B2 an editor nobody knows that comes back at once with the text as it was: the same} [list [llength $told] [string match {*myedit) ended after less than 1 s; the view was not checked.*} [lindex $told 0]] [expr {[runs] - $n}]] {1 1 0}
set told {}
set ::editor $D/ed/mysaver
safe libmgr::open_view ; tell 1
check {V2447-B3 ... and one that changed the text was an editor: checked} $told {{vl/good veriloga: No errors: module good}}
# the editor saves and ends before edit_file goes on after its start
set told {} ; set size0 [file size [va good]]
rename execute execute_2447
proc execute {args} {
  set r [uplevel 1 [linsert $args 0 execute_2447]]
  for {set k 0} {$k < 1000 && [file size [va good]] == $::size0} {incr k} { after 10 }
  return $r
}
safe libmgr::open_view
rename execute {} ; rename execute_2447 execute
tell 1
check {V2447-B6 ... also where it saved before xschem went on after starting it} [list [expr {[file size [va good]] > $size0}] $told] {1 {{vl/good veriloga: No errors: module good}}}
if {[file isdirectory /proc/[pid]] && [auto_execok setsid] ne {}} {
  set told {} ; set n [runs]
  set ::editor $D/ed/gvim
  edit good ; still 1500
  set mid [list $told [expr {[runs] - $n}]]
  leave good.va "[va_text good {in out}]// from the background\n" ; tell 1
  check {V2447-B4 a gvim without -f goes to the background: nothing while it has the file, the check when it is gone} [list $mid $told] {{{} 0} {{vl/good veriloga: No errors: module good}}}
} else { skip V2447-B4 {no /proc or no setsid} }
set got {}
foreach e {{gvim -f} gvim {gvim -f -geometry 90x28} {gvim --remote-tab} {gvim --remote-wait} vim {vim -g} {xterm -geometry 100x40 -e nano} {xterm -e gvim}
           {gnome-terminal -e vim} code {code --wait} emacsclient {emacsclient -n} emacs gedit {gedit -w} kate {kate --block} evim something} {
  lappend got [safe veriloga_editor_waits $e]
}
check {V2447-B5 which editors stay until the text is closed} $got {yes ask yes no yes yes ask yes ask ask no yes yes no yes ask yes ask yes ask ask}
set ::editor $D/ed/vim

# ---- X: leaving xschem with an editor open
put $D/quit.tcl "
set ::autosave_backup 0
set ::XSCHEM_LIBRARY_DEFS $D/library.defs
set ::netlist_dir $D/net
set ::veriloga_compiler $D/bin/cc
set ::editor $D/ed/vim
edit_file [va good]
after 1500 {set ::go 1} ; vwait ::go
puts LEAVING
flush stdout
exit 0
"
set n [runs] ; set ::nopen [opened]
set t0 [clock milliseconds]
set rc [catch {exec timeout 60 [info nameofexecutable] --nogui --pipe -q --nolog --norecent --script $D/quit.tcl < /dev/null 2>@1} txt]
set took [expr {[clock milliseconds] - $t0}]
set ed_there [expr {[opened] - $::nopen}]
leave good.va ; still 500
check {V2447-X1 xschem left with an editor open: it ends, and nothing is checked} [list $rc [regexp LEAVING $txt] $ed_there [expr {$took < 45000}] [expr {[runs] - $n}]] {0 1 1 1 0}

put [va slow] "[va_text slow {in out}]// SLOW at the end\n"
proc child {name text args} {
  global D
  put $D/$name.tcl "set ::autosave_backup 0\nset ::XSCHEM_LIBRARY_DEFS $D/library.defs\nset ::netlist_dir $D/net\nset ::veriloga_compiler $D/bin/cc\n$text"
  set rc [catch {exec timeout 60 [info nameofexecutable] --nogui --pipe -q --nolog --norecent {*}$args --script $D/$name.tcl < /dev/null 2>@1} txt]
  return [list $rc $txt]
}
lassign [child quit2 {libmgr::compile_check vl/slow veriloga 1
puts "RUNNING $::libmgr::vacheck(run) [llength [glob -nocomplain $::netlist_dir/*.check.tmp]]" ; flush stdout
quit_xschem
puts STILLTHERE
exit 0
}] rc txt
still 1300
check {V2447-X2 Quit while a check runs: nothing of it stays in the netlist folder} \
  [list $rc [regexp {RUNNING 1 1} $txt] [regexp STILLTHERE $txt] [glob -nocomplain -tails -directory $D/net *tmp*]] {0 1 0 {}}
put $D/rc "set veriloga_check_on_close 0\n"
set n [runs]
lassign [child rcoff "set ::editor $D/ed/mysaver
edit_file [va good]
after 1500 {set ::go 1} ; vwait ::go
puts \"SWITCH \$::veriloga_check_on_close\" ; exit 0
" --rcfile $D/rc] rc txt
check {V2447-X3 veriloga_check_on_close 0 in the rc file: no check at a close} [list $rc [regexp {SWITCH 0} $txt] [regexp {// saved} [get [va good]]] [expr {[runs] - $n}]] {0 1 1 0}

# ---- G: the window, the keyboard, the program's own text window
if {![info exists ::has_x] || !$::has_x} {
  skip {V2447-G0 to V2447-G20} {no display}
} else {
  proc body {} { return [expr {[winfo exists .vacheck.f.t] ? [.vacheck.f.t get 1.0 end] : {}}] }
  proc head {} { return [expr {[winfo exists .vacheck.head] ? [.vacheck.head cget -text] : {}}] }
  foreach c {good bad slow warn} { put [va $c] [va_text $c {in out}] }
  # the person types in another window of the program
  toplevel .typing ; entry .typing.e ; pack .typing.e ; update
  until {[winfo ismapped .typing.e]}
  focus -force .typing.e
  check {V2447-G0 the keyboard is in the entry} [until {[focus] eq {.typing.e}} 5000] 1
  set told {}
  edit bad ; leave bad.va "[va_text bad {in out}]// ERROR\n" ; tell 1
  check {V2447-G1 errors: the window comes up with them} [list [until {[winfo exists .vacheck] && [winfo viewable .vacheck]} 5000] [head] [regexp {bad\.va, line 3, column 1: error: a thing} [body]] [wm title .vacheck]] \
    {1 {1 error} 1 {Compile and Check: vl/bad veriloga}}
  still 800
  check {V2447-G2 ... and the keyboard stays where it was} [focus] .typing.e
  set tops [llength [winfo children .]]
  set told {}
  edit good ; leave good.va "[va_text good {in out}]// x\n" ; tell 1
  check {V2447-G3 a clean close of ANOTHER view leaves the window as it is} [list $told [head] [wm title .vacheck]] {{{vl/good veriloga: No errors: module good}} {1 error} {Compile and Check: vl/bad veriloga}}
  set told {}
  edit warn ; leave warn.va "[va_text warn {in out}]// WARN\n" ; tell 1
  check {V2447-G4 a warning of another view fills the same window, which still names the first} \
    [list [head] [regexp {Before this one, vl/bad veriloga: 1 error\.} [body]] [expr {[llength [winfo children .]] - $tops}]] {{No errors: module warn (1 warning)} 1 0}
  wm iconify .vacheck ; until {![winfo viewable .vacheck]} 5000 ; focus -force .typing.e ; until {[focus] eq {.typing.e}} 5000
  set told {}
  edit bad ; leave bad.va ; tell 1
  check {V2447-G5 from an icon it comes up again, and the keyboard stays} [list [until {[winfo viewable .vacheck]} 5000] [still 800] [focus] [head]] {1 {} .typing.e {1 error}}
  set told {}
  edit bad ; leave bad.va "[va_text bad {in out}]// repaired\n" ; tell 1
  check {V2447-G6 the view of the window is repaired: the window says it} [list $told [head] [regexp {Before this one} [body]]] {{{vl/bad veriloga: No errors: module bad}} {No errors: module bad} 0}
  still 1200
  check {V2447-G7 the window is an ordinary one once it is up} [wm focusmodel .vacheck] passive
  destroy .vacheck
  # a press while the check of a close runs
  set told {} ; set n [runs]
  edit slow ; leave slow.va "[va_text slow {in out}]// SLOW\n" ; until {$::libmgr::vacheck(run)}
  safe libmgr::compile_check vl/slow veriloga
  set mid [list [winfo exists .vacheck] [head]]
  until {[idle]}
  check {V2447-G8 Compile and Check pressed while the same view is checked: the window comes up with it, no second compiler} [list $mid [head] [expr {[runs] - $n}]] {{1 Compiling…} {No errors: module slow} 1}
  destroy .vacheck
  put [va slow] "[va_text slow {in out}]// SLOW again\n"
  edit slow ; leave slow.va ; until {$::libmgr::vacheck(run)}
  safe libmgr::compile_check vl/good veriloga
  until {[idle] && [winfo exists .vacheck]}
  check {V2447-G9 ... of another view: that one is checked next, in the window} [list [head] [wm title .vacheck]] {{No errors: module good} {Compile and Check: vl/good veriloga}}
  destroy .vacheck
  # a close while a check runs that was pressed for
  set told {} ; set logged {} ; set n [runs]
  put [va slow] "[va_text slow {in out}]// SLOW pressed\n"
  edit slow
  safe libmgr::compile_check vl/slow veriloga
  focus -force .typing.e ; until {[focus] eq {.typing.e}} 5000
  leave slow.va "[va_text slow {in out}]// SLOW ERROR left\n"
  until {[runs] > $::n + 1} ; until {[idle]}
  check {V2447-G14 Compile and Check pressed, and the editor closed while it runs: the window has the answer of the latest text, the keyboard stays, the log has the one press} \
    [list [head] [focus] [llength $logged] $told] {{1 error} .typing.e 1 {{vl/slow veriloga: 1 error}}}
  put [va slow] "[va_text slow {in out}]// SLOW once more\n"
  edit slow ; leave slow.va ; until {[runs] > $::n + 2}
  edit slow ; put [va slow] "[va_text slow {in out}]// SLOW half an edit\n" ; until {[idle]}
  set mid [list [head] [safe .vacheck.b.again instate disabled]]
  leave slow.va ; tell 2
  check {V2447-G15 the window up on a view that is open in an editor again when its text moved: it says so, then has the answer} [list $mid [head]] \
    {{{slow.va is open in an editor: it is checked when that is closed.} 0} {No errors: module slow}}
  set logged {}
  destroy .vacheck
  set told {} ; set n [runs]
  put [va slow] "[va_text slow {in out}]// SLOW WARN pressed\n"
  edit slow ; safe libmgr::compile_check vl/slow veriloga ; leave slow.va
  still 500 ; until {[idle]} ; still 300
  check {V2447-G16 Compile and Check pressed, and the editor closed with nothing saved while it runs: the window has the warning} \
    [list [head] [regexp {warning: a hint} [body]] [expr {[runs] - $n}]] {{No errors: module slow (1 warning)} 1 1}
  set told {} ; set n [runs]
  set ::nopen [opened] ; .vacheck.b.open invoke ; until {[opened] > $::nopen} ; leave slow.va ; tell 1 ; still 200
  check {V2447-G17 Open in Editor from that window, closed with nothing saved: the warning stays in it} \
    [list [head] [regexp {warning: a hint} [body]] $told [expr {[runs] - $n}]] {{No errors: module slow (1 warning)} 1 {{vl/slow veriloga: No errors: module slow (1 warning)}} 0}
  destroy .vacheck
  put [va slow] "[va_text slow {in out}]// SLOW ERROR pressed, window closed\n"
  set told {} ; edit slow ; safe libmgr::compile_check vl/slow veriloga ; destroy .vacheck ; leave slow.va ; tell 1
  check {V2447-G21 Compile and Check pressed, its window closed, then the editor closed with nothing saved: the error is said and the window comes up} \
    [list $told [until {[winfo exists .vacheck]} 5000] [head]] {{{vl/slow veriloga: 1 error}} 1 {1 error}}
  destroy .vacheck
  set logged {}
  put [va slow] "[va_text slow {in out}]// SLOW joined\n"
  edit slow ; leave slow.va ; until {$::libmgr::vacheck(run)}
  safe libmgr::compile_check vl/slow veriloga ; safe libmgr::compile_check vl/slow veriloga ; until {[idle]}
  check {V2447-G18 a press that joins the check of a close is in the session log, once} $logged {{log_action {veriloga_check vl/slow veriloga}}}
  set logged {}
  destroy .vacheck

  # no editor installed: the program's own text window
  set ::editor no_such_editor_2447
  rename veriloga_textwindow_ask textwindow_ask_2447
  proc veriloga_textwindow_ask {w f} { incr ::asked ; return $::answer }
  proc own {cell} { set was [winfo children .] ; set ::lcv [list vl $cell veriloga] ; libmgr::open_view ; update ; return [lindex [lmap w [winfo children .] {if {$w in $was} continue ; set w}] 0] }
  set asked 0 ; set told {}
  set w [own good]
  $w.buttons.dismiss invoke ; tell 1
  check {V2447-G10 the program's own text window closed: checked, and nothing asked where nothing was typed} [list $asked $told [winfo exists $w]] {0 {{vl/good veriloga: No errors: module good (nothing changed since it was compiled)}} 0}
  set told {}
  set w [own good]
  $w.text insert end "// ERROR typed\n"
  set answer cancel ; $w.buttons.dismiss invoke ; still 300
  set r [list $asked [winfo exists $w] $told]
  set answer yes ; event generate $w <Escape> ; if {[winfo exists $w]} { $w.buttons.dismiss invoke }
  tell 1
  check {V2447-G11 typed and not saved: it is asked first; Cancel keeps the window and checks nothing, Yes saves, and THAT text is checked} \
    [list $r [winfo exists $w] $told [regexp {ERROR typed} [get [va good]]]] {{1 1 {}} 0 {{vl/good veriloga: 1 error}} 1}
  put [va good] [va_text good {in out}]
  set told {}
  set w [own good] ; $w.text insert end "// ERROR typed\n"
  set answer no ; eval [wm protocol $w WM_DELETE_WINDOW] ; tell 1
  check {V2447-G12 No: the text on the disk is checked, the typed one is gone} [list $told [regexp ERROR [get [va good]]]] {{{vl/good veriloga: No errors: module good}} 0}
  set told {}
  set ::lcv {vl good veriloga} ; set was [winfo children .] ; safe libmgr::open_view_ro ; update
  foreach w [winfo children .] { if {$w ni $was && [winfo exists $w.buttons.dismiss]} { $w.buttons.dismiss invoke } }
  still 500
  check {V2447-G13 opened read-only in it: no check} $told {}
  # typed into it all the same
  set asked 0 ; set answer cancel ; set was [winfo children .] ; safe libmgr::open_view_ro ; update
  set w [lindex [lmap w [winfo children .] {if {$w in $was} continue ; set w}] 0]
  $w.text insert end "typed" ; $w.buttons.dismiss invoke
  set mid [list $asked [winfo exists $w]]
  if {[winfo exists $w]} { set answer no ; $w.buttons.dismiss invoke }
  still 500
  check {V2447-G19 opened read-only, typed in and dismissed: it is asked; still no check} [list $mid [winfo exists $w] $told] {{1 1} 0 {}}
  # Quit
  set asked 0 ; set answer cancel ; set w [own good] ; $w.text insert end "// typed\n"
  if {[llength [info commands veriloga_quit_ask]]} {
    safe quit_xschem
    set r [list $asked [winfo exists $w]]
    set answer no ; lappend r [safe veriloga_quit_ask] [winfo exists $w]
    set answer yes ; lappend r [safe veriloga_quit_ask] [winfo exists $w] [regexp {// typed} [get [va good]]]
    set asked 0 ; lappend r [safe veriloga_quit_ask] $asked
  } else { set r {Quit does not ask} ; destroy $w }
  check {V2447-G20 Quit with an unsaved Verilog-A text: it is asked; Cancel keeps xschem and the window, No goes on, Yes saves} $r {1 1 1 1 1 0 1 1 0}
  still 300 ; until {[idle]}
  put [va good] [va_text good {in out}]
  catch {destroy .vacheck} ; destroy .typing
  rename veriloga_textwindow_ask {} ; rename textwindow_ask_2447 veriloga_textwindow_ask
  set ::editor $D/ed/vim
}

# ---- R: the real compiler
if {[auto_execok openvaf-r] eq {}} {
  skip V2447-R1 {the compiler openvaf-r is not on PATH}
} else {
  set ::veriloga_compiler openvaf-r
  put [va good] [va_text good {in out}]
  set told {}
  edit good ; leave good.va [va_text good {in out} {I(out) <+ nope*V(in);}] ; tell 1
  edit good ; leave good.va [va_text good {in out} {I(out) <+ 2*V(in);}] ; tell 2
  edit good ; leave good.va ; tell 3
  check {V2447-R1 the real compiler: a misspelt name, repaired, and closed again} $told \
    {{vl/good veriloga: 1 error} {vl/good veriloga: No errors: module good} {vl/good veriloga: No errors: module good (nothing changed since it was compiled)}}
  if {![noui]} { destroy .vacheck }
}

rename xschem {} ; rename xschem_2447 xschem
rename libmgr::current_view {} ; rename current_view_2447 libmgr::current_view
set ::editor $ed_was
if {$tmpwas eq {}} { unset -nocomplain ::env(TMPDIR) } else { set ::env(TMPDIR) $tmpwas }
catch {test_scratch_drop $D}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
