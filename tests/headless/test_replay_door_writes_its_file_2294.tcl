# Issue 2294: THE REPLAY DOOR'S OWN LINE NAMES ITS FILE.
# Tools > `Replay action log...` asks for a file with a chooser and replays it. When the
# replay came back, the session's log held the entry's command, `replay_action_log_dialog`,
# which names no file: that log, given again, opened the chooser and waited for an answer
# nobody gives. The same entry in the command palette wrote no line at all, so a log of such
# a session, given again, ended without the wires the replayed file drew. The chooser left
# with no file wrote the live command too.
# Now the door writes its own line where a hand gave it by the menu, by the command palette
# or as the one command of a line typed in the Command window: `replay_action_log_run <file>`
# with the file the chooser gave, where the replay began (whether it went through or stopped
# at a line); the comment `# declined: replay_action_log_dialog` where the chooser was left
# (the menu and the typed line; the palette writes nothing, as before) or the file could not
# be read.
# Each case runs in a SECOND xschem on this suite's display: a session whose log is read, and
# a fresh xschem that is given that log again and must end as the session ended, with the
# chooser never opened. The chooser is a stand-in that counts its calls.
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
set scratch [test_scratch replay_door_file_2294]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: tb.sch (a resistor R1), t2.sch (R2), t3.sch (R3), a bench tbb.sch with a block
# x1 (cell blk) and a resistor xr. The scratch folder is new and empty at every run.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch fx] ; file mkdir $FX
wfile [file join $FX tb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
wfile [file join $FX t2.sch] "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
wfile [file join $FX t3.sch] "$head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}"
set f [open [file join $FX library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $FX"
close $f

# A SECOND XSCHEM on tb.sch (a fresh one), on this suite's display where there is one. <log>:
# 1 it writes a session log into <folder>/logdir. Its undo folders are made under its own
# folder. Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {}
proc child {tag log body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set tbb [file join $fx tbb.sch]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
# the boxes, each counted and answered by a stand-in: `Already open` (::answer), every other
# message box (::manswer: the close's question), `save file?` (::sanswer: yes, no, {} for Cancel)
set ::boxes 0 ; set ::answer cancel
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
set ::mboxes 0 ; set ::manswer ok
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { incr ::mboxes ; return $::manswer }
set ::sboxes 0 ; set ::sanswer yes
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return $::sanswer }
# the Load form: counted, answered with ::formfile ({}: the form is left)
set ::forms 0 ; set ::formfile {}
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { incr ::forms ; return $::formfile }
# a pick in a menu of the menu bar, by the entry's label: 1 where the entry was found
proc menu_pick {menu label} {
  set last [$menu index end]
  for {set k 0} {$k <= $last} {incr k} {
    if {![catch {$menu entrycget $k -label} l] && $l eq $label} { $menu invoke $k ; update ; return 1 }
  }
  return 0
}
# a step of this file is script text, which the questions asked of a hand alone do not ask: a
# pick is marked as a hand's with the mark the Command window sets for a typed line
proc as_hand {script} { set was [typed_mark_on] ; set c [catch {uplevel #0 $script} r] ; typed_mark_off $was ; return $r }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# where the session stands: the count of windows and tabs, the level, the tab in front with its
# sheet, every tab's sheet with its wires and its unsaved mark, the boxes asked (`Already
# open` / other message boxes / `save file?`)
proc ends {} {
  set front [xschem get current_win_path] ; set o {}
  foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o "[file tail $n]:[xschem get wires]:[xschem get modified]" }
  xschem new_schematic switch $front
  return "places [llength [xschem windows]] level [xschem get currsch] front $front [file tail [xschem get schname]] sheets {$o} boxes $::boxes/$::mboxes/$::sboxes"
}
# every tab but the first is let go without a question at the end; where there is no display
# every tab but the first is closed, and on every arm the first is in front at the end, so
# that this xschem takes every undo folder it made with it
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  if {![info exists ::has_x] || !$::has_x} {
    foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { catch { xschem new_schematic switch $w ; xschem new_schematic destroy $w } } }
  }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load [file join $fx tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable]]
  if {!$::GUI} { lappend cmd --nogui }
  lappend cmd --pipe -q
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a child's log: its live lines, and the comments of a line that did not run (the fixture's
# folder cut from them); the answers' comments are left out
proc loglines {tag} {
  set o {}
  set lf [logfile $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list $::FX/ {} [file join $::scratch $tag]/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# not saved)} $l]} { lappend o $l }
  }
  return $o
}
# the session's lines typed last: a wire where the session stands, its report, its end
set SESS "ciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends\]\"\nleave"
# a log given again through the door in a fresh xschem: the door's answer, where it stands
set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave"
# what a child's Command window is told of a replay, kept in ::said (the folders cut from it)
set SAIDPRE "set ::said {}\ncatch {rename ::ciw_echo ::ciw_echo_child}\nproc ::ciw_echo {args} { if {\[string match {# replay*} \[lindex \$args 0\]\]} { lappend ::said \[string map \[list \$::fx/ {} \$::d/ {} \[file dirname \$::d\]/ {}\] \[lindex \$args 0\]\] } ; catch {::ciw_echo_child {*}\$args} }\n"
proc session_end {r} { return [string map {{session } {}} [lindex [lindex $r 1] end]] }
proc replay_end {r} { return [string map {{door 1 } {}} [lindex [lindex $r 1] end]] }

if {[catch {
if {!$GUI} {
  puts "skip: R2294-M1 to R2294-W2 the menu, the command palette and the Command window in a second xschem on the display (no display)"
} else {
  # the file the chooser gives: two wires; a second one whose middle line fails
  wfile [file join $FX inner.log] "xschem wire 0 0 50 0\nxschem wire 0 50 50 50"
  wfile [file join $FX stops.log] "xschem wire 0 0 50 0\nerror {a line that fails}\nxschem wire 0 50 50 50"
  # what the door's line records of its file: the count of its bytes and their Adler-32 checksum
  # (worked out here by this suite's own code, not by the product's)
  proc adler {data} { binary scan $data c* bs ; set a 1 ; set b 0 ; foreach c $bs { set a [expr {($a + ($c & 255)) % 65521}] ; set b [expr {($b + $a) % 65521}] } ; return [format %04x%04x $b $a] }
  proc doorline {name} { set t [rbin [file join $::FX $name]] ; return "replay_action_log_run $name [string length $t] [adler $t]" }
  # a line of the session's own log: its record is of a file whose size the start folder moves
  proc norec {lines} { set o {} ; foreach l $lines { regsub {^(replay_action_log_run \S+) \d+ [0-9a-f]{8}$} $l {\1 N SUM} l ; lappend o $l } ; return $o }
  # the chooser's stand-in: counted, answered with ::chosen ({}: the chooser is left)
  set CH "set ::choosers 0 ; set ::chosen {}\ncatch {rename ::tk_getOpenFile ::tk_getOpenFile_child}\nproc ::tk_getOpenFile {args} { incr ::choosers ; return \$::chosen }\n"
  set MENU "rep \"pick \[menu_pick .menubar.tools {Replay action log...}\] choosers \$::choosers\"\n"
  # the command palette: opened, asked for the entry, the entry run
  set PAL "command_palette\nupdate\nset ::palette_query {Replay action log}\npalette_refilter\nupdate\nset k 0 ; set at -1\nforeach row \$::palette_rows { if {\[dict get \$row command\] eq {replay_action_log_dialog}} { set at \$k ; break } ; incr k }\n.cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set \$at ; .cmd_palette.l activate \$at\npalette_run\nupdate\nrep \"palette \[expr {\$at >= 0}\] choosers \$::choosers\"\n"
  set BACK "${CH}set r \[replay_action_log_run \$from\]\nrep \"door \$r choosers \$::choosers \[ends\]\"\nleave"

  foreach {n how file what first line sheet} [list \
      M1 $MENU inner.log {Tools > `Replay action log...`, the chooser answered with a file of two wires} {pick 1 choosers 1} [doorline inner.log] {tb.sch:3:1} \
      M3 $MENU stops.log {Tools > `Replay action log...`, the chooser answered with a file whose second line fails (the replay stops there, one wire drawn; since issue 2363 the door's line holds, after the record, the line the replay stopped at)} {pick 1 choosers 1} "[doorline stops.log] 2" {tb.sch:2:1} \
      P1 $PAL  inner.log {the command palette's `Replay action log...`, the chooser answered with a file of two wires} {palette 1 choosers 1} [doorline inner.log] {tb.sch:3:1} \
      T1 "ciw_type {replay_action_log_dialog}\nrep \"typed choosers \$::choosers\"\n" inner.log {`replay_action_log_dialog` typed alone in the Command window, the chooser answered with a file of two wires} {typed choosers 1} [doorline inner.log] {tb.sch:3:1}] {
    set tag [string tolower $n]
    set r [child $tag 1 "${CH}set ::chosen \[file join \$fx $file\]\n$how$SESS"]
    check "R2294-$n THE SESSION: $what, then a wire: the log holds THE DOOR'S COMMAND WITH THE FILE, the count of its bytes and their checksum, and then the wire (the menu's line was the entry's command with no file, the palette wrote no line, the typed line stood as typed) (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag]] \
      [list 0 [list $first "session places 1 level 0 front .drw tb.sch sheets {$sheet} boxes 0/0/0"] [list $line {xschem wire 100 100 200 100}]]
    set n2 [string map {M1 M2 M3 M4 P1 P2 T1 T2} $n] ; set tag2 [string tolower $n2]
    set r2 [child $tag2 0 $BACK [logfile $tag]]
    check "R2294-$n2 THAT LOG GIVEN AGAIN in a fresh xschem opens NO chooser and ends as the session ended (status; the report)" \
      $r2 [list 0 [list "door 1 choosers 0 places 1 level 0 front .drw tb.sch sheets {$sheet} boxes 0/0/0"]]
  }

  # issue 2363: the door's line of a session whose replay stopped, as a log written before
  # that issue holds it (no line named after the record): it cannot be told that the
  # session's replay had stopped there
  set t_ [rbin [file join $FX stops.log]]
  wfile [file join $FX oldstop.log] "replay_action_log_run {[file join $FX stops.log]} [string length $t_] [adler $t_]\nxschem wire 100 100 200 100"
  set r2 [child m4b 0 $BACK [file join $FX oldstop.log]]
  check "R2294-M4b THE OLDER FORM of the log of M3's session (the door's line WITHOUT the line its replay stopped at), GIVEN AGAIN: the file's second line fails again and THE LOG THAT GAVE IT STOPS AT THE DOOR'S LINE: the door answers 0 and the wire after the door's line is not drawn (one wire, the file's first) (status; the report)" \
    $r2 [list 0 [list "door 0 choosers 0 places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0"]]
  # the door typed alone, and the older command typed alone, with that file
  foreach {n cmd} {TS replay_action_log_run OS replay_action_log} {
    set tag [string tolower $n]
    set r [child ${tag}1 1 "ciw_type \"$cmd \[file join \$fx stops.log\]\"\n$SESS"]
    check "R2294-${n}1 THE SESSION: `$cmd <file>` typed alone in the Command window, a file whose second line fails (the replay stops there, one wire drawn), then a wire: the log holds the door's line with the record AND THE LINE THE REPLAY STOPPED AT, then the wire (status; where the session ends; the log's lines)" \
      [list [lindex $r 0] [session_end $r] [loglines ${tag}1]] \
      [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:2:1} boxes 0/0/0" [list "[doorline stops.log] 2" {xschem wire 100 100 200 100}]]
    set r2 [child ${tag}2 0 $AGAIN [logfile ${tag}1]]
    check "R2294-${n}2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the file stops again at the line the door's line names and the wire drawn by hand after it is drawn (status; the door's answer and its end against the session's)" \
      [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  }
  # the door inside a typed line of several commands, with that file: the line is taken apart at the door
  set r [child ts3 1 "ciw_type \"xschem wire 0 0 50 0 ; replay_action_log_run \[file join \$fx stops.log\] ; xschem wire 0 50 50 50\"\n$SESS"]
  check "R2294-TS3 THE SESSION: `xschem wire ... ; replay_action_log_run <file> ; xschem wire ...` typed as one line, a file whose second line fails, then a wire: the log holds the first wire, the door's line with the record AND THE LINE THE REPLAY STOPPED AT, the second wire, each as its own line (status; the log's lines)" \
    [list [lindex $r 0] [loglines ts3]] \
    [list 0 [list {xschem wire 0 0 50 0} "[doorline stops.log] 2" {xschem wire 0 50 50 50} {xschem wire 100 100 200 100}]]
  set r2 [child ts4 0 $AGAIN [logfile ts3]]
  check "R2294-TS4 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the sheets and their wires (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [regsub { boxes .*$} [session_end $r] {}] boxes 0/0/0"]

  # the chooser left with no file
  foreach {n how first lines} [list \
      M5 $MENU {pick 1 choosers 1} {{# declined: replay_action_log_dialog} {xschem wire 100 100 200 100}} \
      T3 "ciw_type {replay_action_log_dialog}\nrep \"typed choosers \$::choosers\"\n" {typed choosers 1} {{# declined: replay_action_log_dialog} {xschem wire 100 100 200 100}} \
      P3 $PAL {palette 1 choosers 1} {{xschem wire 100 100 200 100}}] {
    set tag [string tolower $n]
    set r [child $tag 1 "${CH}$how$SESS"]
    check "R2294-$n THE CHOOSER LEFT with no file, then a wire: nothing is replayed and the log holds no live line of the door (the menu's entry and the typed line leave the door's comment; the palette's entry leaves nothing, as before) (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag]] \
      [list 0 [list $first "session places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0"] $lines]
    set n2 [string map {M5 M6 T3 T4 P3 P4} $n] ; set tag2 [string tolower $n2]
    set r2 [child $tag2 0 $BACK [logfile $tag]]
    check "R2294-$n2 THAT LOG GIVEN AGAIN in a fresh xschem opens NO chooser and ends as the session ended (status; the report)" \
      $r2 [list 0 [list "door 1 choosers 0 places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0"]]
  }

  # the session ENDS inside the palette's replay (the file's quit line goes through)
  wfile [file join $FX quit.log] "xschem wire 0 0 50 0\nxschem exit closewindow force"
  set r [child p5 1 "file copy \$tb \[file join \$d own.sch\]\nxschem load \[file join \$d own.sch\]\n${CH}set ::sanswer no\nset ::chosen \[file join \$fx quit.log\]\n${PAL}rep {the session did not end}\nleave"]
  check "R2294-P5 THE SESSION ENDS INSIDE THE PALETTE'S REPLAY (the file draws a wire and ends with the session's quit line, answered No at its question): the process ends at that line, and the log holds the door's command with the file, written first (the palette's road wrote no line) (status; the report: nothing after the door; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines p5]] [list 0 {} [list [doorline quit.log]]]

  # the session ENDS inside the replay of the door typed alone in the Command window
  set r [child t5 1 "file copy \$tb \[file join \$d own.sch\]\nxschem load \[file join \$d own.sch\]\n${CH}set ::sanswer no\nset ::chosen \[file join \$fx quit.log\]\nciw_type {replay_action_log_dialog}\nrep {the session did not end}\nleave"]
  check "R2294-T5 THE SESSION ENDS INSIDE THE REPLAY OF THE DOOR TYPED ALONE in the Command window (the same file, the same answer): the log holds the door's command with the file, written first (it held the typed command with no file, which opens the chooser when the log is given again) (status; the report: nothing after the door; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines t5]] [list 0 {} [list [doorline quit.log]]]

  # the session's OWN log, replayed twice in the session that writes it
  set OWNLOG "file copy \$tb \[file join \$d own.sch\]\nxschem load \[file join \$d own.sch\]\n${CH}ciw_type {xschem wire 0 0 50 0}\nset ::chosen \[xschem get actionlog_filename\]\n"
  set r [child s1 1 "${OWNLOG}${MENU}rep \"first wires \[xschem get wires\]\"\n${MENU}update\nrep \"second wires \[xschem get wires\]\"\nleave"]
  check "R2294-S1 THE SESSION'S OWN LOG REPLAYED TWICE by the menu (the chooser's first answer is the log this session writes): the second replay meets the line of the first, whose record is of the log as it stood then: only those bytes' lines are carried out, once (without a record the line began the same file again and again, to Tcl's limit of nested calls) (status; the report: the wires after each replay; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [norec [loglines s1]]] \
    [list 0 [list {pick 1 choosers 1} {first wires 2} {pick 1 choosers 2} {second wires 4}] [list {xschem wire 0 0 50 0} {replay_action_log_run logdir/Xschem.log N SUM} {replay_action_log_run logdir/Xschem.log N SUM}]]
  set OWN [logfile s1]
  set r [child s2 0 "set r \[replay_action_log_run {$OWN}\]\nrep \"door \$r wires \[xschem get wires\]\"\nleave"]
  check "R2294-S2 THAT LOG ITSELF GIVEN AGAIN in a fresh xschem ends with the session's wires: each of its door lines carries out the bytes the log had when the session ran it (the lines were skipped as a log replayed inside itself, and it ended short of the session) (status; the report)" \
    $r [list 0 [list {door 1 wires 4}]]
  set r [child s3 0 "file copy {$OWN} \[file join \$d kept.log\]\nset r \[replay_action_log_run \[file join \$d kept.log\]\]\nrep \"door \$r wires \[xschem get wires\]\"\nleave"]
  check "R2294-S3 A COPY OF THAT LOG given again in a fresh xschem ends with the session's wires too: its door lines name the original, which has grown since, and carry out only the bytes it had (the lines written after the door's were carried out a second time) (status; the report)" \
    $r [list 0 [list {door 1 wires 4}]]

  # the name a door's line holds stands for ANOTHER log on the day of the replay
  set STOPPED {# replay STOPPED in {*}: replay_action_log_run {*@F@}: that file is not the log the session replayed (@WHY@). No later line was carried out: this xschem is not as the session was.}
  set r [child n1 1 "${CH}wfile \[file join \$d older.log\] {xschem wire 0 0 50 0}\nset ::chosen \[file join \$d older.log\]\n${MENU}$SESS"]
  set r [child n2 0 "${SAIDPRE}wfile {[file join $scratch n1 older.log]} \"xschem wire 0 300 50 300\\nxschem wire 0 320 50 320\"\nset r \[replay_action_log_run \$from\]\nrep \"door \$r wires \[xschem get wires\]\"\nrep \[string match {[string map {@F@ older.log @WHY@ *} $STOPPED]} \[lindex \$::said 0\]\]\nleave" [logfile n1]]
  check "R2294-N2 THE NAME HOLDS ANOTHER LOG: a session replayed `older.log` by the menu and drew a wire; later that name holds another session's two wires. The first session's log given again STOPS at the door's line: no line of the other log is carried out, none after it, and the Command window is told that the file is not the log the session replayed (the door carried out whatever stood under the name: 3 wires) (status; the report: the door, the wires, the sentence is the stop's)" \
    $r [list 0 [list {door 0 wires 0} 1]]
  # the named file is not there; a door's line that holds no record (written by an older xschem)
  wfile [file join $FX gone.log] "replay_action_log_run {[file join $FX nosuch.log]} 21 00150001\nxschem wire 100 100 200 100"
  wfile [file join $FX norecord.log] "replay_action_log_run {[file join $FX inner.log]}\nxschem wire 100 100 200 100"
  set STOPPEDNR {# replay STOPPED in {*}: replay_action_log_run {*@F@}: it cannot be told whether that file is the log the session replayed (@WHY@). No later line was carried out: this xschem is not as the session was.}
  foreach {n file f why pat what} [list \
      E1 gone.log nosuch.log {the file is not there} $STOPPED {A DOOR'S LINE WHOSE FILE IS NOT THERE} \
      E2 norecord.log inner.log {the line holds no record of that log's bytes} $STOPPEDNR {A DOOR'S LINE WITH NO RECORD OF ITS FILE (an older xschem's; its sentence says that it cannot be told whether the file is the log the session replayed, where it said that the file is not that log)}] {
    set r [child [string tolower $n] 0 "${SAIDPRE}set r \[replay_action_log_run \$from\]\nrep \"door \$r wires \[xschem get wires\]\"\nrep \[string match {[string map [list @F@ $f @WHY@ $why] $pat]} \[lindex \$::said 0\]\]\nleave" [file join $FX $file]]
    check "R2294-$n $what STOPS THE REPLAY: nothing of that file is carried out, no later line either, and the Command window is told why (the replay went on past the line) (status; the report: the door, the wires, the sentence is the stop's)" \
      $r [list 0 [list {door 0 wires 0} 1]]
  }
  # a log that names ITSELF through a link, by the older command: the files themselves are compared
  set r [child l1 0 "${SAIDPRE}wfile \[file join \$d selfold.log\] \"xschem wire 0 80 10 80\\nreplay_action_log {\[file join \$d selflink.log\]}\\nxschem wire 0 100 10 100\"\nfile link -symbolic \[file join \$d selflink.log\] \[file join \$d selfold.log\]\nset r \[replay_action_log_run \[file join \$d selfold.log\]\]\nrep \"door \$r wires \[xschem get wires\]\"\nrep \[llength \[lsearch -all -glob \$::said {# replay: {*selflink.log} is being replayed already; its line that replays it again was not carried out.}\]\]\nleave"]
  check "R2294-L1 A LOG THAT NAMES A LINK TO ITSELF by the older command is not carried out inside itself: its two wires once, one sentence (by its name the link was another file: 4 wires) (status; the report: the door, the wires, the sentences)" \
    $r [list 0 [list {door 1 wires 2} 1]]
  # the checksum of the record: the published value of Adler-32 for a known word, and the number of Tcl's own
  # command where this Tcl has one
  set k1 [list [replay_log_sum Wikipedia] [replay_log_sum {}] [replay_log_record [file join $FX nosuch.log]]]
  if {[llength [info commands zlib]]} { lappend k1 [expr {[format %08x [zlib adler32 [string repeat "xschem wire 0 0 50 0\n" 4000]]] eq [replay_log_sum [string repeat "xschem wire 0 0 50 0\n" 4000]]}] } else { lappend k1 1 }
  check "R2294-K1 the record's checksum is Adler-32: the published value for the word `Wikipedia`, the value of no bytes, no record of a file that is not there, and the same number as Tcl's own `zlib adler32` over 84000 bytes where this Tcl has that command (the four)" \
    $k1 [list 11e60398 00000001 {} 1]
  # the door given by its command typed alone writes the door's line with the record too
  set r [child t6 1 "ciw_type \"replay_action_log_run \[file join \$fx inner.log\]\"\n$SESS"]
  check "R2294-T6 THE SESSION: `replay_action_log_run <file>` typed alone in the Command window, then a wire: the log holds the door's line WITH THE RECORD of its file in the place of the typed line (a typed line holds no record, and a door's line with none stops a replay) (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines t6]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:3:1} boxes 0/0/0" [list [doorline inner.log] {xschem wire 100 100 200 100}]]
  set r2 [child t7 0 $AGAIN [logfile t6]]
  check "R2294-T7 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  # the door inside a typed line of several commands: the line is taken apart at the door
  set r [child t8 1 "ciw_type \"xschem wire 0 0 50 0 ; replay_action_log_run \[file join \$fx inner.log\] ; xschem wire 0 50 50 50\"\n$SESS"]
  check "R2294-T8 THE SESSION: `xschem wire ... ; replay_action_log_run <file> ; xschem wire ...` typed as one line, then a wire: the log holds the first wire, the door's line WITH THE RECORD, the second wire, each as its own line (the line as typed holds no record) (status; the log's lines)" \
    [list [lindex $r 0] [loglines t8]] \
    [list 0 [list {xschem wire 0 0 50 0} [doorline inner.log] {xschem wire 0 50 50 50} {xschem wire 100 100 200 100}]]
  set r2 [child t9 0 $AGAIN [logfile t8]]
  check "R2294-T9 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the sheets and their wires (the session's one box was the door's question over the first wire; a replay asks none) (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [regsub { boxes .*$} [session_end $r] {}] boxes 0/0/0"]

  # the older command typed by hand writes the door's line with the record too
  set r [child o1 1 "ciw_type \"replay_action_log \[file join \$fx inner.log\]\"\n$SESS"]
  check "R2294-O1 THE SESSION: the older command `replay_action_log <file>` typed alone in the Command window, then a wire: the log holds the door's line WITH THE RECORD of its file in the place of the typed line (the typed line named the file alone, and that log given again carried out whatever stood under the name) (status; where the session ends; the log's lines)" \
    [list [lindex $r 0] [session_end $r] [loglines o1]] \
    [list 0 "places 1 level 0 front .drw tb.sch sheets {tb.sch:3:1} boxes 0/0/0" [list [doorline inner.log] {xschem wire 100 100 200 100}]]
  set r2 [child o2 0 $AGAIN [logfile o1]]
  check "R2294-O2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended (status; the door's answer and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
  set r [child o3 1 "wfile \[file join \$d typed.log\] {xschem wire 0 0 50 0}\nciw_type \"replay_action_log \[file join \$d typed.log\]\"\n$SESS"]
  set r [child o4 0 "${SAIDPRE}file copy \$tb \[file join \$d own.sch\]\nxschem load \[file join \$d own.sch\]\nset fd \[open \[file join \$d own.sch\] r\] ; set was \[read \$fd\] ; close \$fd\nwfile {[file join $scratch o3 typed.log]} \"xschem wire 0 300 50 300\\nxschem wire 0 320 50 320\\nxschem save\"\nset r \[replay_action_log_run \$from\]\nset fd \[open \[file join \$d own.sch\] r\] ; set now \[read \$fd\] ; close \$fd\nrep \"door \$r wires \[xschem get wires\] the sheet's file \[expr {\$now eq \$was ? {keeps its bytes} : {WAS WRITTEN}}\]\"\nrep \[string match {[string map {@F@ typed.log @WHY@ *} $STOPPED]} \[lindex \$::said 0\]\]\nleave" [logfile o3]]
  check "R2294-O4 THE NAME OF A FILE GIVEN TO THE OLDER COMMAND BY HAND HOLDS ANOTHER LOG: a session typed `replay_action_log typed.log` and drew a wire; later that name holds two wires and an `xschem save`. The session's log given again STOPS at the door's line: no line of the other file is carried out, the sheet's file keeps its bytes, and the Command window is told that the file is not the log the session replayed (the typed line named the file alone: 3 wires, and the sheet's file written by a save the session never made) (status; the report: the door, the wires, the sheet's file, the sentence is the stop's)" \
    $r [list 0 [list {door 0 wires 0 the sheet's file keeps its bytes} 1]]
  set r [child o5 1 "ciw_type \"xschem wire 0 0 50 0 ; replay_action_log \[file join \$fx inner.log\] ; xschem wire 0 50 50 50\"\n$SESS"]
  check "R2294-O5 THE SESSION: `xschem wire ... ; replay_action_log <file> ; xschem wire ...` typed as one line, then a wire: the log holds the first wire, the door's line WITH THE RECORD, the second wire, each as its own line (status; the log's lines)" \
    [list [lindex $r 0] [loglines o5]] \
    [list 0 [list {xschem wire 0 0 50 0} [doorline inner.log] {xschem wire 0 50 50 50} {xschem wire 100 100 200 100}]]

  # the copy of a log's first bytes: none is left where xschem ends inside the replay
  foreach {n lines what} [list \
      C1 {xschem exit closewindow force} {`xschem exit closewindow force`} \
      C2 {exit 0} {`exit 0`}] {
    set tag [string tolower $n]
    set r [child $tag 0 "set L0 \[file join \$d l0.log\]\nwfile \$L0 {$lines}\nset rec \[replay_log_record \$L0\]\nset fd \[open \$L0 a\] ; puts \$fd {xschem wire 7 7 8 8} ; close \$fd\nwfile \[file join \$d s.log\] \"replay_action_log_run \$L0 \$rec\\nxschem wire 5 5 6 6\"\nrep begins\nreplay_action_log_run \[file join \$d s.log\]\nrep {the door came back}\nleave"]
    check "R2294-$n XSCHEM ENDS INSIDE THE REPLAY OF A LOG'S FIRST BYTES ($what is the recorded beginning of a file that has grown since, given by a door's line): no copy of those bytes is left in the session's temporary folder (a file `replay_<pid>_<n>.log` stayed there at every such end) (status; the report; the copies left)" \
      [list [lindex $r 0] [lindex $r 1] [glob -nocomplain -tails -directory [file join $scratch $tag tmp] replay_*]] [list 0 {begins} {}]
  }
  # ... and it is never written through a name that is there: a link placed under the next name beforehand
  set r [child c3 0 "set L0 \[file join \$d l0.log\]\nwfile \$L0 {xschem wire 1 1 2 2}\nset rec \[replay_log_record \$L0\]\nset fd \[open \$L0 a\] ; puts \$fd {xschem wire 7 7 8 8} ; close \$fd\nwfile \[file join \$d target.txt\] {the bytes of the link's target}\nset next \[file join \$::XSCHEM_TMP_DIR replay_\[pid\]_\[expr {\$::replay_log_prefixes + 1}\].log\]\nfile link -symbolic \$next \[file join \$d target.txt\]\nset r \[replay_action_log_run \$L0 \[lindex \$rec 0\] \[lindex \$rec 1\]\]\nset fd \[open \[file join \$d target.txt\] r\] ; set tg \[string trim \[read \$fd\]\] ; close \$fd\nset ty gone ; catch {set ty \[file type \$next\]}\nrep \"door \$r wires \[xschem get wires\] the target holds {\$tg} the name is a \$ty names left \[llength \[glob -nocomplain -directory \$::XSCHEM_TMP_DIR replay_*\]\]\"\nfile delete -- \$next\nleave"]
  check "R2294-C3 THE COPY IS NEVER WRITTEN THROUGH A NAME THAT IS THERE: a link to another file placed beforehand under the name the next copy would get; the door given a file that has grown with the record of its beginning carries out that beginning (one wire), the link's target keeps its bytes, the link is still there and no copy is left beside it (the copy was written through the link: the target held the log's first bytes, and the link was removed in the copy's place) (status; the report)" \
    $r [list 0 [list {door 1 wires 1 the target holds {the bytes of the link's target} the name is a link names left 1}]]

  # after a replay the window shows what the sheet holds
  wfile [file join $FX sdu.log] "xschem select instance R1\nxschem delete\nxschem undo"
  foreach {n how what} [list \
      W1 "set x \[replay_action_log_run \[file join \$fx sdu.log\]\]\n" {the door} \
      W2 "ciw_type \"replay_action_log \[file join \$fx sdu.log\]\"\n" {the command typed in the Command window}] {
    set r [child [string tolower $n] 0 "xschem zoom_full\nupdate ; after 200 ; update\n${how}update ; after 200 ; update\nxschem window_snapshot take 1\nxschem redraw\nupdate ; after 200 ; update\nxschem window_snapshot take 2\nrep \"instances \[xschem get instances\] pixels that differ \[lindex \[xschem window_snapshot diff 1 2\] 0\]\"\nleave"]
    check "R2294-$n AFTER A REPLAY THE WINDOW SHOWS WHAT THE SHEET HOLDS ($what; a log of a select, a delete and an undo): the window after the replay is the window after a redraw asked right after (the block was back on the sheet and not on the screen) (status; the report: the instances, the pixels that differ from the redraw)" \
      $r [list 0 [list {instances 1 pixels that differ 0}]]
  }

  # a guard: a typed line that holds more than the door is written as it was typed
  set r [child g1 1 "${CH}set ::chosen \[file join \$fx inner.log\]\nciw_type {replay_action_log_dialog ; xschem wire 0 200 50 200}\nupdate\nrep \"session \[ends\]\"\nleave"]
  check "R2294-G1 a guard: a typed line that holds the door AND another command is written as it was typed, as before (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines g1]] \
    [list 0 [list "session places 1 level 0 front .drw tb.sch sheets {tb.sch:3:1} boxes 0/0/0"] [list {replay_action_log_dialog ; xschem wire 0 200 50 200}]]
  # that log given again: the chooser opens inside the replay; the file a person gives there asks no record
  set r2 [child g2 0 "${CH}set ::chosen \[file join \$fx inner.log\]\nset r \[replay_action_log_run \$from\]\nrep \"door \$r choosers \$::choosers \[ends\]\"\nleave" [logfile g1]]
  check "R2294-G2 THAT LOG GIVEN AGAIN: its line opens the chooser inside the replay, and the file a person gives there is carried out with no record asked (it is that person's choice now): the session's end (status; the door's answer, the choosers opened and its end against the session's)" \
    [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 choosers 1 [session_end $r]"]
}
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: R2294-Z no second xschem was started (no display)"
} else {
  check "R2294-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
    [list $left [expr {[llength $::children] > 0}]] [list {} 1]
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
