# Issues 2287, 2288, 2289: A FLAT NETLIST HOLDS WHAT STANDS OUTSIDE THE CELLS, ITS TOP CELL IS THE
# ONE XSCHEM WRITES AS THE TOP, A `.model` OR `.func` OF ONE NAME IN TWO BLOCKS IS SAID, AND AN
# `.ic` LINE OF A BLOCK NAMES THE FLAT NODE.
#
# The flat netlist is the hierarchical one piped through src/flatten.awk (proc netlist,
# src/xschem.tcl). xschem writes text outside every cell: ahead of the top cell what a code block
# placed at the head holds, behind the cells the `.GLOBAL` lines, every code block placed at the
# end and every model a symbol carries. The step wrote the top cell and the cells it places and
# never a line outside them: the flat netlist of such a sheet ran another circuit, or none, with
# nothing said. And a `.subckt` written in a code block of the top level was taken for the top
# cell. Each row compares the flat netlist with the text the hierarchical netlist carries, and
# group S the figures of both netlists by a simulator.
#
# Every run of the step here stands under `timeout` (a blocking `exec` is beyond the suite's own
# watchdog), and a run that is cut is the row's named outcome.
#
# Groups: O what stands outside the cells (issue 2287); T the top cell (issue 2287); Y the POLY
# form of a controlled source in a block (issue 2287: the library's hpf_xschem needs it); M a
# `.model` or `.func` of one name in two blocks (issue 2288); I an `.ic` or `.nodeset` line of a
# block (issue 2289); V forms the hierarchical netlist reads and the flat one made a simulator
# refuse, read as another figure, or leave out of what it saves (issue 2289); S a simulator
# reads both netlists (skipped where no ngspice is found);
# P the product's own proc netlist; N the product's own road on four sheets of the library
# (loaded, never saved).
# Not rows here: an `.if` section left open at the end of a cell, and the stock simulator (the
# rows S run the one ngspice found on the PATH).
# Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_flat_netlist_outside_cells_2287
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
set tmp  [test_scratch flat2287]
set FLATTEN [file join $repo src flatten.awk]
set SPICE   [file join $repo src spice.awk]
set BRK     [file join $repo src break.awk]
## the limit of one run of the step, in seconds (a deck takes milliseconds)
set LIMIT 10
set have_timeout [expr {[auto_execok timeout] ne {}}]

proc k_slurp {p} { set f [open $p r] ; fconfigure $f -translation binary ; set d [read $f] ; close $f ; return $d }
## a deck of this suite, written into the scratch folder (no file is ever deleted here: a run
## writes over the file of the run before)
proc k_put {name body} {
    global tmp
    set f [file join $tmp $name]
    set fp [open $f w] ; puts $fp $body ; close $fp
    return $f
}
## the step alone on a deck under one awk: {how <the netlist> <the error output>}; how is ended,
## {DOES NOT END} or RAISED ...
proc k_flat {a deck} {
    global tmp FLATTEN LIMIT
    set out [file join $tmp k.$a.out] ; set er [file join $tmp k.$a.err]
    if {[catch {exec timeout $LIMIT $a -f $FLATTEN $deck > $out 2> $er} err]} {
        if {[lindex $::errorCode 0] eq "CHILDSTATUS" && [lindex $::errorCode 2] in {124 137}} { return [list {DOES NOT END} {} {}] }
        return [list "RAISED [string range $err 0 120]" {} {}]
    }
    return [list ended [k_slurp $out] [string trim [k_slurp $er]]]
}
## the lines of a netlist, blanks at their end taken off, the empty ones left out
proc k_text {nl} {
    set r {}
    foreach l [split $nl \n] { set l [string trimright $l] ; if {$l ne {}} { lappend r $l } }
    return $r
}
## the lines of a netlist that hold `word` in any case, whole (blanks at the end off)
proc k_lines {nl word} {
    set r {}
    foreach l [split $nl \n] { if {[string first [string tolower $word] [string tolower $l]] >= 0} { lappend r [string trimright $l] } }
    return $r
}
## the lines of a netlist that BEGIN with `word` in any case, whole (blanks at the end off)
proc k_begin {nl word} {
    set r {}
    foreach l [split $nl \n] { if {[string equal -nocase -length [string length $word] $word $l]} { lappend r [string trimright $l] } }
    return $r
}
## how many comment lines of the step a netlist holds, and the sentence on the error output cut
## to what a row reads: its count of places, the first place, the cure
proc k_said {nl er} {
    set n [regexp -all -line {^\*\* flat netlist: } $nl]
    set s {}
    if {[regexp {^flat netlist: at (one place|\d+ places) .*\((?:the first: )?([^)]*)\)\. .* (Cure: untick Options > Netlist format / Symbol mode > Flat netlist and make the netlist again\.)$} $er -> c w cure]} {
        set s [list $c $w $cure]
    } elseif {$er ne {}} { set s [list OTHER [string range $er 0 120]] }
    return [list $n $s]
}

if {!$have_timeout} {
    puts "skip: A2287 A2288 A2289 every row (no `timeout` program on this machine: the step is never run without a limit)"
} else {

set awks [list awk]
if {[auto_execok mawk] ne {}} { lappend awks mawk } else { puts "skip: A2287-*m A2288-*m A2289-*m the rows under mawk (no mawk on this machine)" }

set CELL "\n* expanding   symbol:  blk.sym # of pins=2\n** sym_path: /x/blk.sym\n** sch_path: /x/blk.sch\n.subckt blk A B\nR1 A B 1k TC1=0.01\n.ends\n"
set CURE "Cure: untick Options > Netlist format / Symbol mode > Flat netlist and make the netlist again."
## a file a line names: a folder with capitals in its name, in the scratch folder
set mdir [file join $tmp Models] ; file mkdir $mdir
set INC [file join $mdir Inc1.sub]
set fp [open $INC w] ; puts $fp ".subckt inc1 A B\nR1 A GG 3k\nR2 GG B 1k\n.ends" ; close $fp

foreach a $awks {
    set t [expr {$a eq "awk" ? "" : "m"}]

    # -----------------------------------------------------------------------
    # O: what stands outside the cells (issue 2287)
    # -----------------------------------------------------------------------
    set d [k_put o1.txt "** sch_path: /x/o1.sch\n**.subckt o1\nI1 0 N 1m\nx1 N 0 blk\n.param RV=1k\n**.ends\n$CELL\n.GLOBAL GG\n**** begin user architecture code\n* a note of the user\n.temp 127\n.param RV=3k\nR8 N 0 6k\n.model RM R(RSH=1k)\nx2 N 0 blk\n.control\n  print v(n)\n.endc\n**** end user architecture code\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-O1$t ($a) A CODE BLOCK PLACED AT THE END (a `.temp`, a second `.param`, a device, a model, an instance, the commands) and the `.GLOBAL` line xschem writes behind the cells: the flat netlist holds every line once, in its order, behind the top cell's lines; the instance is expanded, the commands keep their case, xschem's own comment lines of the cell are not written, one `.end` ends it, nothing is said" \
        [list $how [k_text $nl] $er] [list ended [list \
        "** O1 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->BLK" "R1_X1 N 0 1K TC1=0.01" "*--------END___X1->BLK" ".PARAM RV=1K" \
        ".GLOBAL GG" "**** BEGIN USER ARCHITECTURE CODE" "* A NOTE OF THE USER" ".TEMP 127" ".PARAM RV=3K" "R8 N 0 6K" ".MODEL RM R(RSH=1K)" \
        "*--------BEGIN_X2->BLK" "R1_X2 N 0 1K TC1=0.01" "*--------END___X2->BLK" ".control" "  print v(n)" ".endc" \
        "**** END USER ARCHITECTURE CODE" ".end"] {}]

    set d [k_put o2.txt "** sch_path: /x/o2.sch\n.param RK=3k\n* a note of the header\n.option TEMP=127\n**.subckt o2\nI1 0 N 1m\nR9 N 0 {RK}\n**.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-O2$t ($a) A CODE BLOCK PLACED AT THE HEAD (its lines stand ahead of the top cell): the flat netlist holds them ahead of the top cell's lines; a comment line there is not written" \
        [list $how [k_text $nl] $er] [list ended [list "** O2 flat netlist" ".PARAM RK=3K" ".OPTION TEMP=127" "I1 0 N 1M" "R9 N 0 {RK}" ".end"] {}]

    set d [k_put o3.txt "**.subckt o3\nI1 0 N 1m\nx1 N 0 mac\n**.ends\n**** begin user architecture code\n.subckt mac A B\nR1 A B 3k\n.ends\n.subckt nobody A B\nR1 A B 7k\n.ends\n.param ZZ=1\n**** end user architecture code\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-O3$t ($a) A `.subckt` WRITTEN IN A CODE BLOCK BEHIND THE CELLS: its instance is expanded as before, no `.subckt` pair is carried into the flat netlist (one that nothing places is not in it), and the line beside the pairs is written" \
        [list $how [k_text $nl] $er] [list ended [list "** O3 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->MAC" "R1_X1 N 0 3K" "*--------END___X1->MAC" \
        "**** BEGIN USER ARCHITECTURE CODE" ".PARAM ZZ=1" "**** END USER ARCHITECTURE CODE" ".end"] {}]

    set d [k_put o4.txt "**.subckt o4\nI1 0 N 1m\nx1 N 0 inc1\nR9 GG 0 1m\n**.ends\n\n* expanding   symbol:  inc1.sym # of pins=2\n** sym_path: /x/inc1.sym\n.include $INC\n\n.GLOBAL GG\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-O4$t ($a) A LINE THAT NAMES A FILE BETWEEN THE CELLS (the text a symbol carries for its block) and a `.GLOBAL` line: both are in the flat netlist, the path as it was written; the instance of the block that file holds stays an instance" \
        [list $how [k_text $nl] $er] [list ended [list "** O4 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->INC1" "X1 N 0  INC1" "*--------END___X1->INC1" "R9 GG 0 1M" ".include $INC" ".GLOBAL GG" ".end"] {}]

    set d [k_put o5.txt "**.subckt o5\nI1 0 N 1m\nR9 N 0 {RV}\n.param RV=1k\n**.ends\n**** begin user architecture code\n.end\n.param RV=3k\n**** end user architecture code\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-O5$t ($a) AN `.end` TYPED IN A CODE BLOCK BEHIND THE CELLS stays where it was typed, with the line behind it, as in the hierarchical netlist; the last line is the step's own `.end`" \
        [list $how [k_text $nl] $er] [list ended [list "** O5 flat netlist" "I1 0 N 1M" "R9 N 0 {RV}" ".PARAM RV=1K" "**** BEGIN USER ARCHITECTURE CODE" ".END" ".PARAM RV=3K" "**** END USER ARCHITECTURE CODE" ".end"] {}]

    set d [k_put o6.txt "** sch_path: /x/o6.sch\n**.subckt o6\n*.ipin N\nI1 0 N 1m\nx1 N 0 blk\n**** begin user architecture code\n\n.param RV=1k\n* a note\n**** end user architecture code\n**.ends\n$CELL\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-O6$t ($a) HELD: a netlist with nothing outside its cells but xschem's own comment lines, blank lines and `.end` gives the flat netlist it gave before, line for line" \
        [list $how [split [string trimright $nl] \n] $er] [list ended [list "** O6 flat netlist" "*.IPIN N " "I1 0 N 1M " "*--------BEGIN_X1->BLK" "R1_X1 N 0 1K TC1=0.01 " "*--------END___X1->BLK" \
        "**** BEGIN USER ARCHITECTURE CODE " " " ".PARAM RV=1K " "* A NOTE " "**** END USER ARCHITECTURE CODE " ".end"] {}]

    set d [k_put o7.txt "**.subckt o7\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\n.param K=1k\nR1 A B R=K\n.ends\n**** begin user architecture code\n.param K=2k\n**** end user architecture code\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-O7$t ($a) A `.param` LINE BEHIND THE CELLS that sets a name a block sets too, with another text: both stand at the top level of the flat netlist now, and that is said as for two blocks (one comment line at the block's line, one sentence)" \
        [list $how [k_begin $nl ".PARAM K="] [k_said $nl $er]] [list ended [list ".PARAM K=1K" ".PARAM K=2K"] [list 1 [list {one place} {the line .PARAM inside instance X1} $CURE]]]

    # -----------------------------------------------------------------------
    # T: the top cell (issue 2287)
    # -----------------------------------------------------------------------
    set d [k_put t1.txt "**.subckt t1\nI1 0 N 1m\nx1 N 0 mac\n**** begin user architecture code\n.subckt mac A B\nR1 A B 3k\n.ends\n.param RV=1k\n**** end user architecture code\n**.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-T1$t ($a) A `.subckt` WRITTEN IN A CODE BLOCK OF THE TOP CELL (a macro-model pasted into the sheet): the top cell is the one xschem wrote as the top, its lines are in the flat netlist, the instance of the macro-model is expanded" \
        [list $how [k_text $nl] $er] [list ended [list "** T1 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->MAC" "R1_X1 N 0 3K" "*--------END___X1->MAC" \
        "**** BEGIN USER ARCHITECTURE CODE" ".PARAM RV=1K" "**** END USER ARCHITECTURE CODE" ".end"] {}]

    set d [k_put t2.txt ".subckt mac A B\nR1 A B 3k\n.ends\n**.subckt t2\nI1 0 N 1m\nx1 N 0 mac\n**.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-T2$t ($a) A `.subckt` WRITTEN IN A CODE BLOCK PLACED AT THE HEAD (it stands ahead of the top cell): the top cell is still the one xschem wrote as the top" \
        [list $how [k_text $nl] $er] [list ended [list "** T2 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->MAC" "R1_X1 N 0 3K" "*--------END___X1->MAC" ".end"] {}]

    set d [k_put t3.txt ".subckt t3 N\nI1 0 N 1m\nx1 N 0 mac\n**** begin user architecture code\n.subckt mac A B\nx9 A B in2\n.ends\n.subckt in2 A B\nR1 A B 3k\n.ends\n**** end user architecture code\nR9 N 0 6k\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-T3$t ($a) THE TOP WRITTEN AS A `.subckt` (no stars) with two macro-models in its code block, one placing the other: the top cell is the first `.subckt` of the file, and a line of it behind the code block is still its own" \
        [list $how [k_text $nl] $er] [list ended [list "** T3 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->MAC" "*--------BEGIN_X1_X9->IN2" "R1_X1_X9 N 0 3K" "*--------END___X1_X9->IN2" "*--------END___X1->MAC" \
        "**** BEGIN USER ARCHITECTURE CODE" "**** END USER ARCHITECTURE CODE" "R9 N 0 6K" ".end"] {}]

    set d [k_put t4.txt ".subckt t4 N\nI1 0 N 1m\nx1 N 0 blk\n.ends\n.subckt blk A B\nR1 A B 3k\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-T4$t ($a) HELD: the top written as a `.subckt` (no stars) and one cell behind it: as before" \
        [list $how [k_text $nl] $er] [list ended [list "** T4 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->BLK" "R1_X1 N 0 3K" "*--------END___X1->BLK" ".end"] {}]

    set d [k_put t5.txt "** sch_path: /x/t5.sch\n**.subckt t5 M\n*.ipin M\nI1 0 N 1m\nxu N 0 t5\nR9 N 0 6k\nR8 M 0 1k\n.param K=1k\n**.ends\n\n* expanding   symbol:  other/t5.sym # of pins=2\n** sch_path: /y/t5.sch\n.subckt t5 A B\nR1 A M 3k\nR2 M B 3k\n.param K=2k\n.ic V(M)=1\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-T5$t ($a) A CELL OF THE DESIGN CALLED LIKE THE TOP SHEET (a block of another library with the sheet's name), the sheet with a pin M and the cell with an inner node M: the flat netlist is the top sheet's own lines, and the instance of that cell is expanded with its inner node and its `.ic` node named by the instance (before, the flat netlist was that cell's lines and nothing of the sheet)" \
        [list $how [k_text $nl] $er] [list ended [list "** T5 flat netlist" "*.IPIN M" "I1 0 N 1M" "*--------BEGIN_XU->T5" "R1_XU N XU_M 3K" "R2_XU XU_M 0 3K" ".PARAM K=2K" ".IC V(XU_M)=1" "*--------END___XU->T5" "R9 N 0 6K" "R8 M 0 1K" ".PARAM K=1K" ".end"] {}]

    # -----------------------------------------------------------------------
    # Y: the POLY form of a controlled source inside a block (issue 2287)
    # -----------------------------------------------------------------------
    set d [k_put y1.txt "**.subckt y1\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\nV1 A M 0\nR2 M B 3k\nE1 C 0 POLY(2) A M M B 0 1 1\nG1 A B POLY(1) M B 0 1m\nF1 A B POLY(1) V1 0 1\nH1 D 0 POLY(1) V1 0 1k\nE2 K 0 A B 2\nF2 A B V1 1\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2287-Y1$t ($a) THE POLY FORM OF AN E, G, F AND H SOURCE INSIDE A BLOCK: the word POLY(n) stays, the controlling nodes behind it get their flat names and the controlling sources their flat names (the word was taken for a node before, and the nodes behind it were left); HELD: the plain forms as before" \
        [list $how [lrange [k_text $nl] 3 end-2] $er] [list ended [list "V1_X1 N X1_M 0" "R2_X1 X1_M 0 3K" "E1_X1 X1_C 0 POLY(2) N X1_M X1_M 0 0 1 1" "G1_X1 N 0 POLY(1) X1_M 0 0 1M" \
        "F1_X1 N 0 POLY(1) V1_X1 0 1" "H1_X1 X1_D 0 POLY(1) V1_X1 0 1K" "E2_X1 X1_K 0 N 0 2" "F2_X1 N 0 V1_X1 1"] {}]

    # -----------------------------------------------------------------------
    # M: a `.model` or `.func` of one name in two blocks (issue 2288)
    # -----------------------------------------------------------------------
    set RM "R1 A B RM L=10u W=10u\n.model RM R(RSH=%s)"
    set d [k_put m1.txt "**.subckt m1\nI1 0 N 1m\nx1 N M blka\nx2 M 0 blkb\nx3 M 0 blka\n**.ends\n.subckt blka A B\n[format $RM 1k]\n.ends\n.subckt blkb A B\nR1 A B RM L=10u W=10u\n.model  RM  R( RSH = 1k )\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M1$t ($a) THE SAME `.model` LINE IN TWO BLOCKS, one of them placed twice (the second written with other blanks): the flat netlist holds the line once, and nothing is said" \
        [list $how [k_begin $nl ".MODEL"] [k_said $nl $er]] [list ended [list ".MODEL RM R(RSH=1K)"] {0 {}}]

    set d [k_put m2.txt "**.subckt m2\nI1 0 N 1m\nx1 N M blka\nx2 M 0 blkb\n**.ends\n.subckt blka A B\n[format $RM 1k]\n.ends\n.subckt blkb A B\n[format $RM 2k]\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M2$t ($a) A `.model` OF ONE NAME IN TWO BLOCKS WITH ANOTHER TEXT (each block reads its own in the hierarchical netlist; in the flat one both stand at the top level and one wins): both lines are written, each has a comment line ahead of it that names the instance, the model and what differs, and one sentence names the first place and the cure" \
        [list $how [k_text $nl] [k_said $nl $er]] [list ended [list "** M2 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->BLKA" "R1_X1 N M RM L=10U W=10U" \
        "** flat netlist: the line .MODEL inside instance X1: it sets the model RM, and another .model line of the netlist, at the top level or in another block, sets RM with another text. In the hierarchical netlist each block reads its own; in a flat netlist both lines stand at the top level, and the simulator takes one of the two for both. $CURE" \
        ".MODEL RM R(RSH=1K)" "*--------END___X1->BLKA" "*--------BEGIN_X2->BLKB" "R1_X2 M 0 RM L=10U W=10U" \
        "** flat netlist: the line .MODEL inside instance X2: it sets the model RM, and another .model line of the netlist, at the top level or in another block, sets RM with another text. In the hierarchical netlist each block reads its own; in a flat netlist both lines stand at the top level, and the simulator takes one of the two for both." \
        ".MODEL RM R(RSH=2K)" "*--------END___X2->BLKB" ".end"] [list 2 [list {2 places} {the line .MODEL inside instance X1} $CURE]]]

    set d [k_put m3.txt "**.subckt m3\nI1 0 N 1m\nx1 N M blka\nx2 M 0 blkb\nx3 M 0 blkc\n**.ends\n.subckt blka A B\nR1 A B R={F(1)}\n.func F(X) {X*1k}\n.ends\n.subckt blkb A B\nR1 A B R={F(1)}\n.func F(X) {X*2k}\n.ends\n.subckt blkc A B\nR1 A B R={F(2)}\n.func F(X) {X*1k}\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M3$t ($a) A `.func` OF ONE NAME IN THREE BLOCKS, two with the same text and one with another: said at each place such a line is written (the function, the instance), with one sentence" \
        [list $how [k_begin $nl ".FUNC"] [regexp -all -line {^\*\* flat netlist: the line \.FUNC inside instance X[123]: it sets the function F, and another \.func line} $nl] [k_said $nl $er]] \
        [list ended [list ".FUNC F(X) {X*1K}" ".FUNC F(X) {X*2K}" ".FUNC F(X) {X*1K}"] 3 [list 3 [list {3 places} {the line .FUNC inside instance X1} $CURE]]]

    set d [k_put m4.txt "**.subckt m4\nI1 0 N 1m\nx1 N M blka\nR9 M 0 RM L=10u W=10u\n.model RM R(RSH=2k)\n**.ends\n.subckt blka A B\n[format $RM 1k]\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M4$t ($a) A BLOCK'S `.model` AGAINST THE TOP LEVEL'S OWN of that name with another text: said at the block's line" \
        [list $how [k_begin $nl ".MODEL RM"] [k_said $nl $er]] [list ended [list ".MODEL RM R(RSH=1K)" ".MODEL RM R(RSH=2K)"] [list 1 [list {one place} {the line .MODEL inside instance X1} $CURE]]]

    set d [k_put m5.txt "**.subckt m5\nI1 0 N 1m\nx1 N M blka\nx2 M 0 blkb\n**.ends\n.subckt blka A B\nR1 A B 1k\n.model RM R(RSH=1k)\n.ends\n.subckt blkb A B\nR1 A B 2k\n.model RM R(RSH=2k)\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M5$t ($a) HELD: two blocks set a model of one name with another text and NO line reads that name: nothing is said (as for a `.param` nobody reads), both lines are written as before" \
        [list $how [k_begin $nl ".MODEL"] [k_said $nl $er]] [list ended [list ".MODEL RM R(RSH=1K)" ".MODEL RM R(RSH=2K)"] {0 {}}]

    set d [k_put m6.txt "**.subckt m6\nI1 0 N 1m\nx1 N M blk RV=1k\nx2 M 0 blk RV=2k\n**.ends\n.subckt blk A B RV=3k\nR1 A B RM L=10u W=10u\n.model RM R(RSH={RV})\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M6$t ($a) HELD: a `.model` line that holds a parameter of its block, the block placed twice: the line is written at each place with its comment line of issue 2247 (a line something is said about is not left out)" \
        [list $how [k_begin $nl ".MODEL RM"] [lindex [k_said $nl $er] 0]] [list ended [list ".MODEL RM R(RSH={RV})" ".MODEL RM R(RSH={RV})"] 2]

    # -----------------------------------------------------------------------
    # I: an `.ic` or `.nodeset` line of a block (issue 2289)
    # -----------------------------------------------------------------------
    set d [k_put i1.txt "**.subckt i1\nI1 0 N 1m\nx1 N K blk\nx2 K 0 blk\nR8 GG 0 1k\n.ic V( M )=3\n**.ends\n.subckt blk A B\nR1 A B 1k\nR2 A M 1\nC1 M B 1u\n.ic V(M)=3 V(A)=2\n.nodeset V(M)=1\n.ic V(GG)=0\n.ends\n.GLOBAL GG\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2289-I1$t ($a) AN `.ic` AND A `.nodeset` LINE INSIDE A BLOCK placed twice: each node inside V( ) gets the name the block's devices get for it (an inner node its flat name, a port the net it is tied to, a global node its own name); HELD: the top level's own line is as it was written; nothing is said" \
        [list $how [concat [k_begin $nl ".IC"] [k_begin $nl ".NODESET"]] [k_said $nl $er]] \
        [list ended [list ".IC V(X1_M)=3 V(N)=2" ".IC V(GG)=0" ".IC V(X2_M)=3 V(K)=2" ".IC V(GG)=0" ".IC V( M )=3" ".NODESET V(X1_M)=1" ".NODESET V(X2_M)=1"] {0 {}}]

    set d [k_put i2.txt "**.subckt i2\nI1 0 N 1m\nx1 N 0 blk RV=2\n**.ends\n.subckt blk A B RV=3\nR1 A B 1k\nR2 A M 1\nC1 M B 1u\n.ic V(M)=RV\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2289-I2$t ($a) AN `.ic` LINE OF A BLOCK WHOSE VALUE IS A PARAMETER OF THE BLOCK: the node gets its flat name, and the comment line of issue 2247 for the parameter still stands ahead of it" \
        [list $how [k_begin $nl ".IC"] [lindex [k_said $nl $er] 0]] [list ended [list ".IC V(X1_M)=RV"] 1]

    # -----------------------------------------------------------------------
    # V: forms the hierarchical netlist reads and the flat one made a simulator refuse (issue 2289)
    # -----------------------------------------------------------------------
    set got {}
    foreach {par body} [list \
        RV=3k "R1 A B R=RV*2" RV=3k "R1 A B R=RV*2 TC1=0" RV=1u "C1 A B C=RV*2" RV=3 "E1 A B VOL=RV*1" RV=3 "G1 B A CUR=RV*1m" \
        RV=3k "R1 A B R=RV+2k" RV=3k "R1 A B R=RV-1k" \
        RV=10u "M1 A A B B NM L=1u W=RV*2" RV=1 "R1 A B R=3k M=RV+1" \
        RV=3 "B1 A B V=RV*1" RV=3 "B1 B A I=RV*1m" RV=3k "R1 A B R=RV" RV=3k "R1 A B R={RV*2}" RV=3k "R1 A B R='RV*2'"] {
        set d [k_put v1.txt "**.subckt v1\nI1 0 N 1m\nx1 N 0 blk $par\n**.ends\n.subckt blk A B RV=1k\n$body\n.ends\n.end"]
        lassign [k_flat $a $d] how nl er
        lappend got [list $how [lindex [k_text $nl] 3] $er]
    }
    check "A2289-V1$t ($a) A NUMBER HANDED DOWN INTO `R=RV*2` (and `C=`, `VOL=`, `CUR=`), INTO A SUM AND A DIFFERENCE (`R=RV+2k`, `R=RV-1k`), INTO A LATER FIELD OF THE LINE (`L=1u W=RV*2`, `R=3k M=RV+1`): the number stands in round brackets, so the simulator reads the whole (it refused `R=3K*2`, `W=10U*2` and `M=1+1`, and it read `R=3K+2K` as 2K and `R=3K-1K` as -1K with nothing said); HELD: a B source's `V=` and `I=`, a value that is the name alone, a value in braces or quotes are as before" \
        $got [list {ended {R1_X1 N 0 R=(3K)*2} {}} {ended {R1_X1 N 0 R=(3K)*2 TC1=0} {}} {ended {C1_X1 N 0 C=(1U)*2} {}} {ended {E1_X1 N 0 VOL=(3)*1} {}} {ended {G1_X1 0 N CUR=(3)*1M} {}} {ended {R1_X1 N 0 R=(3K)+2K} {}} {ended {R1_X1 N 0 R=(3K)-1K} {}} \
        {ended {M1_X1 N N 0 0 NM L=1U W=(10U)*2} {}} {ended {R1_X1 N 0 R=3K M=(1)+1} {}} \
        {ended {B1_X1 N 0 V=3*1} {}} {ended {B1_X1 0 N I=3*1M} {}} {ended {R1_X1 N 0 R=3K} {}} {ended {R1_X1 N 0 R={3K*2}} {}} {ended {R1_X1 N 0 R='3K*2'} {}}]

    set got {}
    foreach {par body} [list RV=-G "R1 B A RV" RV=-G "V1 B A DC RV" RV=-G "V1 B A PULSE(0 RV 1n 1n 1n 1 2)" RV=-G "V1 B A PWL(0 0 1n RV )" RV=-3k "V1 B A DC RV" RV=-G "R1 A B R=RV"] {
        set d [k_put v2.txt "**.subckt v2\nI1 0 N 1m\nx1 N 0 blk $par\n.param G=1.5k\n**.ends\n.subckt blk A B RV=1k\n$body\n.ends\n.end"]
        lassign [k_flat $a $d] how nl er
        lappend got [list $how [lindex [k_text $nl] 3] $er]
    }
    check "A2289-V2$t ($a) A NAME WITH A SIGN HANDED DOWN (`RV=-G`) where the block has the parameter as a word (a resistor's value, a source's DC word, a point of a PULSE and of a PWL list): it stands in braces (bare it was refused); HELD: a number with a sign as a word, and `R=RV`, are as before" \
        $got [list {ended {R1_X1 0 N {-G}} {}} {ended {V1_X1 0 N DC {-G}} {}} {ended {V1_X1 0 N PULSE(0 {-G} 1N 1N 1N 1 2)} {}} {ended {V1_X1 0 N PWL(0 0 1N {-G} )} {}} {ended {V1_X1 0 N DC -3K} {}} {ended {R1_X1 N 0 R=-G} {}}]

    set NM ".model NM NMOS (LEVEL=1 VTO=0.5 KP=100u)"
    set got {}
    foreach {top par body} [list \
        "x1 N 0 blk DM=7\n.model DM D(IS=1e-12)" DM=5 "D1 A B DM" \
        "x1 N 0 blk NM=7" NM=5 "M1 A A B B NM L=1u W=20u\n$NM" \
        "x1 N 0 blk MOD=NM\n$NM" MOD=XX "M1 A A B B MOD L=1u W=20u" \
        "x1 N 0 blk DM=7" DM=5 "D1 A B DM"] {
        set d [k_put v3.txt "**.subckt v3\nI1 0 N 1m\n$top\n**.ends\n.subckt blk A B $par\n$body\n.ends\n.end"]
        lassign [k_flat $a $d] how nl er
        lappend got [list $how [lindex [k_text $nl] 3]]
    }
    check "A2289-V3$t ($a) A PARAMETER OF A BLOCK CALLED LIKE THE MODEL OF ITS DIODE OR MOSFET, where a `.model` line of the netlist sets that name: the device keeps the model's name, as both simulators read the hierarchical netlist (the parameter's value was put there and the line refused); HELD: a model's name handed down as a parameter is put in, and a name no `.model` line sets is the parameter, as before" \
        $got [list {ended {D1_X1 N 0 DM}} {ended {M1_X1 N N 0 0 NM L=1U W=20U}} {ended {M1_X1 N N 0 0 NM L=1U W=20U}} {ended {D1_X1 N 0 7}}]

    set d [k_put v4.txt "**.subckt v4\nI1 0 N 1m\nx1 N 0 blk\nV1 N K 0\nB9 K 0 I=I(V1)\n**.ends\n.subckt blk A B\nV1 A M 0\nR2 M B 6k\nB1 A B I=I(V1)\nE1 C 0 VOL=I(V1)*1k+PHI(V(A,B))\nF1 A B V1 1\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2289-V4$t ($a) A SOURCE OF A BLOCK READ AS I(V1) INSIDE AN EXPRESSION OF THAT BLOCK: it gets the name the source has in the flat netlist (the simulator stopped with `unknown controlling source v1`); HELD: a function whose name ends in I is not touched, an F source's controlling source as before, the top level's own line as it was written" \
        [list $how [lrange [k_text $nl] 3 7] [k_lines $nl "B9 "] $er] [list ended [list "V1_X1 N X1_M 0" "R2_X1 X1_M 0 6K" "B1_X1 N 0 I=I(V1_X1)" "E1_X1 X1_C 0 VOL=I(V1_X1)*1K+PHI(V(N,0))" "F1_X1 N 0 V1_X1 1"] [list "B9 K 0 I=I(V1)"] {}]

    set d [k_put v5.txt "**.subckt v5\nI1 0 N 1m\nx1 N 0 blk\nV1 N K 0\n.save I(V1)\n**.ends\n.subckt blk A B\nV1 A M 0\nR2 M B 6k\n.save I(V1) V(M)\n.print dc I(V1)\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2289-V5$t ($a) A `.save` OR `.print` LINE OF A BLOCK THAT NAMES A SOURCE OF THE BLOCK AS I(V1): the source's flat name, as in an expression (with the block's own name the simulator saved nothing and did not run the analysis); HELD: a node inside V( ) of that line as before, the top level's own line as it was written" \
        [list $how [k_begin $nl ".SAVE"] [k_begin $nl ".PRINT"] $er] [list ended [list ".SAVE I(V1_X1) V(X1_M)" ".SAVE I(V1)"] [list ".PRINT DC I(V1_X1)"] {}]

    # -----------------------------------------------------------------------
    # What "written once" leaves out and what it never does, a cell the sheet does not place
    # (issue 2288); `I( )` and `V( )` in a text of a block (issue 2289)
    # -----------------------------------------------------------------------
    set IFS ".if (SEL==1)\n.model RM R (RSH=500)\n.endif\n.if (SEL==2)\n.model RM R (RSH=500)\n.endif"
    set d [k_put m7.txt "**.subckt m7\nI1 0 N 1m\nR1 N 0 RM L=10u W=1u\n.param SEL=2\n$IFS\n.model RM R (RSH=100)\n**.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M7$t ($a) THE SAME `.model` LINE UNDER TWO CONDITIONS AT THE TOP LEVEL (two `.if` sections, a default line behind them): every line is written where it stands, as the hierarchical netlist has them (the second section had lost its line, and the default won: 1 V for 5 V with nothing said)" \
        [list $how [lrange [k_text $nl] 4 end-1] [k_said $nl $er]] [list ended [list ".IF (SEL==1)" ".MODEL RM R (RSH=500)" ".ENDIF" ".IF (SEL==2)" ".MODEL RM R (RSH=500)" ".ENDIF" ".MODEL RM R (RSH=100)"] {0 {}}]

    set d [k_put m8.txt "**.subckt m8\nI1 0 N 1m\nx1 N M blk\nx2 M 0 blk\n.param SEL=2\n**.ends\n.subckt blk A B\nR1 A B RM L=10u W=1u\n$IFS\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M8$t ($a) THE SAME `.model` LINE UNDER TWO CONDITIONS INSIDE A BLOCK placed twice: a line inside an `.if` section is never left out and never counts as written, so each instance has both sections whole (the flat netlist was refused: an empty section)" \
        [list $how [llength [k_begin $nl ".MODEL RM R (RSH=500)"]] [llength [k_begin $nl ".IF"]] [regexp -all {\.IF \(SEL==2\) *\n\.MODEL RM R \(RSH=500\) *\n\.ENDIF} $nl] [k_said $nl $er]] [list ended 4 4 2 {0 {}}]

    set IFN [string map {{.if (} {.if(}} $IFS]
    set d [k_put m11.txt "**.subckt m11\nI1 0 N 1m\nx1 N M blk\nx2 M 0 blk\n.param SEL=2\n**.ends\n.subckt blk A B\nR1 A B RM L=10u W=1u\n$IFN\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M11$t ($a) THE SAME, THE CONDITION WRITTEN RIGHT BEHIND THE WORD (`.if(SEL==1)`): such a line opens a section too, so the second instance has both sections whole (its two `.model` lines were left out and its sections stood empty)" \
        [list $how [llength [k_begin $nl ".MODEL RM R (RSH=500)"]] [llength [k_begin $nl ".IF("]] [regexp -all {\.IF\(SEL==2\) *\n\.MODEL RM R \(RSH=500\) *\n\.ENDIF} $nl] [k_said $nl $er]] [list ended 4 4 2 {0 {}}]

    set d [k_put m9.txt "**.subckt m9\nI1 0 N 1m\nx1 N M blk\nx2 M 0 blk\n.model RM R(RSH=1k)\n.model RM R(RSH=1k)\n**.ends\n.subckt blk A B\nR1 A B RM L=10u W=10u\n.model RM R(RSH=1k)\n.model RM R(RSH=1k)\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M9$t ($a) WRITTEN ONCE MEANS: NOT AGAIN FOR ANOTHER INSTANCE. Two equal `.model` lines of one cell stand both in its first instance, the second instance writes none, and the top level's own two equal lines are both written (lines by place: instance X1, instance X2, the top level)" \
        [list $how [k_text $nl] [k_said $nl $er]] [list ended [list "** M9 flat netlist" "I1 0 N 1M" "*--------BEGIN_X1->BLK" "R1_X1 N M RM L=10U W=10U" ".MODEL RM R(RSH=1K)" ".MODEL RM R(RSH=1K)" "*--------END___X1->BLK" \
        "*--------BEGIN_X2->BLK" "R1_X2 M 0 RM L=10U W=10U" "*--------END___X2->BLK" ".MODEL RM R(RSH=1K)" ".MODEL RM R(RSH=1K)" ".end"] {0 {}}]

    set d [k_put m10.txt "**.subckt m10\nI1 0 N 1m\nx1 N 0 blka\n**.ends\n.subckt blka A B\nR1 A B RM L=10u W=1u\n.model RM R (RSH=250)\n.ends\n.subckt blkb A B\nR1 A B RM L=10u W=1u\n.model RM R (RSH=400)\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M10$t ($a) A CELL THE SHEET DOES NOT PLACE SAYS NOTHING: another text of the model stands in a cell that is in the netlist text and is placed nowhere; the flat netlist holds ONE `.model` line, no comment line, no sentence (it said `another .model line of the netlist`: the library's buck_boost at every flat netlist)" \
        [list $how [k_begin $nl ".MODEL"] [k_said $nl $er]] [list ended [list ".MODEL RM R (RSH=250)"] {0 {}}]

    set d [k_put m12.txt "**.subckt m12\nI1 0 N 1m\nR0 N 0 1k\nx1 N 0 blk\n.control\nop\nprint v(n)\n.endc\n**.ends\n.subckt blk A B\nR1 A B 1k\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2288-M12$t ($a) A PLACED CELL WITH NO `.ends` (a `.subckt` typed into a code block without its end): the step ends with status 0 and the netlist is whole, its commands and its `.end` there (the search for the cells the sheet places read the missing end, and gawk died there with an internal error: the file was cut behind the instance's first marker line)" \
        [list $how [k_text $nl] $er] [list ended [list "** M12 flat netlist" "I1 0 N 1M" "R0 N 0 1K" "*--------BEGIN_X1->BLK" "*--------END___X1->BLK" ".control" "op" "print v(n)" ".endc" ".end"] {}]

    set MR {\.MODEL RM R \(RSH=500\) *\n}
    foreach {n what body re nm} [list \
        13 "an `.else`" ".if (SEL==1)\n.model RM R (RSH=500)\n.else\n.model RM R (RSH=500)\n.endif" "\\.IF \\(SEL==1\\) *\\n$MR\\.ELSE *\\n$MR\\.ENDIF" 4 \
        14 "an `.elseif`" ".if (SEL==1)\n.model RM R (RSH=500)\n.elseif (SEL==2)\n.model RM R (RSH=500)\n.endif" "\\.IF \\(SEL==1\\) *\\n$MR\\.ELSEIF \\(SEL==2\\) *\\n$MR\\.ENDIF" 4 \
        15 "a section inside a section" ".if (SEL>0)\n.if (SEL==2)\n.model RM R (RSH=500)\n.endif\n.endif" "\\.IF \\(SEL>0\\) *\\n\\.IF \\(SEL==2\\) *\\n$MR\\.ENDIF *\\n\\.ENDIF" 2] {
        set d [k_put m$n.txt "**.subckt m$n\nI1 0 N 1m\nx1 N M blk\nx2 M 0 blk\n.param SEL=2\n**.ends\n.subckt blk A B\nR1 A B RM L=10u W=1u\n$body\n.ends\n.end"]
        lassign [k_flat $a $d] how nl er
        check "A2288-M$n$t ($a) PIN (green when it was written): the same `.model` line in a block placed twice with $what: each instance has its section whole, nothing is said" \
            [list $how [llength [k_begin $nl ".MODEL RM R (RSH=500)"]] [regexp -all $re $nl] [k_said $nl $er]] [list ended $nm 2 {0 {}}]
    }

    set d [k_put v6.txt "**.subckt v6\nVTOP S 0 1\nRS S 0 1k\nx1 N 0 blk\n**.ends\n.subckt blk A B\nV1 A M 0\nVm\[1\] M K 0\nR2 K B 1.5k\nB1 A B V=I(VTOP)*2k+I(V1)*0\n.save I(VTOP) I(V1)\n.save I(Vm\[1\])\n.ends\n.end"]
    lassign [k_flat $a $d] how nl er
    check "A2289-V6$t ($a) `I( )` GETS THE FLAT NAME ONLY FOR A DEVICE OF THE CELL: a source of the top level read inside a block (in an expression, on a `.save` line) keeps its name, as before (it was given the instance's path and the simulator stopped: `unknown controlling source vtop_x1`); the block's own source gets its flat name, also one with a bracket in its name" \
        [list $how [k_lines $nl "B1_X1"] [k_begin $nl ".SAVE"] $er] [list ended [list "B1_X1 N 0 V=I(VTOP)*2K+I(V1_X1)*0"] [list ".SAVE I(VTOP) I(V1_X1)" ".SAVE I(VM\[1\]_X1)"] {}]

    set got {}
    foreach {par body} [list VOFS=0 "B1 A B I=V(VOFS)/2k" RV=2k "B1 A B I=V(RV,B)/RV" RV=2k "E1 A B VOL=V(A,RV)*RV" RV=2k "B1 A B I=V(A)/RV"] {
        set nm [lindex [split $par =] 0]
        set d [k_put v7.txt "**.subckt v7\nI1 0 N 1m\nx1 N 0 blk $par\n**.ends\n.subckt blk A B $nm=1\nR1 A $nm 1k\nR2 $nm B 1k\n$body\n.ends\n.end"]
        lassign [k_flat $a $d] how nl er
        lappend got [list $how [lindex [k_text $nl] end-2] [k_said $nl $er]]
    }
    check "A2289-V7$t ($a) A NODE CALLED LIKE A PARAMETER OF ITS BLOCK INSIDE `V( )`: the word is the node and gets the flat node's name, never the parameter's value (handed 0 the name became the ground: `I=V(0)/2K`, 2 V for 1.3333 V with nothing said); the same name outside `V( )` in that expression gets the value. NEVER SILENT: such a place has the comment line of issue 2247 for the name that stands in the field, and the netlist its sentence. HELD: an expression with no such node says nothing" \
        $got [list [list ended {B1_X1 N 0 I=V(X1_VOFS)/2K} [list 1 [list {one place} {instance B1_X1} $CURE]]] [list ended {B1_X1 N 0 I=V(X1_RV,0)/2K} [list 1 [list {one place} {instance B1_X1} $CURE]]] \
        [list ended {E1_X1 N 0 VOL=V(N,X1_RV)*2K} [list 1 [list {one place} {instance E1_X1} $CURE]]] {ended {B1_X1 N 0 I=V(N)/2K} {0 {}}}]
}

# ---------------------------------------------------------------------------
# S: a simulator reads both netlists of a deck: as it is written (the hierarchical netlist) and
# through the step. The figure is the voltage on node N, 1 mA into it.
# ---------------------------------------------------------------------------
set NG [lindex [auto_execok ngspice] 0]
## {hierarchical flat}: the deck's own text, and the text the step writes, each with `ctl` as
## its commands (the deck's last line is `.end`)
proc s_fig {body ctl} {
    global tmp FLATTEN BRK NG LIMIT
    set out [file join $tmp s.flat]
    if {[catch {exec timeout $LIMIT awk -f $FLATTEN [k_put s.txt "$body\n.end"] | timeout $LIMIT awk -f $BRK > $out 2> [file join $tmp s.err]} err]} { return [list RAISED [string range $err 0 80]] }
    set r {}
    foreach text [list $body [regsub {\n\.end\s*$} [string trimright [k_slurp $out]] {}]] {
        set log [file join $tmp s.log]
        catch {exec timeout 60 $NG -b [k_put s.cir "$text\n.control\n$ctl\n.endc\n.end"] > $log 2>@1}
        set slog [k_slurp $log]
        lappend r [expr {[regexp -line -nocase {^(?:v\(n\)|vres) += +(\S+)} $slog -> x] ? [format %.4g $x] : "NO VALUE: [string range [string trim $slog] end-120 end]"}]
    }
    return $r
}
if {$NG eq {}} {
    puts "skip: A2287-S* A2288-S* A2289-S* the figures of both netlists by a simulator (no ngspice on this machine's PATH)"
} else {
    set OP "op\nprint v(n)" ; set IC "tran 1u 2u\nmeas tran vres FIND v(n) AT=0"
    set END "**** begin user architecture code\n%s\n**** end user architecture code"
    set got {} ; set want {}
    foreach {what body ctl fig} [list \
        "a `.temp 127` behind the cells (a resistor with TC1=0.01 in a block)" "**.subckt s1\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n$CELL\n[format $END {.temp 127}]" $OP 2 \
        "a second `.param` behind the cells (the top level sets RV=1k, the block behind the cells RV=3k)" "**.subckt s2\nI1 0 N 1m\nR9 N 0 {RV*3}\n.param RV=1k\n**.ends\n[format $END {.param RV=3k}]" $OP 9 \
        "a device behind the cells" "**.subckt s3\nI1 0 N 1m\nR9 N 0 6k\n**.ends\n[format $END {R8 N 0 6k}]" $OP 3 \
        "a model behind the cells" "**.subckt s4\nI1 0 N 1m\nR9 N 0 RM L=30u W=10u\n**.ends\n[format $END {.model RM R(RSH=1k)}]" $OP 3 \
        "an `.ic` line behind the cells" "**.subckt s5\nI1 0 N 1m\nR9 N 0 1k\nC9 N 0 1u\n**.ends\n[format $END {.ic V(N)=3}]" $IC 3 \
        "an instance behind the cells" "**.subckt s6\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\nR1 A B 3k\n.ends\n[format $END {x2 N 0 blk}]" $OP 1.5 \
        "a `.GLOBAL` line and a block read from a file that uses the global node" "**.subckt s7\nI1 0 N 1m\nx1 N 0 inc1\nR9 GG 0 1m\n**.ends\n.include $INC\n.GLOBAL GG" $OP 3 \
        "a line ahead of the top cell" "** sch_path: /x/s8.sch\n.param RK=3k\n**.subckt s8\nI1 0 N 1m\nR9 N 0 {RK}\n**.ends" $OP 3 \
        "a `.subckt` in a code block of the top cell" "**.subckt s9\nI1 0 N 1m\nx1 N 0 mac\n[format $END ".subckt mac A B\nR1 A B 3k\n.ends"]\n**.ends" $OP 3 \
        "a cell of the design called like the top sheet" "**.subckt s17\nI1 0 N 1m\nxu N 0 s17\nR9 N 0 6k\n**.ends\n.subckt s17 A B\nR1 A M 3k\nR2 M B 3k\n.ends" $OP 3 \
        "the POLY form of an E source in a block" "**.subckt s10\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\nR1 A M 1k\nR4 M B 2k\nR2 C 0 1k\nE1 C 0 POLY(2) A M M B 0 1 1\nG1 A B C 0 1u\n.ends" $OP 2.991 \
        "the POLY form of an F source in a block" "**.subckt s11\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\nV1 A M 0\nR2 M B 6k\nF1 A B POLY(1) V1 0 1\n.ends" $OP 3] {
        lappend got [s_fig $body $ctl] ; lappend want [list $fig $fig]
    }
    check "A2287-S1 THE FLAT NETLIST GIVES THE HIERARCHICAL NETLIST'S FIGURE, each deck run by ngspice as it is written and as the flat netlist: a `.temp`, a second `.param`, a device, a model, an `.ic` line and an instance behind the cells, a `.GLOBAL` line, a line ahead of the top cell, a `.subckt` in a code block of the top cell, a cell called like the top sheet, the POLY form of an E and of an F source in a block" \
        $got $want
    set RMS "R1 A B RM L=10u W=10u\n.model RM R(RSH=1k)"
    check "A2288-S1 ONE COPY OF A `.model` LINE AT THE TOP LEVEL IS RIGHT: two blocks in series with the same line, and one block placed twice, run by ngspice as written and as the flat netlist" \
        [list [s_fig "**.subckt s12\nI1 0 N 1m\nx1 N M blka\nx2 M 0 blkb\n**.ends\n.subckt blka A B\n$RMS\n.ends\n.subckt blkb A B\n$RMS\n.ends" $OP] \
              [s_fig "**.subckt s13\nI1 0 N 1m\nx1 N M blka\nx2 M 0 blka\n**.ends\n.subckt blka A B\n$RMS\n.ends" $OP]] {{2 2} {2 2}}
    set ICB "R1 A B 1k\nR2 A M 1\nC1 M B 1u"
    check "A2289-S1 AN `.ic` LINE OF A BLOCK IS READ: on an inner node, on a port, and the block placed twice (two in series, 1.5 V on each), run by ngspice as written and as the flat netlist" \
        [list [s_fig "**.subckt s14\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\n$ICB\n.ic V(M)=3\n.ends" $IC] \
              [s_fig "**.subckt s15\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\nR1 A B 1k\nC1 A B 1u\n.ic V(A)=3\n.ends" $IC] \
              [s_fig "**.subckt s16\nI1 0 N 1m\nx1 N K blk\nx2 K 0 blk\n**.ends\n.subckt blk A B\n$ICB\n.ic V(M)=1.5\n.ends" $IC]] {{2.998 2.998} {3 3} {1.501 1.501}}
    check "A2289-S2 FORMS THE FLAT NETLIST MADE A SIMULATOR REFUSE give the hierarchical netlist's figure: a number handed down into `R=RV*2` and into `R=RV+2k` (that one was read, as 2 V for 5 V) and into a later field (`R=3k M=RV+1`), a name with a sign as a resistor's value, a parameter called like the diode's model, a block's `I(V1)` inside an expression" \
        [list [s_fig "**.subckt s18\nI1 0 N 1m\nx1 N 0 blk RV=3k\n**.ends\n.subckt blk A B RV=1k\nR1 A B R=RV*2\n.ends" $OP] \
              [s_fig "**.subckt s22\nI1 0 N 1m\nx1 N 0 blk RV=3k\n**.ends\n.subckt blk A B RV=1k\nR1 A B R=RV+2k\n.ends" $OP] \
              [s_fig "**.subckt s23\nI1 0 N 1m\nx1 N 0 blk RV=1\n**.ends\n.subckt blk A B RV=3\nR1 A B R=3k M=RV+1\n.ends" $OP] \
              [s_fig "**.subckt s19\nI1 0 N 1m\nx1 N 0 blk RV=-G\n.param G=1.5k\n**.ends\n.subckt blk A B RV=1k\nR1 B A RV\nR2 A B 1k\n.ends" $OP] \
              [s_fig "**.subckt s20\nI1 0 N 1m\nx1 N 0 blk DM=7\n.model DM D(IS=1e-12)\n**.ends\n.subckt blk A B DM=5\nD1 A B DM\n.ends" $OP] \
              [s_fig "**.subckt s21\nI1 0 N 1m\nx1 N 0 blk\n**.ends\n.subckt blk A B\nV1 A M 0\nR2 M B 6k\nB1 A B I=I(V1)\n.ends" $OP]] {{6 6} {5 5} {1.5 1.5} {3 3} {0.536 0.536} {3 3}}
    set IFS ".if (SEL==1)\n.model RM R (RSH=500)\n.endif\n.if (SEL==2)\n.model RM R (RSH=500)\n.endif"
    check "A2288-S2 THE SAME `.model` LINE UNDER TWO CONDITIONS gives the hierarchical netlist's figure: at the top level with a default line behind the sections (the flat netlist gave 1 V for 5 V), and inside a block (it was refused)" \
        [list [s_fig "**.subckt s24\nI1 0 N 1m\nR1 N 0 RM L=10u W=1u\n.param SEL=2\n$IFS\n.model RM R (RSH=100)\n**.ends" $OP] \
              [s_fig "**.subckt s25\nI1 0 N 1m\nx1 N 0 blk\n.param SEL=2\n**.ends\n.subckt blk A B\nR1 A B RM L=10u W=1u\n$IFS\n.ends" $OP]] {{5 5} {5 5}}
    check "A2289-S3 A NODE CALLED LIKE A PARAMETER INSIDE `V( )`, the parameter handed 0, gives the hierarchical netlist's figure (2 V for 1.333 V before); and a block that reads the current of a source of the top level is read from the flat netlist as before (-2 V; the simulator refuses the hierarchical netlist of that deck, so only the flat figure is held)" \
        [list [s_fig "**.subckt s26\nI1 0 N 1m\nx1 N 0 blk VOFS=0\n**.ends\n.subckt blk A B VOFS=1\nR1 A VOFS 1k\nR2 VOFS B 1k\nB1 A B I=V(VOFS)/2k\n.ends" $OP] \
              [lindex [s_fig "**.subckt s27\nVtop S 0 1\nRs S 0 1k\nx1 N 0 blk\n**.ends\n.subckt blk A B\nB1 A B V=I(Vtop)*2k\nR2 A B 1.5k\n.ends" $OP] 1]] {{1.333 1.333} -2}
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
set d [k_put p1.txt "** sch_path: /x/p1.sch\n**.subckt p1\nR9 N 0 {RV*3}\nI1 0 N 1m\n**** begin user architecture code\n.param RV=1k\n**** end user architecture code\n**.ends\n**** begin user architecture code\n.temp 127\n.param RV=3k\n.control\n  save all\n.endc\n**** end user architecture code\n.end"]
set r [pcall netlist $d noshow p_p1.spice]
set pf [file join $nld p_p1.spice]
set pnl [expr {[file exists $pf] ? [k_slurp $pf] : "NO NETLIST"}]
check "A2287-P1 proc netlist with `Flat netlist` on, a code block behind the cells: it comes back without an error, the file has the block's lines behind the top cell's, and nothing is said to the designer" \
    [list [string match ERR:* $r] [lrange [k_text $pnl] end-8 end] [info exists ::flat_netlist_said]] \
    [list 0 [list "**** END USER ARCHITECTURE CODE" "**** BEGIN USER ARCHITECTURE CODE" ".TEMP 127" ".PARAM RV=3K" ".control" "  save all" ".endc" "**** END USER ARCHITECTURE CODE" ".end"] 0]
unset -nocomplain ::flat_netlist_said
set d [k_put p2.txt "**.subckt p2\nI1 0 N 1m\nx1 N M blka\nx2 M 0 blkb\n**.ends\n.subckt blka A B\nR1 A B RM L=10u W=10u\n.model RM R(RSH=1k)\n.ends\n.subckt blkb A B\nR1 A B RM L=10u W=10u\n.model RM R(RSH=2k)\n.ends\n.end"]
set r [pcall netlist $d noshow p_p2.spice]
set said [expr {[info exists ::flat_netlist_said] ? $::flat_netlist_said : "NOTHING SAID"}]
check "A2288-P1 proc netlist with `Flat netlist` on, a `.model` of one name in two blocks with another text: it comes back without an error and the designer is told one sentence: how many places, the first place, how the comment lines are found, the cure" \
    [list [string match ERR:* $r] $said] \
    [list 0 "flat netlist: at 2 places this flat netlist can give the simulator another value than the hierarchical netlist does, or a name it does not find (the first: the line .MODEL inside instance X1). Each is marked by a comment line in the netlist file that begins with ** flat netlist: and says what differs there. $CURE"]
set ::flat_netlist $flat0

# ---------------------------------------------------------------------------
# N: the product's own road on four sheets of the library (loaded, netlisted into the scratch
# folder, never saved): flat and hierarchical.
# ---------------------------------------------------------------------------
## the lines of a netlist that begin with one of `words` (any case), in small letters, blanks
## squeezed, sorted: what both netlists of a sheet must share
proc n_dots {nl words} {
    set r {}
    foreach l [split $nl \n] {
        set l [string tolower [string trim [regsub -all {\s+} $l " "]]]
        regsub -all {\s*=\s*} $l "=" l
        foreach w $words { if {[string match "$w *" $l]} { lappend r $l ; break } }
    }
    return [lsort $r]
}
proc n_both {sheet} {
    global repo nld
    set n [file rootname [file tail $sheet]]
    set r {}
    lappend r [pcall xschem load [file join $repo xschem_library $sheet]]
    pcall xschem set netlist_type spice
    foreach {flat tag} {0 hier 1 flat} {
        set ::flat_netlist $flat
        pcall xschem set netlist_name ${n}_$tag.spice
        unset -nocomplain ::flat_netlist_said
        lappend r [string match ERR:* [pcall xschem netlist]]
        set f [file join $nld ${n}_$tag.spice]
        lappend r [expr {[file exists $f] ? [k_slurp $f] : "NO NETLIST"}]
    }
    lappend r [info exists ::flat_netlist_said] [pcall xschem get modified]
    return $r
}
set ab0 $::autosave_backup ; set ::autosave_backup 0
set DOTS {.model .include .ic .param .option .temp .global .ac .control .endc}
lassign [n_both ngspice/hpf_xschem.sch] ld e1 hnl e2 fnl said mod
set hpf_h $hnl ; set hpf_f $fnl
check "A2287-N1 THE LIBRARY'S hpf_xschem (a macro-model `.SUBCKT LM741` pasted into a code block of the sheet), netlisted by xschem flat: the flat netlist is the sheet's own (`** HPF_XSCHEM flat netlist`), it holds the sheet's devices, every `.model`, `.param`, `.GLOBAL`, `.ac` and command line the hierarchical netlist holds, the macro-model's POLY source with its flat nodes, and no `.subckt` line; nothing is said and the sheet is not marked changed" \
    [list $e1 $e2 [lindex [split $fnl \n] 0] [k_lines $fnl "v2 in"] [expr {[llength [n_dots $hnl $DOTS]] > 10}] [expr {[n_dots $fnl $DOTS] eq [n_dots $hnl $DOTS]}] \
          [k_lines $fnl "EOS_X1"] [k_lines $fnl ".subckt"] $said $mod] \
    [list 0 0 "** HPF_XSCHEM flat netlist" [list "V2 IN 0 AC 1"] 1 1 [list "EOS_X1 X1_7 PLUS POLY(1) X1_16 X1_49 1E-3 1"] {} 0 0]
lassign [n_both logic/test_ngspice.sch] ld e1 hnl e2 fnl said mod
set mh {} ; foreach l [n_dots $hnl {.model}] { lappend mh [lindex $l 1] }
set mf {} ; foreach l [n_dots $fnl {.model}] { lappend mf [lindex $l 1] }
check "A2287-N2 THE LIBRARY'S test_ngspice (its commands and the models its symbols carry stand behind the cells): the flat netlist sets every model the hierarchical netlist sets, and holds its `.include` line and its commands in their case" \
    [list $e1 $e2 [expr {[llength $mh] > 0}] [expr {$mf eq $mh}] [expr {[n_dots $fnl {.include .control .endc}] eq [n_dots $hnl {.include .control .endc}]}] [k_begin $fnl ".include"] [k_lines $fnl "eprvcd"] $said $mod] \
    [list 0 0 1 1 1 [list ".include stimuli_test_ngspice.cir"] [list "eprvcd A B Y_NAND  > zzzz.vcd"] 0 0]
lassign [n_both ngspice/boost.sch] ld e1 hnl e2 fnl said mod
check "A2287-N3 THE LIBRARY'S boost (a code block placed at the end with an `.ic` line, a `.param`, an `.include`, an `.option` and the commands, and two `.subckt` macro-models): the flat netlist holds those lines as the hierarchical one does, and no `.subckt` line" \
    [list $e1 $e2 [k_begin $fnl ".ic "] [k_begin $fnl ".param vcc"] [k_lines $fnl "stimuli_boost"] [k_lines $fnl "tran 0.02u"] [k_lines $fnl ".subckt"] $said $mod] \
    [list 0 0 [list ".IC V(DIODE)=12 V(BATT)=42"] [list ".PARAM VCC=12"] [list ".include stimuli_boost.cir"] [list "  tran 0.02u 5000u uic"] {} 0 0]
lassign [n_both ngspice_verilog_cosim/sar_adc.sch] ld e1 hnl e2 fnl said mod
set mh {} ; foreach l [n_dots $hnl {.model}] { lappend mh [lindex $l 1] }
set mf {} ; foreach l [n_dots $fnl {.model}] { lappend mf [lindex $l 1] }
check "A2287-N4 THE LIBRARY'S sar_adc (the models stand in a code block placed at the end): the flat netlist sets every model the hierarchical netlist sets (comparator among them)" \
    [list $e1 $e2 [expr {[llength $mh] > 0}] [expr {$mf eq $mh}] [expr {"comparator" in $mf}] $mod] [list 0 0 1 1 1 0]
set ::autosave_backup $ab0
set ::flat_netlist $flat0

if {$NG eq {}} {
    puts "skip: A2287-S2 the figures of both netlists of the library's hpf_xschem by a simulator (no ngspice on this machine's PATH)"
} else {
    ## both netlists of hpf_xschem with the sheet's own commands replaced by three figures of
    ## its AC analysis
    set got {}
    foreach nl [list $hpf_h $hpf_f] {
        regsub -nocase {\n[ \t]*\.control.*?\n[ \t]*\.endc} $nl {} nl
        regsub {\n\.end\s*$} [string trimright $nl] {} nl
        set log [file join $tmp hpf.log]
        catch {exec timeout 120 $NG -b [k_put hpf.cir "$nl\n.control\nrun\nmeas ac vres1 FIND vdb(out) AT=20\nmeas ac vres2 MAX vdb(out)\nmeas ac vres3 FIND vp(out) AT=20\n.endc\n.end"] > $log 2>@1}
        set v {}
        foreach {- x} [regexp -all -inline -line -nocase {^vres\d += +(\S+)} [k_slurp $log]] { lappend v [format %.5g $x] }
        lappend got $v
    }
    check "A2287-S2 THE LIBRARY'S hpf_xschem, FLAT AGAINST HIERARCHICAL BY A SIMULATOR: three figures of its AC analysis (the gain at 20 Hz, the largest gain, the phase at 20 Hz) are the same from both netlists" \
        [list [llength [lindex $got 0]] [expr {[lindex $got 0] eq [lindex $got 1]}]] {3 1}
}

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
