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
# What the cure newly reaches: an EXPRESSION of the parameter's own name (`W={W*2}`) ends too.
# What the step SAYS is issue 2247's (rows R1 to R4, A2247-H*, P1, E4): a flat netlist has no
# block any more, so a name of a parameter of a block that a value written inside the block still
# holds (an expression in braces or quotes, a default nobody handed down, a `.param` line of the
# block) is read by the simulator at the top level: another value with nothing said, or a file the
# simulator refuses. The step leaves the netlist as it is and says so: one comment line ahead of
# each such line, and one sentence for the netlist on its error output, which proc netlist hands
# to the designer (flat_netlist_say). The sentence issue 2175 itself said ("handed down as an expression
# of its own name") is gone: it was said directly under the top level, where the netlist is right,
# and it named a cure that failed for a name that ended a field (the step left such a name then).
# Said the same way (rows A2247-S, M, D, T): a text that names another field of its own instance
# line, at each line it is put into; a multiplier on the line of an instance that is expanded; a
# default of a block that is an expression of another of its parameters; a `.param` line of a block
# whose name another cell sets to another text and some line reads (row T2). Rows S9: a text that
# names a parameter the placed block has by default and the line does not give. Row S4: two crossed
# parameters are said exactly where the line this awk wrote keeps the name. Rows H8 and L: a plain
# name that ENDS the text of a field (`R=RV`, a MOSFET's last `L=LL`) is put in like a name with a
# character behind it (the search is asked of the text with a blank behind it); row E6 reads that on
# the library's own sheets, against the control, which has no such rule. Rows W: a value that is
# MORE than one number or one name (`{G*2}`, `'G*2'`, `1k+2k`) is put in so that the simulator
# reads it as one value (round brackets inside an expression; braces at a point of a pwl list and
# as a word of its own); rows WF run each of those decks by ngspice, hierarchical and flat (a
# `skip:` line where no ngspice is on the PATH). NOT said (rows A2247-U):
# a name the top level hands down under itself in braces or quotes, a field of a line that stays
# which names another field of that line, and anything inside a control block. The ONE sentence
# gives the count of the places, the first of them, how the comment lines are found and the cure by
# its menu entry; the first comment line of a netlist ends with that cure, the others do not (rows
# H7, N1, E4); row A2247-N1 reads all of it by the product's own road on a sheet made in the
# scratch folder.
# And a subcircuit that places itself, which never ended and filled the disk, stops at a
# depth no design has, with a sentence. The run of such a deck here is cut at 2 s AND its output
# at 2 MB (`head -c`), so a broken limit cannot fill the scratch folder.
#
# Groups: A the decks (the tree's awk, and mawk where it is installed); R and H what the step says;
# P the product's own proc netlist on two of those decks; D the designer's road on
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
## the same with the error output apart: {ended <text> <error output>}
proc f_run_sep {limit out args} {
    file delete -force $out $out.err
    if {[catch {exec timeout $limit {*}$args > $out 2> $out.err} err]} {
        if {[lindex $::errorCode 0] eq "CHILDSTATUS" && [lindex $::errorCode 2] in {124 137}} {
            return [list {DOES NOT END} {} {}]
        }
        return [list "RAISED [string range $err 0 120]" {} {}]
    }
    return [list ended [f_slurp $out] [f_slurp $out.err]]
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
    check "F2175-A2$t ($a) a parameter set to twice itself (`W='W*2'`): the step ends and puts the text in once, in round brackets with its own quotes taken off (rows W; rows R say what the netlist says of such a text)" \
        [list $how [f_line $nl B1_X1]] [list ended "B1_X1 A B V='(W*2)*3'"]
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
## <the line right ahead of the line of `inst`> <the line of `inst`, blanks squeezed>
## <the first line of the error output>}
proc f_said {nl inst} {
    set out {} ; set errs {}
    foreach l [split $nl \n] { if {[string match {flat netlist: *} $l]} { lappend errs $l } else { lappend out $l } }
    set nc 0 ; set ahead {} ; set prev {} ; set line {}
    foreach l $out {
        if {[string first {** flat netlist: } $l] == 0} { incr nc }
        if {$line eq {} && [string equal -nocase [lindex [split [string trim $l]] 0] $inst]} { set ahead $prev ; set line [regsub -all {\s+} [string trim $l] { }] }
        set prev $l
    }
    return [list $nc [llength $errs] $ahead $line [lindex $errs 0]]
}
## the two forms of issue 2247's sentence: the comment line in the netlist, and the line on the
## error output (n: how many lines of the netlist have such a comment)
## the FIRST comment line of issue 2247 in a netlist ends with the cure, by its menu entry; the
## others do not (the sentence has it)
set CURE { Cure: untick Options > Netlist format / Symbol mode > Flat netlist and make the netlist again.}
## f_c: the comment line for a name of a parameter of the block (`text`: the place, the fields, the
## names, the block); f_k: a comment line of another kind (`text`: all of it up to the cure);
## `first` 0: a comment line that is not the first of its netlist
proc f_c {text {first 1}} { return "** flat netlist: $text A flat netlist reads such a name at the top level.[expr {$first ? $::CURE : {}}]" }
proc f_k {text {first 1}} { return "** flat netlist: $text[expr {$first ? $::CURE : {}}]" }
## how many comment lines of the step in `nl` end with the cure
proc f_cures {nl} { return [regexp -all -line {^\*\* flat netlist: .* Cure: untick Options > Netlist format / Symbol mode > Flat netlist and make the netlist again\.$} $nl] }
## the sentence: `text` begins with the first place (up to its first colon, or to ` holds `); n places
proc f_s {text {n 1}} {
    regexp {^(.*?)(?::| holds )} $text -> place
    return "flat netlist: at [expr {$n > 1 ? "$n places" : "one place"}] this flat netlist can give the simulator another value than the hierarchical netlist does, or a name it does not find ([expr {$n > 1 ? "the first: " : ""}]$place). [expr {$n > 1 ? "Each" : "It"}] is marked by a comment line in the netlist file that begins with ** flat netlist: and says what differs there.$::CURE"
}
## the text of a run of the step with the comment lines and the sentence of issue 2247 taken out
proc f_strip {nl} {
    set out {}
    foreach l [split $nl \n] {
        if {[regexp {^flat netlist: at (one place|[0-9]+ places) this flat netlist } $l]} { continue }
        if {[regexp {^\*\* flat netlist: (instance|the line) } $l] && ![regexp { is not expanded: } $l]} { continue }
        lappend out $l
    }
    return [join $out \n]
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
## one deck through the step under the awk `a`: `top` the top cell's lines, `subs` the blocks.
## Answers {ended|... <comment lines> <lines on the error output> <the line right ahead of the line
## of inst> <that line> <the first line of the error output> <the whole text>}
proc f_one {a top subs inst} {
    global tmp LIMIT FLATTEN
    set d [f_put one.txt "**.subckt tt\nI1 0 N 1m\n$top\n**.ends\n$subs\n.end"]
    lassign [f_run $LIMIT [file join $tmp one.$a.out] $a -f $FLATTEN $d] how nl
    return [list $how {*}[f_said $nl $inst] $nl]
}
## the figure of one deck by a simulator, as it is written and as the flat netlist of the awk `a`
## (through break.awk, as the product's pipe): {<v(n) hierarchical> <v(n) flat>}, each to four
## figures. A text that was run already is not run again.
set NG [lindex [auto_execok ngspice] 0]
proc f_fig {a top subs} {
    global tmp FLATTEN BRK NG LIMIT f_figs
    set ctl ".control\nop\nprint v(n)\n.endc\n.end"
    set body "**.subckt tt\nI1 0 N 1m\n$top\n**.ends\n$subs"
    lassign [f_run $LIMIT [file join $tmp fig.$a.out] $a -f $FLATTEN [f_put fig.txt "$body\n.end"] | $a -f $BRK] how nl
    if {$how ne "ended"} { return [list $how $how] }
    set out {}
    foreach text [list "$body\n$ctl" "[regsub -line {^\.end\s*$} [string trimright $nl] {}]\n$ctl"] {
        if {![info exists f_figs($text)]} {
            lassign [f_run 60 [file join $tmp fig.log] $NG -b [f_put fig.cir $text]] show slog
            set f_figs($text) [expr {[regexp -line -nocase {^v\(n\) = (\S+)} $slog -> x] ? [format %.4g $x] : "NO VALUE ($show)"}]
        }
        lappend out $f_figs($text)
    }
    return $out
}
set d_e03  [f_put e03.txt  "**.subckt e03\nI1 0 N 1m\nx1 N 0 mid W={W*2}\n.param W=1k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W={W*2}\n.ends\n.subckt leaf A B W=3k\nR1 A B R={W}\n.ends\n.end"]
set d_e14  [f_put e14.txt  "**.subckt e14\nI1 0 N 1m\nx1 N 0 mid W=1k\n.param W=5k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W={W*2}\n.ends\n.subckt leaf A B W=3k\nR1 A B R={W}\n.ends\n.end"]
set d_quo  [f_put quo.txt  "**.subckt quo\nI1 0 N 1m\nx1 N 0 mid W=1k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W='W*2'\n.ends\n.subckt leaf A B W=3k\nR1 A B R='W'\n.ends\n.end"]
set d_pln  [f_put pln.txt  "**.subckt pln\nI1 0 N 1m\nx1 N 0 mid W=W\n.param W=2k\n**.ends\n.subckt mid A B W=9k\nx2 A B leaf W=W\n.ends\n.subckt leaf A B W=3k\nR1 A B R='W'\n.ends\n.end"]
set d_self [f_put self.txt "**.subckt self\nI1 0 N 1m\nx1 N 0 loop W=1k\n**.ends\n.subckt loop A B W=3k\nR1 A B R='W'\nx1 A B loop W=W\n.ends\n.end"]
set d_two2 [f_put self2.txt "**.subckt self2\nI1 0 N 1m\nx1 N 0 loop W=1k\n**.ends\n.subckt loop A B W=3k\nR1 A B R='W'\nx1 A B loop W=W\nx2 A B loop W=W\n.ends\n.end"]
set self_ended 1
## the control of rows H: the tree's step with the comment line and the sentence of issue 2247
## taken out (flat_held_say() forgets what was noted and returns)
set f_mark "function flat_held_say(where, blk,     n, i, tmp, what)\n\{\n"
set f_nosay "${f_mark}  held_names = \"\" ; held_fields = \"\" ; held_more_n = 0 ; return\n"
set NOSAY {}
if {[string first $f_mark [f_slurp $FLATTEN]] >= 0} { set NOSAY [f_put flatten_nosay.awk [string map [list $f_mark $f_nosay] [f_slurp $FLATTEN]]] }
check "A2247-H0 held: the control copy of the step was made (the tree's file with the comment line and the sentence of issue 2247 taken out)" [expr {$NOSAY ne {}}] 1
foreach a $awks {
    set t [expr {$a eq "awk" ? "" : "m"}]
    foreach {row deck what line} [list \
        R1 $d_e03 "`W={W*2}` at two levels"                  {R1_X1_X2 N 0 R={(W*2)}} \
        R2 $d_e14 "`W={W*2}` at the middle level only"       {R1_X1_X2 N 0 R={(W*2)}} \
        R3 $d_quo "`W='W*2'` in quotes at the middle level"  {R1_X1_X2 N 0 R='(W*2)'}] {
        lassign [f_run $LIMIT [file join $tmp r.$a.out] $a -f $FLATTEN $deck] how nl
        set where {instance X1_X2: the value of W holds W, a parameter of its block MID.}
        check "F2175-$row$t ($a) $what: the step ends; the text the block MID hands down holds the block's own parameter, so ONE comment line (issue 2247) stands at the head of that instance, right after its BEGIN line, and names the instance, the field, the parameter and the block; the error output has the sentence once; the device's line inside has the text in round brackets (rows W)" \
            [list $how [lrange [f_said $nl R1_X1_X2] 0 1] [lindex [f_said $nl R1_X1_X2] 4] [f_line $nl R1_X1_X2] \
                  [expr {[string first "*--------BEGIN_X1_X2->LEAF\n[f_c $where]\n" $nl] >= 0}]] \
            [list ended {1 1} [f_s $where] $line 1]
    }
    lassign [f_run $LIMIT [file join $tmp r.$a.out] $a -f $FLATTEN $d_pln] how nl
    check "F2175-R4$t ($a) the plain own name at two levels (`W=W`, the card's case): no comment line, nothing on the error output, and the device takes the name for the top level to give" \
        [list $how [lrange [f_said $nl R1_X1_X2] 0 1] [f_line $nl R1_X1_X2]] [list ended {0 0} {R1_X1_X2 N 0 R='W'}]

    # ---- issue 2247: each road by which a block's value reaches the flat netlist as a name ----
    # the control: the tree's step with its comment and its sentence taken out (made below, once)
    foreach {row what body xpar where inst line n} [list \
        H1 "an expression as a device's bare value (`{W*2}`), the block placed with `W=3k`" \
           "R1 A B {W*2}" "W=3k" \
           {instance R1_X1: the value holds W, a parameter of its block BLK.} R1_X1 {R1_X1 N 0 {W*2}} 1 \
        H1v "an expression as the bare value of a V line (`V1 A B {W*2}`): said as the value, as for an R, C or L line" \
           "V1 A B {W*2}" "W=3k" \
           {instance V1_X1: the value holds W, a parameter of its block BLK.} V1_X1 {V1_X1 N 0 {W*2}} 1 \
        H1i "an expression as the bare value of an I line (`I2 A B {W*2}`): said as the value" \
           "I2 A B {W*2}" "W=3k" \
           {instance I2_X1: the value holds W, a parameter of its block BLK.} I2_X1 {I2_X1 N 0 {W*2}} 1 \
        H2 "an expression in a device's `name=value` field (`AREA={W*2}`)" \
           "D1 A B DMOD AREA={W*2}" "W=3k" \
           {instance D1_X1: the value of AREA holds W, a parameter of its block BLK.} D1_X1 {D1_X1 N 0 DMOD AREA={W*2}} 1 \
        H3 "an instance of a subcircuit the netlist does not define (a library's device), two of its fields expressions of the block's parameter, which is no field of that line" \
           "XM1 A B PDKFET WD=W AD={W*2} AS='W*3' NF=1" "W=3k" \
           {instance XM1_X1: the value of AD AS holds W, a parameter of its block BLK.} XM1_X1 {XM1_X1 N 0 PDKFET WD=3K AD={W*2} AS='W*3' NF=1} 1 \
        H4 "a default of the block that nobody handed down, inside an `R=` field" \
           "R1 A B R={RV*2}" "W=3k" \
           {instance R1_X1: the value of R holds RV, a parameter of its block BLK.} R1_X1 {R1_X1 N 0 R={RV*2}} 1 \
        H5 "two parameters in one value" \
           "R1 A B {W*RV}" "W=3k RV=5k" \
           {instance R1_X1: the value holds W RV, parameters of its block BLK.} R1_X1 {R1_X1 N 0 {W*RV}} 1 \
        H6 "a `.param` line inside the block (the block placed once here)" \
           ".param RR={W*2}\nR1 A B {RR}" "W=3k" \
           {the line .PARAM inside instance X1: the value of RR holds W, a parameter of its block BLK.} .PARAM {.PARAM RR={W*2}} 1 \
        H6b "a line of a device the step does not know (written as it is), the name a bare word with no field" \
           "N1 A B NMOD W" "W=3k" \
           {the line N1 inside instance X1 holds W, a parameter of its block BLK.} N1 {N1 A B NMOD W} 1 \
        H6c "a name with `==` behind it (a comparison: a value, not a field's name)" \
           "R1 A B {W==3k?1:2}" "W=3k" \
           {instance R1_X1 holds W, a parameter of its block BLK.} R1_X1 {R1_X1 N 0 {W==3K?1:2}} 1] {
        set d [f_put h.txt "**.subckt hh\nI1 0 N 1m\nx1 N 0 blk $xpar\n.param W=1k RV=7k\n**.ends\n.subckt blk A B W=1k RV=9k\n$body\n.ends\n.end"]
        lassign [f_run $LIMIT [file join $tmp h.$a.out] $a -f $FLATTEN $d] how nl
        lassign [f_said $nl $inst] nc ne ahead got first
        set bare [expr {$NOSAY eq {} ? "NO CONTROL" : [lindex [f_run $LIMIT [file join $tmp h0.$a.out] $a -f $NOSAY $d] 1]}]
        check "A2247-$row$t ($a) $what: the line is written as it was (the netlist stays as wrong as it is), ONE comment line stands right ahead of it and names the place, the field, the parameter and the block, the error output has the sentence once, and with that comment line taken out the text is the control's, byte for byte" \
            [list $how $nc $ne $ahead $got $first [expr {[f_strip $nl] eq $bare}]] [list ended 1 1 [f_c $where] $line [f_s $where] 1]
    }
    set d_fg [f_put fg.txt "**.subckt fg\nI1 0 N 1m\nx1 N M blk W=3k\nx2 M 0 blk W=5k\n.param W=1k\n**.ends\n.subckt blk A B W=1k\n.param RR={W*2}\nR1 A B {RR}\n.ends\n.end"]
    lassign [f_run $LIMIT [file join $tmp h.$a.out] $a -f $FLATTEN $d_fg] how nl
    set c1 [f_c {the line .PARAM inside instance X1: the value of RR holds W, a parameter of its block BLK.}]
    set c2 [f_c {the line .PARAM inside instance X2: the value of RR holds W, a parameter of its block BLK.} 0]
    check "A2247-H7$t ($a) NO FLOOD: the block with its `.param` line placed twice: each place has its own comment line, and the error output has ONE line, which names the first place and says how many there are. THE CURE STANDS ON THE FIRST COMMENT LINE ONLY (and in the sentence): the second comment line ends with what differs there" \
        [list $how [lrange [f_said $nl .PARAM] 0 1] [expr {[string first "$c1\n.PARAM RR={W*2}" $nl] >= 0}] [expr {[string first "$c2\n.PARAM RR={W*2}" $nl] >= 0}] [lindex [f_said $nl .PARAM] 4] [f_cures $nl]] \
        [list ended {2 1} 1 1 [f_s {the line .PARAM inside instance X1: the value of RR holds W, a parameter of its block BLK.} 2] 1]
    # ---- issue 2247: a plain name that ENDS the text of a field the step works on is put in (the
    # search wants a character behind the name, so it is asked of the text with a blank behind it)
    set d_fe [f_put fe.txt "**.subckt fe\nI1 0 N 1m\nx1 N 0 blk RV=3k\n.param RV=1k\n**.ends\n.subckt blk A B RV=1k\nR1 A B R=RV\n.ends\n.end"]
    lassign [f_run $LIMIT [file join $tmp h.$a.out] $a -f $FLATTEN $d_fe] how nl
    lassign [f_said $nl R1_X1] nc ne ahead got first
    check "A2247-H8$t ($a) a PLAIN name that ends an `R=` field (`R=RV`, the block placed with `RV=3k`, the top level with a `.param RV=1k` of its own): the block's value is put in, as it is for a name with a character behind it, and nothing is said (no comment line, nothing on the error output)" \
        [list $how $got $nc $ne] {ended {R1_X1 N 0 R=3K} 0 0}
    foreach {row what top subs inst line} [list \
        L1 "a MOSFET's last field (`W=7 L=LL`, the block placed with `LL=4k`)" \
           "x1 N 0 blk LL=4k\n.param LL=1u" ".subckt blk A B LL=1k\nM1 A A B B NM W=7 L=LL\n.ends" \
           M1_X1 {M1_X1 N N 0 0 NM W=7 L=4K} \
        L2 "two names in one field, the second ends it (`R=RV+RW`; the first number in round brackets since issue 2289: both simulators read `R=3K+2K` as 2K, 2 V for the hierarchical netlist's 5 V)" \
           "x1 N 0 blk RV=3k RW=2k\n.param RV=1k RW=1k" ".subckt blk A B RV=1k RW=1k\nR1 A B R=RV+RW\n.ends" \
           R1_X1 {R1_X1 N 0 R=(3K)+2K} \
        L3 "the value handed down is an expression of a top-level name (`RV={G*2}`)" \
           "x1 N 0 blk RV={G*2}\n.param G=1k RV=1k" ".subckt blk A B RV=1k\nR1 A B R=RV\n.ends" \
           R1_X1 {R1_X1 N 0 R={G*2}} \
        L4 "the last word of a B source's expression (`I=V(A,B)/RV`)" \
           "x1 N 0 blk RV=3k\n.param RV=1k" ".subckt blk A B RV=1k\nB1 A B I=V(A,B)/RV\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/3K} \
        L5 "one level further down, handed on under another name (`Q=RV`, the resistor `R=Q`)" \
           "x1 N 0 mid RV=3k\n.param RV=1k Q=7k" ".subckt mid A B RV=1k\nx2 A B leaf Q=RV\n.ends\n.subckt leaf A B Q=1k\nR1 A B R=Q\n.ends" \
           R1_X1_X2 {R1_X1_X2 N 0 R=3K} \
        L6 "HELD: a longer word that ends with the name (`R=XRV`) is another word and stays" \
           "x1 N 0 blk RV=3k\n.param RV=1k XRV=5k" ".subckt blk A B RV=1k\nR1 A B R=XRV\n.ends" \
           R1_X1 {R1_X1 N 0 R=XRV} \
        L7 "HELD: the name handed down under itself (`RV=RV`): the step ends and the name stays for the top level to give" \
           "x1 N 0 blk RV=RV\n.param RV=3k" ".subckt blk A B RV=1k\nR1 A B R=RV\n.ends" \
           R1_X1 {R1_X1 N 0 R=RV}] {
        lassign [f_one $a $top $subs $inst] how nc ne ahead got first
        check "A2247-$row$t ($a) A PLAIN NAME THAT ENDS A FIELD, $what: the line is right and nothing is said (no comment line, nothing on the error output)" \
            [list $how $got $nc $ne] [list ended $line 0 0]
    }
    # the value put in at the end is the name of another field of the instance's line: the awk's own
    # order decides whether that name gets the line's value after it (as for row S4): said exactly
    # where this awk's line keeps the name, and never the block's own name left with nothing said
    lassign [f_one $a "x1 N 0 blk RA=3k RB=RA\n.param RA=1k RB=1k" ".subckt blk A B RA=1k RB=1k\nR1 A B R=RB\n.ends" R1_X1] how nc ne ahead got first
    set where {instance R1_X1: the value of R takes RB, whose text was given on the instance line of X1 and names RA, another field of that line.}
    set l8 [expr {$got eq {R1_X1 N 0 R=3K} ? [expr {$nc == 0 && $ne == 0 ? "put in" : "put in AND SAID"}] : \
                  $got eq {R1_X1 N 0 R=RA} ? [expr {$nc == 1 && $ne == 1 && $ahead eq [f_k "$where The simulator reads such a name on that line in the hierarchical netlist; a flat netlist has no such line."] ? "kept and said" : "kept, NOT SAID SO: $nc / $ne / $ahead"}] : "NEITHER: $got"}]
    check "A2247-L8$t ($a) A PLAIN NAME THAT ENDS A FIELD, its value the name of ANOTHER FIELD of the instance's line (`RA=3k RB=RA`, the resistor `R=RB`): the text is put in; where this awk then gives that name the line's own 3K nothing is said, where its line keeps `RA` the comment line and the sentence say so (now: $l8)" \
        [list $how [expr {$l8 in {{put in} {kept and said}}}]] {ended 1}
    lassign [f_one $a "x1 N 0 blk W=3k\n.param RV=7k" ".subckt blk A B W=1k RV=9k\nR1 A B R=RV\n.ends" R1_X1] how nc ne ahead got first
    check "A2247-L9$t ($a) HELD, NOT PUT IN: a DEFAULT of the block that the place does not give, as the last word of the field (`R=RV`, the block placed with `W=3k` only): the step has no value for it; the name stays and is said as before (one comment line, the sentence once)" \
        [list $how $got $nc $ne $ahead] [list ended {R1_X1 N 0 R=RV} 1 1 [f_c {instance R1_X1: the value of R holds RV, a parameter of its block BLK.}]]
    # ---- issue 2247: a value that is MORE than one number or one name is put in so that the
    # simulator reads it as ONE value. Both simulators read braces and quotes inside an expression
    # as no brackets at all (`V(A,B)/{G*2}` is `V(A,B)/G*2`), so the value gets round brackets
    # there; one point of a pwl list and a word of its own get braces. Each deck's figure by a
    # simulator, flat against hierarchical, is in rows WF.
    set wdecks [list \
        W1 "at the END of a source's expression, the value in braces (`I=V(A,B)/RV`, the block placed with `RV={G*2}`)" \
           "x1 N 0 blk RV={G*2}\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nB1 A B I=V(A,B)/RV\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/(G*2)} 3 \
        W2 "at the end, the value in quotes (`RV='G*2'`)" \
           "x1 N 0 blk RV='G*2'\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nB1 A B I=V(A,B)/RV\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/(G*2)} 3 \
        W3 "at the end, a sum with nothing around it (`RV=1k+2k`)" \
           "x1 N 0 blk RV=1k+2k\n.param RV=1k" ".subckt blk A B RV=1k\nB1 A B I=V(A,B)/RV\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/(1K+2K)} 3 \
        W4 "at the end, a sum in braces (`RV={1k+2k}`)" \
           "x1 N 0 blk RV={1k+2k}\n.param RV=1k" ".subckt blk A B RV=1k\nB1 A B I=V(A,B)/RV\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/(1K+2K)} 3 \
        W5 "in the MIDDLE of the expression (`I=V(A,B)/RV+0`)" \
           "x1 N 0 blk RV={G*2}\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nB1 A B I=V(A,B)/RV+0\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/(G*2)+0} 3 \
        W6 "inside a quoted expression (`I='V(A,B)/RV'`)" \
           "x1 N 0 blk RV={G*2}\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nB1 A B I='V(A,B)/RV'\n.ends" \
           B1_X1 {B1_X1 N 0 I='V(N,0)/(G*2)'} 3 \
        W7 "behind a minus sign (`I=1m*5-1m*VO`, `VO={G-1}`)" \
           "x1 N 0 blk VO={G-1}\n.param VO=1 G=3" ".subckt blk A B VO=1\nR1 A B 1k\nB1 A B I=1m*5-1m*VO\n.ends" \
           B1_X1 {B1_X1 N 0 I=1M*5-1M*(G-1)} -2 \
        W8 "one level further down, handed on under another name (`Q=RV`, the source `I=V(A,B)/Q`)" \
           "x1 N 0 mid RV={G*2}\n.param RV=1k G=1.5k" ".subckt mid A B RV=1k\nx2 A B leaf Q=RV\n.ends\n.subckt leaf A B Q=1k\nB1 A B I=V(A,B)/Q\n.ends" \
           B1_X1_X2 {B1_X1_X2 N 0 I=V(N,0)/(G*2)} 3 \
        W9 "a G source with `CUR=`" \
           "x1 N 0 blk RV={G*2}\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nG1 A B CUR=V(A,B)/RV\n.ends" \
           G1_X1 {G1_X1 N 0 CUR=V(N,0)/(G*2)} 3 \
        W10 "a G source with `VALUE=`" \
           "x1 N 0 blk RV={G*2}\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nG1 A B VALUE=V(A,B)/RV\n.ends" \
           G1_X1 {G1_X1 N 0 VALUE=V(N,0)/(G*2)} 3 \
        W11 "an E source with `VOL=` (`VOL=V(C,B)*9/RV`, the value a sum in quotes)" \
           "x1 N 0 blk RV='1+2'\n.param RV=1" ".subckt blk A B RV=1\nI2 B C 1m\nR2 C B 1k\nE1 A B VOL=V(C,B)*9/RV\n.ends" \
           E1_X1 {E1_X1 N 0 VOL=V(X1_C,0)*9/(1+2)} 3 \
        W12 "inside QUOTES on a device's line, the value in quotes too (`R='9meg/RV'`, `RV='G*2'`: quotes inside quotes are refused by both simulators)" \
           "x1 N 0 blk RV='G*2'\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nR1 A B R='9meg/RV'\n.ends" \
           R1_X1 {R1_X1 N 0 R='9MEG/(G*2)'} 3 \
        W13 "inside BRACES on a device's line (`R={9meg/RV}`, `RV=1k+2k`)" \
           "x1 N 0 blk RV=1k+2k\n.param RV=1k" ".subckt blk A B RV=1k\nR1 A B R={9meg/RV}\n.ends" \
           R1_X1 {R1_X1 N 0 R={9MEG/(1K+2K)}} 3 \
        W14 "a MOSFET's width (`L=1u W='WN*2'`, `WN='WA+WA'`)" \
           "x1 N 0 blk WN='WA+WA'\n.param WN=1u WA=2u" ".subckt blk A B WN=1u\nM1 A A B B NM L=1u W='WN*2'\n.ends" \
           M1_X1 {M1_X1 N N 0 0 NM L=1U W='(WA+WA)*2'} {} \
        W15 "a NEGATIVE NUMBER behind a sign (`I=2m-RV*1u`, `RV=-3k`)" \
           "x1 N 0 blk RV=-3k\n.param RV=1k" ".subckt blk A B RV=1k\nR1 A B 1k\nB1 A B I=2m-RV*1u\n.ends" \
           B1_X1 {B1_X1 N 0 I=2M-(-3K)*1U} -4 \
        W16 "ONE POINT OF A pwl LIST (`pwl(V(C,B), 0,0, 2,RV)`, `RV=1k+2k`): both simulators refuse round brackets there and take braces" \
           "x1 N 0 blk RV=1k+2k\n.param RV=1k" ".subckt blk A B RV=1k\nI2 B C 1m\nR2 C B 1k\nB1 A B V=pwl(V(C,B), 0,0, 2,RV)\n.ends" \
           B1_X1 {B1_X1 N 0 V=PWL(V(X1_C,0), 0,0, 2,{1K+2K})} 1500 \
        W17 "the WHOLE value of a field, a sum with nothing around it (`R=RV`, `RV=1k+2k`: as it is written the simulators read it in pieces, 2 V for 3 V)" \
           "x1 N 0 blk RV=1k+2k\n.param RV=1k" ".subckt blk A B RV=1k\nR1 A B R=RV\n.ends" \
           R1_X1 {R1_X1 N 0 R=(1K+2K)} 3 \
        W18 "a WORD OF ITS OWN, a sum with nothing around it (`R1 A B RV`, `RV=1k+2k`: braces, round brackets are not read there)" \
           "x1 N 0 blk RV=1k+2k\n.param RV=1k" ".subckt blk A B RV=1k\nR1 A B RV\n.ends" \
           R1_X1 {R1_X1 N 0 {1K+2K}} 3 \
        W19 "a word of its own written in braces, the value a sum in round brackets (`R1 A B {RV}`, `RV=(1k+2k)`)" \
           "x1 N 0 blk RV=(1k+2k)\n.param RV=1k" ".subckt blk A B RV=1k\nR1 A B {RV}\n.ends" \
           R1_X1 {R1_X1 N 0 {(1K+2K)}} 3 \
        W20 "THE SCAN STILL ENDS (issue 2175): a parameter set to an expression of its own name, the name at the end (`W='W*2'`, `I=V(A,B)/W`)" \
           "x1 N 0 blk W='W*2'\n.param W=1.5k" ".subckt blk A B W=1k\nB1 A B I=V(A,B)/W\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/(W*2)} 3 \
        W23 "A POINT OF A COMMA LIST in a field (`IC=AV,AV,0` on a MOSFET's line, `AV={MG*3}`): the value in its braces (both simulators refuse round brackets there)" \
           "x1 N 0 blk AV={MG*3}\n.param MG=1" ".subckt blk A B AV=1\nR1 A B 1k\nM1 A A B B NM L=1u W=20u IC=AV,AV,0\n.ends" \
           M1_X1 {M1_X1 N N 0 0 NM L=1U W=20U IC={MG*3},{MG*3},0} {} \
        W24 "a point of a comma list, the value a product with nothing around it (`AV=MG*3`): braces" \
           "x1 N 0 blk AV=MG*3\n.param MG=1" ".subckt blk A B AV=1\nR1 A B 1k\nM1 A A B B NM L=1u W=20u IC=AV,AV,0\n.ends" \
           M1_X1 {M1_X1 N N 0 0 NM L=1U W=20U IC={MG*3},{MG*3},0} {} \
        W25 "HELD: an argument of a function is no such point (`I=V(A,B)/max(RV,1)`): round brackets, as inside any expression" \
           "x1 N 0 blk RV={G*2}\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\nB1 A B I=V(A,B)/max(RV,1)\n.ends" \
           B1_X1 {B1_X1 N 0 I=V(N,0)/MAX((G*2),1)} 3]
    foreach {row what top subs inst line fig} $wdecks {
        lassign [f_one $a $top $subs $inst] how nc ne ahead got first
        check "A2247-$row$t ($a) A VALUE THAT IS MORE THAN ONE NUMBER OR ONE NAME is put in so that it is read as one value, $what: the line, and nothing is said (no comment line, nothing on the error output)" \
            [list $how $got $nc $ne] [list ended $line 0 0]
    }
    # as it is written, byte for byte: the whole value of a field in braces, in quotes or in round
    # brackets, a number, one name, a number with a sign as a whole value; inside an expression a
    # number, one name, a value already in round brackets
    set got {}
    foreach {val body} [list {{G*2}} "R1 A B R=RV" {'G*2'} "R1 A B R=RV" {(1k+2k)} "R1 A B R=RV" -3k "R1 A B R=RV" \
                             {{G*2}} "R1 A B R=RV TC1=0" 3k "B1 A B I=V(A,B)/RV" G3 "B1 A B I=V(A,B)/RV+0" 1e-6 "B1 A B I=V(A,B)/RV" \
                             {(1k+2k)} "B1 A B I=V(A,B)/RV"] {
        lassign [f_one $a "x1 N 0 blk RV=$val\n.param RV=1k G=1.5k G3=3k" ".subckt blk A B RV=1k\n$body\n.ends" [lindex $body 0]_X1] how nc ne ahead got1
        lappend got [list $how $nc $ne [lrange $got1 3 end]]
    }
    check "A2247-W21$t ($a) AS IT IS WRITTEN: the whole value of a field in braces, in quotes, in round brackets, a number with a sign, a field with another field behind it; inside an expression a number, one name, a number with an exponent and a value already in round brackets (no second pair)" \
        $got [list {ended 0 0 R={G*2}} {ended 0 0 R='G*2'} {ended 0 0 R=(1K+2K)} {ended 0 0 R=-3K} {ended 0 0 {R={G*2} TC1=0}} \
                   {ended 0 0 I=V(N,0)/3K} {ended 0 0 I=V(N,0)/G3+0} {ended 0 0 I=V(N,0)/1E-6} {ended 0 0 I=V(N,0)/(1K+2K)}]
    # a `.param` line inside a block is not worked on: the name is LEFT and the comment line says it
    lassign [f_one $a "x1 N 0 blk RV={G*2}\n.param RV=1k G=1.5k" ".subckt blk A B RV=1k\n.param RR={9meg/RV}\nR1 A B {RR}\n.ends" .PARAM] how nc ne ahead got first
    check "A2247-W22$t ($a) LEFT AND SAID: a `.param` line inside the block that reads the parameter (`.param RR={9meg/RV}`, the block placed with `RV={G*2}`): the line keeps the name, ONE comment line stands ahead of it and the sentence is on the error output once" \
        [list $how $got $nc $ne $ahead] [list ended {.PARAM RR={9MEG/RV}} 1 1 [f_c {the line .PARAM inside instance X1: the value of RR holds RV, a parameter of its block BLK.}]]
    # the figures: each deck by a simulator, hierarchical and flat
    if {$NG eq {}} {
        if {$a eq "awk"} { puts "skip: A2247-WF every figure of rows W by a simulator, flat against hierarchical (no ngspice on this machine's PATH)" }
    } else {
        set got {} ; set exp {} ; set names {}
        foreach {row what top subs inst line fig} $wdecks {
            if {$fig eq {}} { continue }
            lappend names $row ; lappend got [f_fig $a $top $subs] ; lappend exp [list $fig $fig]
        }
        check "A2247-WF$t ($a) THE FLAT NETLIST GIVES THE HIERARCHICAL NETLIST'S FIGURE, each deck of rows W run by ngspice as it is written and as the flat netlist ($names): the voltage on the node, hierarchical then flat" \
            $got $exp
    }
    # nothing is said where the flat netlist is right, or where a word only LOOKS like the name
    set d_ok [f_put ok.txt "**.subckt ok\nI1 0 N 1m\nx1 N 0 blk W={W*2} LL=4k VT=VT\nR9 N 0 {W*2}\n.param W=1k G=2k VT=3k\n**.ends\n.subckt blk A B W=9k LL=1k VT=5k\nR1 A B R={W}\nR2 A B R={W*2}\nR3 A B {W}\nR4 A B {G*2}\nR5 A B {VT*2}\nM1 A B A B NM L=LL W=7\n* W is the width of this block\n.include /models/W/all.inc\n.ends\n.end"]
    lassign [f_run $LIMIT [file join $tmp h.$a.out] $a -f $FLATTEN $d_ok] how nl
    set got {} ; foreach i {R9 R1_X1 R2_X1 R3_X1 R4_X1 R5_X1 M1_X1} { lappend got [lindex [f_said $nl $i] 3] }
    check "A2247-H9$t ($a) NOTHING IS SAID WHERE THE NETLIST IS RIGHT: an expression handed down directly under the top level and put into `R=` fields (issue 2175's own sentence was said here), the exact name in braces, an expression of a top-level name, an expression of a name the top level handed down under itself (`VT=VT`), an expression at the top level itself, a FIELD's name that is a parameter's name (`W=7`), a comment and an `.include` path that hold the name: no comment line, nothing on the error output, each line as the step always wrote it" \
        [list $how [lrange [f_said $nl R1_X1] 0 1] $got [regexp -all -line {^\.include /models/W/all\.inc\s*$} $nl]] \
        [list ended {0 0} [list {R9 N 0 {W*2}} {R1_X1 N 0 R={(W*2)}} {R2_X1 N 0 R={(W*2)*2}} {R3_X1 N 0 {W*2}} {R4_X1 N 0 {G*2}} {R5_X1 N 0 {VT*2}} {M1_X1 N 0 N 0 NM L=4K W=7}] 1]

    # ---- issue 2247: a text that names ANOTHER field of its own instance line. The simulator reads
    # that field on the line; a flat netlist has no such line. Said at each line the text is put into.
    set SAME { The simulator reads such a name on that line in the hierarchical netlist; a flat netlist has no such line.}
    foreach {row what top subs inst line where} [list \
        S1 "directly under the top level (`RA=3k RB='RA*2'`), the block's resistor `{RB}`, the top level with a `.param RA` of its own (another value)" \
           "x1 N 0 blk RA=3k RB='RA*2'\n.param RA=1k" ".subckt blk A B RA=1k RB=1k\nR1 A B {RB}\n.ends" \
           R1_X1 {R1_X1 N 0 'RA*2'} \
           {instance R1_X1: the value takes RB, whose text was given on the instance line of X1 and names RA, another field of that line.} \
        S2 "the same with no `RA` at the top level (a name the simulator does not find)" \
           "x1 N 0 blk RA=3k RB='RA*2'" ".subckt blk A B RA=1k RB=1k\nR1 A B {RB}\n.ends" \
           R1_X1 {R1_X1 N 0 'RA*2'} \
           {instance R1_X1: the value takes RB, whose text was given on the instance line of X1 and names RA, another field of that line.} \
        S3 "a field that IS the other field's name (`W=2k VT=W`), the resistor `{VT}`" \
           "x1 N 0 blk W=2k VT=W\n.param W=5k" ".subckt blk A B W=1k VT=1k\nR1 A B {VT}\n.ends" \
           R1_X1 {R1_X1 N 0 W} \
           {instance R1_X1: the value takes VT, whose text was given on the instance line of X1 and names W, another field of that line.} \
        S3v "the same put into the bare value of a V line (`V1 A B {VT}`): said as the value" \
           "x1 N 0 blk W=2k VT=W\n.param W=5k" ".subckt blk A B W=1k VT=1k\nV1 A B {VT}\n.ends" \
           V1_X1 {V1_X1 N 0 W} \
           {instance V1_X1: the value takes VT, whose text was given on the instance line of X1 and names W, another field of that line.} \
        S5 "the text put into a device's `name=value` field (`W=WN`)" \
           "x1 N 0 blk WB=10u WN='WB*2'\n.param WB=1u" ".subckt blk A B WB=1u WN=1u\nM1 A A B B NM W=WN L=1U\n.ends" \
           M1_X1 {M1_X1 N N 0 0 NM W='WB*2' L=1U} \
           {instance M1_X1: the value of W takes WN, whose text was given on the instance line of X1 and names WB, another field of that line.} \
        S6 "the text handed on one level further down under another name (`Q=RB`): said where it is put in, with the instance whose line gave it" \
           "x1 N 0 mid RA=3k RB='RA*2'\n.param RA=1k" ".subckt mid A B RA=1k RB=1k\nx2 A B leaf Q=RB\n.ends\n.subckt leaf A B Q=1k\nR1 A B {Q}\n.ends" \
           R1_X1_X2 {R1_X1_X2 N 0 'RA*2'} \
           {instance R1_X1_X2: the value takes Q, whose text was given on the instance line of X1 and names RA, another field of that line.} \
        S7 "the text put into a field of a line that stays (an instance of a subcircuit the netlist does not define)" \
           "x1 N 0 blk RA=3k RB='RA*2'\n.param RA=1k" ".subckt blk A B RA=1k RB=1k\nX2 A B RPDK W=1 RR=RB\n.ends" \
           X2_X1 {X2_X1 N 0 RPDK W=1 RR='RA*2'} \
           {instance X2_X1: the value of RR takes RB, whose text was given on the instance line of X1 and names RA, another field of that line.} \
        S8 "one level down, the other field's name being also a parameter of the block around the line (`VT=W W=2k` inside a block placed with `W=3k`): the step puts the block's 3k in, the simulator reads the line's 2k" \
           "x1 N 0 mid W=3k\n.param W=7k" ".subckt mid A B W=1k\nx2 A B leaf VT=W W=2k\n.ends\n.subckt leaf A B W=1k VT=1k\nR1 A B {VT}\n.ends" \
           R1_X1_X2 {R1_X1_X2 N 0 3K} \
           {instance R1_X1_X2: the value takes VT, whose text was given on the instance line of X1_X2 and names W, another field of that line.}] {
        lassign [f_one $a $top $subs $inst] how nc ne ahead got first
        check "A2247-$row$t ($a) A FIELD THAT NAMES ANOTHER FIELD OF ITS OWN INSTANCE LINE, $what: the line is written as the step always wrote it, ONE comment line stands right ahead of it and names the place, the parameter, the instance whose line gave the text and the other field, and the error output has the sentence once" \
            [list $how $nc $ne $ahead $got $first] [list ended 1 1 [f_k $where$SAME] $line [f_s $where]]
    }
    # said exactly where THIS awk's flat netlist keeps the name: subst_param() puts the values in in the
    # order of the awk's own table, so of two crossed parameters the line keeps the other field's name
    # (read at the top level: said) or has the line's own value (the netlist is right: not said). The
    # first two decks have the same two names in the same order and cross them the other way round:
    # whatever the awk's order, one keeps the name and one does not.
    set got {} ; set exp {} ; set wrote {}
    foreach {xp res o} {{X=2k Y=X} Y X  {X=Y Y=2k} X Y  {VT=W W=2k} VT W} {
        lassign [f_one $a "x1 N 0 blk $xp\n.param X=5k Y=7k W=5k" ".subckt blk A B X=1k Y=1k W=1k VT=1k\nR1 A B R={$res}\n.ends" R1_X1] how nc ne ahead got1 first
        set where "instance R1_X1: the value of R takes $res, whose text was given on the instance line of X1 and names $o, another field of that line."
        set left [expr {$got1 eq "R1_X1 N 0 R={$o}"}]
        lappend wrote [expr {$left ? "left" : $got1 eq {R1_X1 N 0 R={2K}} ? "put in" : "NEITHER: $got1"}]
        lappend got [list $how $nc $ne $ahead $first]
        lappend exp [expr {$left ? [list ended 1 1 [f_k $where$SAME] [f_s $where]] : [list ended 0 0 {*--------BEGIN_X1->BLK} {}]}]
    }
    check "A2247-S4$t ($a) SAID EXACTLY WHERE THIS AWK'S FLAT NETLIST KEEPS THE NAME: two parameters of one block, one given the other's name by the place, the resistor `R={..}` (`X=2k Y=X` with `R={Y}`; `X=Y Y=2k` with `R={X}`; `VT=W W=2k` with `R={VT}`): where the line this awk wrote keeps the other field's name it has its comment line and the sentence, where it has the line's own 2K nothing is said; of the first two decks one is left and one is put in under any awk (this awk: [join $wrote {, }])" \
        [list $got [lsort -unique [lrange $wrote 0 1]]] [list $exp {left {put in}}]
    # ---- issue 2247: a text that names a parameter the PLACED block has by default and the line does
    # not give. The simulator takes the block's default for it; a flat netlist takes it from the block
    # around the line (where the field IS the name of a parameter that block was given) or from the top level.
    set DFLT { In the hierarchical netlist the simulator takes the default of the block for a parameter the line does not give; a flat netlist takes that name from the block around the line or from the top level.}
    foreach {row what top subs inst line where tail} [list \
        S9 "directly under the top level (`x1 N 0 blk RB='RA*2'`, the block `RA=1k RB=1k`, its resistor `{RB}`, the top level `.param RA=5k`)" \
           "x1 N 0 blk RB='RA*2'\n.param RA=5k" ".subckt blk A B RA=1k RB=1k\nR1 A B {RB}\n.ends" \
           R1_X1 {R1_X1 N 0 'RA*2'} \
           {instance R1_X1: the value takes RB, whose text was given on the instance line of X1 and names RA, a parameter of its block that the line does not give.} $DFLT \
        S9b "the same with no `RA` at the top level (a name the simulator does not find)" \
           "x1 N 0 blk RB='RA*2'" ".subckt blk A B RA=1k RB=1k\nR1 A B {RB}\n.ends" \
           R1_X1 {R1_X1 N 0 'RA*2'} \
           {instance R1_X1: the value takes RB, whose text was given on the instance line of X1 and names RA, a parameter of its block that the line does not give.} $DFLT \
        S9c "the instance one level down, in a block that has no parameter" \
           "x1 N 0 mid\n.param RA=5k" ".subckt mid A B\nx2 A B blk RB='RA*2'\n.ends\n.subckt blk A B RA=1k RB=1k\nR1 A B {RB}\n.ends" \
           R1_X1_X2 {R1_X1_X2 N 0 'RA*2'} \
           {instance R1_X1_X2: the value takes RB, whose text was given on the instance line of X1_X2 and names RA, a parameter of its block that the line does not give.} $DFLT \
        S9e "one level down, the name being also a parameter of the block around the line (`x2 A B blk RB=RA` inside a block placed with `RA=3k`): the step puts the 3k of the block around in, the simulator takes the placed block's default" \
           "x1 N 0 mid RA=3k\n.param RA=5k" ".subckt mid A B RA=7k\nx2 A B blk RB=RA\n.ends\n.subckt blk A B RA=1k RB=1k\nR1 A B {RB}\n.ends" \
           R1_X1_X2 {R1_X1_X2 N 0 3K} \
           {instance R1_X1_X2: the value takes RB, whose text was given on the instance line of X1_X2 and names RA, a parameter of its block that the line does not give.} $DFLT \
        S9d "a text that names both a field of the line and a parameter the line does not give (`RC=3k RB='RA*RC'`)" \
           "x1 N 0 blk RC=3k RB='RA*RC'\n.param RA=5k RC=1k" ".subckt blk A B RA=1k RB=1k RC=1k\nR1 A B {RB}\n.ends" \
           R1_X1 {R1_X1 N 0 'RA*RC'} \
           {instance R1_X1: the value takes RB, whose text was given on the instance line of X1 and names RC, another field of that line, and RA, a parameter of its block that the line does not give.} $SAME$DFLT] {
        lassign [f_one $a $top $subs $inst] how nc ne ahead got first
        check "A2247-$row$t ($a) A FIELD THAT NAMES A PARAMETER ITS BLOCK HAS BY DEFAULT AND THE LINE DOES NOT GIVE, $what: the line is written as the step always wrote it, ONE comment line stands right ahead of it and names the place, the parameter, the instance whose line gave the text and the name, and the error output has the sentence once" \
            [list $how $nc $ne $ahead $got $first] [list ended 1 1 [f_k $where$tail] $line [f_s $where]]
    }
    set got {}
    foreach {top line} [list "x1 N 0 blk RA=RA RB='RA*2'\n.param RA=5k" {R1_X1 N 0 'RA*2'} \
                             "x1 N 0 blk RB='G*2'\n.param G=5k" {R1_X1 N 0 'G*2'} \
                             "x1 N 0 blk RB='RB*2'\n.param RB=5k" {R1_X1 N 0 'RB*2'}] {
        lassign [f_one $a $top ".subckt blk A B RA=1k RB=1k\nR1 A B {RB}\n.ends" R1_X1] how nc ne ahead got1
        lappend got [list $how $nc $ne [expr {$got1 eq $line}]]
    }
    check "A2247-U5$t ($a) NOT SAID, the netlist is right: the line hands the top level's name down under itself beside the text that names it (`RA=RA RB='RA*2'`); a text of a name that is no parameter of the placed block (`RB='G*2'`); a field that names only itself (`RB='RB*2'`)" \
        $got [lrepeat 3 {ended 0 0 1}]
    set got {}
    foreach {top body line} [list "x1 N 0 blk W=W RR='W*2'\n.param W=5k" "R1 A B {RR}" {R1_X1 N 0 'W*2'} \
                                  "x1 N 0 blk RA=3k RB='RA*2'\n.param RA=1k" "R1 A B {RA}" {R1_X1 N 0 3K} \
                                  "x1 N 0 blk RA=3k RB='RB*2'\n.param RB=1k" "R1 A B {RB}" {R1_X1 N 0 'RB*2'}] {
        lassign [f_one $a $top ".subckt blk A B W=1k RR=1k RA=1k RB=1k\n$body\n.ends" R1_X1] how nc ne ahead got1
        lappend got [list $how $nc $ne $got1]
    }
    check "A2247-U4$t ($a) NOT SAID, the netlist is right: the other field hands the top level's name down under itself (`W=W RR='W*2'`); the text is put in nowhere (the block does not use `RB`); a field that names only itself (`RB='RB*2'`, the top level's RB)" \
        $got [list {ended 0 0 {R1_X1 N 0 'W*2'}} {ended 0 0 {R1_X1 N 0 3K}} {ended 0 0 {R1_X1 N 0 'RB*2'}}]
    # ---- issue 2247: where the flat netlist is right, nothing is said ----
    set got {}
    foreach form {RV={RV} RV='RV' {RV={ RV }}} {
        lassign [f_one $a "x1 N 0 blk $form\n.param RV=3k" ".subckt blk A B RV=1k\nR1 A B {RV*2}\nR2 A B R=RV\n.ends" R1_X1] how nc ne ahead got1
        lappend got [list $how $nc $ne $got1]
    }
    check "A2247-U1$t ($a) NOT SAID, the netlist is right: the top level hands a name down under itself written in braces, in quotes or with blanks (`RV={RV}`, `RV='RV'`, `RV={ RV }`): the name the block's lines keep is the top level's" \
        $got [lrepeat 3 {ended 0 0 {R1_X1 N 0 {RV*2}}}]
    set got {}
    foreach {body line} [list "X2 A B RPDK W=W RR='W*2'" {X2_X1 N 0 RPDK W=3K RR='W*2'} "X2 A B RPDK W=5k RR='W*2'" {X2_X1 N 0 RPDK W=5K RR='W*2'}] {
        lassign [f_one $a "x1 N 0 blk W=3k\n.param W=1k" ".subckt blk A B W=1k\n$body\n.ends" X2_X1] how nc ne ahead got1
        lappend got [list $how $nc $ne [expr {$got1 eq $line}]]
    }
    lassign [f_one $a "x1 N 0 blk W=3k RV=4k\n.param W=1k RV=1k" ".subckt blk A B W=1k RV=1k\nX2 A B RPDK W=5k RR='RV*2'\n.ends" X2_X1] how nc ne ahead
    check "A2247-U2$t ($a) NOT SAID, the netlist is right: a line that STAYS in the flat netlist (an instance of a subcircuit the netlist does not define) whose field names another field given on that line (`W=W RR='W*2'`, `W=5k RR='W*2'`): the simulator reads the line's own field, whatever the block's parameter is called. A name that is no field of that line is said as before (`RR='RV*2'`)" \
        [list $got [list $how $nc $ne $ahead]] [list [lrepeat 2 {ended 0 0 1}] [list ended 1 1 [f_c {instance X2_X1: the value of RR holds RV, a parameter of its block BLK.}]]]
    lassign [f_one $a "x1 N 0 blk RV=3k\n.param RV=1k" ".subckt blk A B RV=1k\nR1 A B {RV*2}\n.CONTROL\necho RV is here\nR7 A B {RV*2}\n.ENDC\n.control\necho RV again\n.endc\nR2 A B {RV*3}\n.ends" echo] how nc ne ahead got first nl
    check "A2247-U3$t ($a) NO COMMENT LINE INSIDE A CONTROL BLOCK of a block, written in capitals or in small letters: the two lines outside are said, and no line between `.CONTROL` and `.ENDC` or between `.control` and `.endc` has a comment line ahead of it" \
        [list $how $nc $ne [string trim $ahead] [regexp -all -line {^\*\* flat netlist: instance (R1_X1|R2_X1): the value holds RV, } $nl]] [list ended 2 1 .CONTROL 2]
    # ---- issue 2247: a multiplier, a default that is an expression, a `.param` line set twice ----
    lassign [f_one $a "x1 N 0 blk RV=3k M=2\n.param RV=1k" ".subckt blk A B RV=1k\nR1 A B {RV}\n.ends" R1_X1] how nc ne ahead got first nl
    set where {instance X1: its line gives the multiplier M=2, and its block BLK has no parameter M. The simulator multiplies the instance by it in the hierarchical netlist; a flat netlist does not carry it.}
    set got2 {}
    foreach {xp sp} {M=1 {} M=2 { M=3} M=1.0 {} M=1e0 {} M=1.5 {} M=1k {}} {
        lassign [f_one $a "x1 N 0 blk RV=3k $xp\n.param RV=1k" ".subckt blk A B RV=1k$sp\nR1 A B {RV}\n.ends" R1_X1] h2 nc2 ne2
        lappend got2 [list $h2 $nc2 $ne2]
    }
    check "A2247-M1$t ($a) A MULTIPLIER on the line of an instance that is expanded (`x1 N 0 blk RV=3k M=2`, the block has no parameter M): the flat netlist does not carry it; ONE comment line at the head of the instance (right after its BEGIN line) says so and the error output has the sentence once. Not said for `M=1`, nor where M is a parameter of the block; a multiplier is read as a number: `M=1.0` and `M=1e0` are one and are not said, `M=1.5` and `M=1k` are said" \
        [list $how $nc $ne $got $first [expr {[string first "*--------BEGIN_X1->BLK\n[f_k $where]\nR1_X1 " $nl] >= 0}] $got2] \
        [list ended 1 1 {R1_X1 N 0 3K} [f_s $where] 1 {{ended 0 0} {ended 0 0} {ended 0 0} {ended 0 0} {ended 1 1} {ended 1 1}}]
    lassign [f_one $a "x1 N 0 blk WB=10u\n.param WB=1u" ".subckt blk A B WB=1u WN={WB*2}\nM1 A A B B NM W=WN L=1U\n.ends" M1_X1] how nc ne ahead got first
    lassign [f_one $a "x1 N 0 blk WB=10u\n.param WB=1u" ".subckt blk A B WB=1u WN=2u\nM1 A A B B NM W=WN L=1U\n.ends" M1_X1] h2 nc2 ne2 a2 got2
    set where {instance M1_X1: the value of W holds WB, a parameter of its block BLK.}
    check "A2247-D1$t ($a) A DEFAULT of the block that is an expression of another of its parameters (`.subckt blk A B WB=1u WN={WB*2}`, placed with `WB=10u`, the device's `W=WN`): the step puts the default's text in, and the line then holds the block's parameter: ONE comment line ahead of it, the sentence once. A default that is a number is put in with nothing said" \
        [list $how $nc $ne $ahead $got $first [list $h2 $nc2 $ne2 $got2]] \
        [list ended 1 1 [f_c $where] {M1_X1 N N 0 0 NM W={WB*2} L=1U} [f_s $where] {ended 0 0 {M1_X1 N N 0 0 NM W=2U L=1U}}]
    set where {the line .PARAM inside instance X1: it sets KK, and another .param line of the netlist, at the top level or in another block, sets KK to another text. In a flat netlist both lines stand at the top level, and the simulator takes one of the two values for both.}
    lassign [f_one $a "x1 N M blk\nx2 M 0 blk\n.param KK=1k" ".subckt blk A B\n.param KK=5k\nR1 A B {KK}\n.ends" .PARAM] how nc ne ahead got first
    set got2 {}
    foreach {top subs} [list "x1 N 0 blk\n.param KK=5k" ".subckt blk A B\n.param KK=5k\nR1 A B {KK}\n.ends" \
                             "x1 N M blk\nx2 M 0 blk"   ".subckt blk A B\n.param KK=5k\nR1 A B {KK}\n.ends"] {
        lassign [f_one $a $top $subs .PARAM] h2 nc2 ne2
        lappend got2 [list $h2 $nc2 $ne2]
    }
    lassign [f_one $a "x1 N M blk\nx2 M 0 blk2" ".subckt blk A B\n.param KK=5k\nR1 A B {KK}\n.ends\n.subckt blk2 A B\n.param KK=2k\nR1 A B {KK}\n.ends" .PARAM] h3 nc3 ne3
    check "A2247-T1$t ($a) A `.param` LINE OF A BLOCK that sets a name the top level sets too, to another text (a block with no parameter of its own, placed twice): ONE comment line, ahead of the first such line, and the sentence once (once for a name). Not said where both lines give the same text, nor for one block placed twice; said where two blocks set the name to different texts" \
        [list $how $nc $ne $ahead $got $first $got2 [list $h3 $nc3 $ne3]] \
        [list ended 1 1 [f_k $where] {.PARAM KK=5K} [f_s $where] {{ended 0 0} {ended 0 0}} {ended 1 1}]
    set where {the line .PARAM inside instance X1: it sets DL, and another .param line of the netlist, at the top level or in another block, sets DL to another text. In a flat netlist both lines stand at the top level, and the simulator takes one of the two values for both.}
    set got2 {}
    foreach {b1 b2} [list ".param DL=5k\nR1 A B 3k" ".param DL=2k\nR1 A B 4k" \
                          ".param DL=5k\n* DL is the delay\nR1 A B 3k" ".param DL=2k\nR1 A B 4k" \
                          ".param DL=5k\nR1 A B 3k" ".param DL=2k\n.param RR=DL\nR1 A B {RR}" \
                          ".param DL=5k\nR1 A B 3k" ".param DL=2k\nR1 A B R={DL*2}" \
                          ".param DL=5k\nR1 A B 3k" ".param DL=2k\nR1 A B 4k\n.ends\n.subckt blkc A B DL=1k\nR1 A B 1k"] {
        lassign [f_one $a "x1 N M blka\nx2 M 0 blkb" ".subckt blka A B\n$b1\n.ends\n.subckt blkb A B\n$b2\n.ends" .PARAM] h2 nc2 ne2 ahead2
        lappend got2 [list $h2 $nc2 $ne2 [expr {$ahead2 eq [f_k $where]}]]
    }
    check "A2247-T2$t ($a) A `.param` NAME SET TWICE IS SAID ONLY WHERE A LINE READS IT: two blocks set `DL` to 5k and to 2k. No line reads `DL`: nothing is said (both lines stand at the top level and nobody takes the value); the name in a comment only: nothing is said; the name on the right of another `.param` line, or in a device's value: ONE comment line ahead of the first `.param` line that sets it, the sentence once; the name as a parameter another block has by default (`.subckt blkc A B DL=1k`: set there, not read): nothing is said" \
        $got2 {{ended 0 0 0} {ended 0 0 0} {ended 1 1 1} {ended 1 1 1} {ended 0 0 0}}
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
set d_p1 [f_put p1.txt "**.subckt p1\nI1 0 N 1m\nx1 N 0 blk W=3k\n.param W=1k\n**.ends\n.subckt blk A B W=1k\nR1 A B {W*2}\n.ends\n.end"]
set where {instance R1_X1: the value holds W, a parameter of its block BLK.}
## what proc netlist hands to the designer, counted; and the Command window's pane, where there is one
rename flat_netlist_say f2247_say_orig
set ::f2247_says {}
proc flat_netlist_say {txt} { lappend ::f2247_says $txt ; return [f2247_say_orig $txt] }
proc f_pane {} {
    if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} { return -1 }
    return [regexp -all {flat netlist: at one place this flat netlist can give the simulator another value than the hierarchical netlist does, or a name it does not find \(instance R1_X1\)} [.ciw.l.t get 1.0 end]]
}
set pane0 [f_pane]
## what Tcl writes on the error output meanwhile (where no pane can show the sentence)
rename puts f2247_puts
set ::f2247_err {}
proc puts {args} { if {[lindex $args 0] eq "stderr"} { lappend ::f2247_err [lindex $args end] } ; return [f2247_puts {*}$args] }
set r [pcall netlist $d_p1 noshow p_p1.spice]
rename puts {} ; rename f2247_puts puts
set pf [file join $nld p_p1.spice]
## the line breaker folds a long comment line with `*+`: unfolded here
set pnl [expr {[file exists $pf] ? [regsub -all {\n\*\+} [f_slurp $pf] {}] : "NO NETLIST"}]
check "F2175-P1 proc netlist with `Flat netlist` on, a block's value that holds the block's parameter (issue 2247): it comes back without an error, the file has the comment line right ahead of the device's line (the line as it was written), the designer is handed ONE sentence, once, and it is kept in flat_netlist_said" \
    [list [string match ERR:* $r] [lrange [f_said $pnl R1_X1] 0 3] $::f2247_says [expr {[info exists ::flat_netlist_said] ? $::flat_netlist_said : "NOT SAID"}]] \
    [list 0 [list 1 0 [f_c $where] {R1_X1 N 0 {W*2}}] [list [f_s $where]] [f_s $where]]
if {$pane0 < 0} {
    puts "skip: A2247-P1c the sentence in the Command window's pane (this run has no such pane: [expr {$have_x ? {the window was not made} : {no display}}]; the sentence then goes to the error output)"
} else {
    check "A2247-P1c the Command window's pane holds the sentence once more than before that Netlist" [expr {[f_pane] - $pane0}] 1
}
set seen [expr {$pane0 >= 0 && [winfo viewable .ciw.l.t]}]
check "A2247-P1d WHERE NO WINDOW CAN SHOW IT: the sentence is written on the error output once when there is no display, no Command window's pane, or the pane cannot be seen; and not there when the pane shows it (this run: [expr {$seen ? {the pane shows it} : {no pane in view}}])" \
    $::f2247_err [expr {$seen ? {} : [list [f_s $where]]}]
set ::flat_netlist 0 ; set ::f2247_says {}
unset -nocomplain ::flat_netlist_said
set r [pcall netlist $d_p1 noshow p_p1h.spice]
set pf [file join $nld p_p1h.spice]
set hnl [expr {[file exists $pf] ? [f_slurp $pf] : "NO NETLIST"}]
check "A2247-P1b THE CURE FOLLOWED (make the hierarchical netlist): `Flat netlist` off and the same text again: nothing is said, the file has no line of the flatten step, the block is there with its own line and the instance hands it `W=3k`" \
    [list [string match ERR:* $r] $::f2247_says [info exists ::flat_netlist_said] [regexp -all {flat netlist} $hnl] [regexp -all -nocase -line {^\.subckt blk\M} $hnl] [f_line $hnl R1] [f_line $hnl x1]] \
    [list 0 {} 0 0 1 {R1 A B {W*2}} {x1 N 0 blk W=3k}]
set ::flat_netlist 1
rename flat_netlist_say {} ; rename f2247_say_orig flat_netlist_say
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
# N: a SHEET made here (in the scratch folder: nothing of the tree is saved), netlisted by xschem
# itself with `Flat netlist` on: a block with one resistor `{RV*2}`, placed three times.
# ---------------------------------------------------------------------------
f_put n1_blk.sym [join {
    {v {xschem version=3.4.8RC file_version=1.3}} {G {}}
    "K {type=subcircuit\nformat=\"@name @pinlist @symname RV=@RV\"\ntemplate=\"name=x1 RV=1k\"\n}"
    {V {}} {S {}} {E {}}
    {L 4 -30 -20 30 -20 {}} {L 4 -30 20 30 20 {}} {L 4 -30 -20 -30 20 {}} {L 4 30 -20 30 20 {}}
    {B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}} {B 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}}
    {T {@symname} -25 -10 0 0 0.2 0.2 {}} {T {@name} -25 -35 0 0 0.2 0.2 {}}} \n]
f_put n1_blk.sch [join {
    {v {xschem version=3.4.8RC file_version=1.3}} {G {}} {K {}} {V {}} {S {}} {E {}}
    {C {devices/iopin.sym} -200 0 0 0 {name=pA lab=A}} {C {devices/iopin.sym} -200 40 0 0 {name=pB lab=B}}
    {C {devices/res.sym} 0 0 0 0 {name=R1 value=\{RV*2\} m=1}}
    {C {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=A}} {C {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=B}}} \n]
set n1sym [file join $tmp n1_blk.sym]
set n1top [f_put n1_top.sch [join [list \
    {v {xschem version=3.4.8RC file_version=1.3}} {G {}} {K {}} {V {}} {S {}} {E {}} \
    "C {$n1sym} 300 200 0 0 {name=x1 RV=3k}" {C {devices/lab_pin.sym} 260 200 0 0 {name=la0 lab=N}} {C {devices/lab_pin.sym} 340 200 0 0 {name=lb0 lab=M1}} \
    "C {$n1sym} 500 200 0 0 {name=x2 RV=5k}" {C {devices/lab_pin.sym} 460 200 0 0 {name=la1 lab=M1}} {C {devices/lab_pin.sym} 540 200 0 0 {name=lb1 lab=M2}} \
    "C {$n1sym} 700 200 0 0 {name=x3 RV=7k}" {C {devices/lab_pin.sym} 660 200 0 0 {name=la2 lab=M2}} {C {devices/lab_pin.sym} 740 200 0 0 {name=lb2 lab=0}} \
    {C {devices/isource.sym} 100 400 0 0 {name=I1 value=1m}} {C {devices/lab_pin.sym} 100 370 0 0 {name=l5 lab=0}} {C {devices/lab_pin.sym} 100 430 0 0 {name=l6 lab=N}} \
    {C {devices/code_shown.sym} 500 400 0 0 {name=s1 only_toplevel=false value=".param RV=1k"}}] \n]]
pcall xschem load $n1top
pcall xschem set netlist_type spice
set ::flat_netlist 1
unset -nocomplain ::flat_netlist_said
rename flat_netlist_say f2247_say_orig
set ::f2247_says {}
proc flat_netlist_say {txt} { lappend ::f2247_says $txt ; return [f2247_say_orig $txt] }
pcall xschem set netlist_name n1_flat.spice
set r [pcall xschem netlist]
rename flat_netlist_say {} ; rename f2247_say_orig flat_netlist_say
set nf [file join $nld n1_flat.spice]
## the line breaker folds a long comment line with `*+`: unfolded here
set nnl [expr {[file exists $nf] ? [regsub -all {\n\*\+} [f_slurp $nf] {}] : "NO NETLIST"}]
set where {instance R1_X1: the value holds RV, a parameter of its block N1_BLK.}
check "A2247-N1 THE PRODUCT'S OWN ROAD ON A SHEET: a sheet with one block placed three times, its resistor `{RV*2}`, `Flat netlist` on, `xschem netlist`: it comes back without an error; the file has three comment lines, one right ahead of each resistor's line (the line as the step always wrote it); the first of them (and only it) ends with the cure; the designer is handed ONE sentence, once, which gives the count 3, the first place and the cure by its menu entry, and it is kept in flat_netlist_said; the sheet is not marked changed" \
    [list [string match ERR:* $r] [lrange [f_said $nnl R1_X1] 0 3] [regexp -all -line {^\*\* flat netlist: instance R1_X[123]: the value holds RV, a parameter of its block N1_BLK\. } $nnl] [f_cures $nnl] $::f2247_says [expr {[info exists ::flat_netlist_said] ? $::flat_netlist_said : "NOT SAID"}] [pcall xschem get modified]] \
    [list 0 [list 3 0 [f_c $where] {R1_X1 N M1 {RV*2}}] 3 1 [list [f_s $where 3]] [f_s $where 3] 0]
set ::flat_netlist $flat0

# ---------------------------------------------------------------------------
# E: every sheet of the library. A control copy of the step holds the search from the beginning
# (the code before issue 2175) and puts a value in in the tree's own form (flat_put_in(), issue
# 2247); where the control ends, the tree's step gives the same text.
# ---------------------------------------------------------------------------
if {$have_x} {
    puts "skip: F2175-E1 E2 E3 E4 A2247-E5 E6 every sheet of the library against the control copy (this arm has a display: the library's sheets are loaded one after another only without one)"
} else {
    set OLDF "function subst_param(s, pa,     p, i, ss)\n{\n  for(p in pa) {\n    while(1) {\n      i = match(s, \"\[^a-zA-Z0-9_\]\" p \"\[^=a-zA-Z0-9_\]\")\n      ss = \"\"\n      if(i) {\n        ss = ss substr(s, 1, RSTART)\n        ss = ss flat_put_in(ss, pa\[p\], substr(s, RSTART + RLENGTH - 1))\n        ss = ss substr(s, RSTART + RLENGTH - 1)\n        s = ss\n      }\n      if(!i) {\n        break\n      }\n    }\n  }\n  return s\n}\n\n"
    set txt [f_slurp $FLATTEN]
    set i0 [string first "function subst_param(" $txt]
    set i1 [expr {$i0 < 0 ? -1 : [string first "\nfunction " $txt [expr {$i0 + 1}]]}]
    set made 0
    if {$i0 >= 0 && $i1 > $i0 && [string first $f_mark $txt] >= 0} {
        set CONTROL [f_put flatten_control.awk [string map [list $f_mark $f_nosay] "[string range $txt 0 [expr {$i0 - 1}]]$OLDF[string range $txt [expr {$i1 + 1}] end]"]]
        set made 1
    }
    check "F2175-E0 held: the control copy of the step was made (the tree's file with the search of subst_param() as it was, and with the comment line and the sentence of issue 2247 taken out)" $made 1
    if {$made} {
        lassign [f_run 5 [file join $tmp own.control.out] awk -f $CONTROL $d_own] how nl
        check "F2175-E1 the control is the old search: on the deck with `VTH=VTH` it does not end (cut at 5 s)" $how {DOES NOT END}
        set sheets {}
        foreach f [lsort [glob -nocomplain -directory [file join $repo xschem_library] -types f *.sch */*.sch */*/*.sch */*/*/*.sch]] { lappend sheets $f }
        set n 0 ; set same 0 ; set differ {} ; set stands {} ; set cstands {} ; set nosrc {} ; set says {} ; set deep {}
        set untrue {} ; set nread 0 ; set nhead 0 ; set twice {} ; set ends {} ; set nends 0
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
            ## the error output apart: merged, a sentence can land in the middle of a long text
            lassign [f_run_sep 60 [file join $tmp lib.new] awk -f $FLATTEN [file join $tmp lib.mid]] how new newerr
            if {$how ne "ended"} { lappend stands "$rel ($how)" ; continue }
            if {[regexp -line {is not expanded: } $new$newerr]} { lappend deep $rel }
            set ncom 0 ; set ncure 0 ; set cure1 0
            foreach l [split $new \n] {
                if {![regexp {^\*\* flat netlist: (instance|the line) } $l] || [regexp { is not expanded: } $l]} { continue }
                incr ncom
                if {[f_cures $l]} { incr ncure ; if {$ncom == 1} { set cure1 1 } }
            }
            set nerr [regexp -all -line {^flat netlist: at (one place|[0-9]+ places) } $newerr]
            if {$ncom || $nerr} {
                lappend says $rel
                ## the count the sentence gives is the count of the comment lines
                set N [expr {[regexp {^flat netlist: at ([0-9]+) places } $newerr -> N] ? $N : 1}]
                if {$nerr != 1 || !$ncom || $N != $ncom || [llength [split [string trim $newerr] \n]] != 1} { lappend untrue "$rel: $ncom comment lines, $nerr sentences, its count $N" }
                if {$ncure != 1 || !$cure1} { lappend untrue "$rel: $ncure comment lines end with the cure (the first: $cure1)" }
                ## the names a `.param` line of a block is said for (set twice, and read by a line)
                set tw {}
                foreach l [split $new \n] { if {[regexp {^\*\* flat netlist: the line \.PARAM inside instance \S+: it sets (\S+), and another \.param line } $l -> nm]} { lappend tw $nm } }
                if {[llength $tw]} { dict set twice [file rootname [file tail $rel]] [lsort $tw] }
                ## each comment line that stands ahead of ITS line: that line holds every name the
                ## comment gives, as a whole word (the head of an expanded instance has no line of its own)
                set prev {}
                foreach l [split $new \n] {
                    if {[regexp {^\*\* flat netlist: (?:instance (\S+)|the line (\S+) inside instance \S+)(?::.*)? holds (.*), (?:a parameter|parameters) of its block \S+\. } $prev -> inst word names]} {
                        if {[lindex [split [string trim $l]] 0] eq "$inst$word"} {
                            incr nread
                            foreach nm $names { if {![regexp "(^|\[^A-Za-z0-9_\])${nm}(\[^A-Za-z0-9_\]|\$)" $l]} { lappend untrue "$rel: `$nm` is not in: $l" } }
                        } else { incr nhead }
                    }
                    set prev $l
                }
            }
            lassign [f_run 5 [file join $tmp lib.old] awk -f $CONTROL [file join $tmp lib.mid]] how old
            if {$how ne "ended"} { lappend cstands $rel ; continue }
            if {[f_strip $new] eq $old} { incr same ; continue }
            ## the control has no rule for a name that ENDS a text (issue 2247): a sheet whose lines
            ## differ only there (the same head, up to the plain name the control's line ends with)
            set la [split [f_strip $new] \n] ; set lb [split $old \n] ; set k 0
            set only [expr {[llength $la] == [llength $lb]}]
            if {$only} {
                foreach x $la y $lb {
                    if {$x eq $y} { continue }
                    set y [string trimright $y]
                    if {![regexp {^(.*[^A-Za-z0-9_])[A-Za-z_][A-Za-z0-9_]*$} $y -> head] || [string first $head $x] != 0 || [string trimright $x] eq $y} { set only 0 ; break }
                    incr k
                }
            }
            if {$only && $k} { lappend ends [file rootname [file tail $rel]] ; incr nends $k } else { lappend differ $rel }
        }
        set ::f2175_run 1 ; set ::flat_netlist $flat0
        puts "note: F2175-E the library's sheets: $n; the same text from both: $same; the control did not end within 5 s on: $cstands"
        check "F2175-E2 every sheet of the library (more than a hundred are found): the tree's flatten step ends on each, and each handed its text to the step" \
            [list [expr {$n > 100}] $stands $nosrc] {1 {} {}}
        puts "note: F2175-E4 the sheets of the library whose flat netlist has the sentence of issue 2247 ([llength $says]): [lmap x $says {file rootname [file tail $x]}]; comment lines read against their line: $nread; at the head of an expanded instance: $nhead"
        check "F2175-E3 where the control ends, the tree's step writes the same text, byte for byte, once the comment lines of issue 2247 are taken out, but for the end of a line where the control left a plain name (row E6); and the control stands on `sr_flop`" \
            [list $differ [expr {[lsearch -exact $cstands xschem_library/examples/sr_flop.sch] >= 0}]] {{} 1}
        set named [lmap x $says {file rootname [file tail $x]}]
        check "F2175-E4 the library's sheets whose flat netlist reads a block's parameter at the top level say so (issue 2247): among them the two whose flat netlist both simulators refuse (`test_backannotated_subckt`, `solar_panel`), each has its comment lines (the first, and only it, ends with the cure) and ONE sentence whose count is the count of those lines, every comment line that stands ahead of its line names only words that line holds (some are read), and no sheet is as deep as the limit" \
            [list [expr {"test_backannotated_subckt" in $named}] [expr {"solar_panel" in $named}] $untrue [expr {$nread > 0}] $deep] {1 1 {} 1 {}}
        check "A2247-E5 A `.param` NAME SET TWICE, on the library's own sheets, is said only where a line reads the name: `0_examples_top` for `FREQU` and `VCC` and not for `DEL` (its `.param` lines set `DEL` to different texts and no line reads it); `tb_test_evaluated_param`, whose two blocks set `DEL` to 5 and to 2 while the sheet works the values out itself, has no such comment line" \
            [list [expr {[dict exists $twice 0_examples_top] ? [dict get $twice 0_examples_top] : "NOT SAID"}] [dict exists $twice tb_test_evaluated_param]] {{FREQU VCC} 0}
        puts "note: A2247-E6 the sheets of the library where a plain name that ends a line is put in ([llength $ends]): $ends; lines: $nends"
        check "A2247-E6 A PLAIN NAME THAT ENDS A FIELD IS PUT IN, on the library's own sheets: some sheets differ from the control only at the end of a line where the control left a plain name; among them `bus_keeper` and `LCC_instances` (the inverter `cmos_inv`, whose lines end with `L=LLP` and `L=LLN`), and neither has the sentence of issue 2247 any more" \
            [list [expr {$nends > 0}] [expr {"bus_keeper" in $ends}] [expr {"LCC_instances" in $ends}] [expr {"bus_keeper" in $named}] [expr {"LCC_instances" in $named}]] {1 1 1 0 0}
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
