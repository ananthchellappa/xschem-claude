# Issue 2091: A BLOCK WHOSE DEFINITION IS LEFT OUT OF THE NETLIST IS SAID.
#
# A block (a symbol of type subcircuit) whose `format` is worked out by `tcleval(` and holds a
# brace without its partner: the SPICE and Spectre netlists held no .subckt line, no body and
# no .ends for it, and for a stray closing brace nothing was said anywhere (the simulator then
# stops with `unknown subckt`, which names the instance line, not the symbol). Now a comment
# stands where the definition would, naming the block and its symbol; the block joins the
# netlist's ONE sentence (issue 1989's road), and the netlist's file says it at every door
# that asks it. A format that works out to nothing on purpose, and a symbol with no format,
# leave the block out in silence as before.
#
# The rows read what a designer reads after the netlist: the netlist's file, the status line,
# the Command window's text (display arm), and without a display the same sentence in
# ::netlist_unworked(msg), with ::netlist_unworked(count) the number said this session.
# Scratch sheets only; nothing of the tree is saved. Registered in hcases (no display) AND
# dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_block_definition_said_2091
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
set tmp  [test_scratch nlblock2091]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]

proc bd_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
proc bd_var {name} { if {[info exists ::$name]} { return [set ::$name] } ; return 0 }
proc bd_n {} { return [bd_var netlist_unworked(count)] }   ;# netlist sentences of the session
proc bd_msg {} { if {[info exists ::netlist_unworked(msg)]} { return $::netlist_unworked(msg) } ; return {} }
## what the netlist's FILE says it lacks, in the words of `form`, or {} (also on a build that
## has no such reader)
proc bd_fwhy {nlfile {form long}} {
    if {[llength [info commands netlist_unworked_file_why]]} { return [netlist_unworked_file_why $nlfile $form] }
    return {}
}
proc bd_put {cell view ext body} {
    global tmp
    set f [file join $tmp lib t $cell $view $cell.$ext]
    file mkdir [file dirname $f]
    set fp [open $f w] ; puts $fp $body ; close $fp
    return $f
}
## one netlist of the sheet in the window; answers its text (extra: flags of `xschem netlist`)
proc bd_netlist {{type spice} args} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist {*}$args
    update idletasks
    set f [file join $::netlist_dir $name]
    set ::bd_file $f
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [bd_slurp $f]
}
set nl_n 0
## the comment about the definition of block `blk`, whole (the line breaker continues a long
## SPICE comment on lines that start `*+`)
proc bd_comment {nl blk} {
    set ls [split $nl \n]
    for {set i 0} {$i < [llength $ls]} {incr i} {
        set l [lindex $ls $i]
        if {[string first "definition of block $blk," $l] < 0 || [string first {NOT IN THIS NETLIST} $l] < 0} continue
        while {[string range [lindex $ls [expr {$i + 1}]] 0 1] eq {*+}} { incr i ; append l [string range [lindex $ls $i] 2 end] }
        return $l
    }
    return {}
}
proc bd_marks {nl} { return [regexp -all {NOT IN THIS NETLIST} $nl] }
## how many lines open a definition of `blk` (SPICE .subckt, Spectre subckt, Verilog module, VHDL entity)
proc bd_defs {nl blk} { return [regexp -all -nocase -line "^\\s*(\\.subckt|subckt|module|entity)\\s+$blk\\M" $nl] }
## how many lines of the Command window are this sentence, and whether in the error colour
proc bd_ciw {sentence} {
    if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} { return - }
    set n 0 ; set red 0 ; set i 0
    foreach l [split [.ciw.l.t get 1.0 end] \n] {
        incr i
        if {$l ne $sentence} continue
        incr n
        if {[lsearch -exact [.ciw.l.t tag names $i.0] error] >= 0} { incr red }
    }
    return [list $n $red]
}

set fp [open [file join $tmp library.defs] w]
puts $fp "DEFINE t [file join $tmp lib t]"
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
catch {library_registry_reload}

set HDR "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {%s}\nV {}\nS {}\nE {}"
set BOX "L 4 -30 -20 30 -20 {}\nL 4 -30 20 30 20 {}\nL 4 -30 -20 -30 20 {}\nL 4 30 -20 30 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\nT {@symname} -25 -10 0 0 0.2 0.2 {}\nT {@name} -25 -35 0 0 0.2 0.2 {}"
set BODY "C {devices/iopin} -200 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -200 40 0 0 {name=p2 lab=B}\nC {devices/res} 0 0 0 0 {name=R1 value=1k m=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=B}"
## the block symbols: the format as it stands in the .sym file (`\}` there is a brace in memory)
proc bd_block {cell fmt {body {}}} {
    global HDR BOX BODY
    set k "type=subcircuit\n"
    if {$fmt ne {-}} { append k "format=\"$fmt\"\nspectre_format=\"$fmt\"\n" }
    append k "template=\"name=x1 m=1\"\n"
    bd_put $cell symbol sym "[format $HDR $k]\n$BOX"
    bd_put $cell schematic sch "[format $HDR {}]\n[expr {$body eq {} ? $BODY : $body}]"
}
bd_block blk_ok     {@name @pinlist @symname}
bd_block blk_close  {tcleval(@name @pinlist @symname m=@m\})}
bd_block blk_close2 {tcleval(@name @pinlist @symname m=@m\})}
bd_block blk_open   {tcleval(@name @pinlist @symname m=\{@m)}
bd_block blk_none   {tcleval([list])}
bd_block blk_nofmt  -
## a block that is left out on purpose (default_schematic=ignore) whose format has the stray brace too
bd_put blk_ign symbol sym "[format $HDR "type=subcircuit\nformat=\"tcleval(@name @pinlist @symname m=@m\\\})\"\ndefault_schematic=ignore\ntemplate=\"name=x1 m=1\"\n"]\n$BOX"
## a block that is right and holds a block whose format has the stray brace
bd_block outer {@name @pinlist @symname} \
    "C {devices/iopin} -200 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -200 40 0 0 {name=p2 lab=B}\nC {t/blk_close} 0 0 0 0 {name=x2 m=1}\nC {devices/lab_pin} -40 0 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 40 0 0 0 {name=l2 lab=B}"
## a top sheet: a source, the blocks named, a load
proc bd_top {name blocks {extra {}}} {
    global HDR
    set b "[format $HDR {}]\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {devices/res} 600 0 0 0 {name=R2 value=1k m=1}\nC {devices/lab_pin} 600 -30 0 0 {name=l5 lab=B}\nC {devices/lab_pin} 600 30 0 0 {name=l6 lab=0}"
    set i 0
    foreach blk $blocks {
        incr i
        set y [expr {200 * $i}]
        append b "\nC {t/$blk} 300 $y 0 0 {name=x$i m=1$extra}\nC {devices/lab_pin} 260 $y 0 0 {name=la$i lab=A}\nC {devices/lab_pin} 340 $y 0 0 {name=lb$i lab=B}"
    }
    return [bd_put $name schematic sch $b]
}
set s_ok    [bd_top top_ok    {blk_ok}]
set s_close [bd_top top_close {blk_close}]
set s_open  [bd_top top_open  {blk_open}]
set s_two   [bd_top top_two   {blk_close blk_ok blk_close2}]
set s_none  [bd_top top_none  {blk_none blk_nofmt blk_ign blk_ok}]
set s_in    [bd_top top_in    {outer}]
## the block with the stray brace, its one instance switched off for SPICE and for Spectre
set s_off   [bd_top top_off   {blk_close} " spice_ignore=true spectre_ignore=true"]

if {$have_x && ![winfo exists .ciw.l.t]} { catch {ciw_create} }
proc bd_cmt {lead blk} {
    return "$lead NOT IN THIS NETLIST: the definition of block $blk, symbol t/$blk. The format of the symbol cannot be worked out: a brace in it has no partner"
}
proc bd_say {what blk} {
    return "The netlist $what lacks the definition of block $blk: the format of its symbol, t/$blk, cannot be worked out, a brace in it has no partner. Look for a stray \{ or \} in the format attribute of that symbol (go down into the symbol from the block, correct it, save it and come back up), then netlist again. A comment in the netlist marks the place; the simulator does not get the definition of the block."
}
set BRIEF1 "The netlist lacks block blk_close: stray \{ or \} in its format (see the Command window)"

# ---------------------------------------------------------------------------
# BD1 (held): a block whose format is right: its definition is in the netlist, no comment,
# no sentence, in five formats
# ---------------------------------------------------------------------------
pcall xschem load $s_ok
set got {}
foreach type {spice spectre verilog vhdl tedax} {
    set n0 [bd_n]
    set nl [bd_netlist $type]
    lappend got [list $type [expr {$type eq {tedax} ? {-} : [bd_defs $nl blk_ok]}] [bd_marks $nl] [expr {[bd_n] - $n0}]]
}
check "BD1 held: a block whose format is right: one definition in the SPICE, Spectre, Verilog and VHDL netlists, no such comment and no sentence in five formats" \
    $got {{spice 1 0 0} {spectre 1 0 0} {verilog 1 0 0} {vhdl 1 0 0} {tedax - 0 0}}

# ---------------------------------------------------------------------------
# BD2: a stray closing brace in the format (the shape that said nothing at all): the comment
# where the definition would stand names the block and its symbol; the instance line is as it
# was; ONE sentence; the status line's short form; the Command window holds it once
# ---------------------------------------------------------------------------
pcall xschem load $s_close
pcall xschem statusmsg { }
set n0 [bd_n]
set nl [bd_netlist]
set f_close $::bd_file
check "BD2a the SPICE netlist of a block whose format has a stray closing brace: no .subckt line for it, a comment names the block and its symbol where the definition would stand, the instance line is as it was, and the comment holds no brace and no quote" \
    [list [bd_defs $nl blk_close] [bd_comment $nl blk_close] [bd_marks $nl] [regexp -all -line {^x1 A B blk_close} $nl] [regexp {[{}']} [bd_comment $nl blk_close]]] \
    [list 0 [bd_cmt * blk_close] 1 1 0]
check "BD2b at that netlist ONE sentence is said: it names the sheet, the block, its symbol and the cure; the status line holds its short form" \
    [list [expr {[bd_n] - $n0}] [bd_msg] [pcall xschem get statusmsg] [pcall xschem get statusmsg_hold]] \
    [list 1 [bd_say {of top_close.sch} blk_close] $BRIEF1 1]
if {$have_x} {
    check "BD2c the Command window holds that sentence once, in its error colour" \
        [bd_ciw [bd_say {of top_close.sch} blk_close]] {1 1}
} else {
    puts "skip: BD2c the Command window holds the sentence once, in its error colour (no display on this arm)"
}

# ---------------------------------------------------------------------------
# BD3: the netlist's FILE says it (what every door of ASE-L asks), in the five forms
# ---------------------------------------------------------------------------
set forms {}
foreach form {long brief campaign results export} { lappend forms [bd_fwhy $f_close $form] }
check "BD3 the netlist's file says what it lacks, in the five forms the doors use (the whole sentence with the file's name, the status line's, the Campaign form's note, the Campaign Results line, the export's last line)" \
    $forms [list \
      [bd_say [file tail $f_close] blk_close] \
      $BRIEF1 \
      "campaign: the netlist lacks the definition of block blk_close (a stray \{ or \} in the format of its symbol t/blk_close), and every point is run with it as it is (the Command window and the netlist's comments say why). Correct that (save what you change): Run Campaign writes the netlist anew" \
      "The netlist lacks the definition of block blk_close (a stray \{ or \} in the format of its symbol t/blk_close): these points were run with it as it is." \
      "the netlist lacks the definition of block blk_close (a stray \{ or \} in the format of its symbol t/blk_close): the exported circuit is as that netlist (the Command window and the netlist's comments say why). Correct that (save what you change) and export again."]

# ---------------------------------------------------------------------------
# BD4: Spectre says it in its own comment form; Verilog and VHDL write a block from its pins
# and hold its definition as before; tEDAx works nothing out: no comment, no sentence there
# ---------------------------------------------------------------------------
set got {}
set n0 [bd_n]
set nl [bd_netlist spectre]
lappend got [list spectre [bd_defs $nl blk_close] [bd_comment $nl blk_close] [expr {[bd_n] - $n0}]]
foreach type {verilog vhdl tedax} {
    set n0 [bd_n]
    set nl [bd_netlist $type]
    lappend got [list $type [expr {$type eq {tedax} ? {-} : [bd_defs $nl blk_close]}] [bd_marks $nl] [expr {[bd_n] - $n0}]]
}
check "BD4 the Spectre netlist holds the comment in its own comment form and says one sentence; the Verilog and VHDL netlists hold the block's definition as before and tEDAx works nothing out: no comment and no sentence there" \
    $got [list [list spectre 0 [bd_cmt // blk_close] 1] {verilog 1 0 0} {vhdl 1 0 0} {tedax - 0 0}]

# ---------------------------------------------------------------------------
# BD5: a stray opening brace: the instance line is missing too (issue 1989 says that); the
# block's definition joins the SAME sentence: one message for the netlist
# ---------------------------------------------------------------------------
pcall xschem load $s_open
set n0 [bd_n]
set nl [bd_netlist]
set m [bd_msg]
set also " Also: the netlist lacks the definition of block blk_open (a stray \{ or \} in the format of its symbol t/blk_open); a comment in the netlist marks each."
check "BD5 a stray opening brace: the comment of the instance line and the comment of the definition are both in the netlist, and ONE sentence is said: the device's words in full, then the block in a few words; the status line names the device" \
    [list [bd_defs $nl blk_open] [bd_comment $nl blk_open] [bd_marks $nl] [expr {[bd_n] - $n0}] \
          [string match {The netlist of top_open.sch lacks x1 on top_open.sch: *} $m] \
          [string range $m end-[expr {[string length $also] - 1}] end] \
          [pcall xschem get statusmsg]] \
    [list 0 [bd_cmt * blk_open] 2 1 1 $also "The netlist lacks x1: stray \{ or \} in its line (see the Command window)"]

# ---------------------------------------------------------------------------
# BD6 (held): a format that works out to nothing on purpose, a symbol with no format, and a
# symbol marked default_schematic=ignore (its format has the stray brace too): the block is
# left out in silence, as before
# ---------------------------------------------------------------------------
pcall xschem load $s_none
set n0 [bd_n]
set nl [bd_netlist]
check "BD6 held: a block whose format works out to nothing, a block symbol with no format and a block that is left out on purpose (default_schematic=ignore) are left out of the netlist with no comment and no sentence; the block beside them is defined" \
    [list [bd_defs $nl blk_none] [bd_defs $nl blk_nofmt] [bd_defs $nl blk_ign] [bd_defs $nl blk_ok] [bd_marks $nl] [expr {[bd_n] - $n0}] [bd_fwhy $::bd_file]] {0 0 0 1 0 0 {}}

# ---------------------------------------------------------------------------
# BD7: two such blocks: ONE sentence with the count; BD8: a block inside a block is named
# with its symbol's path in the library, in the top's one sentence
# ---------------------------------------------------------------------------
pcall xschem load $s_two
set n0 [bd_n]
set nl [bd_netlist]
check "BD7 two blocks whose format has a stray brace on one sheet: a comment for each, the third block defined, and ONE sentence with the count that names each block with its symbol" \
    [list [bd_marks $nl] [bd_defs $nl blk_ok] [expr {[bd_n] - $n0}] [bd_msg] [pcall xschem get statusmsg]] \
    [list 2 1 1 "The netlist of top_two.sch lacks the definitions of 2 blocks: blk_close (symbol t/blk_close), blk_close2 (symbol t/blk_close2). The format of each symbol cannot be worked out: a brace in it has no partner. Look for a stray \{ or \} in the format attribute of each symbol (go down into the symbol from its block, correct it, save it and come back up), then netlist again. A comment in the netlist marks each place (search it for NOT IN THIS NETLIST); the simulator does not get these definitions." \
      "The netlist lacks 2 blocks: stray \{ or \} in the format of each (see the Command window)"]
pcall xschem load $s_in
set n0 [bd_n]
set nl [bd_netlist]
check "BD8 a block inside a block: the outer block is defined, the inner one's comment stands in the netlist, and the top's ONE sentence names the inner block with its symbol's path" \
    [list [bd_defs $nl outer] [bd_defs $nl blk_close] [bd_comment $nl blk_close] [expr {[bd_n] - $n0}] [bd_msg]] \
    [list 1 0 [bd_cmt * blk_close] 1 [bd_say {of top_in.sch} blk_close]]

# ---------------------------------------------------------------------------
# BD9: a tool's own netlist (netlist -keep_symbols) holds the comment and says nothing;
# BD10: the cure the sentence names is followed (the symbol's format corrected and saved, the
# sheet loaded again, netlist): the definition is in the netlist, nothing is said, the file
# says nothing, and the short form is off the status line
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set n0 [bd_n]
set nl [bd_netlist spice -keep_symbols]
check "BD9 a tool's own netlist of the same sheet (netlist -keep_symbols): the comment is in its file and no sentence is said" \
    [list [bd_marks $nl] [expr {[bd_n] - $n0}]] {1 0}
set nl [bd_netlist]
set before [pcall xschem get statusmsg]
bd_block blk_close {tcleval(@name @pinlist @symname m=@m)}
pcall xschem load $s_close
set n0 [bd_n]
set nl [bd_netlist]
check "BD10 the cure followed (the stray brace taken out of the symbol's format, the symbol saved, the sheet loaded again), netlist: the block's definition is in the netlist, no comment, nothing said, the file says nothing, and the short form is off the status line" \
    [list $before [bd_defs $nl blk_close] [bd_marks $nl] [expr {[bd_n] - $n0}] [bd_fwhy $::bd_file] [string trim [pcall xschem get statusmsg]]] \
    [list $BRIEF1 1 0 0 {} {}]
bd_block blk_close {tcleval(@name @pinlist @symname m=@m\})}

# ---------------------------------------------------------------------------
# BD10b: the cure by the way the sentence words: down into the symbol from the block, the
# symbol's file written with the format corrected while down there, back up, netlist ONCE:
# the sheet has read the symbol again on the way up, so the definition and the instance line
# are both right and nothing is said. (A symbol saved from ANOTHER tab is read again by the
# sheet's next netlist only: the receipt has that, in the user's form.)
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set nl [bd_netlist]
set before [pcall xschem get statusmsg]
set down [pcall xschem descend_symbol -inst x1]
set insym [file tail [pcall xschem get schname]]
bd_block blk_close {@name @pinlist @symname}
pcall xschem go_back
set n0 [bd_n]
set nl [bd_netlist]
check "BD10b the cure by the way the sentence words (down into the symbol from the block, its format corrected and saved there, back up), then ONE netlist: the block's definition and its instance line are in the netlist, no comment, nothing said, and the short form is off the status line" \
    [list $before $down $insym [file tail [pcall xschem get schname]] [bd_defs $nl blk_close] [regexp -all -line {^x1 A B blk_close\s*$} $nl] [bd_marks $nl] [expr {[bd_n] - $n0}] [string trim [pcall xschem get statusmsg]]] \
    [list $BRIEF1 1 blk_close.sym top_close.sch 1 1 0 0 {}]
bd_block blk_close {tcleval(@name @pinlist @symname m=@m\})}

# ---------------------------------------------------------------------------
# BD11: every block in a file of its own (split_files): the sentence is said at the netlist
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set ::split_files 1
set n0 [bd_n]
set nl [bd_netlist]
set ::split_files 0
check "BD11 with every block in a file of its own (split_files) the netlist still says ONE sentence that names the block" \
    [list [expr {[bd_n] - $n0}] [bd_msg]] [list 1 [bd_say {of top_close.sch} blk_close]]

# ---------------------------------------------------------------------------
# BD12: a block that no line of the netlist uses (its one instance is switched off): nothing
# is said, no comment is written, the file answers nothing, in SPICE and in Spectre; with the
# instance switched on again it is said as before
# ---------------------------------------------------------------------------
pcall xschem load $s_off
pcall xschem statusmsg { }
set got {}
foreach type {spice spectre} {
    set n0 [bd_n]
    set nl [bd_netlist $type]
    lappend got [list $type [regexp -all -line {^x1\M} $nl] [bd_defs $nl blk_close] [bd_marks $nl] [expr {[bd_n] - $n0}] [bd_fwhy $::bd_file] [string trim [pcall xschem get statusmsg]]]
}
pcall xschem setprop instance x1 spice_ignore false
set n0 [bd_n]
set nl [bd_netlist]
check "BD12 a block with the stray brace whose one instance is switched off: the netlist holds no line of it, no comment, nothing is said, the file answers nothing and the status line is empty, in SPICE and in Spectre; with the instance switched on it is said as before" \
    [list $got [list [regexp -all -line {^x1 A B blk_close} $nl] [bd_marks $nl] [expr {[bd_n] - $n0}] [bd_msg] [pcall xschem get statusmsg]]] \
    [list {{spice 0 0 0 0 {} {}} {spectre 0 0 0 0 {} {}}} [list 1 1 1 [bd_say {of top_off.sch} blk_close] $BRIEF1]]
pcall xschem load $s_off   ;# (nothing of the sheet is saved)

## BD12b: the same block placed twice in the hierarchy, switched off on the top and live
## inside another block, in both orders of placing on the top. When the other block's sheet is
## netlisted first, the live line has named the block by the time its definition is reached;
## in the other order the definition is reached first, and the live line says it when it comes
foreach {name order off} {top_e1 {outer blk_close} x2 top_e2 {blk_close outer} x1} {
    set f [bd_top $name $order]
    set d [bd_slurp $f]
    set fp [open $f w] ; puts -nonewline $fp [string map [list "{name=$off m=1}" "{name=$off m=1 spice_ignore=true}"] $d] ; close $fp
    pcall xschem load $f
    set n0 [bd_n]
    set nl [bd_netlist]
    set e($name) [list [regexp -all -line {^x\d A B blk_close} $nl] [bd_defs $nl blk_close] [bd_comment $nl blk_close] [bd_marks $nl] [expr {[bd_n] - $n0}] [bd_msg]]
}
check "BD12b the block switched off on the top and live inside another block, placed after it or before it on the top: the one live instance line names it, so ONE comment is written and ONE sentence is said, in both orders" \
    [list $e(top_e1) $e(top_e2)] \
    [list [list 1 0 [bd_cmt * blk_close] 1 1 [bd_say {of top_e1.sch} blk_close]] [list 1 0 [bd_cmt * blk_close] 1 1 [bd_say {of top_e2.sch} blk_close]]]

# ---------------------------------------------------------------------------
# BD15: after an ordinary edit of the sheet. The netlister makes its list of symbols anew
# between the top sheet's lines and the definitions, so after a device was deleted the
# symbols have other numbers there: what a line named is kept by the cell's NAME. A live
# block with the stray brace, the load resistor deleted, netlist at once: said; the block's
# one instance switched off, the source deleted, netlist at once: nothing; the same after an
# undo of the delete; SPICE and Spectre. Nothing is saved.
# ---------------------------------------------------------------------------
set got {}
foreach type {spice spectre} {
    foreach {sheet victim} [list $s_close R2 $s_off V1 $s_in R2] {
        pcall xschem load $sheet
        set r [file rootname [file tail $sheet]]
        pcall xschem unselect_all ; pcall xschem select instance $victim ; pcall xschem delete
        set n0 [bd_n]
        set nl [bd_netlist $type]
        set a [list [regexp -all -line "^$victim\\M" $nl] [bd_marks $nl] [expr {[bd_n] - $n0}] [expr {[bd_fwhy $::bd_file] ne {}}]]
        pcall xschem undo
        set n0 [bd_n]
        set nl [bd_netlist $type]
        set b [list [regexp -all -line "^$victim\\M" $nl] [bd_marks $nl] [expr {[bd_n] - $n0}] [expr {[bd_fwhy $::bd_file] ne {}}]]
        pcall xschem set modified 0
        lappend got [list $type $r $a $b]
    }
}
check "BD15 a device deleted from the sheet and the netlist asked at once, then the delete undone and the netlist asked again: a live block with the stray brace is said both times (one comment, one sentence, the file answers), also when it sits one level down inside another block; a block whose one instance is switched off is not (no comment, nothing said, the file answers nothing); in SPICE and in Spectre" \
    $got {{spice top_close {0 1 1 1} {1 1 1 1}} {spice top_off {0 0 0 0} {1 0 0 0}} {spice top_in {0 1 1 1} {1 1 1 1}} {spectre top_close {0 1 1 1} {1 1 1 1}} {spectre top_off {0 0 0 0} {1 0 0 0}} {spectre top_in {0 1 1 1} {1 1 1 1}}}
## the same road (the load resistor deleted, the netlist asked at once) for a flat netlist and
## with every block in a file of its own: the sentence is said (neither has the comment)
set got {}
foreach v {flat_netlist split_files} {
    pcall xschem load $s_close
    pcall xschem unselect_all ; pcall xschem select instance R2 ; pcall xschem delete
    set ::$v 1
    set n0 [bd_n]
    set nl [bd_netlist]
    set ::$v 0
    lappend got [list $v [expr {[bd_n] - $n0}] [string match {The netlist of top_close.sch lacks the definition of block blk_close: *} [bd_msg]]]
    pcall xschem undo ; pcall xschem set modified 0
}
check "BD15b the same after a delete for a flat netlist and with every block in a file of its own: ONE sentence names the block" \
    $got {{flat_netlist 1 1} {split_files 1 1}}

# ---------------------------------------------------------------------------
# BD13: a flat netlist: the flattener keeps nothing of what stands between the definitions, so
# the comment is not in the file; the sentence is said once without the clause about the
# comment, and the file answers nothing
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set ::flat_netlist 1
set n0 [bd_n]
set nl [bd_netlist]
set flat [list [bd_marks $nl] [expr {[bd_n] - $n0}] [bd_msg] [bd_fwhy $::bd_file]]
set ::flat_netlist 0
check "BD13 a flat netlist of a block with the stray brace: no comment is in the file, ONE sentence is said and it does not say that a comment marks the place, and the file answers nothing" \
    $flat [list 0 1 "The netlist of top_close.sch lacks the definition of block blk_close: the format of its symbol, t/blk_close, cannot be worked out, a brace in it has no partner. Look for a stray \{ or \} in the format attribute of that symbol (go down into the symbol from the block, correct it, save it and come back up), then netlist again. The simulator does not get the definition of the block." {}]

# ---------------------------------------------------------------------------
# BD14 (display): the short form with a name of twelve letters is in view whole in the
# status line of a window as wide as the one that opens at 1366x768 (1110 pixels): the text
# is measured in the label's own font against the label's width
# ---------------------------------------------------------------------------
if {$have_x && [winfo exists .statusbar.1]} {
    set g0 [wm geometry .]
    wm geometry . 1110x713 ; update
    for {set i 0} {$i < 40 && [winfo width .] != 1110} {incr i} { after 50 ; update }
    set lw [winfo width .statusbar.1]
    foreach o {-bd -padx -highlightthickness} { catch { set lw [expr {$lw - 2 * [.statusbar.1 cget $o]}] } }
    set got {}
    foreach devs [list [list {abcdefghijkl t/abcdefghijkl {} {} {} block}] [list {abcdefghijkl t/abcdefghijkl {} {} {} block} {b2 t/b2 {} {} {} block}]] {
        set t [netlist_unworked_words_for {} $devs brief]
        set tw [font measure [.statusbar.1 cget -font] $t]
        puts "note: BD14 window [winfo width .] px wide, the label has $lw px for text, the short form needs $tw px: $t"
        lappend got [list [expr {$tw <= $lw}] [string match {The netlist lacks *(see the Command window)} $t]]
    }
    check "BD14 the status line's short form for a block with a name of twelve letters, and the one with a count, are in view whole in a window 1110 pixels wide; each starts as issue 2011's rule needs and ends with the pointer to the Command window" \
        [list [winfo width .] $got] {1110 {{1 1} {1 1}}}
    wm geometry . $g0 ; update
} else {
    puts "skip: BD14 the short form measured against the status line's label (no display on this arm)"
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
