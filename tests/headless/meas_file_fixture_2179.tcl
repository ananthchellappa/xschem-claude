## meas_file_fixture_2179.tcl -- what the suites of issues 2179, 2181 and 2182 share,
## on top of campaign_point_fixture_2016.tcl (sourced first; the suite calls
## test_sim_registry_isolate itself): a second stand-in simulator that writes into the
## measurement file of a run or of a campaign's point THE TEXT OF THE FILE `meastxt` AS
## IT STANDS, so a row can hand a point the lines a stock ngspice or the user's build
## prints for a list of measurements; a bench whose netlist ASE-L has in hand; and the
## four rows of issue 2179's card on that bench's net `a`.
set MEASTXT [file join $scratch meastxt]
set STUB2 {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
d=`dirname "$deck"`
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*)
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
if [ -f @MEASTXT@ ]; then cat @MEASTXT@ > "$d/bench_ase.meas"; fi
echo MEAS2179-STUB-RAN
exit 0
}
t_wr [file join $BIN meassim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @HOLDF@ $HOLDF @MEASTXT@ $MEASTXT] $STUB2] 0755
catch {ase::sim_register meas2179 [file join $BIN meassim]}
catch {ase::sim_select meas2179}

## a measurement of the bench's transient (a simulator measures no operating point,
## and a row it refuses reaches no deck): a Kind over a Signal, and an Expression
## over other measurements
proc t_m {name kind {target v(a)}} {
  return [dict create name $name kind $kind enabled 1 analysis tran target $target]
}
proc t_p {name expr} { return [dict create name $name kind param enabled 1 analysis tran expr $expr] }
## the netlist of the bench as a netlist made by ASE-L leaves it in hand
## (ase::facts_capture): its one net is `a`
set NETS [t_wr [file join $scratch bench_nets.spice] $NL]
## the session's bench over `rundir` with the campaign `sweep` and the measurements
## `meas`, run by the stand-in of this file; `nets` 1: the bench's netlist is in hand,
## 0: none is
proc t_bench2 {rundir sweep meas {nets 1}} {
  global gkey NETS
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses {{type tran enabled 1 stop 4u step 10n}}
  dict set st sim_entry {name meas2179}
  dict set st sweep $sweep
  dict set st measurements $meas
  ase::session_update $gkey $st
  if {$nets} { ase::facts_capture $st $NETS } else { set ::ase::netlist_facts_slot [dict create] }
  return $st
}
## the card's rows: `pre` in FRONT of the measurement called like the net, `top`
## behind it, `e` an Expression behind it
set CARD [list [t_m pre max] [t_m a avg] [t_m top max] [t_p e v(a)+v(a)]]
## what a stock ngspice files for them (the row behind reads the AVERAGE that the
## measurement `a` holds) and what the user's build files (no line for that row);
## the figures are those measured on the bench `tb_bandgap` (issue 2179)
set STOCK "ASE-MEAS\npre = 1.341345e+00\na = 1.161189e+00\ntop = 1.161189e+00\ne = 2.322378e+00\n"
set FORK "ASE-MEAS\npre = 1.34623e+00\na = 1.16865e+00\ne = 2.337292e+00\n"
## what the cell of the row behind says in place of a figure
set WHY "- (behind the measurement 'a', v(a) is that measurement's result, not the net a: to read the\
 net here, give 'a' another name)"
## a campaign over rload (values `vals`) with the measurements `meas`, run to its end
## in a new run directory; every point's measurement file holds `text`
proc t_ran2 {name meas text {vals {1 2}}} {
  global NL gkey MEASTXT TALLY HOLDF
  set d [t_newdir $name]
  set st [t_bench2 $d [t_axis $vals] $meas]
  t_wr $MEASTXT $text ; catch {file delete $HOLDF}
  set ::t_ran2 [t_ans ase::campaign_run ngspice $st $NL {} $gkey]
  catch {file delete $TALLY}
  return $d
}
## status and exit of what a campaign entry answered, or what it raised
proc t_how {r} {
  if {[string match RAISED:* $r]} { return $r }
  set o {}
  foreach k {status exit} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
## the comment lines of the table's file ON DISK (read here, not by the product)
proc t_hash {rundir} {
  set o {}
  foreach l [split [t_rd [file join $rundir campaign index.tsv]] "\n"] {
    if {[string index $l 0] eq {#}} { lappend o $l }
  }
  return $o
}
set HEAD2 [list "# ASE-L campaign index -- one row per point, run or not" "# a '-' in exit or raw means that point produced nothing"]
set MARK "# points that read - under a measurement whose meaning changed since they ran:"
