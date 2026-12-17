# tests/headless/test_sky130_geometry_cleanup.tcl -- sky130_geometry_cleanup.py, the utility
# that corrects the sizes already in .sch files (issue 1788). It lives beside the limits
# table it reads: sky130A/xschem_libs/sky130_fd_pr/.
#
# The utility rewrites a user's schematics, so most of what is held here is what it must
# NOT do:
#   GC0  the fixture's own check
#   GC1  the first run on an account changes nothing, with every permission given; it says
#        so, explains the preview, and says how revision control holds the file
#   GC2  a file under no revision control is not changed unless that is asked for
#   GC3  --apply writes the corrections that keep each device's value and no other; every
#        other byte of the file is as it was, its mode too; the file as it was is copied
#   GC4  --apply writes only what a preview has shown: with no preview, after the file
#        changed, and after a preview of another file, it refuses
#   GC5  --apply-all writes the corrections that change the circuit too; what the utility
#        does not correct is left exactly as written and still reported; every write has
#        a copy of its own
#   GC6  a second apply finds nothing to write; a file with nothing wrong exits 0
#   GC7  under git: a file is changed only when it is exactly what the last commit holds;
#        one with uncommitted changes (also hidden by an index flag) and one git does not
#        hold (also one whose name is a pattern) only when asked, each by its own option
#   GC7b with no git program a file is held as one under no revision control
#   GC8  the utility and xschem judge by one rule: for instances of every kind of rule its
#        corrections and its reasons are those of devlim::corrections
#   GC8c a count above the table's ceiling is named and not changed, however it is written
#        (issues 2153, 2204)
#   GC9  a path that is not there, a table that is not there, no path at all: exit 2 with
#        the reason, nothing written
#   GC10 what a file may look like: CRLF line ends, no last newline, an empty file, a
#        brace that never closes
#   GC11 a write-protected file is not changed
#   GC12 --models: another library is read; a folder with no library says nothing
#   GC13 a record of earlier runs that is not this utility's counts as none
#   GC14 the utility's own folder inside the scanned tree is passed over
#   GC15 with nothing said, the record of earlier runs is ~/.sky130_geometry_cleanup
#   GC16 the three checks before a file is replaced, each made to fail: the file changed
#        on disk during the run, the copy of it is not the file, the corrected text does
#        not pass the utility's own check; and two runs in one second get two folders
#        for their copies
#   GC17 records in shapes xschem itself never writes are read as xschem's loader reads
#        them (the same instances, by a load of the same file in this xschem)
#
# Needs python3 (and git for GC7); without them the rows are skips.
# Run: tests/headless/run_suites.sh --nogui test_sky130_geometry_cleanup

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
set scr [test_scratch sky130_cleanup]
set TOOL [file join $repo sky130A xschem_libs sky130_fd_pr sky130_geometry_cleanup.py]
if {[catch {uplevel #0 [list source [file join $repo sky130A/sky130_procs.tcl]]} e]} {
  puts "note: sourcing sky130_procs.tcl: $e"
}
proc slurp {f} { set fd [open $f r] ; fconfigure $fd -translation binary ; set s [read $fd] ; close $fd ; return $s }
proc spit {f s} { set fd [open $f w] ; fconfigure $fd -translation binary ; puts -nonewline $fd $s ; close $fd }

# the utility's own record of earlier runs goes under the scratch, never under a HOME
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
proc has {out args} {
  set r {}
  foreach pat $args { lappend r [expr {[string first $pat $out] >= 0}] }
  return $r
}
proc count {hay needle} {
  set n 0 ; set i 0
  while {[set i [string first $needle $hay $i]] >= 0} { incr n ; incr i }
  return $n
}

# The fixture. Corrections that keep the device's value: R3; C1; C2 and C4, which carry no
# MF, so one is added; M7; R10 and C4, whose sizes are written in quotes, as generated
# sheets write them; R13, indented and with blanks beside its `=`. Corrections that change
# the circuit: M4, R5, M8 (a device that comes in three sizes), R14 (a resistor whose
# length cannot follow its width), M12 (a number in quotes
# with blanks around it, which stay). For the designer: R11 (W written twice), C3 (MF a
# parameter), M9 (a model the library does not have), M13 (W written with an escape), M11
# (more fingers than fit: a finger count above the range is named and left, issue 2312). Not
# checked: R9 (a parameter), M14 (an expression), M10 (a model that is a parameter).
# Fine: M5, and R12, another
# library's cell of the same name. Not instances of the sheet: the note T, and the C
# record inside the embedded symbol block.
set ORIG [string trimleft {
v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {a note that holds a line like an instance:
C \{sky130_fd_pr/res_high_po\} 0 0 0 0 \{name=RX W=1 L=2\}} 10 10 0 0 0.3 0.3 {}
N 0 0 100 0 {lab=x}
C {sky130_fd_pr/res_high_po} 0 0 0 0 {name=R3 W=1 L=23.5 model=res_high_po spiceprefix=X mult=1 ns=1}
C {sky130_fd_pr/res_high_po.sym} 100 0 0 0 {name=R9
W=wpar
L=10
model=res_high_po
spiceprefix=X
mult=1}
C {sky130_fd_pr/cap_mim_m3_1} 200 0 0 0 {name=C1 model=cap_mim_m3_1 W=31.6 L=31.6 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1} 300 0 0 0 {name=C2 model=cap_mim_m3_1 W=50 L=60 spiceprefix=X}
C {sky130_fd_pr/nfet_01v8} 400 0 0 0 {name=M4 W=1.2 L=0.15 nf=4 mult=1 ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" model=nfet_01v8 spiceprefix=X}
C {sky130_fd_pr/nfet_01v8_nf} 450 0 0 0 {name=M5 W=0.5 L=0.15 nf=2 mult=1 model=nfet_01v8 spiceprefix=X}
C {sky130_fd_pr/res_iso_pw} 600 0 0 0 {name=R5 W=2.65 L=2.65 model=res_iso_pw spiceprefix=X mult=1 ns=1}
C {sky130_fd_pr/nfet_20v0} 700 0 0 0 {name=M7 W=40 L=1 mult=1 model=nfet_20v0 spiceprefix=X}
C {sky130_fd_pr/nfet_01v8_esd} 800 0 0 0 {name=M8 W=10 L=0.3 nf=1 mult=1 model=esd_nfet_01v8 spiceprefix=X}
C {sky130_fd_pr/res_high_po} 900 0 0 0 {name=R10 W="1" L=5 model=res_high_po spiceprefix=X mult=1 ns=1}
C {sky130_fd_pr/res_high_po} 950 0 0 0 {name=R11 W=1 W=2 L=5 model=res_high_po spiceprefix=X mult=1 ns=1}
C {otherlib/res_high_po} 1000 0 0 0 {name=R12 W=1 L=5 model=res_high_po}
C {sky130_fd_pr/cap_mim_m3_1} 1100 0 0 0 {name=C3 model=cap_mim_m3_1 W=45 L=15 MF=mpar spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1} 1200 0 0 0 {name=C4 model=cap_mim_m3_1 W="50" L="60" spiceprefix=X}
   C {sky130_fd_pr/res_high_po} 1300 0 0 0 {name=R13 W = 1 L= 10 model=res_high_po spiceprefix=X mult=1 ns=1}
C {sky130_fd_pr/res_high_po} 1400 0 0 0 {name=R14 W=1 L=0.6 model=res_high_po spiceprefix=X mult=1 ns=1}
C {sky130_fd_pr/nfet_01v8} 1500 0 0 0 {name=M9 W=1 L=0.15 nf=1 mult=1 model=nfet_01v9 spiceprefix=X}
C {sky130_fd_pr/nfet_01v8} 1600 0 0 0 {name=M10 W=1 L=0.15 nf=1 mult=1 model=@modeln spiceprefix=X}
C {sky130_fd_pr/nfet_g5v0d16v0} 1700 0 0 0 {name=M11 W=1000 L=0.7 nf=250 mult=1 model=nfet_g5v0d16v0 spiceprefix=X}
C {sky130_fd_pr/nfet_01v8} 1800 0 0 0 {name=M12 W=" 0.3 " L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
C {sky130_fd_pr/nfet_01v8} 1900 0 0 0 {name=M13 W=0\\.3 L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
C {sky130_fd_pr/nfet_01v8} 2000 0 0 0 {name=M14 W='wn*2' L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
C {devices/lab_pin} 0 0 0 0 {name=l1 lab=VDD embed=true}
[
v {xschem version=3.4.5 file_version=1.2}
K {type=label}
C {sky130_fd_pr/res_high_po} 0 0 0 0 {name=RE W=1 L=2 model=res_high_po}
]
} \n]
# the corrections, as the fragments of a line they replace
set KEEP {
  {name=R3 W=1 L=23.5}                       {name=R3 W=0.69 L=16.215}
  {W=31.6 L=31.6 MF=1}                       {W=15.8 L=15.8 MF=4}
  {name=C2 model=cap_mim_m3_1 W=50 L=60 spiceprefix=X}  {name=C2 model=cap_mim_m3_1 W=25 L=30 MF=4 spiceprefix=X}
  {name=M7 W=40 L=1 }                        {name=M7 W=40 L=0.5 }
  {name=R10 W="1" L=5}                       {name=R10 W="0.69" L=3.45}
  {W="50" L="60" spiceprefix=X}              {W="25" L="30" MF=4 spiceprefix=X}
  {name=R13 W = 1 L= 10}                     {name=R13 W = 0.69 L= 6.9}
}
set ALTER {
  {name=M4 W=1.2 }                           {name=M4 W=1.68 }
  {name=R5 W=2.65 L=2.65}                    {name=R5 W=2.65 L=26.5}
  {name=M8 W=10 L=0.3 }                      {name=M8 W=20.35 L=0.165 }
  {name=R14 W=1 L=0.6}                       {name=R14 W=0.69 L=0.6}
  {name=M12 W=" 0.3 " }                      {name=M12 W=" 0.42 " }
}
set AFTER_KEEP [string map $KEEP $ORIG]
set AFTER_ALL  [string map $ALTER $AFTER_KEEP]
set once {}
foreach {a b} [concat $KEEP $ALTER] { lappend once [count $ORIG $a] }
check {GC0 the fixture: each fragment a correction replaces is in it exactly once} $once {1 1 1 1 1 1 1 1 1 1 1 1}

if {[auto_execok python3] eq {}} {
  puts "skip: GC1, GC2, GC3, GC4, GC5, GC6, GC7, GC7b, GC8, GC9, GC10, GC11, GC12, GC13, GC14, GC15, GC16, GC17 -- no python3 on PATH: the utility is not run"
} else {
  set w [file join $scr work]
  file mkdir [file join $w lib a schematic]
  set F [file join $w lib a schematic a.sch]
  spit $F $ORIG
  file attributes $F -permissions 0640
  set mode0 [file attributes $F -permissions]
  set held {NOT under revision control|revision control NOT CHECKED}

  # ---------------------------------------------------------------- GC1
  lassign [tool $w --apply-all --allow-unversioned --allow-uncommitted lib] rc out
  check {GC1 the first run, asked to write everything and allowed everything: nothing is changed; it says so, explains the preview, shows the corrections and how revision control holds the file; exit 1} \
    [list $rc [expr {[slurp $F] eq $ORIG}] [regexp $held $out] \
          [has $out {FIRST RUN ON THIS ACCOUNT: nothing is changed this time} {preview, nothing is changed} \
                    {It previews.} \
                    {W=1 L=23.5  ->  W=0.69 L=16.215} {keeps L/W: 23.5 squares, was 23.5} \
                    {W=31.6 L=31.6 MF=1  ->  W=15.8 L=15.8 MF=4} {keeps the plate area: 998.56 um2} \
                    {W=1.2  ->  W=1.68} {CHANGES THE CIRCUIT} \
                    {W=10 L=0.3  ->  W=20.35 L=0.165} \
                    {Nothing was changed: this was the first run}] \
          [file exists [file join $scr state state.json]] [llength [glob -nocomplain -directory [file join $scr state] backups]]] \
    {1 1 1 {1 1 1 1 1 1 1 1 1 1 1} 1 0}

  # ---------------------------------------------------------------- GC2
  lassign [tool $w --apply lib] rc out
  check {GC2 the second run, --apply, on a file under no revision control: not changed, with the reason and the way to lift it; no first-run text} \
    [list $rc [expr {[slurp $F] eq $ORIG}] [regexp {NOT CHANGED: (it is not under revision control|no git program was found)} $out] \
          [has $out {--allow-unversioned} {FIRST RUN}]] \
    {1 1 1 {1 0}}

  # ---------------------------------------------------------------- GC3
  lassign [tool $w --apply --allow-unversioned lib] rc out
  proc backups {} { return [lsort [glob -nocomplain -directory [file join $::scr state backups] -types d *]] }
  proc copy_in {dir f} { return [file join $dir {*}[lrange [file split [file normalize $f]] 1 end]] }
  set copy [expr {[llength [backups]] == 1 ? [copy_in [lindex [backups] 0] $F] : {}}]
  check {GC3 --apply writes the corrections that keep each device's value and nothing else: the file is the original but for those seven (a quoted value still in its quotes, MF added after a quoted L, blanks beside an = kept), its mode as it was; the original is kept as a copy; exit 1 for what remains} \
    [list $rc [expr {[slurp $F] eq $AFTER_KEEP}] [has $out {CHANGED (7 instances)} {were not written}] \
          [expr {[file attributes $F -permissions] eq $mode0}] \
          [llength [backups]] [expr {$copy ne {} && [file exists $copy] && [slurp $copy] eq $ORIG}]] \
    {1 1 {1 1} 1 1 1}

  # ---------------------------------------------------------------- GC4
  set F2 [file join $w lib a schematic b.sch]
  spit $F2 "v {xschem version=3.4.8RC file_version=1.2}\nC {sky130_fd_pr/res_high_po} 0 0 0 0 {name=R1 W=1 L=10 model=res_high_po spiceprefix=X mult=1 ns=1}\n"
  set B_ORIG [slurp $F2]
  # (a) no preview of the file as it now is
  lassign [tool $w --apply-all --allow-unversioned $F] rc out
  set a [list $rc [expr {[slurp $F] eq $AFTER_KEEP}] [has $out {these corrections have not been previewed}]]
  # (b) the file changes after the preview: one byte, in a place no correction touches
  tool $w $F
  spit $F [string map {{lab=x} {lab=y}} $AFTER_KEEP]
  lassign [tool $w --apply-all --allow-unversioned $F] rc out
  lappend a $rc [expr {[slurp $F] eq [string map {{lab=x} {lab=y}} $AFTER_KEEP]}] [has $out {these corrections have not been previewed}]
  # (c) another file was previewed, and this one, as it now is, never
  spit $F [string map {{lab=x} {lab=w}} $AFTER_KEEP]
  tool $w $F2
  lassign [tool $w --apply-all --allow-unversioned $F] rc out
  lappend a $rc [expr {[slurp $F] eq [string map {{lab=x} {lab=w}} $AFTER_KEEP]}] [has $out {these corrections have not been previewed}]
  spit $F $AFTER_KEEP
  check {GC4 --apply-all with no preview of the file as it now is, after the file changed behind a preview, and after a preview of another file: refused each time, the file left as it is} \
    $a {1 1 1 1 1 1 1 1 1}

  # ---------------------------------------------------------------- GC5
  tool $w $F
  lassign [tool $w --apply-all --allow-unversioned $F] rc out
  lassign [tool $w --list-unchecked $F] rc2 out2
  set second [expr {[llength [backups]] == 2 ? [copy_in [lindex [backups] 1] $F] : {}}]
  check {GC5 after a preview --apply-all writes the five corrections that change the circuit (a quoted number keeps the blanks around it); what is for the designer is as written and still named, with what is wrong: more fingers than fit (the count is left, issue 2312), a token written twice, a plate whose MF is a parameter, a model the library lacks, a number written with an escape; a parameter and an expression are counted and named on request; the second write has a copy of its own, of the file as it was before it} \
    [list $rc [expr {[slurp $F] eq $AFTER_ALL}] [has $out {CHANGED (5 instances)}] $rc2 \
          [has $out2 {nf=250 is more fingers than fit: 200 fit W=1000 (at least 5 each), more fingers need a wider device: a count above the range is left as it is, set it by hand} \
                     {W=1 is not one of 0.35, 0.69, 1.41, 2.85, 5.73; W is written 2 times on this instance: correct it by hand} \
                     {W=45 is above the maximum 30, and MF=mpar is not a plain whole number: make the array by hand} \
                     {the model library has no model of this name} \
                     {W=0.3 is below the minimum 0.42; W is written with an escape in the file: correct it by hand} \
                     {not checked: W=wpar is not a plain number} {not checked: W='wn*2' is not a plain number} \
                     {5 findings this tool does not correct} {2 sizes not checked} \
                     {CHANGES THE CIRCUIT} {keeps} {modeln}] \
          [llength [backups]] [expr {$copy ne {} && [slurp $copy] eq $ORIG}] \
          [expr {$second ne {} && [file exists $second] && [slurp $second] eq $AFTER_KEEP}]] \
    {1 1 1 1 {1 1 1 1 1 1 1 1 1 0 0 0} 2 1 1}

  # ---------------------------------------------------------------- GC6
  lassign [tool $w $F2] rc out
  lassign [tool $w --apply --allow-unversioned $F2] rc1 out1
  set b1 [slurp $F2]
  lassign [tool $w --apply --allow-unversioned $F2] rc2 out2
  check {GC6 a file whose one finding is written exits 0; applying again finds nothing to write and leaves the file; exit 0} \
    [list $rc $rc1 [regexp {name=R1 W=0.69 L=6.9 } $b1] $rc2 [expr {[slurp $F2] eq $b1}] \
          [has $out2 {every size that is a plain number is inside the limits} {Nothing to write.}]] \
    {1 0 1 0 1 {1 1}}

  # ---------------------------------------------------------------- GC7
  if {[auto_execok git] eq {}} {
    puts "skip: GC7 -- no git on PATH"
  } else {
    set g [file join $scr repo]
    file mkdir [file join $g lib c schematic]
    set G1 [file join $g lib c schematic c1.sch]
    set G2 [file join $g lib c schematic stray.sch]
    set G3 [file join $g lib c schematic {c[1].sch}]
    set G4 [file join $g lib c schematic hidden.sch]
    set G5 [file join $g lib c schematic staged.sch]
    foreach f [list $G1 $G2 $G3 $G4 $G5] { spit $f $ORIG }
    proc git {dir args} { exec git -C $dir -c user.name=test -c user.email=test@example.invalid {*}$args 2>@1 }
    git $g init -q .
    git $g add lib/c/schematic/c1.sch lib/c/schematic/hidden.sch lib/c/schematic/staged.sch
    git $g commit -q -m base
    # staged.sch: a change that is staged, with the file itself put back as committed
    spit $G5 [string map {{lab=x} {lab=s}} $ORIG]
    git $g add lib/c/schematic/staged.sch
    spit $G5 $ORIG
    # hidden.sch: a local change that an index flag hides from `git status`
    git $g update-index --skip-worktree lib/c/schematic/hidden.sch
    spit $G4 [string map {{lab=x} {lab=z}} $ORIG]
    lassign [tool $g lib] rc out
    # per file, the line that says how git holds it
    proc state_of_file {out shown} {
      set lines [split $out \n]
      set i [lsearch -exact $lines $shown]
      return [expr {$i < 0 ? {} : [string trim [lindex $lines [expr {$i + 1}]]]}]
    }
    proc state_of {out f} { return [state_of_file $out lib/c/schematic/[file tail $f]] }
    set g1 [list [state_of $out $G1] [state_of $out $G2] [state_of $out $G3] [state_of $out $G4] [state_of $out $G5]]
    lassign [tool $g --apply lib] rc out
    lappend g1 [expr {[slurp $G1] eq $AFTER_KEEP}] [expr {[slurp $G2] eq $ORIG}] [expr {[slurp $G3] eq $ORIG}] \
               [expr {[slurp $G4] eq [string map {{lab=x} {lab=z}} $ORIG]}] [expr {[slurp $G5] eq $ORIG}] \
               [has $out {To take a change back: git checkout -- <file>, or copy the file back from}]
    # c1.sch now has uncommitted changes (the utility's own): neither --apply-all alone nor
    # with the OTHER option changes it
    tool $g $G1
    lassign [tool $g --apply-all $G1] rc out
    lappend g1 [expr {[slurp $G1] eq $AFTER_KEEP}] [has $out {NOT CHANGED: it has uncommitted changes}]
    lassign [tool $g --apply-all --allow-unversioned $G1] rc out
    lappend g1 [expr {[slurp $G1] eq $AFTER_KEEP}]
    lassign [tool $g --apply-all --allow-uncommitted $G1] rc out
    lappend g1 [expr {[slurp $G1] eq $AFTER_ALL}] [expr {[slurp $G2] eq $ORIG}] \
               [has $out {git checkout -- <file>, or copy} {To take a change back, copy the file back from}]
    # a folder that is in no repository at all (the test home is under no checkout)
    set o [file join $::env(HOME) cleanup_outside]
    file mkdir $o
    spit [file join $o a.sch] $B_ORIG
    lassign [tool $o a.sch] rc out
    lappend g1 [state_of_file $out a.sch]
    check {GC7 under git: how each file is held is said (committed; not held; not held although its name is a pattern that matches a held file; changed behind an index flag; changed in the index alone); --apply changes the committed file alone and names git checkout as a way back; with that change uncommitted, --apply-all leaves it, also with --allow-unversioned, until --allow-uncommitted, and then the way back it names is the copy alone (git checkout would also drop what was uncommitted); a file in a folder that is in no repository is said to be so} \
      $g1 [list {[under git, committed, no local changes]} {[NOT under revision control (git does not hold this file)]} \
                {[NOT under revision control (git does not hold this file)]} {[under git, WITH UNCOMMITTED CHANGES]} \
                {[under git, WITH UNCOMMITTED CHANGES]} \
                1 1 1 1 1 1 1 1 1 1 1 {0 1} {[NOT under revision control (no git repository here)]}]
  }

  # ---------------------------------------------------------------- GC7b
  set bin [file join $scr bin]
  file mkdir $bin
  # the interpreter itself, by its own word: a python3 on the path may be a wrapper
  # script that needs the path
  set PY [string trim [exec python3 -c {import sys; print(sys.executable)}]]
  set n [file join $scr nogit]
  file mkdir $n
  spit [file join $n a.sch] $B_ORIG
  proc tool_nogit {dir args} {
    global TOOL bin
    set old [pwd]
    cd $dir
    catch {exec env PATH=$bin $::PY $TOOL {*}$args 2>@1} out
    cd $old
    return $out
  }
  set o1 [tool_nogit $n a.sch]
  set o2 [tool_nogit $n --apply a.sch]
  set same [expr {[slurp [file join $n a.sch]] eq $B_ORIG}]
  set o3 [tool_nogit $n --apply --allow-unversioned a.sch]
  check {GC7b with no git program on the path: the preview says revision control was not checked, --apply holds the file and says why, --allow-unversioned writes it} \
    [list [has $o1 {revision control NOT CHECKED (no git program was found)}] \
          [has $o2 {NOT CHANGED: no git program was found}] $same \
          [regexp {name=R1 W=0.69 L=6.9 } [slurp [file join $n a.sch]]]] {1 1 1 1}

  # ---------------------------------------------------------------- GC8
  # instances of every kind of rule but the two the utility corrects in its own way (a
  # precision resistor's width, whose length it scales, and a MiM plate, which it makes
  # an array): for each, what xschem's clamp does when every token is edited
  set cases {
    nfet_01v8 nfet_01v8 {W=0.1 L=0.15 nf=1}            nfet_01v8 nfet_01v8 {W=1.2 L=0.15 nf=4}
    nfet_01v8 nfet_01v8 {W=2000 L=0.15 nf=4}           nfet_01v8 nfet_01v8 {W=1 L=0.1 nf=1}
    nfet_01v8 nfet_01v8 {W=1 L=25 nf=1}                nfet_01v8 nfet_01v8 {W=10 L=0.15 nf=2.5}
    nfet_01v8 nfet_01v8 {W=10 L=0.15 nf=0}             nfet_01v8 nfet_01v8 {W=1 L=0.15 nf=1}
    nfet_01v8_nf nfet_01v8 {W=0.3 L=0.15 nf=4}         nfet_01v8_nf nfet_01v8 {W=500 L=0.15 nf=4}
    nfet_01v8_nf nfet_01v8 {W=336.67 L=0.15 nf=3}
    nfet3_01v8 nfet_01v8 {W=0.2 L=0.15 nf=1}           pfet_01v8_lvt pfet_01v8_lvt {W=1 L=0.15 nf=1}
    nfet_g5v0d16v0 nfet_g5v0d16v0 {W=8 L=0.7 nf=2}
    nfet_03v3_nvt nfet_03v3_nvt {W=200 L=2 nf=1}       nfet_05v0_nvt nfet_05v0_nvt {W=1 L=0.5 nf=1}
    nfet_01v8_esd esd_nfet_01v8 {W=10 L=0.3 nf=1}      nfet_01v8_esd esd_nfet_01v8 {W=40.31 L=0.165 nf=1}
    nfet_01v8_esd esd_nfet_01v8 {W=5.4 L=0.165 nf=1}   nfet_01v8_esd nfet_01v8_esd {W=2 L=0.3 nf=1}
    nfet_g5v0d10v5_esd esd_nfet_g5v0d10v5 {W=2 L=0.3 nf=1}
    nfet_g5v0d10v5_nvt_esd esd_nfet_05v0_nvt {W=2000 L=1 nf=1}
    nfet_20v0 nfet_20v0 {W=10 L=2}                     pfet_20v0 pfet_20v0 {W=60 L=0.5}
    res_iso_pw res_iso_pw {W=5 L=3 ns=1}               res_iso_pw res_iso_pw {W=2.65 L=300 ns=1}
    res_generic_po res_generic_po {W=0.2 L=1 ns=1}     res_generic_m5 res_generic_m5 {W=1 L=1 ns=1}
    res_high_po_0p69 res_high_po_0p69 {L=0.2 ns=1}     res_high_po res_high_po {W=0.69 L=0.2 ns=1}
    cap_var_lvt cap_var_lvt {W=0.5 L=0.1}              cap_mim_m3_1 cap_mim_m3_1 {W=1 L=10 MF=1}
    nfet_01v8 nfet_01v8 {W=2 L=0.15 nf=08}
    nfet_01v8 nfet_01v8 {W=5000 L=0.15 nf=nfp}
    nfet_01v8_esd esd_nfet_01v8 {W=999 L=lp nf=1}      nfet_01v8_esd esd_nfet_01v8 {W=wp L=0.5 nf=1}
    res_generic_po res_generic_po {W=1 L=2 ns=01}      res_generic_po res_generic_po {W=1 L=2 ns=2.5}
    res_generic_po res_generic_po {W=1 L=2 ns=0}       res_generic_po res_generic_po {W=1 L=2 ns=+3}
    nfet_01v8_esd esd_nfet_01v8 {L=0.17 nf=1}
    nfet_01v8 nfet_01v8 {W=" 0.3 " L=0.15 nf=1}        nfet_01v8 nfet_01v8 {W=08 L=0.15 nf=1}
    res_generic_po res_generic_po {W=1 L=2 ns=5e2}     res_generic_po res_generic_po {W=1 L=2 ns=+500}
  }
  # (a count ABOVE the table's ceiling, 1e30, 1001.5, 5e3, +5000, is not in this list: the
  # form brings it down to the ceiling, the utility names it and changes nothing: issue 2204,
  # row GC8c below and tests/headless/test_cleanup_names_count_above_ceiling_2204.tcl)
  # (a finger count ABOVE THE RANGE, more fingers than fit, is not in this list either: the
  # form brings the count down and sets the width with it, the utility names the count and
  # changes nothing of that device: issue 2312 and
  # tests/headless/test_cleanup_names_finger_count_above_range_2312.tcl. Such instances
  # stood here: a plain count on a whole width, on one finger's width and on the 16 V
  # device, and a count with the width a parameter, twice, or not written)
  set sheet "v {xschem version=3.4.8RC file_version=1.2}\n"
  set mine {}
  set i 0
  foreach {cell model prop} $cases {
    set name X[incr i]
    append sheet "C {sky130_fd_pr/$cell} 0 0 0 0 {name=$name $prop model=$model spiceprefix=X}\n"
    lassign [devlim::corrections $name $cell $model {} $prop $prop] out fixes
    set sets {} ; set whys {}
    foreach fix $fixes {
      lassign $fix t v msg
      lappend sets $t=$v
      if {$msg ne {}} {
        set msg [string range $msg [string length "$name ($model): "] end]
        lappend whys [string range $msg 0 [expr {[string last {; } $msg] - 1}]]
      }
    }
    if {[llength $sets]} { lappend mine [list $name [lsort $sets] $whys] }
  }
  set f3 [file join $scr one]
  file mkdir $f3
  spit [file join $f3 a.sch] $sheet
  lassign [tool $f3 a.sch] rc out
  set theirs {}
  set cur {}
  foreach line [split $out \n] {
    if {[regexp {^  (X[0-9]+)\s+\S+\s+.*\s->\s+(.*)$} $line -> name now]} {
      if {[llength $cur]} { lappend theirs $cur }
      set cur [list $name [lsort [regexp -all -inline {\S+} $now]] {}]
    } elseif {[regexp {^\s+because (.*)$} $line -> why] && [llength $cur]} {
      lset cur 2 [concat [lindex $cur 2] [list $why]]
    }
  }
  if {[llength $cur]} { lappend theirs $cur }
  check {GC8 for instances of every kind of rule (a range, a fixed value, fingers on a whole width and on one finger, a finger count that is no whole number or is written 08, a number in quotes with blanks, a series count that is not the plain number the netlister reads, a device's sizes also with one half a parameter, an unread length) the utility's corrected values and its reasons are those of xschem's own clamp (devlim::corrections), instance for instance} \
    [list [expr {[llength $mine] > 30}] $theirs] [list 1 $mine]

  # ---------------------------------------------------------------- GC8c (issues 2153, 2204)
  # A count above the ceiling of the table is the designer's, however it is written: the
  # utility names it and changes nothing (issue 2204; before, it wrote the ceiling for a
  # count it rewrote anyway, 1e30, 1001.5 and 5e3, and left a plain 5000 without a word).
  set f4 [file join $scr ceil]
  file mkdir $f4
  set csheet "v {xschem version=3.4.8RC file_version=1.2}\n"
  set ci 0
  foreach v {1e30 1001.5 5e3 5000 1000} {
    append csheet "C {sky130_fd_pr/res_generic_po} 0 0 0 0 {name=RC[incr ci] W=1 L=2 ns=$v model=res_generic_po spiceprefix=X}\n"
  }
  spit [file join $f4 c.sch] $csheet
  lassign [tool $f4 c.sch] rcp outp
  lassign [tool $f4 --apply-all --allow-unversioned c.sch] rca outa
  set written {}
  foreach {- nm v} [regexp -all -inline {name=(RC[0-9]) W=1 L=2 ns=(\S+)} [slurp [file join $f4 c.sch]]] { lappend written $nm=$v }
  set named {}
  foreach line [split $outp \n] { if {[regexp {^\s+not corrected by this tool: (ns=\S+) must be a whole number from 1 to 1000: } $line -> what]} { lappend named $what } }
  check {GC8c a count above the table's ceiling is named for the designer and not changed, however it is written: 1e30, 1001.5, 5e3 and a plain 5000 are each named in the preview with the range, nothing is proposed for them, `--apply-all` leaves all four as they are and ends with 1 (something remains); 1000 is left and not named} \
    [list $rca $written $named [regexp -- {->} $outp] [expr {[slurp [file join $f4 c.sch]] eq $csheet}]] \
    [list 1 {RC1=1e30 RC2=1001.5 RC3=5e3 RC4=5000 RC5=1000} {ns=1e30 ns=1001.5 ns=5e3 ns=5000} 0 1]

  # ---------------------------------------------------------------- GC9
  set before [slurp [file join $f3 a.sch]]
  lassign [tool $f3 --apply nosuch.sch] rc1 out1
  lassign [tool $f3 --apply --limits [file join $scr nosuch.txt] a.sch] rc2 out2
  lassign [tool $f3] rc3 out3
  check {GC9 a path that is not there, a limits table that is not there, no path at all: exit 2 each time with the reason, and the file untouched} \
    [list [file exists $TOOL] $rc1 $rc2 $rc3 [has $out1 {no such file or directory: nosuch.sch}] \
          [has $out2 {cannot read the limits table}] [has $out3 {usage: sky130_geometry_cleanup.py}] \
          [expr {[slurp [file join $f3 a.sch]] eq $before}]] {1 2 2 2 1 1 1 1}

  # ---------------------------------------------------------------- GC10
  set t [file join $scr traps]
  file mkdir $t
  set crlf [string map [list \n \r\n] $B_ORIG]
  spit [file join $t crlf.sch] $crlf
  spit [file join $t noeol.sch] [string trimright $B_ORIG \n]
  spit [file join $t empty.sch] {}
  spit [file join $t open.sch] "v {xschem version=3.4.8RC file_version=1.2}\nC {sky130_fd_pr/res_high_po} 0 0 0 0 \{name=R1 W=1 L=10\n"
  lassign [tool $t .] rc out
  lassign [tool $t --apply --allow-unversioned .] rc1 out1
  check {GC10 a file with CRLF line ends and one with no last newline are corrected and keep both; an empty file and one whose brace never closes are read without a correction; exit 0} \
    [list $rc $rc1 [expr {[slurp [file join $t crlf.sch]] eq [string map {{W=1 L=10} {W=0.69 L=6.9}} $crlf]}] \
          [expr {[slurp [file join $t noeol.sch]] eq [string map {{W=1 L=10} {W=0.69 L=6.9}} [string trimright $B_ORIG \n]]}] \
          [file size [file join $t empty.sch]] [regexp {W=1 L=10} [slurp [file join $t open.sch]]] \
          [has $out {Traceback}] [has $out1 {Traceback}]] {1 0 1 1 0 1 0 0}

  # ---------------------------------------------------------------- GC11
  set p [file join $scr protected]
  file mkdir $p
  spit [file join $p a.sch] $B_ORIG
  file attributes [file join $p a.sch] -permissions 0444
  tool $p a.sch
  lassign [tool $p --apply --allow-unversioned a.sch] rc out
  check {GC11 a write-protected file is not changed, and the run says so} \
    [list $rc [expr {[slurp [file join $p a.sch]] eq $B_ORIG}] [has $out {NOT CHANGED: it is write-protected}]] {1 1 1}
  file attributes [file join $p a.sch] -permissions 0644

  # ---------------------------------------------------------------- GC12
  set m [file join $scr models]
  file mkdir [file join $m has] [file join $m none]
  spit [file join $m has sky130.lib.spice] ".subckt sky130_fd_pr__nfet_01v8 d g s b\n.ends\n"
  set q [file join $scr modelrun]
  file mkdir $q
  spit [file join $q a.sch] "v {xschem version=3.4.8RC file_version=1.2}\nC {sky130_fd_pr/res_high_po} 0 0 0 0 {name=R1 W=0.69 L=10 model=res_high_po spiceprefix=X mult=1 ns=1}\nC {sky130_fd_pr/nfet_01v8} 0 0 0 0 {name=M1 W=1 L=0.15 nf=1 model=nfet_01v8 spiceprefix=X}\n"
  file mkdir [file join $m part]
  spit [file join $m part sky130.lib.spice] ".subckt sky130_fd_pr__nfet_01v8 d g s b\n.ends\n.include \"not_there.spice\"\n"
  lassign [tool $q --models [file join $m has] a.sch] rc1 out1
  lassign [tool $q --models [file join $m none] a.sch] rc2 out2
  lassign [tool $q a.sch] rc3 out3
  lassign [tool $q --models [file join $m part] a.sch] rc4 out4
  check {GC12 --models reads another library: a model it lacks is reported for the instance that names it and no other; a folder with no library, and a library that includes a file that is not there, say that model names are not checked and report none; the bundled library has both models} \
    [list $rc1 [count $out1 {the model library has no model of this name}] [regexp {R1\s+res_high_po} $out1] \
          $rc2 [has $out2 {model names are not checked} {no model of this name}] $rc3 [has $out3 {and every model is in the library}] \
          $rc4 [has $out4 {model names are not checked} {no model of this name}]] \
    {1 1 1 0 {1 0} 0 1 0 {1 0}}

  # ---------------------------------------------------------------- GC13
  set keep $::env(SKY130_GEOMETRY_CLEANUP_DIR)
  set got {}
  foreach body [list {[]} {{"previews": 5}} {null} {{"previews": [1, 2], "first_run": "x"}} {not json at all}] {
    set sd [file join $scr odd[llength $got]]
    file mkdir $sd
    spit [file join $sd state.json] $body
    set ::env(SKY130_GEOMETRY_CLEANUP_DIR) $sd
    spit [file join $q b.sch] $B_ORIG
    lassign [tool $q --apply --allow-unversioned b.sch] rc out
    lappend got [list $rc [has $out {FIRST RUN ON THIS ACCOUNT} {Traceback}] [expr {[slurp [file join $q b.sch]] eq $B_ORIG}]]
  }
  set ::env(SKY130_GEOMETRY_CLEANUP_DIR) $keep
  check {GC13 a record of earlier runs that is not this utility's own (a list, a wrong shape, null, not JSON) counts as none: a first run, nothing written, no error} \
    $got {{1 {1 0} 1} {1 {1 0} 1} {1 {1 0} 1} {1 {1 0} 1} {1 {1 0} 1}}

  # ---------------------------------------------------------------- GC14
  set v [file join $scr intree]
  file mkdir $v
  spit [file join $v a.sch] $B_ORIG
  set ::env(SKY130_GEOMETRY_CLEANUP_DIR) [file join $v mystate]
  tool $v .
  tool $v .
  lassign [tool $v --apply --allow-unversioned .] rc out
  lassign [tool $v .] rc2 out2
  set ::env(SKY130_GEOMETRY_CLEANUP_DIR) $keep
  check {GC14 with the utility's own folder inside the scanned tree, the copy it made there is not read as a schematic: one schematic read, nothing left to correct} \
    [list $rc [llength [glob -nocomplain -directory [file join $v mystate backups] *]] $rc2 [has $out2 {1 schematic read} {->}]] \
    {0 1 0 {1 0}}

  # ---------------------------------------------------------------- GC15
  set h [file join $scr home]
  file mkdir $h
  set old [pwd]
  cd $q
  catch {exec env -u SKY130_GEOMETRY_CLEANUP_DIR HOME=$h python3 $TOOL a.sch 2>@1} out
  cd $old
  check {GC15 with no folder named, the record of earlier runs is .sky130_geometry_cleanup in the home folder, and the first-run text names the copies' place there} \
    [list [file exists [file join $h .sky130_geometry_cleanup state.json]] \
          [has $out "[file join $h .sky130_geometry_cleanup backups]/"]] {1 1}

  # ---------------------------------------------------------------- GC16
  # The utility run from a few lines of Python that break one thing each, so that each of
  # its last checks before a write is seen to hold: <what> <arguments of the utility>
  set harness [file join $scr harness.py]
  spit $harness [join {
    {import importlib.util, os, sys}
    {sys.dont_write_bytecode = True}
    {spec = importlib.util.spec_from_file_location('tool', sys.argv[1])}
    {t = importlib.util.module_from_spec(spec)}
    {spec.loader.exec_module(t)}
    {what, args = sys.argv[2], sys.argv[3:]}
    {if what == 'two_backups':}
    {    a, b = t.backup_folder(args[0]), t.backup_folder(args[0])}
    {    print(a != b and os.path.isdir(a) and os.path.isdir(b))}
    {    sys.exit(0)}
    {if what == 'small_library':  # a library larger than the reader takes}
    {    t.LIBRARY_BYTES = 100}
    {elif what == 'changed':      # the file gains a byte after it was read}
    {    def later(path):}
    {        with open(path, 'ab') as fd:}
    {            fd.write(b' ')}
    {        return 'clean'}
    {    t.git_state = later}
    {elif what == 'badcopy':      # the copy is not the file}
    {    def short(src, dst):}
    {        with open(dst, 'wb') as fd:}
    {            fd.write(b'short')}
    {    t.shutil.copy2 = short}
    {elif what == 'selfcheck':    # the corrected text is said to differ elsewhere}
    {    t.same_but_for = lambda *a: False}
    {sys.exit(t.main(args))}
  } \n]
  proc harness {dir what args} {
    set old [pwd]
    cd $dir
    catch {exec python3 $::harness $::TOOL $what {*}$args 2>@1} out
    cd $old
    return $out
  }
  set k [file join $scr checks]
  file mkdir $k
  set got {}
  foreach what {changed badcopy selfcheck} {
    spit [file join $k $what.sch] $B_ORIG
    tool $k $what.sch
    set out [harness $k $what --apply --allow-unversioned $what.sch]
    lappend got [list [regexp {NOT CHANGED: ([a-z ']+)} $out -> why] [expr {[info exists why] ? $why : {}}] \
                      [regexp {W=1 L=10} [slurp [file join $k $what.sch]]] [has $out {Traceback}]]
    unset -nocomplain why
  }
  set two [harness $k two_backups [file join $scr twice]]
  set big [harness $q small_library a.sch]
  check {GC16 each of the last checks before a file is replaced holds when its case is forced: the file changed on disk during the run, the copy is not the file, the corrected text fails the utility's own check; the schematic keeps its sizes each time; two copies' folders asked for in one second are two folders; and a model library larger than the reader takes is not read, with the run saying that model names are not checked} \
    [list $got [string trim $two] [has $big {model names are not checked} {no model of this name}]] \
    [list [list {1 {it changed on disk while this ran} 1 0} {1 {the copy of the file as it was could not be verified} 1 0} \
                {1 {the corrected text did not pass this tool's own check} 1 0}] True {1 0}]

  # ---------------------------------------------------------------- GC17
  # five shapes xschem itself never writes, each with instances whose W=0.3 is too small:
  # the instances the utility finds are the ones this xschem loads from the same file
  set N [file join $repo sky130A xschem_libs sky130_fd_pr nfet_01v8 symbol nfet_01v8.sym]
  set head "v {xschem version=3.4.8RC file_version=1.2\n}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
  proc inst {name y} { return "C {$::N} 0 $y 0 0 {name=$name L=0.15 W=0.3 nf=1 model=nfet_01v8}" }
  set shapes [list \
    group_first "{a note\n[inst MX 0]\n}\n[inst M1 100]\n" \
    text_short  "T {hello} 0 0 0 0 0.4 0.4\n[inst M1 0]\n[inst M2 100]\n" \
    no_numbers  "[string map {{ 0 0 0 0 } { a b c d }} [inst M1 0]]\n[inst M2 100]\n" \
    c_alone     "C\n[string range [inst M1 0] 2 end]\n" \
    junk        "[string map {{ 0 0 0 0 } { 0 0 0 0 junk }} [inst M1 0]]\n"]
  set x {}
  set u {}
  set r [file join $scr shapes]
  file mkdir $r
  foreach {name body} $shapes {
    set f [file join $r $name.sch]
    spit $f $head$body
    xschem load $f
    set names {}
    for {set i 0} {$i < [xschem get instances]} {incr i} { lappend names [xschem getprop instance $i name] }
    lappend x [lsort $names]
    lassign [tool $r $name.sch] rc out
    set names {}
    foreach line [split $out \n] { if {[regexp {^  (M\S+)\s+nfet_01v8\s+W=0.3} $line -> nm]} { lappend names $nm } }
    lappend u [lsort $names]
  }
  xschem clear force schematic
  check {GC17 a group that begins a record, a text record without its attributes, an instance without its four numbers, a C alone on its line, words before the attributes: the utility finds the instances xschem loads, no more and no fewer} \
    [list $u [expr {$u eq $x}]] {{M1 M2 M2 M1 M1} 1}
}

puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
