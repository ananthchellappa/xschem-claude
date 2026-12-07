# test_sky130_multiplier_shown_1943.tcl -- a sky130 device symbol shows its multiplier.
#
# User report 2026-12-07: "sky130_fd_pr/npn_05v5 does not display the value of m
# (property) when it is non-default (>1) - which is very user-unfriendly".
#
# WHY IT DID NOT. The symbol's template carries m and its format netlists it, but no
# text of the symbol named it, so a transistor drawn once and netlisted four times looked
# like one. Its sibling pnp_05v5 has the text `m=@m`; every FET shows `@mult` and `nf=@nf`.
#
# THE FIX IS IN THE SYMBOL, in a text record of its own. Issue 1943 put the multiplier at
# the end of the model's line and showed it at 1 too; the user then chose (issue 1944):
# ONLY WHEN IT IS NOT 1, and LEFT OF THE BAR, UNDER THE BASE. So the record is an
# expression the editor evaluates when it draws (the form the library's resistors use for
# `ns`): nothing when the multiplier is a decimal spelling of one, `m=<as typed>` otherwise.
# The model's line is the model alone again. No C, no Tcl of the tree.
#
# WHAT AN INSTANCE WITH NO m OF ITS OWN READS: translate() (src/token.c) falls back to
# the symbol's template, as the netlister does, so the npn's expression sees the default
# and shows nothing, never `m=` with nothing after it; the pnp and a FET, which the user
# left as they are, read their defaults (`m=1`, `nf=1`).
#
# BANDS. MS1-MS3 read the shipped symbol files; the population is every symbol under
# sky130A/xschem_libs/sky130_fd_pr, derived each run. MS4-MS8 load a scratch sheet and
# read what the editor expands and what an export paints. MS9-MS10 netlist a scratch
# copy of the bench test_bipolar with the library as shipped and with a copy whose npn
# has no multiplier text: the same bytes. MS11-MS13 measure the PLACE with the text boxes,
# MS14 with the PIXELS of the drawn text; they need a display (without one they print
# skip: lines). MS15 holds a LIMIT as it is (an unbalanced brace in the value).
#
# From the repo ROOT, with a display for every row and without one for MS1 to MS10:
#   tests/headless/run_suites.sh test_sky130_multiplier_shown_1943
#   tests/headless/run_suites.sh --nogui test_sky130_multiplier_shown_1943

source [file join [file dirname [info script]] scratch.tcl]

set no_recent_files 1
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }
proc ::bgerror {msg} { puts "BGERROR: $msg"; incr ::fail }

if {[catch {

set here [file dirname [file normalize [info script]]]
set repo [file dirname [file dirname $here]]
set tmp  [test_scratch mult1943]
set libdir [file join $repo sky130A xschem_libs sky130_fd_pr]
set multkeys {m mult nf}

# ---------------------------------------------------------------------------
# the symbol files
# ---------------------------------------------------------------------------
proc ms_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
proc ms_symfile {cell} { global libdir ; return [file join $libdir $cell symbol $cell.sym] }
## the text between the brace at index p and its partner, and the index after the partner
proc ms_brace {txt p} {
    set depth 0 ; set n [string length $txt]
    for {set j $p} {$j < $n} {incr j} {
        set c [string index $txt $j]
        if {$c eq "\\"} { incr j ; continue }
        if {$c eq "\{"} { incr depth } elseif {$c eq "\}"} {
            incr depth -1
            if {$depth == 0} { return [list [string range $txt [expr {$p + 1}] [expr {$j - 1}]] [expr {$j + 1}]] }
        }
    }
    return [list [string range $txt [expr {$p + 1}] end] $n]
}
## every text record of a symbol file: {string attributes}
proc ms_texts {txt} {
    set out {} ; set i 0
    while {[regexp -indices -start $i {(?n)^T \{} $txt m]} {
        lassign [ms_brace $txt [lindex $m 1]] body q
        set attrs {} ; set q2 $q
        if {[regexp -indices -start $q {\{} $txt m2]} { lassign [ms_brace $txt [lindex $m2 0]] attrs q2 }
        lappend out [list $body $attrs]
        set i $q2
    }
    return $out
}
proc ms_template {txt} {
    if {![regexp {template="((?:[^"\\]|\\.)*)"} $txt -> t]} { return {} }
    return $t
}
## the multiplier keys a template carries
proc ms_keys {tmpl} {
    global multkeys
    set r {}
    foreach k $multkeys { if {[regexp "(?:^|\[ \t\n\])${k}=" $tmpl]} { lappend r $k } }
    return $r
}
## 1 when the string names @key as a whole token: `@model` is not `@m`, and an escaped
## `\\@m.` (a literal in a simulator vector name) is not a token either
proc ms_names {body k} { return [regexp "(?:^|\[^\\\\\])@${k}(?!\[A-Za-z0-9_\])" $body] }
## the strings of a symbol's texts that name the key and are on the sheet (no hide=)
proc ms_shown {txt k} {
    set r {}
    foreach rec [ms_texts $txt] { lassign $rec body attrs
        if {![ms_names $body $k]} { continue }
        if {[regexp {(?:^|\s)hide=(?!false)} $attrs]} { continue }
        lappend r $body
    }
    return $r
}

set syms [lsort [glob -nocomplain -directory $libdir -types f */symbol/*.sym]]
set withkey {} ; set unshown {}
foreach p $syms {
    set txt [ms_slurp $p] ; set ks [ms_keys [ms_template $txt]]
    if {![llength $ks]} { continue }
    set cell [file rootname [file tail $p]]
    lappend withkey $cell
    foreach k $ks { if {![llength [ms_shown $txt $k]]} { lappend unshown $cell:$k } }
}
check_true "MS1 the library is found, and symbols with a multiplier key (m, mult, nf) in their template are among it" \
    [expr {[llength $syms] > 0 && [llength $withkey] > 0}]
check "MS1 ...the two bipolars and a FET among them, each with the key this suite reads" \
    [list [ms_keys [ms_template [ms_slurp [ms_symfile npn_05v5]]]] \
          [ms_keys [ms_template [ms_slurp [ms_symfile pnp_05v5]]]] \
          [ms_keys [ms_template [ms_slurp [ms_symfile nfet_01v8]]]]] {m m {mult nf}}
check "MS2 every multiplier key a template carries is named by a text of the symbol that is on the sheet (cell:key of those that are not)" \
    $unshown {}
set npn_m [ms_shown [ms_slurp [ms_symfile npn_05v5]] m]
check "MS3 the npn names its multiplier in one record, an expression of its own and not the model's line, which is the model alone; the pnp once, plainly, on a line of its own (issue 1944: the pnp stays as it is)" \
    [list [llength $npn_m] [string match {tcleval(*} [lindex $npn_m 0]] [ms_shown [ms_slurp [ms_symfile npn_05v5]] model] \
          [ms_shown [ms_slurp [ms_symfile pnp_05v5]] m]] {1 1 @model m=@m}
check "MS3 ...and the scan does not take @model, @mult or an escaped vector name for @m" \
    [list [ms_names {@model} m] [ms_names {@mult x @W} m] [ms_names {i(\\@m.@path)} m] [ms_names {m=@m} m] [ms_names {@m} m]] \
    {0 0 0 1 1}

# ---------------------------------------------------------------------------
# the editor: a scratch sheet, never a schematic of the tree
# ---------------------------------------------------------------------------
file mkdir [file join $tmp lib t schematic]
set sch [file join $tmp lib t schematic t.sch]
set fp [open $sch w]
puts $fp {v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {sky130_fd_pr/npn_05v5} 0 0 0 0 {name=Q1
model=npn_05v5_w1p00l2p00
spiceprefix=X m=4
}
C {sky130_fd_pr/npn_05v5} 300 0 0 0 {name=Q2
model=npn_05v5_w1p00l2p00
spiceprefix=X
}
C {sky130_fd_pr/pnp_05v5} 600 0 0 0 {name=Q3
model=pnp_05v5_W3p40L3p40
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8} 900 0 0 0 {name=M4
W=2
L=0.15
model=nfet_01v8
spiceprefix=X
}}
## the values a designer may type for m, one npn each: {name value-as-in-the-file}
set MCASES {Q5 1 Q6 1.0 Q7 01 Q8 mult_total Q9 {\{2*N\}} Q10 0 Q11 {} Q12 '2*N' Q13 {"2 * N"} Q14 08}
set k 0
foreach {q v} $MCASES {
    puts $fp "C {sky130_fd_pr/npn_05v5} [expr {$k * 300}] 300 0 0 {name=$q\nmodel=npn_05v5_w1p00l2p00\nspiceprefix=X m=$v\n}"
    incr k
}
close $fp
proc ms_defs {file fdpr} {
    global tmp repo
    set fp [open $file w]
    puts $fp "DEFINE t [file join $tmp lib]"
    puts $fp "DEFINE bench [file join $tmp bench]"
    puts $fp "DEFINE sky130_fd_pr $fdpr"
    puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
    close $fp
    set ::XSCHEM_LIBRARY_DEFS $file
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
}
ms_defs [file join $tmp library.defs] $libdir

## what the instance's own texts that name the key read, through the editor's expansion
proc ms_reads {inst cell k} {
    set r {}
    foreach body [ms_shown [ms_slurp [ms_symfile $cell]] $k] { lappend r [pcall xschem translate $inst $body] }
    return $r
}
## how many texts of an export of the sheet read each of the strings
proc ms_painted {svg strs} {
    if {[catch {
        xschem zoom_full
        catch {file delete $svg}
        xschem print svg $svg
        set t [ms_slurp $svg]
    } e]} { return "ERR:$e" }
    return [lmap s $strs {regexp -all ">[string map {. \\.} $s]<" $t}]
}

pcall xschem load $sch
check "MS4 fixture: the sheet loaded with its four devices, each with its symbol" \
    [list [pcall xschem get instances] [pcall xschem getprop instance Q1 cell::type] \
          [pcall xschem getprop instance Q3 cell::type] [pcall xschem getprop instance M4 cell::type]] {14 npn pnp nmos}
check "MS5 an npn with m=4 reads m=4 on the sheet, on a line of its own; its model line is the model alone" \
    [list [ms_reads Q1 npn_05v5 m] [ms_reads Q1 npn_05v5 model]] {m=4 npn_05v5_w1p00l2p00}
check "MS6 an npn with no m of its own, with m=1, or with m left blank shows no multiplier at all: not m=1, never a bare m=" \
    [list [ms_reads Q2 npn_05v5 m] [ms_reads Q5 npn_05v5 m] [ms_reads Q11 npn_05v5 m]] {{{}} {{}} {{}}}
check "MS6 ...nor with another decimal spelling of one (1.0, 01)" \
    [list [ms_reads Q6 npn_05v5 m] [ms_reads Q7 npn_05v5 m]] {{{}} {{}}}
check "MS6 ...and anything else shows as typed, for it is not known to be 1: a parameter name, an expression in braces or quotes, 0, and 08" \
    [list [ms_reads Q8 npn_05v5 m] [ms_reads Q9 npn_05v5 m] [ms_reads Q12 npn_05v5 m] [ms_reads Q13 npn_05v5 m] [ms_reads Q10 npn_05v5 m] [ms_reads Q14 npn_05v5 m]] \
    [list [list m=mult_total] [list "m=\{2*N\}"] [list m='2*N'] [list "m=2 * N"] [list m=0] [list m=08]]
check "MS6 ...the pnp, which stays as it is, reads its default" [ms_reads Q3 pnp_05v5 m] {m=1}
check "MS6 ...and a FET with no mult and no nf of its own reads its defaults" \
    [list [ms_reads M4 nfet_01v8 mult] [ms_reads M4 nfet_01v8 nf]] {{{1 x 2 / 0.15}} nf=1}
set NM npn_05v5_w1p00l2p00
check "MS7 what an export of the sheet paints: m=4 once, m=1 once (the pnp's), a parameter name and m=0 once each, no bare m=, nothing after a model, and the model alone on every npn" \
    [ms_painted [file join $tmp t1.svg] [list m=4 m=1 m=mult_total m=0 m= "$NM m=4" "$NM m=1" $NM]] {1 1 1 1 0 0 0 12}
## the user's next action: the multiplier is edited, and the sheet follows
pcall xschem setprop instance Q2 m 16
check "MS8 after m is set to 16 on the second npn it reads m=16, and the export paints it" \
    [list [ms_reads Q2 npn_05v5 m] [ms_painted [file join $tmp t2.svg] [list m=4 m=1 m=16]]] {m=16 {1 1 1}}
pcall xschem setprop instance Q2 m 1
check "MS8 ...and set back to 1 it shows nothing again: the export paints no m=16 and no second m=1" \
    [list [ms_reads Q2 npn_05v5 m] [ms_painted [file join $tmp t3.svg] [list m=4 m=1 m=16]]] {{{}} {1 1 0}}

# ---------------------------------------------------------------------------
# the netlist: the text is a text; the bench netlists to the same bytes with and without
# ---------------------------------------------------------------------------
set bench_src [file join $repo sky130A xschem_libs sky130_tests_ase test_bipolar schematic test_bipolar.sch]
file mkdir [file join $tmp bench test_bipolar schematic]
set bench [file join $tmp bench test_bipolar schematic test_bipolar.sch]
file copy -force $bench_src $bench
## a copy of the library whose npn is the symbol without its multiplier text
set plain [file join $tmp fdpr_plain]
file copy -force $libdir $plain
set psym [file join $plain npn_05v5 symbol npn_05v5.sym]
set kept {} ; set dropped 0
foreach l [split [ms_slurp $psym] \n] {
    if {[regexp {^T \{(.*)\} (.*)$} $l -> body rest] && [ms_names $body m]} { incr dropped ; continue }
    lappend kept $l
}
set fp [open $psym w] ; fconfigure $fp -encoding iso8859-1 ; puts -nonewline $fp [join $kept \n] ; close $fp
set nl_n 0
proc ms_netlist {} {
    global tmp nl_n bench
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].spice
    pcall xschem set netlist_name $name
    pcall xschem netlist
    set f [file join $::netlist_dir $name]
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [ms_slurp $f]
}
proc ms_npn_lines {nl} {
    set r {}
    foreach l [split $nl \n] { if {[string match {*sky130_fd_pr__npn_05v5*} $l] && ![string match {\**} $l]} {
        lappend r [regsub {^.*(sky130_fd_pr__npn_05v5\S*)} [string trim $l] {\1}] } }
    return $r
}
pcall xschem load $bench
set shown_now [ms_painted [file join $tmp b1.svg] [list "$NM m=1" $NM m=1]]
set nl_now [ms_netlist]
ms_defs [file join $tmp library_plain.defs] $plain
pcall xschem load $bench
set shown_plain [ms_painted [file join $tmp b2.svg] [list "$NM m=1" $NM m=1]]
set nl_plain [ms_netlist]
check "MS9 fixture: the bench copy loaded both ways, with the library as shipped (one record names the npn's multiplier) and with a copy whose npn has that record taken off (none does); both ways the npn, at m=1, shows its model alone and the pnp m=1" \
    [list $dropped [llength [ms_shown [ms_slurp [ms_symfile npn_05v5]] m]] [llength [ms_shown [ms_slurp $psym] m]] $shown_now $shown_plain] {1 1 0 {0 1 1} {0 1 1}}
check_true "MS9 the bench netlists to the same bytes with the multiplier text and without it (and the netlist holds the npn)" \
    [expr {$nl_now eq $nl_plain && [llength [ms_npn_lines $nl_now]] == 1}]
check "MS10 the npn's line carries the multiplier the sheet shows: m=1 on the bench as it is" \
    [ms_npn_lines $nl_now] {{sky130_fd_pr__npn_05v5_w1p00l2p00 m=1 mult=1}}
ms_defs [file join $tmp library.defs] $libdir
pcall xschem load $bench
set q [lindex [lmap i {Q1 Q2 Q3 Q4} {expr {[pcall xschem getprop instance $i cell::type] eq {npn} ? $i : [continue]}}] 0]
set bench_at_one [ms_reads $q npn_05v5 m]
pcall xschem setprop instance $q m 4
check "MS10 ...where the sheet shows no multiplier; with m=4 typed on it (in memory, nothing saved) the sheet reads m=4 and the netlist line says 4" \
    [list $bench_at_one [ms_reads $q npn_05v5 m] [ms_npn_lines [ms_netlist]]] {{{}} m=4 {{sky130_fd_pr__npn_05v5_w1p00l2p00 m=4 mult=4}}}
check "MS10 ...the bench of the tree was read, never written: its copy is still the tree's bytes" \
    [expr {[ms_slurp $bench] eq [ms_slurp $bench_src]}] 1

# ---------------------------------------------------------------------------
# MS15, A LIMIT HELD AS IT IS (issue 1944, Limits and Open): a value of m with an unbalanced
# brace cannot be evaluated, so the npn draws no multiplier for it and nothing is said, as
# the resistors do for ns. The row does not say this is right; it says what happens, so
# that a later change of it is seen: the rest of the sheet is still drawn and the netlist
# still carries the value as typed.
# ---------------------------------------------------------------------------
set lsch [file join $tmp lib t schematic limit.sch]
set fp [open $lsch w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
puts $fp "C {sky130_fd_pr/npn_05v5} 0 0 0 0 {name=QL1\nmodel=npn_05v5_w1p00l2p00\nspiceprefix=X m=2*\\\{N\n}"
puts $fp "C {sky130_fd_pr/npn_05v5} 300 0 0 0 {name=QL2\nmodel=npn_05v5_w1p00l2p00\nspiceprefix=X m=4\n}"
puts $fp "C {sky130_fd_pr/pnp_05v5} 600 0 0 0 {name=QL3\nmodel=pnp_05v5_W3p40L3p40\nspiceprefix=X\n}"
close $fp
pcall xschem load $lsch
set lim_paint [ms_painted [file join $tmp l1.svg] [list m=4 m=1 $NM]]
set lim_stray [regexp -all {>[^<]*2\*[^<]*<} [pcall ms_slurp [file join $tmp l1.svg]]]
set lim_nl [expr {[lsearch -exact [ms_npn_lines [ms_netlist]] "sky130_fd_pr__npn_05v5_w1p00l2p00 m=2*\{N mult=2*\{N"] >= 0}]
check "MS15 a limit held as it is: a value of m with an unbalanced brace draws no multiplier; the rest of the sheet is still drawn (the other npn's m=4, the pnp's m=1, both model names, nothing of the value); the attribute is as typed and the netlist line carries it as typed" \
    [list [ms_reads QL1 npn_05v5 m] [pcall xschem getprop instance QL1 m] $lim_paint $lim_stray $lim_nl] [list [list {}] "2*\{N" {1 1 2} 0 1]

# ---------------------------------------------------------------------------
# the place: measured with the text boxes, which only a display gives
# ---------------------------------------------------------------------------
# WHERE A TEXT IS DRAWN. The editor draws an instance's text so that it reads left to
# right (or bottom to top) in every orientation: on a flipped npn the line is right-aligned,
# its END is next to the transistor and the model name moves outward. So these rows do not
# mirror a box: for each orientation they read the editor's own box of a plain copy placed
# and turned as the instance draws it, and take the multiplier as the last part of that box
# in reading direction (the right end of a horizontal line, the top end of a vertical one).
proc ms_rotp {r f x y} {
    if {$f} { set x [expr {-$x}] }
    switch $r { 0 { return [list $x $y] } 1 { return [list [expr {-$y}] $x] }
                2 { return [list [expr {-$x}] [expr {-$y}]] } 3 { return [list $y [expr {-$x}]] } }
}
proc ms_rotb {r f b} {
    lassign $b x1 y1 x2 y2 ; lassign [ms_rotp $r $f $x1 $y1] a b1 ; lassign [ms_rotp $r $f $x2 $y2] c d
    return [list [expr {min($a,$c)}] [expr {min($b1,$d)}] [expr {max($a,$c)}] [expr {max($b1,$d)}]]
}
proc ms_shift {b dx dy} { lassign $b x1 y1 x2 y2 ; return [list [expr {$x1+$dx}] [expr {$y1+$dy}] [expr {$x2+$dx}] [expr {$y2+$dy}]] }
proc ms_ovl {a b {eps 0.3}} { lassign $a a1 a2 a3 a4 ; lassign $b b1 b2 b3 b4
    return [expr {$a1+$eps < $b3 && $b1+$eps < $a3 && $a2+$eps < $b4 && $b2+$eps < $a4}] }
## the npn's single-line text records: {string x y rot flip size}
proc ms_records {} {
    set r {}
    foreach l [split [ms_slurp [ms_symfile npn_05v5]] \n] {
        if {[regexp {^T \{(.*)\} (\S+) (\S+) (\S+) (\S+) (\S+) (\S+) \{} $l -> body x y rot flip sx]} { lappend r [list $body $x $y $rot $flip $sx] }
    }
    return $r
}
set MVALS {8 mult_total}
set ORIENT {{0 0} {0 1} {1 0} {1 1} {2 0} {2 1} {3 0} {3 1}}
if {![info exists ::has_x]} {
    puts "skip: MS11, MS12, MS13, MS14 -- the place is measured with the boxes of the texts and with the pixels of a picture, and without a display xschem has neither (run this suite without --nogui)"
} else {
    set recs [ms_records] ; set mrec {} ; set others {}
    foreach rc $recs { if {[ms_names [lindex $rc 0] m]} { set mrec $rc } else { lappend others $rc } }
    lassign $mrec mbody mx my mrot mflip msz
    if {$mrec eq {}} { lassign {0 0 0 0 0.2} mx my mrot mflip msz }
    ## the measuring sheet. Per value and orientation: a plain copy of what the record
    ## reads for that value (`m=<value>`, rows MS5 and MS6), at the place and with the turn
    ## the instance draws it with; a plain copy of every other text of the symbol. Per
    ## orientation: a real label on the s pin turned with the npn, its text outward.
    set psch [file join $tmp lib t schematic place.sch]
    set fp [open $psch w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    set tix {} ; set n 0
    foreach v $MVALS {
        foreach o $ORIENT { lassign $o r f ; lassign [ms_rotp $r $f $mx $my] ax ay
            set rr [expr {($mrot + (($f && ($mrot & 1)) ? $r + 2 : $r)) & 3}] ; set ff [expr {$f ^ $mflip}]
            puts $fp "T {m=$v} $ax [expr {$ay + 3000}] $rr $ff $msz $msz {}"
            dict set tix line,$v,$r,$f $n ; incr n }
    }
    set k 0
    foreach rc $others { lassign $rc body x y rot flip sz
        puts $fp "T {[string map {@model npn_05v5_w1p00l2p00 @name Q1} $body]} $x [expr {$y + 3000}] $rot $flip $sz $sz {}" ; dict set tix other,$k $n ; incr n ; incr k }
    set k 0
    foreach o $ORIENT { lassign $o r f ; lassign [ms_rotp $r $f 20 0] px py
        puts $fp "C {devices/lab_pin} [expr {$px + $k*500}] [expr {$py + 2000}] $r [expr {$f ^ 1}] {name=lo$r$f lab=ABC}"
        set lofs($r,$f) [expr {$k*500}] ; incr k }
    close $fp
    pcall xschem load $psch
    proc ms_tbox {i} { xschem unselect_all ; xschem select text $i fast ; set b [xschem get bbox_selected] ; xschem unselect_all ; return $b }
    proc ms_ibox {nm dx dy} { regexp {Instance: (\S+) (\S+) (\S+) (\S+)} [xschem instance_bbox $nm] -> a b c d ; return [ms_shift [list $a $b $c $d] $dx $dy] }
    ## the multiplier's box as drawn, for one value and orientation
    proc ms_drawn {v r f} { global tix ; return [ms_shift [ms_tbox [dict get $tix line,$v,$r,$f]] 0 -3000] }
    ## what the multiplier as drawn meets, as "thing (m=value)@rot,flip", at the zoom of the
    ## moment: a label on s turned with the npn, text outward (the case of the user's sheets),
    ## a wire leaving any of the four pins straight out, the bar, the symbol's other texts
    proc ms_meets {orients} {
        global tix MVALS others lofs
        set met {}
        foreach v $MVALS {
            foreach o $orients { lassign $o r f
                set mult [ms_drawn $v $r $f]
                if {[ms_ovl $mult [ms_ibox lo$r$f [expr {-$lofs($r,$f)}] -2000]]} { lappend met "label on s, text outward (m=$v)@$r,$f" }
                foreach {nm seg} {{wire from s straight out} {20 0 80 0} {wire from b straight out} {-20 0 -120 0} {the base line} {-20 0 0 0}
                                  {wire from c straight out} {20 -30 20 -90} {wire from e straight out} {20 30 20 90} {the bar} {0 -30 0 30}} {
                    lassign [ms_rotb $r $f $seg] a b c d
                    if {[ms_ovl $mult [list [expr {$a-0.01}] [expr {$b-0.01}] [expr {$c+0.01}] [expr {$d+0.01}]]]} { lappend met "$nm (m=$v)@$r,$f" } }
                if {$r == 0 && $f == 0} { for {set k 0} {$k < [llength $others]} {incr k} {
                    if {[ms_ovl $mult [ms_shift [ms_tbox [dict get $tix other,$k]] 0 -3000]]} { lappend met "own text [lindex $others $k 0] (m=$v)" } } }
            }
        }
        return [lsort -unique $met]
    }
    ## one unit per pixel is about the zoom a bench opens with
    proc ms_zoom {upp} { set w [winfo width .drw] ; set h [winfo height .drw]
        xschem zoom_box 0 [expr {3000 - $h*$upp/2.0}] [expr {$w*$upp}] [expr {3000 + $h*$upp/2.0}] ; return [xschem get zoom] }
    set z1 [pcall ms_zoom 1.0]
    check_true "MS11 fixture: the multiplier's record is found with its place, the boxes are measured (a three-letter label is wider than it is high), zoom about 1" \
        [expr {[llength $mrec] == 6 && [string is double -strict $z1] && $z1 > 0.7 && $z1 < 1.4
               && [lindex [ms_ibox lo00 0 -2000] 2] - [lindex [ms_ibox lo00 0 -2000] 0] > 25
               && [lindex [ms_tbox 0] 2] - [lindex [ms_tbox 0] 0] > 15}]
    ## where the multiplier is drawn: between the base pin and the bar, under the base line
    lassign [pcall ms_drawn 8 0 0] ux1 uy1 ux2 uy2 ; lassign [pcall ms_drawn 8 0 1] fx1 fy1 fx2 fy2
    ## under the base line by more than the 3 units the red square of the base pin reaches:
    ## at 2.5 the underside of a name with an underscore, which faces the base line on an
    ## npn turned upside down, came within the square's edge (row MS14 saw it by pixels)
    check "MS11 the place (issue 1944): unflipped the multiplier ends at the bar, on its left, and lies under the base line, clear of the base pin's square, and above the foot of the bar; flipped it is the mirror image, starting at the bar on its right, where the base then is" \
        [list [expr {$ux2 <= 0 && $ux2 > -5 && $ux1 < $ux2 - 15}] [expr {$uy1 > 3 && $uy1 < 8 && $uy2 < 30}] \
              [expr {$fx1 >= 0 && $fx1 < 5 && $fx2 > $fx1 + 15}] [expr {$fy1 > 3 && $fy1 < 8 && $fy2 < 30}]] {1 1 1 1}
    check "MS11 unflipped and flipped (the two ways an npn is usually drawn), at the zoom a bench opens with: the multiplier as drawn, m=8 or a parameter name, meets no label on s with its text outward, no wire leaving a pin straight out, not the base line, not the bar and no other text of the symbol" \
        [pcall ms_meets {{0 0} {0 1}}] {}
    check "MS12 ...nor in the six other orientations" [pcall ms_meets {{1 0} {1 1} {2 0} {2 1} {3 0} {3 1}}] {}
    set far {}
    foreach upp {0.5 0.25 2.0} { pcall ms_zoom $upp ; lappend far [pcall ms_meets {{0 0} {0 1}}] [pcall ms_meets {{1 0} {1 1} {2 0} {2 1} {3 0} {3 1}}] }
    check "MS13 ...nor closer in or further out, where the boxes are not the same" $far {{} {} {} {} {} {}}

    # -----------------------------------------------------------------------
    # MS14: the same by the PIXELS of the drawn sheet. One npn per orientation, with a wire
    # leaving every pin straight out, a label on s and a ground on e. Each is pictured with
    # m=8, with a parameter name and with m=1 (changed in memory, never saved): the ink the
    # multiplier adds is what differs from the m=1 picture; it must be there, on the base's
    # side of the bar, and its box must be empty in the m=1 picture. And the m=1 picture
    # is, pixel for pixel, the picture of the symbol with no multiplier record at all.
    # -----------------------------------------------------------------------
    set xsch [file join $tmp lib t schematic pixels.sch]
    set fp [open $xsch w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    set k 0
    foreach o $ORIENT { lassign $o r f ; set ox [expr {$k * 400}]
        puts $fp "C {sky130_fd_pr/npn_05v5} $ox 0 $r $f {name=QX$k\nmodel=npn_05v5_w1p00l2p00\nspiceprefix=X m=1\n}"
        foreach {nm seg} {s {20 0 80 0} b {-20 0 -120 0} c {20 -30 20 -90} e {20 30 20 90}} {
            lassign $seg x1 y1 x2 y2 ; lassign [ms_rotp $r $f $x1 $y1] a b ; lassign [ms_rotp $r $f $x2 $y2] c d
            puts $fp "N [expr {$ox+$a}] $b [expr {$ox+$c}] $d {lab=n${k}$nm}" }
        lassign [ms_rotp $r $f 80 0] px py ; puts $fp "C {devices/lab_pin} [expr {$ox+$px}] $py $r [expr {$f ^ 1}] {name=px$k lab=ABC}"
        lassign [ms_rotp $r $f 20 90] px py ; puts $fp "C {devices/gnd} [expr {$ox+$px}] $py 0 0 {name=gx$k lab=GND}"
        incr k }
    close $fp
    set PPU 2
    ## a picture of the square around npn k (its file), and the rows of a picture
    proc ms_pix {k tag} {
        global tmp PPU
        set f [file join $tmp px_${k}_$tag.png] ; catch {file delete $f}
        set x1 [expr {$k*400 - 140}] ; xschem unselect_all
        xschem print png $f [expr {280*$PPU}] [expr {280*$PPU}] $x1 -140 [expr {$x1 + 280}] 140
        return $f
    }
    proc ms_data {f} { set im [image create photo -file $f] ; set d [$im data] ; image delete $im ; return $d }
    ## the box, in sheet units about the npn's origin, of the pixels where two pictures
    ## differ, and how many pixels of picture b inside that box are not the background
    proc ms_inkdiff {a b} {
        global PPU
        set bg [lindex $b 0 0] ; set x1 1e9 ; set y1 1e9 ; set x2 -1 ; set y2 -1 ; set y 0
        foreach ra $a rb $b {
            if {$ra ne $rb} { set x 0
                foreach pa $ra pb $rb { if {$pa ne $pb} { if {$x < $x1} { set x1 $x } ; if {$x > $x2} { set x2 $x } ; if {$y < $y1} { set y1 $y } ; if {$y > $y2} { set y2 $y } } ; incr x } }
            incr y }
        if {$x2 < 0} { return {none} }
        set ink 0 ; set ::ms_where {}
        for {set y $y1} {$y <= $y2} {incr y} { set x $x1
            foreach p [lrange [lindex $b $y] $x1 $x2] { if {$p ne $bg} { incr ink ; if {$ink <= 3 || $ink % 8 == 0} { lappend ::ms_where [format {%.1f,%.1f:%s} [expr {$x/double($PPU) - 140}] [expr {$y/double($PPU) - 140}] $p] } } ; incr x } }
        return [list [expr {$x1/double($PPU) - 140}] [expr {$y1/double($PPU) - 140}] [expr {($x2+1)/double($PPU) - 140}] [expr {($y2+1)/double($PPU) - 140}] $ink]
    }
    pcall xschem load $xsch
    set pxres {} ; set pxbad {} ; set k 0
    foreach o $ORIENT { lassign $o r f
        set one($k) [pcall ms_pix $k one] ; set done [pcall ms_data $one($k)]
        foreach v $MVALS {
            pcall xschem setprop instance QX$k m $v
            set d [pcall ms_inkdiff [pcall ms_data [pcall ms_pix $k $v]] $done]
            pcall xschem setprop instance QX$k m 1
            if {[llength $d] != 5} { lappend pxbad "no ink differs (m=$v)@$r,$f: $d" ; continue }
            lassign $d x1 y1 x2 y2 ink
            if {$ink != 0} { lappend pxbad "$ink pixels of something else in the multiplier's box [format {%.1f %.1f %.1f %.1f} $x1 $y1 $x2 $y2] (m=$v)@$r,$f, some of them at $::ms_where" }
            ## the base's side of the bar, in the npn's own frame: turn the box back
            lassign [ms_rotb [expr {(4 - $r) & 3}] 0 [list $x1 $y1 $x2 $y2]] a b c e ; if {$f} { lassign [list [expr {-$c}] $b [expr {-$a}] $e] a b c e }
            if {!($c <= 0 && $c > -6 && $b > 3 && $e < 30)} { lappend pxbad "ink not left of the bar under the base (m=$v)@$r,$f: [format {%.1f %.1f %.1f %.1f} $a $b $c $e]" }
            if {$r == 0 && $v eq {8}} { lappend pxres [format {%d:%.0f,%.0f,%.0f,%.0f} $f $x1 $y1 $x2 $y2] }
        }
        unset done
        incr k }
    check "MS14 by pixels, in the eight orientations, with m=8 and with a parameter name: the multiplier's ink is there, it lies on the base's side of the bar under the base line, and its box holds no pixel of a wire, a label, a ground or the symbol itself" $pxbad {}
    check_true "MS14 ...the ink of m=8 was found unflipped and flipped (its box in sheet units: $pxres)" [expr {[llength $pxres] == 2}]
    pcall xschem set_modify 0
    ms_defs [file join $tmp library_plain.defs] $plain
    pcall xschem load $xsch
    set same {} ; set k 0
    foreach o $ORIENT { lappend same [expr {[pcall ms_data [pcall ms_pix $k plain]] eq [pcall ms_data $one($k)]}] ; incr k }
    ms_defs [file join $tmp library.defs] $libdir
    check "MS14 ...and at m=1 not a pixel: each of the eight pictures is the picture of the symbol with its multiplier record taken off" $same {1 1 1 1 1 1 1 1}
}

} err]} {
    puts "UNEXPECTED ERROR: $err"
    incr fail
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
