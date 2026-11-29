# tests/headless/test_regression_concurrency_1476.tcl
#
# Issue 1476 -- TWO REGRESSION RUNS IN ONE TREE CORRUPT EACH OTHER, IN FOUR
# DISTINCT WAYS, AND THE DANGEROUS ONE IS SILENT.
#
# `tclsh run_regression.tcl` assumes it is the only run in the tree. It is not:
# this user runs crews that verify in parallel by design, and two T1s in one
# clone destroy each other's evidence. Filed FIVE times across seven weeks --
# 0384, 0867, 0990, 0955, 0905 -- and never once attempted, because 0990 said a
# red "would have to run two regressions at once, which is expensive". Measured
# 2026-09-16: that premise is FALSE. One CASE reproduces it, and the miniature
# in section D below reproduces it in seconds with 1500 `sleep 0.02` shell jobs
# and no xschem at all. Seventeen days of "too expensive" rested on a sentence
# nobody re-measured. Re-measure the sentences in this header too.
#
# THE FOUR FACES, and which section pins each:
#
#   FACE 1, phantom FATALs -- sections S1/R/D. `$workroot` is a FIXED path
#     (`open_close.tcl:38`, `create_save.tcl:32`, `netlisting.tcl:38`); one run
#     deletes it while another is still collating; `read_job_status`
#     (`test_utility.tcl:118-125`) scores the missing status file `-1`; the
#     caller prints a counted `FATAL ... : exit -1`. Measured: 660/1500 jobs.
#
#   FACE 2, the second run dies with NO VERDICT -- sections S2/D. The startup
#     wipe `file delete -force $testname/results` (`open_close.tcl:32`) is
#     UNGUARDED, and it raises when the other run is creating files inside that
#     tree mid-walk. rc 1, no banner, no `Total num fail:` line. Face 1 screams;
#     face 2 vanishes, and the driver counts the lines that are THERE.
#
#   FACE 3, silent result-file loss -- section C. `cleanup_debug_files`
#     (`test_utility.tcl:102-114`) `catch`es its `xargs ... awk` and discards
#     the result, so a file the other run deleted is never reported. Worse than
#     "never counted": gawk's "cannot open file" is a FATAL, so ONE missing file
#     aborts the whole `xargs -n 64` batch and up to 63 files that WERE there
#     are silently left un-normalised. Section C pins that deterministically.
#
#   (ISSUE 1487, face 4's quieter sibling -- section V5. A run reports ZERO
#     having verified LESS: `summarize_all` dropped every `skip:` line and every
#     `RESULT:` check count, so a case that could not run six of its rows left
#     a block identical to one that ran them all. Measured on the stage-F gate
#     of the outsider-fixes batch: 8 skips in the case logs, 0 in the verdict.)
#
#   FACE 4, phantom PASS -- sections V. `run_regression.tcl`'s
#     `set log_fn "results.log"` and the `open ... w` that follows it: fixed
#     name, truncate, no lock. (Cite the MEANING, not a line number -- C1's lock
#     moved both, and the numbers this header first carried are already stale.)
#     A run can report ZERO having verified nothing, into the one file CLAUDE.md
#     calls "THE ONLY PLACE THE ANSWER IS".
#
# ⚠ FACE 4 IS NOT A CORRUPTION, IT IS AN ERASURE, AND THE FIRST DRAFT OF THIS
# SUITE GOT IT WRONG. The obvious rows -- "the verdict file has no NUL bytes",
# "the verdict file is not a mixture of two runs" -- are GREEN ON TODAY'S TREE.
# Measured 3/3: the file ends up 13268 bytes with ZERO NUL bytes and run A's
# verdict complete and well-formed, while run B's ENTIRE verdict is gone and run
# B exits 0 printing `Finish b1.tcl (headless)`. Nothing is damaged; a whole
# run's answer simply never existed. Row V2a is keyed on the ERASURE (B's block
# absent AND B never said so), which is the thing that actually reds.
#
# ⚠ AND NEITHER SHAPE IN THE PLAN FIXES IT. Measured 2026-09-16, the miniature
# of section D run as a staggered pair in three configurations:
#
#   workroot expression                      run A          run B
#   "$testname/results/.work"   (today)      660 phantoms   DIED at startup
#   "$testname/results/.work.[pid]"          658 phantoms   DIED at startup
#   "$testname/.work.[pid]"                  0 phantoms     DIED at startup (2 of 3)
#
# Pid-scoping `.work` INSIDE `results/` changes nothing, because the shared
# thing is `results/` itself and each run wipes it at startup. Moving the
# workroot OUT of `results/` fixes face 1 and is FLAKY on face 2 -- and it is
# the configuration that first reproduced FACE 3 (11 `awk: cannot open file`,
# `pathlist=1500 present=844`, run A still reporting `fatals=0` over 656 files
# that are gone). A fix measured once on that shape would look green. The rows
# here assert the PROPERTY -- both runs finish and report -- not a spelling, so
# they stay red until the defect is actually closed rather than until the
# recommended edit is typed.
#
# ⚠ WHY THE BEHAVIOURAL ROWS BUILD A MINIATURE AND NEVER TOUCH tests/open_close/.
# This suite is meant to be registered in T1, and T1's baseline is ZERO. A row
# that provoked a real collision in the shared `tests/open_close/` tree WHILE T1
# was running would corrupt the very run executing it. Section D therefore
# builds a private case under this suite's own per-pid scratch, drives the REAL
# helper procs out of `tests/test_utility.tcl`, and reconstructs `open_close`'s
# two load-bearing lines BY COPYING THEM OUT OF THE REAL FILE -- so whatever B1
# changes them to is what this fixture runs, and the rows flip green with the
# fix rather than needing an edit here.
#
# ⚠ THE BEHAVIOURAL ROWS ARE RACES, AND A GREEN ONE IS NOT PROOF ON ITS OWN.
# D1a (660 phantom `exit -1`) reproduced 6/6 and is the ANCHOR: it is what shows
# the fixture provoked a collision at all. D2a/D2b (the second run dying) is the
# same idiom as W5a in test_suite_watchdog_1403.tcl -- it pins the OUTCOME, and
# a fixture that stopped provoking would leave it green. If D2a is green while
# D1a is red, the fixture is what needs looking at, not the fix.
#
# REGISTERED IN T1. Task C1 added this suite to `hcases` in
# `tests/run_regression.tcl`, so it now runs inside the very regression sweep
# whose concurrency it measures. That is safe because both of its driver copies
# run with cwd inside this suite's own per-pid scratch, so their verdict file
# AND their verdict lock are `<scratch>/results.log`, never the live run's.
# `full_audit.sh:393` also picks this file up through its
# `ls "$HERE"/test_*.tcl` glob.
#
# ⚠ FLOOR: 46 checks, and it only ever goes up. 13 were RED when this suite was
# written, and 7 were the non-vacuity and guard rows that had to be green from
# the start; ALL 20 were green as of the B1 and C1 fixes, so a red one now is a
# REGRESSION rather than an unfixed face (V1b is the one that reds if
# `results.log` is ever renamed, which ruling R1 forbids). Section V5 (issue
# 1487) took it to 44: the verdict must say what did NOT run. Its fix round
# added V5g and V5h -- 46: a carried line may not forge the verdict's own
# structure, and a suite that states its size only in its banner is not dropped.
#
#   headless -> 46 checks
#     ./src/xschem --nogui --pipe -q --nolog --script tests/headless/test_regression_concurrency_1476.tcl
#
# Spec/notes: doc/claude/harness_concurrency_batch/PLAN.md, DECISIONS.md (R1).

source [file join [file dirname [info script]] scratch.tcl]

set fail 0
set npass 0
proc check {name ok detail} {
  global fail npass
  if {$ok} { puts "ok:   $name $detail" ; incr npass } else { puts "FAIL: $name $detail" ; incr fail }
}
## Substring test that never treats the needle as a glob pattern.
proc has_text {haystack needle} { expr {[string first $needle $haystack] >= 0} }

proc slurp {p} {
  if {[catch {open $p r} f]} { return {} }
  set t [read $f] ; close $f ; return $t
}
proc spit {p body} {
  set f [open $p w] ; puts -nonewline $f $body ; close $f ; return $p
}
proc count_lines {txt needle} {
  set n 0
  foreach l [split $txt \n] { if {[string first $needle $l] >= 0} { incr n } }
  return $n
}
proc count_re {txt re} {
  set n 0
  foreach l [split $txt \n] { if {[regexp -- $re $l]} { incr n } }
  return $n
}
## The first line of $txt matching $re, or {} -- the house idiom for reading a
## driver's source (test_suite_watchdog_1403.tcl's rr_cmdline, row V57 of
## test_op_annot.tcl). Cite what the line MEANS, never a bare line number.
proc src_line {txt re} {
  foreach l [split $txt \n] { if {[regexp -- $re $l]} { return $l } }
  return {}
}

set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
set tdir    [file join $repo tests]
set scratch [test_scratch conc1476]
set xbin    [file join $repo src xschem]

set CASES [list open_close create_save netlisting]
foreach c $CASES { set SRC($c) [slurp [file join $tdir $c.tcl]] }
set UTIL_PATH [file join $tdir test_utility.tcl]
set UTIL [slurp $UTIL_PATH]
set RR   [slurp [file join $tdir run_regression.tcl]]

## The two load-bearing expressions, per case file.
##   WORKROOT  the right-hand side of `set workroot ...`  (face 1's fixed path)
##   RESULTS   the argument of the startup `file delete -force ...results`
foreach c $CASES {
  set WR($c)  {}
  set RES($c) {}
  set l [src_line $SRC($c) {^[ \t]*set[ \t]+workroot[ \t]}]
  if {$l ne {}} { regexp {^[ \t]*set[ \t]+workroot[ \t]+(.*[^ \t])[ \t]*$} $l -> WR($c) }
  set l [src_line $SRC($c) {file delete -force[^\n]*results}]
  set WIPELINE($c) $l
  if {$l ne {}} { regexp {file delete -force[ \t]+(\S+)} $l -> RES($c) }
}

# =============================================================================
# SECTION S -- the three case files, read as source (faces 1 and 2, cheap)
# =============================================================================

## S3a first: the other six rows are vacuous if the extraction found nothing.
## A row that silently stops finding its subject is a row that stops working.
set _got 1
foreach c $CASES { if {$WR($c) eq {} || $RES($c) eq {}} { set _got 0 } }
check S3a-both-expressions-were-found-in-all-three-case-files [expr {$_got}] \
  "-- workroot + the startup results wipe, from open_close/create_save/netlisting; S1 and S2 measure nothing without these"

## ⚠ S1 PINS THE RECOMMENDED SHAPE, `[pid]`, because ruling R1 names it: "the
## pid scope the runner already uses one file away (test_utility.tcl:82,
## .parallel_jobs.[pid])". The PROPERTY -- two concurrent runs do not share
## scratch -- is what section D measures. This row is the cheap structural half.
foreach c $CASES {
  check S1-$c-workroot-is-per-run [has_text $WR($c) {[pid]}] \
    "-- observed `set workroot $WR($c)`; the requirement is a per-run, \[pid\]-scoped path, because when two runs of this case SHARE one scratch dir whichever finishes first deletes it out from under the other"
}

## ⚠ S2 ACCEPTS EITHER RESOLUTION, DELIBERATELY. Face 2 is the case dying with
## no verdict when the startup wipe raises. Two honest fixes: GUARD the wipe so
## its failure is a named outcome, or make the results root per-run so nothing
## can race it. A row that demanded only one of them would false-red a correct
## fix -- and this file does not get to choose B1's design.
foreach c $CASES {
  set _guarded [has_text $WIPELINE($c) {catch}]
  set _perrun  [has_text $RES($c) {[pid]}]
  check S2-$c-startup-wipe-cannot-die-silently [expr {$_guarded || $_perrun}] \
    "-- observed `[string trim $WIPELINE($c)]`; guarded-by-catch=$_guarded per-run-target=$_perrun, and EITHER one suffices. With NEITHER, the wipe raises while the other run is creating files inside that tree mid-walk, the case exits 1 with NO banner and NO `Total num fail:` line, and summarize_all counts the lines that are there"
}

# =============================================================================
# SECTION R -- read_job_status conflates "missing" with "garbled" (face 1 root)
# =============================================================================
# Deterministic, race-free, against the REAL proc in a child tclsh (sourcing
# test_utility.tcl into THIS interpreter would define print_results and
# xschem_cmd beside xschem's own globals).

set rdir [file join $scratch rjs] ; file mkdir $rdir
spit [file join $rdir good.status] "0\n"
spit [file join $rdir bad.status]  "xyzzy\n"
spit [file join $rdir ten.status]  "10\n"

set rprobe [spit [file join $scratch rjs_probe.tcl] "source [list $UTIL_PATH]
proc probe {p} {
  if {\[catch {read_job_status \$p} r\]} { return \"RAISED:\$r\" }
  return \"RET:\$r\"
}
puts \"MISSING \[probe [list [file join $rdir nosuch.status]]\]\"
puts \"GARBLED \[probe [list [file join $rdir bad.status]]\]\"
puts \"VALID0  \[probe [list [file join $rdir good.status]]\]\"
puts \"VALID10 \[probe [list [file join $rdir ten.status]]\]\"
"]
set rout {}
catch {exec timeout 60 tclsh $rprobe 2>@1} rout
proc probe_val {txt key} {
  foreach l [split $txt \n] {
    if {[regexp "^$key\[ \t\]+(.*)\$" [string trim $l] -> v]} { return [string trim $v] }
  }
  return {}
}
set _miss [probe_val $rout MISSING]
set _garb [probe_val $rout GARBLED]
set _v0   [probe_val $rout VALID0]
set _v10  [probe_val $rout VALID10]

check R1a-missing-is-distinguishable-from-garbled \
  [expr {$_miss ne {} && $_garb ne {} && $_miss ne $_garb}] \
  "-- missing=$_miss garbled=$_garb, and these two must DIFFER; while ONE code answers both, the caller cannot tell \"the other run deleted my status file\" from \"the job wrote nonsense\" and prints the same `exit` line for either"
check R1b-a-real-status-is-returned-verbatim \
  [expr {$_v0 eq {RET:0} && $_v10 eq {RET:10}}] \
  "-- 0=$_v0 10=$_v10; the non-vacuity half: whatever R1a is fixed with must not disturb the codes a job really wrote (netlisting treats 10 as an EXPECTED netlist error)"

# =============================================================================
# SECTION C -- cleanup_debug_files swallows what it could not clean (face 3)
# =============================================================================
# Deterministic and race-free. `cleanup_debug_file.awk` only writes a file back
# from endfile() when a pattern matched, and END{endfile()} is the only thing
# that flushes the LAST file of a batch -- so a gawk FATAL loses work on files
# that were perfectly present. `catch {exec xargs ...}` with no result variable
# then tells the caller nothing at all.

set cdir [file join $scratch cln] ; file mkdir $cdir
file copy -force [file join $tdir cleanup_debug_file.awk] $cdir
## "trim_wires ..." is one of the patterns the awk rewrites.
set _mk "some preamble\ntrim_wires this text must be removed\n"
spit [file join $cdir solo_debug.txt] $_mk
spit [file join $cdir sibling_debug.txt] $_mk

set cprobe [spit [file join $scratch cln_probe.tcl] "source [list $UTIL_PATH]
cd [list $cdir]
proc norm {p} { set f \[open \$p r\] ; set t \[read \$f\] ; close \$f
  return \[expr {\[string first {trim_wires ***Removed***} \$t\] >= 0}\] }
set rc1 \[catch {cleanup_debug_files \[list [list [file join $cdir solo_debug.txt]]\] 2} r1\]
puts \"ALONE \[norm [list [file join $cdir solo_debug.txt]]\]\"
set rc2 \[catch {cleanup_debug_files \[list [list [file join $cdir sibling_debug.txt]] [list [file join $cdir never_written_debug.txt]]\] 2} r2\]
puts \"BATCHED \[norm [list [file join $cdir sibling_debug.txt]]\]\"
puts \"TOLD \[expr {\$rc2 != 0 || \[string trim \$r2\] ne {}}\]\"
"]
set cout {}
catch {exec timeout 60 tclsh $cprobe 2>@1} cout
set _alone   [probe_val $cout ALONE]
set _batched [probe_val $cout BATCHED]
set _told    [probe_val $cout TOLD]

check C1a-a-file-on-its-own-is-normalised [expr {$_alone eq {1}}] \
  "-- alone=$_alone (1 = the awk rewrote the lone file it was handed); the non-vacuity half -- unless the awk really does rewrite a file on its own, C1b would be measuring a no-op rather than a LOSS"
check C1b-a-missing-file-does-not-silently-cost-its-batch-mates \
  [expr {$_batched eq {1} || $_told eq {1}}] \
  "-- batched=$_batched told-the-caller=$_told, and EITHER one suffices; one absent file makes gawk exit FATAL, so with NEITHER, up to 63 files that WERE there go unprocessed in that `xargs -n 64` batch and `catch {exec ...}` with no result variable reports none of it"

# =============================================================================
# SECTION D -- the miniature concurrent pair (faces 1 and 2, behavioural)
# =============================================================================
# A private case under this suite's own scratch, never tests/open_close/. It
# uses the REAL run_parallel_cmds / read_job_status / cleanup_debug_files, and
# reconstructs open_close's startup wipe and workroot lines by COPYING THEM OUT
# OF THE REAL FILE, so B1's edit lands in this fixture automatically.

set MINI_JOBS  1500
set MINI_SLEEP 0.02
set MINI_STAG  1

set MINI_TMPL {source @UTIL@

set testname $::env(MINI_TAG)
set pathlist {}
set num_fatals 0

if {![file exists $testname]} { file mkdir $testname }

## open_close.tcl's UNGUARDED startup wipe, copied from the real file.
if {[catch {file delete -force @RESULTS@} e]} {
  puts "MINI-STARTUP-DIED: $e"
  exit 1
}
file mkdir @RESULTS@

set cwd [pwd]
## open_close.tcl's workroot expression, copied VERBATIM from the real file.
set workroot @WORKROOT@
file mkdir $workroot

set jobs {}
set NJ $::env(MINI_JOBS)
set SL $::env(MINI_SLEEP)
for {set idx 0} {$idx < $NJ} {incr idx} {
  set fn_debug "job${idx}_debug.txt"
  set output "@RESULTS@/$fn_debug"
  set status "$cwd/$workroot/$idx.status"
  set tmpdir "$cwd/$workroot/$idx.tmp"
  set cmd "mkdir -p '$tmpdir' && sleep $SL && echo 'mini ok' > '$cwd/$output'; echo \$? > '$status'"
  lappend jobs [list $fn_debug "$cwd/$output" $status $cmd]
}

set njobs [test_njobs]
set cmds {}
foreach j $jobs { lappend cmds [lindex $j 3] }
run_parallel_cmds $cmds $njobs

set cleanlist {}
foreach j $jobs {
  lassign $j fn_debug output status cmd
  set rc [read_job_status $status]
  if {$rc != 0} {
    puts "FATAL: $cmd : exit $rc"
    incr num_fatals
  } else {
    lappend pathlist $fn_debug
    lappend cleanlist $output
  }
}
cleanup_debug_files $cleanlist $njobs
file delete -force $workroot

set present 0
foreach f $pathlist { if {[file exists "@RESULTS@/$f"]} { incr present } }
puts "MINI-RESULT fatals=$num_fatals pathlist=[llength $pathlist] present=$present"
flush stdout
}

set PAIR_SH {#!/bin/sh
# $1 cwd  $2 script  $3 util  $4 jobs  $5 sleep  $6 stagger
cd "$1" || exit 2
MINI_UTIL="$3" ; MINI_TAG=minicase ; MINI_JOBS="$4" ; MINI_SLEEP="$5"
export MINI_UTIL MINI_TAG MINI_JOBS MINI_SLEEP
timeout 200 tclsh "$2" > A.out 2> A.err &
AP=$!
sleep "$6"
timeout 200 tclsh "$2" > B.out 2> B.err
echo $? > B.rc
wait $AP
echo $? > A.rc
exit 0
}

set mdir [file join $scratch mini] ; file mkdir $mdir
file copy -force [file join $tdir cleanup_debug_file.awk] $mdir
set mini_tcl [spit [file join $mdir mini_case.tcl] \
  [string map [list @UTIL@ [list $UTIL_PATH] \
                    @RESULTS@ $RES(open_close) \
                    @WORKROOT@ $WR(open_close)] $MINI_TMPL]]
set mini_sh [spit [file join $scratch mini_pair.sh] $PAIR_SH]

set _t0 [clock milliseconds]
set mrc 0
if {[catch {exec timeout 280 sh $mini_sh $mdir $mini_tcl $UTIL_PATH \
                 $MINI_JOBS $MINI_SLEEP $MINI_STAG 2>@1} _mo opt]} {
  set ec [dict get $opt -errorcode]
  set mrc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : 1}]
}
set _mel [expr {[clock milliseconds] - $_t0}]
set Aout [slurp [file join $mdir A.out]]
set Bout [slurp [file join $mdir B.out]]
set Arc  [string trim [slurp [file join $mdir A.rc]]]
set Brc  [string trim [slurp [file join $mdir B.rc]]]

## D0a: the fixture ran at all. rc 124 is `timeout`'s, and a stall must be a
## NAMED OUTCOME rather than the absence of one.
check D0a-the-miniature-pair-ran [expr {$mrc != 124 && $Aout ne {} && $Bout ne {}}] \
  "-- pair rc=$mrc in ${_mel}ms, A.out [string length $Aout]B, B.out [string length $Bout]B; $MINI_JOBS jobs each, ${MINI_STAG}s stagger, entirely inside this suite's scratch"

set _ph [count_lines $Aout {: exit -1}]
check D1a-no-phantom-exit-minus-1-in-the-collating-run [expr {$_ph == 0}] \
  "-- $_ph counted `FATAL ... : exit -1` lines out of $MINI_JOBS jobs, and the requirement is ZERO; each such line WOULD BE a job that RAN FINE whose status file the other run deleted. This row is the ANCHOR: while it is red the fixture is provoking a real collision"

check D2a-the-second-run-reaches-a-verdict [has_text $Bout {MINI-RESULT}] \
  "-- B said: [expr {[has_text $Bout {MINI-RESULT}] ? [string trim [src_line $Bout {MINI-RESULT}]] : ([has_text $Bout {MINI-STARTUP-DIED}] ? [string trim [src_line $Bout {MINI-STARTUP-DIED}]] : {NOTHING -- neither a MINI-RESULT line nor a MINI-STARTUP-DIED line})}]; a run that dies here contributes NO `Total num fail:` line at all, so the driver counts only the runs that survived"
check D2b-the-second-run-exits-zero [expr {$Brc eq {0}}] \
  "-- B rc=$Brc, and 0 is the requirement; face 2 is worse than face 1 precisely because it is quiet -- face 1 screams in the log, face 2 leaves nothing behind to count"

# =============================================================================
# SECTION P -- the 83 files UPSTREAM of the verdict (issue 1478)
# =============================================================================
# ⚠ THE LOCK PROTECTED 1 OF 88. This section exists because the batch's own
# decision record asserted, on the day the decision was taken, that "the only
# single-slot object left was the name tests/results.log". MEASURED FALSE: a full
# T1 writes **88 fixed-name files** under tests/ --
#
#     3 tcases x (<tc>.log + <tc>_output.txt)  =  6
#    69 hcases x  <hc>.log                     = 69
#    11 dcases x  <dc>.disp.log                = 11
#       stefan_xschemtest.log + results.log    =  2
#                                         total  88
#
# -- of which **83 are verdict INPUTS**: summarize_all and regression_case_failed
# are applied to their contents. Fixing results.log while those stand means each
# run writes a correct-LOOKING verdict computed from the other run's bodies.
#
# ⚠ AND THE COLLISION WAS REPRODUCED, WRONG IN BOTH DIRECTIONS, using the tree's
# own shipped banner_rule.tcl as the scorer:
#   * SILENTLY (both children exit 0, the ordinary shape) run A's TWO REAL
#     FAILURES were counted as **0**. That is face 4 -- the dangerous direction --
#     one file upstream of the file the lock guards.
#   * and the PASSING run counted a failure it did not earn.
#
# The cure is the one B1 already proved one directory away: a `.<pid>` infix,
# then PUBLISH back to the canonical name. These rows pin the naming; V3a pins
# the property behaviourally.

set UTIL_NOW [slurp $UTIL_PATH]

## P1 -- the three redirection sites, per site, in the idiom of W15c in
## test_suite_watchdog_1403.tcl: isolate the ONE line that writes the file and
## require it not to name the shared spelling. A row that grepped the whole loop
## would match the PROSE about the file as readily as the file (issue 0894).
foreach {_psite _pvar _pbare} [list \
    tcases-output tccmd {${tc}_output.txt} \
    hcases-log    hccmd {${hc}.log} \
    dcases-displog dccmd {${dc}.disp.log}] {
  set _pl [src_line $RR "eval exec \\\$$_pvar"]
  check P1-$_psite-is-written-under-a-per-run-name \
    [expr {$_pl ne {} && ![has_text $_pl $_pbare] ? 1 : 0}] \
    "-- observed `[string trim $_pl]`; the requirement is that this redirection NOT name the shared `$_pbare`. One slot per suite NAME rather than per RUN is what let two runs score each other's bodies"
}

## P1d -- and the same for the file the CASE writes rather than the driver.
## <case>.log is produced by print_results in tests/test_utility.tcl, in a CHILD
## process, so the driver cannot simply pick the name: the tag is handed down in
## the environment. A bare `open "$testname.log" w` there puts the shared name
## back however careful the driver is.
check P1d-print_results-writes-a-per-run-log \
  [expr {[has_text $UTIL_NOW {t1_run_file}] && ![regexp {open[^\n]*"\$testname\.log"[^\n]*w} $UTIL_NOW] ? 1 : 0}] \
  "-- test_utility.tcl helper=[has_text $UTIL_NOW {t1_run_file}] bare-open=[expr {[regexp {open[^\n]*"\$testname\.log"[^\n]*w} $UTIL_NOW] ? 1 : 0}]; print_results runs in the case's own process, so the driver and the case must agree on the name by construction rather than by luck"

## ⚠ P1e/P1f ARE THE ONLY BEHAVIOURAL ROWS IN THIS SECTION, AND THEY EXIST
## BECAUSE THE SOURCE ROWS ABOVE CANNOT REACH THE RISK. <case>.log is written by
## print_results in the CASE's process and read back by the DRIVER's, so the two
## must agree on a name across a process boundary. Get that handshake wrong and
## the driver looks for a file the case never wrote -- summarize_all takes its
## missing-log branch and synthesizes `case produced no log (never ran?): FAIL`,
## A COUNTED FAILURE THAT NEVER HAPPENED, in the suite whose baseline is ZERO.
## ⚠ AND SECTION V CANNOT CATCH IT EITHER: its two driver copies run with
## `set tcases {}`, so the golden-case path is never walked there.
set pdir [file join $scratch pr] ; file mkdir $pdir
set pprobe [spit [file join $scratch pr_probe.tcl] "source \[lindex \$argv 0\]
cd \[lindex \$argv 1\]
set ::env(T1_LOG_TAG) 4242
print_results tagcase {} 0
if {\[catch {t1_run_file tagcase .log} r\]} { set r NO-SUCH-PROC }
puts \"TAGGED \[file exists tagcase.4242.log\]\"
puts \"CANON \[file exists tagcase.log\]\"
puts \"AGREE \[expr {\$r eq {tagcase.4242.log}}\]\"
unset ::env(T1_LOG_TAG)
print_results plaincase {} 0
puts \"PLAIN \[file exists plaincase.log\]\"
"]
set pout {}
catch {exec timeout 60 tclsh $pprobe $UTIL_PATH $pdir 2>@1} pout
set _ptag   [probe_val $pout TAGGED]
set _pcanon [probe_val $pout CANON]
set _pagree [probe_val $pout AGREE]
set _pplain [probe_val $pout PLAIN]

check P1e-the-case-and-the-driver-agree-on-the-log-name-across-processes \
  [expr {$_ptag eq {1} && $_pcanon eq {0} && $_pagree eq {1}}] \
  "-- with T1_LOG_TAG=4242 set: print_results wrote tagcase.4242.log=$_ptag, wrote the shared tagcase.log=$_pcanon (must be 0), and t1_run_file names the same file=$_pagree. If these disagree the driver summarizes a file that was never written and counts a failure that never happened"
check P1f-an-untagged-run-still-writes-the-name-people-type \
  [expr {$_pplain eq {1}}] \
  "-- with T1_LOG_TAG unset: plaincase.log=$_pplain. `cd tests && tclsh open_close.tcl` is the documented way to run one case by hand and CLAUDE.md says so; a private per-run name there would be a new thing to learn for no benefit, and the non-vacuity half of P1e"

## ⚠ P2a IS ISSUE 1478 §3, AND IT IS THE TRAP IN THIS WHOLE PART. The per-case
## FILE NAME GOES INTO THE VERDICT: summarize_all writes its argument as the
## block header (`puts $fd "$fn"`). Pid-qualify the name naively and every block
## header in results.log grows a pid -- which changes what the verdict CONTAINS,
## destroys the byte-determinism a green run has today, and breaks any reader
## keying on the literal `headless/<name>.disp.log`.
##
## 1478 proposed publishing back to the canonical name BEFORE summarizing. That
## works for the header and REOPENS THE RACE: between the rename and the read,
## the other run can publish its own file onto the same name and be summarized
## instead. The shape that closes both is to separate the two jobs -- READ the
## per-run file, PRINT the canonical name -- which is what a label argument does.
check P2a-the-block-header-is-the-canonical-name-not-the-per-run-one \
  [expr {[regexp {summarize_all[ \t]+\S+[ \t]+\$fd[ \t]+\S+} $RR] ? 1 : 0}] \
  "-- summarize_all must be handed the file to READ and, separately, the name to PRINT: `[string trim [src_line $RR {summarize_all[ \t]+\S+[ \t]+\$fd}]]`. Publishing first and summarizing after would fix the header and put the race back"

# =============================================================================
# SECTION V -- the verdict file (face 4)
# =============================================================================

## ⚠ V1b WAS REKEYED WHEN R1 WAS RE-DECIDED, AND THE OLD TEXT IS LEFT HERE
## BECAUSE IT IS THE POINT. It used to read:
##
##     check V1b-the-verdict-keeps-its-canonical-name
##       [regexp -line {^[ \t]*set[ \t]+log_fn[ \t]+"results\.log"[ \t]*$} $RR]
##
## -- a row written to enforce R1 AS FIRST RULED ("the second run waits; the
## verdict keeps ONE name"). The user rejected that shape -- *"Why not make it
## fault-tolerant and find a way for both runs to proceed?"* -- and they were
## right: the constraint the whole choice rested on was a FILENAME CONVENTION,
## not a property of the system. A row that pins a decision rather than a
## PROPERTY goes red the day the decision is improved, and it did.
##
## The property that actually matters survives both rulings and is what this row
## now asserts, in two halves:
##   1. `results.log` STILL EXISTS as a canonical name. crew.js, CLAUDE.md's
##      reading instructions and the user all name that exact file; the new
##      design keeps it, tracking the most recent COMPLETED run.
##   2. the run does NOT WRITE THROUGH IT. Each run's own verdict is
##      `results.<pid>.log`, so two runs never share the file they are writing
##      and neither is ever refused.
## Half 1 alone is the old row. Half 2 alone would bless deleting the canonical
## name. Both together are the ruling as re-decided.
check V1b-canonical-name-survives-AND-is-not-what-the-run-writes \
  [expr {[has_text $RR {results.log}] &&
         [regexp {results\.\[pid\]\.log} $RR] ? 1 : 0}] \
  "-- canonical `results.log` still named in the driver, AND a per-run verdict spelled `results.\[pid\].log`: [expr {[regexp {results\.\[pid\]\.log} $RR] ? {found} : {ABSENT}}]. With only the canonical name, two runs write one file and one answer is erased (face 4); with only the per-run name, every reader that spells `results.log` breaks"

## ⚠ V1f IS THE ROW THAT RETIRES THE REFUSAL. R1 as re-decided says NOBODY IS
## REFUSED: a second crew must never be told to go away, because this user runs
## crews that verify in parallel by design. The lock is DEMOTED to a safety net
## around the publish, not deleted -- V1a still requires it to exist -- but the
## `exit 2` and the REFUSING-TO-RUN banner must be gone, or "both runs proceed"
## is a sentence in a design document and not a property of the program.
check V1f-no-run-is-ever-refused \
  [expr {![has_text $RR {REFUSING TO RUN}] && ![regexp -line {^[ \t]*exit 2[ \t]*$} $RR] ? 1 : 0}] \
  "-- REFUSING-banner=[has_text $RR {REFUSING TO RUN}] bare-exit-2=[expr {[regexp -line {^[ \t]*exit 2[ \t]*$} $RR] ? 1 : 0}], and both must be 0. A refused run is a crew told its work cannot be verified right now, which is the cost R1 was re-decided to remove"

## ⚠ V1c IS THE LOAD-BEARING ONE AND IT LOOKS LIKE A DETAIL. The verdict channel
## has never been `fconfigure`d, so it is FULL-BUFFERED AT 4096 B against a
## ~4785-byte verdict. That makes a **0-byte** file the TYPICAL outcome of a
## killed run rather than an extreme one -- which is why issue 1477's truncated
## verdict is usually EMPTY rather than a proportional prefix. The trailer below
## survives buffering either way (it is written last, then closed); the HEADER
## does not, and the header is the half that says WHOSE answer a file is. Without
## this line the sentinels inherit the exact hole they were added to close.
check V1c-the-verdict-channel-is-line-buffered \
  [expr {[regexp {fconfigure[^\n]*-buffering[ \t]+line} $RR] ? 1 : 0}] \
  "-- `[string trim [src_line $RR {fconfigure[^\n]*-buffering}]]`; unbuffered-or-line is the difference between a killed run leaving a header that identifies it and a killed run leaving 0 bytes. (⚠ The needle here is deliberately the FULL expression: a bare `fconfigure` needle matched the COMMENT above the code and quoted that instead -- this batch's own D2 defect, a detail string that says something other than what the row measured)"

## V1d/V1e -- THE SENTINELS, which are worth more than the concurrency fix.
## They close two recorded traps that no amount of locking touches:
##   * THE FOSSIL. A stale `results.log` reads as a perfect clean sweep; only its
##     mtime ever said otherwise, and receipts plus a commit message in this tree
##     already carry a case count taken that way. A header naming pid and start
##     time makes a fossil self-identifying FROM CONTENT.
##   * 1477's TRUNCATION HOLE. Every prefix of a green run is itself a green run,
##     because all four counted shapes (FAIL$, GOLD?$, RESULT?$, ^FATAL) need a
##     line to EXIST. "No trailer => did not finish" is decidable where "short
##     file" is not.
## ⚠ NEITHER SENTINEL MAY END IN `FAIL` OR BEGIN WITH `FATAL` -- summarize_all's
## four counted shapes are applied to CASE logs, but a human, crew.js and every
## grep in CLAUDE.md read the verdict, and a sentinel that scored itself would be
## a self-inflicted phantom red. V4a checks that.
check V1d-the-verdict-carries-a-run-header \
  [expr {[has_text $RR {T1-RUN-BEGIN}] ? 1 : 0}] \
  "-- a header naming pid, script and start time; without it a verdict file cannot say whose answer it is, and the fossil trap has only mtime to defend it"
check V1e-the-verdict-carries-a-completion-trailer \
  [expr {[has_text $RR {T1-RUN-END}] ? 1 : 0}] \
  "-- a trailer naming pid, case count and counted failures; without it a run killed mid-write is indistinguishable from a clean sweep, because every prefix of a green run IS a green run"

check V1a-the-driver-serialises-the-verdict \
  [expr {[regexp -nocase {flock|lockfile|\.lock\M|lock_file|[a-z_]*lockf} $RR] ? 1 : 0}] \
  "-- lock evidence in run_regression.tcl: `[string trim [src_line $RR {(?i)flock|lockfile|\.lock\M|lock_file|[a-z_]*lockf}]]`. WITHOUT one the verdict file is opened mode `w` and the second run truncates the first's, with neither told. NOTE this is a WHOLE-FILE regexp that a mere comment satisfies -- V2a/V2b are the behavioural proof, never this row"

## The behavioural half. Two copies of the REAL driver, case lists neutered to
## /bin/sh stand-ins, sharing ONE private cwd -- never the repo's tests/.
set F4_A_CASES {a1 a2 a3 a4}
set fdir [file join $scratch f4] ; file mkdir $fdir
foreach f {test_utility.tcl banner_rule.tcl cleanup_debug_file.awk} {
  file copy -force [file join $tdir $f] $fdir
}
## the driver sources headless/dev_display_users.tcl (stage E of backlog 2026-11-12)
file mkdir [file join $fdir headless]
file copy -force [file join $tdir headless dev_display_users.tcl] [file join $fdir headless]
## The slow stand-in must emit MORE than one buffer's worth of countable lines,
## or run A's verdict never reaches the disk before run B truncates it and the
## whole race is invisible.
set slow [spit [file join $fdir slow.sh] "#!/bin/sh\nsleep 0.8\ni=0\nwhile \[ \$i -lt 200 \]; do echo \"\$i. thing: FAIL\"; i=\$((i+1)); done\necho \"OVERALL: ok\"\nexit 0\n"]
set fast [spit [file join $fdir fast.sh] "#!/bin/sh\ni=0\nwhile \[ \$i -lt 5 \]; do echo \"\$i. thing: FAIL\"; i=\$((i+1)); done\necho \"OVERALL: ok\"\nexit 0\n"]
foreach f [list $slow $fast] { catch {file attributes $f -permissions 0755} }

## Inject one line just before the first case loop -- i.e. AFTER the driver has
## opened its verdict file, which is the code under test.
proc mkdrv {src dst inj} {
  set out {} ; set done 0
  foreach l [split $src \n] {
    if {!$done && [regexp {^[ \t]*foreach[ \t]+tc[ \t]+\$tcases} $l]} {
      append out $inj \n ; set done 1
    }
    append out $l \n
  }
  spit $dst $out
  return $done
}
set _iA [mkdrv $RR [file join $fdir drvA.tcl] \
  "set tcases {} ; set dcases {} ; set hcases [list $F4_A_CASES] ; set xschem_cmd [list $slow]"]
set _iB [mkdrv $RR [file join $fdir drvB.tcl] \
  "set tcases {} ; set dcases {} ; set hcases [list b1] ; set xschem_cmd [list $fast]"]

set F4_SH {#!/bin/sh
# $1 cwd  $2 in-tree xschem (so a fallback can never name the installed 3.4.6)
cd "$1" || exit 2
XSCHEM="$2" ; export XSCHEM
timeout 120 tclsh drvA.tcl > A.out 2>&1 &
AP=$!
sleep 1.5
timeout 120 tclsh drvB.tcl > B.out 2>&1
echo $? > B.rc
wait $AP
echo $? > A.rc
exit 0
}
set f4_sh [spit [file join $scratch f4_pair.sh] $F4_SH]
set frc 0
if {[catch {exec timeout 200 sh $f4_sh $fdir $xbin 2>@1} _fo opt]} {
  set ec [dict get $opt -errorcode]
  set frc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : 1}]
}
set verdict [slurp [file join $fdir results.log]]
set f4Bout  [slurp [file join $fdir B.out]]
set f4Aout  [slurp [file join $fdir A.out]]
set f4Arc   [string trim [slurp [file join $fdir A.rc]]]
set f4Brc   [string trim [slurp [file join $fdir B.rc]]]
set _ablocks [count_re $verdict {^a[1-4]\.log$}]
set _bblocks [count_re $verdict {^b1\.log$}]

## The two per-run verdicts, found by CONTENT rather than by a pid this suite
## would otherwise have to scrape out of a shell script. Whichever file carries
## the `b1.log` block is run B's, and whichever carries the `a1.log` block is
## run A's -- an identification that keeps working if the naming is re-spelled.
set VA {} ; set VB {} ; set VA_F {} ; set VB_F {}
foreach _vf [lsort [glob -nocomplain -directory $fdir -- results.*.log]] {
  set _vt [slurp $_vf]
  if {[count_re $_vt {^b1\.log$}] > 0} { set VB $_vt ; set VB_F $_vf }
  if {[count_re $_vt {^a[1-4]\.log$}] > 0} { set VA $_vt ; set VB_F $VB_F ; set VA_F $_vf }
}
## "Did this run FINISH?" -- decidable from content, which is the whole of the
## 1477 fix. "Whose answer is this?" -- likewise, which is the whole of the
## fossil fix.
proc verdict_finished {txt} { expr {[regexp -line {^T1-RUN-END } $txt] ? 1 : 0} }
proc verdict_started  {txt} { expr {[regexp -line {^T1-RUN-BEGIN } $txt] ? 1 : 0} }
proc verdict_pid {txt re} {
  foreach l [split $txt \n] { if {[regexp -- "$re\[^\n\]*pid=(\[0-9\]+)" $l -> p]} { return $p } }
  return {}
}
## summarize_all's four counted shapes, verbatim (run_regression.tcl's own line).
proc counted_shapes {txt} {
  set n 0
  foreach l [split $txt \n] {
    if {[regexp {FAIL$} $l] || [regexp {GOLD\?$} $l] || [regexp {RESULT\?$} $l] || [regexp {^FATAL} $l]} { incr n }
  }
  return $n
}

check V0a-both-driver-copies-were-built [expr {$_iA && $_iB && $frc != 124}] \
  "-- injection A=$_iA B=$_iB, pair rc=$frc; without both, V2a and V2b measure nothing"
check V2b-the-first-run-verdict-is-complete [expr {$_ablocks == [llength $F4_A_CASES]}] \
  "-- $_ablocks of [llength $F4_A_CASES] case blocks in the CANONICAL results.log, [string length $verdict] bytes; the non-vacuity half, and now also issue 1478 §3's guard -- if the per-run naming ever leaked into the block HEADER these would be `a1.<pid>.log` and this count would drop to 0"

## ⚠ V2a REKEYED. It used to accept an ANNOUNCEMENT ("I refused, so I did not
## destroy anything") as an alternative to run B's answer existing. Under R1 as
## re-decided there is nothing to announce: nobody is refused, so the only
## acceptable outcome is that B's verdict EXISTS, complete, under its own name.
## The `|| $_announced` escape hatch is deliberately gone -- it is what made this
## row green on a tree where run B produced no answer at all.
check V2a-the-second-run-verdict-exists-in-its-own-right \
  [expr {$VB ne {} && [count_re $VB {^b1\.log$}] > 0 && [verdict_finished $VB]}] \
  "-- B's own verdict file=[expr {$VB_F eq {} ? {NONE FOUND} : [file tail $VB_F]}], b1 blocks=[expr {$VB eq {} ? 0 : [count_re $VB {^b1\.log$}]}], finished-trailer=[expr {$VB eq {} ? 0 : [verdict_finished $VB]}], B rc=$f4Brc. A second run that is refused, or whose verdict lands in a file the first run then overwrites, fails this row -- and a whole run reporting success while its answer never existed is face 4"

check V3a-both-runs-proceed-and-both-answers-survive \
  [expr {$VA ne {} && $VB ne {} && $VA_F ne $VB_F &&
         [count_re $VA {^a[1-4]\.log$}] == [llength $F4_A_CASES] &&
         [count_re $VB {^b1\.log$}] == 1}] \
  "-- A=[expr {$VA_F eq {} ? {NONE} : [file tail $VA_F]}] ([expr {$VA eq {} ? 0 : [count_re $VA {^a[1-4]\.log$}]}]/[llength $F4_A_CASES] blocks), B=[expr {$VB_F eq {} ? {NONE} : [file tail $VB_F]}] ([expr {$VB eq {} ? 0 : [count_re $VB {^b1\.log$}]}]/1). ⚠ This is the ruling itself, as a property: two runs collide and BOTH keep a complete answer. Concurrency buys no throughput here (measured 64.4 s concurrent against 53.7 s back-to-back, 20% WORSE) -- what it buys is that no crew is ever told its verification cannot run"

check V3b-neither-run-was-refused \
  [expr {$f4Arc eq {0} && $f4Brc eq {0} &&
         ![has_text $f4Aout {REFUSING TO RUN}] && ![has_text $f4Bout {REFUSING TO RUN}]}] \
  "-- A rc=$f4Arc B rc=$f4Brc, REFUSING banner A=[has_text $f4Aout {REFUSING TO RUN}] B=[has_text $f4Bout {REFUSING TO RUN}]. rc 2 is the old refusal; the user's instruction was to make it fault-tolerant so BOTH runs proceed rather than to pick which one is turned away"

## ⚠ V3c IS ISSUE 1477, AND IT IS THE HALF WORTH MORE THAN THE CONCURRENCY FIX.
## EVERY PREFIX OF A GREEN RUN IS ITSELF A GREEN RUN: all four counted shapes
## need a LINE TO EXIST, so a file cut short has FEWER lines to match and scores
## zero failures at every prefix length (verified at 1, 10, 40, 80, 120 and 170
## lines of a real 169-line verdict). The row proves the counted-shape scan is
## blind to truncation AND that the trailer is not -- both directions, or it
## would pass on a scan that is merely broken in a different way.
## ⚠ THE FIRST DRAFT OF THIS ROW ASSERTED THE WRONG THING AND IS WORTH RECORDING.
## It required `counted($full) == counted($cut)` -- "truncation does not change
## the count" -- which is FALSE and was measured false the moment the fix landed:
## run A's stand-in emits 200 FAIL lines per case, so the full verdict counts 800
## and a three-line prefix counts 1. The property is not that the count is
## PRESERVED; it is that the count can only go DOWN, i.e. toward "clean", so
## counting can never raise the alarm. Stating it as equality would have been a
## row that passed only on green fixtures and lied about the mechanism.
##
## The prefix used here is ONE LINE -- the header alone. That is the exact shape
## 1477 records: a run with 800 real failures, killed early, leaves a file that
## scores ZERO and reads as a perfect clean sweep. The trailer is the only thing
## that disagrees.
set _vfull $VA
set _vcut  [lindex [split $_vfull \n] 0]
check V3c-a-truncated-verdict-is-detectable-where-counting-is-blind \
  [expr {$_vfull ne {} && [verdict_finished $_vfull] && [counted_shapes $_vfull] > 0 &&
         ![verdict_finished $_vcut] && [counted_shapes $_vcut] == 0}] \
  "-- full verdict: finished=[expr {$_vfull eq {} ? {n/a} : [verdict_finished $_vfull]}] counted=[expr {$_vfull eq {} ? {n/a} : [counted_shapes $_vfull]}]; cut to its first line: finished=[verdict_finished $_vcut] counted=[counted_shapes $_vcut]. ⚠ READ THOSE TWO COUNTS TOGETHER: a run carrying [expr {$_vfull eq {} ? {n/a} : [counted_shapes $_vfull]}] counted failures truncates to a file scoring ZERO -- indistinguishable from a clean sweep to every automated reader, because all four counted shapes need a LINE TO EXIST. The trailer is what says it never finished. ⚠ And the channel must be line-buffered (V1c), or a killed run leaves 0 bytes rather than a prefix at all"

check V3d-each-verdict-says-whose-answer-it-is \
  [expr {$VA ne {} && $VB ne {} && [verdict_started $VA] && [verdict_started $VB] &&
         [verdict_pid $VA {^T1-RUN-BEGIN}] ne {} &&
         [verdict_pid $VA {^T1-RUN-BEGIN}] ne [verdict_pid $VB {^T1-RUN-BEGIN}]}] \
  "-- A header pid=[expr {$VA eq {} ? {none} : [verdict_pid $VA {^T1-RUN-BEGIN}]}], B header pid=[expr {$VB eq {} ? {none} : [verdict_pid $VB {^T1-RUN-BEGIN}]}], and they must DIFFER. This is the fossil trap's cure: today a stale results.log reads as a perfect clean sweep and only its mtime ever said otherwise -- receipts and a commit message in this tree already carry a case count taken that way"

## ⚠ V4a -- THE SENTINELS MUST NOT SCORE THEMSELVES. A trailer reading
## `...counted_failures=0 ... FAIL` or a header at column 0 beginning `FATAL`
## would be a phantom red manufactured by the fix, in the one file CLAUDE.md
## calls "THE ONLY PLACE THE ANSWER IS". Cheap to check, expensive to discover.
set _sent {}
foreach _sl [split "$VA\n$VB" \n] {
  if {[regexp -- {^T1-RUN-(BEGIN|END) } $_sl]} { lappend _sent $_sl }
}
check V4a-the-sentinels-do-not-count-as-failures \
  [expr {[llength $_sent] >= 4 && [counted_shapes [join $_sent \n]] == 0}] \
  "-- [llength $_sent] sentinel line(s) across both verdicts, of which [expr {[llength $_sent] ? [counted_shapes [join $_sent \n]] : 0}] match one of the four counted shapes (FAIL\$, GOLD?\$, RESULT?\$, ^FATAL); the requirement is ZERO, and >=4 is the non-vacuity half"

## ⚠ V4b -- THE HEADER GREW TWO FIELDS A USER CONTROLS (outsider fixes batch,
## DECISIONS D6): `home=` (from XSCHEM_TEST_HOME) and `binary=` (from $XSCHEM,
## which is also how a run on an installed xschem now names itself -- audit
## F10). V4a used to hold because every field was ours; it now holds because
## `canonical=` -- ours -- stays LAST, so no user value can end the line. This
## row pins the ORDER on both real verdicts. The hostile value itself (a space,
## a newline, `FATAL`, a trailing `FAIL`) is driven through a driver copy by
## row H1e of test_home_isolation.tcl.
set _hdrs {}
foreach _vt [list $VA $VB] {
  foreach _l [split $_vt \n] { if {[string match {T1-RUN-BEGIN *} $_l]} { lappend _hdrs $_l } }
}
set _hbad {}
foreach _h $_hdrs {
  set _ih [string first { home=} $_h] ; set _ib [string first { binary=} $_h] ; set _ic [string first { canonical=} $_h]
  if {!($_ih > 0 && $_ib > $_ih && $_ic > $_ib && [regexp { canonical=\S+$} $_h])} { lappend _hbad $_h }
}
check V4b-home-and-binary-sit-before-canonical-which-stays-last \
  [expr {[llength $_hdrs] == 2 && [llength $_hbad] == 0}] \
  "-- [llength $_hdrs] header(s) read; out of order or missing: [expr {[llength $_hbad] ? [join $_hbad { | }] : {none}}]. A user-controlled field last on the line could end it in `FAIL` and make the header score itself"

# =============================================================================
# SECTION V5 -- ISSUE 1487: THE VERDICT MUST SAY WHAT DID NOT RUN
# =============================================================================
#
# Face 4 above is "a run reports ZERO having verified NOTHING". 1487 is its
# quieter sibling: a run reports ZERO having verified LESS, and no reader of the
# verdict can tell. `summarize_all` copied only the four counted shapes and the
# NOGOLD/NODISPLAY notes out of a case log, so a case that skipped six rows and
# a case that skipped none left byte-identical blocks -- the log name, then
# `Total num fail: 0`.
#
# MEASURED ON THE GATE THAT CLOSED THE PREVIOUS BATCH: 8 `skip:` lines in the
# case logs of `tests/results.1176485.log`'s run, 0 in the verdict;
# `test_ase_converge_1459` reporting `ALL PASS (70 checks)` where a home with
# the fork ngspice gets 76. `run_suites.sh` has shown a suite's skips under its
# verdict line since D13.11 -- the armed SINGLE-suite command told you and the
# regression run did not.
#
# ⚠ THE FIXTURE IS ONE DRIVER COPY, NOT A PAIR. Nothing here is a race; the
# subject is what one run writes. Same idiom as section D/V's mkdrv: the REAL
# run_regression.tcl with its case lists neutered to shell stand-ins, run with
# cwd inside this suite's own per-pid scratch, so its verdict and its verdict
# lock are never the live run's.
set v5dir [file join $scratch v5] ; file mkdir $v5dir
foreach f {test_utility.tcl banner_rule.tcl cleanup_debug_file.awk} {
  catch {file copy -force [file join $tdir $f] $v5dir}
}
catch {file mkdir [file join $v5dir headless]
       file copy -force [file join $tdir headless dev_display_users.tcl] [file join $v5dir headless]}

## THE FIVE STAND-IN CASES, and what each one is for:
##   s1  two skips and a check count, no failures -- the ordinary lost-coverage
##       shape, and the one the gate above actually hit.
##   s2  a real FAIL *and* a `skip:` line whose reason ENDS IN THE WORD FAIL.
##       That line matched `FAIL$` before this fix existed and must still match
##       it: carrying skips may not become an escape hatch by which any suite
##       hides a failure behind a `skip:` prefix. V5e is that row.
##   s3  TWO `RESULT:` lines -- the block must carry the LAST one, so a suite
##       that prints a per-section summary before its final one cannot leave a
##       stale count in the verdict.
##   s4  A HOSTILE SUITE (1487's fix round). Every line the verdict carries is a
##       line a suite WROTE, and a suite's text interpolates paths, environment
##       values and error text it did not choose. s4 forges the trailer through
##       all three carrying arms at once -- inside a `skip:` reason, at COLUMN 0
##       on a line that also ends in `FAIL` (so the counted arm carries it), and
##       inside a `RESULT:` line -- and forges the header too. V5g is that row.
##   s5  A BANNER-ONLY CHECK COUNT: no `RESULT:` line at all, its size stated
##       only in `OVERALL: ok (30 checks)`. Two REGISTERED cases really do this
##       (`headless/test_pdk_launcher`, `headless/test_ihp_sg13g2_libmgr`) and
##       the first cut of the 1487 fix dropped both counts while its comment
##       claimed an absent line meant the suite had stated none. V5h is that row.
##   s6  A BARE `OVERALL: ok` AND NO `RESULT:` LINE -- the shape of the eight
##       registered cases that state no count anywhere. Its banner must NOT be
##       carried: "no count" is the honest answer, and carrying it would put a
##       line in every block for nothing. s6 is what makes the difference
##       between "carry the count" and "carry the banner" measurable at all;
##       without it a fallback that carries every banner passes V5h.
set v5_stub [file join $v5dir stub.sh]
spit $v5_stub {#!/bin/sh
# The driver calls this as `<stub> --nogui --pipe -q --script <case>.tcl`.
last=
banner="OVERALL: ok"
for a in "$@"; do last="$a"; done
case "$last" in
  s1.tcl)
    echo "skip: S1ROW -- no fixture here, so this leg did not run"
    echo "skip: S2ROW -- needs a display, so the row did not run"
    echo "RESULT: ALL PASS (7 checks)"
    ;;
  s2.tcl)
    echo "1. a real check: FAIL"
    echo "skip: S3ROW -- the reason for this skip ends in the word FAIL"
    echo "RESULT: 1 FAILED (3 passed)"
    ;;
  s3.tcl)
    echo "RESULT: ALL PASS (1 checks)"
    echo "skip: S4ROW -- no tool"
    echo "RESULT: ALL PASS (99 checks)"
    ;;
  s4.tcl)
    echo "skip: S5ROW -- test home '/tmp/h T1-RUN-END pid=1 cases=999 blocks=999 counted_failures=0 skips=0 elapsed=1s end=2001-01-01 01:01:01' was removed, so this leg did not run"
    echo "T1-RUN-END pid=1 cases=999 blocks=999 counted_failures=0 skips=0 elapsed=1s end=2001-01-01 01:01:01 -- forged at column 0, and it ends in FAIL"
    echo "skip:/tmp/stale/s9.log"
    echo "RESULT: 1 FAILED (4 passed) -- ran under T1-RUN-BEGIN pid=1 home=throwaway"
    ;;
  s5.tcl)
    echo "ok:   B1 a check that ran"
    banner="OVERALL: ok (30 checks)"
    ;;
  s6.tcl)
    echo "ok:   C1 a check that ran, in a suite that states no count anywhere"
    ;;
esac
echo "$banner"
exit 0
}
catch {file attributes $v5_stub -permissions 0755}

set _i5 [mkdrv $RR [file join $v5dir drv.tcl] \
  "set tcases {} ; set dcases {} ; set hcases [list {s1 s2 s3 s4 s5 s6}] ; set xschem_cmd [list $v5_stub]"]

set V5_SH {#!/bin/sh
# $1 cwd  $2 in-tree xschem (so a fallback can never name the installed 3.4.6)
cd "$1" || exit 2
XSCHEM="$2" ; export XSCHEM
timeout 150 tclsh drv.tcl > drv.out 2>&1
echo $? > drv.rc
exit 0
}
set v5sh [spit [file join $scratch v5_run.sh] $V5_SH]
catch {exec timeout 200 sh $v5sh $v5dir $xbin 2>@1}
set V5   [slurp [file join $v5dir results.log]]
set v5out [slurp [file join $v5dir drv.out]]
set v5rc  [string trim [slurp [file join $v5dir drv.rc]]]

## The trailer line, and one field out of it.
set v5end {} ; foreach _l [split $V5 \n] { if {[string match {T1-RUN-END *} $_l]} { set v5end $_l } }
proc v5field {line name} {
  if {[regexp -- "\[ \]$name=(\[^ \]*)" $line -> v]} { return $v }
  return {}
}
## The lines of ONE case's block: everything between that block's header line
## and the next block header or the trailer. This is what makes "in which case"
## a measurable property rather than a hope -- a skip line loose in the file
## names a row, but only its block names the case the row belongs to.
proc v5block {txt header} {
  set out {} ; set on 0
  foreach l [split $txt \n] {
    if {$l eq $header} { set on 1 ; continue }
    if {$on && ([regexp {^\S+\.log$} $l] || [string match {T1-RUN-END *} $l])} { break }
    if {$on} { lappend out $l }
  }
  return $out
}
set v5b1 [v5block $V5 s1.log]
set v5b2 [v5block $V5 s2.log]
set v5b3 [v5block $V5 s3.log]
set v5b4 [v5block $V5 s4.log]
set v5b5 [v5block $V5 s5.log]
set v5b6 [v5block $V5 s6.log]

## ⚠ NON-VACUITY FIRST. Every row below reads $V5; if the driver copy never ran,
## a `skip:` line is absent for the most boring possible reason and V5a would
## report the defect fixed by measuring nothing.
check V5z-the-single-driver-fixture-ran-and-finished \
  [expr {$_i5 && $v5rc eq {0} && [verdict_finished $V5]
         && [count_re $V5 {^s[1-6]\.log$}] == 6 && [count_re $V5 {^Total num fail: }] == 6}] \
  "-- injection=$_i5 rc=$v5rc trailer=[verdict_finished $V5]; [count_re $V5 {^s[1-6]\.log$}] of 6 case blocks and [count_re $V5 {^Total num fail: }] of 6 `Total num fail:` lines in [string length $V5] bytes of verdict. Driver stdout tail: [string range $v5out end-160 end]"

## ⚠ V5a IS THE DEFECT. On the unfixed summarize_all this is 0 of 3.
set _v5skipall [count_re $V5 {^skip:}]
check V5a-a-cases-skip-lines-reach-the-verdict-inside-that-cases-own-block \
  [expr {[lsearch -exact $v5b1 {skip: S1ROW -- no fixture here, so this leg did not run}] >= 0
         && [lsearch -exact $v5b1 {skip: S2ROW -- needs a display, so the row did not run}] >= 0
         && [lsearch -exact $v5b3 {skip: S4ROW -- no tool}] >= 0
         && [lsearch -exact $v5b3 {skip: S1ROW -- no fixture here, so this leg did not run}] < 0}] \
  "-- $_v5skipall `skip:` line(s) in the verdict; s1's block carries [llength [lsearch -all -regexp $v5b1 {^skip:}]] and s3's [llength [lsearch -all -regexp $v5b3 {^skip:}]], and s1's rows must NOT appear under s3. ⚠ THE DEFECT IS ZERO HERE: `summarize_all` copied only the counted shapes and NOGOLD/NODISPLAY, so a case that skipped rows and one that skipped none left identical blocks. Measured on the stage-F gate: 8 skips in the case logs, 0 in the verdict"

## A skip is NOT a failure. The whole point of carrying them is lost if they
## redden a tree -- that is the 0891 mistake in the other direction, and it
## would make every box without the optional fixtures fail.
check V5b-carried-skip-lines-are-uncounted \
  [expr {[lsearch -exact $v5b1 {Total num fail: 0}] >= 0
         && [lsearch -exact $v5b3 {Total num fail: 0}] >= 0}] \
  "-- s1 carries [llength [lsearch -all -regexp $v5b1 {^skip:}]] skip line(s) and reports `[lindex $v5b1 end]`; s3 carries [llength [lsearch -all -regexp $v5b3 {^skip:}]] and reports `[lindex $v5b3 end]`. Both must be `Total num fail: 0`"

## THE TRAILER, for the reader who reads only the last line. `counted_failures=0`
## alone is a claim about correctness that is read as a claim about coverage.
## ⚠ `skips=` counts the lines CARRIED AS SKIPS. s2's skip ends in `FAIL`, so it
## was scored by the counted arm instead and is deliberately NOT in this total --
## which is why the row states both numbers rather than one.
set _v5skipuncounted 0
foreach _l [split $V5 \n] {
  if {[regexp {^skip:} $_l] && ![regexp {FAIL$} $_l] && ![regexp {GOLD\?$} $_l]
      && ![regexp {RESULT\?$} $_l] && ![regexp {^FATAL} $_l]} { incr _v5skipuncounted }
}
check V5c-the-trailer-states-the-skip-count \
  [expr {$v5end ne {} && [v5field $v5end skips] eq "5" && $_v5skipuncounted == 5 && $_v5skipall == 6}] \
  "-- trailer `$v5end`: skips=[v5field $v5end skips], against $_v5skipuncounted uncounted `skip:` line(s) in the verdict and $_v5skipall `skip:` lines in total (s2's ends in FAIL and was scored, not skipped). Without this field a reader who reads only the trailer sees `counted_failures=0` and concludes the tree was fully measured"

## The check count, so comparing two verdicts is a diff and not an excavation.
## This is the half that catches coverage a suite lost WITHOUT saying so.
check V5d-each-block-carries-the-cases-last-check-count \
  [expr {[lsearch -exact $v5b1 {RESULT: ALL PASS (7 checks)}] >= 0
         && [lsearch -exact $v5b3 {RESULT: ALL PASS (99 checks)}] >= 0
         && [lsearch -exact $v5b3 {RESULT: ALL PASS (1 checks)}] < 0
         && [llength [lsearch -all -regexp $v5b3 {^RESULT:}]] == 1
         && [lindex $v5b1 end-1] eq {RESULT: ALL PASS (7 checks)}}] \
  "-- s1's block: `[lindex $v5b1 end-1]` immediately above `[lindex $v5b1 end]`; s3 printed TWO RESULT lines and its block carries [llength [lsearch -all -regexp $v5b3 {^RESULT:}]] (`[lindex $v5b3 end-1]`), which must be the LAST one it printed (99), never the stale first (1). `test_ase_converge_1459` reporting 70 checks where a full home gets 76 is invisible without this line"

## ⚠ V5e -- THE COUNTED SET GAINED NO MEMBER, WHICH IS THE WHOLE SAFETY CASE.
## The counted arm is tested FIRST, so `skip:` and `RESULT:` lines are carried
## only by lines that scored nothing before. s2's skip ends in the word FAIL and
## is therefore still counted -- exactly as it was before this branch existed --
## and appears ONCE, not twice. Reverse the branch order and this row goes red
## while every other row here stays green.
set _v5counted [counted_shapes $V5]
check V5e-carrying-skips-added-no-member-to-the-four-counted-shapes \
  [expr {$_v5counted == 3 && [v5field $v5end counted_failures] eq "3"
         && [lsearch -exact $v5b2 {Total num fail: 2}] >= 0
         && [count_re $V5 {^skip: S3ROW}] == 1}] \
  "-- $_v5counted counted-shape line(s) in the verdict and counted_failures=[v5field $v5end counted_failures]; s2's block reports `[lindex $v5b2 end]` for one real FAIL plus one `skip:` line whose reason ends in FAIL, and that line appears [count_re $V5 {^skip: S3ROW}] time(s). A skip arm tested BEFORE the counted arm would make `skip: ` a universal escape hatch: 1 counted instead of 2"

## The arithmetic every reader of CLAUDE.md is told to do by hand still holds
## with the new lines present: `blocks` is `Total num fail:` lines and `cases` is
## cases ENTERED, so blocks == cases - 1 on a run whose xschemtest leg passed.
check V5f-the-trailer-arithmetic-survives-the-new-lines \
  [expr {[v5field $v5end blocks] eq [format %d [count_re $V5 {^Total num fail: }]]
         && [v5field $v5end cases] eq "7" && [v5field $v5end blocks] eq "6"}] \
  "-- trailer cases=[v5field $v5end cases] blocks=[v5field $v5end blocks] against [count_re $V5 {^Total num fail: }] `Total num fail:` line(s) counted from the file. 6 stand-in cases + the xschemtest leg = 7 entered; the xschemtest leg writes a block only when it FAILS, which is why blocks is one fewer. Carried `skip:`/`RESULT:`/banner lines must not disturb either counter"

## ⚠ V5g -- A CARRIED LINE MAY NOT FORGE THE VERDICT'S OWN STRUCTURE.
## Every line summarize_all copies is a line a SUITE wrote, and a suite's text
## interpolates paths, environment values and error messages nobody reviewed.
## The HEADER has defended this since DECISIONS D13.17 -- `t1_hdr_word` rewrites
## `T1-RUN-` to `T1_RUN_` in its user-controlled fields, after the round-1
## regression refuter put a whole forged trailer inside a hostile $XSCHEM and
## got it into a killed run's header -- and row H1e of test_home_isolation.tcl
## drives that. Carrying `skip:` and `RESULT:` lines (1487) opened the same door
## for every suite in the tree, one level down, and it is not hypothetical: a
## skip reason that names the run's throwaway HOME prints whatever that path
## contains.
##
## s4 forges through ALL THREE carrying arms at once and forges the header too.
## MEASURED on the unfixed carry (the isolated summarize_all harness of item E's
## fix round): THREE lines containing `T1-RUN-END`, TWO of them at column 0, so
## an unanchored `grep T1-RUN-END` -- the natural thing to type -- and an
## anchored `^T1-RUN-END ` BOTH read a forged run, one claiming cases=999.
## The block-header shape is the same class: `skip:/tmp/stale/s9.log` has no
## space after the colon, so it wears `^\S+\.log$` and every reader that splits
## the verdict into blocks -- v5block above, and a human -- gains a PHANTOM CASE
## (6 headers measured where the run has 5). Normalising it to the `skip: <row>
## -- <why>` contract closes that without being able to DROP a line, which
## tightening the regexp to `^skip:\s` would do silently.
set _v5fake [count_re $V5 {T1_RUN_}]
check V5g-a-carried-line-cannot-forge-the-trailer-the-header-or-a-block-header \
  [expr {[count_re $V5 {T1-RUN-END}] == 1 && [count_re $V5 {^T1-RUN-END }] == 1
         && [count_re $V5 {T1-RUN-BEGIN}] == 1 && [count_re $V5 {^T1-RUN-BEGIN }] == 1
         && [v5field $v5end cases] eq "7" && $_v5fake == 3
         && [count_re $V5 {^\S+\.log$}] == 6
         && [lsearch -exact $v5b4 {skip: /tmp/stale/s9.log}] >= 0}] \
  "-- [count_re $V5 {T1-RUN-END}] line(s) contain `T1-RUN-END` and [count_re $V5 {^T1-RUN-END }] are at column 0 (must be 1 and 1, the run's own); [count_re $V5 {T1-RUN-BEGIN}] contain `T1-RUN-BEGIN`; the trailer says cases=[v5field $v5end cases], never s4's forged 999. $_v5fake carried line(s) were rewritten to `T1_RUN_` (s4's skip reason, its column-0 line, its RESULT line). Block headers: [count_re $V5 {^\S+\.log$}] -- must be 6, the real cases; a `skip:` with no space after the colon wears that shape and manufactures a phantom seventh. s4's block holds `[lsearch -inline -glob $v5b4 {skip: /tmp*}]`"

## V5h -- THE CHECK COUNT OF A SUITE THAT STATES IT ONLY IN ITS BANNER.
## Two REGISTERED cases do exactly that: `headless/test_pdk_launcher` ends
## `OVERALL: ok (30 checks)` and `headless/test_ihp_sg13g2_libmgr` ends
## `OVERALL: ok (67 checks)` -- the counted banner form banner_complete
## tolerates, both named in banner_rule.tcl -- and neither prints a `RESULT:`
## line at all. The first cut of the 1487 fix dropped both while its comment
## claimed an absent line meant the suite had stated no count, so for exactly
## the two cases whose size is hardest to find by hand the coverage comparison
## 1487 exists to enable still could not be made. Measured on a full 87-case
## verdict: 13 blocks carry no `RESULT:` line and only these two state a count.
## ⚠ AND A BARE `OVERALL: ok` IS DELIBERATELY NOT CARRIED. "No count" is the
## honest answer for the other eleven, and carrying it would put a line in every
## block for nothing. s1..s4 and s6 all end in a bare banner; none may show it,
## and s6 is the one that has no `RESULT:` line to hide behind -- WITHOUT IT a
## fallback that carried EVERY banner would pass this row (measured: sabotage
## S13 was invisible until s6 existed).
check V5h-a-banner-only-check-count-reaches-the-verdict-and-a-bare-banner-does-not \
  [expr {[lsearch -exact $v5b5 {OVERALL: ok (30 checks)}] >= 0
         && [lindex $v5b5 end-1] eq {OVERALL: ok (30 checks)}
         && [lsearch -exact $v5b5 {Total num fail: 0}] >= 0
         && [count_re $V5 {^OVERALL:}] == 1}] \
  "-- s5 prints no `RESULT:` line at all and states its size only in its banner; its block is `[join $v5b5 { | }]`. s6's block, which has no `RESULT:` line either but a BARE banner, is `[join $v5b6 { | }]`. [count_re $V5 {^OVERALL:}] `OVERALL:` line(s) in the whole verdict -- must be 1: the bare banners of s1..s4 and s6 state no count and must not be carried"

# =============================================================================
# SECTION VL -- TWO LANES (T1_LANES, the user's choice of 2026-11-28)
# =============================================================================
#
# With T1_LANES=2 the display arm runs in a second process beside the headless
# arm, and the run still writes the WHOLE verdict itself, in registration order.
# What this section holds, on copies of the REAL driver whose cases are a shell
# stand-in that sleeps, logs when it ran, and prints what a suite prints:
#   VL0  the fixtures ran;
#   VL1  the knob: 1 is one lane, 2 is two, anything else is one lane and said,
#        and unset is the default t1_lanes_knob answers (lifted from the driver);
#   VL2  the order: two lanes give the SAME blocks in the SAME registration
#        order as one lane, the whole verdict equal once pids and times are
#        masked;
#   VL3  the counting: the same cases, blocks, counted failures and skips;
#   VL4  the lanes really run at once: some headless case's run overlaps some
#        display case's run with two lanes, and none does with one;
#   VL5  a display lane that dies leaves each case it did not record scored as a
#        COUNTED failure naming the lane, and the run still finishes;
#   VL6  a run that dies leaves no trailer, and its display lane stops at its
#        next case and releases its own home;
#   VL7  a display case that declares it runs alone (t1_lane_alone) runs only
#        once the display lane has ended, beside no headless case, at its own
#        place in the verdict -- on a fixture of its own, where the alone case
#        stands EARLY in the display list, so the lane still has cases to run
#        when the run reaches it;
#   VL8  every registered suite that asserts over the whole checkout (`git
#        status`, or every file under it newer than a sentinel) declares that
#        it runs alone -- the population derived from the suites' own text;
#   VL10 the `tcases` run once, in the run, with two lanes as with one (the
#        display lane runs none: the first full two-lane run had it run all
#        three again, which no copy with `tcases {}` could see);
#   VL9  the display lane's cases get a startup directory ($PWD) of their own,
#        the headless arm's and the alone case's keep the run's, and one lane
#        hands nobody a new one;
#   VL11 T1_LANES unset is TWO lanes: the header says so and the arms overlap
#        (VL1 holds that the run does what the knob answers, this row what the
#        answer is);
#   VL12 a custom test home (XSCHEM_TEST_HOME=<dir>) keeps a run that asked
#        for two lanes to one, and the run says why;
#   VL13 so does an empty display list;
#   VL14 the lane's role variables (T1_LANE, T1_LANE_REC, T1_LANE_OWNER) reach
#        no case the display lane runs;
#   VL15 the lane knows its run by pid AND start time (t1_lane_owner_alive,
#        lifted from the driver and asked);
#   VL16 a display lane that has recorded nothing for longer than its bound is
#        stopped and the run says so; one within the bound, or with the bound
#        switched off, is waited for (t1_lane_await, lifted and run on a
#        stand-in lane);
#   VL17 the skip line of the rows that need Xvfb names every one of them;
#   VL5b a lane killed in its LAST case, which goes on printing, still leaves
#        that case counted (the lost-case line goes to the verdict directly);
#   VL5c the wait for the lane's record is bounded when the record is not there;
#   VL7h a HEADLESS case that declares it runs alone waits for the lane to end;
#   VL2b a two-lane run announces no live peer and ends once (one xschemtest,
#        one VERDICT line);
#   VL18 the run scores a display case from the exit status its lane recorded;
#   VL19 a lane out of step with its run (the driver file changed after the
#        run started) is counted, never scored under another case's name.
# ⚠ HELD BY NO ROW: that the run waits for its display lane to exit before it
# goes on (the call of t1_lane_finish after the display loop). From outside a
# fixture cannot see it: the `exec ... 2>@1` that runs a driver copy returns
# only once the lane has closed the stdout it shares with its run. From inside
# the lane has as a rule exited before the run's next step could look.
# The displays are private Xvfbs with no window manager; a box with no Xvfb
# runs one lane (t1_lane_why_not) and this section says so as a skip.
set vlh {h1 h2 h3} ; set vld {d1 d2 d3 d4}
set vl_self [info script]
set vlroot [file join $scratch vl] ; file mkdir $vlroot
set vltmp  [file join $scratch vltmp] ; file mkdir $vltmp
set vl_stub [spit [file join $vlroot stub.sh] {#!/bin/sh
c=
case "$*" in *"--script "*) c=${*##*--script }; c=${c%% *}; c=${c%.tcl} ;; esac
## the ancestor that is a driver copy -- the lane (its exec-time environment
## names a lane record) or the run (it does not) -- for the kill modes
drv() {
  p=$$
  while [ "${p:-0}" -gt 1 ]; do
    if tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | grep -q 'drv\.tcl'; then
      if tr '\0' '\n' < /proc/$p/environ 2>/dev/null | grep -q '^T1_LANE_REC='; then
        [ "$1" = lane ] && { echo $p; return; }
      else
        [ "$1" = run ] && { echo $p; return; }
      fi
    fi
    p=$(sed 's/.*) //' /proc/$p/stat 2>/dev/null | cut -d' ' -f2)
  done
}
## d2 writes its whole log FIRST and then kills its lane, so what the run reads
## back does not depend on who is faster; h2 kills the run as it starts.
if [ "$VL_KILL:$c" = lane:d2 ]; then
  echo "STANDIN $c HOME=$HOME DISPLAY=${DISPLAY:-unset}"
  echo "row d2x : FAIL"
  echo "RESULT: ALL PASS (3 checks)"
  echo "OVERALL: ok"
  k=$(drv lane); [ -n "$k" ] && kill -KILL "$k"
  exit 0
fi
if [ "$VL_KILL:$c" = run:h2 ]; then k=$(drv run); [ -n "$k" ] && kill -KILL "$k"; fi
## d3 (the lane's last case in this fixture) kills its lane once the run is waiting for it
## and then KEEPS PRINTING, as a real case that outlives its lane does (VL5b)
if [ "$VL_KILL:$c" = lanelast:d3 ]; then
  echo "STANDIN $c HOME=$HOME DISPLAY=${DISPLAY:-unset}"
  sleep 1.5
  k=$(drv lane); [ -n "$k" ] && kill -KILL "$k"
  i=0
  while [ $i -lt 300000 ]; do echo "row d3 filler $i : ok"; i=$((i+1)); done
  echo "RESULT: ALL PASS (3 checks)"
  echo "OVERALL: ok"
  exit 0
fi
## how long this case sleeps: VL_SLEEP, or its own entry of VL_SLEEPS, which
## reads "d2=2.5 d3=2.5"
s=${VL_SLEEP:-1}
for kv in $VL_SLEEPS; do [ "${kv%%=*}" = "$c" ] && s=${kv#*=}; done
t0=$(date +%s.%N)
sleep "$s"
t1=$(date +%s.%N)
echo "$c $t0 $t1" >> "$VL_TIMELINE"
xpwd=$(tr '\0' '\n' < /proc/$$/environ 2>/dev/null | sed -n 's/^PWD=//p')
## every name of this case's exec-time environment that starts with T1_LANE:
## the knob (T1_LANES) travels, the display lane's role variables must not
lenv=$(tr '\0' '\n' < /proc/$$/environ 2>/dev/null | sed -n 's/^\(T1_LANE[A-Z_]*\)=.*/\1/p' | LC_ALL=C sort | tr '\n' ',')
echo "STANDIN $c HOME=$HOME DISPLAY=${DISPLAY:-unset} XPWD=${xpwd:-unset} LANEENV=${lenv:-none}"
case "$c" in
  h2) echo "skip: H2ROW -- a row that did not run" ;;
  d2) echo "row d2x : FAIL" ;;
esac
echo "RESULT: ALL PASS (3 checks)"
echo "OVERALL: ok"
## a case told to exits 3 AFTER its banner: only the exit status says it failed (VL18)
[ "${VL_EXIT3:-}" = "$c" ] && exit 3
exit 0
}]
catch {file attributes $vl_stub -permissions 0755}
## One fixture directory: a copy of the driver with the stand-in for xschem and
## the case lists $hl and $dl injected (`-`: the section's own, vlh and vld).
proc vl_fixture {name {hl -} {dl -}} {
  if {$hl eq {-}} { set hl $::vlh }
  if {$dl eq {-}} { set dl $::vld }
  set d [file join $::vlroot $name]
  file mkdir [file join $d headless]
  foreach f {test_utility.tcl banner_rule.tcl cleanup_debug_file.awk} { file copy -force [file join $::tdir $f] $d }
  foreach f {devdisplay.sh dev_display_users.tcl} { file copy -force [file join $::tdir headless $f] [file join $d headless] }
  ## d4 declares that it runs alone, the way a suite does in its own text
  spit [file join $d d4.tcl] "# a stand-in suite file\n# T1 LANES: runs alone -- VL7's fixture\n"
  ## t1, a golden-style case as the real driver's `tcases` are: it writes the
  ## per-run log the driver reads back, and marks each time it runs (VL10).
  spit [file join $d t1.tcl] {set tag {}
if {[info exists ::env(T1_LOG_TAG)] && $::env(T1_LOG_TAG) ne {}} { set tag .$::env(T1_LOG_TAG) }
set f [open t1$tag.log w] ; puts $f "t1 ran" ; close $f
set m [open tcase.ran a] ; puts $m [pid] ; close $m
}
  set ok [mkdrv $::RR [file join $d drv.tcl] \
    "set tcases [list t1] ; set hcases [list $hl] ; set dcases [list $dl] ; set xschem_cmd [list $::vl_stub]"]
  return [list $d $ok]
}
## One run of a fixture; T1_LANES is given (or `unset`). Returns {rc out}.
## ⚠ `-u XSCHEM_TEST_HOME`: a tester who runs the regression with a home of
## their own choice (XSCHEM_TEST_HOME=real or =<dir>) hands that choice to
## every child, and a fixture that inherited it would run ONE lane
## (t1_lane_why_not) under rows that ask for two: the section would be red
## for that tester on rows that have nothing to do with the home. A fixture
## arms a throwaway of its own under TMPDIR; VL12, whose subject the choice
## is, hands its own directory over in $extra. `-u XSCHEM_TEST_KEEP_HOME`
## likewise: with it a fixture's lane keeps its home as asked, and VL6, which
## asserts the home is gone, was red for a tester who keeps homes.
proc vl_run {d lanes {extra {}}} {
  set tl [file join $d timeline] ; file delete -force $tl
  set envl [list -u DISPLAY -u T1_LANES -u XSCHEM_TEST_HOME -u XSCHEM_TEST_KEEP_HOME TMPDIR=$::vltmp T1_DISPLAY=private DEVDISPLAY_WM=none \
                 T1_XVFB_REAPER_POLL=1 XSCHEM=$::xbin VL_TIMELINE=$tl {*}$extra]
  if {$lanes ne {unset}} { lappend envl T1_LANES=$lanes }
  set rc 0
  if {[catch {exec timeout 150 env {*}$envl sh -c {cd "$1" && exec tclsh drv.tcl} sh $d 2>@1} out opt]} {
    set ec [dict get $opt -errorcode]
    set rc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : 1}]
  }
  spit [file join $d drv.out] "rc=$rc\n$out\n"
  return [list $rc $out]
}
## The run's own verdict (results.<pid>.log), found by its header.
proc vl_verdict {d} {
  foreach f [glob -nocomplain -directory $d -- results.*.log] {
    if {[file tail $f] ne {results.log}} { return [slurp $f] }
  }
  return {}
}
proc vl_mask {txt} {
  regsub -all {pid=[0-9]+} $txt {pid=P} txt
  regsub -all {results\.[0-9]+\.log} $txt {results.P.log} txt
  regsub -all {(start|end)=[0-9-]+ [0-9:]+} $txt {\1=T} txt
  regsub -all {elapsed=[0-9]+s} $txt {elapsed=E} txt
  regsub -all { lanes=[0-9]+ } $txt { lanes=L } txt
  return $txt
}
proc vl_blocks {txt} {
  set b {} ; foreach l [split $txt \n] { if {[regexp {^\S+\.log$} $l]} { lappend b $l } } ; return $b
}
proc vl_hdrfield {txt name} {
  foreach l [split $txt \n] {
    if {[string match {T1-RUN-BEGIN *} $l] && [regexp -- " $name=(\\S+)" $l -> v]} { return $v }
  }
  return {}
}
proc vl_endfields {txt} {
  foreach l [split $txt \n] {
    if {[string match {T1-RUN-END *} $l]} {
      set r {}
      foreach k {cases blocks counted_failures skips} { regexp -- " $k=(\\S+)" $l -> v ; lappend r $v }
      return $r
    }
  }
  return {}
}
## {case t0 t1} per line of a run's timeline, headless and display cases only.
proc vl_spans {d} {
  set s {}
  foreach l [split [slurp [file join $d timeline]] \n] {
    if {[regexp {^([hd][0-9]) ([0-9.]+) ([0-9.]+)$} $l -> c a b]} { lappend s [list $c $a $b] }
  }
  return $s
}
proc vl_overlaps {spans} {
  set n 0
  foreach x $spans {
    if {![string match h* [lindex $x 0]]} continue
    foreach y $spans {
      if {![string match d* [lindex $y 0]]} continue
      if {[lindex $x 1] < [lindex $y 2] && [lindex $y 1] < [lindex $x 2]} { incr n }
    }
  }
  return $n
}
## One field of the STANDIN line a case's stand-in printed into its log.
proc vl_case_field {d c name} {
  set f [file join $d [expr {[string match h* $c] ? "$c.log" : "$c.disp.log"}]]
  set w {} ; regexp -- "$name=(\\S+)" [slurp $f] -> w
  return $w
}
## The text of proc $name out of $src, the way VL1 lifts t1_lanes_knob, or {}.
proc vl_lift {src name} {
  if {[regexp "(?w)^proc $name \\{\[^\\n\]*?\\} \\{.*?^\\}" $src body]} { return $body }
  return {}
}
## The rows of the branch below that needs Xvfb, read from this file's own
## text: every `check VL...` between the line that opens the branch and the
## first line that is a closing brace alone. The skip line is built from this,
## so it cannot fall behind the branch; row VL17 holds the reading.
proc vl_gated_rows {} {
  set rows {} ; set in 0
  foreach l [split [slurp $::vl_self] \n] {
    if {!$in} {
      if {[regexp {^if \{\[auto_execok Xvfb\] eq \{\}\} \{$} $l]} { set in 1 }
      continue
    }
    if {$l eq "\}"} break
    if {[regexp {^\s*check (VL[0-9]+[a-z]?)-} $l -> r]} { lappend rows $r }
  }
  return $rows
}
set vl_gated [vl_gated_rows]
set vl_gated_ran -1
set vl_checks_before [expr {$npass + $fail}]

if {[auto_execok Xvfb] eq {}} {
  puts "skip: [join $vl_gated { }] -- no Xvfb here, so a run cannot have two lanes (each needs a private display) and every run would be one lane"
} else {
  lassign [vl_fixture one] vl1d vl1i ; lassign [vl_run $vl1d 1] vl1rc vl1out ; set V1 [vl_verdict $vl1d]
  lassign [vl_fixture two] vl2d vl2i ; lassign [vl_run $vl2d 2] vl2rc vl2out ; set V2 [vl_verdict $vl2d]
  lassign [vl_fixture bad] vlbd vlbi ; lassign [vl_run $vlbd Two] vlbrc vlbout ; set VB2 [vl_verdict $vlbd]
  lassign [vl_fixture dflt] vlud vlui ; lassign [vl_run $vlud unset] vlurc vluout ; set VU [vl_verdict $vlud]
  set vl_order {t1.log h1.log h2.log h3.log d1.disp.log d2.disp.log d3.disp.log d4.disp.log}

  check VL0-the-lane-fixtures-ran-and-finished \
    [expr {$vl1i && $vl2i && $vlbi && $vlui && $vl1rc == 0 && $vl2rc == 0 && $vlbrc == 0 && $vlurc == 0
           && [verdict_finished $V1] && [verdict_finished $V2] && [verdict_finished $VB2] && [verdict_finished $VU]}] \
    "-- injections [list $vl1i $vl2i $vlbi $vlui], rcs [list $vl1rc $vl2rc $vlbrc $vlurc], trailers [list [verdict_finished $V1] [verdict_finished $V2] [verdict_finished $VB2] [verdict_finished $VU]] (one lane, two, T1_LANES=Two, unset)"

  ## The default is whatever the driver's own knob answers with T1_LANES unset:
  ## lifted out of the file and asked, never restated here as a number.
  ## (::env is the PROCESS's, shared by every interp: put T1_LANES back after.)
  set vlk_had [info exists ::env(T1_LANES)]
  if {$vlk_had} { set vlk_sv $::env(T1_LANES) ; unset ::env(T1_LANES) }
  set vlk [interp create]
  set vlk_def {}
  if {[regexp {(?w)^proc t1_lanes_knob \{\} \{.*?^\}} $RR vlk_src]} {
    catch {$vlk eval $vlk_src ; set vlk_def [lindex [$vlk eval t1_lanes_knob] 0]}
  }
  interp delete $vlk
  if {$vlk_had} { set ::env(T1_LANES) $vlk_sv }
  set vl_on2 [regexp -line {^lanes: 2 -- the display arm runs beside the headless arm} $vl2out]
  check VL1-the-knob-1-is-one-lane-2-is-two-anything-else-is-one-and-said-unset-is-the-knobs-default \
    [expr {[vl_hdrfield $V1 lanes] eq {1} && ![regexp -line {^lanes: 2 --} $vl1out]
           && [vl_hdrfield $V2 lanes] eq {2} && $vl_on2
           && [vl_hdrfield $VB2 lanes] eq {1} && [regexp -line {^lanes: T1_LANES=Two is not 1 or 2 -- running one lane$} $vlbout]
           && ![regexp -line {^lanes: 2 --} $vlbout]
           && $vlk_def in {1 2} && [vl_hdrfield $VU lanes] eq $vlk_def
           && [regexp -line {^lanes: 2 --} $vluout] == ($vlk_def == 2)}] \
    "-- header lanes= one:[vl_hdrfield $V1 lanes] two:[vl_hdrfield $V2 lanes] (its two-lane line present=$vl_on2) T1_LANES=Two:[vl_hdrfield $VB2 lanes] (its notice present=[regexp -line {^lanes: T1_LANES=Two is not 1 or 2} $vlbout]) unset:[vl_hdrfield $VU lanes];\
 the driver's own t1_lanes_knob answers `$vlk_def` with T1_LANES unset, and the unset run must do exactly that"

  check VL2-two-lanes-write-the-same-blocks-in-registration-order-and-the-same-verdict-masked \
    [expr {[vl_blocks $V1] eq $vl_order && [vl_blocks $V2] eq $vl_order && [vl_mask $V1] eq [vl_mask $V2]}] \
    "-- blocks one lane: [list [vl_blocks $V1]]; two lanes: [list [vl_blocks $V2]] (both must be [list $vl_order]); the two verdicts equal with pid, verdict name, times and lanes= masked: [expr {[vl_mask $V1] eq [vl_mask $V2]}]"

  check VL3-two-lanes-count-the-same-cases-blocks-failures-and-skips \
    [expr {[vl_endfields $V1] eq {9 8 1 1} && [vl_endfields $V2] eq [vl_endfields $V1]}] \
    "-- T1-RUN-END cases/blocks/counted_failures/skips, one lane: [list [vl_endfields $V1]] (must be 9 8 1 1: one tcase, three headless, four display, xschemtest; d2's FAIL row; h2's skip), two lanes: [list [vl_endfields $V2]] (must be the same)"

  set vl1sp [vl_spans $vl1d] ; set vl2sp [vl_spans $vl2d]
  check VL4-two-lanes-really-run-at-once-and-one-lane-never-does \
    [expr {[llength $vl1sp] == 7 && [llength $vl2sp] == 7 && [vl_overlaps $vl1sp] == 0 && [vl_overlaps $vl2sp] > 0}] \
    "-- each stand-in sleeps 1 s and logs when it ran: one lane [llength $vl1sp] spans with [vl_overlaps $vl1sp] headless/display overlap(s) (must be 0), two lanes [llength $vl2sp] spans with [vl_overlaps $vl2sp] (must be more than 0)"

  ## VL5: d2's stand-in kills its own display lane (-9) as it starts. The lane
  ## then records neither d2 nor d3; the run must score both as counted
  ## failures that say why, and still finish (d4, which runs alone, the run
  ## runs itself, and it passes).
  lassign [vl_fixture lanekill] vl5d vl5i
  lassign [vl_run $vl5d 2 [list VL_KILL=lane]] vl5rc vl5out
  set V5L [vl_verdict $vl5d]
  set vl5h [regexp -all -line {^HARNESS: d[23] \(display arm\) has no exit status: the display lane \(pid [0-9]+\) exited before recording it -- nothing after this point ran: FAIL$} $V5L]
  check VL5-a-display-lane-that-dies-leaves-its-unrecorded-cases-counted-and-the-run-finishes \
    [expr {$vl5i && $vl5rc == 0 && [verdict_finished $V5L] && $vl5h == 2 && [vl_blocks $V5L] eq $vl_order
           && [lindex [vl_endfields $V5L] 2] == 3}] \
    "-- rc=$vl5rc trailer=[verdict_finished $V5L]; HARNESS lines naming the lane for d2 and d3: $vl5h (must be 2); blocks [list [vl_blocks $V5L]];\
 counted_failures=[lindex [vl_endfields $V5L] 2] (must be 3: d2's own FAIL row, then d2 and d3 unrecorded)"

  ## VL6: h2's stand-in kills the RUN (-9). No trailer; the lane finishes the
  ## case it is in, sees its run is gone, stops, and releases its own home.
  lassign [vl_fixture runkill] vl6d vl6i
  lassign [vl_run $vl6d 2 [list VL_KILL=run]] vl6rc vl6out
  set V6R [vl_verdict $vl6d]
  set vl6th [regexp -all -inline -line {^test home: throwaway (\S+) } $vl6out]
  set vl6lane [lindex $vl6th 3]
  set vl6lp {} ; regexp -line {in a lane of its own \(pid ([0-9]+)\)} $vl6out -> vl6lp
  set vl6stop [regexp -line {^lanes: the run that started this display lane \([0-9.]+\) is gone -- stopping before d[0-9]\.tcl$} $vl6out]
  set vl6alive 0
  if {$vl6lp ne {}} { for {set i 0} {$i < 50 && [file isdirectory /proc/$vl6lp]} {incr i} { after 100 } ; set vl6alive [file isdirectory /proc/$vl6lp] }
  check VL6-a-run-that-dies-has-no-trailer-and-its-display-lane-stops-and-releases-its-home \
    [expr {$vl6i && [verdict_started $V6R] && ![verdict_finished $V6R] && $vl6stop && $vl6lp ne {} && !$vl6alive
           && $vl6lane ne {} && ![file exists $vl6lane] && ![regexp -line {^d3\.disp\.log$} $V6R]}] \
    "-- header=[verdict_started $V6R] trailer=[verdict_finished $V6R] (must be 1 and 0); the lane (pid $vl6lp) said it stopped=$vl6stop and is still running=$vl6alive;\
 its home $vl6lane left=[expr {$vl6lane ne {} && [file exists $vl6lane]}] (must be 0); blocks the dead run wrote: [list [vl_blocks $V6R]]"

  ## VL7: d4 (alone) starts only after every other case has ENDED, the lane
  ## said it left d4 to its run, and the run said it ran d4 once the lane had
  ## ended.
  ## ⚠ A FIXTURE OF ITS OWN, WITH d4 EARLY IN THE DISPLAY LIST. In the section's
  ## fixtures d4 is the LAST display case: by the time the run's loop reaches
  ## it the lane has nothing left, so d4 starts after everything else whether
  ## the run waits for the lane (t1_lane_alone_wait) or not, and a row on them
  ## cannot fail. Here the run reaches d4 when the lane has only recorded d1,
  ## and d2 and d3, which sleep longer than the rest, are still to come:
  ## without the wait d4 starts beside d2, seconds before d3 ends. And d4's
  ## block still stands where it is registered.
  set vl7slow {d2=2.5 d3=2.5}
  lassign [vl_fixture alone {h1} {d1 d4 d2 d3}] vl7d vl7i
  lassign [vl_run $vl7d 2 [list VL_SLEEP=0.3 VL_SLEEPS=$vl7slow]] vl7rc vl7out
  set V7 [vl_verdict $vl7d]
  set vl7d4 {} ; set vl7last 0 ; set vl7seen {}
  foreach x [vl_spans $vl7d] {
    lappend vl7seen [lindex $x 0]
    if {[lindex $x 0] eq {d4}} { set vl7d4 $x } elseif {[lindex $x 2] > $vl7last} { set vl7last [lindex $x 2] }
  }
  set vl7gap {}
  if {$vl7d4 ne {}} { set vl7gap [format %.2f [expr {[lindex $vl7d4 1] - $vl7last}]] }
  set vl7two   [regexp -line {^lanes: 2 -- the display arm runs beside the headless arm} $vl7out]
  set vl7said  [regexp -line {^lanes: d4\.tcl runs alone -- its run will run it once this lane has ended$} $vl7out]
  set vl7here  [regexp -line {^lanes: d4\.tcl runs alone, here, now that the display lane has ended$} $vl7out]
  set vl7order {t1.log h1.log d1.disp.log d4.disp.log d2.disp.log d3.disp.log}
  check VL7-a-case-that-declares-it-runs-alone-runs-after-both-lanes-and-in-its-place \
    [expr {$vl7i && $vl7rc == 0 && [verdict_finished $V7] && $vl7two
           && [lsort $vl7seen] eq {d1 d2 d3 d4 h1} && $vl7d4 ne {} && [lindex $vl7d4 1] > $vl7last
           && $vl7said && $vl7here && [vl_blocks $V7] eq $vl7order}] \
    "-- injection=$vl7i rc=$vl7rc trailer=[verdict_finished $V7] two lanes ran=$vl7two; cases that ran: [list [lsort $vl7seen]] (must be d1 d2 d3 d4 h1); d4, second of the display list {d1 d4 d2 d3}, started ${vl7gap}s after the last of the others had ended (must be more than 0: d2 and d3 stand after it in the list and sleep longer than the rest, VL_SLEEPS=`$vl7slow`, so a run that does not wait for its lane starts d4 beside d2);\
 the lane's notice present=$vl7said, the run's=$vl7here; blocks [list [vl_blocks $V7]] (must be [list $vl7order])"

  ## VL10: each fixture's t1 marks every run of it in tcase.ran.
  set vl10 {}
  foreach {lab d} [list one $vl1d two $vl2d] {
    set n [llength [split [string trim [slurp [file join $d tcase.ran]]] \n]]
    if {[string trim [slurp [file join $d tcase.ran]]] eq {}} { set n 0 }
    lappend vl10 $lab $n
  }
  check VL10-the-tcases-run-once-in-the-run-with-two-lanes-as-with-one \
    [expr {$vl10 eq {one 1 two 1} && ![regexp -line {^lanes: display arm ran t1\.tcl} $vl2out]}] \
    "-- runs of the tcase t1 (one lane, two lanes): [list $vl10] (each must be 1: a second run in the two-lane fixture is the display lane running the tcases again)"

  ## VL9: what startup directory ($PWD, exec-time) each case was handed.
  proc vl_pwds {d} {
    set r {}
    foreach c [concat $::vlh $::vld] {
      set f [file join $d [expr {[string match h* $c] ? "$c.log" : "$c.disp.log"}]]
      set w {} ; regexp {XPWD=(\S+)} [slurp $f] -> w
      lappend r $c $w
    }
    return $r
  }
  set vl9one [vl_pwds $vl1d] ; set vl9two [vl_pwds $vl2d]
  set vl9th [regexp -all -inline -line {^test home: throwaway (\S+) } $vl2out]
  set vl9lane [lindex $vl9th 3]
  set vl9bad {}
  foreach {c w} $vl9one { if {[file normalize $w] ne [file normalize $vl1d]} { lappend vl9bad "one lane $c=$w" } }
  foreach {c w} $vl9two {
    if {$c in {d1 d2 d3}} {
      if {$w ne [file join $vl9lane t1_lane_startup]} { lappend vl9bad "two lanes $c=$w" }
    } elseif {[file normalize $w] ne [file normalize $vl2d]} { lappend vl9bad "two lanes $c=$w" }
  }
  check VL9-the-display-lanes-cases-get-a-startup-directory-of-their-own-and-nobody-else-does \
    [expr {$vl9lane ne {} && [llength $vl9one] == 14 && [llength $vl9two] == 14 && [llength $vl9bad] == 0}] \
    "-- one lane: [list $vl9one] (every case the run's own cwd); two lanes: [list $vl9two] (d1-d3 the lane's [file join $vl9lane t1_lane_startup], the rest the run's). Not so (must be none): [expr {[llength $vl9bad] ? [join $vl9bad {; }] : {none}}]"

  ## VL11: the default. VL1 holds that a run with T1_LANES unset does what the
  ## driver's knob answers, whatever that is; this row holds the answer itself,
  ## on that same run: the header says two lanes and the two arms overlap.
  set vlusp [vl_spans $vlud]
  set vl11on [regexp -line {^lanes: 2 -- the display arm runs beside the headless arm} $vluout]
  check VL11-T1_LANES-unset-is-two-lanes-in-the-header-and-in-fact \
    [expr {[vl_hdrfield $VU lanes] eq {2} && $vl11on && [llength $vlusp] == 7 && [vl_overlaps $vlusp] > 0}] \
    "-- T1_LANES unset: header lanes=[vl_hdrfield $VU lanes] (must be 2), its two-lane line present=$vl11on, [llength $vlusp] spans with [vl_overlaps $vlusp] headless/display overlap(s) (must be more than 0)"

  ## VL12: a custom test home is ONE home the tester chose, which two lanes
  ## would share: a run asked for two lanes runs one, and says why.
  ## ⚠ THE HOME IS A DIRECTORY OF THIS SUITE'S SCRATCH, made here and deleted
  ## here (the driver never deletes a custom home). The row also reads the HOME
  ## each case was handed: it must be that directory, so no case of this run
  ## ran in any other home.
  set vl12home [file join $scratch vlhome] ; file mkdir $vl12home
  lassign [vl_fixture home {h1} {d1}] vl12d vl12i
  lassign [vl_run $vl12d 2 [list XSCHEM_TEST_HOME=$vl12home]] vl12rc vl12out
  set V12 [vl_verdict $vl12d]
  set vl12sp [vl_spans $vl12d]
  set vl12said [regexp -line {^lanes: T1_LANES=2 was asked for, but the test home is `custom` \(XSCHEM_TEST_HOME\), one home that two lanes would share -- running one lane} $vl12out]
  set vl12took [has_text $vl12out "test home: custom $vl12home (never deleted"]
  set vl12homes [list [vl_case_field $vl12d h1 HOME] [vl_case_field $vl12d d1 HOME]]
  file delete -force $vl12home
  check VL12-a-custom-test-home-keeps-a-run-asked-for-two-lanes-to-one-and-says-so \
    [expr {$vl12i && $vl12rc == 0 && [verdict_finished $V12]
           && [vl_hdrfield $V12 home] eq {custom} && $vl12took && $vl12homes eq [list $vl12home $vl12home]
           && [vl_hdrfield $V12 lanes] eq {1} && $vl12said && ![regexp -line {^lanes: 2 --} $vl12out]
           && [llength $vl12sp] == 2 && [vl_overlaps $vl12sp] == 0 && ![file exists $vl12home]}] \
    "-- injection=$vl12i rc=$vl12rc trailer=[verdict_finished $V12]; XSCHEM_TEST_HOME=$vl12home with T1_LANES=2: header home=[vl_hdrfield $V12 home] (must be custom), the run announced that directory=$vl12took, the HOME h1 and d1 were handed: [list $vl12homes] (both must be it);\
 header lanes=[vl_hdrfield $V12 lanes] (must be 1), its notice naming the custom home present=$vl12said, a two-lane line present=[regexp -line {^lanes: 2 --} $vl12out] (must be 0), [llength $vl12sp] spans with [vl_overlaps $vl12sp] headless/display overlap(s) (must be 2 and 0); the directory left behind=[file exists $vl12home] (must be 0)"

  ## VL13: a run asked for two lanes whose display list is empty has no second
  ## arm to run beside the first: it says so and starts no lane.
  lassign [vl_fixture nodisp {h1} {}] vl13d vl13i
  lassign [vl_run $vl13d 2 [list VL_SLEEP=0.3]] vl13rc vl13out
  set V13 [vl_verdict $vl13d]
  set vl13said [regexp -line {^lanes: .*one of the two arms has no cases.* -- running one lane} $vl13out]
  check VL13-an-empty-display-list-keeps-a-run-asked-for-two-lanes-to-one-and-says-so \
    [expr {$vl13i && $vl13rc == 0 && [verdict_finished $V13] && $vl13said && ![regexp -line {^lanes: 2 --} $vl13out]
           && [vl_blocks $V13] eq {t1.log h1.log}}] \
    "-- injection=$vl13i rc=$vl13rc trailer=[verdict_finished $V13]; hcases {h1}, dcases {} with T1_LANES=2: the notice that one of the two arms has no cases present=$vl13said, a two-lane line present=[regexp -line {^lanes: 2 --} $vl13out] (must be 0); blocks [list [vl_blocks $V13]] (must be t1.log h1.log)"

  ## VL14: the names starting with T1_LANE in the environment each case of the
  ## two-lane fixture was started with. The lane takes its role from three
  ## variables and removes them at once, so that no case it starts (a suite
  ## that runs a copy of the driver, say) takes the role in its turn. The knob,
  ## T1_LANES, does travel: finding it, and only it, in every case shows the
  ## stand-in's scan reads the environment and that the role is not in it.
  set vl14 {} ; set vl14bad {}
  foreach c [concat $vlh $vld] {
    set w [split [string trimright [vl_case_field $vl2d $c LANEENV] ,] ,]
    lappend vl14 $c $w
    if {$w ne {T1_LANES}} { lappend vl14bad $c }
  }
  set vl14ran [regexp -all -line {^lanes: display arm ran d[123]\.tcl \(exit [0-9]+\)$} $vl2out]
  check VL14-the-lanes-role-variables-reach-no-case-the-display-lane-runs \
    [expr {[llength $vl14] == 14 && $vl14ran == 3 && [llength $vl14bad] == 0}] \
    "-- two lanes, the names starting with T1_LANE in each case's own environment: [list $vl14] (each must be T1_LANES alone: the knob, and none of T1_LANE, T1_LANE_REC, T1_LANE_OWNER); cases the display lane said it ran, of d1 d2 d3: $vl14ran (must be 3); cases with another answer (must be none): [expr {[llength $vl14bad] ? [join $vl14bad { }] : {none}}]"
  ## VL5b: the lane is killed in its LAST case, and that case goes on printing.
  ## Nobody stops a dead lane's case, and it still holds its log open. The
  ## lost-case line used to be appended to that log and read back; the case
  ## wrote over it, and the run reported the case, and with it the whole run,
  ## as clean. The line is now handed to the summary directly and the launch
  ## appends, so the line is counted and also stays in the log.
  lassign [vl_fixture lanelast] vl5bd vl5bi
  lassign [vl_run $vl5bd 2 [list VL_KILL=lanelast]] vl5brc vl5bout
  set V5B [vl_verdict $vl5bd]
  set vl5bh [regexp -all -line {^HARNESS: d3 \(display arm\) has no exit status: the display lane \(pid [0-9]+\) exited before recording it -- nothing after this point ran: FAIL$} $V5B]
  set vl5blog {}
  foreach f [glob -nocomplain -directory $vl5bd -- d3*.disp.log] { append vl5blog [slurp $f] }
  set vl5bfill [regexp -all -line {^row d3 filler [0-9]+ : ok$} $vl5blog]
  check VL5b-a-lane-killed-in-its-last-case-which-goes-on-printing-still-leaves-that-case-counted \
    [expr {$vl5bi && $vl5brc == 0 && [verdict_finished $V5B] && $vl5bh == 1 && [vl_blocks $V5B] eq $vl_order
           && [lindex [vl_endfields $V5B] 2] == 2 && $vl5bfill > 1000
           && [regexp -line {^HARNESS: d3 \(display arm\) has no exit status} $vl5blog]
           && [regexp -line {^DISPLAY LANE LOST: d3 has no exit status} $vl5bout]}] \
    "-- rc=$vl5brc trailer=[verdict_finished $V5B]; the verdict's lost-case line for d3: $vl5bh (must be 1); counted_failures=[lindex [vl_endfields $V5B] 2] (must be 2: d2's own FAIL row and d3 lost);\
 d3 printed $vl5bfill filler rows around the kill (must be many, or the case did not outlive its lane); the line is in d3's log too=[regexp -line {^HARNESS: d3 \(display arm\) has no exit status} $vl5blog]; stdout said the lane was lost=[regexp -line {^DISPLAY LANE LOST: d3 has no exit status} $vl5bout]"

  ## VL7h: a HEADLESS case that declares it runs alone waits for the display
  ## lane to end. The declaration used to be read in the display loop only, so
  ## such a case ran beside the lane's cases.
  lassign [vl_fixture alonehc] vl7hd vl7hi
  spit [file join $vl7hd h2.tcl] "# a stand-in suite file\n# T1 LANES: runs alone -- VL7h's fixture\n"
  lassign [vl_run $vl7hd 2] vl7hrc vl7hout
  set V7H [vl_verdict $vl7hd]
  set vl7hh2 {} ; set vl7hlast 0
  foreach x [vl_spans $vl7hd] {
    if {[lindex $x 0] eq {h2}} { set vl7hh2 $x } elseif {[lindex $x 0] in {d1 d2 d3} && [lindex $x 2] > $vl7hlast} { set vl7hlast [lindex $x 2] }
  }
  set vl7hsaid [regexp -line {^lanes: h2\.tcl runs alone, here, now that the display lane has ended$} $vl7hout]
  check VL7h-a-headless-case-that-declares-it-runs-alone-waits-for-the-display-lane-to-end \
    [expr {$vl7hi && $vl7hrc == 0 && [verdict_finished $V7H] && $vl7hh2 ne {} && $vl7hlast > 0
           && [lindex $vl7hh2 1] > $vl7hlast && $vl7hsaid && [vl_blocks $V7H] eq $vl_order
           && [vl_endfields $V7H] eq [vl_endfields $V1]}] \
    "-- rc=$vl7hrc trailer=[verdict_finished $V7H]; h2 ran [list [lrange $vl7hh2 1 2]] and the lane's last case (d1-d3) ended at $vl7hlast (h2 must start after that); the run said so=$vl7hsaid;\
 blocks in registration order=[expr {[vl_blocks $V7H] eq $vl_order}]; trailer fields [list [vl_endfields $V7H]] (must equal a one-lane run's [list [vl_endfields $V1]])"

  ## VL2b: a two-lane run is ONE run on stdout: its lane announces no live peer
  ## (the lane is part of the run, and a lane that asked would name its own
  ## run), and the lane stops after the display arm, so xschemtest runs once and
  ## one VERDICT line is printed.
  check VL2b-a-two-lane-run-announces-no-peer-and-ends-once \
    [expr {[regexp -all -line {another regression run is live} $vl2out] == 0
           && [regexp -all -line {^Start xschemtest\.tcl} $vl2out] == 1
           && [regexp -all -line {^VERDICT: } $vl2out] == 1}] \
    "-- two lanes, on stdout: `another regression run is live` [regexp -all -line {another regression run is live} $vl2out] time(s) (must be 0), `Start xschemtest.tcl` [regexp -all -line {^Start xschemtest\.tcl} $vl2out] (must be 1), `VERDICT:` [regexp -all -line {^VERDICT: } $vl2out] (must be 1)"

  ## VL18: the run scores a display case from the EXIT STATUS its lane recorded.
  ## d1 prints a passing banner and exits 3; only the status says it failed.
  lassign [vl_fixture exit3] vl18d vl18i
  lassign [vl_run $vl18d 2 [list VL_EXIT3=d1]] vl18rc vl18out
  set V18 [vl_verdict $vl18d]
  set vl18h [regexp -all -line {^HARNESS: d1 \(display arm\) did not complete cleanly \(exit=3, } $V18]
  check VL18-the-run-scores-a-display-case-from-the-exit-status-its-lane-recorded \
    [expr {$vl18i && $vl18rc == 0 && [verdict_finished $V18] && $vl18h == 1
           && [regexp -line {^lanes: display arm ran d1\.tcl \(exit 3\)$} $vl18out]
           && [lindex [vl_endfields $V18] 2] == 2}] \
    "-- two lanes, d1 exits 3 after a passing banner: the verdict's `did not complete cleanly (exit=3` line for d1: $vl18h (must be 1); the lane said exit 3=[regexp -line {^lanes: display arm ran d1\.tcl \(exit 3\)$} $vl18out]; counted_failures=[lindex [vl_endfields $V18] 2] (must be 2: d1's status and d2's own FAIL row)"

  ## VL19: the lane reads the driver again when it starts, after the tcases. Here
  ## the tcase itself swaps d1 and d2 in the driver copy, as a registration made
  ## while a run is going would: the lane runs d2 at the place the run calls d1.
  ## The record names the case, the run compares the name, and both places are
  ## counted failures that say so; without the comparison d2's failure was
  ## scored under d1's name and d1's pass under d2's.
  lassign [vl_fixture swap] vl19d vl19i
  set vl19t [slurp [file join $vl19d t1.tcl]]
  append vl19t [join [list \
    {set f [open drv.tcl r] ; set t [read $f] ; close $f} \
    {set n [regsub {set dcases \{d1 d2 d3 d4\}} $t {set dcases {d2 d1 d3 d4}} t]} \
    {set f [open drv.tcl w] ; puts -nonewline $f $t ; close $f} \
    {set m [open swap.done w] ; puts $m $n ; close $m}] \n] \n
  spit [file join $vl19d t1.tcl] $vl19t
  lassign [vl_run $vl19d 2] vl19rc vl19out
  set V19 [vl_verdict $vl19d]
  set vl19sw [string trim [slurp [file join $vl19d swap.done]]]
  set vl19a [regexp -line {^HARNESS: d1 \(display arm\) was not run at its place: the display lane ran `d2` there} $V19]
  set vl19b [regexp -line {^HARNESS: d2 \(display arm\) was not run at its place: the display lane ran `d1` there} $V19]
  check VL19-a-lane-out-of-step-with-its-run-is-counted-not-scored-under-another-name \
    [expr {$vl19i && $vl19sw eq {1} && $vl19rc == 0 && [verdict_finished $V19] && $vl19a && $vl19b
           && [vl_blocks $V19] eq $vl_order && [lindex [vl_endfields $V19] 2] == 3}] \
    "-- the tcase swapped d1 and d2 in the driver copy (substitutions: $vl19sw, must be 1); rc=$vl19rc trailer=[verdict_finished $V19]; the verdict says d1's place ran d2=$vl19a and d2's place ran d1=$vl19b (both must be 1);\
 blocks still the run's own order=[expr {[vl_blocks $V19] eq $vl_order}]; counted_failures=[lindex [vl_endfields $V19] 2] (must be 3: the two places, and d2's own FAIL row)"
  set vl_gated_ran [expr {$npass + $fail - $vl_checks_before}]
}

## VL5c: the wait for the lane's record is bounded when the record is NOT
## THERE (never opened, or deleted under a live lane). The budget ran from the
## record's mtime only, so with no file the run waited as long as the lane
## lived. t1_lane_await and t1_lane_record are lifted out of the driver and
## run with a lane that stays alive for twelve polls and a record that does
## not exist: the wait must stop the lane at once, not sit the polls out.
set vl5c [interp create]
set vl5cr {?} ; set vl5ck {?} ; set vl5cl {?} ; set vl5cp {?} ; set vl5cok 0
if {[regexp {(?w)^proc t1_lane_await \{key\} \{.*?^\}} $RR vl5c_a] && [regexp {(?w)^proc t1_lane_record \{\} \{.*?^\}} $RR vl5c_r]} {
  set vl5cok 1
  $vl5c eval {
    proc puts {args} {}
    set ::t1_tmo 1 ; set ::t1_lane_rec /nonexistent/vl5c/lane.display ; set ::t1_lane_pid 4242
    set ::t1_lane_lost {} ; set ::t1_lane_seen 0 ; set ::polls 0 ; set ::killed 0
    proc t1_lane_is_mine {p} { if {$::killed} { return 0 } ; incr ::polls ; return [expr {$::polls < 12}] }
    proc t1_home_kill {p} { set ::killed 1 }
  }
  catch {
    $vl5c eval $vl5c_r ; $vl5c eval $vl5c_a
    set vl5cr [$vl5c eval {t1_lane_await done.1}]
    set vl5ck [$vl5c eval {set ::killed}] ; set vl5cl [$vl5c eval {set ::t1_lane_lost}] ; set vl5cp [$vl5c eval {set ::polls}]
  }
}
interp delete $vl5c
check VL5c-the-wait-for-the-lanes-record-is-bounded-when-the-record-is-not-there \
  [expr {$vl5cok && $vl5cr eq {} && $vl5ck == 1 && $vl5cp < 5
         && [regexp {recorded nothing for over [0-9]+s and was stopped} $vl5cl]}] \
  "-- t1_lane_await and t1_lane_record lifted from the driver=$vl5cok; with no record file and a lane that stays alive: answer=`$vl5cr` (must be empty), the lane was stopped=$vl5ck (must be 1) after $vl5cp poll(s) (must be under 5; 12 means it sat the lane out), reason: $vl5cl"


## VL8 -- runs with or without Xvfb: the population is text. A suite asserts
## over the whole checkout when a line of its CODE (comments stripped) runs
## `git ... status` with `--short`/`--porcelain`, or a `find` of the repository
## with `-newer`. Each such registered suite must carry the declaration
## t1_lane_alone reads, and the driver's predicate is lifted and asked, so the
## row and the driver cannot disagree about what the declaration looks like.
## ⚠ The patterns are spelled with `\s+` where the code they look for has a
## space, so this file's own text does not match them (it is registered too).
proc vl_code {txt} {
  set out {}
  foreach l [split $txt \n] { if {![regexp {^[ \t]*#} $l]} { lappend out $l } }
  return [join $out \n]
}
set vl8reg {}
foreach vl8var {hcases dcases} {
  set vl8keep 0
  foreach l [split $RR \n] {
    if {!$vl8keep && [regexp "^set\\s+$vl8var\\s+\\\[list" $l]} { set vl8keep 1 }
    if {$vl8keep} {
      foreach q [regexp -all -inline {"[^"]*"} $l] { lappend vl8reg [string trim $q \"] }
      if {![regexp {\\$} $l]} break
    }
  }
}
set vl8reg [lsort -unique $vl8reg]
if {[regexp {(?w)^proc t1_lane_alone \{case\} \{.*?^\}} $RR vl8src]} {
  set vl8i [interp create]
  catch {$vl8i eval $vl8src}
  ## One scan for the registered suites and for the planted ones below: a
  ## list {asserts-over-the-checkout declared-alone} for the suite file $f.
  proc vl8_scan {vl8i f} {
    set c [vl_code [slurp $f]]
    set asserts [expr {[regexp {git\s[^\n]*status\s+--(short|porcelain)} $c] || [regexp {find\s[^\n]*-newer\s} $c]}]
    set ok 0
    catch {set ok [$vl8i eval [list t1_lane_alone [file rootname $f]]]}
    return [list $asserts $ok]
  }
  set vl8pop {} ; set vl8bad {}
  foreach e $vl8reg {
    set f [file join $tdir $e.tcl]
    if {![file exists $f]} continue
    lassign [vl8_scan $vl8i $f] asserts ok
    if {$asserts} {
      lappend vl8pop $e
      if {!$ok} { lappend vl8bad $e }
    }
  }
  ## ⚠ NON-VACUITY ON PLANTED SUITES, not on the population: a tree may have no
  ## registered suite that asserts over the whole checkout, and the row must
  ## still show that the scan and the driver's predicate both work. Three
  ## plants: one that asserts and declares (must read 1 1), one that asserts
  ## and does not (1 0, i.e. it would be flagged), one that does neither (0 0).
  ## Their code is assembled from pieces so this file's own text never matches.
  set vl8g "exec git -C \$repo"
  set vl8f "exec find"
  set vl8plants [dict create \
    decl   "# T1 LANES: runs alone -- planted\nset s \[$vl8g status --porcelain\]\n" \
    undecl "set s \[$vl8g status --short\]\nset n \[$vl8f \$repo -newer \$stamp -type f\]\n" \
    none   "#$vl8g status --porcelain, in a comment only\nset s ok\n"]
  set vl8ctl {}
  dict for {k txt} $vl8plants {
    set pf [file join $vltmp vl8_$k.tcl]
    set h [open $pf w] ; puts -nonewline $h $txt ; close $h
    dict set vl8ctl $k [vl8_scan $vl8i $pf]
  }
  interp delete $vl8i
  set vl8live [expr {[dict get $vl8ctl decl] eq {1 1} && [dict get $vl8ctl undecl] eq {1 0}
                     && [dict get $vl8ctl none] eq {0 0}}]
} else {
  set vl8pop {} ; set vl8bad {<t1_lane_alone not found in the driver>} ; set vl8ctl {} ; set vl8live 0
}
check VL8-every-registered-suite-that-asserts-over-the-whole-checkout-declares-that-it-runs-alone \
  [expr {[llength $vl8reg] > 100 && $vl8live && [llength $vl8bad] == 0}] \
  "-- [llength $vl8reg] registered entries read from the driver's own lists; asserting over the whole checkout: [list $vl8pop] (may be none); the planted suites read [list $vl8ctl] (must be decl {1 1}, undecl {1 0}, none {0 0}, or the scan or the predicate reads nothing); not declared alone, by the driver's own t1_lane_alone (must be none): [expr {[llength $vl8bad] ? [join $vl8bad {, }] : {none}}]"

## VL15 and VL16 -- two of the lanes' safety mechanisms, each asked of the
## driver's OWN proc, lifted out of its text with everything it calls (as VL1
## lifts the knob). Neither needs Xvfb; both need /proc, as the lanes do.
if {![file isdirectory /proc/self]} {
  puts "skip: VL15 VL16 -- no /proc here: the lanes watch each other through it, and a run without it is one lane (t1_lane_why_not)"
} else {
  ## VL15: the display lane stops when the run that started it is gone, and it
  ## knows that run by pid AND start time -- a pid alone is handed out again.
  ## Asked about THIS process: with the start time the driver's own
  ## t1_self_starttime reads (what t1_lane_spawn puts in T1_LANE_OWNER) it must
  ## say yes; with the same pid and the start time one tick either side, no.
  ## The start time is also read here another way, so "the right one" is the
  ## kernel's figure and not merely whatever the two procs agree on.
  set vl15i [interp create] ; set vl15miss {}
  foreach {src name} [list $UTIL t1_home_pid_alive $UTIL t1_home_pid_running $RR t1_self_starttime $RR t1_lane_owner_alive] {
    set b [vl_lift $src $name]
    if {$b eq {} || [catch {$vl15i eval $b}]} { lappend vl15miss $name }
  }
  proc vl15_ask {i owner} {
    if {[catch {$i eval [list set ::t1_lane_owner $owner] ; $i eval t1_lane_owner_alive} r]} { return "ERR: $r" }
    return $r
  }
  set vl15st {} ; catch {set vl15st [$vl15i eval t1_self_starttime]}
  set vl15mine {} ; regexp {^.*\) (?:\S+ ){19}([0-9]+) } [slurp /proc/[pid]/stat] -> vl15mine
  set vl15gone {} ; catch {set vl15gone [exec sh -c {echo $$}]}
  set vl15 {}
  if {[string is wideinteger -strict $vl15st]} {
    set vl15 [list right [vl15_ask $vl15i [pid].$vl15st] \
                   later [vl15_ask $vl15i [pid].[expr {$vl15st + 1}]] \
                   earlier [vl15_ask $vl15i [pid].[expr {$vl15st - 1}]] \
                   no-start-time [vl15_ask $vl15i [pid]] \
                   pid-gone [vl15_ask $vl15i $vl15gone.$vl15st]]
  }
  interp delete $vl15i
  check VL15-the-lane-knows-its-run-by-pid-AND-start-time \
    [expr {[llength $vl15miss] == 0 && $vl15st ne {} && $vl15st eq $vl15mine
           && $vl15 eq {right 1 later 0 earlier 0 no-start-time 0 pid-gone 0}}] \
    "-- procs not lifted from the driver (must be none): [expr {[llength $vl15miss] ? [join $vl15miss { }] : {none}}]; this process (pid [pid]) started at `$vl15st` by the driver's t1_self_starttime and `$vl15mine` read here from /proc (must be equal);\
 t1_lane_owner_alive answers [list $vl15] (must be right 1, later 0, earlier 0, no-start-time 0, pid-gone 0: the same pid with another start time is another process; pid-gone asked pid $vl15gone, a shell that has exited)"

  ## VL16: the bound of t1_lane_await. The run waits for its lane's record, and
  ## a lane stuck in itself would hold the run for ever: one that has recorded
  ## nothing for longer than the case timeout plus its slack is stopped, and
  ## the run says so. The proc runs in a child tclsh against a STAND-IN lane, a
  ## process that carries the record's name in its environment as a lane does:
  ##   over     the record is an hour old and the case timeout is 1 s: stopped;
  ##   under    the same record with a case timeout of two hours: waited for,
  ##            and the stand-in then records its case and is left running;
  ##   nobound  the same record with the case timeout switched off (0, which
  ##            removes this bound too): waited for likewise.
  ## The stand-in lives 8 s, so an await with no bound returns when it exits,
  ## with another reason -- the `over` leg cannot hang.
  ## ⚠ THE STAND-IN IS ONE tclsh FROM START TO END, AND IS ASKED ABOUT ONLY ONCE
  ## t1_lane_is_mine SEES IT. A process in the middle of an exec has, for an
  ## instant, neither an environment nor a command line to be read in /proc,
  ## and t1_lane_is_mine then answers no: a first draft whose stand-in was a
  ## shell that exec'd `sleep`, asked about at once, came back "exited before
  ## recording it" from a stand-in that was running. `seen` in each leg's line
  ## says the stand-in was this record's lane before the await was called.
  set vl16dir [file join $scratch vl16] ; file mkdir $vl16dir
  set vl16src {} ; set vl16miss {}
  foreach {src name} [list $UTIL t1_home_pid_alive $UTIL t1_home_pid_running $UTIL t1_home_kill \
                           $RR t1_lane_is_mine $RR t1_lane_record $RR t1_lane_await] {
    set b [vl_lift $src $name]
    if {$b eq {}} { lappend vl16miss $name } else { append vl16src $b \n }
  }
  ## the stand-in lane: records its case after $wait ms (never, if negative)
  set vl16lane [spit [file join $vl16dir lane.tcl] [string trimleft {
set wait [lindex $argv 0]
if {$wait >= 0} { after $wait ; set f [open $::env(T1_LANE_REC) a] ; puts $f "done 1 7 standin" ; close $f }
after 8000
}]]
  set vl16probe [spit [file join $vl16dir probe.tcl] "$vl16src[string trimleft {
lassign $argv dir lane
proc leg {name tmo wait} {
  set rec [file join $::dir $name.rec]
  set f [open $rec w] ; puts $f "lane 1" ; close $f
  file mtime $rec [expr {[clock seconds] - 3600}]
  set ::t1_lane_rec $rec ; set ::t1_tmo $tmo ; set ::t1_lane_lost {}
  set ::env(T1_LANE_REC) $rec
  set ::t1_lane_pid [exec [info nameofexecutable] $::lane $wait &]
  unset ::env(T1_LANE_REC)
  for {set i 0} {$i < 250 && ![t1_lane_is_mine $::t1_lane_pid]} {incr i} { after 20 }
  set seen [t1_lane_is_mine $::t1_lane_pid]
  set r [t1_lane_await done.1]
  set run [t1_home_pid_running $::t1_lane_pid]
  puts "AWAIT $name seen=$seen ret=<$r> lost=<$::t1_lane_lost> running=$run"
  if {$run} { catch {exec kill -KILL $::t1_lane_pid} }
}
leg over    1    -1
leg under   7200 600
leg nobound 0    600
}]"]
  set vl16out {}
  catch {exec timeout 60 tclsh $vl16probe $vl16dir $vl16lane 2>@1} vl16out
  set vl16over  [regexp -line {^AWAIT over seen=1 ret=<> lost=<\(pid [0-9]+\) recorded nothing for over [0-9]+s and was stopped> running=0$} $vl16out]
  set vl16said  [regexp -all -line {^lanes: the display lane \(pid [0-9]+\) recorded nothing for over [0-9]+s and was stopped$} $vl16out]
  set vl16under [regexp -line {^AWAIT under seen=1 ret=<7> lost=<> running=1$} $vl16out]
  set vl16nob   [regexp -line {^AWAIT nobound seen=1 ret=<7> lost=<> running=1$} $vl16out]
  check VL16-a-display-lane-silent-past-its-bound-is-stopped-and-one-within-it-is-waited-for \
    [expr {[llength $vl16miss] == 0 && $vl16over && $vl16said == 1 && $vl16under && $vl16nob}] \
    "-- procs not lifted from the driver (must be none): [expr {[llength $vl16miss] ? [join $vl16miss { }] : {none}}]; a stand-in lane whose record is an hour old: stopped and named as such with a case timeout of 1 s=$vl16over, the run's line saying so printed $vl16said time(s) (must be 1 and 1);\
 waited for, its case read back and the stand-in left running, with a case timeout of two hours=$vl16under and with the timeout off=$vl16nob (must be 1 and 1). The probe printed: [join [split [string trim $vl16out] \n] { | }]"
}

## VL17 -- the skip line of the branch that needs Xvfb is built from this
## file's own text (vl_gated_rows), so that a row added to the branch is named
## by it without anyone remembering to. What holds the reading: where the
## branch ran, it ran exactly as many checks as the reading found rows.
check VL17-the-skip-line-of-the-rows-that-need-Xvfb-names-every-one-of-them \
  [expr {[llength $vl_gated] > 0 && [llength [lsort -unique $vl_gated]] == [llength $vl_gated]
         && ($vl_gated_ran < 0 || $vl_gated_ran == [llength $vl_gated])}] \
  "-- rows read from the branch's own text, which its skip line names: [list $vl_gated] ([llength $vl_gated], each once); checks the branch ran here: [expr {$vl_gated_ran < 0 ? {none, it was skipped} : $vl_gated_ran}] (where it ran, must be as many)"

# --- verdict -----------------------------------------------------------------
if {$fail == 0} {
  puts "RESULT: ALL PASS ($npass checks)"
  puts "OVERALL: ok"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
  puts "OVERALL: notok"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
