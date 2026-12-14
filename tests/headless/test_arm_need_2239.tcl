## File: tests/headless/test_arm_need_2239.tcl
##
## A SUITE THAT NEEDS AN ARM IT IS NOT ON SAYS SO (issue 2239, card N51).
##
## Older suites of the tree need a display, and some of them the session log
## too. Started on another arm they died at their first Tk command
## (`invalid command name "focus"`) or at the first read of a log that was not
## there, printed no verdict, and tests/headless/run_suites.sh said NORESULT. Each
## now calls `arm_need` (tests/headless/arm_need.tcl) before its first Tk command.
##
##   U1..U4  `arm_need` itself, in an interpreter of its own with stand-ins for
##           `winfo`, `xschem`, `puts` and `exit`: no display; a display and
##           --nolog; a display, a log asked for and NOT there (must NOT be
##           excused: the suite goes on to its own red row); everything there.
##   T1      the list below is the list of callers, lifted from the suites' text.
##   T2      tests/headless/full_audit.sh's `nogui_tests` names none of them, nor the
##           two suites that run on a display since issue 2217.
##   N-<s>   each caller started as a child with --nogui: exit status 0, ONE
##           `skip:` line naming the suite, what it needs and the armed spelling,
##           the launchers' `RESULT: SKIP (no X` line, and no Tcl error.
##   L-<s>   each caller that needs the log, started on THIS display with --nolog:
##           one `skip:` line naming --logdir, and `RESULT: SKIP (no log)`. Without
##           a display these rows print one `skip:` line that names them.
##
## Run: tests/headless/run_suites.sh [--nogui] test_arm_need_2239
set here [file dirname [file normalize [info script]]]
set bin [info nameofexecutable]
set npass 0 ; set nfail 0
proc check {name ok {detail {}}} {
  if {$ok} { puts "ok:   $name" ; incr ::npass } else { puts "FAIL: $name $detail" ; incr ::nfail }
  flush stdout
}

# the callers: suite -> what it needs
set callers {
  test_select_at                {display log}
  test_action_log_dispatch      {display log}
  test_gesture_end_log          {display log}
  test_context_menu_log         {display log}
  test_snap_bindkeys            {display log}
  test_readonly_action_dispatch {display}
  test_multi_window             {display}
  test_cadence_drag             {display}
  test_wire_vertex_grab         {display}
  test_load_window_routing      {display}
  test_ciw                      {display log}
  test_ciw_puts_capture         {display log}
}

# ---- U: the proc, every branch, with stand-ins --------------------------------
proc unit {has_winfo logname nolog needs} {
  set i [interp create]
  $i eval {
    set ::said {} ; set ::ended none
    rename puts real_puts
    proc puts {args} { lappend ::said [lindex $args end] }
    rename exit real_exit
    proc exit {{c 0}} { set ::ended $c ; return -code return }
    proc flush {args} {}
  }
  if {$has_winfo} { $i eval {proc winfo {args} { return 1 }} }
  $i eval [list proc xschem {args} [list return $logname]]
  $i eval [list set ::cli_opt_nolog $nolog]
  $i eval [list source [file join $::here arm_need.tcl]]
  $i eval [list arm_need test_x $needs]
  set r [list [$i eval {set ::ended}] [$i eval {set ::said}]]
  interp delete $i
  return $r
}
lassign [unit 0 {} 1 {display log}] e s
check "U1 no display: one skip line with the armed spelling, the self-skip line, exit status 0" \
  [expr {$e eq {0} && [llength $s] == 2
         && [string match {skip: test_x -- * display and the session log*tests/headless/run_suites.sh --logdir test_x} [lindex $s 0]]
         && [lindex $s 1] eq {RESULT: SKIP (no X: test_x needs a display)}}] "-- ended=$e said=$s"
lassign [unit 1 {} 1 {display log}] e s
check "U2 a display, the start asked for no log: one skip line naming --logdir, RESULT: SKIP (no log), exit status 0" \
  [expr {$e eq {0} && [llength $s] == 2
         && [string match {skip: test_x -- *session log*--nolog*tests/headless/run_suites.sh --logdir test_x} [lindex $s 0]]
         && [lindex $s 1] eq {RESULT: SKIP (no log)}}] "-- ended=$e said=$s"
lassign [unit 1 {} 0 {display log}] e s
check "U3 a display, a log ASKED FOR and not there: NOT excused -- nothing said, the suite goes on to its own red row" \
  [expr {$e eq {none} && $s eq {}}] "-- ended=$e said=$s"
lassign [unit 1 /somewhere/Xschem.log 0 {display log}] e s
lassign [unit 1 {} 1 {display}] e2 s2
check "U4 everything it needs is there (and, for a suite that needs no log, --nolog): nothing said, the suite goes on" \
  [expr {$e eq {none} && $s eq {} && $e2 eq {none} && $s2 eq {}}] "-- ended=$e said=$s ; ended=$e2 said=$s2"

# ---- T1: the list above is the list of callers --------------------------------
set found {}
foreach f [lsort [glob -nocomplain -directory $here test_*.tcl]] {
  if {[file tail $f] eq [file tail [info script]]} continue
  set fd [open $f r] ; set txt [read $fd] ; close $fd
  foreach {- who what} [regexp -all -inline -line {^arm_need (\S+) \{([^\}]*)\}[ \t]*$} $txt] {
    lappend found [list $who $what [file rootname [file tail $f]]]
  }
}
set want {} ; foreach {who what} $callers { lappend want [list $who $what $who] }
set found [lsort $found] ; set want [lsort $want]
check "T1 every suite that calls arm_need is in this file's list, under its own name and with the same needs" \
  [expr {$found eq $want}] "-- in the suites' text (name, needs, file): $found ; here: $want"

# ---- T2: the audit starts none of them without a display -----------------------
# tests/headless/full_audit.sh starts every suite named in its `nogui_tests` string with
# --nogui. A suite that needs a display must not be there (it would only ever skip
# itself), nor the two suites that run on a display since issue 2217 (the audit ran them
# without one only, so their display rows never ran in it).
set fd [open [file join $here full_audit.sh] r] ; set fa [read $fd] ; close $fd
set ngt {} ; set got_ngt [regexp {\nnogui_tests="([^"]*)"} $fa -> ngt]
set wrong {}
foreach s [concat [dict keys $callers] {test_descend_doors_1228 test_shape_draw_gate}] {
  if {[lsearch -exact $ngt $s] >= 0} { lappend wrong $s }
}
check "T2 full_audit.sh's nogui_tests names no suite that needs a display, and neither of the two that run on one since issue 2217" \
  [expr {$got_ngt && [llength $ngt] > 0 && $wrong eq {}}] "-- the string was [expr {$got_ngt ? {found} : {NOT FOUND}}], [llength $ngt] name(s); there and wrong: $wrong"

# ---- N, L: each caller, started on an arm it cannot run on ---------------------
proc child {args} {
  set st 0
  if {[catch {exec timeout 60 $::bin {*}$args < /dev/null 2>@1} out]} {
    set ec $::errorCode
    set st [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : [lrange $ec 0 2]}]
  }
  return [list $st $out]
}
proc lines_like {out pat} { set r {} ; foreach l [split $out \n] { if {[string match $pat $l]} { lappend r $l } } ; return $r }
set have_x [expr {[info commands winfo] ne {}}]
set l_skipped {}
foreach {s needs} $callers {
  set script [file join $here $s.tcl]
  set flag [expr {[lsearch -exact $needs log] >= 0 ? {--logdir } : {}}]
  lassign [child --nogui --pipe -q --nolog --script $script] st out
  set sk [lines_like $out {skip:*}]
  check "N-$s without a display: exit status 0, one skip line with the armed spelling, the launchers' self-skip line for no display, no Tcl error" \
    [expr {$st eq {0} && [llength $sk] == 1
           && [string match "skip: $s -- *display*tests/headless/run_suites.sh $flag$s" [lindex $sk 0]]
           && [llength [lines_like $out {RESULT: SKIP (no X*}]] == 1
           && [llength [lines_like $out {RESULT:*}]] == 1
           && ![string match {*Tcl_AppInit() error*} $out]}] \
    "-- exit status $st; skip lines: $sk; its last lines: [join [lrange [split [string trimright $out] \n] end-2 end] { | }]"
  if {$flag eq {}} continue
  if {!$have_x} { lappend l_skipped L-$s ; continue }
  lassign [child --pipe -q --nolog --script $script] st out
  set sk [lines_like $out {skip:*}]
  check "L-$s on a display with --nolog: exit status 0, one skip line naming --logdir, RESULT: SKIP (no log), no row run" \
    [expr {$st eq {0} && [llength $sk] == 1
           && [string match "skip: $s -- *session log*--nolog*tests/headless/run_suites.sh --logdir $s" [lindex $sk 0]]
           && [lines_like $out {RESULT:*}] eq {{RESULT: SKIP (no log)}}
           && [llength [lines_like $out {FAIL*}]] == 0
           && ![string match {*Tcl_AppInit() error*} $out]}] \
    "-- exit status $st; skip lines: $sk; its last lines: [join [lrange [split [string trimright $out] \n] end-2 end] { | }]"
}
if {[llength $l_skipped]} {
  puts "skip: [join $l_skipped {, }] -- [llength $l_skipped] rows need a display, to start each suite on one with --nolog; the armed spelling is: tests/headless/run_suites.sh test_arm_need_2239"
}

if {$nfail} {
  puts "OVERALL: notok"
  puts "RESULT: $nfail FAILED ($npass passed)"
  exit 1
}
puts "OVERALL: ok ($npass checks)"
puts "RESULT: ALL PASS ($npass checks)"
exit 0
