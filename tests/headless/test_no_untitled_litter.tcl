# Guardian for issue 0601 -- a headless suite must not leave `untitled*.sch` in the
# directory it was launched from.
#
# THE MECHANISM (all file:line RE-VERIFIED 2026-09-17; the 2026-08-22 set had drifted
# by ~1200-2400 lines and every save.c/actions.c/xinit.c number below is corrected):
#   The startup buffer is named `<dir>/untitled[-N].sch` by get_unused_untitled_name()
#   (src/xinit.c:181-196); the path is composed at src/save.c:6500-6503 and
#   src/actions.c:6588-6595. `dir` is $env(PWD) when that is set (src/save.c:6492-6497,
#   src/xinit.c:3917-3919) and otherwise the cwd captured at STARTUP (src/xinit.c:3175)
#   -- a Tcl `cd` moves NEITHER (src/xinit.c:174, issue 0323).
#   The FIRST edit to that buffer runs set_modify(1) -> write_backup()
#   (src/actions.c:208 -> src/save.c:6139), which backs up untitled buffers ON PURPOSE
#   (src/save.c:6149-6152, issue 0060) and so drops `untitled~.sch` next to the caller.
#   For a hand run and for tests/headless/full_audit.sh (which pins cwd=$REPO at
#   full_audit.sh:64) that directory is the REPO ROOT; under tests/run_regression.tcl
#   it is tests/. write_backup() returns early when autosave_backup is off
#   (src/save.c:6146), which is the whole of the fix the guarded suites carry.
#   ⚠ write_backup()'s OWN header comment at src/save.c:6137-6138 now says so too; it
#   used to claim untitled buffers were SKIPPED, i.e. that this whole class of leak
#   could not exist (issue 1480 §1, corrected under 0060).
#
# SCOPE, deliberately a LIST and not "the repo root is clean": a measured sweep of the
# 116 headless suites that touch an untitled buffer and carried no guard (each run in a
# private cwd, 2026-08-22) found 80 of them leaving `untitled~.sch` behind. The class is
# not closed, and a blanket guard is NOT safe -- suites that exercise descend/go_back
# (which restores the parent sheet from `cellName~.sch`, issue 0060) need the backup to
# be written. So this file locks the suites that have been fixed, and grows a row when
# another one is. Asserting "the repo root holds no untitled*.sch" would be red for a
# reason this suite cannot fix, and would fail on whichever suite full_audit ran first.
#
# ROWS
#   N0  the binary and the fixed suites are where this test thinks they are
#   N1  POSITIVE CONTROL: an unguarded edit to the untitled buffer DOES litter the cwd.
#       Without this row every row below could pass because the detector was blind or
#       because the C default changed, and the guardian would be silently vacuous.
#   N2  the two-line guard suppresses it (the fix shape itself, on the same child)
#   N3+ each fixed suite, re-run as a CHILD in its own scratch cwd: it still reports a
#       RESULT banner (so the row is not vacuous) and leaves no untitled*.sch
#   S1  source guard: each fixed suite still contains `set ::autosave_backup 0`
#   F1-F4  the same for a NAMED sheet of the tree that a suite edits where it lies
#       (issue 1919; the rows are described at section F below)
#   Z1  this suite's own launch directory gained no untitled*.sch while it ran
#
# Run under X with --pipe, from the repo root:
#   ./src/xschem --pipe -q --script tests/headless/test_no_untitled_litter.tcl
# Children are spawned with an explicit --logdir so the two action-log suites really
# run instead of self-skipping.

set fail 0
set npass 0
proc check {name ok detail} {
  global fail npass
  if {$ok} { puts "ok:   $name $detail"; incr npass } else { puts "FAIL: $name $detail"; incr fail }
}

set here [file dirname [file normalize [info script]]]
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set root [test_scratch nolitter]
set xschem [info nameofexecutable]

# The suites this guardian owns. Each carries the `set ::autosave_backup 0` guard.
#   {name run-as-child?}  -- the two --nogui-only suites are source-guarded only
#   (they print "RESULT: SKIP (needs --nogui ...)" under X, so a child run would
#   assert nothing; see test_placement_wire_gate.tcl:58-66).
set guarded {
  test_undo_selection        1
  test_delete_cut_selflog    1
  test_perform_action_align  1
  test_statusmsg_hold_0248   1
  test_instance_update       1
  test_traversal_flag_leak   1
  test_annot_show_menu       1
  test_placement_wire_gate   0
  test_shape_draw_gate       0
}

set missing {}
foreach {nm run} $guarded {
  if {![file exists [file join $here $nm.tcl]]} { lappend missing $nm }
}
check "N0 binary + [expr {[llength $guarded]/2}] guarded suites present" \
  [expr {[file executable $xschem] && $missing eq {}}] "(missing: $missing)"

# glob the untitled files of a directory, as a sorted list
proc untitled_in {d} { return [lsort [glob -nocomplain -directory $d untitled*.sch]] }

# Snapshot the launch directory NOW, before any child runs (row Z1).
set ::launch_cwd [pwd]
set ::untitled_before [untitled_in $::launch_cwd]

# Run one --script child with cwd=$d. `cd` is safe for the PARENT: its own buffer path
# was fixed at startup (src/xinit.c:174), so moving the cwd cannot re-point it.
#
# TRAP, measured here: `cd` ALONE DOES NOT ISOLATE THE CHILD. xschem prefers
# $env(PWD) over getcwd() when composing pwd_dir (src/xinit.c:3917-3919, "does not
# dereference symlinks"), and Tcl's `cd` does not touch ::env(PWD) -- which `exec`
# then hands to the child. Without the two lines below the children of this suite
# named their untitled buffers in the PARENT's launch directory (the repo root), row
# N1 read 0 files because the litter had gone somewhere else entirely, and the later
# children's `xschem clear force` -> remove_backup() (src/actions.c:6561, inside
# clear_schematic() at :6552 -> src/save.c:6165-6172) then silently deleted it
# again -- issue 0356 in miniature.
proc run_child {d script} {
  global xschem
  set out [file join $d out.txt]
  set log [file join $d log] ; file mkdir $log
  set save [pwd]
  set had [info exists ::env(PWD)]
  if {$had} { set savepwd $::env(PWD) }
  set err {}
  cd $d
  set ::env(PWD) $d
  if {[catch {exec timeout 60 $xschem --pipe -q --logdir $log --script $script >& $out} e]} { set err $e }
  cd $save
  if {$had} { set ::env(PWD) $savepwd } else { unset -nocomplain ::env(PWD) }
  set body ""
  if {[file exists $out]} { set fd [open $out r] ; set body [read $fd] ; close $fd }
  return $body
}

proc result_line {body} {
  foreach l [split $body \n] { if {[string match {RESULT:*} $l]} { return [string trim $l] } }
  return ""
}

# --- N1/N2: the detector and the fix shape, on a two-line child ---------------
foreach {tag guard} {ctl_on 0 ctl_off 1} {
  set d [file join $root $tag] ; file mkdir $d
  set s [file join $d drive.tcl]
  set fd [open $s w]
  if {$guard} { puts $fd "set ::autosave_backup 0" }
  puts $fd {xschem instance res.sym 0 0 0 0 {name=R1 value=1k}}
  puts $fd {puts CHILD_DONE ; flush stdout ; exit 0}
  close $fd
  set body [run_child $d $s]
  set n [llength [untitled_in $d]]
  set done [expr {[string first CHILD_DONE $body] >= 0}]
  if {$guard} {
    check "N2 the guard suppresses it (0 files)" [expr {$done && $n == 0}] \
      "(child_done=$done files=[lsort [glob -nocomplain -tails -directory $d untitled*.sch]])"
  } else {
    check "N1 CONTROL: an unguarded edit DOES litter its cwd" [expr {$done && $n == 1}] \
      "(child_done=$done files=[lsort [glob -nocomplain -tails -directory $d untitled*.sch]])"
  }
}

# --- N3+: each fixed suite, re-run as a child in a private cwd ----------------
set i 3
foreach {nm run} $guarded {
  if {!$run} continue
  set d [file join $root $nm] ; file mkdir $d
  set body [run_child $d [file join $here $nm.tcl]]
  set res [result_line $body]
  set left [lsort [glob -nocomplain -tails -directory $d untitled*.sch]]
  check "N$i $nm ran and left no untitled*.sch" \
    [expr {$res ne "" && $left eq {}}] "(left={$left} child said: $res)"
  incr i
}

# --- S1: the guard is still in the source of every suite this file owns -------
set unguarded {}
foreach {nm run} $guarded {
  set f [file join $here $nm.tcl]
  if {![file exists $f]} { lappend unguarded $nm ; continue }
  set fd [open $f r] ; set src [read $fd] ; close $fd
  if {![regexp {set +::autosave_backup +0} $src]} { lappend unguarded $nm }
}
check "S1 every guarded suite still sets ::autosave_backup 0" [expr {$unguarded eq {}}] \
  "(without the guard: $unguarded)"

# --- F: A SHEET OF THE TREE THAT A SUITE EDITS WHERE IT LIES (issue 1919) -----
# The same mechanism with a NAMED sheet: the first edit runs set_modify(1) ->
# write_backup(), which writes `<name>~.sch` beside the sheet, and a suite that
# exits with the edit unsaved leaves it there. The suites that drag the
# fixtures of tests/from_user did exactly that on the display arm (they skip
# themselves without one): `before_3~.sch`, `before_5~.sch` and their kin were
# found in the tree after every batch that ran them. The cure they carry is the
# guard above, set before the sheet is loaded.
#   F1  POSITIVE CONTROL: a child that loads a named sheet (a copy, in scratch),
#       edits it and exits DOES leave `<name>~.sch` beside it
#   F2  the guard suppresses it
#   F3  every suite that loads a sheet of tests/from_user or the shared fixture
#       tests/headless/fixture_0105_pre.sch sets the guard BEFORE that load. The
#       population is derived from the text of the suites (a load line that
#       names one of the two), and one suite is added by name: it is of the same
#       family and drags a sheet of the SANDBOX library, which many other suites
#       load without editing it, so that folder cannot define the population.
#   F4  some of them, at least one per fixture folder, re-run as children: each reports a
#       verdict, and the three folders gain no `~` file. A child that skips
#       itself for want of a display is named in a `skip:` line: nothing was
#       dragged, so the row would say nothing.
foreach {tag guard} {fx_on 0 fx_off 1} {
  set d [file join $root $tag] ; file mkdir $d
  file copy -force [file join $repo tests from_user before_3.sch] [file join $d named.sch]
  set s [file join $d drive.tcl]
  set fd [open $s w]
  if {$guard} { puts $fd "set ::autosave_backup 0" }
  puts $fd "xschem load [list [file join $d named.sch]]"
  puts $fd {xschem instance res.sym 0 0 0 0 {name=RLITTER value=1k}}
  puts $fd {puts CHILD_DONE ; flush stdout ; exit 0}
  close $fd
  set body [run_child $d $s]
  set left [lsort [glob -nocomplain -tails -directory $d *~*]]
  set done [expr {[string first CHILD_DONE $body] >= 0}]
  if {$guard} {
    check "F2 the guard suppresses it for a named sheet (0 files)" \
      [expr {$done && $left eq {}}] "(child_done=$done files=$left)"
  } else {
    check "F1 CONTROL: an unguarded edit of a named sheet DOES leave its autosave beside it" \
      [expr {$done && $left eq {named~.sch}}] "(child_done=$done files=$left)"
  }
}

# the code lines of a suite: whole-line comments are not code
proc f_code {f} {
  set fd [open $f r] ; set out {}
  foreach line [split [read $fd] \n] {
    if {[string index [string trim $line] 0] eq "#"} continue
    lappend out $line
  }
  close $fd
  return $out
}
set f_pop {} ; set f_bad {}
foreach f [lsort [glob -nocomplain -directory $here test_*.tcl]] {
  set nm [file rootname [file tail $f]]
  set guard 0 ; set hit 0 ; set named [expr {$nm eq {test_fluid_rotate_second_drag_0132}}]
  foreach line [f_code $f] {
    if {[regexp {set\s+(::)?autosave_backup\s+0} $line]} { set guard 1 }
    if {![regexp {xschem\s+load} $line]} continue
    if {$named || [regexp {from_user|fixture_0105_pre} $line]} { set hit 1 ; break }
  }
  if {!$hit} continue
  lappend f_pop $nm
  if {!$guard} { lappend f_bad $nm }
}
check "F3 every suite that loads a sheet of tests/from_user or fixture_0105_pre.sch sets the guard before the load" \
  [expr {[llength $f_pop] > 0 && $f_bad eq {}}] \
  "([llength $f_pop] suites load one; without the guard before the load: $f_bad)"

proc f_tildes {} {
  global repo here
  set out {}
  foreach d [list [file join $repo tests from_user] $here \
                  [file join $repo xschem_libs_newsym SANDBOX test_hier_descend_etc schematic]] {
    lappend out {*}[glob -nocomplain -directory $d *~*]
  }
  return [lsort $out]
}
set f_before [f_tildes]
foreach nm {test_fluid_loop_0088 test_drag_keeps_selection
            test_fluid_collinear_backbone_short_0105 test_fluid_rotate_second_drag_0132} {
  set d [file join $root f4_$nm] ; file mkdir $d
  set res [result_line [run_child $d [file join $here $nm.tcl]]]
  set gained {}
  foreach t [f_tildes] { if {[lsearch -exact $f_before $t] < 0} { lappend gained $t } }
  if {[string match {RESULT: SKIP*} $res]} {
    puts "skip: F4 $nm -- the child skipped itself ($res), so nothing was dragged"
    continue
  }
  check "F4 $nm ran, passed, and left no autosave beside its fixture" \
    [expr {[string match {RESULT: ALL PASS*} $res] && $gained eq {}}] "(gained={$gained} child said: $res)"
  foreach t $gained { catch {file delete $t} }
}

# --- Z1: this suite littered nothing where it was launched -------------------
# Compared as a SET against the snapshot taken at the top, so a stray left by an
# earlier suite (80 in the tree still do that, see the header) cannot red this row.
check "Z1 the launch directory gained no untitled*.sch" \
  [expr {[untitled_in $::launch_cwd] eq $::untitled_before}] \
  "(before={$::untitled_before} after={[untitled_in $::launch_cwd]})"

## `OVERALL: ok` is the whole-line banner the regression driver reads
## (tests/banner_rule.tcl); `RESULT:` stays last.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
