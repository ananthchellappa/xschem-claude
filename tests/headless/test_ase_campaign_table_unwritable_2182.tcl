## test_ase_campaign_table_unwritable_2182.tcl -- issue 2182: a campaign's table that
## cannot be written is said in one sentence that names the cure.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_campaign_table_unwritable_2182
##
## WHAT THE USER MET. `Re-run Point` asks before the point runs whether the table's
## file can be written (issue 1985). With the file made read-only WHILE the point ran,
## the press ended with the system's own `couldn't open ".../campaign/index.tsv":
## permission denied`: no `ase:` in front, nothing to do named. A campaign whose table
## turned read-only under it ended the same way.
## Rows H2182-W press through the product behind a stand-in simulator that is held
## while the file's mode is changed, and read the table's file ON DISK; rows H2182-S
## ask the sentence over files and folders made here.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name table2182
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]
source [file join [file dirname [info script]] meas_file_fixture_2179.tcl]

proc t_sentence {p what} {
  return "ase: the campaign's table $p cannot be written, so how its points ended is not filed in it: make\
 $what writable, then run the point, or the campaign, again"
}
set TXT "ASE-MEAS\npre = 1.341345e+00\n"
set MEAS [list [t_m pre max]]

if {[catch {

## a privileged user writes a read-only file: the rows below cannot be driven then
set probe [t_wr [file join $scratch ro_probe] x 0444]
set PRIV [expr {![catch {set f [::open $probe w] ; ::close $f}]}]
catch {file delete -force $probe}

if {$PRIV} {
  puts "skip: H2182-W1 to H2182-W4, H2182-S1 a read-only file can be written here (a privileged user): the table's file cannot be made unwritable"
} else {
  ## ── W: THROUGH THE PRODUCT (both arms) ─────────────────────────────────────────
  set R1 [t_ran2 w1 $MEAS $TXT]
  set IDX [file join $R1 campaign index.tsv]
  set st [t_bench2 $R1 [t_axis {1 2}] $MEAS]
  set before [t_rd $IDX]
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point {
    global IDX
    file attributes $IDX -permissions 0444
    return [t_rd $IDX]
  }
  set w1 [t_ans ase::campaign_rerun ngspice $st $NL 0 $gkey]
  catch {file delete $HOLDF}
  set held $::t_pressed
  check "H2182-W1 a campaign of two points ran; Re-run Point on the first, and WHILE its simulator runs\
 the table's file is made read-only (the fixture: the file then reads - for that point, named as\
 stopped while it ran). The press ends with ONE sentence that starts with ase:, names the file and the\
 cure, and holds none of the system's own words; the simulator ran once; the table's file is byte for\
 byte what it was when it was made read-only" \
    [list [expr {$held ne $before && [string match "*# stopped while it ran (shown as not run): shard-0001*" $held]}] \
          $w1 [string match {*couldn't open*} $w1] [t_points] [expr {[t_rd $IDX] eq $held}]] \
    [list 1 "RAISED:[t_sentence $IDX {that file}]" 0 1 1]
  ## the cure the sentence names, followed
  file attributes $IDX -permissions 0644
  catch {file delete $TALLY}
  set w2 [t_ans ase::campaign_rerun ngspice $st $NL 0 $gkey]
  check "H2182-W2 the cure followed (the file made writable, the point run again): the press ends well,\
 the first row holds its figure again and no point is named as stopped" \
    [list [t_how $w2] [lindex [t_index $R1] 1] [t_hash $R1]] \
    [list {done 0} {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00} $HEAD2]
  ## a campaign's own write of the table says the same
  set R3 [t_newdir w3]
  set st3 [t_bench2 $R3 [t_axis {1 2}] $MEAS]
  set IDX3 [file join $R3 campaign index.tsv]
  t_wr $MEASTXT $TXT
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point {
    global IDX3
    file attributes $IDX3 -permissions 0444
    return [t_rd $IDX3]
  }
  set w3 [t_ans ase::campaign_run ngspice $st3 $NL {} $gkey]
  catch {file delete $HOLDF}
  set held3 $::t_pressed
  catch {file attributes $IDX3 -permissions 0644}
  check "H2182-W3 Run Campaign, and while its first point runs the table's file is made read-only: the\
 campaign ends with the same sentence, after one point, and the file is what it was (every point\
 not run)" \
    [list $w3 [t_points] [expr {[t_rd $IDX3] eq $held3}] [lindex [split [string trimright $held3 \n] \n] end]] \
    [list "RAISED:[t_sentence $IDX3 {that file}]" 1 1 "shard-0002\t2\t-\t-\t-"]
  ## the cure the sentence names for a campaign, followed: the file is writable again
  ## (above), and the campaign is run again
  catch {file delete $TALLY}
  set w4 [t_ans ase::campaign_run ngspice $st3 $NL {} $gkey]
  check "H2182-W4 the cure followed for the campaign (the file made writable, Run Campaign again): it\
 ends well, both points ran, and the table's file holds both points' rows" \
    [list [t_how $w4] [t_points] [t_index $R3]] \
    [list {done NONE} 2 [list {shard rload exit raw pre} {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00} \
                              {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00}]]

  ## ── S: THE SENTENCE (both arms) ────────────────────────────────────────────────
  set D [t_newdir s1]
  set fro [t_wr [file join $D ro.tsv] x 0444]
  file mkdir [file join $D lockeddir]
  file attributes [file join $D lockeddir] -permissions 0555
  set s1 [list [t_ans ase::campaign_index_write_why $fro {couldn't open "x": permission denied}] \
               [t_ans ase::campaign_index_write_why [file join $D lockeddir index.tsv] {couldn't open "x": permission denied}] \
               [t_ans ase::campaign_index_write_why [file join $D free.tsv] {couldn't open "x": no space left on device}]]
  file attributes [file join $D lockeddir] -permissions 0755
  check "H2182-S1 the sentence by what the disk shows: the file is read-only: make that file writable;\
 the file is not there and its folder is read-only: make its folder writable; neither (the disk does\
 not explain the failure): the table's name and the system's words behind it" \
    $s1 [list [t_sentence $fro {that file}] [t_sentence [file join $D lockeddir index.tsv] {its folder}] \
              "ase: the campaign's table [file join $D free.tsv] could not be written: couldn't open \"x\": no space left on device"]
}
check "H2182-S2 a table that can be written is written as it was: a campaign of two points ends well\
 and its table's file holds the header and both rows" \
  [list [file isdirectory [set R9 [t_ran2 s2 $MEAS $TXT]]] [t_how $::t_ran2] [t_index $R9]] \
  [list 1 {done NONE} [list {shard rload exit raw pre} {shard-0001 1 0 shard-0001/bench_ase.raw 1.341345e+00} \
                            {shard-0002 2 0 shard-0002/bench_ase.raw 1.341345e+00}]]

## ── M: THE TABLE KEEPS ITS MODE (both arms) ─────────────────────────────────────────
## The table is written beside itself and renamed: the new file is given the mode of
## the table it replaces. `stale`: a file of the write's own name left beside the
## table by an earlier write of this process, with that mode.
proc m_table {name mode {stale {}}} {
  global MEAS
  set d [t_newdir $name]
  file mkdir [file join $d campaign]
  set p [file join $d campaign index.tsv]
  t_wr $p "OLD TABLE\n"
  file attributes $p -permissions $mode
  if {$stale ne {}} {
    t_wr $p.[pid].part "LEFT BY AN EARLIER WRITE, LONGER THAN THE NEW TABLE'S TEXT\n"
    file attributes $p.[pid].part -permissions $stale
  }
  set st [t_bench2 $d [t_axis {1 2}] $MEAS]
  set a [t_ans ase::campaign_index_write ngspice $st {}]
  return [list [expr {$a eq $p}] [format %o [expr {[file attributes $p -permissions] & 0777}]] \
    [string match "# ASE-L campaign index*" [t_rd $p]] [llength [glob -nocomplain -directory [file join $d campaign] *.part]]]
}
check "H2182-M1 a table of mode 0640, one of mode 0664, and a table of mode 0640 beside which an earlier write of\
 this process left its file with mode 0600: each write ends well, the table holds the new text and KEEPS ITS\
 MODE, and no file is left beside it" \
  [list [m_table m1 0640] [m_table m2 0664] [m_table m3 0640 0600]] {{1 640 1 0} {1 664 1 0} {1 640 1 0}}

## ── F: A WRITE THAT FAILS AFTER THE FILE WAS OPENED (a full disk) ──────────────────
## /dev/full takes an open and refuses every byte with the system's "no space left on
## device", as a full disk does. The table is written to a file beside it (its name, the
## writing process's number, `.part`) and put in place by a rename, so the name of that
## file is led to /dev/full.
if {![file exists /dev/full]} {
  puts "skip: H2182-F1 and H2182-F2 a write that fails after the open (this system has no /dev/full to stage a full disk with)"
} else {
  set R5 [t_ran2 f1 $MEAS $TXT]
  set IDX [file join $R5 campaign index.tsv]
  set st [t_bench2 $R5 [t_axis {1 2}] $MEAS]
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point {
    global IDX
    file link -symbolic $IDX.[pid].part /dev/full
    return [t_rd $IDX]
  }
  set f1 [t_ans ase::campaign_rerun ngspice $st $NL 0 $gkey]
  catch {file delete $HOLDF}
  set held $::t_pressed
  check "H2182-F1 Re-run Point on the first point of a campaign, and while it runs the disk is made to take no\
 byte of the table's new text (the fixture: the file is there and is a table): the press ends with one\
 sentence that starts with ase:, names the table, says that it is as it was and gives the system's words;\
 the table's file is byte for byte what it was, and no file is left beside it" \
    [list [string match "*shard-0001*" $held] \
          [string match "RAISED:ase: the campaign's table $IDX could not be written, so it is as it was: *no space left on device*" $f1] \
          [expr {[t_rd $IDX] eq $held}] [file exists $IDX.[pid].part] [expr {![catch {file lstat $IDX.[pid].part s}]}]] \
    {1 1 1 0 0}
  ## the table's own name led to /dev/full (a table that is a link is written where it leads)
  set R6 [t_ran2 f2 $MEAS $TXT]
  set IDX [file join $R6 campaign index.tsv]
  set st [t_bench2 $R6 [t_axis {1 2}] $MEAS]
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point {
    global IDX
    file delete $IDX
    file link -symbolic $IDX /dev/full
    return swapped
  }
  set f2 [t_ans ase::campaign_rerun ngspice $st $NL 0 $gkey]
  catch {file delete $HOLDF}
  check "H2182-F2 the same with the table's own name leading to /dev/full: the press ends with a sentence that\
 starts with ase: and names the table, and holds the system's words behind it" \
    [list $::t_pressed [string match "RAISED:ase: the campaign's table $IDX could not be written: *no space left on device*" $f2]] \
    {swapped 1}
  catch {file delete $IDX}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
