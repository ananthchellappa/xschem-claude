# test_log_writes_name_once_2254.tcl -- issue 2254: the session log is written in the encoding
# it is read in, so a logged line that names a file with a letter outside ASCII can be given
# again.
#
# A line of the log is text Tcl handed to the writer, and Tcl holds text as UTF-8 whatever the
# system's encoding is; a replay reads the file with `source`, in the SYSTEM's encoding. Where
# that is UTF-8 the two agree. Where it is not (an xschem started with LC_ALL=C, and every
# xschem that another xschem starts, since xschem.tcl sets env(LC_ALL) to C) a name with such
# a letter was written with each of its bytes encoded once more, and the line read back named
# a file that is not there. Now such an xschem writes a line in the system's encoding
# (log_external(), log_put(), src/util.c).
#
# Every row is a SECOND XSCHEM, started by this one with LC_ALL set for it, without a display
# (the writer is the same with one), so the rows run on every arm:
#   N1  LC_ALL=C: `xschem log_action` of a line that names the file: the log holds the name's
#       bytes as the disk has them, once
#   N2  the same for the Command window's writer (`-noecho`) and for a result's comment line
#   N3  THAT LOG GIVEN AGAIN in a fresh xschem (LC_ALL=C) through the door: the line that
#       gives a second log `wir<e acute>.log` to the door finds that file, and its wire is
#       drawn; the load's line names the file (that such an xschem cannot OPEN a sheet of such
#       a name by `xschem load`, with or without a log, is older and pinned by N8)
#   N4  the same log given again in a fresh xschem whose encoding is UTF-8: the sheet is
#       loaded with its device, both wires are drawn
#   N8  a guard: in an xschem whose encoding is not UTF-8 `xschem load` of that file, given
#       by a script, loads no device (older; the issue's Limits)
#   N5  a guard: a session whose encoding is UTF-8 writes the bytes it always wrote, and its
#       log given again loads the file
#   N6  a guard: a log written BEFORE this issue (the name's bytes encoded once more) is read
#       as before: the door answers 1 and the sheet is an empty one of another name
#   N7  a guard: a line with a letter the system's encoding cannot hold is written byte for
#       byte as before
#   D1  on a display: a line TYPED in the Command window with that name
# Every second xschem runs under `timeout`; a stall is a red (its status).
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch log_writes_name_once_2254]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc hex {b} { binary scan $b H* h ; return $h }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f

# THE FILE: a sheet with one device, its name `wir<e acute>.sch`. NAMEB is the name's bytes as
# this xschem put them on the disk (two bytes for the letter where this xschem's encoding is
# UTF-8, one where it is ISO 8859-1): what a log must hold for the name to be found again.
set FX [file join $scratch fx] ; file mkdir $FX   ;# the scratch folder is new and empty at every run: nothing is deleted here
set NAME "wiré.sch"
wfile [file join $FX $NAME] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
# a second log beside it, `wir<e acute>.log`, that draws one wire: the file a line of the
# session's log gives to the door
wfile [file join $FX "wir\u00e9.log"] "# xschem action log\nxschem wire 300 300 400 300"
set NAMEB [encoding convertto [encoding system] $NAME]
set LOGB [encoding convertto [encoding system] "wir\u00e9.log"]
set FXB [encoding convertto [encoding system] $FX]
set PARENT_UTF8 [expr {[encoding system] eq {utf-8}}]

# A SECOND XSCHEM without a display (with `gui`: on this suite's display). <lc>: the value of
# LC_ALL it is started with. <log>: 1 it writes a session log into <folder>/logdir, 0 it
# writes none. Returns {its status, the lines of its report}.
proc child {tag lc log body {from {}} {gui 0}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  set pre [string map [list @DIR@ $dir @FX@ $::FX @DEFS@ [file join $::scratch library.defs] @FROM@ $from] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
set ::XSCHEM_LIBRARY_DEFS {@DEFS@} ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# the file's name as THIS xschem reads it from the disk
set nm [lindex [glob -nocomplain -directory $fx -tails wir*.sch] 0]
set lg [lindex [glob -nocomplain -directory $fx -tails wir*.log] 0]
rep "enc [encoding system]"
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env LC_ALL=$lc timeout 60 [info nameofexecutable]]
  if {!$gui} { lappend cmd --nogui }
  lappend cmd --pipe -q
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# the lines of a child's log that hold <word>, as bytes
proc loglines {tag word} {
  set o {}
  set lf [logfile $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] { if {[string first $word $l] >= 0} { lappend o $l } }
  return $o
}
# what a fresh xschem reports after it was given a log through the door
set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r\"\nrep \"sheet is the file: \[expr {\[file tail \[xschem get schname\]\] eq \$nm}\] devices \[xschem get instances\] wires \[xschem get wires\]\"\nxschem set_modify 0\nexit 0"
# what a session writes: the line of a load that names the file, the line of a wire, a line of
# the Command window's writer, a result's comment line, and a line with a letter (a capital
# omega) that ISO 8859-1 does not hold
set SESSION "xschem log_action \"xschem load \[list \[file join \$fx \$nm\]\]\"\nxschem log_action {xschem wire 100 100 200 100}\nxschem log_action \[replay_door_line \[file join \$fx \$lg\] \[replay_log_record \[file join \$fx \$lg\]\]\]\nxschem log_action -noecho \"set ::t2254_b \[list \$nm\]\"\nxschem log_action -result \"t2254_c \$nm\"\nxschem log_action \"# t2254_d \\u03a9 \$nm\"\nexit 0"

if {[catch {

# ── a session whose encoding is not UTF-8 ──
set r [child s_c C 1 $SESSION]
set encC [lindex [lindex $r 1] 0]
if {[lindex $r 0] != 0 || $encC eq {enc utf-8} || $encC eq {}} {
  check "N0 the second xschem started with LC_ALL=C runs, and its encoding is not UTF-8 (status; its first report line)" [list [lindex $r 0] $encC] {0 {an encoding that is not utf-8}}
} else {
  check "N1 LC_ALL=C, a line that names the file `wir<e acute>.sch`, written by `xschem log_action`: the log holds the file's name with the bytes the disk has for it, ONCE (it held each byte of the letter encoded once more, so the line named a file that is not there) (the line, as hex)" \
    [hex [lindex [loglines s_c {xschem load}] 0]] [hex "xschem load $FXB/$NAMEB"]
  check "N2 the same for the Command window's writer (`xschem log_action -noecho`) and for a result's comment line (`#= `): the name's bytes as the disk has them, once (the two lines, as hex)" \
    [list [hex [lindex [loglines s_c t2254_b] 0]] [hex [lindex [loglines s_c t2254_c] 0]]] \
    [list [hex "set ::t2254_b $NAMEB"] [hex "#= t2254_c $NAMEB"]]
  set LOGC [logfile s_c]
  set r [child again_c C 0 $AGAIN $LOGC]
  check "N3 THAT LOG GIVEN AGAIN in a fresh xschem (LC_ALL=C) through the door: the door answers 1; the line that gives the second log `wir<e acute>.log` to the door FINDS that file and its wire is drawn beside the log's own wire (two wires; it said `cannot read action log` and drew one); the load's line names the file (the sheet has that name; its device is not loaded: N8) (status; the report)" \
    $r [list 0 [list $encC {door 1} {sheet is the file: 1 devices 0 wires 2}]]
  check "N1b the line that gives the second log to the door holds that file's name with the disk's bytes, once (the line, as hex, without the record of the log's bytes that stands behind the name: issue 2294)" \
    [regsub {20(3[0-9])+20([0-9a-f]{2}){8}$} [hex [lindex [loglines s_c replay_action_log_run] 0]] {}] [hex "replay_action_log_run $FXB/$LOGB"]
  check "N8 a guard, older: in an xschem whose encoding is not UTF-8 `xschem load` of the file given by a script itself, with no log in play, loads no device: the engine hands Tcl's text to the C library as it is (this issue's Limits; a row to turn when that is cured) (the second xschem's second report line)" \
    [lindex [lindex [child s_c2 C 0 "xschem load \[file join \$fx \$nm\]\nrep \"direct load: devices \[xschem get instances\]\"\nxschem set_modify 0\nexit 0"] 1] 1] {direct load: devices 0}
  if {$PARENT_UTF8} {
    set r [child again_u C.UTF-8 0 $AGAIN $LOGC]
    check "N4 the same log given again in a fresh xschem whose encoding is UTF-8: the sheet is loaded with its one device and both wires are drawn (the log names the files as the disk has them, whatever the encoding of the xschem that wrote it; it loaded an empty sheet of another name and drew one wire) (status; the report)" \
      $r [list 0 [list {enc utf-8} {door 1} {sheet is the file: 1 devices 1 wires 2}]]
  } else {
    puts "skip: N4 N5 a second xschem whose encoding is UTF-8 reads the name this xschem put on the disk (this xschem's own encoding is [encoding system], so the name on the disk is not UTF-8)"
  }
  # a letter the system's encoding does not hold: as before, byte for byte. Tcl's own bytes
  # for the text: the name as that xschem read it (each byte of the disk's name a letter)
  # and the omega
  set asread [encoding convertfrom iso8859-1 $NAMEB]
  check "N7 a guard: a line with a letter the system's encoding cannot hold (a capital omega) is written byte for byte as it was before this issue: the text's own UTF-8, the name's letters included (the line, as hex)" \
    [hex [lindex [loglines s_c t2254_d] 0]] [hex [encoding convertto utf-8 "# t2254_d Ω $asread"]]
}

# ── a session whose encoding is UTF-8: as before ──
if {$PARENT_UTF8} {
  set r [child s_u C.UTF-8 1 $SESSION]
  set r2 [child again_uu C.UTF-8 0 $AGAIN [logfile s_u]]
  check "N5 a guard: a session whose encoding is UTF-8 writes the bytes it always wrote (the name as the disk has it; the omega's two bytes), and its log given again in a fresh xschem loads the file and draws the wire (the session's status and encoding; the load's line and the omega's line, as hex; the second xschem's status and report)" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [hex [lindex [loglines s_u {xschem load}] 0]] [hex [lindex [loglines s_u t2254_d] 0]] $r2] \
    [list 0 {enc utf-8} [hex "xschem load $FXB/$NAMEB"] [hex [encoding convertto utf-8 "# t2254_d Ω $NAME"]] [list 0 [list {enc utf-8} {door 1} {sheet is the file: 1 devices 1 wires 2}]]]
}

# ── a log written before this issue ──
set OLD [file join $scratch old.log]
set f [open $OLD w] ; fconfigure $f -translation binary
puts -nonewline $f "# xschem action log\nxschem load $FXB/[encoding convertto utf-8 [encoding convertfrom iso8859-1 $NAMEB]]\nxschem wire 100 100 200 100\n"
close $f
set r [child again_old C 0 $AGAIN $OLD]
check "N6 a guard: a log written BEFORE this issue by such an xschem (the name's bytes encoded once more) is read as it was read before: the door answers 1, and the window shows an empty sheet of another name with the log's wire (the reader is not changed) (status; the report without its encoding line)" \
  [list [lindex $r 0] [lrange [lindex $r 1] 1 end]] [list 0 [list {door 1} {sheet is the file: 0 devices 0 wires 1}]]

# ── on a display: a line typed in the Command window ──
if {!$GUI} {
  puts "skip: D1 a line typed in the Command window of a second xschem on the display (no display)"
} else {
  set r [child d_typed C 1 "ciw_type \"set ::t2254_e \[list \$nm\]\"\nupdate\nrep \"typed \[info exists ::t2254_e\]\"\nexit 0" {} 1]
  check "D1 ON A DISPLAY, LC_ALL=C: a line typed in the Command window that names the file: the log holds the name's bytes as the disk has them, once (status; the report's last line; the line, as hex)" \
    [list [lindex $r 0] [lindex [lindex $r 1] end] [hex [lindex [loglines d_typed {set ::t2254_e}] 0]]] \
    [list 0 {typed 1} [hex "set ::t2254_e $NAMEB"]]
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
