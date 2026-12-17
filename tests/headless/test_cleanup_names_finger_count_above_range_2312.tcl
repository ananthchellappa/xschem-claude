# test_cleanup_names_finger_count_above_range_2312.tcl -- issue 2312
# (doc/claude/issues/2312-*.md):
#
#   THE CLEANUP UTILITY NAMES A FINGER COUNT ABOVE THE RANGE AND CHANGES NOTHING OF THAT DEVICE.
#   `sky130_geometry_cleanup.py` brought a transistor's finger count that is more than fits
#   (each finger at the least width, the whole width at the most) down to the most that fits
#   and set the width with it, under `--apply-all`: `W=1 nf=5e3` became `W=1009.68 nf=2404`.
#   Whether the count or the width was the slip it cannot judge. The count is named for the
#   designer now, however it is written, and nothing of that device is written (as issue 2204
#   for a resistor's series count).
#
#   N2312-F*  `nf=5e3` and a plain `nf=5000`: the preview, `--apply`, `--apply-all`, the bytes
#   N2312-W*  the other spellings and devices above the range (1e30, 5000.4, +5000, the first
#             count above the range, one finger's width, the 16 V device, the width a
#             parameter, the width not written)
#   N2312-K*  what stays: a count within the range is corrected or left as before, a finger
#             below the least width is still widened, a device with no range for its count
#   N2312-S*  another finding on a device whose count is left: said, not written
#
# Needs python3; without it the rows are skips. The utility's own record of earlier runs
# goes under the suite's scratch folder (SKY130_GEOMETRY_CLEANUP_DIR); every sheet is a
# fixture of the suite's own. Seen red on the utility before the cure:
# doc/claude/left_1915_batch/receipts/R15-N-fix.md.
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
set scr [test_scratch cleanup_2312]
set TOOL [file join $repo sky130A xschem_libs sky130_fd_pr sky130_geometry_cleanup.py]
# the utility as it was before the cure, for a run that shows the rows red (the receipt)
if {[info exists ::env(S2312_TOOL)] && [file exists $::env(S2312_TOOL)]} {
  set TOOL $::env(S2312_TOOL)
  puts "note: S2312_TOOL is set: the utility under test is $TOOL, NOT the tree's sky130_geometry_cleanup.py"
}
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
# a sheet of transistors, one per {name cell model props}
proc sheet {rows} {
  set s "v {xschem version=3.4.8RC file_version=1.2}\n"
  foreach {name cell model props} $rows {
    append s "C {sky130_fd_pr/$cell} 0 0 0 0 {name=$name $props model=$model spiceprefix=X}\n"
  }
  return $s
}
# what the preview says of each device: {name {the lines under it, trimmed}}
proc said {out} {
  set r {} ; set cur {}
  foreach line [split $out \n] {
    if {[regexp {^  (M[A-Z0-9]+)\s} $line -> name]} {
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
# the sentence of a count that is left: the count as written, and what fits the width as
# written (the words of the cases below)
set FIT1    {2 fit W=1 (at least 0.42 each), more fingers need a wider device}
set FITTOP  {2404 fit W=1010 (at least 0.42 each), the widest this device can be}
set FITEACH {2404 fit at W=0.42 each (at most 1010 in all), the narrowest a finger can be}
set FIT16   {200 fit W=1000 (at least 5 each), more fingers need a wider device}
set FITANY  {2404 fit the widest device (at least 0.42 each, at most 1010 in all)}
proc named {v {clause {}}} {
  if {$clause eq {}} { set clause $::FIT1 }
  return "not corrected by this tool: nf=$v is more fingers than fit: $clause: a count above the range is left as it is, set it by hand"
}
# the instance lines of a sheet, as {name=... the size tokens}
proc sizes {f} {
  set o {}
  foreach {- nm rest} [regexp -all -inline {\{name=(M[A-Z0-9]+) ([^\n]*?) model=} [slurp $f]] { lappend o "$nm $rest" }
  return $o
}

if {[auto_execok python3] eq {}} {
  puts "skip: N2312-F1 N2312-F2 N2312-F3 N2312-W1 N2312-W2 N2312-K1 N2312-K2 N2312-K3 N2312-S1 N2312-C1 N2312-C2 -- no python3 on PATH: the utility is not run"
} else {
  # ---------------------------------------------------------------- F
  set d [file join $scr f] ; file mkdir $d
  set text [sheet {MA nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=5e3} MB nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=5000}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  check {N2312-F1 the preview of a sheet with two transistors of width 1, one with `nf=5e3` and one with a plain `nf=5000` (a width of 1 holds two fingers of 0.42): both counts are named for the designer in the same words, with the count that fits the width as written; nothing is proposed for either device (no `->` line); the run ends with 1 (something remains) and the file is as it was} \
    [list $rc [said $out] [regexp -- {->} $out] [expr {[slurp [file join $d a.sch]] eq $text}]] \
    [list 1 [list [list MA [list [named 5e3]]] [list MB [list [named 5000]]]] 0 1]
  lassign [tool $d --apply --allow-unversioned a.sch] rc1 out1
  lassign [tool $d a.sch] rc2 out2
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc3 out3
  check {N2312-F2 `--apply`, a preview again and `--apply-all` on that sheet: neither the count nor the width of either device is changed (the file is byte for byte what it was), each run names both again and ends with 1; nothing is left beside the file} \
    [list $rc1 $rc3 [said $out3] [expr {[slurp [file join $d a.sch]] eq $text}] [glob -nocomplain -directory $d *~ *.bak]] \
    [list 1 1 [list [list MA [list [named 5e3]]] [list MB [list [named 5000]]]] 1 {}]
  check {N2312-F3 the run that writes says that there is nothing to write, and does not say that it wrote the file} \
    [list [regexp {Nothing to write\.} $out3] [regexp {a\.sch.*written|wrote} $out3]] {1 0}

  # ---------------------------------------------------------------- W
  set d [file join $scr w] ; file mkdir $d
  set text [sheet {
    MA nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=1e30}
    MB nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=5000.4}
    MC nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=+5000}
    MD nfet_01v8 nfet_01v8 {W=1010 L=0.15 nf=2405}
    ME nfet_01v8_nf nfet_01v8 {W=0.42 L=0.15 nf=3000}
    MF nfet_g5v0d16v0 nfet_g5v0d16v0 {W=1000 L=0.7 nf=250}
  }]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  check {N2312-W1 the other ways a finger count above the range is written and met (1e30, 5000.4, +5000; 2405, the first count that does not fit; 3000 on the cell whose width is one finger's; 250 on the 16 V device, whose finger is at least 5 wide, so its width of 1000 holds 200): each is named with the count that fits its own width as written, nothing is proposed, and `--apply-all` changes none of the six devices} \
    [list $rc [said $out] [regexp -- {->} $out] $rc2 [expr {[slurp [file join $d a.sch]] eq $text}]] \
    [list 1 [list [list MA [list [named 1e30]]] [list MB [list [named 5000.4]]] [list MC [list [named +5000]]] [list MD [list [named 2405 $FITTOP]]] \
                  [list ME [list [named 3000 $FITEACH]]] [list MF [list [named 250 $FIT16]]]] 0 1 1]
  set d [file join $scr w2] ; file mkdir $d
  set text [sheet {MA nfet_01v8 nfet_01v8 {W=wp L=0.15 nf=5000} MB nfet_01v8 nfet_01v8 {L=0.15 nf=3000}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  set names {} ; foreach e [said $out] { lappend names [lindex $e 0] [expr {[lsearch -exact [lindex $e 1] [named [expr {[lindex $e 0] eq {MA} ? 5000 : 3000}] $FITANY]] >= 0}] }
  check {N2312-W2 the count above the range where the width is a parameter (`W=wp nf=5000`) and where no width is written (`nf=3000`): the count is named for both, nothing is proposed, `--apply-all` leaves the file as it was} \
    [list $rc $names [regexp -- {->} $out] $rc2 [expr {[slurp [file join $d a.sch]] eq $text}]] {1 {MA 1 MB 1} 0 1 1}

  # ---------------------------------------------------------------- K
  set d [file join $scr k] ; file mkdir $d
  spit [file join $d a.sch] [sheet {
    MA nfet_01v8 nfet_01v8 {W=1010 L=0.15 nf=2404}
    MB nfet_01v8 nfet_01v8 {W=10 L=0.15 nf=2.5}
    MC nfet_01v8 nfet_01v8 {W=4 L=0.15 nf=08}
    MD nfet_01v8 nfet_01v8 {W=10 L=0.15 nf=0}
    ME nfet_01v8 nfet_01v8 {W=500 L=0.15 nf=5e2}
    MF nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=5}
  }]
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  check {N2312-K1 what stays, a count WITHIN the range: 2404 fingers on a width of 1010 are left and not named (the last count that fits); a count that is no whole number is still written as one (2.5 to 3, 0 to 1, 5e2 to 500); 08 is left (eight fingers, on a width of 4); five fingers on a width of 1 are still made wide enough (W=1 to W=2.1), the count kept; `--apply-all` writes these and ends with 0; nothing is named as left} \
    [list $rc $rc2 [sizes [file join $d a.sch]] [regexp {MA\s} $out] [regexp {not corrected by this tool} $out]] \
    [list 1 0 {{MA W=1010 L=0.15 nf=2404} {MB W=10 L=0.15 nf=3} {MC W=4 L=0.15 nf=08} {MD W=10 L=0.15 nf=1} {ME W=500 L=0.15 nf=500} {MF W=2.1 L=0.15 nf=5}} 0 0]
  set d [file join $scr k2] ; file mkdir $d
  spit [file join $d a.sch] [sheet {MA nfet_01v8_esd esd_nfet_01v8 {W=20.35 L=0.165 nf=5e3}}]
  lassign [tool $d a.sch] rc out
  check {N2312-K2 a device whose table states no range for its finger count (an ESD transistor: its width is one of a list): `nf=5e3` is proposed as 5000, the count the simulator reads, as before, and nothing is named as left} \
    [list $rc [regexp {nf=5e3\s+->\s+nf=5000} $out] [regexp {not corrected by this tool} $out]] {1 1 0}
  set d [file join $scr k3] ; file mkdir $d
  spit [file join $d a.sch] [sheet {MA nfet_01v8 nfet_01v8 {W=2000 L=0.15 nf=4}}]
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  check {N2312-K3 a width above the most the whole width may be, with a count that fits (`W=2000 nf=4`): the width is still brought down to 1010 (previewed, then written), as before} \
    [list $rc [regexp {W=2000\s+->\s+W=1010} $out] $rc2 [sizes [file join $d a.sch]]] {1 1 0 {{MA W=1010 L=0.15 nf=4}}}

  # ---------------------------------------------------------------- S
  set d [file join $scr s] ; file mkdir $d
  set text [sheet {MA nfet_01v8 nfet_01v8 {W=1 L=0.1 nf=5000} MB nfet_01v8 nfet_01v8 {W=1 L=0.1 nf=1}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  set ma {} ; foreach e [said $out] { if {[lindex $e 0] eq {MA}} { set ma [lindex $e 1] } }
  check {N2312-S1 a device with a finger count above the range AND a length below the least (`L=0.1 nf=5000`), beside a device with that length alone: of the first NOTHING is written, its count is named and its length is said with it as not corrected; the second device's length is still corrected (L=0.1 to L=0.15) by `--apply-all`; the run ends with 1} \
    [list $rc $ma $rc2 [sizes [file join $d a.sch]]] \
    [list 1 [list [named 5000] {not corrected by this tool: L=0.1 is below the minimum 0.15: not corrected on a device whose count (nf) is left as it is, correct it by hand}] 1 {{MA W=1 L=0.1 nf=5000} {MB W=1 L=0.15 nf=1}}]
}

  # ---------------------------------------------------------------- C
  # the designer does what the sentence says: the count it names is written in place of
  # the one above the range, by hand, and the utility is asked again
  set d [file join $scr c] ; file mkdir $d
  set text [sheet {
    MA nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=5000}
    MB nfet_g5v0d16v0 nfet_g5v0d16v0 {W=1000 L=0.7 nf=250}
    MC nfet_01v8_nf nfet_01v8 {W=0.42 L=0.15 nf=3000}
    MD nfet_01v8 nfet_01v8 {W=wp L=0.15 nf=5000}
    ME nfet_01v8 nfet_01v8 {W=1010 L=0.15 nf=2405}
    MF nfet_01v8_nf nfet_01v8 {W=2 L=0.15 nf=3000}
  }]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  set fits {}
  foreach e [said $out] {
    lassign $e name lines
    set n {}
    foreach l $lines { if {[regexp {: ([0-9]+) fit } $l -> n] || [regexp {allows ([0-9]+)} $l -> n]} break }
    lappend fits $name $n
    if {$n ne {}} { regsub "(name=$name \[^\n\]* nf=)\[0-9\]+" $text "\\1$n" text }
  }
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc2 out2
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc3 out3
  check {N2312-C1 the designer does what the sentence says. Six devices with more fingers than fit (a width of 1; the 16 V device with a width of 1000; the cell whose width is one finger's, at 0.42 and at 2; a width that is a parameter; the widest device): each sentence names the count that fits the device's width AS WRITTEN (2; 200; 2404 and 505; where the width cannot be read, the most the widest device holds; 2404). Each count set by hand to the one its sentence names: the next preview proposes nothing and names nothing, and `--apply-all` writes nothing (the file is what the hand left); no width is rewritten for a count the utility named} \
    [list $rc $fits $rc2 [regexp -all -- {->} $out2] [regexp {not corrected by this tool} $out2] $rc3 [expr {[slurp [file join $d a.sch]] eq $text}]] \
    [list 1 {MA 2 MB 200 MC 2404 MD 2404 ME 2404 MF 505} 0 0 0 0 1]
  set d [file join $scr c2] ; file mkdir $d
  set text [sheet {MA nfet_01v8 nfet_01v8 {W=0.3 L=0.15 nf=5000} MB nfet_01v8 nfet_01v8 {W=2000 L=0.15 nf=5000}}]
  spit [file join $d a.sch] $text
  lassign [tool $d a.sch] rc out
  lassign [tool $d --apply-all --allow-unversioned a.sch] rc2 out2
  set c2 {} ; foreach e [said $out] { lappend c2 [lindex $e 0] [regexp {[0-9]+ fit } [join [lindex $e 1]]] [regexp {W=\S+ is itself out of its range \(0\.42 to 1010\)} [join [lindex $e 1]]] }
  check {N2312-C2 where the width as written is itself out of its range (`W=0.3`, below one finger's; `W=2000`, above the most): the sentence names NO count (any count would be answered by a rewrite of the width); it says that the width is out of its range, with the range; nothing is proposed and `--apply-all` leaves the file as it was} \
    [list $rc $c2 [regexp -- {->} $out] $rc2 [expr {[slurp [file join $d a.sch]] eq $text}]] {1 {MA 0 1 MB 0 1} 0 1 1}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
