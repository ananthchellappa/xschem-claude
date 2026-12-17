# test_cleanup_names_count_above_ceiling_2204.tcl -- issue 2204 (doc/claude/issues/2204-*.md):
#
#   THE CLEANUP UTILITY NAMES A COUNT ABOVE THE CEILING AND CHANGES NOTHING OF IT.
#   `sky130_geometry_cleanup.py` wrote 1000 for `ns=5e3` (a count it rewrote anyway, because
#   it is not the plain whole number the netlister reads) and left a plain `ns=5000` without
#   a word: two answers for one count. Both are named for the designer now, and neither is
#   changed: a utility that rewrites design files does not bring a device's count down on
#   its own.
#
#   N*  `ns=5e3` and `ns=5000`: the preview, `--apply` and `--apply-all`, the file's bytes
#   W*  the other spellings above the ceiling (1e30, 1001.5, +5000)
#   K*  what stays: a count within the range that is not plain is corrected as before, a
#       plain count within the range is not named, a count with no ceiling in the table is
#       not named; and what issue 2312 made of another finding on a device whose count is
#       left: nothing of that device is written, for a plain count above the ceiling and
#       for one that is no plain whole number alike
#   P*  every arm: which utility is under test, and that a run on another file says so
#
# Needs python3; without it the rows are skips. The utility's own record of earlier runs
# goes under the suite's scratch folder (SKY130_GEOMETRY_CLEANUP_DIR). Seen red on the
# utility before the cure: doc/claude/left_1915_batch/receipts/R12-XA-fix.md.
set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set scr [test_scratch cleanup_2204]
set TREE_TOOL [file join $repo sky130A xschem_libs sky130_fd_pr sky130_geometry_cleanup.py]
# The utility under test: the tree's, or the file the knob S2204_TOOL names (the utility as
# it was before a cure, for a run that shows the rows red). The knob never works silently:
# the choice comes with the line the run prints. Answers {the file, the line or nothing}.
proc tool_choice {tree knob} {
  if {$knob ne {} && [file exists $knob]} {
    return [list $knob "note: S2204_TOOL is set: the utility under test is $knob, NOT the tree's sky130_geometry_cleanup.py"]
  }
  return [list $tree {}]
}
lassign [tool_choice $TREE_TOOL [expr {[info exists ::env(S2204_TOOL)] ? $::env(S2204_TOOL) : {}}]] TOOL knob_line
if {$knob_line ne {}} { puts $knob_line }
proc slurp {f} { set fd [open $f r] ; fconfigure $fd -translation binary ; set s [read $fd] ; close $fd ; return $s }
proc spit {f s} { set fd [open $f w] ; fconfigure $fd -translation binary ; puts -nonewline $fd $s ; close $fd }
set ::env(SKY130_GEOMETRY_CLEANUP_DIR) [file join $scr state]
# run it in <dir>; answers {exit status, output}
proc tool {dir args} {
  global TOOL
  set old [pwd]
  cd $dir
  set rc [catch {exec python3 $TOOL {*}$args 2>@1} out opts]
  cd $old
  if {$rc} {
    set ec [dict get $opts -errorcode]
    set rc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : -1}]
  }
  return [list $rc $out]
}
# a sheet of resistors, one per {name props}
proc sheet {pairs} {
  set s "v {xschem version=3.4.8RC file_version=1.2}\n"
  foreach {name props} $pairs {
    append s "C {sky130_fd_pr/res_generic_po} 0 0 0 0 {name=$name $props model=res_generic_po spiceprefix=X}\n"
  }
  return $s
}
# what the preview says of each device: {name {the lines under it, trimmed}}
proc said {out} {
  set r {} ; set cur {}
  foreach line [split $out \n] {
    if {[regexp {^  (R[A-Z0-9]+)\s} $line -> name]} {
      if {[llength $cur]} { lappend r $cur }
      set cur [list $name {}]
      if {[regexp {\s(\S+=.*\s->\s.*)$} $line -> edit]} { lset cur 1 [list [regsub -all {\s+} [string trim $edit] { }]] }
    } elseif {[llength $cur] && [regexp {^\s{6,}(\S.*)$} $line -> t]} {
      lset cur 1 [concat [lindex $cur 1] [list [string trim $t]]]
    } elseif {[string trim $line] eq {}} {
      if {[llength $cur]} { lappend r $cur } ; set cur {}
    }
  }
  if {[llength $cur]} { lappend r $cur }
  return $r
}
proc named {v} { return "not corrected by this tool: ns=$v must be a whole number from 1 to 1000: a count above the range is left as it is, set it by hand" }

# ---------------------------------------------------------------- P (every arm)
set other [file normalize [info script]]
check {P1 the utility under test is the tree's own unless the knob S2204_TOOL names a file that exists, and a run on another file says so: with no knob, and with a knob that names no file, the choice is the tree's utility and no line; with a knob that names a file, the choice is that file and a `note:` line that names the knob and the file; this run printed its line exactly when it tests another file} \
  [list [tool_choice $TREE_TOOL {}] [tool_choice $TREE_TOOL [file join $scr no_such_file.py]] \
        [lindex [tool_choice $TREE_TOOL $other] 0] [string match "note: S2204_TOOL is set: *$other*" [lindex [tool_choice $TREE_TOOL $other] 1]] \
        [expr {($TOOL eq $TREE_TOOL) == ($knob_line eq {})}]] \
  [list [list $TREE_TOOL {}] [list $TREE_TOOL {}] $other 1 1]

if {[auto_execok python3] eq {}} {
  puts "skip: N1 N2 N3 W1 K1 K2 K3 K4 -- no python3 on PATH: the utility is not run"
} else {
  # ---------------------------------------------------------------- N
  set d [file join $scr n] ; file mkdir $d
  set text [sheet {RA {W=1 L=2 ns=5e3} RB {W=1 L=2 ns=5000}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  check {N1 the preview of a sheet that holds `ns=5e3` and a plain `ns=5000`: both are named for the designer in the same words, with the range; nothing is proposed for either; the run ends with 1 (something remains) and the file is as it was} \
    [list $rc [said $out] [regexp -- {->} $out] [expr {[slurp [file join $d a.sch]] eq $text}]] \
    [list 1 [list [list RA [list [named 5e3]]] [list RB [list [named 5000]]]] 0 1]
  lassign [tool $d --apply --allow-unversioned a.sch] rc1 out1
  lassign [tool $d a.sch] rc2 out2
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc3 out3
  check {N2 `--apply`, a preview again and `--apply-all`: neither count is changed (the file is byte for byte what it was), each run names both again and ends with 1} \
    [list $rc1 $rc3 [said $out3] [expr {[slurp [file join $d a.sch]] eq $text}] [glob -nocomplain -directory $d *~ *.bak]] \
    [list 1 1 [list [list RA [list [named 5e3]]] [list RB [list [named 5000]]]] 1 {}]
  check {N3 the run that writes says that there is nothing to write, and makes no copy of a file it does not change} \
    [list [regexp {Nothing to write\.} $out3] [regexp {WRITING corrections} $out3] [regexp {a\.sch.*written|wrote} $out3]] {1 1 0}

  # ---------------------------------------------------------------- W
  set d [file join $scr w] ; file mkdir $d
  set text [sheet {RA {W=1 L=2 ns=1e30} RB {W=1 L=2 ns=1001.5} RC {W=1 L=2 ns=+5000} RD {W=1 L=2 ns=1001}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  check {W1 the other ways a count above the ceiling is written (1e30, 1001.5, +5000, a plain 1001): each is named in the same words and none is changed by `--apply-all`} \
    [list $rc [said $out] $rc2 [expr {[slurp [file join $d a.sch]] eq $text}]] \
    [list 1 [list [list RA [list [named 1e30]]] [list RB [list [named 1001.5]]] [list RC [list [named +5000]]] [list RD [list [named 1001]]]] 1 1]

  # ---------------------------------------------------------------- K
  set d [file join $scr k] ; file mkdir $d
  set text [sheet {RA {W=1 L=2 ns=5e2} RB {W=1 L=2 ns=01} RC {W=1 L=2 ns=1000} RD {W=1 L=2 ns=7} RE {W=1 L=2 ns=0} RF {W=1 L=2 ns=999.6}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  set written {}
  foreach {- nm v} [regexp -all -inline {name=(R[A-F]) W=1 L=2 ns=(\S+)} [slurp [file join $d a.sch]]] { lappend written $nm=$v }
  check {K1 a count WITHIN the range that is not the plain whole number the netlister reads is corrected as before (5e2 to 500, 01 to 1, 0 to 1, 999.6 to 1000); a plain 1000 and a plain 7 are left and not named} \
    [list $rc2 $written [regexp {R[CD]\s} $out] [regexp {not corrected by this tool} $out]] \
    [list 0 {RA=500 RB=1 RC=1000 RD=7 RE=1 RF=1000} 0 0]
  set d [file join $scr k2] ; file mkdir $d
  spit [file join $d a.sch] [sheet {RA {W=0.2 L=2 ns=5000} RB {W=0.2 L=2 ns=7}}]
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  regexp {name=RA (W=\S+) L=2 (ns=\S+)} [slurp [file join $d a.sch]] -> w ns
  regexp {name=RB (W=\S+) L=2} [slurp [file join $d a.sch]] -> wb
  set ra {} ; foreach e [said $out] { if {[lindex $e 0] eq {RA}} { set ra [lindex $e 1] } }
  # issue 2312 made it one rule for every count that is left: NOTHING of that device is
  # written (before it, this row held the width of such a device corrected)
  check {K2 a device with a width below the process's and `ns=5000`, beside a device with that width alone: of the first NOTHING is written: the count is named and left, and the width is said with it as not corrected, to be corrected by hand; the second device's width is still corrected (previewed, then written); the run ends with 1} \
    [list $rc [regexp -all {W=0\.2\s+->\s+W=0\.33} $out] [lindex $ra 0] [regexp {^not corrected by this tool: W=0\.2 .*: not corrected on a device whose count \(ns\) is left as it is, correct it by hand$} [lindex $ra 1]] [llength $ra] $rc2 $w $ns $wb] \
    [list 1 1 [named 5000] 1 2 1 W=0.2 ns=5000 W=0.33]
  # the same for a count above the ceiling that is NO plain whole number (another arm of the
  # utility): nothing of that device is written, its length is said as not corrected
  set d [file join $scr k4] ; file mkdir $d
  set text [sheet {RA {W=1 L=0.2 ns=1e9} RB {W=1 L=0.2 ns=7}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  regexp {name=RA W=1 (L=\S+) (ns=\S+)} [slurp [file join $d a.sch]] -> la ns
  regexp {name=RB W=1 (L=\S+)} [slurp [file join $d a.sch]] -> lb
  set ra {} ; foreach e [said $out] { if {[lindex $e 0] eq {RA}} { set ra [lindex $e 1] } }
  check {K4 a device with a length below the least and `ns=1e9` (a count above the ceiling that is no plain whole number), beside a device with that length alone: of the first NOTHING is written: the count is named and left, and the length is said with it as not corrected, to be corrected by hand; the second device's length is still corrected (previewed, then written); the run ends with 1} \
    [list $rc [regexp -all {L=0\.2\s+->\s+L=1\.65} $out] $ra [llength $ra] $rc2 $la $ns $lb] \
    [list 1 1 [list [named 1e9] {not corrected by this tool: L=0.2 is below the minimum 1.65: not corrected on a device whose count (ns) is left as it is, correct it by hand}] 2 1 L=0.2 ns=1e9 L=1.65]
  # a count rule that states no ceiling: a table of the row's own
  set lim [file join $scr k3.txt]
  set tfd [open [file join $repo sky130A xschem_libs sky130_fd_pr sky130_geometry_limits.txt] r] ; set table [read $tfd] ; close $tfd
  regsub -all -line {^(res_\*\s+ns\s+count\s+1)\s+1000\M} $table {\1 -} table2
  spit $lim $table2
  set d [file join $scr k3] ; file mkdir $d
  set text [sheet {RA {W=1 L=2 ns=5000} RB {W=1 L=2 ns=5e3}}]
  spit [file join $d a.sch] $text
  lassign [tool $d --limits $lim a.sch] rc out
  check {K3 a count rule that states no ceiling (a table of the row's own): a plain 5000 is not named, and 5e3 is proposed as 5000, the same count as the netlister reads it, as before} \
    [list [expr {$table2 ne $table}] $rc [regexp {RA\s} $out] [regexp {ns=5e3\s+->\s+ns=5000} $out] [regexp {not corrected by this tool} $out]] {1 1 0 1 0}
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
