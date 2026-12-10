# tests/headless/test_ac_real_difference_2043.tcl -- issue 2043: an output row
# that adds or subtracts AC signals holds the sum or the difference OF THE
# SIGNALS: its magnitude, its dB, and its phase.
#
# The user's card (`difference-of-two-ac-signals-the-curve-of-the-real-difference`,
# answered `build`): "Build it: `vf(out)-vf(minus)` becomes the difference of
# the signals, and the old rows change their numbers. Magnitude and dB of
# `out - minus`, and its phase with one engine function more."
#
# Issue    doc/claude/issues/2043-*.md
# Code     src/calculator.tcl calc::ix_cx_join, calc::ix_cx_parts,
#          calc::ix_cx_angle, calc::ix_cx_wrapped, calc::ix_ac_phase,
#          calc::ix_ph_call, calc::ix_phase_call, calc::ix_lex, calc::ix_parse;
#          src/save.c plot_raw_custom_data (the token `atan2d()`);
#          src/wave_viewer.tcl wviewer::validate_rpn, wviewer::trace_yunit;
#          src/ase_window.tcl ase::ui::value_cell, ase::ui::plot_legend_name
# Fixture  tests/headless/data/calc_fixture.raw (AC: `lp` a low-pass with its
#          corner at 1 kHz, `sq` the source) and data/phase_wrap_1986.raw
#          (`in` the source, `out` three poles: around 500 Hz the two stand
#          against each other and their difference is larger than either).
#          EVERY FIGURE IS WORKED OUT HERE from the real and imaginary parts
#          of the file's own binary block, with no help from xschem's reader.
#
# Bands (both arms)
#   CD1  the card's figures at 1 kHz, by hand: 0.7071 and -3.01 dB where the
#        row read -0.2929 and -10.67 dB
#   CD2  the translation: what the engine is handed; a text with no `+` or `-`
#        at an AC signal is handed byte for byte what it was
#   CD3  every sample of a sum, a difference, three signals, a factor in
#        front, a number added, a product and a ratio inside, a current
#   CD4  the phase of a difference, wrapped and unwrapped, and the engine's
#        `atan2d()`
#   CD5  the doors agree: the row's Value, a measurement's argument, the
#        Calculator window's buffer, the text handed to the viewer, the unit
#        of its strip, the save list
#   CD6  what did not move: a transient, a ratio, `mag()` of each, a postfix
#        text
#   CD7  the refusals, each with its sentence
#   CD8  the row in the session: `wave`, no mark, the legend, no line
#   CD9  long rows draw: the closed-loop gain from a differential loop gain,
#        its dB, its phase wrapped and unwrapped, a product of sums; a row
#        at the engine's limit and one over it; the plot's text map asked
#        alone never answers the arithmetic of the magnitudes for a text
#        that is too long
#   CD10 a row that starts with a minus sign and goes on as an expression is
#        drawn, the AC shapes and a transient; a negated single signal is
#        handed byte for byte as before
#   CD11 a state saved before the change with its Waveforms window open:
#        the strips ASE-L made are drawn anew from their rows at the load
#   CD13 the engine's store for `ravg()` and `del()` makes one array of
#        points for the token that stores, however late it stands in a long
#        expression (the limit of tokens went from 198 to 1998)
#   CD12 THE JOIN ROW for the merge with the item that gives every unit a
#        strip of its own (issue 2071): the phase of a difference lands on a
#        strip that reads `deg`, its dB on a strip that reads `dB`
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ac_real_difference_2043
#   tests/headless/run_suites.sh test_ac_real_difference_2043

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set here [file normalize [file dirname [info script]]]
set scratch [test_scratch ac_real_difference_2043]
set fixture $::rw_fixture
set wfx [file join $here data phase_wrap_1986.raw]

proc dg {d k} {
    if {[catch {dict get $d $k} v]} { return ABSENT }
    return $v
}

# -----------------------------------------------------------------------------
# BY HAND: the AC block of a results file as {names points doubles}, the
# {re im} pairs of one variable, and complex arithmetic on lists of pairs.
# -----------------------------------------------------------------------------
proc cd_block {file} {
    set fh [open $file rb] ; set raw [read $fh] ; close $fh
    set a [string first "Plotname: AC Analysis" $raw]
    set b [string first "Binary:\n" $raw $a]
    set hdr [string range $raw $a $b]
    regexp {No\. Variables:\s*(\d+)} $hdr -> nv
    regexp {No\. Points:\s*(\d+)} $hdr -> np
    set names {}
    foreach {- nm} [regexp -all -inline -line {^\t\d+\t(\S+)\t} $hdr] { lappend names $nm }
    binary scan [string range $raw [expr {$b + 8}] [expr {$b + 8 + $nv * $np * 16 - 1}]] q* vals
    return [list $names $np $vals]
}
proc cd_parts {blk name} {
    lassign $blk names np vals
    set k [lsearch -exact $names $name]
    if {$k < 0} { error "the file has no variable $name" }
    set nv [llength $names]
    set out {}
    for {set i 0} {$i < $np} {incr i} {
        set j [expr {($i * $nv + $k) * 2}]
        lappend out [list [lindex $vals $j] [lindex $vals [expr {$j + 1}]]]
    }
    return $out
}
## the transient blocks of a results file (real values), one after the other
## as the engine holds them: the samples of one variable
proc cd_tran {file name} {
    set fh [open $file rb] ; set raw [read $fh] ; close $fh
    set out {}
    set a 0
    while {[set a [string first "Plotname: Transient Analysis" $raw $a]] >= 0} {
        set b [string first "Binary:\n" $raw $a]
        set hdr [string range $raw $a $b]
        regexp {No\. Variables:\s*(\d+)} $hdr -> nv
        regexp {No\. Points:\s*(\d+)} $hdr -> np
        set names {}
        foreach {- nm} [regexp -all -inline -line {^\t\d+\t(\S+)\t} $hdr] { lappend names $nm }
        set k [lsearch -exact $names $name]
        if {$k < 0} { error "the file's transient has no variable $name" }
        binary scan [string range $raw [expr {$b + 8}] [expr {$b + 8 + $nv * $np * 8 - 1}]] q* vals
        for {set i 0} {$i < $np} {incr i} { lappend out [lindex $vals [expr {$i * $nv + $k}]] }
        set a [expr {$b + 8 + $nv * $np * 8}]
    }
    return $out
}
proc cd_add {a b} { lmap p $a q $b {list [expr {[lindex $p 0] + [lindex $q 0]}] [expr {[lindex $p 1] + [lindex $q 1]}]} }
proc cd_sub {a b} { lmap p $a q $b {list [expr {[lindex $p 0] - [lindex $q 0]}] [expr {[lindex $p 1] - [lindex $q 1]}]} }
proc cd_mul {a b} {
    lmap p $a q $b {
        lassign $p x y ; lassign $q u v
        list [expr {$x * $u - $y * $v}] [expr {$x * $v + $y * $u}]
    }
}
proc cd_div {a b} {
    lmap p $a q $b {
        lassign $p x y ; lassign $q u v
        set d [expr {$u * $u + $v * $v}]
        list [expr {($x * $u + $y * $v) / $d}] [expr {($y * $u - $x * $v) / $d}]
    }
}
proc cd_k {a k} { lmap p $a {list [expr {[lindex $p 0] * $k}] [expr {[lindex $p 1] * $k}]} }
proc cd_num {a k} { lmap p $a {list [expr {double($k)}] 0.0} }
proc cd_mag {a} { lmap p $a {expr {hypot([lindex $p 0], [lindex $p 1])}} }
proc cd_db {a} { lmap m [cd_mag $a] {expr {20 * log10($m)}} }
proc cd_deg {a} {
    lmap p $a {
        lassign $p re im
        expr {($re == 0 && $im == 0) ? 0.0 : atan2($im, $re) * 180.0 / acos(-1)}
    }
}
proc cd_unwrap {deg} {
    set out {}
    set prev {}
    foreach d $deg {
        if {$prev eq {}} {
            if {$d == -180.0} { set d 180.0 }
        } else {
            while {$d - $prev > 180.0} { set d [expr {$d - 360.0}] }
            while {$d - $prev < -180.0} { set d [expr {$d + 360.0}] }
        }
        lappend out $d
        set prev $d
    }
    return $out
}
## The samples the viewer's engine holds for an output row's text: the text is
## mapped as ASE-L hands it over (ase::ui::plot_map_expr) and added to the
## loaded result as the viewer adds it.
set ::cd_tmpn 0
proc cd_samples {text} {
    set handed [ase::ui::plot_map_expr $text]
    set col $handed
    if {[llength $handed] != 1 || [xschem raw index $handed] < 0} {
        set col cd_tmp[incr ::cd_tmpn]
        xschem raw add $col $handed
        if {[xschem raw index $col] < 0} { error "the engine does not read `$handed`" }
    }
    return [cd_column $col]
}
## `v` as `fmt` writes it where it is a number, else as it is (a text: expr
## would read a formatted figure back as a number and drop its last zero)
proc cd_fmt {fmt v} {
    if {[string is double -strict $v]} { return [format $fmt $v] }
    return $v
}
## The samples of a text as the Calculator's translator hands it to the engine
## (the door of a row's Value): the postfix with the analysis letters off.
proc cd_samples_tr {text} {
    set rpn [calc::aq_strip [cd_rpn $text]]
    set col cd_tmp[incr ::cd_tmpn]
    xschem raw add $col $rpn
    if {[xschem raw index $col] < 0} { error "the engine does not read `$rpn`" }
    return [cd_column $col]
}
## every sample of a column of the loaded result, dataset after dataset
proc cd_column {col} {
    set out {}
    set nd 1
    catch {set nd [xschem raw datasets]}
    if {![string is integer -strict $nd] || $nd < 1} { set nd 1 }
    for {set d 0} {$d < $nd} {incr d} {
        set n [xschem raw points $d]
        for {set i 0} {$i < $n} {incr i} { lappend out [xschem raw value $col $i $d full] }
    }
    return $out
}
proc cd_maxdiff {a b} {
    if {[llength $a] != [llength $b] || ![llength $a]} { return "LENGTHS [llength $a] [llength $b]" }
    set m 0.0
    foreach x $a y $b {
        if {![string is double -strict $x] || ![string is double -strict $y]} { return "NOTNUMBER {$x} {$y}" }
        set d [expr {abs($x - $y)}]
        if {$d > $m} { set m $d }
    }
    return $m
}
proc cd_close {a b {tol 1e-9}} {
    set m [cd_maxdiff $a $b]
    if {![string is double -strict $m]} { return $m }
    return [expr {$m <= $tol ? {agree} : "DIFFER by $m"}]
}
## the postfix an infix text is translated to, or the refusal's sentence
proc cd_rpn {text} {
    set r [pcall calc::ix_route $text]
    if {[dg $r mode] eq {refuse}} { return "REFUSED: [dg $r msg]" }
    return [dg $r rpn]
}

set blk [cd_block $fixture]
set LP [cd_parts $blk v(lp)]
set SQ [cd_parts $blk v(sq)]
set FR [lmap p [cd_parts $blk frequency] {lindex $p 0}]
set K1 [lsearch -exact [lmap f $FR {format %.6g $f}] 1000]
set wblk [cd_block $wfx]
set IN [cd_parts $wblk v(in)]
set OUT [cd_parts $wblk v(out)]
set I1 [cd_parts $wblk i(v1)]

# =============================================================================
# CD1 -- THE CARD'S FIGURES AT 1 kHz
# =============================================================================
group CD1 {
    check "CD1 fixture: the AC block holds a point at 1 kHz, where the low-pass is at its corner and the source is 1" \
        [list [expr {$K1 >= 0}] [format %.4f [lindex [cd_mag $LP] $K1]] [format %.4f [lindex [cd_mag $SQ] $K1]]] {1 0.7071 1.0000}
    set hand [lindex [cd_mag [cd_sub $LP $SQ]] $K1]
    set old [expr {[lindex [cd_mag $LP] $K1] - [lindex [cd_mag $SQ] $K1]}]
    check "CD1 by hand at 1 kHz: the magnitude of the difference of the two signals is 0.7071 and its dB -3.01; the difference of the two magnitudes is -0.2929, and db() of that -10.67 (the figures of the card)" \
        [list [format %.4f $hand] [format %.2f [expr {20 * log10($hand)}]] [format %.4f $old] [format %.2f [expr {20 * log10(abs($old))}]]] \
        {0.7071 -3.01 -0.2929 -10.67}
    set f [format %.17g [lindex $FR $K1]]
    set a [pcall calc::eval_text "value(vf(lp)-vf(sq), $f)" $fixture {}]
    check "CD1 THE ROW: `value(vf(lp)-vf(sq), 1 kHz)` reads 0.7071, the magnitude of the difference of the signals (it read -0.2929, the difference of the magnitudes)" \
        [list [dg $a ok] [cd_fmt %.4f [dg $a value]]] {1 0.7071}
    set a [pcall calc::eval_text "value(db(vf(lp)-vf(sq)), $f)" $fixture {}]
    check "CD1 ...and `db()` of it -3.01 (it read -10.67)" \
        [list [dg $a ok] [cd_fmt %.2f [dg $a value]]] {1 -3.01}
    set a [pcall calc::eval_text "value(ph(vf(lp)-vf(sq)), $f)" $fixture {}]
    check "CD1 ...and its phase -135 degrees (`ph()` of an expression was refused)" \
        [list [dg $a ok] [cd_fmt %.2f [dg $a value]]] {1 -135.00}
}

# =============================================================================
# CD2 -- THE TRANSLATION
# =============================================================================
group CD2 {
    check "CD2 `vf(lp)-vf(sq)` is handed to the engine as the magnitude of the difference of the real and of the imaginary parts (it was `vf(lp) vf(sq) -`)" \
        [cd_rpn vf(lp)-vf(sq)] \
        {vf(lp) ph(lp) re() vf(sq) ph(sq) re() - dup() * vf(lp) ph(lp) im() vf(sq) ph(sq) im() - dup() * + sqrt()}
    check "CD2 a number added has no imaginary part: `1+vf(lp)` (it was `1 vf(lp) +`)" \
        [cd_rpn 1+vf(lp)] {1 vf(lp) ph(lp) re() + dup() * vf(lp) ph(lp) im() dup() * + sqrt()}
    check "CD2 ...and a signal taken from a number has minus its imaginary part: `1-vf(lp)`" \
        [cd_rpn 1-vf(lp)] {1 vf(lp) ph(lp) re() - dup() * vf(lp) ph(lp) im() -1 * dup() * + sqrt()}
    check "CD2 a current reads its own phase column" \
        [cd_rpn if(v1)+if(v2)] \
        {if(v1) ph(i(v1)) re() if(v2) ph(i(v2)) re() + dup() * if(v1) ph(i(v1)) im() if(v2) ph(i(v2)) im() + dup() * + sqrt()}
    check "CD2 `db()` reads the magnitude of the difference" \
        [cd_rpn db(vf(lp)-vf(sq))] \
        {vf(lp) ph(lp) re() vf(sq) ph(sq) re() - dup() * vf(lp) ph(lp) im() vf(sq) ph(sq) im() - dup() * + sqrt() abs() db20()}
    check "CD2 `ph()` of a difference is the angle of its parts, by the engine's atan2d()" \
        [cd_rpn ph(vf(lp)-vf(sq))] \
        {vf(lp) ph(lp) im() vf(sq) ph(sq) im() - vf(lp) ph(lp) re() vf(sq) ph(sq) re() - atan2d()}
    ## WHAT IS HANDED BYTE FOR BYTE AS BEFORE: no `+` or `-` at an AC signal
    foreach {t exp} {
        vf(out)                         {vf(out)}
        -vf(out)                        {vf(out) -1 *}
        2*vf(out)                       {2 vf(out) *}
        vf(out)/vf(in)                  {vf(out) vf(in) /}
        vf(out)*vf(in)                  {vf(out) vf(in) *}
        vf(out)**2                      {vf(out) 2 **}
        db(vf(out)/vf(in))              {vf(out) vf(in) / abs() db20()}
        db(vf(out))-db(vf(in))          {vf(out) abs() db20() vf(in) abs() db20() -}
        mag(vf(out))-mag(vf(in))        {vf(out) abs() vf(in) abs() -}
        ph(out)-ph(in)                  {ph(out) ph(in) -}
        ph(vf(out))                     {ph(out)}
        re(vf(out),ph(out))-re(vf(in),ph(in)) {vf(out) ph(out) re() vf(in) ph(in) re() -}
        vt(out)-vt(in)                  {vt(out) vt(in) -}
        vdc(a)+vdc(b)                   {vdc(a) vdc(b) +}
        1+2*3                           {1 2 3 * +}
        phaseDegUnwrapped(vf(out))      {ph(out) dup() -180 == 360 * + cph()}
        phaseDegUnwrapped(-vf(out))     {ph(out) 180 + dup() 180 > 360 * - dup() -180 == 360 * + cph()}
        {vf(a) vf(b) -}                 {vf(a) vf(b) -}
        db((-if(c1:n2))/if(xm1:g))      {if(c1:n2) -1 * if(xm1:g) / abs() db20()}
        it(l2:n1)+it(c1:n1)             {it(l2:n1) it(c1:n1) +}
    } {
        check "CD2 unchanged: `$t`" [cd_rpn $t] $exp
    }
    ## THE SAVED STATES OF THE TREE: no row of a committed state adds or
    ## subtracts at an AC signal, so none changes its numbers (the last two
    ## texts above are the rows of the one state that names AC signals)
    set hits {}
    set repo [file normalize [file join $here .. ..]]
    set states [glob -nocomplain -directory $repo -types f */xschem_libs/*/*/*/*.state */*/*/*.state */*/*.state]
    check "CD2 fixture: the tree holds saved states to read, and the one that names AC signals is among them" \
        [list [expr {[llength $states] > 20}] [expr {[lsearch -glob $states */tb_ft_test_2.state] >= 0}]] {1 1}
    foreach sf $states {
        set fh [open $sf r] ; set txt [read $fh] ; close $fh
        if {![regexp -line {^outputs (.*)$} $txt -> outs]} { continue }
        if {[catch {llength $outs}]} { continue }
        foreach o $outs {
            if {[catch {dict get $o expr} ex]} { continue }
            set r [pcall calc::ix_route $ex]
            if {[dg $r mode] eq {infix} && [regexp {dup\(\) \*} [dg $r rpn]]} { lappend hits [list [file tail $sf] $ex] }
        }
    }
    check "CD2 no saved state of the tree holds a row that is now the sum or difference of AC signals (such a row would read other numbers than when it was saved)" $hits {}
}

# =============================================================================
# CD3 -- EVERY SAMPLE, BY HAND
# =============================================================================
group CD3 {
    xschem raw read $fixture ac
    check "CD3 fixture: the engine holds the points of the AC block" [xschem raw points] [lindex $blk 1]
    set one [cd_num $LP 1]
    foreach {t hand} [list \
        vf(lp)-vf(sq)             [cd_mag [cd_sub $LP $SQ]] \
        vf(lp)+vf(sq)             [cd_mag [cd_add $LP $SQ]] \
        {vf(sq) - vf(lp)}         [cd_mag [cd_sub $SQ $LP]] \
        vf(lp)--vf(sq)            [cd_mag [cd_add $LP $SQ]] \
        vf(lp)+vf(sq)-vf(lp)      [cd_mag $SQ] \
        vf(lp)+vf(sq)+vf(lp)      [cd_mag [cd_add [cd_add $LP $SQ] $LP]] \
        2*vf(lp)-vf(sq)/3         [cd_mag [cd_sub [cd_k $LP 2] [cd_k $SQ [expr {1 / 3.0}]]]] \
        (vf(lp)-vf(sq))*2         [cd_mag [cd_k [cd_sub $LP $SQ] 2]] \
        1+vf(lp)                  [cd_mag [cd_add $one $LP]] \
        vf(lp)-1                  [cd_mag [cd_sub $LP $one]] \
        1-vf(lp)                  [cd_mag [cd_sub $one $LP]] \
        vf(lp)/(1+vf(lp))         [cd_mag [cd_div $LP [cd_add $one $LP]]] \
        vf(lp)*vf(lp)-vf(sq)      [cd_mag [cd_sub [cd_mul $LP $LP] $SQ]] \
        vf(lp)**2-vf(sq)          [cd_mag [cd_sub [cd_mul $LP $LP] $SQ]] \
        vf(sq)/vf(lp)-1           [cd_mag [cd_sub [cd_div $SQ $LP] $one]] \
        VF(lp)-Vf(sq)             [cd_mag [cd_sub $LP $SQ]] \
        {vf("lp")-vf("sq")}       [cd_mag [cd_sub $LP $SQ]] \
        db(vf(lp)-vf(sq))         [cd_db [cd_sub $LP $SQ]] \
        db(1+vf(lp))              [cd_db [cd_add $one $LP]] \
        (vf(lp)-vf(sq))/(vf(lp)+vf(sq)) [lmap a [cd_mag [cd_sub $LP $SQ]] b [cd_mag [cd_add $LP $SQ]] {expr {$a / $b}}] \
    ] {
        check "CD3 `$t`: every sample is the figure worked out from the file's real and imaginary parts" \
            [cd_close [pcall cd_samples $t] $hand] agree
    }
    ## a sign in front of the whole row (the translator's door: the row's Value)
    foreach {t hand} [list \
        -vf(lp)+vf(sq)            [cd_mag [cd_sub $SQ $LP]] \
        -(vf(lp)-vf(sq))          [lmap m [cd_mag [cd_sub $LP $SQ]] {expr {-$m}}] \
        -2*(vf(lp)-vf(sq))        [lmap m [cd_mag [cd_sub $LP $SQ]] {expr {-2 * $m}}] \
    ] {
        check "CD3 `$t`: a sign or a factor in front of a difference scales its magnitude, as it does for one signal (`-vf(lp)` is minus the magnitude); a signed term inside a sum is added by its parts" \
            [cd_close [pcall cd_samples_tr $t] $hand] agree
    }
    check "CD3 THE COMPARISON IS NOT BLIND: the difference of the two magnitudes, which the row held before, differs" \
        [string match {DIFFER*} [cd_close [pcall cd_samples {mag(vf(lp))-mag(vf(sq))}] [cd_mag [cd_sub $LP $SQ]]]] 1
    catch {xschem raw clear}
    ## the second file: two signals that stand against each other, and a current
    xschem raw read $wfx ac
    set big 0
    foreach m [cd_mag [cd_sub $IN $OUT]] a [cd_mag $IN] b [cd_mag $OUT] { if {$m > $a && $m > $b} { incr big } }
    check "CD3 fixture: on the second file the difference of `in` and `out` is larger than either at some points (they stand against each other there)" \
        [expr {$big > 0}] 1
    foreach {t hand} [list \
        vf(in)-vf(out)            [cd_mag [cd_sub $IN $OUT]] \
        vf(in)+vf(out)            [cd_mag [cd_add $IN $OUT]] \
        vf(in)-vf(out)+vf(in)     [cd_mag [cd_add [cd_sub $IN $OUT] $IN]] \
        (vf(in)-vf(out))/vf(in)   [cd_mag [cd_div [cd_sub $IN $OUT] $IN]] \
        vf(out)/vf(in)-1          [cd_mag [cd_sub [cd_div $OUT $IN] [cd_num $IN 1]]] \
        if(v1)-if(v1)*2           [cd_mag [cd_sub $I1 [cd_k $I1 2]]] \
        db(vf(in)-vf(out))        [cd_db [cd_sub $IN $OUT]] \
    ] {
        check "CD3 the second file, `$t`: every sample by hand" [cd_close [pcall cd_samples $t] $hand] agree
    }
    check "CD3 the second file: the old figure, the difference of the magnitudes, differs" \
        [string match {DIFFER*} [cd_close [pcall cd_samples {mag(vf(in))-mag(vf(out))}] [cd_mag [cd_sub $IN $OUT]]]] 1
    catch {xschem raw clear}
}

# =============================================================================
# CD4 -- THE PHASE OF A DIFFERENCE, AND THE ENGINE'S atan2d()
# =============================================================================
group CD4 {
    xschem raw read $wfx ac
    set own [cd_deg [cd_sub $IN $OUT]]
    check "CD4 fixture: my own phase of `in - out` moves by more than 90 degrees over the sweep" \
        [expr {[lindex [lsort -real $own] end] - [lindex [lsort -real $own] 0] > 90}] 1
    check "CD4 `ph(vf(in)-vf(out))`: every sample is atan2 of the difference's imaginary and real part, in degrees" \
        [cd_close [pcall cd_samples {ph(vf(in)-vf(out))}] $own 1e-6] agree
    check "CD4 ...the comparison goes red for the phase of one signal and for the wrong sign" \
        [list [string match {DIFFER*} [cd_close [pcall cd_samples {ph(out)}] $own 1e-6]] \
              [string match {DIFFER*} [cd_close [pcall cd_samples {ph(vf(out)-vf(in))}] $own 1e-6]]] {1 1}
    check "CD4 `phaseDegUnwrapped(vf(in)-vf(out))`: my own unwrap of it" \
        [cd_close [pcall cd_samples {phaseDegUnwrapped(vf(in)-vf(out))}] [cd_unwrap $own] 1e-6] agree
    set sum [cd_deg [cd_add $OUT $OUT]]
    check "CD4 `ph(vf(out)+vf(out))` is the phase of `out` (twice a signal has the signal's phase)" \
        [list [cd_close [pcall cd_samples {ph(vf(out)+vf(out))}] $sum 1e-6] [cd_close $sum [cd_deg $OUT] 1e-9]] {agree agree}
    check "CD4 `ph(-vf(out))` is the phase of minus the signal, wrapped (half a turn from the signal's)" \
        [cd_close [pcall cd_samples {ph(-vf(out))}] [cd_deg [cd_k $OUT -1]] 1e-6] agree
    check "CD4 `ph(vf(out)/vf(in))` and `ph(2*vf(out))`: the phase of a ratio and of a scaled signal, wrapped" \
        [list [cd_close [pcall cd_samples {ph(vf(out)/vf(in))}] [cd_deg [cd_div $OUT $IN]] 1e-6] \
              [cd_close [pcall cd_samples {ph(2*vf(out))}] [cd_deg $OUT] 1e-6]] {agree agree}
    check "CD4 `phaseDegUnwrapped(vf(out)/vf(in))`: my own unwrap of the ratio's phase (it was refused)" \
        [cd_close [pcall cd_samples {phaseDegUnwrapped(vf(out)/vf(in))}] [cd_unwrap [cd_deg [cd_div $OUT $IN]]] 1e-6] agree
    catch {xschem raw clear}
    ## the engine's function by itself
    foreach {y x exp} {1 1 45 1 -1 135 -1 -1 -135 -1 1 -45 0 1 0 0 -1 180 1 0 90 -1 0 -90 0 0 0} {
        set a [pcall calc::eval_text "atan2d($y,$x)" $fixture ac]
        check "CD4 the engine's `atan2d($y,$x)` is $exp degrees" \
            [list [dg $a ok] [cd_fmt %.6g [dg $a value]]] [list 1 $exp]
    }
    set a [pcall calc::eval_text {atan2d(-0,-1)} $fixture ac]
    check "CD4 the engine's `atan2d(-0,-1)`: a negative real value whose imaginary part is minus zero is at 180 degrees, as with plus zero (it answered -180)" \
        [list [dg $a ok] [cd_fmt %.6g [dg $a value]]] {1 180}
    check "CD4 the Calculator's table and the viewer's know the token as one that takes two values and leaves one" \
        [list [dg [calc::rpn_opstack] atan2d()] [pcall wviewer::validate_rpn {1 2 atan2d()} {}]] {{2 1} {}}
}

# =============================================================================
# CD5 -- THE DOORS AGREE
# =============================================================================
group CD5 {
    set f [format %.17g [lindex $FR $K1]]
    set hand [lindex [cd_mag [cd_sub $LP $SQ]] $K1]
    set key [rw_session cd5 [list {name vd expr vf(lp)-vf(sq) plot 1 save 0} \
                                  [list name md expr "value(vf(lp)-vf(sq),$f)" plot 0 save 0] \
                                  [list name pk expr "ymax(vf(lp)-vf(sq))" plot 0 save 0] \
                                  {name lp expr lp plot 0 save 1}] $::RW_AC]
    set res [ase::session_getattr $key results]
    set v [ase::ui::output_value [list name md expr "value(vf(lp)-vf(sq),$f)"] $res]
    check "CD5 an output row of the session: the Value of `value(vf(lp)-vf(sq), 1 kHz)` is the figure by hand" \
        [list [string is double -strict $v] [expr {[string is double -strict $v] && abs($v - $hand) < 1e-6}]] {1 1}
    set v [ase::ui::output_value [list name pk expr "ymax(vf(lp)-vf(sq))"] $res]
    set top [lindex [lsort -real [cd_mag [cd_sub $LP $SQ]]] end]
    check "CD5 a measurement's argument: `ymax(vf(lp)-vf(sq))` is the largest magnitude of the difference by hand" \
        [list [string is double -strict $v] [expr {[string is double -strict $v] && abs($v - $top) < 1e-6}]] {1 1}
    ## the Calculator window's buffer is read by the same translator
    set b [pcall calc::buf_route vf(lp)-vf(sq)]
    check "CD5 THE CALCULATOR WINDOW reads its buffer by the same translator: the postfix it evaluates for `vf(lp)-vf(sq)` is the row's" \
        [list [dg $b ok] [dg $b rpn]] [list 1 [cd_rpn vf(lp)-vf(sq)]]
    check "CD5 the text handed to the Waveform Viewer is that postfix with the analysis letters taken off, and the viewer's own check takes every token" \
        [list [ase::ui::plot_map_expr vf(lp)-vf(sq)] \
              [pcall wviewer::validate_rpn [ase::ui::plot_map_expr vf(lp)-vf(sq)] {v(lp) ph(lp) v(sq) ph(sq)}]] \
        [list {v(lp) ph(lp) re() v(sq) ph(sq) re() - dup() * v(lp) ph(lp) im() v(sq) ph(sq) im() - dup() * + sqrt()} {}]
    check "CD5 the unit of the strip: the difference has none, its dB reads `dB`, its phase `deg` (wrapped and unwrapped)" \
        [lmap t {vf(lp)-vf(sq) db(vf(lp)-vf(sq)) ph(vf(lp)-vf(sq)) phaseDegUnwrapped(vf(lp)-vf(sq))} {wviewer::trace_yunit [ase::ui::plot_map_expr $t]}] \
        {{} dB deg deg}
    check "CD5 the save list of the row reads the two signals and their phase columns, which the simulator writes with them" \
        [lsort [pcall calc::eval_text_signals vf(lp)-vf(sq)]] {ph(lp) ph(sq) v(lp) v(sq)}
    check "CD5 ...and the save cards of the bench are the ticked signal and what the expression rows read, each once" \
        [lsort [pcall ase::output_save_cards [ase::session_state $key]]] {lp ph(lp) ph(sq) v(lp) v(sq)}
    catch {ase::session_close $key}
}

# =============================================================================
# CD6 -- WHAT DID NOT MOVE
# =============================================================================
group CD6 {
    set f [format %.17g [lindex $FR $K1]]
    set a [dg [pcall calc::eval_text "value(vf(lp), $f)" $fixture {}] value]
    set b [dg [pcall calc::eval_text "value(vf(sq), $f)" $fixture {}] value]
    check "CD6 fixture: the two magnitudes at 1 kHz are numbers" [list [string is double -strict $a] [string is double -strict $b]] {1 1}
    foreach {t exp} [list \
        "value(mag(vf(lp))-mag(vf(sq)), $f)"  [expr {$a - $b}] \
        "value(vf(lp) vf(sq) -, $f)"          [expr {$a - $b}] \
        "value(vf(lp)/vf(sq), $f)"            [expr {$a / $b}] \
        "value(-vf(lp), $f)"                  [expr {-$a}] \
        "value(2*vf(lp), $f)"                 [expr {2 * $a}] \
        "value(db(vf(lp))-db(vf(sq)), $f)"    [expr {20 * log10($a) - 20 * log10($b)}] \
    ] {
        set r [pcall calc::eval_text $t $fixture {}]
        check "CD6 unchanged: `$t` is the figure of the magnitudes" \
            [list [dg $r ok] [expr {[string is double -strict [dg $r value]] && abs([dg $r value] - $exp) < 1e-6}]] {1 1}
    }
    set ta [dg [pcall calc::eval_text {value(vt(lp), 1m)} $fixture {}] value]
    set tb [dg [pcall calc::eval_text {value(vt(sq), 1m)} $fixture {}] value]
    set td [pcall calc::eval_text {value(vt(lp)-vt(sq), 1m)} $fixture {}]
    check "CD6 a transient: `vt(lp)-vt(sq)` is the one figure less the other, as before" \
        [list [dg $td ok] [expr {[string is double -strict [dg $td value]] && [string is double -strict $ta] && [string is double -strict $tb]
                                 && abs([dg $td value] - ($ta - $tb)) < 1e-9}]] {1 1}
}

# =============================================================================
# CD7 -- THE REFUSALS
# =============================================================================
group CD7 {
    set a [pcall calc::eval_text {ph(vt(lp)-vt(sq))} $fixture {}]
    check "CD7 the phase of an expression with no AC signal is refused, and the sentence writes the form that has one" \
        [list [dg $a ok] [dg $a msg]] \
        [list 0 {Cannot evaluate: ph() reads the phase of an AC signal or of an expression of AC signals written with vf() or if(), such as ph(vf(out)-vf(minus)); 'ph(vt(lp)-vt(sq))' is not one.}]
    check "CD7 a postfix text inside `ph()` is refused with the same sentence (it was, with the old one)" \
        [cd_rpn {ph(vf(lp) vf(sq) -)}] \
        {REFUSED: Cannot evaluate: ph() reads the phase of an AC signal or of an expression of AC signals written with vf() or if(), such as ph(vf(out)-vf(minus)); 'ph(vf(lp) vf(sq) -)' is not one.}
    set a [pcall calc::eval_text {ph(lp-sq)} $fixture {}]
    check "CD7 one word that may be a net keeps its cure, and the sentence now writes the form of a difference" \
        [list [dg $a ok] [dg $a msg]] \
        [list 0 {Cannot evaluate: ph() reads the phase of one AC signal. If 'lp-sq' is one net, write ph(vf(lp-sq)); for the phase of an expression write each signal with vf(), as in ph(vf(out)-vf(minus)).}]
    set cure {}
    regexp {as in (\S+)\.$} [dg $a msg] -> cure
    check "CD7 ...and the form the sentence writes is taken by the translator" \
        [list $cure [string match {* atan2d()} [cd_rpn $cure]]] {ph(vf(out)-vf(minus)) 1}
    check "CD7 `phaseDegUnwrapped(2)`: the sentence names an expression of AC signals too" \
        [cd_rpn phaseDegUnwrapped(2)] \
        {REFUSED: Cannot evaluate: phaseDegUnwrapped takes an AC signal or an expression of AC signals, such as vf(out) or vf(out)-vf(minus).}
    check "CD7 `ph(vf(a)-vf(b), 2)` is refused for its two arguments" \
        [cd_rpn {ph(vf(a)-vf(b), 2)}] {REFUSED: Cannot evaluate: ph takes 1 argument.}
    ## sums inside ratios inside a sum: written out it is 316 tokens, which
    ## passed the engine's limit when that was 198; it is translated now and
    ## drawn (band CD9 holds the rows at and over the limit of now)
    set long {(vf(lp)-vf(sq))/(vf(lp)+vf(sq))-(vf(sq)-vf(lp))/(vf(sq)+vf(lp)*2)}
    set r [pcall calc::ix_route $long]
    check "CD7 a row whose parts, written out, are 316 tokens is translated (it was refused: the engine read 198 tokens)" \
        [list [dg $r mode] [llength [dg $r rpn]]] {infix 316}
    xschem raw read $fixture ac
    check "CD7 ...and drawn: every sample by hand" \
        [cd_close [pcall cd_samples $long] \
             [cd_mag [cd_sub [cd_div [cd_sub $LP $SQ] [cd_add $LP $SQ]] [cd_div [cd_sub $SQ $LP] [cd_add $SQ [cd_k $LP 2]]]]] 1e-9] agree
    catch {xschem raw clear}
    ## a text with no sum of AC signals is as long as it was typed, and is left
    ## to the checks it always met
    set prod [join [lrepeat [expr {[calc::rpn_maxtokens] / 2 + 2}] vf(lp)] *]
    set r [pcall calc::ix_route $prod]
    check "CD7 a product of AC signals longer than the engine's limit, with no sum in it, is translated as before (the count of its tokens is the Evaluate door's own refusal)" \
        [list [dg $r mode] [expr {[llength [dg $r rpn]] > [calc::rpn_maxtokens]}]] {infix 1}
}

# =============================================================================
# CD8 -- THE ROW IN THE SESSION
# =============================================================================
group CD8 {
    set f [format %.17g [lindex $FR $K1]]
    set key [rw_session cd8 [list {name lp expr lp plot 1 save 0} \
                                  {expr vf(lp)-vf(sq) plot 1 save 0} \
                                  {name vsum expr vf(lp)+vf(sq) plot 1 save 0} \
                                  [list name md expr "value(vf(lp)-vf(sq),$f)" plot 0 save 0] \
                                  {name loop1 expr 1+vf(lp) plot 0 save 0}] $::RW_AC]
    ## A STATE WRITTEN BEFORE THE CHANGE (the state file's form has not moved):
    ## its rows are read back word for word, and neither the load nor the plot
    ## below rewrites the file
    set sf [file join $scratch cd8 s.state]
    set fh [open $sf rb] ; set state0 [read $fh] ; close $fh
    check "CD8 a state written before the change loads as it was written: its rows' expressions are read back word for word" \
        [lmap o [ase::state_get [ase::session_state $key] outputs] {ase::state_get $o expr}] \
        [list lp vf(lp)-vf(sq) vf(lp)+vf(sq) "value(vf(lp)-vf(sq),$f)" 1+vf(lp)]
    if {$GUI} { set top [rw_window $key] } else { rw_stub }
    set res [ase::session_getattr $key results]
    set fig [ase::format_value [ase::ui::output_value [list name md expr "value(vf(lp)-vf(sq),$f)"] $res]]
    check "CD8 THE VALUE CELL of a row that subtracts two AC signals reads `wave`, and of a measurement over it its figure alone: the row holds what it says, and no mark stands after it (it read `wave |a|-|b|`)" \
        [list [rw_cell $key vf(lp)-vf(sq)] [rw_cell $key vsum] [rw_cell $key md] [rw_cell $key loop1]] [list wave wave $fig wave]
    rw_hush
    rw_plot $key
    check "CD8 THE PLOT: the viewer is handed the magnitude of the difference and of the sum of the signals" \
        [rw_texts $key] \
        [list [list lp {v(lp) ph(lp) re() v(sq) ph(sq) re() - dup() * v(lp) ph(lp) im() v(sq) ph(sq) im() - dup() * + sqrt()} \
                       {v(lp) ph(lp) re() v(sq) ph(sq) re() + dup() * v(lp) ph(lp) im() v(sq) ph(sq) im() + dup() * + sqrt()}]]
    check "CD8 THE LEGEND shows the row's expression and the named row's name, with no mark" \
        [rw_legend $key] [list [list lp vf(lp)-vf(sq) vsum]]
    check "CD8 THE COMMAND WINDOW is told no line about magnitudes, and the rows have their curves" \
        [list [rw_said {ase: * magnitudes*}] [rw_said {*no curve*}] [rw_cell $key vf(lp)-vf(sq)]] [list {} {} wave]
    set fh [open $sf rb] ; set state1 [read $fh] ; close $fh
    check "CD8 ...and the state file is byte for byte what it was after the load and the plot (the row draws the new curve from the old text)" \
        [expr {$state0 eq $state1 && [string length $state0] > 0}] 1
    if {$GUI} { catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update } else { rw_unstub $key }
    catch {ase::session_close $key}
}

# =============================================================================
# CD9 -- LONG ROWS DRAW
# =============================================================================
group CD9 {
    ## the closed-loop gain T/(1+T) from a differential loop gain T, written
    ## with the nets of the second file
    set T {(vf(out)-vf(in))/(vf(in)-if(v1))}
    set CL "$T/(1+$T)"
    set PR {((1+vf(in))*(1+vf(out))-1)/(1+if(v1))-1}
    set one [cd_num $IN 1]
    set Th [cd_div [cd_sub $OUT $IN] [cd_sub $IN $I1]]
    set CLh [cd_div $Th [cd_add $one $Th]]
    set PRh [cd_sub [cd_div [cd_sub [cd_mul [cd_add $one $IN] [cd_add $one $OUT]] $one] [cd_add $one $I1]] $one]
    check "CD9 the texts are long once written out: the dB of the closed-loop gain is 198 tokens, its phase 757, the phase unwrapped 764, the product of sums 474" \
        [lmap t [list "db($CL)" "ph($CL)" "phaseDegUnwrapped($CL)" $PR] {llength [cd_rpn $t]}] {198 757 764 474}
    check "CD9 ...and the engine's limit is above all of them (it was 198: the phase of the closed-loop gain was refused)" \
        [expr {[calc::rpn_maxtokens] >= 764}] 1
    xschem raw read $wfx ac
    foreach {t hand tol} [list \
        $CL                          [cd_mag $CLh] 1e-9 \
        "db($CL)"                    [cd_db $CLh] 1e-8 \
        "ph($CL)"                    [cd_deg $CLh] 1e-6 \
        "phaseDegUnwrapped($CL)"     [cd_unwrap [cd_deg $CLh]] 1e-6 \
        $PR                          [cd_mag $PRh] 1e-9 \
        "db($PR)"                    [cd_db $PRh] 1e-8 \
    ] {
        check "CD9 `[string range $t 0 46]...` ([llength [cd_rpn $t]] tokens): every sample is the figure worked out from the file's real and imaginary parts" \
            [cd_close [pcall cd_samples $t] $hand $tol] agree
    }
    ## the cure the too-long sentence names: write it so that each sum stands once
    set CL1 "1/(1+1/($T))"
    check "CD9 the same gain written so that the loop gain stands once, `1/(1+1/(T))` with the brackets the sentence writes, is shorter and is the same curve (the cure the too-long sentence names)" \
        [list [expr {[llength [cd_rpn "db($CL1)"]] < [llength [cd_rpn "db($CL)"]]}] [cd_close [pcall cd_samples "db($CL1)"] [cd_db $CLh] 1e-8]] {1 agree}
    ## HOW FAR THE CURE GOES: one level of nesting more, the closed-loop gain
    ## of a closed-loop gain, is refused as typed and is still refused written
    ## as the sentence says; the cure shortens a row by a part of it only
    set n1 {} ; set n2 {}
    regexp {\((\d+) tokens, the limit is} [cd_rpn "ph(($CL)/(1+($CL)))"] -> n1
    regexp {\((\d+) tokens, the limit is} [cd_rpn "ph(1/(1+1/($CL1)))"] -> n2
    check "CD9 ...and the cure ends soon: the phase of the closed-loop gain of a closed-loop gain is refused as typed, and written as the sentence says it is shorter and still over the limit" \
        [list [string is integer -strict $n1] [string is integer -strict $n2] [expr {[string is integer -strict $n1] && [string is integer -strict $n2] && $n2 < $n1 && $n2 > [calc::rpn_maxtokens]}]] {1 1 1}
    catch {xschem raw clear}
    ## the doors: a measurement's figure at three points of the sweep, and the
    ## Calculator window's buffer
    set WFR [lmap p [cd_parts $wblk frequency] {lindex $p 0}]
    foreach k {5 9 12} {
        set f [format %.17g [lindex $WFR $k]]
        set a [pcall calc::eval_text "value(ph($CL), $f)" $wfx {}]
        set b [pcall calc::eval_text "value(db($PR), $f)" $wfx {}]
        check "CD9 the Value door at point $k of the sweep: `value(ph(T/(1+T)), f)` and `value(db(<the product of sums>), f)` are the figures by hand" \
            [list [dg $a ok] [cd_close [list [dg $a value]] [list [lindex [cd_deg $CLh] $k]] 1e-6] \
                  [dg $b ok] [cd_close [list [dg $b value]] [list [lindex [cd_db $PRh] $k]] 1e-8]] {1 agree 1 agree}
    }
    check "CD9 the Calculator window reads the long text by the same translator: its postfix for the phase of the closed-loop gain is the row's" \
        [list [dg [pcall calc::buf_route "ph($CL)"] ok] [expr {[dg [pcall calc::buf_route "ph($CL)"] rpn] eq [cd_rpn "ph($CL)"]}]] {1 1}
    ## AT THE LIMIT AND OVER IT: `vf(lp)-vf(sq)` is 20 tokens and every `+1`
    ## after it two more
    set mx [calc::rpn_maxtokens]
    set at "vf(lp)-vf(sq)[string repeat +1 [expr {($mx - 20) / 2}]]"
    set over "$at+1"
    check "CD9 a row of exactly the engine's limit of tokens is translated, and one of two tokens more is refused with a sentence that says what to do" \
        [list [llength [cd_rpn $at]] [regexp {^REFUSED: Cannot evaluate: this expression of AC signals is too long for the engine once its real and imaginary parts are written out \((\d+) tokens, the limit is (\d+)\): every sum inside a product or a ratio is written out again wherever it is used; write it so that each sum stands once, as 1/\(1\+1/\(x\)\) for x/\(1\+x\)\.$} [cd_rpn $over] -> n lim] \
              [expr {[info exists n] ? [list $n $lim] : {}}]] [list $mx 1 [list [expr {$mx + 2}] $mx]]
    xschem raw read $fixture ac
    set k989 [expr {($mx - 20) / 2}]
    check "CD9 the row at the limit DRAWS: every sample is the magnitude of the difference plus the ones, by hand" \
        [cd_close [pcall cd_samples $at] [cd_mag [cd_add [cd_sub $LP $SQ] [cd_num $LP $k989]]] 1e-6] agree
    catch {xschem raw clear}
    ## FAIL SAFE: the plot's text map asked alone never answers the arithmetic
    ## of the magnitudes for a text the translator refuses
    set m [pcall ase::ui::plot_map_expr $over]
    check "CD9 the plot's text map asked alone for the row over the limit answers no postfix at all (it answered the arithmetic of the magnitudes, `v(lp) v(sq) - 1 + ...`): one word the viewer refuses" \
        [list [llength [regexp -all -inline {\S+} $m]] [expr {[pcall wviewer::validate_rpn $m {v(lp) ph(lp) v(sq) ph(sq)}] ne {}}]] {1 1}
    ## ...and a text with NO sum of AC signals that is over the limit (a postfix
    ## text, a long product): the viewer's own check counts its tokens, so the
    ## engine is never handed a text it would write zeros for
    set pat "v(lp) abs()[string repeat { 1 *} [expr {($mx - 2) / 2}]]"
    set pover "$pat abs()"
    check "CD9 the viewer's own check takes a postfix text of exactly the limit and refuses one of a token more by its count, in the words of the Calculator's own refusal (it took it, and the engine wrote a column of zeros)" \
        [list [llength $pat] [pcall wviewer::validate_rpn $pat {v(lp)}] [pcall wviewer::validate_rpn $pover {v(lp)}]] \
        [list $mx {} "that expression has [expr {$mx + 1}] tokens and the engine takes at most $mx"]
    ## the session: the long rows are plotted by the plot button and after a run
    set key [rw_session cd9 [list {name in expr in plot 1 save 0} \
                                  [list name clph expr "ph($CL)" plot 1 save 0] \
                                  [list name prdb expr "db($PR)" plot 1 save 0]] $::RW_AC]
    file copy -force $wfx $::rw_raw
    ase::session_setattr $key results [ase::ui::results_from_disk $key]
    if {$GUI} { set top [rw_window $key] } else { rw_stub }
    rw_hush
    rw_plot $key
    set want [list [ase::ui::plot_map_expr "ph($CL)"] [ase::ui::plot_map_expr "db($PR)"]]
    set got {}
    foreach G [rw_texts $key] { foreach t $G { if {[llength $t] > 1} { lappend got $t } } }
    check "CD9 THE PLOT BUTTON draws the two long rows: the viewer holds their texts, their cells read `wave`, and no line says `not plotted`" \
        [list [expr {[lsort $got] eq [lsort $want]}] [rw_cell $key clph] [rw_cell $key prdb] [rw_said {*not plotted*}] [rw_said {*cannot auto-plot*}]] {1 wave wave {} {}}
    rw_hush
    rw_finished $key
    set got {}
    foreach G [rw_texts $key] { foreach t $G { if {[llength $t] > 1} { lappend got $t } } }
    check "CD9 THE PLOT AFTER A RUN draws them too" \
        [list [expr {[lsort $got] eq [lsort $want]}] [rw_cell $key clph] [rw_cell $key prdb] [rw_said {*not plotted*}] [rw_said {*cannot auto-plot*}]] {1 wave wave {} {}}
    if {$GUI} { catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update } else { rw_unstub $key }
    catch {ase::session_close $key}
}

# =============================================================================
# CD10 -- A ROW THAT STARTS WITH A MINUS SIGN
# =============================================================================
group CD10 {
    xschem raw read $fixture ac
    foreach {t hand tol} [list \
        -vf(lp)+vf(sq)        [cd_mag [cd_sub $SQ $LP]] 1e-9 \
        -(vf(lp)-vf(sq))      [lmap m [cd_mag [cd_sub $LP $SQ]] {expr {-$m}}] 1e-9 \
        -vf(lp)/vf(sq)        [lmap a [cd_mag $LP] b [cd_mag $SQ] {expr {-$a / $b}}] 1e-9 \
        -vf(lp)*vf(sq)        [lmap a [cd_mag $LP] b [cd_mag $SQ] {expr {-$a * $b}}] 1e-9 \
        -2*vf(lp)             [lmap a [cd_mag $LP] {expr {-2 * $a}}] 1e-9 \
        -ph(vf(lp)-vf(sq))    [lmap d [cd_deg [cd_sub $LP $SQ]] {expr {-$d}}] 1e-6 \
        -db(vf(lp))           [lmap d [cd_db $LP] {expr {-$d}}] 1e-8 \
    ] {
        check "CD10 `$t` AT THE PLOT (the text the viewer is handed): every sample by hand (it was handed one word it could not read, and the row had no curve)" \
            [cd_close [pcall cd_samples $t] $hand $tol] agree
    }
    catch {xschem raw clear}
    xschem raw read $fixture tran
    set tl [cd_tran $fixture v(lp)] ; set ts [cd_tran $fixture v(sq)]
    set n [llength [cd_column v(lp)]]
    check "CD10 fixture: the transients of the file, read here, have the points the engine holds, and `sq` and `lp` differ there" \
        [list [expr {[llength $tl] == $n}] [expr {[cd_maxdiff $tl $ts] > 0.1}]] {1 1}
    check "CD10 a transient row, `-vt(lp)+vt(sq)`, at the plot: every sample is the one signal less the other, by hand" \
        [cd_close [pcall cd_samples -vt(lp)+vt(sq)] [lmap a $tl b $ts {expr {$b - $a}}] 1e-12] agree
    catch {xschem raw clear}
    ## WHAT IS HANDED BYTE FOR BYTE AS BEFORE: a negated single signal (the
    ## tree's saved states hold such rows), a negative number, a postfix text
    foreach {t exp} {
        -i(v1)            {i(v1) -1 *}
        -idc(v1)          {i(v1) -1 *}
        -vf(lp)           {v(lp) -1 *}
        -i(c1:n2)         {i(c1:n2) -1 *}
        -ph(out)          {ph(out) -1 *}
        -out              {out -1 *}
        -5                {5 -1 *}
        -                 -
        {i(v1) -1 *}      {i(v1) -1 *}
        v(d)              v(d)
    } {
        check "CD10 unchanged at the plot: `$t`" [pcall ase::ui::plot_map_expr $t] $exp
    }
    check "CD10 a row with a measurement call is left as typed, with a minus sign before it too" \
        [list [pcall ase::ui::plot_map_expr {cross(vt(a), 0.5, 1, rising)}] [pcall ase::ui::plot_map_expr {-value(vf(lp),1000)}]] \
        [list {cross(v(a), 0.5, 1, rising)} {-value(v(lp),1000)}]
    ## the session: such a row gets its curve
    set key [rw_session cd10 [list {name lp expr lp plot 1 save 0} \
                                   {expr -vf(lp)+vf(sq) plot 1 save 0} \
                                   {name neg expr -(vf(lp)-vf(sq)) plot 1 save 0}] $::RW_AC]
    if {$GUI} { set top [rw_window $key] } else { rw_stub }
    rw_hush
    rw_plot $key
    check "CD10 THE PLOT of `-vf(lp)+vf(sq)` and of `-(vf(lp)-vf(sq))`: the viewer holds their curves, their cells read `wave`, and no line says that the row cannot be plotted (the cells read `no curve`)" \
        [list [rw_texts $key] [rw_cell $key -vf(lp)+vf(sq)] [rw_cell $key neg] [rw_said {*cannot auto-plot*}] [rw_said {*not plotted*}]] \
        [list [list [list lp [ase::ui::plot_map_expr -vf(lp)+vf(sq)] [ase::ui::plot_map_expr -(vf(lp)-vf(sq))]]] wave wave {} {}]
    if {$GUI} { catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update } else { rw_unstub $key }
    catch {ase::session_close $key}
}

# =============================================================================
# CD11 -- A STATE SAVED BEFORE THE CHANGE WITH ITS WAVEFORMS WINDOW OPEN
# =============================================================================
## the `viewer` field such a state carries: the strips as the code before the
## change stored them (the texts of the magnitudes, the mark in the names)
proc cd_oldviewer {raw} {
    return [dict create open 1 sharedx 0 rawfile $raw graphs [list [dict create traces [list \
        {expr lp name lp vec lp color 4 byase 1} \
        {expr {v(lp) v(sq) -} name {vf(lp)-vf(sq) |a|-|b|} vec expr1 color 5 byase 1} \
        {expr {v(lp) v(sq) - abs() db20()} name {dbd |a|-|b|} vec dbd color 7 byase 1} \
        {expr {1 v(lp) +} name loop1 vec loop1 color 8 byase 1} \
        {expr {v(lp) v(sq) -} name mine vec mine color 9}] \
        logx 1 logy 0 x1 {} x2 {} y1 {} y2 {} auto 1 own 1]] mode single target 0]
}
group CD11 {
    set rows [list {name lp expr lp plot 1 save 0} {expr vf(lp)-vf(sq) plot 1 save 0} \
                   {name dbd expr db(vf(lp)-vf(sq)) plot 1 save 0} {name loop1 expr 1+vf(lp) plot 1 save 0}]
    set NEW [list lp [ase::ui::plot_map_expr vf(lp)-vf(sq)] [ase::ui::plot_map_expr db(vf(lp)-vf(sq))] [ase::ui::plot_map_expr 1+vf(lp)] {v(lp) v(sq) -}]
    set st [dict create outputs $rows]
    set vd [cd_oldviewer /nowhere/x.raw]
    set got [pcall ase::ui::viewer_rehand $st $vd]
    set trs {}
    catch {set trs [dict get [lindex [dict get $got graphs] 0] traces]}
    check "CD11 the strips of such a state, before they are restored: a waveform ASE-L made whose stored text is not what its row is handed now gets the row's text of now (the stored texts were the arithmetic of the magnitudes); a waveform the user made by hand keeps its text" \
        [lmap t $trs {dg $t expr}] $NEW
    check "CD11 ...and the stored mark goes with it: the names are the row's expression and the rows' names; the user's own waveform keeps its name" \
        [lmap t $trs {dg $t name}] {lp vf(lp)-vf(sq) dbd loop1 mine}
    check "CD11 ...and nothing else of the stored strips moves: the vectors, the colours, the marks of who made them, the strip's own keys" \
        [list [lmap t $trs {dg $t vec}] [lmap t $trs {dg $t color}] [lmap t $trs {dg $t byase}] \
              [pcall dict remove [lindex [dg $got graphs] 0] traces] [pcall dict remove $got graphs]] \
        [list {lp expr1 dbd loop1 mine} {4 5 7 8 9} {1 1 1 1 ABSENT} \
              [dict remove [lindex [dict get $vd graphs] 0] traces] [dict remove $vd graphs]]
    ## a state with no such row is handed on byte for byte
    set st2 [dict create outputs [list {name lp expr lp plot 1 save 0} {name g expr db(vf(lp)/vf(sq)) plot 1 save 0} {name neg expr -i(v1) plot 1 save 0}]]
    set vd2 [dict create open 1 sharedx 0 rawfile /nowhere/x.raw graphs [list [dict create traces [list \
        {expr lp name lp vec lp color 4 byase 1} {expr {v(lp) v(sq) / abs() db20()} name g vec g color 5 byase 1} \
        {expr {i(v1) -1 *} name neg vec neg color 6 byase 1}] logx 1 logy 0]] mode single target 0]
    check "CD11 the strips of a state with no row that adds AC signals are handed on byte for byte as stored" \
        [expr {[pcall ase::ui::viewer_rehand $st2 $vd2] eq $vd2}] 1
    ## two tabs: the stored tabs are looked into as well
    set vd3 [dict merge $vd [dict create tabs [list [dict create name A layout [dict create sharedx 0 graphs [dict get $vd graphs]] mode single target 0] \
                                                      [dict create name B layout [dict create sharedx 0 graphs [dict get $vd graphs]] mode single target 0]] activetab 0]]
    set got3 [pcall ase::ui::viewer_rehand $st $vd3]
    check "CD11 a state with two tabs: the waveforms of every tab are handed their rows' texts" \
        [lmap tb [dg $got3 tabs] {lmap t [dg [lindex [dg [dg $tb layout] graphs] 0] traces] {dg $t expr}}] [list $NEW $NEW]
    if {$GUI} {
        ## THE REAL RESTORE: a state file that carries the field, loaded
        set d [file join $scratch cd11] ; file delete -force $d ; file mkdir $d
        set ::rw_raw [file join $d tbrw_ase.raw] ; file copy -force $::rw_fixture $::rw_raw
        set sf [file join $d s.state]
        set fh [open $sf w]
        puts $fh "version 1\nsimulator ngspice\ndesign {lib rw cell tbrw view schematic}\nrundir [list $d]\ntemperature 27"
        puts $fh "analyses [list $::RW_AC]\noutputs [list $rows]\nviewer [list [cd_oldviewer $::rw_raw]]"
        close $fh
        set fh [open $sf rb] ; set s0 [read $fh] ; close $fh
        set key rw/tbrw/cd11
        catch {ase::session_close $key}
        ase::session_open $key $sf
        ase::session_setattr $key results [ase::ui::results_from_disk $key]
        rw_hush
        set top [rw_window $key]
        rw_ready $key
        check "CD11 (display) THE STATE LOADED: its Waveforms window comes back with the curves of the signals themselves, in agreement with the cells at once (it came back with the old curves until the next plot)" \
            [list [rw_texts $key] [rw_cell $key vf(lp)-vf(sq)] [rw_cell $key loop1]] [list [list $NEW] wave wave]
        check "CD11 (display) ...its legend carries no mark" [rw_legend $key] {{lp vf(lp)-vf(sq) dbd loop1 mine}}
        set smp {}
        catch {
            xschem new_schematic switch [rw_drw $key]
            set smp [list [xschem raw value expr1 $K1 0 full] [xschem raw value loop1 $K1 0 full]]
        }
        check "CD11 (display) ...and the curves drawn are those: at 1 kHz the restored difference reads 0.7071 and `1+vf(lp)` 1.5811, the figures by hand (they read -0.2929 and 1.7071)" \
            [list [cd_close $smp [list [lindex [cd_mag [cd_sub $LP $SQ]] $K1] [lindex [cd_mag [cd_add [cd_num $LP 1] $LP]] $K1]] 1e-9] \
                  [lmap v $smp {cd_fmt %.4f $v}]] {agree {0.7071 1.5811}}
        set fh [open $sf rb] ; set s1 [read $fh] ; close $fh
        check "CD11 (display) ...and the state file is not rewritten by the load" [expr {$s0 eq $s1}] 1
        catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update
        catch {ase::session_close $key}
    }
}
if {!$GUI} { puts "skip: CD11 (display) the real restore of a state's Waveforms window needs a display; the texts it is handed are held without one" }

# =============================================================================
# CD13 -- ravg() LATE IN A LONG EXPRESSION
# =============================================================================
## The engine keeps the running values of `ravg()` and `del()` in a table
## indexed by the token's place in the expression. Every slot up to that place
## used to get an array of all the points; with 1998 tokens allowed that was
## (the place + 4) arrays. The engine says at debug level 1 how many arrays it
## made (ravg_store() in src/save.c); the row reads that line, not a clock and
## not the process's memory.
group CD13 {
    xschem raw read $fixture tran
    set lf [file join $scratch ravg.log]
    set short {v(sq) 1e-3 ravg()}
    set long "v(sq)[string repeat { 1 *} 150] 1e-3 ravg()"
    set lvl [pcall xschem get debug_var]
    pcall xschem log $lf
    pcall xschem debug 1
    pcall xschem raw add cd13_long $long
    pcall xschem debug [expr {[string is integer -strict $lvl] ? $lvl : 0}]
    pcall xschem log
    set body {}
    if {[file exists $lf]} { set fh [open $lf r] ; set body [read $fh] ; close $fh }
    catch {file delete -force $lf}
    set said {}
    foreach {- made table} [regexp -all -inline {ravg_store\(\): (\d+) array\(s\) of points made for a table of (\d+)} $body] { lappend said [list $made $table] }
    check "CD13 `ravg()` as token 303 of an expression: the engine makes ONE array of points for it, in a table of 306 slots, for each of the file's two transients (it made one array for every slot)" \
        [list [llength [calc::rpn_tokens $long]] [lsort -unique $said] [llength $said] [xschem raw datasets]] {303 {{1 306}} 2 2}
    pcall xschem raw add cd13_short $short
    check "CD13 ...and the figures of `ravg()` are what they are for the same signal with nothing before it: every sample the same" \
        [list [llength [cd_column cd13_long]] [cd_close [cd_column cd13_long] [cd_column cd13_short] 0]] {202 agree}
    catch {xschem raw clear}
}

# =============================================================================
# CD12 -- THE JOIN ROW (the units' strips)
# =============================================================================
## Which strip a row of this issue lands on is the ground of another item of
## the same round (every unit a strip of its own in single-plot mode). What
## must hold on either side of that merge: the phase of a difference is on a
## strip that reads `deg` and holds nothing of another unit, and the dB of a
## difference is on a strip that reads `dB`.
## TURNED AT THE JOIN with issue 2071 (every unit a strip of its own in
## single-plot mode), as the receipt of this issue asked (section "Join with
## P, S and V"): before that issue the dB row could still share the strip of
## the volts, which carries no unit, and the row let it; now the dB row's
## strip must read `dB`, and the strips' units hold `dB` and `deg` once each.
group CD12 {
    set key [rw_session cd12 [list {name lp expr lp plot 1 save 0} \
                                   {expr db(vf(lp)-vf(sq)) plot 1 save 0} \
                                   {expr ph(vf(lp)-vf(sq)) plot 1 save 0} \
                                   {expr phaseDegUnwrapped(vf(lp)-vf(sq)) plot 1 save 0}] $::RW_AC]
    if {$GUI} { set top [rw_window $key] } else { rw_stub }
    rw_hush
    rw_plot $key
    set bad {} ; set seen {}
    foreach G [rw_gs $key] {
        set gu [wviewer::dget $G yunit {}]
        foreach t [wviewer::dget $G traces {}] {
            set u [wviewer::trace_yunit [wviewer::dget $t expr ?]]
            if {$u eq {}} { continue }
            lappend seen $u
            if {$u eq {deg} && $gu ne {deg}} { lappend bad "a phase on a strip that reads '$gu'" }
            if {$u eq {dB} && $gu ne {dB}} { lappend bad "a dB row on a strip that reads '$gu'" }
            if {$gu eq {deg} && $u ne {deg}} { lappend bad "a '$u' row on the phase's strip" }
        }
    }
    set units [lsort [lsearch -all -inline -not -exact [lmap G [rw_gs $key] {wviewer::dget $G yunit {}}] {}]]
    check "CD12 JOIN ROW: after the plot the dB of a difference and its two phases are in the viewer, the phases on a strip that reads `deg` and holds no other unit, the dB on a strip that reads `dB` (issue 2071: it shared the strip of the volts), and the strips' units are `dB` and `deg` once each" \
        [list [lsort $seen] $bad $units] {{dB deg deg} {} {dB deg}}
    if {$GUI} { catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update } else { rw_unstub $key }
    catch {ase::session_close $key}
}

rw_bgcheck
catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
