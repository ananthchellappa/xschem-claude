## test_failed_command_is_a_comment_as_a_whole_2371.tcl -- issue 2371: a command that failed
## is written into the session log as a comment as a whole.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_failed_command_is_a_comment_as_a_whole_2371
##
## WHAT THE USER MET. A menu entry, a row of the Command palette or a line typed in the
## Command window whose command has several lines raised an error. The session log got the
## mark of a failed command before the FIRST line, and the lines after it as they were: live.
## The log given again carried out a line the session never carried out (the second command
## of two, where the first raised), or ended early at a line that raises again, and said
## nothing of either.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display
## (or with none), started under `timeout`. The fixture is this suite's (a scratch folder).
##
## T  (every arm) the helper's texts: a failed command and a declined one, of one line and of
##    several
## K  (every arm) no script of the engine's key table has a line break
## N  (every arm) a second xschem with no display: a menu entry's own writer, the port and
##    the pipe; the lines the log gained
## G  (every arm) those logs given again with no display
## W  the four writers and the port in a second xschem on the display
## R  those logs given again with a display, Q with none
## H  this suite leaves the test home and the X pointer as it found them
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
set S [test_scratch failed_whole_2371]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2371_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2371_WHY)] || $::env(A2371_WHY) eq {}} { return }
  set f [open $::env(A2371_WHY) a] ; puts $f $s ; close $f
}

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. Every second xschem has a home of
## its own inside its own folder, and this suite's own xschem keeps no window places. The
## listing is taken of a TEST home only; the top-level file `lane.display` is a whole
## regression's own (its display lane writes it while a suite runs) and is left out.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      if {$d eq $home && [file tail $p] eq {lane.display}} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch { set f [open $p r] ; fconfigure $f -translation binary ; set h [format %08x [zlib crc32 [read $f]]] ; close $f }
      set z - ; catch {set z [file size $p]}
      lappend o [list $n $z $h]
    }
  }
  return [lsort $o]
}
proc home_diff {a b} {
  set o {}
  foreach e $a { set was([lindex $e 0]) $e }
  foreach e $b {
    set n [lindex $e 0]
    if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
    unset -nocomplain was($n)
  }
  foreach n [lsort [array names was]] { lappend o [list - $n] }
  return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

# THE FIXTURE: an empty sheet
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
wfile [file join $FX t.sch] $head
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# THE COMMANDS of a writer (`y` the place of its wire): C one construct of four lines whose
# second line raises; D two commands on two lines, the first raises and the second was never
# carried out; E one line that raises; B one line that raises and ends in a backslash; R a
# command that raises, a bare carriage return and a wire's command behind it (one command for
# Tcl, which takes the carriage return for a blank; two lines at a replay of the log)
set KINDS {C D E B R}
proc cmd_of {k y} {
  switch -- $k {
    C { return "if {1} \{\n  error boom\n  xschem wire 0 $y 100 $y\n\}" }
    D { return "error boom\nxschem wire 0 $y 100 $y" }
    E { return {error {no such thing}} }
    B { return "error boom \\" }
    R { return "error boom\rxschem wire 0 $y 100 $y" }
  }
}
# the lines each leaves in the log (`said` 1: the Command window's line of the error after
# them; `w` the writer: the port reads a carriage return as a line end on its way in)
proc lines_of {k y said {w {}}} {
  switch -- $k {
    C { set o [list "# failed: if {1} \{" "#   error boom" "#   xschem wire 0 $y 100 $y" "# \}"] ; set e boom }
    D { set o [list {# failed: error boom} "# xschem wire 0 $y 100 $y"] ; set e boom }
    E { set o [list {# failed: error {no such thing}}] ; set e {no such thing} }
    B { set o [list "# failed: error boom \\ "] ; set e boom }
    R {
      if {$w eq {port}} { set o [list {# failed: error boom} "# xschem wire 0 $y 100 $y"] ; set e boom } else {
        set o [list "# failed: error boom\r# xschem wire 0 $y 100 $y"] ; set e {wrong # args: should be "error message ?errorInfo? ?errorCode?"}
      }
    }
  }
  if {$said} { lappend o "#! $e" }
  return $o
}
proc all_lines_of {base i said {w {}}} { set o {} ; foreach k $::KINDS { lappend o [lines_of $k [y_of $base $i $k] $said $w] } ; return $o }
# where a writer's wires are: the i-th writer of a session that begins at `base`
proc y_of {base i k} { return [expr {$base - [dict get {C 0 D 200 E 200 B 400 R 600} $k] - 10 * $i}] }

# A SECOND XSCHEM: `mode` gui (on this suite's display), nogui (no display at all) or pipe (no
# display, its commands on the pipe `from`); a session log of its own in <folder>/logdir.
# Answers {status, report lines}.
set ::children {}
proc child {tag mode body {from {}}} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home] ; file mkdir [file join $dir logdir]
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set from {@FROM@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range $m 0 80] }
proc wl {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] } ; return $o }
proc has {y} { return [expr {[lsearch -exact [wl] [list 0 $y 100 $y]] >= 0}] }
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
proc gained {n0} { set f [open [xschem get actionlog_filename] r] ; fconfigure $f -translation binary ; seek $f $n0 ; set t [read $f] ; close $f ; return $t }
proc lines {t} { set o {} ; foreach l [split $t \n] { if {[string trim $l] ne {}} { lappend o $l } } ; return $o }
proc cmd_of {k y} {
  switch -- $k {
    C { return "if {1} \{\n  error boom\n  xschem wire 0 $y 100 $y\n\}" }
    D { return "error boom\nxschem wire 0 $y 100 $y" }
    E { return {error {no such thing}} }
    B { return "error boom \\" }
    R { return "error boom\rxschem wire 0 $y 100 $y" }
  }
}
# a text sent to the port, its last line ended as every line (the port reads whole lines); 1
# when the answer came and the port closed
proc tcp_send {text} {
  if {![info exists ::port]} { set ::port 0 ; catch {set ::port [setup_tcp_xschem 0]} }
  if {$::port == 0} { return noport }
  set s [socket localhost $::port] ; fconfigure $s -translation binary
  puts $s $text ; flush $s ; close $s w
  set ::tcp_done 0
  fileevent $s readable [list apply {{s} { read $s ; if {[eof $s]} { catch {close $s} ; set ::tcp_done 1 } }} $s]
  set a [after 5000 {set ::tcp_done timeout}] ; vwait ::tcp_done ; after cancel $a
  return $::tcp_done
}
set ::GUIC [expr {[info commands winfo] ne {}}]
set ::nrow 0
if {$::GUIC} {
  catch {rename ::tk_messageBox ::tk_messageBox_child}
  proc ::tk_messageBox {args} { return ok }
  catch {rename ::ask_save ::ask_save_child}
  proc ::ask_save {args} { return no }
  proc tops {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu}} { lappend o $w } } ; return [lsort $o] }
  proc newtops {} { set o {} ; foreach w [tops] { if {$w ni $::tops0 && [winfo ismapped $w]} { lappend o $w } } ; return $o }
  proc closew {w} { set h [wm protocol $w WM_DELETE_WINDOW] ; if {$h ne {}} { catch {uplevel #0 $h} } else { catch {destroy $w} } }
  set ::came {}
  proc watch {} { foreach w [newtops] { lappend ::came $w ; catch {closew $w} } ; set ::watch [after 400 watch] }
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
  }
  # an entry of the Tools menu with this command, picked: 1 where the pick raised
  proc entry_pick {cmd} {
    set m .menubar.tools ; set label {An entry of this suite}
    $m add command -label $label -command $cmd ; update
    set rc [catch {$m invoke [$m index $label]}]
    catch {$m delete [$m index $label]}
    return $rc
  }
  # a row of the Command palette with this command, run as Return runs it
  proc palette_pick {cmd} {
    set row {} ; foreach r $::action_table { if {[dict get $r type] eq {command} && [dict get $r command] ne {}} { set row $r ; break } }
    if {$row eq {}} { return notable }
    set label "A row of this suite [incr ::nrow]"
    dict set row id suite.row.$::nrow ; dict set row label $label ; dict set row command $cmd ; dict set row nolog {}
    lappend ::action_table $row
    command_palette . ; update
    set ::palette_query $label ; palette_refilter
    set at -1 ; set i 0
    foreach r $::palette_rows { if {[dict get $r id] eq "suite.row.$::nrow"} { set at $i ; break } ; incr i }
    if {$at < 0} { catch {destroy .cmd_palette} ; return norow }
    .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $at ; .cmd_palette.l activate $at
    return [catch {palette_run}]
  }
  catch {ciw_create} ; update
}
# one writer handed one command
proc drive {w cmd} {
  switch -- $w {
    mal  { if {$::GUIC} { return [entry_pick [list menu_action_logged $cmd]] } ; return [catch {menu_action_logged $cmd}] }
    menu { return [entry_pick $cmd] }
    pal  { return [palette_pick $cmd] }
    ciw  { ciw_type $cmd ; return typed }
    port { return [tcp_send $cmd] }
  }
}
# a session: each writer of the list is handed every command of KINDS; what the log gained is
# reported and, for all but E, kept as a log of its own with a wire's line right after it
proc session {writers base} {
  set i 0 ; set segs {}
  foreach w $writers {
    incr i
    foreach k {C D E B R} {
      set y [expr {$base - [dict get {C 0 D 200 E 200 B 400 R 600} $k] - 10 * $i}]
      set n0 [log_size] ; set w0 [xschem get wires]
      set raised [drive $w [cmd_of $k $y]] ; update
      set t [gained $n0]
      if {$k ne {E}} {
        set ye [expr {$base - 1000 - 10 * [llength $segs]}]
        set p [file join $::d seg_${w}_$k.log]
        wfile $p "[string trimright $t \n]\nxschem wire 0 $ye 100 $ye"
        lappend segs [list $w $k $p $y $ye]
      }
      rep [list s $w $k $raised [lines $t] [expr {[xschem get wires] - $w0}]]
    }
  }
  wfile [file join $::d segs.txt] $segs
  rep [list end $::bgerrs]
}
# the logs of a list given again, one after the other, through the door's runner: for each
# {writer, command, what the runner answered (1: it ran to the last line), whether the
# command's own wire is there, whether the wire after it is there}
proc again_all {files} {
  foreach s $files {
    lassign $s w k p y ye
    catch {xschem set_modify 0}
    if {$::GUIC} { set ::tops0 [tops] ; set ::watch [after 400 watch] }
    set rc [catch {replay_action_log_run $p} r]
    if {$::GUIC} { after cancel $::watch }
    update
    rep [list r $w $k [expr {$rc ? "raised" : $r}] [has $y] [has $ye]]
  }
}
xschem load [file join $fx t.sch]
update
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env]
  if {$mode ne {gui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 150 [info nameofexecutable]
  if {$mode ne {gui}} { lappend cmd --nogui }
  lappend cmd --pipe -q --norecent --rcfile $::RC --logdir [file join $dir logdir]
  if {$mode eq {pipe}} { lappend cmd >& [file join $dir out.txt] < $from } else { lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null }
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-900 end]"
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::S $tag logdir] *] 0] }
# of a child's report: what a writer's commands left ({whether each raised; the lines
# of each; the wires each drew in the session}), and what a log given again did
proc said_of {r w} {
  set raised {} ; set lines {} ; set wires {}
  foreach l [lindex $r 1] { if {[lindex $l 0] eq {s} && [lindex $l 1] eq $w} { lappend raised [lindex $l 3] ; lappend lines [lindex $l 4] ; lappend wires [lindex $l 5] } }
  return [list $raised $lines $wires]
}
proc again_of {r w} {
  set o {}
  foreach l [lindex $r 1] { if {[lindex $l 0] eq {r} && [lindex $l 1] eq $w} { lappend o [lrange $l 2 end] } }
  return $o
}
proc segs_of {tag} { set t {} ; catch {set t [string trim [rbin [file join $::S $tag segs.txt]]]} ; return $t }
set AGAIN {{C 1 0 1} {D 1 0 1} {B 1 0 1} {R 1 0 1}}
set NAMES {mal {a menu entry that keeps its own account (menu_action_logged)} menu {an entry of the menu bar} pal {a row of the Command palette} ciw {a line typed in the Command window} port {a text sent to the port} pipe {a text on the pipe}}

## T (every arm): the helper's texts
set TEXTS [list {error {no such thing}} "  error {no such thing} \n" [cmd_of C 0] [cmd_of D 0] "\n  set a 1\n  set b 2\n" "set a \\\n   1" "# a note\nset a 1"]
proc texts_as {mark} {
  set o {}
  foreach t $::TEXTS { lappend o "# $mark: [lindex {{error {no such thing}} {error {no such thing}} "if {1} \{\n#   error boom\n#   xschem wire 0 0 100 0\n# \}" "error boom\n# xschem wire 0 0 100 0" "set a 1\n#   set b 2" {set a  1} {set a 1}} [lsearch -exact $::TEXTS $t]]" }
  return $o
}
set got {} ; set whole 1
foreach t $TEXTS {
  if {[catch {log_comment_text failed $t} c]} { set c "raised: $c" }
  lappend got $c
  foreach l [split $c \n] { if {[string index $l 0] ne {#}} { set whole 0 } }
}
check "T1-2371 A FAILED COMMAND'S COMMENT, BY THE ONE HELPER: a text of one line as it always was (blanks around it gone), a text of several lines with a `#` before every line, a continuation joined, a text that is one command under a note of its own as that command (the comments of seven texts; whether every line of every one begins with `#`)" \
  [list $got $whole] [list [texts_as failed] 1]
set got {}
foreach t $TEXTS { if {[catch {door_declined_text $t} c]} { set c "raised: $c" } ; lappend got $c }
check "T2-2371 A DECLINED COMMAND'S COMMENT READS AS IT DID, LINE FOR LINE (the same seven texts through the proc the doors call)" \
  $got [texts_as declined]
# a comment whose last line ends in a backslash would take the next line of the log into
# itself, and a bare carriage return is a line end at a replay of the log
set ENDS    [list "error boom \\"  "error boom\nset x 1 \\"     "error boom \\\\" "error boom\rset a 1"   "error boom\r\nset a 1"   "set a 1\rset b 2\nset c 3"]
set ENDS_AS [list "error boom \\ " "error boom\n# set x 1 \\ " "error boom \\\\" "error boom\r# set a 1" "error boom\r\n# set a 1" "set a 1\r# set b 2\n# set c 3"]
set got {} ; set exp {}
foreach t $ENDS a $ENDS_AS {
  foreach {mark helper} {failed {log_comment_text failed} declined door_declined_text} {
    if {[catch {{*}$helper $t} c]} { set c "raised: $c" }
    lappend got $c ; lappend exp "# $mark: $a"
  }
}
check "T3-2371 A COMMENT NEVER TAKES THE NEXT LINE OF THE LOG WITH IT, AND A CARRIAGE RETURN INSIDE A TEXT IS A LINE END OF THE COMMENT: one blank stands after a comment's last line where it ends in an odd number of backslashes (a text of one line, the last line of two; two backslashes get none), and the `#` stands after a bare carriage return too (a pair of carriage return and line feed reads as it did), for the failed and the declined comment (the comments of each text)" \
  $got $exp

## K (every arm): the engine's key table. Its writer puts its mark before a row's script as
## the script stands in the table, so a script of one line is a comment as a whole. The
## scripts are compiled in, and no command hands them out: they are read here in the source.
proc key_table {text} {
  if {![regexp {static ActionDef action_registry\[\] = \{\n(.*?)\n\};} $text -> body]} { return {} }
  return $body
}
proc key_scripts {body} {
  set o {}
  foreach {all id fn script} [regexp -all -inline {\{\s*"((?:[^"\\]|\\.)*)"\s*,\s*(\w+)\s*,\s*"((?:[^"\\]|\\.)*)"} $body] { lappend o [list $id $script] }
  return $o
}
proc key_breaks {scripts} { set o {} ; foreach s $scripts { if {[regexp {\\[nrxu0-7]} [lindex $s 1]]} { lappend o [lindex $s 0] } } ; return $o }
set kb [key_table [rbin [file join $repo src callback.c]]]
set ks [key_scripts $kb]
set first [lindex $ks 0]
set altered [string map [list "\"[lindex $first 1]\"" "\"[lindex $first 1]\\nset a 1\""] $kb]
check "K1-2371 NO SCRIPT OF THE ENGINE'S KEY TABLE HAS A LINE BREAK (the table read in the engine's source: whether scripts were found; the rows whose script holds an escape of a line break; whether any text of the table holds one; and, as a check of this row's own reading, the rows found in a copy of the table where a line break was put into the first script)" \
  [list [expr {[llength $ks] > 0}] [key_breaks $ks] [regexp {\\[nrxu0-7]} $kb] [key_breaks [key_scripts $altered]]] \
  [list 1 {} 0 [list [lindex $first 0]]]

## N (every arm): a second xschem with no display
set rn [child n1 nogui "session {mal port} -4000\nleave"]
set pin [file join $S pipe.txt]
wfile $pin "[cmd_of C -4050]\n[cmd_of E 0]\nerror boom \\\nxschem wire 0 -4070 100 -4070\nexit 0"
set PIPEB {# failed: error boom  xschem wire 0 -4070 100 -4070}
set rp [child p1 pipe {} $pin]
check "N1-2371 A MENU ENTRY'S OWN WRITER, NO DISPLAY: a command of four lines, a command of two lines and a command of one line that raise each leave the mark and the command with a `#` before every line; a line that ends in a backslash has one blank after it, and the `#` stands after a carriage return too; no wire is drawn ({whether each raised; the lines of each; the wires each drew})" \
  [list [lindex $rn 0] [said_of $rn mal]] \
  [list 0 [list {1 1 1 1 1} [all_lines_of -4000 1 0] {0 0 0 0 0}]]
check "N2-2371 THE PORT, NO DISPLAY (the same texts sent to the port: every line of each a comment; the port reads a carriage return as a line end on its way in)" \
  [list [lindex $rn 0] [said_of $rn port]] \
  [list 0 [list {1 1 1 1 1} [all_lines_of -4000 2 0 port] {0 0 0 0 0}]]
set plog {} ; catch {set plog [rbin [logfile p1]]}
set pl {} ; foreach l [split $plog \n] { if {[string trim $l] ne {} && ([llength $pl] || [string match {# failed:*} $l])} { lappend pl $l } }
check "N3-2371 THE PIPE READS AS IT DID (a construct of four lines and a command of one line on the pipe of a second xschem; and a line that ends in a backslash, which the pipe joins with the line after it: one comment of one line; its log from the first failed command on)" \
  [list [lindex $rp 0] $pl] [list 0 [concat [lines_of C -4050 0] [lines_of E 0 0] [list $PIPEB]]]

## G (every arm): those logs given again with no display
set pseg [file join $S pipe_again.log]
wfile $pseg "$plog\nxschem wire 0 -5900 100 -5900"
set nsegs [concat [segs_of n1] [list [list pipe C $pseg -4050 -5900]]]
set rg [child g1 nogui "again_all {$nsegs}\nleave"]
check "G1-2371 THE MENU ENTRY'S LOGS GIVEN AGAIN WHERE NO DISPLAY IS: each runs to its last line and draws the wire after it; the wire of the command that raised is not drawn ({command; what the runner answered; the command's wire; the wire after it})" \
  [list [lindex $rg 0] [again_of $rg mal]] [list 0 $AGAIN]
check "G2-2371 THE PORT'S AND THE PIPE'S LOGS GIVEN AGAIN WHERE NO DISPLAY IS, AS BEFORE" \
  [list [again_of $rg port] [again_of $rg pipe]] [list $AGAIN {{C 1 0 1}}]

if {!$GUI} {
  puts "skip: W-2371 R-2371 Q-2371 the four writers in a second xschem on the display, and their logs given again (no display: a menu, the Command palette and the Command window are the display's)"
} elseif {[catch {
  set WR {menu mal pal ciw port}
  set rw [child w1 gui "session {$WR} -2000\nleave"]
  set i 0
  foreach w $WR {
    incr i
    set said [expr {$w eq {ciw}}]
    set raised [dict get {menu {1 1 1 1 1} mal {1 1 1 1 1} pal {0 0 0 0 0} ciw {typed typed typed typed typed} port {1 1 1 1 1}} $w]
    set what [expr {$w eq {port} ? "THE PORT" : "A COMMAND THAT RAISED IS A COMMENT AS A WHOLE"}]
    set more [expr {$said ? "; the Command window's line of the error stands after the comment's last line, where it stood" : ""}]
    check "W$i-2371 $what, [dict get $NAMES $w]: a command of four lines, of two lines and of one line each leave the mark and the command with a `#` before every line, the one line as it always read; a line that ends in a backslash has one blank after it, and the `#` stands after a carriage return too$more; no wire is drawn ({whether each raised; the lines of each; the wires each drew})" \
      [list [lindex $rw 0] [said_of $rw $w]] \
      [list 0 [list $raised [all_lines_of -2000 $i $said $w] {0 0 0 0 0}]]
  }
  set wsegs [concat [segs_of w1] [list [list pipe C $pseg -4050 -5900]]]
  set rr [child r1 gui "again_all {$wsegs}\nrep \[list end \$::bgerrs\]\nleave"]
  set rq [child q1 nogui "again_all {$wsegs}\nleave"]
  set i 0
  foreach w [concat $WR pipe] {
    incr i
    set exp [expr {$w eq {pipe} ? {{C 1 0 1}} : $AGAIN}]
    set what [expr {$w in {port pipe} ? "AS BEFORE" : "RUNS TO ITS LAST LINE AND DRAWS NO WIRE THE SESSION DID NOT DRAW"}]
    check "R$i-2371 THE LOG GIVEN AGAIN WITH A DISPLAY $what, [dict get $NAMES $w] ({command; what the runner answered; the command's wire; the wire after it})" \
      [list [lindex $rr 0] [again_of $rr $w]] [list 0 $exp]
    if {$w eq {pipe}} continue
    check "Q$i-2371 THE LOG GIVEN AGAIN WITH NO DISPLAY $what, [dict get $NAMES $w]" \
      [list [lindex $rq 0] [again_of $rq $w]] [list 0 $exp]
  }
} e]} {
  check "W-2371 R-2371 Q-2371 the rows on the display ran to their end" $e {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
check "Z-2371 nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheet, and the fixture's files are what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2371 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2371 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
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
