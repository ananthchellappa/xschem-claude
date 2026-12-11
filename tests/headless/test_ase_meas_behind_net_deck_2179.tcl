## test_ase_meas_behind_net_deck_2179.tcl -- issue 2179, the rule held against the deck and the simulators:
## a row behind a measurement called like a net of the bench shows no figure ONLY where the simulator is
## given the measurement first and reads it under that name.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_meas_behind_net_deck_2179
##
## WHAT IS ASKED HERE.
##   D  THE DECK'S GROUPS. The deck writes the rows of the analysis's own plot first, then every plot-making
##      row (FFT, Resample) with the rows measured ON it. A measurement measured on a spectrum is made after
##      the plain rows stored behind it, and in another plot: those rows read the net, and keep their figure.
##   S  THE SPELLINGS. On a stock ngspice `v( )`, `vdb( )`, `vm( )`, `vp( )`, `vr( )`, `vi( )` and the bare
##      name all read the measurement behind it; a row typed so shows no figure, and its cell names what was
##      typed.
##   Z  NO RUN DIRECTORY SET. The bench's nets are read from the netlist file beside the measurement file,
##      whether or not the state names a run directory; nothing is netlisted and no folder is made.
##   K  EXPORT FOR OPTIMIZER. The pack carries the bench's nets, and its reader gives no figure for such a row.
##   W  A NET IS A NAME IN A NODE POSITION of the netlist, never a word of a source's value or a model's name.
##   T  THE NETLIST FILE IS READ ONCE for one asking of what a run measured, whatever the file's age.
##   X  BOTH SIMULATORS ARE STARTED on a small RC deck made of ASE-L's own measurement lines; every figure a
##      row shows is held against a reading of the raw file made here. A simulator that is not there is
##      named in a `skip:` line. The stock one is $XSCHEM_TEST_NGSPICE_STOCK, else /usr/bin/ngspice (never
##      the `ngspice` of the PATH: on a designer's machine that is their own build); the other is
##      $XSCHEM_TEST_NGSPICE_FORK, else the first executable entry of the tester's own
##      ~/.xschem/ase_simulators that is another file than the stock one.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name deck2179
catch {test_sim_registry_isolate}
source [file join [file dirname [info script]] campaign_point_fixture_2016.tcl]
source [file join [file dirname [info script]] meas_file_fixture_2179.tcl]

## the RC bench: its nets are a, n, n2 and vx; `dc`, `ac`, `pulse` and the figures are words of a source's value
set CIRC "* RC bench
V1 a 0 dc 0 ac 1 pulse 0 1 1u 10n 10n 5u 12u
R1 a n 1k
C1 n 0 1n
R2 n n2 2k
C2 n2 0 1n
R3 n vx 1k
Vx vx 0 0
"
set VNETS [t_wr [file join $scratch rc_nets.spice] "$CIRC.end\n"]
set AN {{type tran enabled 1 stop 24u step 10n} {type ac enabled 1 sweep dec points 10 start 1k stop 10meg}}
## the session's bench over `rundir` with the measurements `meas`; `nets` 1: the netlist of the RC bench is
## in hand, 0: none is
proc v_bench {rundir meas {nets 1} {sweep {}}} {
  global gkey VNETS AN
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses $AN
  dict set st sim_entry {name meas2179}
  dict set st sweep $sweep
  dict set st measurements $meas
  ase::session_update $gkey $st
  if {$nets} { ase::facts_capture $st $VNETS } else { set ::ase::netlist_facts_slot [dict create] }
  return $st
}
proc m {name kind target {an tran} args} { return [dict create name $name kind $kind enabled 1 analysis $an target $target {*}$args] }
proc p {name expr {an tran}} { return [dict create name $name kind param enabled 1 analysis $an expr $expr] }
set VRUN [t_newdir vrun]
proc v_sd {L i {nets 1}} { global VRUN ; return [t_ans ase::meas_name_shadowed ngspice [v_bench $VRUN $L $nets] $i] }
proc v_all {L {nets 1}} { set o {} ; for {set i 0} {$i < [llength $L]} {incr i} { lappend o [v_sd $L $i $nets] } ; return $o }
proc v_row {res name} {
  foreach e $res { if {[lindex $e 0] eq $name} { return [lrange $e 1 end] } }
  return NOROW
}
proc v_why {front spell} {
  return "- (behind the measurement '$front', $spell is that measurement's result, not the net $front: to read the\
 net here, give '$front' another name)"
}
## the deck for a list: the RC bench and ASE-L's own measurement lines of its two analyses
proc v_deck {st dir} {
  global CIRC
  set o $CIRC
  append o ".control\nset num_threads=2\nset filetype=ascii\ntran 10n 24u\nwrite $dir/tran.raw\n"
  set bt {} ; set ba {}
  foreach r [ase::meas_rows $st] {
    set b [ase::meas_binding ngspice $st $r]
    if {[lindex $b 0] eq {tran}} { set bt $b } elseif {[lindex $b 0] eq {ac}} { set ba $b }
  }
  set lt {} ; set la {}
  if {$bt ne {}} { set lt [ase::backend::ngspice::meas_block $st {*}$bt] }
  if {$ba ne {}} { set la [ase::backend::ngspice::meas_block $st {*}$ba] }
  append o [join $lt \n] "\nac dec 10 1k 10meg\nwrite $dir/ac.raw\n" [join $la \n] "\nquit 0\n.endc\n.end\n"
  return [list $o $lt $la]
}
## a reading of an ASCII raw file made here: the column of the vector `vec` (a real figure, or `re,im`)
proc v_raw {path vec} {
  set t [t_rd $path]
  set a [string first "\nVariables:" $t] ; set b [string first "\nValues:" $t]
  if {$a < 0 || $b < 0} { error "no raw file to read: $path" }
  set names {}
  foreach l [lrange [split [string trim [string range $t [expr {$a + 11}] $b]] "\n"] 0 end] {
    if {[llength $l] >= 2} { lappend names [string tolower [lindex $l 1]] }
  }
  set k [lsearch -exact $names [string tolower $vec]]
  if {$k < 0} { error "no vector $vec in $path ($names)" }
  set nv [llength $names]
  set toks [regexp -all -inline {\S+} [string range $t [expr {$b + 8}] end]]
  set o {}
  for {set i 0} {$i + $nv < [llength $toks]} {incr i [expr {$nv + 1}]} { lappend o [lindex $toks [expr {$i + 1 + $k}]] }
  return $o
}
proc v_max {vals} { set mx {} ; foreach v $vals { if {$mx eq {} || $v > $mx} { set mx $v } } ; return $mx }
proc v_mag {vals} { set o {} ; foreach v $vals { lassign [split $v ,] re im ; lappend o [expr {hypot($re, $im)}] } ; return $o }
proc v_near {a b} { return [expr {[string is double -strict $a] && [string is double -strict $b] && abs($a - $b) <= 2e-5 * (abs($b) + 1e-12)}] }
## the two simulators: {label path} pairs, and a `skip:` line for one that is not there
proc v_sims {} {
  set o {}
  set stock /usr/bin/ngspice
  if {[info exists ::env(XSCHEM_TEST_NGSPICE_STOCK)]} { set stock $::env(XSCHEM_TEST_NGSPICE_STOCK) }
  if {[file executable $stock]} { lappend o stock $stock }
  set fork {}
  if {[info exists ::env(XSCHEM_TEST_NGSPICE_FORK)]} {
    set fork $::env(XSCHEM_TEST_NGSPICE_FORK)
  } else {
    set f [file join [test_real_home] .xschem ase_simulators]
    if {[file readable $f]} {
      foreach ln [split [t_rd $f] "\n"] {
        if {[regexp {^\s*ase::sim_reg[i]ster\s+(\S+)\s+(\S+)} $ln -> nm path] && [file executable $path]
            && [file normalize $path] ne [file normalize $stock]} { set fork $path ; break }
      }
    }
  }
  if {$fork ne {} && [file executable $fork]} { lappend o fork $fork }
  return $o
}
## one list run on one simulator in a folder of its own: {state, the text the simulator filed, the folder}
proc v_real {name L sn bin} {
  global scratch
  set d [t_newdir real_${name}_$sn]
  set st [v_bench $d $L 1]
  lassign [v_deck $st $d] deck
  t_wr [file join $d deck.spice] $deck
  set mp [ase::meas_path $st]
  catch {file delete $mp}
  catch {exec timeout 120 $bin -b [file join $d deck.spice] > [file join $d out.txt] 2>@1}
  return [list $st [t_rd $mp] $d]
}

set LP [list [m sp fft v(n)] [m n max v(n) tran on sp] [m top max v(n)] [m pre2 min v(n)]]
set LS [list [m lin linearize v(n)] [m n avg v(n) tran on lin] [m top max v(n)] [m q2 max v(n) tran on lin]]
set LR [list [m n avg v(n)] [m lin linearize v(n)] [m q max v(n) tran on lin] [m top max v(n)]]

if {[catch {

## ── D: THE DECK'S GROUPS ────────────────────────────────────────────────────────────────────────────────
set stP [v_bench $VRUN $LP]
set lines [ase::backend::ngspice::meas_block $stP tran 0]
proc v_at {lines pat} { return [lsearch -glob $lines $pat] }
check "H2179-D1 what the deck does with: sp = the FFT of v(n); n = the maximum of v(n) ON sp; top = the maximum\
 of v(n); pre2 = the minimum of v(n): top and pre2 are written first, then the FFT, then n; and the group each\
 row is written in is answered so (the plot-making row, the row on it, two rows of the analysis's own plot)" \
  [list [expr {[v_at $lines {meas tran top *}] >= 0 && [v_at $lines {meas tran top *}] < [v_at $lines {meas tran pre2 *}]
               && [v_at $lines {meas tran pre2 *}] < [v_at $lines {fft *}] && [v_at $lines {fft *}] < [v_at $lines {meas * n MAX *}]}] \
        [lmap r $LP {t_ans ase::meas_deck_group ngspice $r}]] \
  [list 1 {producer {on sp} own own}]
check "H2179-D2 so behind a measurement n that is measured ON a spectrum, the plain rows top and pre2 read the\
 net n and are named by nobody: not from their own side (the reader of a run's figures), not from the\
 measurement's (the form's note)" \
  [list [v_all $LP] [t_ans ase::meas_name_shadows ngspice [v_bench $VRUN $LP] 1]] {{{} {} {} {}} {}}
check "H2179-D3 the same with a resampled plot: lin = Resample; n = the average of v(n) ON lin; top = the maximum\
 of v(n); q2 = the maximum of v(n) ON lin: top keeps its figure, and q2, written behind n in the plot of lin,\
 is named behind n from both sides" \
  [list [v_all $LS] [t_ans ase::meas_name_shadows ngspice [v_bench $VRUN $LS] 1]] {{{} {} {} n} q2}
check "H2179-D4 and a measurement n of the analysis's own plot: top, behind it in that plot, is named behind n;\
 q, measured on the resampled plot, is in another group and is not" \
  [list [v_all $LR] [t_ans ase::meas_name_shadows ngspice [v_bench $VRUN $LR] 0]] {{{} {} {} n} top}
## the campaign's table on disk behind the stand-in simulator that files a stock one's lines for such a list
set LPA [list [t_m sp fft] [dict merge [t_m a max] {on sp}] [t_m top max] [t_m pre2 min]]
set RP [t_ran2 lp $LPA "ASE-MEAS\ntop = 8.959378e-01\npre2 = 0.000000e+00\na = 2.448855e-01\n"]
set idx [t_index $RP]
set ct [lsearch -exact [lindex $idx 0] top] ; set cp [lsearch -exact [lindex $idx 0] pre2]
check "H2179-D5 a campaign of two points with such a list (a = the maximum of v(a) ON the spectrum sp, top and\
 pre2 behind it), every point's file holding a stock simulator's lines: the table's file holds the figures\
 of top and pre2 in both rows" \
  [list [t_how $::t_ran2] [expr {$ct > 0 && $cp > 0}] [lmap r [lrange $idx 1 end] {list [lindex $r $ct] [lindex $r $cp]}]] \
  [list {done NONE} 1 {{8.959378e-01 0.000000e+00} {8.959378e-01 0.000000e+00}}]

## ── S: THE SPELLINGS ────────────────────────────────────────────────────────────────────────────────────
set LT [list [m n avg v(n)] [m s0 max v(n)] [m s1 max n] [m s2 max V(N)] [m s3 max v(n2)]]
set LA [list [m n2 min vm(n2) ac] [m g0 max v(n2) ac] [m g1 max vdb(n2) ac] [m g2 max vm(n2) ac] [m g3 min vp(n2) ac] \
  [m g4 max vr(n2) ac] [m g5 max vi(n2) ac] [m g6 max n2 ac] [m g7 max VDB(N2) ac] [m g8 max vdb(n) ac]]
check "H2179-S1 behind n = the average of v(n), transient: the rows that read v(n), the bare name n and V(N) are\
 named behind n, the row that reads v(n2) is not; behind n2 = the minimum of vm(n2), AC: the rows that read\
 v(n2), vdb(n2), vm(n2), vp(n2), vr(n2), vi(n2), the bare name n2 and VDB(N2) are named behind n2, the row\
 that reads vdb(n) is not" \
  [list [v_all $LT] [v_all $LA]] {{{} n n n {}} {{} n2 n2 n2 n2 n2 n2 n2 n2 {}}}
set LN [list [m n avg v(n)] [p e 2*n] [p e1 v(n)+n] [m g0 max vdb(n) ac] [m g1 max n ac] [m x0 max v(n,a)] [m x1 max abs(n)] \
  [m vx avg v(vx)] [m x2 max i(vx)] [m x3 max v(a) tran when v(n)] [m lin linearize v(n)] [m x4 when v(a) tran value n dir rise]]
check "H2179-S2 the neighbours that are left as they are: an Expression over other measurements (2*n, v(n)+n: for\
 that kind the name IS the measurement); a row on another analysis (the maximum of vdb(n) and of the bare n in\
 the AC, behind a measurement n of the transient); v(n,a) and abs(n) (no simulator gives a figure for them, in\
 front or behind); i(vx) behind a measurement vx (the current of the source Vx); a row whose text holds v(n)\
 under a key that is no field of its Kind (a Maximum with a stray `when`, a Resample with a stray `target`);\
 and the name in a field that holds a figure (the Value of a crossing)" \
  [v_all $LN] {{} {} {} {} {} {} {} {} {} {} {} {}}
set stA [v_bench $VRUN $LA]
set resA [t_ans ase::meas_results ngspice $stA "ASE-MEAS\nn2 = 1.265393e-04\ng0 = 1.265393e-04\ng1 = 1.265393e-04\ng2 = 1.265393e-04\ng3 = 1.265393e-04\ng4 = 1.265393e-04\ng5 = 1.265393e-04\ng6 = 1.265393e-04\ng7 = 1.265393e-04\ng8 = -3.010300e+00\n"]
check "H2179-S3 the reader of what a run measured, over the lines a stock ngspice files for the AC list (the\
 measurement's figure under every row behind it): each such row has no figure, and its cell names what was\
 typed in that row (vdb(n2), the bare n2, VDB(N2)); the measurement and the row on the other net keep theirs" \
  [list [v_row $resA n2] [v_row $resA g0] [v_row $resA g1] [v_row $resA g6] [v_row $resA g7] [v_row $resA g8]] \
  [list {ok 1.265393e-04 {}} [list failed {} [v_why n2 v(n2)]] [list failed {} [v_why n2 vdb(n2)]] \
        [list failed {} [v_why n2 n2]] [list failed {} [v_why n2 VDB(N2)]] {ok -3.010300e+00 {}}]
check "H2179-S4 the form's note (issue 2136) says `reads v(n2)`, so it names only the rows that are typed so: of\
 the AC list, g0 alone" \
  [t_ans ase::meas_name_shadows ngspice [v_bench $VRUN $LA] 0] g0
## the spellings no simulator gives a figure for, in front of the measurement or behind it (rows H2179-L run
## them): the cell's rule does not judge them, so the cell keeps the simulator's general words
set LG [list [m n avg v(n)] [m t0 max {v( n )}] [m t1 max abs(v(n))] [m t2 max v(n)-v(a)] [m t3 max par('v(n)')] \
  [m t4 max vm(n)] [m t5 max vr(n)] [m t6 max vi(n)] [m t7 max vdb(n)] [m t8 max vp(n)] \
  [m n2 min vm(n2) ac] [m a0 max db(v(n2)) ac] [m a1 max mag(v(n2)) ac] [m a2 max par('vdb(n2)') ac] [m a3 max {vdb( n2 )} ac]]
check "H2179-S5 a spelling is judged only where it is the WHOLE of a signal field with no blank inside, and the\
 vdb family only on a row of an AC analysis. Behind n (transient): v( n ) with blanks, abs(v(n)), v(n)-v(a),\
 par('v(n)'), and vm(n), vr(n), vi(n), vdb(n), vp(n); behind n2 (AC): db(v(n2)), mag(v(n2)), par('vdb(n2)') and\
 vdb( n2 ) with blanks: none of them is named behind the measurement" \
  [v_all $LG] {{} {} {} {} {} {} {} {} {} {} {} {} {} {} {}}
## a row that names its analysis by the handle alone (a script's row: no type in it) is judged by the analysis it
## is bound to
proc mh {name kind target h} { return [dict create name $name kind $kind enabled 1 id $h target $target] }
set LH [list [m n avg v(n)] [mh h0 max vdb(n) tran1] [mh h1 max v(n) tran1] [m n2 min vm(n2) ac] [mh h2 max vdb(n2) ac1] [mh h3 max n2 ac1]]
check "H2179-S6 a row that names its analysis by the handle alone: vdb(n) bound to the transient is not named, v(n) there is; vdb(n2) and the bare n2 bound to the AC are" \
  [v_all $LH] {{} {} n {} n2 n2}

## ── W: A NET IS A NAME IN A NODE POSITION ───────────────────────────────────────────────────────────────
set WN [t_wr [file join $scratch w_nets.spice] "* words\nV1 a 0 dc 0 ac 1 pulse 0 1 1u 10n 10n 5u 12u\nR1 a n 1k\nC1 n 0 1n\nM1 d g s b nch w=1u l=1u\n\
X1 p q sub1 par=3\nE1 eo 0 d s 2\nQ1 c b2 e npn\nI1 0 a sin 0 1 1k\n.global vdd\n.subckt sub1 i o\nR1 i inner 1k\nR2 inner o 1k\n.ends\n.end\n"]
proc w_bench {meas} { global VRUN WN ; set st [v_bench $VRUN $meas 0] ; ase::facts_capture $st $WN ; return $st }
set LW [list [m dc avg v(a)] [m d1 max v(dc)] [m nch avg v(a)] [m d2 max v(nch)] [m sub1 avg v(a)] [m d3 max v(sub1)] \
  [m sin avg v(a)] [m d4 max v(sin)] [m inner avg v(a)] [m d5 max v(inner)] [m vdd avg v(a)] [m d6 max v(vdd)] [m eo avg v(a)] [m d7 max v(eo)]]
set stW [w_bench $LW]
check "H2179-W1 the nets this rule takes from a netlist: the names in the node positions of its top-level cards and\
 the globals, and nothing else of a card (not dc, ac, pulse, sin, a figure, the model nch, the cell sub1, a\
 node inside a subcircuit)" \
  [lsort [t_ans ase::meas_result_nets $stW]] {a b b2 c d e eo g n p q s vdd}
check "H2179-W2 so a row that USES a measurement called dc, nch, sub1, sin or inner through v( ) keeps its\
 figure (those are no nets of the bench), and a row behind a measurement called like the global vdd or the\
 net eo has none" \
  [lmap i {1 3 5 7 9 11 13} {t_ans ase::meas_name_shadowed ngspice $stW $i}] {{} {} {} {} {} vdd eo}

## ── Z: NO RUN DIRECTORY SET ─────────────────────────────────────────────────────────────────────────────
set LZ [list [m pre max v(n)] [m n avg v(n)] [m top max v(n)]]
set TZ "ASE-MEAS\npre = 4.807771e-01\nn = 2.074292e-01\ntop = 2.074292e-01\n"
set stZ [v_bench {} $LZ 0]
set dz [file dirname [t_ans ase::meas_path $stZ]]
set cellz [dict get $stZ design cell]
catch {file delete [file join $dz $cellz.spice]}
set z0 [v_row [t_ans ase::meas_results ngspice $stZ $TZ] top]
t_wr [file join $dz $cellz.spice] "$CIRC.end\n"
file mtime [file join $dz $cellz.spice] [expr {[clock seconds] - 60}]
set z1 [v_row [t_ans ase::meas_results ngspice $stZ $TZ] top]
set z2 [v_row [t_ans ase::meas_shown ngspice $stZ $stZ $TZ] top]
check "H2179-Z1 a state that names NO run directory (as every saved state does until Setup > Run Directory is\
 used), no netlist in hand (an unsaved edit of the sheet, a new session), the lines of a stock ngspice: with\
 the run's netlist file beside the measurement file the row top has no figure and says why, in the reader\
 and in what the Measures tab shows; with no netlist file there the nets are not known and the simulator's\
 line is shown" \
  [list [file isdirectory $dz] $z1 $z2 $z0] \
  [list 1 [list failed {} [v_why n v(n)]] [list failed {} [v_why n v(n)]] {ok 2.074292e-01 {}}]
catch {file delete [file join $dz $cellz.spice]}
set nodir [file join $scratch never_made]
set stN [v_bench $nodir $LZ 0]
check "H2179-Z2 nothing is made for the asking: a state whose run directory does not exist answers no nets, and\
 the directory still does not exist; and the directory asked is the one the measurement file is read from,\
 for a state that names a run directory and for one that names none" \
  [list [t_ans ase::meas_result_nets $stN] [file exists $nodir] \
        [expr {[t_ans ase::meas_result_dir $stZ] eq $dz}] \
        [expr {[t_ans ase::meas_result_dir [v_bench $VRUN $LZ 0]] eq [file dirname [ase::meas_path [v_bench $VRUN $LZ 0]]]}]] \
  {{} 0 1 1}

## ── T: THE NETLIST FILE IS READ ONCE ────────────────────────────────────────────────────────────────────
set L75 [list [m n avg v(n)]] ; set T75 "ASE-MEAS\nn = 2.0e-01\n"
for {set i 0} {$i < 74} {incr i} { lappend L75 [m r$i max v(n)] ; append T75 "r$i = 2.0e-01\n" }
set dT [t_newdir t75]
set stT [v_bench $dT $L75 0]
set big $CIRC
for {set i 0} {$i < 39000} {incr i} { append big "R$i n[expr {$i % 3000}] n[expr {($i * 7) % 3000}] 1k\n" }
set bigf [t_wr [file join $dT [dict get $stT design cell].spice] "$big.end\n"]
set ::t_opens 0
proc t_open_seen {cmd op} { if {[string first $::t_bigf $cmd] >= 0} { incr ::t_opens } }
set ::t_bigf $bigf
trace add execution open enter t_open_seen
set us [lindex [time {set shT [ase::meas_shown ngspice $stT $stT $T75]}] 0]
trace remove execution open enter t_open_seen
check "H2179-T1 75 rows behind a measurement called like the net, no netlist in hand, and a netlist file of\
 [expr {[file size $bigf] / 1000}] thousand bytes written this very second beside the measurement file: one asking of\
 what the Measures tab shows opens that file once, and every row behind reads the cause" \
  [list $::t_opens [llength [lsearch -all -glob $shT {* failed {} {- (behind the measurement 'n', v(n) is *}}]]] {1 74}
puts "note: H2179-T1 that asking took [expr {$us / 1000}] ms"

## ── K: EXPORT FOR OPTIMIZER ─────────────────────────────────────────────────────────────────────────────
set KC "* RC bench\nV1 a 0 dc 0 pulse 0 1 1u 10n 10n 5u 12u\nR1 a n 1k\nC1 n 0 1n\n.end\n"
set stK [ase::session_state $gkey]
dict set stK rundir [t_newdir krun]
dict set stK analyses {{type tran enabled 1 stop 24u step 10n}}
dict set stK measurements [list [m pre max v(n)] [m n avg v(n)] [m top max v(n)] [p e v(n)+v(n)]]
ase::session_update $gkey $stK
set PACK [t_newdir kpack]
set kx [t_ans ase::optexport $stK $PACK [dict create netlist_text $KC]]
set frozen [t_rd [file join $PACK measures_state.tcl]]
set KRUN [t_newdir kpoint]
set cellk [dict get $stK design cell]
## a new xschem reads the pack: no netlist is in hand there
set ::ase::netlist_facts_slot [dict create]
proc k_json {text} {
  global frozen KRUN cellk
  t_wr [file join $KRUN ${cellk}_ase.meas] $text
  set j [t_ans ase::optexport_measure [dict get $frozen state] $KRUN {} [dict get $frozen casemode_requested]]
  set o {}
  foreach nm {pre n top e} {
    if {[regexp [format {"name"\s*:\s*"%s"\s*,\s*"verdict"\s*:\s*"([a-z]+)"} $nm] $j -> s]} { lappend o $s } else { lappend o ? }
  }
  lappend o [expr {[string first {behind the measurement 'n', v(n) is that measurement's result} $j] >= 0}]
  return $o
}
check "H2179-K1 a pack of Export for Optimizer for pre = the maximum of v(n), n = the average of v(n), top = the\
 maximum of v(n), e = v(n)+v(n) on a bench with the net n: the pack's frozen bench holds the bench's nets,\
 and its reader, asked as the pack's own script asks it in a new xschem, reports top as failed with the cause\
 over the lines of a stock ngspice (which files the average under top) as over those of the user's build\
 (which files nothing for it); pre, n and e keep their figures" \
  [list [expr {![string match RAISED:* $kx]}] [expr {![catch {dict get [dict get $frozen state] meas_nets} kn] && [lsearch -exact $kn n] >= 0}] \
        [k_json "ASE-MEAS\npre = 9.933024e-01\nn = 4.173938e-01\ntop = 4.173938e-01\ne = 8.347876e-01\n"] \
        [k_json "ASE-MEAS\npre = 9.93302e-01\nn = 4.17394e-01\ne = 8.347876e-01\n"]] \
  [list 1 1 {ok ok failed ok 1} {ok ok failed ok 1}]
## the pack's own script, as an optimizer starts it (a pack of measurements alone is read by the script
## itself, with no xschem)
set PY [lindex [auto_execok python3] 0]
if {$PY eq {}} {
  puts "skip: H2179-K2 the pack's own script measures.py over the lines of each simulator (no python3 on the PATH)"
} else {
  proc k_py {text} {
    global PY PACK KRUN cellk
    t_wr [file join $KRUN ${cellk}_ase.meas] $text
    set rc [catch {exec $PY [file join $PACK measures.py] --rundir $KRUN --json 2>@1} out opt]
    set ec 0
    if {$rc} { set ec [lindex [dict get $opt -errorcode] 2] }
    set j [regsub -all {\s+} $out { }]
    return [list $ec [regexp {"pre": [0-9.eE+-]+,} $j] [regexp {"n": [0-9.eE+-]+,} $j] \
      [regexp {"top": \{ "status": "failed", "msg": "- \(behind the measurement 'n', v\(n\) is that measurement's result, not the net n: to read the net here, give 'n' another name\)" \}} $j] \
      [regexp {"e": [0-9.eE+-]+} $j]]
  }
  check "H2179-K2 that pack's own script, python3 measures.py --rundir <a run's folder> --json, over the lines of a\
 stock ngspice and over those of the user's build: it ends with exit code 1 (not every measure is a number),\
 hands out pre, n and e as numbers, and top as failed with the cause; no figure is handed out for top" \
    [list [k_py "ASE-MEAS\npre = 9.933024e-01\nn = 4.173938e-01\ntop = 4.173938e-01\ne = 8.347876e-01\n"] \
          [k_py "ASE-MEAS\npre = 9.93302e-01\nn = 4.17394e-01\ne = 8.347876e-01\n"]] \
    {{1 1 1 1 1} {1 1 1 1 1}}
}

## ── X: BOTH SIMULATORS ──────────────────────────────────────────────────────────────────────────────────
set LX [list [m f0 max v(n)] [m f1 max vm(n2) ac] [m f2 max vdb(n2) ac] \
  [m n avg v(n)] [m b0 max v(n)] [m b1 max n] [m b2 max V(N)] [m b3 max v(n2)] \
  [m n2 min vm(n2) ac] [m c0 max v(n2) ac] [m c1 max vdb(n2) ac] [m c2 max vm(n2) ac] [m c3 min vp(n2) ac] \
  [m c4 max vr(n2) ac] [m c5 max vi(n2) ac] [m c6 max n2 ac] [m c7 max vdb(n) ac]]
## the closing table: every spelling once in FRONT of the measurement (f, g) and once BEHIND it (b, h); TT in the
## transient with n = the average of v(n), TA in the AC with n2 = the minimum of vm(n2)
set SPT {v(n) n V(N) {v( n )} vm(n) vr(n) vi(n) vdb(n) vp(n) abs(v(n)) v(n)-v(a) v(n,a) par('v(n)') v(n2)}
set SPA {v(n2) vdb(n2) vm(n2) vp(n2) vr(n2) vi(n2) db(v(n2)) n2 mag(v(n2)) v(n2,a) par('vdb(n2)')}
set TT {} ; set i 0
foreach s $SPT { lappend TT [m f$i max $s] ; incr i }
lappend TT [m n avg v(n)]
set i 0
foreach s $SPT { lappend TT [m b$i max $s] ; incr i }
set TA {} ; set i 0
foreach s $SPA { lappend TA [m g$i max $s ac] ; incr i }
lappend TA [m n2 min vm(n2) ac]
set i 0
foreach s $SPA { lappend TA [m h$i max $s ac] ; incr i }
proc v_filed {text nm} {
  foreach l [split $text "\n"] { if {[regexp "^\\s*$nm\\s*=\\s*(\\S+)" $l -> v]} { return $v } }
  return NOTHING
}
## for the spellings `want` of the list SP: {the simulator filed nothing in front, nothing behind, and the cell
## behind reads the simulator's general words}
proc v_lines {res text SP fp bp want} {
  set o {}
  foreach s $want {
    set i [lsearch -exact $SP $s]
    lappend o [list [expr {[v_filed $text $fp$i] eq {NOTHING}}] [expr {[v_filed $text $bp$i] eq {NOTHING}}] \
      [string match {failed {} {the simulator did not report this measurement*}} [v_row $res $bp$i]]]
  }
  return $o
}
set sims [v_sims]
foreach {want prog} {stock {a stock ngspice (XSCHEM_TEST_NGSPICE_STOCK, or /usr/bin/ngspice)} fork {the user's ngspice build (XSCHEM_TEST_NGSPICE_FORK, or an entry of ~/.xschem/ase_simulators)}} {
  if {[lsearch -exact $sims $want] < 0} {
    puts "skip: H2179-X1, H2179-X2 and H2179-L1 to H2179-L5 on $prog: that program is not there, so these rows did not start it"
  }
}
foreach {sn bin} $sims {
  lassign [v_real LX $LX $sn $bin] st text d
  set res [t_ans ase::meas_results ngspice $st $text]
  set vn [v_max [v_raw [file join $d tran.raw] v(n)]]
  set vm [v_max [v_mag [v_raw [file join $d ac.raw] v(n2)]]]
  set behind {}
  foreach {nm front spell} {b0 n v(n) b1 n n b2 n V(N) c0 n2 v(n2) c1 n2 vdb(n2) c2 n2 vm(n2) c3 n2 vp(n2) c4 n2 vr(n2) c5 n2 vi(n2) c6 n2 n2} {
    lappend behind [expr {[v_row $res $nm] eq [list failed {} [v_why $front $spell]]}]
  }
  check "H2179-X1 ($sn) the RC deck with ASE-L's own lines run on $bin: every row behind a measurement called like\
 its net (v( ), the bare name, V( ), and in the AC v( ), vdb( ), vm( ), vp( ), vr( ), vi( ), the bare name)\
 has no figure and names what was typed; the rows in front and the rows on another net or another analysis\
 show the simulator's figure, which is the one read here from the raw file (the maximum of v(n) in the\
 transient; of the magnitude of v(n2) in the AC, and that in dB)" \
    [list $behind [lindex [v_row $res f0] 0] [v_near [lindex [v_row $res f0] 1] $vn] \
          [lindex [v_row $res f1] 0] [v_near [lindex [v_row $res f1] 1] $vm] \
          [lindex [v_row $res f2] 0] [v_near [lindex [v_row $res f2] 1] [expr {20 * log10($vm)}]] \
          [lindex [v_row $res b3] 0] [lindex [v_row $res c7] 0]] \
    {{1 1 1 1 1 1 1 1 1 1} ok 1 ok 1 ok 1 ok ok}
  set o {}
  foreach {name L} [list LP $LP LS $LS LR $LR] {
    lassign [v_real $name $L $sn $bin] st text d
    set res [t_ans ase::meas_results ngspice $st $text]
    set vn [v_max [v_raw [file join $d tran.raw] v(n)]]
    set top [v_row $res top]
    lappend o [list [lindex $top 0] [expr {[lindex $top 0] eq {ok} ? [v_near [lindex $top 1] $vn] : [expr {$top eq [list failed {} [v_why n v(n)]]}]}]]
    if {$name eq {LS}} { lappend o [expr {[v_row $res q2] eq [list failed {} [v_why n v(n)]]}] }
  }
  check "H2179-X2 ($sn) the three lists with a plot-making row run on $bin: behind a measurement n measured ON the\
 spectrum, and ON the resampled plot, the plain row top shows the simulator's figure, which is the maximum of\
 v(n) read here from the raw file; the row q2 behind n in the resampled plot has no figure; and behind a\
 measurement n of the analysis's own plot top has no figure and says why" \
    $o {{ok 1} {ok 1} 1 {failed 1}}
  lassign [v_real TT $TT $sn $bin] st textT
  set resT [t_ans ase::meas_results ngspice $st $textT]
  lassign [v_real TA $TA $sn $bin] st textA
  set resA [t_ans ase::meas_results ngspice $st $textA]
  check "H2179-L1 ($sn) the vdb family in a TRANSIENT, behind n = the average of v(n): vm(n), vr(n), vi(n), vdb(n)\
 and vp(n) are filed with nothing by $bin, in front of the measurement and behind it, and the cell behind reads\
 the simulator's general words (the measurement in front is not why it has no figure)" \
    [v_lines $resT $textT $SPT f b {vm(n) vr(n) vi(n) vdb(n) vp(n)}] {{1 1 1} {1 1 1} {1 1 1} {1 1 1} {1 1 1}}
  check "H2179-L2 ($sn) par('vdb(n2)') in the AC, behind n2 = the minimum of vm(n2): nothing filed in front or\
 behind, the general words" \
    [v_lines $resA $textA $SPA g h {par('vdb(n2)')}] {{1 1 1}}
  check "H2179-L3 ($sn) v( n ) with blanks, abs(v(n)), v(n)-v(a) and par('v(n)') in the transient: nothing filed in\
 front or behind, the general words" \
    [v_lines $resT $textT $SPT f b [list {v( n )} abs(v(n)) v(n)-v(a) par('v(n)')]] {{1 1 1} {1 1 1} {1 1 1} {1 1 1}}
  check "H2179-L4 ($sn) db(v(n2)) and mag(v(n2)) in the AC: nothing filed in front or behind, the general words" \
    [v_lines $resA $textA $SPA g h {db(v(n2)) mag(v(n2))}] {{1 1 1} {1 1 1}}
  check "H2179-L5 ($sn) v(n,a) in the transient and v(n2,a) in the AC: nothing filed in front or behind, the\
 general words" \
    [list [v_lines $resT $textT $SPT f b {v(n,a)}] [v_lines $resA $textA $SPA g h {v(n2,a)}]] {{{1 1 1}} {{1 1 1}}}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
t_finish
