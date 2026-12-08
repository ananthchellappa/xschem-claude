# Issue 1972: THE EDITOR SAYS SO WHEN A TEXT OF A SYMBOL CANNOT BE WORKED OUT.
#
# A text of a symbol that starts with `tcleval(` is worked out at every redraw. A value with a
# brace that has no partner (m typed `2*{N`) stops that before anything runs: the text is
# drawn as nothing and, before this issue, nothing was said (issue 1944, Limits; row MS15 of
# test_sky130_multiplier_shown_1943 holds what is drawn). Now a sentence names the instance,
# the attribute and what to look for: whole in the Command window, short on the status line,
# once per instance and cause until the value or the sheet changes. What is drawn and what
# the netlist carries are as they were.
#
# Second pass (the reader's findings): the record of what was said has the SHEET in its key
# (UT12) and lets go of an instance's name when an instance is made under it (UT13); a sheet
# with many such texts says one sentence and ONE line with the count of the rest (UT11), and is
# not said again for being come back to (UT12); the file dialog's preview pane says nothing
# (UT14). Registered in hcases (no display) AND dcases (display): UT3 and UT14 need one.
#
# The rows read what a designer reads after the next thing they do: the Command window's text
# (display arm), the status line (`xschem get statusmsg`), and without a display the same
# sentence in ::text_unworked(msg), with ::text_unworked(count) the number said this session.
# A scratch sheet only; nothing of the tree is saved. Run:
#   tests/headless/run_suites.sh [--nogui] test_unworked_text_said_1972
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
set tmp  [test_scratch unworked1972]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]

proc ut_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
## the sheet is drawn: an export works out every text with or without a display; with one, the
## window is drawn too
proc ut_paint {} {
    global tmp have_x
    set svg [file join $tmp p.svg]
    catch {file delete $svg}
    pcall xschem unselect_all
    pcall xschem zoom_full
    pcall xschem print svg $svg
    if {$have_x} { pcall xschem redraw }
    ## the event loop comes to rest: a sheet's count line is said then (text_unworked_rest)
    update idletasks
    if {![file exists $svg]} { return {} }
    return [ut_slurp $svg]
}
proc ut_count {} { if {[info exists ::text_unworked(count)]} { return $::text_unworked(count) } ; return 0 }
proc ut_msg {} { if {[info exists ::text_unworked(msg)]} { return $::text_unworked(msg) } ; return {} }
proc ut_rests {} { if {[info exists ::text_unworked(rests)]} { return $::text_unworked(rests) } ; return 0 }
proc ut_rest {} { if {[info exists ::text_unworked(rest)]} { return $::text_unworked(rest) } ; return {} }
## a cell of the scratch library `t`: its sheet, and a symbol with no pins when asked for
proc ut_cell {cell lines {sym 0}} {
    global tmp
    set f [file join $tmp lib $cell schematic $cell.sch]
    file mkdir [file dirname $f]
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    foreach l $lines { puts $fp $l }
    close $fp
    if {$sym} {
        file mkdir [file join $tmp lib $cell symbol]
        set fp [open [file join $tmp lib $cell symbol $cell.sym] w]
        puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 -10 20 -10 {}"
        close $fp
    }
    return $f
}
proc ut_brief {} { if {[info exists ::text_unworked(brief)]} { return $::text_unworked(brief) } ; return {} }
## how many lines of the Command window are this sentence
proc ut_ciw {sentence} {
    if {![winfo exists .ciw.l.t]} { return "NO COMMAND WINDOW" }
    set n 0
    foreach l [split [.ciw.l.t get 1.0 end] \n] { if {$l eq $sentence} { incr n } }
    return $n
}
proc ut_sheet {name lines} {
    global tmp
    set f [file join $tmp lib t schematic $name]
    file mkdir [file dirname $f]
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    foreach l $lines { puts $fp $l }
    close $fp
    return $f
}
proc ut_netlist {} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].spice
    pcall xschem set netlist_name $name
    pcall xschem netlist
    set f [file join $::netlist_dir $name]
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [ut_slurp $f]
}
set nl_n 0
## the libraries: the scratch sheets' own, the tree's sky130 primitives and devices
set fp [open [file join $tmp library.defs] w]
puts $fp "DEFINE t [file join $tmp lib]"
puts $fp "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set NPN  "C {sky130_fd_pr/npn_05v5} %d 0 0 0 {name=%s\nmodel=npn_05v5_w1p00l2p00\nspiceprefix=X m=%s\n}"
set s1 [ut_sheet stray.sch [list \
    [format $NPN 0 QL1 "2*\\\{N"] \
    [format $NPN 300 QL2 4] \
    "C {sky130_fd_pr/pnp_05v5} 600 0 0 0 {name=QL3\nmodel=pnp_05v5_W3p40L3p40\nspiceprefix=X\n}"]]
set s2 [ut_sheet clean.sch [list [format $NPN 0 QC1 4] [format $NPN 300 QC2 1]]]
set s3 [ut_sheet res.sch [list \
    "C {sky130_fd_pr/res_high_po_0p35} 0 0 0 0 {name=RS1\nL=0.35\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=3\\\}}" \
    [format $NPN 300 QR2 4]]]
set s4 [ut_sheet quest.sch [list \
    "C {sky130_fd_pr/res_high_po_0p35} 0 0 0 0 {name=RQ1\nL=0.35\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=3\[}"]]

set SAY1 "QL1 on stray.sch: a text of its symbol cannot be worked out and is not drawn. The value of m, 2*\{N, has a brace without its partner: look for a stray \{ or \} there (select QL1 and press q); the attribute itself is kept as typed."
set BRIEF1 "Stray \{ or \} in m of QL1: a text of it is not drawn (see the Command window)"

# ---------------------------------------------------------------------------
# UT1: a sheet with nothing wrong says nothing
# ---------------------------------------------------------------------------
pcall xschem load $s2
set svg [ut_paint]
check "UT1 a sheet whose texts all work out says nothing, and its multiplier is drawn (the export reads m=4 once)" \
    [list [ut_count] [ut_msg] [regexp -all {>m=4<} $svg]] [list 0 {} 1]

# ---------------------------------------------------------------------------
# UT2: the stray brace is said: the instance, the attribute, the value, what to look for
# ---------------------------------------------------------------------------
if {$have_x && ![winfo exists .ciw.l.t]} { catch {ciw_create} }
pcall xschem load $s1
set svg [ut_paint]
check "UT2 a value of m with a stray brace: one sentence that names the instance, the attribute, the value and the sheet, the stray brace; a short form on the status line; one sentence for the sheet (the other npn and the pnp say none)" \
    [list [ut_count] [ut_msg] [ut_brief] [pcall xschem get statusmsg]] [list 1 $SAY1 $BRIEF1 $BRIEF1]

if {$have_x} {
    set at [.ciw.l.t search -exact -- $SAY1 1.0]
    check "UT3 the whole sentence is one line of the Command window, in its error colour" \
        [list [ut_ciw $SAY1] [expr {$at ne {} && [lsearch -exact [.ciw.l.t tag names $at] error] >= 0}]] {1 1}
} else {
    puts "skip: UT3 the Command window's line needs a display (the sentence itself is read in UT2)"
}

# ---------------------------------------------------------------------------
# UT4: once, not at every redraw
# ---------------------------------------------------------------------------
ut_paint ; ut_paint ; ut_paint
set got [list [ut_count]]
if {$have_x} { lappend got [ut_ciw $SAY1] } else { lappend got 1 }
check "UT4 three more redraws of the same sheet say nothing more" $got {1 1}

# ---------------------------------------------------------------------------
# UT5: what is drawn and what the netlist carries are as they were (held, not new)
# ---------------------------------------------------------------------------
set nl [ut_netlist]
check "UT5 held as it was: nothing of the value is drawn, the other npn's m=4 is, the attribute is as typed, the netlist line carries the value as typed, and the netlist says nothing more" \
    [list [regexp -all {>[^<]*2\*[^<]*<} $svg] [regexp -all {>m=4<} $svg] [pcall xschem getprop instance QL1 m] \
          [expr {[string first "sky130_fd_pr__npn_05v5_w1p00l2p00 m=2*\{N mult=2*\{N\n" $nl] >= 0}] [ut_count]] \
    [list 0 1 "2*\{N" 1 1]

# ---------------------------------------------------------------------------
# UT6: until the value changes
# ---------------------------------------------------------------------------
pcall xschem setprop instance QL1 m "3*\{K"
ut_paint ; ut_paint
set a [list [ut_count] [string match "QL1 on stray.sch: *The value of m, 3\\*\{K, has a brace without its partner*" [ut_msg]]]
pcall xschem setprop instance QL1 m 5
set svg [ut_paint]
lappend a [ut_count] [regexp -all {>m=5<} $svg]
pcall xschem setprop instance QL1 m "2*\{N"
ut_paint ; ut_paint
lappend a [ut_count] [ut_msg]
check "UT6 another stray value is said once (2 sentences so far); a value that works out is drawn and says nothing; the first stray value typed again is said again, once" \
    $a [list 2 1 2 1 3 $SAY1]

# ...and through the property form's own door (xschem apply_properties, what OK and Apply call)
## the door reads the form's Symbol field from the global `symbol`
set ::symbol sky130_fd_pr/npn_05v5 ; set ::no_change_attrs 0 ; set ::user_wants_copy_cell 0
set id [pcall xschem instance_id QL1]
set old [pcall xschem getprop instance QL1]
set whole [pcall xschem subst_tok $old m 6]
set a [list [pcall xschem apply_properties current $id $whole $old 1]]
set svg [ut_paint]
lappend a [ut_count] [regexp -all {>m=6<} $svg]
lappend a [pcall xschem apply_properties current $id $old $whole 1]
ut_paint ; ut_paint
lappend a [pcall xschem getprop instance QL1 m] [ut_count] [ut_msg]
check "UT6b the property form's door: the value made whole is drawn and says nothing; the stray value applied again is said again, once" \
    $a [list 1 3 1 1 "2*\{N" 4 $SAY1]

# ---------------------------------------------------------------------------
# UT7: until the sheet changes
# ---------------------------------------------------------------------------
set before [ut_count]
pcall xschem load $s2
ut_paint
set mid [ut_count]
pcall xschem load $s1
ut_paint ; ut_paint
check "UT7 another sheet says nothing; the sheet with the stray brace opened again says it again, once" \
    [list [expr {$mid - $before}] [expr {[ut_count] - $mid}] [ut_msg]] [list 0 1 $SAY1]

# ---------------------------------------------------------------------------
# UT8: a symbol with two texts that read the attribute says it once (the sky130 resistors)
# ---------------------------------------------------------------------------
set before [ut_count]
pcall xschem load $s3
ut_paint ; ut_paint
check "UT8 a resistor whose ns holds a stray closing brace loses its R= text and its ns text: one sentence, which names ns" \
    [list [expr {[ut_count] - $before}] [string match "RS1 on res.sch: *The value of ns, 3\}, has a brace without its partner: look for a stray \{ or \} there (select RS1 and press q)*" [ut_msg]] \
          [string match "Stray \{ or \} in ns of RS1:*" [pcall xschem get statusmsg]]] {1 1 1}

# ---------------------------------------------------------------------------
# UT9: a neighbour that must stay as it was: a stray BRACKET is worked out (the texts are
# drawn with the value as typed) and says nothing
# ---------------------------------------------------------------------------
set before [ut_count]
pcall xschem load $s4
set svg [ut_paint]
check "UT9 held as it was: a resistor whose ns holds a stray bracket draws its ns text as typed and says nothing" \
    [list [expr {[ut_count] - $before}] [regexp -all {>ns=3\[<} $svg]] {0 1}

# ---------------------------------------------------------------------------
# UT10: the other two sentences: a stray brace that is not in an attribute of the instance (the
# symbol's own default), and a text of the sheet itself
# ---------------------------------------------------------------------------
file mkdir [file join $tmp lib dflt symbol]
set fp [open [file join $tmp lib dflt symbol dflt.sym] w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 v=7\\\{\"}\nV {}\nS {}\nE {}"
puts $fp "L 4 -20 -10 20 -10 {}"
puts $fp "T {tcleval(v=@v )} -20 -30 0 0 0.2 0.2 {}"
close $fp
set s5 [ut_sheet dflt.sch [list "C {t/dflt} 0 0 0 0 {name=xd1}"]]
set s6 [ut_sheet sheettext.sch [list [format $NPN 0 QT1 4] "T {tcleval(a\\\{b)} 0 -200 0 0 0.4 0.4 {floater=1}"]]
set before [ut_count]
pcall xschem load $s5
ut_paint ; ut_paint
set a [list [expr {[ut_count] - $before}] [ut_msg] [pcall xschem get statusmsg]]
set before [ut_count]
pcall xschem load $s6
ut_paint ; ut_paint
lappend a [expr {[ut_count] - $before}] [ut_msg] [pcall xschem get statusmsg]
check "UT10 a stray brace in the symbol's own default names the instance and shows the text; a text of the sheet itself is named as such; once each" $a \
    [list 1 "xd1 on dflt.sch: a text of its symbol cannot be worked out and is not drawn: a brace in it has no partner. Look for a stray \{ or \} in an attribute of xd1 (select it and press q) or in the symbol's text: tcleval(v=7\{ )" \
          "Stray \{ or \} in a text of xd1: it is not drawn (see the Command window)" \
          1 "A text of the sheet sheettext.sch cannot be worked out and is not drawn: a brace in it has no partner. Look for a stray \{ or \} in: tcleval(a\{b)" \
          "Stray \{ or \} in a text of this sheet: it is not drawn (see the Command window)"]

# ---------------------------------------------------------------------------
# UT11: NO FLOOD. A sheet with fifty such texts says one sentence and one line with the count
# ---------------------------------------------------------------------------
set many {}
for {set i 0} {$i < 50} {incr i} { lappend many [format "C {sky130_fd_pr/npn_05v5} %d %d 0 0 {name=QF%d\nmodel=npn_05v5_w1p00l2p00\nspiceprefix=X m=2*\\\{N\n}" [expr {($i % 10) * 300}] [expr {($i / 10) * 300}] $i] }
set s7 [ut_cell many $many]
set REST "... and 49 more on many.sch: QF1, QF2, QF3 and 46 others. Each has a text that is not drawn for a stray \{ or \} in a value. Type text_unworked_list here to list them all with their values."
set c [ut_count] ; set r [ut_rests]
pcall xschem load $s7
ut_paint ; ut_paint ; ut_paint
set a [list [expr {[ut_count] - $c}] [expr {[ut_rests] - $r}] [string match "QF0 on many.sch: *" [ut_msg]] [ut_rest] \
            [string match "Stray \{ or \} in m of QF0:*" [pcall xschem get statusmsg]] \
            [regexp -all -line "^[string map {. \\.} $s7]: QF\[0-9\]+: m=2\\*\\\{N\$" [pcall text_unworked_list]]]
if {$have_x} { lappend a [ut_ciw $REST] [regexp -all -line {^QF[0-9]+ on many\.sch: } [.ciw.l.t get 1.0 end]] } else { lappend a 1 1 }
check "UT11 a sheet with fifty such texts: ONE sentence (the first, also on the status line) and ONE line with the count of the rest, the first three named and the command that lists them all; the list has the fifty; three redraws add nothing" \
    $a [list 1 1 1 $REST 1 50 1 1]
set c [ut_count] ; set r [ut_rests]
pcall xschem load $s7
ut_paint ; ut_paint
check "UT11 ...the sheet loaded again by a hand says the same two lines again, once" \
    [list [expr {[ut_count] - $c}] [expr {[ut_rests] - $r}] [ut_rest]] [list 1 1 $REST]

# ---------------------------------------------------------------------------
# UT12: the sheet is in the record's key. A netlist through two blocks that each hold Q1 and Q2
# with the value the top's Q1 was said for: one sentence and one count line PER SHEET; a second
# netlist, the way down and the way back up say nothing more
# ---------------------------------------------------------------------------
set blk [list [format $NPN 0 Q1 "2*\\\{N"] [format $NPN 300 Q2 "2*\\\{N"]]
ut_cell ba $blk 1 ; ut_cell bb $blk 1
set s8 [ut_cell top2 [list [format $NPN 0 Q1 "2*\\\{N"] "C {t/ba} 300 0 0 0 {name=xa}" "C {t/bb} 600 0 0 0 {name=xb}"]]
pcall xschem load $s8
ut_paint ; ut_paint
set a [list [string match "Q1 on top2.sch: *" [ut_msg]]]
set c [ut_count] ; set r [ut_rests]
set nl [ut_netlist] ; update idletasks
lappend a [regexp -all -line {^\.subckt b[ab]} $nl] [regexp -all -line {^XQ[12] .*m=2\*\{N} $nl] [expr {[ut_count] - $c}] [expr {[ut_rests] - $r}] \
          [string match "... and 1 more on b?.sch: Q2. It has a text that is not drawn for a stray*" [ut_rest]]
set c [ut_count] ; set r [ut_rests]
ut_netlist ; update idletasks ; ut_paint
lappend a [expr {[ut_count] - $c}] [expr {[ut_rests] - $r}]
pcall xschem unselect_all ; pcall xschem select instance xa
lappend a [pcall xschem descend] [file tail [pcall xschem get schname]]
ut_paint ; ut_paint
lappend a [expr {[ut_count] - $c}]
pcall xschem go_back
ut_paint ; ut_paint
lappend a [file tail [pcall xschem get schname]] [expr {[ut_count] - $c}] [expr {[ut_rests] - $r}]
check "UT12 a netlist through two blocks whose Q1 and Q2 hold the value the top's Q1 was said for: a sentence and a count line for each block's sheet; a second netlist, the way down into a block and the way back up say nothing more" \
    $a [list 1 2 5 2 2 1 0 0 1 ba.sch 0 top2.sch 0 0]

# ---------------------------------------------------------------------------
# UT15 (third pass): text_unworked_list answers for the sheet in the window it is typed for, each
# line with the sheet's whole file name; `all` answers for every sheet; a count line for a
# sheet that is not in the window names `text_unworked_list all`
# ---------------------------------------------------------------------------
set rest_blk [ut_rest]
set here [pcall xschem get schname]
set l0 [split [pcall text_unworked_list] \n]
set la [split [pcall text_unworked_list all] \n]
pcall xschem unselect_all ; pcall xschem select instance xa ; pcall xschem descend
set down [pcall xschem get schname]
set l1 [split [pcall text_unworked_list] \n]
pcall xschem go_back
set nb 0 ; foreach l $la { if {[string match "*/bb/schematic/bb.sch: Q?: m=2\*\{N" $l]} { incr nb } }
check "UT15 on the top the list is the top's one line, one level down the block's two, each with the sheet's whole file name; all lists every sheet's (the other block's two among them); the count line of a block that is not in the window names the all form" \
    [list [file tail $here] $l0 [file tail $down] $l1 [expr {[llength $la] > [llength $l0] + [llength $l1]}] $nb \
          [string match "*. Type text_unworked_list all here to list them all with their values." $rest_blk] \
          [string match "*. Type text_unworked_list here to list them all with their values." $REST]] \
    [list top2.sch [list "$here: Q1: m=2*\{N"] ba.sch [list "$down: Q1: m=2*\{N" "$down: Q2: m=2*\{N"] 1 2 1 1]

# ---------------------------------------------------------------------------
# UT13: a new instance under an old name is said: a copy, the copy deleted, a copy again
# ---------------------------------------------------------------------------
pcall xschem load $s1
ut_paint
set c [ut_count]
pcall xschem unselect_all ; pcall xschem select instance QL1 ; pcall xschem copy_objects 0 300
set n1 [pcall xschem getprop instance [expr {[pcall xschem get instances] - 1}] name]
ut_paint ; ut_paint
set a [list [expr {[ut_count] - $c}] [string match "$n1 on stray.sch: *" [ut_msg]]]
pcall xschem unselect_all ; pcall xschem select instance $n1 ; pcall xschem delete
ut_paint
pcall xschem unselect_all ; pcall xschem select instance QL1 ; pcall xschem copy_objects 0 300
set n2 [pcall xschem getprop instance [expr {[pcall xschem get instances] - 1}] name]
ut_paint ; ut_paint
lappend a [expr {$n1 eq $n2}] [expr {[ut_count] - $c}] [string match "$n2 on stray.sch: *" [ut_msg]]
check "UT13 a copy of the npn is said; the copy deleted and made again takes the same name and is said again, once" $a {1 1 1 2 1}

# ---------------------------------------------------------------------------
# UT14: the file dialog's preview pane says nothing about a file that is not open
# ---------------------------------------------------------------------------
if {$have_x} {
    pcall xschem load $s2
    ut_paint
    set c [ut_count] ; set r [ut_rests] ; set sb [pcall .statusbar.1 cget -text]
    set lines [llength [split [.ciw.l.t get 1.0 end] \n]]
    toplevel .ut14 ; frame .ut14.f -width 400 -height 300 ; pack .ut14.f ; update
    set made [pcall xschem preview_window create .ut14.f {}]
    set drew [pcall xschem preview_window draw .ut14.f $s7]
    update ; update idletasks
    set a [list [expr {[ut_count] - $c}] [expr {[ut_rests] - $r}] [expr {[pcall .statusbar.1 cget -text] eq $sb}] \
                [regexp -all {cannot be worked out|more on } [join [lrange [split [.ciw.l.t get 1.0 end] \n] [expr {$lines - 1}] end] \n]] \
                [file tail [pcall xschem get schname]]]
    pcall xschem preview_window close .ut14.f {} ; pcall xschem preview_window destroy .ut14.f {} ; destroy .ut14 ; update
    check "UT14 the preview pane drawing the fifty-text sheet (not open) says nothing: no sentence, no count line, nothing new in the Command window, the status line of the sheet in the window as it was" $a {0 0 1 0 clean.sch}
} else {
    puts "skip: UT14 the file dialog's preview pane needs a display"
}

# ---------------------------------------------------------------------------
# UT16 (third pass): the record of a tab goes when every tab is closed at once
# ---------------------------------------------------------------------------
if {$have_x} {
    pcall xschem load $s2
    ut_paint
    set w0 [pcall xschem get window_number]
    pcall xschem new_schematic create {} $s1 0
    ut_paint ; ut_paint
    set w1 [pcall xschem get window_number]
    set held [llength [array names ::text_unworked_said "$w1\n*"]]
    set mine [llength [split [pcall text_unworked_list] \n]]
    pcall xschem new_schematic destroy_all force
    update
    check "UT16 a second tab on the sheet with the stray brace has its own record (one instance, one line in its list); after every tab is closed at once (new_schematic destroy_all) nothing of that tab is on record and the first sheet is in the window" \
        [list [expr {$w1 ne $w0}] $held $mine [llength [array names ::text_unworked_said "$w1\n*"]] [file tail [pcall xschem get schname]]] {1 1 1 0 clean.sch}
} else {
    puts "skip: UT16 a second tab needs a display"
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
