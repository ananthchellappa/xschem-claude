# test_sky130_multiplier_shown_1943.tcl -- a sky130 device symbol shows its multiplier.
#
# User report 2026-12-07: "sky130_fd_pr/npn_05v5 does not display the value of m
# (property) when it is non-default (>1) - which is very user-unfriendly".
#
# WHY IT DID NOT. The symbol's template carries m and its format netlists it, but no
# text of the symbol named it, so a transistor drawn once and netlisted four times looked
# like one. Its sibling pnp_05v5 has the text `m=@m`; every FET shows `@mult` and `nf=@nf`.
#
# THE FIX IS IN THE SYMBOL: the model's text record ends with the multiplier,
# `@model m=@m`, so the sheet reads the model and then `m=4` on one line. No C, no Tcl.
#
# WHY NOT WHERE THE PNP HAS IT (under the row of the `s` pin). The npn has a fourth pin,
# `s`, and a net label placed on it points straight into that place; so do a ground symbol
# on `s`. The model's line lies clear of a label on `s` in every orientation (rows
# MS11-MS13 measure it where the text is drawn: on a flipped npn the line is right-aligned
# and the multiplier stands next to the transistor). The name's line was not taken either:
# a text is "the name" to annot_name_token (src/actions.c) only when it is `@name` and
# nothing else.
#
# WHAT AN INSTANCE WITH NO m OF ITS OWN READS: translate() (src/token.c) falls back to
# the symbol's template, as the netlister does, so the text reads the default (`m=1`) and
# never `m=` with nothing after it. Fenced here for the npn, the pnp and a FET.
#
# BANDS. MS1-MS3 read the shipped symbol files; the population is every symbol under
# sky130A/xschem_libs/sky130_fd_pr, derived each run. MS4-MS8 load a scratch sheet and
# read what the editor expands and what an export paints. MS9-MS10 netlist a scratch
# copy of the bench test_bipolar with the library as shipped and with a copy whose npn
# has no multiplier text: the same bytes. MS11-MS13 measure the PLACE with the text boxes
# and need a display (without one they print skip: lines).
#
# No display is needed. From the repo ROOT:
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
check "MS3 the npn names its multiplier once, at the end of the model's line; the pnp once, on a line of its own" \
    [list [ms_shown [ms_slurp [ms_symfile npn_05v5]] m] [ms_shown [ms_slurp [ms_symfile pnp_05v5]] m]] {{{@model m=@m}} m=@m}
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
          [pcall xschem getprop instance Q3 cell::type] [pcall xschem getprop instance M4 cell::type]] {4 npn pnp nmos}
check "MS5 an npn with m=4 reads m=4 on the sheet, after its model" [ms_reads Q1 npn_05v5 m] {{npn_05v5_w1p00l2p00 m=4}}
check "MS6 an npn with no m of its own reads the symbol's default, m=1, and never a bare m=" \
    [ms_reads Q2 npn_05v5 m] {{npn_05v5_w1p00l2p00 m=1}}
check "MS6 ...the pnp just the same" [ms_reads Q3 pnp_05v5 m] {m=1}
check "MS6 ...and a FET with no mult and no nf of its own reads its defaults" \
    [list [ms_reads M4 nfet_01v8 mult] [ms_reads M4 nfet_01v8 nf]] {{{1 x 2 / 0.15}} nf=1}
set NM npn_05v5_w1p00l2p00
check "MS7 what an export of the sheet paints: one npn line with m=4, one with m=1, the pnp's m=1, no bare m=, and no model line left without its multiplier" \
    [ms_painted [file join $tmp t1.svg] [list "$NM m=4" "$NM m=1" m=1 "$NM m=" m= $NM]] {1 1 1 0 0 0}
## the user's next action: the multiplier is edited, and the sheet follows
pcall xschem setprop instance Q2 m 16
check "MS8 after m is set to 16 on the second npn it reads m=16, and the export paints it" \
    [list [ms_reads Q2 npn_05v5 m] [ms_painted [file join $tmp t2.svg] [list "$NM m=4" "$NM m=1" m=1 "$NM m=16"]]] \
    {{{npn_05v5_w1p00l2p00 m=16}} {1 0 1 1}}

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
    if {[regexp {^T \{(.*)\} (.*)$} $l -> body rest] && [ms_names $body m]} {
        incr dropped
        set body [string trim [regsub {\s*m=@m} $body {}]]
        if {$body eq {}} { continue }
        set l "T {$body} $rest"
    }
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
check "MS9 fixture: the bench copy loaded both ways; with the library as shipped the npn's line ends in m=1, with the multiplier taken off it is the model alone; the pnp shows m=1 both ways" \
    [list $dropped $shown_now $shown_plain] {1 {1 0 1} {0 1 1}}
check_true "MS9 the bench netlists to the same bytes with the multiplier text and without it (and the netlist holds the npn)" \
    [expr {$nl_now eq $nl_plain && [llength [ms_npn_lines $nl_now]] == 1}]
check "MS10 the npn's line carries the multiplier the sheet shows: m=1 on the bench as it is" \
    [ms_npn_lines $nl_now] {{sky130_fd_pr__npn_05v5_w1p00l2p00 m=1 mult=1}}
ms_defs [file join $tmp library.defs] $libdir
pcall xschem load $bench
set q [lindex [lmap i {Q1 Q2 Q3 Q4} {expr {[pcall xschem getprop instance $i cell::type] eq {npn} ? $i : [continue]}}] 0]
pcall xschem setprop instance $q m 4
check "MS10 ...and with m=4 typed on it (in memory, nothing saved) the sheet reads m=4 and the netlist line says 4" \
    [list [ms_reads $q npn_05v5 m] [ms_npn_lines [ms_netlist]]] {{{npn_05v5_w1p00l2p00 m=4}} {{sky130_fd_pr__npn_05v5_w1p00l2p00 m=4 mult=4}}}
check "MS10 ...the bench of the tree was read, never written: its copy is still the tree's bytes" \
    [expr {[ms_slurp $bench] eq [ms_slurp $bench_src]}] 1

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
proc ms_resolve {body mval} { return [string map [list @model npn_05v5_w1p00l2p00 @name Q1 @m $mval] $body] }
set MVALS {8 mult_total}
set ORIENT {{0 0} {0 1} {1 0} {1 1} {2 0} {2 1} {3 0} {3 1}}
if {![info exists ::has_x]} {
    puts "skip: MS11, MS12, MS13 -- the place is measured with the boxes of the texts, and without a display xschem has no text boxes (run this suite without --nogui)"
} else {
    set recs [ms_records] ; set mrec {} ; set others {}
    foreach rc $recs { if {[ms_names [lindex $rc 0] m]} { set mrec $rc } else { lappend others $rc } }
    lassign $mrec mbody mx my mrot mflip msz
    set mrest [string trim [regsub {\s*m=@m} $mbody {}]]
    ## the measuring sheet. Per value and orientation: a plain copy of the record as it
    ## reads, at the place and with the turn the instance draws it with. Once: the same
    ## string and the record without its multiplier, unturned, for their lengths; a plain
    ## copy of every other text of the symbol. Per orientation: a real label on the s pin
    ## turned with the npn, its text outward and inward. A ground symbol.
    set psch [file join $tmp lib t schematic place.sch]
    set fp [open $psch w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    set tix {} ; set n 0
    foreach v $MVALS {
        foreach o $ORIENT { lassign $o r f ; lassign [ms_rotp $r $f $mx $my] ax ay
            set rr [expr {($mrot + (($f && ($mrot & 1)) ? $r + 2 : $r)) & 3}] ; set ff [expr {$f ^ $mflip}]
            puts $fp "T {[ms_resolve $mbody $v]} $ax [expr {$ay + 3000}] $rr $ff $msz $msz {}"
            dict set tix line,$v,$r,$f $n ; dict set tix turn,$r,$f $rr ; incr n }
        puts $fp "T {[ms_resolve $mbody $v]} 0 5000 0 0 $msz $msz {}" ; dict set tix len,$v $n ; incr n
    }
    if {$mrest ne {}} { puts $fp "T {[ms_resolve $mrest 0]} 0 5000 0 0 $msz $msz {}" ; dict set tix rest $n ; incr n }
    set k 0
    foreach rc $others { lassign $rc body x y rot flip sz
        puts $fp "T {[ms_resolve $body 0]} $x [expr {$y + 3000}] $rot $flip $sz $sz {}" ; dict set tix other,$k $n ; incr n ; incr k }
    set k 0
    foreach o $ORIENT { lassign $o r f ; lassign [ms_rotp $r $f 20 0] px py
        puts $fp "C {devices/lab_pin} [expr {$px + $k*500}] [expr {$py + 2000}] $r [expr {$f ^ 1}] {name=lo$r$f lab=ABC}"
        puts $fp "C {devices/lab_pin} [expr {$px + $k*500}] [expr {$py + 2500}] $r $f {name=li$r$f lab=ABC}"
        set lofs($r,$f) [expr {$k*500}] ; incr k }
    puts $fp "C {devices/gnd} 0 4000 0 0 {name=ga lab=GND}"
    close $fp
    pcall xschem load $psch
    proc ms_tbox {i} { xschem unselect_all ; xschem select text $i fast ; set b [xschem get bbox_selected] ; xschem unselect_all ; return $b }
    proc ms_ibox {nm dx dy} { regexp {Instance: (\S+) (\S+) (\S+) (\S+)} [xschem instance_bbox $nm] -> a b c d ; return [ms_shift [list $a $b $c $d] $dx $dy] }
    ## the line's box and the multiplier's box as drawn, for one value and orientation
    proc ms_drawn {v r f} {
        global tix mrest
        set line [ms_shift [ms_tbox [dict get $tix line,$v,$r,$f]] 0 -3000]
        if {$mrest eq {}} { return [list $line $line] }
        set lb [ms_tbox [dict get $tix len,$v]] ; set rb [ms_tbox [dict get $tix rest]]
        set tail [expr {([lindex $lb 2] - [lindex $lb 0]) - ([lindex $rb 2] - [lindex $rb 0])}]
        lassign $line x1 y1 x2 y2
        if {[dict get $tix turn,$r,$f] & 1} { return [list $line [list $x1 $y1 $x2 [expr {min($y2, $y1 + $tail)}]]] }
        return [list $line [list [expr {max($x1, $x2 - $tail)}] $y1 $x2 $y2]]
    }
    ## what the line as drawn meets, as "thing (m=value)@rot,flip", at the zoom of the moment:
    ## a label on s turned with the npn (text outward, text inward), a wire leaving s straight
    ## out, the symbol's other texts; with $gnd, a ground on s more than 3 units inside the
    ## multiplier's box (the boxes of a text and of a symbol carry a white margin)
    proc ms_meets {orients gnd} {
        global tix MVALS others lofs
        set met {}
        foreach v $MVALS {
            foreach o $orients { lassign $o r f
                lassign [ms_drawn $v $r $f] line mult
                foreach {what nm dy} {{label on s, text outward} lo -2000 {label on s, text inward} li -2500} {
                    if {[ms_ovl $line [ms_ibox $nm$r$f [expr {-$lofs($r,$f)}] $dy]]} { lappend met "$what (m=$v)@$r,$f" } }
                lassign [ms_rotb $r $f {20 0 60 0}] a b c d
                if {[ms_ovl $line [list [expr {$a-0.01}] [expr {$b-0.01}] [expr {$c+0.01}] [expr {$d+0.01}]]]} { lappend met "wire from s straight out (m=$v)@$r,$f" }
                if {$r == 0 && $f == 0} { for {set k 0} {$k < [llength $others]} {incr k} {
                    if {[ms_ovl $line [ms_shift [ms_tbox [dict get $tix other,$k]] 0 -3000]]} { lappend met "own text [lindex $others $k 0] (m=$v)" } } }
                if {$gnd} { lassign [ms_rotp $r $f 20 0] px py
                    if {[ms_ovl $mult [ms_ibox ga $px [expr {$py - 4000}]] 3.0]} { lappend met "gnd on s (m=$v)@$r,$f" } }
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
    ## where the multiplier is drawn: far from the transistor unflipped, next to it flipped
    lassign [ms_drawn 8 0 0] l00 m00 ; lassign [ms_drawn 8 0 1] l01 m01
    check "MS11 fixture: the multiplier is the END of the line as it is read: unflipped the line starts at the transistor and the multiplier is its far end; flipped the line is right-aligned, the multiplier ends next to the transistor and the model name is outward of it" \
        [list [expr {abs([lindex $l00 0] - $mx) < 0.5}] [expr {abs([lindex $m00 2] - [lindex $l00 2]) < 0.01 && [lindex $m00 0] > [lindex $l00 0] + 40}] \
              [expr {abs([lindex $l01 2] + $mx) < 0.5}] [expr {abs([lindex $m01 2] + $mx) < 0.5 && [lindex $m01 0] > [lindex $l01 0] + 40}]] {1 1 1 1}
    check "MS11 unflipped and flipped (the two ways an npn is usually drawn), at the zoom a bench opens with: the line as drawn, with m=8 or a parameter name, meets no label on s with its text outward or inward, no wire leaving s straight out and no other text of the symbol; a ground on s does not reach into the multiplier" \
        [pcall ms_meets {{0 0} {0 1}} 1] {}
    check "MS12 ...nor, in the six other orientations, a label on s turned with the npn or a wire leaving s straight out" \
        [pcall ms_meets {{1 0} {1 1} {2 0} {2 1} {3 0} {3 1}} 0] {}
    set far {}
    foreach upp {0.5 0.25 2.0} { pcall ms_zoom $upp ; lappend far [pcall ms_meets {{0 0} {0 1}} 1] [pcall ms_meets {{1 0} {1 1} {2 0} {2 1} {3 0} {3 1}} 0] }
    check "MS13 ...nor closer in or further out, where the boxes are not the same" $far {{} {} {} {} {} {}}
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
