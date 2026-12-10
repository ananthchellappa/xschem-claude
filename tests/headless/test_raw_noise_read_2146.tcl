# issue 2146 -- WHICH PLOT OF A RESULTS FILE ANSWERS A READ THAT ASKS FOR `noise`.
#
# A noise analysis leaves two plots: the totals (`Integrated Noise`, one point)
# and the spectra (`Noise Spectral Density Curves`, one point per frequency).
# read_dataset() in src/save.c gave a read asking for `noise` both alike, first
# in file order, and dropped the second at the variable-count mismatch. ASE-L's
# deck writes the plot the analysis leaves current and then steps back, which
# puts the TOTALS FIRST: such a read was handed one point and no spectrum, and
# the Waveform Viewer said `holds one point: no curve is drawn from it`.
#
# The rule (written above the `integrated noise` arm of read_dataset()): for a
# caller that asked for `noise`, totals that stand before the first plot the
# read takes are held back, and so is every later totals plot of that file;
# they answer only when the read took no plot at all. In a file whose curves
# stand first the arm answers as it always did, so such a file is read as
# before.
#
# HOW THE EXPECTED ANSWERS ARE MADE. nz_want builds each from the fixture table
# (the names in file order, each column of numbers), never from a read. Every
# number is a binary fraction of few figures that the ascii reader's own
# number parser (my_atof(), single precision) takes without a rounding, so
# the ascii and the binary form store the same values and `xschem raw values`
# prints them as they are written here (doc/claude/TEST_LESSONS.md, section 4).
#
# Groups (rows are named T2146-<group><n>):
#   A  the rule: a file in the order ASE-L writes (totals first), alone, with an
#      operating point behind it, and with AC and a transient before it; both
#      block forms; both read doors (`xschem raw read`, `xschem raw_read`).
#   B  a file whose curves stand first (a hand-made run): what it gave.
#   C  totals and no spectrum: the totals still answer `noise`.
#   D  two noise runs in one file: totals first, the spectra of both, a
#      dataset each; curves first, the first run's, as it was.
#   E  the names `.options sqrnoise` gives the two plots.
#   F  every other read of the totals-first file: op, a read that names no
#      type, tran, ac.
#   G  a file that is already loaded: the read asking `noise` after a read
#      that named no type; no second table; a refused read leaves what was
#      loaded.
#   H  the consequences the rule has, pinned as built (each is in the comment
#      over the arm and in the issue's Limits).
#   V  what the Waveform Viewer's question and ASE-L's attach see, with no
#      display: `wviewer::one_point`, `ase::attach_dbs`, and the totals as the
#      Outputs pane reads them (`ase::raw_scalars`).
#   K  a binary block that ends before its count is read as it always was
#      (issue 0299, which is the user's to rule and is not touched): the
#      header's count stands, nothing is said.
#   L  a count that lies in a header (negative, beyond what can be indexed, a
#      product that does not fit), in the totals' header and in the spectra's,
#      each file in an xschem of its own under a time limit: refused, xschem
#      lives, a good file read right after is whole. A count of 0 in a plot
#      that is only stepped over is stepped over, and a refusal at the step
#      leaves the tables that were loaded.
#   S  a file a simulator wrote (stock ngspice, ASE-L's order): the names and
#      their order as the simulator spells them.
#   R  (display) a saved result of a noise-alone run, opened through Results >
#      `Select…`: the plot button and Ctrl-R draw its two spectra.
#
# Run from the repository root:
#   tests/headless/run_suites.sh [--nogui] test_raw_noise_read_2146

source [file join [file dirname [info script]] scratch.tcl]
# the session, the viewer and the saved results of group R (the display arm):
# the shared rows library. Sourced BEFORE this suite's own check procs, which
# take the names `check` and `pcall` back (the library's helpers ask no more
# of `pcall` than this one gives).
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]

set fail 0
set npass 0
proc check {name ok detail} {
  global fail npass
  if {$ok} { puts "ok:   $name $detail"; incr npass } \
  else { puts "FAIL: $name $detail"; incr fail }
}
proc eqcheck {name got want} {
  check $name [expr {$got eq $want}] "(got '$got' want '$want')"
}
proc pcall {args} {
  if {[catch {uplevel 1 $args} r]} { return "ERR:$r" }
  return $r
}

set tmp [test_scratch raw_noise_read_2146]
set scratch $tmp

# ---------------------------------------------------------------------------
# The plots the files are made of: {plot name} {flags} {variables: name type}
# {points} {header lines that follow `Plotname:`} {what is wrong}.
# TOT/NSD are a noise run as a simulator writes it: the totals carry `v(...)`
# wrappers and the spectra do not, a saved device current rides in both, and
# the spectra have one variable more (the frequency). TOT2/NSD2 are a second
# run with other numbers. TOTQ/NSQ carry the names of `.options sqrnoise`
# (both plots renamed, and the totals without their `v(...)` wrapper, as both
# simulators write them: row T2146-S holds the plain form from a real file).
# TOTC has a casemode line of its own. TOTS is a point one value short (ascii
# only). NSDB's and OPB's `No. Points:` holds a word. PN is a plot whose whole name is
# the word `noise`. A saved device current is the same number in a run's two
# plots; row T2146-0 holds that the answers are told apart all the same. The
# totals have another count of variables than the operating point, as in a
# simulator's file (with the same count a read that names no type appends
# the one to the other: rows M-equal of test_raw_ascii_point_bounds.tcl).
# ---------------------------------------------------------------------------
proc nz_plots {} {
  return {
    TOT  {{Integrated Noise} real
          {{v(onoise_total) voltage} {i(@r1[i]) current} {v(inoise_total) voltage}}
          {{0.015625 0.5 0.03125}}}
    TOT2 {{Integrated Noise} real
          {{v(onoise_total) voltage} {i(@r1[i]) current} {v(inoise_total) voltage}}
          {{0.0625 0.25 0.125}}}
    TOTQ {{Integrated Noise - V^2 or A^2} real
          {{onoise_total voltage} {i(@r1[i]) current} {inoise_total voltage}}
          {{0.015625 0.5 0.03125}}}
    TOTC {{Integrated Noise} real
          {{v(onoise_total) voltage} {i(@r1[i]) current} {v(inoise_total) voltage}}
          {{0.015625 0.5 0.03125}} {{Option: casemode=preserve}}}
    TOTS {{Integrated Noise} real
          {{v(onoise_total) voltage} {i(@r1[i]) current} {v(inoise_total) voltage}}
          {{0.015625 0.5}}}
    NSD  {{Noise Spectral Density Curves} real
          {{frequency {frequency grid=3}} {i(@r1[i]) current}
           {inoise_spectrum voltage-density} {onoise_spectrum voltage-density}}
          {{1 0.5 0.0625 0.75} {10 0.5 0.03125 0.375} {100 0.5 0.015625 0.1875}
           {1000 0.5 0.0078125 0.140625} {10000 0.5 0.00390625 0.125}}}
    NSD2 {{Noise Spectral Density Curves} real
          {{frequency {frequency grid=3}} {i(@r1[i]) current}
           {inoise_spectrum voltage-density} {onoise_spectrum voltage-density}}
          {{1 0.25 0.1875 2.25} {10 0.25 0.125 1.5} {100 0.25 0.0625 1.25}
           {1000 0.25 0.03125 0.875} {10000 0.25 0.015625 0.625}}}
    NSQ  {{Noise Spectral Density Curves - (V^2 or A^2)/Hz} real
          {{frequency {frequency grid=3}} {i(@r1[i]) current}
           {inoise_spectrum voltage-density} {onoise_spectrum voltage-density}}
          {{1 0.5 0.0625 0.75} {10 0.5 0.03125 0.375} {100 0.5 0.015625 0.1875}
           {1000 0.5 0.0078125 0.140625} {10000 0.5 0.00390625 0.125}}}
    NSDB {{Noise Spectral Density Curves} real
          {{frequency {frequency grid=3}} {i(@r1[i]) current}
           {inoise_spectrum voltage-density} {onoise_spectrum voltage-density}}
          {{1 0.5 0.0625 0.75} {10 0.5 0.03125 0.375}} {} badpts}
    PN   {{noise} real
          {{frequency {frequency grid=3}} {v(x) voltage}}
          {{2 6.5} {20 7.5} {200 8.5}}}
    OP   {{Operating Point} real
          {{v(in) voltage} {v(out) voltage} {i(v1) current} {i(@r1[i]) current}}
          {{1.5 1.25 -0.375 0.5}}}
    OPB  {{Operating Point} real
          {{v(in) voltage} {v(out) voltage} {i(v1) current} {i(@r1[i]) current}}
          {{1.5 1.25 -0.375 0.5}} {} badpts}
    TR   {{Transient Analysis} real
          {{time time} {v(in) voltage} {v(out) voltage} {i(v1) current}}
          {{0 3 2.25 -0.875} {0.5 3.5 2.5 -1.125}}}
    AC   {{AC Analysis} complex
          {{frequency {frequency grid=3}} {v(out) voltage}}
          {{{1 0} {4 3}} {{10 0} {3 4}}}}
  }
}
# One plot as a simulator writes it: a `Values:` block (form ascii) or a
# `Binary:` block of native doubles (form bin). `eol` is the line end.
proc nz_plot {form key {eol "\n"}} {
  foreach {name flags vars rows extra wrong} [dict get [nz_plots] $key] break
  set h "Title: issue 2146 fixture${eol}Date: Wed Dec  9 00:00:00  2026${eol}"
  append h "Command: a simulator, by hand${eol}Plotname: $name${eol}"
  foreach x $extra { append h "$x${eol}" }
  set npts [llength $rows]
  if {$wrong eq {badpts}} { set npts several }
  append h "Flags: $flags${eol}No. Variables: [llength $vars]${eol}No. Points: $npts${eol}Variables:${eol}"
  set i 0
  foreach v $vars { append h "\t$i\t[lindex $v 0]\t[lindex $v 1]${eol}" ; incr i }
  if {$form eq {bin}} {
    append h "Binary:${eol}"
    foreach r $rows {
      if {$flags eq {complex}} { foreach c $r { append h [binary format d2 $c] } } \
      else { append h [binary format d* $r] }
    }
    return $h
  }
  append h "Values:${eol}"
  set n 0
  foreach r $rows {
    set lead $n
    foreach x $r {
      if {$flags eq {complex}} { set x [join $x ,] }
      append h "$lead\t$x${eol}" ; set lead {}
    }
    append h $eol
    incr n
  }
  return $h
}
# Write one file made of `items` (plots of nz_plots, in this order); answers
# its path. The name says the form and the order, so no two rows share a file.
proc nz_file {form items {eol "\n"}} {
  set f [file join $::tmp "[string tolower [join $items _]]_$form[expr {$eol eq "\n" ? {} : {_crlf}}].raw"]
  set body {}
  foreach it $items { append body [nz_plot $form $it $eol] }
  set fp [open $f w]
  fconfigure $fp -translation binary
  puts -nonewline $fp $body
  close $fp
  return $f
}
# What a read that took the plots `keys` (one, or several of the same
# variables: a dataset each) must answer, built from the fixture table. `cm`
# is the header's case mode as the reader names it.
proc nz_want {keys {type noise} {cm unknown}} {
  set names {}
  foreach v [lindex [dict get [nz_plots] [lindex $keys 0]] 2] { lappend names [lindex $v 0] }
  set rows {}
  foreach key $keys { set rows [concat $rows [lindex [dict get [nz_plots] $key] 3]] }
  set cols {}
  for {set c 0} {$c < [llength $names]} {incr c} {
    set col {}
    foreach r $rows { lappend col [lindex $r $c] }
    lappend cols [join $col { }]
  }
  return "$type ds=[llength $keys] pts=[llength $rows] cm=$cm names=<$names> values=<[join $cols { | }]>"
}
# The same for the first `n` points of plot `key` (a block cut short).
proc nz_want_first {key n {type noise}} {
  foreach {name flags vars rows} [dict get [nz_plots] $key] break
  set names {}
  foreach v $vars { lappend names [lindex $v 0] }
  set rows [lrange $rows 0 [expr {$n - 1}]]
  set cols {}
  for {set c 0} {$c < [llength $names]} {incr c} {
    set col {}
    foreach r $rows { lappend col [lindex $r $c] }
    lappend cols [join $col { }]
  }
  return "$type ds=1 pts=$n cm=unknown names=<$names> values=<[join $cols { | }]>"
}
# The current table, as one string.
proc nz_now {} {
  set names [split [string trim [pcall xschem raw list]] "\n"]
  set vals {}
  foreach n $names { lappend vals [string trim [pcall xschem raw values $n -1]] }
  set a "[pcall xschem raw sim_type] ds=[pcall xschem raw datasets] pts=[pcall xschem raw points]"
  append a " cm=[pcall xschem raw casemode -header] names=<$names> values=<[join $vals { | }]>"
  return $a
}
# What one read answers on an empty registry, through one of the two read
# doors; `-` is a read that names no type. A refused read answers what it
# left behind. (`xschem raw_read` answers nothing: whether a table is loaded
# is asked after it.)
proc nz_ans {f asked {door read}} {
  catch {xschem raw clear}
  if {$door eq {raw_read}} {
    if {$asked eq {-}} { pcall xschem raw_read $f } else { pcall xschem raw_read $f $asked }
    set r [expr {[pcall xschem raw loaded] >= 0 ? 1 : 0}]
  } elseif {$asked eq {-}} { set r [pcall xschem raw read $f] } else { set r [pcall xschem raw read $f $asked] }
  if {$r ne {1}} {
    set left [pcall xschem raw points]
    catch {xschem raw clear}
    return "refused($r) left=<$left>"
  }
  set a [nz_now]
  catch {xschem raw clear}
  return $a
}
proc nz_slots {} {
  set n 0
  foreach ln [split [string trim [pcall xschem raw info]] "\n"] {
    set ln [string trim $ln]
    if {$ln ne {} && ![string match {* current} $ln]} { incr n }
  }
  return $n
}
proc nz_first {} { return [lindex [split [string trim [pcall xschem raw list]] "\n"] 0] }
set REFUSED {refused(0) left=<ERR:No raw file loaded>}

# T2146-0 -- the comparison is not vacuous: the spectra's answer is not the
# totals' answer, the second run's is not the first's, and no name of the
# spectra is a name of the totals.
set nz_clash {}
foreach v [lindex [dict get [nz_plots] TOT] 2] {
  foreach w [lindex [dict get [nz_plots] NSD] 2] {
    if {[lindex $v 0] eq [lindex $w 0] && [lindex $v 0] ne {i(@r1[i])}} { lappend nz_clash [lindex $v 0] }
  }
}
check T2146-0-the-fixtures-tell-the-plots-apart \
  [expr {![llength $nz_clash] && [nz_want NSD] ne [nz_want TOT] && [nz_want NSD] ne [nz_want NSD2]
         && [nz_want NSD] eq [nz_want NSQ] && [nz_want TOT] ne [nz_want TOT2]
         && [nz_want PN] ne [nz_want NSD]}] \
  "(names in both plots: '$nz_clash')"

# ---------------------------------------------------------------------------
# A -- THE RULE. A file in the order ASE-L writes: the totals, then the
#      spectra. A read asking `noise` is given the spectra: the sweep
#      (`frequency`) first, every point, through both doors, in both forms.
#      Before the rule each of these answered the one point of the totals.
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  foreach {tag items} {alone {TOT NSD} op-behind {TOT NSD OP} ac-tran-before {AC TR TOT NSD OP} op-before {OP TOT NSD}} {
    set f [nz_file $form $items]
    foreach door {read raw_read} {
      eqcheck T2146-A-$form-$tag-$door-asked-noise-gives-the-spectra [nz_ans $f noise $door] [nz_want NSD]
    }
  }
}
# the sweep of that read is the frequency, 5 points, first to last
set f [nz_file bin {TOT NSD OP}]
catch {xschem raw clear}
set r [pcall xschem raw read $f noise]
eqcheck T2146-A-the-sweep-is-the-frequency-from-first-to-last \
  [list $r [nz_first] [string trim [pcall xschem raw values frequency -1]] [pcall xschem raw points] [pcall xschem raw vars]] \
  {1 frequency {1 10 100 1000 10000} 5 4}
catch {xschem raw clear}

# ---------------------------------------------------------------------------
# B -- A FILE WHOSE CURVES STAND FIRST (a hand-made run). It gave the spectra
#      and still does; and the two orders now answer alike.
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  foreach {tag items} {alone {NSD TOT} op-behind {NSD TOT OP} op-before {OP NSD TOT}} {
    set f [nz_file $form $items]
    foreach door {read raw_read} {
      eqcheck T2146-B-$form-curves-first-$tag-$door-asked-noise-gives-the-spectra [nz_ans $f noise $door] [nz_want NSD]
    }
  }
  eqcheck T2146-B-$form-the-two-orders-answer-alike \
    [nz_ans [nz_file $form {TOT NSD}] noise] [nz_ans [nz_file $form {NSD TOT}] noise]
}

# ---------------------------------------------------------------------------
# C -- TOTALS AND NO SPECTRUM. The totals are the file's answer to `noise`, as
#      they were; a file with neither is refused.
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  foreach {tag items} {alone {TOT} op-behind {TOT OP} op-before {OP TOT} tran-before {TR TOT}} {
    eqcheck T2146-C-$form-totals-only-$tag-asked-noise-gives-the-totals \
      [nz_ans [nz_file $form $items] noise] [nz_want TOT]
  }
  eqcheck T2146-C-$form-no-noise-plot-at-all-is-refused \
    [list [nz_ans [nz_file $form {OP}] noise] [nz_ans [nz_file $form {AC TR OP}] noise]] [list $REFUSED $REFUSED]
}

# ---------------------------------------------------------------------------
# D -- TWO NOISE RUNS IN ONE FILE. Totals first (two noise rows of an ASE-L
#      run): the spectra of both runs, a dataset each, as two AC or transient
#      runs of one file are read; an operating point behind them changes
#      nothing. Curves first: the first run's spectra, as it was -- the totals
#      behind them end the read at their other count of variables.
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  foreach {tag items} {alone {TOT NSD TOT2 NSD2} op-behind {TOT NSD TOT2 NSD2 OP}} {
    foreach door {read raw_read} {
      eqcheck T2146-D-$form-two-runs-totals-first-$tag-$door-give-the-spectra-of-both-a-dataset-each \
        [nz_ans [nz_file $form $items] noise $door] [nz_want {NSD NSD2}]
    }
  }
  eqcheck T2146-D-$form-two-runs-curves-first-give-the-first-runs-spectra-as-they-did \
    [nz_ans [nz_file $form {NSD TOT NSD2 TOT2}] noise] [nz_want NSD]
  eqcheck T2146-D-$form-two-runs-of-totals-and-no-spectrum-give-both-totals-as-they-did \
    [nz_ans [nz_file $form {TOT TOT2 OP}] noise] [nz_want {TOT TOT2}]
}

# ---------------------------------------------------------------------------
# E -- THE NAMES OF `.options sqrnoise`.
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  eqcheck T2146-E-$form-sqrnoise-names-totals-first-give-the-spectra \
    [nz_ans [nz_file $form {TOTQ NSQ OP}] noise] [nz_want NSQ]
  eqcheck T2146-E-$form-sqrnoise-names-totals-only-give-the-totals \
    [nz_ans [nz_file $form {TOTQ OP}] noise] [nz_want TOTQ]
}

# ---------------------------------------------------------------------------
# F -- EVERY OTHER READ OF THE TOTALS-FIRST FILE gives what it gave: the
#      operating point to a read asking `op` (issue 1657), the totals as `op`
#      to a read that names no type (and the table is marked), the totals as
#      `op` where the file holds no operating point, the transient, the AC.
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  set f [nz_file $form {AC TR TOT NSD OP}]
  set g [nz_file $form {TOT NSD OP}]
  set h [nz_file $form {TOT NSD}]
  eqcheck T2146-F-$form-asked-op-gives-the-operating-point \
    [list [nz_ans $f op] [nz_ans $g op]] [list [nz_want OP op] [nz_want OP op]]
  eqcheck T2146-F-$form-asked-op-with-no-operating-point-gives-the-totals [nz_ans $h op] [nz_want TOT op]
  eqcheck T2146-F-$form-no-type-named-takes-the-first-plot \
    [list [nz_ans $g -] [nz_ans $h -] [nz_ans [nz_file $form {NSD TOT OP}] -]] \
    [list [nz_want TOT op] [nz_want TOT op] [nz_want NSD]]
  eqcheck T2146-F-$form-asked-tran-gives-the-transient \
    [list [nz_ans $f tran] [nz_ans $g tran]] [list [nz_want TR tran] $REFUSED]
  catch {xschem raw clear}
  set r [pcall xschem raw read $f ac]
  eqcheck T2146-F-$form-asked-ac-gives-the-ac-sweep \
    [list $r [pcall xschem raw sim_type] [pcall xschem raw points] \
          [split [string trim [pcall xschem raw list]] "\n"] [string trim [pcall xschem raw values v(out) -1]]] \
    {1 ac 2 {frequency ph(frequency) re(frequency) im(frequency) v(out) ph(out) re(out) im(out)} {5 5}}
  catch {xschem raw clear}
  pcall xschem raw read $g
  eqcheck T2146-F-$form-the-table-of-a-read-that-named-no-type-is-marked-as-the-totals \
    [list [nz_first] [pcall xschem raw totals_as_op]] {v(onoise_total) 1}
  catch {xschem raw clear}
}

# ---------------------------------------------------------------------------
# G -- A FILE THAT IS ALREADY LOADED.
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  set g [nz_file $form {TOT NSD OP}]
  # a read that named no type stored the totals under `op`; the read asking
  # `noise` is a second table of the same file and holds the spectra
  catch {xschem raw clear}
  set r1 [pcall xschem raw read $g]
  set r2 [pcall xschem raw read $g noise]
  eqcheck T2146-G-$form-asked-noise-after-a-read-that-named-no-type-gives-the-spectra-in-a-table-of-its-own \
    [list $r1 $r2 [nz_now] [nz_slots]] [list 1 1 [nz_want NSD] 2]
  # asked again: the registry switches to the table it holds; nothing is added
  set r3 [pcall xschem raw read $g noise]
  eqcheck T2146-G-$form-asked-noise-again-adds-no-table [list $r3 [nz_now] [nz_slots]] [list 1 [nz_want NSD] 2]
  # and the request that names `op` is still given the operating point (issue 1657)
  set r4 [pcall xschem raw read $g op]
  eqcheck T2146-G-$form-asked-op-after-both-gives-the-operating-point [list $r4 [nz_now] [nz_slots]] [list 1 [nz_want OP op] 2]
  catch {xschem raw clear}
  # totals only, asked twice: one table, the totals
  set t [nz_file $form {TOT OP}]
  set r1 [pcall xschem raw read $t noise]
  set r2 [pcall xschem raw read $t noise]
  eqcheck T2146-G-$form-totals-only-asked-noise-twice-is-one-table [list $r1 $r2 [nz_now] [nz_slots]] [list 1 1 [nz_want TOT] 1]
  catch {xschem raw clear}
}
# a read that falls back on the totals and is refused there leaves what was
# loaded before it: the totals' block is a value short (ascii)
set fop [nz_file ascii {OP}]
catch {xschem raw clear}
set r1 [pcall xschem raw read $fop op]
set r2 [pcall xschem raw read [nz_file ascii {TOTS}] noise]
eqcheck T2146-G-a-refused-read-of-the-totals-leaves-the-table-that-was-loaded \
  [list $r1 $r2 [pcall xschem raw rawfile] [nz_now] [nz_slots]] [list 1 0 $fop [nz_want OP op] 1]
catch {xschem raw clear}

# ---------------------------------------------------------------------------
# H -- THE CONSEQUENCES, PINNED AS BUILT (the comment over the `integrated
#      noise` arm of read_dataset() and the issue's Limits name each).
# ---------------------------------------------------------------------------
# H1 -- a `No. Points:` line that cannot be read in the SPECTRUM's header. It
#       stood behind the variable-count mismatch and was never met: the totals
#       answered and what was loaded stayed. It is met now: the file is refused
#       and every loaded table is cleared, as a read of that spectrum alone
#       always did (the second leg: the same header with no totals before it).
foreach form {ascii bin} {
  set keep1 [nz_file $form {OP}]
  set keep2 [nz_file $form {TR}]
  foreach {tag items} {totals-first {TOT NSDB} spectrum-alone {NSDB}} {
    catch {xschem raw clear}
    set two [list [pcall xschem raw read $keep1 op] [pcall xschem raw read $keep2 tran]]
    set r [pcall xschem raw read [nz_file $form $items] noise]
    eqcheck T2146-H1-$form-a-damaged-header-of-the-spectrum-$tag-refuses-and-clears \
      [list $two $r [pcall xschem raw loaded] [string trim [pcall xschem raw info]]] {{1 1} 0 -1 {}}
  }
  catch {xschem raw clear}
}
# H1b -- the same damaged line in a plot BEHIND the spectra. In a totals-first
#        file the read goes on to the end of the file now and meets it; in a
#        file whose curves stand first the totals still end the read before it,
#        and the spectra answer as they did.
foreach form {ascii bin} {
  catch {xschem raw clear}
  set two [list [pcall xschem raw read [nz_file $form {OP}] op] [pcall xschem raw read [nz_file $form {TR}] tran]]
  set r [pcall xschem raw read [nz_file $form {TOT NSD OPB}] noise]
  eqcheck T2146-H1b-$form-a-damaged-header-behind-the-spectra-totals-first-refuses-and-clears \
    [list $two $r [pcall xschem raw loaded] [string trim [pcall xschem raw info]]] {{1 1} 0 -1 {}}
  catch {xschem raw clear}
  eqcheck T2146-H1b-$form-and-curves-first-it-is-not-met-as-it-was \
    [nz_ans [nz_file $form {NSD TOT OPB}] noise] [nz_want NSD]
}
# H2 -- totals whose ascii block is a value short used to refuse the read;
#       they are stepped over and the spectra behind them are read.
eqcheck T2146-H2-damaged-totals-before-the-spectra-are-stepped-over \
  [nz_ans [nz_file ascii {TOTS NSD}] noise] [nz_want NSD]
# H3 -- a plot whose whole name is the word `noise` is taken where the totals
#       standing before it used to answer; behind such a plot the totals end
#       the read as they did.
foreach form {ascii bin} {
  eqcheck T2146-H3-$form-a-plot-named-noise-behind-the-totals-is-taken \
    [nz_ans [nz_file $form {TOT PN}] noise] [nz_want PN]
  eqcheck T2146-H3-$form-a-plot-named-noise-before-the-totals-is-taken-as-it-was \
    [nz_ans [nz_file $form {PN TOT}] noise] [nz_want PN]
}
# H4 -- a casemode line inside the header of totals that are held back is not
#       the read's: the spectra carry none.
foreach form {ascii bin} {
  eqcheck T2146-H4-$form-a-casemode-line-of-the-held-totals-is-not-recorded \
    [nz_ans [nz_file $form {TOTC NSD}] noise] [nz_want NSD noise unknown]
  eqcheck T2146-H4-$form-and-is-recorded-where-the-totals-answer \
    [nz_ans [nz_file $form {TOTC OP}] noise] [nz_want TOTC noise preserve]
}

# H5 -- a file cut short inside the spectrum (a run stopped while it wrote).
#       The totals before it used to answer; the read now gives what the same
#       cut gives on a spectrum that stands alone: an ascii block is refused,
#       a binary block is read at its header's count (issue 0299; group K).
proc nz_cut {f n} {
  set fp [open $f r] ; fconfigure $fp -translation binary ; set b [read $fp] ; close $fp
  set g "[file rootname $f]_cut.raw"
  set fp [open $g w] ; fconfigure $fp -translation binary
  puts -nonewline $fp [string range $b 0 end-$n] ; close $fp
  return $g
}
foreach {form n} {ascii 14 bin 12} {
  set a [nz_ans [nz_cut [nz_file $form {TOT NSD}] $n] noise]
  set b [nz_ans [nz_cut [nz_file $form {NSD}] $n] noise]
  eqcheck T2146-H5-$form-a-spectrum-cut-short-behind-the-totals-reads-as-one-that-stands-alone $a $b
  check T2146-H5-$form-and-the-cut-is-seen \
    [expr {$a ne [nz_want NSD] && $a ne [nz_want TOT] && ($form ne {ascii} || $a eq $REFUSED)}] "(got '$a')"
}

# H6 -- an ascii file whose lines end CRLF, totals first: the reader cannot
#       step over such a block (issue 0300), the pass takes nothing, and the
#       totals answer `noise` as they did. With the curves first the spectra
#       are read, as they were. (A simulator's own files are binary or end LF.)
eqcheck T2146-H6-crlf-ascii-totals-first-still-answers-the-totals \
  [list [nz_ans [nz_file ascii {TOT NSD} "\r\n"] noise] [nz_ans [nz_file ascii {TOT NSD OP} "\r\n"] noise]] \
  [list [nz_want TOT] [nz_want TOT]]
eqcheck T2146-H6-crlf-ascii-curves-first-gives-the-spectra-as-it-did \
  [nz_ans [nz_file ascii {NSD TOT} "\r\n"] noise] [nz_want NSD]

# ---------------------------------------------------------------------------
# V -- WHAT THE WAVEFORM VIEWER'S QUESTION AND ASE-L'S ATTACH SEE, with no
#      display. `wviewer::one_point` is the question behind `holds one point:
#      no curve is drawn from it`; `ase::attach_dbs` is the read a run's plot
#      and the plot button make; `ase::raw_scalars` is where the Outputs pane
#      takes the totals from (it does not go through the engine's reader).
# ---------------------------------------------------------------------------
foreach form {ascii bin} {
  set g [nz_file $form {TOT NSD OP}]
  catch {xschem raw clear}
  set r [pcall xschem raw read $g noise]
  eqcheck T2146-V-$form-the-noise-read-is-not-a-result-of-one-point \
    [list $r [pcall wviewer::one_point] [pcall xschem raw points]] {1 0 5}
  catch {xschem raw clear}
  set t [nz_file $form {TOT OP}]
  set r [pcall xschem raw read $t noise]
  eqcheck T2146-V-$form-and-totals-alone-still-are [list $r [pcall wviewer::one_point] [pcall xschem raw points]] {1 1 1}
  catch {xschem raw clear}
  set d [pcall ase::attach_dbs $g noise]
  set n ERR
  catch {set n [dict get $d n]}
  eqcheck T2146-V-$form-attach-as-noise-brings-the-spectra \
    [list [expr {[string is integer -strict $n] && $n >= 1}] [nz_now]] [list 1 [nz_want NSD]]
  catch {xschem raw clear}
  set got {}
  foreach pl [pcall ase::raw_scalars $g] {
    foreach {nm v} [lindex $pl 1] {
      if {$nm in {v(onoise_total) v(inoise_total)}} { lappend got [lindex $pl 0] $nm [expr {double($v)}] }
    }
  }
  eqcheck T2146-V-$form-the-totals-are-still-read-as-values \
    $got {{Integrated Noise} v(onoise_total) 0.015625 {Integrated Noise} v(inoise_total) 0.03125}
}

# ---------------------------------------------------------------------------
# K -- A BINARY BLOCK THAT ENDS BEFORE ITS COUNT (a run stopped while it wrote,
#      a file cut) IS READ AS IT ALWAYS WAS. What such a file should read as
#      is issue 0299, a question the user kept to rule themselves: this issue
#      does not touch it. The rows hold the behaviour as it stands, unruled:
#      the header's count is the count of the table, the points that are
#      whole in the file hold their values, and nothing is said in the
#      Command window (a stand-in keeps what it is told and hands it on). The
#      values of the points that are not in the file are not pinned.
# ---------------------------------------------------------------------------
set ::nz_ciw {}
if {[info procs ::ciw_echo] ne {}} { rename ::ciw_echo ::nz_ciw_echo_orig }
proc ::ciw_echo {line {tag {}}} {
  lappend ::nz_ciw $line
  if {[info procs ::nz_ciw_echo_orig] ne {}} { catch {::nz_ciw_echo_orig $line $tag} }
  return
}
# one read on an empty registry: {answered, type, points of the table, the
# first `n` values of every name as nz_want_first spells them, lines said}
proc nz_cut_read {f asked key n} {
  catch {xschem raw clear}
  set ::nz_ciw {}
  set r [pcall xschem raw read $f $asked]
  set cols {}
  foreach v [lindex [dict get [nz_plots] $key] 2] {
    lappend cols [join [lrange [string trim [pcall xschem raw values [lindex $v 0] -1]] 0 [expr {$n - 1}]] { }]
  }
  set a [list $r [pcall xschem raw sim_type] [pcall xschem raw points] [join $cols { | }] [llength $::nz_ciw]]
  catch {xschem raw clear}
  return $a
}
proc nz_cut_want {key n type pts} {
  regexp {values=<(.*)>$} [nz_want_first $key $n $type] -> vals
  return [list 1 $type $pts $vals 0]
}
# 12 bytes off the end: the last of the 5 points is not whole; then the block
# cut at its first byte (160 bytes off): no point is whole
eqcheck T2146-K-issue-0299-unruled-a-spectrum-cut-in-its-last-point-reads-at-the-headers-count-and-says-nothing \
  [nz_cut_read [nz_cut [nz_file bin {NSD}] 12] noise NSD 4] [nz_cut_want NSD 4 noise 5]
eqcheck T2146-K-issue-0299-unruled-the-same-behind-the-totals \
  [nz_cut_read [nz_cut [nz_file bin {TOT NSD}] 12] noise NSD 4] [nz_cut_want NSD 4 noise 5]
eqcheck T2146-K-issue-0299-unruled-a-block-with-no-whole-point-reads-at-the-headers-count-too \
  [lrange [nz_cut_read [nz_cut [nz_file bin {NSD}] 160] noise NSD 0] 0 2] {1 noise 5}
eqcheck T2146-K-issue-0299-unruled-a-transient-cut-in-its-second-point-reads-two-points \
  [nz_cut_read [nz_cut [nz_file bin {TR}] 8] tran TR 1] [nz_cut_want TR 1 tran 2]
# a whole file says nothing either
set f [nz_file bin {AC TR TOT NSD OP}]
eqcheck T2146-K-a-whole-file-says-nothing \
  [list [lindex [nz_cut_read $f noise NSD 5] 4] [lindex [nz_cut_read $f tran TR 2] 4] [lindex [nz_cut_read $f op OP 1] 4]] {0 0 0}

# ---------------------------------------------------------------------------
# L -- A COUNT THAT LIES IN A HEADER. The file is the totals and the spectra
#      (ASE-L's order); one count of one header is written as 0, -5,
#      2000000000, 400000 or a word. A NEGATIVE count, a count of variables
#      beyond what can be indexed, and a product of the two counts that the
#      reader's arithmetic cannot hold are refused -- in the header of the
#      plot that is taken (the spectra) and of the one that is stepped over
#      (the totals held back). Before this check such a file ended in a dead
#      process, a seek backwards that read the same header for ever, or a
#      table of -5 points. A count of 0 is no lie that harms: 0 points is a
#      dataset of no points (the spectra) or is stepped over (the totals);
#      0 variables is stepped over in the totals and refused in the plot that
#      is taken. A count that is only too large and fits (400000) is not
#      pinned here beyond "xschem lives and the next read is whole" (the
#      issue's Limits).
#      Each file is read in an xschem of its own (raw_lie_child.tcl) under a
#      time limit: a process that dies or does not return is a named outcome.
# ---------------------------------------------------------------------------
proc nz_lie {form plot field val {items {TOT NSD}}} {
  set body {}
  foreach it $items {
    set b [nz_plot $form $it]
    if {$it eq $plot} { regsub "No\\. $field: \[0-9\]+" $b "No. $field: $val" b }
    append body $b
  }
  set f [file join $::tmp "lie_${form}_[string tolower [join $items _]]_[string tolower $plot]_[string tolower $field]_[string map {- m} $val].raw"]
  set fp [open $f w]
  fconfigure $fp -translation binary
  puts -nonewline $fp $body
  close $fp
  return $f
}
# the child's answer: {outcome READ SAID GOOD}; outcome is ok, DIED(rc) or TIMEOUT
proc nz_child {f good} {
  set out "[file rootname $f].out"
  set log "[file rootname $f].log"
  file delete -force $out
  set xbin [info nameofexecutable]
  set child [file normalize [file join [file dirname [info script]] raw_lie_child.tcl]]
  # the time limit of one child (RL_TIMEOUT, seconds), and a ceiling on its
  # memory: a reader that sized a buffer by a lying count must fail here and
  # not take the machine's memory
  set lim 60
  if {[info exists ::env(RL_TIMEOUT)] && [string is integer -strict $::env(RL_TIMEOUT)]} { set lim $::env(RL_TIMEOUT) }
  set cmd "env RL_FILE=$f RL_GOOD=$good RL_OUT=$out timeout $lim $xbin --nogui --pipe -q --nolog --script $child"
  set rc -1
  catch {exec sh -c "ulimit -v 4194304 ; cd $::tmp && env PWD=$::tmp $cmd >$log 2>&1 ; echo RC=\$?"} res
  regexp {RC=(-?[0-9]+)} $res -> rc
  set read {} ; set said {} ; set gd {} ; set alive 0
  if {[file isfile $out]} {
    set fp [open $out] ; set t [read $fp] ; close $fp
    foreach ln [split $t "\n"] {
      if {[string match {READ *} $ln]} { set read [string range $ln 5 end] }
      if {[string match {SAID *} $ln]} { set said [string range $ln 5 end] }
      if {[string match {GOOD *} $ln]} { set gd [string range $ln 5 end] }
      if {$ln eq {ALIVE}} { set alive 1 }
    }
  }
  set outcome ok
  if {$rc == 124} { set outcome TIMEOUT } elseif {$rc != 0 || !$alive} { set outcome "DIED($rc)" }
  return [list $outcome $read $said $gd]
}
set nz_good [nz_file bin {TOT NSD OP}]
set nz_lies 0
foreach form {ascii bin} {
  foreach plot {TOT NSD} {
    foreach {field vals} {Points {0 -5 2000000000 400000 x} Variables {0 -5 2000000000 400000 x}} {
      foreach val $vals {
        incr nz_lies
        set r [nz_child [nz_lie $form $plot $field $val] $nz_good]
        set tag "$form-[expr {$plot eq {TOT} ? {totals} : {spectra}}]-[string tolower $field]-[string map {- minus} $val]"
        set whole [list ok [nz_want NSD]]
        set after [list [lindex $r 0] [lindex $r 3]]
        if {$val eq {400000}} {
          eqcheck T2146-L-$tag-only-too-large-xschem-lives-and-the-next-read-is-whole $after $whole
        } elseif {$field eq {Points} && $val eq {0}} {
          eqcheck T2146-L-$tag-a-count-of-no-points-is-read-and-not-refused \
            [list [lindex $r 1] {*}$after] [list [expr {$plot eq {TOT} ? [nz_want NSD] : [nz_want_first NSD 0]}] {*}$whole]
        } elseif {$field eq {Variables} && $val eq {0} && $plot eq {TOT}} {
          eqcheck T2146-L-$tag-no-variables-in-a-plot-that-is-stepped-over-is-stepped-over \
            [list [lindex $r 1] {*}$after] [list [nz_want NSD] {*}$whole]
        } else {
          eqcheck T2146-L-$tag-is-refused-xschem-lives-and-the-next-read-is-whole \
            [list [lindex $r 1] {*}$after] [list {refused(0)} {*}$whole]
        }
      }
    }
  }
}
check T2146-L-every-lie-was-read-in-a-process-of-its-own [expr {$nz_lies == 40}] "($nz_lies files)"

# A PLOT THAT IS ONLY STEPPED OVER keeps the answer it had: an operating point
# whose header counts 0 variables or 0 points, standing before the transient
# that is asked for, is stepped over, the transient is read whole, and the
# table that was loaded before stays beside it. A count the step cannot hold
# (2000000000 points) refuses the read, and the table that was loaded stays
# and stays current. (A negative count there is in the rows above: it used
# to hang, so it is read in a process of its own.)
foreach form {ascii bin} {
  set first [nz_file $form {NSD}]
  foreach {field val} {Variables 0 Points 0} {
    catch {xschem raw clear}
    set r1 [pcall xschem raw read $first noise]
    set r2 [pcall xschem raw read [nz_lie $form OP $field $val {OP TR}] tran]
    eqcheck T2146-L-$form-stepped-over-[string tolower $field]-0-is-stepped-over-and-the-loaded-table-stays \
      [list $r1 $r2 [nz_now] [nz_slots]] [list 1 1 [nz_want TR tran] 2]
  }
  catch {xschem raw clear}
}
catch {xschem raw clear}
set first [nz_file bin {NSD}]
set r1 [pcall xschem raw read $first noise]
set r2 [pcall xschem raw read [nz_lie bin OP Points 2000000000 {OP TR}] tran]
eqcheck T2146-L-bin-a-refusal-at-the-step-over-a-block-leaves-the-table-that-was-loaded \
  [list $r1 $r2 [pcall xschem raw rawfile] [nz_now] [nz_slots]] [list 1 0 $first [nz_want NSD] 1]
catch {xschem raw clear}

# ---------------------------------------------------------------------------
# S -- A FILE A SIMULATOR WROTE: tests/headless/data/noise_stock_ngspice_2146.raw,
#      stock ngspice, a generic RC deck, noise then `setplot previous` then the
#      operating point, as ASE-L's deck writes (the totals first). The fork
#      the user builds writes the same names in the same order. What the hand
#      fixtures above cannot hold: the spectra are spelled without `v(...)`
#      and `inoise_spectrum` stands before `onoise_spectrum` in a file made by
#      `write`; the totals carry the wrapper.
# ---------------------------------------------------------------------------
set nz_sim [file join [file dirname [info script]] data noise_stock_ngspice_2146.raw]
catch {xschem raw clear}
set r [pcall xschem raw read $nz_sim noise]
set nz_fr [string trim [pcall xschem raw values frequency -1]]
set nz_last [lindex $nz_fr end]
if {[string is double -strict $nz_last]} { set nz_last [expr {round($nz_last)}] }
eqcheck T2146-S-a-simulators-file-read-as-noise-names-order-sweep \
  [list $r [pcall xschem raw sim_type] [pcall xschem raw datasets] [pcall xschem raw points] \
        [split [string trim [pcall xschem raw list]] "\n"] [lindex $nz_fr 0] $nz_last \
        [pcall wviewer::one_point]] \
  {1 noise 1 61 {frequency inoise_spectrum onoise_spectrum} 1 1000000 0}
catch {xschem raw clear}
set got {}
foreach pl [pcall ase::raw_scalars $nz_sim] {
  foreach {nm v} [lindex $pl 1] { if {[string match *noise_total* $nm]} { lappend got [lindex $pl 0] $nm } }
}
eqcheck T2146-S-and-its-totals-as-the-outputs-pane-reads-them \
  $got {{Integrated Noise} v(onoise_total) {Integrated Noise} v(inoise_total)}

# ---------------------------------------------------------------------------
# R -- A SAVED RESULT OF A NOISE-ALONE RUN (display). ASE-L notes a saved
#      result by what its file holds when the session's own choice has no
#      answer (ase::saved_viewtype, older than this issue): a file of noise
#      alone is noted `noise`. So Results > `Select…` of such a saved result,
#      then the plot button, then Ctrl-R in the viewer, ask the reader for
#      `noise` -- and since issue 2146 they draw the two spectra on a
#      logarithmic X where they said `holds one point` over an empty strip.
#      The Value cells go on reading the totals.
# ---------------------------------------------------------------------------
if {$GUI} {
  group T2146-R {
    set NZ_ALONE {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u} {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e4}}
    set key [rw_session r [list {name ontot expr onoise_total plot 0 save 0} {name intot expr inoise_total plot 0 save 0} \
                                {name on expr onoise_spectrum plot 1 save 0} {name inz expr inoise_spectrum plot 1 save 0}] $NZ_ALONE]
    file copy -force [nz_file bin {TOT NSD}] $::rw_raw
    ws_results $key
    set top [rw_window $key]
    rw_finished $key
    set cells0 [list [rw_cell $key ontot] [rw_cell $key intot]]
    set saved [rw_save_as $key nz1]
    set row {}
    foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq {nz1}} { set row $e } }
    eqcheck T2146-R-the-saved-result-of-a-noise-alone-run-is-listed-as-noise \
      [list [expr {$saved ne {} && [file isfile $saved]}] [wviewer::dget $row kind -] [wviewer::dget $row type -]] {1 saved noise}
    set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
    rw_hush
    rw_plot $key
    eqcheck T2146-R-select-then-the-plot-button-draws-the-two-spectra-on-a-logarithmic-x \
      [list $sel [rw_cur $key] [concat {*}[rw_legend $key]] [rw_logs $key] [llength [rw_said {*holds one point*}]]] \
      {1 noise {on inz} 1 0}
    rw_hush
    set had [rw_key $key <Control-r>]
    eqcheck T2146-R-ctrl-r-in-the-viewer-draws-them-again \
      [list $had [rw_cur $key] [concat {*}[rw_legend $key]] [rw_logs $key] [llength [rw_said {*holds one point*}]]] \
      {1 noise {on inz} 1 0}
    eqcheck T2146-R-the-value-cells-still-read-the-totals \
      [list [expr {[lindex $cells0 0] ne {} && [lindex $cells0 1] ne {}}] [list [rw_cell $key ontot] [rw_cell $key intot]]] \
      [list 1 $cells0]
    eqcheck T2146-R-no-background-error $::rw_bg {}
    ws_close $key
  }
} else {
  puts "skip: T2146-R needs a display (the real viewer: the plot button and a real Ctrl-R after Results > Select of a saved result)"
}

rw_bgcheck
catch {xschem raw clear}
catch {test_scratch_drop $tmp}
puts "----"
puts "test_raw_noise_read_2146: $npass passed, $fail failed"
# `RESULT:` stays last: the regression publishes a case's last `RESULT:` line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
