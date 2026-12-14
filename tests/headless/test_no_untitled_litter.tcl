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
#   X2217-Q1..Q3  the same for a cell of the tree's own library: the checks that
#       load xschem_library/examples/Q1.sch and edit it (issue 2217; section Q below)
#   G0-G1  the registered population: this suite runs last in each list of
#       tests/run_regression.tcl and finds no autosave file in the startup
#       directory the cases before it shared (issue 1919; section G below)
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
# THE BLOCK FROM test_getprop_index_bounds ON is the close of issue 1919: the
# registered suites that left `tests/untitled~.sch` when each case of both lists
# of tests/run_regression.tcl was started the way that driver starts it, one at
# a time, with a look at the tree after each. They are source-guarded (row S1);
# running them all again as children would run a good part of the headless arm
# twice. One of them is re-run, the one the batch's gate was stopped for. What
# holds the suites that are NOT in this list is section G. (Some left the same
# file through a CHILD they start, which inherited their $PWD; those hand the
# child a startup directory of its own, `env PWD=...` on the exec. The suites
# from test_replay_door_1619 to test_wave_axis_zoom, and test_apply_hilight_log,
# needed both; test_ev_precision_bound_1606 and test_select_log_1620 needed only
# that and are not in this list: the guard is not their cure.) THE SUITES FROM
# test_select_same_net_by_label ON left the file on the display arm only, in the
# startup directory of the display cases. THE LAST TWO (issue 2239) are of that kind
# and are run again here as children: each needs a display (the first the session
# log too, which a child has), so without one the child says so and edits nothing.
# test_undo_move_keep_selection (issue 2275) left the file on both arms; it needs no
# display and is run again here as a child.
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
  test_getprop_index_bounds      0
  test_wire_split                0
  test_label_strand_oracle       0
  test_label_ride                0
  test_dblclick_connected_grow   0
  test_check_and_save            0
  test_sch_add_pin               0
  test_find_helper               0
  test_backannotate_digital      0
  test_calc_wave_dest            0
  test_wave_subwindows           0
  test_drag_tclvar_reads         0
  test_wire_drag_junction_1740   0
  test_scripted_shape_undo       1
  test_wave_cursor_crossdb       0
  test_wave_hilight              0
  test_placement_preview_doors   0
  test_replay_door_1619          0
  test_divis_zero_1628           0
  test_node_token_split          0
  test_wave_axis_zoom            0
  test_select_same_net_by_label  0
  test_fluid_editing             0
  test_hover_highlight           0
  test_cadence_q_scope           0
  test_libmgr_raise_1738         0
  test_apply_hilight_log         0
  test_netlist_log               0
  test_perform_action_redo       0
  test_perform_action_undo       0
  test_select_at                 1
  test_wire_vertex_grab          1
  test_undo_move_keep_selection  1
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
# ...and what stands in the STARTUP directory, which is $PWD and not the cwd
# (row G1): every file with a `~` in its name.
set ::g_startup_left [lsort [glob -nocomplain -tails -directory [test_startup_dir] *~*]]
# ...and the autosave files that stand in the tree's library (row X2217-Q2): every
# `<cell>~.sch` and `<cell>~.sym` under xschem_library, at every level, as paths
# from the tree's root, sorted. A linked folder is not followed.
proc q_lib_tildes {} {
  global repo
  set out {} ; set todo [list [file join $repo xschem_library]]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach f [glob -nocomplain -directory $d -types f -- *~.sch *~.sym] { lappend out $f }
    foreach sub [glob -nocomplain -directory $d -types d -- *] {
      if {[file type $sub] eq {link}} continue
      lappend todo $sub
    }
  }
  set n [string length $repo] ; set rel {}
  foreach f [lsort $out] { lappend rel [string range $f [expr {$n + 1}] end] }
  return $rel
}
set ::q_stood [q_lib_tildes]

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
  # the child's exit status is kept for a row that says why a child is red (q_why):
  # 0, the status it ended with (124: stopped by the `timeout 60` here), or what
  # exec reported where it was no exit status
  set ::run_child_status 0
  if {[catch {exec timeout 60 $xschem --pipe -q --logdir $log --script $script >& $out} e]} {
    set err $e
    set ec $::errorCode
    set ::run_child_status [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : [lrange $ec 0 2]}]
  }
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
  ## issue 2239: a child that ended at its own skip (arm_need: it needs a display and
  ## this arm has none) edited nothing, so the row did not run: one `skip:` line, as
  ## row F4 below says it, and not a pass over nothing. A file left is still a red.
  if {[string match {RESULT: SKIP*} $res] && $left eq {}} {
    puts "skip: N$i $nm -- the child skipped itself ($res), so nothing was edited"
    incr i
    continue
  }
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

# --- Q: A CELL OF THE TREE'S OWN LIBRARY THAT A SUITE EDITS WHERE IT LIES (issue 2217) --
# Section F's mechanism with a cell of xschem_library. The checks of the
# read-only guard load xschem_library/examples/Q1.sch and edit it in memory, to
# prove that an edit is possible before they prove that it is refused. With the
# autosave on, the first edit wrote xschem_library/examples/Q1~.sch beside the
# cell and the check ended with the edit unsaved: the file stayed, git does not
# show it, and an xschem started on Q1.sch there by hand, on a display, offers
# it as unsaved work of an earlier session (xschem_recover_backup, xschem.tcl).
# None of these checks is a case of tests/run_regression.tcl, so no gate saw
# it; a run by hand or an audit left it. The cure they carry is section F's:
# the guard, set before the sheet is loaded.
#   X2217-Q1  A ROW OVER TEXT: every suite whose code names examples/Q1.sch on
#       one line (as a path, or as the last words of a `file join`) sets the
#       guard BEFORE its first `xschem load`. The population is derived from the
#       text of the suites; the row says how many it found and fails when it
#       found none. One suite is added by name, as in F3: test_load_window_routing
#       draws a wire in xschem_library/examples/dlatch.sch (started without a
#       display, where it has no second window to draw it in, it left
#       dlatch~.sch), and that folder cannot define the population: many suites
#       load its cells without editing them. A second one is added by name
#       (issue 2275): test_coordlog_precision rotates a device of
#       xschem_library/examples/nand2.sch (run with the session log on, which is
#       the only way its rows run, it left nand2~.sch). What a row over text does not see:
#       a guard that is switched on again before the load; the cell reached by
#       another spelling (the folder in one variable, the name in another);
#       another cell of the library. Those are held by the two rows below,
#       which read the disk.
#   X2217-Q2  no autosave file stood in the tree's library when this suite
#       began: xschem_library at every level, `*~.sch` and `*~.sym`. This suite
#       is the last case of both lists, so a file found here was left by a case
#       that ran before it, by an earlier run of a check, or by an xschem that
#       holds or lost unsaved work on that cell. The row names each file and
#       removes nothing; the children below are then not started (a file found
#       after a child could not be told from these).
#   X2217-Q3  each of them re-run as a child: it reports its verdict, and
#       the library holds no autosave file after it that was not there before
#       it. A red row says why: the child's exit status and its FAIL: lines,
#       `timed out after 60 s`, `no verdict line`, or that the script is not
#       there. The one file the first four can write, examples/Q1~.sch, is removed
#       again when a child wrote it (the row runs only where none stood before,
#       so the file is that child's); any other file is named and left. The
#       child that drives keys needs a display: without one a `skip:` line
#       names it. A fifth child since issue 2275: test_coordlog_precision, whose
#       one file is examples/nand2~.sch (removed again in the same way). It
#       needs the session log, which every child here is started with, and no
#       display.
set q_pop {} ; set q_bad {}
foreach f [lsort [glob -nocomplain -directory $here test_*.tcl]] {
  set nm [file rootname [file tail $f]]
  if {$nm eq {test_no_untitled_litter}} continue
  set guard 0 ; set late 0 ; set loaded 0
  set hit [expr {$nm eq {test_load_window_routing} || $nm eq {test_coordlog_precision}}]
  foreach line [f_code $f] {
    if {[regexp {examples[/ ]+Q1\.sch} $line]} { set hit 1 }
    if {[regexp {set\s+(::)?autosave_backup\s+0} $line]} { set guard 1 }
    if {!$loaded && [regexp {xschem\s+load} $line]} { set loaded 1 ; if {!$guard} { set late 1 } }
  }
  if {!$hit} continue
  lappend q_pop $nm
  if {!$guard || $late} { lappend q_bad $nm }
}
check "X2217-Q1 by their text: every suite that names examples/Q1.sch on one line, test_load_window_routing and test_coordlog_precision, sets the guard before its first load" \
  [expr {[llength $q_pop] > 0 && $q_bad eq {}}] \
  "([llength $q_pop] suites: $q_pop; without the guard before the load: $q_bad)"

check "X2217-Q2 no autosave file stood in the tree's library (xschem_library, every level) when this suite began" \
  [expr {$::q_stood eq {}}] \
  "([expr {[llength $::q_stood] ? "[llength $::q_stood] THERE: [join [lrange $::q_stood 0 9] {, }] -- a case that ran before this one or an earlier run of a check left it, or an xschem holds or lost unsaved work on that cell. Look at each, then remove it by hand; nothing is removed here, and the checks of row X2217-Q3 were not started" : {none there}}])"

# why a child of row X2217-Q3 gave no passing verdict, in one line
proc q_why {script body} {
  if {![file exists $script]} { return "the script is not there: $script" }
  set st $::run_child_status
  if {$st eq {124}} { return "timed out after 60 s" }
  set fails {} ; set lines {}
  foreach l [split $body \n] {
    set l [string trim $l]
    if {$l eq {}} continue
    lappend lines $l
    if {[string match {FAIL:*} $l]} { lappend fails [string range $l 0 159] }
  }
  if {[llength $fails]} {
    return "exit status $st, [llength $fails] FAIL line(s): [join [lrange $fails 0 2] { | }]"
  }
  return "no verdict line, exit status $st, its last lines: [string range [join [lrange $lines end-3 end] { | }] 0 319]"
}

# {suite  the line that is its verdict  needs a display}
set q_children {
  test_readonly_guard            READONLY_GUARD_TEST_PASS   0
  test_apply_properties_readonly {RESULT: ALL PASS*}        0
  test_edit_vi_prop_readonly     {RESULT: ALL PASS*}        0
  test_readonly_action_dispatch  ACTION_READONLY_TEST_PASS  1
  test_coordlog_precision        {RESULT: ALL PASS*}        0
}
set q_has_display [expr {[info commands winfo] ne {}}]
foreach {nm verdict needs_display} $q_children {
  if {[llength $::q_stood]} break
  if {$needs_display && !$q_has_display} {
    puts "skip: X2217-Q3 $nm -- it drives keys on the drawing area and there is no display, so nothing was edited"
    continue
  }
  set d [file join $root q_$nm] ; file mkdir $d
  set q_before [q_lib_tildes]
  set q_script [file join $here $nm.tcl]
  set body [run_child $d $q_script]
  set said {}
  foreach l [split $body \n] { if {[string match $verdict [string trim $l]]} { set said [string trim $l] } }
  set gained {}
  foreach t [q_lib_tildes] { if {[lsearch -exact $q_before $t] < 0} { lappend gained $t } }
  check "X2217-Q3 $nm ran, passed, and left no autosave file in the tree's library" \
    [expr {$said ne {} && $gained eq {}}] \
    "(left={$gained} child said: [expr {$said ne {} ? $said : [q_why $q_script $body]}])"
  # only the one file each of these can write, and only because none stood before them
  foreach q_cell {Q1 nand2} {
    if {[lsearch -exact $gained xschem_library/examples/$q_cell~.sch] >= 0} {
      ## removed by its own name only: the tree's root not empty, the file exactly that name
      ## in the tree's examples folder, a plain file (never a folder, never a pattern).
      ## LIMIT (issue 2275, the last pass; read, not driven): the removal knows the file by
      ## its name and by "it did not stand before the child", never by its MAKER. An xschem
      ## of the other lane, or a person who edits examples/Q1.sch or nand2.sch in this tree
      ## with autosave on in the same seconds, loses that autosave file here.
      set q_file [file join $repo xschem_library examples $q_cell~.sch]
      if {$repo ne {} && [file pathtype $repo] eq {absolute} && [file isfile $q_file]
          && [file normalize $q_file] eq [file join [file normalize $repo] xschem_library examples $q_cell~.sch]} {
        catch {file delete $q_file}
      }
    }
  }
}

# --- G: THE REGISTERED POPULATION, HELD WHERE IT RUNS (issue 1919, the close) --
# tests/run_regression.tcl starts every headless case with $PWD = tests/ (and,
# in a run with one lane, every display case too; the display lane of a two-lane
# run hands its cases one directory of their own). $PWD is where xschem puts the
# autosave of an untitled buffer, so a registered suite that edits that buffer
# with the autosave on and exits leaves `untitled~.sch` THERE: in the tree, where
# the batch's gate found it, written by suites that had been registered for
# months and by one registered that day. Each suite found doing it carries the
# guard now and is in the list at the head of this file (row S1). What keeps the
# NEXT registered suite from doing it is this section:
#   G0  this suite is the LAST entry of `hcases` and of `dcases`, so it runs
#       after every other case of its arm
#   G1  started by that driver, it finds no autosave file in the startup
#       directory. The directory is one for all the cases of an arm, so a file
#       there was left by a case of this run's arm (or stood there before the
#       run: the message says what to do in both cases).
# G1 reads the directory at the HEAD of this suite's own work, before any child
# of it runs. It names the file and not the writer: one suite's `xschem clear
# force` removes the file the suite before it left, so what stands there at the
# end is what a `git status --ignored` after the run would show, and finding
# the writer is a run of the list one case at a time with a look after each
# (doc/claude/left_1915_batch/receipts/D2-fix.md keeps the runner and its list).
# NOT started by the regression driver (run_suites.sh, full_audit.sh and
# gated_xschem.sh hand every run a private, empty $PWD; a bare hand run stands
# wherever the caller stood) the row would say nothing or blame the caller, and
# a `skip:` line says so. The driver is told by its shape: a test home armed and
# the working directory tests/.
# LIMITS, declared: an autosave beside a NAMED sheet of the tree is section F's,
# not seen here; and a second regression run live in the same tree shares
# tests/ with this one, so a file its case has not removed yet can show here
# (the driver prints `another regression run is live in this tree`).
proc g_list {txt key} {
  set i [string first "set $key \[list" $txt]
  if {$i < 0} { return {} }
  set out {}
  foreach line [split [string range $txt $i end] \n] {
    foreach {m n} [regexp -all -inline {"([^"]*)"} $line] { lappend out $n }
    if {![string match {*\\} [string trimright $line]]} break
  }
  return $out
}
set fd [open [file join $repo tests run_regression.tcl] r] ; set g_txt [read $fd] ; close $fd
set g_last {}
foreach key {hcases dcases} { lappend g_last [lindex [g_list $g_txt $key] end] }
check "G0 this suite is the last entry of hcases and of dcases in tests/run_regression.tcl" \
  [expr {$g_last eq {headless/test_no_untitled_litter headless/test_no_untitled_litter}}] \
  "(the last entries are: $g_last -- row G1 looks at what the cases BEFORE this one left)"
if {[__scratch_home_armed] && [file normalize $::launch_cwd] eq [file join $repo tests]} {
  check "G1 no registered case of this arm left an autosave file in the startup directory" \
    [expr {$::g_startup_left eq {}}] \
    "(startup directory [test_startup_dir] holds: {$::g_startup_left} -- a case of this arm that ran before this one edited its untitled buffer with the autosave on and exited. Find it by starting the list one case at a time as the driver does, with a look after each; the cure is `set ::autosave_backup 0` at the head of that suite and its name in the list `guarded` here. A file that stood there before the run is removed by hand)"
} else {
  puts "skip: G1 no registered case left an autosave file in the startup directory -- not started by tests/run_regression.tcl (startup directory [test_startup_dir]); the row is about the cases that ran before this one in that driver's arm"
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
