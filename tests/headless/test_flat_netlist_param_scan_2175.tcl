# Issue 2175: THE FLAT SPICE NETLIST OF A PARAMETER HANDED DOWN UNDER ITS OWN NAME ENDS.
#
# The flat netlist is the hierarchical one piped through src/flatten.awk (proc netlist,
# src/xschem.tcl). Its subst_param() puts the values of an instance's parameters into the
# expression fields of the devices inside (V=, I=, R=, C=, L=, VALUE=, VOL=, CUR=). It searched
# the text from its beginning again after every replacement, so a parameter whose value holds
# its own name (`VTH=VTH` with nothing above giving VTH a value, `W='W*2'`) was found in what had
# just been put in, for ever: the library example `sr_flop` froze the window at Netlist with
# `Flat netlist` on, and the netlist file was there and empty. Now each place is replaced once,
# scanning forward.
#
# An awk that spins is a blocking `exec`: the suite's own watchdog cannot end it. So EVERY run
# of the step here stands under `timeout`, and a run that is cut is the row's named outcome
# ("DOES NOT END"). xschem's own Netlist is asked only for a sheet whose text the step, run by
# hand under the limit, has already ended on.
#
# What the cure newly reaches (rulings12_F1 R1): an EXPRESSION of the parameter's own name
# (`W={W*2}`) ends too, and below the first level the flat netlist reads the names of such an
# expression at the top level, so it can simulate to another value than the hierarchical one. The
# step says so: a comment line ahead of the device's line and one sentence on its error output,
# which proc netlist hands to the designer (flat_netlist_say). A plain own name says nothing.
# And (R2) a subcircuit that places itself, which never ended and filled the disk, stops at a
# depth no design has, with a sentence. The run of such a deck here is cut at 2 s AND its output
# at 2 MB (`head -c`), so a broken limit cannot fill the scratch folder.
#
# Groups: A the decks (the tree's awk, and mawk where it is installed); R what the step says;
# P the product's own proc netlist on two of R's decks; D the designer's road on
# `xschem_library/examples/sr_flop.sch`; E every sheet of the library against a control copy of
# the step that holds the search from the beginning (no display only: the library's sheets are
# loaded one after another).
# Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_flat_netlist_param_scan_2175
source [file join [file dirname [info script]] scratch.tcl]

set no_recent_files 1
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }
proc ::bgerror {msg} { puts "BGERROR: $msg"; incr ::fail }

if {[catch {

set here [file dirname [file normalize [info script]]]
set repo [file dirname [file dirname $here]]
set tmp  [test_scratch flat2175]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]
set FLATTEN [file join $repo src flatten.awk]
set SPICE   [file join $repo src spice.awk]
set BRK     [file join $repo src break.awk]
## the limit of one run of the step, in seconds (a deck takes milliseconds)
set LIMIT 10
set have_timeout [expr {[auto_execok timeout] ne {}}]

proc f_slurp {p} { set f [open $p r] ; fconfigure $f -translation binary ; set d [read $f] ; close $f ; return $d }
proc f_put {name body} {
    global tmp
    set f [file join $tmp $name]
    set fp [open $f w] ; puts $fp $body ; close $fp
    return $f
}
## one bounded run: `cmd` is the words of an exec pipeline WITHOUT its redirections; every stage
## gets its own `timeout`. Answers {ended <text>}, {{DOES NOT END} {}} or {{RAISED <words>} {}}.
proc f_run {limit out args} {
    set words {} ; set stage [list timeout $limit]
    foreach w $args {
        if {$w eq "|"} { lappend words {*}$stage | ; set stage [list timeout $limit] } else { lappend stage $w }
    }
    lappend words {*}$stage
    file delete -force $out
    if {[catch {exec {*}$words > $out 2>@1} err]} {
        if {[lindex $::errorCode 0] eq "CHILDSTATUS" && [lindex $::errorCode 2] in {124 137}} {
            return [list {DOES NOT END} {}]
        }
        return [list "RAISED [string range $err 0 120]" {}]
    }
    return [list ended [f_slurp $out]]
}
## the line of a flat netlist that starts with `word`
proc f_line {nl word} {
    foreach l [split $nl \n] {
        if {[string equal -nocase [lindex [split [string trim $l]] 0] $word]} { return [string trim $l] }
    }
    return {}
}

if {!$have_timeout} {
    puts "skip: F2175 every row (no `timeout` program on this machine: the step is never run without a limit)"
} else {

# ---------------------------------------------------------------------------
# A: the decks. One subcircuit `sub` with a source whose expression names the parameter.
# ---------------------------------------------------------------------------
proc f_deck {name xparams expr} {
    return [f_put $name "**.subckt top\nx1 a b sub $xparams\n**.ends\n.subckt sub p n W=1 VTH=1\nB1 p n V=$expr\n.ends\n.end"]
}
set d_own   [f_deck own.txt   {VTH=VTH}  {'VTH-0.1'}]
set d_grow  [f_deck grow.txt  {W='W*2'}  {'W*3'}]
set d_plain [f_deck plain.txt {W=2}      {'W*W+WW+W1+_W+(W)'}]
set d_two   [f_deck two.txt   {W=2 VTH=W} {'VTH*W'}]
set awks [list awk]
if {[auto_execok mawk] ne {}} { lappend awks mawk } else { puts "skip: F2175-A*m the decks under mawk (mawk is not installed here)" }
foreach a $awks {
    set t [expr {$a eq "awk" ? "" : "m"}]
    lassign [f_run $LIMIT [file join $tmp own.$a.out] $a -f $FLATTEN $d_own] how nl
    check "F2175-A1$t ($a) a parameter handed down under its own name (`VTH=VTH`): the step ends within $LIMIT s, and the source keeps the name for the level above to give" \
        [list $how [f_line $nl B1_X1]] [list ended "B1_X1 A B V='VTH-0.1'"]
    lassign [f_run $LIMIT [file join $tmp grow.$a.out] $a -f $FLATTEN $d_grow] how nl
    check "F2175-A2$t ($a) a parameter set to twice itself (`W='W*2'`): the step ends and puts the text in once (the line as it is written, not a line a simulator takes: rows R say what the netlist says of it)" \
        [list $how [f_line $nl B1_X1]] [list ended "B1_X1 A B V=''W*2'*3'"]
    lassign [f_run $LIMIT [file join $tmp plain.$a.out] $a -f $FLATTEN $d_plain] how nl
    check "F2175-A3$t ($a) a plain value (`W=2`): every place of the name takes it, two places with one character between them too; a longer word that holds the name is left" \
        [list $how [f_line $nl B1_X1]] [list ended "B1_X1 A B V='2*2+WW+W1+_W+(2)'"]
    lassign [f_run $LIMIT [file join $tmp two.$a.out] $a -f $FLATTEN $d_two] how nl
    check "F2175-A4$t ($a) two parameters, one given the other's name (`W=2 VTH=W`): the step ends and no place keeps `VTH`" \
        [list $how [regexp {VTH} [f_line $nl B1_X1]]] [list ended 0]
}

# ---------------------------------------------------------------------------
# R: what the step says. Three decks hand a parameter down as an expression of its own name
# (in braces at two levels, in braces at the middle level, in quotes), one as the plain name;
# two decks place a subcircuit inside itself, once and twice.
# ---------------------------------------------------------------------------
## what a run of the step says: {<comment lines of the step> <lines on its error output>
## <the line right ahead of the line of `inst`> <1: the error output's first line is that comment>}
proc f_said {nl inst} {
    set out {} ; set errs {}
    foreach l [split $nl \n] { if {[string match {flat netlist: *} $l]} { lappend errs $l } else { lappend out $l } }
    set nc 0 ; set ahead {} ; set prev {}
    foreach l $out {
        if {[string first {** flat netlist: } $l] == 0} { incr nc }
        if {[string equal -nocase [lindex [split [string trim $l]] 0] $inst]} { set ahead $prev }
        set prev $l
    }
    return [list $nc [llength $errs] $ahead [expr {[llength $errs] > 0 && "** [lindex $errs 0]" eq $ahead}]]
}
## one run of the step on a deck that can grow without end: cut at 2 s, its output at 2 MB,
## under a memory ceiling. Answers {ended|{DOES NOT END}|{GREW PAST 2 MB} <output> <error output>}.
proc f_run_small {a deck out} {
    global FLATTEN
    file delete -force $out $out.err
    set t0 [clock milliseconds]
    catch {exec sh -c "ulimit -v 4194304; timeout 2 $a -f '$FLATTEN' '$deck' 2> '$out.err' | head -c 2000000 > '$out'"}
    set ms [expr {[clock milliseconds] - $t0}]
    set sz [expr {[file exists $out] ? [file size $out] : -1}]
    set how ended
    if {$sz >= 2000000} { set how {GREW PAST 2 MB} } elseif {$ms >= 1900} { set how {DOES NOT END} }
    return [list $how [expr {$sz >= 0 ? [f_slurp $out] : {}}] [expr {[file exists $out.err] ? [f_slurp $out.err] : {}}]]
}
set SAYS {** flat netlist: instance R1_X1_X2: parameter W is handed down as an expression of its own name. Below the first level a flat netlist reads the names of such an expression at the top level, so the value can differ from the hierarchical netlist: make the hierarchical netlist, or hand the parameter down as a plain name or a number.}
set d_e03  [f_put e03.txt  "**.subckt e03\nI1 0 N 1m\nx1 N 0 mid W={W*2}\n.param W=1k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W={W*2}\n.ends\n.subckt leaf A B W=3k\nR1 A B R={W}\n.ends\n.end"]
set d_e14  [f_put e14.txt  "**.subckt e14\nI1 0 N 1m\nx1 N 0 mid W=1k\n.param W=5k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W={W*2}\n.ends\n.subckt leaf A B W=3k\nR1 A B R={W}\n.ends\n.end"]
set d_quo  [f_put quo.txt  "**.subckt quo\nI1 0 N 1m\nx1 N 0 mid W=1k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W='W*2'\n.ends\n.subckt leaf A B W=3k\nR1 A B R='W'\n.ends\n.end"]
set d_pln  [f_put pln.txt  "**.subckt pln\nI1 0 N 1m\nx1 N 0 mid W=W\n.param W=2k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W=W\n.ends\n.subckt leaf A B W=3k\nR1 A B R='W'\n.ends\n.end"]
set d_self [f_put self.txt "**.subckt self\nI1 0 N 1m\nx1 N 0 loop W=1k\n**.ends\n.subckt loop A B W=3k\nR1 A B R='W'\nx1 A B loop W=W\n.ends\n.end"]
set d_two2 [f_put self2.txt "**.subckt self2\nI1 0 N 1m\nx1 N 0 loop W=1k\n**.ends\n.subckt loop A B W=3k\nR1 A B R='W'\nx1 A B loop W=W\nx2 A B loop W=W\n.ends\n.end"]
set self_ended 1
foreach a $awks {
    set t [expr {$a eq "awk" ? "" : "m"}]
    foreach {row deck what line} [list \
        R1 $d_e03 "`W={W*2}` at two levels"                  {R1_X1_X2 N 0 R={{W*2}}} \
        R2 $d_e14 "`W={W*2}` at the middle level only"       {R1_X1_X2 N 0 R={{W*2}}} \
        R3 $d_quo "`W='W*2'` in quotes at the middle level"  {R1_X1_X2 N 0 R=''W*2''}] {
        lassign [f_run $LIMIT [file join $tmp r.$a.out] $a -f $FLATTEN $deck] how nl
        check "F2175-$row$t ($a) $what: the step ends; ONE comment line stands right ahead of the device's line and names the instance and the parameter; the error output has that sentence once; the device's line is as it was written" \
            [list $how [f_said $nl R1_X1_X2] [f_line $nl R1_X1_X2]] [list ended [list 1 1 $SAYS 1] $line]
    }
    lassign [f_run $LIMIT [file join $tmp r.$a.out] $a -f $FLATTEN $d_pln] how nl
    check "F2175-R4$t ($a) the plain own name at two levels (`W=W`, the card's case): no comment line, nothing on the error output, and the device takes the name for the top level to give" \
        [list $how [lrange [f_said $nl R1_X1_X2] 0 1] [f_line $nl R1_X1_X2]] [list ended {0 0} {R1_X1_X2 N 0 R='W'}]
    lassign [f_run_small $a $d_self [file join $tmp self.$a.out]] how nl er
    if {$how ne "ended"} { set self_ended 0 }
    check "F2175-R5$t ($a) a subcircuit that places itself: the step ends within 2 s with less than 2 MB; ONE instance is left as it is with one comment line that names it, and the error output has that sentence once" \
        [list $how [regexp -all -line {^X} $nl] [regexp -all -line {^\*\* flat netlist: instance (X1_)+X1 of LOOP is not expanded: it stands [0-9]+ levels down, deeper than any design} $nl] \
              [regexp -all -line {^flat netlist: instance (X1_)+X1 of LOOP is not expanded: .* This flat netlist is NOT complete: make the hierarchical netlist, or take the subcircuit out of itself\.$} $er] [llength [split [string trim $er] \n]]] \
        {ended 1 1 1 1}
    lassign [f_run_small $a $d_two2 [file join $tmp self2.$a.out]] how nl er
    if {$how ne "ended"} { set self_ended 0 }
    check "F2175-R6$t ($a) a subcircuit that places itself TWICE: the step ends too (after the limit was reached no instance is expanded any more), every instance left has its comment line, the error output has ONE line" \
        [list $how [expr {[regexp -all -line {^X} $nl] > 1}] [expr {[regexp -all -line {^X} $nl] == [regexp -all -line {^\*\* flat netlist: instance \S+ of LOOP is not expanded: } $nl]}] [llength [split [string trim $er] \n]]] \
        {ended 1 1 1}
}
set md [expr {[regexp -line {^\s*flat_maxdepth = ([0-9]+)\s*$} [f_slurp $FLATTEN] -> md] ? $md : -1}]
set mh [expr {[regexp -line {^#define CADMAXHIER ([0-9]+)} [f_slurp [file join $repo src xschem.h]] -> mh] ? $mh : -1}]
check "F2175-R7 the depth at which the step stops is several times the depth xschem itself goes down (CADMAXHIER of src/xschem.h): no design reaches it" \
    [expr {$mh > 0 && $md >= 4 * $mh}] 1

# ---------------------------------------------------------------------------
# D: the designer's road. Open the library's `sr_flop`, `Flat netlist` on, Netlist.
# The text xschem hands to the step is kept by a wrapper around proc netlist; the step is first
# run on it by hand under the limit, and xschem's own Netlist follows only where that ended.
# ---------------------------------------------------------------------------
rename netlist f2175_netlist_orig
set ::f2175_keep {} ; set ::f2175_run 1
proc netlist {source_file show netlist_file} {
    if {$::f2175_keep ne {}} { catch {file copy -force $source_file $::f2175_keep} }
    if {!$::f2175_run} { return {} }
    return [f2175_netlist_orig $source_file $show $netlist_file]
}
set nld [file join $tmp nl] ; file mkdir $nld
set flat0 $::flat_netlist
set srflop [file join $repo xschem_library examples sr_flop.sch]
set ::netlist_dir $nld
pcall xschem load $srflop
pcall xschem set netlist_type spice
set ::flat_netlist 1
set ::f2175_keep [file join $tmp sr_flop.src] ; set ::f2175_run 0
pcall xschem set netlist_name none.spice
pcall xschem netlist
set ::f2175_keep {} ; set ::f2175_run 1
check "F2175-D0 held: the text xschem hands to the flatten step for `sr_flop` was kept, and it places `flop` with `VTH=VTH`" \
    [list [file exists [file join $tmp sr_flop.src]] [expr {[file exists [file join $tmp sr_flop.src]] && [regexp -nocase -line {^x\S+ .* flop .*VTH=VTH} [f_slurp [file join $tmp sr_flop.src]]]}]] {1 1}
lassign [f_run $LIMIT [file join $tmp sr_flop.byhand] awk -f $SPICE -- [file join $tmp sr_flop.src] | awk -f $FLATTEN | awk -f $BRK] how byhand
check "F2175-D1 the three steps of the flat netlist run by hand on that text: they end within $LIMIT s, the last line is `.end`, and the source inside `flop` keeps the name `VTH`" \
    [list $how [lindex [split [string trim $byhand] \n] end] [regexp -all -line {^B5_X1 X1_NET1 VSS V=PWL\(V\(R,VSS\), 'VTH-0.1' VHI 'VTH\+0.1' 0 \)\s*$} $byhand]] {ended .end 1}
if {$how eq "ended"} {
    pcall xschem set netlist_name sr_flop_1.spice
    set r1 [pcall xschem netlist]
    set f1 [file join $nld sr_flop_1.spice]
    set nl1 [expr {[file exists $f1] ? [f_slurp $f1] : "NO NETLIST"}]
    check "F2175-D2 Netlist with `Flat netlist` on: xschem comes back and the file holds what the three steps give, byte for byte" \
        [list [expr {$nl1 eq $byhand}] [expr {[string length $nl1] > 0}]] {1 1}
    pcall xschem set netlist_name sr_flop_2.spice
    pcall xschem netlist
    set f2 [file join $nld sr_flop_2.spice]
    check "F2175-D3 the second flat netlist is the first, byte for byte" \
        [expr {[file exists $f2] && [f_slurp $f2] eq $nl1}] 1
    set ::flat_netlist 0
    pcall xschem set netlist_name sr_flop_h.spice
    pcall xschem netlist
    set fh [file join $nld sr_flop_h.spice]
    set nlh [expr {[file exists $fh] ? [f_slurp $fh] : "NO NETLIST"}]
    check "F2175-D4 with `Flat netlist` off again the netlist is the hierarchical one: it has the definition of `flop` and its instances pass `VTH=VTH`" \
        [list [regexp -all -nocase -line {^\.subckt flop\M} $nlh] [expr {[regexp -all -nocase -line {^x\S+ .* flop .*VTH=VTH} $nlh] > 0}]] {1 1}
} else {
    check "F2175-D2 Netlist with `Flat netlist` on (NOT ASKED of xschem: the step run by hand did not end, and xschem's own run of it has no limit)" $how ended
}

# ---------------------------------------------------------------------------
# P: the product's own proc netlist (what the menu's Netlist calls) on decks of group R: the
# sentence of the step is no failure, it is handed to the designer and kept in flat_netlist_said.
# ---------------------------------------------------------------------------
set ::flat_netlist 1
pcall xschem set netlist_type spice
unset -nocomplain ::flat_netlist_said
set r [pcall netlist $d_e03 noshow p_e03.spice]
set pf [file join $nld p_e03.spice]
set pnl [expr {[file exists $pf] ? [f_slurp $pf] : "NO NETLIST"}]
check "F2175-P1 proc netlist with `Flat netlist` on, a parameter handed down as an expression of its own name: it comes back without an error, the file has the comment line ahead of the device's line, and the sentence is kept for the designer" \
    [list [string match ERR:* $r] [regexp -all -line {^\*\* flat netlist: instance R1_X1_X2: parameter W is handed down as an expression of its own name\.} $pnl] \
          [f_line $pnl R1_X1_X2] [expr {[info exists ::flat_netlist_said] ? "** $::flat_netlist_said" eq $SAYS : "NOT SAID"}]] \
    [list 0 1 {R1_X1_X2 N 0 R={{W*2}}} 1]
if {$self_ended} {
    unset -nocomplain ::flat_netlist_said
    set r [pcall netlist $d_self noshow p_self.spice]
    set pf [file join $nld p_self.spice]
    check "F2175-P2 proc netlist on a subcircuit that places itself: it comes back without an error, the file is small, and the sentence is kept for the designer" \
        [list [string match ERR:* $r] [expr {[file exists $pf] && [file size $pf] < 2000000}] \
              [expr {[info exists ::flat_netlist_said] ? [regexp {^flat netlist: instance \S+ of LOOP is not expanded: .*NOT complete} $::flat_netlist_said] : "NOT SAID"}]] \
        {0 1 1}
} else {
    check "F2175-P2 proc netlist on a subcircuit that places itself (NOT ASKED of xschem: the step run by hand did not end small, and xschem's own run of it has no limit)" $self_ended 1
}
unset -nocomplain ::flat_netlist_said
set r [pcall netlist [file join $tmp no_such_source.txt] noshow p_none.spice]
check "F2175-P3 held: a step that fails (no source text) raises as before, and nothing is said in its place" \
    [list [string match ERR:* $r] [info exists ::flat_netlist_said]] {1 0}
set ::flat_netlist $flat0

# ---------------------------------------------------------------------------
# E: every sheet of the library. A control copy of the step holds the search from the beginning
# (the code before issue 2175); where the control ends, the tree's step gives the same text.
# ---------------------------------------------------------------------------
if {$have_x} {
    puts "skip: F2175-E1 E2 E3 E4 every sheet of the library against the control copy (this arm has a display: the library's sheets are loaded one after another only without one)"
} else {
    set OLDF "function subst_param(s, pa,     p, i, ss)\n{\n  for(p in pa) {\n    while(1) {\n      i = match(s, \"\[^a-zA-Z0-9_\]\" p \"\[^=a-zA-Z0-9_\]\")\n      ss = \"\"\n      if(i) {\n        ss = ss substr(s, 1, RSTART)\n        ss = ss pa\[p\]\n        ss = ss substr(s, RSTART + RLENGTH - 1)\n        s = ss\n      }\n      if(!i) {\n        break\n      }\n    }\n  }\n  return s\n}\n\n"
    set txt [f_slurp $FLATTEN]
    set i0 [string first "function subst_param(" $txt]
    set i1 [expr {$i0 < 0 ? -1 : [string first "\nfunction " $txt [expr {$i0 + 1}]]}]
    set made 0
    if {$i0 >= 0 && $i1 > $i0} {
        set CONTROL [f_put flatten_control.awk "[string range $txt 0 [expr {$i0 - 1}]]$OLDF[string range $txt [expr {$i1 + 1}] end]"]
        set made 1
    }
    check "F2175-E0 held: the control copy of the step was made (the tree's file with subst_param() as it was)" $made 1
    if {$made} {
        lassign [f_run 5 [file join $tmp own.control.out] awk -f $CONTROL $d_own] how nl
        check "F2175-E1 the control is the old search: on the deck with `VTH=VTH` it does not end (cut at 5 s)" $how {DOES NOT END}
        set sheets {}
        foreach f [lsort [glob -nocomplain -directory [file join $repo xschem_library] -types f *.sch */*.sch */*/*.sch */*/*/*.sch]] { lappend sheets $f }
        set n 0 ; set same 0 ; set differ {} ; set stands {} ; set cstands {} ; set nosrc {} ; set says {}
        set ::flat_netlist 1 ; set ::f2175_run 0
        foreach s $sheets {
            incr n
            set src [file join $tmp lib.src] ; file delete -force $src
            set ::f2175_keep $src
            pcall xschem load -nodraw $s
            pcall xschem set netlist_type spice
            pcall xschem set netlist_name none.spice
            pcall xschem netlist
            set ::f2175_keep {}
            set rel [string range $s [expr {[string length $repo] + 1}] end]
            if {![file exists $src]} { lappend nosrc $rel ; continue }
            lassign [f_run 60 [file join $tmp lib.mid] awk -f $SPICE -- $src] how mid
            if {$how ne "ended"} { lappend stands "$rel (spice.awk: $how)" ; continue }
            lassign [f_run 60 [file join $tmp lib.new] awk -f $FLATTEN [file join $tmp lib.mid]] how new
            if {$how ne "ended"} { lappend stands "$rel ($how)" ; continue }
            if {[regexp -line {^(\*\* )?flat netlist: } $new]} { lappend says $rel }
            lassign [f_run 5 [file join $tmp lib.old] awk -f $CONTROL [file join $tmp lib.mid]] how old
            if {$how ne "ended"} { lappend cstands $rel ; continue }
            if {$new eq $old} { incr same } else { lappend differ $rel }
        }
        set ::f2175_run 1 ; set ::flat_netlist $flat0
        puts "note: F2175-E the library's sheets: $n; the same text from both: $same; the control did not end within 5 s on: $cstands"
        check "F2175-E2 every sheet of the library (more than a hundred are found): the tree's flatten step ends on each, and each handed its text to the step" \
            [list [expr {$n > 100}] $stands $nosrc] {1 {} {}}
        check "F2175-E3 where the control ends, the tree's step writes the same text, byte for byte; and the control stands on `sr_flop`" \
            [list $differ [expr {[lsearch -exact $cstands xschem_library/examples/sr_flop.sch] >= 0}]] {{} 1}
        check "F2175-E4 no sheet of the library has a sentence of the step in its flat netlist: none hands a parameter down as an expression of its own name, none is as deep as the limit" \
            $says {}
    }
}
rename netlist {} ; rename f2175_netlist_orig netlist

}

} err]} {
    puts "FATAL: $err\n$::errorInfo"
    incr fail
}
if {$fail} {
    puts "RESULT: $fail FAILED, $npass passed"
} else {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
}
flush stdout
exit [expr {$fail ? 1 : 0}]
