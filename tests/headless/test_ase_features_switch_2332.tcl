# tests/headless/test_ase_features_switch_2332.tcl -- ISSUE 2332: ASE-L ASKS AN
# NGSPICE EXECUTABLE WHAT IT HAS.
#
# WHAT THE USER ASKED. How does ASE-L find out what one ngspice executable can
# do, so that a newer build's features can be offered in the forms? Is there a
# manifest file, or a way to ask the simulator?
#
# WHAT IS BUILT. An ngspice that has the switch `--features` prints what it has
# as `key=value` lines and reads no deck. ASE-L asks the executable that way
# FIRST. What the program said is kept by the file's path, time and size; what
# the moment did (no answer in time) is not, and the program is asked again.
# An executable without the switch is told apart by its first line; the decks
# run on both and their answer is what it was. A form offers a feature by ONE
# line of the answer: no file beside the installation and no version number is
# read for it. The tab `Global` is not fed from the answer: it shows what a run
# uses, found by its deck as before.
#
# WHAT THIS FILE HOLDS
#   G   the grammar of an answer, read from text                    (every arm)
#   A   one start: how it is asked, what is and is not believed, what
#       is asked again, on stand-in executables                       (every arm)
#   B   the stamp: asked once, asked again for a file that moved      (every arm)
#   C   the reader of one key and the gate                            (every arm)
#   D   the probe decks beside the switch; the one place the answer
#       lives in; Detect and the cure probe                           (every arm)
#   E   the tab `Global` shows what a run uses, by the deck           (every arm)
#   F   the one line a person reads                                   (every arm)
#   R   the reason a feature is not offered, in one sentence          (every arm)
#   U   the form itself and the row editor                            (a display)
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_features_switch_2332
#
# T2332_OFF=1 takes the adapter's hook away before the first row: every row that
# needs the executable to be asked is then red, which is how they were seen red.

set fail 0; set npass 0
# every line of the suite, and to the file T2332_OUT names too when it is set (the
# launcher shows only the red lines and the `skip:` lines of a run)
proc say {line} {
  puts $line
  if {[info exists ::env(T2332_OUT)] && $::env(T2332_OUT) ne {}} {
    catch {set fd [open $::env(T2332_OUT) a] ; puts $fd $line ; close $fd}
  }
}
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {[string range $got 0 400]} (exp {[string range $exp 0 400]}) : FAIL"; incr fail }
}
proc check_true {name got} { check $name [expr {$got ? 1 : 0}] 1 }

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch feat2332]
set ::autosave_backup 0
set SIM ngspice

proc s_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  set rc [catch {uplevel #0 [linsert $args 0 $cmd]} r]
  if {$rc} { return "RAISED:[lindex [split $r "\n"] 0]" }
  return $r
}
# how many lines an answer holds, and the value of one line, said without a raise: a row
# whose value cannot be read is red by itself, and the rows after it still run
proc nlines {a} {
  if {[catch {dict size [dict get $a lines]} n]} { return "RAISED:$n" }
  return $n
}
proc val_of {a key} {
  if {[catch {dict get [ase::feature_get $a $key] value} v]} { return "RAISED:$v" }
  return $v
}
# an answer without the name of the file it is about, for a row that pins the whole answer
proc bare {a} { catch {dict unset a exe} ; return $a }
# one ask of a stand-in, as a row pins it
proc ask {f {words {}}} { return [bare [s_ans ase::sim_features_at $::SIM $f $words]] }
# 1 when the process a stand-in noted in `file` is no more (the note holds its number)
proc pid_gone {file} {
  set n [string trim [slurp $file]]
  if {![string is integer -strict $n]} { return "no number in the note" }
  if {![file isdirectory /proc/self]} { return 1 }
  return [expr {[file exists /proc/$n] ? 0 : 1}]
}
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }

if {[info exists ::env(T2332_OFF)] && $::env(T2332_OFF) eq {1}} {
  catch {dict unset ::ase::backends ngspice features}
  say "note: T2332_OFF=1 -- the adapter's hook `features` was taken away for this run"
}

# ---- stand-in executables ---------------------------------------------------
# A shell script in this suite's scratch folder. Asked with the switch as its
# last word it runs `onswitch` (shell text) and ends; started any other way it
# ends with status 1 and prints nothing. It notes every start (`f` for the
# switch, `d` for anything else), the words it was started with and the folder
# it was started in, in files beside itself: never in the folder it runs in.
# The one delete of this suite: a note file of a stand-in, and only a plain file that
# lies inside this suite's own scratch folder. Any other path is refused.
proc note_rm {p} {
  if {$::scratch eq {}} { return }
  set s [file normalize $::scratch]
  set q [file normalize $p]
  if {[string first $s/ $q] != 0 || ![file isfile $q]} { return }
  catch {file delete -- $q}
}
proc fake {name onswitch} {
  set p [file join $::scratch $name]
  set f [open $p w]
  puts $f "#!/bin/sh"
  puts $f "last=; for w in \"\$@\"; do last=\$w; done"
  puts $f "if \[ \"\$last\" = \"--features\" \]; then"
  puts $f "  echo f >> '$p.starts'"
  puts $f "  printf '%s\\n' \"\$*\" > '$p.argv'"
  puts $f "  pwd > '$p.cwd'"
  puts $f "  ls -A | wc -l > '$p.files'"
  puts $f $onswitch
  puts $f "  exit 0"
  puts $f "fi"
  puts $f "echo d >> '$p.starts'"
  puts $f "exit 1"
  close $f
  file attributes $p -permissions 0755
  foreach x {starts argv cwd files} { note_rm $p.$x }
  return $p
}
proc slurp {p} {
  if {![file exists $p]} { return {} }
  set f [open $p r] ; set t [read $f] ; close $f
  return $t
}
# how often a stand-in was started with the switch, and without it
proc starts {p {kind f}} { return [regexp -all -line "^$kind\$" [slurp $p.starts]] }
# a file holding exactly `text`, for a stand-in to print
proc answer_file {name text} {
  set p [file join $::scratch $name]
  set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f
  return $p
}
proc cat_of {name text} { return "  cat '[answer_file $name $text]'" }

set NAMES {reltol abstol vntol chgtol trtol gmin method maxord itl1 itl4 gminsteps srcsteps}
# a whole answer in the executable's own form; reltol's default is one no ngspice has
set BASE [list format=1 version=77 {build.date=Mon Jan  1 00:00:00 UTC 2024} \
  feature.klu=1 feature.osdi=0 capability.accuracy=1 capability.tran-temp=1 \
  capability.stb=2 capability.probe=0 \
  option.reltol.type=real option.reltol.default=0.002 \
  option.abstol.type=real option.abstol.default=1e-12 option.abstol.unit=A \
  option.vntol.type=real option.vntol.default=1e-06 \
  option.chgtol.type=real option.chgtol.default=1e-14 \
  option.trtol.type=real option.trtol.default=7 \
  option.gmin.type=real option.gmin.default=1e-12 \
  option.method.type=word option.method.words=trap,trapezoidal,gear option.method.default=trap \
  option.maxord.type=integer option.maxord.default=2 \
  option.itl1.type=integer option.itl1.default=100 \
  option.itl4.type=integer option.itl4.default=10 \
  option.gminsteps.type=integer option.gminsteps.default=1 \
  option.srcsteps.type=integer option.srcsteps.default=1 \
  option.cshunt.type=real option.cshunt.default= \
  analysis.tran=1 {device.Resistor=Simple linear resistor}]
set BASETXT "[join $BASE "\n"]\n"
# a run that reads no start-up file, as ase::opt_startup_for_run says it (the rows
# about the tab's defaults must not depend on what the HOME of this run holds)
set NORC [dict create skip 1 text {} from {} stamp skip ours 0 as {}]

# the real executables: the stock one, and one that has the switch (the first
# candidate that is there and answers it)
set STOCK /usr/bin/ngspice
set HASSTOCK [expr {[file executable $STOCK] && ![file isdirectory $STOCK]}]
set CANDS {}
if {[info exists ::env(T2332_NGSPICE)] && $::env(T2332_NGSPICE) ne {}} { lappend CANDS $::env(T2332_NGSPICE) }
lappend CANDS [file join [test_real_home] .local bin ngspice] \
              [file join [test_real_home] dev ngspice-ver_55 build-ver_55 stage bin ngspice]
# The candidate is asked HERE, by this suite's own start of it, and not through the
# code under test: were that code to stop believing a real executable, the rows about
# it must go red, and a search that asked the code would turn them into a skip.
proc exe_states_format {exe} {
  if {[auto_execok timeout] eq {}} { return 0 }
  set nul [expr {$::tcl_platform(platform) eq {windows} ? {NUL} : {/dev/null}}]
  if {[catch {exec timeout -k 2 5 $exe -b -n --features < $nul 2> $nul} out]} { return 0 }
  return [regexp {^format=[0-9]+(\n|$)} $out]
}
set SWEXE {}
foreach c $CANDS {
  if {![file executable $c] || [file isdirectory $c]} { continue }
  if {[exe_states_format $c]} { set SWEXE $c ; break }
}
say "note: stock ngspice [expr {$HASSTOCK ? $STOCK : {(none)}}]; an executable with the switch: [expr {$SWEXE ne {} ? $SWEXE : {(none)}}]"

# ============================================================================
# SECTION G -- THE GRAMMAR
# ============================================================================
if {[catch {
set P ::ase::backend::ngspice::features_parse
proc g_why {text} {
  set a [s_ans $::P $text]
  if {[catch {dict get $a known} k]} { return $a }
  if {$k eq {1}} { return [list known [dict get $a format] [dict get $a later] [dict size [dict get $a lines]]] }
  return [dict get $a why]
}
check {G1 a whole answer is read line by line under each line's own key} \
  [g_why $BASETXT] [list known 1 0 [llength $BASE]]
check {G2 nothing printed, a last line with no newline, a first line that is not the format line: none is believed, each with its reason} \
  [list [g_why {}] [g_why "format=1\nversion=77"] [g_why "ngspice-45\nformat=1\n"] [g_why "\n"] \
        [g_why "format=one\n"] [g_why "format=1 \n"] [g_why " format=1\n"]] \
  {empty cut noswitch noswitch noswitch noswitch noswitch}
check {G3 a line with no `=`, a key that is not of the grammar, a character that is not printable ASCII, a key twice: not believed} \
  [list [g_why "format=1\nversion\n"] [g_why "format=1\nbad key=1\n"] [g_why "format=1\n=1\n"] \
        [g_why "format=1\nk(1)=2\n"] [g_why "format=1\nk=a\tb\n"] [g_why "format=1\nk=é\n"] \
        [g_why "format=1\n\nk=1\n"] [g_why "format=1\nk=1\nk=2\n"]] \
  {line line line line line line line twice}
check {G4 a later format number: the number is read and no line} \
  [list [g_why "format=2\nversion=99\ncapability.accuracy=1\n"] [g_why "format=2\nthis is not a line of format 1\n"]] \
  {{known 2 1 0} {known 2 1 0}}
set HARD "format=1\nk.eq=a=b=c\nk.blank=two  words\nk.bracket=\[exit 3\]\nk.dollar=\$::env(HOME)\nk.brace=\{ open\nk.quote=\"half\nk.back=a\\nb\nk.empty=\n"
set hv [s_ans $P $HARD]
check {G5 a value holding `=`, blanks, a bracketed command, a dollar name, an open brace, a quote and a backslash is kept as the text it is} \
  [s_ans apply {{a} {
     set out {}
     foreach k {k.eq k.blank k.bracket k.dollar k.brace k.quote k.back k.empty} {
       lappend out [dict get [ase::feature_get $a $k] value]
     }
     return $out }} $hv] \
  [list a=b=c {two  words} "\[exit 3\]" "\$::env(HOME)" "\{ open" "\"half" "a\\nb" {}]
check {G6 a format line with a leading zero, a sign, a letter or no number is not the format's line} \
  [list [g_why "format=01\nversion=77\n"] [g_why "format=+1\n"] [g_why "format=1x\n"] [g_why "format=\n"] [g_why "format=00\n"]] \
  {noswitch noswitch noswitch noswitch noswitch}
check {G9 format 0 is no format: an answer that opens with it reads as one of a program without the switch} \
  [list [g_why "format=0\n"] [g_why "format=0\ncapability.accuracy=1\n"]] {noswitch noswitch}
check {G7 a value that ends in a blank is not believed; a blank inside a value or at its start is text} \
  [list [g_why "format=1\ncapability.accuracy=1 \n"] [g_why "format=1\nk=two  words\nj= x\n"]] \
  {line {known 1 0 3}}
check {G8 a carriage return and a line feed together end a line; a carriage return alone is no line end and no character of a value} \
  [list [g_why "format=1\r\nversion=77\r\ncapability.accuracy=1\r\n"] [g_why "format=1\rcapability.accuracy=1\n"] \
        [g_why "format=1\nversion=7\rx=1\n"] [g_why "format=1\nversion=77\r"]] \
  {{known 1 0 3} noswitch line cut}
} gerr]} { check {G0 section G ran to the end} "RAISED:$gerr" {} }

# ============================================================================
# SECTION A -- ONE START
# ============================================================================
if {[catch {
set nd0 [expr {[info exists ::netlist_dir] ? $::netlist_dir : {<unset>}}]
set tb [expr {[info exists ::env(TMPDIR)] && $::env(TMPDIR) ne {} && [file isdirectory $::env(TMPDIR)] ? $::env(TMPDIR) : $::XSCHEM_TMP_DIR}]
set tb [file normalize $tb]

set fa [fake sw_whole [cat_of whole.txt $BASETXT]]
set a [s_ans ase::sim_features_at $SIM $fa {}]
check {A1 an executable that prints a whole answer and ends with status 0 is believed} \
  [list [s_ans ase::feature_get $a format] [s_ans ase::feature_get $a version] \
        [s_ans ase::feature_get $a capability.accuracy]] \
  {{measured 1 value 1} {measured 1 value 77} {measured 1 value 1}}
check {A2 it was started once, with `-b`, `-n` and the switch last, in an empty folder of its own under the temporary folder, which is gone again} \
  [list [starts $fa] [string trim [slurp $fa.argv]] [string trim [slurp $fa.files]] \
        [string match [file join $tb xschem_optdef_[pid]_*] [string trim [slurp $fa.cwd]]] \
        [file exists [string trim [slurp $fa.cwd]]] \
        [llength [glob -nocomplain -directory $tb xschem_optdef_[pid]_*]]] \
  {1 {-b -n --features} 0 1 0 0}
check {A3 asking moved no netlist folder} \
  [expr {[info exists ::netlist_dir] ? $::netlist_dir : {<unset>}}] $nd0

set fb [fake sw_args [cat_of whole.txt $BASETXT]]
set a [s_ans ase::sim_features_at $SIM $fb {-r out.raw -o log.txt > zap.txt -D k=v}]
check {A4 the entry's own words go along without the ones that direct output or redirect, and no such file is made} \
  [list [s_ans ase::feature_get $a format] [string trim [slurp $fb.argv]] \
        [file exists [file join [pwd] zap.txt]] [file exists [file join [pwd] out.raw]] [file exists [file join [pwd] log.txt]]] \
  {{measured 1 value 1} {-b -D k=v -n --features} 0 0 0}

set f [fake sw_hard [cat_of hard.txt $HARD]]
set a [s_ans ase::sim_features_at $SIM $f {}]
check {A5 a value that is a bracketed command or a dollar name is text: nothing ran, and xschem goes on} \
  [list [s_ans ase::feature_get $a k.bracket] [s_ans ase::feature_get $a k.dollar] [expr {1 + 1}]] \
  [list [list measured 1 value "\[exit 3\]"] [list measured 1 value "\$::env(HOME)"] 2]

set many "format=1\n"
for {set i 0} {$i < 10000} {incr i} { append many "k.$i=v$i\n" }
set f [fake sw_many [cat_of many.txt $many]]
set a [s_ans ase::sim_features_at $SIM $f {}]
check {A6 ten thousand lines are read, each under its key} \
  [list [nlines $a] [s_ans ase::feature_get $a k.9999] [s_ans ase::feature_get $a k.0]] \
  {10001 {measured 1 value v9999} {measured 1 value v0}}

set f [fake sw_long [cat_of long.txt "format=1\nlong=[string repeat x 100000]\nafter=1\n"]]
set a [s_ans ase::sim_features_at $SIM $f {}]
check {A7 a line of a hundred thousand characters is read whole, and the line after it} \
  [list [string length [val_of $a long]] [s_ans ase::feature_is $a after]] {100000 1}

set f [fake sw_status "  cat '[answer_file st.txt $BASETXT]'\n  exit 1"]
check {A8 the format line and then status 1: not believed} \
  [ask $f] {known 0 why status}
set f [fake sw_nothing {  :}]
check {A9 nothing printed and status 0: not believed} \
  [ask $f] {known 0 why empty}
set f [fake sw_cut [cat_of cut.txt "format=1\nversion=77\ncapability.accuracy=1"]]
check {A10 an answer whose last line has no newline: not believed} \
  [ask $f] {known 0 why cut}
set f [fake sw_noeq [cat_of noeq.txt "format=1\nthis line has no equals sign\n"]]
check {A11 a line with no `=`: not believed} \
  [ask $f] {known 0 why line}
set f [fake sw_banner [cat_of banner.txt "** some simulator : hello\nformat=1\n"]]
check {A12 a first line that is not the format line: no switch} \
  [ask $f] {known 0 why noswitch}
set f [fake sw_stderr "  echo 'a complaint on the standard error' >&2\n  cat '[answer_file se.txt $BASETXT]'"]
check {A13 what is printed on the standard error is no line of the answer} \
  [s_ans ase::feature_get [s_ans ase::sim_features_at $SIM $f {}] version] {measured 1 value 77}

## it reads its standard input: the null device, never xschem's own
set f [fake sw_stdin "  n=\$(wc -c)\n  printf 'format=1\\nstdin.bytes=%s\\n' \"\$n\""]
set t0 [clock milliseconds]
set a [s_ans ase::sim_features_at $SIM $f {}]
check {A14 an executable that reads its standard input reads nothing and ends: it is not xschem's own input} \
  [list [regsub -all {\s} [s_ans ase::feature_get $a stdin.bytes] {}] [expr {[clock milliseconds] - $t0 < 2500}]] \
  {measured1value0 1}

if {![llength [ase::cap_timeout_cmd]]} {
  say "skip: A15 A16 -- no `timeout` program on this machine: an executable is then not asked at all"
  set f [fake sw_whole2 [cat_of whole.txt $BASETXT]]
  check {A15n with no way to end a program that does not answer, the executable is not started} \
    [list [ask $f] [starts $f]] {{known 0 why nocap} 0}
} else {
  set p [file join $scratch sw_sleep]
  set f [fake sw_sleep "  echo \$\$ > '$p.pid'\n  exec sleep 30"]
  set a [ask $f]
  check {A15 an executable that never ends is given up at the deadline and is not believed: it was started once and is no more} \
    [list $a [starts $f] [pid_gone $p.pid]] {{known 0 why deadline} 1 1}
  set b [ask $f]
  set n1 [starts $f]
  settle
  set c [ask $f]
  check {A15b it is not waited for twice in one moment, and it is asked again the next time the answer is needed} \
    [list $b $n1 $c [starts $f] [pid_gone $p.pid]] {{known 0 why deadline} 1 {known 0 why deadline} 2 1}
  set p [file join $scratch sw_flood]
  set f [fake sw_flood "  echo \$\$ > '$p.pid'\n  exec yes format=1"]
  set a [ask $f]
  check {A16 an executable that prints without end is left at the size bound and is not believed: it was started once and is no more} \
    [list $a [starts $f] [pid_gone $p.pid]] {{known 0 why big} 1 1}
  ## slow once, well afterwards: what the moment did is not what the program is
  set p [file join $scratch sw_once]
  set f [fake sw_once "  if \[ ! -e '$p.mark' \]; then : > '$p.mark'; exec sleep 30; fi\n  cat '[answer_file once.txt $BASETXT]'"]
  set a1 [ask $f]
  settle
  set a2 [s_ans ase::sim_features_at $SIM $f {}]
  set n2 [starts $f]
  set a3 [s_ans ase::sim_features_at $SIM $f {}]
  check {A19 a program that is slow once and answers well afterwards is believed at the next ask of the session, the gate then reads 1, and that answer is kept} \
    [list $a1 [s_ans ase::feature_is $a2 capability.accuracy] [val_of $a2 version] $n2 [expr {$a3 eq $a2}] [starts $f]] \
    {{known 0 why deadline} 1 77 2 1 2}
}
check {A17 a file that is no program, and an empty name, are not started and say why} \
  [list [bare [s_ans ase::sim_features_at $SIM {} {}]] \
        [s_ans dict get [s_ans ase::sim_features_at $SIM [file join $scratch no_such_program] {}] known]] \
  {{known 0 why noexe} 0}
set f [fake sw_cr [cat_of cr.txt "format=1\rcapability.accuracy=1\n"]]
set g [fake sw_crlf [cat_of crlf.txt "format=1\r\nversion=77\r\ncapability.accuracy=1\r\n"]]
set a [s_ans ase::sim_features_at $SIM $g {}]
check {A20 a program whose lines end in a carriage return and a line feed is read as the same lines; one whose first line ends in a carriage return alone is not believed} \
  [list [val_of $a version] [s_ans ase::feature_is $a capability.accuracy] [nlines $a] [ask $f]] {77 1 3 {known 0 why noswitch}}
check {A18 no start of this section left a folder under the temporary folder} \
  [llength [glob -nocomplain -directory $tb xschem_optdef_[pid]_*]] 0
} aerr]} { check {A0 section A ran to the end} "RAISED:$aerr" {} }

# ============================================================================
# SECTION B -- THE STAMP
# ============================================================================
if {[catch {
set f [fake st_one [cat_of whole.txt $BASETXT]]
set n0 $::ase::sim_features_starts
set a [ase::sim_features_at $SIM $f {}]
for {set i 0} {$i < 5} {incr i} { set b [ase::sim_features_at $SIM $f {}] }
check {B1 the same file is asked once, however often the question comes} \
  [list [starts $f] [expr {$::ase::sim_features_starts - $n0}] [expr {$a eq $b}]] {1 1 1}
file mtime $f [expr {[file mtime $f] + 7}]
ase::sim_features_at $SIM $f {}
check {B2 a file with a new date is asked again} [starts $f] 2
set mt [file mtime $f]
set fh [open $f a] ; puts $fh "# one more line" ; close $fh
file mtime $f $mt
ase::sim_features_at $SIM $f {}
ase::sim_features_at $SIM $f {}
check {B3 a file with the same date and a new size is asked again, once} [starts $f] 3
ase::sim_features_at $SIM $f {-D a=1}
ase::sim_features_at $SIM $f {-D a=1}
ase::sim_features_at $SIM $f {}
check {B4 the same file with other words is another question, asked once; the first is still kept} [starts $f] 4
ase::sim_caps_clear
ase::sim_features_at $SIM $f {}
check {B5 the lever that forgets the probe decks' answers forgets this one too} [starts $f] 5
set g [fake st_none {  echo "no such switch here"}]
ase::sim_features_at $SIM $g {}
ase::sim_features_at $SIM $g {}
check {B6 "has no switch" is kept as well: asked once} \
  [list [starts $g] [ask $g]] {1 {known 0 why noswitch}}

## however many forms open: the forms' own kept answers are forgotten each time
set h [fake st_forms [cat_of whole.txt $BASETXT]]
set vals {}
for {set i 0} {$i < 3} {incr i} {
  ase::opt_defaults_forget
  lappend vals [dict get [ase::opt_defaults_at $SIM $h {} $NORC] known]
}
ase::sim_features_at $SIM $h {}
check {B7 the options form does not ask the question: three openings start the listing deck each time and the switch never; one question then starts it once} \
  [list $vals [starts $h] [expr {[starts $h d] >= 3}]] {{0 0 0} 1 1}
} berr]} { check {B0 section B ran to the end} "RAISED:$berr" {} }

# ============================================================================
# SECTION C -- THE READER OF ONE KEY, AND THE GATE
# ============================================================================
if {[catch {
set A [s_ans ::ase::backend::ngspice::features_parse $BASETXT]
set L [s_ans ::ase::backend::ngspice::features_parse "format=3\ncapability.accuracy=1\n"]
check {C1 the reader says measured with the value, or not measured with the reason, and never a value nobody stated} \
  [list [s_ans ase::feature_get $A capability.accuracy] [s_ans ase::feature_get $A capability.probe] \
        [s_ans ase::feature_get $A option.cshunt.default] [s_ans ase::feature_get $A capability.nosuch] \
        [s_ans ase::feature_get {known 0 why noswitch} capability.accuracy] \
        [s_ans ase::feature_get {known 0} capability.accuracy] [s_ans ase::feature_get {} capability.accuracy] \
        [s_ans ase::feature_get {known 2 format 1 later 0 lines {capability.accuracy 1}} capability.accuracy] \
        [s_ans ase::feature_get "not \{ a dict" format]] \
  {{measured 1 value 1} {measured 1 value 0} {measured 1 value {}} {measured 0 why absent} {measured 0 why noswitch} {measured 0} {measured 0} {measured 0} {measured 0}}
check {C2 a later format: the format is read, every other key is unmeasured} \
  [list [s_ans ase::feature_get $L format] [s_ans ase::feature_get $L capability.accuracy] \
        [s_ans ase::feature_is $L capability.accuracy]] \
  {{measured 1 value 3} {measured 0 why format} 0}
check {C3 the gate is true only for a key that was measured and is a level of 1 or more: 2 is, 0 is not, a line that is not there is not, and a fraction, a blank in front and a word are not} \
  [list [s_ans ase::feature_is $A capability.accuracy] [s_ans ase::feature_is $A capability.tran-temp] \
        [s_ans ase::feature_is $A capability.stb] [s_ans ase::feature_is $A capability.probe] \
        [s_ans ase::feature_is $A capability.nosuch] [s_ans ase::feature_is $A option.cshunt.default] \
        [s_ans ase::feature_is {known 0 why noswitch} capability.accuracy] [s_ans ase::feature_is {} capability.accuracy] \
        [s_ans ase::feature_is {known 1 format 1 later 0 lines {k 1.0 j { 1} i true}} k] \
        [s_ans ase::feature_is {known 1 format 1 later 0 lines {k 1.0 j { 1} i true}} j] \
        [s_ans ase::feature_is {known 1 format 1 later 0 lines {k 1.0 j { 1} i true}} i]] \
  {1 1 1 0 0 0 0 0 0 0 0}
# issue 2333: a capability's value is a LEVEL (the simulator's paper: a number
# that goes up when what a program relies on changes)
proc lvl {v} {
  set a [dict create known 1 format 1 later 0 lines [dict create k $v]]
  return [list [s_ans ase::feature_is $a k] [s_ans ase::feature_level $a k]]
}
check {C3b the values 1, 2 and 10 are levels and the level is the number; 0, an empty value, a sign, a fraction and letters are none; 08 is eight and 00 is none, read as digits and never as a number of Tcl's; a run of 300 digits is itself; where nothing is believed or the line is not there the level is 0} \
  [list [lvl 1] [lvl 2] [lvl 10] [lvl 0] [lvl {}] [lvl -1] [lvl 1.5] [lvl 1x] [lvl 08] [lvl 00] [lvl [string repeat 9 300]] \
        [s_ans ase::feature_level {known 0 why noswitch} k] [s_ans ase::feature_level $A capability.nosuch] [s_ans ase::feature_level {} k]] \
  [list {1 1} {1 2} {1 10} {0 0} {0 0} {0 0} {0 0} {0 0} {1 8} {0 0} [list 1 [string repeat 9 300]] 0 0 0]
check {C4 STRUCTURAL the readers hand no text to an evaluator, and the core procs spell no simulator's word} \
  [s_ans apply {{} {
     set bad {}
     foreach p {ase::features_run ase::sim_features_at ase::sim_features ase::feature_get ase::feature_is
                ase::sim_features_kept ase::feature_why_not ase::features_sentence
                ase::backend::ngspice::features ase::backend::ngspice::features_parse} {
       if {![llength [info commands ::$p]]} { lappend bad "$p MISSING" ; continue }
       set b {}
       foreach l [split [info body ::$p] "\n"] { if {![regexp {^\s*#} $l]} { append b $l "\n" } }
       foreach w {eval subst uplevel} { if {[regexp "\\y$w\\y" $b]} { lappend bad [list $p $w] } }
       if {[string match ase::backend::* $p]} { continue }
       foreach lit {ngspice --features spiceinit} {
         if {[string first $lit [string tolower $b]] >= 0} { lappend bad [list $p $lit] }
       }
     }
     return $bad }}] {}
check {C5 the answer lives in one place: a capability answer has no key for it, and the schema names none} \
  [list [expr {[lsearch -exact [s_ans ase::caps_keys capability] features] >= 0}] \
        [expr {[lsearch -exact [s_ans ase::caps_list_valued] features] >= 0}] \
        [llength [info commands ::ase::caps_features]]] \
  {0 0 0}
} cerr]} { check {C0 section C ran to the end} "RAISED:$cerr" {} }

# ============================================================================
# SECTION D -- THE PROBE DECKS BESIDE THE SWITCH
# ============================================================================
if {[catch {
set NDSAVE [expr {[info exists ::netlist_dir] ? $::netlist_dir : {ZZUNSET}}]
set LNSAVE [expr {[info exists ::local_netlist_dir] ? $::local_netlist_dir : {ZZUNSET}}]
set ::local_netlist_dir 0
set ::netlist_dir [file join $scratch simdir]
file mkdir $::netlist_dir

# the capability answer of `exe` with the executable asked first, and the same
# with the adapter's hook taken away (the code as it stood)
proc d_both {exe} {
  ase::sim_caps_clear
  set with [ase::sim_capabilities_at $::SIM $exe {}]
  set hook {}
  catch {set hook [dict get $::ase::backends ngspice features]}
  catch {dict unset ::ase::backends ngspice features}
  ase::sim_caps_clear
  set rc [catch {ase::sim_capabilities_at $::SIM $exe {}} without]
  if {$hook ne {}} { dict set ::ase::backends ngspice features $hook }
  ase::sim_caps_clear
  if {$rc} { error $without }
  return [list $with $without]
}
proc d_minus {caps} { if {[dict exists $caps features]} { dict unset caps features } ; return $caps }

set f [fake dk_sw [cat_of whole.txt $BASETXT]]
ase::sim_caps_clear
set c [ase::sim_capabilities_at $SIM $f {}]
check {D1 on an executable that has the switch the decks run all the same and the switch is asked once; the decks' answer holds no key for it, and what was asked is kept in its one place} \
  [list [dict get $c known] [expr {[starts $f d] >= 2}] [starts $f] [dict exists $c features] \
        [s_ans ase::feature_is [s_ans ase::sim_features_kept $SIM $f {}] capability.accuracy] \
        [val_of [s_ans ase::sim_features_kept $SIM $f {}] version]] \
  {1 1 1 0 1 77}
set n0 [starts $f] ; set d0 [starts $f d]
set c2 [ase::sim_capabilities_at $SIM $f {}]
check {D2 asked again, the kept answer is given: no start of either kind} \
  [list [expr {$c2 eq $c}] [expr {[starts $f] - $n0}] [expr {[starts $f d] - $d0}]] {1 0 0}
set g [fake dk_none {  echo "no such switch here"}]
ase::sim_caps_clear
set c [ase::sim_capabilities_at $SIM $g {}]
check {D3 on an executable without the switch the answer holds no key of the switch} \
  [list [dict get $c known] [dict exists $c features] [starts $g]] {1 0 1}
lassign [d_both $g] w wo
check {D4 and is, key for key, the answer the decks gave before the executable was asked first} \
  [expr {$w eq $wo}] 1

if {!$HASSTOCK} {
  say "skip: D5 D6 -- no stock ngspice at $STOCK (the rows for an executable without the switch ran on the stand-in: D3, D4)"
} else {
  set a [ase::sim_features_at $SIM $STOCK {}]
  check {D5 the stock ngspice does not know the switch: nothing is believed} \
    [list [dict get $a known] [dict get [ase::feature_get $a format] measured] [ase::feature_is $a capability.accuracy]] {0 0 0}
  say "note: D5 the stock ngspice answered {$a}"
  lassign [d_both $STOCK] w wo
  check {D6 on the stock ngspice the decks' answer is key for key what it was, and holds no key of the switch} \
    [list [dict get $w known] [dict exists $w features] [expr {$w eq $wo}] [expr {[dict size $w] >= 10}]] {1 0 1 1}
}
if {$SWEXE eq {}} {
  say "skip: D7 D8 D9 -- no ngspice that has the switch `--features` (looked at: [join $CANDS {, }])"
} else {
  ase::sim_caps_clear
  set a [ase::sim_features_at $SIM $SWEXE {}]
  set nl [nlines $a]
  say "note: D7 $SWEXE states format [val_of $a format], version [val_of $a version], $nl lines"
  check {D7 an ngspice with the switch answers: its format, its version, and a line for each option of the tab} \
    [list [s_ans dict get $a known] [s_ans dict get $a later] [expr {[string is integer -strict $nl] && $nl > 50}] \
          [s_ans apply {{a names} {
             set bad {}
             foreach n $names { if {![dict get [ase::feature_get $a option.$n.default] measured]} { lappend bad $n } }
             return $bad }} $a $NAMES]] {1 0 1 {}}
  lassign [d_both $SWEXE] w wo
  check {D8 on it the decks' answer is key for key what it was} \
    [list [dict get $w known] [dict exists $w features] [expr {$w eq $wo}] [expr {[dict size $wo] >= 10}]] {1 0 1 1}
  ase::sim_capabilities_at $SIM $SWEXE {}
  check {D9 and after the measurement what is kept is what the executable answered when it was asked alone} \
    [expr {[s_ans ase::sim_features_kept $SIM $SWEXE {}] eq $a}] 1

  ## a wrapper that is slow to say what it has ONCE (its first start with the switch sleeps past
  ## every deadline) and is the real executable in everything else
  proc d_slow {name exe} {
    set p [file join $::scratch $name]
    set fh [open $p w]
    puts $fh "#!/bin/sh"
    puts $fh "last=; for w in \"\$@\"; do last=\$w; done"
    puts $fh "if \[ \"\$last\" = \"--features\" \]; then"
    puts $fh "  echo f >> '$p.starts'"
    puts $fh "  if \[ ! -e '$p.mark' \]; then : > '$p.mark'; exec sleep 30; fi"
    puts $fh "fi"
    puts $fh "exec '$exe' \"\$@\""
    close $fh
    file attributes $p -permissions 0755
    return $p
  }
  set sp [d_slow dk_slow $SWEXE]
  ase::sim_caps_clear
  set c1 [ase::sim_capabilities_at $SIM $sp {}]
  set line1 [s_ans ase::variant_detected $SIM $sp $c1 {}]
  set st1 [starts $sp]
  settle
  set c2 [ase::sim_capabilities_at $SIM $sp {}]
  set line2 [s_ans ase::variant_detected $SIM $sp $c2 {}]
  set st2 [starts $sp]
  set gate [s_ans ase::feature_is [s_ans ase::sim_features_at $SIM $sp {}] capability.accuracy]
  set line3 [s_ans ase::variant_status $SIM $sp {}]
  check {D10 a program that was slow to say what it has at one Detect is asked again at the next: that Detect did not wait for it twice, the line then says it was asked, the gate reads 1, and the line read without a start says the same} \
    [list [dict get $c1 known] [string first {asked what it has} $line1] $st1 \
          [expr {[string first {asked what it has} $line2] >= 0}] $st2 $gate [expr {$line3 eq $line2}] [starts $sp]] \
    {1 -1 1 1 2 1 1 2}
  check {D12 the line of that first Detect says that the program did not say what it has this time, why, and to press Detect once more} \
    [string match {* It did not say what it has this time (no answer in time); press Detect to ask it once more.} $line1] 1

  ## the cure probe measures an entry under a shorter budget than a Detect has
  set sq [d_slow dk_cure $SWEXE]
  catch {ase::sim_clear}
  ase::sim_caps_clear
  ase::sim_register cure2332 $sq
  set full $::ase::cap_budget_ms ; set pc $::ase::probe_cure_ms
  set ::ase::cap_budget_ms 30000 ; set ::ase::probe_cure_ms 12000
  set rc [catch {ase::probe_cure_entries $SIM ask} cured]
  set ::ase::cap_budget_ms $full ; set ::ase::probe_cure_ms $pc
  set have [s_ans ase::sim_caps_have_path $SIM $sq {}]
  settle
  set gate [s_ans ase::feature_is [s_ans ase::sim_features_at $SIM $sq {}] capability.accuracy]
  set line [s_ans ase::variant_status $SIM $sq {}]
  say "note: D11 the cure probe answered {$cured}; the decks' answer of the entry is kept: $have"
  check {D11 after the cure probe measured an entry under its shorter budget while the program was slow to say what it has, the row editor's line and the gate say the same once it has answered} \
    [list $rc $have $gate [expr {[string first {asked what it has} $line] >= 0}]] {0 1 1 1}
  catch {ase::sim_clear}
  ase::sim_caps_clear
}
if {$NDSAVE eq {ZZUNSET}} { unset -nocomplain ::netlist_dir } else { set ::netlist_dir $NDSAVE }
if {$LNSAVE eq {ZZUNSET}} { unset -nocomplain ::local_netlist_dir } else { set ::local_netlist_dir $LNSAVE }
} derr]} { check {D0 section D ran to the end} "RAISED:$derr" {} }

# ============================================================================
# SECTION E -- THE DEFAULTS OF THE TAB `Global`
# ============================================================================
if {[catch {
set ::cap_starts 0
rename ::ase::cap_run ::ase::cap_run_2332
proc ::ase::cap_run {args} { incr ::cap_starts ; return [uplevel 1 [linsert $args 0 ::ase::cap_run_2332]] }
proc e_shown {a names} {
  set out {}
  foreach n $names {
    set d [ase::opt_default_for ngspice $n $a]
    lappend out [list $n [dict get $d value] [dict get $d source]]
  }
  return $out
}
# a stand-in installation: a wrapper that points `exe` at a start-up folder of its own, whose
# `spinit` sets two options of the tab
proc e_site {name exe} {
  set dir [file join $::scratch site_$name]
  file mkdir $dir
  set fh [open [file join $dir spinit] w]
  puts $fh "* the start-up file of a stand-in installation\noption reltol=1e-5\noption method=gear"
  close $fh
  set p [file join $::scratch wrap_$name]
  set fh [open $p w]
  puts $fh "#!/bin/sh\nSPICE_SCRIPTS='$dir'; export SPICE_SCRIPTS\nexec '$exe' \"\$@\""
  close $fh
  file attributes $p -permissions 0755
  return $p
}
set f [fake gl_all [cat_of whole.txt $BASETXT]]
ase::opt_defaults_forget
set n0 $::cap_starts
set a [ase::opt_defaults_at $SIM $f {} $NORC]
check {E1 what an executable states is not what the tab shows: one that states a default for every option and prints no listing gets the documented figures, by the deck, and the form does not ask the switch} \
  [list [dict get $a known] [expr {$::cap_starts - $n0 >= 1}] [starts $f] [e_shown $a {reltol method}]] \
  {0 1 0 {{reltol 1e-3 documented} {method trap documented}}}

set h [fake gl_none {  echo "no such switch here"}]
ase::opt_defaults_forget
set n0 $::cap_starts
set a [ase::opt_defaults_at $SIM $h {} $NORC]
check {E4 an executable without the switch is asked by the deck as before; this one prints no listing, so the documented defaults are shown} \
  [list [dict get $a known] [expr {$::cap_starts - $n0}] [e_shown $a {reltol}]] {0 1 {{reltol 1e-3 documented}}}

if {$SWEXE eq {}} {
  say "skip: E2 E3 E5 -- no ngspice that has the switch `--features` (looked at: [join $CANDS {, }])"
} else {
  set w [e_site sw $SWEXE]
  ase::opt_defaults_forget ; ase::sim_caps_clear
  set n0 $::cap_starts
  set a [ase::opt_defaults_at $SIM $w {} $NORC]
  say "note: E2 with the stand-in installation the tab shows: [e_shown $a {reltol method abstol}]"
  check {E2 an installation whose own start-up file sets two options of the tab: the tab shows what a run uses, found by the deck} \
    [list [dict get $a known] [expr {$::cap_starts - $n0 >= 1}] [e_shown $a {reltol method abstol}]] \
    {1 1 {{reltol 1e-5 asked} {method gear asked} {abstol 1e-12 asked}}}
  ## beside it a start-up file of the user's that sets none of the twelve
  set RC [dict create skip 0 text "set ngbehavior=hsa\noption noinit\n" from [file join $scratch rf .spiceinit] stamp s1 ours 0 as {}]
  ase::opt_defaults_forget ; ase::sim_caps_clear
  set a [ase::opt_defaults_at $SIM $w {} $RC]
  set d [ase::opt_default_for ngspice reltol $a]
  check {E3 with a start-up file of the user's that sets none of them, the figure is still the run's and nothing is laid at that file's door} \
    [list [dict get $d value] [dict get $d source] [dict get $d own] [dict get $d from]] {1e-5 asked 1e-5 {}}
  ase::opt_defaults_forget ; ase::sim_caps_clear
  set n0 $::cap_starts ; set q0 $::ase::sim_features_starts
  set a [ase::opt_defaults_at $SIM $SWEXE {} $NORC]
  check {E5 an ngspice with the switch is asked the tab's figures by the deck as before, and the form does not ask the switch} \
    [list [dict get $a known] [expr {$::cap_starts - $n0 >= 1}] [expr {$::ase::sim_features_starts - $q0}] \
          [lsort [dict keys [dict get $a values]]] [lindex [e_shown $a {reltol}] 0]] [list 1 1 0 [lsort $NAMES] {reltol 0.001 asked}]
}
if {!$HASSTOCK} {
  say "skip: E6 E8 -- no stock ngspice at $STOCK (an executable without the switch: row E4, on the stand-in)"
} else {
  set w [e_site stock $STOCK]
  ase::opt_defaults_forget
  set a [ase::opt_defaults_at $SIM $w {} $NORC]
  check {E6 the same stand-in installation over the stock ngspice: the tab shows what a run uses} \
    [list [dict get $a known] [e_shown $a {reltol method}]] {1 {{reltol 1e-5 asked} {method gear asked}}}
  ase::opt_defaults_forget
  set n0 $::cap_starts
  set a [ase::opt_defaults_at $SIM $STOCK {} $NORC]
  check {E8 the stock ngspice is asked by the deck as before: one deck, every option of the tab, from its listing} \
    [list [dict get $a known] [expr {$::cap_starts - $n0}] [lsort [dict keys [dict get $a values]]] \
          [lindex [e_shown $a {reltol}] 0]] [list 1 1 [lsort $NAMES] {reltol 0.001 asked}]
}
rename ::ase::cap_run {}
rename ::ase::cap_run_2332 ::ase::cap_run
ase::opt_defaults_forget
} eerr]} { check {E0 section E ran to the end} "RAISED:$eerr" {} }

# ============================================================================
# SECTION F -- THE ONE LINE A PERSON READS
# ============================================================================
if {[catch {
set A [s_ans ::ase::backend::ngspice::features_parse $BASETXT]
set L [s_ans ::ase::backend::ngspice::features_parse "format=3\nversion=99\n"]
set NOV [s_ans ::ase::backend::ngspice::features_parse "format=1\ncapability.accuracy=1\n"]
set LONGV [s_ans ::ase::backend::ngspice::features_parse "format=1\nversion=[string repeat 9 300]\n"]
check {F1 the line for a program that was asked itself names the version it states; none for a program without the switch} \
  [list [s_ans ase::features_sentence $SIM /x/sim $A] [s_ans ase::features_sentence $SIM /x/sim $NOV] \
        [s_ans ase::features_sentence $SIM /x/sim {known 0 why status}] [s_ans ase::features_sentence $SIM /x/sim {}]] \
  [list {It was asked what it has and answered itself (it states version 77).} \
        {It was asked what it has and answered itself.} {} {}]
check {F2 a format this version does not know is said as that} \
  [s_ans ase::features_sentence $SIM /x/sim $L] \
  {It can be asked what it has, but answers in a format this version of ASE-L does not know (format 3), so nothing was read from that answer.}
set s3 [s_ans ase::features_sentence $SIM /x/sim $LONGV]
check {F3 a version of three hundred characters is shown cut} \
  [list [regexp {\(it states version 9+\.\.\.\)} $s3] [expr {[string length $s3] < 200}]] {1 1}

## where it is shown: the line of the Simulators window (ase::variant_sentence)
set c0 {known 1 usable 1 appendwrite 1 hier_op_names 1 blanket_op_save 0}
set s0 [s_ans ase::variant_sentence $SIM /x/sim $c0]
set s1 [s_ans ase::variant_sentence $SIM /x/sim $c0 $A]
set s2 [s_ans ase::variant_sentence $SIM /x/sim [dict replace $c0 features $A]]
check {F4 the Simulators window's line about a program ends with that one line where the program has the switch, and is what it was where it has none; a capability answer cannot carry it} \
  [list [expr {$s0 ne {} && [string first RAISED $s0] < 0}] [string first {asked what it has} $s0] \
        [expr {$s1 eq "$s0 It was asked what it has and answered itself (it states version 77)."}] [expr {$s2 eq $s0}]] \
  {1 -1 1 1}
set NDSAVE [expr {[info exists ::netlist_dir] ? $::netlist_dir : {ZZUNSET}}]
set LNSAVE [expr {[info exists ::local_netlist_dir] ? $::local_netlist_dir : {ZZUNSET}}]
set ::local_netlist_dir 0
set ::netlist_dir [file join $scratch simdir2]
file mkdir $::netlist_dir
ase::sim_caps_clear
if {$SWEXE eq {}} {
  say "skip: F5 -- no ngspice that has the switch `--features` (looked at: [join $CANDS {, }])"
} else {
  set c [ase::sim_capabilities_at $SIM $SWEXE {}]
  set s [s_ans ase::variant_detected $SIM $SWEXE $c {}]
  set ::f5said {}
  rename ::ase::sim_say ::ase::sim_say_2332
  proc ::ase::sim_say {args} { lappend ::f5said $args ; return [lindex $args 0] }
  set said [s_ans ase::variant_say $SIM $SWEXE $c]
  rename ::ase::sim_say {}
  rename ::ase::sim_say_2332 ::ase::sim_say
  set fr [s_ans ase::variant_frame $SIM $c]
  say "note: F5 the frame of $SWEXE is `$fr`; the window's line: $s"
  check {F5 on an ngspice with the switch the window's line says so with its version, and the run log gains no line for it} \
    [list [regexp { It was asked what it has and answered itself \(it states version [^)]+\)\.$} $s] \
          [expr {$fr ne {complete} || ($said eq {} && $::f5said eq {})}] \
          [string first {asked what it has} $::f5said]] {1 1 -1}
}
ase::sim_caps_clear
if {$NDSAVE eq {ZZUNSET}} { unset -nocomplain ::netlist_dir } else { set ::netlist_dir $NDSAVE }
if {$LNSAVE eq {ZZUNSET}} { unset -nocomplain ::local_netlist_dir } else { set ::local_netlist_dir $LNSAVE }
} ferr]} { check {F0 section F ran to the end} "RAISED:$ferr" {} }

# ============================================================================
# SECTION R -- THE REASON A FEATURE IS NOT OFFERED, IN ONE SENTENCE
# ============================================================================
if {[catch {
set X /opt/sim/bin/ngspice
set K capability.accuracy
set RA [dict replace [s_ans ::ase::backend::ngspice::features_parse $BASETXT] exe $X]
set RL [dict replace [s_ans ::ase::backend::ngspice::features_parse "format=3\ncapability.accuracy=1\n"] exe $X]
set R2 [dict replace [s_ans ::ase::backend::ngspice::features_parse "format=1\ncapability.accuracy=2\n"] exe $X]
set R0 [dict replace [s_ans ::ase::backend::ngspice::features_parse "format=1\ncapability.accuracy=0\n"] exe $X]
proc r_why {why} { return [s_ans ase::feature_why_not [dict create known 0 why $why exe $::X] $::K] }
check {R1 a capability that is offered has no reason; one the gate refuses always has one} \
  [list [s_ans ase::feature_why_not $RA $K] [s_ans ase::feature_is $RA $K] \
        [expr {[s_ans ase::feature_why_not $RA capability.nosuch] ne {}}] [s_ans ase::feature_is $RA capability.nosuch]] {{} 1 1 0}
set S1 "$X gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again."
check {R2 an executable without the switch, whatever it did with the question: one sentence that names the file, where to choose another, and the press that asks this file again} \
  [list [r_why status] [r_why noswitch] [r_why empty] [r_why cut] [r_why line] [r_why twice]] [list $S1 $S1 $S1 $S1 $S1 $S1]
check {R3 an executable that says what it has and does not list the capability, or states it as no level of 1 or more: the sentence says what it states; one that states level 2 is offered and has no reason} \
  [list [s_ans ase::feature_why_not $RA capability.nosuch] [s_ans ase::feature_why_not $R0 $K] \
        [s_ans ase::feature_why_not $R2 $K] [s_ans ase::feature_is $R2 $K]] \
  [list "$X says what it has and does not state capability.nosuch as a level of 1 or more (it states no such line), so this is not offered with it. Choose a build that states it in Setup > Simulators…." \
        "$X says what it has and does not state capability.accuracy as a level of 1 or more (it states capability.accuracy=0), so this is not offered with it. Choose a build that states it in Setup > Simulators…." \
        {} 1]
check {R4 an executable that answers in a format this xschem does not know} \
  [s_ans ase::feature_why_not $RL $K] \
  "$X says what it has in a format this xschem does not know (format 3), so this is not offered with it. Use a newer xschem with this build, or choose another build in Setup > Simulators…."
proc s4 {cause} { return "$::X did not say what it has this time ($cause), so this is not offered for now. Open this form again to ask it once more." }
check {R5 an executable that did not say what it has this once: the sentence names what the moment did, and says to open the form again} \
  [list [r_why deadline] [r_why big] [r_why norun] [r_why nocd] [r_why raised] [r_why noplace] [r_why notasked]] \
  [list [s4 {no answer in time}] [s4 {an answer too long}] [s4 {it could not be started}] [s4 {it could not be started}] \
        [s4 {its answer could not be read}] [s4 {no temporary folder could be made to ask it in}] [s4 {it has not been asked yet}]]
set SCAP "$X cannot be asked what it has on this machine yet: there is no timeout program to end a question that gets no answer, so this is not offered for now. Install timeout (GNU coreutils), then open this form again to ask it."
set SED "$X is xschem itself, not a simulator, so it was not asked what it has and this is not offered with it. Point the entry at a simulator program in Setup > Simulators…."
set SHOOK "$X cannot be asked what it has: ASE-L has no way to ask this kind of simulator, so this is not offered with it."
set SNONE {No simulator program was found, so this is not offered. Choose one in Setup > Simulators….}
check {R6 an executable that cannot be asked, each by its own cause: no `timeout` program on the machine, xschem itself, a simulator there is no way to ask; and no executable} \
  [list [r_why nocap] [r_why iseditor] [r_why nohook] \
        [s_ans ase::feature_why_not {known 0 why noexe} $K] [s_ans ase::feature_why_not {} $K]] \
  [list $SCAP $SED $SHOOK $SNONE $SNONE]
check {R7 every reason the core and the adapter can give has a sentence, and a sentence never holds the token} \
  [s_ans apply {{} {
     set bad {}
     foreach w {status noswitch empty cut line twice deadline big norun nocd raised nohook noexe iseditor nocap noplace notasked absent format} {
       set t [ase::feature_why_not [dict create known 0 why $w exe /x/y] capability.accuracy]
       ## the sentence about no program names no file
       if {$t eq {} || ($w ne {noexe} && [string first /x/y $t] != 0)} { lappend bad $w ; continue }
       ## `format` is a plain word of its own sentence; every other token is no word a designer reads
       if {$w ne {format} && [regexp "\\y$w\\y" $t]} { lappend bad $w }
     }
     return $bad }}] {}
if {$SWEXE ne {} && $HASSTOCK} {
  ase::sim_caps_clear
  set t [s_ans ase::feature_why_not [s_ans ase::sim_features_at $SIM $STOCK {}] $K]
  check {R8 the stock ngspice: the sentence names its file; an ngspice with the switch: no sentence for a capability it lists} \
    [list [string first "$STOCK gives no readable answer" $t] \
          [s_ans ase::feature_why_not [s_ans ase::sim_features_at $SIM $SWEXE {}] capability.features]] {0 {}}
} else {
  say "skip: R8 -- needs the stock ngspice at $STOCK and an ngspice that has the switch (looked at: [join $CANDS {, }])"
}

## the same sentences on the roads that give them
proc x_of {a} { set x {} ; catch {set x [dict get $a exe]} ; return $x }
set a [s_ans ase::sim_features_at $SIM {} {}]
check {R9 no program: the answer of the ask itself gives the sentence about no program} \
  [list [bare $a] [s_ans ase::feature_why_not $a $K]] [list {known 0 why noexe} $SNONE]
set rf [fake r_nocap [cat_of r_nocap.txt $BASETXT]]
ase::sim_caps_clear
rename ::ase::cap_timeout_cmd ::ase::cap_timeout_cmd_2332
proc ::ase::cap_timeout_cmd {} { return {} }
set a1 [s_ans ase::sim_features_at $SIM $rf {}]
rename ::ase::cap_timeout_cmd {} ; rename ::ase::cap_timeout_cmd_2332 ::ase::cap_timeout_cmd
set a2 [s_ans ase::sim_features_at $SIM $rf {}]
check {R10 a machine with no `timeout` program: the sentence says what is missing and what to do, and the reason is not kept: with the program there, the next ask starts the file and believes it} \
  [list [bare $a1] [s_ans ase::feature_why_not $a1 $K] [s_ans ase::feature_is $a2 $K] [starts $rf]] \
  [list {known 0 why nocap} [string map [list $X $rf] $SCAP] 1 1]
set rg [fake r_again [cat_of r_again.txt $BASETXT]]
set tkeep $::ase::cap_timeout_prefix
set ::ase::cap_timeout_prefix {}
set a3 [s_ans ase::sim_features_at $SIM $rg {}]
if {$::ase::cap_timeout_prefix eq {}} { set ::ase::cap_timeout_prefix $tkeep }
check {R11 a session that once found no `timeout` program looks for it again at the next question} \
  [list [s_ans ase::feature_is $a3 $K] [starts $rg]] {1 1}
set rh [fake r_noplace [cat_of r_noplace.txt $BASETXT]]
rename ::ase::opt_defaults_workdir ::ase::opt_defaults_workdir_2332
proc ::ase::opt_defaults_workdir {args} { return {} }
set a4 [s_ans ase::sim_features_at $SIM $rh {}]
rename ::ase::opt_defaults_workdir {} ; rename ::ase::opt_defaults_workdir_2332 ::ase::opt_defaults_workdir
set a5 [s_ans ase::sim_features_at $SIM $rh {}]
check {R12 no temporary folder to ask in: a reason of the moment with its own cause, and with a folder the next ask starts the file and believes it} \
  [list [bare $a4] [s_ans ase::feature_why_not $a4 $K] [s_ans ase::feature_is $a5 $K] [starts $rh]] \
  [list {known 0 why noplace} [string map [list $X $rh] [s4 {no temporary folder could be made to ask it in}]] 1 1]
set ri [fake r_unasked [cat_of r_unasked.txt $BASETXT]]
set a6 [s_ans ase::sim_features_kept $SIM $ri {}]
check {R13 what is kept, read before anybody asked: a reason of the moment with its own cause, and nothing was started} \
  [list [bare $a6] [s_ans ase::feature_why_not $a6 $K] [starts $ri]] \
  [list {known 0 why notasked} [string map [list $X $ri] [s4 {it has not been asked yet}]] 0]
set me [info nameofexecutable]
set a7 [s_ans ase::sim_features_at $SIM $me {}]
check {R14 the entry that points at xschem itself: not asked, and the sentence says what the file is and where to point the entry} \
  [list [bare $a7] [s_ans ase::feature_why_not $a7 $K]] [list {known 0 why iseditor} [string map [list $X [x_of $a7]] $SED]]
set a8 [s_ans ase::sim_features_at nosuch2332 $ri {}]
check {R15 a simulator there is no way to ask: one plain sentence, and nothing was started} \
  [list [bare $a8] [s_ans ase::feature_why_not $a8 $K] [starts $ri]] \
  [list {known 0 why nohook} [string map [list $X $ri] $SHOOK] 0]
# issue 2333: the editor CHOSEN as the simulator (a resolution the registry refuses)
catch {ase::sim_clear}
ase::sim_register ed2332 [info nameofexecutable] -nospiceinit 1
ase::sim_select ed2332
set ae [s_ans ase::sim_features $SIM]
set aexe [expr {[catch {dict get $ae exe} _e] ? {} : $_e}]
catch {ase::sim_clear}
check {R16 the editor chosen as the simulator: the answer about the program a run would start gives that reason and the file, so the sentence is the editor's own and not that no program was found; nothing was started} \
  [list [bare $ae] [file tail $aexe] [s_ans ase::feature_why_not $ae $K]] \
  [list {known 0 why iseditor} [file tail [info nameofexecutable]] "$aexe is xschem itself, not a simulator, so it was not asked what it has and this is not offered with it. Point the entry at a simulator program in Setup > Simulators…."]
} rerr]} { check {R0 section R ran to the end} "RAISED:$rerr" {} }
catch {if {[llength [info commands ::ase::cap_timeout_cmd_2332]]} { rename ::ase::cap_timeout_cmd {} ; rename ::ase::cap_timeout_cmd_2332 ::ase::cap_timeout_cmd }}
catch {if {[llength [info commands ::ase::opt_defaults_workdir_2332]]} { rename ::ase::opt_defaults_workdir {} ; rename ::ase::opt_defaults_workdir_2332 ::ase::opt_defaults_workdir }}

# ============================================================================
# SECTION S -- WHEN THE QUESTION IS PUT, AND WHEN IT IS PUT AGAIN
# ============================================================================
if {[catch {
set sf [fake s_noplace [cat_of s_noplace.txt $BASETXT]]
ase::sim_caps_clear
rename ::ase::cap_workdir ::ase::cap_workdir_2332
proc ::ase::cap_workdir {args} { return {} }
set got {}
foreach i {1 2 3} {
  set c [s_ans ase::sim_capabilities_at $SIM $sf {}]
  lappend got [expr {[catch {dict get $c unmeasured} u] ? $c : $u}]
}
rename ::ase::cap_workdir {} ; rename ::ase::cap_workdir_2332 ::ase::cap_workdir
set n0 [starts $sf]
set a [s_ans ase::sim_features_at $SIM $sf {}]
check {S1 with no folder for the probe decks a measurement does not put the question at all, however often it is made; a form's own ask still does} \
  [list $got $n0 [s_ans ase::feature_is $a capability.accuracy] [starts $sf]] {{noplace noplace noplace} 0 1 1}

set sp [file join $scratch s_refuse]
set sg [fake s_refuse "  if \[ ! -e '$sp.mark' \]; then : > '$sp.mark'; exit 1; fi\n  cat '[answer_file s_refuse.txt $BASETXT]'"]
ase::sim_caps_clear
set a1 [s_ans ase::sim_features_at $SIM $sg {}]
set a2 [s_ans ase::sim_features_at $SIM $sg {}]
set n2 [starts $sg]
set let [s_ans ase::sim_features_ask_again $SIM $sg {}]
set a3 [s_ans ase::sim_features_at $SIM $sg {}]
set n3 [starts $sg]
set let2 [s_ans ase::sim_features_ask_again $SIM $sg {}]
set a4 [s_ans ase::sim_features_at $SIM $sg {}]
check {S2 a file that gave no answer is kept as such, and the step Detect takes first lets that go: the next ask starts the file again and believes it; an answer that was believed is not let go} \
  [list [bare $a1] [expr {$a2 eq $a1}] $n2 $let [s_ans ase::feature_is $a3 capability.accuracy] $n3 $let2 [expr {$a4 eq $a3}] [starts $sg]] \
  {{known 0 why status} 1 1 1 1 2 0 1 2}
} serr]} { check {S0 section S ran to the end} "RAISED:$serr" {} }
catch {if {[llength [info commands ::ase::cap_workdir_2332]]} { rename ::ase::cap_workdir {} ; rename ::ase::cap_workdir_2332 ::ase::cap_workdir }}

# ============================================================================
# SECTION U -- THE FORM (a display)
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: U1..U8 -- no display on this arm: the form of Simulation > `Options…` is not made (what a field shows is rows E1 to E8)"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
set sch_text "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
file mkdir [file join $scratch aselib feat_ui schematic]
set fh [open [file join $scratch aselib feat_ui schematic feat_ui.sch] w]
puts -nonewline $fh $sch_text
close $fh
set fh [open [file join $scratch library.defs] w]
puts $fh "DEFINE aselib [file join $scratch aselib]"
close $fh
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
## the executable in force: a stand-in that has the switch, and no start-up file read
set uf [fake ui_sw [cat_of whole.txt $BASETXT]]
catch {ase::sim_clear}
ase::sim_register feat2332 $uf -nospiceinit 1
ase::sim_select feat2332
ase::opt_defaults_forget
library_new_view aselib feat_ui ngspice_state1 ngspice_state1
set ukey [ase::session_key aselib feat_ui ngspice_state1]
check_true {U1 the fixture bench opens} [ase::open_state aselib feat_ui ngspice_state1]
settle
set top [ase::ui::window_for $ukey]
set W $top.simopt
set PAL [ase::palette]
catch {destroy $W}
$top.mb.sim invoke "Options…"
settle
set e $W.gl.e_reltol
check {U2 the field of an option shows what the deck found and not what the executable states: this stand-in prints no listing, so the documented default, in the look of a value that is not input} \
  [list [winfo exists $e] [$e get] [expr {[$e cget -foreground] eq [dict get $PAL disabledfg]}] \
        [font actual [$e cget -font] -slant] [ase::ui::gopt_value $ukey reltol]] {1 1e-3 1 italic {}}
check {U3 its tool-tip is the one of before: the documented default, and that the executable could not be asked} \
  [lindex [split [ase::ui::gopt_tip_text $ukey reltol] "\n"] 0] \
  "This is the default of reltol: 1e-3, ngspice's documented default ($uf could not be asked)."
check {U4 the form was opened by the deck, and the switch was not asked for it; no background error} \
  [list [starts $uf] [expr {[starts $uf d] >= 1}] $::bgerrs] {0 1 {}}
catch {destroy $W}
update

## the place a person reads it: Setup > `Simulators…`, `Edit…`, `Detect`
if {$SWEXE eq {}} {
  say "skip: U5 U6 U8 -- no ngspice that has the switch `--features` (looked at: [join $CANDS {, }])"
} else {
  set NDSAVE [expr {[info exists ::netlist_dir] ? $::netlist_dir : {ZZUNSET}}]
  set LNSAVE [expr {[info exists ::local_netlist_dir] ? $::local_netlist_dir : {ZZUNSET}}]
  set ::local_netlist_dir 0
  set ::netlist_dir [file join $scratch simdir3]
  file mkdir $::netlist_dir
  catch {ase::sim_clear}
  ase::sim_caps_clear
  ase::sim_register feat2332sw $SWEXE
  catch {destroy $top.simrow}
  catch {destroy $top.simdlg}
  $top.mb.setup invoke "Simulators…"
  settle
  catch {$top.simdlg.tv selection set [lindex [$top.simdlg.tv children {}] 0]}
  settle
  $top.simdlg.btns.edit invoke
  settle
  set vbefore [$top.simrow.variant cget -text]
  $top.simrow.detect invoke
  settle
  set vafter [$top.simrow.variant cget -text]
  say "note: U5 the line after Detect: $vafter"
  check {U5 the row editor's line about an ngspice with the switch says, after Detect, that it was asked itself and names its version; before Detect it says no such thing} \
    [list [string first {asked what it has} $vbefore] \
          [regexp { It was asked what it has and answered itself \(it states version [^)]+\)\.$} $vafter]] {-1 1}
  set b $top.simrow.btns.proceed
  set sh [winfo screenheight .] ; set sw [winfo screenwidth .]
  say "note: U6 the screen is ${sw}x${sh}; the editor's button `[$b cget -text]` is at [winfo rootx $b],[winfo rooty $b], [winfo width $b]x[winfo height $b]; the line is [winfo width $top.simrow.variant] wide of [winfo width $top.simrow]"
  check {U6 with the longer line the row editor's button is on the screen whole, and the line is no wider than the form} \
    [list [expr {[winfo rooty $b] >= 0 && [winfo rooty $b] + [winfo height $b] <= $sh}] \
          [expr {[winfo rootx $b] >= 0 && [winfo rootx $b] + [winfo width $b] <= $sw}] \
          [expr {[winfo width $top.simrow.variant] <= [winfo width $top.simrow]}]] {1 1 1}
  ## Detect is the press that asks a file again that once gave no answer
  set un [file normalize $SWEXE]
  dict set ::ase::sim_features [ase::cap_key $un {}] \
    [list stamp [ase::cap_stamp $un] answer [dict create known 0 why status exe $un]]
  set g0 [s_ans ase::feature_is [s_ans ase::sim_features_kept $SIM $un {}] capability.features]
  $top.simrow.detect invoke
  settle
  check {U8 a file kept as one that gave no answer is asked again by pressing Detect in its entry: the gate of a capability it states reads 1 afterwards} \
    [list $g0 [s_ans ase::feature_is [s_ans ase::sim_features_kept $SIM $un {}] capability.features]] {0 1}
  catch {destroy $top.simrow}
  catch {destroy $top.simdlg}
  update
  ase::sim_caps_clear
  if {$NDSAVE eq {ZZUNSET}} { unset -nocomplain ::netlist_dir } else { set ::netlist_dir $NDSAVE }
  if {$LNSAVE eq {ZZUNSET}} { unset -nocomplain ::local_netlist_dir } else { set ::local_netlist_dir $LNSAVE }
}
check {U7 no gesture of this section raised a background error} $::bgerrs {}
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
