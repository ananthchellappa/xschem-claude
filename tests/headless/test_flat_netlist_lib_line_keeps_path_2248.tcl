# Issue 2248: IN A FLAT NETLIST A LINE THAT NAMES A FILE KEEPS ITS PATH AS IT WAS WRITTEN, ALSO
# WHERE THE LINE BEGINS WITH A BLANK OR A TAB, AND IN THE SHORT FORM `.inc`.
#
# The flat netlist is the hierarchical one piped through src/flatten.awk (proc netlist,
# src/xschem.tcl). The step puts every line outside a control block in capitals, but for a line
# that names a file: a path in capitals is another file. Its test for such a line looked at the
# first character of the line only, and knew `.include` and `.lib`: a `.lib` or `.include` line
# written with a blank or a tab ahead of it (a line of a code block typed with an indent), and
# every `.inc` line, got its path in capitals, and the simulator did not find the file. The
# hierarchical netlist of the same sheet was right.
#
# Every run of the step here stands under `timeout` (a blocking `exec` is beyond the suite's own
# watchdog), and a run that is cut is the row's named outcome.
#
# Groups: K the step alone on decks (the tree's awk, and mawk where it is installed); S a
# simulator reads the file the flat netlist names (skipped where no ngspice is found); P the
# product's own proc netlist; N the product's own road on a sheet made in the scratch folder
# (nothing of the tree is saved), flat and hierarchical.
# Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_flat_netlist_lib_line_keeps_path_2248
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
set tmp  [test_scratch flat2248]
set FLATTEN [file join $repo src flatten.awk]
set SPICE   [file join $repo src spice.awk]
set BRK     [file join $repo src break.awk]
## the limit of one run of the step, in seconds (a deck takes milliseconds)
set LIMIT 10
set have_timeout [expr {[auto_execok timeout] ne {}}]

proc k_slurp {p} { set f [open $p r] ; fconfigure $f -translation binary ; set d [read $f] ; close $f ; return $d }
proc k_put {name body} {
    global tmp
    set f [file join $tmp $name]
    set fp [open $f w] ; puts $fp $body ; close $fp
    return $f
}
## one bounded run: `args` is the words of an exec pipeline WITHOUT its redirections; every stage
## gets its own `timeout`. Answers {ended <text>}, {{DOES NOT END} {}} or {{RAISED <words>} {}}.
proc k_run {limit out args} {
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
    return [list ended [k_slurp $out]]
}
## the lines of a netlist that hold `word` in any case, whole, as they stand (blanks at the end off)
proc k_lines {nl word} {
    set r {}
    foreach l [split $nl \n] { if {[string first [string tolower $word] [string tolower $l]] >= 0} { lappend r [string trimright $l] } }
    return $r
}

if {!$have_timeout} {
    puts "skip: A2248 every row (no `timeout` program on this machine: the step is never run without a limit)"
} else {

set awks [list awk]
if {[auto_execok mawk] ne {}} { lappend awks mawk } else { puts "skip: A2248-K*m the rows under mawk (no mawk on this machine)" }

## the files the lines name: a folder with capitals in its name, in the scratch folder
set mdir [file join $tmp Models] ; file mkdir $mdir
set LIB [file join $mdir Corner.lib] ; set INC [file join $mdir Inc.spice]
set fp [open $LIB w] ; puts $fp ".lib tt\n.param RV=2k\n.endl" ; close $fp
set fp [open $INC w] ; puts $fp ".param RV=2k" ; close $fp
check "A2248-K0 held: the path the rows use changes when it is put in capitals (it holds small letters)" \
    [expr {[string toupper $LIB] ne $LIB && [string toupper $INC] ne $INC}] 1

# ---------------------------------------------------------------------------
# K: the step alone. One deck for each way the line is written; the flat netlist has the line as
# it was written, byte for byte, once; the lines around it are in capitals as always.
# ---------------------------------------------------------------------------
set TAB "\t"
foreach a $awks {
    set t [expr {$a eq "awk" ? "" : "m"}]
    foreach {row what text} [list \
        K1 "HELD: `.lib` at the first character of the line"          ".lib $LIB tt" \
        K2 "`.lib` with ONE BLANK ahead of it"                         " .lib $LIB tt" \
        K3 "`.lib` with three blanks ahead of it"                      "   .lib $LIB tt" \
        K4 "`.lib` with a TAB ahead of it"                             "$TAB.lib $LIB tt" \
        K5 "HELD: `.include` at the first character of the line"      ".include $INC" \
        K6 "`.include` with one blank ahead of it"                     " .include $INC" \
        K7 "`.include` with a tab ahead of it"                         "$TAB.include $INC" \
        K8 "the short form `.inc` at the first character of the line"  ".inc $INC" \
        K9 "the short form `.inc` with one blank ahead of it"          " .inc $INC" \
        K10 "the card's word in capitals with a blank ahead (` .INCLUDE`): the path stays as written" " .INCLUDE $INC" \
        K11 "the card's word in mixed case with a tab and a blank ahead (`.Lib`)" "$TAB .Lib $LIB tt" \
        K15 "the short form `.incl` at the first character of the line" ".incl $INC" \
        K16 "the short form `.inclu` with one blank ahead of it"        " .inclu $INC" \
        K17 "the short form `.includ` with a tab ahead of it"           "$TAB.includ $INC" \
        K18 "the short form `.incl` in capitals with a blank ahead (` .INCL`): the path stays as written" " .INCL $INC" \
        K19 "ANOTHER FIRST WORD THAT BEGINS `.inc` (`.incx`: both simulators read it as an include line)" ".incx $INC" \
        K20 "another first word that begins `.inc`, with a tab ahead (`.inc2`)" "$TAB.inc2 $INC" \
        K21 "another first word that begins `.inc`, with a blank ahead (`.incfile`)" " .incfile $INC" \
        K22 "HELD: `.includes` with a blank ahead (taken by its beginning before too)" " .includes $INC" \
        K23 "HELD: a first word that begins `.lib` (`.library`, with a blank ahead)" " .library $LIB tt"] {
        set d [k_put k.txt "**.subckt kk\nr1 n 0 {RV}\ni1 0 n 1m\n$text\n**.ends\n.end"]
        lassign [k_run $LIMIT [file join $tmp k.$a.out] $a -f $FLATTEN $d] how nl
        check "A2248-$row$t ($a) $what: the flat netlist has the line as it was written, path and all, once; the device lines around it are in capitals" \
            [list $how [k_lines $nl Models] [k_lines $nl "r1 "] [k_lines $nl "i1 "]] [list ended [list $text] {{R1 N 0 {RV}}} {{I1 0 N 1M}}]
    }
    # controls: what is NOT such a line is put in capitals as always, with a blank ahead of it too
    set d [k_put kc.txt "**.subckt kc\n r1 n 0 {rv}\n .param rv=2k\n.in x/Models/y.inc\n .ic v(n)=1\n.li x/Models/z.lib tt\n$TAB.option temp=27\n**.ends\n.end"]
    lassign [k_run $LIMIT [file join $tmp kc.$a.out] $a -f $FLATTEN $d] how nl
    check "A2248-K12$t ($a) HELD, the other lines: a device line and a `.param` line with a blank ahead of them, a line whose first word is SHORTER than `.inc` or `.lib` (`.in`, `.ic`, `.li`: no simulator reads a file by them), an `.option` line with a tab ahead: all in capitals as always" \
        [list $how [k_lines $nl "r1 "] [k_lines $nl ".param"] [k_lines $nl "y.inc"] [k_lines $nl ".ic "] [k_lines $nl "z.lib"] [k_lines $nl ".option"]] \
        [list ended {{R1 N 0 {RV}}} {{ .PARAM RV=2K}} {{.IN X/MODELS/Y.INC}} {{ .IC V(N)=1}} {{.LI X/MODELS/Z.LIB TT}} [list "$TAB.OPTION TEMP=27"]]
    # inside a block that is placed twice: each place has the line, with its path; and the words of
    # the path are no names for the sentence of issue 2247 (the folder is named like the parameter)
    set wdir [file join $tmp W] ; file mkdir $wdir
    set winc [file join $wdir all.inc]
    set d [k_put kb.txt "**.subckt kb\ni1 0 n 1m\nx1 n m blk W=3k\nx2 m 0 blk W=5k\n.param W=1k\n**.ends\n.subckt blk A B W=1k\nr1 A B {W}\n .include $winc\n.ends\n.end"]
    file delete -force [file join $tmp kb.$a.out] [file join $tmp kb.$a.err]
    set how ended
    if {[catch {exec timeout $LIMIT $a -f $FLATTEN $d > [file join $tmp kb.$a.out] 2> [file join $tmp kb.$a.err]} err]} { set how "RAISED [string range $err 0 80]" }
    set nl [expr {$how eq "ended" ? [k_slurp [file join $tmp kb.$a.out]] : {}}]
    set er [expr {$how eq "ended" ? [k_slurp [file join $tmp kb.$a.err]] : {}}]
    check "A2248-K13$t ($a) INSIDE A BLOCK placed twice, `.include` with a blank ahead, its path through a folder named like the block's parameter (`W`): each place has the line as it was written, the resistors have their values, and nothing is said (no comment line of the step, nothing on the error output)" \
        [list $how [k_lines $nl all.inc] [k_lines $nl "r1_"] [regexp -all -line {^\*\* flat netlist: } $nl] [string trim $er]] \
        [list ended [list " .include $winc" " .include $winc"] {{R1_X1 N M 3K} {R1_X2 M 0 5K}} 0 {}]
    # the same for every other first word that begins `.inc` or `.lib`: the words of its path are no
    # names for the sentence of issue 2247, neither for a parameter of the block (K24) nor for a
    # `.param` name that two blocks set (K25: the folder is named like it, and no other line reads it)
    set ddir [file join $tmp DL] ; file mkdir $ddir
    set got {} ; set got2 {}
    foreach w {.incx .inc2 .libx} {
        set d [k_put kw.txt "**.subckt kw\ni1 0 n 1m\nx1 n m blk W=3k\nx2 m 0 blk W=5k\n.param W=1k\n**.ends\n.subckt blk A B W=1k\nr1 A B {W}\n $w $winc\n.ends\n.end"]
        file delete -force [file join $tmp kw.$a.out] [file join $tmp kw.$a.err]
        set how ended
        if {[catch {exec timeout $LIMIT $a -f $FLATTEN $d > [file join $tmp kw.$a.out] 2> [file join $tmp kw.$a.err]} err]} { set how "RAISED [string range $err 0 80]" }
        set nl [expr {$how eq "ended" ? [k_slurp [file join $tmp kw.$a.out]] : {}}]
        set er [expr {$how eq "ended" ? [k_slurp [file join $tmp kw.$a.err]] : {}}]
        lappend got [list $how [expr {[k_lines $nl all.inc] eq [list " $w $winc" " $w $winc"]}] [regexp -all -line {^\*\* flat netlist: } $nl] [string trim $er]]
        set d [k_put kt.txt "**.subckt kt\ni1 0 n 1m\nx1 n m blka\nx2 m 0 blkb\n**.ends\n.subckt blka A B\n.param DL=5k\nr1 A B 3k\n $w [file join $ddir all.inc]\n.ends\n.subckt blkb A B\n.param DL=2k\nr1 A B 4k\n.ends\n.end"]
        file delete -force [file join $tmp kt.$a.out] [file join $tmp kt.$a.err]
        set how ended
        if {[catch {exec timeout $LIMIT $a -f $FLATTEN $d > [file join $tmp kt.$a.out] 2> [file join $tmp kt.$a.err]} err]} { set how "RAISED [string range $err 0 80]" }
        set nl [expr {$how eq "ended" ? [k_slurp [file join $tmp kt.$a.out]] : {}}]
        set er [expr {$how eq "ended" ? [k_slurp [file join $tmp kt.$a.err]] : {}}]
        lappend got2 [list $how [k_lines $nl all.inc] [regexp -all -line {^\*\* flat netlist: } $nl] [string trim $er]]
    }
    check "A2248-K24$t ($a) INSIDE A BLOCK placed twice, another first word that begins `.inc` or `.lib` (`.incx`, `.inc2`, `.libx`) with a blank ahead, its path through a folder named like the block's parameter (`W`): each place has the line as it was written and nothing is said" \
        $got [lrepeat 3 {ended 1 0 {}}]
    check "A2248-K25$t ($a) A `.param` NAME THAT TWO BLOCKS SET (`DL`) and a line with such a first word whose path goes through a folder of that name: the line is as it was written, and the path is no reader of the name (no comment line, nothing on the error output)" \
        $got2 [list [list ended [list " .incx [file join $ddir all.inc]"] 0 {}] [list ended [list " .inc2 [file join $ddir all.inc]"] 0 {}] [list ended [list " .libx [file join $ddir all.inc]"] 0 {}]]
    # all three steps of the flat netlist, as proc netlist pipes them: the line is whole (the line
    # breaker does not fold a line that names a file) and as written
    set long [file join $tmp Models [string repeat Deep_Folder_ 12] Corner.lib]
    set d [k_put k3.txt "**.subckt k3\nr1 n 0 {RV}\ni1 0 n 1m\n**** begin user architecture code\n\n .lib $long tt\n\n**** end user architecture code\n**.ends\n.end"]
    lassign [k_run $LIMIT [file join $tmp k3.$a.out] $a -f $SPICE -- $d | $a -f $FLATTEN | $a -f $BRK] how nl
    check "A2248-K14$t ($a) THE THREE STEPS of the flat netlist on a `.lib` line with a blank ahead and a path longer than the line breaker's limit: the line comes out whole and as written" \
        [list $how [expr {[string length " .lib $long tt"] > 130}] [k_lines $nl Deep_Folder] [lindex [split [string trim $nl] \n] end]] [list ended 1 [list " .lib $long tt"] .end]
}

# ---------------------------------------------------------------------------
# S: the simulator reads the file. The flat netlist of a deck whose `.lib` line has a blank ahead:
# the resistor takes its value from that file (2k, with 1 mA: 2 V on the node).
# ---------------------------------------------------------------------------
set NG [lindex [auto_execok ngspice] 0]
if {$NG eq {}} {
    puts "skip: A2248-S1 S2 a simulator reads the file the flat netlist names (no ngspice on this machine's PATH)"
} else {
    set d [k_put s1.txt "**.subckt s1\nr1 n 0 {RV}\ni1 0 n 1m\n .lib $LIB tt\n**.ends\n.end"]
    lassign [k_run $LIMIT [file join $tmp s1.flat] awk -f $FLATTEN $d | awk -f $BRK] how nl
    set cir [k_put s1.cir "[regsub -line {^\.end\s*$} [string trimright $nl] {}]\n.control\nop\nprint v(n)\n.endc\n.end"]
    lassign [k_run 60 [file join $tmp s1.log] $NG -b $cir] show slog
    set v [expr {[regexp -line -nocase {^v\(n\) = (\S+)} $slog -> x] ? [format %.4g $x] : "NO VALUE: [string range [string trim $slog] end-160 end]"}]
    check "A2248-S1 A SIMULATOR READS THE FILE: the flat netlist of a deck whose `.lib` line has a blank ahead of it, run by ngspice: the resistor has the 2k the file gives it (1 mA through it: 2 V on the node)" \
        [list $how $v] {ended 2}
    set d [k_put s2.txt "**.subckt s2\nr1 n 0 {RV}\ni1 0 n 1m\n .incl $INC\n**.ends\n.end"]
    lassign [k_run $LIMIT [file join $tmp s2.flat] awk -f $FLATTEN $d | awk -f $BRK] how nl
    set cir [k_put s2.cir "[regsub -line {^\.end\s*$} [string trimright $nl] {}]\n.control\nop\nprint v(n)\n.endc\n.end"]
    lassign [k_run 60 [file join $tmp s2.log] $NG -b $cir] show slog
    set v [expr {[regexp -line -nocase {^v\(n\) = (\S+)} $slog -> x] ? [format %.4g $x] : "NO VALUE: [string range [string trim $slog] end-160 end]"}]
    check "A2248-S2 A SIMULATOR READS THE FILE of a line written `.incl` with a blank ahead of it (ngspice takes that word as an include line): the resistor has the 2k the file gives it (2 V on the node)" \
        [list $how $v] {ended 2}
}

# ---------------------------------------------------------------------------
# P: the product's own proc netlist (what the menu's Netlist calls), `Flat netlist` on.
# ---------------------------------------------------------------------------
set nld [file join $tmp nl] ; file mkdir $nld
set flat0 $::flat_netlist
set ::netlist_dir $nld
pcall xschem set netlist_type spice
set ::flat_netlist 1
unset -nocomplain ::flat_netlist_said
set d [k_put p1.txt "**.subckt p1\nr1 n 0 {RV}\ni1 0 n 1m\n**** begin user architecture code\n\n .lib $LIB tt\n$TAB.include $INC\n.inc $INC\n\n**** end user architecture code\n**.ends\n.end"]
set r [pcall netlist $d noshow p_p1.spice]
set pf [file join $nld p_p1.spice]
set pnl [expr {[file exists $pf] ? [k_slurp $pf] : "NO NETLIST"}]
check "A2248-P1 proc netlist with `Flat netlist` on, the three lines in a code block (` .lib` with a blank, `.include` with a tab, `.inc`): it comes back without an error, the file has each line as it was written, and nothing is said to the designer" \
    [list [string match ERR:* $r] [k_lines $pnl Models] [info exists ::flat_netlist_said]] \
    [list 0 [list " .lib $LIB tt" "$TAB.include $INC" ".inc $INC"] 0]
set ::flat_netlist $flat0

# ---------------------------------------------------------------------------
# N: a SHEET made here, netlisted by xschem itself: three code blocks, their lines typed with a
# blank, with a tab, and in the short form. Flat, then hierarchical: the same three lines.
# ---------------------------------------------------------------------------
set n1top [k_put n1_top.sch [join [list \
    {v {xschem version=3.4.8RC file_version=1.3}} {G {}} {K {}} {V {}} {S {}} {E {}} \
    {C {devices/res.sym} 300 200 0 0 {name=R1 value=\{RV\} m=1}} \
    {C {devices/lab_pin.sym} 300 170 0 0 {name=la lab=N}} {C {devices/lab_pin.sym} 300 230 0 0 {name=lb lab=0}} \
    {C {devices/isource.sym} 100 400 0 0 {name=I1 value=1m}} {C {devices/lab_pin.sym} 100 370 0 0 {name=l5 lab=0}} {C {devices/lab_pin.sym} 100 430 0 0 {name=l6 lab=N}} \
    "C {devices/code_shown.sym} 500 0 0 0 {name=s1 only_toplevel=false value=\" .lib $LIB tt\"}" \
    "C {devices/code_shown.sym} 500 200 0 0 {name=s2 only_toplevel=false value=\"$TAB.include $INC\"}" \
    "C {devices/code_shown.sym} 500 400 0 0 {name=s3 only_toplevel=false value=\".inc $INC\"}"] \n]]
pcall xschem load $n1top
pcall xschem set netlist_type spice
set want [lsort [list " .lib $LIB tt" "$TAB.include $INC" ".inc $INC"]]
set ::flat_netlist 1
unset -nocomplain ::flat_netlist_said
pcall xschem set netlist_name n1_flat.spice
set r [pcall xschem netlist]
set nf [file join $nld n1_flat.spice]
set fnl [expr {[file exists $nf] ? [k_slurp $nf] : "NO NETLIST"}]
check "A2248-N1 THE PRODUCT'S OWN ROAD ON A SHEET: three code blocks whose lines are typed with a blank ahead (`.lib`), with a tab ahead (`.include`) and in the short form (`.inc`), `Flat netlist` on, `xschem netlist`: it comes back without an error, the file has the three lines as they were typed, the resistor's line is there in capitals, nothing is said to the designer, and the sheet is not marked changed" \
    [list [string match ERR:* $r] [lsort [k_lines $fnl Models]] [k_lines $fnl "r1 "] [info exists ::flat_netlist_said] [pcall xschem get modified]] \
    [list 0 $want {{R1 N 0 {RV}}} 0 0]
set ::flat_netlist 0
pcall xschem set netlist_name n1_hier.spice
set r [pcall xschem netlist]
set nh [file join $nld n1_hier.spice]
set hnl [expr {[file exists $nh] ? [k_slurp $nh] : "NO NETLIST"}]
check "A2248-N2 THE SAME SHEET with `Flat netlist` off: the hierarchical netlist has the same three lines, so both netlists of a sheet name the same files" \
    [list [string match ERR:* $r] [lsort [k_lines $hnl Models]]] [list 0 $want]
set ::flat_netlist $flat0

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
